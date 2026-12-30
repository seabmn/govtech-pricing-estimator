# AB#1070 — Non-Labour Expenses, Cloud Hosting & Pass-Through Costs
- **Priority**: P2 | **Sponsor**: Bid Lead & Finance | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Non-Labour Expenses and Pass-Through Costs

      Scenario: Estimator adds standard-rated cloud hosting with supplier markup
        Given an estimate exists with labour subtotal £10,000.00 and 0% contingency/discount
        When the estimator adds a non-labour item "Azure Staging Environment" for £2,000.00 with 10% markup and 20% UK VAT
        Then the non-labour sell amount equals £2,200.00
        And the estimate Net Total equals £12,200.00 and Gross Total equals £14,640.00

      Scenario: Zero-rated or pass-through expenses exclude VAT when configured
        Given an estimator adds a pass-through item "Client Security Vetting Fee" for £1,000.00 with 0% markup and 0% VAT
        Then £1,000.00 is added to Net Total with £0.00 VAT applied to that line

      Scenario: Negative expense amount or markup is rejected by domain invariants
        When an estimator submits a non-labour expense with amount -£50.00
        Then the API rejects the request with HTTP 400 Bad Request ProblemDetails

