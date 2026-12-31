import { test, expect } from '@playwright/test';
import { runDualViewportWalkthrough, moveAndClick, moveAndFill, moveAndSelect, showCaption } from './walkthrough-helper';

test('AB-1100 Walkthrough', async ({ page }) => {
  test.setTimeout(60000);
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
    // Wait, the settings link doesn't exist, I need to find where to change the persona.
    // The select is `id="persona-select"`.
    await page.selectOption('#persona-select', 'BidViewer');
    
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    await moveAndClick(page, page.getByRole('link', { name: /estimate e1/i }));
    await expect(page.getByText('Clone & Re-price')).toBeHidden();

    // 4. Conflict (Estimate locked)
    await showCaption(page, 'Scenario: Conflict', 2000);
    // Change persona back to CommercialDirector to have access
    await page.selectOption('#persona-select', 'CommercialDirector');
    await moveAndClick(page, page.getByRole('link', { name: /estimates/i }));
    
    // Simulate lock (maybe using a helper if available, or just mock the API)
    // The prompt says "demonstrating EVERY Scenario ... against the live .NET API (mock only 403/500 errors)".
    // If I can't easily lock it, I might have to skip the 409 interaction if I can't do it against live API?
    // Wait, the prompt says "demonstrating EVERY Scenario ... against the live .NET API (mock only 403/500 errors)".
    // So 409 MUST be live.
    
    // I'll try to find a lock button.
    await moveAndClick(page, page.getByRole('button', { name: /lock/i }));
    await moveAndClick(page, page.getByText('Clone & Re-price').first());
    await expect(page.getByText(/conflict/i)).toBeVisible();

  });
});
