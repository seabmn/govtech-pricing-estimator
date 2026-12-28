# Response to Independent Agentic Engineering Review (28 Dec 2026)

**Branch:** `feat/harness-p0-hardening` (awaiting human review before merge to `master`)  
**Authorization Compliance:** Daemon was **not** started; no billing changes, cloud model deployments, merges to `master`, or database deletions were performed.

---

## 1. Gap Assessment Against Live Repository & P0 Remediation Summary

| Finding | Status Before Branch | Remediation Implemented on `feat/harness-p0-hardening` | Verification |
|---|---|---|---|
| **P0-01** (Quota cap & request counting) | `queue.json` had `dailyCapPerModel: 10000`; `daemon-policy.json` was not loaded by `run-daemon.ps1`. | Set conservative `dailyCapPerModel: 450` (for ~500 RPD free tier) in both `daemon-policy.json` and `queue.json`; loaded policy at startup via `Test-DaemonPolicy`; labelled `quota-state.json` accounting explicitly as `estimated_cli_markers`. | Verified by `tests/harness.tests.ps1` (Test 1 & Test 2). |
| **P0-02** (Wait-until-reset & RPD vs. RPM) | Daemon claimed `in_progress` before checking quota and treated transient 429s as full-day RPD exhaustion. | Moved `Get-AvailableModel` **before** `Claim-NextPendingStory`; added `Get-SecondsUntilPacificMidnight` wait-until-reset; separated daily RPD markers (`RequestsPerDay`) from transient RPM/TPM `429` backoff (`65s` sleep without incrementing `retries` or disabling the model for the day). | Verified in `scripts/run-daemon.ps1` main loop. |
| **P0-03** (Video evidence substitution) | `Test-WorktreeGates` copied the largest `.webm` if `<id>.webm` was missing. | **Deleted fallback copy completely.** Requires `LastWriteTimeUtc >= $RunStartedUtc`, `Length > 1024`, valid WebM EBML header (`1A 45 DF A3`), and writes `specs/reviews/videos/<id>-manifest.json` (`storyId`, `commitSha`, `recordedAtUtc`, `sizeBytes`). | Verified by `tests/harness.tests.ps1` (Test 3). |
| **P0-04** (Side-effect & commit exit codes) | `git add` and `git commit` exit codes were unchecked; review pack freshness was unchecked. | Added `$LASTEXITCODE` checks on both `git add` and `git commit` before `READY FOR REVIEW`; added `$packItem.LastWriteTimeUtc -lt $RunStartedUtc` staleness check. | Verified by `tests/harness.tests.ps1` (Test 4). |
| **P0-05** (Financial/allowlist fail-closed) | `daemon-policy.json` (`maxAzureSpendGbp: 15`) conflicted with `run-daemon.ps1` (`10.0` / `"GBP 5.00"`). | Enforced fail-closed `allowedModels` allowlist (`google/gemini-3.5-flash-lite`, `google/gemini-3.1-flash-lite` only) at daemon startup (`Test-DaemonPolicy`) and removed misleading Azure spend cap strings from the free-tier worker. | Verified by `tests/harness.tests.ps1` (Test 1 & Test 2). |
| **P0-06** (Atomic queue & clean-tree preflight) | Direct `Set-Content` queue writes, unchecked mutex acquisition, and destructive reset/merge on existing worktrees. | Added `Write-JsonAtomic` (`.tmp` + `Move-Item -Force`), strict `$acq` mutex checks, fail-closed `dirty_worktree` & `merge_conflict` escalation without discarding uncommitted files, and `taskkill /T /F` process-tree cleanup. | Verified by `tests/harness.tests.ps1` (Test 4). |
| **P2-01** (Operating baseline) | Conflicting RPD numbers (`325`, `500`, `650`, `1,000`, `2,000`) across docs. | Created `docs/OPERATING-BASELINE.md` separating observed provider limits (~500 RPD), configured safety caps (450 est. requests/day), and historic figures. | Committed in `docs/OPERATING-BASELINE.md`. |

---

## 2. Where We Agree vs. Contextual Nuances

- **Full Agreement:** Every P0 finding identified a real gap in the submitted snapshot—especially `dailyCapPerModel: 10000`, claiming before quota checks, the largest-`.webm` fallback copy, unchecked `git commit` exit codes, and unconsumed `daemon-policy.json`.
- **Contextual Notes for P1/P2:**
  - `X-Active-Persona` is explicitly a **synthetic demo persona switcher** until `AB-1074` (Entra ID Auth) is implemented and will be labelled as synthetic simulation in the January slides.
  - All January 4 and January 11 presentation deliverables will be tagged with explicit status badges (**Implemented & Verified** vs. **Planned Milestone**) before presentation.

---

## 3. Remaining Risks & Next Supervised Step

- **Remaining Risk:** Request counting still relies on estimated CLI tool markers (`estimated_cli_markers`) because Google AI Studio's CLI wrapper does not expose raw HTTP response headers in stdout; the conservative `450/500` ceiling and immediate `RequestsPerDay` circuit breaker mitigate overruns.
- **Next Step (Awaiting Human Authorization):** Review `git diff master..feat/harness-p0-hardening`, merge to `master`, and run **one supervised story (`AB-1089`)** before enabling unattended batches.
