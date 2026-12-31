# AB#1100 — Re-Price / Upgrade Existing Estimate Onto Latest Rate Card Version
- **Priority**: P2 | **Sponsor**: Commercial Director & Bid Lead | **Status**: Idea
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Expose `POST /api/estimates/{id}/reprice-latest` (and a **"Clone & Re-Price to Latest Rate Card"** button on `/estimates` and `/builder`) that clones an existing estimate's workstream allocations onto the newest active `RateCardVersion` (`v1.x`).
2. Recalculate all line items and totals using the latest SFIA day rates and display a side-by-side before/after variance summary (`Previous Rate Card vs. Latest Rate Card`) with a GOV.UK confirmation banner.
