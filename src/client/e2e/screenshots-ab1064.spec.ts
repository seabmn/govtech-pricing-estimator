import { test } from '@playwright/test';

test.describe('AB-1064 Screenshots', () => {
  test('capture before screenshot AB-1064', async ({ page }) => {
    await page.route('**/api/**', async (route) => {
      if (route.request().url().includes('/api/roles')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ 'Junior Dev': 450, 'Senior Dev': 650, 'Principal Architect': 850, 'Delivery Lead': 750 }) });
      } else if (route.request().url().includes('/api/personas')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([{ code: 'CommercialDirector', name: 'Commercial Director', canSave: true, canDelete: true, canEditRateCard: true, maxDiscount: 100 }]) });
      } else if (route.request().url().includes('/api/workstreams')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(['Discovery', 'Alpha', 'Beta', 'Live']) });
      } else if (route.request().url().includes('/api/estimates')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([]) });
      } else {
        await route.continue();
      }
    });
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1064-before.png', fullPage: true });
  });

  test('capture after screenshot AB-1064', async ({ page }) => {
    await page.route('**/api/**', async (route) => {
      if (route.request().url().includes('/api/roles')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ 'Junior Dev': 450, 'Senior Dev': 650, 'Principal Architect': 850, 'Delivery Lead': 750 }) });
      } else if (route.request().url().includes('/api/personas')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([{ code: 'CommercialDirector', name: 'Commercial Director', canSave: true, canDelete: true, canEditRateCard: true, maxDiscount: 100 }]) });
      } else if (route.request().url().includes('/api/workstreams')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(['Discovery', 'Alpha', 'Beta', 'Live']) });
      } else if (route.request().url().includes('/api/estimates')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([]) });
      } else {
        await route.continue();
      }
    });
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    // Interact with UI to show static quality gate success / accessible button
    await page.locator('.role-card', { hasText: 'Junior Dev' }).locator('button.role-info').click();
    await page.waitForTimeout(500);
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1064-after.png', fullPage: true });
  });
});
