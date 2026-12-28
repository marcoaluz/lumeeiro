"""Escultura por volumes (distância com sinal): une elipsoides e membros com mistura suave, tira a casca, alisa, pinta e pesa nos ossos. Usado por sapo.py e teiu.py."""
import numpy as np, numba as nb
from malha import n3, sm, mix, rot, ruido3, Malha
v3 = lambda *a: np.array(a, float)
# ---------- volumes. p (n,3) -> (n,)
def elip(p, c, r, R=None):
	q = np.asarray(p) - np.asarray(c, float)
	if R is not None: q = q @ R
	r = np.asarray(r, float); k0 = np.sqrt(((q / r) ** 2).sum(-1)); k1 = np.sqrt(((q / r ** 2) ** 2).sum(-1)); return np.where(k0 < 1e-6, -r.min(), k0 * (k0 - 1) / np.maximum(k1, 1e-9))
def cone(p, a, b, ra, rb, achat=None, eixo=(0, 1, 0)):
	"""membro arredondado de a (raio ra) a b (raio rb); achat < 1 achata no eixo dado"""
	a = np.asarray(a, float); b = np.asarray(b, float); q = np.asarray(p) - a; ba = b - a
	if achat is not None: e = n3(np.asarray(eixo, float)); q = q + (q @ e)[:, None] * e * (1 / achat - 1); ba = ba + (ba @ e) * e * (1 / achat - 1)
	L2 = max(ba @ ba, 1e-9); t = np.clip(q @ ba / L2, 0, 1); d = np.linalg.norm(q - t[:, None] * ba, axis=-1) - (ra + (rb - ra) * t); return d if achat is None else d * mix(achat, 1, .35)
def cadeia(p, pts, rs, k=.0, achat=None, eixo=(0, 1, 0)):
	d = None
	for i in range(len(pts) - 1): e = cone(p, pts[i], pts[i + 1], rs[i], rs[i + 1], achat, eixo); d = e if d is None else (np.minimum(d, e) if k <= 0 else une(k, d, e))
	return d
def une(k, *ds):
	o = ds[0]
	for d in ds[1:]: h = np.maximum(k - np.abs(o - d), 0) / k; o = np.minimum(o, d) - h * h * h * k / 6
	return o
def tira(k, a, b): return -une(k, -a, b)
# ---------- casca
def casca(f, lo, hi, h, alisa=6, proj=3):
	"""malha da superfície f = 0 por redes de superfície, avaliada só perto da casca"""
	lo = np.asarray(lo, float); hi = np.asarray(hi, float); g = 4; n = np.ceil((hi - lo) / (h * g)).astype(int) * g + 1; ax = [lo[i] + np.arange(n[i]) * h for i in range(3)]; gx = [a[::g] for a in ax]
	G = np.stack(np.meshgrid(*gx, indexing="ij"), -1); D = f(G.reshape(-1, 3)).reshape(G.shape[:3]); from scipy.ndimage import zoom, minimum_filter
	perto = minimum_filter(np.abs(D), 3) < h * g * 1.9; V = np.full(n, 9.0, np.float32); V[:] = np.repeat(np.repeat(np.repeat(np.sign(D) * 9, g, 0), g, 1), g, 2)[:n[0], :n[1], :n[2]]; m = np.repeat(np.repeat(np.repeat(perto, g, 0), g, 1), g, 2)[:n[0], :n[1], :n[2]]; I = np.argwhere(m); P = lo + I * h; out = np.empty(len(P), np.float32)
	for k in range(0, len(P), 400000): out[k:k + 400000] = f(P[k:k + 400000])
	V[m] = out; del P, I; X, F = _redes(V, m); X = lo + X * h; F = F.reshape(-1, 4); viz = _vizinhos(F, len(X))
	for i in range(alisa): X = X + (_media(X, *viz) - X) * .6; X = projeta(f, X, 1)
	X = projeta(f, X, proj); a = np.linalg.norm(X[F[:, 0]] - X[F[:, 2]], axis=1); b = np.linalg.norm(X[F[:, 1]] - X[F[:, 3]], axis=1); T = np.where((a < b)[:, None], F[:, [0, 1, 2, 0, 2, 3]], F[:, [0, 1, 3, 1, 2, 3]]).reshape(-1, 3); return X, T, viz
def _redes(V, m):
	s = V < 0; nx, ny, nz = V.shape; return _rd(V.astype(np.float32), s)
@nb.njit(cache=True)
def _rd(V, s):
	nx, ny, nz = V.shape; idx = np.full((nx, ny, nz), -1, np.int32); P = []; F = []
	for i in range(nx - 1):
		for j in range(ny - 1):
			for k in range(nz - 1):
				c = 0
				for a in range(2):
					for b in range(2):
						for d in range(2): c += s[i + a, j + b, k + d]
				if c == 0 or c == 8: continue
				x = 0.; y = 0.; z = 0.; n = 0
				for e in range(12):
					ax = e // 4; u = e % 4 // 2; w = e % 2
					if ax == 0: a0, b0, c0, a1, b1, c1 = 0, u, w, 1, u, w
					elif ax == 1: a0, b0, c0, a1, b1, c1 = u, 0, w, u, 1, w
					else: a0, b0, c0, a1, b1, c1 = u, w, 0, u, w, 1
					if s[i + a0, j + b0, k + c0] != s[i + a1, j + b1, k + c1]:
						v0 = V[i + a0, j + b0, k + c0]; v1 = V[i + a1, j + b1, k + c1]; t = v0 / (v0 - v1); x += a0 + (a1 - a0) * t; y += b0 + (b1 - b0) * t; z += c0 + (c1 - c0) * t; n += 1
				idx[i, j, k] = len(P); P.append((i + x / n, j + y / n, k + z / n))
	for i in range(1, nx - 1):
		for j in range(1, ny - 1):
			for k in range(1, nz - 1):
				if s[i, j, k] != s[i + 1, j, k]:
					q = (idx[i, j - 1, k - 1], idx[i, j, k - 1], idx[i, j, k], idx[i, j - 1, k])
					if min(q) >= 0: F.append(q if s[i, j, k] else q[::-1])
				if s[i, j, k] != s[i, j + 1, k]:
					q = (idx[i - 1, j, k - 1], idx[i - 1, j, k], idx[i, j, k], idx[i, j, k - 1])
					if min(q) >= 0: F.append(q if s[i, j, k] else q[::-1])
				if s[i, j, k] != s[i, j, k + 1]:
					q = (idx[i - 1, j - 1, k], idx[i, j - 1, k], idx[i, j, k], idx[i - 1, j, k])
					if min(q) >= 0: F.append(q if s[i, j, k] else q[::-1])
	return np.array(P), np.array(F, np.int64)
def _vizinhos(F, n):
	e = np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 3]], F[:, [3, 0]]]); e = np.concatenate([e, e[:, ::-1]]); e = np.unique(e, axis=0); return e[:, 0], e[:, 1], np.maximum(np.bincount(e[:, 0], minlength=n), 1)
def _media(X, a, b, c):
	if X.ndim == 1: return np.bincount(a, X[b], minlength=len(c)) / c
	return np.stack([np.bincount(a, X[b, k], minlength=len(c)) for k in range(X.shape[1])], 1) / c[:, None]
def borra(x, viz, vezes=3):
	for _ in range(vezes): x = mix(x, _media(x, *viz), .7)
	return x
def grad(f, X, e=.03): return np.stack([f(X + v) - f(X - v) for v in np.eye(3) * e], -1) / (2 * e)
def projeta(f, X, vezes=2, lim=.25):
	for _ in range(vezes): d = f(X); g = grad(f, X); X = X - g * (np.clip(d, -lim, lim) / np.maximum((g * g).sum(-1), .15))[:, None]
	return X
def normais(X, T):
	c = np.cross(X[T[:, 1]] - X[T[:, 0]], X[T[:, 2]] - X[T[:, 0]]); N = np.zeros_like(X)
	for k in range(3):
		for j in range(3): N[:, j] += np.bincount(T[:, k], c[:, j], minlength=len(X))
	return n3(N)
def oclusao(f, X, N, passos=(.12, .3, .6, 1.1, 1.9, 3.0), forca=1.0):
	"""sombra de contato pela própria distância"""
	o = np.zeros(len(X)); w = 0
	for i, h in enumerate(passos): p = .75 ** i; o += p * np.clip((h - f(X + N * h)) / h, 0, 1.6); w += p
	return np.clip(1 - forca * o / w, 0, 1)
def celulas(P, dens, sem=1, area=None, T=None):
	"""espalha sementes na malha (amostra por área * dens por vértice)"""
	rng = np.random.default_rng(sem); a = np.linalg.norm(np.cross(P[T[:, 1]] - P[T[:, 0]], P[T[:, 2]] - P[T[:, 0]]), axis=1) * .5 * dens[T].mean(1); n = rng.poisson(a); t = np.repeat(np.arange(len(T)), n); u = rng.random((len(t), 2)); u = np.where((u.sum(1) > 1)[:, None], 1 - u, u); return P[T[t, 0]] + (P[T[t, 1]] - P[T[t, 0]]) * u[:, :1] + (P[T[t, 2]] - P[T[t, 0]]) * u[:, 1:], T[t, 0]
def poda(S, r):
	"""tira sementes que ficaram perto demais (as primeiras ganham)"""
	from scipy.spatial import cKDTree
	r = np.broadcast_to(r, (len(S),)); t = cKDTree(S); ok = np.ones(len(S), bool)
	for i, l in enumerate(t.query_ball_point(S, r)):
		if ok[i]:
			for j in l:
				if j > i: ok[j] = False
	return ok
# ---------- pesos: quanto cada parte (osso) manda em cada vértice
def pesos(ds, ids, amac):
	"""ds (n, partes) distância a cada volume; os 4 mais perto, com queda suave"""
	ds = np.asarray(ds); amac = np.broadcast_to(amac, ds.shape); w = np.exp(-np.maximum(ds - ds.min(1, keepdims=True), 0) / amac * 2.2) ; w = np.where(w < .02, 0, w); o = np.argsort(-w, 1)[:, :4]
	if o.shape[1] < 4: o = np.concatenate([o, np.repeat(o[:, :1], 4 - o.shape[1], 1)], 1)
	W = np.take_along_axis(w, o, 1); 
	for k in range(ds.shape[1], 4): W[:, k] = 0
	return np.asarray(ids)[o], W / W.sum(1, keepdims=True)
def octa(d):
	"""direção -> 2 números"""
	d = d / np.maximum(np.abs(d).sum(-1, keepdims=True), 1e-9); s = np.where(d[..., :2] >= 0, 1., -1.); q = np.where(d[..., 2:] < 0, (1 - np.abs(d[..., 1::-1])) * s, d[..., :2]); return q
# ---------- prévia em barro (sem Godot)
@nb.njit(cache=True)
def _pinta(S, T, C, Z, I, W, H):
	for t in range(len(T)):
		a, b, c = T[t]; ax, ay, az = S[a]; bx, by, bz = S[b]; cx, cy, cz = S[c]
		if az < .1 or bz < .1 or cz < .1: continue
		ar = (bx - ax) * (cy - ay) - (by - ay) * (cx - ax)
		if ar == 0: continue
		x0 = max(int(min(ax, bx, cx)), 0); x1 = min(int(max(ax, bx, cx)) + 1, W - 1); y0 = max(int(min(ay, by, cy)), 0); y1 = min(int(max(ay, by, cy)) + 1, H - 1)
		for y in range(y0, y1 + 1):
			for x in range(x0, x1 + 1):
				u = ((bx - x) * (cy - y) - (by - y) * (cx - x)) / ar; v = ((cx - x) * (ay - y) - (cy - y) * (ax - x)) / ar; w = 1 - u - v
				if u < 0 or v < 0 or w < 0: continue
				z = u * az + v * bz + w * cz
				if z < Z[y, x]: Z[y, x] = z; I[y, x] = u * C[a] + v * C[b] + w * C[c]
def previa(pecas, vistas, arq, W=640, H=480, col=3, fundo=(.05, .07, .08)):
	"""pecas [(X, T, cor (n,3), brilho)], vistas [(az, el, dist, (alvo), fov)]"""
	import cv2; fo = []
	for az, el, dist, alvo, fov in vistas:
		a, e = np.radians(az), np.radians(el); alvo = np.asarray(alvo, float); cam = alvo + dist * v3(np.sin(a) * np.cos(e), np.sin(e), -np.cos(a) * np.cos(e)); fz = n3(alvo - cam); fx = n3(np.cross(fz, [0, 1, 0])); fy = np.cross(fx, fz); k = H / 2 / np.tan(np.radians(fov / 2)); Z = np.full((H, W), 1e9); I = np.tile(np.array(fundo, float), (H, W, 1))
		L = n3(fx * .55 + fy * .9 - fz * .45); L2 = n3(-fx * .9 + fy * .25 + fz * .5)
		for X, T, c, br in pecas:
			N = normais(X, T); q = X - cam; z = q @ fz; S = np.stack([W / 2 + (q @ fx) / np.maximum(z, .01) * k, H / 2 - (q @ fy) / np.maximum(z, .01) * k, z], 1); V = n3(-q); N = N * np.sign((N * V).sum(-1, keepdims=True) + 1e-9) if br < 0 else N; dl = np.clip(N @ L, 0, 1); hf = n3(V + L); sp = np.clip((N * hf).sum(-1), 0, 1) ** 38 * abs(br); r = np.clip(N @ L2, 0, 1) ** 2 * .55; C = c * (dl * 1.05 + .16 + .10 * N[:, 1:2].ravel())[:, None] + sp[:, None] * np.array([.8, .9, 1.]) + r[:, None] * np.array([.25, .42, .45]) * (.4 + c.mean(1, keepdims=True)); _pinta(S, T.astype(np.int64), C, Z, I, W, H)
		fo.append(np.clip(I, 0, 1) ** (1 / 2.2))
	while len(fo) % col: fo.append(np.zeros_like(fo[0]))
	im = np.vstack([np.hstack(fo[i:i + col]) for i in range(0, len(fo), col)]); cv2.imwrite(arq, (im[..., ::-1] * 255).astype(np.uint8), [1, 88])
# ---------- grava para ferramentas/chefe_forja1.gd (com CUSTOM1 e níveis de detalhe)
def quadro(N):
	"""tangente contínua a partir da normal (polo só em -Y): a mesma conta mora nos shaders"""
	x, y, z = N[:, 0], N[:, 1], N[:, 2]; a = 1 / np.maximum(1 + y, 1e-3); T = n3(np.stack([1 - x * x * a, -x, -x * z * a], 1)); return T
class Forja:
	def __init__(s): s.sup = {}
	def junta(s, nome, P, N, I, C=None, UV=None, UV2=None, K=None, K1=None, B=None, W=None, T=None):
		n = len(P); um = lambda a, q, v=0.: np.full((n, q), v) if a is None else np.asarray(a, float); T = np.c_[quadro(N), np.ones(n)] if T is None else T; W = np.tile([1., 0, 0, 0], (n, 1)) if W is None else W
		s.sup.setdefault(nome, []).append([np.asarray(x) for x in (P, N, T, um(C, 4, 1.), um(UV, 2), um(UV2, 2), um(K, 4), um(K1, 4), um(B, 4), W)] + [np.asarray(I, np.int64)])
	def grava(s, arq, meta):
		import json; cab = {"meta": meta, "sup": []}; dados = b""; tot = 0
		for nome, l in s.sup.items():
			ar = [np.concatenate([p[i] for p in l]) for i in range(10)]; o = 0; ids = []
			for p in l: ids.append(p[10] + o); o += len(p[0])
			I = np.concatenate(ids); n = len(ar[0]); g = np.cross(ar[0][I[:, 1]] - ar[0][I[:, 0]], ar[0][I[:, 2]] - ar[0][I[:, 0]]); m = ar[1][I].sum(1); tr = np.einsum("ij,ij->i", g, m) > 0; I[tr] = I[tr][:, [0, 2, 1]]  # Godot: frente em sentido horário
			for a in ar: assert np.isfinite(a).all(), nome
			cab["sup"].append({"nome": nome, "n": n, "m": I.size, "of": len(dados)}); tot += len(I); print("  %-9s %7d vértices %7d triângulos" % (nome, n, len(I)))
			for a in ar[:8]: dados += a.astype("<f4").tobytes()
			dados += ar[8].astype("<i4").tobytes() + ar[9].astype("<f4").tobytes() + I.astype("<i4").tobytes()
		c = json.dumps(cab).encode(); open(arq, "wb").write(np.array([len(c)], "<i4").tobytes() + c + dados); print("  total", tot)
