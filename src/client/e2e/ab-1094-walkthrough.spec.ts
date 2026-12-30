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
  await page.screenshot({ path: `../../specs/reviews/frames/ab-1094-${frameIndex}.png`, fullPage: true });

  const scanResults = await new AxeBuilder({ page }).exclude('[data-testid="e2e-caption"]').analyze();
  expect(scanResults.violations).toEqual([]);
}

test.describe('AB-1094 SFIA Rate Card & 3-Persona Role UX Walkthrough', () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
  });

  test('Scenario 1: Rate card controls and 7 SFIA roles per RateCards.Edit permission', async ({ page }) => {
    // BidViewer persona
    await page.evaluate(() => {
      localStorage.setItem('govtech_locale', 'en-GB');
      localStorage.setItem('govtech_active_persona', 'BidViewer');
    });
    await page.goto('/rate-card');
    await page.waitForTimeout(500);

    // Assert table headers display localized Role and Daily Rate
    await expect(page.locator('th.govuk-table__header').nth(0)).toContainText(/role/i);
    await expect(page.locator('th.govuk-table__header').nth(3)).toContainText(/daily rate/i);

    // Assert 7 seeded SFIA roles render
    const rows = page.locator('tbody.govuk-table__body tr');
    await expect(rows).toHaveCount(7);

    // Publish button hidden for BidViewer
    await expect(page.locator('button', { hasText: 'Publish New Version' })).toHaveCount(0);
    await showCaptionAndCapture(page, 'Scenario 1a (BidViewer): Rate card shows 7 SFIA roles, localized headers, and Publish button is hidden', 1, 2500);

    // DeliveryManager persona
    await page.evaluate(() => {
      localStorage.setItem('govtech_active_persona', 'DeliveryManager');
    });
    await page.reload();
    await page.waitForTimeout(500);
    await expect(page.locator('button', { hasText: 'Publish New Version' })).toHaveCount(0);
    await showCaptionAndCapture(page, 'Scenario 1b (DeliveryManager): Publish button is hidden', 2, 2500);

    // CommercialDirector persona
    await page.evaluate(() => {
      localStorage.setItem('govtech_active_persona', 'CommercialDirector');
    });
    await page.reload();
    await page.waitForTimeout(500);
    const publishBtn = page.locator('button', { hasText: 'Publish New Version' });
    await expect(publishBtn).toBeVisible();
    await showCaptionAndCapture(page, 'Scenario 1c (CommercialDirector): Publish New Version button is visible', 3, 2500);
  });

  test('Scenario 2: Estimate register action visibility based on RBAC', async ({ page }) => {
    // BidViewer
    await page.evaluate(() => {
      localStorage.setItem('govtech_locale', 'en-GB');
      localStorage.setItem('govtech_active_persona', 'BidViewer');
    });
    await page.goto('/estimates');
    await page.waitForTimeout(500);
    await expect(page.locator('button', { hasText: 'Save Estimate' })).toHaveCount(0);
    await expect(page.locator('button', { hasText: 'Delete' })).toHaveCount(0);
    await showCaptionAndCapture(page, 'Scenario 2a (BidViewer): Save Estimate and Delete buttons are hidden on /estimates', 4, 2500);

    // DeliveryManager
    await page.evaluate(() => {
      localStorage.setItem('govtech_active_persona', 'DeliveryManager');
    });
    await page.reload();
    await page.waitForTimeout(500);
    await expect(page.locator('button', { hasText: 'Save Estimate' })).toBeVisible();
    await expect(page.locator('button', { hasText: 'Delete' })).toHaveCount(0);
    await showCaptionAndCapture(page, 'Scenario 2b (DeliveryManager): Save Estimate visible, Delete button hidden', 5, 2500);

    // CommercialDirector
    await page.evaluate(() => {
      localStorage.setItem('govtech_active_persona', 'CommercialDirector');
    });
    await page.reload();
    await page.waitForTimeout(500);
    await expect(page.locator('button', { hasText: 'Save Estimate' })).toBeVisible();
    await expect(page.locator('button', { hasText: 'Delete' }).first()).toBeVisible();
    await showCaptionAndCapture(page, 'Scenario 2c (CommercialDirector): Both Save Estimate and Delete buttons are visible', 6, 2500);
  });

  test('Scenario 3: Rate card displays warning when no SFIA roles are defined', async ({ page }) => {
    // Mock API returning zero role rate versions or empty roleRateDetails
    await page.route('**/api/rate-card-versions*', async (route) => {
      if (route.request().method() === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([{ id: '1', versionLabel: 'v1.0', effectiveFromUtc: new Date().toISOString(), defaultAnnualUpliftPercent: 5, isLocked: false, createdByPersona: 'CommercialDirector', rates: {}, roleRateDetails: [] }])
        });
      } else {
        await route.continue();
      }
    });

    await page.goto('/rate-card');
    await page.waitForTimeout(500);

    const warningBanner = page.locator('.govuk-warning-text');
    await expect(warningBanner).toBeVisible();
    await expect(warningBanner).toContainText('No SFIA roles currently defined');
    await expect(page.locator('tbody.govuk-table__body tr')).toHaveCount(0);

    await showCaptionAndCapture(page, 'Scenario 3 (Zero Roles): GDS warning banner "No SFIA roles currently defined" is shown and table body is empty', 7, 2500);
  });

  test('Scenario 4: Unauthorized attempts to delete estimates return 403 Forbidden', async ({ page }) => {
    // Test BidViewer delete -> 403 ProblemDetails
    await page.route('**/api/estimates/*', async (route) => {
      if (route.request().method() === 'DELETE') {
        await route.fulfill({
          status: 403,
          contentType: 'application/json',
          body: JSON.stringify({ status: 403, title: 'Domain Error', detail: '403 Forbidden' })
        });
      } else {
        await route.continue();
      }
    });

    await page.evaluate(() => {
      localStorage.setItem('govtech_locale', 'en-GB');
      localStorage.setItem('govtech_active_persona', 'BidViewer');
    });

    const response = await page.request.delete('/api/estimates/00000000-0000-0000-0000-000000000001', {
      headers: { 'X-Active-Persona': 'BidViewer' }
    });
    expect(response.status()).toBe(403);
    const body = await response.json();
    expect(body.status).toBe(403);
    expect(body.detail).toContain('Unauthorized');

    await page.goto('/estimates');
    await page.waitForTimeout(500);
    await showCaptionAndCapture(page, 'Scenario 4 (403 Forbidden): Unauthorized delete returns HTTP 403 with ProblemDetails error', 8, 2500);
  });
});
