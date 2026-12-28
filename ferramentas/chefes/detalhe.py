"""Miudezas de escultura para os chefes: tubérculos e espinhos semeados sobre uma pele, anéis de junta, nervuras de folha.
pele = (P, N, I, B, W, C): o que `poe` de cada bicho devolve depois de pôr uma peça na malha."""
import numpy as np
from malha import *
from pelo import sorteia
def cones(M, nome, p, n, d, L, r, cor, B, W, K=None, lados=5, bojo=.62, uv=None):
	"""um conezinho por ponto: p raiz, n normal da pele, d rumo da ponta, L altura, r raio. bojo alto = tubérculo redondo, baixo = espinho fino"""
	q = len(p); d = n3(np.asarray(d, float)); L = np.broadcast_to(np.asarray(L, float), (q,)); r = np.broadcast_to(np.asarray(r, float), (q,)); a = np.where(np.abs(d[:, 1:2]) > .9, [[1., 0, 0]], [[0, 1., 0]]); x = n3(np.cross(a, d)); y = np.cross(d, x); f = np.arange(lados) / lados * 2 * np.pi; V = []; NN = []
	for t, k in ((-.12, 1.18), (.45, bojo)):
		for j in f: rd = x * np.cos(j) + y * np.sin(j); V.append(p + d * (L * t)[:, None] + rd * (r * k)[:, None]); NN.append(n3(rd + (n * 1.1 if t < 0 else d * .5)))
	V.append(p + d * L[:, None]); NN.append(d); V = np.stack(V, 1); NN = np.stack(NN, 1); m = 2 * lados + 1; I = []
	for j in range(lados): k = (j + 1) % lados; I += [[j, k, lados + k], [j, lados + k, lados + j], [lados + j, lados + k, 2 * lados]]
	I = (np.array(I)[None] + (np.arange(q) * m)[:, None, None]).reshape(-1, 3); R = lambda v: np.repeat(v, m, 0); cor = np.asarray(cor, float); cor = np.broadcast_to(cor, (q, cor.shape[-1])); cor = np.c_[cor, np.ones(q)] if cor.shape[1] == 3 else cor; C = R(cor).copy(); C[:, 3] *= np.tile(np.r_[np.full(lados, .55), np.ones(lados + 1)], q)
	M.junta(nome, V.reshape(-1, 3), NN.reshape(-1, 3), I, C=C, K=None if K is None else R(np.broadcast_to(K, (q, 4))), B=R(B), W=R(W), UV=None if uv is None else R(uv))
def salpica(M, nome, pele, dens, r, alt, rng, tinta=1.0, deita=None, onde=None, K=None, lados=5, bojo=.62, sorte=.45):
	"""semeia tubérculos (alt perto de r) ou cerdas grossas (alt bem maior). onde(p, n) -> 0..1 filtra; deita(p, n) -> rumo; tinta multiplica a cor da pele ou é a própria cor (3,)"""
	P, N, I, B, W, C = pele; tri, q = sorteia(P, N, I, dens, rng); p = (P[tri] * q[..., None]).sum(1); n = n3((N[tri] * q[..., None]).sum(1)); c = (C[tri] * q[..., None]).sum(1); v = tri[np.arange(len(tri)), q.argmax(1)]
	if onde is not None: m = rng.random(len(p)) < onde(p, n); p, n, c, v = p[m], n[m], c[m], v[m]
	if len(p) == 0: return
	s = rng.uniform(1 - sorte, 1 + sorte, len(p)); d = n if deita is None else n3(n + deita(p, n)); cor = c.copy(); cor[:, :3] = cor[:, :3] * tinta if np.isscalar(tinta) else np.asarray(tinta)
	cones(M, nome, p, n, d, alt * s, r * s ** .7, cor, B[v], W[v], K, lados, bojo)
def anel(t, onde, larg=.012, alto=.14):
	"""gola de junta para multiplicar o raio de um tubo"""
	return 1 + sum(alto * np.exp(-((t - a) / larg) ** 2) - alto * .6 * np.exp(-((t - a - larg * 2.6) / larg) ** 2) for a in onde)
