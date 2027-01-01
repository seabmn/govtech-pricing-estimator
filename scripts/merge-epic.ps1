param([Parameter(Mandatory=$true)][string]$EpicBranch)
$ErrorActionPreference = "Stop"
Set-Location "$PSScriptRoot\.."

$q = Get-Content "backlog\queue.json" -Raw | ConvertFrom-Json
$openChildren = @($q.items | Where-Object { $_.PSObject.Properties["baseBranch"] -and $_.baseBranch -eq $EpicBranch -and $_.status -ne "merged" })
if ($openChildren.Count -gt 0) {
    $ids = ($openChildren | ForEach-Object { "$($_.id) ($($_.status))" }) -join ", "
    throw "ABORTED: Unmerged child items remain on $EpicBranch : $ids"
}

git checkout $EpicBranch -q
git merge master --no-edit
if ($LASTEXITCODE -ne 0) { git merge --abort; throw "ABORTED: Merge conflict between $EpicBranch and master." }

dotnet build GovTechEstimator.slnx --warnaserror -v quiet
dotnet test tests/Pricing.Tests/Pricing.Tests.csproj --no-build -v quiet
npm --prefix src/client run lint --silent
npm --prefix src/client run build --silent

if (Test-Path 'specs\reviews\frames') { Remove-Item 'specs\reviews\frames\*' -Force -ErrorAction SilentlyContinue; git add -A specs/reviews/frames; git commit -m 'chore(reviews): prune transient PNG frames before epic release' -q 2>$null }
git checkout master -q
git merge $EpicBranch --no-ff -m "Release Epic $EpicBranch to master (Human Sign-Off)"
git branch -d $EpicBranch
git push origin master
Write-Host "=== SUCCESS: Epic $EpicBranch verified and released to master! ===" -ForegroundColor Green
