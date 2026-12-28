# AB#1055 — CSV & Markdown Bid Proposal Export (Customer vs. Internal Redaction)
- **Priority**: P2 | **Sponsor**: Bid Lead | **Status**: Ready
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Requirements
1. Add `GET /api/estimates/{id}/export?format=csv|md` returning a downloadable `.csv` or `.md` bid schedule including Estimate Title, Rate Card Version (`v1.0`), Commercial Model, Workstream/Phase breakdown, totals, and RACI summary (if present).
2. **Role-Based Margin Redaction**: When requested by `BidViewer` or `DeliveryManager` (or with `?audience=customer`), automatically strip supplier internal cost rates and gross margin GBP/% columns so commercial margins are never leaked into client tender submissions; include internal cost & margin only for `CommercialDirector` (`?audience=internal`).
3. Add accessible GOV.UK export buttons (**Download CSV**, **Download Markdown**) on `/builder` and `/estimates`, localized across `en-GB`, `cy-GB`, and `gd-GB`.

## Behavioral Gherkin Scenarios

    Feature: Role-Aware Bid Proposal Export (CSV & Markdown)

      Scenario: Delivery Manager exports customer-safe CSV without internal margins
        Given a saved estimate exists with internal cost rates and a 28% gross margin
        And the active persona is "DeliveryManager"
        When they request GET "/api/estimates/{id}/export?format=csv"
        Then the response returns HTTP 200 with Content-Type "text/csv"
        And the CSV includes the Rate Card Version, role days, sell rates, and Gross Total
        And the CSV does NOT contain internal supplier cost rates or gross margin figures

      Scenario: Commercial Director exports internal Markdown proposal with margin breakdown
        Given the active persona is "CommercialDirector"
        When they request GET "/api/estimates/{id}/export?format=md&audience=internal"
        Then the Markdown table includes Internal Cost, Gross Margin (£), and Gross Margin (%)

      Scenario: Non-privileged role requesting internal audience export is forbidden
        Given the active persona is "BidViewer"
        When they request GET "/api/estimates/{id}/export?format=csv&audience=internal"
        Then the API rejects the request with HTTP 403 Forbidden ProblemDetails

