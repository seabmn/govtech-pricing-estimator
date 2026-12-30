# Backlog Queue Lifecycle, Spec Pipeline & Epic Branch States

## 1. Specification Refinement Pipeline (`idea -> draft -> ready`)
1. **`backlog/ideas/AB-XXXX.md`**: Initial Product Owner concept or reviewer suggestion.
2. **`backlog/drafts/AB-XXXX.md`**: Expanded by `.opencode/agents/spec-refiner.md` (`.\scripts\refine-specs.ps1`) with granular `<Resource>.<Action>` RBAC, 3-outcome Gherkin scenarios, and explicit `## Questions for Product Owner` if ambiguous.
3. **`backlog/ready/AB-XXXX.md`**: Promoted via `.\scripts\promote-spec.ps1 -Id AB-XXXX` after human approval.
4. **Immutable In-Flight Contract**: Once a story is claimed (`in_progress`), its `.md` spec is NEVER modified mid-flight. Any newly discovered defects or UX improvements are logged as small net-new child stories (`AB-XXXX-fix-1`) on the same `baseBranch`.

## 2. Queue Statuses (`backlog/queue.json`)
- **`draft`**: Staged in `backlog/drafts/` awaiting `spec-refiner` audit and Product Owner approval before daemon claiming.
- **`pending`**: Ready to be claimed by `scripts/run-daemon.ps1` (ordered by ascending `priority`).
- **`in_progress`**: Claimed by an active worker; automatically reverts to `pending` if `claimedAtUtc` exceeds 60 minutes.
- **`READY FOR REVIEW`**: Passed build, test, lint, live E2E `.webm` walkthrough, and Black-Box Multimodal Reviewer (`[PASS]`). Awaiting human `- [x]` sign-off in `specs/reviews/<ID>-review-pack.md` and `.\scripts\merge-branch.ps1 -Id <ID>`.
- **`ESCALATED`**: Halted fail-closed for human inspection (`dirty_worktree`, `merge_conflict`, `human_decision_required`, `ai_review_rework_cap`, `gate_failed`, `story_timeout`).
- **`merged`**: Verified in worktree, signed off by human, merged (`--no-ff`) into `baseBranch` (`master` or `epic/*`), review pack archived to `specs/archive/reviews/`, and worktree + branch DB dropped.

## 3. Epic Integration Branches (`baseBranch`) & Feature Flags
- Multi-slice features (e.g., `epic/AB-1054-raci`) are sliced into sequential child stories (`AB-1054A`..`D`) sharing `"baseBranch": "epic/AB-1054-raci"`.
- The daemon processes one slice per `baseBranch` at a time so each slice merges cleanly into the epic branch before the next slice branches off it.
- Major new UI routes/capabilities should be gated behind `Microsoft.FeatureManagement` (`Features:<Name>`, `false` in `appsettings.json` until the full epic UX passes human review).
