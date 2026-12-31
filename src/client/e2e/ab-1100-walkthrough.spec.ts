import { test, expect } from '@playwright/test';
import { runDualViewportWalkthrough, moveAndClick, moveAndFill, moveAndSelect, showCaption } from './walkthrough-helper';

test('AB-1100 Walkthrough', async ({ page }) => {
  test.setTimeout(90000);
  await runDualViewportWalkthrough(page, async () => {
    const title = `Estimate E1 ${Date.now()}`;

    // 1. Create and save estimate as CommercialDirector
    await showCaption(page, 'Scenario 1: Create estimate and re-price to latest rate card', 2000);
    await moveAndClick(page, page.getByRole('link', { name: /builder/i }));
    await moveAndFill(page, page.getByLabel(/title/i), title);
    await moveAndClick(page, page.getByRole('button', { name: /save estimate/i }).first());

    // 2. Re-price from /estimates
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    const row = page.getByRole('row', { name: title });
    await expect(row).toBeVisible();

    const [repriceResponse] = await Promise.all([
      page.waitForResponse(resp => resp.url().includes('reprice-latest')),
      moveAndClick(page, row.getByRole('button', { name: /re-price/i })),
    ]);
    expect([200, 409]).toContain(repriceResponse.status());
    if (repriceResponse.status() === 200) {
      await expect(page.getByText('Estimate successfully repriced to latest rate card version!')).toBeVisible();
    } else {
      await expect(page.getByText('Estimate is already on the latest rate card version.')).toBeVisible();
    }

    await page.waitForTimeout(2000);

    // 3. Switch to BidViewer and verify restriction
    await showCaption(page, 'Scenario 2: BidViewer role restricted from re-pricing', 2000);
    await moveAndSelect(page, page.locator('#persona-select'), 'BidViewer');
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    await moveAndClick(page, row.getByRole('button', { name: /re-price/i }));
    await expect(page.getByText('Bid Reviewer role does not have permission to re-price estimates.').first()).toBeVisible();


    // Restore CommercialDirector before next viewport pass
    await moveAndSelect(page, page.locator('#persona-select'), 'CommercialDirector');
  });
});
