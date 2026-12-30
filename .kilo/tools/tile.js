// node tile.js <page> [width=390] [strip=1600] [cols=5] [startStrip=0]
// Captures a page strip by strip (scrolling, so pages taller than the ~16k px
// screenshot limit work) and lays the strips side by side in one image.
const { chromium } = require('playwright-core');
const path = require('path');
const fs = require('fs');
const [pageName, width = 390, strip = 1600, cols = 5, startStrip = 0] = process.argv.slice(2);
const root = path.resolve(__dirname, '..', '..');
(async () => {
  const browser = await chromium.launch({ channel: 'msedge' });
  const ctx = await browser.newContext({ viewport: { width: +width, height: +strip }, reducedMotion: 'reduce' });
  const p = await ctx.newPage();
  await p.goto((process.env.BASE || 'http://localhost:4173') + '/' + pageName + '.html', { waitUntil: 'load' });
  await p.evaluate(async () => {
    document.querySelectorAll('img[loading="lazy"]').forEach(i => { i.loading = 'eager'; });
    await Promise.all([...document.images].map(i => i.complete ? 0 : new Promise(r => { i.onload = i.onerror = r; })));
  });
  await p.waitForTimeout(300);
  const total = await p.evaluate(() => document.documentElement.scrollHeight);
  const count = Math.ceil(total / +strip);
  const n = Math.min(+cols, count - +startStrip);
  const shots = [];
  for (let i = 0; i < n; i++) {
    const y = (+startStrip + i) * +strip;
    await p.evaluate(top => window.scrollTo(0, top), y);
    await p.waitForTimeout(120);
    shots.push((await p.screenshot()).toString('base64'));
  }
  const t = await ctx.newPage();
  await t.setViewportSize({ width: (+width + 16) * n, height: +strip });
  await t.setContent(`<body style="margin:0;display:flex;gap:16px;background:#222">${shots.map(s => `<img src="data:image/png;base64,${s}" style="display:block;width:${width}px">`).join('')}</body>`);
  const out = path.join(__dirname, 'shots', `${pageName}-${width}-${startStrip}.png`);
  fs.mkdirSync(path.dirname(out), { recursive: true });
  await t.screenshot({ path: out });
  await browser.close();
  console.log(out, 'height', total, 'strips', count);
})();
