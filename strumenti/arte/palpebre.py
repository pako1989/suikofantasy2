"""Occhi chiusi per il battito delle ciglia: python3 strumenti/arte/palpebre.py
Per ogni ritratto crea arte/ritratti/palpebre/<nome>.png, trasparente tranne le palpebre, da mostrare sopra per un istante."""
import os, cv2, numpy as np
from umori import VISI, QUI, Tela, leviga, punti

def fai(nome):
    im = cv2.imread(f'{QUI}/{nome}.png', cv2.IMREAD_UNCHANGED); h, w = im.shape[:2]; tutta = np.zeros((h, w), np.float32); vero = im.copy(); vecchio = VISI[nome].get('pelo')
    for (c, rx, ry), lato in zip(punti(VISI[nome])['occhi'], (-1, 1)):
        m = np.zeros((h, w), np.uint8); cv2.ellipse(m, tuple(int(v) for v in c), (int(rx * 1.24), int(ry * (1.3 if vecchio else 1.24))), 0, 0, 360, 255, -1)
        scuri = vero[m > 0][:, :3]; ciglia = np.percentile(scuri, 6, axis=0); leviga(im, m > 0); tutta = np.maximum(tutta, m.astype(np.float32))
        t = Tela(im); pelle = np.median(im[m > 0][:, :3], 0)
        q = lambda x, y: c + (rx * x, ry * y)
        t.linea(t.curva([q(-.95, -.3), q(0, -.62), q(.95, -.3)]), 2.0, pelle * .72, .6, .2, .6)          # la piega
        t.linea(t.curva([q(-1.0, .22), q(0, .62), q(1.0, .22)]), 3.4 if vecchio else 4.6, ciglia, 1, .3)       # le ciglia
        if not vecchio:
            t.linea(t.curva([q(lato * .8, .34), q(lato * 1.0, .36), q(lato * 1.18, .2)]), 2.6, ciglia, 1, .3)
    a = cv2.GaussianBlur(tutta, (0, 0), 1.6); fuori = im.copy(); fuori[..., 3] = np.minimum(a, vero[..., 3]).astype(np.uint8); fuori[fuori[..., 3] == 0] = 0
    os.makedirs(f'{QUI}/palpebre', exist_ok=True); cv2.imwrite(f'{QUI}/palpebre/{nome}.png', fuori)

for n in VISI: fai(n)
