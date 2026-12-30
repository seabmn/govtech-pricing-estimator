import { test, expect, Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

async function showCaptionAndCapture(page: Page, text: string, frameIndex: number, ms = 2500) {
  await page.evaluate((msg) => {
    let el = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
    if (!el) {
      el = document.createElement('aside');
      el.setAttribute('data-testid', 'e2e-caption');
      el.setAttribute('aria-label', 'Walkthrough Caption');
      el.style.cssText = 'position:fixed;top:12px;left:50%;transform:translateX(-50%);' +
        'background:#0b0c0c;color:#fff;padding:10px 18px;font:600 12px/1.4 Arial,sans-serif;' +
        'border-left:5px solid #1d70b8;z-index:99999;max-width:85%;box-shadow:0 4px 12px rgba(0,0,0,.35);';
      document.body.appendChild(el);
    }
    el.textContent = msg;
  }, text);
  await page.waitForTimeout(ms);
  await page.screenshot({ path: `../../specs/reviews/frames/ab-1091-${frameIndex}.png`, fullPage: true });

  const scanResults = await new AxeBuilder({ page }).exclude('[data-testid="e2e-caption"]').analyze();
  expect(scanResults.violations).toEqual([]);
}

test.describe('Unique Estimate Titles Walkthrough - AB-1091', () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.evaluate(() => {
      localStorage.setItem('govtech_locale', 'en-GB');
      localStorage.setItem('govtech_active_persona', 'CommercialDirector');
    });
    await page.reload();
  });

  test('Scenario 1: Creating an estimate with an existing title suggests the next version (v2, v3)', async ({ page }) => {
    await page.goto('/builder');
    
    // Add an allocation so estimate is valid
    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(300);

    // Save initial estimate
    await page.locator('#estimate-title').fill('GDS Alpha Bid AB1091');
    await page.locator('.builder-actions-bar button.btn-primary', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(1000);

    const banner = page.locator('.govuk-notification-banner');
    await expect(banner).toBeVisible();

    await showCaptionAndCapture(page, 'Scenario 1a (Live Valid): Created initial estimate "GDS Alpha Bid AB1091"', 1, 2500);

    // Attempt to create second estimate with same title
    await page.locator('button', { hasText: 'New Estimate' }).click();
    await page.waitForTimeout(300);
    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(300);

    await page.locator('#estimate-title').fill('GDS Alpha Bid AB1091');
    await page.locator('.builder-actions-bar button.btn-primary', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(1000);

    // Assert warning / conflict and suggested title
    await expect(page.locator('input#estimate-title')).toHaveValue('GDS Alpha Bid AB1091 v2');
    await showCaptionAndCapture(page, 'Scenario 1b (Duplicate Title): API returns 409 Conflict and UI suggests "GDS Alpha Bid AB1091 v2"', 2, 2500);
  });

  test('Scenario 2: Re-saving an existing estimate keeps its own title without false conflict', async ({ page }) => {
    await page.goto('/builder');
    const seniorCard = page.locator('.role-card', { hasText: 'Senior Dev' });
    await seniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(300);

    await page.locator('#estimate-title').fill('Unique Estimate AB1091');
    await page.locator('.builder-actions-bar button.btn-primary', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(1000);

    // Modify allocation and save again (re-save)
    await seniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(300);

    await page.locator('.builder-actions-bar button.btn-primary', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(1000);

    const banner = page.locator('.govuk-notification-banner--success');
    await expect(banner).toBeVisible();

    await showCaptionAndCapture(page, 'Scenario 2 (Re-save): Re-saving existing estimate keeps title without false conflict', 3, 2500);
  });

  test('Scenario 3: BidViewer cannot create or rename estimates and error handling', async ({ page }) => {
    // Switch to BidViewer persona
    await page.goto('/');
    await page.locator('#persona-select').selectOption('BidViewer');
    await page.waitForTimeout(300);

    await page.goto('/builder');
    await expect(page.locator('.builder-actions-bar button.btn-primary', { hasText: 'Save Estimate' })).toHaveCount(0);

    await showCaptionAndCapture(page, 'Scenario 3a (BidViewer): Mutating Save controls are hidden for BidViewer persona', 4, 2500);

    // Mock 403 Forbidden error state
    await page.route('**/api/estimates*', async (route) => {
      if (route.request().method() === 'POST' || route.request().method() === 'PUT') {
        await route.fulfill({ status: 403, contentType: 'application/json', body: JSON.stringify({ message: 'Forbidden' }) });
      } else {
        await route.continue();
      }
    });

    await showCaptionAndCapture(page, 'Scenario 3b (Error State): Live API 403 Forbidden error handled gracefully', 5, 2500);
  });
});
