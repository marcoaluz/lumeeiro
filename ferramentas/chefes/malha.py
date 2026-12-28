"""Forja de malhas dos chefes: junta vértices, calcula tangentes e grava um .bin que chefe_forja.gd transforma em ArrayMesh (.res)."""
import json, numpy as np
F = np.float32
def n3(v): return v / np.maximum(np.linalg.norm(v, axis=-1, keepdims=True), 1e-9)
def sm(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
def mix(a, b, t): return a * (1 - t) + b * t
def rot(eixo, ang):
	"""matriz(es) de rotação"""
	e = n3(np.asarray(eixo, float)); a = np.asarray(ang, float); K = np.array([[0, -e[2], e[1]], [e[2], 0, -e[0]], [-e[1], e[0], 0]]); I = np.eye(3); s = np.sin(a)[..., None, None]; c = np.cos(a)[..., None, None]; return I + s * K + (1 - c) * (K @ K)
def _h(ix, iy, iz, s): n = (ix * 374761393 + iy * 668265263 + iz * 2147483647 + s * 1274126177) & 0xFFFFFFFF; n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF; n = (n ^ (n >> 16)); return (n & 0xFFFFFF) / 0xFFFFFF * 2 - 1
def ruido3(p, esc=1.0, sem=0, oit=3, g=.5):
	"""ruído de valor 3D com oitavas, -1..1"""
	p = np.asarray(p, float) * np.asarray(esc); o = np.zeros(p.shape[:-1]); a = 1.0; tot = 0
	for k in range(oit):
		q = p * 2 ** k + 17.3 * k; i = np.floor(q).astype(np.int64); f = q - i; f = f * f * f * (f * (f * 6 - 15) + 10); r = 0
		for dx in (0, 1):
			for dy in (0, 1):
				for dz in (0, 1): r = r + _h(i[..., 0] + dx, i[..., 1] + dy, i[..., 2] + dz, sem + k * 7) * np.abs(1 - dx - f[..., 0]) * np.abs(1 - dy - f[..., 1]) * np.abs(1 - dz - f[..., 2])
		o = o + r * a; tot += a; a *= g
	return o / tot
class Malha:
	def __init__(s): s.sup = {}
	def junta(s, nome, P, N, I, T=None, C=None, UV=None, UV2=None, K=None, B=None, W=None, dupla=True):
		"""P,N (n,3) I (m,3) T (n,4) C (n,4) UV,UV2 (n,2) K (n,4) B,W (n,4)"""
		n = len(P); P = np.asarray(P, F); N = np.asarray(n3(N), F); I = np.asarray(I, np.int64).reshape(-1, 3)
		if T is None: a = np.where(np.abs(N[:, 1:2]) > .9, [[1., 0, 0]], [[0, 1., 0]]); T = np.concatenate([n3(np.cross(a, N)), np.ones((n, 1))], 1)
		C = np.ones((n, 4)) if C is None else np.asarray(C); UV = np.zeros((n, 2)) if UV is None else UV; UV2 = np.zeros((n, 2)) if UV2 is None else UV2; K = np.zeros((n, 4)) if K is None else K
		B = np.zeros((n, 4)) if B is None else np.asarray(B); W = np.tile([1., 0, 0, 0], (n, 1)) if W is None else np.asarray(W, float); W = W / np.maximum(W.sum(1, keepdims=True), 1e-9)
		g = np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]); ar = np.linalg.norm(g, axis=1); I = I[ar > 1e-9]; g = g[ar > 1e-9]; m = (N[I[:, 0]] + N[I[:, 1]] + N[I[:, 2]]); tr = np.einsum("ij,ij->i", g, m) > 0; I[tr] = I[tr][:, [0, 2, 1]]
		ruim = ~np.isfinite(P).all(1) | ~np.isfinite(N).all(1)
		if ruim.any(): print("  AVISO: %d vértices inválidos em %s" % (ruim.sum(), nome)); P[ruim] = P[~ruim][0]; N[ruim] = (0, 1, 0)
		s.sup.setdefault(nome, []).append([x.astype(F) for x in (P, N, np.asarray(T), C, np.asarray(UV), np.asarray(UV2), np.asarray(K), B, W)] + [I])
	def transforma(s, M, t, nomes=None): 
		for nm, l in s.sup.items():
			for p in l: p[0] = (p[0] @ M.T + t).astype(F); p[1] = (p[1] @ M.T).astype(F); p[2][:, :3] = p[2][:, :3] @ M.T.astype(F)
	def grava(s, arq, meta):
		cab = {"meta": meta, "sup": []}; dados = b""
		for nome, l in s.sup.items():
			ar = [np.concatenate([p[i] for p in l]) for i in range(9)]; o = 0; ids = []
			for p in l: ids.append(p[9] + o); o += len(p[0])
			I = np.concatenate(ids).astype(np.int32); d = {"nome": nome, "n": len(ar[0]), "m": I.size, "of": len(dados)}
			for a in ar[:7]: dados += a.astype("<f4").tobytes()
			dados += ar[7].astype("<i4").tobytes() + ar[8].astype("<f4").tobytes() + I.astype("<i4").tobytes(); cab["sup"].append(d); print("  %-10s %7d vértices %7d triângulos" % (nome, d["n"], I.size // 3))
		c = json.dumps(cab).encode(); open(arq, "wb").write(np.array([len(c)], "<i4").tobytes() + c + dados); print(" total", sum(d["m"] for d in cab["sup"]) // 3, "triângulos")
def grade(nv, nu, fecha=False):
	"""índices de uma grade nv x nu (linhas x colunas)"""
	i, j = np.meshgrid(np.arange(nv - 1), np.arange(nu if fecha else nu - 1), indexing="ij"); i = i.ravel(); j = j.ravel(); k = (j + 1) % nu; a = i * nu + j; b = i * nu + k; c = (i + 1) * nu + k; d = (i + 1) * nu + j; return np.stack([np.stack([a, b, c], 1), np.stack([a, c, d], 1)], 1).reshape(-1, 3)
def normais_grade(P, fecha=False, fora=None):
	"""P (nv, nu, 3) -> normais lisas"""
	if fecha: du = np.roll(P, -1, 1) - np.roll(P, 1, 1)
	else: du = np.gradient(P, axis=1)
	dv = np.gradient(P, axis=0); N = n3(np.cross(du, dv))
	for k in (0, -1):
		if np.linalg.norm(np.cross(du[k], dv[k]), axis=-1).max() < 1e-6: N[k] = N[1 if k == 0 else -2]
	if fora is not None: s = np.sign((N * (P - fora)).sum(-1).mean()); N = N * (s if s else 1)
	return N
def tubo(C, R, nu=12, ref=(0, 0, 1), achat=1.0, ponta=True):
	"""tubo liso ao longo de C (n,3), raio R (n,) -> P (n,nu,3), N, eixo"""
	C = np.asarray(C, float); R = np.asarray(R, float); T = n3(np.gradient(C, axis=0)); a = np.asarray(ref, float); U = [n3(np.cross(T[0], a) if np.linalg.norm(np.cross(T[0], a)) > .1 else np.cross(T[0], [1., .1, 0]))]
	for i in range(1, len(C)): u = U[-1] - T[i] * (U[-1] @ T[i]); U.append(n3(u))
	U = np.array(U); V = np.cross(T, U); f = np.arange(nu) / nu * 2 * np.pi; D = U[:, None] * np.cos(f)[None, :, None] + V[:, None] * np.sin(f)[None, :, None] * achat; P = C[:, None] + D * R[:, None, None]; N = normais_grade(P, True); s = np.sign((N * D).sum(-1).mean()); return P, N * s, T
def curva(pts, n):
	"""Catmull-Rom suave por pontos de controle"""
	from scipy.interpolate import CubicSpline
	p = np.asarray(pts, float); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; t = np.linspace(0, d[-1], n); return CubicSpline(d, p, axis=0)(t)
