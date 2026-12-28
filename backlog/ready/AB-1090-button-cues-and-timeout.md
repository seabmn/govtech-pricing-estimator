# AB#1090 — GDS Button Progress Cues, Double-Click Protection & Configurable HTTP Timeout Interceptor
- **Priority**: P1 | **Sponsor**: Product Owner | **Status**: Ready
- **Scope**: `src/client` (`timeout.interceptor.ts`, `app.config.ts`, `pricing-state.service.ts`, `builder.html`, `estimates.html`, `rate-card.html`, `i18n.ts`, `e2e/ab-1090-button-cues-and-timeout.spec.ts`)

## Behavioral Gherkin Scenarios

    Feature: GDS Button Progress Cues, Double-Click Protection, and Configurable HTTP Timeouts

      Scenario: Save button shows active cue, prevents double-clicks, and timestamps repeated saves
        Given an estimator is on "/builder"
        When they click "Save Estimate" while the API responds after 400ms
        Then the button immediately disables with data-prevent-double-click="true" and displays localized "Saving…"
        And clicking the button again while in-flight does NOT send a duplicate HTTP request
        And when the response completes, the green success banner displays "Estimate saved at HH:mm:ss"

      Scenario: Default 10-second HTTP timeout fails politely and re-enables the button
        Given a save request takes longer than 10 seconds to respond
        When the 10-second timeout expires
        Then the request aborts cleanly, the Save button re-enables, and a localized GOV.UK timeout error banner appears

      Scenario: Long-running requests can override the default 10-second timeout via HttpContextToken
        Given an export request sets REQUEST_TIMEOUT_MS context token to 60000
        When the endpoint responds in 12 seconds
        Then the request succeeds without triggering the 10-second default timeout

