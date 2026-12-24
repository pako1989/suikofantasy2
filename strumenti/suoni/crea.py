"""Musica ed effetti del gioco, tutti sintetizzati. python3 strumenti/suoni/crea.py [nomi...]"""
import numpy as np, subprocess, sys, os, wave, tempfile
SR = 44100; QUI = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../suoni'); rng = np.random.default_rng(1)
NOTE = dict(C=0, D=2, E=4, F=5, G=7, A=9, B=11)
def hz(n):
    k = NOTE[n[0]] + n.count('#') - n[1:].count('b'); return 440 * 2 ** ((k + 12 * (int(n[-1]) + 1) - 69) / 12)
def t_(d): return np.arange(int(d * SR)) / SR
def adsr(n, a, r):
    e = np.ones(n); a = max(1, int(a * SR)); r = max(1, int(r * SR)); a = min(a, n // 2); r = min(r, n // 2); e[:a] = np.linspace(0, 1, a) ** 1.4; e[-r:] *= np.linspace(1, 0, r) ** 1.6; return e
def corda(f, d, br=1.0):  # chitarra: armoniche che si spengono prima quelle alte
    d = max(d, 1.2); t = t_(d); o = np.zeros_like(t)
    for k in range(1, 15):
        fk = f * k * np.sqrt(1 + .00012 * k * k)
        if fk > 9000: break
        o += np.sin(2 * np.pi * fk * t + k) * abs(np.sin(np.pi * k * .18)) / k ** (1.35 / br) * np.exp(-t * (1.5 + .55 * k + f / 400))
    n = int(.012 * SR); o[:n] += rng.normal(0, .12, n) * np.linspace(1, 0, n); return o * adsr(len(t), .002, .1)
def mantice(f, d, forza=1.):  # fisarmonica
    t = t_(d + .12); o = np.zeros_like(t); vib = 1 + .0022 * np.sin(2 * np.pi * 5 * t) * np.minimum(1, t * 3)
    for det, g in ((.9975, .5), (1.0025, .5)):
        ph = 2 * np.pi * np.cumsum(f * det * vib) / SR
        for k in range(1, 12):
            if f * k > 7500: break
            o += g * np.sin(ph * k + k) / k ** 1.25 * (1.25 if k in (2, 3, 5) else 1)
    return o * .5 * adsr(len(t), .05, .12) * forza
def flauto(f, d):
    t = t_(d + .1); vib = 1 + .005 * np.sin(2 * np.pi * 5.2 * t) * np.clip(t * 2.5 - .4, 0, 1); ph = 2 * np.pi * np.cumsum(f * vib) / SR; o = np.sin(ph) + .28 * np.sin(2 * ph) + .1 * np.sin(3 * ph) + filtra(rng.normal(0, 1, len(t)), f * .9, f * 2.4) * .05; return o * adsr(len(t), .06, .12)
def archi(f, d):
    t = t_(d + .5); o = np.zeros_like(t)
    for det in (.996, 1, 1.0045):
        ph = 2 * np.pi * np.cumsum(f * det * (1 + .002 * np.sin(2 * np.pi * 4.6 * t + det * 90))) / SR
        for k in range(1, 9):
            if f * k > 5500: break
            o += np.sin(ph * k) / k ** 1.5
    return o * .28 * adsr(len(t), .35, .6)
def basso(f, d):
    t = t_(d + .08); return (np.sin(2 * np.pi * f * t) + .5 * np.sin(4 * np.pi * f * t) * np.exp(-t * 5) + .2 * np.sin(6 * np.pi * f * t) * np.exp(-t * 9)) * np.exp(-t * 1.6) * adsr(len(t), .006, .08)
def celesta(f, d):
    t = t_(2.4); return (np.sin(2 * np.pi * f * t) * np.exp(-t * 2.6) + .4 * np.sin(2 * np.pi * f * 4.02 * t) * np.exp(-t * 7) + .15 * np.sin(2 * np.pi * f * 9.1 * t) * np.exp(-t * 14)) * adsr(len(t), .002, .3)
def filtra(x, a, b):
    X = np.fft.rfft(x); f = np.fft.rfftfreq(len(x), 1 / SR); X *= 1 / (1 + (f / max(b, 1)) ** 6) * (1 - 1 / (1 + (f / max(a, 1)) ** 6)); return np.fft.irfft(X, len(x))
def tamburo(f=70, d=.35): t = t_(d); return np.sin(2 * np.pi * (f * t + f * .5 * (1 - np.exp(-t * 28)) / 14)) * np.exp(-t * 11) + filtra(rng.normal(0, 1, len(t)), 200, 1500) * np.exp(-t * 60) * .3
def rullante(d=.2): t = t_(d); return filtra(rng.normal(0, 1, len(t)), 900, 7000) * np.exp(-t * 24) * 1.1 + np.sin(2 * np.pi * 190 * t) * np.exp(-t * 30) * .5
def maraca(d=.07): t = t_(d); return filtra(rng.normal(0, 1, len(t)), 5000, 14000) * np.exp(-t * 60)
class Brano:
    def __init__(s, bpm, battute, quarti): s.q = 60 / bpm; s.bt = quarti; s.d = battute * quarti * s.q; s.n = int(s.d * SR); s.x = np.zeros((s.n + SR * 6, 2))
    def metti(s, o, q, g=.2, pan=0.):
        i = max(0, int(q * s.q * SR)); o = o[:len(s.x) - i]; s.x[i:i + len(o), 0] += o * g * np.cos((pan + 1) * np.pi / 4); s.x[i:i + len(o), 1] += o * g * np.sin((pan + 1) * np.pi / 4)
    def melodia(s, st, testo, q0, g, pan=0., su=0):
        q = q0
        for w in testo.split():
            n, d = w.split(':'); d = float(d)
            if n != '-': s.metti(st(hz(n) * 2 ** su, d * s.q * .96), q + rng.normal(0, .008), g * rng.uniform(.9, 1.05), pan)
            q += d
        assert abs((q - q0) % 4) < 1e-6 or abs((q - q0) % 3) < 1e-6, f'melodia lunga {q - q0}'
        print('  battute da', q0, 'a', q); return q
    def fine(s, nome, rev=.22, coda=1.8, vol=.8):
        t = t_(coda); w = []
        for c in range(2):
            ir = filtra(rng.normal(0, 1, len(t)), 150, 5200) * np.exp(-t * 6.9 / coda); ir /= np.sqrt((ir ** 2).sum()); L = 2 ** int(np.ceil(np.log2(len(s.x) + len(ir)))); w.append(np.fft.irfft(np.fft.rfft(s.x[:, c], L) * np.fft.rfft(ir, L), L)[:len(s.x)])
        y = s.x + np.stack(w, 1) * rev; z = y[:s.n].copy(); c = y[s.n:]; z[:len(c)] += c[:s.n]  # la coda rientra all'inizio: giro senza stacco
        z = np.tanh(z / np.abs(z).max() * 1.25) * vol; salva(nome, z, 'ogg')
def salva(nome, z, est='wav'):
    os.makedirs(QUI, exist_ok=True); z = z if z.ndim == 2 else z[:, None]; f = os.path.join(QUI, nome + '.wav') if est == 'wav' else tempfile.mktemp('.wav')
    with wave.open(f, 'wb') as w: w.setnchannels(z.shape[1]); w.setsampwidth(2); w.setframerate(SR); w.writeframes((np.clip(z, -1, 1) * 32000).astype('<i2').tobytes())
    if est == 'ogg': subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', f, '-c:a', 'libvorbis', '-q:a', '4', os.path.join(QUI, nome + '.ogg')], check=True); os.remove(f)
    print(nome)
AC = {'D': 'D3 A3 D4 F#4', 'G': 'G2 D3 G3 B3', 'A': 'A2 E3 A3 C#4', 'Bm': 'B2 F#3 B3 D4', 'Em': 'E2 B2 G3 E4', 'F#m': 'F#2 C#3 F#3 A3', 'A7': 'A2 E3 G3 C#4', 'Dm': 'D3 A3 D4 F4', 'Bb': 'Bb2 F3 Bb3 D4', 'F': 'F2 C3 A3 F4', 'C': 'C3 G3 C4 E4', 'Gm': 'G2 D3 Bb3 D4', 'Am': 'A2 E3 A3 C4', 'E': 'E2 B2 G#3 E4', 'Asus': 'A2 E3 A3 D4', 'B7': 'B2 F#3 A3 D#4'}
def villaggio():
    b = Brano(104, 32, 3); giro = 'D G D A Bm G Em A D G D F#m G D A7 D'.split() + 'G A F#m Bm G D Em A G A F#m Bm Em A7 D D'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2.4 * b.q), q, .3)
        for k in (1, 2):
            for j, x in enumerate(n[1:]): b.metti(corda(hz(x), 1.4), q + k + j * .018, .15 if k == 1 else .11, -.35)
        if i >= 8:
            for x in n[1:3]: b.metti(mantice(hz(x), 2.7 * b.q), q, .035, .3)
        b.metti(maraca(), q + 1, .05, .5); b.metti(maraca(), q + 2, .035, .5)
        if i >= 16: b.metti(tamburo(62, .3), q, .12)
    A = 'A4:1.5 B4:.5 A4:1 G4:2 B4:1 A4:1.5 F#4:.5 D4:1 E4:3 D4:1 F#4:1 B4:1 A4:1.5 G4:.5 D4:1 G4:1 F#4:1 E4:1 E4:3 A4:1.5 B4:.5 A4:1 G4:1 B4:1 D5:1 C#5:1.5 B4:.5 A4:1 C#5:1 A4:1 F#4:1 B4:1.5 A4:.5 G4:1 F#4:2 D4:1 E4:1 G4:.5 F#4:.5 E4:1 D4:3 '
    B_ = 'D5:2 B4:1 C#5:1.5 D5:.5 E5:1 C#5:1 A4:1 F#4:1 B4:3 D5:1 B4:1 G4:1 A4:1.5 B4:.5 A4:1 G4:1 F#4:1 G4:1 A4:3 D5:2 E5:1 E5:1 D5:.5 C#5:.5 B4:1 A4:1 C#5:1 F#5:1 D5:2 B4:1 G4:1 B4:1 E5:1 C#5:1.5 B4:.5 C#5:1 D5:3 -:3 '
    b.melodia(mantice, A, 0, .16, .15); b.melodia(flauto, B_, 48, .15, .1); b.melodia(mantice, B_, 48, .06, .35, -1); b.fine('villaggio')
def notte():
    b = Brano(66, 16, 4); giro = 'D Bm G A F#m Bm Em A D F#m G D Em A D D'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for j, k in enumerate([0, 1, 2, 3, 2, 1, 2, 3]): b.metti(corda(hz(n[k]), 2.2, .9), q + j * .5, .2 if j == 0 else .13, -.25 + .06 * j)
        for x in n[1:]: b.metti(archi(hz(x), 4 * b.q), q, .04, .2)
    b.melodia(flauto, 'A4:3 B4:1 F#4:3 -:1 G4:1.5 A4:.5 B4:2 A4:3 -:1 C#5:2 A4:2 B4:3 -:1 G4:1 F#4:1 E4:2 E4:3 -:1 D5:3 C#5:1 A4:3 -:1 B4:1.5 A4:.5 G4:2 F#4:3 -:1 G4:2 F#4:1 E4:1 C#4:2 E4:2 D4:4 -:4', 0, .13, .1); b.fine('notte', .4, 2.6)
def fondale():
    b = Brano(76, 16, 4); giro = 'Dm Bb F C Gm Dm Bb Asus Dm Bb Gm A F C Asus A'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for x in n: b.metti(archi(hz(x), 4 * b.q), q, .055, rng.uniform(-.5, .5))
        b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 3 * b.q), q, .2)
        for j, k in enumerate([1, 2, 3, 2, 3, 1, 2, 3]):
            if rng.random() > .12: b.metti(celesta(hz(n[k]) * 2, 1), q + j * .5, .055, rng.uniform(-.7, .7))
        g = filtra(rng.normal(0, 1, int(4 * b.q * SR)), 200, 1400) * np.sin(np.linspace(0, np.pi, int(4 * b.q * SR))) ** 2; b.metti(g, q, .06 if i % 2 else .03, .4 if i % 4 > 1 else -.4)
    b.melodia(flauto, '-:4 F4:2 D4:2 A4:3 G4:1 E4:4 D5:3 C5:1 A4:4 Bb4:2 A4:1 F4:1 E4:4 -:4 F4:1 G4:1 A4:2 Bb4:3 A4:1 G4:2 E4:2 A4:3 C5:1 G4:4 D4:2 E4:2 C#4:4', 0, .11, .1); b.fine('fondale', .5, 3.2)
def battaglia():
    b = Brano(148, 32, 4); giro = 'Dm Dm Bb C Dm Dm Gm A Dm Dm Bb C Gm A Dm Dm'.split() + 'F C Dm Bb F C Gm A F C Dm Bb Gm Bb A A'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; r = hz(n[0]) / (1 if n[0][-1] == '2' else 2)
        for j in range(8): b.metti(basso(r * (2 if j in (3, 6) else 1), .42 * b.q), q + j * .5, .26 if j % 4 == 0 else .19)
        for j, g in zip([0, .75, 1.5, 2, 2.75, 3.5], [1, .6, .8, 1, .6, .8]):
            for k, x in enumerate(n[1:]): b.metti(corda(hz(x), .5, 1.25), q + j + k * .01, .1 * g, -.4)
        for j in (0, 1.5, 2.5) if i % 2 else (0, 2, 2.75): b.metti(tamburo(), q + j, .42)
        for j in (1, 3): b.metti(rullante(), q + j, .17, .1)
        if i % 8 == 7:
            for j in range(4): b.metti(rullante(), q + 3 + j * .25, .08 + j * .03, .2)
        for j in range(8): b.metti(maraca(), q + j * .5, .06 if j % 2 else .035, .45)
        if i >= 16:
            for x in n[1:]: b.metti(archi(hz(x) * 2, 4 * b.q), q, .035, .3)
    A = 'D4:1.5 F4:.5 A4:1 G4:1 F4:1 E4:.5 F4:.5 D4:2 Bb4:1.5 A4:.5 G4:1 F4:1 G4:1.5 E4:.5 C4:2 D4:1.5 F4:.5 A4:1 D5:1 C5:1 A4:.5 G4:.5 A4:2 Bb4:1 A4:.5 G4:.5 F4:1 G4:1 A4:3 C#5:1 '
    A2 = 'D5:1.5 C5:.5 A4:1 F4:1 G4:.5 A4:.5 F4:1 D4:2 F4:1 G4:1 A4:1 Bb4:1 C5:1.5 Bb4:.5 G4:2 Bb4:1 D5:1 G4:1 Bb4:1 A4:1 C#5:1 E5:1 C#5:1 D5:4 -:4 '
    C = 'A4:2 C5:1.5 F5:.5 E5:1.5 D5:.5 C5:2 D5:1 E5:.5 F5:.5 D5:1 A4:1 Bb4:3 D5:1 C5:2 A4:1.5 F4:.5 G4:1.5 A4:.5 C5:2 Bb4:1 A4:.5 G4:.5 D5:2 C#5:3 -:1 A4:2 C5:1.5 F5:.5 G5:1.5 E5:.5 C5:2 F5:1 E5:.5 D5:.5 A4:1 D5:1 D5:1.5 C5:.5 Bb4:2 G4:1 Bb4:1 D5:2 F5:1.5 E5:.5 D5:2 C#5:4 -:4'
    b.melodia(mantice, A + A2, 0, .16, .1); b.melodia(flauto, C, 64, .15, .05); b.melodia(archi, C, 64, .1, -.2); b.fine('battaglia', .16, 1.2, .82)
def silenzio():  # navi mute: quasi solo vento e poche note
    b = Brano(56, 16, 4); giro = 'Dm Dm Bb Bb Gm Gm A A Dm Dm F F Gm Bb Asus A'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; d = 4 * b.q
        for x in n[:3]: b.metti(archi(hz(x), d), q, .05, rng.uniform(-.5, .5))
        g = filtra(rng.normal(0, 1, int(d * SR)), 120, 700) * np.sin(np.linspace(0, np.pi, int(d * SR))) ** 2; b.metti(g, q, .09 if i % 2 else .05, .5 if i % 4 > 1 else -.5)
        for j, k in ((0, 2), (1.5, 3), (3, 1)) if i % 2 == 0 else ((2, 3),): b.metti(celesta(hz(n[k]) * 2, 1), q + j, .07, rng.uniform(-.6, .6))
        if i % 4 == 0: b.metti(campana(98, 5), q, .1)
    b.melodia(archi, '-:16 A4:3 F4:1 E4:4 D4:3 F4:1 E4:4 A4:2 D5:2 C5:3 A4:1 Bb4:4 A4:4 G4:2 F4:2 F4:2 D4:2 E4:4 C#4:4', 0, .1, .1); b.fine('silenzio', .5, 3.4)
def lanterna():  # la città che non dorme: un valzer un po' troppo sveglio
    b = Brano(132, 32, 3); giro = 'G G D D Em Em A D G G D F#m G A7 D D'.split() + 'Bm Bm F#m F#m G D Em A Bm Bm F#m F#m G Gm D A7'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2 * b.q), q, .27)
        for k in (1, 2):
            for x in n[1:]: b.metti(mantice(hz(x), .45 * b.q), q + k, .05 if k == 1 else .04, -.35)
        for j in range(6): b.metti(celesta(hz(n[[1, 2, 3, 2, 3, 2][j]]) * 2, 1), q + j * .5, .05 if j % 2 else .075, .5)
        b.metti(maraca(), q + 1, .05, .4); b.metti(maraca(), q + 2, .04, .4)
        if i >= 16: b.metti(tamburo(66, .3), q, .13)
    A = 'B4:1 D5:1 G5:1 F#5:2 D5:1 A4:1.5 B4:.5 A4:1 F#4:3 G4:1 B4:1 E5:1 D5:2 B4:1 C#5:1 E5:1 C#5:1 D5:3 B4:1 D5:1 G5:1 A5:1.5 G5:.5 F#5:1 D5:1 F#5:1 A5:1 C#5:3 B4:1 D5:1 B4:1 C#5:1 A4:1 G4:1 F#4:1 E4:1 F#4:1 D4:3 '
    B_ = 'F#5:2 D5:1 B4:2 D5:1 C#5:2 A4:1 F#4:3 B4:1 D5:1 G5:1 F#5:2 A4:1 G4:1 B4:1 E5:1 C#5:3 F#5:2 D5:1 B4:1 C#5:1 D5:1 C#5:1 F#5:1 E5:1 C#5:3 B4:1.5 C#5:.5 D5:1 Bb4:2 G4:1 F#4:1 A4:1 D5:1 C#5:3 '
    b.melodia(celesta, A, 0, .12, .1); b.melodia(flauto, A, 0, .11, -.1); b.melodia(mantice, B_, 48, .15, .1); b.fine('lanterna', .26, 1.8)
def capo():  # scontri importanti
    b = Brano(160, 32, 4); giro = 'Dm Dm Gm Gm Bb C Dm A Dm Dm Gm Gm Bb C Dm Dm'.split() + 'Gm C F Bb Gm A Dm Dm Gm C F Bb Gm Bb A A'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; r = hz(n[0]) / (1 if n[0][-1] == '2' else 2)
        for j in range(8): b.metti(basso(r * (2 if j in (2, 5) else 1), .4 * b.q), q + j * .5, .27 if j in (0, 3, 6) else .17)
        for j, g in zip([0, 1.5, 3], [1, .8, .9]):
            for x in n[1:]: b.metti(mantice(hz(x), .5 * b.q), q + j, .055 * g, -.35)
        for x in n[1:]: b.metti(archi(hz(x) * 2, 4 * b.q), q, .035, .3)
        for j in (0, 1.5, 3): b.metti(tamburo(58, .4), q + j, .45)
        for j in (2,) if i % 4 != 3 else (2, 2.5, 3, 3.25, 3.5, 3.75): b.metti(rullante(), q + j, .16, .1)
        for j in range(8): b.metti(maraca(), q + j * .5, .055 if j % 2 else .03, .45)
        if i % 8 == 0: b.metti(campana(147, 4), q, .13)
    A = 'D5:1.5 A4:.5 D5:1 F5:1 E5:1.5 D5:.5 A4:2 Bb4:1.5 G4:.5 Bb4:1 D5:1 G5:1.5 F5:.5 D5:2 D5:1 F5:1 Bb5:1 A5:1 G5:1.5 E5:.5 C5:2 F5:1 E5:.5 D5:.5 A4:2 C#5:2 E5:2 D5:1.5 A4:.5 D5:1 F5:1 A5:1.5 G5:.5 F5:2 G5:1.5 F5:.5 D5:1 Bb4:1 G4:3 A4:1 Bb4:1 D5:1 F5:1 D5:1 E5:1.5 C5:.5 G4:2 A4:1 D5:1 E5:1 C#5:1 D5:4 '
    B_ = 'Bb4:2 D5:1.5 G5:.5 E5:2 C5:2 A4:2 C5:1.5 F5:.5 D5:3 F5:1 G5:2 F5:1 D5:1 E5:2 C#5:2 D5:4 -:4 Bb4:2 D5:1.5 G5:.5 E5:1.5 F5:.5 G5:2 A5:2 F5:2 D5:3 C5:1 Bb4:1 D5:1 G5:1 F5:1 D5:2 F5:2 E5:4 C#5:4'
    b.melodia(mantice, A, 0, .15, .1); b.melodia(archi, A, 0, .08, -.2); b.melodia(flauto, B_, 64, .15, .05); b.melodia(archi, B_, 64, .11, -.2); b.fine('capo', .18, 1.3, .82)
def bracciamare():  # zattere, tamburi e corde: un sei ottavi che dondola
    b = Brano(112, 32, 3); giro = 'Em D C D Em D G A Em G D A C D Em Em'.split() + 'G D Am C G D A A C G D Em C D Em Em'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2.4 * b.q), q, .27)
        for j, k in enumerate([1, 2, 3, 2, 3, 2]): b.metti(corda(hz(n[k]), 1.1, 1.1), q + j * .5, .12 if j % 3 else .17, -.3)
        for j, g in ((0, .34), (1.5, .24), (2.5, .14)): b.metti(tamburo(74 if j == 0 else 98, .3), q + j, g)
        for j in range(6): b.metti(maraca(), q + j * .5, .055 if j % 3 == 0 else .028, .45)
        if i >= 16:
            for x in n[1:]: b.metti(mantice(hz(x), 2.8 * b.q), q, .028, .35)
    A = 'E4:1 G4:.5 B4:1.5 A4:1 F#4:.5 D4:1.5 E4:1 G4:.5 C5:1.5 B4:.5 A4:.5 F#4:2 E4:1 G4:.5 B4:1.5 D5:1.5 B4:.5 A4:1 G4:1 A4:.5 B4:1.5 C#5:3 E5:1 B4:.5 G4:1.5 B4:1 A4:.5 G4:1.5 F#4:1 A4:.5 D5:1.5 C#5:1.5 A4:1.5 C5:1 B4:.5 G4:1.5 A4:1 F#4:.5 D4:1.5 E4:3 -:3 '
    B_ = 'D5:1.5 B4:.5 G4:1 F#4:1 A4:2 C5:1.5 A4:.5 E4:1 G4:3 D5:1.5 E5:.5 D5:1 A4:1 F#4:2 E4:1 A4:1 C#5:1 A4:3 E5:1.5 D5:.5 C5:1 B4:1 D5:2 A4:1.5 B4:.5 A4:1 G4:3 E4:1 G4:1 C5:1 B4:1 A4:1 F#4:1 E4:3 -:3 '
    b.melodia(flauto, A, 0, .15, .1); b.melodia(mantice, B_, 48, .14, -.1); b.melodia(flauto, B_, 48, .09, .2); b.fine('bracciamare')
def bracciamare_sera():  # le stesse note, intorno al fuoco
    b = Brano(60, 16, 4); giro = 'Em C G D Am C D Em G D Em C Am C D Em'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for j, k in enumerate([0, 2, 1, 3, 2, 3, 1, 2]): b.metti(corda(hz(n[k]), 2.4, .85), q + j * .5, .19 if j == 0 else .11, -.3 + .07 * j)
        for x in n[1:]: b.metti(archi(hz(x), 4 * b.q), q, .035, .25)
        b.metti(tamburo(68, .5), q, .13)
        if i % 2: b.metti(tamburo(68, .5), q + 2.5, .07)
    b.melodia(flauto, '-:4 E4:1 G4:.5 C5:2.5 B4:3 -:1 A4:1 F#4:.5 D4:2.5 E4:3 -:1 G4:1.5 A4:.5 C5:2 A4:1 F#4:1 D4:2 E4:4 -:1 B4:1 D5:1 B4:1 A4:3 F#4:1 G4:1.5 F#4:.5 E4:2 E4:3 -:1 C5:1.5 B4:.5 A4:2 G4:1 E4:1 C4:2 D4:2 F#4:2 E4:4', 0, .12, .1); b.fine('bracciamare_sera', .42, 2.8)
def schiena():  # pietra nera e vento
    b = Brano(63, 16, 4); giro = 'Dm Am Bb F Gm Dm A A Dm Am Bb F Gm Bb A Dm'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; d = 4 * b.q
        for x in n[:3]: b.metti(archi(hz(x), d), q, .06, rng.uniform(-.5, .5))
        g = filtra(rng.normal(0, 1, int(d * SR)), 150, 900) * np.sin(np.linspace(0, np.pi, int(d * SR))) ** 2; b.metti(g, q, .07 if i % 2 else .03, .5 if i % 4 > 1 else -.5)
        b.metti(tamburo(50, .8), q, .2)
        for j, k in ((1, 2), (2, 3), (3, 1)): b.metti(corda(hz(n[k]), 1.8, .8), q + j, .08, .3)
    b.melodia(mantice, 'D4:2 F4:1 A4:1 C5:3 A4:1 Bb4:2 A4:1 F4:1 A4:4 G4:2 Bb4:1 D5:1 A4:3 F4:1 E4:2 C#4:2 E4:4 D5:2 C5:1 A4:1 E4:3 G4:1 F4:2 D4:1 F4:1 C4:4 D4:2 G4:2 F4:1 G4:1 A4:2 E4:2 C#4:2 D4:4', 0, .1, -.1); b.fine('schiena', .45, 3.0)
def buonanotte():  # la nave che galleggia: storta, ma allegra
    b = Brano(92, 32, 3); giro = 'D A G D Bm F#m G A D A G D G A D D'.split() + 'Bm G D A Bm G Em A G A F#m Bm Em A7 D D'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2.2 * b.q), q, .25)
        for k in (1, 2):
            for x in n[1:]: b.metti(mantice(hz(x), .5 * b.q), q + k, .045 if k == 1 else .035, -.3)
        for j, k in enumerate([1, 2, 3, 2, 3, 1]): b.metti(corda(hz(n[k]) * 2, .8), q + j * .5 + (.05 if j % 2 else 0), .055, .35)
        if i % 4 == 3: b.metti(tamburo(120, .12), q + 2.25, .16)
        b.metti(tamburo(64, .3), q, .12)
    A = 'F#4:1.5 G4:.5 A4:1 C#5:2 A4:1 B4:1.5 A4:.5 G4:1 F#4:3 D5:1.5 C#5:.5 B4:1 A4:1 F#4:1 C#4:1 D4:1 G4:1 B4:1 A4:3 F#4:1.5 G4:.5 A4:1 E5:2 C#5:1 D5:1.5 B4:.5 G4:1 F#4:3 G4:1 B4:1 D5:1 C#5:1 B4:1 A4:1 D5:3 -:3 '
    B_ = 'D5:2 C#5:1 B4:2 G4:1 A4:1 F#4:1 D4:1 E4:3 D5:2 C#5:1 B4:1 D5:1 G5:1 F#5:1 E5:1 B4:1 C#5:3 D5:1 B4:1 G4:1 E5:1 C#5:1 A4:1 C#5:1 A4:1 F#4:1 B4:3 G4:1 B4:1 E5:1 D5:1 C#5:1 E5:1 D5:3 -:3 '
    b.melodia(mantice, A, 0, .15, .1); b.melodia(flauto, B_, 48, .13, .05); b.melodia(archi, B_, 48, .06, -.25); b.fine('buonanotte')
def leggenda():  # introduzione: il tema del primo Suikofantasy, ricordato da lontano
    b = Brano(76, 16, 4); giro = 'Am F C G Am Dm G E Am F G Em F G A A'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; d = 4 * b.q
        for x in n: b.metti(archi(hz(x), d * 1.05), q, .05, rng.uniform(-.4, .4))
        for j, k in enumerate([0, 1, 2, 3, 2, 1, 2, 1]): b.metti(corda(hz(n[k]) * 2, 1.6), q + j * .5, .06 if j else .09, -.3 + j * .08)
        if i % 8 == 0: b.metti(campana(220, 5), q, .12)
    A = 'E5:2 D5:.5 C5:1.5 A4:3 C5:1 G5:2 E5:2 D5:3 B4:1 E5:2 F5:.5 E5:1.5 D5:1.5 C5:.5 B4:1 A4:1 B4:4 G#4:4 '
    B_ = 'A5:2 G5:1 F5:1 A5:2 F5:2 D5:2 G5:2 E5:1.5 G5:.5 B5:2 C6:1.5 B5:.5 A5:1 G5:1 B5:1.5 A5:.5 G5:1 D5:1 E5:4 C#5:2 E5:2 '
    b.melodia(celesta, A, 0, .15, .1); b.melodia(flauto, A, 0, .06, -.1); b.melodia(archi, B_, 32, .13, .1); b.melodia(celesta, B_, 32, .08, .3); b.fine('leggenda', .4, 3.0)
def _ponteluce(b, giro, A, chitarra):  # il paese sull'acqua: la stessa melodia, di sera piano e di giorno con il passo
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for x in n[1:]: b.metti(archi(hz(x), 4 * b.q), q, .035, .25)
        for j, k in enumerate([0, 2, 3, 1, 2, 3, 1, 2]): b.metti(corda(hz(n[k]), 2.0, chitarra), q + j * .5, .17 if j == 0 else .09, -.35 + .08 * j)
    b.melodia(flauto, A, 0, .12, .1)
PL = 'G4:1.5 A4:.5 B4:1 D5:1 C#5:2 A4:2 B4:1.5 A4:.5 F#4:2 G4:3 -:1 E4:1 G4:1 B4:1.5 A4:.5 F#4:2 D4:2 G4:1.5 F#4:.5 E4:1 G4:1 A4:3 -:1 B4:1.5 D5:.5 E5:2 D5:1.5 C#5:.5 A4:2 B4:1 G4:1 D5:1.5 B4:.5 A4:3 F#4:1 G4:1.5 A4:.5 B4:2 E4:2 F#4:2 D4:4 -:4'
PG = 'G D Bm G Em D Em A G D G D Em A D D'.split()
def ponteluce():
    b = Brano(63, 16, 4); _ponteluce(b, PG, PL, .8); b.fine('ponteluce', .45, 3.0)
def ponteluce_giorno():
    b = Brano(92, 16, 4); _ponteluce(b, PG, PL, 1.1)
    for i, a in enumerate(PG):
        r = hz(AC[a].split()[0]) / (1 if AC[a].split()[0][-1] == '2' else 2)
        for j in (0, 1.5, 2): b.metti(basso(r, .9 * b.q), i * 4 + j, .2)
        for j in (1, 3): b.metti(tamburo(110, .12), i * 4 + j, .1, .2)
        for j in range(8): b.metti(maraca(), i * 4 + j * .5, .035 if j % 2 else .02, .45)
    b.melodia(mantice, PL, 0, .06, -.2); b.fine('ponteluce_giorno', .3, 2.0)
def casa():  # una scatola musicale che ha dormito undici anni
    b = Brano(72, 16, 3); giro = 'D A Bm G D Em A A D A Bm G D A D D'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3
        for j, k in enumerate((1, 2, 3)): b.metti(celesta(hz(n[k]) * 2, 1), q + j, .05, -.3 + j * .3)
        for x in n[1:]: b.metti(archi(hz(x), 3 * b.q), q, .03, .2)
        b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2.6 * b.q), q, .1)
    b.melodia(celesta, 'F#5:1.5 E5:.5 D5:1 C#5:2 A4:1 B4:1.5 C#5:.5 D5:1 B4:3 A4:1 D5:1 F#5:1 G5:2 E5:1 C#5:3 -:3 F#5:1.5 E5:.5 D5:1 C#5:1 E5:1 A5:1 F#5:1.5 E5:.5 D5:1 B4:3 A4:1 F#5:1 D5:1 E5:1.5 D5:.5 C#5:1 D5:3 -:3', 0, .16, .1); b.fine('casa', .45, 2.8)
def locanda():  # si ride sottovoce
    b = Brano(100, 32, 3); giro = 'G G C G Em Am D D G G C G Am D G G'.split() + 'Em Bm C G Am Em D D Em Bm C G Am D G G'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2 * b.q), q, .22)
        for k in (1, 2):
            for j, x in enumerate(n[1:]): b.metti(corda(hz(x), .9, .9), q + k + j * .02, .1 if k == 1 else .07, -.35)
        b.metti(tamburo(90, .15), q, .09)
        if i % 2: b.metti(maraca(), q + 2.5, .04, .4)
        if i >= 16:
            for x in n[1:3]: b.metti(mantice(hz(x), 2.7 * b.q), q, .03, .3)
    A = 'B4:1 D5:1 B4:1 G4:1.5 A4:.5 B4:1 C5:1 B4:1 A4:1 G4:3 E4:1 G4:1 B4:1 A4:1.5 B4:.5 C5:1 A4:1 F#4:1 A4:1 D4:3 B4:1 D5:1 B4:1 G5:1.5 F#5:.5 E5:1 E5:1 C5:1 E5:1 D5:3 C5:1 B4:1 A4:1 F#4:1 A4:1 C5:1 B4:1 A4:1 F#4:1 G4:3 '
    B_ = 'E5:2 D5:1 B4:2 F#4:1 G4:1 C5:1 E5:1 D5:3 C5:2 A4:1 B4:1.5 A4:.5 G4:1 F#4:1 A4:1 D5:1 A4:3 G5:2 E5:1 D5:1 B4:1 F#4:1 G4:1 C5:1 E5:1 D5:2 B4:1 C5:1 B4:1 A4:1 F#4:1.5 G4:.5 A4:1 G4:3 -:3 '
    b.melodia(mantice, A, 0, .11, .1); b.melodia(flauto, B_, 48, .13, .05); b.fine('locanda', .28, 1.8)
def officina():  # ingranaggi esatti, e una ninna nanna che non arriva mai in fondo
    b = Brano(84, 16, 4); giro = 'Dm Dm Bb Bb Gm Gm A A Dm Dm F C Bb Gm Asus A'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for x in n[:3]: b.metti(archi(hz(x), 4 * b.q), q, .045, rng.uniform(-.4, .4))
        for j in range(16): b.metti(maraca(.04), q + j * .25, .05 if j % 4 == 0 else .018, -.5 if j % 2 else .5)
        for j in (0, 2.5): b.metti(tamburo(52, .5), q + j, .2)
        b.metti(rullante(.08), q + 2, .06, .3)
        for j, k in enumerate([1, 3, 2, 3]): b.metti(celesta(hz(n[k]) * 2, .8), q + j + .5, .05, .35)
    b.melodia(celesta, 'A5:1 F5:1 G5:1 E5:1 F5:2 D5:2 D5:1 F5:1 Bb5:1 A5:1 F5:4 G5:1 D5:1 Bb4:1 D5:1 G5:2 F5:2 E5:4 -:4 A5:1 F5:1 G5:1 E5:1 F5:2 D5:2 C5:1 F5:1 A5:1 F5:1 G5:4 F5:1 D5:1 F5:1 Bb5:1 Bb5:2 G5:2 A5:4 -:4', 0, .12, .1); b.fine('officina', .4, 2.6)
def ponte_notte():  # trecento persone al buio, una mano sulla spalla
    b = Brano(70, 16, 4); giro = 'Em C G D Em C Am B7 Em C G D Am C D Em'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for x in n: b.metti(archi(hz(x), 4 * b.q), q, .055, rng.uniform(-.5, .5))
        for j in (0, 2): b.metti(tamburo(56, .5), q + j, .26 if j == 0 else .15)
        for j, k in enumerate([1, 2, 3, 2]):
            if i >= 4: b.metti(corda(hz(n[k]), 1.8, .85), q + j, .08, -.3)
    A = 'E4:2 G4:1 B4:1 C5:3 B4:1 G4:2 B4:2 A4:3 F#4:1 G4:2 E4:1 G4:1 C5:2 E5:2 C5:2 A4:2 B4:4 '
    B_ = 'E5:2 D5:1 B4:1 C5:3 E5:1 D5:2 B4:1 G4:1 A4:3 F#4:1 E4:1 A4:1 C5:2 E5:2 C5:1 G4:1 F#4:2 A4:2 E4:4 '
    b.melodia(archi, A, 0, .12, .1); b.melodia(flauto, B_, 32, .13, .1); b.melodia(archi, B_, 32, .09, -.2, -1); b.fine('ponte_notte', .42, 3.0)
def magazzino():  # quattrocento brande e nessuna finestra: una nota di luce che non smette mai
    b = Brano(66, 16, 4); giro = 'Bm Bm G G Em Em F#m F#m Bm G D A Em G A Bm'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; b.metti(archi(hz('F#5' if i not in (6, 7) else 'C#5'), 4 * b.q), q, .028, .5)
        for x in n[:3]: b.metti(archi(hz(x), 4 * b.q), q, .04, rng.uniform(-.4, .4))
        for j, k in enumerate([1, 3, 2, 3]): b.metti(corda(hz(n[k]), 1.6, .8), q + j, .085, -.3)
        b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 3 * b.q), q, .1)
    b.melodia(flauto, '-:8 F#4:2 D4:2 B3:3 D4:1 E4:2 G4:2 B4:3 A4:1 F#4:4 A4:2 C#5:2 B4:3 A4:1 G4:2 B4:2 A4:2 F#4:2 E4:3 C#4:1 E4:2 G4:2 B4:2 D5:2 C#5:2 A4:2 B4:4', 0, .12, .1); b.fine('magazzino', .4, 2.6)
def archivio():  # carte, timbri e un orologio troppo puntuale
    b = Brano(104, 32, 4); giro = 'Dm Dm Gm Gm A7 A7 Dm A7 Dm F Bb Gm Em A7 Dm Dm'.split() * 2
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for j in range(4): b.metti(basso(hz(n[0 if j % 2 == 0 else 1]) / (1 if n[0][-1] == '2' else 2), .6 * b.q), q + j, .16)
        for j in range(8): b.metti(maraca(.03), q + j * .5, .045 if j % 2 == 0 else .02, .4 if j % 2 else -.4)
        b.metti(rullante(.06), q + 3, .07, .2)
        if i % 4 == 3: b.metti(tamburo(110, .12), q + 3.5, .16, -.2)
        for x in n[1:]: b.metti(corda(hz(x), .5, .7), q + 1, .06, -.35); b.metti(corda(hz(x), .5, .7), q + 3, .05, -.35)
        if i >= 16:
            for x in n[1:3]: b.metti(archi(hz(x), 4 * b.q), q, .03, .3)
    A = 'D5:.5 E5:.5 F5:1 D5:1 A4:1 F4:.5 G4:.5 A4:1 F4:2 G4:.5 A4:.5 Bb4:1 G4:1 D5:1 Bb4:2 G4:2 E5:.5 F5:.5 G5:1 E5:1 C#5:1 A4:1 C#5:1 E5:2 F5:1 E5:.5 D5:.5 F5:1 A5:1 G5:1 E5:1 C#5:2 D5:.5 E5:.5 F5:1 A5:2 C6:1 A5:1 F5:2 D5:1 F5:1 Bb5:2 A5:1 G5:1 D5:2 G5:1 E5:1 B4:1 E5:1 C#5:1 E5:1 A5:2 D5:4 -:4 '
    b.melodia(celesta, A, 0, .1, .1); b.melodia(mantice, A, 64, .075, -.05); b.fine('archivio', .22, 1.6)
def citta_buia():  # il valzer di Lanterna, rallentato finche' si addormenta
    b = Brano(58, 32, 3); giro = 'D D G G A7 A7 D A7 D Bm G Em A7 A7 D D'.split() * 2
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2.6 * b.q), q, .1)
        for j in (1, 2): b.metti(corda(hz(n[j + 1]), 2.2, .7), q + j, .07, -.3)
        for x in n[1:]: b.metti(archi(hz(x), 3 * b.q), q, .032, rng.uniform(-.5, .5))
        if i % 2 == 0: b.metti(filtra(rng.normal(0, 1, int(3 * b.q * SR)), 200, 900) * np.sin(np.pi * np.linspace(0, 1, int(3 * b.q * SR))) ** 2, q, .06, rng.uniform(-.6, .6))
    b.melodia(celesta, 'F#5:2 A5:1 F#5:3 G5:2 B5:1 G5:3 E5:2 G5:1 C#5:3 D5:2 F#5:1 E5:3 F#5:2 A5:1 D6:3 B5:2 G5:1 E5:3 C#5:2 E5:1 A4:3 D5:3 -:3', 0, .1, .1); b.melodia(flauto, 'F#4:3 D4:3 G4:3 B4:3 A4:3 C#5:2 A4:1 A4:3 E4:3 F#4:3 B4:3 G4:2 B4:1 E4:3 E4:3 G4:3 F#4:3 -:3', 48, .1, .05); b.fine('citta_buia', .5, 3.2)
def mezzomare():  # tre flotte ferme: la stessa frase, prima diritta e poi allo specchio
    b = Brano(76, 24, 4); giro = 'Em Em C C Am Am B7 B7 Em G D Am C D Em Em Em C G D Am C B7 Em'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for x in n: b.metti(archi(hz(x), 4 * b.q), q, .055, rng.uniform(-.6, .6))
        for j in (0, .5, 2): b.metti(tamburo(50, .6), q + j, [.3, .12, .2][[0, .5, 2].index(j)])
        if i % 2: b.metti(rullante(.12), q + 3.5, .06, .3); b.metti(rullante(.12), q + 3.75, .08, .3)
        if i >= 8:
            for j in range(8): b.metti(corda(hz(n[[1, 2, 3, 2, 1, 3, 2, 3][j]]), .8, .9), q + j * .5, .055, -.35 if j % 2 else .35)
    F = 'E4:2 G4:1 B4:1 E5:3 D5:1 C5:2 G4:2 E4:4 A4:2 C5:1 E5:1 A5:3 G5:1 F#5:2 D#5:2 B4:4 '
    S = 'E5:2 D5:1 B4:1 G4:3 B4:1 A4:2 F#4:2 E4:3 A4:1 G4:2 C5:2 A4:2 D5:2 B4:4 E4:4 '
    b.melodia(flauto, F, 0, .13, -.2); b.melodia(mantice, S, 32, .11, .2); b.melodia(archi, F, 64, .1, 0, 0); b.fine('mezzomare', .4, 2.6)
def incrocio():  # due strade: la melodia dell'altra riva a destra, quella di casa a sinistra, sugli stessi accordi
    b = Brano(80, 32, 4); giro = 'G D Bm G Em D Em A G D G D Em A D D'.split() * 2
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for x in n[1:]: b.metti(archi(hz(x), 4 * b.q), q, .03, rng.uniform(-.6, .6))
        if i >= 8: b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 3 * b.q), q, .13)
        for j, k in enumerate([0, 2, 3, 2, 1, 3, 2, 3]): b.metti(corda(hz(n[k]), 1.8, .8), q + j * .5, .08 if j == 0 else .05, -.4 if j % 2 else .4)
        if i % 4 == 0: b.metti(celesta(hz(n[3]) * 2, 2), q + 1.5, .06, .6); b.metti(celesta(hz(n[2]) * 2, 2), q + 2.5, .05, -.6)
    Q = 'D4:1.5 B3:.5 G3:2 F#4:2 E4:2 D4:1.5 E4:.5 F#4:2 D4:3 -:1 B4:2 G4:2 A4:1 F#4:1 D4:2 E4:1.5 G4:.5 B4:2 C#5:2 A4:2 G4:2 B4:1 D5:1 F#4:3 A4:1 B4:2 G4:2 A4:2 F#4:2 E4:2 G4:1 B4:1 A4:3 G4:1 F#4:2 E4:2 D4:3 -:1'
    b.melodia(flauto, PL, 0, .11, .5); b.melodia(flauto, PL, 64, .1, .5); b.melodia(mantice, Q, 64, .1, -.5); b.fine('incrocio', .4, 2.6)
def faro_rovescio():  # il valzer di Lanterna letto dal basso: scende invece di salire, e non si ferma mai del tutto
    b = Brano(72, 32, 3); giro = 'Dm Dm Gm Gm A7 A7 Dm A7 Dm Bb Gm Em A7 A7 Dm Dm'.split() * 2
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2.6 * b.q), q, .16)
        for j in (1, 2): b.metti(corda(hz(n[j + 1]), 1.6, .6), q + j, .07, -.3)
        for x in n[1:]: b.metti(archi(hz(x), 3 * b.q), q, .035, rng.uniform(-.5, .5))
        if i % 2: b.metti(tamburo(44, .8), q, .18)
        if i % 4 == 3: b.metti(campana(147, 4), q + 2, .06)
    A = 'F5:2 D5:1 F5:3 D5:2 Bb4:1 D5:3 C#5:2 A4:1 G4:3 F4:2 A4:1 C#5:3 D5:2 A4:1 Bb4:3 G4:2 Bb4:1 E4:3 A4:2 G4:1 E4:3 D4:3 -:3 '
    B_ = 'A5:2 F5:1 D5:3 Bb4:1 D5:1 G5:1 F5:3 E5:2 C#5:1 A4:3 D5:2 F5:1 E5:3 F5:1 E5:1 D5:1 D5:2 Bb4:1 Bb4:1 A4:1 G4:1 G4:2 B4:1 C#5:2 E5:1 G5:2 E5:1 D5:3 -:3 '
    b.melodia(celesta, A, 0, .13, .1); b.melodia(flauto, A, 0, .05, -.2); b.melodia(archi, B_, 48, .12, -.1); b.melodia(celesta, B_, 48, .05, .4); b.fine('faro_rovescio', .5, 3.4)
def nodo():  # sotto a tutto: due note lontane, una bassa e una alta, che ogni tanto si trovano
    b = Brano(58, 20, 4); giro = 'D D Bm Bm G G A A Em Em Bm Bm G A D D G A D D'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4
        for x in n: b.metti(archi(hz(x), 4.4 * b.q), q, .05, rng.uniform(-.7, .7))
        b.metti(filtra(rng.normal(0, 1, int(4 * b.q * SR)), 150, 700) * np.sin(np.pi * np.linspace(0, 1, int(4 * b.q * SR))) ** 2, q, .07, .6 if i % 2 else -.6)
        for j, k in enumerate((3, 2, 1)): b.metti(celesta(hz(n[k]) * 2, 2), q + 1 + j, .035, -.5 + .5 * j)
    F = 'A4:3 -:1 D5:3 -:1 F#4:3 -:1 B4:3 -:1 G4:2 D5:2 B4:3 -:1 A4:2 E5:2 C#5:3 -:1 '
    b.melodia(flauto, F, 0, .13, -.4); b.melodia(celesta, 'G5:1.5 F#5:.5 E5:2 B4:3 -:1 F#5:1.5 E5:.5 D5:2 B4:3 -:1 B4:1 D5:1 G5:2 E5:1 C#5:1 A5:2 F#5:4 -:4 D5:2 B4:2 C#5:2 E5:2 D5:4 -:4', 32, .11, .3); b.fine('nodo', .6, 4.0)
def nodo_finale():  # la scatola musicale e la canzone del villaggio, finalmente insieme
    b = Brano(84, 32, 3); giro = 'D A Bm G D Em A A D A Bm G D A D D'.split() + 'G A F#m Bm G D Em A G A F#m Bm Em A7 D D'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2.6 * b.q), q, .12 if i < 8 else .2)
        for x in n[1:]: b.metti(archi(hz(x), 3 * b.q), q, .035 if i < 16 else .055, rng.uniform(-.5, .5))
        for j, k in enumerate([0, 2, 3, 1, 3, 2]): b.metti(corda(hz(n[k]) * 2, 1.4), q + j * .5, .05 if i < 8 else .07, -.4 + .16 * j)
        if i >= 16: b.metti(tamburo(60, .4), q, .16)
        if i % 8 == 0: b.metti(campana(147, 5), q, .1)
    A = 'F#5:1.5 E5:.5 D5:1 C#5:2 A4:1 B4:1.5 C#5:.5 D5:1 B4:3 A4:1 D5:1 F#5:1 G5:2 E5:1 C#5:3 -:3 F#5:1.5 E5:.5 D5:1 C#5:1 E5:1 A5:1 F#5:1.5 E5:.5 D5:1 B4:3 A4:1 F#5:1 D5:1 E5:1.5 D5:.5 C#5:1 D5:3 -:3 '
    B_ = 'D5:2 B4:1 C#5:1.5 D5:.5 E5:1 C#5:1 A4:1 F#4:1 B4:3 D5:1 B4:1 G4:1 A4:1.5 B4:.5 A4:1 G4:1 F#4:1 G4:1 A4:3 D5:2 E5:1 E5:1 D5:.5 C#5:.5 B4:1 A4:1 C#5:1 F#5:1 D5:2 B4:1 G4:1 B4:1 E5:1 C#5:1.5 B4:.5 C#5:1 D5:3 -:3 '
    C_ = 'B4:3 E4:2 A4:1 A4:3 D5:2 B4:1 G4:3 F#4:3 E4:2 G4:1 C#5:3 B4:2 G4:1 A4:3 F#4:2 A4:1 F#4:3 G4:3 A4:2 G4:1 F#4:3 -:3 '
    b.melodia(celesta, A, 0, .13, .1); b.melodia(flauto, A, 0, .07, -.1); b.melodia(archi, B_, 48, .13, -.15); b.melodia(mantice, B_, 48, .09, .2); b.melodia(celesta, C_, 48, .08, .4, 1); b.fine('nodo_finale', .42, 3.0)
def telaio():  # la ninna nanna dell'officina, cucita di corsa sopra una battaglia
    b = Brano(168, 32, 4); giro = 'Dm Dm Bb Bb Gm Gm A A Dm Dm F C Bb Gm Asus A'.split() + 'Gm Gm Dm Dm Bb C F A Gm C F Bb Gm A Dm A'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; r = hz(n[0]) / (1 if n[0][-1] == '2' else 2)
        for j in range(8): b.metti(basso(r * (2 if j in (3, 6) else 1), .4 * b.q), q + j * .5, .27 if j % 3 == 0 else .16)
        for j in range(16): b.metti(maraca(.035), q + j * .25, .07 if j % 4 == 0 else .025, -.5 if j % 2 else .5)
        for x in n[1:]:
            b.metti(archi(hz(x) * 2, 4 * b.q), q, .035, .3)
            for j in (.5, 2, 3.5): b.metti(mantice(hz(x), .4 * b.q), q + j, .045, -.35)
        for j in (0, 1.5, 3): b.metti(tamburo(54, .4), q + j, .42)
        for j in (1, 3) if i % 4 != 3 else (1, 2, 2.5, 3, 3.25, 3.5, 3.75): b.metti(rullante(), q + j, .14, .1)
        if i % 8 == 0: b.metti(campana(147, 4), q, .13)
    N = 'A5:1 F5:1 G5:1 E5:1 F5:2 D5:2 D5:1 F5:1 Bb5:1 A5:1 F5:4 G5:1 D5:1 Bb4:1 D5:1 G5:2 F5:2 E5:4 -:4 A5:1 F5:1 G5:1 E5:1 F5:2 D5:2 C5:1 F5:1 A5:1 F5:1 G5:4 F5:1 D5:1 F5:1 Bb5:1 Bb5:2 G5:2 A5:4 -:4 '
    B_ = 'Bb4:1.5 D5:.5 G5:2 F5:1 D5:1 Bb4:2 A4:1.5 D5:.5 F5:2 E5:1 D5:1 A4:2 D5:1.5 F5:.5 Bb5:2 G5:2 E5:2 C5:1 F5:1 A5:2 G5:1 E5:1 C#5:2 D5:1.5 Bb4:.5 G4:2 E5:2 C5:2 A5:1.5 G5:.5 F5:2 D5:2 F5:2 G5:1 F5:1 D5:2 E5:2 C#5:2 D5:4 E5:2 C#5:2 '
    b.melodia(celesta, N, 0, .16, .3); b.melodia(mantice, N, 0, .1, -.1, -1); b.melodia(archi, B_, 64, .14, -.2); b.melodia(mantice, B_, 64, .1, .1); b.melodia(celesta, B_, 64, .06, .4, 1); b.fine('telaio', .2, 1.4, .82)
def primavera():  # Santa Chiglia sei mesi dopo: la canzone di casa, con piu' gente che la suona
    b = Brano(116, 32, 3); giro = 'D G D A Bm G Em A D G D F#m G D A7 D'.split() + 'G A F#m Bm G D Em A G A F#m Bm Em A7 D D'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 3; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 2.2 * b.q), q, .28)
        for k in (1, 2):
            for j, x in enumerate(n[1:]): b.metti(corda(hz(x), 1.2), q + k + j * .015, .13, -.35); b.metti(mantice(hz(x), .45 * b.q), q + k, .03, .35)
        for j in (0, .5, 1, 1.5, 2, 2.5): b.metti(maraca(), q + j, .05 if j % 1 == 0 else .025, .5)
        b.metti(tamburo(62, .3), q, .2); b.metti(tamburo(120, .12), q + 2, .12)
        if i >= 16: b.metti(celesta(hz(n[3]) * 2, 1), q + 1.5, .05, .6)
    A = 'A4:1.5 B4:.5 A4:1 G4:2 B4:1 A4:1.5 F#4:.5 D4:1 E4:3 D4:1 F#4:1 B4:1 A4:1.5 G4:.5 D4:1 G4:1 F#4:1 E4:1 E4:3 A4:1.5 B4:.5 A4:1 G4:1 B4:1 D5:1 C#5:1.5 B4:.5 A4:1 C#5:1 A4:1 F#4:1 B4:1.5 A4:.5 G4:1 F#4:2 D4:1 E4:1 G4:.5 F#4:.5 E4:1 D4:3 '
    T = 'F#5:3 D5:3 F#5:2 A5:1 C#5:3 D5:2 F#5:1 B5:3 G5:2 B4:1 C#5:3 D5:3 B4:2 D5:1 F#5:3 A5:2 F#5:1 G5:3 A5:2 F#5:1 C#5:3 F#5:3 '
    B_ = 'D5:2 B4:1 C#5:1.5 D5:.5 E5:1 C#5:1 A4:1 F#4:1 B4:3 D5:1 B4:1 G4:1 A4:1.5 B4:.5 A4:1 G4:1 F#4:1 G4:1 A4:3 D5:2 E5:1 E5:1 D5:.5 C#5:.5 B4:1 A4:1 C#5:1 F#5:1 D5:2 B4:1 G4:1 B4:1 E5:1 C#5:1.5 B4:.5 C#5:1 D5:3 -:3 '
    b.melodia(mantice, A, 0, .14, -.2); b.melodia(flauto, T, 0, .08, .4); b.melodia(flauto, B_, 48, .14, .2); b.melodia(mantice, B_, 48, .09, -.3); b.melodia(corda, B_, 48, .07, .5, 1); b.fine('primavera', .25, 1.8)
def guscio():  # la strada di Iride: un battito sotto i piedi, e sopra una melodia che cammina
    b = Brano(92, 32, 4); giro = 'Dm C Bb F Gm Dm Bb A Dm C Bb F Gm A Dm Dm F C Gm Dm Bb F Gm A F C Gm Dm Bb A Dm Dm'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; b.metti(basso(hz(n[0]) / (1 if n[0][-1] == '2' else 2), 3 * b.q), q, .2)
        b.metti(tamburo(58, .6), q, .34); b.metti(tamburo(66, .4), q + .75, .16); b.metti(tamburo(58, .5), q + 2.5, .24)
        for x in n[1:]: b.metti(archi(hz(x), 4 * b.q), q, .035 if i < 16 else .05, rng.uniform(-.5, .5))
        for j, k in enumerate([0, 2, 1, 3, 2, 3, 1, 2]): b.metti(corda(hz(n[k]), 1.6, .8), q + j * .5, .1 if j % 4 == 0 else .065, -.4 + .1 * j)
        if i % 2: b.metti(celesta(hz(n[3]) * 2, 2), q + 3, .05, .6)
        if i >= 16:
            for j in (1, 3): b.metti(maraca(), q + j, .05, .4)
    A = 'D4:1 A4:2 G4:.5 F4:.5 E4:1 G4:3 F4:1 D5:2 C5:1 A4:4 Bb4:1 A4:.5 G4:.5 D4:2 F4:1 E4:1 D4:2 D4:1 F4:1 Bb4:1 D5:1 C#5:3 -:1 D4:1 A4:2 G4:.5 F4:.5 E4:1 G4:3 F4:1 D5:2 C5:1 A4:4 Bb4:1 D5:1 G5:1 F5:1 E5:2 C#5:2 D5:3 A4:1 D5:2 -:2 '
    B_ = 'C5:1 F5:2 E5:.5 D5:.5 E5:1 C5:1 G4:2 Bb4:1 D5:2 C5:.5 Bb4:.5 A4:3 D5:1 F5:1.5 E5:.5 D5:2 C5:1 A4:1 C5:2 Bb4:1 A4:1 G4:1 Bb4:1 A4:3 -:1 C5:1 F5:2 G5:1 G5:1.5 F5:.5 E5:2 D5:1 G5:2 F5:1 F5:1.5 E5:.5 D5:2 D5:1 Bb4:1 F4:1 Bb4:1 C#5:2 E5:2 D5:4 -:4 '
    b.melodia(flauto, A, 0, .15, .1); b.melodia(mantice, B_, 64, .12, -.15); b.melodia(flauto, B_, 64, .11, .25); b.melodia(celesta, B_, 64, .05, .5, 1); b.fine('guscio', .32, 2.4)
def portoalto():  # la piazza di mattina presto anche di pomeriggio: pizzicati, flauto e zoccoli sui ciottoli
    b = Brano(126, 32, 4); giro = 'D A Bm F#m G D Em A D A Bm F#m G A D D G A F#m Bm G D Em A G A F#m Bm Em A7 D D'.split()
    for i, a in enumerate(giro):
        n = AC[a].split(); q = i * 4; r = hz(n[0]) / (1 if n[0][-1] == '2' else 2)
        for j, k in ((0, 1), (2, 1.5)): b.metti(basso(r * k, 1.2 * b.q), q + j, .26)
        for j in (1, 3):
            for k, x in enumerate(n[1:]): b.metti(corda(hz(x), .7, 1.1), q + j + k * .012, .12, -.35)
        for j, k in enumerate([1, 2, 3, 2]): b.metti(corda(hz(n[k]) * 2, .6), q + j + .5, .05, .45)
        for j in (0, 1, 1.5, 2, 3, 3.5): b.metti(maraca(.05), q + j, .05 if j % 2 else .03, .5)
        b.metti(tamburo(70, .25), q, .2); b.metti(tamburo(130, .1), q + 2, .13)
        if i >= 16:
            for x in n[1:]: b.metti(mantice(hz(x), 3.6 * b.q), q, .025, .35)
    A = 'F#5:1 A5:.5 F#5:.5 D5:1 E5:1 E5:1.5 C#5:.5 A4:2 D5:1 F#5:.5 D5:.5 B4:1 C#5:1 C#5:1.5 B4:.5 A4:2 '
    A1 = A + 'B4:1 D5:.5 B4:.5 G4:1 A4:1 A4:1.5 D5:.5 F#5:2 G5:1 F#5:1 E5:1 D5:1 E5:3 -:1 '
    A2 = A + 'B4:1 D5:1 G5:1 F#5:1 E5:1 C#5:1 A4:1 C#5:1 D5:1.5 E5:.5 D5:2 D5:2 -:2 '
    B_ = 'G5:1.5 F#5:.5 D5:2 E5:1.5 F#5:.5 E5:1 C#5:1 A5:1.5 F#5:.5 C#5:2 D5:1 F#5:1 B5:2 B5:1 A5:.5 G5:.5 D5:2 F#5:1 E5:.5 D5:.5 A4:2 G4:1 B4:1 E5:1 G5:1 E5:3 -:1 G5:1.5 F#5:.5 D5:2 E5:1.5 F#5:.5 A5:2 A5:1 F#5:1 C#5:1 F#5:1 D5:3 C#5:1 B4:1 E5:1 G5:1 F#5:1 E5:1 G5:.5 E5:.5 C#5:1 E5:1 D5:3 A4:1 D5:2 -:2 '
    b.melodia(flauto, A1 + A2, 0, .14, .1); b.melodia(mantice, A2, 32, .07, -.3, -1); b.melodia(mantice, B_, 64, .12, -.15); b.melodia(flauto, B_, 64, .09, .3); b.melodia(celesta, B_, 64, .045, .5, 1); b.fine('portoalto', .24, 1.6)
def corno(f, d):  # corno di mare: parte un po' sotto la nota e ci arriva
    t = t_(d); p = 2 * np.pi * np.cumsum(f * (1 - .06 * np.exp(-t * 14)) * (1 + .004 * np.sin(2 * np.pi * 5 * t))) / SR
    return sum(np.sin(p * k) * g for k, g in ((1, 1), (2, .75), (3, .55), (4, .32), (5, .2), (6, .1))) * np.minimum(1, t / .06) * np.minimum(1, (d - t) / .16)
def norm(x, v=.8): return x / np.abs(x).max() * v
def soffio(d, a, b, e): t = t_(d); return filtra(rng.normal(0, 1, len(t)), a, b) * e(t)
def somma(*L):
    n = max(int(q * SR) + len(o) for o, q, g in L); x = np.zeros(n)
    for o, q, g in L: i = int(q * SR); x[i:i + len(o)] += o * g
    return x
def campana(f, d):
    t = t_(d); return sum(g * np.sin(2 * np.pi * f * r * t + r) * np.exp(-t * k / d * 5) for r, g, k in ((.5, .6, .6), (1, 1, 1), (1.19, .7, 1.3), (1.5, .5, 1.6), (2, .8, 1.5), (2.74, .4, 2.6), (3.76, .25, 4), (5.2, .15, 7)))
def scia(f0, f1, d): t = t_(d); return np.sin(2 * np.pi * np.cumsum(np.linspace(f0, f1, len(t))) / SR) * np.linspace(1, 0, len(t)) ** 1.5
EX = lambda k: (lambda t: np.exp(-t * k))
def arco(d): return lambda t: np.sin(np.pi * np.clip(t / d, 0, 1)) ** 1.5
FX = {
 'tocco': lambda: norm(somma((corda(hz('A5'), .2)[:9000] * np.linspace(1, 0, 9000), 0, 1)), .4), 'pagina': lambda: norm(soffio(.13, 1800, 7000, arco(.13)), .4), 'mira': lambda: norm(celesta(hz('E6'), 1)[:14000] * np.linspace(1, 0, 14000), .35),
 'premio': lambda: norm(somma(*[(celesta(hz(n), 1), i * .09, 1) for i, n in enumerate('D5 F#5 A5 D6'.split())]), .6), 'passo': lambda: norm(soffio(.09, 250, 2200, EX(45)), .5), 'acqua': lambda: norm(somma((soffio(.25, 500, 4000, arco(.25)), 0, 1), (scia(500, 900, .09), .05, .3)), .5),
 'arpione': lambda: norm(somma((soffio(.28, 900, 6000, arco(.28)), 0, 1), (scia(1500, 400, .2), 0, .25), (soffio(.1, 1500, 5000, EX(40)), .2, 1.4)), .75), 'tira': lambda: norm(somma(*[(soffio(.07, 300 + 90 * i, 1800 + 160 * i, EX(40)), i * .07, 1) for i in range(6)]), .6), 'tonfo': lambda: norm(somma((tamburo(80, .4), 0, 1), (soffio(.2, 150, 900, EX(20)), 0, .8)), .8),
 'campana': lambda: norm(campana(196, 4.5), .85), 'rotta': lambda: norm(somma((soffio(.5, 1500, 9000, EX(9)), 0, 1), *[(celesta(hz(n), 1), .02 + i * .035, .6) for i, n in enumerate('B6 F6 G#6 D6 A5'.split())], (tamburo(60, .5), 0, 1.4)), .85), 'ko': lambda: norm(somma((scia(420, 70, .5), 0, .5), (tamburo(55, .5), .25, 1)), .7),
 'cura': lambda: norm(somma(*[(celesta(hz(n), 1), i * .07, 1) for i, n in enumerate('G5 B5 D6 G6 B6'.split())]), .5), 'onda': lambda: norm(soffio(1.8, 180, 2400, arco(1.8)), .7), 'schianto': lambda: norm(somma((tamburo(48, .7), 0, 1.6), (soffio(.6, 120, 2600, EX(8)), 0, 1)), .9),
 'fulmine': lambda: norm(somma((soffio(.1, 2500, 12000, EX(20)), 0, 1.4), (soffio(1.1, 80, 1800, EX(4)), .05, 1.4), (tamburo(45, .6), .05, 1)), .9), 'fuoco': lambda: norm(somma((soffio(.8, 200, 2600, arco(.8)), 0, 1), *[(soffio(.03, 2000, 9000, EX(90)), rng.uniform(.1, .7), .5) for _ in range(14)]), .75), 'gesso': lambda: norm(somma(*[(soffio(.11, 2600, 7500, arco(.11)), i * .12, 1) for i in range(3)]), .45),
 'luce': lambda: norm(somma(*[(archi(hz(n), .7), i * .04, 1) for i, n in enumerate('D5 A5 D6 F#6'.split())]), .5), 'colpo': lambda: norm(somma((soffio(.14, 400, 5000, EX(32)), 0, 1), (tamburo(95, .22), 0, 1.2)), .8), 'ferita': lambda: norm(somma((tamburo(70, .3), 0, 1.3), (soffio(.2, 250, 1800, EX(20)), 0, 1)), .8),
 'corno': lambda: norm(somma((corno(hz('D3'), .22), 0, .9), (corno(hz('A3'), .75), .2, 1), (soffio(.2, 300, 1600, arco(.2)), 0, .2)), .7),
 'tamburo': lambda: norm(somma((tamburo(84, .6), 0, 1.4), (soffio(.05, 900, 4000, EX(60)), 0, .5), (scia(170, 120, .35), 0, .35)), .85),
 'vittoria': lambda: norm(somma(*[(mantice(hz(n), d), q, 1) for n, q, d in (('D4', 0, .18), ('F#4', .2, .18), ('A4', .4, .18), ('D5', .6, .55), ('B4', 1.2, .18), ('D5', 1.4, 1.4), ('A4', 1.4, 1.4), ('F#4', 1.4, 1.4))], (tamburo(), 0, .8), (tamburo(), .6, .8), (tamburo(), 1.4, 1)), .75),
}
if __name__ == '__main__':
    M = dict(villaggio=villaggio, notte=notte, fondale=fondale, battaglia=battaglia, silenzio=silenzio, lanterna=lanterna, capo=capo, bracciamare=bracciamare, bracciamare_sera=bracciamare_sera, schiena=schiena, buonanotte=buonanotte, leggenda=leggenda,
             ponteluce=ponteluce, ponteluce_giorno=ponteluce_giorno, casa=casa, locanda=locanda, officina=officina, ponte_notte=ponte_notte,
             magazzino=magazzino, archivio=archivio, citta_buia=citta_buia, mezzomare=mezzomare,
             incrocio=incrocio, faro_rovescio=faro_rovescio, nodo=nodo, nodo_finale=nodo_finale, telaio=telaio, primavera=primavera, guscio=guscio, portoalto=portoalto)
    for n in sys.argv[1:] or [*M, *FX]: M[n]() if n in M else salva(n, FX[n]())
