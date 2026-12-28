$ScriptPath = $PSCommandPath
$InitialScriptWriteTime = (Get-Item $ScriptPath).LastWriteTimeUtc
Set-Location "$PSScriptRoot\.."
Start-Service MSSQLSERVER -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path "overnight-logs", "specs/reviews" | Out-Null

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
    $fresh = [PSCustomObject]@{ dayKey = $dayKey; counts = [PSCustomObject]@{} }
    $fresh | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    return $fresh
}

function Add-AzureSpendEstimate {
    param([string]$LogPath, [int]$Turns)
    $txt = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    $inTok = if ($txt -match 'input[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 8500 }
    $outTok = if ($txt -match 'output[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 600 }
    # gpt-4.1-mini UK South: ~function Add-QuotaUsage {.40/1M in (~£0.32), ~function Add-QuotaUsage {.60/1M out (~£1.28)
    $costGbp = [Math]::Round((($inTok / 1000000.0) * 0.32) + (($outTok / 1000000.0) * 1.28), 4)
    $state = Get-QuotaState
    $prevGbp = if ($state.PSObject.Properties["azureSpendGbp"]) { [double]$state.azureSpendGbp } else { 0.0 }
    $newGbp = [Math]::Round($prevGbp + $costGbp, 4)
    $state | Add-Member -NotePropertyName "azureSpendGbp" -NotePropertyValue $newGbp -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Azure gpt-4.1-mini est. run cost: £$costGbp | Today's cumulative est. spend: £$newGbp" -ForegroundColor Cyan
}
function Add-QuotaUsage {
    param([string]$Model, [int]$EstimatedTurns = 15)
    $state = Get-QuotaState
    $prev = if ($state.counts.PSObject.Properties[$Model]) { [int]$state.counts.$Model } else { 0 }
    $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue ($prev + $EstimatedTurns) -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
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
        if ($used -lt [int]$Config.dailyCapPerModel) {
            return $m
        }
    }
    return $null
}

$script:NextApiResetUtc = $null

function Update-NextApiResetFromLog {
    param([string]$LogPath)
    $text = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    if ($text -match 'Please retry in (?:(?<h>\d+)h)?(?:(?<m>\d+)m)?(?<s>[\d\.]+)s') {
        $h = if ($Matches['h']) { [int]$Matches['h'] } else { 0 }
        $m = if ($Matches['m']) { [int]$Matches['m'] } else { 0 }
        $s = [Math]::Ceiling([double]$Matches['s']) + 60
        $candidate = [DateTime]::UtcNow.AddHours($h).AddMinutes($m).AddSeconds($s)
        if (-not $script:NextApiResetUtc -or $candidate -lt $script:NextApiResetUtc) {
            $script:NextApiResetUtc = $candidate
        }
    }
}

function Wait-UntilPacificReset {
    if ($script:NextApiResetUtc -and $script:NextApiResetUtc -gt [DateTime]::UtcNow) {
        $nextResetUtc = $script:NextApiResetUtc
        $reason = "API 'Please retry in' timestamp (+60s buffer)"
    } else {
        $ptZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
        $nowPt = [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $ptZone)
        $nextResetUtc = [System.TimeZoneInfo]::ConvertTimeToUtc($nowPt.Date.AddDays(1).AddMinutes(2), $ptZone)
        $reason = "00:02 Pacific Time fallback"
    }
    $script:NextApiResetUtc = $null

    Write-Host "`n==========================================================================" -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] PAUSED ($reason)." -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Pending stories remain 'pending' and WILL resume automatically at $($nextResetUtc.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss')) local time." -ForegroundColor Cyan
    Write-Host "==========================================================================`n" -ForegroundColor Yellow

    while ([DateTime]::UtcNow -lt $nextResetUtc) {
        $rem = $nextResetUtc - [DateTime]::UtcNow
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Sleeping until reset ($([int]$rem.TotalHours)h $($rem.Minutes)m remaining)... Edit backlog/queue.json anytime." -ForegroundColor DarkGray
        Start-Sleep -Seconds ([Math]::Min(300, [Math]::Max(1, [int]$rem.TotalSeconds)))
    }
    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] QUOTA RESET REACHED! Resuming priority queue ===" -ForegroundColor Green
}

function Test-WorktreeGates {
    param([string]$WtPath, [string]$ReviewPackPath)
    if (-not (Test-Path $ReviewPackPath)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing review pack: $ReviewPackPath" -ForegroundColor Red
        return $false
    }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)") {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Review pack contains [BLOCKER] or placeholder" -ForegroundColor Red
        return $false
    }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet build --warnaserror failed" -ForegroundColor Red; return $false }

        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet test failed" -ForegroundColor Red; return $false }

        Push-Location "$WtPath\src\client"
        try {
            npm run lint --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] npm run lint failed" -ForegroundColor Red; return $false }

            npm run build --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] ng build failed" -ForegroundColor Red; return $false }
        } finally { Pop-Location }
        return $true
    } finally { Pop-Location }
}

function Claim-NextPendingStory {
    $mtx = New-Object System.Threading.Mutex($false, "Global\GovTechQueueMutex")
    $acquired = $false
    try {
        $acquired = $mtx.WaitOne(10000)
        if (-not $acquired) { return $null }
        $cfg = Get-Content $queuePath -Raw | ConvertFrom-Json
        $item = $cfg.items | Where-Object { $ScriptPath = $PSCommandPath
$InitialScriptWriteTime = (Get-Item $ScriptPath).LastWriteTimeUtc
Set-Location "$PSScriptRoot\.."
Start-Service MSSQLSERVER -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path "overnight-logs", "specs/reviews" | Out-Null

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
    $fresh = [PSCustomObject]@{ dayKey = $dayKey; counts = [PSCustomObject]@{} }
    $fresh | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    return $fresh
}

function Add-AzureSpendEstimate {
    param([string]$LogPath, [int]$Turns)
    $txt = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    $inTok = if ($txt -match 'input[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 8500 }
    $outTok = if ($txt -match 'output[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 600 }
    # gpt-4.1-mini UK South: ~function Add-QuotaUsage {.40/1M in (~£0.32), ~function Add-QuotaUsage {.60/1M out (~£1.28)
    $costGbp = [Math]::Round((($inTok / 1000000.0) * 0.32) + (($outTok / 1000000.0) * 1.28), 4)
    $state = Get-QuotaState
    $prevGbp = if ($state.PSObject.Properties["azureSpendGbp"]) { [double]$state.azureSpendGbp } else { 0.0 }
    $newGbp = [Math]::Round($prevGbp + $costGbp, 4)
    $state | Add-Member -NotePropertyName "azureSpendGbp" -NotePropertyValue $newGbp -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Azure gpt-4.1-mini est. run cost: £$costGbp | Today's cumulative est. spend: £$newGbp" -ForegroundColor Cyan
}
function Add-QuotaUsage {
    param([string]$Model, [int]$EstimatedTurns = 15)
    $state = Get-QuotaState
    $prev = if ($state.counts.PSObject.Properties[$Model]) { [int]$state.counts.$Model } else { 0 }
    $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue ($prev + $EstimatedTurns) -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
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
        if ($used -lt [int]$Config.dailyCapPerModel) {
            return $m
        }
    }
    return $null
}

$script:NextApiResetUtc = $null

function Update-NextApiResetFromLog {
    param([string]$LogPath)
    $text = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    if ($text -match 'Please retry in (?:(?<h>\d+)h)?(?:(?<m>\d+)m)?(?<s>[\d\.]+)s') {
        $h = if ($Matches['h']) { [int]$Matches['h'] } else { 0 }
        $m = if ($Matches['m']) { [int]$Matches['m'] } else { 0 }
        $s = [Math]::Ceiling([double]$Matches['s']) + 60
        $candidate = [DateTime]::UtcNow.AddHours($h).AddMinutes($m).AddSeconds($s)
        if (-not $script:NextApiResetUtc -or $candidate -lt $script:NextApiResetUtc) {
            $script:NextApiResetUtc = $candidate
        }
    }
}

function Wait-UntilPacificReset {
    if ($script:NextApiResetUtc -and $script:NextApiResetUtc -gt [DateTime]::UtcNow) {
        $nextResetUtc = $script:NextApiResetUtc
        $reason = "API 'Please retry in' timestamp (+60s buffer)"
    } else {
        $ptZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
        $nowPt = [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $ptZone)
        $nextResetUtc = [System.TimeZoneInfo]::ConvertTimeToUtc($nowPt.Date.AddDays(1).AddMinutes(2), $ptZone)
        $reason = "00:02 Pacific Time fallback"
    }
    $script:NextApiResetUtc = $null

    Write-Host "`n==========================================================================" -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] PAUSED ($reason)." -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Pending stories remain 'pending' and WILL resume automatically at $($nextResetUtc.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss')) local time." -ForegroundColor Cyan
    Write-Host "==========================================================================`n" -ForegroundColor Yellow

    while ([DateTime]::UtcNow -lt $nextResetUtc) {
        $rem = $nextResetUtc - [DateTime]::UtcNow
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Sleeping until reset ($([int]$rem.TotalHours)h $($rem.Minutes)m remaining)... Edit backlog/queue.json anytime." -ForegroundColor DarkGray
        Start-Sleep -Seconds ([Math]::Min(300, [Math]::Max(1, [int]$rem.TotalSeconds)))
    }
    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] QUOTA RESET REACHED! Resuming priority queue ===" -ForegroundColor Green
}

function Test-WorktreeGates {
    param([string]$WtPath, [string]$ReviewPackPath)
    if (-not (Test-Path $ReviewPackPath)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing review pack: $ReviewPackPath" -ForegroundColor Red
        return $false
    }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)") {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Review pack contains [BLOCKER] or placeholder" -ForegroundColor Red
        return $false
    }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet build --warnaserror failed" -ForegroundColor Red; return $false }

        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet test failed" -ForegroundColor Red; return $false }

        Push-Location "$WtPath\src\client"
        try {
            npm run lint --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] npm run lint failed" -ForegroundColor Red; return $false }

            npm run build --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] ng build failed" -ForegroundColor Red; return $false }
        } finally { Pop-Location }
        return $true
    } finally { Pop-Location }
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

    $lines = @("# Live Daemon Brief — $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n", "| Priority | Story | Branch | Model | Status |", "|---|---|---|---|---|")
    foreach ($i in ($q.items | Sort-Object priority)) {
        $lines += "| P$($i.priority) | $($i.id) | ``$($i.branch)`` | ``$($i.lastModel)`` | **$($i.status)** |"
    }
    $lines | Set-Content -Path "specs/reviews/BATCH-BRIEF.md" -Encoding UTF8
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Continuous Priority Daemon Started (Ctrl+C to stop) ===" -ForegroundColor Green
while ($true) {
    if ((Get-Item $ScriptPath).LastWriteTimeUtc -ne $InitialScriptWriteTime) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] scripts/run-daemon.ps1 updated on disk — auto-reloading fresh script..." -ForegroundColor Yellow
        & $ScriptPath
        exit
    }
    $claim = Claim-NextPendingStory
    $config = if ($claim) { $claim.Config } else { Get-Content $queuePath -Raw | ConvertFrom-Json }
    $nextItem = if ($claim) { $claim.Item } else { $null }

    if (-not $nextItem) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle (no 'pending' items in backlog/queue.json). Polling again in 60s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 60
        continue
    }

    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Update-QueueItemStatus -Id $nextItem.id -NewStatus 'pending'
        Wait-UntilPacificReset
        continue
    }

    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    if (-not (Test-Path $wt)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Creating isolated worktree $wt on $($nextItem.branch)..." -ForegroundColor DarkCyan
        git worktree add -b $nextItem.branch $wt master | Out-Null
        if ((Test-Path "$wt\src\client\package.json") -and -not (Test-Path "$wt\src\client\node_modules")) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Installing isolated client node_modules (offline cache)..." -ForegroundColor DarkGray
            npm --prefix "$wt\src\client" ci --prefer-offline --no-audit --silent | Out-Null
        }
    } else {
    git -C $wt merge --abort 2>$null
    git -C $wt reset -q HEAD -- specs/reviews/assets/ specs/reviews/videos/ 2>$null
    git -C $wt checkout -- specs/reviews/assets/ 2>$null
    Get-ChildItem "$wt\specs\reviews\assets\*.png" -ErrorAction SilentlyContinue | Where-Object { $ScriptPath = $PSCommandPath
$InitialScriptWriteTime = (Get-Item $ScriptPath).LastWriteTimeUtc
Set-Location "$PSScriptRoot\.."
Start-Service MSSQLSERVER -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path "overnight-logs", "specs/reviews" | Out-Null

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
    $fresh = [PSCustomObject]@{ dayKey = $dayKey; counts = [PSCustomObject]@{} }
    $fresh | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    return $fresh
}

function Add-AzureSpendEstimate {
    param([string]$LogPath, [int]$Turns)
    $txt = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    $inTok = if ($txt -match 'input[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 8500 }
    $outTok = if ($txt -match 'output[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 600 }
    # gpt-4.1-mini UK South: ~function Add-QuotaUsage {.40/1M in (~£0.32), ~function Add-QuotaUsage {.60/1M out (~£1.28)
    $costGbp = [Math]::Round((($inTok / 1000000.0) * 0.32) + (($outTok / 1000000.0) * 1.28), 4)
    $state = Get-QuotaState
    $prevGbp = if ($state.PSObject.Properties["azureSpendGbp"]) { [double]$state.azureSpendGbp } else { 0.0 }
    $newGbp = [Math]::Round($prevGbp + $costGbp, 4)
    $state | Add-Member -NotePropertyName "azureSpendGbp" -NotePropertyValue $newGbp -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Azure gpt-4.1-mini est. run cost: £$costGbp | Today's cumulative est. spend: £$newGbp" -ForegroundColor Cyan
}
function Add-QuotaUsage {
    param([string]$Model, [int]$EstimatedTurns = 15)
    $state = Get-QuotaState
    $prev = if ($state.counts.PSObject.Properties[$Model]) { [int]$state.counts.$Model } else { 0 }
    $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue ($prev + $EstimatedTurns) -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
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
        if ($used -lt [int]$Config.dailyCapPerModel) {
            return $m
        }
    }
    return $null
}

$script:NextApiResetUtc = $null

function Update-NextApiResetFromLog {
    param([string]$LogPath)
    $text = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    if ($text -match 'Please retry in (?:(?<h>\d+)h)?(?:(?<m>\d+)m)?(?<s>[\d\.]+)s') {
        $h = if ($Matches['h']) { [int]$Matches['h'] } else { 0 }
        $m = if ($Matches['m']) { [int]$Matches['m'] } else { 0 }
        $s = [Math]::Ceiling([double]$Matches['s']) + 60
        $candidate = [DateTime]::UtcNow.AddHours($h).AddMinutes($m).AddSeconds($s)
        if (-not $script:NextApiResetUtc -or $candidate -lt $script:NextApiResetUtc) {
            $script:NextApiResetUtc = $candidate
        }
    }
}

function Wait-UntilPacificReset {
    if ($script:NextApiResetUtc -and $script:NextApiResetUtc -gt [DateTime]::UtcNow) {
        $nextResetUtc = $script:NextApiResetUtc
        $reason = "API 'Please retry in' timestamp (+60s buffer)"
    } else {
        $ptZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
        $nowPt = [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $ptZone)
        $nextResetUtc = [System.TimeZoneInfo]::ConvertTimeToUtc($nowPt.Date.AddDays(1).AddMinutes(2), $ptZone)
        $reason = "00:02 Pacific Time fallback"
    }
    $script:NextApiResetUtc = $null

    Write-Host "`n==========================================================================" -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] PAUSED ($reason)." -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Pending stories remain 'pending' and WILL resume automatically at $($nextResetUtc.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss')) local time." -ForegroundColor Cyan
    Write-Host "==========================================================================`n" -ForegroundColor Yellow

    while ([DateTime]::UtcNow -lt $nextResetUtc) {
        $rem = $nextResetUtc - [DateTime]::UtcNow
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Sleeping until reset ($([int]$rem.TotalHours)h $($rem.Minutes)m remaining)... Edit backlog/queue.json anytime." -ForegroundColor DarkGray
        Start-Sleep -Seconds ([Math]::Min(300, [Math]::Max(1, [int]$rem.TotalSeconds)))
    }
    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] QUOTA RESET REACHED! Resuming priority queue ===" -ForegroundColor Green
}

function Test-WorktreeGates {
    param([string]$WtPath, [string]$ReviewPackPath)
    if (-not (Test-Path $ReviewPackPath)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing review pack: $ReviewPackPath" -ForegroundColor Red
        return $false
    }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)") {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Review pack contains [BLOCKER] or placeholder" -ForegroundColor Red
        return $false
    }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet build --warnaserror failed" -ForegroundColor Red; return $false }

        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet test failed" -ForegroundColor Red; return $false }

        Push-Location "$WtPath\src\client"
        try {
            npm run lint --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] npm run lint failed" -ForegroundColor Red; return $false }

            npm run build --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] ng build failed" -ForegroundColor Red; return $false }
        } finally { Pop-Location }
        return $true
    } finally { Pop-Location }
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

    $lines = @("# Live Daemon Brief — $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n", "| Priority | Story | Branch | Model | Status |", "|---|---|---|---|---|")
    foreach ($i in ($q.items | Sort-Object priority)) {
        $lines += "| P$($i.priority) | $($i.id) | ``$($i.branch)`` | ``$($i.lastModel)`` | **$($i.status)** |"
    }
    $lines | Set-Content -Path "specs/reviews/BATCH-BRIEF.md" -Encoding UTF8
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Continuous Priority Daemon Started (Ctrl+C to stop) ===" -ForegroundColor Green
while ($true) {
    if ((Get-Item $ScriptPath).LastWriteTimeUtc -ne $InitialScriptWriteTime) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] scripts/run-daemon.ps1 updated on disk — auto-reloading fresh script..." -ForegroundColor Yellow
        & $ScriptPath
        exit
    }
    $claim = Claim-NextPendingStory
    $config = if ($claim) { $claim.Config } else { Get-Content $queuePath -Raw | ConvertFrom-Json }
    $nextItem = if ($claim) { $claim.Item } else { $null }

    if (-not $nextItem) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle (no 'pending' items in backlog/queue.json). Polling again in 60s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 60
        continue
    }

    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Update-QueueItemStatus -Id $nextItem.id -NewStatus 'pending'
        Wait-UntilPacificReset
        continue
    }

    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    if (-not (Test-Path $wt)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Creating isolated worktree $wt on $($nextItem.branch)..." -ForegroundColor DarkCyan
        git worktree add -b $nextItem.branch $wt master | Out-Null
        if ((Test-Path "$wt\src\client\package.json") -and -not (Test-Path "$wt\src\client\node_modules")) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Installing isolated client node_modules (offline cache)..." -ForegroundColor DarkGray
            npm --prefix "$wt\src\client" ci --prefer-offline --no-audit --silent | Out-Null
        }
    } else {
        git -C $wt merge master --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Resolving merge conflict with master in $wt..." -ForegroundColor Yellow
            opencode run -m $model --dir $wt "Resolve git merge conflicts with master cleanly, preserving master's docs, standards, and backlog alongside this branch's work, then commit." | Tee-Object -FilePath $log -Append
            Add-QuotaUsage -Model $model -EstimatedTurns 5
        }
    }

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://localhost:$($nextItem.port)"

    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) on $model (DB: $dbName) ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $model --dir $wt "Complete backlog item $($nextItem.spec) (Azure DevOps $($nextItem.id)) in this worktree following AGENTS.md (including Hypothesis-Driven Debugging and 3-Outcome Behavioral Coverage) and .opencode/standards/*.md. Use ConnectionStrings:DefaultConnection ($dbName). Verify dotnet build --warnaserror, dotnet test, npm run lint, ng build, and npm run test:e2e pass 100%, and write specs/reviews/$($nextItem.id)-review-pack.md with verbatim git diff --stat master, test counts, and unchecked '- [ ]' boxes. Do NOT merge to master." 2>&1 | Tee-Object -FilePath $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "→|←|✱" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $model -EstimatedTurns $stepCount

    # 1. Quota / Rate-Limit Detection: NEVER increment failure retries on 429/quota!
    if (Select-String -Path $tmp -Pattern "429|RESOURCE_EXHAUSTED|RequestsPerDay|quota|rate limit|limit exceeded|high demand" -Quiet) {
        if (Select-String -Path $tmp -Pattern "RequestsPerDay|generate_content_free_tier_requests|requests per day|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
            Update-NextApiResetFromLog -LogPath $tmp
            Mark-ModelExhaustedToday -Model $model -Cap ([int]$config.dailyCapPerModel)
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $model daily RPD exhausted — rotating to next model (item $($nextItem.id) stays 'pending')." -ForegroundColor Yellow
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Temporary 429/TPM backoff on $model — waiting 60s before retrying $($nextItem.id)..." -ForegroundColor Yellow
            Start-Sleep -Seconds 60
        }
        continue
    }

    # 2. Hard PowerShell Build/Test Gate Verification
    if (Test-WorktreeGates -WtPath $wt -ReviewPackPath $reviewPack) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $model
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) PASSED ALL GATES -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) { if ($i.id -eq $nextItem.id) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force } }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $model
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) failed code/test gates twice ===" -ForegroundColor Red
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $($nextItem.id) incomplete on attempt $retries; retrying in 20s..." -ForegroundColor Yellow
        }
    }
    Start-Sleep -Seconds 20
}











.Name -notlike "$($nextItem.id)-*" } | Remove-Item -Force -ErrorAction SilentlyContinue
    Remove-Item "$wt\specs\reviews\videos\*" -Force -ErrorAction SilentlyContinue
    if (git -C $wt status --porcelain specs/reviews/) {
        git -C $wt add specs/reviews/
        git -C $wt commit -m "chore(hygiene): clean stale review assets before merge" -q 2>$null
    }
    git -C $wt merge master --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Resolving merge conflict with master in $wt..." -ForegroundColor Yellow
            opencode run -m $model --dir $wt "Resolve git merge conflicts with master cleanly, preserving master's docs, standards, and backlog alongside this branch's work, then commit." | Tee-Object -FilePath $log -Append
            Add-QuotaUsage -Model $model -EstimatedTurns 5
        }
    }

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://localhost:$($nextItem.port)"

    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) on $model (DB: $dbName) ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $model --dir $wt "Complete backlog item $($nextItem.spec) (Azure DevOps $($nextItem.id)) in this worktree following AGENTS.md (including Hypothesis-Driven Debugging and 3-Outcome Behavioral Coverage) and .opencode/standards/*.md. Use ConnectionStrings:DefaultConnection ($dbName). Verify dotnet build --warnaserror, dotnet test, npm run lint, ng build, and npm run test:e2e pass 100%, and write specs/reviews/$($nextItem.id)-review-pack.md with verbatim git diff --stat master, test counts, and unchecked '- [ ]' boxes. Do NOT merge to master." 2>&1 | Tee-Object -FilePath $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "→|←|✱" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $model -EstimatedTurns $stepCount

    # 1. Quota / Rate-Limit Detection: NEVER increment failure retries on 429/quota!
    if (Select-String -Path $tmp -Pattern "429|RESOURCE_EXHAUSTED|RequestsPerDay|quota|rate limit|limit exceeded|high demand" -Quiet) {
        if (Select-String -Path $tmp -Pattern "RequestsPerDay|generate_content_free_tier_requests|requests per day|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
            Update-NextApiResetFromLog -LogPath $tmp
            Mark-ModelExhaustedToday -Model $model -Cap ([int]$config.dailyCapPerModel)
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $model daily RPD exhausted — rotating to next model (item $($nextItem.id) stays 'pending')." -ForegroundColor Yellow
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Temporary 429/TPM backoff on $model — waiting 60s before retrying $($nextItem.id)..." -ForegroundColor Yellow
            Start-Sleep -Seconds 60
        }
        continue
    }

    # 2. Hard PowerShell Build/Test Gate Verification
    if (Test-WorktreeGates -WtPath $wt -ReviewPackPath $reviewPack) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $model
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) PASSED ALL GATES -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) { if ($i.id -eq $nextItem.id) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force } }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $model
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) failed code/test gates twice ===" -ForegroundColor Red
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $($nextItem.id) incomplete on attempt $retries; retrying in 20s..." -ForegroundColor Yellow
        }
    }
    Start-Sleep -Seconds 20
}












.status -eq "pending" } | Sort-Object priority | Select-Object -First 1
        if (-not $item) { return $null }
        foreach ($i in $cfg.items) { if ($i.id -eq $item.id) { $i.status = "in_progress" } }
        $cfg | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        return [PSCustomObject]@{ Config = $cfg; Item = $item }
    } finally {
        if ($acquired) { $mtx.ReleaseMutex() }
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

    $lines = @("# Live Daemon Brief — $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n", "| Priority | Story | Branch | Model | Status |", "|---|---|---|---|---|")
    foreach ($i in ($q.items | Sort-Object priority)) {
        $lines += "| P$($i.priority) | $($i.id) | ``$($i.branch)`` | ``$($i.lastModel)`` | **$($i.status)** |"
    }
    $lines | Set-Content -Path "specs/reviews/BATCH-BRIEF.md" -Encoding UTF8
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Continuous Priority Daemon Started (Ctrl+C to stop) ===" -ForegroundColor Green
while ($true) {
    if ((Get-Item $ScriptPath).LastWriteTimeUtc -ne $InitialScriptWriteTime) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] scripts/run-daemon.ps1 updated on disk — auto-reloading fresh script..." -ForegroundColor Yellow
        & $ScriptPath
        exit
    }
    $claim = Claim-NextPendingStory
    $config = if ($claim) { $claim.Config } else { Get-Content $queuePath -Raw | ConvertFrom-Json }
    $nextItem = if ($claim) { $claim.Item } else { $null }

    if (-not $nextItem) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle (no 'pending' items in backlog/queue.json). Polling again in 60s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 60
        continue
    }

    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Update-QueueItemStatus -Id $nextItem.id -NewStatus 'pending'
        Wait-UntilPacificReset
        continue
    }

    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    if (-not (Test-Path $wt)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Creating isolated worktree $wt on $($nextItem.branch)..." -ForegroundColor DarkCyan
        git worktree add -b $nextItem.branch $wt master | Out-Null
        if ((Test-Path "$wt\src\client\package.json") -and -not (Test-Path "$wt\src\client\node_modules")) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Installing isolated client node_modules (offline cache)..." -ForegroundColor DarkGray
            npm --prefix "$wt\src\client" ci --prefer-offline --no-audit --silent | Out-Null
        }
    } else {
    git -C $wt merge --abort 2>$null
    git -C $wt reset -q HEAD -- specs/reviews/assets/ specs/reviews/videos/ 2>$null
    git -C $wt checkout -- specs/reviews/assets/ 2>$null
    Get-ChildItem "$wt\specs\reviews\assets\*.png" -ErrorAction SilentlyContinue | Where-Object { $ScriptPath = $PSCommandPath
$InitialScriptWriteTime = (Get-Item $ScriptPath).LastWriteTimeUtc
Set-Location "$PSScriptRoot\.."
Start-Service MSSQLSERVER -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path "overnight-logs", "specs/reviews" | Out-Null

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
    $fresh = [PSCustomObject]@{ dayKey = $dayKey; counts = [PSCustomObject]@{} }
    $fresh | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    return $fresh
}

function Add-AzureSpendEstimate {
    param([string]$LogPath, [int]$Turns)
    $txt = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    $inTok = if ($txt -match 'input[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 8500 }
    $outTok = if ($txt -match 'output[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 600 }
    # gpt-4.1-mini UK South: ~function Add-QuotaUsage {.40/1M in (~£0.32), ~function Add-QuotaUsage {.60/1M out (~£1.28)
    $costGbp = [Math]::Round((($inTok / 1000000.0) * 0.32) + (($outTok / 1000000.0) * 1.28), 4)
    $state = Get-QuotaState
    $prevGbp = if ($state.PSObject.Properties["azureSpendGbp"]) { [double]$state.azureSpendGbp } else { 0.0 }
    $newGbp = [Math]::Round($prevGbp + $costGbp, 4)
    $state | Add-Member -NotePropertyName "azureSpendGbp" -NotePropertyValue $newGbp -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Azure gpt-4.1-mini est. run cost: £$costGbp | Today's cumulative est. spend: £$newGbp" -ForegroundColor Cyan
}
function Add-QuotaUsage {
    param([string]$Model, [int]$EstimatedTurns = 15)
    $state = Get-QuotaState
    $prev = if ($state.counts.PSObject.Properties[$Model]) { [int]$state.counts.$Model } else { 0 }
    $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue ($prev + $EstimatedTurns) -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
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
        if ($used -lt [int]$Config.dailyCapPerModel) {
            return $m
        }
    }
    return $null
}

$script:NextApiResetUtc = $null

function Update-NextApiResetFromLog {
    param([string]$LogPath)
    $text = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    if ($text -match 'Please retry in (?:(?<h>\d+)h)?(?:(?<m>\d+)m)?(?<s>[\d\.]+)s') {
        $h = if ($Matches['h']) { [int]$Matches['h'] } else { 0 }
        $m = if ($Matches['m']) { [int]$Matches['m'] } else { 0 }
        $s = [Math]::Ceiling([double]$Matches['s']) + 60
        $candidate = [DateTime]::UtcNow.AddHours($h).AddMinutes($m).AddSeconds($s)
        if (-not $script:NextApiResetUtc -or $candidate -lt $script:NextApiResetUtc) {
            $script:NextApiResetUtc = $candidate
        }
    }
}

function Wait-UntilPacificReset {
    if ($script:NextApiResetUtc -and $script:NextApiResetUtc -gt [DateTime]::UtcNow) {
        $nextResetUtc = $script:NextApiResetUtc
        $reason = "API 'Please retry in' timestamp (+60s buffer)"
    } else {
        $ptZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
        $nowPt = [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $ptZone)
        $nextResetUtc = [System.TimeZoneInfo]::ConvertTimeToUtc($nowPt.Date.AddDays(1).AddMinutes(2), $ptZone)
        $reason = "00:02 Pacific Time fallback"
    }
    $script:NextApiResetUtc = $null

    Write-Host "`n==========================================================================" -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] PAUSED ($reason)." -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Pending stories remain 'pending' and WILL resume automatically at $($nextResetUtc.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss')) local time." -ForegroundColor Cyan
    Write-Host "==========================================================================`n" -ForegroundColor Yellow

    while ([DateTime]::UtcNow -lt $nextResetUtc) {
        $rem = $nextResetUtc - [DateTime]::UtcNow
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Sleeping until reset ($([int]$rem.TotalHours)h $($rem.Minutes)m remaining)... Edit backlog/queue.json anytime." -ForegroundColor DarkGray
        Start-Sleep -Seconds ([Math]::Min(300, [Math]::Max(1, [int]$rem.TotalSeconds)))
    }
    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] QUOTA RESET REACHED! Resuming priority queue ===" -ForegroundColor Green
}

function Test-WorktreeGates {
    param([string]$WtPath, [string]$ReviewPackPath)
    if (-not (Test-Path $ReviewPackPath)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing review pack: $ReviewPackPath" -ForegroundColor Red
        return $false
    }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)") {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Review pack contains [BLOCKER] or placeholder" -ForegroundColor Red
        return $false
    }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet build --warnaserror failed" -ForegroundColor Red; return $false }

        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet test failed" -ForegroundColor Red; return $false }

        Push-Location "$WtPath\src\client"
        try {
            npm run lint --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] npm run lint failed" -ForegroundColor Red; return $false }

            npm run build --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] ng build failed" -ForegroundColor Red; return $false }
        } finally { Pop-Location }
        return $true
    } finally { Pop-Location }
}

function Claim-NextPendingStory {
    $mtx = New-Object System.Threading.Mutex($false, "Global\GovTechQueueMutex")
    $acquired = $false
    try {
        $acquired = $mtx.WaitOne(10000)
        if (-not $acquired) { return $null }
        $cfg = Get-Content $queuePath -Raw | ConvertFrom-Json
        $item = $cfg.items | Where-Object { $ScriptPath = $PSCommandPath
$InitialScriptWriteTime = (Get-Item $ScriptPath).LastWriteTimeUtc
Set-Location "$PSScriptRoot\.."
Start-Service MSSQLSERVER -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path "overnight-logs", "specs/reviews" | Out-Null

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
    $fresh = [PSCustomObject]@{ dayKey = $dayKey; counts = [PSCustomObject]@{} }
    $fresh | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    return $fresh
}

function Add-AzureSpendEstimate {
    param([string]$LogPath, [int]$Turns)
    $txt = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    $inTok = if ($txt -match 'input[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 8500 }
    $outTok = if ($txt -match 'output[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 600 }
    # gpt-4.1-mini UK South: ~function Add-QuotaUsage {.40/1M in (~£0.32), ~function Add-QuotaUsage {.60/1M out (~£1.28)
    $costGbp = [Math]::Round((($inTok / 1000000.0) * 0.32) + (($outTok / 1000000.0) * 1.28), 4)
    $state = Get-QuotaState
    $prevGbp = if ($state.PSObject.Properties["azureSpendGbp"]) { [double]$state.azureSpendGbp } else { 0.0 }
    $newGbp = [Math]::Round($prevGbp + $costGbp, 4)
    $state | Add-Member -NotePropertyName "azureSpendGbp" -NotePropertyValue $newGbp -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Azure gpt-4.1-mini est. run cost: £$costGbp | Today's cumulative est. spend: £$newGbp" -ForegroundColor Cyan
}
function Add-QuotaUsage {
    param([string]$Model, [int]$EstimatedTurns = 15)
    $state = Get-QuotaState
    $prev = if ($state.counts.PSObject.Properties[$Model]) { [int]$state.counts.$Model } else { 0 }
    $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue ($prev + $EstimatedTurns) -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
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
        if ($used -lt [int]$Config.dailyCapPerModel) {
            return $m
        }
    }
    return $null
}

$script:NextApiResetUtc = $null

function Update-NextApiResetFromLog {
    param([string]$LogPath)
    $text = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    if ($text -match 'Please retry in (?:(?<h>\d+)h)?(?:(?<m>\d+)m)?(?<s>[\d\.]+)s') {
        $h = if ($Matches['h']) { [int]$Matches['h'] } else { 0 }
        $m = if ($Matches['m']) { [int]$Matches['m'] } else { 0 }
        $s = [Math]::Ceiling([double]$Matches['s']) + 60
        $candidate = [DateTime]::UtcNow.AddHours($h).AddMinutes($m).AddSeconds($s)
        if (-not $script:NextApiResetUtc -or $candidate -lt $script:NextApiResetUtc) {
            $script:NextApiResetUtc = $candidate
        }
    }
}

function Wait-UntilPacificReset {
    if ($script:NextApiResetUtc -and $script:NextApiResetUtc -gt [DateTime]::UtcNow) {
        $nextResetUtc = $script:NextApiResetUtc
        $reason = "API 'Please retry in' timestamp (+60s buffer)"
    } else {
        $ptZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
        $nowPt = [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $ptZone)
        $nextResetUtc = [System.TimeZoneInfo]::ConvertTimeToUtc($nowPt.Date.AddDays(1).AddMinutes(2), $ptZone)
        $reason = "00:02 Pacific Time fallback"
    }
    $script:NextApiResetUtc = $null

    Write-Host "`n==========================================================================" -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] PAUSED ($reason)." -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Pending stories remain 'pending' and WILL resume automatically at $($nextResetUtc.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss')) local time." -ForegroundColor Cyan
    Write-Host "==========================================================================`n" -ForegroundColor Yellow

    while ([DateTime]::UtcNow -lt $nextResetUtc) {
        $rem = $nextResetUtc - [DateTime]::UtcNow
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Sleeping until reset ($([int]$rem.TotalHours)h $($rem.Minutes)m remaining)... Edit backlog/queue.json anytime." -ForegroundColor DarkGray
        Start-Sleep -Seconds ([Math]::Min(300, [Math]::Max(1, [int]$rem.TotalSeconds)))
    }
    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] QUOTA RESET REACHED! Resuming priority queue ===" -ForegroundColor Green
}

function Test-WorktreeGates {
    param([string]$WtPath, [string]$ReviewPackPath)
    if (-not (Test-Path $ReviewPackPath)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing review pack: $ReviewPackPath" -ForegroundColor Red
        return $false
    }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)") {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Review pack contains [BLOCKER] or placeholder" -ForegroundColor Red
        return $false
    }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet build --warnaserror failed" -ForegroundColor Red; return $false }

        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet test failed" -ForegroundColor Red; return $false }

        Push-Location "$WtPath\src\client"
        try {
            npm run lint --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] npm run lint failed" -ForegroundColor Red; return $false }

            npm run build --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] ng build failed" -ForegroundColor Red; return $false }
        } finally { Pop-Location }
        return $true
    } finally { Pop-Location }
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

    $lines = @("# Live Daemon Brief — $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n", "| Priority | Story | Branch | Model | Status |", "|---|---|---|---|---|")
    foreach ($i in ($q.items | Sort-Object priority)) {
        $lines += "| P$($i.priority) | $($i.id) | ``$($i.branch)`` | ``$($i.lastModel)`` | **$($i.status)** |"
    }
    $lines | Set-Content -Path "specs/reviews/BATCH-BRIEF.md" -Encoding UTF8
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Continuous Priority Daemon Started (Ctrl+C to stop) ===" -ForegroundColor Green
while ($true) {
    if ((Get-Item $ScriptPath).LastWriteTimeUtc -ne $InitialScriptWriteTime) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] scripts/run-daemon.ps1 updated on disk — auto-reloading fresh script..." -ForegroundColor Yellow
        & $ScriptPath
        exit
    }
    $claim = Claim-NextPendingStory
    $config = if ($claim) { $claim.Config } else { Get-Content $queuePath -Raw | ConvertFrom-Json }
    $nextItem = if ($claim) { $claim.Item } else { $null }

    if (-not $nextItem) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle (no 'pending' items in backlog/queue.json). Polling again in 60s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 60
        continue
    }

    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Update-QueueItemStatus -Id $nextItem.id -NewStatus 'pending'
        Wait-UntilPacificReset
        continue
    }

    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    if (-not (Test-Path $wt)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Creating isolated worktree $wt on $($nextItem.branch)..." -ForegroundColor DarkCyan
        git worktree add -b $nextItem.branch $wt master | Out-Null
        if ((Test-Path "$wt\src\client\package.json") -and -not (Test-Path "$wt\src\client\node_modules")) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Installing isolated client node_modules (offline cache)..." -ForegroundColor DarkGray
            npm --prefix "$wt\src\client" ci --prefer-offline --no-audit --silent | Out-Null
        }
    } else {
    git -C $wt merge --abort 2>$null
    git -C $wt reset -q HEAD -- specs/reviews/assets/ specs/reviews/videos/ 2>$null
    git -C $wt checkout -- specs/reviews/assets/ 2>$null
    Get-ChildItem "$wt\specs\reviews\assets\*.png" -ErrorAction SilentlyContinue | Where-Object { $ScriptPath = $PSCommandPath
$InitialScriptWriteTime = (Get-Item $ScriptPath).LastWriteTimeUtc
Set-Location "$PSScriptRoot\.."
Start-Service MSSQLSERVER -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Force -Path "overnight-logs", "specs/reviews" | Out-Null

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
    $fresh = [PSCustomObject]@{ dayKey = $dayKey; counts = [PSCustomObject]@{} }
    $fresh | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    return $fresh
}

function Add-AzureSpendEstimate {
    param([string]$LogPath, [int]$Turns)
    $txt = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    $inTok = if ($txt -match 'input[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 8500 }
    $outTok = if ($txt -match 'output[^\d]*([\d,]+)') { [double]($Matches[1] -replace ',','') } else { $Turns * 600 }
    # gpt-4.1-mini UK South: ~function Add-QuotaUsage {.40/1M in (~£0.32), ~function Add-QuotaUsage {.60/1M out (~£1.28)
    $costGbp = [Math]::Round((($inTok / 1000000.0) * 0.32) + (($outTok / 1000000.0) * 1.28), 4)
    $state = Get-QuotaState
    $prevGbp = if ($state.PSObject.Properties["azureSpendGbp"]) { [double]$state.azureSpendGbp } else { 0.0 }
    $newGbp = [Math]::Round($prevGbp + $costGbp, 4)
    $state | Add-Member -NotePropertyName "azureSpendGbp" -NotePropertyValue $newGbp -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Azure gpt-4.1-mini est. run cost: £$costGbp | Today's cumulative est. spend: £$newGbp" -ForegroundColor Cyan
}
function Add-QuotaUsage {
    param([string]$Model, [int]$EstimatedTurns = 15)
    $state = Get-QuotaState
    $prev = if ($state.counts.PSObject.Properties[$Model]) { [int]$state.counts.$Model } else { 0 }
    $state.counts | Add-Member -NotePropertyName $Model -NotePropertyValue ($prev + $EstimatedTurns) -Force
    $state | ConvertTo-Json -Depth 5 | Set-Content -Path $quotaPath -Encoding UTF8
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
        if ($used -lt [int]$Config.dailyCapPerModel) {
            return $m
        }
    }
    return $null
}

$script:NextApiResetUtc = $null

function Update-NextApiResetFromLog {
    param([string]$LogPath)
    $text = Get-Content $LogPath -Raw -ErrorAction SilentlyContinue
    if ($text -match 'Please retry in (?:(?<h>\d+)h)?(?:(?<m>\d+)m)?(?<s>[\d\.]+)s') {
        $h = if ($Matches['h']) { [int]$Matches['h'] } else { 0 }
        $m = if ($Matches['m']) { [int]$Matches['m'] } else { 0 }
        $s = [Math]::Ceiling([double]$Matches['s']) + 60
        $candidate = [DateTime]::UtcNow.AddHours($h).AddMinutes($m).AddSeconds($s)
        if (-not $script:NextApiResetUtc -or $candidate -lt $script:NextApiResetUtc) {
            $script:NextApiResetUtc = $candidate
        }
    }
}

function Wait-UntilPacificReset {
    if ($script:NextApiResetUtc -and $script:NextApiResetUtc -gt [DateTime]::UtcNow) {
        $nextResetUtc = $script:NextApiResetUtc
        $reason = "API 'Please retry in' timestamp (+60s buffer)"
    } else {
        $ptZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
        $nowPt = [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $ptZone)
        $nextResetUtc = [System.TimeZoneInfo]::ConvertTimeToUtc($nowPt.Date.AddDays(1).AddMinutes(2), $ptZone)
        $reason = "00:02 Pacific Time fallback"
    }
    $script:NextApiResetUtc = $null

    Write-Host "`n==========================================================================" -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] PAUSED ($reason)." -ForegroundColor Yellow
    Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Pending stories remain 'pending' and WILL resume automatically at $($nextResetUtc.ToLocalTime().ToString('yyyy-MM-dd HH:mm:ss')) local time." -ForegroundColor Cyan
    Write-Host "==========================================================================`n" -ForegroundColor Yellow

    while ([DateTime]::UtcNow -lt $nextResetUtc) {
        $rem = $nextResetUtc - [DateTime]::UtcNow
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Sleeping until reset ($([int]$rem.TotalHours)h $($rem.Minutes)m remaining)... Edit backlog/queue.json anytime." -ForegroundColor DarkGray
        Start-Sleep -Seconds ([Math]::Min(300, [Math]::Max(1, [int]$rem.TotalSeconds)))
    }
    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] QUOTA RESET REACHED! Resuming priority queue ===" -ForegroundColor Green
}

function Test-WorktreeGates {
    param([string]$WtPath, [string]$ReviewPackPath)
    if (-not (Test-Path $ReviewPackPath)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Missing review pack: $ReviewPackPath" -ForegroundColor Red
        return $false
    }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)") {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] Review pack contains [BLOCKER] or placeholder" -ForegroundColor Red
        return $false
    }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet build --warnaserror failed" -ForegroundColor Red; return $false }

        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] dotnet test failed" -ForegroundColor Red; return $false }

        Push-Location "$WtPath\src\client"
        try {
            npm run lint --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] npm run lint failed" -ForegroundColor Red; return $false }

            npm run build --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { Write-Host "[$(Get-Date -Format 'HH:mm:ss')] [GATE FAIL] ng build failed" -ForegroundColor Red; return $false }
        } finally { Pop-Location }
        return $true
    } finally { Pop-Location }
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

    $lines = @("# Live Daemon Brief — $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n", "| Priority | Story | Branch | Model | Status |", "|---|---|---|---|---|")
    foreach ($i in ($q.items | Sort-Object priority)) {
        $lines += "| P$($i.priority) | $($i.id) | ``$($i.branch)`` | ``$($i.lastModel)`` | **$($i.status)** |"
    }
    $lines | Set-Content -Path "specs/reviews/BATCH-BRIEF.md" -Encoding UTF8
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Continuous Priority Daemon Started (Ctrl+C to stop) ===" -ForegroundColor Green
while ($true) {
    if ((Get-Item $ScriptPath).LastWriteTimeUtc -ne $InitialScriptWriteTime) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] scripts/run-daemon.ps1 updated on disk — auto-reloading fresh script..." -ForegroundColor Yellow
        & $ScriptPath
        exit
    }
    $claim = Claim-NextPendingStory
    $config = if ($claim) { $claim.Config } else { Get-Content $queuePath -Raw | ConvertFrom-Json }
    $nextItem = if ($claim) { $claim.Item } else { $null }

    if (-not $nextItem) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle (no 'pending' items in backlog/queue.json). Polling again in 60s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 60
        continue
    }

    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Update-QueueItemStatus -Id $nextItem.id -NewStatus 'pending'
        Wait-UntilPacificReset
        continue
    }

    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    if (-not (Test-Path $wt)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Creating isolated worktree $wt on $($nextItem.branch)..." -ForegroundColor DarkCyan
        git worktree add -b $nextItem.branch $wt master | Out-Null
        if ((Test-Path "$wt\src\client\package.json") -and -not (Test-Path "$wt\src\client\node_modules")) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Installing isolated client node_modules (offline cache)..." -ForegroundColor DarkGray
            npm --prefix "$wt\src\client" ci --prefer-offline --no-audit --silent | Out-Null
        }
    } else {
        git -C $wt merge master --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Resolving merge conflict with master in $wt..." -ForegroundColor Yellow
            opencode run -m $model --dir $wt "Resolve git merge conflicts with master cleanly, preserving master's docs, standards, and backlog alongside this branch's work, then commit." | Tee-Object -FilePath $log -Append
            Add-QuotaUsage -Model $model -EstimatedTurns 5
        }
    }

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://localhost:$($nextItem.port)"

    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) on $model (DB: $dbName) ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $model --dir $wt "Complete backlog item $($nextItem.spec) (Azure DevOps $($nextItem.id)) in this worktree following AGENTS.md (including Hypothesis-Driven Debugging and 3-Outcome Behavioral Coverage) and .opencode/standards/*.md. Use ConnectionStrings:DefaultConnection ($dbName). Verify dotnet build --warnaserror, dotnet test, npm run lint, ng build, and npm run test:e2e pass 100%, and write specs/reviews/$($nextItem.id)-review-pack.md with verbatim git diff --stat master, test counts, and unchecked '- [ ]' boxes. Do NOT merge to master." 2>&1 | Tee-Object -FilePath $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "→|←|✱" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $model -EstimatedTurns $stepCount

    # 1. Quota / Rate-Limit Detection: NEVER increment failure retries on 429/quota!
    if (Select-String -Path $tmp -Pattern "429|RESOURCE_EXHAUSTED|RequestsPerDay|quota|rate limit|limit exceeded|high demand" -Quiet) {
        if (Select-String -Path $tmp -Pattern "RequestsPerDay|generate_content_free_tier_requests|requests per day|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
            Update-NextApiResetFromLog -LogPath $tmp
            Mark-ModelExhaustedToday -Model $model -Cap ([int]$config.dailyCapPerModel)
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $model daily RPD exhausted — rotating to next model (item $($nextItem.id) stays 'pending')." -ForegroundColor Yellow
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Temporary 429/TPM backoff on $model — waiting 60s before retrying $($nextItem.id)..." -ForegroundColor Yellow
            Start-Sleep -Seconds 60
        }
        continue
    }

    # 2. Hard PowerShell Build/Test Gate Verification
    if (Test-WorktreeGates -WtPath $wt -ReviewPackPath $reviewPack) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $model
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) PASSED ALL GATES -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) { if ($i.id -eq $nextItem.id) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force } }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $model
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) failed code/test gates twice ===" -ForegroundColor Red
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $($nextItem.id) incomplete on attempt $retries; retrying in 20s..." -ForegroundColor Yellow
        }
    }
    Start-Sleep -Seconds 20
}











.Name -notlike "$($nextItem.id)-*" } | Remove-Item -Force -ErrorAction SilentlyContinue
    Remove-Item "$wt\specs\reviews\videos\*" -Force -ErrorAction SilentlyContinue
    if (git -C $wt status --porcelain specs/reviews/) {
        git -C $wt add specs/reviews/
        git -C $wt commit -m "chore(hygiene): clean stale review assets before merge" -q 2>$null
    }
    git -C $wt merge master --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Resolving merge conflict with master in $wt..." -ForegroundColor Yellow
            opencode run -m $model --dir $wt "Resolve git merge conflicts with master cleanly, preserving master's docs, standards, and backlog alongside this branch's work, then commit." | Tee-Object -FilePath $log -Append
            Add-QuotaUsage -Model $model -EstimatedTurns 5
        }
    }

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://localhost:$($nextItem.port)"

    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) on $model (DB: $dbName) ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $model --dir $wt "Complete backlog item $($nextItem.spec) (Azure DevOps $($nextItem.id)) in this worktree following AGENTS.md (including Hypothesis-Driven Debugging and 3-Outcome Behavioral Coverage) and .opencode/standards/*.md. Use ConnectionStrings:DefaultConnection ($dbName). Verify dotnet build --warnaserror, dotnet test, npm run lint, ng build, and npm run test:e2e pass 100%, and write specs/reviews/$($nextItem.id)-review-pack.md with verbatim git diff --stat master, test counts, and unchecked '- [ ]' boxes. Do NOT merge to master." 2>&1 | Tee-Object -FilePath $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "→|←|✱" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $model -EstimatedTurns $stepCount

    # 1. Quota / Rate-Limit Detection: NEVER increment failure retries on 429/quota!
    if (Select-String -Path $tmp -Pattern "429|RESOURCE_EXHAUSTED|RequestsPerDay|quota|rate limit|limit exceeded|high demand" -Quiet) {
        if (Select-String -Path $tmp -Pattern "RequestsPerDay|generate_content_free_tier_requests|requests per day|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
            Update-NextApiResetFromLog -LogPath $tmp
            Mark-ModelExhaustedToday -Model $model -Cap ([int]$config.dailyCapPerModel)
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $model daily RPD exhausted — rotating to next model (item $($nextItem.id) stays 'pending')." -ForegroundColor Yellow
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Temporary 429/TPM backoff on $model — waiting 60s before retrying $($nextItem.id)..." -ForegroundColor Yellow
            Start-Sleep -Seconds 60
        }
        continue
    }

    # 2. Hard PowerShell Build/Test Gate Verification
    if (Test-WorktreeGates -WtPath $wt -ReviewPackPath $reviewPack) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $model
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) PASSED ALL GATES -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) { if ($i.id -eq $nextItem.id) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force } }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $model
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) failed code/test gates twice ===" -ForegroundColor Red
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $($nextItem.id) incomplete on attempt $retries; retrying in 20s..." -ForegroundColor Yellow
        }
    }
    Start-Sleep -Seconds 20
}












.status -eq "pending" } | Sort-Object priority | Select-Object -First 1
        if (-not $item) { return $null }
        foreach ($i in $cfg.items) { if ($i.id -eq $item.id) { $i.status = "in_progress" } }
        $cfg | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        return [PSCustomObject]@{ Config = $cfg; Item = $item }
    } finally {
        if ($acquired) { $mtx.ReleaseMutex() }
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

    $lines = @("# Live Daemon Brief — $(Get-Date -Format 'yyyy-MM-dd HH:mm')`n", "| Priority | Story | Branch | Model | Status |", "|---|---|---|---|---|")
    foreach ($i in ($q.items | Sort-Object priority)) {
        $lines += "| P$($i.priority) | $($i.id) | ``$($i.branch)`` | ``$($i.lastModel)`` | **$($i.status)** |"
    }
    $lines | Set-Content -Path "specs/reviews/BATCH-BRIEF.md" -Encoding UTF8
    } finally {
        if ($acq) { $mtx.ReleaseMutex() }
        $mtx.Dispose()
    }
}

Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Continuous Priority Daemon Started (Ctrl+C to stop) ===" -ForegroundColor Green
while ($true) {
    if ((Get-Item $ScriptPath).LastWriteTimeUtc -ne $InitialScriptWriteTime) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] scripts/run-daemon.ps1 updated on disk — auto-reloading fresh script..." -ForegroundColor Yellow
        & $ScriptPath
        exit
    }
    $claim = Claim-NextPendingStory
    $config = if ($claim) { $claim.Config } else { Get-Content $queuePath -Raw | ConvertFrom-Json }
    $nextItem = if ($claim) { $claim.Item } else { $null }

    if (-not $nextItem) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Queue idle (no 'pending' items in backlog/queue.json). Polling again in 60s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 60
        continue
    }

    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Update-QueueItemStatus -Id $nextItem.id -NewStatus 'pending'
        Wait-UntilPacificReset
        continue
    }

    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"
    if (-not (Test-Path $wt)) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Creating isolated worktree $wt on $($nextItem.branch)..." -ForegroundColor DarkCyan
        git worktree add -b $nextItem.branch $wt master | Out-Null
        if ((Test-Path "$wt\src\client\package.json") -and -not (Test-Path "$wt\src\client\node_modules")) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Installing isolated client node_modules (offline cache)..." -ForegroundColor DarkGray
            npm --prefix "$wt\src\client" ci --prefer-offline --no-audit --silent | Out-Null
        }
    } else {
        git -C $wt merge master --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Resolving merge conflict with master in $wt..." -ForegroundColor Yellow
            opencode run -m $model --dir $wt "Resolve git merge conflicts with master cleanly, preserving master's docs, standards, and backlog alongside this branch's work, then commit." | Tee-Object -FilePath $log -Append
            Add-QuotaUsage -Model $model -EstimatedTurns 5
        }
    }

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://localhost:$($nextItem.port)"

    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) on $model (DB: $dbName) ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $model --dir $wt "Complete backlog item $($nextItem.spec) (Azure DevOps $($nextItem.id)) in this worktree following AGENTS.md (including Hypothesis-Driven Debugging and 3-Outcome Behavioral Coverage) and .opencode/standards/*.md. Use ConnectionStrings:DefaultConnection ($dbName). Verify dotnet build --warnaserror, dotnet test, npm run lint, ng build, and npm run test:e2e pass 100%, and write specs/reviews/$($nextItem.id)-review-pack.md with verbatim git diff --stat master, test counts, and unchecked '- [ ]' boxes. Do NOT merge to master." 2>&1 | Tee-Object -FilePath $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "→|←|✱" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $model -EstimatedTurns $stepCount

    # 1. Quota / Rate-Limit Detection: NEVER increment failure retries on 429/quota!
    if (Select-String -Path $tmp -Pattern "429|RESOURCE_EXHAUSTED|RequestsPerDay|quota|rate limit|limit exceeded|high demand" -Quiet) {
        if (Select-String -Path $tmp -Pattern "RequestsPerDay|generate_content_free_tier_requests|requests per day|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
            Update-NextApiResetFromLog -LogPath $tmp
            Mark-ModelExhaustedToday -Model $model -Cap ([int]$config.dailyCapPerModel)
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $model daily RPD exhausted — rotating to next model (item $($nextItem.id) stays 'pending')." -ForegroundColor Yellow
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Temporary 429/TPM backoff on $model — waiting 60s before retrying $($nextItem.id)..." -ForegroundColor Yellow
            Start-Sleep -Seconds 60
        }
        continue
    }

    # 2. Hard PowerShell Build/Test Gate Verification
    if (Test-WorktreeGates -WtPath $wt -ReviewPackPath $reviewPack) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $model
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) PASSED ALL GATES -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) { if ($i.id -eq $nextItem.id) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force } }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $model
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) failed code/test gates twice ===" -ForegroundColor Red
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $($nextItem.id) incomplete on attempt $retries; retrying in 20s..." -ForegroundColor Yellow
        }
    }
    Start-Sleep -Seconds 20
}











.Name -notlike "$($nextItem.id)-*" } | Remove-Item -Force -ErrorAction SilentlyContinue
    Remove-Item "$wt\specs\reviews\videos\*" -Force -ErrorAction SilentlyContinue
    if (git -C $wt status --porcelain specs/reviews/) {
        git -C $wt add specs/reviews/
        git -C $wt commit -m "chore(hygiene): clean stale review assets before merge" -q 2>$null
    }
    git -C $wt merge master --no-edit | Out-Null
        if ($LASTEXITCODE -ne 0) {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Resolving merge conflict with master in $wt..." -ForegroundColor Yellow
            opencode run -m $model --dir $wt "Resolve git merge conflicts with master cleanly, preserving master's docs, standards, and backlog alongside this branch's work, then commit." | Tee-Object -FilePath $log -Append
            Add-QuotaUsage -Model $model -EstimatedTurns 5
        }
    }

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://localhost:$($nextItem.port)"

    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] STARTING P$($nextItem.priority) $($nextItem.id) on $model (DB: $dbName) ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $model --dir $wt "Complete backlog item $($nextItem.spec) (Azure DevOps $($nextItem.id)) in this worktree following AGENTS.md (including Hypothesis-Driven Debugging and 3-Outcome Behavioral Coverage) and .opencode/standards/*.md. Use ConnectionStrings:DefaultConnection ($dbName). Verify dotnet build --warnaserror, dotnet test, npm run lint, ng build, and npm run test:e2e pass 100%, and write specs/reviews/$($nextItem.id)-review-pack.md with verbatim git diff --stat master, test counts, and unchecked '- [ ]' boxes. Do NOT merge to master." 2>&1 | Tee-Object -FilePath $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    $stepCount = [Math]::Max(5, (Select-String -Path $tmp -Pattern "→|←|✱" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $model -EstimatedTurns $stepCount

    # 1. Quota / Rate-Limit Detection: NEVER increment failure retries on 429/quota!
    if (Select-String -Path $tmp -Pattern "429|RESOURCE_EXHAUSTED|RequestsPerDay|quota|rate limit|limit exceeded|high demand" -Quiet) {
        if (Select-String -Path $tmp -Pattern "RequestsPerDay|generate_content_free_tier_requests|requests per day|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
            Update-NextApiResetFromLog -LogPath $tmp
            Mark-ModelExhaustedToday -Model $model -Cap ([int]$config.dailyCapPerModel)
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $model daily RPD exhausted — rotating to next model (item $($nextItem.id) stays 'pending')." -ForegroundColor Yellow
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Temporary 429/TPM backoff on $model — waiting 60s before retrying $($nextItem.id)..." -ForegroundColor Yellow
            Start-Sleep -Seconds 60
        }
        continue
    }

    # 2. Hard PowerShell Build/Test Gate Verification
    if (Test-WorktreeGates -WtPath $wt -ReviewPackPath $reviewPack) {
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $model
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] SUCCESS: $($nextItem.id) PASSED ALL GATES -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) { if ($i.id -eq $nextItem.id) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force } }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $model
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] ESCALATED: $($nextItem.id) failed code/test gates twice ===" -ForegroundColor Red
        } else {
            Write-Host "[$(Get-Date -Format 'HH:mm:ss')] $($nextItem.id) incomplete on attempt $retries; retrying in 20s..." -ForegroundColor Yellow
        }
    }
    Start-Sleep -Seconds 20
}














