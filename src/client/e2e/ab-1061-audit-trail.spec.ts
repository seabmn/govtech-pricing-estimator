import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('AB-1061 Production Observability & Audit Trail E2E', () => {
  test('should verify empty state audit trail when audit entries are empty', async ({ page }) => {
    await page.route('**/api/estimates', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([
          { id: 'est-empty', title: 'Empty Audit Estimate', grossTotal: 5000, createdAt: '2026-12-27', rateCardVersionLabel: 'v1.0' }
        ])
      });
    });

    await page.route('**/api/estimates/est-empty/audit', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([])
      });
    });

    await page.goto('/estimates');
    await expect(page.locator('text=Empty Audit Estimate')).toBeVisible();

    await page.click('button:has-text("Audit")');
    await expect(page.locator('.govuk-inset-text')).toContainText('No audit entries recorded for this estimate yet.');

    const accessibilityScanResults = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResults.violations).toEqual([]);
  });

  test('should verify populated state audit trail with table containing Created entry and persona', async ({ page }) => {
    await page.route('**/api/estimates', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([
          { id: 'est-populated', title: 'Populated Audit Estimate', grossTotal: 12000, createdAt: '2026-12-27', rateCardVersionLabel: 'v1.0' }
        ])
      });
    });

    await page.route('**/api/estimates/est-populated/audit', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([
          {
            id: 'audit-1',
            estimateId: 'est-populated',
            actorPersona: 'CommercialDirector',
            action: 'Created',
            beforeGrossTotal: 0,
            afterGrossTotal: 12000,
            summary: 'Created estimate Populated Audit Estimate',
            timestampUtc: new Date().toISOString(),
            correlationId: 'corr-123'
          }
        ])
      });
    });

    await page.goto('/estimates');
    await expect(page.locator('text=Populated Audit Estimate')).toBeVisible();

    await page.click('button:has-text("Audit")');
    const auditTable = page.locator('table.govuk-table').last();
    await expect(auditTable).toBeVisible();
    await expect(auditTable.locator('td', { hasText: /^Created$/ })).toBeVisible();
    await expect(auditTable.locator('td', { hasText: 'CommercialDirector' })).toBeVisible();

    const accessibilityScanResults = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResults.violations).toEqual([]);
  });
});
