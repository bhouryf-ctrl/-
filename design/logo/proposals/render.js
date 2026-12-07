// Exporte les PNG des pistes et assemble la planche comparative.
// Usage : node render.js   (depuis n'importe où ; Playwright + Chromium requis)
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');

const dir = __dirname;
const pistes = [
  ['1_koffa', '1 · Koffa géométrique'],
  ['2_qaf', '2 · Monogramme ق'],
  ['3_coeur', '3 · Panier-cœur'],
  ['4_bulle', '4 · Sac-bulle'],
  ['5_khatem', '5 · Khatem'],
  ['6_typo', '6 · Typographique ـية'],
];
const read = (f) => fs.readFileSync(path.join(dir, f), 'utf8');

async function shot(page, svg, w, h, out, transparent = true) {
  const s = svg.replace('<svg ', `<svg width="${w}" height="${h}" `);
  const tmp = path.join(dir, '.render.html');
  fs.writeFileSync(tmp, `<!DOCTYPE html><body style="margin:0">${s}</body>`);
  await page.setViewportSize({ width: w, height: h });
  await page.goto('file://' + tmp);
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(150);
  await page.screenshot({ path: out, omitBackground: transparent, clip: { x: 0, y: 0, width: w, height: h } });
  fs.unlinkSync(tmp);
}

(async () => {
  const b = await chromium.launch();
  const page = await b.newPage();
  for (const [k] of pistes) {
    await shot(page, read(`${k}_icon.svg`), 1024, 1024, path.join(dir, `${k}_icon_1024.png`));
    await shot(page, read(`${k}_icon.svg`), 96, 96, path.join(dir, `${k}_icon_96.png`));
    await shot(page, read(`${k}_horizontal.svg`), 1100, 512, path.join(dir, `${k}_horizontal.png`));
  }

  // Planche : une ligne par piste. Icône en grand, 48 px (clair / sombre), variante horizontale (clair / sombre).
  const fontsCss = ['Lemonada', 'Changa', 'BalooBhaijaan2', 'PlaypenSansArabic', 'Lalezar', 'Marhey']
    .map((f) => `@font-face{font-family:"${f}";src:url("../${f}.ttf")}`).join('');
  const rows = pistes.map(([k, title]) => {
    const icon = read(`${k}_icon.svg`);
    const hz = read(`${k}_horizontal.svg`).replace(/<style>.*?<\/style>/, '');
    const hzDark = hz.replace(/fill="#16201B">القضية/, 'fill="#F1F4F2">القضية');
    return `<section><h2>${title}</h2>
      <div class="big">${icon}</div>
      <div class="pair"><div class="sm light">${icon}<span>48 px</span></div><div class="sm dark">${icon}<span>48 px</span></div></div>
      <div class="pair"><div class="sm light">${icon.replace('<svg ', '<svg class="x24" ')}<span>24 px</span></div><div class="sm dark">${icon.replace('<svg ', '<svg class="x24" ')}<span>24 px</span></div></div>
      <div class="hz light">${hz}</div><div class="hz dark">${hzDark}</div></section>`;
  }).join('');
  const html = `<!DOCTYPE html><html><head><meta charset="utf-8"><style>${fontsCss}
    body{margin:0;padding:48px;background:#F4F1EA;font-family:system-ui,sans-serif;color:#16201B;width:2160px}
    h1{margin:0 0 8px;font-size:40px} p.sub{margin:0 0 36px;font-size:20px;color:#636D68}
    section{display:grid;grid-template-columns:260px 240px 240px 620px 620px;gap:24px;align-items:center;
      background:#fff;border-radius:28px;padding:20px 28px;margin-bottom:20px}
    h2{grid-column:1/-1;margin:0;font-size:24px}
    .big svg{width:240px;height:240px;border-radius:54px;display:block}
    .pair{display:flex;gap:14px}
    .sm{width:110px;height:110px;border-radius:20px;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:8px}
    .sm svg{width:48px;height:48px;border-radius:11px} .sm svg.x24{width:24px;height:24px;border-radius:6px}
    .sm span{font-size:13px}
    .light{background:#FFFFFF;border:1px solid #EDEFEE} .light span{color:#636D68}
    .dark{background:#101614} .dark span{color:#9DA8A2}
    .hz{border-radius:20px;padding:10px} .hz svg{width:100%;height:auto;display:block}
  </style></head><body><h1>القضية — six pistes de logo</h1>
  <p class="sub">Icône 240 px · 48 px et 24 px sur fond clair et sur fond sombre · variante horizontale (le nom à gauche, l'icône à droite, sens de lecture arabe).</p>
  ${rows}</body></html>`;
  const tmp = path.join(dir, '.planche.html');
  fs.writeFileSync(tmp, html);
  await page.setViewportSize({ width: 2400, height: 1000 });
  await page.goto('file://' + tmp);
  await page.evaluate(() => document.fonts.ready);
  await page.waitForTimeout(400);
  await page.screenshot({ path: path.join(dir, 'planche.png'), fullPage: true });
  fs.unlinkSync(tmp);
  await b.close();
})();
