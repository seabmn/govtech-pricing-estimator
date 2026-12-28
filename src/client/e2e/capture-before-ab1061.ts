import { test } from '@playwright/test';

test('Capture before screenshot for AB-1061', async ({ page }) => {
  await page.goto('/estimates');
  await page.waitForLoadState('networkidle');
  await page.screenshot({ path: '../../specs/reviews/assets/AB-1061-before.png', fullPage: true });
});
