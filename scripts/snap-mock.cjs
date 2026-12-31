const { chromium } = require('../src/client/node_modules/@playwright/test');
const AxeBuilder = require('../src/client/node_modules/@axe-core/playwright').default;
const fs = require('fs');

(async () => {
  const b = await chromium.launch();
  const ctx = await b.newContext({ viewport: { width: 1280, height: 800 } });
  const p = await ctx.newPage();
  await p.goto(process.env.MOCK_URI);
  await p.waitForTimeout(250);

  const outDir = process.env.MOCK_OUTDIR;
  fs.mkdirSync(outDir, { recursive: true });
  const report = [];

  for (const v of ['vA', 'vB', 'vC', 'v1', 'v2', 'v3']) {
    const exists = await p.evaluate((id) => !!document.getElementById(id), v);
    if (!exists) continue;
    await p.evaluate((id) => document.getElementById(id).click(), v);
    await p.waitForTimeout(150);

    await p.evaluate(() => { const el = document.getElementById('bDesk'); if (el) el.click(); });
    await p.waitForTimeout(150);
    const deskAxe = await new AxeBuilder({ page: p }).analyze();
    await p.screenshot({ path: `${outDir}/${v}-desktop.png`, fullPage: true });

    await p.evaluate(() => { const el = document.getElementById('bMob'); if (el) el.click(); });
    await p.waitForTimeout(150);
    const hasOverflow = await p.evaluate(() => document.getElementById('frame').scrollWidth > 375);
    const mobAxe = await new AxeBuilder({ page: p }).analyze();
    await p.screenshot({ path: `${outDir}/${v}-mobile.png`, fullPage: true });

    report.push({ variant: v, desktopAxe: deskAxe.violations.length, mobileAxe: mobAxe.violations.length, hasOverflow });
  }

  console.log(JSON.stringify(report, null, 2));
  await b.close();
})();
