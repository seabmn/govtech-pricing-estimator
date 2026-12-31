# AB#1101 — Editable Draft SFIA Rate Card Rates & Publish Lock Workflow (`/rate-card`)
- **Priority**: P2 | **Sponsor**: Commercial Director | **Status**: Idea
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. Allow `CommercialDirector` (`RateCards.Edit = true`) to create an **Editable Draft** rate card version (`IsLocked = false`), edit individual SFIA role day rates inline (`PUT /api/rate-card-versions/{id}/rates`), and then explicitly click **"Lock & Publish Rate Card"** (`POST /api/rate-card-versions/{id}/publish`) so rates become immutable once active for bidding.
2. Keep `BidViewer` and `DeliveryManager` strictly read-only (`403 Forbidden` on `PUT`/`POST`).
