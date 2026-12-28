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
    $ptZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
    return [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $ptZone).ToString("yyyy-MM-dd")
}

function Get-QuotaState {
    $dayKey = Get-PacificDayKey
    if (Test-Path $quotaPath) {
        $state = Get-Content $quotaPath -Raw | ConvertFrom-Json
        if ($state.dayKey -eq $dayKey) { return $state }
    }
    $fresh = [PSCustomObject]@{ dayKey = $dayKey; azureSpendGbp = 0.0; counts = [PSCustomObject]@{} }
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
        $prev = if ($state.counts.PSObject.Properties[$Model]) { [int]$state.counts.$Model } else { 0 }
        $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue ($prev + $EstimatedTurns) -Force
        if ($Model -like "azure/*") {
            $txt = if ($LogPath) { Get-Content $LogPath -Raw -ErrorAction SilentlyContinue } else { "" }
            $inTok = if ($txt -match 'input[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $EstimatedTurns * 8500 }
            $outTok = if ($txt -match 'output[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $EstimatedTurns * 600 }
            $costGbp = [Math]::Round((($inTok / 1000000.0) * 0.32) + (($outTok / 1000000.0) * 1.28), 4)
            $prevGbp = if ($state.PSObject.Properties["azureSpendGbp"]) { [double]$state.azureSpendGbp } else { 0.0 }
            $newGbp = [Math]::Round($prevGbp + $costGbp, 4)
            $state | Add-Member -NotePropertyName "azureSpendGbp" -NotePropertyValue $newGbp -Force
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Azure est. cost: GBP $costGbp | Cumulative: GBP $newGbp" -ForegroundColor Cyan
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
        $used = if ($state.counts.PSObject.Properties[$m]) { [int]$state.counts.$m } else { 0 }
        $cap = if ($m -like "azure/*") { 2000 } else { [int]$Config.dailyCapPerModel }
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
        $item = $cfg.items | Where-Object { $_.status -eq "pending" } | Sort-Object priority | Select-Object -First 1
        if (-not $item) { return $null }
        foreach ($i in $cfg.items) { if ($i.id -eq $item.id) { $i.status = "in_progress" } }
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
                if ($ModelUsed) { $i | Add-Member -NotePropertyName "lastModel" -NotePropertyValue $ModelUsed -Force }
            }
        }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8

        $lines = @(
            "# Live Daemon Brief — $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n",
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
    param([string]$Id, [string]$WtPath, [string]$ReviewPackPath)
    if (-not (Test-Path $ReviewPackPath)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing review pack" -ForegroundColor Red
        return $false
    }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)|Assumed pass") {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Placeholder or [BLOCKER] in review pack" -ForegroundColor Red
        return $false
    }
    $badUtf8 = Get-ChildItem "$WtPath\src" -Recurse -Include *.ts,*.html,*.cs | Select-String -Pattern "â€”|Â©|Ã |Ã¹|Ã¡" -ErrorAction SilentlyContinue
    if ($badUtf8) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] UTF-8 mojibake in $($badUtf8[0].Path)" -ForegroundColor Red
        return $false
    }
    if (-not (Test-Path "$WtPath\specs\reviews\assets\$Id-after.png")) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing $Id-after.png" -ForegroundColor Red
        return $false
    }
    if (-not (Get-ChildItem "$WtPath\specs\reviews\videos\*.webm" -ErrorAction SilentlyContinue)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing .webm video" -ForegroundColor Red
        return $false
    }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet build failed" -ForegroundColor Red; return $false }
        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet test failed" -ForegroundColor Red; return $false }
        npm --prefix "$WtPath\src\client" run lint --silent | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] lint failed" -ForegroundColor Red; return $false }
        npm --prefix "$WtPath\src\client" run build --silent | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] ng build failed" -ForegroundColor Red; return $false }

        $idLower = $Id.ToLower()
        $specFiles = Get-ChildItem "$WtPath\src\client\e2e\*$idLower*.spec.ts" -ErrorAction SilentlyContinue
        if (-not $specFiles) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing *$idLower*.spec.ts" -ForegroundColor Red
            return $false
        }
        $relSpecs = $specFiles | ForEach-Object { "e2e/$($_.Name)" }
        npm --prefix "$WtPath\src\client" exec -- playwright test @relSpecs
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Story Playwright spec failed" -ForegroundColor Red
            return $false
        }
        return $true
    } finally { Pop-Location }
}

Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Continuous Priority Worker Started (Ctrl+C to stop) ===" -ForegroundColor Green
while ($true) {
    if ((Get-Item $ScriptPath).LastWriteTimeUtc -ne $InitialScriptWriteTime) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] run-daemon.ps1 updated on disk — auto-reloading..." -ForegroundColor Yellow
        & $ScriptPath
        exit
    }

    $claim = Claim-NextPendingStory
    if (-not $claim) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle (no 'pending' items). Polling again in 30s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 30
        continue
    }

    $config = $claim.Config
    $nextItem = $claim.Item
    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending"
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] All model quotas exhausted — sleeping 5m..." -ForegroundColor Yellow
        Start-Sleep -Seconds 300
        continue
    }

    $attempt = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
    $runModel = if ($attempt -ge 2 -and $config.escalationModel) { $config.escalationModel } else { $model }
    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    $idLower = $nextItem.id.ToLower()

    if (-not (Test-Path $wt)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Creating clean worktree $wt on $($nextItem.branch)..." -ForegroundColor DarkCyan
        git worktree add -b $nextItem.branch $wt master | Out-Null
        if ((Test-Path "$wt\src\client\package.json") -and -not (Test-Path "$wt\src\client\node_modules")) {
            npm --prefix "$wt\src\client" ci --prefer-offline --no-audit --silent | Out-Null
        }
    } else {
        git -C $wt merge --abort 2>$null
        git -C $wt reset -q HEAD -- specs/reviews/assets/ specs/reviews/videos/ 2>$null
        git -C $wt checkout -- specs/reviews/assets/ 2>$null
        Get-ChildItem "$wt\specs\reviews\assets\*.png" -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike "$($nextItem.id)-*" } | Remove-Item -Force -ErrorAction SilentlyContinue
        Remove-Item "$wt\specs\reviews\videos\*" -Force -ErrorAction SilentlyContinue
        if (git -C $wt status --porcelain specs/reviews/) {
            git -C $wt add specs/reviews/
            git -C $wt commit -m "chore(hygiene): clean stale review assets before merge" -q 2>$null
        }
        git -C $wt merge master --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            $uModel = if ($config.utilityModel) { $config.utilityModel } else { $runModel }
            opencode run -m $uModel --dir $wt "Resolve git merge conflicts with master cleanly, preserving master docs, standards, and backlog alongside this branch work, then commit." | Tee-Object -FilePath $log -Append
            Add-QuotaUsage -Model $uModel -EstimatedTurns 5
        }
    }

    Remove-Item "$wt\specs\reviews\videos\*" -Force -ErrorAction SilentlyContinue
    New-Item -ItemType Directory -Force -Path "$wt\specs\reviews\assets", "$wt\specs\reviews\videos" | Out-Null

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://localhost:$($nextItem.port)"

    $promptLines = @(
        "Complete $($nextItem.spec) ($($nextItem.id)) following AGENTS.md and .opencode/standards/*.md.",
        "Use DB $dbName.",
        "Write a story-specific Playwright spec src/client/e2e/$idLower-walkthrough.spec.ts with burned-in step captions (data-testid='e2e-caption', 800ms holds) showing all 3 outcomes.",
        "Capture specs/reviews/assets/$($nextItem.id)-before.png and $($nextItem.id)-after.png on the target UI state.",
        "Copy ONLY this story's .webm video to specs/reviews/videos/$idLower.webm.",
        "Run ONLY npx playwright test e2e/$idLower-walkthrough.spec.ts (do NOT run the entire E2E suite).",
        "Write specs/reviews/$($nextItem.id)-review-pack.md. Do NOT merge to master."
    )
    $agentPrompt = $promptLines -join " "

    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) (Attempt $attempt) on $runModel ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $runModel --dir $wt $agentPrompt 2>&1 | Tee-Object -FilePath $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "→|←|✱" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $runModel -EstimatedTurns $stepCount -LogPath $tmp

    if (Select-String -Path $tmp -Pattern "RequestsPerDay|generate_content_free_tier_requests|requests per day|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
        Mark-ModelExhaustedToday -Model $runModel -Cap ([int]$config.dailyCapPerModel)
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending"
        continue
    }

    if (Test-WorktreeGates -Id $nextItem.id -WtPath $wt -ReviewPackPath $reviewPack) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $runModel
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) PASSED ALL GATES -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) { if ($i.id -eq $nextItem.id) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force } }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $runModel
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) failed gates twice ===" -ForegroundColor Red
        } else {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "pending" -ModelUsed $runModel
        }
    }
    Start-Sleep -Seconds 10
}
