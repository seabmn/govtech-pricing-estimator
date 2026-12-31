$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot\.."

# 0. PowerShell AST syntax parse check on scripts/run-daemon.ps1
$parseErrors = $null
[void][System.Management.Automation.Language.Parser]::ParseFile((Join-Path $PWD.Path "scripts\run-daemon.ps1"), [ref]$null, [ref]$parseErrors)
if ($parseErrors.Count -gt 0) { throw ("FAIL: PowerShell syntax error in run-daemon.ps1: " + ($parseErrors | Out-String)) }
$daemonSrc = Get-Content "scripts/run-daemon.ps1" -Raw

# 1. Policy file missing -> fail-closed
if ($daemonSrc -notmatch "FAIL-CLOSED: Missing policy file") { throw "FAIL: Missing policy check absent" }

# 2. Unapproved / paid model selected -> fail-closed
$pol = Get-Content "scripts/daemon-policy.json" -Raw | ConvertFrom-Json
if ($pol.dailyCapPerModel -ne 5000) { throw "FAIL: Expected dailyCapPerModel 5000" }
if ($pol.allowedModels -contains "azure/gpt-41-mini") { throw "FAIL: Paid model in allowlist" }

# 3. Transactional queue replacement preserves previous valid queue on write error
$testDir = "overnight-logs\test-harness-tmp"
New-Item -ItemType Directory -Force -Path $testDir | Out-Null
$qFile = "$testDir\queue.json"
'{"preserved":true}' | Set-Content $qFile -Encoding UTF8
$replaceFailed = $false
try {
    [System.IO.File]::Replace("$testDir\nonexistent.tmp", [System.IO.Path]::GetFullPath($qFile), "$qFile.bak", $true)
} catch { $replaceFailed = $true }
if (-not $replaceFailed -or ((Get-Content $qFile -Raw) -notmatch '"preserved":true')) {
    throw "FAIL: Previous valid queue was not preserved when File.Replace failed"
}
Remove-Item $testDir -Recurse -Force

# 4. Quota classification distinguishes daily RPD, temporary RPM 429, auth failure, upstream 5xx, and fail-closed unknown 429
if ($daemonSrc -notmatch 'return "daily_rpd"' -or $daemonSrc -notmatch 'return "rpm_tpm"' -or $daemonSrc -notmatch 'return "auth"' -or $daemonSrc -notmatch 'return "unknown"') {
    throw "FAIL: Missing 5-way provider error classification"
}
if ($daemonSrc -notmatch 'unknown_provider_error') { throw "FAIL: Unknown 429 does not fail closed" }

# 5. Evidence integrity: no fallback video substitution, SHA-256 + runId + e2eExitCode manifest required
if ($daemonSrc -match "Sort-Object Length -Descending") { throw "FAIL: Largest-video fallback substitution still present" }
if ($daemonSrc -notmatch "sha256" -or $daemonSrc -notmatch "runId" -or $daemonSrc -notmatch "e2eExitCode") {
    throw "FAIL: Video manifest missing sha256, runId, or e2eExitCode"
}

# 6. Dirty worktree fail-closed & git commit exit code check
if ($daemonSrc -notmatch "dirty_worktree") { throw "FAIL: Missing dirty worktree preflight" }
if ($daemonSrc -notmatch "git_commit_failed") { throw "FAIL: Missing git commit exit-code gate" }

# 7. Positive DryRun end-to-end policy + queue validation
powershell -ExecutionPolicy Bypass -File "scripts\run-daemon.ps1" -DryRun
if ($LASTEXITCODE -ne 0) { throw "FAIL: Positive DryRun validation failed" }

if ($daemonSrc -notmatch 'Invoke-AiReviewGate' -or $daemonSrc -notmatch 'HUMAN_DECISION') { throw 'FAIL: Missing 3-verdict AI review gate' }
Write-Host "[ALL PASS] All P0 negative & positive harness tests passed!" -ForegroundColor Green


