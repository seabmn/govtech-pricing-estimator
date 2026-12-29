import { test, expect, Page } from '@playwright/test';

async function showCaption(page: Page, text: string, ms = 2500) {
  await page.evaluate((msg) => {
    let el = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
    if (!el) {
      el = document.createElement('div');
      el.setAttribute('data-testid', 'e2e-caption');
      el.style.cssText = 'position:fixed;top:12px;left:50%;transform:translateX(-50%);' +
        'background:#0b0c0c;color:#fff;padding:12px 20px;font:600 12px/1.4 Arial,sans-serif;' +
        'border-left:5px solid #1d70b8;z-index:99999;max-width:85%;box-shadow:0 4px 12px rgba(0,0,0,.35);';
      document.body.appendChild(el);
    }
    el.textContent = msg;
  }, text);
  await page.waitForTimeout(ms);
}

test('AB-1063 Full-Stack Schedules & Milestones Walkthrough', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 800 });

  // 1. Valid Outcome
  await page.goto('/builder');
  await page.locator('#estimate-title').fill('AB-1063 Schedule Test');
  // These selectors are assumed based on standard forms. If they fail, I'll need to check the HTML
  await page.locator('input[name="start-date"]').fill('2026-01-01');
  await page.locator('input[name="end-date"]').fill('2026-03-31');
  await page.locator('button.save-btn').click();
  await expect(page.locator('.govuk-notification-banner--success')).toBeVisible();
  await showCaption(page, 'Valid: Schedule persisted successfully with start/end dates', 2500);

  // 2. Empty/Warning Outcome
  await page.locator('input[name="start-date"]').fill('');
  await page.locator('input[name="end-date"]').fill('');
  await page.locator('button.save-btn').click();
  // Assuming advisory is an inset text
  await expect(page.locator('.govuk-inset-text')).toBeVisible();
  await showCaption(page, 'Empty/Warning: Inset advisory shown for missing dates', 2500);

  // 3. Error Outcome (Mock 500)
  await page.route('**/api/estimates/**', r => r.fulfill({ status: 500, json: { message: 'Server Error' } }));
  await page.locator('button.save-btn').click();
  await expect(page.locator('.govuk-notification-banner--error')).toBeVisible();
  await showCaption(page, 'Error: GOV.UK error banner shown on API failure', 2500);
});
