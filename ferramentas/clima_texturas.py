"""Texturas da fotografia de Lumeeiro (Clima). Uso: python3 ferramentas/clima_texturas.py
clima_copa.png   2048 L     dossel: cada texel guarda o POSTO da folha mais "teimosa" que passa ali (0 = sempre fecha o céu, 255 = nunca). O corte no shader abre e fecha a copa.
clima_ruido.png  1024 RGBA  R nuvem/névoa (fbm), G copa desfocada (cobertura no corte padrão), B flocos de névoa (fbm de crista), A bokeh (buracos da copa fora de foco)
clima_urutau.png 512 L      silhueta do Urutau visto de baixo, de asas abertas
"""
import numpy as np, os
from PIL import Image, ImageDraw, ImageFilter
from scipy.ndimage import gaussian_filter, map_coordinates
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'texturas'); os.makedirs(D, exist_ok=True)
g = np.random.default_rng(41)
def fbm(n, base, oit, ganho=0.5, crista=False):
    s = np.zeros((n, n)); a = 1.0; tot = 0.0; f = base
    x = np.arange(n) / n
    for _ in range(oit):
        r = g.random((f, f)) * np.pi * 2; gx, gy = np.cos(r), np.sin(r); u = x * f; i = np.floor(u).astype(int) % f; t = u - np.floor(u); w = t * t * t * (t * (t * 6 - 15) + 10); j = (i + 1) % f
        X, Y = np.meshgrid(t, t); IX, IY = np.meshgrid(i, i); JX, JY = np.meshgrid(j, j); WX, WY = np.meshgrid(w, w)
        d = lambda a_, b_, dx, dy: gx[b_, a_] * dx + gy[b_, a_] * dy
        v = (d(IX, IY, X, Y) * (1 - WX) + d(JX, IY, X - 1, Y) * WX) * (1 - WY) + (d(IX, JY, X, Y - 1) * (1 - WX) + d(JX, JY, X - 1, Y - 1) * WX) * WY
        v = v * 1.5; s += a * ((1 - np.abs(v) * 2) if crista else v); tot += a; a *= ganho; f *= 2
    return s / tot
def norma(a, lo=1, hi=99): p, q = np.percentile(a, lo), np.percentile(a, hi); return np.clip((a - p) / (q - p), 0, 1)
# --- dossel
N = 2048; campo = norma(fbm(N, 5, 4, 0.55)); im = Image.new('L', (N, N), 255); dr = ImageDraw.Draw(im); folhas = []
def folha(cx, cy, comp, larg, ang, curva=0.12, k=9):
    t = np.linspace(0, 1, k); w = larg * np.sin(np.pi * t ** 0.8) ** 0.9; ex = (t - 0.5) * comp; ey = curva * comp * np.sin(np.pi * t)
    px = np.concatenate([ex, ex[::-1]]); py = np.concatenate([ey + w, (ey - w)[::-1]]); c, s = np.cos(ang), np.sin(ang); return np.stack([cx + px * c - py * s, cy + px * s + py * c], 1)
def poe(poly, posto): folhas.append((posto, poly))
for i in range(1500):  # ramos compostos: pinhas de folhas ao longo de um galho
    x, y = g.random(2) * N; ang = g.random() * 6.283; n = g.integers(7, 15); comp = g.uniform(110, 240); dens = campo[int(y), int(x)]
    posto = np.clip(1.0 - dens + g.normal(0, 0.09), 0.01, 0.99); cur = g.uniform(-0.6, 0.6)
    for k in range(n):
        t = k / (n - 1); a = ang + cur * t; cx = x + np.cos(ang + cur * t * 0.5) * comp * t; cy = y + np.sin(ang + cur * t * 0.5) * comp * t; l = g.uniform(44, 74) * (1.0 - 0.45 * abs(t - 0.45))
        for lado in (-1, 1): b = a + lado * g.uniform(0.85, 1.25); poe(folha(cx + np.cos(b) * l * 0.5, cy + np.sin(b) * l * 0.5, l, l * g.uniform(0.15, 0.23), b, 0.08 * lado), posto + g.normal(0, 0.02))
    p = [(x + np.cos(ang + cur * t * 0.5) * comp * t, y + np.sin(ang + cur * t * 0.5) * comp * t) for t in np.linspace(0, 1, 7)]; q = np.array(p); w = 3.0; nn = np.stack([-np.sin(ang + cur * np.linspace(0, .5, 7)), np.cos(ang + cur * np.linspace(0, .5, 7))], 1); poe(np.concatenate([q + nn * w, (q - nn * w)[::-1]]), posto - 0.05)
for i in range(26):  # galhos grossos: nunca somem
    x, y = g.random(2) * N; ang = g.random() * 6.283; w = g.uniform(7, 20); pts = [(x, y)]
    for k in range(26): ang += g.normal(0, 0.13); x += np.cos(ang) * 46; y += np.sin(ang) * 46; pts.append((x, y))
    q = np.array(pts); d = np.gradient(q, axis=0); d /= np.linalg.norm(d, axis=1, keepdims=True); nn = np.stack([-d[:, 1], d[:, 0]], 1) * np.linspace(w, w * 0.25, len(q))[:, None]; poe(np.concatenate([q + nn, (q - nn)[::-1]]), 0.0)
folhas.sort(key=lambda f: -f[0])
for posto, poly in folhas:
    v = int(np.clip(posto, 0, 0.995) * 255); lo = poly.min(0); hi = poly.max(0)
    for ox in range(int(np.floor(lo[0] / N)), int(np.floor(hi[0] / N)) + 1):
        for oy in range(int(np.floor(lo[1] / N)), int(np.floor(hi[1] / N)) + 1): dr.polygon([(px - ox * N, py - oy * N) for px, py in poly], fill=v)
im.save(f'{D}/clima_copa.png'); copa = np.asarray(im) / 255.0
for c in (0.35, 0.45, 0.55, 0.65, 0.75): print('corte', c, 'cobre', round(float((copa < c).mean()), 3))
# --- ruídos
M = 1024; fechado = (copa < 0.55).astype(float); mole = gaussian_filter(fechado, 9, mode='wrap')[::2, ::2]
vaos = gaussian_filter(1 - fechado, 5, mode='wrap')[::4, ::4]  # 512: buracos viram discos de luz
bk = np.zeros((512, 512)); yy, xx = np.mgrid[-15:16, -15:16]
idx = np.argwhere(vaos > 0.35); g.shuffle(idx)
for (y, x) in idx[:1500]:
    r = g.uniform(3.5, 11); d = np.hypot(xx, yy); disco = np.clip(r - d + 0.5, 0, 1) * (0.55 + 0.45 * np.clip((d / r) ** 4, 0, 1)); bk[np.ix_((y + yy[:, 0]) % 512, (x + xx[0]) % 512)] += disco * g.uniform(0.1, 0.5)
bk = np.asarray(Image.fromarray((np.clip(bk, 0, 1) * 255).astype('uint8')).resize((M, M), Image.BICUBIC)) / 255.0
canais = [norma(fbm(M, 4, 7, 0.52)), mole, norma(fbm(M, 6, 6, 0.5, True), 2, 98), bk]
Image.fromarray((np.stack(canais, -1) * 255).astype('uint8'), 'RGBA').save(f'{D}/clima_ruido.png')
# --- Urutau: cabeça larga, asas compridas de ponta redonda com dedos de pena, cauda longa
S = 2048; u = Image.new('L', (S, S), 0); d = ImageDraw.Draw(u); C = S / 2; E = C * 0.82
def cat(p, k=24):
    p = np.array(p, float); p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
    for i in range(1, len(p) - 2):
        for t in np.linspace(0, 1, k, endpoint=False): a, b, c, e = p[i - 1:i + 3]; o.append(0.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3))
    return np.array(o + [p[-2]])
asa = cat([(0, -0.17), (0.10, -0.20), (0.26, -0.29), (0.44, -0.33), (0.62, -0.29), (0.78, -0.20), (0.90, -0.07), (0.95, 0.05)])
tras = cat([(0.95, 0.05), (0.86, 0.045), (0.72, 0.03), (0.56, 0.06), (0.40, 0.09), (0.24, 0.10), (0.12, 0.14), (0.0, 0.16)])
for l in (-1, 1):
    d.polygon([(C + l * x * E, C + y * E) for x, y in np.vstack([asa, tras])], fill=255)
    for k in range(9):  # rêmiges
        t = k / 8; x = 0.93 - 0.42 * t; y = 0.0 + 0.02 * t; a = np.pi / 2 - l * (1.12 - 0.85 * t); comp = 0.40 - 0.16 * t
        d.polygon([tuple(p) for p in folha(C + l * x * E + np.cos(a) * comp * E * 0.4, C + y * E + np.sin(a) * comp * E * 0.4, comp * E, 0.030 * E, a, 0.0, 15)], fill=255)
    for k in range(4): a = np.pi / 2 - l * (0.05 + 0.055 * k); d.polygon([tuple(p) for p in folha(C + l * 0.02 * k * E + np.cos(a) * 0.42 * E, C + 0.08 * E + np.sin(a) * 0.42 * E, 0.74 * E * (1 - 0.05 * k), 0.036 * E, a, 0.0, 15)], fill=255)
d.ellipse((C - 0.125 * E, C - 0.36 * E, C + 0.125 * E, C - 0.10 * E), fill=255); d.ellipse((C - 0.13 * E, C - 0.25 * E, C + 0.13 * E, C + 0.32 * E), fill=255); d.polygon([(C - 0.05 * E, C - 0.34 * E), (C, C - 0.405 * E), (C + 0.05 * E, C - 0.34 * E)], fill=255)
u.filter(ImageFilter.GaussianBlur(5)).resize((512, 512), Image.LANCZOS).save(f'{D}/clima_urutau.png')
