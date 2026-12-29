# 03 — Product Owner & Delivery Lead Operating Workflow

> **Audience**: Product Owners, Delivery Managers, Business Analysts, and Scrum Masters  
> **Core Principle**: You do not need to open a C# or TypeScript file in an IDE to steer full-stack delivery—your leverage comes from **3-outcome Gherkin specifications**, **visual `.webm` walkthrough review**, and **turning every live defect into a permanent standard**.

---

## 1. The 4-Step Zero-IDE Governance Loop
1. **Author 3-Outcome Gherkin Specs (`backlog/ready/AB-XXXX.md`)**:
   - Every feature or defect spec defines three explicit scenarios: **(1) Valid / Populated**, **(2) Empty / Zero-Records / Warning**, and **(3) Invalid / Forbidden (`400`/`403`/`409`)**.
   - *Why it matters*: Without Outcome 2 (`[]`), agents routinely build buttons that send a `200 OK` HTTP request and render nothing on screen (`AB#1054` RACI Audit, `AB#1061` Audit History).
2. **Execute Supervised Batches (`scripts/run-daemon.ps1`)**:
   - Run sequential priority batches (`.\scripts\run-daemon.ps1 -MaxStories 3`) inside isolated worktrees (`E:\dev\worktrees\AB-XXXX`) and isolated SQL databases (`GovTechEstimator_ABXXXX`).
   - Use the cooperative 2-second abort (`New-Item "overnight-logs\STOP"`) whenever you want to pause cleanly with zero data loss and an automatic `<ID>-handoff.md` snapshot.
3. **Inspect Video Evidence & Code Diff Before Merge (Never Trust Self-Certification)**:
   - Watch `specs/reviews/videos/<id-lower>.webm` (burned-in captions at `top: 12px`, `2500ms` holds) and verify `git diff --stat master`.
   - Real defects caught only by human video inspection: missing `govuk-frontend` JS initialization (`AB#1048`), unlabeled inputs (`AB#1067`), double-encoded Gaelic UTF-8 accents (`AB#1089`), and hollow test-only submissions (`AB#1063`).
   - Tick every `- [x]` checkbox in `specs/reviews/<ID>-review-pack.md`—`scripts/merge-branch.ps1` blocks merging until all boxes are checked.
4. **Convert Every Defect Into a Repository Standard**:
   - Never rely on one-off chat corrections; codify every visual or behavioral catch into `.opencode/standards/*.md` (`ANG-01..05`, `UI-01..10`) so every future story inherits it automatically.

---

## 2. Managing Delivery Velocity Across Waves
- **Greenfield Wave 0 (6–8 merged stories/day)**: Fast scaffolding of standalone routes, entities, and initial GDS chrome.
- **Brownfield Wave 1 (1–2 merged stories/day)**: Integration into a 5-project `.NET` solution + trilingual Angular SPA + live SQL E2E walkthroughs. Plan sprint capacity around verification and human review bandwidth rather than raw AI coding speed.
