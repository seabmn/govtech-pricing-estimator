param(
    [switch]$DryRun,
    [int]$MaxStories = 0,
    [string]$StartAfterLocal = "",
    [string]$PolicyPath = "scripts/daemon-policy.json"
)

$ErrorActionPreference = "Continue"
Set-Location "$PSScriptRoot\.."
Start-Service MSSQLSERVER -ErrorAction SilentlyContinue
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    $env:Path += ";C:\Program Files\nodejs;$env:APPDATA\npm"
}
New-Item -ItemType Directory -Force -Path "overnight-logs", "specs/reviews" | Out-Null

$queuePath = "backlog/queue.json"
$quotaPath = "overnight-logs/quota-state.json"

function Test-DaemonPolicy {
    param([string]$Path, [string]$QueueFile)
    if (-not (Test-Path $Path)) { throw "FAIL-CLOSED: Missing policy file $Path" }
    $pol = Get-Content $Path -Raw | ConvertFrom-Json
    $q = Get-Content $QueueFile -Raw | ConvertFrom-Json
    foreach ($m in $q.models) {
        if ($pol.allowedModels -notcontains $m) {
            throw "FAIL-CLOSED: Model '$m' is not in allowedModels allowlist ($($pol.allowedModels -join ', '))"
        }
    }
    if ($q.escalationModel -and ($pol.allowedModels -notcontains $q.escalationModel)) {
        throw "FAIL-CLOSED: escalationModel '$($q.escalationModel)' is not in allowedModels allowlist"
    }
    if ([int]$q.dailyCapPerModel -gt [int]$pol.dailyCapPerModel) {
        throw "FAIL-CLOSED: queue dailyCapPerModel ($($q.dailyCapPerModel)) exceeds policy cap ($($pol.dailyCapPerModel))"
    }
    return $pol
}

function Get-PacificDayKey {
    $pt = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
    return [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $pt).ToString("yyyy-MM-dd")
}

function Get-SecondsUntilPacificMidnight {
    $pt = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
    $nowPt = [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $pt)
    $nextMidnight = $nowPt.Date.AddDays(1)
    return [Math]::Max(30, [int][Math]::Ceiling(($nextMidnight - $nowPt).TotalSeconds))
}

function Write-JsonAtomic {
    param([string]$TargetPath, $Object)
    $json = $Object | ConvertTo-Json -Depth 6
    if ([string]::IsNullOrWhiteSpace($json)) { throw "FAIL-CLOSED: Empty JSON serialization for $TargetPath" }
    $fullTarget = if ([System.IO.Path]::IsPathRooted($TargetPath)) { $TargetPath } else { Join-Path $PWD.Path $TargetPath }
    $tmp = "$fullTarget.$([Guid]::NewGuid().ToString('N')).tmp"
    $bak = "$fullTarget.bak"
    [System.IO.File]::WriteAllText($tmp, $json, [System.Text.UTF8Encoding]::new($false))
    try {
        if (Test-Path $fullTarget) {
            [System.IO.File]::Replace($tmp, $fullTarget, $bak, $true)
        } else {
            [System.IO.File]::Move($tmp, $fullTarget)
        }
    } finally {
        if (Test-Path $tmp) { Remove-Item $tmp -Force -ErrorAction SilentlyContinue }
    }
}

function Get-ProviderErrorClassification {
    param([string]$LogText)
    if ($LogText -match "API_KEY_INVALID|PERMISSION_DENIED|UNAUTHENTICATED|401 Unauthorized|Error:.*403 Forbidden") {
        return "auth"
    }
    if ($LogText -match "RequestsPerDay|generate_content_free_tier_requests|PerDay") {
        return "daily_rpd"
    }
    if ($LogText -match "PerMinute|RequestsPerMinute|TokensPerMinute|rate limit|Too Many Requests") {
        return "rpm_tpm"
    }
    if ($LogText -match "Error:.*(500 Internal|502 Bad Gateway|503 Service|504 Gateway|UNAVAILABLE|overloaded|high demand|try again later|UnknownError|Unexpected server error)") {
        return "upstream_5xx"
    }
    if ($LogText -match "Error:.*(429|RESOURCE_EXHAUSTED|quota)") {
        return "unknown"
    }
    return "none"
}

function Get-QuotaState {
    $dayKey = Get-PacificDayKey
    if (Test-Path $quotaPath) {
        $state = Get-Content $quotaPath -Raw | ConvertFrom-Json
        if ($state.dayKey -eq $dayKey) { return $state }
    }
    $fresh = [PSCustomObject]@{
        dayKey = $dayKey
        accountingMode = "estimated_cli_markers"
        counts = [PSCustomObject]@{}
    }
    Write-JsonAtomic -TargetPath $quotaPath -Object $fresh
    return $fresh
}

function Add-QuotaUsage {
    param([string]$Model, [int]$EstimatedRequests = 5)
    $mtx = New-Object System.Threading.Mutex($false, "Global\GovTechQuotaMutex")
    $acq = $false
    try {
        $acq = $mtx.WaitOne(10000)
        if (-not $acq) { throw "Could not acquire GovTechQuotaMutex" }
        $state = Get-QuotaState
        $hasProp = $state.counts.PSObject.Properties[$Model]
        $prev = if ($hasProp) { [int]$state.counts.$Model } else { 0 }
        $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue ($prev + $EstimatedRequests) -Force
        Write-JsonAtomic -TargetPath $quotaPath -Object $state
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

function Mark-ModelExhaustedToday {
    param([string]$Model, [int]$Cap)
    $mtx = New-Object System.Threading.Mutex($false, "Global\GovTechQuotaMutex")
    $acq = $false
    try {
        $acq = $mtx.WaitOne(10000)
        if (-not $acq) { throw "Could not acquire GovTechQuotaMutex" }
        $state = Get-QuotaState
        $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue $Cap -Force
        Write-JsonAtomic -TargetPath $quotaPath -Object $state
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

function Get-AvailableModel {
    param($Config, $Policy)
    $state = Get-QuotaState
    $cap = [int]$Policy.dailyCapPerModel
    foreach ($m in $Config.models) {
        if ($Policy.allowedModels -notcontains $m) { continue }
        $hasProp = $state.counts.PSObject.Properties[$m]
        $used = if ($hasProp) { [int]$state.counts.$m } else { 0 }
        if ($used -lt $cap) { return $m }
    }
    return $null
}

function Claim-NextPendingStory {
    $mtx = New-Object System.Threading.Mutex($false, "Global\GovTechQueueMutex")
    $acq = $false
    try {
        $acq = $mtx.WaitOne(10000)
        if (-not $acq) { return $null }
        $cfg = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($x in $cfg.items) {
            if ($x.status -eq "in_progress" -and $x.claimedAtUtc -and ([DateTime]::UtcNow - [DateTime]::Parse($x.claimedAtUtc)).TotalMinutes -gt 60) {
                $x.status = "pending"
            }
        }
        $activeEpicBases = @($cfg.items | Where-Object { $_.status -in @("in_progress","READY FOR REVIEW","ESCALATED") -and $_.PSObject.Properties["baseBranch"] -and $_.baseBranch -and $_.baseBranch -ne "master" } | ForEach-Object { $_.baseBranch }); $unmergedIds = @($cfg.items | Where-Object { $_.status -ne "merged" } | ForEach-Object { $_.id }); $item = $cfg.items | Where-Object { $_.status -in @("idea","design_pending","pending") -and ($_.status -eq "idea" -or -not ($_.PSObject.Properties["baseBranch"] -and $activeEpicBases -contains $_.baseBranch)) -and (-not ($_.PSObject.Properties["blockedBy"] -and (@($_.blockedBy | Where-Object { $unmergedIds -contains $_ }).Count -gt 0))) } | Sort-Object priority | Select-Object -First 1
        if (-not $item) { return $null }; $origStatus = $item.status
        foreach ($i in $cfg.items) {
            if ($i.id -eq $item.id) {
                $i.status = "in_progress"
                $i | Add-Member -NotePropertyName "claimedAtUtc" -NotePropertyValue ([DateTime]::UtcNow.ToString("o")) -Force
            }
        }
        Write-JsonAtomic -TargetPath $queuePath -Object $cfg
        return [PSCustomObject]@{ Config = $cfg; Item = $item; OrigStatus = $origStatus }
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

function Update-QueueItemStatus {
    param([string]$Id, [string]$NewStatus, [string]$ModelUsed = "", [int]$Retries = -1, [string]$Reason = "")
    $mtx = New-Object System.Threading.Mutex($false, "Global\GovTechQueueMutex")
    $acq = $false
    try {
        $acq = $mtx.WaitOne(10000)
        if (-not $acq) { throw "Could not acquire GovTechQueueMutex" }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) {
            if ($i.id -eq $Id) {
                $i.status = $NewStatus
                if ($ModelUsed) { $i | Add-Member -NotePropertyName "lastModel" -NotePropertyValue $ModelUsed -Force }
                if ($Retries -ge 0) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $Retries -Force }
                if ($Reason) { $i | Add-Member -NotePropertyName "lastReason" -NotePropertyValue $Reason -Force; if ($NewStatus -ne "merged") { Write-StoryHandoff -Id $Id -WtPath "E:\dev\worktrees\$Id" -Status $NewStatus -Reason $Reason -LogFile "overnight-logs\$Id-last.log" } }
            }
        }
        Write-JsonAtomic -TargetPath $queuePath -Object $q
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

function Get-FullStackCoverage {
    param([string]$WorkDir, $Profile)
    $map = @{}
    if ($Profile.requireDotnet) {
        $resDir = Join-Path $WorkDir "TestResults"
        Remove-Item $resDir -Recurse -Force -ErrorAction SilentlyContinue
        $null = (dotnet test "$WorkDir\tests\Pricing.Tests\Pricing.Tests.csproj" --collect:"XPlat Code Coverage" --results-directory "$resDir" -v quiet 2>&1 | Out-String)
        $covXml = Get-ChildItem $resDir -Recurse -Filter "coverage.cobertura.xml" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($covXml) {
            [xml]$xml = Get-Content $covXml.FullName -Raw
            foreach ($cls in $xml.SelectNodes("//class")) {
                $k = "[C#] " + (($cls.name -split '\.')[-1])
                $pct = [Math]::Round([double]$cls.'line-rate' * 100, 1)
                if (-not $map.ContainsKey($k) -or $pct -gt $map[$k]) { $map[$k] = $pct }
            }
        }
        Remove-Item $resDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ($Profile.requireClient -and (Test-Path "$WorkDir\src\client\package.json")) {
        $tsCovDir = "$WorkDir\src\client\coverage"
        Remove-Item $tsCovDir -Recurse -Force -ErrorAction SilentlyContinue
        $null = (npm --prefix "$WorkDir\src\client" test -- --watch=false --coverage 2>&1 | Out-String)
        $covJson = Get-ChildItem $tsCovDir -Recurse -Filter "coverage-final.json" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($covJson) {
            $j = Get-Content $covJson.FullName -Raw | ConvertFrom-Json
            foreach ($prop in $j.PSObject.Properties) {
                $k = "[TS] " + [System.IO.Path]::GetFileName($prop.Name)
                $sVals = @($prop.Value.s.PSObject.Properties | ForEach-Object { [int]$_.Value })
                if ($sVals.Count -gt 0) {
                    $hit = @($sVals | Where-Object { $_ -gt 0 }).Count
                    $pct = [Math]::Round(($hit / $sVals.Count) * 100, 1)
                    $map[$k] = $pct
                }
            }
        }
    }
    return $map
}
function Invoke-AiReviewGate {
    param([string]$Id, [string]$WtPath, [string]$SpecPath, [string]$Model, $Profile, [string]$BaseBranch = "master", $BaseCov = $null)
    $idLower = $Id.ToLower()
    $vidPath = "$WtPath\specs\reviews\videos\$idLower.webm"
    $frameDir = "$WtPath\specs\reviews\frames"
    New-Item -ItemType Directory -Force -Path $frameDir | Out-Null
    Remove-Item "$frameDir\*" -Force -ErrorAction SilentlyContinue

    $ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue; if (-not $ffmpeg -and (Test-Path "scripts/extract-frames.mjs")) { node "scripts/extract-frames.mjs" $vidPath $frameDir $idLower 2>$null }
    if (-not $ffmpeg) {
        $pwFfmpeg = Get-ChildItem "$env:LOCALAPPDATA\ms-playwright" -Recurse -Filter "ffmpeg*.exe" -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($pwFfmpeg) { $ffmpeg = $pwFfmpeg.FullName }
    } else { $ffmpeg = $ffmpeg.Source }

    if ($ffmpeg -and (Test-Path $vidPath)) {
        cmd /c "`"$ffmpeg`" -y -i `"$vidPath`" -vf `"fps=1/2.5`" `"$frameDir\$idLower-%02d.png`" >nul 2>&1"
    }

    $allFrames = @(Get-ChildItem "$frameDir\$idLower-*.png" -ErrorAction SilentlyContinue | Sort-Object Name)
    $frameCount = $allFrames.Count
    $sampledFrames = @()
    for ($fi = 0; $fi -lt $frameCount; $fi += 3) { $sampledFrames += "specs/reviews/frames/$($allFrames[$fi].Name)" }
    if ($frameCount -gt 0 -and ($sampledFrames -notcontains "specs/reviews/frames/$($allFrames[$frameCount - 1].Name)")) {
        $sampledFrames += "specs/reviews/frames/$($allFrames[$frameCount - 1].Name)"
    }
    $frameListText = if ($sampledFrames.Count -gt 0) { $sampledFrames -join ", " } else { "(none)" }
    $diffStat = (git -C $WtPath diff --stat $BaseBranch | Out-String).Trim(); $afterCov = Get-FullStackCoverage -WorkDir $WtPath -Profile $Profile; $covLines = @(); if ($BaseCov) { foreach ($k in ($BaseCov.Keys + $afterCov.Keys | Sort-Object -Unique)) { $b = if ($BaseCov.ContainsKey($k)) { $BaseCov[$k] } else { 0.0 }; $a = if ($afterCov.ContainsKey($k)) { $afterCov[$k] } else { 0.0 }; if ($b -ne $a) { $covLines += "${k}: ${b}% -> ${a}%" } } }; $covSummary = if ($covLines.Count -gt 0) { $covLines -join "; " } else { "No per-class/per-file line coverage changes" }; $revPrompt = "Use the review-gate agent rules in .opencode/agents/review-gate.md to audit story $Id (spec: $SpecPath) against base branch $BaseBranch.`nGit diff stat vs $BaseBranch :`n$diffStat`nPer-class & per-file line coverage deltas:`n$covSummary`n Inspect specs/reviews/$Id-review-pack.md, the production code diff vs master, and these $frameCount extracted video frames using Read directly: $frameListText. Write your verdict ([PASS], [REWORK REQUIRED], or [HUMAN DECISION REQUIRED]) and findings to specs/reviews/$Id-ai-review.md."
    $revLog = "overnight-logs\$Id-ai-review.log"
    $null = Invoke-OpenCodeSupervised -Agent "review-gate" -Model $Model -WorkDir $WtPath -Prompt $revPrompt -OutLog $revLog -MaxMinutes 5 -IdleSeconds 120
    Add-QuotaUsage -Model $Model -EstimatedRequests 3

    $aiRevFile = "$WtPath\specs\reviews\$Id-ai-review.md"
    $revText = if (Test-Path $aiRevFile) { Get-Content $aiRevFile -Raw } elseif (Test-Path $revLog) { Get-Content $revLog -Raw } else { "" }
    if ($revText -match "\[HUMAN DECISION REQUIRED\]") { return "HUMAN_DECISION" }
    if ($revText -match "\[REWORK REQUIRED\]" -or $revText -notmatch "\[PASS\]") { return "REWORK" }
    return "PASS"
}
function Test-WorktreeGates {
    param([string]$Id, [string]$WtPath, [string]$ReviewPackPath, [int]$ApiPort, [datetime]$RunStartedUtc, [string]$RunId, $Profile, [string]$BaseBranch = "master")
    if (-not (Test-Path $ReviewPackPath)) { Write-Host "[GATE FAIL] Missing review pack" -ForegroundColor Red; return $false }
    $packItem = Get-Item $ReviewPackPath
    if ($packItem.LastWriteTimeUtc -lt $RunStartedUtc) { Write-Host "[GATE FAIL] Stale review pack from earlier run" -ForegroundColor Red; return $false }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)|Assumed pass") {
        Write-Host "[GATE FAIL] Placeholder or [BLOCKER] in review pack" -ForegroundColor Red; return $false
    }

    if ($Profile.requireDotnet -or $Profile.requireClient) {
        $prodDiff = git -C $WtPath diff --name-only $BaseBranch -- src/Pricing.Domain src/Pricing.Application src/Pricing.Infrastructure src/Pricing.Api/Controllers src/client/src/app
        if (-not $prodDiff) { Write-Host "[GATE FAIL] Hollow implementation: no production source files modified under src/" -ForegroundColor Red; return $false }
    }
    Push-Location $WtPath
    $apiProc = $null
    try {
        if ($Profile.requireDotnet) {
            dotnet build GovTechEstimator.slnx --warnaserror -v quiet
            if ($LASTEXITCODE -ne 0) { Write-Host "[GATE FAIL] dotnet build" -ForegroundColor Red; return $false }
            dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet
            if ($LASTEXITCODE -ne 0) { Write-Host "[GATE FAIL] dotnet test" -ForegroundColor Red; return $false }
        }
        if ($Profile.requireClient) {
            if (-not (Select-String -Path "$WtPath\src\client\src\app\i18n.ts" -Pattern "appTitle:" -Quiet)) {
                Write-Host "[GATE FAIL] i18n.ts missing core keys (appTitle)" -ForegroundColor Red; return $false
            }
            $lintOut = (npm --prefix "$WtPath\src\client" run lint 2>&1 | Out-String).Trim()
            if ($LASTEXITCODE -ne 0) { $script:lastGateFailureOutput = $lintOut; Write-Host "[GATE FAIL] lint`n$lintOut" -ForegroundColor Red; return $false }
            npm --prefix "$WtPath\src\client" run build --silent
            if ($LASTEXITCODE -ne 0) { Write-Host "[GATE FAIL] ng build" -ForegroundColor Red; return $false }
        }
        if ($Profile.requireVideo) {
            $idLower = $Id.ToLower()
            $wtSpec = "$WtPath\src\client\e2e\$idLower-walkthrough.spec.ts"
            if (-not (Test-Path $wtSpec)) { Write-Host "[GATE FAIL] Missing $idLower-walkthrough.spec.ts" -ForegroundColor Red; return $false }
            if (Select-String -Path $wtSpec -Pattern "test\.skip\(" -Quiet) { Write-Host "[GATE FAIL] test.skip() found in E2E spec" -ForegroundColor Red; return $false }

            Remove-Item "$WtPath\specs\reviews\videos\*" -Recurse -Force -ErrorAction SilentlyContinue
            $apiProc = Start-Process -FilePath "dotnet" -ArgumentList "run --no-build --project `"$WtPath\src\Pricing.Api\Pricing.Api.csproj`" --urls http://127.0.0.1:$ApiPort" -PassThru -WindowStyle Hidden
            Start-Sleep -Seconds 5
            npm --prefix "$WtPath\src\client" run test:e2e -- "e2e/$idLower-walkthrough.spec.ts" --project=feature-walkthrough --output=../../specs/reviews/videos
            $e2eExit = $LASTEXITCODE
            if ($e2eExit -ne 0) { Write-Host "[GATE FAIL] Playwright assertions failed (exit $e2eExit)" -ForegroundColor Red; return $false }

            $runVids = @(Get-ChildItem "$WtPath\specs\reviews\videos" -Recurse -Filter "video*.webm" -EA SilentlyContinue | Where-Object { $_.LastWriteTimeUtc -ge $RunStartedUtc -and $_.Length -gt 10240 } | Sort-Object LastWriteTimeUtc)
            if ($runVids.Count -eq 0) {
                Write-Host "[GATE FAIL] No current-run video.webm found" -ForegroundColor Red
                return $false
            }
            $targetVid = "$WtPath\specs\reviews\videos\$idLower.webm"
            Copy-Item $runVids[0].FullName $targetVid -Force
            $hdr = [System.IO.File]::ReadAllBytes($targetVid)[0..3]
            if ($hdr[0] -ne 0x1A -or $hdr[1] -ne 0x45 -or $hdr[2] -ne 0xDF -or $hdr[3] -ne 0xA3) {
                Write-Host "[GATE FAIL] Invalid WebM header on $targetVid" -ForegroundColor Red; return $false
            }
            $sha = (git rev-parse HEAD).Trim()
            $vidHash = (Get-FileHash -Path $targetVid -Algorithm SHA256).Hash.ToLower()
            $manifest = [PSCustomObject]@{
                storyId = $Id
                runId = $RunId
                commitSha = $sha
                originalVideoPath = $runVids[0].FullName
                videoFile = "specs/reviews/videos/$idLower.webm"
                sha256 = $vidHash
                sizeBytes = (Get-Item $targetVid).Length
                e2eExitCode = $e2eExit
                verifiedAtUtc = [DateTime]::UtcNow.ToString("o")
            }
            Write-JsonAtomic -TargetPath "$WtPath\specs\reviews\videos\$idLower-manifest.json" -Object $manifest; Get-ChildItem "$WtPath\specs\reviews\videos" -Directory -EA SilentlyContinue | Remove-Item -Recurse -Force -EA SilentlyContinue
        }
        return $true
    } finally {
        if ($apiProc -and -not $apiProc.HasExited) { taskkill /PID $apiProc.Id /T /F 2>$null | Out-Null }
        Pop-Location
    }
}

$policy = Test-DaemonPolicy -Path $PolicyPath -QueueFile $queuePath

# Self-Healing Control-Plane Startup Reconciliation (0 tokens)
if ((git rev-parse --abbrev-ref HEAD).Trim() -ne "master") {
    git checkout master -q
    if ($LASTEXITCODE -ne 0) { throw "FAIL-CLOSED: Main repo is not on master and could not switch cleanly." }
}
git worktree prune
$qBoot = Get-Content $queuePath -Raw | ConvertFrom-Json
foreach ($qi in $qBoot.items) {
    if ($qi.status -eq "merged" -and (Test-Path "E:\dev\worktrees\$($qi.id)")) {
        Remove-Item "E:\dev\worktrees\$($qi.id)" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "[SELF-HEAL] Cleaned leftover merged worktree folder: $($qi.id)" -ForegroundColor Yellow
    }
}
.\scripts\cleanup-merged.ps1 | Out-Null
$storyLimit = if ($MaxStories -gt 0) { $MaxStories } else { [int]$policy.maxStoriesPerRun }
function Test-ProviderPreflight {
    param([string]$Model)
    foreach ($varName in @("GOOGLE_GENERATIVE_AI_API_KEY", "GEMINI_API_KEY")) {
        if (-not [Environment]::GetEnvironmentVariable($varName, "Process")) {
            $userVal = [Environment]::GetEnvironmentVariable($varName, "User")
            if (-not $userVal) { $userVal = [Environment]::GetEnvironmentVariable("GEMINI_FREE_KEY", "User") }
            if ($userVal) { [Environment]::SetEnvironmentVariable($varName, $userVal, "Process") }
        }
    }
    $probe = (opencode run -m $Model "Reply with exactly: OK" 2>&1 | Out-String)
    if ((Get-ProviderErrorClassification -LogText $probe) -eq "daily_rpd") {
        Write-Host "[PREFLIGHT] $Model hit daily RPD cap -> marking exhausted for today..." -ForegroundColor Yellow
        Mark-ModelExhaustedToday -Model $Model -Cap ([int]$policy.dailyCapPerModel)
        $alt = Get-AvailableModel -Config (Get-Content $queuePath -Raw | ConvertFrom-Json) -Policy $policy
        if (-not $alt) { throw "FAIL-CLOSED: All allowed models exhausted for today." }
        $probe = (opencode run -m $alt "Reply with exactly: OK" 2>&1 | Out-String)
        $Model = $alt
    }
    if ($LASTEXITCODE -ne 0 -or $probe -notmatch "\bOK\b") {
        throw "FAIL-CLOSED: Provider preflight check failed on '$Model'. Check API key / auth.`n$probe"
    }
}

function Write-StoryHandoff {
    param([string]$Id, [string]$WtPath, [string]$Status, [string]$Reason, [string]$LogFile)
    if (-not (Test-Path $WtPath)) { return }
    $handoffPath = "$WtPath\specs\reviews\$Id-handoff.md"
    $gitStat = (git -C $WtPath status -s 2>$null | Out-String).Trim()
    $tailLog = if (Test-Path $LogFile) { (Get-Content $LogFile -Tail 35 | Out-String).Trim() } else { "(no log)" }
    $body = @(
        "# Automated Handoff & Diagnostic Snapshot - $Id",
        "- **Timestamp (UTC):** $([DateTime]::UtcNow.ToString('o'))",
        "- **Queue Status:** $Status",
        "- **Reason / Gate Failure:** $Reason",
        "",
        "## Working Tree Status (git status -s)",
        '```text',
        $(if ($gitStat) { $gitStat } else { "(clean working tree)" }),
        '```',
        "",
        "## Last Gate Failure Output",
        '```text',
        $(if ($script:lastGateFailureOutput) { $script:lastGateFailureOutput } else { "(none)" }),
        '```',
        "",
        "## Last 35 Lines of Execution Log",
        '```text',
        $tailLog,
        '```'
    ) -join "`n"
    [System.IO.File]::WriteAllText($handoffPath, $body, [System.Text.UTF8Encoding]::new($false))
}
Remove-Item "overnight-logs\STOP" -Force -ErrorAction SilentlyContinue
function Test-StopRequested {
    if (Test-Path "overnight-logs\STOP") {
        Write-Host "[GRACEFUL STOP] overnight-logs\STOP detected - shutting down cleanly..." -ForegroundColor Yellow
        Remove-Item "overnight-logs\STOP" -Force -ErrorAction SilentlyContinue
        return $true
    }
    return $false
}
function Invoke-OpenCodeSupervised {
    param([string]$Model, [string]$WorkDir, [string]$Prompt, [string]$OutLog, [int]$MaxMinutes = 15, [int]$IdleSeconds = 180, [string]$Agent = "")
    Remove-Item "$env:USERPROFILE\.local\share\opencode\storage\*" -Recurse -Force -ErrorAction SilentlyContinue
    $errLog = "$OutLog.err"
    Remove-Item $OutLog, $errLog -Force -ErrorAction SilentlyContinue
    $fullPrompt = Join-Path $PWD.Path "$OutLog.prompt.txt"
    [System.IO.File]::WriteAllText($fullPrompt, $Prompt, [System.Text.UTF8Encoding]::new($false))
    $agentFlag = if ($Agent) { "--agent $Agent " } else { "" }; $cmdStr = "opencode run $agentFlag-m $Model --dir `"$WorkDir`" `$(Get-Content -Raw `"$fullPrompt`")"
    $proc = Start-Process -FilePath "powershell.exe" -ArgumentList @("-NoProfile", "-Command", $cmdStr) -NoNewWindow -PassThru -RedirectStandardOutput $OutLog -RedirectStandardError $errLog
    $start = Get-Date; $lastActivity = Get-Date; $lastLen = 0; $status = "completed"
    while (-not $proc.HasExited) {
        Start-Sleep -Seconds 2
        if (Test-Path "overnight-logs\STOP") { $status = "stop_requested"; taskkill /PID $proc.Id /T /F 2>$null | Out-Null; break }
        $outBytes = if (Test-Path $OutLog) { (Get-Item $OutLog).Length } else { 0 }
        $errBytes = if (Test-Path $errLog) { (Get-Item $errLog).Length } else { 0 }
        $curLen = $outBytes + $errBytes
        if ($curLen -gt $lastLen) {
        $errTail = if (Test-Path $errLog) { (Get-Content $errLog -Tail 8 | Out-String) } else { "" }; $outTail = if (Test-Path $OutLog) { (Get-Content $OutLog -Tail 8 | Out-String) } else { "" }; if (($errTail + $outTail) -match "RequestsPerDay|generate_content_free_tier_requests|PerDay") { Write-Host "[QUOTA BREAKER] Daily RPD limit hit -> aborting child in 2s!" -ForegroundColor Yellow; $status = "daily_rpd"; taskkill /PID $proc.Id /T /F 2>$null | Out-Null; break }
            if (Test-Path $errLog) { Get-Content $errLog -Tail 5 | ForEach-Object { Write-Host $_ } }
            if (Test-Path $OutLog) { $tLines = @(Get-Content $OutLog -Tail 12); $tLines | Select-Object -Last 5 | ForEach-Object { Write-Host $_ }; $toolLines = @($tLines | Where-Object { $_ -match "^(\u2192|\u2731|Read |Glob )" }); if ($toolLines.Count -ge 6 -and (@($toolLines | Select-Object -Unique).Count -eq 1)) { Write-Host "[LOOP BREAKER] Identical tool call repeated 6x -> aborting immediately!" -ForegroundColor Red; $status = "loop_detected"; taskkill /PID $proc.Id /T /F 2>$null | Out-Null; break } }
            $lastLen = $curLen; $lastActivity = Get-Date
        } elseif (((Get-Date) - $lastActivity).TotalSeconds -ge 30 -and (((Get-Date) - $lastActivity).TotalSeconds % 30) -lt 2) {
            $curTailHb = if (Test-Path $OutLog) { (Get-Content $OutLog -Tail 25 | Out-String) } else { "" }; $msHb = ([regex]::Matches($curTailHb, "Build succeeded|Passed!\s+- Failed:\s+0|Application bundle generation complete|1 passed")).Count; $maxSecHb = [Math]::Min(45, $MaxMinutes + ($msHb * 8)) * 60; $idSecHb = [int]((Get-Date) - $lastActivity).TotalSeconds; Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [heartbeat] child running ($([int]((Get-Date) - $start).TotalSeconds)s / ${maxSecHb}s max, ${idSecHb}s idle / ${IdleSeconds}s)..." -ForegroundColor DarkGray
        }
        $curTail = if (Test-Path $OutLog) { (Get-Content $OutLog -Tail 25 | Out-String) } else { "" }
        $milestones = ([regex]::Matches($curTail, "Build succeeded|Passed!\s+- Failed:\s+0|Application bundle generation complete|1 passed")).Count
        $effectiveMaxMin = [Math]::Min(45, $MaxMinutes + ($milestones * 8))
        if (((Get-Date) - $start).TotalMinutes -ge $effectiveMaxMin) { $status = "story_timeout"; taskkill /PID $proc.Id /T /F 2>$null | Out-Null; break }
        if (((Get-Date) - $lastActivity).TotalSeconds -ge $IdleSeconds) { $status = "idle_stall"; taskkill /PID $proc.Id /T /F 2>$null | Out-Null; break }
    }
    Start-Sleep -Milliseconds 300; if (Test-Path $errLog) { Get-Content $errLog | Out-File $OutLog -Append -Encoding UTF8; Remove-Item $errLog -Force -ErrorAction SilentlyContinue }
    Remove-Item $fullPrompt -Force -ErrorAction SilentlyContinue
    return $status
}
if ($DryRun) { Write-Host "[OK] Policy and queue validated (DryRun, MaxStories=$storyLimit)." -ForegroundColor Green; exit 0 }

if ($StartAfterLocal) {
    $targetLocal = [DateTime]::Parse($StartAfterLocal)
    if ($targetLocal -lt (Get-Date)) { $targetLocal = $targetLocal.AddDays(1) }
    $delaySec = [int][Math]::Ceiling(($targetLocal - (Get-Date)).TotalSeconds)
    Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Scheduled start at $($targetLocal.ToString('yyyy-MM-dd HH:mm')) ? sleeping ${delaySec}s ===" -ForegroundColor Yellow
    Start-Sleep -Seconds $delaySec
}

$initModel = Get-AvailableModel -Config (Get-Content $queuePath -Raw | ConvertFrom-Json) -Policy $policy; if ($initModel) { Test-ProviderPreflight -Model $initModel }
Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Hardened Free-Tier Worker Started (Cap: $($policy.dailyCapPerModel) est. req/model, Max Stories: $storyLimit) ===" -ForegroundColor Green
$storiesProcessed = 0; $consec5xx = 0; $resumeCounts = @{}
while ($storiesProcessed -lt $storyLimit) {
    $cfgSnapshot = Get-Content $queuePath -Raw | ConvertFrom-Json
    $model = Get-AvailableModel -Config $cfgSnapshot -Policy $policy
    if (-not $model) {
        $waitSec = Get-SecondsUntilPacificMidnight
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Daily free quota reached ($($policy.dailyCapPerModel)/model). Sleeping ${waitSec}s until 00:00 PT (08:00 UK)..." -ForegroundColor Yellow
        $sleepEnd = (Get-Date).AddSeconds([Math]::Min($waitSec, 900)); while ((Get-Date) -lt $sleepEnd) { if (Test-StopRequested) { exit 0 }; Start-Sleep -Seconds 2 }; $initModel = Get-AvailableModel -Config (Get-Content $queuePath -Raw | ConvertFrom-Json) -Policy $policy; if ($initModel) { Test-ProviderPreflight -Model $initModel }
        continue
    }

    $claim = Claim-NextPendingStory
    if (-not $claim) { if ($MaxStories -gt 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue has no remaining claimable items. Exiting cleanly." -ForegroundColor Yellow; break }; Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle. Polling in 30s..." -ForegroundColor DarkGray; Start-Sleep -Seconds 30; continue }

    $storiesProcessed++
    $config = $claim.Config
    $nextItem = $claim.Item; $activeStoryId = $nextItem.id
    $storyType = if ($nextItem.PSObject.Properties["type"] -and $nextItem.type) { $nextItem.type } else { "fullstack" }
    $profile = $policy.profiles.$storyType
    if (-not $profile) { $profile = $policy.profiles.fullstack }

    $runId = [Guid]::NewGuid().ToString("N")
    $runStartedUtc = [DateTime]::UtcNow
    $hasRetries = $nextItem.PSObject.Properties["retries"]
    $attempt = if ($hasRetries) { [int]$nextItem.retries + 1 } else { 1 }
    $isHardTask = ($claim.OrigStatus -eq "pending") -and ($storyType -in @("fullstack","backend") -or $attempt -ge 2); $preferredModel = if ($isHardTask) { "google/gemini-3.5-flash-lite" } else { "google/gemini-3.1-flash-lite" }; $qStateNow = Get-QuotaState; $prefUsed = if ($qStateNow.counts.PSObject.Properties[$preferredModel]) { [int]$qStateNow.counts.$preferredModel } else { 0 }; $runModel = if ($prefUsed -lt [int]$policy.dailyCapPerModel) { $preferredModel } else { $model }
    $tmp = "overnight-logs\$($nextItem.id)-last.log";     if ($claim.OrigStatus -eq "idea") {
        New-Item -ItemType Directory -Force -Path "backlog\drafts" | Out-Null
        $ideaFile = Get-Item $nextItem.spec
        $draftPath = "backlog/drafts/$($ideaFile.Name)"
        $critPath = "backlog/drafts/$($nextItem.Id)-spec-critique.md"
        if (-not (Test-Path $draftPath)) { Copy-Item $ideaFile.FullName $draftPath -Force }

        Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] REFINING SPEC $($nextItem.id) (spec-refiner <-> spec-critic) on $runModel ===" -ForegroundColor Cyan
        $specPassed = $false
        $needsHuman = $false
        for ($round = 1; $round -le 2; $round++) {
            $critHint = if ($round -gt 1 -and (Test-Path $critPath)) { "Resolve EVERY finding in $critPath first. " } else { "" }
            $rPrompt = $critHint + "Use the spec-refiner agent instructions in .opencode/agents/spec-refiner.md to audit and upgrade $draftPath in place. Read backlog/BACKLOG.md, specs/requirements.md, and relevant Domain/Application files first so every endpoint, granular Resource.Action permission, persona, and Gherkin scenario is exact."
            $null = Invoke-OpenCodeSupervised -Agent "spec-refiner" -Model $runModel -WorkDir $PWD.Path -Prompt $rPrompt -OutLog $tmp -MaxMinutes 8 -IdleSeconds ([int]$policy.idleTimeoutSeconds)
            Add-QuotaUsage -Model $runModel -EstimatedRequests 3

            if ((Test-Path $draftPath) -and ((Get-Content $draftPath -Raw) -match "NEEDS HUMAN DECISION")) {
                $needsHuman = $true
                break
            }

            $cPrompt = "Use the spec-critic agent instructions in .opencode/agents/spec-critic.md to audit $draftPath against backlog/BACKLOG.md. Write your verdict ([PASS] or [REWORK REQUIRED] on line 1) to $critPath."
            $null = Invoke-OpenCodeSupervised -Agent "spec-critic" -Model $runModel -WorkDir $PWD.Path -Prompt $cPrompt -OutLog $tmp -MaxMinutes 5 -IdleSeconds 120
            Add-QuotaUsage -Model $runModel -EstimatedRequests 2

            if ((Test-Path $critPath) -and ((Get-Content $critPath -TotalCount 1) -match "^\[PASS\]")) {
                $specPassed = $true
                break
            }
        }

        $sLogRaw = Get-Content $tmp -Raw -ErrorAction SilentlyContinue
        if ((Get-ProviderErrorClassification -LogText $sLogRaw) -eq "daily_rpd") {
            Write-Host "[QUOTA] $runModel hit daily RPD cap during spec refinement -> failing over..." -ForegroundColor Yellow
            Mark-ModelExhaustedToday -Model $runModel -Cap ([int]$policy.dailyCapPerModel)
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "idea" -Reason "rpd_exhausted"
            $storiesProcessed--
            continue
        }

        git add backlog\drafts\
        git commit -m "docs(spec): refine $($nextItem.id) draft and spec-critic audit" -q 2>$null
        if ($needsHuman) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel -Reason "human_decision_required"
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) -> NEEDS HUMAN DECISION (see $draftPath) ===" -ForegroundColor Yellow
        } elseif ($specPassed) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "draft" -ModelUsed $runModel -Reason "spec_critic_passed"
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] DRAFT READY FOR PO APPROVAL: $($nextItem.id) -> $draftPath ===" -ForegroundColor Green
        } else {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel -Reason "spec_critic_rework_cap"
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) -> spec-critic rework cap ===" -ForegroundColor Yellow
        }
        continue
    }
    if ($claim.OrigStatus -eq "design_pending" -or $storyType -eq "design") {
        $sliceLower = $nextItem.id.ToLower()
        $critPath = "specs\design\$sliceLower-critique.md"
        Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] RUNNING DESIGN SLICE $($nextItem.id) (ui-designer -> Playwright PNG -> ux-critic) on $runModel ===" -ForegroundColor Cyan
        $approved = $false
        for ($round = 1; $round -le 2; $round++) {
            $critHint = if ($round -gt 1 -and (Test-Path $critPath)) { "Fix EVERY finding in $critPath first. " } else { "" }
            $dPrompt = $critHint + "Read $($nextItem.spec) and .opencode/standards/angular-ui.md. Produce ONLY the exact deliverable file(s) specified in $($nextItem.spec). NEVER leave placeholder comments (like // Placeholder)?write 100% complete, working interactive JS functions, and give the Mobile toggle button id='btn-mobile'. Use JavaScript Unicode '\u00A3' (never literal '&pound;'), never use Crown Copyright, include explicit <label for> / aria-label on every input, and ensure .viewport-container.mobile-view collapses all grids to 1fr with zero horizontal clipping."
            $supStatus = Invoke-OpenCodeSupervised -Agent "ui-designer" -Model $runModel -WorkDir $PWD.Path -Prompt $dPrompt -OutLog $tmp -MaxMinutes ([int]$policy.maxStoryMinutes) -IdleSeconds ([int]$policy.idleTimeoutSeconds)
            Add-QuotaUsage -Model $runModel -EstimatedRequests 4

            $htmlTarget = Get-ChildItem "specs\design\*.html" -ErrorAction SilentlyContinue | Sort-Object LastWriteTimeUtc -Descending | Select-Object -First 1
            $pngArgs = ""
            if ($htmlTarget -and $htmlTarget.LastWriteTimeUtc -ge $runStartedUtc) {
                $htmlUri = ([System.Uri]$htmlTarget.FullName).AbsoluteUri
                $dPng = "specs/design/$sliceLower-desktop.png"
                $mPng = "specs/design/$sliceLower-mobile.png"
                $snapJs = "const { chromium } = require('./src/client/node_modules/@playwright/test'); (async () => { const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: 1280, height: 800 } }); await p.goto('$htmlUri'); await p.waitForTimeout(300); await p.screenshot({ path: '$dPng', fullPage: true }); const mBtn = p.locator('#btn-mobile').first(); if (await mBtn.count()) { await mBtn.click(); await p.waitForTimeout(300); } await p.screenshot({ path: '$mPng', fullPage: true }); await b.close(); })();"
                node -e $snapJs 2>$null
                $pngArgs = " and rendered PNGs $dPng and $mPng"
            }

            $cPrompt = "Audit the deliverable(s) for $($nextItem.id) (spec: $($nextItem.spec))$pngArgs against .opencode/agents/ux-critic.md and .opencode/standards/angular-ui.md. Write your verdict ([PASS] or [REWORK REQUIRED] on line 1) to $critPath."
            $null = Invoke-OpenCodeSupervised -Agent "ux-critic" -Model $runModel -WorkDir $PWD.Path -Prompt $cPrompt -OutLog $tmp -MaxMinutes 5 -IdleSeconds 120
            Add-QuotaUsage -Model $runModel -EstimatedRequests 3

            if ((Test-Path $critPath) -and ((Get-Content $critPath -TotalCount 1) -match "^\[PASS\]")) {
                $approved = $true
                break
            }
        }
        $dLogRaw = Get-Content $tmp -Raw -ErrorAction SilentlyContinue
        if ((Get-ProviderErrorClassification -LogText $dLogRaw) -eq "daily_rpd") {
            Write-Host "[QUOTA] $runModel hit daily RPD cap during design slice -> failing over to next model..." -ForegroundColor Yellow
            Mark-ModelExhaustedToday -Model $runModel -Cap ([int]$policy.dailyCapPerModel)
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "design_pending" -Reason "rpd_exhausted"
            $storiesProcessed--
            continue
        }
        if ($approved) {
            git add specs\design\
            git commit -m "feat(design): complete UX-Critic approved slice $($nextItem.id)" -q 2>$null
            $nextStatus = if ($nextItem.id -eq "AB-1000C") { "READY FOR REVIEW" } else { "merged" }; Update-QueueItemStatus -Id $nextItem.id -NewStatus $nextStatus -ModelUsed $runModel -Reason "design_slice_ready"
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) -> READY FOR REVIEW ===" -ForegroundColor Green
        } else {
            git add specs\design\; git commit -m "wip($($nextItem.id)): checkpoint interim design artifacts before escalation" -q 2>$null; Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel -Reason "design_critic_rework_cap"
        }
        continue
    }
    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    $idLower = $nextItem.id.ToLower(); $baseBranch = if ($nextItem.PSObject.Properties["baseBranch"] -and $nextItem.baseBranch) { $nextItem.baseBranch } else { "master" }

    if (-not (Test-Path $wt)) {
        git worktree add -b $nextItem.branch $wt $baseBranch | Out-Null
        if ($LASTEXITCODE -ne 0) { Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "worktree_add_failed"; continue }; if (-not (Test-Path "$wt\src\client\node_modules") -and (Test-Path "E:\dev\govtech-pricing-estimator\src\client\node_modules")) { cmd /c mklink /J "$wt\src\client\node_modules" "E:\dev\govtech-pricing-estimator\src\client\node_modules" | Out-Null }
    } elseif ($nextItem.PSObject.Properties["lastReason"] -and $nextItem.lastReason -in @("session_resume","rpd_exhausted","rpm_backoff","upstream_5xx","gate_retry","graceful_stop_requested")) {
        Write-Host "[RESUME] Continuing active worktree $wt from existing progress" -ForegroundColor Cyan
    } else {
        $dirty = git -C $wt status --porcelain
        if ($dirty) {
            Write-Host "[PREFLIGHT FAIL] Dirty worktree in $wt ? halting story without destructive reset" -ForegroundColor Red
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "dirty_worktree"
            continue
        }
        git -C $wt merge $baseBranch --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            git -C $wt merge --abort 2>$null
            Write-Host "[PREFLIGHT FAIL] Merge conflict with master in $wt ? halting safely" -ForegroundColor Red
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "merge_conflict"
            continue
        }
    }

    # Hierarchical Cascading Sync (master -> epic/* -> feat/*) & Guardrail Sync (0 tokens)
    if ($baseBranch -like "epic/*") {
        Remove-Item "backlog/queue.json.bak" -Force -ErrorAction SilentlyContinue
        git add backlog/queue.json; git commit -m "chore(queue): checkpoint before cascading sync" -q 2>$null
        git checkout $baseBranch -q
        git merge master --no-edit -q 2>$null
        $epicSyncOk = ($LASTEXITCODE -eq 0)
        if (-not $epicSyncOk) { git merge --abort 2>$null }
        git checkout master -q
        if (-not $epicSyncOk) {
            Write-Host "[PREFLIGHT FAIL] Conflict merging master -> $baseBranch -> escalating safely" -ForegroundColor Red
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "epic_sync_conflict"
            continue
        }
        git push origin $baseBranch -q 2>$null
    }

    $unmerged = git -C $wt diff --name-only --diff-filter=U
    if ($unmerged) {
        Write-Host "[PREFLIGHT FAIL] Unmerged conflict markers in $wt -> escalating safely" -ForegroundColor Red
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "unmerged_conflict_markers"
        continue
    }

    git -C $wt merge $baseBranch --no-edit -q 2>$null
    if ($LASTEXITCODE -ne 0) {
        git -C $wt merge --abort 2>$null
        Write-Host "[PREFLIGHT FAIL] Conflict cascading $baseBranch -> $wt -> escalating safely" -ForegroundColor Red
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "cascade_merge_conflict"
        continue
    }

    New-Item -ItemType Directory -Force -Path "$wt\.opencode\agents", "$wt\.opencode\standards", "$wt\specs\reviews\videos", "$wt\specs\reviews\frames" | Out-Null
    Copy-Item ".opencode\agents\*.md" "$wt\.opencode\agents\" -Force -ErrorAction SilentlyContinue
    Copy-Item ".opencode\standards\*.md" "$wt\.opencode\standards\" -Force -ErrorAction SilentlyContinue
    if (Test-Path "$wt\tests\Pricing.Tests\MigrationSafetyTests.cs") {
        Copy-Item "tests\Pricing.Tests\MigrationSafetyTests.cs" "$wt\tests\Pricing.Tests\MigrationSafetyTests.cs" -Force
    }
    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://127.0.0.1:$($nextItem.port)"
    $env:API_PORT = [string]$nextItem.port
    $env:E2E_PORT = [string](4200 + ([int]$nextItem.port - 5000))

    $agentPrompt = $profile.promptTemplate.Replace("{spec}", $nextItem.spec).Replace("{id}", $nextItem.id).Replace("{idLower}", $idLower).Replace("{dbName}", $dbName); if ($nextItem.PSObject.Properties["lastReason"] -and $nextItem.lastReason -in @("session_resume","rpd_exhausted","rpm_backoff","upstream_5xx","gate_retry","graceful_stop_requested")) { $agentPrompt = "CONTINUATION RESUME: Read specs/reviews/$($nextItem.id)-ai-review.md (if present), specs/reviews/$($nextItem.id)-handoff.md, and specs/reviews/$($nextItem.id)-progress.md first to see what is already completed, do NOT redo completed work, and finish only the remaining verification/review-pack steps. " + $agentPrompt }

    $baseCovMap = if ($profile.requireDotnet -or $profile.requireClient) { Get-FullStackCoverage -WorkDir $wt -Profile $profile } else { $null }; Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) [$storyType] (Run $runId, Attempt $attempt) on $runModel ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    if (Test-StopRequested) { Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "graceful_stop_requested"; break }
    $builderAgent = switch ($storyType) { "backend" { "backend-builder" } "frontend" { "frontend-builder" } "infra" { "infra-builder" } "design" { "ui-designer" } default { throw "FAIL-CLOSED: Story $($nextItem.id) uses unspecialized type '$storyType'. Split into backend/frontend slices." } }; $supStatus = Invoke-OpenCodeSupervised -Agent $builderAgent -Model $runModel -WorkDir $wt -Prompt $agentPrompt -OutLog $tmp -MaxMinutes ([int]$policy.maxStoryMinutes) -IdleSeconds ([int]$policy.idleTimeoutSeconds)
    if ($supStatus -eq "daily_rpd") { Mark-ModelExhaustedToday -Model $runModel -Cap ([int]$policy.dailyCapPerModel); Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "rpd_exhausted"; $storiesProcessed--; continue }
    if ($supStatus -eq "stop_requested") { Remove-Item "overnight-logs\STOP" -Force -ErrorAction SilentlyContinue; Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "graceful_stop_requested"; break }
    if ($supStatus -eq "idle_stall") { Write-Host "[IDLE WATCHDOG] No output for $($policy.idleTimeoutSeconds)s - resuming in fresh session..." -ForegroundColor Yellow; Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "session_resume"; $storiesProcessed--; continue }
    if ($supStatus -eq "loop_detected") { Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel -Reason "repeated_tool_loop"; continue }; if ($supStatus -eq "story_timeout") { $rto = if ($hasRetries) { [int]$nextItem.retries + 1 } else { 1 }; git -C $wt add .; git -C $wt commit -m "wip($($nextItem.id)): checkpoint progress on timeout" -q 2>$null; if ($rto -ge 2) { Write-Host "[TIMEOUT WATCHDOG] Story exceeded $($policy.maxStoryMinutes)m twice - escalating safely" -ForegroundColor Red; Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Retries $rto -Reason "story_timeout" } else { Write-Host "[TIMEOUT WATCHDOG] Story exceeded $($policy.maxStoryMinutes)m - resuming in fresh session..." -ForegroundColor Yellow; Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Retries $rto -Reason "session_resume"; $storiesProcessed-- }; continue }
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $logRaw = Get-Content $tmp -Raw -ErrorAction SilentlyContinue
    $errClass = Get-ProviderErrorClassification -LogText $logRaw
    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "\u2192|\u2190|\u2731" -AllMatches).Matches.Count)
    if ($errClass -in @("none","daily_rpd","rpm_tpm")) { Add-QuotaUsage -Model $runModel -EstimatedRequests ($stepCount * 5) }
    if ($errClass -eq "auth") {
        Write-Host "[FAIL-CLOSED] Authentication error on $runModel ? stopping worker immediately" -ForegroundColor Red
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "auth_failed"
        exit 1
    }
    if ($errClass -eq "daily_rpd") {
        Mark-ModelExhaustedToday -Model $runModel -Cap ([int]$policy.dailyCapPerModel)
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "rpd_exhausted"
        $storiesProcessed--
        continue
    }
    if ($errClass -eq "rpm_tpm") {
        Write-Host "[RPM BACKOFF] Temporary rate limit on $runModel ? backing off $($policy.rpmBackoffSeconds)s without exhausting day" -ForegroundColor Yellow
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "rpm_backoff"
        $storiesProcessed--
        Start-Sleep -Seconds ([int]$policy.rpmBackoffSeconds)
        continue
    }
    if ($logRaw -match "Requests ending with a model turn are not supported") { $rc = if ($resumeCounts.ContainsKey($nextItem.id)) { $resumeCounts[$nextItem.id] + 1 } else { 1 }; $resumeCounts[$nextItem.id] = $rc; if ($rc -gt 4) { Write-Host "[FAIL-CLOSED] Exceeded max 4 session resumes on $($nextItem.id)" -ForegroundColor Red; Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "session_resume_cap"; continue }; Write-Host "[SESSION RESUME $rc/4] Continuing story in fresh session..." -ForegroundColor Yellow; Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "session_resume"; $storiesProcessed--; Start-Sleep -Seconds 3; continue }
    if ($errClass -eq "upstream_5xx") { $consec5xx++; if ($consec5xx -ge 3) { Write-Host "[FAIL-CLOSED] 3 consecutive upstream/server errors ? halting safely" -ForegroundColor Red; Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "upstream_5xx_halt"; exit 1 };
        Write-Host "[UPSTREAM 5XX] Transient provider outage ? backing off 30s" -ForegroundColor Yellow
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "upstream_5xx"
        $storiesProcessed--
        Start-Sleep -Seconds 30
        continue
    }
    if ($errClass -eq "unknown") {
        Write-Host "[FAIL-CLOSED] Unknown quota/provider error on $runModel ? pausing story and halting safely" -ForegroundColor Red
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -Reason "unknown_provider_error"
        exit 1
    }

    $consec5xx = 0; if (Test-WorktreeGates -Id $nextItem.id -WtPath $wt -ReviewPackPath $reviewPack -ApiPort ([int]$nextItem.port) -RunStartedUtc $runStartedUtc -RunId $runId -Profile $profile -BaseBranch $baseBranch) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        if ($LASTEXITCODE -ne 0) { Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "git_add_failed"; continue }
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q
        if ($LASTEXITCODE -ne 0) { Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -Reason "git_commit_failed"; continue }
        $aiVerdict = if ($nextItem.PSObject.Properties["needsAiReview"] -and $nextItem.needsAiReview) { Invoke-AiReviewGate -Id $nextItem.id -WtPath $wt -SpecPath $nextItem.spec -Model $(if ($config.utilityModel) { $config.utilityModel } else { $runModel }) -Profile $profile -BaseBranch $baseBranch -BaseCov $baseCovMap } else { "PASS" }
        if ($aiVerdict -eq "HUMAN_DECISION") {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel -Reason "human_decision_required"
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) -> HUMAN DECISION REQUIRED (see specs/reviews/$($nextItem.id)-ai-review.md) ===" -ForegroundColor Yellow
            continue
        }
        if ($aiVerdict -eq "REWORK") {
            $retries = if ($hasRetries) { [int]$nextItem.retries + 1 } else { 1 }
            if ($retries -ge 3) {
                git -C $wt add .; git -C $wt commit -m "wip($($nextItem.id)): checkpoint interim work before escalation" -q 2>$null; Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel -Retries $retries -Reason "ai_review_rework_cap"
            } else {
                Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -ModelUsed $runModel -Retries $retries -Reason "gate_retry"
                Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] AI REVIEWER -> REWORK REQUIRED on $($nextItem.id) (queued retry $retries) ===" -ForegroundColor Yellow
            }
            continue
        }
        if ($baseBranch -like "epic/*") {
            Remove-Item "backlog/queue.json.bak" -Force -ErrorAction SilentlyContinue; git add backlog/queue.json; git commit -m "chore(queue): checkpoint before epic merge" -q 2>$null; git checkout $baseBranch -q
            git merge $nextItem.branch --no-ff -m "Merge $($nextItem.id) into $baseBranch (AI Reviewer: PASS)"
            $epicMergeOk = ($LASTEXITCODE -eq 0)
            if (-not $epicMergeOk) { git merge --abort 2>$null }
            git checkout master -q
            if (-not $epicMergeOk) {
                Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel -Reason "epic_merge_conflict"
                continue
            }
            git worktree remove $wt --force 2>$null
            if (Test-Path $wt) { Remove-Item $wt -Recurse -Force -ErrorAction SilentlyContinue }
            git worktree prune
            git branch -D $nextItem.branch 2>$null
            .\scripts\cleanup-merged.ps1
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "merged" -ModelUsed $runModel -Reason "auto_merged_to_epic"
            git add backlog/queue.json; git commit -m "chore(queue): mark $($nextItem.id) merged into $baseBranch" -q 2>$null
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] AUTO-MERGED: $($nextItem.id) -> $baseBranch (AI Reviewer: PASS) ===" -ForegroundColor Green
        } else {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $runModel -Reason "verified"
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) -> READY FOR REVIEW (AI Reviewer: PASS) ===" -ForegroundColor Green
        }
    } else {
        $retries = if ($hasRetries) { [int]$nextItem.retries + 1 } else { 1 }
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel -Retries $retries -Reason "gate_failed"
        } else {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -ModelUsed $runModel -Retries $retries -Reason "gate_retry"
        }
    }
    Start-Sleep -Seconds 10
}




































































