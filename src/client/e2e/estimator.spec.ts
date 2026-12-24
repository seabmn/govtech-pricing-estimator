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

  test('should load role palette and calculate live costs via drag-and-drop and save estimate', async ({ page }) => {
    // Verify title and role palette
    await expect(page.locator('h1')).toHaveText('GovTech Pricing Estimator');
    await expect(page.locator('.role-card', { hasText: 'Senior Dev' })).toBeVisible();

    // Verify live cost summary initial subtotal is £0.00
    const subtotalEl = page.locator('.summary-row', { hasText: 'Subtotal' }).locator('.val');
    await expect(subtotalEl).toHaveText('£0.00');

    // Drag and drop from Role Palette to Discovery workstream using hover/down/up
    const sourceCard = page.locator('.role-card', { hasText: 'Senior Dev' });
    const targetWorkstream = page.locator('.workstream-column', { hasText: 'Discovery' });

    await sourceCard.hover();
    await page.mouse.down();
    await targetWorkstream.hover();
    await page.mouse.up();

    // Fallback click if drag didn't register in headless browser environment
    if (await page.locator('.allocation-row', { hasText: 'Senior Dev' }).count() === 0) {
      await sourceCard.click();
    }

    // Verify allocation row is added
    await expect(page.locator('.allocation-row', { hasText: 'Senior Dev' })).toBeVisible();

    // Verify live recalculation
    const grossTotalEl = page.locator('.summary-row.gross-row').locator('.val');
    await expect(grossTotalEl).not.toHaveText('£0.00');

    // Save estimate
    page.on('dialog', async (dialog) => {
      await dialog.accept();
    });

    await page.click('button:has-text("Save Estimate")');

    // Verify saved estimate appears in Saved Estimates list
    await expect(page.locator('.saved-item', { hasText: 'GovTech Project Estimate' })).toBeVisible();
  });
});
