# AB#1084 — In-App AI Bid Co-Pilot & Omission Reviewer Sidecar
- **Priority**: P2 | **Sponsor**: Bid Lead & Delivery Director | **Status**: Ready
- **Scope**: `src/Pricing.Application`, `src/Pricing.Api`, `src/client`, `tests/Pricing.Tests`

## Architecture & Safety Rules
1. **Zero LLM Arithmetic**: All pricing, margin, and discount mutations MUST execute through `Pricing.Application` services (`PricingCalculator`), never via LLM-generated numbers.
2. **Graceful Offline / Deterministic Fallback**: Configure via `Microsoft.Extensions.AI` (`IChatClient`) using environment-configured API keys; when no API key is configured in local/CI environments, fall back deterministically to the rule-based Bid Assurance & Omission Analyzer so E2E tests and offline demos work reliably with zero external network calls.
3. **RBAC Enforcement**: Enforce active persona permissions (`CanSave`, `MaxDiscount`) on every chat-triggered mutation.

## Behavioral Gherkin Scenarios

    Feature: In-App AI Bid Co-Pilot and Omission Reviewer Sidecar

      Scenario: Estimator adds team allocations via natural-language chat command
        Given a Draft estimate is open in "/builder" as "DeliveryManager"
        When the user opens the "Bid Co-Pilot" sidecar and sends "Add 10 days of Senior Dev and 5 days of User Researcher to Alpha"
        Then the backend invokes the typed allocation tool against Pricing.Application
        And the Alpha workstream updates immediately in the UI with exact GBP totals from PricingCalculator

      Scenario: AI Bid Reviewer flags missing roles, low margin, and RACI omissions
        Given an estimate has 40 Senior Dev days in Beta with 0 QA/Test days and 0 User Research days
        When the user clicks "Review Bid for Omissions" in the sidecar
        Then the sidecar flags missing User Research (GDS Service Standard) and missing QA/Testing assurance
        And provides one-click remediation suggestions

      Scenario: BidViewer cannot mutate an estimate through the AI Co-Pilot
        Given the active persona is "BidViewer"
        When the user asks the Co-Pilot to "Apply a 10% discount"
        Then the API rejects the mutation with HTTP 403 Forbidden ProblemDetails and explains the role restriction


## 4. Copilot Studio Production Agent Blueprint (docs/copilot-studio/BID-COPILOT-AGENT-SPEC.md)
- Include a complete, ready-to-paste **Microsoft Copilot Studio Agent Specification** (docs/copilot-studio/BID-COPILOT-AGENT-SPEC.md) defining: (1) Agent Name & System Instructions/Persona, (2) SharePoint Knowledge Connectors (historical estimates, lessons-learned logs, past RACI matrices, commercial playbooks), (3) Typed MCP Action Tools (POST /mcp from AB-1062), and (4) RBAC & Zero-Arithmetic Guardrails so Copilot Studio delegates all GBP math to PricingCalculator. Render .gt-citation source pills in .gt-chat-ai bubbles.


## 5. Synthetic Historical Corpus & Local RAG Grounding (samples/)
- Generate **40 realistic synthetic corporate documents** across evolving 2021–2026 formats (20 in samples/historical-bids/ spanning legacy CSVs, all-in-one Markdown bid packs with embedded RACI tables, and JSON+CSV pairs; 20 in samples/lessons-learned/ covering GDS assessments, contingency erosion, and role-mapping lessons).
- Implement IBidKnowledgeService (FileSystemBidKnowledgeService) to index and retrieve relevant historical estimates and lessons learned, grounding POST /api/estimates/{id}/copilot/chat (via GEMINI_API_KEY, AZURE_OPENAI_API_KEY, or deterministic offline fallback) with clickable .gt-citation pills.


## Approved Design & Mockup Reference
- **Global Design System:** specs/design/DESIGN-SYSTEM.md (_design-tokens.scss + components.css)
- **Approved UI Mockups:** specs/mockups/wave3-compare-assure-copilot.html (/compare + /assure) and specs/mockups/ab1084-copilot-variants.html (**Variant B** Global Slide-Over Drawer + **Variant C** Matched Archive Sources; see specs/mockups/MOCKUP-DECISIONS.md)

