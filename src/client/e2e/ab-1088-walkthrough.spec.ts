import { test, expect, Page } from '@playwright/test';

async function showCaption(page: Page, text: string, ms = 2500) {
  await page.evaluate((msg) => {
    let el = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
    if (!el) {
      el = document.createElement('div');
      el.setAttribute('data-testid', 'e2e-caption');
      el.style.cssText = 'position:fixed;bottom:16px;left:50%;transform:translateX(-50%);' +
        'background:#0b0c0c;color:#fff;padding:12px 20px;font:600 15px/1.4 Arial,sans-serif;' +
        'border-left:5px solid #1d70b8;z-index:99999;max-width:85%;box-shadow:0 4px 12px rgba(0,0,0,.35);';
      document.body.appendChild(el);
    }
    el.textContent = msg;
  }, text);
  await page.waitForTimeout(ms);
}

test('AB-1088 Live Full-Stack Re-Save and Delete Walkthrough', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 800 });

  await page.goto('/builder');
  await page.locator('#estimate-title').fill('AB-1088 Live Re-Save and Delete Test');
  await page.locator('button.role-info').first().click();
  await page.locator('input.days-input').first().fill('5');
  await page.locator('.action-buttons button.btn-primary').click();
  await expect(page.locator('.govuk-notification-banner--success')).toBeVisible();
  await showCaption(page, 'Step 1 (Live SQL Server): Created estimate (5 days)', 2500);

  await page.locator('input.days-input').first().fill('10');
  await page.locator('.action-buttons button.btn-primary').click();
  await expect(page.locator('.govuk-notification-banner--success')).toBeVisible();
  await showCaption(page, 'Outcome 1 (Live Valid): Re-saved estimate to 10 days with zero 409 Conflict', 3000);

  await page.goto('/estimates');
  const row = page.locator('tbody tr', { hasText: 'AB-1088 Live Re-Save and Delete Test' }).first();
  await row.locator('button', { hasText: 'Delete' }).click();
  await expect(page.locator('tbody tr', { hasText: 'AB-1088 Live Re-Save and Delete Test' })).toHaveCount(0);
  await showCaption(page, 'Outcome 2 (Live Empty/Delete): Deleted estimate cleanly from SQL Server', 2500);

  await page.route('**/api/estimates*', r => r.fulfill({ status: 403, json: { message: 'Forbidden' } }));
  await page.goto('/builder');
  await page.locator('#estimate-title').fill('Forbidden Save Check');
  await page.locator('.action-buttons button.btn-primary').click();
  await expect(page.locator('.govuk-notification-banner--error')).toBeVisible();
  await showCaption(page, 'Outcome 3 (Error): GOV.UK error banner displayed on 403 Forbidden save', 2500);
});
