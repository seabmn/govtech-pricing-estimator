param(
    [string]$Id = "",
    [string]$Agent = "orchestrator",
    [string]$Prompt = "",
    [string]$Model = "google/gemini-3.1-flash-lite",
    [string]$StartAfterLocal = ""
)
$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot\.."
New-Item -ItemType Directory -Force -Path "overnight-logs" | Out-Null

if (-not $Prompt) {
    $Prompt = if ($Id) { "Inspect story $Id in backlog/queue.json and advance its next required planning stage." } else { "Check current project state (specs/design/ and backlog/queue.json) and advance the next required step." }
}

if ($StartAfterLocal) {
    $targetLocal = [DateTime]::Parse($StartAfterLocal)
    if ($targetLocal -lt (Get-Date)) { $targetLocal = $targetLocal.AddDays(1) }
    $delaySec = [int][Math]::Ceiling(($targetLocal - (Get-Date)).TotalSeconds)
    Write-Host "=== Scheduled start at $($targetLocal.ToString('yyyy-MM-dd HH:mm')) - sleeping ${delaySec}s ===" -ForegroundColor Yellow
    Start-Sleep -Seconds $delaySec
}

foreach ($v in @("GOOGLE_GENERATIVE_AI_API_KEY", "GEMINI_API_KEY")) {
    if (-not [Environment]::GetEnvironmentVariable($v, "Process")) {
        $u = [Environment]::GetEnvironmentVariable($v, "User")
        if (-not $u) { $u = [Environment]::GetEnvironmentVariable("GEMINI_FREE_KEY", "User") }
        if ($u) { [Environment]::SetEnvironmentVariable($v, $u, "Process") }
    }
}

$logFile = "overnight-logs\agent-$Agent.log"
$models = @($Model, "google/gemini-3.5-flash-lite") | Select-Object -Unique

foreach ($m in $models) {
    Write-Host "=== Running --agent $Agent on $m ===" -ForegroundColor Cyan
    $out = (opencode run --agent $Agent -m $m --dir "$PWD" $Prompt 2>&1 | Tee-Object -FilePath $logFile | Out-String)
    if ($out -match "RequestsPerDay|generate_content_free_tier_requests|PerDay") {
        Write-Host "[QUOTA] $m hit daily RPD cap -> failing over to next model..." -ForegroundColor Yellow
        continue
    }
    if ($out -match "PerMinute|RequestsPerMinute|TokensPerMinute|Too Many Requests") {
        Write-Host "[RPM BACKOFF] Temporary rate limit on $m -> sleeping 65s and retrying..." -ForegroundColor Yellow
        Start-Sleep -Seconds 65
        $out = (opencode run --agent $Agent -m $m --dir "$PWD" $Prompt 2>&1 | Tee-Object -FilePath $logFile | Out-String)
    }
    if ($LASTEXITCODE -eq 0) {
        Write-Host "[DONE] --agent $Agent completed cleanly on $m!" -ForegroundColor Green
        exit 0
    }
}
throw "FAIL-CLOSED: --agent $Agent did not complete across available models. Check $logFile."
