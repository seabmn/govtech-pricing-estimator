# AB#1093 — Multi-Role RACI Assignments (1..* R, 1..1 A, 0..* C/I) & Strict Governance
- **Priority**: P2 | **Sponsor**: Assurance Lead | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Behavioral Gherkin Scenarios

    Feature: Multi-Role RACI Multiplicity Rules

      Scenario: Estimator assigns multiple Responsible, Consulted, and Informed roles per deliverable
        Given an estimate open in "/raci"
        When the user assigns both "Senior Dev" and "UX Designer" as Responsible (R) and "Principal Architect" as Accountable (A)
        Then all assigned roles persist in SQL Server and render as removable GOV.UK tags

      Scenario: Auditor enforces strictly one Accountable (1..1) and at least one Responsible (1..*)
        Given a deliverable has 0 Responsible roles or more than 1 Accountable role
        When the user runs the RACI Audit
        Then the auditor flags the exact multiplicity violation
