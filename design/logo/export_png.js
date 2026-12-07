// Usage : node export_png.js <svg> <png> [taille]
const { chromium } = require('playwright');
const fs = require('fs');
const path = require('path');
(async () => {
  const [src, out, size = '1024'] = process.argv.slice(2);
  const s = fs.readFileSync(src, 'utf8').replace('<svg ', `<svg width="${size}" height="${size}" `);
  const tmp = path.join(__dirname, '.export.html');
  fs.writeFileSync(tmp, `<!DOCTYPE html><body style="margin:0">${s}</body>`);
  const b = await chromium.launch();
  const p = await b.newPage({ viewport: { width: +size, height: +size } });
  await p.goto('file://' + tmp);
  await p.evaluate(() => document.fonts.ready);
  await p.waitForTimeout(300);
  await p.screenshot({ path: out, omitBackground: true, clip: { x: 0, y: 0, width: +size, height: +size } });
  await b.close();
  fs.unlinkSync(tmp);
})();
