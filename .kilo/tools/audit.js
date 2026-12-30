// Responsive audit: horizontal overflow, overflowing elements, tiny tap targets, small text.
// Usage: node audit.js [shots]   (shots = also save viewport screenshots at 390px)
const { chromium } = require('playwright-core');
const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const pages = fs.readdirSync(root).filter(f => f.endsWith('.html') && !['beads.html', 'services.html', 'service-private-safari.html', 'service-cultural-experiences.html'].includes(f));
const widths = (process.env.WIDTHS || '320,360,390,768,1024,1280,1440').split(',').map(Number);
const takeShots = process.argv.includes('shots');
const shotDir = path.join(__dirname, 'shots');
if (takeShots) fs.mkdirSync(shotDir, { recursive: true });

(async () => {
  const browser = await chromium.launch({ channel: 'msedge' });
  const report = [];
  for (const w of widths) {
    const ctx = await browser.newContext({ viewport: { width: w, height: 800 }, reducedMotion: 'reduce', deviceScaleFactor: 1 });
    const page = await ctx.newPage();
    for (const file of pages) {
      await page.goto((process.env.BASE || 'http://localhost:4173') + '/' + file, { waitUntil: 'load' });
      await page.waitForTimeout(150);
      const r = await page.evaluate(() => {
        const vw = document.documentElement.clientWidth;
        const sel = el => {
          let s = el.tagName.toLowerCase();
          if (el.id) s += '#' + el.id;
          if (el.classList.length) s += '.' + [...el.classList].slice(0, 3).join('.');
          const sec = el.closest('section, header, footer, nav');
          return (sec && sec !== el ? (sec.className.split(' ')[0] || sec.tagName.toLowerCase()) + ' > ' : '') + s;
        };
        const clipped = el => {
          for (let p = el.parentElement; p && p !== document.body; p = p.parentElement) {
            const cs = getComputedStyle(p);
            if (/(hidden|auto|scroll|clip)/.test(cs.overflowX)) return true;
          }
          return false;
        };
        const over = [];
        for (const el of document.querySelectorAll('body *')) {
          const cs = getComputedStyle(el);
          if (cs.display === 'none' || cs.visibility === 'hidden' || cs.position === 'fixed') continue;
          const b = el.getBoundingClientRect();
          if (b.width === 0) continue;
          if ((b.right > vw + 1 || b.left < -1) && !clipped(el)) over.push(`${sel(el)} [${Math.round(b.left)}..${Math.round(b.right)}]`);
        }
        const smallTap = [];
        for (const el of document.querySelectorAll('a, button, input, select, textarea, summary')) {
          const cs = getComputedStyle(el);
          if (cs.display === 'none' || cs.visibility === 'hidden') continue;
          const b = el.getBoundingClientRect();
          if (b.width === 0 || b.height === 0) continue;
          if (el.closest('p, li, td') && cs.display === 'inline') continue; // inline text links
          if (b.height < 40 || b.width < 40) smallTap.push(`${sel(el)} ${Math.round(b.width)}x${Math.round(b.height)}`);
        }
        const smallText = new Set();
        for (const el of document.querySelectorAll('p, span, a, li, td, th, label, small, strong, b, dt, dd')) {
          if (!el.childNodes.length || ![...el.childNodes].some(n => n.nodeType === 3 && n.textContent.trim())) continue;
          const fs = parseFloat(getComputedStyle(el).fontSize);
          if (fs < 12) smallText.add(`${sel(el)} ${fs}px`);
        }
        return { scroll: document.documentElement.scrollWidth, vw, over: [...new Set(over)].slice(0, 12), smallTap: [...new Set(smallTap)].slice(0, 15), smallText: [...smallText].slice(0, 8), height: document.documentElement.scrollHeight };
      });
      report.push({ w, file, ...r });
      if (takeShots && w === 390) {
        await page.screenshot({ path: path.join(shotDir, file.replace('.html', '') + '.png'), fullPage: true });
      }
    }
    await ctx.close();
  }
  await browser.close();
  const lines = [];
  for (const r of report) {
    const flags = [];
    if (r.scroll > r.vw) flags.push(`HSCROLL ${r.scroll}>${r.vw}`);
    if (r.over.length) flags.push('OVER: ' + r.over.join(' | '));
    if (flags.length) lines.push(`[${r.w}] ${r.file}: ${flags.join(' ; ')}`);
  }
  lines.push('--- small tap targets (390px) ---');
  const tapAgg = {};
  report.filter(r => r.w === 390).forEach(r => r.smallTap.forEach(t => { const k = t.replace(/ \d+x\d+$/, ''); tapAgg[k] = tapAgg[k] || { n: 0, ex: t, files: new Set() }; tapAgg[k].n++; tapAgg[k].files.add(r.file); }));
  Object.values(tapAgg).sort((a, b) => b.n - a.n).slice(0, 25).forEach(v => lines.push(`${v.ex}  (x${v.n}, ${v.files.size} pages)`));
  lines.push('--- small text (390px) ---');
  const txt = new Set(); report.filter(r => r.w === 390).forEach(r => r.smallText.forEach(t => txt.add(t)));
  [...txt].slice(0, 20).forEach(t => lines.push(t));
  lines.push('--- page heights at 390 ---');
  report.filter(r => r.w === 390).forEach(r => lines.push(`${r.file} ${r.height}px`));
  fs.writeFileSync(path.join(__dirname, 'audit-report.txt'), lines.join('\n'));
  console.log('done', lines.length);
})().catch(e => { console.error(e); process.exit(1); });
