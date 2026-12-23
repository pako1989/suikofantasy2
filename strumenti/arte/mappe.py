"""Mappe dei luoghi per il Diario: la ripresa dall'alto diventa un disegno a china e acquerello su pergamena.
Uso: python3 strumenti/arte/mappe.py cartella_foto
Le foto si fanno con test/foto.gd, una per luogo, a 1188x540, con le misure scritte in ui/mappe.gd:
  godot --path . --resolution 1188x540 res://test/foto.tscn -- luogo=santa_chiglia dopo=40 mappa=38,0.3,1.8 file=cartella/santa_chiglia.png
"""
import sys, glob, os
import numpy as np
from PIL import Image, ImageFilter

CARTA = np.array([239, 222, 184], np.float32)
CHINA = np.array([74, 54, 38], np.float32)
os.makedirs("arte/mappe", exist_ok=True)
caso = np.random.default_rng(7)

def rumore(w, h, passo):
    r = Image.fromarray(caso.integers(0, 256, (h // passo + 2, w // passo + 2), dtype=np.uint8))
    return np.asarray(r.resize((w, h), Image.BICUBIC), np.float32) / 255

for f in sorted(glob.glob(sys.argv[1] + "/*.png")):
    im = Image.open(f).convert("RGB")
    w, h = im.size
    a = np.asarray(im.filter(ImageFilter.MedianFilter(3)), np.float32)
    grigio = a @ np.array([0.3, 0.59, 0.11], np.float32)
    # le scene di notte vengono schiarite, così sulla carta si leggono come le altre
    basso, alto = np.percentile(grigio, [2, 97])
    k = np.clip((grigio - basso) / max(alto - basso, 1), 0, 1)
    k = k ** (np.log(0.56) / np.log(np.clip(k.mean(), 0.05, 0.95)))
    tinta = a / np.maximum(grigio[..., None], 12)
    tinta = 1 + (np.clip(tinta, 0.4, 1.8) - 1) * 0.72
    col = CHINA + (CARTA * 1.04 - CHINA) * (0.16 + 0.84 * k[..., None])
    col = col * tinta
    # contorni a china
    g = np.asarray(Image.fromarray((k * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.1)), np.float32)
    dy, dx = np.gradient(g)
    riga = np.clip((np.hypot(dx, dy) - 9) / 22, 0, 1)[..., None] * 0.6
    col = col * (1 - riga) + CHINA * riga
    # grana della carta, macchie e bordo sfumato e irregolare
    col *= (0.93 + 0.1 * rumore(w, h, 3) + 0.08 * (rumore(w, h, 90) - 0.5))[..., None]
    y, x = np.mgrid[0:h, 0:w]
    bordo = np.minimum(np.minimum(x, w - 1 - x), np.minimum(y, h - 1 - y)) + 26 * (rumore(w, h, 34) - 0.5)
    m = np.clip((bordo - 8) / 34, 0, 1)[..., None]
    col = CARTA * (0.94 + 0.06 * m) * (1 - m) + col * m
    nome = "arte/mappe/" + os.path.basename(f)[:-4] + ".webp"
    Image.fromarray(np.clip(col, 0, 255).astype(np.uint8)).save(nome, quality=86)
    print(nome, os.path.getsize(nome) // 1024, "KB")
