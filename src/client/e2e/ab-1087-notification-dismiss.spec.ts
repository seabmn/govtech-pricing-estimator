import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('AB-1087 Notification Banner Dismissal & Auto-Clearing', () => {
  test.beforeEach(async ({ page }) => {
    await page.route('**/api/roles', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          'Junior Dev': 450,
          'Senior Dev': 650,
          'Principal Architect': 850,
          'Delivery Lead': 750
        })
      });
    });

    await page.route('**/api/personas', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([
          { code: 'BidViewer', name: 'Bid Reviewer', canSave: false, canDelete: false, canEditRateCard: false, maxDiscount: 0 },
          { code: 'DeliveryManager', name: 'Delivery Manager', canSave: true, canDelete: false, canEditRateCard: false, maxDiscount: 10 },
          { code: 'CommercialDirector', name: 'Commercial Director', canSave: true, canDelete: true, canEditRateCard: true, maxDiscount: 100 }
        ])
      });
    });

    await page.route('**/api/workstreams', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(['Discovery', 'Alpha', 'Beta', 'Live'])
      });
    });

    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([])
        });
      } else if (route.request().method() === 'POST') {
        const postData = JSON.parse(route.request().postData() || '{}');
        const newEst = {
          id: '123e4567-e89b-12d3-a456-426614174000',
          ...postData,
          grossTotal: 5400.00,
          createdAt: new Date().toISOString()
        };
        await route.fulfill({
          status: 201,
          contentType: 'application/json',
          body: JSON.stringify(newEst)
        });
      }
    });

    await page.goto('/');
    await page.evaluate(() => localStorage.clear());
    await page.reload();
  });

  test('capture before screenshot AB-1087', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1087-before.png', fullPage: true });
  });

  test('Scenario: Valid success banner manual dismissal and zero axe violations', async ({ page }) => {
    const saveButton = page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' });
    await saveButton.click();

    const banner = page.locator('app-notification-banner .govuk-notification-banner');
    await expect(banner).toBeVisible();
    await expect(banner.locator('.govuk-notification-banner__heading')).toHaveText(/Estimate saved at \d{2}:\d{2}:\d{2}/);

    const dismissButton = banner.locator('button', { hasText: 'Dismiss' });
    await expect(dismissButton).toBeVisible();

    const accessibilityScanResults = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResults.violations).toEqual([]);

    await dismissButton.click();
    await expect(banner).not.toBeVisible();
  });

  test('Scenario: Route navigation clears active notification banner', async ({ page }) => {
    const roleSelect = page.locator('#persona-select');
    await roleSelect.selectOption('BidViewer');

    const saveButton = page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' });
    await saveButton.click();

    const banner = page.locator('app-notification-banner .govuk-notification-banner');
    await expect(banner).toBeVisible();

    const estimatesNav = page.locator('a', { hasText: 'Saved Estimates' });
    await estimatesNav.click();

    await expect(page).toHaveURL(/\/estimates/);
    await expect(banner).not.toBeVisible();
  });

  test('Scenario: Error banner persistence until manually dismissed', async ({ page }) => {
    const roleSelect = page.locator('#persona-select');
    await roleSelect.selectOption('BidViewer');

    const saveButton = page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' });
    await saveButton.click();

    const banner = page.locator('app-notification-banner .govuk-notification-banner');
    await expect(banner).toBeVisible();
    await expect(banner).toHaveClass(/govuk-notification-banner--error/);

    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    await juniorCard.locator('.touch-ws-select').selectOption('Discovery');
    await juniorCard.locator('button', { hasText: 'Add' }).click();

    await expect(banner).toBeVisible();

    const dismissButton = banner.locator('button', { hasText: 'Dismiss' });
    await dismissButton.click();
    await expect(banner).not.toBeVisible();

    await page.screenshot({ path: '../../specs/reviews/assets/AB-1087-after.png', fullPage: true });
  });
});

