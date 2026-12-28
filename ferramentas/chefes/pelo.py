"""Pelo dos chefes da expansão: sorteia fios sobre uma malha e os grava como lâminas de 5 vértices que o shader vira para a câmera.
Vértice = linha do meio do fio; NORMAL = normal da pele; TANGENT.xyz = direção do fio, TANGENT.w = lado; UV = (0 raiz..1 ponta, sorteio); UV2 = (largura com o sinal do lado, comprimento); COLOR = cor da ponta, sombra."""
import numpy as np
from malha import *
RALO = .58  # quanto da densidade pedida vira fio de verdade (o fio engorda para compensar)
def sorteia(P, N, I, dens, rng):
	"""pontos ao acaso, uniformes por área: devolve triângulos escolhidos, pesos e áreas"""
	A = np.linalg.norm(np.cross(P[I[:, 1]] - P[I[:, 0]], P[I[:, 2]] - P[I[:, 0]]), axis=1) * .5; d = dens if np.isscalar(dens) else dens[I].mean(1); A = A * d; n = int(A.sum()); t = np.searchsorted(np.cumsum(A), rng.random(n) * A.sum()); t = np.minimum(t, len(I) - 1); a, b = rng.random(n), rng.random(n); f = a + b > 1; a[f], b[f] = 1 - a[f], 1 - b[f]; return I[t], np.stack([1 - a - b, a, b], 1)
def fios(M, nome, P, N, D, L, w, cor, ao, B, W, curva_=.35, rng=None, meio=.55):
	"""P raiz, N normal, D direção (não precisa ser unitária), L comprimento, w largura; curva_ = quanto deita na ponta"""
	n = len(P); v = lambda x: np.broadcast_to(np.asarray(x, float), (n,)); L, w, ao, cv = v(L), v(w), v(ao), v(curva_); cor = np.broadcast_to(cor, (n, 3)); D = n3(D); G = n3(D - N * (D * N).sum(-1, keepdims=True) + 1e-6); r = rng.random(n)
	pt = lambda t: P + D * (L * t)[:, None] + G * (L * cv * t * t * .5)[:, None] - N * (L * cv * t * t * .35)[:, None]; tg = lambda t: n3(D + G * (cv * t)[:, None] - N * (cv * t * .7)[:, None])
	T = (0., 0., meio, meio, 1.); S = (1, -1, 1, -1, 1); Q = np.stack([pt(t) for t in T], 1); Dn = np.stack([tg(t) for t in T], 1); nn = np.repeat(N[:, None], 5, 1); tt = np.tile(np.array(T), (n, 1)); ss = np.tile(np.array(S, float), (n, 1)); I = np.array([[0, 1, 2], [1, 3, 2], [2, 3, 4]])[None] + (np.arange(n) * 5)[:, None, None]; R = lambda x: np.repeat(x, 5, 0)
	junta_crua(M, nome, Q.reshape(-1, 3), nn.reshape(-1, 3), I.reshape(-1, 3), np.concatenate([Dn, ss[..., None]], -1).reshape(-1, 4), np.c_[R(cor), R(ao)], np.stack([tt.ravel(), R(r)], -1), np.stack([R(w) * ss.ravel(), R(L)], -1), np.zeros((n * 5, 4)), R(B), R(W))
def junta_crua(M, nome, P, N, I, T, C, UV, UV2, K, B, W):
	"""como Malha.junta, sem mexer na ordem dos triângulos nem descartar os que têm área nula"""
	W = np.asarray(W, float); W = W / np.maximum(W.sum(1, keepdims=True), 1e-9); M.sup.setdefault(nome, []).append([np.asarray(x).astype(F) for x in (P, n3(np.asarray(N, float)), T, C, UV, UV2, K, B, W)] + [np.asarray(I, np.int64)])
def veste(M, nome, pele, dens, comp, larg, rumo, cor, rng, deita=.75, curva_=.35, tufo=.35, perto=1.0, tufo_f=2.2, longe=None, ao=1.0, sorte=.25):
	"""pele = (P, N, I, B, W). rumo(P, N) -> direção em que o pelo deita; cor(P, n) -> cor da ponta; dens, comp podem ser função de P. longe = nome da superfície rala para ver de longe"""
	P, N, I, B, W = pele; P = np.asarray(P, float); N = np.asarray(N, float); d = (dens(P) if callable(dens) else dens) * RALO; larg = larg * RALO ** -.45; tri, q = sorteia(P, N, I, d, rng); p = (P[tri] * q[..., None]).sum(1); nn = n3((N[tri] * q[..., None]).sum(1)); k = tri[np.arange(len(tri)), q.argmax(1)]; n = len(p)
	r = rumo(p, nn); r = r - nn * (r * nn).sum(-1, keepdims=True); g = np.stack([ruido3(p + 31 * i, tufo_f, 40 + i, 2) for i in range(3)], -1); D = n3(n3(r + 1e-6) * deita + nn * (1 - deita) + g * tufo + rng.normal(0, .10, (n, 3))); L = (comp(p) if callable(comp) else np.full(n, float(comp))) * rng.uniform(1 - sorte, 1 + sorte, n); c = cor(p, n); a = ao(p) if callable(ao) else np.full(n, float(ao)); w = np.full(n, larg) * rng.uniform(.75, 1.25, n)
	fios(M, nome, p, nn, D, L, w, c, a, B[k], W[k], curva_, rng)
	if longe: m = rng.random(n) < .22; fios(M, longe, p[m], nn[m], D[m], L[m] * 1.08, w[m] * 2.3, c[m], a[m], B[k][m], W[k][m], curva_, rng)
