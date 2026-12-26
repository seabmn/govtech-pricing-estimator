import { test } from '@playwright/test';

test.describe('AB-1051 Screenshots', () => {
  test('capture before and after screenshots AB-1051', async ({ page }) => {
    await page.route('**/api/**', async (route) => {
      const url = route.request().url();
      if (url.includes('/api/rate-card-versions/active')) {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify({
            id: '11111111-1111-1111-1111-111111111111',
            versionLabel: 'v1.0',
            effectiveFromUtc: '2026-11-01T00:00:00Z',
            defaultAnnualUpliftPercent: 5.0,
            isLocked: true,
            createdByPersona: 'CommercialDirector',
            rates: { 'Junior Dev': 450, 'Senior Dev': 650, 'Principal Architect': 850, 'Delivery Lead': 750 },
            roleRateDetails: []
          })
        });
      } else if (url.includes('/api/rate-card-versions')) {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([
            {
              id: '11111111-1111-1111-1111-111111111111',
              versionLabel: 'v1.0',
              effectiveFromUtc: '2026-11-01T00:00:00Z',
              defaultAnnualUpliftPercent: 5.0,
              isLocked: true,
              createdByPersona: 'CommercialDirector',
              rates: { 'Junior Dev': 450, 'Senior Dev': 650, 'Principal Architect': 850, 'Delivery Lead': 750 },
              roleRateDetails: []
            }
          ])
        });
      } else if (url.includes('/api/roles')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify({ 'Junior Dev': 450, 'Senior Dev': 650, 'Principal Architect': 850, 'Delivery Lead': 750 }) });
      } else if (url.includes('/api/personas')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([{ code: 'CommercialDirector', name: 'Commercial Director', canSave: true, canDelete: true, canEditRateCard: true, maxDiscount: 100 }]) });
      } else if (url.includes('/api/workstreams')) {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify(['Discovery', 'Alpha', 'Beta', 'Live']) });
      } else if (url.includes('/api/estimates')) {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([
            {
              id: '22222222-2222-2222-2222-222222222222',
              title: 'GOV.UK Sample Estimate',
              rateCardVersionLabel: 'v1.0',
              grossTotal: 9315.00,
              allocations: [],
              createdAt: '2026-12-01T00:00:00Z'
            }
          ])
        });
      } else {
        await route.continue();
      }
    });

    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/rate-card');
    await page.waitForTimeout(500);
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1051-before.png', fullPage: true });

    // Navigate to estimates or rate-card after publishing / viewing version badge
    await page.goto('/estimates');
    await page.waitForTimeout(500);
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1051-after.png', fullPage: true });
  });
});
