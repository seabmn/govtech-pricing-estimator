# AB#1102 — Stakeholder Roadmap Portal & AI Idea Refinement Co-Pilot (`/roadmap`)
- **Priority**: P3 | **Sponsor**: Innovation & Product Management | **Status**: Idea
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`
## Requirements
1. **Live Backlog Roadmap (`/roadmap`)**: Render grouped GOV.UK cards (`Merged on master`, `Active Epics`, `Drafts Awaiting Approval`, `Backlog Ideas`) sourced from `GET /api/roadmap` (`backlog/queue.json` + specs).
2. **Interactive AI Idea Co-Pilot & `.md` Upload**: Allow stakeholders to type a new feature idea or upload a `.md` brief (`.gt-file-drop`), invoking `POST /api/roadmap/ideate` (using `GEMINI_API_KEY` or deterministic similarity fallback) to check for duplicate stories, surface architectural/RBAC conflicts against existing `specs/`, and co-author a 3-outcome Gherkin draft in a sandboxed `IdeaSubmissions` store (never mutating Git or triggering daemon runs from the web endpoint).
