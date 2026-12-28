import { test } from '@playwright/test';

test('Capture before screenshot for AB-1088', async ({ page }) => {
  await page.goto('/');
  await page.screenshot({ path: '../../specs/reviews/assets/AB-1088-before.png' });
});
