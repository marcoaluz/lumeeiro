"""Base da oficina das terras: aponta as ferramentas da mata (mata_geo, mata_ruido, mata_formas) para o relevo da terra pedida em TERRA=campo|gruta."""
import os, sys, json
import numpy as np
AQUI = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, os.path.join(AQUI, '..')); RAIZ_P = os.path.abspath(os.path.join(AQUI, '..', '..')); TERRA = os.environ.get('TERRA', 'campo')
_v = f'{RAIZ_P}/construido/altura.f32'
if not os.path.exists(_v): os.makedirs(os.path.dirname(_v), exist_ok=True); np.zeros(1088 * 1088, np.float32).tofile(_v)   # mata_geo lê isto ao nascer; logo abaixo é trocado
import mata_geo as mg
mg.CON = f'{RAIZ_P}/construido/{TERRA}'; mg.ALT = np.fromfile(f'{mg.CON}/altura.f32', np.float32).reshape(1088, 1088)
from mata_geo import *
CON = mg.CON; ALT = mg.ALT; TEX = f'{RAIZ_P}/assets/texturas'; SAI = f'{RAIZ_P}/assets/terras/{TERRA}'
OBS = json.load(open(f'{CON}/obs.json')); LUGAR = json.load(open(f'{CON}/lugar.json')); TRONCO, RAIZ_, TORA, COGUMELO, PEDRA, TALO, PONTA, CRISTAL = range(8)
R = np.random.default_rng
def hx(s): return np.array([int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)], f4)
def lerp(a, b, t): return a + (b - a) * t
def normal(p, e=.7): return nrm(np.stack([alt(p[:, 0] - e, p[:, 2]) - alt(p[:, 0] + e, p[:, 2]), 0 * p[:, 0] + 2 * e, alt(p[:, 0], p[:, 2] - e) - alt(p[:, 0], p[:, 2] + e)], 1))
def normais(V, I):
    """Normais de vértice pela média das faces."""
    g = np.cross(V[I[:, 1]] - V[I[:, 0]], V[I[:, 2]] - V[I[:, 0]]); N = np.zeros_like(V, dtype=float); [np.add.at(N, I[:, i], g) for i in range(3)]; return nrm(N)
def desce_pe(V, N, uv, cor, uvc=6., folga=1.6, passo=.8):
    """Prolonga o primeiro anel de um tubo (V[0]) para baixo até o chão mais baixo em volta, com folga: em ladeira o pé ficava cortado no ar. O que já existia não muda."""
    a = V[0]; desce = float((a[:, 1] - alt(a[:, 0], a[:, 2])).max()) + folga
    if desce <= folga: return V, N, uv, cor
    q = np.linspace(desce, 0, int(np.ceil(desce / passo)) + 1)[:-1, None]; W = np.repeat(a[None], len(q), 0); W[..., 1] -= q; T = np.repeat(uv[:1], len(q), 0); T[..., 1] -= q / uvc; K = np.repeat(cor[:1], len(q), 0)
    s = lambda y: .35 + .65 * ss(-.4, 3.5, y); K[..., 0] *= s(W[..., 1] - alt(W[..., 0], W[..., 2])) / s(a[:, 1] - alt(a[:, 0], a[:, 2])); K[..., 0] = np.clip(K[..., 0], 0, 1)
    return np.concatenate([W, V]), np.concatenate([np.repeat(N[:1], len(q), 0), N]), np.concatenate([T, uv]), np.concatenate([K, cor])
def relevo_menor(M, nome):
    """544 amostras de 1 unidade, casadas com altura_chao() de mata_comum."""
    p = np.arange(544) - 271.75; x, z = np.meshgrid(p, p); alt(x, z, M).astype(f4).tofile(f'{CON}/{nome}.f32')


class Semeia:
    """Junta instâncias (MultiMesh TRANSFORM_3D + custom) e as reparte em setores."""
    def __init__(s, semente): s.MM = {}; s.r = R(semente)
    def poe(s, nome, p, up, esc, cus=None, yaw=None, frente=None):
        """p base, up = +Y do molde, esc [n] ou [n,3], cus [n,4], frente = direção do +Z do molde."""
        n = len(p); r = s.r
        if n == 0: return
        up = nrm(np.broadcast_to(np.asarray(up, float), (n, 3))); yaw = r.uniform(0, TAU, n) if yaw is None else yaw; a = np.stack([np.cos(yaw), 0 * yaw, np.sin(yaw)], 1) if frente is None else np.broadcast_to(np.asarray(frente, float), (n, 3)); z = a - up * (a * up).sum(1, keepdims=True); ruim = np.linalg.norm(z, axis=1) < .1; z[ruim] = np.cross(up[ruim], [1, 0, .3]); z = nrm(z); x = np.cross(up, z); e = np.asarray(esc, float); e = np.repeat(e[:, None], 3, 1) if e.ndim == 1 else e
        b = np.stack([x * e[:, :1], up * e[:, 1:2], z * e[:, 2:3]], -1); T = np.concatenate([b, np.asarray(p)[..., None]], -1).reshape(n, 12); c = r.random((n, 4)) if cus is None else cus; s.MM.setdefault(nome, []).append(np.concatenate([T, c], 1).astype(f4))
    def fecha(s, setor=40., grandes=(), largos=()):
        ex = {}; ind = {}
        for k, v in s.MM.items():
            B = np.concatenate(v); B = B[s.r.permutation(len(B))]; p = B[:, [3, 7, 11]]; T = 1000. if k in grandes else (setor * 2 if k in largos else setor); q = np.floor((p[:, 0] + 320) / T).astype(int) * 1000 + np.floor((p[:, 2] + 320) / T).astype(int); o = np.argsort(q, kind='stable'); B = B[o]; q = q[o]; ini = np.flatnonzero(np.r_[True, np.diff(q) != 0]); fim = np.r_[ini[1:], len(q)]
            ex['mm_' + k] = B; ex['se_' + k] = np.array([[a, b, *(B[a:b][:, [3, 7, 11]].min(0)), *(B[a:b][:, [3, 7, 11]].max(0)), np.linalg.norm(B[a:b][:, [1, 5, 9]], axis=1).max(), np.linalg.norm(B[a:b][:, [2, 6, 10]], axis=1).max()] for a, b in zip(ini, fim)]); ind[k] = (len(B), len(ini))
        print(ind); return ex
