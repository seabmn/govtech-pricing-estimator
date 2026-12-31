import { test, expect } from '@playwright/test';
import { runDualViewportWalkthrough, moveAndClick, moveAndFill, showCaption } from './walkthrough-helper';

test('AB-1100 Walkthrough', async ({ page }) => {
  test.setTimeout(60000);
  await runDualViewportWalkthrough(page, async () => {
    // 1. Successful reprice
    await showCaption(page, 'Scenario: Successful reprice', 2000);
    await moveAndClick(page, page.getByRole('link', { name: /builder/i }));
    await moveAndFill(page, page.getByLabel(/title/i), 'Estimate E1');
    await moveAndClick(page, page.getByRole('button', { name: /save estimate/i }).first());
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    
    // Target the specific row
    const row = page.getByRole('row', { name: 'Estimate E1' });
    await expect(row.getByRole('button', { name: /re-price/i })).toBeVisible();
    
    const [repriceResponse] = await Promise.all([
      page.waitForResponse(resp => resp.url().includes('reprice-latest')),
      moveAndClick(page, row.getByRole('button', { name: /re-price/i })),
    ]);
    
    const status = repriceResponse.status();
    if (status === 200) {
        // Assertion: Check for success notification
        await expect(page.getByText('Estimate successfully repriced to latest rate card version!')).toBeVisible();
    } else if (status === 409) {
        // Assertion: Check for warning banner
        await expect(page.getByText('Estimate is already on the latest rate card version.')).toBeVisible();
    }
    await page.waitForTimeout(2000);

    // 2. Already on latest rate card
    await showCaption(page, 'Scenario: Already on latest', 2000);
    await moveAndClick(page, page.getByText('Clone & Re-price').first());
    // Assertion: Check for warning banner
    await expect(page.getByText('Already on latest rate card')).toBeVisible();
    await page.waitForTimeout(2000);

    // 3. Forbidden (as BidViewer)
    await showCaption(page, 'Scenario: Forbidden', 2000);
    await page.selectOption('#persona-select', 'BidViewer');
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    await moveAndClick(page, page.getByRole('link', { name: /estimate e1/i }));
    await expect(page.getByText('Clone & Re-price')).toBeHidden();

    // 4. Conflict (Estimate locked)
    await showCaption(page, 'Scenario: Conflict', 2000);
    await page.selectOption('#persona-select', 'CommercialDirector');
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    
    // Simulate lock - assume there is a lock button
    await moveAndClick(page, page.getByRole('button', { name: /lock/i }));
    
    // Expect 409
    const responsePromise = page.waitForResponse(resp => resp.status() === 409);
    await moveAndClick(page, page.getByText('Clone & Re-price').first());
    await responsePromise;
    await expect(page.getByText(/conflict/i)).toBeVisible();

  });
});
