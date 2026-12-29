# AB#1063 — Workstream Schedules, Delivery Phases, Capacity Limits & Payment Milestones
- **Priority**: P1 | **Sponsor**: Delivery Lead & Commercial Director | **Status**: Ready
- **Scope**: `src/Pricing.Domain`, `src/Pricing.Application`, `src/Pricing.Infrastructure`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Resolved Design Decisions
1. **Seat-Based Capacity Invariant**: Each allocation row represents one person/seat; `Allocation.Days` MUST NOT exceed the parent phase/workstream's confirmed `WorkingDays` (`DomainException` -> `400 ProblemDetails`). Multiple people require multiple allocation rows.
2. **Human-Confirmed Working Days**: When `StartDate` and `EndDate` are provided, the system calculates a Mon–Fri suggestion (`SuggestedWorkingDays`), which the estimator confirms or overrides (`WorkingDays`) to account for company all-hands or client shutdown days.
3. **Overlapping Schedules & Encouraged Dates**: Dates are optional (missing dates display a gentle GOV.UK inset advisory rather than blocking Save); overlapping date ranges across phases/workstreams are explicitly allowed and visualized on a timeline summary.
4. **Phases & Payment Milestones**: Workstreams can be partitioned into named Delivery Phases (default `Phase 1`), each optionally carrying a commercial **Payment Milestone** (name + % of contract value, warning if Fixed Price milestones do not total `100%`).

## First-Pass Verification Artifacts (AB-1063)
- **E2E Spec**: `src/client/e2e/ab-1063-walkthrough.spec.ts` (run via `npm --prefix src/client run test:e2e -- e2e/ab-1063-walkthrough.spec.ts --project=feature-walkthrough --output=../../specs/reviews/videos` only; include `data-testid="e2e-caption"` step overlays with 2500ms holds).
- **Screenshots**: `specs/reviews/assets/AB-1063.webm` and `specs/reviews/assets/AB-1063.webm`.
- **Video**: `specs/reviews/videos/ab-1063.webm` (single self-contained walkthrough video for AB-1063 only).
- **Review Pack**: `specs/reviews/AB-1063-review-pack.md` containing `git diff --stat master`, 3-Outcome test proof, and working relative links to all 3 media artifacts.

