# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: ab-1061-walkthrough.spec.ts >> AB-1061 Live Full-Stack Audit Trail Walkthrough
- Location: e2e\ab-1061-walkthrough.spec.ts:19:1

# Error details

```
TimeoutError: locator.fill: Timeout 5000ms exceeded.
Call log:
  - waiting for locator('#estimateTitle, input[name="title"]').first()

```

# Page snapshot

```yaml
- generic [ref=e3]:
  - banner [ref=e4]:
    - generic [ref=e5]:
      - generic [ref=e6]:
        - generic [aria-hidden] [ref=e7]: 👑
        - heading "GovTech Pricing Estimator" [level=1] [ref=e8]
      - generic [ref=e9]:
        - generic [ref=e10]:
          - generic [ref=e11]: Active User Role
          - combobox "Active User Role" [ref=e12] [cursor=pointer]:
            - option "Bid Reviewer"
            - option "Commercial Director" [selected]
            - option "Delivery Manager"
        - generic [ref=e13]:
          - generic [ref=e14]: Select Language
          - combobox "Select Language" [ref=e15] [cursor=pointer]:
            - option "English (en-GB)" [selected]
            - option "Cymraeg (cy-GB)"
            - option "GÃ idhlig (gd-GB)"
  - region "BETA" [ref=e16]:
    - generic [ref=e17]:
      - strong [ref=e18]: BETA
      - generic [ref=e19]: This is a new service â€“ your feedback will help us to improve it.
  - navigation "GovTech Pricing Estimator" [ref=e20]:
    - list [ref=e21]:
      - listitem [ref=e22]:
        - link "Estimate Builder" [ref=e23] [cursor=pointer]:
          - /url: builder
      - listitem [ref=e24]:
        - link "Saved Estimates" [ref=e25] [cursor=pointer]:
          - /url: estimates
      - listitem [ref=e26]:
        - link "SFIA Rate Card" [ref=e27] [cursor=pointer]:
          - /url: rate-card
  - main [ref=e28]:
    - generic [ref=e30]:
      - generic [ref=e31]:
        - generic [ref=e32]:
          - generic [ref=e33]: Estimate Title
          - textbox "Estimate Title" [ref=e34]: GovTech Project Estimate
        - generic [ref=e35]:
          - button "New Estimate" [ref=e36] [cursor=pointer]
          - button "Save Estimate" [ref=e37] [cursor=pointer]
      - generic [ref=e38]:
        - complementary "Role Palette" [ref=e40]:
          - generic [ref=e41]:
            - heading "Role Palette" [level=2] [ref=e42]
            - paragraph [ref=e43]: Drag roles into workstreams
            - generic [ref=e44]:
              - generic "Junior Dev" [ref=e45]:
                - button "Junior Dev £450.00/day" [ref=e46] [cursor=pointer]:
                  - generic [ref=e47]: Junior Dev
                  - generic [ref=e48]: £450.00/day
                - generic [ref=e49]:
                  - combobox "Select target workstream" [ref=e50]:
                    - option "Discovery" [selected]
                    - option "Alpha"
                    - option "Beta"
                    - option "Live"
                  - button "Add to workstream Junior Dev" [ref=e51] [cursor=pointer]: + Add
                - generic [aria-hidden] [ref=e52]: ⋮⋮
              - generic "Senior Dev" [ref=e53]:
                - button "Senior Dev £650.00/day" [ref=e54] [cursor=pointer]:
                  - generic [ref=e55]: Senior Dev
                  - generic [ref=e56]: £650.00/day
                - generic [ref=e57]:
                  - combobox "Select target workstream" [ref=e58]:
                    - option "Discovery" [selected]
                    - option "Alpha"
                    - option "Beta"
                    - option "Live"
                  - button "Add to workstream Senior Dev" [ref=e59] [cursor=pointer]: + Add
                - generic [aria-hidden] [ref=e60]: ⋮⋮
              - generic "Principal Architect" [ref=e61]:
                - button "Principal Architect £850.00/day" [ref=e62] [cursor=pointer]:
                  - generic [ref=e63]: Principal Architect
                  - generic [ref=e64]: £850.00/day
                - generic [ref=e65]:
                  - combobox "Select target workstream" [ref=e66]:
                    - option "Discovery" [selected]
                    - option "Alpha"
                    - option "Beta"
                    - option "Live"
                  - button "Add to workstream Principal Architect" [ref=e67] [cursor=pointer]: + Add
                - generic [aria-hidden] [ref=e68]: ⋮⋮
              - generic "Delivery Lead" [ref=e69]:
                - button "Delivery Lead £750.00/day" [ref=e70] [cursor=pointer]:
                  - generic [ref=e71]: Delivery Lead
                  - generic [ref=e72]: £750.00/day
                - generic [ref=e73]:
                  - combobox "Select target workstream" [ref=e74]:
                    - option "Discovery" [selected]
                    - option "Alpha"
                    - option "Beta"
                    - option "Live"
                  - button "Add to workstream Delivery Lead" [ref=e75] [cursor=pointer]: + Add
                - generic [aria-hidden] [ref=e76]: ⋮⋮
        - region "Workstream Board" [ref=e78]:
          - generic [ref=e79]:
            - heading "Workstream Board" [level=2] [ref=e80]
            - paragraph [ref=e81]: Discovery, Alpha, Beta, Live
          - generic [ref=e82]:
            - generic [ref=e83]:
              - generic [ref=e84]:
                - heading "Discovery" [level=3] [ref=e85]
                - generic [ref=e86]: 0 items
              - generic [ref=e87]: Drag roles here
            - generic [ref=e89]:
              - generic [ref=e90]:
                - heading "Alpha" [level=3] [ref=e91]
                - generic [ref=e92]: 0 items
              - generic [ref=e93]: Drag roles here
            - generic [ref=e95]:
              - generic [ref=e96]:
                - heading "Beta" [level=3] [ref=e97]
                - generic [ref=e98]: 0 items
              - generic [ref=e99]: Drag roles here
            - generic [ref=e101]:
              - generic [ref=e102]:
                - heading "Live" [level=3] [ref=e103]
                - generic [ref=e104]: 0 items
              - generic [ref=e105]: Drag roles here
        - complementary "Live Cost Summary" [ref=e108]:
          - generic [ref=e109]:
            - heading "Live Cost Summary" [level=2] [ref=e110]
            - generic [ref=e111]:
              - generic [ref=e112]:
                - generic [ref=e113]: "Rate Card Version:"
                - generic [ref=e114]: v1.0
              - generic [ref=e115]:
                - generic [ref=e116]: "Discount %:"
                - spinbutton "Discount %:" [ref=e117]: "0"
              - generic [ref=e118]:
                - generic [ref=e119]: "Contingency %:"
                - spinbutton "Contingency %:" [ref=e120]: "15"
              - generic [ref=e121]:
                - generic [ref=e122]: "VAT %:"
                - spinbutton "VAT %:" [ref=e123]: "20"
            - generic [ref=e124]:
              - generic [ref=e125]:
                - generic [ref=e126]: Subtotal
                - generic [ref=e127]: £0.00
              - generic [ref=e128]:
                - generic [ref=e129]: Contingency (15%)
                - generic [ref=e130]: £0.00
              - generic [ref=e131]:
                - generic [ref=e132]: Net Total
                - generic [ref=e133]: £0.00
              - generic [ref=e134]:
                - generic [ref=e135]: VAT (20%)
                - generic [ref=e136]: £0.00
              - generic [ref=e137]:
                - generic [ref=e138]: Gross Total
                - generic [ref=e139]: £0.00
            - button "Save Estimate" [ref=e141] [cursor=pointer]
  - contentinfo [ref=e142]:
    - generic [ref=e143]:
      - paragraph [ref=e145]: GovTech Pricing Estimator â€” Internal Bid & Commercial Tooling
      - generic [ref=e146]: Â© 2026 GovTech Engineering
```

# Test source

```ts
  1  | ﻿import { test, expect, Page } from '@playwright/test';
  2  | 
  3  | async function showCaption(page: Page, text: string, ms = 2500) {
  4  |   await page.evaluate((msg) => {
  5  |     let el = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
  6  |     if (!el) {
  7  |       el = document.createElement('div');
  8  |       el.setAttribute('data-testid', 'e2e-caption');
  9  |       el.style.cssText = 'position:fixed;bottom:16px;left:50%;transform:translateX(-50%);' +
  10 |         'background:#0b0c0c;color:#fff;padding:12px 20px;font:600 15px/1.4 Arial,sans-serif;' +
  11 |         'border-left:5px solid #1d70b8;z-index:99999;max-width:85%;box-shadow:0 4px 12px rgba(0,0,0,.35);';
  12 |       document.body.appendChild(el);
  13 |     }
  14 |     el.textContent = msg;
  15 |   }, text);
  16 |   await page.waitForTimeout(ms);
  17 | }
  18 | 
  19 | test('AB-1061 Live Full-Stack Audit Trail Walkthrough', async ({ page }) => {
  20 |   await page.setViewportSize({ width: 1280, height: 800 });
  21 | 
  22 |   await page.goto('/builder');
  23 |   const titleInput = page.locator('#estimateTitle, input[name="title"]').first();
> 24 |   await titleInput.fill('Live SQL Audit Trail Verification');
     |                    ^ TimeoutError: locator.fill: Timeout 5000ms exceeded.
  25 |   await page.locator('button', { hasText: 'Save Estimate' }).first().click();
  26 |   await expect(page.locator('.govuk-notification-banner--success')).toBeVisible();
  27 |   await showCaption(page, 'Step 1 (Live API): Created estimate in SQL Server 2025 (writes Created audit entry)', 2500);
  28 | 
  29 |   const daysInput = page.locator('table tbody input[type="number"]').first();
  30 |   await daysInput.fill('8');
  31 |   await page.locator('button', { hasText: 'Save Estimate' }).first().click();
  32 |   await expect(page.locator('.govuk-notification-banner--success')).toBeVisible();
  33 |   await showCaption(page, 'Step 2 (Live API): Updated allocation & re-saved (writes Modified audit entry)', 2500);
  34 | 
  35 |   await page.goto('/estimates');
  36 |   const targetRow = page.locator('tbody tr', { hasText: 'Live SQL Audit Trail Verification' }).first();
  37 |   await targetRow.locator('button', { hasText: 'Audit' }).click();
  38 |   const auditHeading = page.locator('h2, h3', { hasText: 'Audit History' }).first();
  39 |   await auditHeading.scrollIntoViewIfNeeded();
  40 |   await expect(page.locator('tbody tr', { hasText: 'Created' }).first()).toBeVisible();
  41 |   await showCaption(page, 'Outcome 1 (Live Valid): Real SQL Server Audit History shows Created & Modified rows', 3000);
  42 | 
  43 |   await page.route('**/api/estimates/*/audit', r => r.fulfill({ status: 500, json: { message: 'Audit service unavailable' } }));
  44 |   await targetRow.locator('button', { hasText: 'Audit' }).click();
  45 |   const errBanner = page.locator('.govuk-notification-banner--error');
  46 |   await errBanner.scrollIntoViewIfNeeded();
  47 |   await expect(errBanner).toBeVisible();
  48 |   await showCaption(page, 'Outcome 3 (Error): GOV.UK error banner shown on audit API failure', 2500);
  49 | });
  50 | 
```