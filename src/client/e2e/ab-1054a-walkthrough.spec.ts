import { test, expect } from '@playwright/test';
import { 
  runDualViewportWalkthrough, 
  moveAndClick, 
  moveAndFill, 
  moveAndSelect, 
  showCaption 
} from './walkthrough-helper';

test('AB-1054A RACI Core Persistence Walkthrough', async ({ page }) => {
  await runDualViewportWalkthrough(page, async (viewportLabel) => {
    // Scenario: Empty RACI Matrix Initialization
    await showCaption(page, 'Scenario: Empty RACI Matrix Initialization', 2000);
    await page.goto('/raci');
    // Ensure 5 GDS deliverables
    const deliverables = page.locator('[data-testid="deliverable-row"]');
    await expect(deliverables).toHaveCount(5);
    // Ensure default role
    const roleSelects = page.locator('select[name^="role-"]');
    // Check first one defaults to '-- Select Role --'
    await expect(roleSelects.first()).toContainText('-- Select Role --');

    // Scenario: Successful RACI Matrix Persistence (Variation 1: CommercialDirector, en-GB, 1,2,3,4,5)
    await showCaption(page, 'Scenario: Successful RACI Persistence (CD, en-GB)', 2000);
    // Assume deliverables are 0-4
    for (let i = 0; i < 5; i++) {
        await moveAndSelect(page, page.locator(`select[name="role-deliverable-${i}-responsible"]`), 'R', `Setting R for deliverable ${i + 1}`);
    }
    await moveAndClick(page, page.locator('button:text("Save RACI Matrix")'), 'Saving RACI Matrix...');
    await expect(page.locator('[data-testid="notification-banner"]')).toBeVisible();

    // Scenario: Successful RACI Matrix Persistence (Variation 2: DeliveryManager, cy-GB, 5,4,3,2,1)
    // NOTE: Need to switch locale/persona
    await page.evaluate(() => {
        localStorage.setItem('govtech_locale', 'cy-GB');
        localStorage.setItem('govtech_active_persona', 'DeliveryManager');
    });
    await page.reload();
    await showCaption(page, 'Scenario: Successful RACI Persistence (DM, cy-GB)', 2000);
    // Reorder and assign
    for (let i = 0; i < 5; i++) {
        await moveAndSelect(page, page.locator(`select[name="role-deliverable-${i}-responsible"]`), 'A', `Setting A for deliverable ${i + 1}`);
    }
    await moveAndClick(page, page.locator('button:text("Save RACI Matrix")'), 'Saving RACI Matrix...');
    await expect(page.locator('[data-testid="notification-banner"]')).toBeVisible();

    // Scenario: Unauthorized RACI Persistence Forbidden
    await page.evaluate(() => {
        localStorage.setItem('govtech_active_persona', 'BidViewer');
    });
    await page.reload();
    await showCaption(page, 'Scenario: Unauthorized RACI Persistence Forbidden', 2000);
    await page.route('**/api/estimates/*/raci', route => route.fulfill({ status: 403 }));
    await moveAndClick(page, page.locator('button:text("Save RACI Matrix")'), 'Attempting to save without permissions...');
    await expect(page.locator('.govuk-notification-banner--warning')).toBeVisible();
    await expect(page.locator('.govuk-notification-banner--warning')).toContainText('You do not have permission');
  });
});
