# AB#1063 — Workstream Schedules, Delivery Phases, Capacity Limits & Payment Milestones
- **Priority**: P1 | **Sponsor**: Delivery Lead & Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Resolved Design Decisions
1. **Seat-Based Capacity Invariant**: Each allocation row represents one person/seat; therefore `Allocation.Days` MUST NOT exceed the parent phase/workstream's confirmed `WorkingDays` (`DomainException` -> `400 ProblemDetails`). Multiple people require multiple allocation rows.
2. **Human-Confirmed Working Days**: When `StartDate` and `EndDate` are provided, the system calculates a Mon–Fri suggestion (`SuggestedWorkingDays`), which the estimator confirms or overrides (`WorkingDays`) to account for company all-hands or client shutdown days.
3. **Overlapping Schedules & Encouraged Dates**: Dates are optional (missing dates display a gentle GOV.UK inset advisory rather than blocking Save); overlapping date ranges across phases/workstreams are explicitly allowed and visualized on a timeline summary.
4. **Phases & Payment Milestones**: Workstreams can be partitioned into named Delivery Phases (default `Phase 1`), each optionally carrying a commercial **Payment Milestone** (name + % of contract value, warning if Fixed Price milestones do not total `100%`).

## Behavioral Gherkin Scenarios
```gherkin
Feature: Delivery Phases, Confirmed Working Days, Seat Capacity & Payment Milestones

  Scenario: Single allocation row cannot exceed confirmed phase working days
    Given "Alpha - Phase 1" has 20 human-confirmed working days
    When an estimator allocates 25 days to a single Senior Dev row
    Then the API rejects the allocation with HTTP 400 ProblemDetails
    And allocating two separate Senior Dev rows of 15 days and 10 days succeeds

  Scenario: Computer suggests Mon-Fri working days and human overrides
    Given "Discovery" has StartDate "2027-01-04" and EndDate "2027-01-15"
    Then the UI suggests 10 working days
    When the estimator overrides confirmed working days to 9 due to an all-hands day
    Then 9 working days is persisted and used as the seat capacity ceiling

  Scenario: Overlapping phases and payment milestones validate cleanly
    Given "Alpha - Phase 1: Core MVP" ends "2027-03-31" with a 40% payment milestone
    And "Beta - Phase 1" starts "2027-03-15" with a 60% payment milestone
    Then the overlapping schedule saves cleanly and milestone percentages total 100%

