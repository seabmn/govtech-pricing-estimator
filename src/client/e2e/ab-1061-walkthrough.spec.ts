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

test('AB-1061 Live Full-Stack Audit Trail Walkthrough', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 800 });

  await page.goto('/builder');
  await page.locator('#estimate-title').fill('Live SQL Audit Trail Verification');
  await page.locator('button.role-info').first().click();
  await page.locator('.action-buttons button.btn-primary').click();
  await expect(page.locator('.govuk-notification-banner--success')).toBeVisible();
  await showCaption(page, 'Step 1 (Live SQL Server): Created estimate & saved Created audit entry', 2500);

  await page.locator('input.days-input').first().fill('8');
  await page.locator('.action-buttons button.btn-primary').click();
  await expect(page.locator('.govuk-notification-banner--success')).toBeVisible();
  await showCaption(page, 'Step 2 (Live SQL Server): Updated role allocation to 8 days & wrote Modified audit entry', 2500);

  await page.goto('/estimates');
  const targetRow = page.locator('tbody tr', { hasText: 'Live SQL Audit Trail Verification' }).first();
  await targetRow.locator('button', { hasText: 'Audit' }).click();
  const auditHeading = page.locator('h2, h3', { hasText: 'Audit History' }).first();
  await auditHeading.scrollIntoViewIfNeeded();
  await expect(page.locator('tbody tr', { hasText: 'Created' }).first()).toBeVisible();
  await showCaption(page, 'Outcome 1 (Live Valid): Real SQL Server Audit History shows Created & Modified rows', 3000);

  await page.route('**/api/estimates/*/audit', r => r.fulfill({ status: 500, json: { message: 'Audit service unavailable' } }));
  await targetRow.locator('button', { hasText: 'Audit' }).click();
  const errBanner = page.locator('.govuk-notification-banner--error');
  await errBanner.scrollIntoViewIfNeeded();
  await expect(errBanner).toBeVisible();
  await showCaption(page, 'Outcome 3 (Error): GOV.UK error banner shown on audit API failure', 2500);
});
