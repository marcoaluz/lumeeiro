"""Texturas das criaturas do Lumeeiro, todas calculadas aqui -> assets/texturas/heroi_*.png"""
import os, numpy as np, imageio.v3 as iio
from scipy.ndimage import gaussian_filter as gf, distance_transform_edt as edt, map_coordinates
from scipy.spatial import cKDTree
D = os.path.join(os.path.dirname(__file__), "..", "assets", "texturas"); g = np.random.default_rng(7)
def grava(n, a): iio.imwrite(os.path.join(D, "heroi_" + n + ".png"), (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)); print(n, a.shape)
srgb = lambda c: np.where(c <= .0031308, c * 12.92, 1.055 * np.clip(c, 1e-9, None) ** (1 / 2.4) - .055)
ss = lambda a, b, x: (lambda t: t * t * (3 - 2 * t))(np.clip((x - a) / (b - a), 0, 1))
def nuvem(h, w, f, o=5, sem=0):
    """ruído ladrilhável por espectro"""
    r = np.random.default_rng(sem); fy = np.fft.fftfreq(h)[:, None] * h; fx = np.fft.rfftfreq(w)[None] * w; k = np.sqrt(fx * fx + fy * fy); e = np.where(k < f, (k / f) ** 2, (f / np.maximum(k, 1e-6)) ** 1.7) * (k < f * 2 ** o); a = np.fft.irfft2(e * np.exp(1j * r.uniform(0, 6.283, k.shape)), (h, w)); a -= a.mean(); return a / a.std()
def pontos(n, sem, mind):
    r = np.random.default_rng(sem); p = r.random((n * 6, 2)); t = cKDTree(p, boxsize=1); ok = np.ones(len(p), bool)
    for i in range(len(p)):
        if ok[i]: v = np.array(t.query_ball_point(p[i], mind)); ok[v[v > i]] = False
    return p[ok]
def voro(N, p):
    y, x = np.mgrid[0:N, 0:N] / N; d, i = cKDTree(p, boxsize=1).query(np.stack([x.ravel(), y.ravel()], 1), k=2); return d.reshape(N, N, 2), i.reshape(N, N, 2)
def normal(h, f):
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * f; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * f; n = np.stack([-gx, -gy, np.ones_like(h)], -1); return n / np.linalg.norm(n, axis=-1, keepdims=True) * .5 + .5
def pelicula():
    """refletância de um empilhado quitina/melanina (matriz de transferência) -> CIE 1931 -> sRGB. x = cos do ângulo, y = espessura"""
    W, Hh, L = 256, 128, np.linspace(380, 740, 73); c = np.linspace(.0, 1, W)[None, :, None]; t = np.linspace(0, 1, Hh)[:, None, None]; pico = 430 + 235 * t ** 1.08; na, nb = 1.55, 1.74 - .012j; seno = np.sqrt(1 - c * c); ca = np.sqrt(1 - (seno / na) ** 2 + 0j); cb = np.sqrt(1 - (seno / nb) ** 2 + 0j); da = pico / (4 * na); db = pico / (4 * nb.real); lam = L[None, None]
    M = [np.ones((Hh, W, 73), complex), 0j, 0j, np.ones((Hh, W, 73), complex)]
    for i in range(18):
        n, co, d = (nb, cb, db) if i % 2 == 0 else (na, ca, da); f = 2 * np.pi * n * co * d / lam; q = n * co; a, b, e = np.cos(f), 1j * np.sin(f) / q, 1j * np.sin(f) * q; M = [M[0] * a + M[1] * e, M[0] * b + M[1] * a, M[2] * a + M[3] * e, M[2] * b + M[3] * a]
    n0 = 1.45 * np.sqrt(1 - (seno / 1.45) ** 2); ns = 1.56 - .05j; B = M[0] + M[1] * ns; C = M[2] + M[3] * ns; R = np.abs((n0 * B - C) / (n0 * B + C)) ** 2
    G = lambda m, s1, s2: np.exp(-.5 * ((L - m) / np.where(L < m, s1, s2)) ** 2); X = 1.056 * G(599.8, 37.9, 31) + .362 * G(442, 16, 26.7) - .065 * G(501.1, 20.4, 26.2); Y = .821 * G(568.8, 46.9, 40.5) + .286 * G(530.9, 16.3, 31.1); Z = 1.217 * G(437, 11.8, 36) + .681 * G(459, 26, 13.8)
    xyz = np.stack([(R * v).sum(-1) for v in (X, Y, Z)], -1) / Y.sum(); rgb = xyz @ np.array([[3.2406, -1.5372, -.4986], [-.9689, 1.8758, .0415], [.0557, -.2040, 1.0570]]).T
    l = rgb.mean(-1, keepdims=True); rgb = np.clip(rgb + (rgb - l) * .12, .004, None); rgb = rgb / (1 + .25 * rgb) * 1.35; grava("pelicula", srgb(rgb))
def reflexo():
    """estúdio de reflexo: a mata em volta, com luar entre as copas. x = azimute, y = de cima para baixo"""
    H_, W = 512, 1024; y, x = np.mgrid[0:H_, 0:W]; el = np.pi / 2 - (y + .5) / H_ * np.pi; az = (x + .5) / W * 2 * np.pi; d = np.stack([np.cos(el) * np.sin(az), np.sin(el), -np.cos(el) * np.cos(az)], -1); im = np.zeros((H_, W, 3)); s = ss(-.15, .55, d[..., 1])
    im += np.array([.020, .046, .050]) * (1 - s)[..., None] + np.array([.055, .115, .150]) * s[..., None]; im += (np.exp(-((el - .03) / .13) ** 2) * (.7 + .3 * nuvem(H_, W, 5, 2, 3)))[..., None] * np.array([.10, .24, .25]); im *= (1 - .75 * ss(.02, -.35, d[..., 1]))[..., None]
    lua = np.array([.42, .74, -.40]); lua /= np.linalg.norm(lua); c = (d * lua).sum(-1); im += (ss(.80, .93, c))[..., None] * np.array([1.15, 1.45, 1.75]) + (np.exp((c - 1) * 9) * .28)[..., None] * np.array([.6, .9, 1.1])
    for a0, e0, la, le, k in ((3.5, .45, .55, .20, .55), (5.1, .75, .42, .3, .42), (1.7, .95, .35, .22, .40), (4.25, .2, .12, .3, .5), (2.55, .22, .10, .26, .35)): da = np.angle(np.exp(1j * (az - a0))) * np.cos(e0); im += (ss(1.15, .75, np.hypot(da / la, (el - e0) / le)) * k)[..., None] * np.array([.55, 1.0, 1.05])
    n = nuvem(H_, W, 14, 4, 11) + .6 * nuvem(H_, W, 34, 3, 12); folha = ss(.55, .75, n + .35 * np.cos(el)); im *= (1 - .88 * folha * ss(.05, .25, el))[..., None]
    for i in range(15): a0 = g.uniform(0, 6.283); w = g.uniform(.02, .085); da = np.angle(np.exp(1j * (az - a0 - .06 * np.sin(el * 3 + i)))); im *= (1 - .9 * ss(w, w * .75, np.abs(da)) * ss(-.12, -.02, el))[..., None]
    for i in range(26): a0 = g.uniform(0, 6.283); e0 = g.uniform(-.30, .02); r = g.uniform(.008, .03); da = np.angle(np.exp(1j * (az - a0))); im += (np.exp(-((da / r) ** 2 + ((el - e0) / r / .7) ** 2)))[..., None] * (np.array([.25, .95, .75]) if i % 3 else np.array([1.2, .62, .2])) * g.uniform(.5, 1.2)
    im = np.stack([gf(im[..., k], 1.0, mode=("nearest", "wrap")) for k in range(3)], -1); grava("reflexo", (im / 2.0) ** (1 / 2.2))
def poros():
    N = 1024; p = pontos(330, 3, .036); d, i = voro(N, p); r = .0058 + .0028 * np.random.default_rng(5).random(len(p))[i[..., 0]]; cav = ss(1.0, .45, d[..., 0] / r); lab = np.exp(-((d[..., 0] / r - 1.15) / .28) ** 2); q = pontos(9000, 4, .0068); e, _ = voro(N, q); ret = ss(0, .0022, e[..., 1] - e[..., 0]); h = -cav * 4.6 + lab * .8 + ret * .16 + nuvem(N, N, 8, 5, 6) * .5
    for s in range(46): # riscos finos de uso
        a = g.uniform(0, np.pi); L = g.integers(60, 320); x0, y0 = g.integers(0, N, 2); t = np.arange(L); c = g.uniform(-.0012, .0012); xx = (x0 + t * np.cos(a + c * t)).astype(int) % N; yy = (y0 + t * np.sin(a + c * t)).astype(int) % N; h[yy, xx] -= g.uniform(.12, .4)
    h = gf(h, .8, mode="wrap"); n = normal(h, .55); grava("poros_n", np.dstack([n[..., 0], n[..., 1], 1 - cav * .85, np.clip(.5 + .16 * nuvem(N, N, 5, 6, 8) + .07 * (1 - ret), 0, 1)]))
def racha():
    N = 1024; y, x = np.mgrid[0:N, 0:N]; wx, wy = nuvem(N, N, 9, 4, 21) * 9, nuvem(N, N, 9, 4, 22) * 9; o = []
    for n, m, s in ((26, .15, 31), (120, .065, 32)): d, i = voro(N, pontos(n, s, m)); e = d[..., 1] - d[..., 0]; o.append(map_coordinates(e, [y + wy, x + wx], order=1, mode="wrap"))
    ord_ = .5 + .28 * nuvem(N, N, 3, 2, 23); grava("racha", np.dstack([np.clip(o[0] * 22, 0, 1), np.clip(ord_, 0, 1), np.clip(o[1] * 34, 0, 1)]))
def asa():
    H_, W = 512, 1024; v, u = np.mgrid[0:H_, 0:W]; u = u / W; v = v / H_; ve = np.zeros((H_, W)); seg = []
    def linha(pts, w):
        t = np.linspace(0, 1, len(pts)); s = np.linspace(0, 1, 500); xs = np.interp(s, t, [p[0] for p in pts]); ys = gf(np.interp(s, t, [p[1] for p in pts]), 22, mode="nearest"); dd, k = cKDTree(np.stack([xs * 3, ys], 1)).query(np.stack([u.ravel() * 3, v.ravel()], 1), distance_upper_bound=.05); ww = w * (1 - .6 * np.append(s, 1)[k]); return ss(1.25, .7, np.where(np.isinf(dd), 9, dd) / ww).reshape(H_, W)
    for pts, w in (([(0, .06), (.4, .035), (.75, .03), (1, .12)], .034), ([(0, .14), (.3, .16), (.62, .12), (.95, .30)], .020), ([(0, .2), (.25, .30), (.55, .34), (.98, .52)], .017), ([(.02, .26), (.22, .48), (.5, .58), (.85, .82)], .015), ([(.02, .32), (.15, .60), (.35, .78), (.62, .96)], .014), ([(.02, .40), (.08, .66), (.17, .84), (.32, .98)], .012), ([(.34, .335), (.36, .55)], .010), ([(.56, .13), (.58, .34)], .010), ([(.60, .36), (.61, .62)], .010), ([(.20, .31), (.19, .44)], .009), ([(.78, .10), (.80, .42)], .008), ([(.40, .56), (.38, .80)], .008)): ve = np.maximum(ve, linha(pts, w))
    p = np.random.default_rng(9).random((520, 2)) * [3, 1]; d, i = cKDTree(p).query(np.stack([u.ravel() * 3 + .02 * nuvem(H_, W, 8, 3, 40).ravel(), v.ravel()], 1), k=2); cel = ss(.012, .004, d[:, 1] - d[:, 0]).reshape(H_, W); som = np.random.default_rng(2).random(520)[i[:, 0]].reshape(H_, W)
    borda = np.minimum(np.minimum(v, 1 - v), (1 - u) * 2.6); al = ss(0, .012, borda); ve = np.maximum(ve, cel * .42); ve = np.maximum(ve, ss(.022, .008, borda) * .7); grava("asa", np.dstack([ve, np.clip(.5 + .13 * nuvem(H_, W, 4, 3, 41) + .25 * (1 - u), 0, 1), som, al]))
def mariposa():
    """asa de cima (metade esquerda da imagem: anterior; metade direita: posterior). u ao longo da asa, v da frente para trás"""
    N = 1024; v, u = np.mgrid[0:N, 0:N] / N; o = np.zeros((N, N, 4))
    for lado in (0, 1):
        a = (u * 2) % 1; m = (u >= .5) == bool(lado); n1, n2 = nuvem(N, N, 5, 5, 50 + lado), nuvem(N, N, 24, 4, 52 + lado); x = a + .025 * n1 + .02 * np.sin(v * 21 + lado) ; base = np.array([.115, .080, .062]) * (1 + .22 * n2[..., None] * .5 + .25 * n1[..., None] * .4)
        for c, w, cor in ((.18, .020, (.02, .014, .014)), (.34, .016, (.024, .016, .015)), (.40, .012, (.33, .25, .18)), (.72, .026, (.018, .013, .014)), (.765, .013, (.40, .32, .24)), (.90, .02, (.03, .02, .02))): k = np.exp(-((x - c - .05 * np.sin(v * 5 + c * 20)) / w) ** 2)[..., None]; base = base * (1 - k) + np.array(cor) * k
        nerv = np.zeros((N, N))
        for i in range(9): nerv = np.maximum(nerv, np.exp(-((v - (.5 + (i / 8 - .5) * (.25 + .8 * a))) / .0045) ** 2))
        base = base * (1 - .35 * nerv[..., None]); roxo = ss(.55, .9, a) * ss(.2, .8, v); base += roxo[..., None] * np.array([.030, .012, .050]); al = ss(0, .02, np.minimum(np.minimum(v, 1 - v), 1 - a) + .012 * nuvem(N, N, 40, 3, 55) * .5 - .010); o[m] = np.dstack([srgb(np.clip(base, .003, 1)), al])[m]
    grava("mariposa", o)
def trama():
    H_, W = 1024, 512; v, u = np.mgrid[0:H_, 0:W]; u = u / W; v = v / H_; fio = np.sin((u + .012 * nuvem(H_, W, 4, 3, 60)) * 2 * np.pi * 42); tr = np.sin((v + .006 * nuvem(H_, W, 4, 3, 61)) * 2 * np.pi * 74); par = np.sign(np.sin(u * 2 * np.pi * 21) * np.sin(v * 2 * np.pi * 37)); h = np.where(par > 0, .55 + .45 * np.abs(fio), .35 + .45 * np.abs(tr)); s = np.repeat(np.random.default_rng(6).random(W // 3 + 1), 3)[:W]; s = gf(s, .8, mode="wrap"); s = (s - s.min()) / (s.max() - s.min()); fim = .80 + .19 * s; al = np.where(v < .78, 1, ss(.0, .01, fim - v) * ss(.30, .5, s + (1 - v) * 1.6)); lat = np.minimum(u, 1 - u) + .010 * nuvem(H_, W, 30, 3, 62); al *= ss(.012, .03, lat); bur = nuvem(H_, W, 10, 3, 63); al *= 1 - ss(2.3, 2.5, bur) * (v > .35); fiapo = np.clip(.5 + .16 * nuvem(H_, W, 60, 3, 64), 0, 1); grava("trama", np.dstack([np.clip(h * (.75 + .5 * fiapo), 0, 1), np.clip(.5 + .22 * nuvem(H_, W, 3, 3, 65), 0, 1), fiapo, al]))
def fumaca():
    N = 512; o = np.zeros((N * 2, N * 2)); y, x = np.mgrid[-1:1:N * 1j, -1:1:N * 1j]
    for i in range(4): r = np.hypot(x, y) + .09 * nuvem(N, N, 3, 4, 70 + i); o[(i // 2) * N:(i // 2 + 1) * N, (i % 2) * N:(i % 2 + 1) * N] = ss(.80, .05, r) * (.70 + .11 * nuvem(N, N, 4, 4, 80 + i)) * ss(1, .8, np.hypot(x, y))
    grava("fumaca", np.clip(o, 0, 1)); grava("ruido", np.dstack([np.clip(.5 + .2 * nuvem(256, 256, f, 4, 90 + f), 0, 1) for f in (4, 9, 20)]))
if __name__ == "__main__": pelicula(); reflexo(); poros(); racha(); asa(); mariposa(); trama(); fumaca()
