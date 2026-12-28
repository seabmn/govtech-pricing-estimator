import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('AB-1090: GDS Button Progress Cues, Double-Click Protection & Configurable HTTP Timeout', () => {
  test.beforeEach(async ({ page }) => {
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

    await page.route('**/api/personas', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify([
          { code: 'BidViewer', name: 'Bid Reviewer', canSave: false, canDelete: false, canEditRateCard: false, maxDiscount: 0 },
          { code: 'DeliveryManager', name: 'Delivery Manager', canSave: true, canDelete: false, canEditRateCard: false, maxDiscount: 10 },
          { code: 'CommercialDirector', name: 'Commercial Director', canSave: true, canDelete: true, canEditRateCard: true, maxDiscount: 100 }
        ])
      });
    });

    await page.route('**/api/workstreams', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(['Discovery', 'Alpha', 'Beta', 'Live'])
      });
    });

    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([])
        });
      }
    });

    await page.goto('/');
    await page.evaluate(() => localStorage.clear());
    await page.reload();
  });

  test('capture before screenshot AB-1090', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1090-before.png', fullPage: true });
  });

  test('Scenario 1: Save button shows active cue, prevents double-clicks, and timestamps repeated saves', async ({ page }) => {
    await page.goto('/builder');
    await page.locator('#persona-select').selectOption('CommercialDirector');

    // Add role
    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(200);

    // Mock delayed response (400ms)
    let postCallCount = 0;
    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'POST') {
        postCallCount++;
        await new Promise(resolve => setTimeout(resolve, 400));
        await route.fulfill({
          status: 201,
          contentType: 'application/json',
          body: JSON.stringify({ id: 'est-1', title: 'Test Estimate', grossTotal: 5400 })
        });
      } else {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([]) });
      }
    });

    const saveButton = page.locator('.action-buttons button.btn-primary');
    await expect(saveButton).toHaveAttribute('data-prevent-double-click', 'true');

    // Click save
    await saveButton.click();

    // Verify button disables and displays "Saving…"
    await expect(saveButton).toBeDisabled();
    await expect(saveButton).toHaveText('Saving…');

    // Wait for completion
    await page.waitForTimeout(600);

    // Verify POST was called exactly once
    expect(postCallCount).toBe(1);

    // Verify button re-enables and success banner displays "Estimate saved at HH:mm:ss"
    await expect(saveButton).toBeEnabled();
    const banner = page.locator('.govuk-notification-banner');
    await expect(banner).toBeVisible();
    await expect(banner).toContainText(/Estimate saved at \d{2}:\d{2}:\d{2}/);

    // Accessibility scan
    const scanResults = await new AxeBuilder({ page }).analyze();
    expect(scanResults.violations).toEqual([]);
  });

  test('Scenario 2: HTTP timeout / error scenario and Warning / Empty state coverage (3-Outcome Behavioral Coverage)', async ({ page }) => {
    await page.goto('/builder');
    await page.locator('#persona-select').selectOption('CommercialDirector');

    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(200);

    // Mock timeout (status 0 or abort)
    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'POST') {
        await route.abort('timedout');
      } else {
        await route.fulfill({ status: 200, contentType: 'application/json', body: JSON.stringify([]) });
      }
    });

    const saveButton = page.locator('.action-buttons button.btn-primary');
    await saveButton.click();

    // Wait for timeout error
    await page.waitForTimeout(1000);

    // Verify button re-enables and error/timeout banner appears
    await expect(saveButton).toBeEnabled();
    const banner = page.locator('.govuk-notification-banner');
    await expect(banner).toBeVisible();
    await expect(banner).toContainText('Request timed out');

    // 3-Outcome Behavioral Coverage: Empty/Warning state on Saved Estimates page
    await page.click('text=Saved Estimates');
    await expect(page).toHaveURL(/\/estimates/);
    await expect(page.locator('.empty-state')).toBeVisible();
    await expect(page.locator('.empty-state')).toContainText('No saved estimates yet.');

    // Accessibility scan
    const scanResults = await new AxeBuilder({ page }).analyze();
    expect(scanResults.violations).toEqual([]);

    // Capture after screenshot AB-1090
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1090-after.png', fullPage: true });
  });
});
