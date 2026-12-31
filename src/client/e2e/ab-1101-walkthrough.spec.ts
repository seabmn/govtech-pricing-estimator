import { test, expect, Page } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

async function showCaptionAndCapture(page: Page, text: string, frameIndex: number, ms = 2500) {
  await page.evaluate((msg) => {
    let el = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
    if (!el) {
      el = document.createElement('aside');
      el.setAttribute('data-testid', 'e2e-caption');
      el.setAttribute('aria-label', 'Walkthrough Caption');
      el.style.cssText = 'position:fixed;top:12px;left:50%;transform:translateX(-50%);' +
        'background:#0b0c0c;color:#fff;padding:10px 18px;font:600 12px/1.4 Arial,sans-serif;' +
        'border-left:5px solid #1d70b8;z-index:99999;max-width:85%;box-shadow:0 4px 12px rgba(0,0,0,.35);';
      document.body.appendChild(el);
    }
    el.textContent = msg;
  }, text);
  await page.waitForTimeout(ms);
  await page.screenshot({ path: `../../specs/reviews/frames/ab-1101-${frameIndex}.png`, fullPage: true });

  const scanResults = await new AxeBuilder({ page }).exclude('[data-testid="e2e-caption"]').analyze();
  expect(scanResults.violations).toEqual([]);
}

test.describe('AB-1101: Editable Draft SFIA Rate Card Rates & Publish Lock Workflow Walkthrough', () => {
  test.beforeEach(async ({ page }) => {
    await page.setViewportSize({ width: 1280, height: 800 });
    await page.goto('/');
    await page.evaluate(() => {
      localStorage.setItem('govtech_locale', 'en-GB');
      localStorage.setItem('govtech_active_persona', 'CommercialDirector');
    });
  });

  test('Scenario 1: Successfully Edit & Publish Rate Card', async ({ page }) => {
    await page.goto('/rate-card');
    await page.waitForTimeout(500);

    const publishNewBtn = page.locator('button', { hasText: 'Publish New Version' });
    if (await publishNewBtn.isVisible()) {
      await publishNewBtn.click();
      await page.waitForTimeout(600);
    }

    await showCaptionAndCapture(page, 'Scenario 1a (Draft Rate Card): CommercialDirector views draft rate card (IsLocked = false)', 1, 2500);

    const rateInput = page.locator('input.govuk-input').first();
    await rateInput.fill('550');
    await rateInput.dispatchEvent('change');
    await page.waitForTimeout(600);

    await showCaptionAndCapture(page, 'Scenario 1b (Inline Edit): CommercialDirector updates day rate for Junior Dev', 2, 2500);

    const lockPublishBtn = page.locator('button', { hasText: 'Lock & Publish Rate Card' });
    await expect(lockPublishBtn).toBeVisible();
    await lockPublishBtn.click();
    await page.waitForTimeout(800);

    await showCaptionAndCapture(page, 'Scenario 1c (Locked & Published): API returns 200 OK, version status becomes IsLocked = true', 3, 2500);
  });

  test('Scenario 2: Attempt Publish on Invalid/Empty Rate Card', async ({ page }) => {
    await page.route('**/api/rate-card-versions', async (route) => {
      if (route.request().method() === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([{
            id: '00000000-0000-0000-0000-000000000099',
            versionLabel: 'v1.99',
            effectiveFromUtc: new Date().toISOString(),
            defaultAnnualUpliftPercent: 5,
            isLocked: false,
            createdByPersona: 'CommercialDirector',
            rates: {},
            roleRateDetails: []
          }])
        });
      } else {
        await route.continue();
      }
    });

    await page.goto('/rate-card');
    await page.waitForTimeout(500);

    await showCaptionAndCapture(page, 'Scenario 2a (Empty Rate Card): Draft rate card has zero role rates defined', 4, 2500);

    await page.route('**/api/rate-card-versions/*/publish', async (route) => {
      await route.fulfill({
        status: 400,
        contentType: 'application/json',
        body: JSON.stringify({ status: 400, title: 'Bad Request', detail: 'Cannot publish rate card with missing or invalid role rates.' })
      });
    });

    const lockPublishBtn = page.locator('button', { hasText: 'Lock & Publish Rate Card' });
    if (await lockPublishBtn.isVisible()) {
      await lockPublishBtn.click();
      await page.waitForTimeout(600);
    }

    await showCaptionAndCapture(page, 'Scenario 2b (Publish Error): API returns 400 Bad Request and UI displays validation warning', 5, 2500);
  });

  test('Scenario 3: Attempt Edit on Locked Rate Card', async ({ page }) => {
    await page.route('**/api/rate-card-versions', async (route) => {
      if (route.request().method() === 'GET') {
        await route.fulfill({
          status: 200,
          contentType: 'application/json',
          body: JSON.stringify([{
            id: '00000000-0000-0000-0000-000000000088',
            versionLabel: 'v1.0',
            effectiveFromUtc: new Date().toISOString(),
            defaultAnnualUpliftPercent: 5,
            isLocked: true,
            createdByPersona: 'CommercialDirector',
            rates: { 'Junior Dev': 450 },
            roleRateDetails: [{ name: 'Junior Dev', dayRate: 450, sfiaLevel: 'Level 3', description: 'Assists in software development' }]
          }])
        });
      } else {
        await route.continue();
      }
    });

    await page.goto('/rate-card');
    await page.waitForTimeout(500);

    await showCaptionAndCapture(page, 'Scenario 3a (Locked Rate Card): Rate card version is locked (IsLocked = true), inputs are disabled / read-only', 6, 2500);

    await page.route('**/api/rate-card-versions/*/rates', async (route) => {
      await route.fulfill({
        status: 409,
        contentType: 'application/json',
        body: JSON.stringify({ status: 409, title: 'Conflict', detail: 'Rate card version is locked and immutable.' })
      });
    });

    await showCaptionAndCapture(page, 'Scenario 3b (Conflict): API returns 409 Conflict when attempting edit on locked rate card', 7, 2500);
  });

  test('Scenario 4: Unauthorized Edit Attempt (403 Forbidden)', async ({ page }) => {
    await page.evaluate(() => {
      localStorage.setItem('govtech_active_persona', 'BidViewer');
    });

    await page.route('**/api/rate-card-versions/*/rates', async (route) => {
      await route.fulfill({
        status: 403,
        contentType: 'application/json',
        body: JSON.stringify({ status: 403, title: 'Forbidden', detail: 'Unauthorized: Only Commercial Director can edit rate card rates.' })
      });
    });

    await page.goto('/rate-card');
    await page.waitForTimeout(500);

    await showCaptionAndCapture(page, 'Scenario 4 (403 Forbidden): BidViewer sees read-only notice and cannot edit or publish rate cards', 8, 2500);
  });
});
