# Global Standard Working Practices (Lean RPD Protocol)
Execute this lifecycle for every decision request while minimizing tool turns:
1. **Branch:** Create and checkout `feat/<story-id>-<slug>` from `master`.
2. **Read Relevant Standard Only:** Read `.opencode/standards/dotnet-csharp.md` for C# changes, `.opencode/standards/angular-ui.md` for UI changes, plus `.opencode/standards/security.md` whenever touching API, persistence, config, or user inputs, and local `AGENTS.md`.
3. **Before Screenshot (UI changes only):** Capture `specs/reviews/assets/<STORY-ID>-before.png` via Playwright before editing `src/client`.
4. **Spec Update First:** Update `specs/*.md` cleanly (never delete existing `Resolved Decisions`).
5. **Scoped Code Generation:** Regenerate ONLY the minimal files required by the spec change.
6. **Batched Verification:** Run `dotnet build GovTechEstimator.slnx --warnaserror ; dotnet test tests/Pricing.Tests/Pricing.Tests.csproj` in one bash call (and `npm run build ; npm run test:e2e` in `src/client` if UI changed; max 2 retry attempts).
7. **After Screenshot (UI changes only):** Capture `specs/reviews/assets/<STORY-ID>-after.png` via Playwright after tests pass.
8. **Write Story-Scoped Review Pack:** Create `specs/reviews/<STORY-ID>-review-pack.md` containing:
   - **1. Specification Delta:** Summary + `git diff specs/` output.
   - **2. Architectural & Blast-Radius Impact:** `git diff --stat` and list of untouched projects.
   - **3. Per-Project Breakdown:** Files changed and rationale per modified project.
   - **4. Standards Compliance Audit:** Explicit `[PASS]`/`[WARNING]`/`[BLOCKER]` checklist citing `NET-01`..`NET-05` / `ANG-01`..`UI-05`.
   - **5. Visual Before & After (UI changes only):** Relative Markdown image links to `assets/<STORY-ID>-before.png` and `assets/<STORY-ID>-after.png`.
   - **6. Live Verification & Human Sign-Off Checklist:** How to test locally + clean unchecked `- [ ]` review checkboxes (never pre-check human sign-off boxes).

---
# Project Overrides: GovTech Pricing Estimator
Inherits global standards from `~/.config/opencode/AGENTS.md` and `~/.config/opencode/standards/*.md`.

## Solution Topology & Blast-Radius Overrides
- `src/Pricing.Domain`: Pure C# domain models and `PricingCalculator`.
- `src/Pricing.Application`: Use-case services and DTOs.
- `src/Pricing.Infrastructure`: EF Core `EstimatorDbContext` targeting SQL Server 2025 (`Server=localhost;Database=GovTechEstimator;Trusted_Connection=True;TrustServerCertificate=True`).
- `src/Pricing.Api`: Thin ASP.NET Core controllers.
- `src/client`: Angular SPA (`http://localhost:4200`).



## Strict Review Pack Evidence Gate
- NEVER write `N/A` in **Section 5 (Visual Before & After)** for any story touching `src/client`; you MUST capture real Playwright `before.png` and `after.png` screenshots (`1280x800` and `375x812`) and embed them with unquoted Markdown image links (`![Before](assets/AB-XXXX-before.png)`).
- NEVER modify or re-save screenshot assets belonging to earlier `AB-*` stories.
- **Section 2** MUST include verbatim `git diff --stat` output, and **Section 4** MUST include actual `dotnet test` and `npm run test:e2e` pass counts (plus `@code-reviewer` findings).
- Every Markdown image link (`![...](assets/...)`) in `specs/reviews/AB-XXXX-review-pack.md` MUST correspond to an actual, non-empty `.png` file committed inside `specs/reviews/assets/`.
- NEVER write `(Pending run)` or placeholders for test counts—you MUST execute `dotnet test` and `npm run test:e2e` and paste the actual pass counts and `git diff --stat master` output.

## Hypothesis-Driven Debugging Protocol (Mandatory on Any Test Failure)
When any unit or E2E test fails, NEVER make speculative edits in a loop. You MUST:
1. **Capture Telemetry**: Inspect the exact stack trace, `error-context.md`, browser console/page errors, and network requests/responses.
2. **Rank Hypotheses**: Write down 3–4 ranked, falsifiable root-cause hypotheses in your reasoning before editing code.
3. **Empirically Isolate**: Verify the top hypothesis against the actual code/DOM/network trace first, apply one targeted fix, and re-run the failing test.

## Database Isolation & Migration Merge Rule
- **Isolated Test & Branch Databases**: Never run feature branches or automated tests against the shared `GovTechEstimator` dev database; always use branch-specific `ConnectionStrings__DefaultConnection` or isolated test databases (`GovTechEstimator_Tests` / SQLite `:memory:`).
- **Snapshot Conflict Resolution**: If merging `master` causes a conflict in `EstimatorDbContextModelSnapshot.cs`, NEVER hand-edit `.Designer.cs` files—keep `master`'s snapshot, remove the unmerged branch migration, and regenerate it via `dotnet ef migrations add`.
- **Artifacts & Evidence Links in Review Packs**:
  - **Section 4 (Standards & Coverage)**: Link to the local clickable HTML coverage report (`[Coverage Report](../../artifacts/coverage-report/index.html)`) once `AB#1086` is active.
  - **Section 5 (Visual Before & After + Videos)**: In addition to `before.png` and `after.png`, link any recorded Playwright `.webm` acceptance walkthrough videos (`[Acceptance Video](../../src/client/test-results/...)`) or failure videos (`## Escalation Summary`).

- **3-Outcome Behavioral Coverage (Happy, Empty/Warning, Error)**: Every UI/API feature and Gherkin specification MUST explicitly handle and test three outcomes: (1) **Valid / Populated** success state, (2) **Empty / Zero-Records / Warning** state (never a silent dead button when [] is returned), and (3) **Invalid / Forbidden (400/403/409)** error banner state.

- **No External Window Spawning**: Never call Start-Process or Invoke-Item (which spawn external terminal windows or Windows .ps1 file-association dialogs); run E2E tests directly inside src/client (
pm run test:e2e) so Playwright's built-in webServer manages the server lifecycle cleanly.

## First-Pass Definition of Done (Zero-Rework Standard)
Every story or defect branch MUST satisfy ALL of the following before writing `specs/reviews/<ID>-review-pack.md`:
1. **Real Execution Only**: Never write `"Assumed pass"`, `"(Pending run)"`, or placeholder text. Every build, test, lint, and Playwright command in the review pack must reflect an actual exit-code-0 run in this worktree.
2. **Story-Scoped Captioned E2E Video (`UI-18`)**: Write ONLY `src/client/e2e/<id-lower>-walkthrough.spec.ts` (do NOT run the full E2E suite) using a burned-in step caption banner (`data-testid="e2e-caption"`, `800ms` holds per step) demonstrating all 3 behavioral outcomes (Valid success, Empty/Warning state, and Invalid/Forbidden error banner). Copy ONLY this story's `.webm` to `specs/reviews/videos/<id-lower>.webm`.
3. **Clean Before & After Screenshots**: Capture `specs/reviews/assets/<ID>-before.png` and `specs/reviews/assets/<ID>-after.png` on the target UI view. Do NOT modify or add unrelated PNGs or videos from other stories.
4. **Strict UTF-8 (No Mojibake)**: All `.ts`, `.html`, `.cs`, and `.md` files must be saved as clean UTF-8 without BOM; never introduce mojibake (`â€”`, `Â©`, `Ã `).
5. **Self-Contained Review Pack**: `specs/reviews/<ID>-review-pack.md` must include `git diff --stat master`, exact API/DB verification output, and relative markdown links to `<ID>-before.png`, `<ID>-after.png`, and `videos/<id-lower>.webm` so the Product Owner can sign off without booting the branch.

## Playwright E2E Execution Rule (Zero-Timeout / Zero-Port-Conflict)
- **Never start `ng serve` or `npm start` manually in a foreground shell command** (it blocks until the 120s shell timeout and dies).
- **Always execute Playwright from `src/client`** so `src/client/playwright.config.ts` boots its own `webServer` automatically:
  `npm --prefix src/client exec -- playwright test e2e/<id-lower>-walkthrough.spec.ts`
- Never pass `--project=chromium` or run `npx playwright test` from the repository root.

## Exact Walkthrough Video Command (Use `--project=feature-walkthrough`)
- Never run `npx playwright` from the repo root (it loads a global binary and throws `test.describe() was called where it shouldn't be`).
- Always run from `src/client` using the pre-configured `feature-walkthrough` project (`video: 'on'`):
  `npm --prefix src/client exec -- playwright test e2e/<id-lower>-walkthrough.spec.ts --project=feature-walkthrough --output=../../specs/reviews/videos`
- Copy the resulting `video.webm` to `specs/reviews/videos/<id-lower>.webm` and remove the temporary subfolder.

## Edit Tool Anti-Thrashing Rule (Token Conservation)
- Never call `Edit` more than **once** on the same file if `oldString` fails to match (CRLF vs. LF or indentation mismatch).
- If `Edit` fails once on a file (such as `i18n.ts` or `requirements.md`), immediately `Read` the full file once and use `Write` to replace the complete file cleanly in a single tool call.
