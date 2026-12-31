import { test, expect } from '@playwright/test';
import { runDualViewportWalkthrough, moveAndClick, moveAndFill, moveAndSelect, showCaption } from './walkthrough-helper';

test('AB-1100 Walkthrough', async ({ page }) => {
  await runDualViewportWalkthrough(page, async (vp) => {
    // 1. Successful reprice
    await showCaption(page, 'Scenario: Successful reprice', 2000);
    // Setup: Navigate to /builder, create estimate E1, then go back to /estimates and trigger re-price
    await moveAndClick(page, page.getByRole('link', { name: /builder/i }));
    await moveAndFill(page, page.getByLabel(/title/i), 'Estimate E1');
    await moveAndClick(page, page.getByRole('button', { name: /save estimate/i }).first());
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    
    // Now trigger re-price
    await expect(page.getByText('Clone & Re-price').first()).toBeVisible();
    await moveAndClick(page, page.getByText('Clone & Re-price').first());
    await page.waitForTimeout(2000);

    // 2. Already on latest rate card
    await showCaption(page, 'Scenario: Already on latest', 2000);
    await moveAndClick(page, page.getByText('Clone & Re-price').first());
    await page.waitForTimeout(2000);

    // 3. Forbidden (as BidViewer)
    await showCaption(page, 'Scenario: Forbidden', 2000);
    // Change persona to BidViewer
    await moveAndClick(page, page.getByRole('link', { name: /settings/i }));
    await moveAndSelect(page, page.getByLabel(/persona/i), 'BidViewer');
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    await moveAndClick(page, page.getByRole('link', { name: /estimate e1/i }));
    await expect(page.getByText('Clone & Re-price')).toBeHidden();
  });
});
