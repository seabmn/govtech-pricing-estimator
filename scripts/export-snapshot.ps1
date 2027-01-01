$ErrorActionPreference = "Continue"
Set-Location "$PSScriptRoot\.."
$exts = @('.cs','.ts','.html','.scss','.md','.json','.ps1','.yml','.yaml','.bicep','.slnx','.csproj','.js')
$mainFiles = Get-ChildItem "E:\dev\govtech-pricing-estimator" -Recurse -File -ErrorAction SilentlyContinue | Where-Object {
  $_.FullName -notmatch '\\(node_modules|\.git|bin|obj|\.angular|\.vs|dist|test-results|playwright-report|overnight-logs|videos|assets|archive|presentation|concepts|shots|Migrations|mockups)\\' -and
  $exts -contains $_.Extension.ToLower() -and
  $_.Length -lt 102400 -and
  $_.Name -ne 'package-lock.json' -and
  $_.Name -ne 'kitchen-sink.html' -and
  $_.Name -notmatch '^ab-10[4-9]\d-.*\.ts$' -and
  $_.Name -notlike 'screenshots*.ts'
} | ForEach-Object { "=== $($_.FullName) ==="; Get-Content $_.FullName -Raw }
$mockupDocs = Get-ChildItem "E:\dev\govtech-pricing-estimator\specs\mockups\*.md" -ErrorAction SilentlyContinue | ForEach-Object { "=== $($_.FullName) ==="; Get-Content $_.FullName -Raw }
$starterFiles = Get-ChildItem "E:\dev\govtech-agentic-starter\README.md", "E:\dev\govtech-agentic-starter\backlog\queue.json", "E:\dev\govtech-agentic-starter\docs\ARCHITECTURE-BLUEPRINT.md" -ErrorAction SilentlyContinue | ForEach-Object { "=== $($_.FullName) ==="; Get-Content $_.FullName -Raw }
$wtSummary = Get-ChildItem "E:\dev\worktrees" -Directory -ErrorAction SilentlyContinue | ForEach-Object { $wt = $_.FullName; "=== WORKTREE: $($_.Name) ==="; "--- git status -s ---"; (cmd /c "git -C `"$wt`" status -s 2>nul" | Out-String); "--- git diff --stat master ---"; (cmd /c "git -C `"$wt`" diff --stat master 2>nul" | Out-String); Get-ChildItem "$wt\specs\reviews" -Recurse -Include "*-review-pack.md","*-ai-review.md","*-handoff.md","*-manifest.json" -ErrorAction SilentlyContinue | ForEach-Object { "--- $($_.FullName) ---"; Get-Content $_.FullName -Raw } }
$all = ($mainFiles + $mockupDocs + $starterFiles + $wtSummary) -join "`r`n"
Set-Content -Path "E:\dev-source-snapshot.txt" -Value $all -Encoding UTF8
Set-Clipboard -Value $all
$b = (git rev-parse --abbrev-ref HEAD).Trim(); Write-Host "Branch: $b | Exported $([math]::Round($all.Length/1KB, 1)) KB to E:\dev-source-snapshot.txt and copied to clipboard!" -ForegroundColor Green
