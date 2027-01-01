import { test, expect } from '@playwright/test';
import { runDualViewportWalkthrough, moveAndClick, moveAndFill, moveAndSelect, showCaption } from './walkthrough-helper';

test('AB-1052B Margin Sandbox UI Walkthrough', async ({ page }) => {
  test.setTimeout(120000);
  await runDualViewportWalkthrough(page, async (vpLabel) => {
    // 1. CommercialDirector allocates roles and sees gross margin
    await showCaption(page, 'Scenario 1: CommercialDirector checks Margin Sandbox');
    // Click the button inside the role card for 'Senior Dev'
    await moveAndClick(page, page.locator('.role-card', { hasText: 'Senior Dev' }).locator('button.role-info'));
    await moveAndFill(page, page.locator('.days-input').first(), '10');
    // Set contingency to 0 to match scenario
    await moveAndFill(page, page.locator('#contingency-input'), '0');
    
    // Validate values (these should be dynamically updated in the sandbox)
    const margin = page.locator('.margin-sandbox');
    await expect(margin).toContainText('£2,300.00');
    await expect(margin).toContainText('35%');

    // 2. Low margin warning
    await showCaption(page, 'Scenario 2: Low margin warning (< 25%)');
    await moveAndFill(page, page.locator('#discount-input'), '30');
    await expect(margin).toContainText('Warning');
    await expect(page.locator('button', { hasText: 'Simulate Swap' })).toBeVisible();

    // 3. DeliveryManager discount restriction
    await showCaption(page, 'Scenario 3: DeliveryManager discount restriction');
    await page.evaluate(() => localStorage.setItem('govtech_active_persona', 'DeliveryManager'));
    await page.reload();
    await moveAndFill(page, page.locator('#discount-input'), '15');
    await expect(page.locator('.govuk-notification-banner')).toContainText('permits discounts up to 10%');

    // 4. BidViewer permission restriction
    await showCaption(page, 'Scenario 4: BidViewer write access restriction');
    await page.evaluate(() => localStorage.setItem('govtech_active_persona', 'BidViewer'));
    await page.reload();
    // Try to click an action that requires write
    await expect(page.locator('button', { hasText: 'Save Estimate' })).toBeHidden();
  });
});
