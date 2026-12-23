// node strumenti/arte/esporta.cjs : ridisegna gli sprite dentro arte/sprite/ (serve playwright)
const { chromium } = require('playwright'), http = require('http'), fs = require('fs'), path = require('path');
(async () => {
  const qui = __dirname, fuori = path.join(qui, '../../arte'), s = http.createServer((q, r) => { const f = path.join(qui, path.basename(q.url.split('?')[0])); if (!fs.existsSync(f)) { r.writeHead(404); return r.end(); } r.writeHead(200, { 'content-type': f.endsWith('.js') ? 'text/javascript' : 'text/html' }); r.end(fs.readFileSync(f)); }).listen(0);
  const b = await chromium.launch(), p = await b.newPage(); p.on('pageerror', e => { console.error(e.stack); process.exit(1); }); await p.goto(`http://localhost:${s.address().port}/esporta.html`); await p.waitForFunction('window.ok', { timeout: 90000 });
  const d = await p.evaluate(() => window.dati); for (const k in d.file) { const f = path.join(fuori, k); fs.mkdirSync(path.dirname(f), { recursive: true }); fs.writeFileSync(f, Buffer.from(d.file[k].split(',')[1], 'base64')); } fs.writeFileSync(path.join(fuori, 'sprite/fogli.json'), JSON.stringify(d.fogli)); console.log(Object.keys(d.file).length, 'immagini'); await b.close(); s.close();
})();
