# Idea: AB#1095 — Form-Wide Discard Changes / Reset to Last Saved State
- **Priority**: P2 | **Sponsor**: Product Owner | **Status**: Idea
- **Concept**: Provide a secondary GOV.UK `Discard changes` (`govuk-button--secondary`) action across `/builder` and `/raci` whenever unsaved edits (`isDirty`) exist, reloading the last persisted SQL Server state and showing an inline GOV.UK confirmation banner without `window.confirm()`.
