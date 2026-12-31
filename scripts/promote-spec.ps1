param([Parameter(Mandatory=$true)][string]$Id, [int]$Priority = 1)
Set-Location "$PSScriptRoot\.."
$draft = Get-ChildItem "backlog\drafts\$Id*.md" -ErrorAction SilentlyContinue | Where-Object { $_.Name -notlike "*-spec-critique.md" } | Select-Object -First 1
if (-not $draft) { throw "Draft not found in backlog/drafts/ for $Id" }
$raw = Get-Content $draft.FullName -Raw
if ($raw -match "NEEDS HUMAN DECISION") { throw "ABORTED: $Id still has 'NEEDS HUMAN DECISION'. Resolve open questions first." }

$readyDest = "backlog\ready\$($draft.Name)"
Move-Item $draft.FullName $readyDest -Force
$ideaFile = "backlog\ideas\$($draft.Name)"
if (Test-Path $ideaFile) { Remove-Item $ideaFile -Force }

$q = Get-Content "backlog\queue.json" -Raw | ConvertFrom-Json
$found = $false
foreach ($i in $q.items) {
    if ($i.id -eq $Id) {
        $i.status = "pending"
        $i.priority = $Priority
        $i.spec = "backlog/ready/$($draft.Name)"
        $found = $true
    }
}
if (-not $found) {
    $num = [int]($Id -replace '[^0-9]', '')
    $slug = ($draft.BaseName -replace "^$Id-", "")
    $q.items += [PSCustomObject]@{
        id = $Id; priority = $Priority; status = "pending"; baseBranch = "master"
        branch = "feat/$Id-$slug"; spec = "backlog/ready/$($draft.Name)"
        port = (5000 + ($num % 100)); type = "fullstack"; needsAiReview = $true; retries = 0; lastReason = ""
    }
}
$q | ConvertTo-Json -Depth 6 | Set-Content -Path "backlog\queue.json" -Encoding UTF8
Write-Host "[PROMOTED] $Id -> $readyDest (status: pending, priority: $Priority)" -ForegroundColor Green

