# 03 — Key Findings & Enterprise Agentic Playbook (Summary Rules)

## Top 10 Empirical Findings for Technical Leads
1. **Governance Beats Mega-Prompts**: Short, versioned repository rules (`AGENTS.md`, `.github/copilot-instructions.md`) outperform long prompts and work across OpenCode, GitHub Copilot Enterprise, and Azure OpenAI.
2. **Never Mock Happy-Path APIs in E2E**: Fake `page.route` JSON hid a `409 Conflict` bug (`AB#1088`) that broke Save and Delete on every Draft estimate. Test against a real pre-seeded database.
3. **Write 3-Outcome Gherkin Specs**: Always specify **Valid**, **Empty/Warning (`[]`)**, and **Invalid (`400`/`403`/`409`)** outcomes so agents never build silent "dead buttons" (`AB#1054`, `AB#1061`).
4. **Never Trust Agent Self-Certification**: Orchestrators must verify exit codes (`dotnet build --warnaserror`, `dotnet test`, `npm run lint`, `ng build`) independently—never just `Test-Path review-pack.md`.
5. **Sequential Queues Beat Parallel Bursts on Rate-Limited APIs**: 7 parallel agents collided on `250K TPM` (`0/7` completed); a sequential daemon with cooldowns and 65% daily caps delivers steady, predictable throughput.
6. **Separate Quota Exhaustion (`429`) From Code Failures**: Hitting a daily RPD ceiling must pause and sleep until quota reset—never increment retry counters or falsely escalate a valid branch.
7. **Isolate Databases & Dependencies Per Worktree**: Give every branch its own SQL database (`App_ABXXXX`) and isolated `npm ci --prefer-offline` folder so parallel/stalled branches never corrupt `master`.
8. **Enforce Architecture & Migration Gates in 1 Second**: `NetArchTest.Rules` (`AB#1068`) and `MigrationSafetyTests` (`AB#1069`) block layer leaks and destructive `DropColumn`/`EnsureDeleted` calls before CI ever runs.
9. **Capture True Baseline Screenshots Before Editing UI (`UI-16`)**: Require `before.png` capture prior to modifying Angular templates, paired with per-scenario `.webm` clips (`UI-14`) for dynamic state transitions.
10. **Keep the Browser Test Tier Thin**: Put exhaustive route/verb/RBAC permutations in fast `.NET` `WebApplicationFactory` real-DB specs so browser E2E stays fast and parallel rather than growing into a 7-hour overnight bottleneck.
