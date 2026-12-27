import { test } from '@playwright/test';

test.describe('AB-1061 Screenshots', () => {
  test('capture before and after screenshots AB-1061', async ({ page }) => {
    page.on('request', request => console.log('>>', request.method(), request.url()));
    // Setup mocks
    await page.route('**/api/**', async (route) => {
      const url = route.request().url();
      if (url.includes('/audit')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([{ action: 'Created', timestampUtc: '2026-12-27T10:00:00Z', summary: 'Initial estimate created' }]) });
      } else if (url.endsWith('/api/estimates')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([{ id: 'est-1', title: 'Existing Estimate', grossTotal: 1000, createdAt: '2026-12-27', rateCardVersionLabel: 'v1.0' }]) });
      } else {
        await route.continue();
      }
    });

    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/estimates');
    
    // Capture before screenshot
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1061-before.png', fullPage: true });

    // Interact: Click Audit button
    await page.click('text=Audit');
    await page.waitForTimeout(1000);

    // Capture after screenshot
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1061-after.png', fullPage: true });
  });
});
