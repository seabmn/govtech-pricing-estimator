param([switch]$Force)
if ($env:ASPNETCORE_ENVIRONMENT -and $env:ASPNETCORE_ENVIRONMENT -ne "Development") {
    throw "Refusing to reset database outside Development environment."
}
Set-Location "$PSScriptRoot\.."
dotnet ef database drop --force --project src/Pricing.Infrastructure --startup-project src/Pricing.Api
dotnet ef database update --project src/Pricing.Infrastructure --startup-project src/Pricing.Api
Write-Host "Local Development database cleanly rebuilt from master migrations." -ForegroundColor Green
