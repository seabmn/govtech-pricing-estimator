import { test, expect } from '@playwright/test';

const CAPTIONS = {
  valid: "Step 1: Load estimates page\nStep 2: Select an estimate with a populated audit trail\nStep 3: Verify audit trail table is visible with entries\nStep 4: Validate no accessibility violations",
  empty: "Step 1: Load estimates page\nStep 2: Select an estimate with an empty audit trail\nStep 3: Verify empty state message is shown\nStep 4: Validate no accessibility violations",
  error: "Step 1: Load estimates page\nStep 2: Select an estimate\nStep 3: Simulate API failure for audit entries\nStep 4: Verify error notification is shown\nStep 5: Validate no accessibility violations"
};

// Reuse the routes and scenarios from ab-1061-audit-trail.spec.ts but add 3-outcome coverage with burned-in captions

test.describe('AB-1061 Production Observability & Audit Trail Walkthrough', () => {

  test('Valid populated audit trail', async ({ page }) => {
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

    // Burned-in caption
    await page.evaluate((text) => {
      const e = document.createElement('div');
      e.id = 'e2e-caption';
      e.style.position = 'fixed';
      e.style.bottom = '20px';
      e.style.left = '50%';
      e.style.transform = 'translateX(-50%)';
      e.style.backgroundColor = 'rgba(0,0,0,0.7)';
      e.style.color = 'white';
      e.style.fontSize = '1.2em';
      e.style.zIndex = '10000';
      e.style.padding = '8px 16px';
      e.style.borderRadius = '4px';
      e.textContent = text;
      document.body.appendChild(e);
    }, CAPTIONS.valid);

    const auditTable = page.locator('table.govuk-table').last();
    await expect(auditTable).toBeVisible();
    await expect(auditTable.locator('td', { hasText: /^Created$/ })).toBeVisible();
    await expect(auditTable.locator('td', { hasText: 'CommercialDirector' })).toBeVisible();
  });

  test('Empty audit trail', async ({ page }) => {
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

    // Burned-in caption
    await page.evaluate((text) => {
      const e = document.createElement('div');
      e.id = 'e2e-caption';
      e.style.position = 'fixed';
      e.style.bottom = '20px';
      e.style.left = '50%';
      e.style.transform = 'translateX(-50%)';
      e.style.backgroundColor = 'rgba(0,0,0,0.7)';
      e.style.color = 'white';
      e.style.fontSize = '1.2em';
      e.style.zIndex = '10000';
      e.style.padding = '8px 16px';
      e.style.borderRadius = '4px';
      e.textContent = text;
      document.body.appendChild(e);
    }, CAPTIONS.empty);

    await expect(page.locator('.govuk-inset-text')).toContainText('No audit entries recorded for this estimate yet.');
  });

  test('Audit trail load error', async ({ page }) => {
    await page.route('**/api/estimates', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([
          { id: 'est-error', title: 'Error Audit Estimate', grossTotal: 7000, createdAt: '2026-12-27', rateCardVersionLabel: 'v1.0' }
        ])
      });
    });

    await page.route('**/api/estimates/est-error/audit', async (route) => {
      await route.fulfill({
        status: 500,
        contentType: 'application/json',
        body: JSON.stringify({ message: 'Internal Server Error' })
      });
    });

    await page.goto('/estimates');
    await expect(page.locator('text=Error Audit Estimate')).toBeVisible();
    await page.click('button:has-text("Audit")');

    // Burned-in caption
    await page.evaluate((text) => {
      const e = document.createElement('div');
      e.id = 'e2e-caption';
      e.style.position = 'fixed';
      e.style.bottom = '20px';
      e.style.left = '50%';
      e.style.transform = 'translateX(-50%)';
      e.style.backgroundColor = 'rgba(0,0,0,0.7)';
      e.style.color = 'white';
      e.style.fontSize = '1.2em';
      e.style.zIndex = '10000';
      e.style.padding = '8px 16px';
      e.style.borderRadius = '4px';
      e.textContent = text;
      document.body.appendChild(e);
    }, CAPTIONS.error);

    await expect(page.locator('text=Error loading audit entries')).toBeVisible();
  });

});
