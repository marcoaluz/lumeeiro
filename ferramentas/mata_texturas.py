"""Gera as texturas da mata (assets/texturas/mata_*). Uso: python3 mata_texturas.py [nomes...]   Tudo original, por código.
Cada material tem _cor (sRGB, altura no alfa quando precisa) e _rel (R,G = inclinação do relevo; B = altura ou translucidez)."""
import sys, os, time
import numpy as np
from PIL import Image
from mata_ruido import *
SAI = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'texturas')
f4 = np.float32


def srgb(c): return np.clip(c, 0, 1)
def hexa(s): return np.array([int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)], f4)
def grava(nome, cor, h, forca, alfa=None, b=None, q=91):
    nx, ny = relevo(h, forca); b = h if b is None else b
    c = (srgb(cor) * 255 + .5).astype(np.uint8)
    if alfa is not None: Image.fromarray(np.dstack([c, (np.clip(alfa, 0, 1) * 255).astype(np.uint8)])).save(f'{SAI}/mata_{nome}_cor.webp', quality=q, alpha_quality=92, method=4)
    else: Image.fromarray(c).save(f'{SAI}/mata_{nome}_cor.jpg', quality=q, subsampling=0)
    Image.fromarray((np.clip(np.dstack([nx, ny, b]), 0, 1) * 255 + .5).astype(np.uint8)).save(f'{SAI}/mata_{nome}_rel.jpg', quality=q, subsampling=0)


def n01(x, lo=1, hi=99):
    a, b = np.percentile(x[::4, ::4], [lo, hi]); return np.clip((x - a) / (b - a), 0, 1).astype(f4)


# ---------- figurinhas (sprites) para carimbar ----------
def disco(S): return np.meshgrid(np.linspace(-1, 1, S, dtype=f4), np.linspace(-1, 1, S, dtype=f4))
def lib_graos(k, S, seed):
    x, y = disco(S); o = np.zeros((k, S, S, 5), f4)
    for i in range(k):
        r = rng(seed + i); a = np.arctan2(y, x); R = .82 + sum(r.normal(0, .09 / j) * np.cos(j * a + r.uniform(0, 7)) for j in range(2, 7)); d = np.hypot(x, y) / R
        h = np.sqrt(np.clip(1 - d ** 2, 0, 1)) + fbm(S, 1.6, 3, 40, seed=seed + i + 99) * .1 * (d < 1)
        o[i, ..., 0] = h; o[i, ..., 1] = d < 1; c = .8 + .2 * n01(fbm(S, 1.2, 2, seed=seed + i + 7)); o[i, ..., 2:] = c[..., None]
    return o
def lib_fibras(k, S, seed):
    x, y = disco(S); o = np.zeros((k, S, S, 5), f4)
    for i in range(k):
        r = rng(seed + i); cx = sum(r.normal(0, .3 / j) * np.sin(j * y * 2 + r.uniform(0, 7)) for j in range(1, 4)); cx -= cx.mean(); w = .1 * (1 - .75 * (y * .5 + .5)) + .015; d = np.abs(x - cx) / w; h = np.sqrt(np.clip(1 - d * d, 0, 1))
        o[i, ..., 0] = h; o[i, ..., 1] = (d < 1) & (np.abs(y) < .97); o[i, ..., 2:] = (.75 + .25 * h)[..., None]
    return o
def lib_folhinhas(k, S, seed):
    """Pedaços rasgados de folha seca, com nervura."""
    x, y = disco(S); o = np.zeros((k, S, S, 5), f4)
    for i in range(k):
        r = rng(seed + i); a = np.arctan2(y, x); R = .7 + sum(r.normal(0, .16 / j ** .6) * np.cos(j * a + r.uniform(0, 7)) for j in range(1, 9)) + fbm(S, 1.4, 3, 40, seed=seed + i) * .03; d = np.hypot(x, y) / np.maximum(R, .1)
        t = r.uniform(-.5, .5); mid = np.exp(-((x - t) / .035) ** 2); fase = (y * r.uniform(3, 6) + np.abs(x - t) * r.uniform(2, 5)); sec = np.exp(-((fase - np.round(fase)) / .09) ** 2) * .5
        furo = fbm(S, 1.8, 2, 20, seed=seed + i + 55) > r.uniform(1.5, 3)
        cur = r.uniform(-.5, .7) * x * x + r.uniform(-.4, .6) * y * y + r.uniform(-.3, .3) * x
        o[i, ..., 0] = .35 + cur + .07 * (mid + sec) + fbm(S, 1.8, 2, 30, seed=seed + i + 3) * .03; o[i, ..., 1] = (d < 1) & ~furo
        c = .72 + .28 * n01(fbm(S, 1.5, 1, seed=seed + i + 5)) - .25 * ss(.8, 1, d) + .18 * (mid + sec); o[i, ..., 2:] = c[..., None] * (1 + .12 * np.dstack([np.ones_like(c), 0 * c, -c]))
    return o
def lib_musgo(k, S, seed):
    """Broto de musgo visto de cima: roseta de folhinhas pontudas."""
    x, y = disco(S); o = np.zeros((k, S, S, 5), f4); o[..., 0] = -9
    for i in range(k):
        r = rng(seed + i)
        for anel, (nf, comp, incl) in enumerate([(r.integers(6, 9), .97, .15), (r.integers(5, 8), .72, .5), (r.integers(4, 6), .42, .8)]):
            fase = r.uniform(0, 7)
            for q in range(nf):
                a = fase + q * 6.2832 / nf + r.normal(0, .14); L = comp * r.uniform(.82, 1.02); u = x * np.cos(a) + y * np.sin(a); v = -x * np.sin(a) + y * np.cos(a); v = v + r.normal(0, .18) * u * u
                t = u / L; w = .13 * np.sqrt(np.clip(t, 0, 1)) * np.clip(1 - t, 0, 1) ** .7 * 1.9 + 1e-4; dentro = (t > 0) & (t < 1) & (np.abs(v) < w)
                h = anel * .28 + incl * t * .8 - t * t * .55 + .1 * (np.abs(v) / w) ** 2 + .05 * np.exp(-(v / .014) ** 2)
                m = dentro & (h > o[i, ..., 0]); o[i, ..., 0][m] = h[m]; o[i, ..., 1][m] = 1
                l = (.34 + .5 * t + .2 * anel * .5 - .18 * np.abs(v) / w + .22 * np.exp(-(v / .016) ** 2)); c = np.dstack([l * (.62 + .4 * t), l, l * (.34 + .16 * t)]); o[i, ..., 2:][m] = c[m]
    return o


def espalha(r, n, N, hx, hy, z, amp, k0, k1):
    f = lambda v: r.uniform(*v, n) if isinstance(v, tuple) else np.broadcast_to(np.asarray(v, float), (n,))
    e = r.random(n); hx = hx[0] * (hx[1] / hx[0]) ** e
    return np.stack([r.uniform(0, N, n), r.uniform(0, N, n), r.uniform(0, 6.2832, n), hx, hx * f(hy), f(z), f(amp) * hx, r.integers(k0, k1, n)], 1).astype(np.float64)


def solo(N=2048):
    """Terra úmida e húmus: torrões, raízes finas, farelo de folha. 1 volta = 9 unidades."""
    r = rng(1); H = (fbm(N, 2.0, 2, 60, seed=1) * 20 + fbm(N, 1.4, 20, 500, seed=2) * 3.).astype(f4); base = H.copy(); Hb = borra(base, 6)
    C = np.empty((N, N, 3), f4); t = n01(fbm(N, 1.5, 2, seed=3)); C[:] = mistura(hexa('2b1d13'), hexa('46301f'), t); M = np.zeros((N, N), np.int64)
    def z(p, d=0): p[:, 5] = Hb[p[:, 1].astype(int) % N, p[:, 0].astype(int) % N] + d * 1.; return p
    g = lib_graos(14, 64, 10); terra = [hexa(c) for c in ('4a3322', '3a271a', '5a4130', '2e2018', '6b5038')]
    def cor(n, pal, v=.18): return (np.array(pal)[r.integers(0, len(pal), n)] * r.normal(1, v, (n, 1)).clip(.4, 1.7)).astype(f4)
    for n, tam, amp in ((26000, (2.5, 9), .9), (3800, (8, 26), .8), (260, (24, 60), .55)): carimbar(H, C, M, g, z(espalha(r, n, N, tam, (.7, 1), 0, amp, 0, 14), -2), cor(n, terra))
    fo = lib_folhinhas(26, 160, 40); folha = [hexa(c) for c in ('6a4526', '7d5a33', '4c3120', '8a6a44', '5b3a22', '3c2a1e', '94754d')]
    for n, tam in ((900, (12, 40)), (260, (40, 95)), (38, (100, 170))): carimbar(H, C, M, fo, z(espalha(r, n, N, tam, (.6, 1.2), 0, .28, 0, 26), 7), cor(n, folha, .22))
    fi = lib_fibras(16, 160, 80); fib = [hexa(c) for c in ('5a4029', '8a6d4c', '3a2618', '2a1b12')]
    for n, tam in ((1700, (10, 30)), (420, (30, 90))): p = z(espalha(r, n, N, tam, (1.6, 4.5), 0, .1, 0, 16), 9); carimbar(H, C, M, fi, p, cor(n, fib, .2))
    carimbar(H, C, M, g, z(espalha(r, 9000, N, (2, 6), (.7, 1), 0, .9, 0, 14), 6), cor(9000, terra + [hexa('9a8464')]))
    h = n01(H, .3, 99.8); o = cavidade(H / 40, (3, 9, 26), 2.6); C *= (.28 + .82 * o)[..., None] * (1 + .10 * fbm(N, 1., 40, 700, seed=9))[..., None]
    grava('solo', C, H, 1.0, b=h, q=90)


def musgo(N=2048):
    """Tapete de musgo visto de cima. 1 volta = 5 unidades."""
    r = rng(2); H = (fbm(N, 2.2, 2, 40, seed=11) * 26).astype(f4); Hb = H.copy(); H -= 40; C = np.empty((N, N, 3), f4); C[:] = hexa('10150a'); M = np.zeros((N, N), np.int64); L = lib_musgo(28, 200, 300)
    var = n01(fbm(N, 1.6, 1, 12, seed=12))
    for cam, (n, tam) in enumerate(((2600, (34, 60)), (2600, (30, 58)), (1500, (24, 50)))):
        p = espalha(r, n, N, tam, (.92, 1.08), 0, .55, 0, 28); iy, ix = p[:, 1].astype(int) % N, p[:, 0].astype(int) % N; p[:, 5] = Hb[iy, ix] - 16 + cam * 9 + r.normal(0, 4, n)
        t = np.clip(var[iy, ix] + r.normal(0, .18, n), 0, 1)[:, None]; cor = hexa('6f8a2c') * (1 - t) + hexa('9fae3c') * t; seco = r.random(n) < .035; cor[seco] = hexa('b08a4a'); cor = cor * r.normal(1, .13, (n, 1)).clip(.6, 1.4)
        carimbar(H, C, M, L, p, (cor * 1.55).astype(f4))
    fi = lib_folhinhas(20, 160, 700); p = espalha(r, 60, N, (8, 26), (.5, 1), 0, .25, 0, 20); p[:, 5] = Hb[p[:, 1].astype(int) % N, p[:, 0].astype(int) % N] + 26; carimbar(H, C, M, fi, p, np.tile(hexa('7a5530'), (60, 1)))
    h = n01(H, .5, 99.8); o = cavidade(H / 40, (4, 12, 34), 2.2); C *= (.16 + .95 * o)[..., None]
    grava('musgo', C, H, 1.0, b=h, q=90)


def areia(N=1024):
    """Areia fina, clara e escura, com ciscos. 1 volta = 3,5 unidades."""
    r = rng(3); H = (fbm(N, 2.2, 1, 24, seed=21) * 7).astype(f4); Hb = H.copy(); H -= 6; C = np.empty((N, N, 3), f4); C[:] = hexa('4a3f30'); M = np.zeros((N, N), np.int64); g = lib_graos(16, 48, 900)
    pal = [hexa(c) for c in ('a8987c', '8f8068', 'c4b698', '6e6250', '544a3e', 'b79a70', 'd8cfba', '3a332b')]
    for n, tam in ((34000, (2.6, 6.5)), (1200, (6, 13))): p = espalha(r, n, N, tam, (.72, 1), 0, 1., 0, 16); p[:, 5] = Hb[p[:, 1].astype(int) % N, p[:, 0].astype(int) % N] - 3 + r.normal(0, 1, n); carimbar(H, C, M, g, p, (np.array(pal)[r.integers(0, 8, n)] * r.normal(.82, .12, (n, 1))).astype(f4))
    fo = lib_folhinhas(12, 120, 930); n = 70; p = espalha(r, n, N, (6, 26), (.6, 1.2), 0, .25, 0, 12); p[:, 5] = Hb[p[:, 1].astype(int) % N, p[:, 0].astype(int) % N] + 5; carimbar(H, C, M, fo, p, np.tile(hexa('6a4a2c'), (n, 1)))
    o = cavidade(H / 12, (2, 6), 1.3); C *= (.35 + .75 * o)[..., None]; grava('areia', C, H, .8, b=n01(H, .5, 99.8), q=90)


def casca(N=2048):
    """Casca de jequitibá: cristas longas que se trançam, separadas por sulcos fundos. Vertical = ao longo do tronco. 1 volta = 9 x 9 unidades."""
    x, y = grade(N); wx = fbm(N, 2.0, 1, 40, 1, .5, seed=31) * .016 + fbm(N, 1.4, 12, 220, 1, .5, seed=32) * .0022; wy = fbm(N, 1.8, 2, 60, seed=33) * .03
    b1, f1, i1, dx1, dy1 = worley(x + wx, y + wy, 11, 2, 34, .95); r = rng(35); a1 = r.random(22)[i1]
    b2, f2, i2, dx2, dy2 = worley(x + wx * 1.5 + .3, y + wy * 1.3, 24, 7, 36, .95); a2 = r.random(24 * 7)[i2]
    v = np.abs(fbm(N, 1.55, 2, 90, 1.0, .11, seed=44)); v2 = np.abs(fbm(N, 1.4, 8, 200, 1.2, .14, seed=45))  # veios que serpenteiam
    fib = fbm(N, 1.1, 6, 900, 3.2, .16, seed=37); fino = fbm(N, .9, 40, 1000, 1.6, .5, seed=38); gran = fbm(N, .5, 120, 1000, seed=39); larg = .10 + .22 * n01(fbm(N, 1.8, 1, 14, seed=46))
    s1 = ss(.0, 1, (b1 + fib * .02) / larg) * ss(0, 1, (v + fino * .02) / .30) ** .8; s2 = ss(.0, .14, b2 + fib * .02) * ss(0, .22, v2 + fino * .02)
    placa = .5 + .25 * a1 + .25 * a2; esc = placa * 5 + fbm(N, 1.7, 3, 90, 1.5, .5, seed=40) * 1.0; deg = (np.floor(esc) + ss(.70, 1., esc - np.floor(esc))) / 6
    dom = np.sqrt(np.clip(1 - (1 - np.clip(b1 / .5, 0, 1)) ** 2, 0, 1))  # crista abaulada
    h = s1 * (.34 + .24 * dom + .18 * s2 ** .8 + .24 * deg) + fib * .022 * (1.5 - s1) + fino * .012 + gran * .005 + .05 * dx1 * s1
    tr = ss(.66, .92, n01(fbm(N, 1.5, 6, 200, .55, 2.8, seed=41))) * s1 * .10; h = (h - tr).astype(f4); o = cavidade(h * 3, (3, 10, 28, 70), 1.7)
    topo = mistura(hexa('675a4e'), hexa('8f8374'), n01(fbm(N, 1.3, 2, seed=42))); topo = mistura(topo, hexa('54443a'), ss(.45, .9, a2) * .6); fundo = mistura(hexa('352015'), hexa('5a3522'), n01(fib))
    C = mistura(fundo, topo, ss(.25, .62, s1 * (.62 + .38 * s2) + fino * .04)); borda = ss(.2, .9, (h - borra(h, 6)) * 12); C = mistura(C, hexa('ab9b86'), borda * .45)
    C *= (1 + .11 * fino + .08 * gran + .10 * fib)[..., None] * (.20 + .86 * o)[..., None]
    pal = ss(.9, 2.2, fbm(N, 1.6, 4, 120, seed=43)) * s1; C = mistura(C, hexa('949c86') * (.8 + .2 * n01(gran))[..., None] * (.3 + .7 * o)[..., None], pal * .6)
    grava('casca', C, h, 125, b=n01(h, .2, 99.8), q=90)


def podre(N=1024):
    """Madeira podre: fibras longas, lascas soltas, fendas ao longo e poucas atravessadas. Vertical = ao longo da tora. 1 volta = 6 unidades."""
    x, y = grade(N); w = fbm(N, 2, 1, 30, 1, .35, seed=51) * .02; fib = fbm(N, 1.15, 4, 500, 3.6, .09, seed=52); fib2 = fbm(N, .8, 20, 500, 3.0, .10, seed=53); on = fbm(N, 1.8, 1, 20, seed=58)
    b, f, i, dx, dy = worley(x + w, y + fbm(N, 1.8, 2, 40, seed=54) * .02, 15, 2, 55, .95); r = rng(56); a = r.random(30)[i]; fenda = ss(0, .16, b + fib * .04)
    b3, f3, i3, dx3, dy3 = worley(x + w * 2, y + fbm(N, 1.7, 2, 60, seed=59) * .02, 9, 11, 60, 1.); trans = 1 - (1 - ss(0, .10, b3 + fib2 * .025)) * ss(.1, 1.1, on) * .8
    lasca = np.floor(n01(fib + a * 1.6) * 7) / 7; h = (fenda ** .7 * trans * (.42 + .22 * a) + lasca * .26 + fib * .06 + fib2 * .03).astype(f4); o = cavidade(h * 3, (2, 7, 22, 50), 1.7)
    C = mistura(hexa('3f2616'), hexa('8a6440'), n01(fib * .7 + a * 1.2)); C = mistura(C, hexa('b79a70'), ss(.62, 1, n01(fib2 + a)) * .5); C = mistura(hexa('1c110a'), C, fenda * trans); C = mistura(C, hexa('4a4636'), ss(.3, 2, fbm(N, 1.7, 2, 60, seed=57)) * .75); C *= (.2 + .88 * o)[..., None] * (1 + .12 * fib2)[..., None]
    grava('podre', C, h, 60, b=n01(h, .2, 99.8), q=90)


def pedra(N=1024):
    """Gnaisse gasto, esburacado, com grãos finos e veios. 1 volta = 6 unidades."""
    x, y = grade(N); w1 = fbm(N, 1.6, 2, 80, seed=61) * .012; w2 = fbm(N, 1.6, 2, 80, seed=62) * .012; b, f, i, dx, dy = worley(x + w1, y + w2, 170, 170, 63, 1.); r = rng(64); m = r.random(28900)[i]; b2, f2, i2, _, _ = worley(x + w1, y + w2, 60, 60, 69, 1.); m2 = r.random(3600)[i2]
    veio = n01(fbm(N, 1.6, 2, 120, .5, 2.2, seed=70)); C = mistura(hexa('5f5c56'), hexa('8d887e'), np.clip(m * .45 + veio * .6, 0, 1)); C = mistura(C, hexa('2a2928'), (m2 > .86) * .75); C = mistura(C, hexa('b3aca0'), (m > .93) * .8); C = mistura(C, hexa('7d6a58'), (m2 < .12) * .6)
    gr = fbm(N, 1.9, 1, 300, seed=65); poro = ss(1.0, 2.2, fbm(N, 1.0, 20, 200, seed=66)); lasca = np.floor(n01(fbm(N, 1.8, 1, 60, seed=72)) * 7 + fbm(N, 1.4, 6, 200, seed=73) * .12) / 7
    h = (gr * .10 - poro * .13 + lasca * .30 + (m - .5) * .028 + fbm(N, .8, 60, 512, seed=67) * .022).astype(f4); tr = np.abs(fbm(N, 1.5, 1.5, 60, seed=68)); tr = np.exp(-(tr / .03) ** 2) * ss(0, .8, fbm(N, 1.5, 1, 6, seed=69)); h -= tr * .16; o = cavidade(h * 3, (2, 8, 24, 50), 1.7)
    C = mistura(C, hexa('4a4338'), ss(-.3, 1.6, -gr) * .5); C *= (.28 + .82 * o)[..., None]; grava('pedra', C, h, 60, b=n01(h, .2, 99.8), q=89)


def liquen(N=1024):
    """Rosetas de líquen (alfa = cobertura). 1 volta = 5 unidades."""
    r = rng(71); H = np.zeros((N, N), f4); C = np.zeros((N, N, 3), f4) + hexa('8fa08a'); A = np.zeros((N, N), f4); S = 256; x, y = disco(S); lib = np.zeros((18, S, S, 5), f4)
    for k in range(18):
        q = rng(700 + k); a = np.arctan2(y, x); d = np.hypot(x, y); lob = sum(q.normal(0, .5 / j ** .8) * np.cos(j * a + q.uniform(0, 7) + d * q.uniform(-1, 1)) for j in range(3, 26)); R = .78 + .085 * lob + fbm(S, 1.3, 4, 60, seed=720 + k) * .03; e = d / np.maximum(R, .2)
        ram = np.abs(np.sin(a * q.integers(14, 22) + fbm(S, 1.8, 2, 20, seed=740 + k) * 1.5)) * ss(.15, .7, e); bor = ss(.55, .97, e); h = .35 + .4 * bor - .22 * ram * bor + fbm(S, 1.2, 6, 120, seed=760 + k) * .07 + (.25 * (fbm(S, 1., 14, 60, seed=780 + k) > 1.6) if k % 3 == 0 else 0)
        o = q.uniform(.0, .32) if k % 2 else 0; lib[k, ..., 0] = h; lib[k, ..., 1] = (e < 1) & (e > o); l = .72 + .3 * bor - .22 * ram * bor + .07 * fbm(S, 1., 5, 128, seed=790 + k); lib[k, ..., 2:] = l[..., None]
    n = 210; p = espalha(r, n, N, (12, 110), (.85, 1.1), (0, .4), 0, 0, 18); p[:, 6] = 1.; p = p[np.argsort(-p[:, 3])]; p[:, 5] = np.linspace(0, 1.2, n); pal = np.array([hexa(c) for c in ('a9b8a0', 'c2cbb4', '8fa88f', 'b9b98a', 'c99a4a', '7d9a86', 'd6d8c6')]); M = np.zeros((N, N), np.int64) - 1; H -= 1
    carimbar(H, C, M, lib, p, (pal[r.choice(7, n, p=[.24, .2, .2, .1, .07, .12, .07])] * r.normal(.95, .08, (n, 1))).astype(f4)); A = borra((M >= 0).astype(f4), .8); H = np.where(M >= 0, H - np.where(M >= 0, p[np.maximum(M, 0), 5], 0) + .6, 0).astype(f4)
    o = cavidade(H * 1.5, (2, 6), 1.); C *= (.5 + .55 * o)[..., None]; grava('liquen', C, H, 9, alfa=A, q=88)


def ruido(N=512):
    """Quatro ruídos independentes para variação nos shaders."""
    z = np.dstack([n01(fbm(N, 1.7, 2, 200, seed=81 + i), .5, 99.5) for i in range(3)] + [n01(fbm(N, 1.2, 6, 250, seed=85), .5, 99.5)]); Image.fromarray((z * 255).astype(np.uint8)).save(f'{SAI}/mata_ruido.png')


TODAS = dict(solo=solo, musgo=musgo, areia=areia, casca=casca, podre=podre, pedra=pedra, liquen=liquen, ruido=ruido)
if __name__ == '__main__':
    import mata_folhas; TODAS.update(mata_folhas.TODAS)
    for n in sys.argv[1:] or TODAS: t = time.time(); TODAS[n](); print(n, round(time.time() - t, 1), 's', flush=True)
