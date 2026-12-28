Set-Location "$PSScriptRoot\.."
Start-Service MSSQLSERVER -ErrorAction SilentlyContinue
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    $env:Path += ";C:\Program Files\nodejs;$env:APPDATA\npm"
}
New-Item -ItemType Directory -Force -Path "overnight-logs", "specs/reviews" | Out-Null

$ScriptPath = $PSCommandPath
$InitialScriptWriteTime = (Get-Item $ScriptPath).LastWriteTimeUtc
$queuePath = "backlog/queue.json"
$quotaPath = "overnight-logs/quota-state.json"

function Get-PacificDayKey {
    $pt = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
    return [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $pt).ToString("yyyy-MM-dd")
}

function Get-QuotaState {
    $dayKey = Get-PacificDayKey
    if (Test-Path $quotaPath) {
        $state = Get-Content $quotaPath -Raw | ConvertFrom-Json
        if ($state.dayKey -eq $dayKey) { return $state }
    }
    $fresh = [PSCustomObject]@{
        dayKey = $dayKey
        azureSpendGbp = 0.0
        counts = [PSCustomObject]@{}
    }
    $fresh | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    return $fresh
}

function Add-QuotaUsage {
    param([string]$Model, [int]$EstimatedTurns = 15, [string]$LogPath = "")
    $mtx = New-Object System.Threading.Mutex($false, "Global\GovTechQuotaMutex")
    $acq = $false
    try {
        $acq = $mtx.WaitOne(10000)
        $state = Get-QuotaState
        $hasProp = $state.counts.PSObject.Properties[$Model]
        $prev = if ($hasProp) { [int]$state.counts.$Model } else { 0 }
        $newVal = $prev + $EstimatedTurns
        $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue $newVal -Force
        if ($Model -like "azure*") {
            $txt = if ($LogPath) { Get-Content $LogPath -Raw -EA SilentlyContinue } else { "" }
            $inTok = if ($txt -match 'input[^\d]*([\d,]+)') {
                [double]($Matches[1] -replace ',','')
            } else { $EstimatedTurns * 8500 }
            $outTok = if ($txt -match 'output[^\d]*([\d,]+)') {
                [double]($Matches[1] -replace ',','')
            } else { $EstimatedTurns * 600 }
            $costGbp = [Math]::Round((($inTok / 1e6) * 1.60) + (($outTok / 1e6) * 6.40), 4)
            $hasGbp = $state.PSObject.Properties["azureSpendGbp"]
            $prevGbp = if ($hasGbp) { [double]$state.azureSpendGbp } else { 0.0 }
            $newGbp = [Math]::Round($prevGbp + $costGbp, 4)
            $state | Add-Member -NotePropertyName "azureSpendGbp" -NotePropertyValue $newGbp -Force
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Est. cost: GBP $costGbp | Total: GBP $newGbp"
        }
        $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

function Mark-ModelExhaustedToday {
    param([string]$Model, [int]$Cap)
    $state = Get-QuotaState
    $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue $Cap -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
}

function Get-AvailableModel {
    param($Config)
    $state = Get-QuotaState
    foreach ($m in $Config.models) {
        $hasProp = $state.counts.PSObject.Properties[$m]
        $used = if ($hasProp) { [int]$state.counts.$m } else { 0 }
        $cap = if ($m -like "azure*") { 2000 } else { [int]$Config.dailyCapPerModel }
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
        $pending = $cfg.items | Where-Object { $_.status -eq "pending" }
        $item = $pending | Sort-Object priority | Select-Object -First 1
        if (-not $item) { return $null }
        foreach ($i in $cfg.items) {
            if ($i.id -eq $item.id) { $i.status = "in_progress" }
        }
        $cfg | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        return [PSCustomObject]@{ Config = $cfg; Item = $item }
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

function Update-QueueItemStatus {
    param([string]$Id, [string]$NewStatus, [string]$ModelUsed = "")
    $mtx = New-Object System.Threading.Mutex($false, "Global\GovTechQueueMutex")
    $acq = $false
    try {
        $acq = $mtx.WaitOne(10000)
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) {
            if ($i.id -eq $Id) {
                $i.status = $NewStatus
                if ($ModelUsed) {
                    $i | Add-Member -NotePropertyName "lastModel" -NotePropertyValue $ModelUsed -Force
                }
            }
        }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8

        $lines = @(
            "# Live Daemon Brief ? $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n",
            "| Priority | Story | Branch | Model | Status |",
            "|---|---|---|---|---|"
        )
        foreach ($i in ($q.items | Sort-Object priority)) {
            $lines += "| P$($i.priority) | $($i.id) | ``$($i.branch)`` | ``$($i.lastModel)`` | **$($i.status)** |"
        }
        $lines | Set-Content -Path "specs/reviews/BATCH-BRIEF.md" -Encoding UTF8
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

function Test-WorktreeGates {
    param([string]$Id, [string]$WtPath, [string]$ReviewPackPath, [int]$ApiPort = 5194)
    if (-not (Test-Path $ReviewPackPath)) {
        Write-Host "[GATE FAIL] Missing review pack" -ForegroundColor Red
        return $false
    }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)|Assumed pass") {
        Write-Host "[GATE FAIL] Placeholder or [BLOCKER] in review pack" -ForegroundColor Red
        return $false
    }
    $srcFiles = Get-ChildItem "$WtPath\src" -Recurse -Include *.ts,*.html,*.cs
    $badUtf8 = $srcFiles | Select-String -Pattern "\u00e2\u20ac\u201d|\u00c2\u00a9|\u00c3\u0083" -EA SilentlyContinue
    if (-not (Select-String -Path "$WtPath\src\client\src\app\i18n.ts" -Pattern "appTitle:" -Quiet)) { Write-Host "[GATE FAIL] i18n.ts missing core keys (appTitle)" -ForegroundColor Red; return $false }
    if ($badUtf8) {
        Write-Host "[GATE FAIL] UTF-8 mojibake in $($badUtf8[0].Path)" -ForegroundColor Red
        return $false
    }
    $skippedTests = Get-ChildItem "$WtPath\src\client\e2e\*$($Id.ToLower())*.spec.ts" -EA SilentlyContinue | Select-String -Pattern "test\.skip\("
    if ($skippedTests) { Write-Host "[GATE FAIL] test.skip() found in E2E spec" -ForegroundColor Red; return $false }
    $allVids = Get-ChildItem "$WtPath\specs\reviews\videos" -Recurse -Filter *.webm -EA SilentlyContinue; if (-not $allVids) { Write-Host "[GATE FAIL] Missing .webm video" -ForegroundColor Red; return $false }
    $idLowerVid = "$WtPath\specs\reviews\videos\$($Id.ToLower()).webm"
    if (-not (Test-Path $idLowerVid)) { $best = $allVids | Sort-Object Length -Descending | Select-Object -First 1; Copy-Item $best.FullName $idLowerVid -Force }; $hdr = [System.IO.File]::ReadAllBytes($idLowerVid)[0..3]; if ($hdr[0] -ne 0x1A -or $hdr[1] -ne 0x45 -or $hdr[2] -ne 0xDF -or $hdr[3] -ne 0xA3) { Write-Host "[GATE FAIL] Invalid WebM header on $idLowerVid" -ForegroundColor Red; return $false }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[GATE FAIL] dotnet build" -ForegroundColor Red; return $false }
        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[GATE FAIL] dotnet test" -ForegroundColor Red; return $false }
        npm --prefix "$WtPath\src\client" run lint --silent | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[GATE FAIL] lint" -ForegroundColor Red; return $false }
        npm --prefix "$WtPath\src\client" run build --silent | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[GATE FAIL] ng build" -ForegroundColor Red; return $false }

        $idLower = $Id.ToLower()
        $wtSpec = "$WtPath\src\client\e2e\$idLower-walkthrough.spec.ts"; $specFiles = if (Test-Path $wtSpec) { @(Get-Item $wtSpec) } else { Get-ChildItem "$WtPath\src\client\e2e\*$idLower*.spec.ts" -EA SilentlyContinue }
        if (-not $specFiles) {
            Write-Host "[GATE FAIL] Missing *$idLower*.spec.ts" -ForegroundColor Red
            return $false
        }
        $apiProc = Start-Process -FilePath "dotnet" -ArgumentList "run --no-build --project `"$WtPath\src\Pricing.Api\Pricing.Api.csproj`" --urls http://127.0.0.1:$ApiPort" -PassThru -WindowStyle Hidden; Start-Sleep -Seconds 5; $relSpecs = $specFiles | ForEach-Object { "e2e/$($_.Name)" }
        npm --prefix "$WtPath\src\client" run test:e2e -- @relSpecs --project=feature-walkthrough --output=../../specs/reviews/videos
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[GATE FAIL] Playwright spec failed" -ForegroundColor Red
            return $false
        }
        return $true
    } finally { if ($apiProc -and -not $apiProc.HasExited) { Stop-Process -Id $apiProc.Id -Force -EA SilentlyContinue }; Pop-Location }
}

Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Continuous Priority Worker Started ===" -ForegroundColor Green
$storiesProcessed = 0; while ($storiesProcessed -lt 3) { if ((Get-QuotaState).azureSpendGbp -ge 10.0) { Write-Host "[STOP] Azure spend cap GBP 5.00 reached" -ForegroundColor Yellow; break };
    if ((Get-Item $ScriptPath).LastWriteTimeUtc -ne $InitialScriptWriteTime) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] run-daemon.ps1 updated ? reloading..." -ForegroundColor Yellow
        & $ScriptPath
        exit
    }

    $claim = Claim-NextPendingStory
    if (-not $claim) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle. Polling in 30s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 30
        continue
    }

    $config = $claim.Config
    $nextItem = $claim.Item
    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending"
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Quotas exhausted ? sleeping 5m..." -ForegroundColor Yellow
        Start-Sleep -Seconds 300
        continue
    }

    $storiesProcessed++;
    $hasRetries = $nextItem.PSObject.Properties["retries"]
    $attempt = if ($hasRetries) { [int]$nextItem.retries + 1 } else { 1 }
    $runModel = if ($attempt -ge 2 -and $config.escalationModel) { $config.escalationModel } else { $model }
    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    $idLower = $nextItem.id.ToLower()

    if (-not (Test-Path $wt)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Creating worktree $wt..." -ForegroundColor DarkCyan
        git worktree add -b $nextItem.branch $wt master | Out-Null
        if ((Test-Path "$wt\src\client\package.json") -and -not (Test-Path "$wt\src\client\node_modules")) {
            npm --prefix "$wt\src\client" ci --prefer-offline --no-audit --silent | Out-Null
        }
    } else {
        git -C $wt merge --abort 2>$null
        git -C $wt reset -q HEAD -- specs/reviews/assets/ specs/reviews/videos/ 2>$null
        git -C $wt checkout -- specs/reviews/assets/ 2>$null
        $oldPngs = Get-ChildItem "$wt\specs\reviews\assets\*.png" -ErrorAction SilentlyContinue
        $oldPngs | Where-Object { $_.Name -notlike "$($nextItem.id)-*" } | Remove-Item -Force -EA SilentlyContinue
        Remove-Item "$wt\specs\reviews\videos\*" -Recurse -Force -ErrorAction SilentlyContinue
        if (git -C $wt status --porcelain specs/reviews/) {
            git -C $wt add specs/reviews/
            git -C $wt commit -m "chore(hygiene): clean stale review assets" -q 2>$null
        }
        git -C $wt merge master --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            $uModel = if ($config.utilityModel) { $config.utilityModel } else { $runModel }
            $mPrompt = "Resolve git merge conflicts with master cleanly, keeping master docs/standards/backlog and branch work, then commit."
            opencode run -m $uModel --dir $wt $mPrompt | Tee-Object -FilePath $log -Append
            Add-QuotaUsage -Model $uModel -EstimatedTurns 5
        }
    }

    Remove-Item "$wt\specs\reviews\videos\*" -Recurse -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force -Path "$wt\specs\reviews\assets", "$wt\specs\reviews\videos" | Out-Null

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://127.0.0.1:$($nextItem.port)"; $env:API_PORT = [string]$nextItem.port; $env:E2E_PORT = [string](4200 + ([int]$nextItem.port - 5000))

    $p1 = "Complete $($nextItem.spec) ($($nextItem.id)) per AGENTS.md and .opencode/standards/*.md. Use DB $dbName."
    $p2 = "Write src/client/e2e/" + $idLower + "-walkthrough.spec.ts with burned-in captions covering all 3 outcomes."
    $p3 = "Use 2500ms caption holds and hit the live .NET API for Valid and Empty outcomes (mock only 403/500 errors)."
    $p4 = "Run ONLY npm --prefix src/client run test:e2e -- e2e/" + $idLower + "-walkthrough.spec.ts --project=feature-walkthrough --output=../../specs/reviews/videos and copy video.webm to specs/reviews/videos/" + $idLower + ".webm."
    $p5 = "Write specs/reviews/" + $nextItem.id + "-review-pack.md. Do NOT merge to master."
    $agentPrompt = "$p1 $p2 $p3 $p4 $p5"

    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) (Attempt $attempt) on $runModel ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $runModel --dir $wt $agentPrompt 2>&1 | Tee-Object -FilePath $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "\u2192|\u2190|\u2731" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $runModel -EstimatedTurns $stepCount -LogPath $tmp

    if (Select-String -Path $tmp -Pattern "RequestsPerDay|generate_content_free_tier_requests|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
        Mark-ModelExhaustedToday -Model $runModel -Cap ([int]$config.dailyCapPerModel)
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending"
        continue
    }

    if (Test-WorktreeGates -Id $nextItem.id -WtPath $wt -ReviewPackPath $reviewPack -ApiPort ([int]$nextItem.port)) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $runModel
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($hasRetries) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) {
            if ($i.id -eq $nextItem.id) {
                $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force
            }
        }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) ===" -ForegroundColor Red
        } else {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -ModelUsed $runModel
        }
    }
    Start-Sleep -Seconds 10
}
























