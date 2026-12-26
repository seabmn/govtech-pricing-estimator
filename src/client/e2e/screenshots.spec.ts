import { test } from '@playwright/test';

test.describe('AB-1060 Screenshots', () => {
  test('capture before screenshot AB-1060', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1060-before.png', fullPage: true });
  });

  test('capture after screenshot AB-1060', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.locator('#persona-select').selectOption('CommercialDirector');
    // Perform an action to show the success banner
    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(500); // Wait for UI update
    await page.click('button:has-text("Save Estimate")');
    // Wait for the banner to be visible
    await page.waitForTimeout(2000);
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1060-after.png', fullPage: true });
  });
});
