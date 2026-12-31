# GovTech Pricing Estimator — Consolidated Chat Resume & Bootstrap Context

> Attach E:\dev-source-snapshot.txt to your Notebook/Project knowledge source and start a new thread with: Continue from docs/CHAT-RESUME.md

## 1. Hard Operational Rules (Learned & Locked)
1. Zero-Spend (£0.00) Model Policy: Use ONLY free-tier google/gemini-3.1-flash-lite (spec refinement & critics) and google/gemini-3.5-flash-lite (coding & escalations). Never enable paid Azure models (azure/gpt-41*).
2. PowerShell Discipline: Wrap multi-line scripts in & { $ErrorActionPreference = 'Stop'; ... }, use pure ASCII \uXXXX escapes, and never combine git/repo mutations with daemon runs in the same block.
3. Verify Artifacts, Never Trust Blind Claims: Confirm git diff --stat, dotnet test, ng build, and .webm walkthroughs before merging.

## 2. Current Milestone State (31 Dec 2026)
- Merged on master: AB-1042..AB-1069, AB-1075 (UK South Azure Bicep IaC + SPA fallback), AB-1085 (WebApplicationFactory + SQLite CI + FsCheck), AB-1087..AB-1091, AB-1094, AB-1096 (Global Design System applied to live Angular app).
- Locked Design & Feature Mockups: specs/design/DESIGN-SYSTEM.md, specs/mockups/MOCKUP-DECISIONS.md (Wave 1 Variant B, Wave 2 Concept 2, Wave 3 Variant B + C).
- Merged on epic/AB-1052-commercial-core: AB-1101 (Editable Draft SFIA Rate Card Rates & Publish Lock Workflow).

## 3. Immediate Next Action (Where We Paused)
- Inspect E:\dev\worktrees\AB-1100 (status: ESCALATED, reason: story_timeout), resolve the IsLocked compilation error below, resume AB-1100 (lastReason = session_resume), and continue Wave 1 (AB-1052, AB-1053) onto epic/AB-1052-commercial-core.

### Active Non-Idea / Non-Merged Queue Snapshot
id       priority status    baseBranch                   lastReason        
--       -------- ------    ----------                   ----------        
AB-1100         2 ESCALATED epic/AB-1052-commercial-core story_timeout     
AB-1052         3 pending   epic/AB-1052-commercial-core spec_critic_passed
AB-1053         4 pending   epic/AB-1052-commercial-core spec_critic_passed
AB-1054A        5 draft     epic/AB-1054-raci            spec_critic_passed
AB-1054B        6 draft     epic/AB-1054-raci            spec_critic_passed

### Last error CS Lines From overnight-logs\AB-1100-last.log
E:\dev\worktrees\AB-1100\src\Pricing.Infrastructure\Migrations\20261231182034_AddEstimateIsLocked.Designer.cs(19,33): error CS0115: 'AddEstimateIsLocked.BuildTargetModel(ModelBuilder)': no suitable method found to override [E:\dev\worktrees\AB-1100\src\Pricing.Infrastructure\Pricing.Infrastructure.csproj]
E:\dev\worktrees\AB-1100\src\Pricing.Infrastructure\Migrations\20261231182034_AddEstimateIsLocked.Designer.cs(19,33): error CS0115: 'AddEstimateIsLocked.BuildTargetModel(ModelBuilder)': no suitable method found to override [E:\dev\worktrees\AB-1100\src\Pricing.Infrastructure\Pricing.Infrastructure.csproj]
