"""Ícone do Lumeeiro: as fotos do besouro (testes/icone_palco.tscn) viram os arquivos do jogo e do site. Precisa de Pillow e numpy.
Uso: python ferramentas/icone.py [PASTA_DAS_FOTOS] [PASTA_ASSETS_DO_SITE]
As fotos: grande e rosto (o ícone, e o recorte para 64 px ou menos); c/d e e/f (aceso e apagado, no fundo preto e no branco, para o besouro recortado do site).
Com a pasta das fotos, guarda as mestras em ferramentas/icone; sem ela, refaz a partir das mestras."""
import os, shutil, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
raiz = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); mestra = os.path.join(raiz, "ferramentas", "icone"); jogo = os.path.join(raiz, "assets")
fotos = sys.argv[1] if len(sys.argv) > 1 else ""; site = sys.argv[2] if len(sys.argv) > 2 else ""

def recorta(preto, branco):
    """O que muda entre o fundo preto e o branco é o que se vê através dele."""
    p = np.asarray(Image.open(preto).convert("RGB")).astype(np.float32) / 255; b = np.asarray(Image.open(branco).convert("RGB")).astype(np.float32) / 255
    h, l = p.shape[:2]; y, x = np.mgrid[0:h, 0:l] / float(h) - 0.5; vazio = (p.max(2) < 0.02) & (np.abs(b - b.mean(2, keepdims=True)).max(2) < 0.03)
    base = np.stack([np.ones_like(x), x, y, x * x, y * y, x * y, (x * x + y * y) ** 2], -1); fundo = np.zeros_like(b)
    for c in range(3): fundo[..., c] = base @ np.linalg.lstsq(base[vazio][::37], b[..., c][vazio][::37], rcond=None)[0]
    alfa = np.clip(1 - ((b - p) / np.maximum(fundo, 0.05)).mean(2), 0, 1); alfa = np.clip((alfa - 0.10) / 0.80, 0, 1)
    m = Image.fromarray(((alfa > 0.12) * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5)); ImageDraw.floodfill(m, tuple(int(v) for v in centro(alfa)), 128) # só o besouro, sem a poeira
    alfa *= np.asarray(m) == 128; alfa *= np.clip((x + 0.5) / 0.10, 0, 1) # a asa que sai do quadro termina em névoa
    cor = np.clip(p / np.maximum(alfa, 0.25)[..., None], 0, 1)
    return Image.fromarray((np.dstack([cor, alfa]) * 255).astype(np.uint8), "RGBA")
def centro(alfa): y, x = np.nonzero(alfa > 0.95); return np.median(x), np.median(y)
def arruma(im, meio, forca):
    """Reforça a luz quente da lanterna, que é o assunto do jogo."""
    l = im.size[0]; y, x = np.mgrid[0:l, 0:l] / float(l); d = np.hypot(x - meio[0], y - meio[1]); g = np.exp(-(d / 0.24) ** 2)[..., None] * forca
    a = np.asarray(im.convert("RGB")).astype(np.float32) / 255; a = 1 - (1 - a) * (1 - g * np.array([1.0, 0.62, 0.20])); return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8))
def canto(im, r):
    m = Image.new("L", (im.size[0] * 4,) * 2); ImageDraw.Draw(m).rounded_rectangle((0, 0, m.size[0] - 1, m.size[0] - 1), int(m.size[0] * r), fill=255); im = im.convert("RGBA"); im.putalpha(m.resize(im.size, Image.LANCZOS)); return im
def tam(im, t): f = im.resize((t, t), Image.LANCZOS); return f.filter(ImageFilter.UnsharpMask(0.6, 70, 0)) if t <= 64 else f

if fotos:
    os.makedirs(mestra, exist_ok=True)
    arruma(Image.open(os.path.join(fotos, "grande.png")), (0.22, 0.88), 0.34).save(os.path.join(mestra, "grande.png"), optimize=True)
    arruma(Image.open(os.path.join(fotos, "rosto.png")), (0.06, 0.98), 0.25).save(os.path.join(mestra, "rosto.png"), optimize=True)
    pares = {n: recorta(os.path.join(fotos, a + ".png"), os.path.join(fotos, b + ".png")) for n, a, b in (("aceso", "c", "d"), ("apagado", "e", "f"))}
    for n, im in pares.items(): im.resize((512, 512), Image.LANCZOS).save(os.path.join(mestra, "besouro_%s.png" % n), optimize=True)
g = Image.open(os.path.join(mestra, "grande.png")); r = Image.open(os.path.join(mestra, "rosto.png")); G = canto(g, 0.17); R = canto(r, 0.14); O = canto(r.crop((150, 300, 830, 980)), 0.12); o = canto(r.crop((130, 420, 590, 880)), 0.10) # O: olho e testa; o: só o olho
tam(G, 512).save(os.path.join(jogo, "icone.png"), optimize=True)
lados = [256, 128, 64, 48, 32, 24, 16]; folhas = [tam(G if t >= 128 else R if t >= 48 else O if t >= 32 else o, t) for t in lados]
folhas[0].save(os.path.join(jogo, "icone.ico"), sizes=[(t, t) for t in lados], append_images=folhas[1:])
if site:
    tam(g, 180).save(os.path.join(site, "lm-heroi-180.png"), optimize=True); tam(r, 192).save(os.path.join(site, "lm-heroi-192.webp"), quality=90, method=6); tam(R, 64).save(os.path.join(site, "lm-heroi-64.png"), optimize=True)
    for n in ("aceso", "apagado"): Image.open(os.path.join(mestra, "besouro_%s.png" % n)).resize((400, 400), Image.LANCZOS).save(os.path.join(site, "lm-heroi-%s.webp" % n), quality=88, method=6)
print("pronto")
