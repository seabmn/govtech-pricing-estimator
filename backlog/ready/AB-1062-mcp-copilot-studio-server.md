# AB#1062 — Feature-Flagged MCP Server for Microsoft Copilot Studio
- **Priority**: P2 | **Sponsor**: Innovation & Bid Enablement | **Status**: Ready
- **Scope**: `src/Pricing.Api`, `src/Pricing.Application`, `tests/Pricing.Tests`

## Requirements
1. Add `Features:McpServer` (`false` by default in `appsettings.json`, configurable via environment variable `Features__McpServer=true`) using `Microsoft.FeatureManagement.AspNetCore`.
2. When enabled, mount an MCP Streamable HTTP endpoint at `/mcp` delegating strictly to `Pricing.Application` services (`calculate_preview`, `create_draft_estimate`, `list_rate_cards`, `audit_raci_matrix`) under the active persona/role policy—never exposing destructive delete or rate-card lock-override operations.
3. When `Features:McpServer` is `false`, `/mcp` returns `404 Not Found`.

## Behavioral Gherkin Scenarios

    Feature: Feature-Flagged MCP Server for Copilot Studio Agents

      Scenario: MCP endpoint returns 404 when feature flag is disabled
        Given configuration "Features:McpServer" is set to false
        When an agent sends a request to "/mcp"
        Then the API responds with HTTP 404 Not Found

      Scenario: Copilot Studio agent drafts a priced estimate when MCP is enabled
        Given configuration "Features:McpServer" is set to true
        And the active persona is "DeliveryManager"
        When an MCP client invokes tool "create_draft_estimate" with 10 Senior Dev days in Alpha
        Then a draft estimate is persisted in SQL Server against the active Rate Card Version
        And the tool returns the new EstimateId and calculated GBP totals

      Scenario: MCP server never exposes destructive or privileged rate-card mutation tools
        Given configuration "Features:McpServer" is set to true
        When an MCP client lists available tools
        Then "delete_estimate" and "publish_rate_card_version" are NOT exposed

