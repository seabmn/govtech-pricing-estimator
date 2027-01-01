import fs from 'fs';
import path from 'path';
import { createRequire } from 'module';
const require = createRequire(path.resolve('src/client/package.json'));
const { chromium } = require('playwright');

const [vidPath, outDir, prefix] = process.argv.slice(2);
if (!vidPath || !outDir || !prefix || !fs.existsSync(vidPath)) process.exit(1);
fs.mkdirSync(outDir, { recursive: true });
for (const f of fs.readdirSync(outDir)) { if (f.startsWith(prefix + '-')) fs.unlinkSync(path.join(outDir, f)); }

const b64 = fs.readFileSync(vidPath).toString('base64');
const browser = await chromium.launch();
const page = await browser.newPage();
await page.setContent('<video id="v" muted playsinline></video><canvas id="c"></canvas>');
const frames = await page.evaluate(async (videoB64) => {
  const v = document.getElementById('v');
  const c = document.getElementById('c');
  const ctx = c.getContext('2d');
  v.src = 'data:video/webm;base64,' + videoB64;
  await new Promise(r => { v.onloadedmetadata = r; });
  const scale = 640 / (v.videoWidth || 1280);
  c.width = 640;
  c.height = Math.round((v.videoHeight || 800) * scale);
  const dur = Number.isFinite(v.duration) && v.duration > 0 ? v.duration : 30;
  const out = [];
  for (let t = 0.5; t < dur; t += 2.5) {
    v.currentTime = t;
    await new Promise(r => { v.onseeked = r; setTimeout(r, 500); });
    ctx.drawImage(v, 0, 0, c.width, c.height);
    out.push(c.toDataURL('image/png').split(',')[1]);
    if (out.length >= 24) break;
  }
  return out;
}, b64);
await browser.close();
frames.forEach((png, idx) => {
  const name = `${prefix}-${String(idx + 1).padStart(3, '0')}.png`;
  fs.writeFileSync(path.join(outDir, name), Buffer.from(png, 'base64'));
});
console.log(`Extracted ${frames.length} frames to ${outDir}`);
