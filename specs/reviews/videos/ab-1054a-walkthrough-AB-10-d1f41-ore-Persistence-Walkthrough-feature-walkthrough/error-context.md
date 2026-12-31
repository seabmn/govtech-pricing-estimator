# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: ab-1054a-walkthrough.spec.ts >> AB-1054A RACI Core Persistence Walkthrough
- Location: e2e\ab-1054a-walkthrough.spec.ts:10:1

# Error details

```
Test timeout of 120000ms exceeded.
```

```
Error: expect(locator).toBeVisible() failed

Locator: locator('[data-testid="notification-banner"]')
Expected: visible
Error: element(s) not found

Call log:
  - Expect "toBeVisible" locator('[data-testid="notification-banner"]') with timeout 5000ms
  - waiting for locator('[data-testid="notification-banner"]')
  - Test timeout of 120000ms exceeded.

```

```yaml
- banner:
  - heading "Amcangyfrif Prisio GovTech" [level=1]
  - text: Rôl Defnyddiwr Weithredol
  - combobox "Rôl Defnyddiwr Weithredol":
    - option "Adolygydd Bid"
    - option "Cyfarwyddwr Masnachol"
    - option "Rheolwr Cyflwyno" [selected]
  - text: Dewis Iaith
  - combobox "Dewis Iaith":
    - option "English (en-GB)"
    - option "Cymraeg (cy-GB)" [selected]
    - option "Gàidhlig (gd-GB)"
  - button "☰ Menu"
- region "BETA":
  - strong: BETA
  - text: Gwasanaeth newydd yw hwn – bydd eich adborth yn ein helpu i’w wella.
- navigation "Amcangyfrif Prisio GovTech"
- main:
  - heading "RACI Matrix" [level=1]
  - text: Deliverable 1
  - combobox "Deliverable 1":
    - option "-- Select Role --"
    - option "R"
    - option "A" [selected]
    - option "C"
    - option "I"
  - text: Deliverable 2
  - combobox "Deliverable 2":
    - option "-- Select Role --"
    - option "R"
    - option "A" [selected]
    - option "C"
    - option "I"
  - text: Deliverable 3
  - combobox "Deliverable 3":
    - option "-- Select Role --"
    - option "R"
    - option "A" [selected]
    - option "C"
    - option "I"
  - text: Deliverable 4
  - combobox "Deliverable 4":
    - option "-- Select Role --"
    - option "R"
    - option "A" [selected]
    - option "C"
    - option "I"
  - text: Deliverable 5
  - combobox "Deliverable 5":
    - option "-- Select Role --"
    - option "R"
    - option "A" [selected]
    - option "C"
    - option "I"
  - button "Save RACI Matrix"
- contentinfo:
  - paragraph: Amcangyfrif Prisio GovTech — Offer Bidio a Masnachol Mewnol
  - text: © 2026 GovTech Engineering
- complementary "Walkthrough Caption": Saving RACI Matrix...
```

# Test source

```ts
  1  | import { test, expect } from '@playwright/test';
  2  | import { 
  3  |   runDualViewportWalkthrough, 
  4  |   moveAndClick, 
  5  |   moveAndFill, 
  6  |   moveAndSelect, 
  7  |   showCaption 
  8  | } from './walkthrough-helper';
  9  | 
  10 | test('AB-1054A RACI Core Persistence Walkthrough', async ({ page }) => {
  11 |   await runDualViewportWalkthrough(page, async (viewportLabel) => {
  12 |     // Scenario: Empty RACI Matrix Initialization
  13 |     await showCaption(page, 'Scenario: Empty RACI Matrix Initialization', 2000);
  14 |     await page.goto('/raci');
  15 |     // Ensure 5 GDS deliverables
  16 |     const deliverables = page.locator('[data-testid="deliverable-row"]');
  17 |     await expect(deliverables).toHaveCount(5);
  18 |     // Ensure default role
  19 |     const roleSelects = page.locator('select[name^="role-"]');
  20 |     // Check first one defaults to '-- Select Role --'
  21 |     await expect(roleSelects.first()).toContainText('-- Select Role --');
  22 | 
  23 |     // Scenario: Successful RACI Matrix Persistence (Variation 1: CommercialDirector, en-GB, 1,2,3,4,5)
  24 |     await showCaption(page, 'Scenario: Successful RACI Persistence (CD, en-GB)', 2000);
  25 |     // Assume deliverables are 0-4
  26 |     for (let i = 0; i < 5; i++) {
  27 |         await moveAndSelect(page, page.locator(`select[name="role-deliverable-${i}-responsible"]`), 'R', `Setting R for deliverable ${i + 1}`);
  28 |     }
  29 |     await moveAndClick(page, page.locator('button:text("Save RACI Matrix")'), 'Saving RACI Matrix...');
  30 |     await expect(page.locator('[data-testid="notification-banner"]')).toBeVisible();
  31 | 
  32 |     // Scenario: Successful RACI Matrix Persistence (Variation 2: DeliveryManager, cy-GB, 5,4,3,2,1)
  33 |     // NOTE: Need to switch locale/persona
  34 |     await page.evaluate(() => {
  35 |         localStorage.setItem('govtech_locale', 'cy-GB');
  36 |         localStorage.setItem('govtech_active_persona', 'DeliveryManager');
  37 |     });
  38 |     await page.reload();
  39 |     await showCaption(page, 'Scenario: Successful RACI Persistence (DM, cy-GB)', 2000);
  40 |     // Reorder and assign
  41 |     for (let i = 0; i < 5; i++) {
  42 |         await moveAndSelect(page, page.locator(`select[name="role-deliverable-${i}-responsible"]`), 'A', `Setting A for deliverable ${i + 1}`);
  43 |     }
  44 |     await moveAndClick(page, page.locator('button:text("Save RACI Matrix")'), 'Saving RACI Matrix...');
> 45 |     await expect(page.locator('[data-testid="notification-banner"]')).toBeVisible();
     |                                                                       ^ Error: expect(locator).toBeVisible() failed
  46 | 
  47 |     // Scenario: Unauthorized RACI Persistence Forbidden
  48 |     await page.evaluate(() => {
  49 |         localStorage.setItem('govtech_active_persona', 'BidViewer');
  50 |     });
  51 |     await page.reload();
  52 |     await showCaption(page, 'Scenario: Unauthorized RACI Persistence Forbidden', 2000);
  53 |     await page.route('**/api/estimates/*/raci', route => route.fulfill({ status: 403 }));
  54 |     await moveAndClick(page, page.locator('button:text("Save RACI Matrix")'), 'Attempting to save without permissions...');
  55 |     await expect(page.locator('.govuk-notification-banner--warning')).toBeVisible();
  56 |     await expect(page.locator('.govuk-notification-banner--warning')).toContainText('You do not have permission');
  57 |   });
  58 | });
  59 | 
```