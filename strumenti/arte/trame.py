"""Trame in pixel (128x128, ripetibili) con mappa delle normali. python3 strumenti/arte/trame.py"""
import numpy as np, os
from PIL import Image
N = 128; F = os.path.join(os.path.dirname(__file__), '../../arte/trame'); os.makedirs(F, exist_ok=True)
Y, X = np.mgrid[0:N, 0:N]
def rum(px, py, seme):
    r = np.random.default_rng(seme).random((py, px)); u, v = X * px / N, Y * py / N; i, j = u.astype(int), v.astype(int); f = lambda t: t * t * (3 - 2 * t); a, b = f(u - i), f(v - j)
    g = lambda q, w: r[w % py, q % px]; return (g(i, j) * (1 - a) + g(i + 1, j) * a) * (1 - b) + (g(i, j + 1) * (1 - a) + g(i + 1, j + 1) * a) * b
fbm = lambda px, py, s: (rum(px, py, s) + rum(px * 2, py * 2, s + 1) * .5 + rum(px * 4, py * 4, s + 2) * .25) / 1.75
def salva(nome, val, alt, forza=2.0, tinta=None):
    v = np.clip(val, 0, 1); v = np.round(v * 22) / 22; c = np.repeat(v[..., None], 3, 2)
    if tinta is not None: c = c * tinta
    Image.fromarray((np.clip(c, 0, 1) * 255).astype(np.uint8)).save(f'{F}/{nome}.png')
    dx = (np.roll(alt, -1, 1) - np.roll(alt, 1, 1)) * forza; dy = (np.roll(alt, -1, 0) - np.roll(alt, 1, 0)) * forza
    n = np.stack([-dx, dy, np.ones_like(dx)], 2); n /= np.linalg.norm(n, axis=2, keepdims=True); Image.fromarray(((n * .5 + .5) * 255).astype(np.uint8)).save(f'{F}/{nome}_n.png')
caso = np.random.default_rng(7)
def assi(alta, giunti, seme, chiodi=True):
    k = N // alta; r = np.random.default_rng(seme); f = Y // alta; q = Y % alta; tono = r.random(k)[f]; off = r.integers(0, N, k)[f]; xx = (X + off) % (N // giunti); vena = fbm(3, 32, seme); v = .72 + (tono - .5) * .2 + (vena - .5) * .34 + (r.random((N, N)) - .5) * .05; h = np.ones((N, N)) * .5 + vena * .12
    v[q == 0] = .3; v[q == alta - 1] -= .13; v[q == 1] += .14; h[q == 0] = 0; h[q == alta - 1] = .3; v[xx == 0] = .34; h[xx == 0] = .1
    if chiodi: ch = ((xx == 3) | (xx == N // giunti - 4)) & ((q == alta // 3) | (q == alta * 2 // 3)); v[ch] = .32
    return v, h
salva('assi', *assi(16, 1, 3)); salva('scafo', *assi(11 if False else 8, 1, 11), 2.4); salva('legno', *assi(32, 1, 21, False), 1.6)
def mattoni(a, l, seme, irr=0):
    r = np.random.default_rng(seme); f = Y // a; x = (X + (f % 2) * l // 2) % N; c = x // l; qx, qy = x % l, Y % a; t = r.random((N // a, N // l))[f, c]; g = fbm(8, 8, seme); v = .68 + (t - .5) * .34 + (g - .5) * .3 + (r.random((N, N)) - .5) * .06; h = .6 + t * .2 + g * .2; b = (qx == 0) | (qy == 0); v[b] = .3; h[b] = 0; v[(qy == 1) & ~b] += .14; v[(qy == a - 1) & ~b] -= .1; h[((qx == 1) | (qx == l - 1) | (qy == 1) | (qy == a - 1)) & ~b] -= .2; return v, h
salva('pietra', *mattoni(16, 32, 5), 2.2); salva('ciottoli', *mattoni(16, 16, 15), 2.4)
g = fbm(6, 6, 31); m = fbm(16, 16, 35); v = .84 + (g - .5) * .3 + (m - .5) * .14; crepa = np.abs(fbm(4, 4, 41) - .5) < .008; v[crepa] -= .22; salva('intonaco', v, g * .5 + m * .4 - crepa * .3, 1.6)
g = fbm(5, 5, 51); onde = np.sin((Y + rum(4, 4, 3) * 26) * 2 * np.pi * 8 / N) * .5 + .5; v = .82 + (g - .5) * .16 + (onde - .5) * .1 + (caso.random((N, N)) - .5) * .09; s = caso.random((N, N)); v[s > .995] = .98; v[s < .004] = .55; salva('sabbia', v, onde * .5 + g * .4, 1.3)
g = fbm(5, 5, 61); d = np.abs(fbm(7, 7, 65) - .5); v = .6 + (g - .5) * .6 + (caso.random((N, N)) - .5) * .06 - (d < .02) * .2; salva('roccia', v, g - (d < .02) * .3, 3.2)
g = fbm(3, 24, 71); v = .84 + (X % 8 == 0) * -.12 + (g - .5) * .14 + (caso.random((N, N)) - .5) * .04; salva('tela', v, (X % 4) / 8 + g * .3, .8)
g = fbm(8, 8, 81); v = .7 + (g - .5) * .5 + (caso.random((N, N)) - .5) * .05; r = (Y % 64 < 3); v[r] = .45; b = ((X % 16 - 8) ** 2 + (Y % 64 - 8) ** 2) < 6; v[b] = .95; salva('metallo', v, g * .5 + b * .5 - r * .4, 1.6)
print('trame pronte')
