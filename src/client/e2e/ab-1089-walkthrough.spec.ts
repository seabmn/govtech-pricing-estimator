import { test, expect, Page } from '@playwright/test';

async function showCaption(page: Page, text: string, ms = 2500) {
  await page.evaluate((msg) => {
    let el = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
    if (!el) {
      el = document.createElement('div');
      el.setAttribute('data-testid', 'e2e-caption');
      el.style.cssText = 'position:fixed;top:12px;left:50%;transform:translateX(-50%);' +
        'background:#0b0c0c;color:#fff;padding:10px 18px;font:600 12px/1.4 Arial,sans-serif;' +
        'border-left:5px solid #1d70b8;z-index:99999;max-width:85%;box-shadow:0 4px 12px rgba(0,0,0,.35);';
      document.body.appendChild(el);
    }
    el.textContent = msg;
  }, text);
  await page.waitForTimeout(ms);
}

test('AB-1089 Localize Notification Banners Walkthrough', async ({ page }) => {
  await page.setViewportSize({ width: 1280, height: 800 });

  // Outcome 1: Live Valid Save (en-GB)
  await page.goto('/builder');
  await page.locator('#estimate-title').fill('AB-1089 Localization Test Estimate');
  await page.locator('button.role-info').first().click();
  await page.locator('input.days-input').first().fill('6');
  await page.locator('.action-buttons button.btn-primary').click();
  
  const banner = page.locator('.govuk-notification-banner--success');
  await expect(banner).toBeVisible();
  await expect(banner.locator('.govuk-notification-banner__title')).toHaveText('Success');
  await expect(banner.locator('.govuk-notification-banner__heading')).toHaveText('Estimate saved successfully!');
  await showCaption(page, 'Outcome 1 (Live Valid en-GB): GOV.UK success banner displays "Success" and English save message', 2500);

  // Outcome 2: Reactive Language Switch while banner is open on screen (cy-GB -> gd-GB)
  const langSelect = page.locator('#language-select');
  await langSelect.selectOption('cy-GB');
  await page.waitForTimeout(600);
  await expect(banner.locator('.govuk-notification-banner__title')).toHaveText('Llwyddiant');
  await expect(banner.locator('.govuk-notification-banner__heading')).toHaveText("Wedi cadw'r amcangyfrif yn llwyddiannus!");
  await showCaption(page, 'Outcome 2 (Live cy-GB): Banner updates reactively to "Llwyddiant" and Welsh save message', 2500);

  await langSelect.selectOption('gd-GB');
  await page.waitForTimeout(600);
  await expect(banner.locator('.govuk-notification-banner__title')).toHaveText('Soirbheachas');
  await expect(banner.locator('.govuk-notification-banner__heading')).toHaveText('Chaidh am measgaiche a shÃ bhailte gu soirbheachail!');
  await showCaption(page, 'Outcome 2 (Live gd-GB): Banner updates reactively to "Soirbheachas" and Gàidhlig save message', 2500);

  // Outcome 3: Error state (mock 403 error)
  await page.route('**/api/estimates*', r => {
    if (r.request().method() === 'POST' || r.request().method() === 'PUT') {
      r.fulfill({ status: 403, json: { message: 'Forbidden access' } });
    } else {
      r.continue();
    }
  });
  await page.goto('/builder');
  await page.locator('#language-select').selectOption('gd-GB');
  await page.locator('#estimate-title').fill('Error Test Estimate');
  await page.locator('.action-buttons button.btn-primary').click();
  
  const errBanner = page.locator('.govuk-notification-banner--error');
  await expect(errBanner).toBeVisible();
  await expect(errBanner.locator('.govuk-notification-banner__title')).toHaveText('Mearachd');
  await showCaption(page, 'Outcome 3 (Error State): GOV.UK error banner displayed on 403 Forbidden with localized title "Mearachd"', 2500);
});
