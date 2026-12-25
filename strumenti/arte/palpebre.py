"""Occhi chiusi per il battito delle ciglia: python3 strumenti/arte/palpebre.py
Per ogni ritratto crea arte/ritratti/palpebre/<nome>.png, trasparente tranne le palpebre, da mostrare sopra per un istante."""
import sys, os, cv2, numpy as np
from umori import VISI, QUI, Tela, leviga, punti

# Volti fatti da noi: occhi già nelle coordinate del ritratto (centro e mezze misure)
PRONTI = {
    'iride15': [(342, 340, 31, 24), (472, 345, 23, 22)], 'tazio': [(412, 337, 27, 20), (495, 349, 13, 20)], 'nerina': [(389, 337, 28, 20), (477, 352, 14, 19)],
    'ottavio': [(386, 331, 29, 13), (475, 333, 18, 12)], 'palmira': [(386, 330, 28, 14), (476, 342, 16, 14)], 'ivo': [(419, 339, 25, 20), (495, 347, 10, 20)],
    'costanzo': [(376, 324, 23, 12), (467, 329, 18, 11)],
    'ersilia': [(394, 332, 33, 17), (478, 344, 13, 15)], 'fosco': [(416, 330, 26, 15), (494, 347, 13, 14)], 'vespera': [(402, 364, 30, 16), (495, 365, 16, 16)],
    'amabile': [(412, 375, 26, 17), (496, 375, 13, 16)], 'bimba': [(407, 365, 35, 36), (504, 370, 14, 30)],
    'cerino': [(391, 381, 32, 26), (495, 381, 17, 26)], 'onorina': [(409, 385, 30, 17), (490, 385, 14, 17)], 'ettore': [(416, 362, 20, 16), (496, 377, 13, 15)],
    'primo': [(411, 368, 23, 17), (491, 381, 17, 15)], 'secondo': [(422, 333, 26, 12), (494, 341, 10, 10)], 'lucetta': [(405, 371, 34, 27), (504, 371, 15, 28)],
    'celeste': [(393, 326, 33, 24), (478, 324, 11, 22)], 'geremia': [(420, 401, 24, 16), (497, 408, 16, 15)], 'assunta': [(406, 357, 31, 20), (496, 372, 16, 18)],
    'lello': [(409, 352, 28, 29), (487, 361, 12, 26)],
    'beppe': [(441, 399, 24, 19), (516, 416, 11, 17)], 'pina': [(404, 397, 25, 15), (486, 421, 16, 13)],
    'bice': [(395, 325, 32, 29), (484, 345, 13, 26)], 'nello': [(416, 349, 24, 19), (510, 363, 17, 19)],
}

def occhi(nome):
    if nome in PRONTI: return [(np.array(o[:2], np.float32), o[2], o[3]) for o in PRONTI[nome]]
    return punti(VISI[nome])['occhi']

def guancia(im, m, c, rx, ry, naso=0):
    """Riempie con il colore piatto della guancia, appena sotto l'occhio (o accanto al naso, se la guancia è rossa): qui le ciglia sono troppo grosse per sfumare dai bordi."""
    x, y = (int(c[0] + naso * rx * 1.7), int(c[1] + ry * .3)) if naso else (int(c[0]), int(c[1] + ry * 1.75)); rx = rx * .5 if naso else rx; im[m > 0, :3] = np.median(im[y - 3:y + 5, x - int(rx * .5):x + int(rx * .5)].reshape(-1, im.shape[2])[:, :3], 0)

def fai(nome):
    im = cv2.imread(f'{QUI}/{nome}.png', cv2.IMREAD_UNCHANGED); h, w = im.shape[:2]; tutta = np.zeros((h, w), np.float32); vero = im.copy(); vecchio = VISI.get(nome, {}).get('pelo')
    for (c, rx, ry), lato in zip(occhi(nome), (-1, 1)):
        m = np.zeros((h, w), np.uint8); cv2.ellipse(m, tuple(int(v) for v in c), (int(rx * (1.3 if nome in PRONTI else 1.24)), int(ry * (1.42 if nome in PRONTI else 1.3 if vecchio else 1.24))), 0, 0, 360, 255, -1)
        scuri = vero[m > 0][:, :3]; ciglia = np.percentile(scuri, 6, axis=0); guancia(im, m, c, rx, ry, -lato if nome in ('nerina', 'ivo') else 0) if nome in PRONTI else leviga(im, m > 0); tutta = np.maximum(tutta, m.astype(np.float32))
        t = Tela(im); pelle = np.median(im[m > 0][:, :3], 0)
        q = lambda x, y: c + (rx * x, ry * y)
        t.linea(t.curva([q(-.95, -.3), q(0, -.62), q(.95, -.3)]), 2.0, pelle * .72, .6, .2, .6)          # la piega
        t.linea(t.curva([q(-1.0, .22), q(0, .62), q(1.0, .22)]), 3.4 if vecchio else 4.6, ciglia, 1, .3)       # le ciglia
        if not vecchio:
            t.linea(t.curva([q(lato * .8, .34), q(lato * 1.0, .36), q(lato * 1.18, .2)]), 2.6, ciglia, 1, .3)
    a = cv2.GaussianBlur(tutta, (0, 0), 1.6); fuori = im.copy(); fuori[..., 3] = np.minimum(a, vero[..., 3]).astype(np.uint8); fuori[fuori[..., 3] == 0] = 0
    os.makedirs(f'{QUI}/palpebre', exist_ok=True); cv2.imwrite(f'{QUI}/palpebre/{nome}.png', fuori)

for n in sys.argv[1:] or [*VISI, *PRONTI]: fai(n)
