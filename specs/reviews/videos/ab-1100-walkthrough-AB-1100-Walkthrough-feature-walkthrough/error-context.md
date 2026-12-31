# Instructions

- Following Playwright test failed.
- Explain why, be concise, respect Playwright best practices.
- Provide a snippet of code with the fix, if possible.

# Test info

- Name: ab-1100-walkthrough.spec.ts >> AB-1100 Walkthrough
- Location: e2e\ab-1100-walkthrough.spec.ts:4:1

# Error details

```
Test timeout of 90000ms exceeded.
```

```
Error: locator.scrollIntoViewIfNeeded: Test timeout of 90000ms exceeded.
Call log:
  - waiting for getByRole('link', { name: /builder/i })

```

# Page snapshot

```yaml
- generic [active] [ref=f3e1]:
  - generic [ref=f3e3]:
    - banner [ref=f3e4]:
      - generic [ref=f3e5]:
        - heading "GovTech Pricing Estimator" [level=1] [ref=f3e12]
        - generic [ref=f3e13]:
          - generic [ref=f3e14]:
            - generic [ref=f3e15]: Active User Role
            - combobox "Active User Role" [ref=f3e16]:
              - option "Bid Reviewer"
              - option "Commercial Director" [selected]
              - option "Delivery Manager"
          - generic [ref=f3e17]:
            - generic [ref=f3e18]: Select Language
            - combobox "Select Language" [ref=f3e19]:
              - option "English (en-GB)" [selected]
              - option "Cymraeg (cy-GB)"
              - option "Gàidhlig (gd-GB)"
          - button "☰ Menu" [ref=f3e20] [cursor=pointer]
    - region "BETA" [ref=f3e21]:
      - generic [ref=f3e22]:
        - strong [ref=f3e23]: BETA
        - generic [ref=f3e24]: This is a new service – your feedback will help us to improve it.
    - navigation "GovTech Pricing Estimator" [ref=f3e25]
    - main [ref=f3e26]:
      - generic [ref=f3e28]:
        - generic [ref=f3e29]:
          - generic [ref=f3e30]:
            - generic [ref=f3e31]: Estimate Title
            - textbox "Estimate Title" [ref=f3e32]: GovTech Project Estimate
          - generic [ref=f3e33]:
            - button "New Estimate" [ref=f3e34] [cursor=pointer]
            - button "Save Estimate" [ref=f3e35] [cursor=pointer]
        - region "Live Cost Summary" [ref=f3e36]:
          - generic [ref=f3e37]:
            - text: Subtotal
            - generic [ref=f3e38]: £0.00
          - generic [ref=f3e39]:
            - text: Contingency (15%)
            - generic [ref=f3e40]: £0.00
          - generic [ref=f3e41]:
            - text: VAT (20%)
            - generic [ref=f3e42]: £0.00
          - generic [ref=f3e43]:
            - text: Gross Total
            - generic [ref=f3e44]: £0.00
        - generic [ref=f3e45]:
          - complementary "Role Palette" [ref=f3e47]:
            - generic [ref=f3e48]:
              - heading "Role Palette" [level=2] [ref=f3e49]
              - paragraph [ref=f3e50]: Drag roles into workstreams
              - generic [ref=f3e51]:
                - generic "Business Analyst" [ref=f3e52]:
                  - button "Business Analyst £575.00/day" [ref=f3e53] [cursor=pointer]:
                    - generic [ref=f3e54]: Business Analyst
                    - generic [ref=f3e55]: £575.00/day
                  - generic [ref=f3e56]:
                    - combobox "Select target workstream" [ref=f3e57]:
                      - option "Discovery" [selected]
                      - option "Alpha"
                      - option "Beta"
                      - option "Live"
                    - button "Add to workstream Business Analyst" [ref=f3e58] [cursor=pointer]: + Add
                - generic "Delivery / Project Manager" [ref=f3e59]:
                  - button "Delivery / Project Manager £750.00/day" [ref=f3e60] [cursor=pointer]:
                    - generic [ref=f3e61]: Delivery / Project Manager
                    - generic [ref=f3e62]: £750.00/day
                  - generic [ref=f3e63]:
                    - combobox "Select target workstream" [ref=f3e64]:
                      - option "Discovery" [selected]
                      - option "Alpha"
                      - option "Beta"
                      - option "Live"
                    - button "Add to workstream Delivery / Project Manager" [ref=f3e65] [cursor=pointer]: + Add
                - generic "Junior Dev" [ref=f3e66]:
                  - button "Junior Dev £450.00/day" [ref=f3e67] [cursor=pointer]:
                    - generic [ref=f3e68]: Junior Dev
                    - generic [ref=f3e69]: £450.00/day
                  - generic [ref=f3e70]:
                    - combobox "Select target workstream" [ref=f3e71]:
                      - option "Discovery" [selected]
                      - option "Alpha"
                      - option "Beta"
                      - option "Live"
                    - button "Add to workstream Junior Dev" [ref=f3e72] [cursor=pointer]: + Add
                - generic "Principal Architect" [ref=f3e73]:
                  - button "Principal Architect £850.00/day" [ref=f3e74] [cursor=pointer]:
                    - generic [ref=f3e75]: Principal Architect
                    - generic [ref=f3e76]: £850.00/day
                  - generic [ref=f3e77]:
                    - combobox "Select target workstream" [ref=f3e78]:
                      - option "Discovery" [selected]
                      - option "Alpha"
                      - option "Beta"
                      - option "Live"
                    - button "Add to workstream Principal Architect" [ref=f3e79] [cursor=pointer]: + Add
                - generic "QA Tester" [ref=f3e80]:
                  - button "QA Tester £500.00/day" [ref=f3e81] [cursor=pointer]:
                    - generic [ref=f3e82]: QA Tester
                    - generic [ref=f3e83]: £500.00/day
                  - generic [ref=f3e84]:
                    - combobox "Select target workstream" [ref=f3e85]:
                      - option "Discovery" [selected]
                      - option "Alpha"
                      - option "Beta"
                      - option "Live"
                    - button "Add to workstream QA Tester" [ref=f3e86] [cursor=pointer]: + Add
                - generic "Senior Dev" [ref=f3e87]:
                  - button "Senior Dev £650.00/day" [ref=f3e88] [cursor=pointer]:
                    - generic [ref=f3e89]: Senior Dev
                    - generic [ref=f3e90]: £650.00/day
                  - generic [ref=f3e91]:
                    - combobox "Select target workstream" [ref=f3e92]:
                      - option "Discovery" [selected]
                      - option "Alpha"
                      - option "Beta"
                      - option "Live"
                    - button "Add to workstream Senior Dev" [ref=f3e93] [cursor=pointer]: + Add
                - generic "UX Designer" [ref=f3e94]:
                  - button "UX Designer £600.00/day" [ref=f3e95] [cursor=pointer]:
                    - generic [ref=f3e96]: UX Designer
                    - generic [ref=f3e97]: £600.00/day
                  - generic [ref=f3e98]:
                    - combobox "Select target workstream" [ref=f3e99]:
                      - option "Discovery" [selected]
                      - option "Alpha"
                      - option "Beta"
                      - option "Live"
                    - button "Add to workstream UX Designer" [ref=f3e100] [cursor=pointer]: + Add
          - region "Workstream Board" [ref=f3e102]:
            - generic [ref=f3e103]:
              - heading "Workstream Board" [level=2] [ref=f3e104]
              - paragraph [ref=f3e105]: Discovery, Alpha, Beta, Live
            - generic [ref=f3e106]:
              - generic [ref=f3e107]:
                - generic [ref=f3e108]:
                  - heading "Discovery" [level=3] [ref=f3e109]
                  - generic [ref=f3e110]: £0.00 (0%)
                - generic [ref=f3e112]: Drag roles here
              - generic [ref=f3e114]:
                - generic [ref=f3e115]:
                  - heading "Alpha" [level=3] [ref=f3e116]
                  - generic [ref=f3e117]: £0.00 (0%)
                - generic [ref=f3e119]: Drag roles here
              - generic [ref=f3e121]:
                - generic [ref=f3e122]:
                  - heading "Beta" [level=3] [ref=f3e123]
                  - generic [ref=f3e124]: £0.00 (0%)
                - generic [ref=f3e126]: Drag roles here
              - generic [ref=f3e128]:
                - generic [ref=f3e129]:
                  - heading "Live" [level=3] [ref=f3e130]
                  - generic [ref=f3e131]: £0.00 (0%)
                - generic [ref=f3e133]: Drag roles here
          - complementary "Live Cost Summary" [ref=f3e136]:
            - generic [ref=f3e137]:
              - heading "Live Cost Summary" [level=2] [ref=f3e138]
              - generic [ref=f3e139]:
                - generic [ref=f3e140]:
                  - generic [ref=f3e141]: "Rate Card Version:"
                  - generic [ref=f3e142]: v1.0
                - generic [ref=f3e143]:
                  - generic [ref=f3e144]: "Discount %:"
                  - spinbutton "Discount %:" [ref=f3e145]: "0"
                - generic [ref=f3e146]:
                  - generic [ref=f3e147]: "Contingency %:"
                  - spinbutton "Contingency %:" [ref=f3e148]: "15"
                - generic [ref=f3e149]:
                  - generic [ref=f3e150]: "VAT %:"
                  - spinbutton "VAT %:" [ref=f3e151]: "20"
              - generic [ref=f3e152]:
                - generic [ref=f3e153]:
                  - generic [ref=f3e154]: Subtotal
                  - generic [ref=f3e155]: £0.00
                - generic [ref=f3e156]:
                  - generic [ref=f3e157]: Contingency (15%)
                  - generic [ref=f3e158]: £0.00
                - generic [ref=f3e159]:
                  - generic [ref=f3e160]: Net Total
                  - generic [ref=f3e161]: £0.00
                - generic [ref=f3e162]:
                  - generic [ref=f3e163]: VAT (20%)
                  - generic [ref=f3e164]: £0.00
                - generic [ref=f3e165]:
                  - generic [ref=f3e166]: Gross Total
                  - generic [ref=f3e167]: £0.00
              - button "Save Estimate" [ref=f3e169] [cursor=pointer]
    - contentinfo [ref=f3e170]:
      - generic [ref=f3e171]:
        - paragraph [ref=f3e173]: GovTech Pricing Estimator — Internal Bid & Commercial Tooling
        - generic [ref=f3e174]: © 2026 GovTech Engineering
  - complementary "Walkthrough Caption": "Scenario 1: Create estimate and re-price to latest rate card"
```

# Test source

```ts
  1   | ﻿import { Page, Locator, expect } from '@playwright/test';
  2   | import AxeBuilder from '@axe-core/playwright';
  3   | 
  4   | export async function ensureOverlay(page: Page) {
  5   |   await page.evaluate(() => {
  6   |     if (!document.querySelector('[data-testid="e2e-cursor"]')) {
  7   |       const cur = document.createElement('div');
  8   |       cur.setAttribute('data-testid', 'e2e-cursor');
  9   |       cur.style.cssText =
  10  |         'position:fixed;top:40px;left:40px;width:24px;height:24px;border-radius:50%;' +
  11  |         'background:#ffdd00;border:3px solid #d4351c;box-shadow:0 3px 10px rgba(0,0,0,0.5);' +
  12  |         'pointer-events:none;z-index:100002;transform:translate(-50%,-50%);' +
  13  |         'transition:top 0.38s cubic-bezier(0.22,1,0.36,1),left 0.38s cubic-bezier(0.22,1,0.36,1),transform 0.15s ease;';
  14  |       document.body.appendChild(cur);
  15  |     }
  16  |     if (!document.querySelector('[data-testid="e2e-backdrop"]')) {
  17  |       const bg = document.createElement('div');
  18  |       bg.setAttribute('data-testid', 'e2e-backdrop');
  19  |       bg.style.cssText =
  20  |         'position:fixed;inset:0;background:rgba(11,12,12,0.72);backdrop-filter:blur(2px);' +
  21  |         'opacity:0;pointer-events:none;z-index:100000;transition:opacity 0.35s ease;';
  22  |       document.body.appendChild(bg);
  23  |     }
  24  |     if (!document.querySelector('[data-testid="e2e-caption"]')) {
  25  |       const cap = document.createElement('aside');
  26  |       cap.setAttribute('data-testid', 'e2e-caption');
  27  |       cap.setAttribute('aria-label', 'Walkthrough Caption');
  28  |       cap.style.cssText =
  29  |         'position:fixed;top:50%;left:50%;transform:translate(-50%,-50%);' +
  30  |         'background:#ffdd00;color:#0b0c0c;padding:20px 32px;border:4px solid #0b0c0c;' +
  31  |         'border-radius:8px;font:700 21px/1.45 "Inter","Segoe UI",sans-serif;' +
  32  |         'z-index:100001;max-width:82%;text-align:center;opacity:0;pointer-events:none;' +
  33  |         'box-shadow:0 12px 32px rgba(0,0,0,0.55);transition:opacity 0.35s ease;';
  34  |       document.body.appendChild(cap);
  35  |     }
  36  |   });
  37  | }
  38  | 
  39  | export async function showCaption(page: Page, text: string, readMs = 2400) {
  40  |   await ensureOverlay(page);
  41  |   await page.evaluate((msg) => {
  42  |     const bg = document.querySelector('[data-testid="e2e-backdrop"]') as HTMLElement;
  43  |     const cap = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
  44  |     if (cap) {
  45  |       cap.textContent = msg;
  46  |       cap.style.opacity = '1';
  47  |     }
  48  |     if (bg) bg.style.opacity = '1';
  49  |   }, text);
  50  |   await page.waitForTimeout(readMs);
  51  |   await page.evaluate(() => {
  52  |     const bg = document.querySelector('[data-testid="e2e-backdrop"]') as HTMLElement;
  53  |     const cap = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
  54  |     if (bg) bg.style.opacity = '0';
  55  |     if (cap) cap.style.opacity = '0';
  56  |   });
  57  |   await page.waitForTimeout(400);
  58  | }
  59  | 
  60  | async function glideCursorTo(page: Page, locator: Locator) {
  61  |   await ensureOverlay(page);
> 62  |   await locator.scrollIntoViewIfNeeded();
      |                 ^ Error: locator.scrollIntoViewIfNeeded: Test timeout of 90000ms exceeded.
  63  |   const box = await locator.boundingBox();
  64  |   if (box) {
  65  |     const x = Math.round(box.x + box.width / 2);
  66  |     const y = Math.round(box.y + box.height / 2);
  67  |     await page.evaluate(({ cx, cy }) => {
  68  |       const cur = document.querySelector('[data-testid="e2e-cursor"]') as HTMLElement;
  69  |       if (cur) {
  70  |         cur.style.left = `${cx}px`;
  71  |         cur.style.top = `${cy}px`;
  72  |         cur.style.transform = 'translate(-50%,-50%) scale(1.4)';
  73  |         setTimeout(() => { cur.style.transform = 'translate(-50%,-50%) scale(1)'; }, 220);
  74  |       }
  75  |     }, { cx: x, cy: y });
  76  |     await page.waitForTimeout(450);
  77  |   }
  78  | }
  79  | 
  80  | export async function moveAndClick(page: Page, locator: Locator, caption?: string) {
  81  |   if (caption) await showCaption(page, caption, 2200);
  82  |   await glideCursorTo(page, locator);
  83  |   await locator.click();
  84  |   await page.waitForTimeout(700);
  85  | }
  86  | 
  87  | export async function moveAndFill(page: Page, locator: Locator, value: string, caption?: string) {
  88  |   if (caption) await showCaption(page, caption, 2200);
  89  |   await glideCursorTo(page, locator);
  90  |   await locator.fill(value);
  91  |   await page.waitForTimeout(600);
  92  | }
  93  | 
  94  | export async function moveAndSelect(page: Page, locator: Locator, value: string, caption?: string) {
  95  |   if (caption) await showCaption(page, caption, 2200);
  96  |   await glideCursorTo(page, locator);
  97  |   await locator.selectOption(value);
  98  |   await page.waitForTimeout(700);
  99  | }
  100 | 
  101 | export async function runDualViewportWalkthrough(
  102 |   page: Page,
  103 |   journey: (viewportLabel: 'Desktop 1280x800' | 'Mobile 375x812') => Promise<void>
  104 | ) {
  105 |   for (const vp of [
  106 |     { label: 'Desktop 1280x800' as const, width: 1280, height: 800 },
  107 |     { label: 'Mobile 375x812' as const, width: 375, height: 812 }
  108 |   ]) {
  109 |     await page.setViewportSize({ width: vp.width, height: vp.height });
  110 |     await page.goto('/');
  111 |     await page.evaluate(() => {
  112 |       localStorage.clear();
  113 |       localStorage.setItem('govtech_locale', 'en-GB');
  114 |       localStorage.setItem('govtech_active_persona', 'CommercialDirector');
  115 |     });
  116 |     await page.reload();
  117 |     await showCaption(page, `Walkthrough Pass — ${vp.label}`, 2400);
  118 |     await journey(vp.label);
  119 |     await page.waitForTimeout(1200);
  120 | 
  121 |     const overflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth);
  122 |     expect(overflow).toBe(false);
  123 |     const axe = await new AxeBuilder({ page })
  124 |       .exclude('[data-testid="e2e-caption"]')
  125 |       .exclude('[data-testid="e2e-cursor"]')
  126 |       .exclude('[data-testid="e2e-backdrop"]')
  127 |       .analyze();
  128 |     expect(axe.violations).toEqual([]);
  129 |   }
  130 | }
  131 | 
```