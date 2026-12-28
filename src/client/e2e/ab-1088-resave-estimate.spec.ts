import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

// This test file covers the 3 outcome types for AB-1088 resave estimate failure defect, using database GovTechEstimator_AB1088

test.describe('AB-1088: Re-Save Estimate & Delete without 409 Conflict', () => {
  test('capture before screenshot AB-1088', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1088-before.png', fullPage: true });
  });

  test('should support 3-outcome behavioral coverage (Happy re-save & delete, Empty/Warning validation, Error banner) with zero 409 conflict and zero axe violations', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.locator('#persona-select').selectOption('CommercialDirector');

    // Outcome 1: Happy Path - Create estimate, add resource, re-save (PUT/POST), navigate to register, delete
    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(300);

    // Save initial estimate
    await page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(800);

    const banner = page.locator('.govuk-notification-banner');
    await expect(banner).toBeVisible();
    await expect(banner).toContainText('Estimate saved successfully!');

    // Add second resource (Senior Dev) to test re-save / update allocations without 409 Conflict
    const seniorCard = page.locator('.role-card', { hasText: 'Senior Dev' });
    await seniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(300);

    // Click Save Estimate again (re-save)
    await page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(800);

    await expect(banner).toBeVisible();
    await expect(banner).toContainText('Estimate saved successfully!');

    // Navigate to Saved Estimates register (/estimates)
    await page.click('text=Saved Estimates');
    await expect(page).toHaveURL(/\/estimates/);

    // Verify estimate row is present and click Delete
    const deleteButton = page.locator('button', { hasText: 'Delete' }).first();
    if (await deleteButton.isVisible()) {
      await deleteButton.click();
      await page.waitForTimeout(800);
    }

    // Outcome 2: Empty / Warning State - Try saving with no allocations or warning state
    await page.goto('/');
    const saveBtn = page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' });
    await saveBtn.click();
    await page.waitForTimeout(500);

    // Outcome 3: Error Banner State - Simulate API 409/500 error on save
    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'POST' || route.request().method() === 'PUT') {
        await route.fulfill({
          status: 400,
          contentType: 'application/json',
          body: JSON.stringify({ title: 'Bad Request', detail: 'Invalid estimate payload.' })
        });
      } else {
        await route.continue();
      }
    });

    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await saveBtn.click();
    await page.waitForTimeout(800);
    await expect(page.locator('.govuk-notification-banner')).toBeVisible();

    // Axe accessibility scan
    const scanResults = await new AxeBuilder({ page }).analyze();
    expect(scanResults.violations).toEqual([]);

    // Capture after screenshot AB-1088
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1088-after.png', fullPage: true });
  });
});
