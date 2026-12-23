// Motore dei ritratti: curve morbide, linee a spessore variabile, ombre nette e un volto a tre quarti
// con lineamenti regolabili. Misure in punti su una tela 720x840; il volto guarda a sinistra
// (chi esporta lo specchia, così nei dialoghi guarda verso il testo).
const hx = h => [1, 3, 5].map(i => parseInt(h.substr(i, 2), 16));
export const mix = (a, b, t) => { const p = hx(a), q = hx(b); return '#' + p.map((v, i) => Math.round(v + (q[i] - v) * t).toString(16).padStart(2, '0')).join(''); };
const alfa = (c, a) => `rgba(${hx(c)},${a})`;

/** "x,y x,y! ..." -> punti. Il punto esclamativo segna uno spigolo; il resto è una curva che passa per i punti. */
export const punti = s => s.trim().split(/\s+/).map(q => { const [x, y] = q.replace('!', '').split(','); return { x: +x, y: +y, v: q.endsWith('!') }; });
export function curva(s, chiusa = true) {
  const P = typeof s === 'string' ? punti(s) : s, n = P.length, c = new Path2D(), T = .19; c.moveTo(P[0].x, P[0].y);
  for (let i = 0; i < (chiusa ? n : n - 1); i++) {
    const at = k => chiusa ? P[(k + n) % n] : P[Math.max(0, Math.min(n - 1, k))], a = at(i - 1), b = at(i), d = at(i + 1), e = at(i + 2);
    const u = b.v ? [0, 0] : [(d.x - a.x) * T, (d.y - a.y) * T], w = d.v ? [0, 0] : [(e.x - b.x) * T, (e.y - b.y) * T];
    c.bezierCurveTo(b.x + u[0], b.y + u[1], d.x - w[0], d.y - w[1], d.x, d.y);
  }
  if (chiusa) c.closePath(); return c;
}
function campiona(s) {
  const P = punti(s), o = [], T = .19 * 3;
  for (let i = 0; i < P.length - 1; i++) { const a = P[Math.max(0, i - 1)], b = P[i], d = P[i + 1], e = P[Math.min(P.length - 1, i + 2)];
    for (let k = 0; k < 14; k++) { const t = k / 14, u = 1 - t, f = z => { const m = b.v ? 0 : (d[z] - a[z]) * T / 3, q = d.v ? 0 : (e[z] - b[z]) * T / 3; return u * u * u * b[z] + 3 * u * u * t * (b[z] + m) + 3 * u * t * t * (d[z] - q) + t * t * t * d[z]; }; o.push([f('x'), f('y')]); } }
  const z = P[P.length - 1]; o.push([z.x, z.y]); return o;
}

export class Tela {
  constructor(g) { this.g = g; g.lineJoin = g.lineCap = 'round'; this.inch = '#241627'; }
  pieno(p, c, a = 1) { this.g.fillStyle = alfa(c, a); this.g.fill(typeof p === 'string' ? curva(p) : p); }
  /** Forma con contorno sotto e, dentro, ciò che disegna fn (ombre, pieghe, trame). */
  forma(s, c, fn, ink = 7) {
    const g = this.g, p = typeof s === 'string' ? curva(s) : s;
    if (ink) { g.strokeStyle = mix(c, this.inch, .84); g.lineWidth = ink; g.stroke(p); }
    g.fillStyle = c; g.fill(p);
    if (fn) { g.save(); g.clip(p); fn(g, c); g.restore(); }
    return p;
  }
  /** Linea che nasce sottile, si ingrossa e muore sottile. picco = dove è più spessa (0..1). */
  linea(s, w, c = this.inch, a = 1, picco = .5) {
    const P = campiona(s), n = P.length, L = [], R = [];
    P.forEach(([x, y], i) => { const [ax, ay] = P[Math.max(0, i - 1)], [bx, by] = P[Math.min(n - 1, i + 1)], dx = bx - ax, dy = by - ay, l = Math.hypot(dx, dy) || 1, t = i / (n - 1), k = w / 2 * (t < picco ? Math.sin(t / picco * Math.PI / 2) : Math.sin((1 - t) / (1 - picco) * Math.PI / 2)) + .35; L.push([x - dy / l * k, y + dx / l * k]); R.unshift([x + dy / l * k, y - dx / l * k]); });
    const p = new Path2D(); [...L, ...R].forEach(([x, y], i) => i ? p.lineTo(x, y) : p.moveTo(x, y)); p.closePath(); this.g.fillStyle = alfa(c, a); this.g.fill(p); return p;
  }
  ovale(x, y, a, b, c, al = 1, r = 0) { const g = this.g; g.fillStyle = alfa(c, al); g.beginPath(); g.ellipse(x, y, a, b, r, 0, 7); g.fill(); }
  sfuma(x, y, r, c, a, sy = 1) { const g = this.g; g.save(); g.translate(x, y); g.scale(1, sy); const q = g.createRadialGradient(0, 0, 0, 0, 0, r); q.addColorStop(0, alfa(c, a)); q.addColorStop(1, alfa(c, 0)); g.fillStyle = q; g.fillRect(-r, -r, 2 * r, 2 * r); g.restore(); }
  /** Sfumatura verticale leggera dentro una forma già ritagliata. */
  velo(y0, y1, c, a) { const g = this.g, q = g.createLinearGradient(0, y0, 0, y1); q.addColorStop(0, alfa(c, 0)); q.addColorStop(1, alfa(c, a)); g.fillStyle = q; g.fillRect(-50, Math.min(y0, y1), 900, Math.abs(y1 - y0)); }

  /** Nastro a spessore costante: tracolle, elastici, cinghie. */
  nastro(s, w, c, a = 1) { const g = this.g, p = curva(s, false); g.lineCap = 'butt'; g.strokeStyle = this.inch; g.lineWidth = w + 9; g.stroke(p); g.strokeStyle = c; g.lineWidth = w; g.stroke(p); g.lineCap = 'round'; return p; }

  // --- capelli -------------------------------------------------------------
  // Una ciocca è una linea centrale (curva di Bézier) con una larghezza che muore in punta:
  // [x0,y0, x1,y1, x2,y2, x3,y3, larghezza]. Così ombre e luci seguono il capello.
  static asse([x0, y0, x1, y1, x2, y2, x3, y3, w], t, u = 0) {
    const k = 1 - t, x = k * k * k * x0 + 3 * k * k * t * x1 + 3 * k * t * t * x2 + t * t * t * x3, y = k * k * k * y0 + 3 * k * k * t * y1 + 3 * k * t * t * y2 + t * t * t * y3;
    const dx = k * k * (x1 - x0) + 2 * k * t * (x2 - x1) + t * t * (x3 - x2), dy = k * k * (y1 - y0) + 2 * k * t * (y2 - y1) + t * t * (y3 - y2), l = Math.hypot(dx, dy) || 1;
    const r = w * (t < .4 ? .78 + .22 * Math.sin(t / .4 * Math.PI / 2) : ((1 - t) / .6) ** .8); return [x + dy / l * r * u, y - dx / l * r * u]; // u=1: a destra per chi scende
  }
  static fetta(q, t0, t1, u0, u1, n = 18) { const p = new Path2D(), f = u => typeof u === 'function' ? u : () => u, A = f(u0), B = f(u1); for (let i = 0; i <= n; i++) { const t = t0 + (t1 - t0) * i / n; p[i ? 'lineTo' : 'moveTo'](...Tela.asse(q, t, A(t))); } for (let i = n; i >= 0; i--) { const t = t0 + (t1 - t0) * i / n; p.lineTo(...Tela.asse(q, t, B(t))); } return p; }
  static ciocca(q) { return Tela.fetta(q, 0, 1, -1, 1, 26); }
  /** luce = funzione x -> y dell'arco su cui batte la luce */
  ciocche(L, c, { luce, buio = mix(c, '#14083c', .5), chiaro = mix(c, '#fffbe6', .5), ink = 5 } = {}) {
    const g = this.g, lente = (q, t0, t1, u, w) => Tela.fetta(q, t0, t1, t => u - w * Math.sin((t - t0) / (t1 - t0) * Math.PI) ** .8, t => u + w * Math.sin((t - t0) / (t1 - t0) * Math.PI) ** .8);
    L.forEach((q, n) => {
      const p = Tela.ciocca(q); g.strokeStyle = mix(c, this.inch, .86); g.lineWidth = ink; g.stroke(p); g.fillStyle = c; g.fill(p); g.save(); g.clip(p);
      g.fillStyle = buio; // ombra a destra, che entra nella ciocca con due lingue
      g.fill(Tela.fetta(q, 0, 1, t => .62 - .5 * t, 1.3)); g.fill(lente(q, .52, 1.02, -.15, .3)); if (q[8] > 26) g.fill(lente(q, .36, .8, .3, .2)); g.fill(lente(q, -.25, .22, -.35, .3));
      if (luce) { let b = null, m = 1e9; for (let t = .06; t < .85; t += .02) { const [x, y] = Tela.asse(q, t), e = Math.abs(y - luce(x)); if (e < m) { m = e; b = t; } }
        if (m < 26) { const len = 46 / Math.max(80, Math.hypot(q[6] - q[0], q[7] - q[1])); g.fillStyle = chiaro; [[-.6, .75, .12], [-.26, 1.5, .19], [.16, .9, .13]].forEach(([u, k, w], i) => { const o = ((n * 7 + i * 5) % 5 - 2) * .012; g.fill(lente(q, b - len * k * .75 + o, b + len * k + o, u, w)); }); } }
      g.restore();
    });
  }
}

// --- volto -------------------------------------------------------------------
export const CONTORNI = {
  giovane: '240,250 232,314 243,346 235,382 243,430 270,478 298,512 318,515 380,486 428,440 456,374 470,300 446,200 340,160 262,190',
  bimbo: '232,260 222,330 230,358 222,398 234,444 272,484 312,502 344,500 404,476 450,430 468,374 474,300 446,200 340,160 258,190',
  uomo: '236,250 226,318 235,348 228,386 232,436 252,492 288,528 326,532 396,506 448,452 468,380 474,300 446,200 340,160 262,190',
  vecchia: '238,250 228,318 238,350 228,392 238,440 262,484 296,508 330,510 396,486 444,444 464,380 470,300 446,200 340,160 262,190',
};
const ORECCHIO = '458,352 476,338 494,348 496,376 484,408 466,424 454,414';

export function toni(pelle) { return { base: pelle, buio: mix(pelle, '#b8323c', .34), fondo: mix(pelle, '#5c1f48', .55), luce: mix(pelle, '#fff6e0', .5), linea: mix(pelle, '#3a1226', .78), rosa: mix(pelle, '#e8455a', .5) }; }

function occhio(D, x, y, w, h, F, vicino) {
  const g = D.g, s = vicino ? 1 : -1, k = F.inclina || 0, T = toni(F.pelle), ciglia = F.ciglia ?? 1, Y = v => y + v, c = mix(F.capelli, D.inch, .8);
  const est = [x + s * w, Y(-h * .12 - k)], int = [x - s * w * .98, Y(h * .3)];
  if (F.chiusi) { // occhi che ridono
    D.linea(`${int[0]},${Y(h * .25)} ${x},${Y(-h * .35)} ${est[0]},${Y(h * .3)}`, 9, c); return;
  }
  const sopra = `${int[0]},${int[1]} ${x - s * w * .55},${Y(-h * .62)} ${x + s * w * .1},${Y(-h * .98)} ${x + s * w * .72},${Y(-h * .74 - k * .6)} ${est[0]},${est[1]}`;
  const p = curva(`${sopra.replace(/^(\S+)/, '$1!')}! ${x + s * w * .74},${Y(h * .62)} ${x},${Y(h * .9)} ${x - s * w * .66},${Y(h * .72)}`);
  D.pieno(p, '#fffdf8'); g.save(); g.clip(p);
  const ix = x + (F.sguardo ?? -3), iy = Y(F.palpebra ? h * .06 : 0), rx = (vicino ? .6 : .76) * w * (F.iris ?? 1), ry = Math.min(h * 1.06, rx * 1.36), I = F.iride;
  D.ovale(ix, iy, rx + 2, ry + 2, mix(I, '#140c24', .78));
  const q = g.createLinearGradient(0, iy - ry, 0, iy + ry); q.addColorStop(0, mix(I, '#140c24', .72)); q.addColorStop(.45, I); q.addColorStop(1, mix(I, '#fffbe0', .55)); g.fillStyle = q; g.beginPath(); g.ellipse(ix, iy, rx - 1.5, ry - 1.5, 0, 0, 7); g.fill();
  D.ovale(ix, iy + ry * .52, rx * .62, ry * .34, mix(I, '#ffffff', .6), .75);
  D.ovale(ix, iy - ry * .02, rx * .42, ry * .44, '#160d22');
  D.pieno(`${x - w * 1.2},${Y(-h * 1.3)} ${x + w * 1.2},${Y(-h * 1.3)} ${x + w * 1.2},${Y(-h * .42)} ${x},${Y(-h * .6)} ${x - w * 1.2},${Y(-h * .3)}`, '#5a3a66', .38);
  D.ovale(ix - rx * .42, iy - ry * .42, rx * .34, ry * .27, '#ffffff', 1, -.3); D.ovale(ix + rx * .42, iy + ry * .4, rx * .16, ry * .13, '#ffffff', .95);
  g.restore();
  // ciglia superiori: spesse verso l'esterno, con due punte
  D.linea(sopra, 9 * (F.peso ?? 1), c, 1, .68);
  if (ciglia) { D.linea(`${x + s * w * .5},${Y(-h * .86 - k * .5)} ${x + s * w * .92},${Y(-h * .5 - k)} ${x + s * w * 1.24},${Y(-h * .52 - k * 1.3)}`, 7 * ciglia, c, 1, .4); if (ciglia > .8) D.linea(`${x + s * w * .8},${Y(-h * .4 - k)} ${x + s * w * 1.18},${Y(-h * .16 - k)}`, 4, c, 1, .3); }
  D.linea(`${est[0]},${est[1] + 3} ${x + s * w * .74},${Y(h * .64)} ${x + s * w * .1},${Y(h * .9)}`, 3.4, T.linea, .9, .3);
  D.linea(`${x - s * w * .7},${Y(-h * .98)} ${x + s * w * .1},${Y(-h * 1.38)} ${x + s * w * .95},${Y(-h * .95 - k)}`, 2.6, T.linea, .75);
  if (F.borse) D.linea(`${x - s * w * .7},${Y(h * 1.2)} ${x},${Y(h * 1.5)} ${x + s * w * .8},${Y(h * 1.15)}`, 3, T.buio, 1);
}

/** Collo, orecchio e volto completo. davanti = forme di capelli o cappello che gettano ombra sulla fronte. */
export function volto(D, F, davanti = []) {
  const g = D.g, T = toni(F.pelle), viso = curva(CONTORNI[F.contorno || 'giovane']), ey = F.occhiY ?? 376, H = F.occhi ?? 29, W = F.occhiW ?? 1;
  D.forma(ORECCHIO, F.pelle, () => { D.pieno('470,356 486,356 484,392 470,410 464,384', T.buio); D.linea('470,362 484,362 480,396', 3, T.linea); }, 6);
  D.forma(viso, F.pelle, () => {
    D.sfuma(300, 330, 230, T.luce, .5);
    // lato in ombra, dalla tempia alla mandibola
    D.pieno(F.contorno === 'uomo' ? '446,240 432,330 440,400 412,452 360,494 320,522 330,560 520,540 520,220' : '450,240 440,330 444,392 420,436 372,474 330,498 330,540 520,520 520,220', T.buio, .85);
    D.sfuma(264, ey + 46, 36, T.rosa, .5 * (F.guance ?? 1), .55); D.sfuma(392, ey + 50, 46, T.rosa, .5 * (F.guance ?? 1), .55);
    D.pieno('246,418 252,410 258,416 250,426', T.luce, .8); D.pieno('352,428 366,422 372,430 358,438', T.luce, .8);
    g.save(); g.translate(5, F.ombra ?? 17); g.fillStyle = T.buio; for (const p of davanti) g.fill(p); g.restore();
  });
  F.prima?.(viso);
  occhio(D, 274, ey, 24 * W, H, F, false); occhio(D, 377, ey - 1, 36 * W, H * 1.05, F, true);
  // naso
  if (F.naso === 'forte') { D.pieno('300,392 288,420 276,440 290,452 316,448 320,430 308,420', T.buio, .7); D.linea('300,384 290,414 274,438 284,452 298,452', 5, T.linea, 1, .75); D.linea('314,436 322,446 312,454', 4, T.linea); D.ovale(284, 432, 5, 7, T.luce, .9); }
  else if (F.naso === 'tondo') { D.linea('286,432 284,446 300,450 312,442', 4.4, T.linea); D.ovale(294, 432, 6, 5, T.luce, .9); D.sfuma(296, 438, 24, T.rosa, .6); }
  else { D.pieno('298,424 288,440 296,447 312,442 306,434', T.buio, .75); D.linea('296,420 286,438 295,446', 4, T.linea, 1, .7); D.ovale(293, 430, 3.4, 4.6, T.luce, 1); }
  // bocca
  const by = (F.boccaY ?? 0), M = { // ogni espressione è una linea, o un'apertura con denti e lingua
    calma: () => { D.linea(`284,${470 + by} 304,${474 + by} 330,${470 + by} 346,${462 + by}`, 5, T.linea, 1, .6); },
    decisa: () => { D.linea(`282,${468 + by} 306,${474 + by} 336,${466 + by} 354,${452 + by}`, 5.6, T.linea, 1, .7); D.linea(`352,${446 + by} 360,${452 + by}`, 3, T.linea); },
    dolce: () => { D.linea(`282,${464 + by} 306,${476 + by} 334,${472 + by} 352,${458 + by}`, 5, T.linea, 1, .55); },
    ride: () => { D.forma(`276,${456 + by}! 310,${462 + by} 358,${448 + by}! 348,${482 + by} 316,${496 + by} 288,${484 + by}`, '#7a2436', () => { D.pieno(`270,${440 + by} 366,${436 + by} 362,${464 + by} 312,${474 + by} 276,${468 + by}`, '#fffaf0'); D.ovale(318, 496 + by, 24, 13, '#e2707a'); if (F.dente) D.pieno(`302,${456 + by}! 318,${456 + by}! 317,${476 + by}! 303,${476 + by}!`, '#5a1a2a'); }, 5); },
    obliqua: () => { D.linea(`286,${474 + by} 310,${474 + by} 340,${460 + by} 356,${444 + by}`, 5.6, T.linea, 1, .75); D.linea(`352,${438 + by} 364,${446 + by}`, 3, T.linea); },
  }; M[F.bocca || 'calma']();
  if (F.bocca !== 'ride') { D.linea(`300,${488 + by} 316,${490 + by} 328,${486 + by}`, 3.4, T.buio); if (F.labbra) D.pieno(`284,${470 + by} 306,${466 + by} 340,${464 + by} 330,${482 + by} 306,${485 + by}`, F.labbra, .4); }
  if (F.lentiggini) for (const [x, y] of [[244, 420], [256, 430], [268, 420], [384, 426], [398, 434], [412, 424], [426, 432]]) D.ovale(x, y, 3.3, 2.7, mix(F.pelle, '#a03c1e', .6), .85);
  if (F.rughe) for (const r of ['262,436 250,456 252,474', '366,440 384,462 380,484', '438,366 456,358', '438,376 458,378', '436,386 454,396', '276,286 320,280 372,284', '290,270 330,265 366,268']) D.linea(r, 3.2, mix(F.pelle, '#7a2a40', .5), .8);
  return viso;
}
/** Sopracciglia: si disegnano dopo i capelli, che lasciano intravedere le estremità. */
export function sopracciglia(D, F) {
  const c = F.sopr || mix(F.capelli, D.inch, .45), w = F.soprW ?? 9, y = (F.occhiY ?? 376) - (F.occhi ?? 29) - (F.alte ?? 26), i = F.cipiglio ?? 0;
  D.linea(`304,${y + 9 + i} 280,${y - 3} 248,${y + 6 - i * .4}`, w, c, 1, .3); D.linea(`340,${y + 9 + i} 376,${y - 7} 422,${y + 7 - i * .5}`, w * 1.1, c, 1, .3);
}
