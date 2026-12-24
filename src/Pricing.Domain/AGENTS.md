# Pricing.Domain Rules
- Every currency amount, day rate, percentage, and total MUST use `decimal` (never `double` or `float`).
- Round currency outputs to 2 decimal places using `MidpointRounding.AwayFromZero`.
- Do not add external NuGet packages to `Pricing.Domain.csproj`.
