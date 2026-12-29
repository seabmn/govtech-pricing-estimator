import { test, expect } from '@playwright/test';

test.describe('Unique Estimate Titles Walkthrough', () => {
  test('Scenario: Creating an estimate with an existing title suggests the next version (v2, v3)', async ({ page }) => {
    // Navigate to builder
    await page.goto('/builder');
    
    // Create first estimate
    await page.fill('input[placeholder="Estimate Title"]', 'GDS Alpha Bid');
    await page.click('button:text("Save Estimate")');
    await page.waitForTimeout(2500); // 2500ms hold

    // Attempt to create second estimate with same title
    await page.click('button:text("New Estimate")');
    await page.fill('input[placeholder="Estimate Title"]', 'GDS Alpha Bid');
    await page.click('button:text("Save Estimate")');
    
    // Assert conflict and suggested title
    await expect(page.locator('text="Title already exists. Suggested version: GDS Alpha Bid v2"')).toBeVisible();
    await expect(page.locator('input[placeholder="Estimate Title"]')).toHaveValue('GDS Alpha Bid v2');
    await page.waitForTimeout(2500);
  });

  test('Scenario: Re-saving an existing estimate keeps its own title without false conflict', async ({ page }) => {
    await page.goto('/builder');
    await page.fill('input[placeholder="Estimate Title"]', 'Unique Estimate');
    await page.click('button:text("Save Estimate")');
    await page.waitForTimeout(2500);
    
    // Save again without changes
    await page.getByRole('button', { name: 'Save Estimate' }).first().click();
    await expect(page.locator('.govuk-notification-banner')).toBeVisible();
    await page.waitForTimeout(2500);
  });

  test('Scenario: BidViewer cannot create or rename estimates', async ({ page }) => {
    await page.goto('/');
    await page.selectOption('select', 'BidViewer');
    
    await page.goto('/builder');
    await expect(page.getByRole('button', { name: 'Save Estimate' })).toHaveCount(0);
    await page.waitForTimeout(2500);
  });
});
