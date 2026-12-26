# Change Request: AB#1043 — Mobile Responsive Layout & Touch Assignment

- **Work Item**: Azure DevOps Story `AB#1043`
- **Status**: Approved for Implementation
- **Scope**: Client Presentation Layer (`src/client`) + Mobile Standards (`UI-06`..`UI-08`)

## Functional Requirements
1. **Mobile Reflow (`320px`–`767px`)**: Collapse the three-column desktop grid into a single-column stacked layout on mobile with zero horizontal overflow (`scrollWidth <= innerWidth`).
2. **Touch-Friendly Role Assignment**: Provide an accessible mobile/touch assignment flow (selecting a target workstream and tapping `+ Add` on any role card, plus moving or removing rows) without relying on pointer drag-and-drop, while keeping drag-and-drop active on desktop (`>= 768px`).
3. **Localized Controls**: All mobile controls and workstream selectors must support `en-GB`, `cy-GB`, and `gd-GB`.

## Acceptance Criteria
- Playwright mobile viewport (`375x812`) passes with zero horizontal overflow, zero `@axe-core/playwright` WCAG 2.2 AA violations, and captures `specs/reviews/assets/AB-1043-before.png` and `AB-1043-after.png`.
