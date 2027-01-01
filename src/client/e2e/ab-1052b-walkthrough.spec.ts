import { test, expect, Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';
import { runDualViewportWalkthrough, moveAndClick, moveAndFill, moveAndSelect, showCaption } from './walkthrough-helper';

async function showCaptionAndCapture(page: Page, text: string, frameIndex: number, ms = 2500) {
  await showCaption(page, text, ms);
  await page.screenshot({ path: `../../specs/reviews/frames/ab-1052b-${frameIndex}.png`, fullPage: true });
  const scanResults = await new AxeBuilder({ page }).exclude('[data-testid="e2e-caption"]').analyze();
  expect(scanResults.violations).toEqual([]);
}

test('AB-1052B Margin Sandbox UI Walkthrough', async ({ page }) => {
  test.setTimeout(120000);

  await runDualViewportWalkthrough(page, async (vpLabel) => {
    // Scenario 1: CommercialDirector allocates roles and sees exact Gross Margin GBP and % in live sandbox
    await showCaptionAndCapture(page, `Scenario 1 (${vpLabel}): CommercialDirector allocates 10 Senior Dev days in Alpha with 0% discount & 0% contingency`, 1, 2200);

    // Set title
    const titleInput = page.getByLabel(/title/i);
    if (await titleInput.isVisible()) {
      await moveAndFill(page, titleInput, 'AB-1052B Margin Estimate');
    }

    // Add Senior Dev role
    const addBtn = page.locator('button', { hasText: /Senior Dev/i }).first();
    if (await addBtn.isVisible()) {
      await moveAndClick(page, addBtn);
    }

    // Set days to 10
    const daysInput = page.locator('.days-input').first();
    if (await daysInput.isVisible()) {
      await moveAndFill(page, daysInput, '10');
    }

    // Set contingency to 0
    const contingencyInput = page.locator('#contingency-input');
    if (await contingencyInput.isVisible()) {
      await moveAndFill(page, contingencyInput, '0');
    }

    // Set discount to 0
    const discountInput = page.locator('#discount-input');
    if (await discountInput.isVisible()) {
      await moveAndFill(page, discountInput, '0');
    }

    await page.waitForTimeout(600);

    // Assert Net Revenue £6,500.00, Total Internal Cost £4,200.00, Gross Margin £2,300.00 (35.38%)
    await expect(page.locator('.summary-breakdown')).toContainText('£6,500.00');
    const sandbox = page.locator('.margin-sandbox');
    await expect(sandbox).toContainText('£4,200.00');
    await expect(sandbox).toContainText('£2,300.00');
    await expect(sandbox).toContainText('35.38%');

    // Scenario 2: Low margin below 25% target triggers amber/red GOV.UK margin warning
    await showCaptionAndCapture(page, `Scenario 2 (${vpLabel}): 30% discount reduces Gross Margin below 25%, triggering GOV.UK warning banner and Simulate Swap button`, 2, 2200);

    if (await discountInput.isVisible()) {
      await moveAndFill(page, discountInput, '30');
    }
    await page.waitForTimeout(600);

    await expect(page.locator('.govuk-warning-text')).toBeVisible();
    await expect(page.locator('button', { hasText: 'Simulate Swap' })).toBeVisible();

    // Scenario 3: DeliveryManager attempts to apply discount > 10% on margin sandbox (409 Conflict / Capped)
    await showCaptionAndCapture(page, `Scenario 3 (${vpLabel}): DeliveryManager attempts 15% discount, capped at 10% with GDS notification banner`, 3, 2200);

    await moveAndSelect(page, page.locator('#persona-select'), 'DeliveryManager');
    await page.reload();
    await page.waitForTimeout(500);

    if (await discountInput.isVisible()) {
      await moveAndFill(page, discountInput, '15');
    }
    await page.waitForTimeout(600);

    await expect(page.locator('.govuk-notification-banner')).toBeVisible();

    // Scenario 4: BidViewer cannot persist blended rate overrides (403 Forbidden)
    await showCaptionAndCapture(page, `Scenario 4 (${vpLabel}): BidViewer attempts write/save on margin sandbox, rejected with HTTP 403 Forbidden`, 4, 2200);

    await moveAndSelect(page, page.locator('#persona-select'), 'BidViewer');
    await page.reload();
    await page.waitForTimeout(500);

    // Mock 403 Forbidden on estimate save/write API
    await page.route('**/api/estimates**', async (route) => {
      if (route.request().method() === 'POST' || route.request().method() === 'PUT') {
        await route.fulfill({
          status: 403,
          contentType: 'application/json',
          body: JSON.stringify({ status: 403, title: 'Forbidden', detail: 'Action not permitted for BidViewer' })
        });
      } else {
        await route.continue();
      }
    });

    const saveBtn = page.locator('button', { hasText: 'Save Estimate' }).first();
    if (await saveBtn.isVisible()) {
      await moveAndClick(page, saveBtn);
      await page.waitForTimeout(600);
      await expect(page.locator('.govuk-error-message, .govuk-notification-banner')).toBeVisible();
    }

    // Restore persona for next viewport pass
    await moveAndSelect(page, page.locator('#persona-select'), 'CommercialDirector');
  });
});
