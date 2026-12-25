# Change Request: AB#1047 — Angular Component Decomposition & Single-Source Preview API
- **Work Item**: Azure DevOps Story `AB#1047`
- **Scope**: `tests/Pricing.Tests` + `src/Pricing.Api` + `src/client`
## Requirements
1. Add reflection-based `ArchitectureTests.cs` in `tests/Pricing.Tests` enforcing `NET-02` layer boundaries across all `.NET` assemblies.
2. Add `POST /api/estimates/preview` in `EstimatesController` delegating to `PricingCalculator` so live calculations come from one backend source of truth.
3. Decompose the Estimate Builder page into focused standalone components (`RolePaletteComponent`, `WorkstreamBoardComponent`, `CostSummaryComponent`) while keeping all routes, GDS branding, personas, and trilingual support green.
4. Generate `specs/reviews/AB-1047-review-pack.md` with Before/After screenshots.
