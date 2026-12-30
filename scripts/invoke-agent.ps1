param(
    [string]$Agent = "orchestrator",
    [Parameter(Mandatory=$true)][string]$Prompt,
    [string]$Model = "google/gemini-3.1-flash-lite"
)
$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot\.."
New-Item -ItemType Directory -Force -Path "overnight-logs" | Out-Null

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
    Write-Host "=== Running --agent $Agent on $m (Quota-Safe & Supervised) ===" -ForegroundColor Cyan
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
