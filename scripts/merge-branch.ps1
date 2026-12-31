param([Parameter(Mandatory=$true)][string]$Id, [string]$TargetBranch = "")

Set-Location "$PSScriptRoot\.."
Stop-Process -Name "Pricing.Api" -Force -ErrorAction SilentlyContinue
$qObj = Get-Content "backlog/queue.json" -Raw | ConvertFrom-Json; $qItem = $qObj.items | Where-Object { $_.id -eq $Id } | Select-Object -First 1; if (-not $TargetBranch) { $TargetBranch = if ($qItem -and $qItem.PSObject.Properties["baseBranch"] -and $qItem.baseBranch) { $qItem.baseBranch } else { "master" } }; git checkout $TargetBranch -q
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) { $env:Path += ";C:\Program Files\nodejs" }

$wt = "E:\dev\worktrees\$Id"
if (-not (Test-Path $wt)) { throw "Worktree not found: $wt" }
$packFile = "$wt/specs/reviews/$Id-review-pack.md"
if (-not (Test-Path $packFile)) { throw "ABORTED: Missing $packFile. Review and sign off first." }
if ((Get-Content $packFile -Raw) -match "- \[ \]") { throw "ABORTED: Unchecked human sign-off checkboxes remain in $packFile. Watch the .webm video and tick all boxes (- [x]) before merging." }
$branch = git -C $wt rev-parse --abbrev-ref HEAD

# 1. Commit any pending work inside worktree & merge master INTO the worktree first
git -C $wt add .
git -C $wt commit -m "chore($Id): snapshot before master merge" -q 2>$null
git -C $wt merge $TargetBranch --no-edit
if ($LASTEXITCODE -ne 0) {
    git -C $wt merge --abort
    throw "ABORTED: Merge conflict between $Id and master. Resolve inside $wt first; master was NOT touched."
}

# 2. Verify 100% green build + tests INSIDE the worktree BEFORE touching master (scoped to story profile)
$pol = Get-Content "scripts/daemon-policy.json" -Raw | ConvertFrom-Json
$sType = if ($qItem -and $qItem.PSObject.Properties["type"] -and $qItem.type) { $qItem.type } else { "fullstack" }
$prof = if ($pol.profiles.PSObject.Properties[$sType]) { $pol.profiles.$sType } else { $pol.profiles.fullstack }
Push-Location $wt
try {
    if ($prof.requireDotnet) {
        dotnet build GovTechEstimator.slnx --warnaserror -v quiet
        if ($LASTEXITCODE -ne 0) { throw "ABORTED: dotnet build failed inside $wt; master was NOT touched." }
        dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet
        if ($LASTEXITCODE -ne 0) { throw "ABORTED: dotnet test failed inside $wt; master was NOT touched." }
    }
    if ($prof.requireClient) {
        if (-not (Test-Path "src\client\node_modules") -and (Test-Path "E:\dev\govtech-pricing-estimator\src\client\node_modules")) {
            cmd /c mklink /J "src\client\node_modules" "E:\dev\govtech-pricing-estimator\src\client\node_modules" | Out-Null
        }
        npm --prefix src/client run build --silent
        if ($LASTEXITCODE -ne 0) { throw "ABORTED: ng build failed inside $wt; master was NOT touched." }
    }
} finally { Pop-Location }

# 3. Safe merge onto master (guaranteed conflict-free & pre-tested)
$qObj = Get-Content "backlog/queue.json" -Raw | ConvertFrom-Json; $qItem = $qObj.items | Where-Object { $_.id -eq $Id } | Select-Object -First 1; if (-not $TargetBranch) { $TargetBranch = if ($qItem -and $qItem.PSObject.Properties["baseBranch"] -and $qItem.baseBranch) { $qItem.baseBranch } else { "master" } }; git checkout $TargetBranch -q
git merge $branch --no-ff -m "Merge $Id ($branch)"
if ($LASTEXITCODE -ne 0) {
    git merge --abort
    throw "ABORTED: Unexpected merge conflict on master; reverted cleanly."
}

if (Test-Path "specs/reviews/$Id-review-pack.md") { (Get-Content "specs/reviews/$Id-review-pack.md" -Raw).Replace("(videos/", "(../../reviews/videos/") | Set-Content "specs/archive/reviews/$Id-review-pack.md" -Encoding UTF8; Remove-Item "specs/reviews/$Id-review-pack.md" -Force }
$q = Get-Content "backlog/queue.json" -Raw | ConvertFrom-Json
foreach ($i in $q.items) { if ($i.id -eq $Id) { $i.status = "merged" } }
$q | ConvertTo-Json -Depth 6 | Set-Content -Path "backlog/queue.json" -Encoding UTF8

git add specs/ backlog/queue.json
git commit -m "docs(archive): archive $Id review pack and mark merged" -q 2>$null

git worktree remove $wt --force
.\scripts\cleanup-merged.ps1
git push
Write-Host "=== SUCCESS: $Id safely verified in worktree and merged to master ===" -ForegroundColor Green





