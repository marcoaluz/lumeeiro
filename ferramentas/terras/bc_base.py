"""Base da oficina do Brejo e da Copa: aproveita as ferramentas da mata (mata_geo, mata_formas, mata_plantas, mata_ruido) trocando o relevo e os obstáculos pelos da terra pedida.
Uso: from bc_base import *; abre('brejo')"""
import json, os, sys, tempfile
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(AQUI, '..')); sys.path.insert(0, AQUI)
_le = np.fromfile; np.fromfile = lambda p, *a, **k: _le(p, *a, **k) if os.path.exists(p) else np.zeros(1088 * 1088, np.float32)   # a mata pode não ter sido exportada nesta cópia
import mata_geo; np.fromfile = _le
_con = mata_geo.CON; _t = tempfile.mkdtemp(); open(f'{_t}/obs.json', 'w').write('[]'); mata_geo.CON = _t
import mata_formas as mf; mata_geo.CON = _con; os.remove(f'{_t}/obs.json'); os.rmdir(_t)
import mata_plantas as mp
from mata_geo import *
CON = _con; TRONCO, RAIZ_, TORA, COGUMELO, PEDRA, TALO = range(6); R = np.random.default_rng; hx = mp.hx


def abre(terra):
    """Põe o relevo da terra em mata_geo.ALT (usado por alt()) e devolve o mapa."""
    mata_geo.ALT = np.fromfile(f'{CON}/{terra}_altura.f32', np.float32).reshape(1088, 1088); return json.load(open(f'{CON}/{terra}_mapa.json'))


def grade_mundo(passo=.5):
    n = int(544 / passo); g = (np.arange(n) - n / 2) * passo; return np.meshgrid(g, g)


def normais(V, I):
    """Normais suaves por triângulo (para superfícies deslocadas)."""
    g = np.cross(V[I[:, 1]] - V[I[:, 0]], V[I[:, 2]] - V[I[:, 0]]); N = np.zeros_like(V)
    for k in range(3): np.add.at(N, I[:, k], g)
    return nrm(N)


def grade_n(P):
    """Normais de uma grade [n,m,3] por diferenças."""
    a = np.gradient(P, axis=0); b = np.gradient(P, axis=1); return nrm(np.cross(a, b))


class Semeia:
    """Junta instâncias (transformação 3x4 + 4 acasos) e separa em setores, no mesmo formato da mata."""
    def __init__(s, semente): s.r = R(semente); s.M = {}
    def poe(s, nome, p, up, esc, cus=None, yaw=None, frente=None):
        p = np.asarray(p, float).reshape(-1, 3); n = len(p)
        if n == 0: return
        r = s.r; up = nrm(np.broadcast_to(np.asarray(up, float), (n, 3)).copy()); yaw = r.uniform(0, TAU, n) if yaw is None else np.broadcast_to(yaw, (n,)); a = np.stack([np.cos(yaw), 0 * yaw, np.sin(yaw)], 1) if frente is None else np.broadcast_to(np.asarray(frente, float), (n, 3)); z = a - up * (a * up).sum(1, keepdims=True); ruim = np.linalg.norm(z, axis=1) < .1; z[ruim] = np.cross(up[ruim], [1, 0, .3]); z = nrm(z); x = np.cross(up, z)
        e = np.asarray(esc, float); e = np.broadcast_to(e, (n,)) if e.ndim == 0 else e; e = np.repeat(e[:, None], 3, 1) if e.ndim == 1 else e; b = np.stack([x * e[:, :1], up * e[:, 1:2], z * e[:, 2:3]], -1); T = np.concatenate([b, p[..., None]], -1).reshape(n, 12); c = r.random((n, 4)) if cus is None else np.broadcast_to(cus, (n, 4)); s.M.setdefault(nome, []).append(np.concatenate([T, c], 1).astype(f4))
    def fecha(s, inteiros=(), lado=40):
        ex = {}; ind = {}
        for k, v in s.M.items():
            B = np.concatenate(v); B = B[s.r.permutation(len(B))]; p = B[:, [3, 7, 11]]; T = 1000 if k in inteiros else lado; q0 = np.floor((p[:, 0] + 280) / T).astype(int) * 100 + np.floor((p[:, 2] + 280) / T).astype(int); q = np.argsort(q0, kind='stable'); B = B[q]; q0 = q0[q]; i = np.flatnonzero(np.r_[True, np.diff(q0) != 0]); f = np.r_[i[1:], len(q0)]; ex['mm_' + k] = B
            ex['se_' + k] = np.array([[a, b, *(B[a:b][:, [3, 7, 11]].min(0)), *(B[a:b][:, [3, 7, 11]].max(0)), np.linalg.norm(B[a:b][:, [1, 5, 9]], axis=1).max(), np.linalg.norm(B[a:b][:, [2, 6, 10]], axis=1).max()] for a, b in zip(i, f)]); ind[k] = (len(B), len(i))
        print(ind); return ex


def superficie(d):
    """Triângulos de uma malha fechada: vértices, área, normal, centro, cor média."""
    I = d['I']; V = d['V'][I]; g = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); return V, np.linalg.norm(g, axis=1) / 2, nrm(d['N'][I].mean(1)), V.mean(1), d['C'][I].mean(1)


def pega(r, V, A, N, w, dens, teto=10 ** 9):
    """Pontos ao acaso na superfície, proporcionais à área vezes w."""
    q = A * w; t = q.sum(); n = int(min(teto, t * dens))
    if n < 1 or t <= 0: return np.zeros((0, 3)), np.zeros((0, 3)), np.zeros(0, int)
    i = r.choice(len(A), n, p=q / t); b = r.dirichlet([1, 1, 1], n); return (V[i] * b[..., None]).sum(1), N[i], i


def fecha_em(ph, L, b, alvo=.25):
    """(ângulo, dobra) para a ponta da pétala fechada chegar a `alvo` do eixo: é o que faz o botão fechar em ogiva."""
    a, c = .2, 3.
    for _ in range(40):
        k = (a + c) / 2; x = b + (np.sin(ph + k) - np.sin(ph)) / k * L
        if x > alvo: a = k
        else: c = k
    return ph, (a + c) / 2


def dist_mapa(obs, folga=14., passo=.5, y=None):
    """Distância horizontal-aérea do chão (ou de uma altura fixa) a cada obstáculo."""
    gx, gz = grade_mundo(passo); h = alt(gx, gz) if y is None else np.maximum(alt(gx, gz), y); P = np.stack([gx.ravel(), h.ravel(), gz.ravel()], 1).astype(f4); S = mf.segs(obs); D = np.full(gx.size, 60., f4)
    for k, o in enumerate(obs):
        p = np.array(o['pts']); m = max(o['r']) + folga; w = ((gx > p[:, 0].min() - m) & (gx < p[:, 0].max() + m) & (gz > p[:, 2].min() - m) & (gz < p[:, 2].max() + m)).ravel(); q = S[4] == k
        if w.any(): d, _, _ = dist_seg(P[w], S[0][q], S[1][q], S[2][q], S[3][q], S[4][q], -1); D[w] = np.minimum(D[w], d)
    return D.reshape(gx.shape)
