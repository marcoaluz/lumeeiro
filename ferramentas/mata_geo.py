"""Ferramentas de malha da oficina da mata: campo de distância suave, tubos, tornos, gravação."""
import json, os
import numpy as np
from numba import njit, prange
from scipy.ndimage import map_coordinates
from PIL import Image
RAIZ = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'); CON = f'{RAIZ}/construido'; TEX = f'{RAIZ}/assets/texturas'
f4 = np.float32; TAU = 2 * np.pi
ALT = np.fromfile(f'{CON}/altura.f32', f4).reshape(1088, 1088)
def alt(x, z, M=None): return map_coordinates(ALT if M is None else M, [np.asarray(z) * 2 + 544, np.asarray(x) * 2 + 544], order=1, mode='nearest')
def ss(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def nrm(v): return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)


@njit(cache=True, fastmath=True)
def _h(i, j, k):
    n = (i * 374761393 + j * 668265263 + k * 2147483647) & 0xffffffff; n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff; return ((n ^ (n >> 16)) & 0xffff) / 65535.0


@njit(cache=True, parallel=True, fastmath=True)
def ruido3(p, oit=4):
    """Ruído de valor fractal em 3D, -1..1."""
    out = np.zeros(p.shape[0], np.float32)
    for n in prange(p.shape[0]):
        a = 1.0; f = 1.0; s = 0.0; t = 0.0
        for o in range(oit):
            x = p[n, 0] * f + 100.5 + o * 17; y = p[n, 1] * f + 200.5; z = p[n, 2] * f + 300.5; i = int(np.floor(x)); j = int(np.floor(y)); k = int(np.floor(z)); x -= i; y -= j; z -= k; x = x * x * (3 - 2 * x); y = y * y * (3 - 2 * y); z = z * z * (3 - 2 * z)
            v = ((_h(i, j, k) * (1 - x) + _h(i + 1, j, k) * x) * (1 - y) + (_h(i, j + 1, k) * (1 - x) + _h(i + 1, j + 1, k) * x) * y) * (1 - z) + ((_h(i, j, k + 1) * (1 - x) + _h(i + 1, j, k + 1) * x) * (1 - y) + (_h(i, j + 1, k + 1) * (1 - x) + _h(i + 1, j + 1, k + 1) * x) * y) * z
            s += a * (v * 2 - 1); t += a; a *= .5; f *= 2.03
        out[n] = s / t * 1.6
    return out


@njit(cache=True, parallel=True, fastmath=True)
def dist_seg(P, A, B, ra, rb, G, eu):
    """Distância de cada ponto ao grupo de segmentos mais próximo, ignorando o grupo eu. Devolve d, normal, grupo."""
    n = P.shape[0]; D = np.full(n, 1e9, np.float32); N = np.zeros((n, 3), np.float32); Q = np.full(n, -1, np.int32)
    for i in prange(n):
        for s in range(A.shape[0]):
            if G[s] == eu: continue
            abx = B[s, 0] - A[s, 0]; aby = B[s, 1] - A[s, 1]; abz = B[s, 2] - A[s, 2]; px = P[i, 0] - A[s, 0]; py = P[i, 1] - A[s, 1]; pz = P[i, 2] - A[s, 2]
            t = min(1., max(0., (px * abx + py * aby + pz * abz) / (abx * abx + aby * aby + abz * abz))); dx = px - abx * t; dy = py - aby * t; dz = pz - abz * t; l = np.sqrt(dx * dx + dy * dy + dz * dz) + 1e-6; d = l - (ra[s] + (rb[s] - ra[s]) * t)
            if d < D[i]: D[i] = d; N[i, 0] = dx / l; N[i, 1] = dy / l; N[i, 2] = dz / l; Q[i] = G[s]
    return D, N, Q


_tx = {}
def textura(nome, u, v):
    """Canal B (altura) de mata_<nome>_rel, com volta."""
    if nome not in _tx: _tx[nome] = np.asarray(Image.open(f'{TEX}/mata_{nome}_rel.jpg'))[..., 2].astype(f4) / 255
    h = _tx[nome]; from scipy.ndimage import gaussian_filter
    if nome + '_b' not in _tx: _tx[nome + '_b'] = gaussian_filter(h, 5, mode='wrap')
    h = _tx[nome + '_b']; n = h.shape[0]; return map_coordinates(h, [np.asarray(v) * n - .5, np.asarray(u) * n - .5], order=1, mode='grid-wrap')


def curva(pts, r, passo):
    """Catmull-Rom centrípeta pelos pontos, raio linear, passo uniforme. Devolve centros, raios, comprimento."""
    p = np.asarray(pts, float); q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]]); C = []; R = []
    for i in range(len(p) - 1):
        t = np.linspace(0, 1, 24, endpoint=i == len(p) - 2)[:, None]; a, b, c, d = q[i:i + 4]; C.append(.5 * (2 * b + (c - a) * t + (2 * a - 5 * b + 4 * c - d) * t ** 2 + (-a + 3 * b - 3 * c + d) * t ** 3)); R.append(r[i] + (r[i + 1] - r[i]) * t[:, 0])
    C = np.vstack(C); R = np.concatenate(R); s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]); n = max(3, int(s[-1] / passo) + 1); u = np.linspace(0, s[-1], n)
    return np.stack([np.interp(u, s, C[:, k]) for k in range(3)], 1), np.interp(u, s, R), u


def quadros(C, cima=(0, 1, 0)):
    """Quadros de transporte paralelo ao longo da curva: (lado, sobe, tangente)."""
    T = nrm(np.gradient(C, axis=0)); a = np.array(cima, float); a = a - T[0] * a.dot(T[0])
    if np.linalg.norm(a) < .2: a = np.array([1., 0, 0]); a -= T[0] * a.dot(T[0])
    U = np.zeros_like(C); U[0] = nrm(a)
    for i in range(1, len(C)): u = U[i - 1] - T[i] * U[i - 1].dot(T[i]); U[i] = u / np.linalg.norm(u)
    return np.cross(U, T), U, T


def faixas(n, m, fecha=False):
    """Índices de uma grade n linhas x m colunas (vértices). fecha não repete coluna."""
    i, j = np.meshgrid(np.arange(n - 1), np.arange(m - 1), indexing='ij'); a = (i * m + j).ravel(); return np.stack([a, a + 1, a + m, a + 1, a + m + 1, a + m], 1).reshape(-1, 3)


class Malha:
    """Acumula pedaços. Vetores: V N UV UV2 C(4) K0 K1 K2(4) e triângulos I."""
    def __init__(s): s.p = []; s.n = 0; s.I = []
    def junta(s, V, N, UV, I, C=None, UV2=None, K0=None, K1=None, K2=None, vira=True):
        V = np.asarray(V, f4).reshape(-1, 3); N = nrm(np.asarray(N, f4).reshape(-1, 3)).astype(f4); n = len(V); I = np.asarray(I).reshape(-1, 3).copy()
        if vira:  # Godot: frente no sentido horário
            g = np.cross(V[I[:, 1]] - V[I[:, 0]], V[I[:, 2]] - V[I[:, 0]]); f = (g * N[I].sum(1)).sum(1) > 0; I[f] = I[f][:, ::-1]
        d = dict(V=V, N=N, UV=np.asarray(UV, f4).reshape(-1, 2), C=np.broadcast_to(np.asarray((1, 1, 1, 1) if C is None else C, f4), (n, 4)))
        for k, x, w in (('UV2', UV2, 2), ('K0', K0, 4), ('K1', K1, 4), ('K2', K2, 4)):
            if x is not None: d[k] = np.broadcast_to(np.asarray(x, f4), (n, w))
        s.p.append(d); s.I.append(I + s.n); s.n += n; return s
    def une(s, o, M=None, b=None):
        """Junta outra malha, girada/escalada por M (3x3) e movida por b."""
        off = s.n; M = np.eye(3) if M is None else M; b = np.zeros(3) if b is None else b
        for d in o.p: e = dict(d); e['V'] = (d['V'] @ M.T + b).astype(f4); e['N'] = nrm(d['N'] @ np.linalg.inv(M)).astype(f4); s.p.append(e); s.n += len(e['V'])
        s.I += [i + off for i in o.I]; return s
    def fecha(s):
        ks = [k for k in ('V', 'N', 'UV', 'UV2', 'C', 'K0', 'K1', 'K2') if all(k in d for d in s.p)]; d = {k: np.concatenate([q[k] for q in s.p]) for k in ks}; I = np.concatenate(s.I); usados = np.zeros(s.n, bool); usados[I.ravel()] = True; m = np.cumsum(usados) - 1; d = {k: v[usados] for k, v in d.items()}; d['I'] = m[I].astype(np.int32); return d


def torno(M, C, R, ns, uvn=1, uvc=9., desl=None, cor=None, uv2=None, tampa=False, cima=(0, 1, 0)):
    """Tubo simples (galhos, hastes). R [n] ; desl(θ, s, R) opcional."""
    L, U, T = quadros(C, cima); th = np.linspace(0, TAU, ns + 1); s = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]); TH, S = np.meshgrid(th, s); RR = R[:, None] + (desl(TH, S, R[:, None]) if desl else 0) * np.ones_like(TH)
    d = L[:, None] * np.cos(TH)[..., None] + U[:, None] * np.sin(TH)[..., None]; V = C[:, None] + d * RR[..., None]; dr = np.gradient(R, s + np.arange(len(s)) * 1e-9)[:, None, None]; N = d - T[:, None] * dr; uv = np.stack([TH / TAU * uvn, S / uvc], -1)
    M.junta(V, N, uv, faixas(len(C), ns + 1), C=None if cor is None else (cor(TH, S / s[-1]) if callable(cor) else cor), UV2=uv2); return V, N


def grava(nome, grupo, extras=None):
    """grupo {nome: {superfície: dict}} -> construido/<nome>.bin + .json"""
    ind = {}; f = open(f'{CON}/{nome}.bin', 'wb'); pos = 0
    def poe(a): nonlocal pos; b = np.ascontiguousarray(a).tobytes(); f.write(b); r = [pos, len(b)]; pos += len(b); return r
    for k, sup in grupo.items(): ind[k] = [{q: poe(v.astype(np.int32 if q == 'I' else f4)) for q, v in d.items() if q != '_lod'} | {'lod': bool(d.get('_lod', True))} for d in sup]
    ex = {k: poe(np.asarray(v, f4)) for k, v in (extras or {}).items()}; json.dump(dict(malhas=ind, extras=ex), open(f'{CON}/{nome}.json', 'w')); f.close(); t = sum(len(d['I']) for g in grupo.values() for d in g); v = sum(len(d['V']) for g in grupo.values() for d in g); print(nome, len(grupo), 'malhas', v, 'vértices', t, 'triângulos', round(pos / 1e6, 1), 'MB', flush=True)
