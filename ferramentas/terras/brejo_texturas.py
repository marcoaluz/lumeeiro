"""Texturas próprias do Brejo (assets/texturas/brejo_*): água, vitória-régia, lentilha-d'água, lodo e barba-de-velho. Tudo original, por código.
Uso: python3 brejo_texturas.py [nomes...]"""
import os, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from mata_ruido import *
from mata_folhas import Tela, hexa, n01, nz, sangra
import mata_texturas as T
SAI = T.SAI; f4 = np.float32
def im(a): return Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8))


def agua(N=512):
    """Inclinações de duas ondulações sem costura: RG = marola larga e mole, BA = arrepio fino do vento."""
    def par(beta, lo, hi, s):
        h = fbm(N, beta, lo, hi, seed=s); gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)); gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)); k = np.sqrt((gx ** 2 + gy ** 2).mean()) * 3.6; return gx / k * .5 + .5, gy / k * .5 + .5
    a, b = par(1.7, 2, 14, 41); c, d = par(1.1, 12, 90, 43); im(np.dstack([a, b, c, d])).save(f'{SAI}/brejo_agua.png')


def vitoria(N=1024):
    """Atlas 2 x 1: à esquerda a face de cima da vitória-régia (disco), à direita a de baixo, com as costelas. Cor e relevo (B = translucidez)."""
    y, x = np.meshgrid(np.linspace(-1.02, 1.02, N, dtype=f4), np.linspace(-1.02, 1.02, N, dtype=f4), indexing='ij'); w = nz(N, N, 2, 1, 12, 700) * .02; w2 = nz(N, N, 2, 1, 12, 701) * .02; X, Y = x + w, y + w2; r = np.hypot(X, Y); a = np.arctan2(Y, X) / 6.28318
    v = 0 * r; prox = np.full_like(r, 9)
    for lo, hi, m, e in ((-.1, .36, 14, .016), (.30, .62, 28, .012), (.56, .86, 56, .008), (.82, 1.2, 112, .005)):
        f = a * m; d = np.abs(f - np.round(f)) / m * 6.28318 * np.maximum(r, .03); q = ss(lo, lo + .08, r) * ss(hi + .05, hi - .02, r); v = np.maximum(v, np.exp(-(d / e) ** 2) * q)
    anel = (r + nz(N, N, 1.7, 3, 40, 702) * .006) * 15; circ = np.exp(-(np.abs(anel - np.round(anel)) / .085) ** 2) * ss(.08, .2, r) * .62; bor, f1, _, _, _ = worley(x * .5 + .5 + w * .2, y * .5 + .5 + w2 * .2, 30, 30, 703, .9); cel = np.exp(-(bor / .11) ** 2) * .5; b2, _, _, _, _ = worley(x * .5 + .5, y * .5 + .5, 95, 95, 704, .95); mi = np.exp(-(b2 / .14) ** 2); rede = np.maximum.reduce([v, circ, cel]); t = n01(nz(N, N, 1.7, 1, 60, 705)); m2 = n01(nz(N, N, 1.4, 6, 90, 706))
    C = mistura(hexa('2f5a22'), hexa('5f8a2e'), t * .75 + .2 * (1 - r)); C = mistura(C, hexa('8f9a3a'), ss(.6, .2, r) * .35); C = mistura(C, hexa('6a3a22'), ss(.80, 1., r + (m2 - .5) * .16) * .75); C = mistura(C, hexa('9ab050'), v * .55); C = mistura(C, hexa('1c3a18'), np.maximum(circ, cel) * .40) * (1 - .14 * mi)[..., None]
    velha = ss(1.35, 2.0, nz(N, N, 1.5, 5, 50, 707)); C = mistura(C, hexa('7a5a24'), velha * .8); C = mistura(C, hexa('2a1c10'), ss(1.9, 2.5, nz(N, N, 1.5, 5, 50, 707)) * .9); almof = np.clip(bor, 0, .5) ** .5; h1 = .30 * almof - .16 * v - .05 * circ + .02 * b2 + .02 * nz(N, N, 1.6, 6, 100, 708); tr1 = np.clip(.75 - .55 * rede - .15 * mi, 0, 1) * (1 - velha * .5)
    D = mistura(hexa('3a1420'), hexa('6a2a34'), t); D = mistura(D, hexa('4a5a2a'), ss(.45, .9, m2) * .45); D = mistura(D, hexa('b0785a'), np.maximum(v, circ * .9) * .75); D = D * (1 - .35 * ss(.10, .0, bor) * (1 - v))[..., None]
    es = np.zeros((N, N), f4); g = rng(709); n = 2600; q = np.sqrt(g.random(n)) * .98; aa = g.random(n) * 6.28318; px = (q * np.cos(aa) / 2.04 + .5) * N; py = (q * np.sin(aa) / 2.04 + .5) * N; px = px.astype(int).clip(3, N - 4); py = py.astype(int).clip(3, N - 4); ok = np.maximum(v, circ)[py, px] > .3; es[py[ok], px[ok]] = 1; es = n01(gaussian_filter(es, 2.0), 0, 99.8); D = mistura(D, hexa('d8b89a'), es * .8); h2 = .55 * v ** .6 + .34 * circ ** .6 + .5 * es + .04 * almof; tr2 = np.clip(.5 - .4 * v, 0, 1)
    c = np.concatenate([C, D], 1); im(c).save(f'{SAI}/brejo_vitoria_cor.jpg', quality=90, subsampling=0); r1 = relevo(h1, 38); r2 = relevo(h2, 30); im(np.concatenate([np.dstack([*r1, tr1]), np.dstack([*r2, tr2])], 1)).save(f'{SAI}/brejo_vitoria_rel.jpg', quality=90, subsampling=0)


def lib_lentilha(k, S, seed):
    """Lentilha-d'água: duas a quatro frondes ovais grudadas."""
    x, y = T.disco(S); o = np.zeros((k, S, S, 5), f4); o[..., 0] = -9
    for i in range(k):
        r = rng(seed + i); nf = r.integers(2, 5); a0 = r.uniform(0, 7)
        for q in range(nf):
            a = a0 + q * 6.2832 / nf * r.uniform(.85, 1.1); L = r.uniform(.42, .56); cx, cy = np.cos(a) * L * .86, np.sin(a) * L * .86; u = ((x - cx) * np.cos(a) + (y - cy) * np.sin(a)) / L; v = (-(x - cx) * np.sin(a) + (y - cy) * np.cos(a)) / (L * r.uniform(.72, .85)); d = np.hypot(u, v); h = r.uniform(0, .2) + .5 * np.sqrt(np.clip(1 - d * d, 0, 1)); m = (d < 1) & (h > o[i, ..., 0]); o[i, ..., 0][m] = h[m]; o[i, ..., 1][m] = 1
            l = .62 + .30 * np.clip(1 - d, 0, 1) + .14 * np.exp(-(v / .10) ** 2) + .18 * ss(.80, .95, d); c = np.dstack([l * .92, l, l * .62]) * r.uniform(.85, 1.12); o[i, ..., 2:][m] = c[m]
    return o


def lentilha(N=1024):
    """Tapete de lentilha-d'água (1 volta = 6 unidades). Alfa = altura: aparece por limiar, folha por folha, na beira das manchas."""
    r = rng(720); H = np.full((N, N), -1., f4); C = np.zeros((N, N, 3), f4); C[:] = hexa('10180c'); M = np.full((N, N), -1, np.int64); L = lib_lentilha(12, 64, 721); pal = np.array([hexa(c) for c in ('6f9a2c', '86b03a', '5a8426', '9ab84a', '7a8a30', '4f7a2a')])
    for n, tam, z in ((9000, (9, 14), (0, .25)), (5200, (10, 17), (.25, .55)), (1500, (12, 21), (.5, .8))):
        p = T.espalha(r, n, N, tam, (.8, 1.), z, .012, 0, 12); carimbar(H, C, M, L, p, (pal[r.integers(0, 6, n)] * r.normal(1, .14, (n, 1)).clip(.5, 1.5)).astype(f4))
    h = n01(H, .5, 99.5); cov = np.zeros((N, N), f4); g = rng(722); ids = g.random(M.max() + 2).astype(f4); id2 = ids[M + 1]; vazio = M < 0; alfa = np.where(vazio, 0, .10 + .90 * id2); C *= cavidade(h, (2, 6), 3.)[..., None]; nx, ny = relevo(h, 16)
    Image.fromarray(np.dstack([(np.clip(C, 0, 1) * 255).astype(np.uint8), (alfa * 255).astype(np.uint8)])).save(f'{SAI}/brejo_lentilha_cor.webp', quality=88, alpha_quality=95, method=4, exact=True); im(np.dstack([nx, ny, h])).save(f'{SAI}/brejo_lentilha_rel.jpg', quality=88, subsampling=0)


def lodo(N=1024):
    """Lodo molhado: marcas de escorrido, bolhas estouradas, raminhos e folhas afundadas (1 volta = 10 unidades)."""
    r = rng(730); H = (fbm(N, 2.0, 1, 40, seed=731) * 9 + fbm(N, 1.6, 6, 120, 1.0, .45, seed=732) * 3.).astype(f4); t = n01(fbm(N, 1.6, 1, 60, seed=733)); C = np.empty((N, N, 3), f4); C[:] = mistura(hexa('1c1710'), hexa('3a3222'), t); M = np.zeros((N, N), np.int64); Hb = borra(H, 5)
    b, f1, _, _, _ = worley(*(np.array(grade(N)) + 0), 26, 26, 734, .95); fura = ss(.30, .20, f1) * (fbm(N, 1.5, 3, 20, seed=735) > .7); H -= fura * 7; H += np.exp(-((f1 - .32) / .05) ** 2) * (fbm(N, 1.5, 3, 20, seed=735) > .7) * 3
    fo = T.lib_folhinhas(10, 96, 736); n = 420; p = T.espalha(r, n, N, (10, 42), (.45, .8), 0, .16, 0, 10); p[:, 5] = Hb[p[:, 1].astype(int) % N, p[:, 0].astype(int) % N] - r.uniform(4, 11, n); pal = np.array([hexa(c) for c in ('4a3a22', '3a2a18', '5a4a2a', '2e2416')]); carimbar(H, C, M, fo, p, (pal[r.integers(0, 4, n)] * r.normal(1, .15, (n, 1))).astype(f4))
    fi = T.lib_fibras(8, 96, 760); n = 900; p = T.espalha(r, n, N, (12, 60), 1., 0, .05, 0, 8); p[:, 5] = Hb[p[:, 1].astype(int) % N, p[:, 0].astype(int) % N] + r.uniform(-4, 2, n); carimbar(H, C, M, fi, p, (pal[r.integers(0, 4, n)] * .8).astype(f4)); h = n01(H, .5, 99.5); C *= (.55 + .45 * cavidade(h, (3, 9, 30), 5.))[..., None] * (.85 + .3 * h)[..., None]; C = mistura(C, hexa('3a4a1c'), ss(.6, 1.3, fbm(N, 1.6, 2, 40, seed=737)) * .45)
    nx, ny = relevo(h, 34); im(C).save(f'{SAI}/brejo_lodo_cor.jpg', quality=88, subsampling=0); im(np.dstack([nx, ny, h])).save(f'{SAI}/brejo_lodo_rel.jpg', quality=88, subsampling=0)


def barba(W=512, H=1024):
    """Barba-de-velho: 4 mechas lado a lado, fios crespos cinza-esverdeados, base em cima."""
    r = rng(740); S = 2; Tl = Tela(W * S, H * S)
    for m in range(4):
        cx0 = (m + .5) * W * S / 4; comp = H * S * r.uniform(.86, .98)
        for i in range(46):
            x = cx0 + r.normal(0, 17); fim = comp * r.uniform(.35, 1.) ** .7; a = r.uniform(0, 7, 4); pts = []; ys = np.arange(0, fim, 15.); amp = r.uniform(6, 24)
            for y in ys: u = y / comp; pts.append((np.clip(x + (np.sin(y * .010 + a[0]) * amp + np.sin(y * .031 + a[1]) * 9 + np.sin(y * .085 + a[2]) * 4) * min(1, .25 + u * 1.6) * (1 - .45 * u) + r.normal(0, 1.2), cx0 - W * S / 8 + 6, cx0 + W * S / 8 - 6), y))
            if len(pts) < 3: continue
            c = mistura(hexa('5a6650'), hexa('98a488'), float(r.random())) * (1 if r.random() > .12 else .55); Tl.fio(pts, r.uniform(2.6, 4.2), 1.3, c)
            for (px, py) in pts[2::2]:
                if r.random() < .8:
                    d = r.choice([-1, 1]); L = r.uniform(16, 46); q = np.linspace(0, 1, 6); Tl.fio([(np.clip(px + d * np.sin(k * 2.4) * L * .7, cx0 - W * S / 8 + 4, cx0 + W * S / 8 - 4), py + k * L) for k in q], 2.0, .9, c * r.uniform(.8, 1.15))
    C, A, h, t = Tl.meio(); nx, ny = relevo(h, 9); Image.fromarray(np.dstack([(np.clip(C, 0, 1) * 255).astype(np.uint8), (np.clip(A * 1.15, 0, 1) * 255).astype(np.uint8)])).save(f'{SAI}/brejo_barba_cor.webp', quality=88, alpha_quality=92, method=4, exact=True); im(np.dstack([nx, ny, np.clip(t + .3, 0, 1)])).save(f'{SAI}/brejo_barba_rel.jpg', quality=88, subsampling=0)


TODAS = dict(agua=agua, vitoria=vitoria, lentilha=lentilha, lodo=lodo, barba=barba)
if __name__ == '__main__':
    import time
    for n in (sys.argv[1:] or TODAS): t = time.time(); TODAS[n](); print(n, round(time.time() - t, 1), 's', flush=True)
