param([Parameter(Mandatory=$true)][string]$Id)

Set-Location "$PSScriptRoot\.."
Stop-Process -Name "Pricing.Api" -Force -ErrorAction SilentlyContinue
git checkout master -q
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { $env:Path += ";C:\Program Files\nodejs" }

$wt = "E:\dev\worktrees\$Id"
if (-not (Test-Path $wt)) { throw "Worktree not found: $wt" }
$branch = git -C $wt rev-parse --abbrev-ref HEAD

# 1. Commit any pending work inside worktree & merge master INTO the worktree first
git -C $wt add .
git -C $wt commit -m "chore($Id): snapshot before master merge" -q 2>$null
git -C $wt merge master --no-edit
if ($LASTEXITCODE -ne 0) {
    git -C $wt merge --abort
    throw "ABORTED: Merge conflict between $Id and master. Resolve inside $wt first; master was NOT touched."
}

# 2. Verify 100% green build + tests INSIDE the worktree BEFORE touching master
Push-Location $wt
try {
    dotnet build GovTechEstimator.slnx --warnaserror -v quiet
    if ($LASTEXITCODE -ne 0) { throw "ABORTED: dotnet build failed inside $wt; master was NOT touched." }
    dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet
    if ($LASTEXITCODE -ne 0) { throw "ABORTED: dotnet test failed inside $wt; master was NOT touched." }
    npm --prefix src/client run build --silent
    if ($LASTEXITCODE -ne 0) { throw "ABORTED: ng build failed inside $wt; master was NOT touched." }
} finally { Pop-Location }

# 3. Safe merge onto master (guaranteed conflict-free & pre-tested)
git checkout master -q
git merge $branch --no-ff -m "Merge $Id ($branch)"
if ($LASTEXITCODE -ne 0) {
    git merge --abort
    throw "ABORTED: Unexpected merge conflict on master; reverted cleanly."
}

Move-Item "specs/reviews/$Id-review-pack.md" "specs/archive/reviews/" -Force -ErrorAction SilentlyContinue
$q = Get-Content "backlog/queue.json" -Raw | ConvertFrom-Json
foreach ($i in $q.items) { if ($i.id -eq $Id) { $i.status = "merged" } }
$q | ConvertTo-Json -Depth 6 | Set-Content -Path "backlog/queue.json" -Encoding UTF8

git add specs/ backlog/queue.json
git commit -m "docs(archive): archive $Id review pack and mark merged" -q 2>$null

git worktree remove $wt --force
.\scripts\cleanup-merged.ps1
git push
Write-Host "=== SUCCESS: $Id safely verified in worktree and merged to master ===" -ForegroundColor Green
