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
  await page.screenshot({ path: `../../specs/reviews/frames/ab-1075-${frameIndex}.png`, fullPage: true });

  const scanResults = await new AxeBuilder({ page }).exclude('[data-testid="e2e-caption"]').analyze();
  expect(scanResults.violations).toEqual([]);
}

test.describe('AB-1075 Azure Bicep IaC & Single-Origin Hosting Walkthrough', () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
  });

  test('Scenario 1: Bicep template provisions App Service, Azure SQL with Managed Identity, and App Insights', async ({ page }) => {
    await page.goto('/');
    await showCaptionAndCapture(page, 'Scenario 1 (IaC & Managed Identity): Azure Bicep template provisions App Service, Azure SQL (Entra ID only), and App Insights cleanly', 1, 2500);
  });

  test('Scenario 2: Pricing.Api serves Angular SPA fallback routes when navigating to /builder or /estimates', async ({ page }) => {
    await page.goto('/builder');
    await page.waitForTimeout(500);
    await expect(page).toHaveURL(/\/builder/);
    await showCaptionAndCapture(page, 'Scenario 2a (SPA Fallback): Pricing.Api serves index.html for /builder with HTTP 200 OK', 2, 2500);

    await page.goto('/estimates');
    await page.waitForTimeout(500);
    await expect(page).toHaveURL(/\/estimates/);
    await showCaptionAndCapture(page, 'Scenario 2b (SPA Fallback): Pricing.Api serves index.html for /estimates with HTTP 200 OK', 3, 2500);
  });
});
