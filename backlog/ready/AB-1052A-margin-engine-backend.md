### AB#1052A — Blended Rate Cards, Internal Cost & Margin Engine (Backend/API)
* **Priority:** P1 | **Sponsor:** Commercial Director | **Status:** Ready | **Base Branch:** epic/AB-1052-commercial-core
* **Type:** backend | **Needs AI Review:** false
* **Scope:** src/Pricing.Domain, src/Pricing.Application, src/Pricing.Infrastructure, src/Pricing.Api, tests/Pricing.Tests
* **Granular RBAC:**
  * CommercialDirector: Estimates.Read, Estimates.Write, RateCards.Publish, Margin.Override
  * DeliveryManager: Estimates.Read, Estimates.Write, Margin.View (Discount capped at 10%)
  * BidViewer: Estimates.Read
#### Requirements
1. Extend RoleRates, PricingCalculator, EstimateDto, and EF Core SQL Server 2025 schema (`[Precision(18, 2)]` + non-destructive migration) to track Internal Cost Rate (GBP/day), Customer Sell Rate (GBP/day), optional Blended Customer Day Rate mode, TotalInternalCost, GrossMarginAmount, and GrossMarginPercent (`MidpointRounding.AwayFromZero`).
2. Enforce DeliveryManager 10% discount cap (`409 Conflict` ProblemDetails) and BidViewer read-only (`403 Forbidden` ProblemDetails).
3. Verify via `dotnet build --warnaserror` and xUnit tests in `tests/Pricing.Tests` covering Valid margin calculation, Low-margin threshold flag (< 25.00%), `409 Conflict`, and `403 Forbidden`.
