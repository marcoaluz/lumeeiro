"""Ruídos e carimbos sem costura para as texturas da mata (numpy + numba)."""
import numpy as np
from numba import njit, prange
from scipy.ndimage import gaussian_filter, map_coordinates
from scipy.spatial import cKDTree


def rng(s): return np.random.default_rng(s)


def fbm(n, beta=1.8, lo=1, hi=1e9, ax=1.0, ay=1.0, seed=0, ny=None):
    """Ruído de Fourier periódico. ax/ay > 1 encurta a correlação naquele eixo. Média 0, desvio 1."""
    ny = ny or n
    r = rng(seed)
    w = np.fft.rfft2(r.standard_normal((ny, n)).astype(np.float32))
    fy = np.fft.fftfreq(ny, 1 / ny)[:, None]; fx = np.fft.rfftfreq(n, 1 / n)[None]
    f = np.sqrt((fx / ax) ** 2 + (fy / ay) ** 2)
    a = np.where((f >= lo) & (f <= hi), 1 / np.maximum(f, 1e-3) ** beta, 0)
    a *= np.exp(-(f / (hi if hi < 1e8 else n)) ** 4)
    z = np.fft.irfft2(w * a, (ny, n)).astype(np.float32)
    return (z - z.mean()) / (z.std() + 1e-9)


def ss(a, b, x):
    t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)


def mistura(a, b, t):
    cor = np.ndim(a) in (1, 3) or np.ndim(b) in (1, 3)
    return a + (b - a) * (t[..., None] if cor and np.ndim(t) == 2 else t)


def grade(n, ny=None):
    ny = ny or n
    return np.meshgrid((np.arange(n, dtype=np.float32) + .5) / n, (np.arange(ny, dtype=np.float32) + .5) / ny)


def worley(x, y, nx, ny, seed, jit=.9, k=3):
    """Células periódicas nx por ny em x,y (0..1, podem vir deformados). Devolve distância à borda, f1, id, (dx, dy) ao centro; em unidade de célula."""
    r = rng(seed); gx, gy = np.meshgrid(np.arange(nx), np.arange(ny))
    p = np.stack([(gx + .5 + (r.random(gx.shape) - .5) * jit).ravel() % nx, (gy + .5 + (r.random(gx.shape) - .5) * jit).ravel() % ny], 1)
    q = np.stack([(x.ravel() * nx) % nx, (y.ravel() * ny) % ny], 1)
    d, i = cKDTree(p, boxsize=[nx, ny]).query(q, k=k, workers=2)
    borda = np.full(len(q), 9., np.float32); a = p[i[:, 0]]
    for j in range(1, k):
        ab = p[i[:, j]] - a; ab -= np.round(ab / [nx, ny]) * [nx, ny]
        borda = np.minimum(borda, (d[:, j] ** 2 - d[:, 0] ** 2) / (2 * np.linalg.norm(ab, axis=1) + 1e-6))
    dl = q - a; dl -= np.round(dl / [nx, ny]) * [nx, ny]
    s = x.shape
    return borda.reshape(s).astype(np.float32), d[:, 0].reshape(s).astype(np.float32), i[:, 0].reshape(s), dl[:, 0].reshape(s).astype(np.float32), dl[:, 1].reshape(s).astype(np.float32)


def borra(h, s): return gaussian_filter(h, s, mode='wrap')


def ruga(h, dx, dy):
    """Amostra h deslocado (em pixels), com volta."""
    yy, xx = np.mgrid[0:h.shape[0], 0:h.shape[1]].astype(np.float32)
    return map_coordinates(h, [yy + dy, xx + dx], order=1, mode='grid-wrap')


def cavidade(h, escalas=(2, 6, 18, 50), k=6.):
    """Oclusão falsa por diferença de borrões."""
    o = np.ones_like(h)
    for s in escalas: o *= np.exp(-np.maximum(0, borra(h, s) - h) * k)
    return o


def relevo(h, forca):
    """Inclinações -dh/du e -dh/dv (forca = altura em pixels) -> normal x,y 0..1."""
    dx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * .5 * forca; dy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * .5 * forca
    l = np.sqrt(dx * dx + dy * dy + 1)
    return -dx / l * .5 + .5, -dy / l * .5 + .5


@njit(cache=True, fastmath=True)
def carimbar(H, C, M, lib, par, cor):
    """lib [K,S,S,5] = altura, máscara, r, g, b. par [N,8] = cx, cy, rot, meia-largura, meia-altura (px), z0, amplitude, sprite. cor [N,3]. M recebe o id do carimbo."""
    ny, nx = H.shape; S = lib.shape[1]
    for n in range(par.shape[0]):
        cx, cy, rot, hx, hy, z0, amp = par[n, 0], par[n, 1], par[n, 2], par[n, 3], par[n, 4], par[n, 5], par[n, 6]; k = int(par[n, 7])
        c, s = np.cos(rot), np.sin(rot); R = int(np.ceil(abs(hx * c) + abs(hy * s))) + 1; Q = int(np.ceil(abs(hx * s) + abs(hy * c))) + 1
        for j in range(-Q, Q + 1):
            for i in range(-R, R + 1):
                u = (i * c + j * s) / hx; v = (-i * s + j * c) / hy
                if abs(u) >= 1 or abs(v) >= 1: continue
                fx = (u * .5 + .5) * (S - 1); fy = (v * .5 + .5) * (S - 1); ix = int(fx); iy = int(fy); fx -= ix; fy -= iy
                ix1 = min(ix + 1, S - 1); iy1 = min(iy + 1, S - 1)
                w0, w1, w2, w3 = (1 - fx) * (1 - fy), fx * (1 - fy), (1 - fx) * fy, fx * fy
                m = lib[k, iy, ix, 1] * w0 + lib[k, iy, ix1, 1] * w1 + lib[k, iy1, ix, 1] * w2 + lib[k, iy1, ix1, 1] * w3
                if m < .5: continue
                h = z0 + amp * (lib[k, iy, ix, 0] * w0 + lib[k, iy, ix1, 0] * w1 + lib[k, iy1, ix, 0] * w2 + lib[k, iy1, ix1, 0] * w3)
                x = (int(cx) + i) % nx; y = (int(cy) + j) % ny
                if h > H[y, x]:
                    H[y, x] = h; M[y, x] = n
                    for q in range(3): C[y, x, q] = cor[n, q] * (lib[k, iy, ix, 2 + q] * w0 + lib[k, iy, ix1, 2 + q] * w1 + lib[k, iy1, ix, 2 + q] * w2 + lib[k, iy1, ix1, 2 + q] * w3)
