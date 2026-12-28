"""Formas do Breu, o Escorpião-Rei, em campos de distância. Usado por breu.py.
Corpo no espaço do modelo (frente -Z, chão y=0). Membros e cauda modelados retos: articulação na origem, osso para -Y, dorso em -Z, lado de fora em +X; o script dobra tudo."""
import numpy as np
from scipy.interpolate import PchipInterpolator, CubicSpline
from scipy.spatial import cKDTree
from malha import n3, sm, mix, rot, ruido3
import esculpe as es
from esculpe import une, tira, elip, cone, cadeia
v3 = lambda *a: np.array(a, float)
def smax(k, *ds): return -une(k, *[-d for d in ds])
def perfil(xs, ys): return PchipInterpolator(np.asarray(xs, float), np.asarray(ys, float), extrapolate=False)
def em(p, x): return p(np.clip(x, p.x[0], p.x[-1]))
def secao(u, v, a, bu, bd, e):
	"""distância aproximada a uma superelipse de meio-eixos a (u) e bu/bd (v para cima/baixo)"""
	b = np.where(v > 0, bu, bd); U = np.abs(u) / a; V = np.abs(v) / b; F = np.maximum((U ** e + V ** e) ** (1 / e), 1e-4)
	g = F ** (1 - e) * np.sqrt((U ** (e - 1) / a) ** 2 + (V ** (e - 1) / b) ** 2); return (F - 1) / np.maximum(g, .6 / np.maximum(a, b))
def curva(pts, n):
	p = np.asarray(pts, float); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(p, axis=0), axis=1))]; return CubicSpline(d, p, axis=0)(np.linspace(0, d[-1], n))
def tubo(P, C, r):
	"""distância a um tubo de raio variável ao longo de C (n,3); r do mesmo tamanho ou poucos valores a interpolar"""
	C = np.asarray(C, float); r = np.asarray(r, float); r = np.interp(np.linspace(0, 1, len(C)), np.linspace(0, 1, len(r)), r); d = np.full(len(P), 1e9)
	for i in range(len(C) - 1):
		a, ba = C[i], C[i + 1] - C[i]; q = P - a; t = np.clip(q @ ba / max(ba @ ba, 1e-12), 0, 1); d = np.minimum(d, np.linalg.norm(q - t[:, None] * ba, axis=1) - (r[i] + (r[i + 1] - r[i]) * t))
	return d
def bolas(P, C, r, k=.08, viz=4):
	"""união suave de muitas bolinhas (tubérculos)"""
	C = np.asarray(C, float); r = np.broadcast_to(np.asarray(r, float), (len(C),)); viz = min(viz, len(C)); d, i = cKDTree(C).query(P, viz); d = d.reshape(len(P), -1) - r[i].reshape(len(P), -1); o = d[:, 0]
	for j in range(1, viz): o = une(k, o, d[:, j])
	return o
def pega(P, d, C, r, k=.12, alto=.0):
	"""soma tubérculos ao corpo d: só mexe perto deles"""
	b = bolas(P, C, r); return une(k, d, b)
def dentes(C, n, r0, r1, rng, solto=.12, ate=(0, 1)):
	"""carreira de tubérculos ao longo da curva C: centros e raios, com sorte no tamanho"""
	C = np.asarray(C, float); s = np.r_[0, np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]; t = np.linspace(ate[0], ate[1], n) * s[-1]; t = t + rng.normal(0, solto * s[-1] / n, n); t = np.r_[t, (t[1:] + t[:-1]) / 2]; g = np.r_[np.ones(n), np.full(n - 1, .66)]; X = np.stack([np.interp(t, s, C[:, k]) for k in range(3)], 1); q = t / s[-1]; return X, mix(r0, r1, np.clip(q, 0, 1)) * rng.uniform(.80, 1.20, len(t)) * g
def cola(f, C, r, afunda=.30):
	"""assenta centros de tubérculo na superfície f = 0"""
	X = es.projeta(f, np.asarray(C, float), 5, .6); return X - n3(es.grad(f, X)) * (np.asarray(r) * afunda)[:, None]
# ---------- casca da superfície f = 0 (grade cheia: as peças são pequenas)
def malha(f, lo, hi, h, alisa=5, proj=3):
	lo = np.asarray(lo, float); hi = np.asarray(hi, float); n = np.ceil((hi - lo) / h).astype(int) + 1; ax = [lo[i] + np.arange(n[i]) * h for i in range(3)]; G = np.stack(np.meshgrid(*ax, indexing="ij"), -1).reshape(-1, 3); V = np.empty(len(G), np.float32)
	for k in range(0, len(G), 250000): V[k:k + 250000] = f(G[k:k + 250000])
	V = V.reshape(n); b = np.concatenate([V[0].ravel(), V[-1].ravel(), V[:, 0].ravel(), V[:, -1].ravel(), V[:, :, 0].ravel(), V[:, :, -1].ravel()]);
	if b.min() < 0: print("  AVISO: peça encosta na caixa", lo, hi, b.min())
	X, F = es._redes(V, None); X = lo + X * h; F = F.reshape(-1, 4); viz = es._vizinhos(F, len(X))
	for i in range(alisa): X = X + (es._media(X, *viz) - X) * .55; X = es.projeta(f, X, 1, .1)
	X = es.projeta(f, X, proj, .1); a = np.linalg.norm(X[F[:, 0]] - X[F[:, 2]], axis=1); b = np.linalg.norm(X[F[:, 1]] - X[F[:, 3]], axis=1); T = np.where((a < b)[:, None], F[:, [0, 1, 2, 0, 2, 3]], F[:, [0, 1, 3, 1, 2, 3]]).reshape(-1, 3); return X, T, viz
def acaba(f, X, T, viz, h):
	"""normal, sombra de contato, quina (0..1), vão (0..1)"""
	Nm = es.normais(X, T); g = es.grad(f, X, h * .22); N = n3(n3(g) * .75 + Nm * .25); N = np.where(((N * Nm).sum(1) > .3)[:, None], N, Nm); m = es._media(X, *viz); esp = np.sqrt(es._media(((X - m) ** 2).sum(1) * 0 + 1, *viz)) * h; c = ((X - m) * Nm).sum(1) * 2 / esp ** 2; c = es.borra(c, viz, 1)
	ao = es.borra(es.oclusao(f, X, N, (.10, .22, .45, .8, 1.4, 2.2), 1.0), viz, 1); return N, ao, sm(.9, 4.0, c), sm(.6, 3.2, -c)
def espalha(f, lo, hi, dens, r0, r1, rng, h=.32, afunda=.35, onde=None, folga=1.5):
	"""granulação grossa: centros sobre a superfície f = 0, mais miúda que graúda"""
	X, T, _ = malha(f, lo, hi, h, 1, 1); N = es.normais(X, T); d = np.full(len(X), float(dens)) if onde is None else dens * onde(X, N); S, v = es.celulas(X, d, int(rng.integers(1 << 30)), T=T); r = r0 + (r1 - r0) * rng.random(len(S)) ** 2.4; o = np.argsort(-r); S, v, r = S[o], v[o], r[o]; ok = es.poda(S, r * folga); return (S - N[v] * (r * afunda)[:, None])[ok], r[ok]
# ==================================================================== corpo
ZM = [-3.95, -2.75, -1.35, .25, 2.05, 3.95, 6.05, 8.65]  # emendas dos sete tergitos
_z = [-4.6, -3, -1, 1, 3, 5, 7, 8.9]
LARG = perfil(_z, [4.15, 4.60, 5.10, 5.40, 5.35, 4.85, 3.75, 2.35]); TOPO = perfil(_z, [7.75, 8.05, 8.32, 8.45, 8.36, 8.12, 7.80, 7.35]); FUNDO = perfil(_z, [3.45, 3.35, 3.25, 3.20, 3.25, 3.45, 3.85, 4.45]); LADO = perfil(_z, [5.20, 5.20, 5.15, 5.15, 5.20, 5.35, 5.60, 5.85])
def tronco(P, s=1.0, e=2.25):
	"""o cilindro do mesossoma, sem placas; s = escala da seção"""
	z = P[:, 2]; yc = em(LADO, z); return secao(P[:, 0], P[:, 1] - yc, em(LARG, z) * s, (em(TOPO, z) - yc) * s, (yc - em(FUNDO, z)) * s, e)
def no_dorso(x, z, s=1.0, e=2.25):
	"""altura do dorso em (x, z)"""
	yc = em(LADO, z); a = em(LARG, z) * s; return yc + (em(TOPO, z) - yc) * s * np.maximum(1 - (np.abs(x) / a) ** e, 0) ** (1 / e)
def tergito(i, rng):
	z0, z1 = ZM[i], ZM[i + 1]; a0, a1 = z0 - .60, z1 + .34; lar = float(em(LARG, (z0 + z1) / 2)); L = z1 - z0; cs, rs = [], []; ultimo = i == 6
	incha = lambda z: np.interp((z - a0) / (a1 - a0), [0, .22, .45, .85, 1], [.930, .955, .995, 1.018, 1.030])
	# quilhas: a do meio e duas de cada lado, que crescem até um dente na beira de trás
	for q, forca in ((0., .85), (.46, 1.), (-.46, 1.)) + (((.80, .9), (-.80, .9)) if i >= 2 else ()):
		z = np.linspace(z0 + .15, z1 + .16, 24); x = q * em(LARG, z) * (1.02 if not ultimo else np.interp(z, [z0, z1], [1.0, 1.12])); y = no_dorso(x, z, incha(z)) - .05; n = max(5, int(L / .30)); c, r = dentes(np.stack([x, y, z], 1), n, .07 * forca, .21 * forca * (1.25 if ultimo else 1), rng, .10); cs.append(c); rs.append(r)
	# beira de trás em pérolas
	xb = np.linspace(-.93, .93, int(lar * 5.2)) * float(em(LARG, z1)) * incha(z1); zb = z1 + .22 - .30 * (xb / lar) ** 2; c = np.stack([xb, no_dorso(xb, zb, incha(zb)) - .06, zb], 1) + rng.normal(0, .015, (len(xb), 3)); cs.append(c); rs.append(rng.uniform(.07, .125, len(c)))
	def base(P):
		z = P[:, 2]; s = incha(z); d = tronco(P, 1.0) if False else secao(P[:, 0], P[:, 1] - em(LADO, z), em(LARG, z) * s, (em(TOPO, z) - em(LADO, z)) * s, (em(LADO, z) - em(FUNDO, z)) * s, 2.25)
		d = d + .07 * np.exp(-((np.abs(P[:, 0]) - .24 * lar) / (.16 * lar)) ** 2) * sm(z0, z0 + .5, z)  # calhas rasas entre as quilhas
		d = smax(.16, d, a0 - z, z - (a1 - .30 * (P[:, 0] / lar) ** 2)); return smax(.22, d, em(LADO, z) - .42 - P[:, 1])
	C, r = espalha(base, (-6.2, 4.4, a0 - .3), (6.2, 9.2, a1 + .3), 1.5, .055, .15, rng, onde=lambda X, N: sm(z0 + .2, z0 + .8, X[:, 2]) * sm(z1 + .32, z1 + .1, X[:, 2]) * sm(.0, .3, N[:, 1]) * (.35 + .65 * sm(.35, .7, np.abs(X[:, 0]) / lar))); cs.append(C); rs.append(r); C = np.concatenate(cs); r = np.concatenate(rs)
	gol = [(v3(rng.uniform(-.7, .7) * lar, 0, mix(z0, z1, rng.uniform(.3, .8))), rng.uniform(-.9, .9), rng.uniform(.8, 1.9)) for _ in range(2 if i in (1, 3, 4) else 0)]  # talhos velhos
	def f(P):
		d = pega(P, base(P), C, r, .10)
		for o, an, c in gol: o = o.copy(); o[1] = no_dorso(o[0], o[2]); e = v3(np.cos(an), 0, np.sin(an)) * c; a_, b_ = o - e, o + e; a_[1] = no_dorso(a_[0], a_[2]) + .10; b_[1] = no_dorso(b_[0], b_[2]) + .10; d = tira(.07, d, tubo(P, np.stack([a_, o + (0, .02, 0), b_]), [.05, .17, .04]))
		return d
	return f, (-6.3, 4.3, a0 - .35), (6.3, 9.4, a1 + .40)
def esternito(i, rng):
	z0, z1 = ZM[i], ZM[i + 1]; a0, a1 = z0 - .55, z1 + .28; lar = float(em(LARG, (z0 + z1) / 2)); incha = lambda z: np.interp((z - a0) / (a1 - a0), [0, .3, .9, 1], [.93, .985, 1.01, 1.0])
	def f(P):
		z = P[:, 2]; s = incha(z); d = secao(P[:, 0], P[:, 1] - em(LADO, z), em(LARG, z) * s * .985, (em(TOPO, z) - em(LADO, z)) * s, (em(LADO, z) - em(FUNDO, z)) * s, 2.35); d = smax(.14, d, a0 - z, z - (a1 - .22 * (P[:, 0] / lar) ** 2)); d = smax(.18, d, P[:, 1] - (em(LADO, z) - .98)); Q = np.c_[np.abs(P[:, 0]), P[:, 1:]]
		if i < 6: zm = (z0 + z1) / 2; x = lar * .60; y = float(em(LADO, zm) - (em(LADO, zm) - em(FUNDO, zm)) * (1 - .6 ** 2.35) ** (1 / 2.35)); d = tira(.05, d, cone(Q, (x - .30, y - .02, zm - .12), (x + .30, y + .10, zm + .12), .07, .07))  # estigmas: por onde ele respira
		return d
	return f, (-6.2, 2.9, a0 - .3), (6.2, 5.4, a1 + .35)
def pleura(P):
	z = P[:, 2]; ond = .050 * np.sin(P[:, 1] * 8.5 + .8 * np.sin(z * .9)) + .025 * np.sin(z * 5.2 + P[:, 1] * 2); return smax(.3, tronco(P, .945) - ond, -4.7 - z, z - 9.0)
# cefalotórax
ZP = [-11.35, -10.4, -9.0, -7.4, -5.6, -4.1, -3.35]; PLAR = perfil(ZP, [2.35, 2.85, 3.30, 3.75, 4.10, 4.28, 4.22]); PTOP = perfil(ZP, [6.55, 7.05, 7.50, 7.72, 7.85, 7.86, 7.72]); PBAI = perfil(ZP, [4.9, 4.65, 4.45, 4.3, 4.25, 4.25, 4.3])
OCU = v3(0, 7.86, -8.55)  # calombo dos olhos
OLHOS = [(v3(.80, 7.90, -9.22), .50, v3(.46, .22, -.86)), (v3(2.62, 6.18, -10.72), .30, v3(.62, .22, -.75)), (v3(2.98, 6.02, -10.10), .27, v3(.86, .22, -.42)), (v3(3.18, 5.86, -9.52), .22, v3(.95, .20, -.10))]
QUADRIL = [v3(3.10, 4.15, -8.75), v3(3.70, 4.05, -7.15), v3(3.98, 4.05, -5.45), v3(3.85, 4.10, -3.75)]; OMBRO = v3(2.55, 4.85, -10.45); QUEL = v3(.86, 5.02, -10.85)
def prosoma(rng):
	lado = lambda z: em(PBAI, z); cs, rs = [], []; Z = lambda a, b, n=30: np.linspace(a, b, n)
	def topo(x, z): a = em(PLAR, z); return lado(z) + .55 + (em(PTOP, z) - lado(z) - .55) * np.maximum(1 - (np.abs(x) / a) ** 2.5, 0) ** (1 / 2.5)
	def quil(pts, n, r0, r1):
		p = curva(pts, 40);
		for s in (1, -1): x = p[:, 0] * s; c, r = dentes(np.stack([x, topo(x, p[:, 1]) - .03, p[:, 1]], 1), n, r0, r1, rng, .12); cs.append(c); rs.append(r)
	quil([(.95, -11.0), (1.02, -10.2), (1.20, -9.4), (1.18, -8.4), (.78, -7.5)], 13, .10, .19)  # sobrancelhas: descem do olho à testa
	quil([(1.95, -10.9), (2.15, -9.6), (2.35, -8.2), (2.15, -6.8), (1.75, -5.4), (1.95, -3.7)], 19, .09, .17); quil([(.55, -6.9), (.62, -5.6), (.85, -4.4), (1.0, -3.6)], 10, .08, .17)
	quil([(3.0, -8.6), (3.25, -7.0), (3.35, -5.4), (3.2, -3.8)], 14, .07, .13)
	x = np.linspace(-.95, .95, 46); xb = x * 4.15; zb = -3.52 - .25 * x ** 2; cs.append(np.stack([xb, topo(xb, zb) - .06, zb], 1)); rs.append(rng.uniform(.07, .12, 46))
	for s in (1, -1): z = np.linspace(-11.1, -3.6, 44); a = em(PLAR, z) * .985; cs.append(np.stack([s * a, lado(z) + .42, z], 1)); rs.append(rng.uniform(.06, .13, 44))  # beira serrilhada
	def base(P):
		x, y, z = P.T; q = np.abs(x); l = lado(z) + .55; d = secao(x, y - l, em(PLAR, z), em(PTOP, z) - l, .75 + 0 * z, 2.5)
		d = smax(.22, d, (-11.15 + .55 * np.exp(-(q / .55) ** 2) + .10 * q ** 2 * .6) - z, z + 3.40)  # testa em dois lobos
		d = une(.55, d, elip(P, (0, 7.72, -8.45), (1.46, .92, 1.62))); med = np.interp(z, [-11.2, -9.9, -9.4, -7.3, -6.6, -4.0, -3.4], [.24, .20, .0, .0, .22, .26, .16]); d = d + med * np.exp(-(q / .26) ** 2) * sm(6, 7, y)
		sul = np.minimum(np.abs(np.hypot(q - .1, (z + 3.3)) - 2.75), 9); d = d + .13 * np.exp(-(sul / .20) ** 2) * sm(.5, 1.2, q) * sm(6, 6.8, y); vale = np.exp(-(((q - 2.55) / .55) ** 2 + ((z + 7.4) / 1.3) ** 2)); d = d + .10 * vale * sm(6, 6.6, y); return tira(.22, d, elip(P, (0, 4.95, -11.75), (2.05, 1.02, 1.70)))
	C, r = espalha(base, (-4.8, 3.8, -11.8), (4.8, 9.0, -3), 2.0, .055, .16, rng, onde=lambda X, N: sm(-.1, .25, N[:, 1]) * sm(.75, 1.05, np.linalg.norm((X - OCU) * (1, .6, .8), axis=1)) * (.35 + .65 * sm(.2, .5, np.abs(X[:, 0]) / 4)) * sm(-3.6, -4.2, X[:, 2])); cs.append(C); rs.append(r); C = np.concatenate(cs); r = np.concatenate(rs)
	tal = curva([(-3.3, 6.9, -9.0), (-2.4, 7.55, -8.0), (-1.6, 7.75, -6.7), (-1.25, 7.85, -5.7)], 12); tal[:, 1] = topo(tal[:, 0], tal[:, 2]) + .06  # a cicatriz que o pai do herói deixou
	def f(P):
		d = pega(P, base(P), C, r, .10); Q = np.c_[np.abs(P[:, 0]), P[:, 1:]]; d = tira(.10, d, tubo(P, tal, [.04, .20, .23, .16, .04]))
		for c, ra, di in OLHOS: d = une(.16, d, np.linalg.norm(Q - (c - n3(di) * ra * .38), axis=1) - ra * 1.10); d = tira(.05, d, np.linalg.norm(Q - c, axis=1) - ra * 1.0)
		c, ra, _ = OLHOS[0]; sob = curva([c + n3(v3(*w)) * ra * 1.12 for w in ((-.72, -.22, -.66), (-.52, .30, -.80), (-.05, .72, -.68), (.55, .84, -.20), (.98, .60, .25), (1.25, .30, .70))], 16); d = une(.14, d, tubo(Q, sob, [.12, .22, .27, .26, .20, .08]))  # pálpebra de casca, mais baixa por dentro: olhar bravo
		return d
	return f, (-4.9, 3.6, -11.9), (4.9, 9.3, -3.0)
def coxas(P):
	"""por baixo do cefalotórax: coxas em cunha, esterno, boca"""
	Q = np.c_[np.abs(P[:, 0]), P[:, 1:]]; d = elip(P, (0, 4.55, -6.6), (3.1, 1.05, 4.0))
	for i, q in enumerate(QUADRIL): a = v3(.75, 3.62 + .05 * i, -7.4 + i * 1.05); e = cone(Q, a, q + (-.10, -.05, 0), .58, .76); d = une(.10, d, e)
	d = une(.10, d, cone(Q, (.62, 3.95, -8.9), OMBRO + (-.35, 0, .25), .60, .98)); d = une(.12, d, elip(P, (0, 3.62, -5.6), (.52, .40, .95))); return smax(.2, d, -11.0 - P[:, 2])
# ==================================================================== quelíceras (osso para -Z: são curtas, sem IK)
def quelicera(rng):
	"""local: articulação na origem, para a frente em -Z, lado de fora +X. Devolve (base com dedo fixo, dedo móvel); pivô do dedo em QDEDO"""
	df = [cone_ for cone_ in ((v3(-.30, .06, -2.62), .17, v3(.10, 0, -.10)), (v3(-.22, .05, -2.95), .13, v3(.09, 0, -.10)))]
	def f(P):
		d = secao(P[:, 0], P[:, 1], np.interp(-P[:, 2], [-.6, 0, .9, 1.9, 2.4], [.45, .60, .74, .66, .42]), np.interp(-P[:, 2], [-.6, 0, .9, 1.9, 2.4], [.40, .56, .66, .54, .32]), np.interp(-P[:, 2], [-.6, 0, .9, 1.9, 2.4], [.40, .60, .70, .60, .38]), 2.2); d = smax(.3, d, P[:, 2] - .45, -2.35 - P[:, 2]); d = une(.18, d, tubo(P, curva([(-.38, .05, -1.9), (-.54, .08, -2.7), (-.46, 0, -3.45), (-.08, -.10, -4.05)], 14), [.34, .27, .17, .03])); d = une(.05, d, cone(P, (-.40, .02, -2.45), (.10, -.02, -2.62), .19, .03), cone(P, (-.44, .0, -2.95), (.04, -.03, -3.14), .16, .02), cone(P, (-.38, .0, -3.40), (-.04, -.04, -3.56), .11, .02), bolas(P, [(x, .52 - abs(x) * .35, z) for z in np.linspace(-.7, -2.1, 7) for x in (-.34, .34)], .11)); return d + .05 * np.exp(-((P[:, 2] + 1.95) / .10) ** 2) * sm(.0, .4, P[:, 0])
	def g(P):
		d = tubo(P, curva([(0, 0, .25), (.16, .02, -.55), (.04, -.03, -1.35), (-.42, -.12, -2.10)], 14), [.30, .27, .17, .03]); return une(.05, d, cone(P, (.02, 0, -.45), (-.30, -.02, -.62), .14, .03), cone(P, (-.06, 0, -.90), (-.32, -.03, -1.02), .11, .02))
	return f, g
QDEDO = v3(.42, 0, -1.95)
# ==================================================================== cauda
CSEG = [3.75, 4.10, 4.55, 5.30, 6.70]; CLAR = [1.95, 1.98, 1.98, 1.92, 1.66]; CALT = [1.72, 1.76, 1.78, 1.74, 1.52]
def caudal(i, rng):
	"""segmento i do metassoma: oito quilhas de dentes, faces cavadas, calha no dorso"""
	L, A, B = CSEG[i], CLAR[i], CALT[i]; ax = lambda y: np.interp(-y / L, [-.05, .06, .22, .5, .80, .94, 1.03], [.62, .80, .93, .97, 1.03, 1.06, .90]) * (np.interp(-y / L, [0, .5, 1], [1.04, 1.0, .86]) if i == 4 else 1.0); cs, rs, pt = [], [], []
	ang = [(.50, 1.0, .25), (1.18, .8, .16), (1.93, .75, .16), (2.68, .9, .20)]  # ângulo a partir do dorso, altura da quilha, dente
	def raio(a, y): s, c = np.sin(a), np.cos(a); return ax(y) / ((np.abs(s) / A) ** 2.5 + (np.abs(c) / B) ** 2.5) ** (1 / 2.5)
	for a, alt, de in ang:
		for s in (1, -1):
			y = np.linspace(-.30, -L * .95, 30); r = raio(a, y) + .02; C = np.stack([s * np.sin(a) * r, y, -np.cos(a) * r], 1); n = int(L / .30); c, q = dentes(C, n, .10, de, rng, .08); cs.append(c); rs.append(q)
			if a < 1 or (i == 4 and a > 2): o = C[-1]; e = v3(s * np.sin(a), 0, -np.cos(a)); pt.append((o - e * .1, o + e * .52 + v3(0, -.42, 0), .27 if a < 1 else .22))  # espinho no fim da quilha do dorso
	if i == 4:
		for s in (1, -1, 0): y = np.linspace(-.5, -L * .92, 30); a = np.pi - s * .22; r = raio(a, y); c, q = dentes(np.stack([np.sin(a) * r, y, -np.cos(a) * r], 1), 15, .10, .20, rng); cs.append(c); rs.append(q)
	def base(P):
		x, y, z = P.T; s = ax(y); d = secao(x, -z, A * s, B * s, B * s, 2.5); t = np.arctan2(np.abs(x), -z); env = sm(-.15, -.7, y) * sm(-L * .99, -L * .84, y)
		for a, w, f_ in ((.0, .30, .22), (.84, .22, .11), (1.55, .22, .10), (2.30, .24, .11)): d = d + f_ * np.exp(-((t - a) / w) ** 2) * env
		ab = d; d = smax(.26, d, y - .10, -L - .06 - y); return d
	C = np.concatenate(cs); r = np.concatenate(rs); G, gr = espalha(base, (-2.7, -L - .5, -2.7), (2.7, .5, 2.7), 1.1, .05, .12, rng, onde=lambda X, N: sm(-.3, -.8, X[:, 1]) * sm(-L * .97, -L * .85, X[:, 1])); C = np.r_[C, G]; r = np.r_[r, gr]
	def f(P):
		d = pega(P, base(P), C, r, .11)
		for a, b, q in pt: d = une(.14, d, cone(P, a, b, q, .035))
		return d
	return f, (-2.9, -L - .85, -2.9), (2.9, .5, 2.9)
TPONTA = v3(0, -6.55, 1.55)
def telson(rng):
	"""vesícula do veneno e o aguilhão, que curva para o ventre (+Z)"""
	acu = curva([(0, -2.55, -.10), (0, -3.65, -.34), (0, -4.75, -.16), (0, -5.75, .52), TPONTA], 26); ra = [1.05, .66, .43, .25, .012]; cs, rs = [], []
	for a, n in ((2.55, 9), (3.14, 10), (1.75, 7)):
		for s in ((1, -1) if a < 3 else (1,)): t = np.linspace(.18, .86, n); rr = 1.86 * np.sin(np.clip(t * 1.02, 0, 1) * np.pi) ** .55; cs.append(np.stack([s * np.sin(a) * rr, -t * 3.3, -np.cos(a) * rr * .98], 1)); rs.append(rng.uniform(.08, .15, n))
	C = np.concatenate(cs); r = np.concatenate(rs)
	def base(P):
		d = elip(P, (0, -1.72, .02), (1.72, 1.98, 1.68)); d = une(.7, d, tubo(P, acu, ra)); d = une(.35, d, cone(P, (0, .10, -.05), (0, -.7, 0), .72, 1.0)); return d
	C = cola(base, C, r)
	def f(P): d = pega(P, base(P), C, r, .10); d = une(.16, d, cone(P, (0, -2.95, 1.10), (0, -3.72, 1.62), .34, .03)); return d  # dente debaixo do aguilhão
	return f, (-2.2, -7.0, -2.2), (2.2, .95, 2.4), acu
# ==================================================================== pedipalpos
BTRO, BFEM, BPAT, BMAO = 1.55, 5.10, 5.20, 6.35; DEDO = v3(1.62, -5.95, .12)  # pivô do dedo móvel na mão
def quilhado(L, tx, a, b, e, angs, rng, dens=1.1, nd=.34, re=.17, pontas=(), extra=None):
	"""peça de braço: seção variável, carreiras de dentes nos ângulos dados (a partir do dorso, para o lado de fora positivo)"""
	A, B = perfil(tx, a), perfil(tx, b); t = lambda y: np.clip(-y / L, tx[0], tx[-1]); cs, rs = [], []
	def pele(an, y): s, c = np.sin(an), np.cos(an); return 1 / ((np.abs(s) / em(A, t(y))) ** e + (np.abs(c) / em(B, t(y))) ** e) ** (1 / e)
	for an, k in angs: y = np.linspace(-L * .06, -L * .95, 30); r = pele(an, y) + .01; c, q = dentes(np.stack([np.sin(an) * r, y, -np.cos(an) * r], 1), max(5, int(L / nd)), re * .65 * k, re * k, rng, .12); cs.append(c); rs.append(q)
	def base(P): x, y, z = P.T; d = secao(x, -z, em(A, t(y)), em(B, t(y)), em(B, t(y)), e); d = smax(.30, d, y - .15, -L - .10 - y); return d if extra is None else extra(P, d)
	m = max(max(a), max(b)) + .9; G, gr = espalha(base, (-m, -L - .8, -m), (m, .7, m), dens, .05, .13, rng); C = np.concatenate(cs + [G]); r = np.concatenate(rs + [gr])
	def f(P):
		d = pega(P, base(P), C, r, .10)
		for p in pontas: d = une(.16, d, cone(P, p[0], p[1], p[2], .03))
		return d
	return f, (-m - .5, -L - .7, -m - .3), (m + .5, .8, m + .3)
def mao(rng):
	"""palma e dedo fixo (lado de dentro, -X). Dedo móvel em dedo()"""
	A = perfil([-.6, 0, .9, 2.2, 3.8, 5.2, 6.4, 7.2], [.55, .95, 1.85, 2.72, 3.02, 2.85, 2.25, 1.2]); B = perfil([-.6, 0, .9, 2.2, 3.8, 5.2, 6.4, 7.2], [.55, .88, 1.42, 1.86, 1.98, 1.80, 1.42, .8]); X0 = perfil([0, 2, 4, 6, 7.2], [0, .12, .10, -.18, -.5])
	fixo = curva([(-1.30, -5.0, .0), (-1.98, -7.1, .05), (-2.10, -9.2, .10), (-1.45, -11.2, .16), (-.42, -12.75, .20)], 34); rf = [1.38, 1.12, .86, .58, .08]; cs, rs = [], []; dts = []
	for an, k in ((.0, .8), (.62, 1.1), (-.62, 1.1), (1.25, .9), (-1.30, 1.2), (3.14, .7), (2.4, .9), (-2.4, .9)):
		y = np.linspace(-.7, -6.0, 34); s, c = np.sin(an), np.cos(an); r = 1 / ((np.abs(s) / em(A, -y)) ** 2.3 + (np.abs(c) / em(B, -y)) ** 2.3) ** (1 / 2.3) + .01; c_, q = dentes(np.stack([em(X0, -y) + s * r, y, -c * r], 1), 17, .10 * k, .22 * k, rng, .14); cs.append(c_); rs.append(q)
	n = 13  # serra do dedo fixo: dentes grandes e pequenos alternados, virados para o vão
	for j in range(n):
		t = mix(.17, .93, j / (n - 1)); i = int(t * 33); c = fixo[i]; g = np.interp(t, np.linspace(0, 1, 5), rf); dd = v3(1, -.18 + .3 * t, 0); h = (.92 if j % 3 == 0 else .50) * mix(1.1, .60, t) * rng.uniform(.85, 1.15); dts.append((c + n3(dd) * g * .62, c + n3(dd) * (g + h), g * .42 + .04))
	def base(P):
		x, y, z = P.T; t = -y; d = secao(x - em(X0, t), -z, em(A, t), em(B, t), em(B, t), 2.3); an = np.arctan2(x - em(X0, t), -z); ev = sm(.6, 1.8, t) * sm(6.3, 5.4, t); d = d + sum(.13 * np.exp(-((an - q) / .16) ** 2) for q in (.31, -.31, .94, -.96, 1.85, -1.85, 2.78, -2.78)) * ev; d = smax(.5, d, y - .35, -6.9 - y); d = une(.55, d, tubo(P * (1, 1, 1.12), fixo * (1, 1, 1.12), rf)); vao = elip(P, (1.62, -7.45, .1), (1.35, 1.35, 2.4)); d = tira(.35, d, vao); return d + .10 * np.exp(-(((x - 1.4) / .9) ** 2 + ((y + 5.2) / .16) ** 2)) * sm(.4, 1, x)
	cs = [cola(base, c, q) for c, q in zip(cs, rs)]; G, gr = espalha(base, (-3.8, -13.2, -2.5), (3.8, .9, 2.5), 1.5, .06, .20, rng, onde=lambda X, N: sm(-.5, -1.5, X[:, 1]) * (.45 + .9 * sm(-3.5, -7, X[:, 1])) * sm(-11.6, -9.5, X[:, 1])); C = np.concatenate(cs + [G]); r = np.concatenate(rs + [gr]); tal = [curva([(-1.9, -2.2, -1.75), (-.9, -3.1, -2.12), (.5, -3.7, -2.10), (1.3, -4.6, -1.80)], 12), curva([(-.6, -4.6, -2.02), (.0, -5.1, -1.94), (.35, -5.9, -1.65)], 8)]
	def f(P):
		d = pega(P, base(P), C, r, .11)
		for a, b, q in dts: d = une(.09, d, cone(P, a, b, q, .035))
		for c, q in zip(tal, (.20, .13)): d = tira(.08, d, tubo(P, c, [.03, q, q * 1.1, .03]))
		return d
	return f, (-4.0, -13.3, -2.7), (4.0, 1.0, 2.7)
def dedo(rng):
	"""dedo móvel: pivô na origem (DEDO na mão)"""
	C0 = curva([(-.05, .35, 0), (.62, -1.35, .0), (.72, -3.3, .0), (.02, -5.35, .02), (-1.50, -7.05, .02)], 34); rf = [1.02, 1.06, .84, .56, .07]; dts = []; n = 13; cs, rs = [], []
	for j in range(n):
		t = mix(.16, .93, j / (n - 1)); i = int(t * 33); c = C0[i]; g = np.interp(t, np.linspace(0, 1, 5), rf); T = n3(C0[min(i + 1, 33)] - C0[i - 1]); dd = n3(np.cross(T, v3(0, 0, 1.))); dd = dd if dd[0] < 0 else -dd; h = (.88 if j % 3 == 1 else .48) * mix(1.1, .60, t) * rng.uniform(.85, 1.15); dts.append((c + dd * g * .62, c + dd * (g + h), g * .42 + .04))
	for s in (1, -1): t = np.linspace(.06, .8, 30); K = C0[(t * 33).astype(int)] + np.stack([0 * t + .30 * np.interp(t, np.linspace(0, 1, 5), rf), 0 * t, s * np.interp(t, np.linspace(0, 1, 5), rf) * .84], 1); c, q = dentes(K, 15, .17, .08, rng); cs.append(c); rs.append(q)
	t = np.linspace(.05, .75, 30); g = np.interp(t, np.linspace(0, 1, 5), rf); c, q = dentes(C0[(t * 33).astype(int)] + np.stack([g * .97, 0 * t, 0 * t], 1), 14, .20, .08, rng); cs.append(c); rs.append(q)
	base = lambda P: tubo(P * (1, 1, 1.14), C0 * (1, 1, 1.14), rf); G, gr = espalha(base, (-2.2, -7.5, -1.4), (2.2, 1.7, 1.4), 1.6, .05, .14, rng, onde=lambda X, N: sm(-6, -4, X[:, 1])); C = np.concatenate(cs + [G]); r = np.concatenate(rs + [gr])
	def f(P):
		d = pega(P, base(P), C, r, .10)
		for a, b, q in dts: d = une(.09, d, cone(P, a, b, q, .035))
		return d
	return f, (-2.6, -7.6, -1.6), (2.4, 1.8, 1.6)
# ==================================================================== patas
PSEG = [("quad", 1.35), ("femur", 5.3), ("patela", 4.4), ("tibia", 4.3), ("meta", 2.9), ("tarso", 2.2)]; PTAM = [.88, .96, 1.06, 1.20]
def pata(nome, L, rng):
	"""peças da pata (tamanho 1). Seção: x = grossura, z = altura (dorso -Z)"""
	t5 = [-.04, .08, .4, .85, 1.04]
	if nome == "quad": return quilhado(L, [-.3, .0, .5, 1.0, 1.2], [.40, .62, .72, .60, .40], [.46, .70, .80, .66, .44], 2.2, ((3.0, 1.),), rng, .5, .28, .10)
	if nome == "femur": return quilhado(L, t5, [.30, .42, .46, .38, .30], [.46, .78, .92, .70, .48], 2.4, ((.0, 1.), (2.75, 1.1), (-2.75, 1.1)), rng, .8, .30, .13, ((v3(0, -L * .90, -.55), v3(0, -L * 1.02, -.98), .17),))
	if nome == "patela": return quilhado(L, t5, [.28, .40, .44, .36, .28], [.42, .66, .76, .60, .42], 2.3, ((.25, 1.), (-.25, 1.), (3.14, 1.)), rng, .7, .30, .12, ((v3(0, -L * .92, -.45), v3(0, -L * 1.03, -.80), .15),))
	if nome == "tibia": return quilhado(L, t5, [.26, .34, .34, .28, .24], [.36, .50, .48, .38, .30], 2.2, ((.0, .9), (3.14, .9)), rng, .4, .34, .10, ((v3(.12, -L * .93, .22), v3(.42, -L * 1.13, .55), .10), (v3(-.12, -L * .93, .22), v3(-.42, -L * 1.13, .55), .10)))
	if nome == "meta": return quilhado(L, t5, [.22, .28, .26, .22, .20], [.28, .34, .31, .27, .24], 2.1, ((2.8, 1.), (-2.8, 1.)), rng, .0001, .30, .09, tuple((v3(s * .15, -L * q, .14), v3(s * .40, -L * (q + .13), .42), .075) for s in (1, -1) for q in (.42, .70, .92)))
	def f(P):
		d = tubo(P, curva([(0, .05, 0), (0, -.8, -.02), (0, -1.5, .02)], 10), [.21, .22, .16]); Q = np.c_[np.abs(P[:, 0]), P[:, 1:]]; d = une(.07, d, tubo(Q, curva([(.04, -1.42, .0), (.24, -1.80, -.10), (.34, -2.12, .06), (.32, -2.32, .30)], 12), [.12, .10, .075, .010])); d = une(.05, d, cone(P, (0, -1.45, .05), (0, -1.85, .22), .10, .02))
		for q in (.35, .75, 1.12): d = une(.05, d, cone(Q, (.10, -q, .10), (.30, -q - .26, .34), .07, .012))
		return d
	return f, (-.8, -2.6, -.6), (.8, .5, .8)
# ==================================================================== pentes
def pente(rng):
	"""local: articulação na origem, abre para +X e -Z; dentes caem para trás e para baixo"""
	es_ = curva([(0, 0, 0), (1.1, -.12, .10), (2.4, -.30, .55), (3.5, -.42, 1.35)], 24)
	def f(P):
		d = tubo(P, es_, [.34, .32, .25, .08])
		for i in range(15): c = es_[2 + int(i * 20 / 14)]; L = 1.15 * (1 - .035 * i); a = c + v3(0, -.05, .10); b = a + v3(.18, -.30, 1.) * L; d = une(.04, d, cone(P, a, b, .115, .095))
		return d
	return f, (-.6, -1.3, -.6), (4.2, .6, 3.2)
# ==================================================================== o chifre do herói (a mesma conta de criaturas_heroi.py), base na origem, crescendo para +Y
def chifre():
	p = np.array([(0, .045, -.49), (0, .105, -.60), (0, .225, -.695), (0, .385, -.735), (0, .56, -.665)]); p = p - p[1]; p = curva(p, 40); R = np.array([.066, .050, .041, .035, .030, .025, .019, .012, .0025]); farpa = curva(np.array([(.006, .355, -.728), (.030, .378, -.752), (.052, .425, -.768)]) - (0, .105, -.60), 8)
	def f(P):
		d = np.full(len(P), 1e9); T = np.zeros(len(P)); W = np.zeros((len(P), 3)); r = np.interp(np.linspace(0, 1, 40), np.linspace(0, 1, 9), R)
		for i in range(39): a, ba = p[i], p[i + 1] - p[i]; q = P - a; t = np.clip(q @ ba / (ba @ ba), 0, 1); w = q - t[:, None] * ba; e = np.linalg.norm(w, axis=1) - (r[i] + (r[i + 1] - r[i]) * t); m = e < d; d = np.where(m, e, d); T = np.where(m, (i + t) / 39, T); W[m] = w[m]
		an = np.arctan2(W[:, 0], W[:, 2] * .8 + W[:, 1] * .6); g = lambda c, s: np.exp(-((T - c) / s) ** 2); a = sm(.10, .3, T) * (1 - sm(.75, 1, T)); d = d - .0042 * np.cos(an * 5) * a - .016 * g(.22, .028) - .006 * g(.285, .018) + .004 * g(.255, .012); d = une(.018, d, tubo(P, farpa, [.017, .011, .002]))
		que = -.045 + .014 * np.sin(an * 3 + 1) + .008 * np.sin(an * 7); return smax(.006, d, que - P[:, 1] + .02)  # base arrancada, em lascas
	return f, p
