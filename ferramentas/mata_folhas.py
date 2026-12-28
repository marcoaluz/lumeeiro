"""Texturas com recorte: folhas secas, plantas, pétalas, teia, copa e pele de cogumelo."""
import numpy as np
from PIL import Image
from mata_ruido import *
f4 = np.float32


def _t():
    import mata_texturas as T; return T
def hexa(s): return np.array([int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)], f4)
def n01(x, lo=1, hi=99):
    a, b = np.percentile(x[::2, ::2], [lo, hi]); return np.clip((x - a) / (b - a), 0, 1).astype(f4)
def nz(W, H, beta, lo, hi, seed): N = max(W, H); return fbm(N, beta, lo, hi, seed=seed)[:H, :W]


def folha_seca(W, H, k):
    """Uma folha caída: v ao longo do comprimento (0 = pecíolo), x através. Devolve cor, alfa, altura, translucidez."""
    r = rng(500 + k); x, s = np.meshgrid(np.linspace(-1, 1, W, dtype=f4), np.linspace(0, 1, H, dtype=f4)); asp = W / H
    x = x + .05 * np.sin(s * 3 + k) + nz(W, H, 2, 1, 8, 510 + k) * .008; xa = np.abs(x)
    pec = .055; q = np.clip((s - pec) / (.985 - pec), 0, 1); a, b = [(.75, .95), (.6, 1.3), (1.0, .8), (.55, .8), (.85, 1.1), (.7, .7), (.9, 1.5), (.6, 1.)][k]
    w = q ** a * (1 - q) ** b; w = w / w.max() * [.86, .80, .9, .72, .84, .9, .8, .88][k]
    if k == 5: w *= .70 + .30 * np.abs(np.cos(q * 3.1416 * 3.5)) ** .7      # lobada
    ser = (q * 34) % 1; w = w * (1 - (.055 if k in (1, 4, 6) else .012) * ser) + nz(W, H, 1.6, 3, 60, 520 + k) * .012
    t = xa / np.maximum(w, 1e-4); lim = w > .004
    N = [11, 14, 9, 17, 12, 7, 15, 10][k]; inc = [.55, .45, .7, .35, .5, .75, .4, .6][k]; fase = (q - inc * xa * asp * 1.15 + .28 * inc * xa * xa) * N + (x > 0) * .42 + nz(W, H, 2, 1, 8, 530 + k) * .05
    d = np.abs(fase - np.round(fase)) / N / asp * .85; mid = np.exp(-(xa / (.020 * (1.25 - q) + .003)) ** 2); sec = np.exp(-(d / (.0085 * (1.15 - .7 * t.clip(0, 1)) + .001)) ** 2) * ss(1.02, .9, t)
    y2 = np.clip(q, 0, 1) * 4; b1, _, i1, _, _ = worley((x * .5 + .5) * .5 + nz(W, H, 1.6, 2, 30, 540 + k) * .006, y2 / 4 + nz(W, H, 1.6, 2, 30, 550 + k) * .006, 44, 50, 560 + k, .95); b2, _, _, _, _ = worley((x * .5 + .5) * .5, y2 / 4, 150, 170, 570 + k, .95)
    ter = np.exp(-(b1 / .085) ** 2) * .62; qua = np.exp(-(b2 / .12) ** 2) * .3; v = np.maximum.reduce([mid, sec, ter, qua])
    pal = [('7a4a26', '3f2516', 'a6713c'), ('8a5a30', '5a3219', 'b88a52'), ('5c3a24', '2e1c12', '80603c'), ('9a6a34', '6a3f1c', 'c9a05c'), ('7c3a1e', '4a1f12', 'a8602c'), ('6b4a30', '3a281a', '9a7a54'), ('a08048', '6f5426', '7e8440'), ('8a7458', '5e4a34', 'b8a888')][k]
    m = n01(nz(W, H, 1.7, 1, 80, 580 + k)); C = mistura(hexa(pal[0]), hexa(pal[1]), ss(.5, 1, m)); C = mistura(C, hexa(pal[2]), ss(.55, 0, m) * .8); manc = ss(1.3, 1.9, nz(W, H, 1.5, 6, 60, 590 + k)); C = mistura(C, hexa('241510'), manc * .75); hal = ss(.9, 1.3, nz(W, H, 1.5, 6, 60, 590 + k)) * (1 - manc); C = mistura(C, hexa(pal[2]) * 1.15, hal * .4)
    C = mistura(C, hexa(pal[1]) * .75, ss(.72, 1, t) * .6); C = mistura(C, hexa('c8a878') * (.75 if k != 2 else .55), np.maximum(mid * .8, sec * .55)); C *= (1 - .18 * ter - .1 * qua + .10 * nz(W, H, 1., 20, 500, 600 + k))[..., None]
    A = ((t < 1) & lim & (s > pec * .9)).astype(f4); furos = nz(W, H, 1.7, 2, 40, 610 + k) > [2.3, 1.9, 2.1, 2.6, 2.0, 1.8, 2.3, 9][k]; ren = ss(.9, 1.15, nz(W, H, 1.8, 1, 14, 620 + k)) if k in (1, 2, 5) else (ss(-1.6, -1.1, nz(W, H, 1.8, 1, 10, 621)) if k == 7 else 0 * s)
    renda = np.maximum.reduce([mid, sec, ter / .62 * .9, qua / .3 * .62]); A *= np.where(ren > .5, renda > .5, ~furos | (np.maximum(mid, sec) > .5)); A = np.maximum(A, (xa < .022) & (s < .12) & (s > .004)); C = mistura(C, hexa('5a3a22'), (xa < .03) * ss(.09, .05, s))
    alt = .16 * mid + .10 * sec + .05 * ter + .02 * qua - .05 * np.abs(np.sin(fase * 3.1416)) * -1 + nz(W, H, 1.8, 2, 60, 630 + k) * .035 + nz(W, H, 1., 40, 400, 640 + k) * .008
    tr = np.clip((.95 - .75 * np.maximum(mid, sec) - .32 * ter - .15 * qua) * (1 - manc * .6), 0, 1); return C, A, alt.astype(f4), tr


def sangra(C, A, n=5):
    """Espalha a cor para fora do recorte (sem halo escuro nos mips)."""
    m = (A > .5).astype(f4); out = C.copy(); acc = m.copy(); c = C * m[..., None]
    for s in (2, 6, 18, 60)[:n]:
        w = gaussian_filter(m, s) + 1e-5; k = np.dstack([gaussian_filter(c[..., i], s) for i in range(3)]) / w[..., None]; f = (acc < .5) & (w > .002); out[f] = k[f]; acc[f] = 1
    out[acc < .5] = C[A > .5].mean(0) if (A > .5).any() else 0; return out


def grava(nome, C, A, alt, tr, forca, q=90):
    T = _t(); nx, ny = relevo(alt, forca); C = sangra(C, A); Image.fromarray(np.dstack([(np.clip(C, 0, 1) * 255).astype(np.uint8), (np.clip(A, 0, 1) * 255).astype(np.uint8)])).save(f'{T.SAI}/mata_{nome}_cor.webp', quality=q, alpha_quality=95, method=4, exact=True)
    Image.fromarray((np.clip(np.dstack([nx, ny, tr]), 0, 1) * 255).astype(np.uint8)).save(f'{T.SAI}/mata_{nome}_rel.jpg', quality=q, subsampling=0)


def secas():
    """Atlas 4 x 2 de folhas caídas (cada uma 512 x 1024)."""
    L = []
    for j in range(2): L.append([np.concatenate(z, 1) for z in zip(*[folha_seca(512, 1024, j * 4 + i) for i in range(4)])])
    C, A, h, t = [np.concatenate(z, 0) for z in zip(*L)]; grava('secas', C, A, h, t, 60)


class Tela:
    def __init__(s, W, H): s.W, s.H = W, H; s.C = np.zeros((H, W, 3), f4); s.A = np.zeros((H, W), f4); s.h = np.zeros((H, W), f4); s.t = np.zeros((H, W), f4)
    def lamina(s, x0, y0, ang, L, W, cor, pont, base=.5, curva=0., z=0., nerv=.5, ondas=0, amp=0., vinco=.35, tr=.9, ram=0):
        """Folhinha: do ponto (x0,y0) na direção ang (y para baixo), comprimento L, meia-largura W."""
        R = int(L + W + 3); ax, ay = max(0, int(x0 - R)), max(0, int(y0 - R)); bx, by = min(s.W, int(x0 + R)), min(s.H, int(y0 + R))
        if bx <= ax or by <= ay: return
        X, Y = np.meshgrid(np.arange(ax, bx, dtype=f4) - x0, np.arange(ay, by, dtype=f4) - y0); c, n = np.cos(ang), np.sin(ang); u = (X * c + Y * n) / L; v = -X * n + Y * c; v = v - curva * L * u * u; uu = u.clip(0, 1)
        pf = uu ** base * (1 - uu) ** .8; pf = pf / (base ** base * .8 ** .8 / (base + .8) ** (base + .8)); w = W * pf * (1 + amp * (np.abs(np.sin(uu * np.pi * ondas)) - .6)) + 1e-3; q = np.abs(v) / w; m = (u > 0) & (u < 1) & (q < 1)
        if not m.any(): return
        mid = np.exp(-(v / (W * .09 + .6)) ** 2); lat = 0
        if ram: f = (uu - q * .16) * ram; lat = np.exp(-(np.abs(f - np.round(f)) / .13) ** 2) * .6
        l = (.82 + .25 * uu - .25 * q * q)[..., None]; k = mistura(cor * 1., pont * 1., uu ** 1.5) * l; k = k * (1 + nerv * .5 * (mid + lat * .7))[..., None]; S = (slice(ay, by), slice(ax, bx)); s.C[S][m] = k[m]; s.A[S][m] = 1; s.h[S][m] = (z + vinco * W * .02 * (q * q) - .1 * mid - .06 * lat + .25 * np.sin(uu * 3) * .3)[m] if np.ndim(lat) else (z + vinco * W * .02 * (q * q) - .1 * mid + .08 * np.sin(uu * 3))[m]; s.t[S][m] = np.clip(tr - .45 * mid - .3 * lat, 0, 1)[m]
    def fio(s, pts, r0, r1, cor):
        for (xa, ya), (xb, yb), k in zip(pts[:-1], pts[1:], np.linspace(0, 1, len(pts) - 1)):
            r = r0 + (r1 - r0) * k; ax, ay = max(0, int(min(xa, xb) - r - 2)), max(0, int(min(ya, yb) - r - 2)); bx, by = min(s.W, int(max(xa, xb) + r + 3)), min(s.H, int(max(ya, yb) + r + 3)); X, Y = np.meshgrid(np.arange(ax, bx, dtype=f4), np.arange(ay, by, dtype=f4)); dx, dy = xb - xa, yb - ya; t = (((X - xa) * dx + (Y - ya) * dy) / (dx * dx + dy * dy + 1e-6)).clip(0, 1); d = np.hypot(X - xa - t * dx, Y - ya - t * dy) / r; m = d < 1
            S = (slice(ay, by), slice(ax, bx)); z = np.sqrt(np.clip(1 - d * d, 0, 1)); s.C[S][m] = (cor * (.6 + .4 * z)[..., None])[m]; s.A[S][m] = 1; s.h[S][m] = (.3 + .15 * z)[m]; s.t[S][m] = .2
    def meio(s):
        f = lambda a: a.reshape(s.H // 2, 2, s.W // 2, 2, *a.shape[2:]).mean((1, 3)); A = f(s.A); return sangra(f(s.C * s.A[..., None]) / np.maximum(A, 1e-3)[..., None], A), A, f(s.h), f(s.t)


def pina(k):
    """Pina de samambaia (2048 x 256): eixo em x, pínulas lobadas dos dois lados."""
    r = rng(800 + k); T = Tela(4096, 512); y0 = 256; n = 42
    for i in range(n):
        u = (i + .4) / n; x = 40 + u * 3960; L = 236 * min(1, (1.03 - u) ** .62 * 1.12) * (.82 + .18 * min(1, u * 8)); 
        for lado in (-1, 1):
            a = lado * (1.30 - .32 * u + r.normal(0, .035)); g = hexa('4f7a28') * r.uniform(.85, 1.15); p = hexa('86a53c') * r.uniform(.85, 1.1)
            if r.random() < .05: g, p = hexa('8a6a2c'), hexa('a8823a')
            T.lamina(x + r.normal(0, 4), y0, a, L * r.uniform(.93, 1.02), 50 * (1.04 - .5 * u), g, p, .28, lado * -.10, r.uniform(0, .2), .6, 9, .22, .5, .95, 9)
    T.fio([(4 + i * 40, y0 + 5 * np.sin(i * .05)) for i in range(100)], 11, 3, hexa('6a5a2a')); return T.meio()


def broto(k):
    """Broto de musgo de lado (256 x 512)."""
    r = rng(830 + k); T = Tela(512, 1024); xs = lambda y: 256 + (1024 - y) ** 1.5 * .002 * (1 if k % 2 else -1) + 6 * np.sin(y * .008 + k); n = 34 + 4 * k; T.fio([(xs(y), y) for y in range(1020, 90, -30)], 9, 4, hexa('6a4a24'))
    for i in range(n):
        u = i / (n - 1); y = 990 - u * 880
        for lado in (-1, 1, 0):
            if lado == 0 and i % 2: continue
            L = (105 + 60 * np.sin(min(1, u * 1.35) * np.pi) ** .7) * r.uniform(.85, 1.12) * (1 if lado else .7); a = -np.pi / 2 + lado * (1.12 - .72 * u ** 2 + r.normal(0, .1)) + (r.normal(0, .3) if not lado else 0); v = ss(0, .35, np.float32(u)); g = mistura(hexa('4a3a18'), hexa('55731f'), float(v)); p = mistura(hexa('6a5a24'), hexa('b4c04a'), float(v)) * r.uniform(.85, 1.1)
            T.lamina(xs(y), y, a, L, 17 * r.uniform(.85, 1.15), g, p, .45, lado * r.uniform(.02, .2), r.uniform(0, .3), .9, tr=1.)
    return T.meio()


def trevo():
    """Folíolo de trevo em coração (512 x 512), base embaixo."""
    N = 1024; x, y = np.meshgrid(np.linspace(-1, 1, N, dtype=f4), np.linspace(1.02, -.02, N, dtype=f4)); a = np.arctan2(x, y + 1e-4); d = np.hypot(x, y); R = .93 * (1 - .30 * np.exp(-(a / .20) ** 2)) * np.cos(np.clip(np.abs(a) * 1.22, 0, 1.57)) ** .5 + nz(N, N, 1.6, 2, 30, 850) * .006; q = d / np.maximum(R, .02); A = (q < 1).astype(f4)
    f = (y - np.abs(x) * .55) * 13; lat = np.exp(-(np.abs(f - np.round(f)) / .10) ** 2) * ss(.02, .12, np.abs(x)); mid = np.exp(-(x / .016) ** 2); b, _, _, _, _ = worley(x * .5 + .5, y, 70, 70, 851); ter = np.exp(-(b / .1) ** 2); C = mistura(hexa('2f5a22'), hexa('5b8a34'), n01(nz(N, N, 1.7, 1, 40, 852)) * .7 + q.clip(0, 1) * .2); chev = np.exp(-((q - .56 - .12 * np.cos(a * 3)) / .10) ** 2); C = mistura(C, hexa('b8cc96'), chev * .55); C = mistura(C, hexa('8fb060'), np.maximum(mid, lat * .6) * .6) * (1 - .12 * ter)[..., None]
    f2 = lambda z: z.reshape(N // 2, 2, N // 2, 2, *z.shape[2:]).mean((1, 3)); A2 = f2(A); return sangra(f2(C), A2), A2, f2(.10 * mid + .07 * lat + .03 * ter + .1 * np.abs(x)), f2(np.clip(.9 - .4 * mid - .3 * lat - .12 * ter, 0, 1))


def leque():
    """Folíolo de avenca (512 x 512), base embaixo, nervuras que se bifurcam."""
    N = 1024; x, y = np.meshgrid(np.linspace(-1, 1, N, dtype=f4), np.linspace(1.02, -.02, N, dtype=f4)); a = np.arctan2(x, y + .02); d = np.hypot(x, y + .02); R = .94 * (1 - .06 * np.abs(np.sin(a * 5.5)) ** .5 - .10 * (np.abs(np.sin(a * 2.2 + .5)) > .985)) + nz(N, N, 1.6, 2, 40, 860) * .006; A = ((d < R) & (np.abs(a) < 1.02 - .12 * d) & (d > .01)).astype(f4); A = np.maximum(A, (np.abs(x) < .02) & (y < .1))
    v = 0
    for lo, hi, m in ((0, .3, 6), (.25, .6, 12), (.55, 1.1, 24)): f = a / 1.02 * m * .5 + .5; v = np.maximum(v, np.exp(-(np.abs(f - np.round(f)) * d / m * 2 / .008) ** 2) * ss(lo - .03, lo + .05, d) * ss(hi + .03, hi - .03, d))
    C = mistura(hexa('4f8a34'), hexa('8cb850'), n01(nz(N, N, 1.7, 1, 40, 861)) * .6 + d * .4); C = mistura(C, hexa('c0d68a'), v * .45); C = mistura(C, hexa('4a3418'), (np.abs(d - R + .03) < .028) * (np.abs(np.sin(a * 5.5)) > .5) * .8)
    f2 = lambda z: z.reshape(N // 2, 2, N // 2, 2, *z.shape[2:]).mean((1, 3)); A2 = f2(A); return sangra(f2(C), A2), A2, f2(.12 * v), f2(np.clip(1 - .4 * v, 0, 1))


def viva(k):
    """Folha viva larga (512 x 1024), base em cima."""
    W, H = 512, 1024; x, s = np.meshgrid(np.linspace(-1, 1, W, dtype=f4), np.linspace(0, 1, H, dtype=f4)); xa = np.abs(x); w = s ** .6 * (1 - s) ** (.75 + .3 * k); w = w / w.max() * .92; t = xa / np.maximum(w, 1e-3); N = 9 + 4 * k; f = (s - .30 * xa + .08 * xa * xa) * N + (x > 0) * .4; d = np.abs(f - np.round(f)); mid = np.exp(-(xa / (.022 * (1.2 - s))) ** 2); sec = np.exp(-(d / .06) ** 2) * ss(1, .8, t); b, _, _, _, _ = worley((x * .5 + .5) * .5, s, 36, 72, 870 + k); ter = np.exp(-(b / .1) ** 2)
    C = mistura(hexa('1f4a20'), hexa('3f6e2c'), n01(nz(W, H, 1.7, 1, 40, 872 + k))); C = mistura(C, hexa('8fae5a'), np.maximum(mid * .8, sec * .45)); C = mistura(C, hexa('8a6a30'), ss(1.5, 2.2, nz(W, H, 1.5, 4, 40, 874 + k)) * .8) * (1 - .14 * ter)[..., None]; A = (t < 1).astype(f4) * (nz(W, H, 1.7, 2, 30, 876 + k) < 2.4)
    return sangra(C, A), A, (.16 * mid + .1 * sec - .10 * np.cos(f * 6.2832) * .5 + .03 * ter).astype(f4), np.clip(.8 - .5 * mid - .4 * sec - .15 * ter, 0, 1)


def plantas():
    """Atlas 2048: y 0..512 duas pinas; 512..1024 quatro brotos, trevo e leque; 1024..2048 duas folhas vivas (x 0..1024) e copa (1024..2048)."""
    N = 2048; C = np.zeros((N, N, 3), f4); A = np.zeros((N, N), f4); h = A.copy(); t = A.copy()
    def poe(x, y, z): H, W = z[1].shape; S = (slice(y, y + H), slice(x, x + W)); C[S], A[S], h[S], t[S] = z
    poe(0, 0, pina(0)); poe(0, 256, pina(1)); [poe(256 * i, 512, broto(i)) for i in range(4)]; poe(1024, 512, trevo()); poe(1536, 512, leque()); poe(0, 1024, viva(0)); poe(512, 1024, viva(1)); poe(1024, 1024, copa()); T = _t(); nx, ny = relevo(h, 45)
    Image.fromarray(np.dstack([(np.clip(C, 0, 1) * 255).astype(np.uint8), (np.clip(A, 0, 1) * 255).astype(np.uint8)])).save(f'{T.SAI}/mata_plantas_cor.webp', quality=90, alpha_quality=95, method=4, exact=True); Image.fromarray((np.clip(np.dstack([nx, ny, t]), 0, 1) * 255).astype(np.uint8)).save(f'{T.SAI}/mata_plantas_rel.jpg', quality=90, subsampling=0)


def copa():
    """Ramo de copa: galhos finos e folhas pequenas, para silhueta e folhagem distante."""
    r = rng(890); T = Tela(2048, 2048)
    def galho(x, y, a, L, esp, niv):
        pts = [(x, y)]; n = 9
        for i in range(n): a += r.normal(0, .13); x += np.cos(a) * L / n; y += np.sin(a) * L / n; pts.append((x, y))
        T.fio(pts, esp, esp * .4, hexa('3a2a1c'))
        for i, (px, py) in enumerate(pts[2:]):
            if niv > 0 and r.random() < .75: galho(px, py, a + r.choice([-1, 1]) * r.uniform(.5, 1.1), L * r.uniform(.35, .6), esp * .5, niv - 1)
            for _ in range(3 if niv < 2 else 0): T.lamina(px, py, a + r.uniform(-1.5, 1.5), r.uniform(60, 125), r.uniform(18, 34), hexa('2f5522') * r.uniform(.7, 1.3), hexa('5a7a34') * r.uniform(.8, 1.2), .7, r.uniform(-.2, .2), r.uniform(0, .3), .5, tr=.9)
    galho(1024, 2040, -1.5708, 1500, 15, 3); [galho(1024 + d * 60, 1900 - 300 * i, -1.57 + d, 1050, 11, 2) for i, d in enumerate((-.9, .9, -.6, .6))]; return T.meio()


def petala(N=1024):
    """R = nervuras em leque que se bifurcam; G = nervuras em rede; B = rugas finas. u através, v da base (0) à ponta (1)."""
    x, s = np.meshgrid(np.linspace(-1, 1, N, dtype=f4), np.linspace(0, 1, N, dtype=f4)); w = nz(N, N, 1.8, 1, 24, 900) * .02; a = (x + w * (.4 + s)); v = np.exp(-(x / .014) ** 2)
    for lo, hi, m, e in ((-.1, .34, 9, .013), (.28, .66, 18, .010), (.60, 1.1, 36, .007)): f = a * m * .5 + .5; q = ss(lo, lo + .1, s) * ss(hi + .04, hi - .04, s); v = np.maximum(v, np.exp(-(np.abs(f - np.round(f)) * 2 / m / e) ** 2) * q)
    b, _, _, _, _ = worley(x * .5 + .5 + w * .4, s + w * .4, 30, 22, 901); b2, _, _, _, _ = worley(x * .5 + .5, s, 90, 70, 902); f = (s - np.abs(x) * .35) * 11; sec = np.exp(-(np.abs(f - np.round(f)) / .05) ** 2); g = np.maximum.reduce([np.exp(-(x / .018) ** 2), sec * .9, np.exp(-(b / .06) ** 2) * .7, np.exp(-(b2 / .1) ** 2) * .3]); ru = n01(fbm(N, 1.3, 4, 400, 3, .5, seed=903) * .6 + nz(N, N, 1.7, 2, 40, 904))
    Image.fromarray((np.clip(np.dstack([v, g, ru]), 0, 1) * 255).astype(np.uint8)).save(f'{_t().SAI}/mata_petala.jpg', quality=92, subsampling=0)


def teia(N=1024):
    """Teia orbicular velha (alfa)."""
    r = rng(910); S = N * 2; T = Tela(S, S); c = S / 2; n = 23; an = np.sort(np.arange(n) * 6.2832 / n + r.normal(0, .05, n)); Rm = S * .49 * r.uniform(.86, 1, n); cor = hexa('d8dcd8'); P = lambda i, d: (c + np.cos(an[i % n]) * d, c + np.sin(an[i % n]) * d)
    for i in range(n): T.fio([P(i, d) for d in np.linspace(6, Rm[i], 12)], 1.6, 1.5, cor)
    d = 50.
    while d < S * .47:
        for i in range(n):
            if r.random() < .10: continue
            a, b = P(i, min(d, Rm[i])), P(i + 1, min(d + (13 if i == n - 1 else 0), Rm[(i + 1) % n])); m = ((a[0] + b[0]) / 2 + (c - (a[0] + b[0]) / 2) * .05, (a[1] + b[1]) / 2 + (c - (a[1] + b[1]) / 2) * .05 + 3); T.fio([a, m, b], 1.25, 1.25, cor)
        d += 13 + d * .012
    for _ in range(260): i = r.integers(n); p = P(i, r.uniform(40, Rm[i])); T.fio([p, (p[0] + 1, p[1] + 1)], r.uniform(2, 6), 3, cor * .8)
    f = lambda a: a.reshape(N, 2, N, 2).mean((1, 3)); A = f(T.A); Image.fromarray((np.dstack([A, A, A, A]) ** .8 * 255).astype(np.uint8)).save(f'{_t().SAI}/mata_teia.png')


def pele(N=1024):
    """Pele do chapéu em coordenada polar (u = volta, v = do centro à borda): R = fibrilas, G = escamas, B = manchas."""
    x, y = grade(N); fib = fbm(N, 1.15, 5, 500, 4., .22, seed=920); b, f1, i, dx, dy = worley(x + fbm(N, 1.6, 2, 60, seed=921) * .006, y + fbm(N, 1.6, 2, 60, seed=922) * .006, 34, 13, 923, .95); esc = ss(.0, .22, b + fib * .03) * (.6 + .4 * ss(-.5, .5, dy)); Image.fromarray((np.clip(np.dstack([n01(fib), n01(esc + fib * .06), n01(fbm(N, 1.7, 2, 120, seed=924))]), 0, 1) * 255).astype(np.uint8)).save(f'{_t().SAI}/mata_pele.jpg', quality=92, subsampling=0)


TODAS = dict(secas=secas, plantas=plantas, petala=petala, teia=teia, pele=pele)
