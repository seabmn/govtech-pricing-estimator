param([string]$HtmlPath, [string]$SubDir = "general")
Set-Location "$PSScriptRoot\.."
$env:MOCK_URI = ([System.Uri](Resolve-Path $HtmlPath).Path).AbsoluteUri
$env:MOCK_OUTDIR = "specs/mockups/shots/$SubDir"
node scripts\snap-mock.cjs
Start-Process (Resolve-Path "specs\mockups\shots\$SubDir").Path
