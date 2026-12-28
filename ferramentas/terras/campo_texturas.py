"""Texturas do Campo de Sol (assets/texturas/campo_*). Uso: python3 campo_texturas.py [petalas relva ceu gaviao]"""
import sys, os, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from mata_ruido import *
from mata_texturas import n01, hexa, lib_fibras, lib_folhinhas, espalha, disco, carimbar
from PIL import Image, ImageDraw, ImageFilter
SAI = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'texturas'); f4 = np.float32
def salva(nome, a, q=90): Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(f'{SAI}/campo_{nome}', quality=q, **({'subsampling': 0} if nome.endswith('jpg') else {}))
def linha(d, l): return np.exp(-(d / l) ** 2)


def petalas(N=1024):
    """Atlas 2x2: R nervura, G quanto a luz atravessa (células), B relevo. v = 0 na base. (0,0) fita de margarida e girassol; (1,0) papoula; (0,1) campânula; (1,1) folha áspera."""
    x, y = grade(N); A = np.zeros((2 * N, 2 * N, 3), f4); X = x * 2 - 1; cel = n01(fbm(N, .9, 30, 420, seed=1)); mancha = n01(fbm(N, 1.7, 1, 30, seed=2)); fio = fbm(N, 1.1, 3, 500, 4., .12, seed=3)
    # fita: sete gomos ao comprido, nervuras finas paralelas que se bifurcam
    w = X + fbm(N, 2., 1, 20, 1, .35, seed=4) * .012; k = w * 4.2; gomo = np.cos((k - np.round(k)) * np.pi) ** 1.; f1 = np.abs(k - np.floor(k) - .5); v1 = linha(.5 - f1, .035) * (1 - .4 * y); k2 = w * 17 + .3 * np.sin(y * 5); f2 = np.abs(k2 - np.round(k2)); v2 = linha(f2, .13) * (.35 + .25 * ss(.2, .9, y)); k3 = w * 33 + .4; v3 = linha(np.abs(k3 - np.round(k3)), .22) * ss(.35, .8, y) * .25; ve = np.clip(v1 * .9 + v2 + v3, 0, 1)
    h = .55 * gomo ** .6 + .10 * n01(fio) - .16 * v1 - .06 * v2 + .06 * cel; A[:N, :N] = np.dstack([ve, .55 + .3 * cel + .25 * mancha - .1 * gomo, h * .85 + .1])
    # papoula: leque de nervuras que saem da base, papel amassado
    r = np.hypot(X * .62, y + .10); a = np.arctan2(X * .62, y + .10) + fbm(N, 1.9, 1, 60, seed=5) * .022; ve = 0 * x
    for n, r0, l in ((9, .0, .075), (18, .30, .085), (36, .55, .10), (72, .8, .12)): q = a / 1.45 * n; ve = np.maximum(ve, linha(np.abs(q - np.round(q)), l / np.maximum(r, .12) ** .3) * ss(r0 - .05, r0 + .15, r) * (.95 - .6 * r0))
    b, f_, i_, _, _ = worley(x + fbm(N, 1.6, 2, 60, seed=6) * .02, y + fbm(N, 1.6, 2, 60, seed=7) * .02, 34, 30, 8, .95); ve = np.maximum(ve, linha(b, .05) * .30); am = np.abs(fbm(N, 1.5, 2, 70, 1.6, .5, seed=9)); am2 = np.abs(fbm(N, 1.35, 5, 160, 2.2, .35, seed=10)); ruga_ = n01(-am - .6 * am2)
    A[:N, N:] = np.dstack([ve, .45 + .35 * cel + .35 * mancha - .25 * ruga_, .75 * ruga_ + .2 * n01(fbm(N, 1.8, 1, 20, seed=11)) - .12 * ve])
    # campânula: três nervuras mestras e rede
    ve = linha(X, .018 + .02 * (1 - y)); ve = np.maximum(ve, linha(np.abs(X) - .42 - .12 * y, .016) * .8); ve = np.maximum(ve, linha(np.abs(X) - .74 - .10 * y, .013) * .6); q = (y - np.abs(X) * .55) * 11 + fbm(N, 1.8, 2, 30, seed=12) * .12; ve = np.maximum(ve, linha(np.abs(q - np.round(q)), .055) * .55 * ss(.02, .1, np.abs(X))); b, _, _, _, _ = worley(x, y, 44, 44, 13, .9); ve = np.maximum(ve, linha(b, .06) * .4)
    A[N:, :N] = np.dstack([ve, .5 + .35 * cel + .3 * mancha, .35 + .25 * n01(fbm(N, 1.6, 2, 60, seed=14)) + .35 * ve + .1 * cel])
    # folha áspera de girassol: mestra, secundárias em arco, terciárias, bolhas entre elas, pelos
    ve = linha(X, .022 * (1.25 - y)); q = (y - np.abs(X) ** 1.25 * .42) * 8.5 + .15; d2 = np.abs(q - np.round(q)); ve2 = linha(d2, .05) * ss(.0, .05, np.abs(X)); t = (np.abs(X) + q * .04) * 13 + fbm(N, 1.6, 2, 50, seed=15) * .35; ve3 = linha(np.abs(t - np.round(t)), .09) * .45; b, _, _, _, _ = worley(x + fbm(N, 1.5, 4, 90, seed=16) * .008, y, 52, 52, 17, .95); ve4 = linha(b, .07) * .4; ve = np.clip(np.maximum.reduce([ve, ve2 * .85, ve3, ve4]), 0, 1); bol = np.clip(b * 1.7, 0, 1) ** .6 * (.4 + .6 * np.clip(d2 * 3, 0, 1)); poros = np.zeros((N, N), f4); g = rng(18); poros[g.integers(0, N, 5200), g.integers(0, N, 5200)] = 1; poros = borra(poros, 1.3) * 9
    A[N:, N:] = np.dstack([ve, .45 + .3 * mancha + .25 * bol, .12 + .6 * bol + .3 * np.maximum(ve2, linha(X, .03)) + np.clip(poros, 0, .4)]); salva('petalas.jpg', A, 88)


def lib_laminas(k, S, seed):
    """Pedaços de folha de capim deitada: tira comprida com vinco central, pontas rasgadas."""
    x, y = disco(S); o = np.zeros((k, S, S, 5), f4)
    for i in range(k):
        r = rng(seed + i); cx = r.normal(0, .35) * (y * y - .3) + r.normal(0, .15) * np.sin(y * 3 + r.uniform(0, 7)); w = r.uniform(.10, .24) * (1 - .8 * ss(-.2, 1., y)) + .01; d = (x - cx) / w; fio = np.cos(d * 9) * .06
        o[i, ..., 0] = .35 + .22 * np.abs(d) - .3 * d * d * .4 + fio; o[i, ..., 1] = (np.abs(d) < 1) & (np.abs(y) < .98); l = .80 + .16 * np.cos(d * 9) - .25 * linha(d, .12) + .22 * (y * .5 + .5) + .12 * d; o[i, ..., 2:] = l[..., None] * (1 + .10 * np.dstack([y, 0 * y, -y]))
    return o


def relva(N=2048):
    """Chão do campo: palha trançada, folhas de capim verdes e secas, terra clara nas frestas. 1 volta = 8 unidades."""
    r = rng(21); H = (fbm(N, 2.1, 2, 50, seed=22) * 16 + fbm(N, 1.4, 20, 400, seed=23) * 2).astype(f4); Hb = borra(H, 5); C = np.empty((N, N, 3), f4); C[:] = mistura(hexa('4a3018'), hexa('7a5530'), n01(fbm(N, 1.5, 2, seed=24))); M = np.zeros((N, N), np.int64); L = lib_laminas(30, 220, 500); fo = lib_folhinhas(20, 140, 540); verde = n01(fbm(N, 1.7, 1, 14, seed=25))
    from mata_texturas import lib_graos
    g = lib_graos(12, 48, 560); p = espalha(r, 9000, N, (3, 13), (.7, 1), 0, .8, 0, 12); p[:, 5] = Hb[p[:, 1].astype(int) % N, p[:, 0].astype(int) % N] - 3; carimbar(H, C, M, g, p, (np.array([hexa(c) for c in ('6a4a2a', '8a6238', '4a331e', '9a7a50')])[r.integers(0, 4, 9000)]).astype(f4))
    palha = [hexa(c) for c in ('c9b06a', 'a98f50', 'd8c78a', '8a7440', 'b89a58')]; vivo = [hexa(c) for c in ('7f9a2e', '6a8a2a', '93a83a', '55762a', 'a8b04a')]
    for cam, (n, tam, z) in enumerate(((5200, (60, 150), 4), (4200, (60, 170), 12), (2600, (50, 190), 20))):
        p = espalha(r, n, N, tam, (.8, 1.25), 0, .10, 0, 30); iy, ix = p[:, 1].astype(int) % N, p[:, 0].astype(int) % N; p[:, 5] = Hb[iy, ix] + z + r.normal(0, 3, n); v = verde[iy, ix] + r.normal(0, .25, n) > (.62 - .12 * cam); c = np.where(v[:, None], np.array(vivo)[r.integers(0, 5, n)], np.array(palha)[r.integers(0, 5, n)]) * r.normal(1., .13, (n, 1)); carimbar(H, C, M, L, p, c.astype(f4))
    p = espalha(r, 260, N, (14, 60), (.6, 1.1), 0, .25, 0, 20); p[:, 5] = Hb[p[:, 1].astype(int) % N, p[:, 0].astype(int) % N] + 26; carimbar(H, C, M, fo, p, (np.array([hexa(c) for c in ('a8703a', '8a5a30', 'c9924e')])[r.integers(0, 3, 260)]).astype(f4))
    o = cavidade(H / 30, (3, 10, 30), 2.0); C *= (.22 + .92 * o)[..., None]; h = n01(H, .5, 99.7); nx, ny = relevo(H, .8)
    salva('relva_cor.jpg', C, 85); salva('relva_rel.jpg', np.dstack([nx, ny, h]), 84)


@njit(cache=True, fastmath=True)
def _tri(T, x, y, z):
    n = T.shape[0]; i = int(np.floor(x)); j = int(np.floor(y)); k = int(np.floor(z)); x -= i; y -= j; z -= k; a, b, c = i % n, j % n, k % n; a1, b1, c1 = (a + 1) % n, (b + 1) % n, (c + 1) % n
    return ((T[a, b, c] * (1 - z) + T[a, b, c1] * z) * (1 - y) + (T[a, b1, c] * (1 - z) + T[a, b1, c1] * z) * y) * (1 - x) + ((T[a1, b, c] * (1 - z) + T[a1, b, c1] * z) * (1 - y) + (T[a1, b1, c] * (1 - z) + T[a1, b1, c1] * z) * y) * x


@njit(cache=True, fastmath=True)
def _dens(T, W, E, G, L, x, y, z):
    """Cúmulos feitos de bolas (E: x y z raio) roídas por ruído de células; base chata."""
    i = int((x + 24000.) / 400.); j = int((z + 24000.) / 400.)
    if i < 0 or j < 0 or i >= 120 or j >= 120: return -1.
    a = G[i, j, 0]; n = G[i, j, 1]
    if n == 0: return -1.
    m = 0.; q = 0.
    for k in range(a, a + n):
        e = L[k]; dx = x - E[e, 0]; dy = (y - E[e, 1]) * 1.12; dz = z - E[e, 2]; d = 1. - np.sqrt(dx * dx + dy * dy + dz * dz) / E[e, 3]
        if d > 0.: q += d * d; m = max(m, d)
    if m <= 0.: return 0.
    m = min(1., np.sqrt(q) * 1.1); f = _tri(W, x / 23., y / 23., z / 23.) * .50 + _tri(W, x / 9.1 + 9., y / 9.1, z / 9.1) * .30 + _tri(W, x / 3.7 + 31., y / 3.7, z / 3.7) * .20
    b = min(1., max(0., (y - 1000. - 60. * f) / 70.)); return min(1., max(0., (m * 2.0 - (1. - f) * 1.65 - .02) * 4.)) * b


@njit(cache=True, parallel=True, fastmath=True)
def _marcha(T, W, E, G, Li, NX, NY, sol, emax):
    out = np.zeros((NY, NX, 3), np.float32)
    for j in prange(NY):
        el = (1 - (j + .5) / NY) ** 1.6 * emax + .012; ce = np.cos(el); se = np.sin(el)
        for i in range(NX):
            az = (i + .5) / NX * 2 * np.pi; dx = np.sin(az) * ce; dz = -np.cos(az) * ce; t0 = 990. / se; t1 = min(3200. / se, 23500. / ce)
            if t0 > t1: continue
            cosg = dx * sol[0] + se * sol[1] + dz * sol[2]; fase = .62 + .5 * max(0., cosg) ** 5 + 1.3 * max(0., cosg) ** 30; T_ = 1.; L = 0.; A = 0.; D = 0.; t = t0 + 40. * ((i * .7548776662 + j * .5698402909) % 1.); k = 0
            while t < t1 and T_ > .012 and k < 900:
                k += 1; x = dx * t; y = se * t; z = dz * t; d = _dens(T, W, E, G, Li, x, y, z); st = 150. if d < 0. else max(16., t * .0045)
                if d > .001:
                    s = 0.; q = 30.
                    for m in range(6): s += max(0., _dens(T, W, E, G, Li, x + sol[0] * q, y + sol[1] * q, z + sol[2] * q)) * q * .8; q *= 1.8
                    od = d * st * .016; tr = np.exp(-od); luz = (np.exp(-s * .0085) * .80 + np.exp(-s * .0017) * .34) * (1. - .45 * np.exp(-d * 5.)); amb = .34 + .66 * min(1., (y - 1000.) / 900.); L += T_ * (1 - tr) * luz * fase; A += T_ * (1 - tr) * amb; D += T_ * (1 - tr) * t; T_ *= tr
                t += st
            cob = 1 - T_; ar = np.exp(-D / max(cob, .03) / 17000.); out[j, i, 0] = L / max(cob, .03); out[j, i, 1] = A / max(cob, .03); out[j, i, 2] = cob * ar ** .55
    return out


def ceu(NX=4096, NY=1024):
    """Panorama de cúmulos: R luz do sol na nuvem (metade da escala = 1), G luz do céu, B cobertura. u = azimute a partir de -Z para +X; v = 1 no horizonte, 0 a 75 graus."""
    n = 64; r = rng(31); T = np.zeros((n, n, n), f4); W = np.zeros((n, n, n), f4); g = np.stack(np.meshgrid(*[np.arange(n, dtype=f4)] * 3, indexing='ij'), -1).reshape(-1, 3)
    for c, a in ((110, .62), (620, .38)): p = r.random((c, 3)) * n; d, _ = cKDTree(p, boxsize=n).query(g, workers=2); d = d / (n / c ** (1 / 3)); W += a * np.clip(1 - d * 1.2, 0, 1).reshape(n, n, n).astype(f4)
    W = n01(W.reshape(n * n, n), .5, 99.5).reshape(n, n, n); az, el = np.arctan2(.40, .915), np.radians(26); sol = np.array([np.sin(az) * np.cos(el), np.sin(el), -np.cos(az) * np.cos(el)], f4); E = []; postos = []
    for i in range(900):
        if len(postos) >= 82: break
        a = r.uniform(0, 2 * np.pi); D = 2600 + 16500 * r.random() ** .75; s = r.uniform(520, 1500) * (1. if D > 5000 else .7); x, z = np.sin(a) * D, -np.cos(a) * D
        if abs((a - az + np.pi) % (2 * np.pi) - np.pi) < .36 and D < 8000: continue
        if any(np.hypot(x - q[0], z - q[1]) < (s + q[2]) * 1.15 for q in postos): continue
        postos.append((x, z, s)); eixo = r.uniform(0, np.pi); al = r.uniform(1.5, 2.5); alto = s * r.uniform(.45, 1.05)
        for k in range(int(r.uniform(26, 58))):
            u = r.normal(0, .36, 2).clip(-1, 1); q = min(1., float(np.hypot(*u))); ex = u[0] * s * al; ey = u[1] * s / al ** .5; sobe = (1 - q * q) * alto * r.random() ** .7; ra = s * r.uniform(.30, .62) * (1.1 - .6 * q) * (1 - .30 * sobe / max(alto, 1)); E.append((x + ex * np.cos(eixo) - ey * np.sin(eixo), 1000 + ra * .22 + sobe, z + ex * np.sin(eixo) + ey * np.cos(eixo), ra))
    E = np.array(E, np.float64); G = np.zeros((120, 120, 2), np.int64); L = []
    for i in range(120):
        for j in range(120): cx = i * 400. - 24000 + 200; cz = j * 400. - 24000 + 200; q = np.flatnonzero((np.abs(E[:, 0] - cx) < E[:, 3] + 200) & (np.abs(E[:, 2] - cz) < E[:, 3] + 200)); G[i, j] = (len(L), len(q)); L += q.tolist()
    P = _marcha(T, W, E, G, np.array(L, np.int64), NX, NY, sol, np.radians(75)); print('luz', np.percentile(P[..., 0][P[..., 2] > .5], [5, 50, 95, 99.8]), 'cobre', (P[..., 2] > .5).mean()); P[..., 0] *= .5; m = P[..., 2] < .02
    for k in (0, 1): z = P[..., k].copy(); w = (~m).astype(f4); P[..., k] = np.where(m, gaussian_filter(z * w, 6, mode=('nearest', 'wrap')) / np.maximum(gaussian_filter(w, 6, mode=('nearest', 'wrap')), 1e-3), z)
    P = np.stack([gaussian_filter(P[..., k], .7, mode=('nearest', 'wrap')) for k in range(3)], -1); salva('ceu.jpg', P, 91)


def gaviao(S=1536):
    """Silhueta de gavião planando, de cima: asas largas com dedos nas pontas e cauda em leque. Cabeça para cima."""
    im = Image.new('L', (S, S), 0); d = ImageDraw.Draw(im); C = S / 2; E = S * .485
    def cat(p, k=20):
        p = np.array(p, float); p = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); o = []
        for i in range(1, len(p) - 2):
            for t in np.linspace(0, 1, k, endpoint=False): a, b, c, e = p[i - 1:i + 3]; o.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - e) * t * t + (3 * b - a - 3 * c + e) * t ** 3))
        return np.array(o + [p[-2]])
    def pena(x, y, comp, larg, ang): t = np.linspace(0, 1, 16); w = larg * np.sin(np.pi * np.clip(t * .86 + .10, 0, 1)) ** .5; c, s = np.cos(ang), np.sin(ang); px = np.concatenate([t * comp, t[::-1] * comp]); py = np.concatenate([w, -w[::-1]]); return [(C + (x + a * c - b * s) * E, C + (y + a * s + b * c) * E) for a, b in zip(px, py)]
    for l in (-1, 1):
        fr = cat([(0, -.16), (.10, -.20), (.24, -.27), (.42, -.30), (.58, -.24), (.70, -.15)]); tr = cat([(.70, -.02), (.58, .06), (.44, .13), (.28, .16), (.14, .16), (0, .18)]); d.polygon([(C + l * x * E, C + y * E) for x, y in np.vstack([fr, tr])], fill=255)
        for k in range(8): t = k / 7; a = -.42 + t * 1.45; d.polygon([(2 * C - x if l < 0 else x, y) for x, y in pena(.54 + .10 * (1 - t), -.19 + .17 * t, .45 - .20 * t, .026 + .006 * t, a)], fill=255)
        for k in range(4): d.polygon([(2 * C - x if l < 0 else x, y) for x, y in pena(0, .10, .54, .055, np.pi / 2 - .07 - .115 * k)], fill=255)
    d.ellipse((C - .105 * E, C - .30 * E, C + .105 * E, C + .30 * E), fill=255); d.ellipse((C - .075 * E, C - .40 * E, C + .075 * E, C - .16 * E), fill=255); d.polygon([(C - .03 * E, C - .38 * E), (C, C - .45 * E), (C + .03 * E, C - .38 * E)], fill=255); im.filter(ImageFilter.GaussianBlur(2.5)).resize((512, 512), Image.LANCZOS).save(f'{SAI}/campo_gaviao.png')


TODAS = dict(petalas=petalas, relva=relva, ceu=ceu, gaviao=gaviao)
if __name__ == '__main__':
    for n in (sys.argv[1:] or TODAS): t = time.time(); TODAS[n](); print(n, round(time.time() - t, 1), 's', flush=True)
