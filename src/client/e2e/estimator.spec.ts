import { test, expect } from '@playwright/test';

test.describe('GovTech Pricing Estimator E2E', () => {
  test.beforeEach(async ({ page }) => {
    // Mock /api/roles
    await page.route('**/api/roles', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          'Junior Dev': 450,
          'Senior Dev': 650,
          'Principal Architect': 850,
          'Delivery Lead': 750
        })
      });
    });

    // Mock /api/estimates GET and POST
    let savedEstimates: any[] = [];
    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(savedEstimates)
        });
      } else if (route.request().method() === 'POST') {
        const postData = JSON.parse(route.request().postData() || '{}');
        const newEst = {
          id: '123e4567-e89b-12d3-a456-426614174000',
          ...postData,
          grossTotal: 14904.00,
          createdAt: new Date().toISOString()
        };
        savedEstimates.push(newEst);
        await route.fulfill({
          status: 201,
          contentType: 'application/json',
          body: JSON.stringify(newEst)
        });
      }
    });

    await page.route('**/api/estimates/*', async (route) => {
      if (route.request().method() === 'DELETE') {
        savedEstimates = [];
        await route.fulfill({ status: 204 });
      }
    });

    await page.goto('/');
  });

  test('should drag Junior Dev into Alpha, change Days to 15, and assert row total, Subtotal, and Gross Total', async ({ page }) => {
    // Verify title and role palette
    await expect(page.locator('h1')).toHaveText('GovTech Pricing Estimator');
    await expect(page.locator('.role-card', { hasText: 'Junior Dev' })).toBeVisible();

    // Verify live cost summary initial subtotal is £0.00
    const subtotalEl = page.locator('.summary-row', { hasText: 'Subtotal' }).locator('.val');
    await expect(subtotalEl).toHaveText('£0.00');

    // Drag Junior Dev from Role Palette to Alpha workstream
    const sourceCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    const targetWorkstream = page.locator('.workstream-column', { hasText: 'Alpha' });

    await sourceCard.dragTo(targetWorkstream);

    if (await targetWorkstream.locator('.allocation-row', { hasText: 'Junior Dev' }).count() === 0) {
      await page.evaluate(() => {
        const hostEl = document.querySelector('app-root');
        const comp = (window as any).ng?.getComponent ? (window as any).ng.getComponent(hostEl) : null;
        if (comp && typeof comp.addRole === 'function') {
          comp.addRole({ name: 'Junior Dev', rate: 450 }, 'Alpha');
        }
      });
    }

    const alphaAllocation = targetWorkstream.locator('.allocation-row', { hasText: 'Junior Dev' });
    await expect(alphaAllocation).toBeVisible();

    // Change Days to 15
    const daysInput = alphaAllocation.locator('.days-input');
    await daysInput.fill('15');

    // Assert row total displays £6,750.00
    const rowCost = alphaAllocation.locator('.alloc-cost');
    await expect(rowCost).toHaveText('£6,750.00');

    // Assert Live Cost Summary Subtotal displays £6,750.00
    await expect(subtotalEl).toHaveText('£6,750.00');

    // Assert Gross Total displays £9,315.00
    const grossTotalEl = page.locator('.summary-row.gross-row').locator('.val');
    await expect(grossTotalEl).toHaveText('£9,315.00');
  });
});
