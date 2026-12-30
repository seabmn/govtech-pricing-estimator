import { Page, Locator, expect } from '@playwright/test';
import AxeBuilder from '@axe-core/playwright';

export async function ensureOverlay(page: Page) {
  await page.evaluate(() => {
    if (!document.querySelector('[data-testid="e2e-cursor"]')) {
      const cur = document.createElement('div');
      cur.setAttribute('data-testid', 'e2e-cursor');
      cur.style.cssText =
        'position:fixed;top:40px;left:40px;width:24px;height:24px;border-radius:50%;' +
        'background:#ffdd00;border:3px solid #d4351c;box-shadow:0 3px 10px rgba(0,0,0,0.5);' +
        'pointer-events:none;z-index:100002;transform:translate(-50%,-50%);' +
        'transition:top 0.38s cubic-bezier(0.22,1,0.36,1),left 0.38s cubic-bezier(0.22,1,0.36,1),transform 0.15s ease;';
      document.body.appendChild(cur);
    }
    if (!document.querySelector('[data-testid="e2e-backdrop"]')) {
      const bg = document.createElement('div');
      bg.setAttribute('data-testid', 'e2e-backdrop');
      bg.style.cssText =
        'position:fixed;inset:0;background:rgba(11,12,12,0.72);backdrop-filter:blur(2px);' +
        'opacity:0;pointer-events:none;z-index:100000;transition:opacity 0.35s ease;';
      document.body.appendChild(bg);
    }
    if (!document.querySelector('[data-testid="e2e-caption"]')) {
      const cap = document.createElement('aside');
      cap.setAttribute('data-testid', 'e2e-caption');
      cap.setAttribute('aria-label', 'Walkthrough Caption');
      cap.style.cssText =
        'position:fixed;top:50%;left:50%;transform:translate(-50%,-50%);' +
        'background:#ffdd00;color:#0b0c0c;padding:20px 32px;border:4px solid #0b0c0c;' +
        'border-radius:8px;font:700 21px/1.45 "Inter","Segoe UI",sans-serif;' +
        'z-index:100001;max-width:82%;text-align:center;opacity:0;pointer-events:none;' +
        'box-shadow:0 12px 32px rgba(0,0,0,0.55);transition:opacity 0.35s ease;';
      document.body.appendChild(cap);
    }
  });
}

export async function showCaption(page: Page, text: string, readMs = 2400) {
  await ensureOverlay(page);
  await page.evaluate((msg) => {
    const bg = document.querySelector('[data-testid="e2e-backdrop"]') as HTMLElement;
    const cap = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
    if (cap) {
      cap.textContent = msg;
      cap.style.opacity = '1';
    }
    if (bg) bg.style.opacity = '1';
  }, text);
  await page.waitForTimeout(readMs);
  await page.evaluate(() => {
    const bg = document.querySelector('[data-testid="e2e-backdrop"]') as HTMLElement;
    const cap = document.querySelector('[data-testid="e2e-caption"]') as HTMLElement;
    if (bg) bg.style.opacity = '0';
    if (cap) cap.style.opacity = '0';
  });
  await page.waitForTimeout(400);
}

async function glideCursorTo(page: Page, locator: Locator) {
  await ensureOverlay(page);
  await locator.scrollIntoViewIfNeeded();
  const box = await locator.boundingBox();
  if (box) {
    const x = Math.round(box.x + box.width / 2);
    const y = Math.round(box.y + box.height / 2);
    await page.evaluate(({ cx, cy }) => {
      const cur = document.querySelector('[data-testid="e2e-cursor"]') as HTMLElement;
      if (cur) {
        cur.style.left = `${cx}px`;
        cur.style.top = `${cy}px`;
        cur.style.transform = 'translate(-50%,-50%) scale(1.4)';
        setTimeout(() => { cur.style.transform = 'translate(-50%,-50%) scale(1)'; }, 220);
      }
    }, { cx: x, cy: y });
    await page.waitForTimeout(450);
  }
}

export async function moveAndClick(page: Page, locator: Locator, caption?: string) {
  if (caption) await showCaption(page, caption, 2200);
  await glideCursorTo(page, locator);
  await locator.click();
  await page.waitForTimeout(700);
}

export async function moveAndFill(page: Page, locator: Locator, value: string, caption?: string) {
  if (caption) await showCaption(page, caption, 2200);
  await glideCursorTo(page, locator);
  await locator.fill(value);
  await page.waitForTimeout(600);
}

export async function moveAndSelect(page: Page, locator: Locator, value: string, caption?: string) {
  if (caption) await showCaption(page, caption, 2200);
  await glideCursorTo(page, locator);
  await locator.selectOption(value);
  await page.waitForTimeout(700);
}

export async function runDualViewportWalkthrough(
  page: Page,
  journey: (viewportLabel: 'Desktop 1280x800' | 'Mobile 375x812') => Promise<void>
) {
  for (const vp of [
    { label: 'Desktop 1280x800' as const, width: 1280, height: 800 },
    { label: 'Mobile 375x812' as const, width: 375, height: 812 }
  ]) {
    await page.setViewportSize({ width: vp.width, height: vp.height });
    await page.goto('/');
    await page.evaluate(() => {
      localStorage.clear();
      localStorage.setItem('govtech_locale', 'en-GB');
      localStorage.setItem('govtech_active_persona', 'CommercialDirector');
    });
    await page.reload();
    await showCaption(page, `Walkthrough Pass — ${vp.label}`, 2400);
    await journey(vp.label);
    await page.waitForTimeout(1200);

    const overflow = await page.evaluate(() => document.documentElement.scrollWidth > window.innerWidth);
    expect(overflow).toBe(false);
    const axe = await new AxeBuilder({ page })
      .exclude('[data-testid="e2e-caption"]')
      .exclude('[data-testid="e2e-cursor"]')
      .exclude('[data-testid="e2e-backdrop"]')
      .analyze();
    expect(axe.violations).toEqual([]);
  }
}
