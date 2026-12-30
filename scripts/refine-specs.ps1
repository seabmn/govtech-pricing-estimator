param([string[]]$Ids = @(), [string]$Model = "google/gemini-3.1-flash-lite")
Set-Location "$PSScriptRoot\.."
New-Item -ItemType Directory -Force -Path "backlog\drafts", "overnight-logs" | Out-Null

foreach ($varName in @("GOOGLE_GENERATIVE_AI_API_KEY", "GEMINI_API_KEY")) {
    if (-not [Environment]::GetEnvironmentVariable($varName, "Process")) {
        $u = [Environment]::GetEnvironmentVariable($varName, "User")
        if (-not $u) { $u = [Environment]::GetEnvironmentVariable("GEMINI_FREE_KEY", "User") }
        if ($u) { [Environment]::SetEnvironmentVariable($varName, $u, "Process") }
    }
}

Get-ChildItem "backlog\ideas\*.md" -ErrorAction SilentlyContinue | ForEach-Object {
    $dest = "backlog\drafts\$($_.Name)"
    if (-not (Test-Path $dest)) { Copy-Item $_.FullName $dest -Force }
}

$drafts = Get-ChildItem "backlog\drafts\*.md" -ErrorAction SilentlyContinue | Where-Object {
    if ($Ids.Count -eq 0) { return $true }
    foreach ($prefix in $Ids) { if ($_.Name -like "$prefix*") { return $true } }
    return $false
}

foreach ($d in $drafts) {
    $content = Get-Content $d.FullName -Raw
    if ($content -match "Refiner Status\*\*:\s*READY FOR PO APPROVAL" -and $Ids.Count -eq 0) {
        Write-Host "[SKIP] Already refined: $($d.Name)" -ForegroundColor DarkGray
        continue
    }
    Write-Host "=== Refining $($d.Name) on $Model ===" -ForegroundColor Cyan
    $prompt = "Use the spec-refiner agent instructions in .opencode/agents/spec-refiner.md to audit and upgrade backlog/drafts/$($d.Name) in place. Read backlog/BACKLOG.md, specs/requirements.md, and relevant Domain/Application files first so every endpoint, granular Resource.Action permission, persona, and Gherkin scenario is exact."
    opencode run --agent spec-refiner -m $Model --dir "$PWD" $prompt
    Start-Sleep -Seconds 3
}

Write-Host "`n=== SPEC REFINEMENT SUMMARY ===" -ForegroundColor Green
Get-ChildItem "backlog\drafts\*.md" | ForEach-Object {
    $raw = Get-Content $_.FullName -Raw
    $st = if ($raw -match "NEEDS HUMAN DECISION") { "NEEDS HUMAN DECISION" } elseif ($raw -match "READY FOR PO APPROVAL") { "READY FOR PO APPROVAL" } else { "UNREFINED" }
    Write-Host ("{0,-48} -> {1}" -f $_.Name, $st)
}

