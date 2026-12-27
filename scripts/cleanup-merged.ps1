Set-Location "$PSScriptRoot\.."
git worktree prune

$activeWorktrees = @(Get-ChildItem "E:\dev\worktrees" -Directory -ErrorAction SilentlyContinue | ForEach-Object { $_.Name.Replace("-", "") })
$dbs = sqlcmd -S localhost -E -h -1 -W -Q "SET NOCOUNT ON; SELECT name FROM sys.databases WHERE name LIKE 'GovTechEstimator_AB%'"

foreach ($db in $dbs) {
    $db = $db.Trim()
    if ([string]::IsNullOrWhiteSpace($db)) { continue }
    $suffix = $db.Replace("GovTechEstimator_", "")
    if ($activeWorktrees -notcontains $suffix) {
        sqlcmd -S localhost -E -Q "ALTER DATABASE [$db] SET SINGLE_USER WITH ROLLBACK IMMEDIATE; DROP DATABASE [$db];" | Out-Null
        Write-Host "Dropped orphan branch database: $db" -ForegroundColor Yellow
    } else {
        Write-Host "Kept active worktree database:  $db" -ForegroundColor Green
    }
}
