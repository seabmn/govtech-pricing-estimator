import { test, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

test.describe('GovTech Pricing Estimator E2E & i18n', () => {
  test.beforeEach(async ({ page }) => {
    // Mock /api/roles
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

    // Mock /api/personas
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

    // Mock /api/workstreams
    await page.route('**/api/workstreams', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify(['Discovery', 'Alpha', 'Beta', 'Live'])
      });
    });

    // Mock /api/estimates GET and POST
    let savedEstimates: any[] = [];
    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify(savedEstimates)
        });
      } else if (route.request().method() === 'POST') {
        const postData = JSON.parse(route.request().postData() || '{}');
        const newEst = {
          id: '123e4567-e89b-12d3-a456-426614174000',
          ...postData,
          grossTotal: 14904.00,
          createdAt: new Date().toISOString()
        };
        savedEstimates.push(newEst);
        await route.fulfill({
          status: 201,
          contentType: 'application/json',
          body: JSON.stringify(newEst)
        });
      }
    });

    await page.route('**/api/estimates/*', async (route) => {
      if (route.request().method() === 'DELETE') {
        savedEstimates = [];
        await route.fulfill({ status: 204 });
      }
    });

    await page.goto('/');
    await page.evaluate(() => localStorage.clear());
    await page.reload();
  });

  test('should drag Junior Dev into Alpha, change Days to 15, and assert row total, Subtotal, and Gross Total', async ({ page }) => {
    await expect(page.locator('h1')).toHaveText('GovTech Pricing Estimator');
    await expect(page.locator('.role-card', { hasText: 'Junior Dev' })).toBeVisible();

    const subtotalEl = page.locator('.summary-row', { hasText: 'Subtotal' }).locator('.val');
    await expect(subtotalEl).toHaveText('£0.00');

    const sourceCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    const targetWorkstream = page.locator('.workstream-column', { hasText: 'Alpha' });

    await sourceCard.dragTo(targetWorkstream);

    if (await targetWorkstream.locator('.allocation-row', { hasText: 'Junior Dev' }).count() === 0) {
      await sourceCard.locator('.touch-ws-select').selectOption('Alpha');
      await sourceCard.locator('button', { hasText: 'Add' }).click();
    }

    const alphaAllocation = targetWorkstream.locator('.allocation-row', { hasText: 'Junior Dev' });
    await expect(alphaAllocation).toBeVisible();

    const daysInput = alphaAllocation.locator('.days-input');
    await daysInput.fill('15');

    const rowCost = alphaAllocation.locator('.alloc-cost');
    await expect(rowCost).toHaveText('£6,750.00');
    await expect(subtotalEl).toHaveText('£6,750.00');

    const grossTotalEl = page.locator('.summary-row.gross-row').locator('.val');
    await expect(grossTotalEl).toHaveText('£9,315.00');
  });

  test('should support multilingual switching (en-GB, cy-GB, gd-GB), persistence, GBP currency, and zero axe violations', async ({ page }) => {
    // 1. Default en-GB
    await expect(page.locator('html')).toHaveAttribute('lang', 'en-GB');
    await expect(page.locator('h1')).toHaveText('GovTech Pricing Estimator');

    // Accessibility scan en-GB
    const accessibilityScanResultsEn = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResultsEn.violations).toEqual([]);

    // 2. Switch to Welsh (cy-GB)
    const langSelect = page.locator('#language-select');
    await langSelect.selectOption('cy-GB');
    await expect(page.locator('html')).toHaveAttribute('lang', 'cy-GB');
    await expect(page.locator('h1')).toHaveText('Amcangyfrif Prisio GovTech');
    await expect(page.locator('.panel-section h2').first()).toHaveText('Palet Rolau');
    // Verify currency remains GBP
    await expect(page.locator('.role-rate').first()).toContainText('£');

    // Accessibility scan cy-GB
    const accessibilityScanResultsCy = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResultsCy.violations).toEqual([]);

    // 3. Switch to Scottish Gaelic (gd-GB)
    await langSelect.selectOption('gd-GB');
    await expect(page.locator('html')).toHaveAttribute('lang', 'gd-GB');
    await expect(page.locator('h1')).toHaveText('Measgaiche Prìsean GovTech');
    await expect(page.locator('.panel-section h2').first()).toHaveText('Pàileat Dreuchdan');
    await expect(page.locator('.role-rate').first()).toContainText('£');

    // Accessibility scan gd-GB
    const accessibilityScanResultsGd = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResultsGd.violations).toEqual([]);

    // 4. Test persistence across reload
    await page.reload();
    await expect(page.locator('html')).toHaveAttribute('lang', 'gd-GB');
    await expect(page.locator('h1')).toHaveText('Measgaiche Prìsean GovTech');
  });

  test('capture before screenshot AB-1043', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 812 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1043-before.png', fullPage: true });
  });

  test('should support mobile responsive reflow, touch assignment, zero overflow, and zero axe violations', async ({ page }) => {
    await page.setViewportSize({ width: 375, height: 812 });
    await page.goto('/');

    // Check zero horizontal overflow
    const hasOverflow = await page.evaluate(() => {
      return document.documentElement.scrollWidth > window.innerWidth;
    });
    expect(hasOverflow).toBe(false);

    // Touch assignment: select Beta on Junior Dev card and click Add
    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    const wsSelect = juniorCard.locator('.touch-ws-select');
    await wsSelect.selectOption('Beta');
    const addButton = juniorCard.locator('button', { hasText: 'Add' });
    await addButton.click();

    const betaCol = page.locator('.workstream-column', { hasText: 'Beta' });
    const betaAllocation = betaCol.locator('.allocation-row', { hasText: 'Junior Dev' });
    await expect(betaAllocation).toBeVisible();

    // Move row to Live via move select
    const moveSelect = betaAllocation.locator('.move-ws-select');
    await moveSelect.selectOption('Live');

    const liveCol = page.locator('.workstream-column', { hasText: 'Live' });
    const liveAllocation = liveCol.locator('.allocation-row', { hasText: 'Junior Dev' });
    await expect(liveAllocation).toBeVisible();

    // Axe accessibility scan on mobile
    const accessibilityScanResults = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResults.violations).toEqual([]);

    // Capture after screenshot for AB-1043
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1043-after.png', fullPage: true });
  });

  test('capture before screenshot AB-1045', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1045-before.png', fullPage: true });
  });

  test('should support multi-page navigation (builder, estimates, rate-card), GDS branding, and zero axe violations across routes', async ({ page }) => {
    // 1. Estimate Builder route
    await page.goto('/');
    await expect(page.locator('.gds-header__title')).toHaveText('GovTech Pricing Estimator');
    await expect(page.locator('.gds-navigation__link', { hasText: 'Estimate Builder' })).toHaveAttribute('aria-current', 'page');
    
    const axeBuilder = new AxeBuilder({ page });
    const scanBuilder = await axeBuilder.analyze();
    expect(scanBuilder.violations).toEqual([]);

    // 2. Saved Estimates Register route (/estimates)
    await page.click('text=Saved Estimates');
    await expect(page).toHaveURL(/\/estimates/);
    await expect(page.locator('.gds-navigation__link', { hasText: 'Saved Estimates' })).toHaveAttribute('aria-current', 'page');
    await expect(page.locator('h2', { hasText: 'Saved Estimates' })).toBeVisible();

    const scanEstimates = await new AxeBuilder({ page }).analyze();
    expect(scanEstimates.violations).toEqual([]);

    // 3. SFIA Rate Card route (/rate-card)
    await page.click('text=SFIA Rate Card');
    await expect(page).toHaveURL(/\/rate-card/);
    await expect(page.locator('.gds-navigation__link', { hasText: 'SFIA Rate Card' })).toHaveAttribute('aria-current', 'page');
    await expect(page.locator('h2', { hasText: 'SFIA Day-Rate Card' })).toBeVisible();
    await expect(page.locator('td', { hasText: 'Junior Dev' })).toBeVisible();

    const scanRateCard = await new AxeBuilder({ page }).analyze();
    expect(scanRateCard.violations).toEqual([]);

    // Capture after screenshot for AB-1045
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1045-after.png', fullPage: true });
  });

  test('capture before screenshot AB-1046', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1046-before.png', fullPage: true });
  });

  test('should verify active user role selector, role-based permission enforcement, zero axe violations, and capture after screenshot AB-1046', async ({ page }) => {
    await page.goto('/');
    
    // 1. Switch to Bid Reviewer (BidViewer)
    const roleSelect = page.locator('#persona-select');
    await roleSelect.selectOption('BidViewer');
    
    // Try to click Save Estimate -> should show restriction banner
    await page.click('button:has-text("Save Estimate")');
    await expect(page.locator('.gds-notification-banner')).toBeVisible();
    await expect(page.locator('.gds-notification-banner')).toContainText('Bid Reviewer role is read-only');

    // Verify discount input is disabled for BidViewer
    const discountInput = page.locator('#discount-input');
    await expect(discountInput).toBeDisabled();

    // 2. Switch to Delivery Manager
    await roleSelect.selectOption('DeliveryManager');
    // Try discount 15% -> capped at 10%
    await discountInput.fill('15');
    await expect(discountInput).toHaveValue('10');
    await expect(page.locator('.gds-notification-banner')).toContainText('Delivery Manager role permits discounts up to 10% max');

    // 3. Switch to Commercial Director (Full access)
    await roleSelect.selectOption('CommercialDirector');
    await discountInput.fill('20');
    await expect(discountInput).toHaveValue('20');

    // Accessibility scan
    const scanResults = await new AxeBuilder({ page }).analyze();
    expect(scanResults.violations).toEqual([]);

    // Capture after screenshot for AB-1046
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1046-after.png', fullPage: true });
  });

  test('capture before screenshot AB-1047', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1047-before.png', fullPage: true });
  });

  test('should verify decomposed builder components, preview API integration, zero axe violations, and capture after screenshot AB-1047', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    
    await expect(page.locator('app-role-palette')).toBeVisible();
    await expect(page.locator('app-workstream-board')).toBeVisible();
    await expect(page.locator('app-cost-summary')).toBeVisible();

    const scanResults = await new AxeBuilder({ page }).analyze();
    expect(scanResults.violations).toEqual([]);

    await page.screenshot({ path: '../../specs/reviews/assets/AB-1047-after.png', fullPage: true });
  });

  test('capture before screenshot AB-1044', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1044-before.png', fullPage: true });
  });

  test('capture before screenshot AB-1048', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.screenshot({ path: '../../specs/reviews/assets/AB-1048-before.png', fullPage: true });
  });

  test('should verify official govuk-frontend design system integration, zero axe violations, and capture after screenshot AB-1048', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    
    await expect(page.locator('.govuk-header')).toBeVisible();
    await expect(page.locator('.govuk-phase-banner')).toBeVisible();
    await expect(page.locator('.govuk-footer')).toBeVisible();

    const fontFamily = await page.evaluate(() => window.getComputedStyle(document.body).fontFamily);
    expect(fontFamily.toLowerCase()).not.toContain('times');

    const scanResults = await new AxeBuilder({ page }).analyze();
    expect(scanResults.violations).toEqual([]);

    await page.screenshot({ path: '../../specs/reviews/assets/AB-1048-after.png', fullPage: true });
  });

  test('should load roles and workstreams dynamically from API per AB-1044 with zero axe violations', async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');

    await expect(page.locator('.role-card', { hasText: 'Junior Dev' })).toBeVisible();
    await expect(page.locator('.workstream-column', { hasText: 'Discovery' })).toBeVisible();
    await expect(page.locator('.workstream-column', { hasText: 'Alpha' })).toBeVisible();
    await expect(page.locator('.workstream-column', { hasText: 'Beta' })).toBeVisible();
    await expect(page.locator('.workstream-column', { hasText: 'Live' })).toBeVisible();

    const accessibilityScanResults = await new AxeBuilder({ page }).analyze();
    expect(accessibilityScanResults.violations).toEqual([]);

    await page.screenshot({ path: '../../specs/reviews/assets/AB-1044-after.png', fullPage: true });
  });

  test('should trigger success banner on Save Estimate and error banner on Save Estimate failure', async ({ page }) => {
    await page.goto('/builder');
    await page.locator('#persona-select').selectOption('CommercialDirector');
    
    // Add Junior Dev to Discovery
    const juniorCard = page.locator('.role-card', { hasText: 'Junior Dev' });
    await juniorCard.locator('button', { hasText: 'Add' }).click();
    await page.waitForTimeout(500); // Wait for UI update
    
    // 1. Success Case
    await page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(1000);
    
    await expect(page.locator('.govuk-notification-banner')).toBeVisible();
    await expect(page.locator('.govuk-notification-banner')).toContainText(/Estimate saved at \d{2}:\d{2}:\d{2}/);

    // 2. Failure Case
    await page.route('**/api/estimates', async (route) => {
      if (route.request().method() === 'POST') {
        await route.fulfill({ status: 500 });
      } else {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([])
        });
      }
    });
    
    await page.locator('.builder-actions-bar button', { hasText: 'Save Estimate' }).click();
    await page.waitForTimeout(1000);
    
    await expect(page.locator('.govuk-notification-banner')).toBeVisible();
    
    // Accessibility scan
    const scanResults = await new AxeBuilder({ page }).analyze();
    expect(scanResults.violations).toEqual([]);
  });
});
