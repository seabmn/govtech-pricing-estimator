# Backlog Queue Lifecycle & Epic Branch States (`backlog/queue.json`)

## Item Statuses
- **`pending`**: Ready to be claimed by `scripts/run-daemon.ps1` (ordered by ascending `priority`).
- **`in_progress`**: Claimed by an active worker; automatically reverts to `pending` if `claimedAtUtc` exceeds 60 minutes.
- **`READY FOR REVIEW`**: Passed all build, test, lint, live E2E `.webm` walkthrough, and Black-Box AI Reviewer (`[PASS]`) gates. Awaiting human `- [x]` sign-off in `specs/reviews/<ID>-review-pack.md` and `.\scripts\merge-branch.ps1 -Id <ID>`.
- **`ESCALATED`**: Halted fail-closed for human inspection (check `lastReason`: `dirty_worktree`, `merge_conflict`, `human_decision_required`, `ai_review_rework_cap`, `gate_failed`, or `story_timeout`).
- **`merged`**: Verified in worktree, signed off by human, merged (`--no-ff`) into `baseBranch` (`master` or `epic/*`), review pack archived to `specs/archive/reviews/`, and worktree + branch DB dropped.

## Epic Integration Branches (`baseBranch`)
- Large features (e.g., `epic/AB-1054-raci`) are sliced into sequential child stories (`AB-1054A`..`D`) sharing `"baseBranch": "epic/AB-1054-raci"`.
- The daemon processes one slice per `baseBranch` at a time so each slice merges cleanly into the epic branch before the next slice branches off it.
- Once all slices merge into `epic/AB-1054-raci`, a final human sign-off merges `epic/AB-1054-raci` into `master`.
