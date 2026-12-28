import { test } from '@playwright/test';

test('Capture after screenshot for AB-1061', async ({ page }) => {
  await page.route('**/api/estimates', async (route) => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify([
        { id: 'est-after', title: 'After Audit Estimate', grossTotal: 12345, createdAt: '2026-12-27', rateCardVersionLabel: 'v1.0' }
      ])
    });
  });
  await page.route('**/api/estimates/est-after/audit', async (route) => {
    await route.fulfill({
      status: 200,
      contentType: 'application/json',
      body: JSON.stringify([
        {
          id: 'audit-after-1',
          estimateId: 'est-after',
          actorPersona: 'CommercialDirector',
          action: 'Modified',
          beforeGrossTotal: 10000,
          afterGrossTotal: 12345,
          summary: 'Modified estimate After Audit Estimate',
          timestampUtc: new Date().toISOString(),
          correlationId: 'corr-after-123'
        }
      ])
    });
  });

  await page.goto('/estimates');
  await page.waitForLoadState('networkidle');
  await page.click('text=After Audit Estimate');
  await page.click('button:has-text("Audit")');
  await page.waitForSelector('table.govuk-table');

  await page.screenshot({ path: '../../specs/reviews/assets/AB-1061-after.png', fullPage: true });
});
