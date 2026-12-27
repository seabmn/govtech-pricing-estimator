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

function Wait-UntilPacificReset {
    $ptZone = [System.TimeZoneInfo]::FindSystemTimeZoneById("Pacific Standard Time")
    $nowPt = [System.TimeZoneInfo]::ConvertTimeFromUtc([DateTime]::UtcNow, $ptZone)
    $nextResetUtc = [System.TimeZoneInfo]::ConvertTimeToUtc($nowPt.Date.AddDays(1).AddMinutes(2), $ptZone)
    Write-Host "`n=== [$(Get-Date -Format 'HH:mm:ss')] 65% daily budget reached on all models (~35% kept in reserve). Sleeping until $($nextResetUtc.ToLocalTime().ToString('HH:mm')) local time ===" -ForegroundColor Yellow
    while ([DateTime]::UtcNow -lt $nextResetUtc) {
        $rem = $nextResetUtc - [DateTime]::UtcNow
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] Sleeping until reset ($([int]$rem.TotalHours)h $($rem.Minutes)m left)... Edit backlog/queue.json anytime." -ForegroundColor DarkGray
        Start-Sleep -Seconds ([Math]::Min(300, [Math]::Max(1, [int]$rem.TotalSeconds)))
    }
}

function Test-WorktreeGates {
    param([string]$WtPath, [string]$ReviewPackPath)
    if (-not (Test-Path $ReviewPackPath)) { return $false }
    $pack = Get-Content $ReviewPackPath -Raw
    if ($pack -match "\[BLOCKER\]|\(Screenshots not captured|\(Pending run\)") { return $false }

    Push-Location $WtPath
    try {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { return $false }
        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet | Out-Null
        if ($LASTEXITCODE -ne 0) { return $false }
        Push-Location "$WtPath\src\client"
        try {
            npm run lint --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { return $false }
            npm run build --silent | Out-Null
            if ($LASTEXITCODE -ne 0) { return $false }
        } finally { Pop-Location }
        return $true
    } finally { Pop-Location }
}

function Update-QueueItemStatus {
    param([string]$Id, [string]$NewStatus, [string]$ModelUsed = "")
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
}

Write-Host "=== Continuous Priority Daemon Started (Ctrl+C to stop) ===" -ForegroundColor Green
while ($true) {
    $config = Get-Content $queuePath -Raw | ConvertFrom-Json
    $nextItem = $config.items | Where-Object { $_.status -eq "pending" } | Sort-Object priority | Select-Object -First 1

    if (-not $nextItem) {
        Write-Host "[$(Get-Date -Format 'HH:mm:ss')] No 'pending' items in backlog/queue.json. Polling again in 60s..." -ForegroundColor DarkGray
        Start-Sleep -Seconds 60
        continue
    }

    $model = Get-AvailableModel -Config $config
    if (-not $model) {
        Wait-UntilPacificReset
        continue
    }

    $wt = "E:\dev\worktrees\$($nextItem.id)"
    $dbName = "GovTechEstimator_$($nextItem.id.Replace('-',''))"
    $log = "overnight-logs\$($nextItem.id)-daemon.log"
    $reviewPack = "$wt\specs\reviews\$($nextItem.id)-review-pack.md"

    git checkout master -q
    if (-not (Test-Path $wt)) {
        git worktree add -b $nextItem.branch $wt master
    } else {
        git -C $wt merge master --no-edit
        if ($LASTEXITCODE -ne 0) {
            opencode run -m $model --dir $wt "Resolve git merge conflicts with master cleanly, preserving master's docs, standards, and backlog alongside this branch's work, then commit."
            Add-QuotaUsage -Model $model -EstimatedTurns 5
        }
    }

    $env:ConnectionStrings__DefaultConnection = "Server=localhost;Database=$dbName;Trusted_Connection=True;TrustServerCertificate=True"
    $env:ASPNETCORE_URLS = "http://localhost:$($nextItem.port)"

    Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Running P$($nextItem.priority) $($nextItem.id) on $model ===" -ForegroundColor Cyan
    $tmp = "overnight-logs\$($nextItem.id)-last.log"
    opencode run -m $model --dir $wt "Complete backlog item $($nextItem.spec) (Azure DevOps $($nextItem.id)) in this worktree following AGENTS.md (including Hypothesis-Driven Debugging and 3-Outcome Behavioral Coverage) and .opencode/standards/*.md. Use ConnectionStrings:DefaultConnection ($dbName). Verify dotnet build --warnaserror, dotnet test, npm run lint, ng build, and npm run test:e2e pass 100%, and write specs/reviews/$($nextItem.id)-review-pack.md with verbatim git diff --stat master, test counts, and unchecked '- [ ]' boxes. Do NOT merge to master." *> $tmp
    Get-Content $tmp | Out-File $log -Append -Encoding UTF8

    # Count actual tool steps in output log (approx 1 turn per tool arrow) + base overhead
    $stepCount = [Math]::Max(8, (Select-String -Path $tmp -Pattern "→|←|✱" -AllMatches).Matches.Count)
    Add-QuotaUsage -Model $model -EstimatedTurns $stepCount

    if (Select-String -Path $tmp -Pattern "RequestsPerDay|daily.*quota|RESOURCE_EXHAUSTED" -Quiet) {
        Mark-ModelExhaustedToday -Model $model -Cap ([int]$config.dailyCapPerModel)
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] $model hit daily quota; rotating model ===" -ForegroundColor Yellow
        continue
    }
    if (Select-String -Path $tmp -Pattern "429|limit exceeded|high demand" -Quiet) {
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] Temporary TPM/RPM backoff (60s) ===" -ForegroundColor Yellow
        Start-Sleep -Seconds 60
        continue
    }

    if (Test-WorktreeGates -WtPath $wt -ReviewPackPath $reviewPack) {
        Stop-Process -Name "Pricing.Api" -Force -ErrorAction SilentlyContinue
        git -C $wt checkout -- src/Pricing.Api/appsettings.json src/Pricing.Api/appsettings.Development.json 2>$null
        git -C $wt add .
        git -C $wt commit -m "feat($($nextItem.id)): verified implementation and review pack" -q 2>$null
        Update-QueueItemStatus -Id $nextItem.id -NewStatus "READY FOR REVIEW" -ModelUsed $model
        Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] $($nextItem.id) PASSED ALL GATES -> READY FOR REVIEW ===" -ForegroundColor Green
    } else {
        $retries = if ($nextItem.PSObject.Properties["retries"]) { [int]$nextItem.retries + 1 } else { 1 }
        $q = Get-Content $queuePath -Raw | ConvertFrom-Json
        foreach ($i in $q.items) { if ($i.id -eq $nextItem.id) { $i | Add-Member -NotePropertyName "retries" -NotePropertyValue $retries -Force } }
        $q | ConvertTo-Json -Depth 6 | Set-Content -Path $queuePath -Encoding UTF8
        if ($retries -ge 2) {
            Update-QueueItemStatus -Id $nextItem.id -NewStatus "ESCALATED" -ModelUsed $model
            Write-Host "=== [$(Get-Date -Format 'HH:mm:ss')] $($nextItem.id) failed gates twice -> ESCALATED ===" -ForegroundColor Red
        }
    }
    Start-Sleep -Seconds 30
}
