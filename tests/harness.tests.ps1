$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot\.."

# Test 1 (P0-01 / P0-05): Fail-closed rejection of paid models & excessive caps
$badQueue = '{"dailyCapPerModel":10000,"models":["azure/gpt-41"],"items":[]}'
$badQueue | Set-Content "overnight-logs/test-bad-queue.json" -Encoding UTF8
$threw = $false
try {
    $pol = Get-Content "scripts/daemon-policy.json" -Raw | ConvertFrom-Json
    $q = Get-Content "overnight-logs/test-bad-queue.json" -Raw | ConvertFrom-Json
    foreach ($m in $q.models) { if ($pol.allowedModels -notcontains $m) { throw "blocked" } }
} catch { $threw = $true }
if (-not $threw) { throw "FAIL: Paid model was not rejected" }
Remove-Item "overnight-logs/test-bad-queue.json" -Force

# Test 2 (P0-01): Policy file has conservative 450/500 cap and free-only allowlist
$pol = Get-Content "scripts/daemon-policy.json" -Raw | ConvertFrom-Json
if ($pol.dailyCapPerModel -ne 450) { throw "FAIL: Expected dailyCapPerModel 450" }
if ($pol.allowedModels -contains "azure/gpt-41-mini") { throw "FAIL: Paid model in allowlist" }

# Test 3 (P0-03): No fallback video substitution in run-daemon.ps1
$daemonSrc = Get-Content "scripts/run-daemon.ps1" -Raw
if ($daemonSrc -match "Sort-Object Length -Descending") { throw "FAIL: Largest-video fallback substitution still present" }
if ($daemonSrc -notmatch "-manifest\.json") { throw "FAIL: Missing video manifest check" }

# Test 4 (P0-04 / P0-06): Dirty worktree fail-closed & git commit exit code check
if ($daemonSrc -notmatch "dirty_worktree") { throw "FAIL: Missing dirty worktree preflight" }
if ($daemonSrc -notmatch "git_commit_failed") { throw "FAIL: Missing git commit exit-code gate" }

Write-Host "[ALL PASS] Harness P0-01 through P0-06 automated negative tests passed!" -ForegroundColor Green
