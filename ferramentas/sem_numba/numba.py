"""Substituto local do numba para a oficina: as três funções de mata_geo em numpy puro, mesma conta."""
import numpy as np
prange = range
def _h(i, j, k):
    n = (i * 374761393 + j * 668265263 + k * 2147483647) & 0xffffffff; n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff; return ((n ^ (n >> 16)) & 0xffff) / 65535.0
def ruido3(p, oit=4):
    p = np.asarray(p); out = np.zeros(p.shape[0], np.float32); B = 200000
    for q in range(0, p.shape[0], B):
        P = p[q:q + B].astype(np.float64); a = 1.0; f = 1.0; s = 0.0; t = 0.0
        for o in range(oit):
            X = [P[:, 0] * f + 100.5 + o * 17, P[:, 1] * f + 200.5, P[:, 2] * f + 300.5]; I = [np.floor(x).astype(np.int64) for x in X]; x, y, z = [(lambda d: d * d * (3 - 2 * d))(X[c] - I[c]) for c in range(3)]; i, j, k = I
            v = ((_h(i, j, k) * (1 - x) + _h(i + 1, j, k) * x) * (1 - y) + (_h(i, j + 1, k) * (1 - x) + _h(i + 1, j + 1, k) * x) * y) * (1 - z) + ((_h(i, j, k + 1) * (1 - x) + _h(i + 1, j, k + 1) * x) * (1 - y) + (_h(i, j + 1, k + 1) * (1 - x) + _h(i + 1, j + 1, k + 1) * x) * y) * z
            s = s + a * (v * 2 - 1); t += a; a *= .5; f *= 2.03
        out[q:q + B] = s / t * 1.6
    return out
def dist_seg(P, A, B, ra, rb, G, eu):
    n = P.shape[0]; D = np.full(n, 1e9, np.float32); N = np.zeros((n, 3), np.float32); Q = np.full(n, -1, np.int32); P = np.asarray(P, np.float64)
    for s in range(A.shape[0]):
        if G[s] == eu: continue
        a = A[s].astype(np.float64); ab = B[s].astype(np.float64) - a; p = P - a; t = np.clip(p @ ab / (ab @ ab), 0, 1); d = p - ab * t[:, None]; l = np.sqrt((d * d).sum(1)) + 1e-6; e = l - (float(ra[s]) + (float(rb[s]) - float(ra[s])) * t); m = e < D
        D[m] = e[m]; N[m] = (d[m] / l[m, None]); Q[m] = G[s]
    return D, N, Q
_V = {'_h': _h, 'ruido3': ruido3, 'dist_seg': dist_seg}
def njit(*a, **k):
    def troca(f):
        if f.__name__ not in _V: raise NotImplementedError(f.__name__)
        return _V[f.__name__]
    return troca(a[0]) if a and callable(a[0]) else troca
