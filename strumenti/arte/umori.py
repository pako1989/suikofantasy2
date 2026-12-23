"""Espressioni dei ritratti: python3 strumenti/arte/umori.py [nomi...]
Parte da arte/ritratti/<nome>.png e ritocca solo sopracciglia, palpebre e bocca, più le lacrime.
Le coordinate dei tratti sono nel riquadro del viso (175,118,385,385) ingrandito a 430."""
import sys, os
import numpy as np, cv2
QUI = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../arte/ritratti')
K = 385 / 430
P = lambda x, y: np.array([175 + x * K, 118 + y * K])
# occhi: centro e mezze misure · ciglia: capo interno ed esterno · bocca: angoli e punto centrale · chiusa: la bocca di partenza è una linea
VISI = {
    'nora': dict(occhi=[(213, 243, 30, 22), (323, 247, 24, 22)], ciglia=[((258, 207), (180, 200)), ((308, 211), (352, 206))], bocca=((228, 333), (300, 340), (268, 346)), largo=1.0),
    'lina': dict(occhi=[(640, 255, 34, 26), (750, 258, 26, 25)], ciglia=[((676, 210), (612, 214)), ((738, 210), (782, 212))], bocca=((658, 350), (728, 351), (696, 366)), largo=1.0, x0=430, aperta=(38, 30), apre=.55),
    'ulisse': dict(occhi=[(1086, 229, 26, 15), (1187, 230, 22, 14)], ciglia=[((1128, 200), (1046, 204)), ((1172, 200), (1220, 202))], bocca=((1088, 338), (1172, 340), (1132, 346)), x0=860, pelo=1, apre=.6),
    'orso': dict(occhi=[(1518, 222, 28, 16), (1613, 224, 24, 15)], ciglia=[((1566, 196), (1478, 188)), ((1600, 196), (1648, 188))], bocca=((1508, 328), (1604, 328), (1562, 336)), x0=1290, pelo=1, apre=.6),
    'mirta': dict(occhi=[(212, 688, 30, 22), (323, 690, 26, 22)], ciglia=[((254, 650), (178, 646)), ((306, 654), (352, 652))], bocca=((224, 780), (298, 782), (264, 798)), y0=430, largo=1.0, aperta=(42, 28)),
    'zita': dict(occhi=[(655, 661, 24, 14), (757, 663, 20, 13)], ciglia=[((698, 632), (616, 626)), ((740, 634), (790, 630))], bocca=((648, 760), (748, 766), (706, 774)), x0=430, y0=430, pelo=1, apre=.6),
    'tino': dict(occhi=[(1073, 690, 32, 24), (1185, 692, 28, 23)], ciglia=[((1120, 652), (1040, 646)), ((1166, 656), (1212, 654))], bocca=((1068, 768), (1168, 776), (1116, 806)), x0=860, y0=430, largo=.8, aperta=(57, 35)),
}
# ciglia: quanto salgono capo interno ed esterno · occhio: scala in altezza e quanto scende la palpebra · bocca: forma disegnata, angoli: spostamento per chi ha barba o rughe
UMORI = {
    'sorriso': dict(ciglia=(-3, -4), occhio=.86, sotto=-5, bocca='riso', angoli=-7),
    'triste': dict(ciglia=(-11, 6), occhio=.8, sopra=3, bocca='giu', angoli=8),
    'arrabbiato': dict(ciglia=(10, -6), occhio=.86, sopra=3, bocca='denti', angoli=7, ruga=1),
    'sorpreso': dict(ciglia=(-11, -10), occhio=1.09, bocca='o', angoli=3),
    'pianto': dict(ciglia=(-11, 6), occhio=.82, sopra=4, sotto=-3, bocca='trema', angoli=10, lacrime=1),
}
SC = 4      # le linee nuove si disegnano 4 volte più grandi e poi si riducono

def punti(v):
    x0, y0 = v.get('x0', 0), v.get('y0', 0)
    f = lambda q: P(q[0] - x0, q[1] - y0)
    return dict(occhi=[(f(o), o[2] * K, o[3] * K) for o in v['occhi']], ciglia=[(f(a), f(b)) for a, b in v['ciglia']], bocca=[f(q) for q in v['bocca']])

def deforma(im, spinte):
    """spinte: (centro, sx, sy, dx, dy) con campana gaussiana; oppure (centro, sx, sy, scala) per aprire o chiudere un occhio."""
    h, w = im.shape[:2]
    Y, X = np.mgrid[0:h, 0:w].astype(np.float32)
    dx = np.zeros((h, w), np.float32); dy = np.zeros((h, w), np.float32)
    for s in spinte:
        c, sx, sy = s[:3]
        g = np.exp(-(((X - c[0]) / sx) ** 2 + ((Y - c[1]) / sy) ** 2))
        if len(s) == 5: dx += g * s[3]; dy += g * s[4]
        else:
            q = np.clip(1.6 * np.exp(-((((X - c[0]) / sx) ** 2 + ((Y - c[1]) / sy) ** 2) ** 2) * .55), 0, 1); dy += q * (Y - c[1]) * (1 - 1 / s[3])
    return cv2.remap(im, X - dx, Y - dy, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)

def leviga(im, m):
    """Toglie quello che c'è sotto la maschera: la pelle si ricuce dai bordi (equazione di Laplace)."""
    ys, xs = np.where(m); a, b, c, d = ys.min() - 3, ys.max() + 4, xs.min() - 3, xs.max() + 4
    z = im[a:b, c:d, :3].astype(np.float64); k = m[a:b, c:d]; z[k] = z[~k].reshape(-1, 3).mean(0)
    for _ in range(4000): z[1:-1, 1:-1][k[1:-1, 1:-1]] = ((z[:-2, 1:-1] + z[2:, 1:-1] + z[1:-1, :-2] + z[1:-1, 2:]) / 4)[k[1:-1, 1:-1]]
    im[a:b, c:d, :3] = np.clip(z, 0, 255)

class Tela:
    """Disegna curve morbide sopra l'immagine, con un'alfa di spessore variabile."""
    def __init__(s, im): s.im = im; s.h, s.w = im.shape[:2]
    def _posa(s, m, col, a):
        m = cv2.resize(m, (s.w, s.h), interpolation=cv2.INTER_AREA).astype(np.float32)[..., None] / 255 * a
        s.im[..., :3] = np.clip(s.im[..., :3] * (1 - m) + np.array(col, np.float32) * m, 0, 255).astype(np.uint8)
    def curva(s, q, n=60):
        a, b, c = [np.array(x, float) for x in q]; t = np.linspace(0, 1, n)[:, None]; b = 2 * b - (a + c) / 2 
        return (1 - t) ** 2 * a + 2 * t * (1 - t) * b + t * t * c
    def linea(s, pt, w, col, a=1., punte=.35, sfuma=0):
        m = np.zeros((s.h * SC, s.w * SC), np.uint8); n = len(pt)
        for i, p in enumerate(pt):
            r = w * (punte + (1 - punte) * np.sin(np.pi * i / (n - 1)) ** .6) / 2; cv2.circle(m, tuple(int(v) for v in p * SC * 16), int(max(r, .3) * SC * 16), 255, -1, cv2.LINE_AA, 4)
        if sfuma: m = cv2.GaussianBlur(m, (0, 0), sfuma * SC)
        s._posa(m, col, a)
    def area(s, pt, col, a=1., sfuma=0, dentro=None):
        m = np.zeros((s.h * SC, s.w * SC), np.uint8); cv2.fillPoly(m, [np.round(np.array(pt) * SC * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
        if sfuma: m = cv2.GaussianBlur(m, (0, 0), sfuma * SC)
        if dentro is not None:
            k = np.zeros_like(m); cv2.fillPoly(k, [np.round(np.array(dentro) * SC * 16).astype(np.int32)], 255, cv2.LINE_AA, 4); m = cv2.min(m, k)
        s._posa(m, col, a)

def bocca(t, forma, A, B, C, pelle, v):
    """A, B angoli; il viso è girato a destra, quindi la metà destra è più corta."""
    d = B - A; L = np.linalg.norm(d); e = d / L; g = np.array([-e[1], e[0]]);  M = (A + B) / 2 + e * L * .04; scuro = pelle * np.array([.34, .24, .28]); mezzo = pelle * np.array([.78, .66, .64]); q = lambda x, y: M + e * x * L + g * y * L
    labbro = lambda y, a=.55, w=.13: t.linea(t.curva([q(-w, y), q(.01, y + .025), q(w * .9, y)]), 3.4, mezzo, a, .1, .9)
    if forma == 'giu':
        t.linea(t.curva([q(-.42, .1), q(0, -.03), q(.36, .09)]), 3.0, scuro); labbro(.17)
    elif forma == 'trema':
        x = np.linspace(-.36, .31, 80); t.linea(np.array([q(k, .10 - .16 * np.cos(k * 3.6) + .022 * np.sin(k * 34)) + g * L * .06 for k in x]), 3.1, scuro); labbro(.19)
    elif forma == 'o':
        an = np.linspace(0, 2 * np.pi, 60); o = [q(.0 + .15 * np.cos(k), .1 + .19 * np.sin(k)) for k in an]; t.area(o, (62, 30, 104)); t.area([q(.12 * np.cos(k), .24 + .09 * np.sin(k)) for k in an], (106, 92, 208), .9, .8, o); t.linea(np.array(o), 2.4, scuro, 1, .8); labbro(.37)
    elif forma == 'riso':
        su = t.curva([q(-.46, -.07), q(0, .06), q(.40, -.05)]); giu = t.curva([q(.40, -.05), q(.02, .35), q(-.46, -.07)]); o = np.vstack([su, giu]); t.area(o, (62, 30, 104)); t.area(np.vstack([su, t.curva([q(.40, .0), q(0, .13), q(-.46, -.02)])]), (246, 250, 255), 1, 0, o); an = np.linspace(0, 2 * np.pi, 60); t.area([q(.01 + .2 * np.cos(k), .33 + .12 * np.sin(k)) for k in an], (112, 100, 218), 1, .8, o); t.linea(su, 2.9, scuro, 1, .5); t.linea(giu, 2.3, scuro, 1, .4); labbro(.42)
    elif forma == 'denti':
        su = t.curva([q(-.33, .03), q(0, -.05), q(.29, .02)]); giu = t.curva([q(.27, .17), q(0, .15), q(-.30, .18)]); o = np.vstack([su, giu]); t.area(o, (238, 244, 252)); t.linea(np.array([q(x, .062 + .02 * abs(x)) for x in np.linspace(-.30, .27, 30)]), 1.4, (170, 160, 190), .9)
        for x in (-.2, -.1, 0, .09, .18): t.linea(np.array([q(x, y) for y in np.linspace(-.02, .15, 12)]), 1.0, (178, 168, 196), .7)
        t.linea(np.vstack([o, o[:1]]), 2.6, scuro, 1, .85); labbro(.27)

def lacrime(t, occhi):
    an = np.linspace(0, 2 * np.pi, 40)
    for (c, rx, ry), lato in zip(occhi, (-1, 1)):
        # il velo d'acqua sulla palpebra di sotto, la scia sulla guancia, la goccia
        velo = np.array([[c[0] + rx * k, c[1] + ry * (.74 - .3 * k * k)] for k in np.linspace(-.7, .7, 30)]); t.linea(velo, 4.6, (250, 232, 212), .55, .1, .6); t.linea(velo + (0, .6), 1.6, (255, 252, 248), .8, .1)
        x = c[0] + rx * (-.3 if lato < 0 else .35); y = c[1] + ry * .86; via = np.array([[x + lato * (5 * k - 3 * k * k) * 1.4, y + k * 50 * K] for k in np.linspace(0, 1, 40)])
        t.linea(via, 6.4, (250, 226, 200), .5, .5, .8); t.linea(via + (1.2, 0), 1.8, (255, 252, 248), .8, .3); f = via[-1]
        g = [f + [(4.4 if np.sin(k) > 0 else 4.4 * (1 + .55 * np.sin(k))) * np.cos(k), 6.6 * np.sin(k)] for k in an]; t.area(g, (248, 216, 184), .8); t.linea(np.array(g), 1.2, (168, 118, 92), .55, .9); t.area([f + [-1.2 + 1.3 * np.cos(k), -.4 + 2 * np.sin(k)] for k in an], (255, 255, 255), .95)

def fai(nome, umore):
    v = VISI[nome]; u = UMORI[umore]; p = punti(v); im = cv2.imread(f'{QUI}/{nome}.png', cv2.IMREAD_UNCHANGED); A, B, C = p['bocca']; L = np.linalg.norm(B - A)
    if v.get('pelo') is None:
        m = np.zeros(im.shape[:2], np.uint8); ax = (L * .62, L * .34) if 'aperta' not in v else (v['aperta'][0] * K * 1.18, v['aperta'][1] * K); c = (A + B) / 2 + (0, 5 if 'aperta' not in v else (C[1] - (A + B)[1] / 2) * .62)
        cv2.ellipse(m, tuple(int(x) for x in c), tuple(int(x) for x in ax), np.degrees(np.arctan2(*(B - A)[::-1])), 0, 360, 255, -1)
        for q in (A, B): cv2.circle(m, tuple(int(x) for x in q), 9, 255, -1)     # le pieghe agli angoli
        m = m > 0
        orlo = cv2.dilate(m.astype(np.uint8), np.ones((9, 9))) > 0; pelle = np.median(im[orlo & ~m][:, :3], 0)
        leviga(im, m)
    s = []
    for (a, b), k in zip(p['ciglia'], (1, 1)):
        w = max(16, abs(a[0] - b[0]) * .55); s += [(a, w, 21, 0, u['ciglia'][0] * K), (b, w, 21, 0, u['ciglia'][1] * K)]
    for c, rx, ry in p['occhi']:
        s.append((c, rx * 1.45, ry * 1.5, 1 + (u['occhio'] - 1) * v.get('apre', 1)))
        if u.get('sopra'): s.append((c - (0, ry), rx, ry * .8, 0, u['sopra'] * K))
        if u.get('sotto'): s.append((c + (0, ry), rx, ry * .8, 0, u['sotto'] * K))
    if v.get('pelo'):
        for q, x in ((A, 1), (B, -1)): s.append((q, L * .3, 15, 0, u['angoli'] * K))
        s.append((C, L * .28, 15, 0, -u['angoli'] * K * .55))
    im = deforma(im, s); t = Tela(im)
    if v.get('pelo') is None:
        n = L * v['largo'] / 2; e = (B - A) / L; m0 = (A + B) / 2; bocca(t, u['bocca'], m0 - e * n, m0 + e * n, C, pelle, v)
    if u.get('lacrime'): lacrime(t, p['occhi'])
    cv2.imwrite(f'{QUI}/{nome}_{umore}.png', im, [cv2.IMWRITE_PNG_COMPRESSION, 6])

if __name__ == '__main__':
    for n in sys.argv[1:] or VISI:
        for u in UMORI:
            if u == 'sorriso' and 'aperta' in VISI[n]: continue   # sorride già di suo
            fai(n, u)
        print(n)
