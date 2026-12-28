"""Forja do povo: malhas esculpidas (SDF) -> simplificadas -> .bin, que ferramentas/povo/assar.gd vira .res.
Usa a mesma base do herói (criaturas_base), com o tubo em numba (20x mais rápido), e guarda por vértice:
  cor  = película, oclusão, tecido, curvatura (igual ao herói)    uv, uv2 = livres por peça
  k0   = xyz: quanto falta para voltar à forma de nascença (delta), w: hora de crescer 0..1
  k1   = normal na forma de nascença (xyz) e um canal livre (w)
Precisa de: pip install numpy scipy scikit-image numba meshoptimizer"""
import os, sys, json, time, numpy as np, numba as nb, meshoptimizer as mo
AQUI = os.path.dirname(os.path.abspath(__file__)); RAIZ = os.path.abspath(os.path.join(AQUI, "..", "..")); sys.path.insert(0, os.path.join(AQUI, ".."))
import criaturas_base as B
@nb.njit(fastmath=True, cache=True)
def _tubo(P, a, ab, l2, r0, dr, D, T, W):
    n = len(a)
    for i in range(len(P)):
        px, py, pz = P[i, 0], P[i, 1], P[i, 2]; m = 1e9; mj = 0; mt = 0.; wx = wy = wz = 0.
        for j in range(n):
            qx = px - a[j, 0]; qy = py - a[j, 1]; qz = pz - a[j, 2]; t = (qx * ab[j, 0] + qy * ab[j, 1] + qz * ab[j, 2]) / l2[j]; t = min(max(t, 0.), 1.); vx = qx - t * ab[j, 0]; vy = qy - t * ab[j, 1]; vz = qz - t * ab[j, 2]; d = (vx * vx + vy * vy + vz * vz) ** .5 - (r0[j] + dr[j] * t)
            if d < m: m = d; mj = j; mt = t; wx = vx; wy = vy; wz = vz
        D[i] = m; T[i] = (mj + mt) / n; W[i, 0] = wx; W[i, 1] = wy; W[i, 2] = wz
def tubo(P, pts, raio, bloco=0):
    F = np.float32; pts = np.asarray(pts, F); r = np.asarray(raio, F); r = np.interp(np.linspace(0, 1, len(pts)), np.linspace(0, 1, len(r)), r).astype(F); a = pts[:-1].copy(); ab = pts[1:] - a; l2 = ((ab ** 2).sum(-1) + 1e-12).astype(F); s = P.shape[:-1]; Q = np.ascontiguousarray(P.reshape(-1, 3).astype(F)); D = np.empty(len(Q), F); T = np.empty(len(Q), F); W = np.empty((len(Q), 3), F); _tubo(Q, a, ab, l2, r[:-1].copy(), (r[1:] - r[:-1]).astype(F), D, T, W); return D.reshape(s), T.reshape(s), W.reshape(s + (3,))
B.tubo = tubo
from criaturas_base import *
import criaturas_heroi as H
H.tubo = tubo; tab = H.tab; g_ = H.g_
def _simpl(I, V_, A, w, alvo, erro, op):
    """chama o meshoptimizer direto (a ligação em Python não converte o erro)"""
    import ctypes as C; from meshoptimizer._loader import lib; g = lib.meshopt_simplifyWithAttributes; fp = C.POINTER(C.c_float); up = C.POINTER(C.c_uint); g.restype = C.c_size_t; g.argtypes = [up, up, C.c_size_t, fp, C.c_size_t, C.c_size_t, fp, C.c_size_t, fp, C.c_size_t, C.c_void_p, C.c_size_t, C.c_float, C.c_uint, fp]
    d = np.zeros(I.size, np.uint32); r = np.zeros(1, np.float32); I = np.ascontiguousarray(I.ravel().astype(np.uint32)); V_ = np.ascontiguousarray(V_.astype(np.float32)); A = np.ascontiguousarray(A.astype(np.float32)); w = np.ascontiguousarray(np.asarray(w, np.float32)); q = lambda a, t: a.ctypes.data_as(t); n = g(q(d, up), q(I, up), I.size, q(V_, fp), len(V_), 12, q(A, fp), A.shape[1] * 4, q(w, fp), A.shape[1], None, int(alvo), float(erro), int(op), q(r, fp)); return d[:n].reshape(-1, 3), float(r[0])
def nz(a): return a / (np.linalg.norm(a, axis=-1, keepdims=True) + 1e-9)
class Peca:
    CAMPOS = ("v", "n", "cor", "uv", "uv2", "k0", "k1")
    def __init__(s, v, f, n, cor=None, uv=None, uv2=None, k0=None, k1=None):
        m = len(v); s.v = np.asarray(v, F); s.f = np.asarray(f, np.uint32).reshape(-1, 3); s.n = np.asarray(n, F); s.cor = np.tile(V(.5, 1, 0, .5), (m, 1)) if cor is None else np.asarray(cor, F); s.uv = np.zeros((m, 2), F) if uv is None else np.asarray(uv, F); s.uv2 = np.zeros((m, 2), F) if uv2 is None else np.asarray(uv2, F); s.k0 = np.zeros((m, 4), F) if k0 is None else np.asarray(k0, F); s.k1 = np.concatenate([s.n, np.zeros((m, 1), F)], 1) if k1 is None else np.asarray(k1, F)
    @staticmethod
    def de(m): return Peca(m.v, m.f, m.n, m.cor, m.uv, m.uv2)
    def __add__(s, o): return s if o is None else Peca(*[np.vstack([s.v, o.v]), np.vstack([s.f, o.f + len(s.v)])] + [np.vstack([getattr(s, k), getattr(o, k)]) for k in Peca.CAMPOS[1:]])
    __radd__ = lambda s, o: s
    def espelho(s): g = V(-1, 1, 1); k0 = s.k0.copy(); k1 = s.k1.copy(); k0[:, 0] *= -1; k1[:, 0] *= -1; return Peca(s.v * g, s.f[:, ::-1], s.n * g, s.cor, s.uv, s.uv2, k0, k1)
    def fora(s):
        """malha fechada: garante a frente (face e normal) para fora, pelo volume com sinal"""
        a, b, c = s.v[s.f[:, 0]], s.v[s.f[:, 1]], s.v[s.f[:, 2]]; m = s.v.mean(0)
        if ((a - m) * np.cross(b - m, c - m)).sum() < 0: s.f = s.f[:, ::-1]
        if (np.cross(s.v[s.f[:, 1]] - s.v[s.f[:, 0]], s.v[s.f[:, 2]] - s.v[s.f[:, 0]]) * s.n[s.f].mean(1)).sum() < 0: s.n = -s.n
        return s
    def par(s): return s + s.espelho()
    def limpa(s):
        """tira vértices sem uso"""
        u, i = np.unique(s.f, return_inverse=True); return Peca(s.v[u], i.reshape(-1, 3), *[getattr(s, k)[u] for k in Peca.CAMPOS[1:]])
    def nasce(s, base, quando=None):
        """base = posição de cada vértice na forma de nascença; a normal de lá sai da própria malha dobrada"""
        base = np.asarray(base, F); a, b, c = base[s.f[:, 0]], base[s.f[:, 1]], base[s.f[:, 2]]; fn = np.cross(b - a, c - a); N = np.zeros_like(base)
        for k in range(3): np.add.at(N, s.f[:, k], fn)
        l = np.linalg.norm(N, axis=1, keepdims=True); N = np.where(l > 1e-9, N / (l + 1e-12), s.n); s.k0 = np.concatenate([base - s.v, np.broadcast_to(np.asarray(0. if quando is None else quando, F).reshape(-1, 1), (len(base), 1))], 1).astype(F); s.k1[:, :3] = N; return s
    def simplifica(s, alvo, erro=.02, pn=.5, pc=.3, trava=False, atr=None):
        """quádrica com atributos: normal e cor contam. alvo em triângulos"""
        if len(s.f) <= alvo: return s
        at = np.concatenate([s.n, s.cor] + ([] if atr is None else [atr]), 1); w = [pn] * 3 + [pc] * (at.shape[1] - 3); fc, e = _simpl(s.f, s.v, at, w, alvo * 3, erro, mo.SIMPLIFY_LOCK_BORDER if trava else 0); o = Peca(s.v, fc, *[getattr(s, k) for k in Peca.CAMPOS[1:]]).limpa(); print(f"    simplifica {len(s.f)} -> {len(o.f)} (erro {e:.4f})", flush=True); return o
def bloco(nome, f, lo, hi, h, cor=None, ao=.06, cv=1., forca=1., alvo=None, pivo=(0, 0, 0), erro=.02, pn=.5, desce=None):
    """sólido f<0 -> Peca. cor(v, n, k) -> (película, tecido). desce(v, n) -> (forma de nascença, hora)"""
    t = time.time(); m = malha(f, lo, hi, h); a = oclusao(f, m, ao, forca); k = np.clip(.5 + curvatura(f, m, h * 1.6) * .5 * cv, 0, 1); R, T = (.5, 0.) if cor is None else cor(m.v, m.n, k); u = np.ones(len(a)); m.cor = np.stack([np.clip(R, 0, 1) * u, a, np.clip(T, 0, 1) * u, k], 1).astype(F); p = Peca.de(m); print(f"  {nome}: {len(p.f)} tri em {time.time() - t:.1f} s", flush=True)
    if alvo: p = p.simplifica(alvo, erro, pn)
    if desce is not None: b, q = desce(p.v, p.n); p.nasce(b, q)
    pv = np.asarray(pivo, F); p.v = p.v - pv; return p
def grava(nome, pecas, rig=False):
    """pecas: {nome: Peca ou [(superfície, Peca)]} -> construido/<nome>.bin e .json. rig: k0 = pivô 1 + parte, k1 = pivô 2 + peso. No Godot a face da frente gira no sentido do relógio: o índice sai invertido"""
    d = os.path.join(RAIZ, "construido"); os.makedirs(d, exist_ok=True); g = open(os.path.join(d, ".gdignore"), "w"); g.close(); f = open(os.path.join(d, nome + ".bin"), "wb"); j = {}; tot = 0
    def poe(a): o = f.tell(); f.write(a.tobytes()); return [o, a.nbytes]
    for k, l in pecas.items():
        j[k] = []
        for sn, p in (l if isinstance(l, list) else [("corpo", l)]):
            v = mo_ordem(p); q1 = np.concatenate([np.clip(np.round((v.k1[:, :3] if rig else nz(v.k1[:, :3])) * 127), -127, 127), np.clip(np.round(v.k1[:, 3:4] * 127), -127, 127)], 1).astype(np.int8); j[k].append({"n": sn, "nv": len(v.v), "V": poe(v.v.astype('<f4')), "N": poe(nz(v.n).astype('<f4')), "UV": poe(v.uv.astype('<f4')), "UV2": poe(v.uv2.astype('<f4')), "C": poe(np.clip(v.cor, 0, 1).astype('<f4')), "K0": poe(v.k0.astype('<f2')), "K1": poe(q1), "I": poe(np.ascontiguousarray(v.f[:, ::-1]).astype('<i4')), "uv": bool(np.abs(v.uv).max() > 1e-6), "uv2": bool(np.abs(v.uv2).max() > 1e-6), "morfa": bool(np.abs(v.k0).max() > 1e-6)}); tot += len(v.f); print(f"  {k:16s} {sn:8s} {len(v.f):7d} tri {len(v.v):7d} vert")
    f.close(); json.dump(j, open(os.path.join(d, nome + ".json"), "w")); print(nome, tot, "tri")
def mo_ordem(p):
    """ordem boa para o cache de vértices"""
    d = np.zeros(p.f.size, np.uint32); mo.optimize_vertex_cache(d, np.ascontiguousarray(p.f.ravel().astype(np.uint32)), p.f.size, len(p.v)); f = d.reshape(-1, 3); _, i = np.unique(f.ravel(), return_index=True); ordem = f.ravel()[np.sort(i)]; inv = np.zeros(len(p.v), np.int64); inv[ordem] = np.arange(len(ordem)); return Peca(p.v[ordem], inv[f], *[getattr(p, k)[ordem] for k in Peca.CAMPOS[1:]])
def ve(pecas, arq, cams=((0.6, .25, -1), (-1, .1, 0), (0, .6, 1)), tam=420, zoom=1.):
    """vista de barro rápida, sem o Godot: pontos com z-buffer. pecas: Peca ou lista"""
    from PIL import Image; l = pecas if isinstance(pecas, (list, tuple)) else [pecas]; V0 = np.vstack([p.v for p in l]); c = (V0.max(0) + V0.min(0)) / 2; r = np.linalg.norm(V0 - c, axis=1).max() / zoom; ims = []
    for d in cams:
        z = nz(np.asarray(d, float)); x = nz(np.cross([0, 1, 0], z)); y = np.cross(z, x); M = np.stack([x, y, z], 1); im = np.zeros((tam, tam), F); zb = np.full((tam, tam), -1e9)
        for p in l: _pinta(((p.v - c) @ M / r * .97).astype(F), (p.n @ M).astype(F), p.f.astype(np.int64), p.cor[:, 1].astype(F), im, zb, tam)
        ims.append(im)
    Image.fromarray((np.clip(np.hstack(ims), 0, 1) * 255).astype(np.uint8)).save(arq)
@nb.njit(fastmath=True, cache=True)
def _pinta(P, N, T, ao, im, zb, S):
    for t in range(len(T)):
        a, b, c = T[t]; ax = (P[a, 0] + 1) * S / 2; ay = (1 - P[a, 1]) * S / 2; bx = (P[b, 0] + 1) * S / 2; by = (1 - P[b, 1]) * S / 2; cx = (P[c, 0] + 1) * S / 2; cy = (1 - P[c, 1]) * S / 2; ar = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
        if ar >= 0: continue
        for y in range(max(0, int(min(ay, by, cy))), min(S - 1, int(max(ay, by, cy)) + 1) + 1):
            for x in range(max(0, int(min(ax, bx, cx))), min(S - 1, int(max(ax, bx, cx)) + 1) + 1):
                px = x + .5; py = y + .5; w0 = ((bx - px) * (cy - py) - (cx - px) * (by - py)) / ar; w1 = ((cx - px) * (ay - py) - (ax - px) * (cy - py)) / ar; w2 = 1 - w0 - w1
                if w0 < -.001 or w1 < -.001 or w2 < -.001: continue
                z = w0 * P[a, 2] + w1 * P[b, 2] + w2 * P[c, 2]
                if z > zb[y, x]:
                    zb[y, x] = z; nx = w0 * N[a, 0] + w1 * N[b, 0] + w2 * N[c, 0]; ny = w0 * N[a, 1] + w1 * N[b, 1] + w2 * N[c, 1]; nz_ = w0 * N[a, 2] + w1 * N[b, 2] + w2 * N[c, 2]; o = w0 * ao[a] + w1 * ao[b] + w2 * ao[c]; im[y, x] = (.12 + .55 * max(0., .45 * nx + .65 * ny + .6 * nz_) + .25 * max(0., nz_) ** 6 + .15 * (1 - max(0., nz_)) ** 3) * (.35 + .65 * o)
