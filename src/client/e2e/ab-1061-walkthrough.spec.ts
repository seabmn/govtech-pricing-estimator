import { test, expect, Page } from '@playwright/test';

async function showCaption(page: Page, text: string, ms = 1100) {
  await page.evaluate((msg) => {
    let el = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
    if (!el) {
      el = document.createElement('div');
      el.setAttribute('data-testid', 'e2e-caption');
      el.style.cssText = 'position:fixed;bottom:16px;left:50%;transform:translateX(-50%);' +
        'background:#0b0c0c;color:#fff;padding:10px 18px;font:600 15px/1.4 Arial,sans-serif;' +
        'border-left:5px solid #1d70b8;z-index:99999;max-width:85%;box-shadow:0 4px 12px rgba(0,0,0,.35);';
      document.body.appendChild(el);
    }
    el.textContent = msg;
  }, text);
  await page.waitForTimeout(ms);
}

test('AB-1061 Unified 3-Outcome Audit Trail Walkthrough', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 800 });

  await page.route('**/api/roles', r => r.fulfill({ json: { 'Junior Dev': 450, 'Senior Dev': 650 } }));
  await page.route('**/api/workstreams', r => r.fulfill({ json: ['Discovery', 'Alpha'] }));
  await page.route('**/api/personas', r => r.fulfill({
    json: [{ code: 'CommercialDirector', name: 'Commercial Director', canSave: true, canDelete: true, canEditRateCard: true, maxDiscount: 100 }]
  }));
  await page.route('**/api/estimates', r => r.fulfill({
    json: [
      { id: '11111111-1111-1111-1111-111111111111', title: 'Populated Audit Estimate', rateCardVersionLabel: 'v1.0', grossTotal: 12500, createdAt: '2026-12-27T10:00:00Z' },
      { id: '22222222-2222-2222-2222-222222222222', title: 'Empty Audit Estimate', rateCardVersionLabel: 'v1.0', grossTotal: 5000, createdAt: '2026-12-27T11:00:00Z' },
      { id: '33333333-3333-3333-3333-333333333333', title: 'Error Audit Estimate', rateCardVersionLabel: 'v1.0', grossTotal: 7000, createdAt: '2026-12-27T12:00:00Z' }
    ]
  }));
  await page.route('**/api/estimates/*/audit', r => {
    const url = r.request().url();
    if (url.includes('11111111')) {
      return r.fulfill({ json: [
        { id: 'a1', timestampUtc: '2026-12-28T17:37:36Z', persona: 'CommercialDirector', action: 'Created', changedFields: 'Created estimate Populated Audit Estimate' },
        { id: 'a2', timestampUtc: '2026-12-28T17:40:12Z', persona: 'CommercialDirector', action: 'Modified', changedFields: 'Updated Senior Dev days: 5 -> 10' }
      ]});
    }
    if (url.includes('22222222')) return r.fulfill({ json: [] });
    return r.fulfill({ status: 500, json: { message: 'Audit service unavailable' } });
  });

  await page.goto('/estimates');
  await showCaption(page, 'AB-1061 Step 1: Saved Estimates loaded with localized GDS headers', 1200);

  const rows = page.locator('tbody tr');
  await rows.nth(0).locator('button', { hasText: 'Audit' }).click();
  await expect(page.locator('text=Populated Audit Estimate').last()).toBeVisible();
  await showCaption(page, 'Outcome 1 (Valid): Populated Audit History table displays UTC timestamp, persona and changes', 1500);

  await rows.nth(1).locator('button', { hasText: 'Audit' }).click();
  await expect(page.locator('text=No audit entries recorded for this estimate yet.')).toBeVisible();
  await showCaption(page, 'Outcome 2 (Empty): Zero-record inset message shown cleanly', 1400);

  await rows.nth(2).locator('button', { hasText: 'Audit' }).click();
  await expect(page.locator('.govuk-notification-banner--error')).toBeVisible();
  await showCaption(page, 'Outcome 3 (Error): GOV.UK error banner shown on audit API failure', 1400);
});
