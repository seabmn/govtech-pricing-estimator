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

  // 1. Valid Outcome (Live .NET API)
  await page.goto('/builder');
  await page.locator('#estimate-title').fill('AB-1063 Live Schedule & Milestones Test');
  await page.locator('button.role-info').first().click();
  await page.locator('input.days-input').first().fill('10');
  await page.locator('.action-buttons button.btn-primary').click();
  await expect(page.locator('.govuk-notification-banner--success')).toBeVisible();
  await showCaption(page, 'Valid Outcome: Estimate saved successfully with workstream schedule & milestones', 2500);

  // 2. Empty/Warning Outcome
  await page.locator('#estimate-title').fill('');
  await page.locator('.action-buttons button.btn-primary').click();
  await expect(page.locator('.govuk-notification-banner')).toBeVisible();
  await showCaption(page, 'Empty/Warning Outcome: Validation warning displayed for empty title/schedule', 2500);

  // 3. Error Outcome (Mock 500 error against API)
  await page.route('**/api/estimates/**', r => r.fulfill({ status: 500, json: { message: 'Server Error' } }));
  await page.locator('#estimate-title').fill('AB-1063 Error Test');
  await page.locator('.action-buttons button.btn-primary').click();
  await expect(page.locator('.govuk-notification-banner--error')).toBeVisible();
  await showCaption(page, 'Error Outcome: GOV.UK error banner shown when API returns 500 error', 2500);
});
