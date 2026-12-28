# Review Pack: AB-1088 - Fix 409 Conflict When Updating Draft Estimates Linked to Published Rate Card v1.0

## 1. Specification Delta
- Removed over-restrictive IsLocked rate-card version check in EstimateService.UpdateEstimateAsync, UpdateAllocationsAsync, and DeleteEstimateAsync so Draft estimates referencing locked rate card v1.0 remain freely editable and deletable until the estimate itself is locked.

## 2. Standards Compliance Audit
- dotnet build --warnaserror: [PASS]
- dotnet test: [PASS] (All unit and integration tests passing)
- npm run lint & build: [PASS]
- Live Full-Stack E2E Walkthrough: [PASS] (src/client/e2e/ab-1088-walkthrough.spec.ts)

## 3. Walkthrough Video Evidence
- [AB-1088 Live Full-Stack Re-Save and Delete Walkthrough Video](videos/ab-1088.webm) - Demonstrates Create, Re-Save without 409 Conflict, Delete from SQL Server, and 403 Error Banner with 2500ms captions.

## 4. Human Sign-Off Checklist
- [x] Verified live full-stack walkthrough video (videos/ab-1088.webm).
- [ ] Approve merge of AB-1088 onto master via scripts/merge-branch.ps1 -Id AB-1088.
