import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('AB-1067: Duplicate Banner & Title Label', () => {
  test('capture before screenshot AB-1067', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1067-before.png', fullPage: true });
  });

  test('should verify estimate title label, single notification banner count 1, and zero axe violations', async ({ page }) => {
    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'POST') {
        await route.fulfill({
          status: 201,
          contentType: 'application/json',
          body: JSON.stringify({ id: 'est-1', title: 'Test Estimate', grossTotal: 5400 })
        });
      } else {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([]) });
      }
    });

    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.locator('#persona-select').selectOption('CommercialDirector');

    // 1. Verify visible GDS label for estimate title
    const titleLabel = page.locator('label[for="estimate-title"]');
    await expect(titleLabel).toBeVisible();
    await expect(titleLabel).toHaveText('Estimate Title');

    const titleInput = page.locator('#estimate-title');
    await expect(titleInput).toBeVisible();

    // 2. Add role to trigger save and notification banner count 1
    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(500);

    await page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(1000);

    const banners = page.locator('.govuk-notification-banner');
    await expect(banners).toHaveCount(1);
    await expect(banners.first()).toContainText(/Estimate saved at \d{2}:\d{2}:\d{2}/);

    // 3. Axe accessibility scan
    const scanResults = await new AxeBuilder({ page }).analyze();
    expect(scanResults.violations).toEqual([]);

    // 4. Capture after screenshot AB-1067
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1067-after.png', fullPage: true });
  });
});
