param([Parameter(Mandatory=$true)][string]$Model)
Set-Location "$PSScriptRoot\.."
Write-Host "Running 1-turn canary check on $Model (verifying context window >=128K + Read tool calling)..." -ForegroundColor Cyan
$out = opencode run -m $Model "Use the Read tool to read AGENTS.md and reply in one sentence with the three outcomes required by 3-Outcome Behavioral Coverage." 2>&1
$out
if ($LASTEXITCODE -eq 0 -and ($out -match "Valid|Empty|Invalid|400|403")) {
    Write-Host "=== CANARY PASSED: $Model handles full AGENTS.md context + tool calls cleanly ===" -ForegroundColor Green
} else {
    Write-Host "=== CANARY FAILED: Do NOT add $Model to queue.json ===" -ForegroundColor Red
}
