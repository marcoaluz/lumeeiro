"""Escultura do Teiú: corpo com pele em escamas (mapa em teiu_tex.py), dentes, crista, patas com garras, toco e cauda que se solta. Uso: python3 teiu.py saida.bin [malha]
Superfícies com ossos: pele (cabeça e tronco), cauda, couro (patas), osso (dentes, garras, crista). Soltas: _olho, _palp, _lingua, _terra. CUSTOM0 = repouso xyz + papada; CUSTOM1 = normal de repouso + tipo (0 escama, 1 boca, 2 carne do toco)."""
import sys, time
from teiu_forma import *
from malha import grade, normais_grade, curva, tubo
from scipy.spatial import cKDTree
rng = np.random.default_rng(4); M = Forja(); OS = []; IX = {}; H = float(sys.argv[2]) if len(sys.argv) > 2 else .098; PASSO = 38 / 15; t0 = time.time()
def osso(n, p): IX[n] = len(OS); OS.append([n, -1, [float(x) for x in p]])
osso("cabeca", (0, 0, 2 * PASSO)); osso("queixo", BO)
for i in range(3, 10): osso("c%d" % i, (0, 0, i * PASSO))
for i in range(8, 16): osso("t%d" % i, (0, 0, i * PASSO))
for l, s in (("D", 1), ("E", -1)):
	for nm, J, F in (("F", PF, FF), ("T", PT, FT)):
		for n, p in zip(("a", "b", "p"), J): osso(n + nm + l, p * v3(s, 1, 1))
		osso("d" + nm + l, (J[2] + F * .85 + v3(0, -.30, 0)) * v3(s, 1, 1))
def pesos_z(z, cauda):
	"""três ossos vizinhos com queda de spline quadrática; a cabeça é rígida"""
	n = len(z); u = z / PASSO; i = np.clip(np.round(u).astype(int), 0, 15); f = u - i; w = np.stack([.5 * (.5 - f) ** 2, .75 - f ** 2, .5 * (.5 + f) ** 2], 1); ids = np.stack([i - 1, i, i + 1], 1); lo, hi = (8, 15) if cauda else (2, 9); ids = np.clip(ids, lo, hi); nome = np.array([IX["cabeca"]] * 3 + [IX["c%d" % k] for k in range(3, 10)] + [0] * 6) if not cauda else np.array([0] * 8 + [IX["t%d" % k] for k in range(8, 16)]); B = np.c_[nome[ids], np.zeros(n, int)]; W = np.c_[w, np.zeros(n)]
	if not cauda: r = sm(8.1, 5.1, z)[:, None]; W[:, :3] *= 1 - r; B[:, 3] = IX["cabeca"]; W[:, 3:] = r
	return B, W
X, T, vz = casca(corpo, (-3.7, -3.3, -.7), (3.7, 3.3, 38.7), H, 6, 3); N = normais(X, T); X0, N0 = X.copy(), N.copy(); print("  corpo", len(X), "%.1fs" % (time.time() - t0)); q = espelha(X)
s = -(X[:, 2] - BO[2]); an = np.arctan2(X[:, 1] - BO[1], s); casco = np.minimum(tubo_v(X), une(.35, cabeca_v(q / EC), mandibula(q / EC), papada(q / EC)) * 1.2); fundo = np.clip(-casco - .05, 0, 2); dentro = sm(.05, .20, borra(fundo, vz, 1)) * (s > -2.2) * (np.linalg.norm(q - OL, axis=1) > RO * 1.45) * (np.linalg.norm((q - v3(1.98, .42, 4.95) * EC) , axis=1) > .75) * (np.linalg.norm(q - v3(.52, .42, .42) * EC, axis=1) > .4)
ao = borra(oclusao(corpo, X, N, (.05, .12, .25, .5, .9, 1.5), 1.15), vz, 2); od = np.linalg.norm(q - OL, axis=1); nar = np.linalg.norm(q - v3(.52, .42, .42) * EC, axis=1); ouv = np.linalg.norm((q - v3(1.98, .42, 4.95) * EC) / v3(1, 1.3, 1), axis=1); esc = mix(.18, 1, sm(.10, .30, nar)) * mix(.22, 1, sm(.25, .5, ouv)) * mix(.35, 1, sm(RO * 1.02, RO * 1.28, od))
mus = .05 * ruido3(X, .5, 3, 3) + .03 * ruido3(X, 1.2, 5, 2); X = X + N * (mus * (1 - dentro) * sm(1, 5, X[:, 2]) * sm(38, 30, X[:, 2]))[:, None]; N = normais(X, T)
carne = mix(v3(.52, .20, .17), v3(.20, .035, .045), sm(.2, 1.0, fundo)[:, None]) * mix(.8, 1.15, sm(-.3, .3, ruido3(X0, 3.0, 15, 2)))[:, None]; carne = mix(carne, v3(.02, .004, .006), sm(4.4, 6.0, X0[:, 2])[:, None]); cor = mix(np.ones((len(X), 3)), carne, dentro[:, None])
B, W = pesos_z(X0[:, 2], False); b0 = (FU + FL) / 2; baixo = np.where(s > .02, sm(b0 + .03, b0 - .03, an), (an < 0) * sm(BO[1] - .1, BO[1] - .7, X0[:, 1])); mand = baixo * sm(-1.5, .5, s); B[:, 2] = IX["queixo"]; cz = W[:, 3:4].copy(); W[:, 2] = 0; W = W / np.maximum(W.sum(1, keepdims=True), 1e-9); W *= (1 - mand)[:, None]; W[:, 2] = mand
papo = np.exp(-(((X0 - v3(0, -1.55, 4.6)) / v3(1.7, 1.2, 2.3)) ** 2).sum(1)) * (1 - dentro); U = uv(X0); frente_ = X0[T].mean(1)[:, 2] < CORTE
def pedaco(sel): i = np.unique(T[sel]); m = np.full(len(X), -1); m[i] = np.arange(len(i)); return i, m[T[sel]]
for nome, sel, cd in (("pele", frente_, False), ("+cauda", ~frente_, True)):
	i, F = pedaco(sel); b, w = pesos_z(X0[i, 2], True) if cd else (B[i], W[i])
	if not cd: b3, w3 = pesos_z(X0[i, 2], False); tr = X0[i, 2] > 8; b = np.where(tr[:, None], b3, b); w = np.where(tr[:, None], w3, w)
	M.junta(nome, X[i], N[i], F, C=np.c_[cor[i] * esc[i, None], ao[i]], UV=U[i], K=np.c_[X0[i], papo[i]], K1=np.c_[N0[i], dentro[i]], B=b, W=w)
	# tampa: músculos em cunha em volta da vértebra
	e = np.sort(np.concatenate([F[:, [0, 1]], F[:, [1, 2]], F[:, [2, 0]]]), 1); e, c = np.unique(e, axis=0, return_counts=True); an_ = np.unique(e[c == 1]); P = X[i][an_]; ang = np.arctan2(P[:, 0], P[:, 1]); o = np.argsort(ang); P = P[o]; ang = ang[o]; nr = 14; r = np.linspace(1, 0, nr); c0 = v3(0, P[:, 1].mean(), P[:, 2].mean()); sg = 1 if not cd else -1; R_, A_ = np.meshgrid(r, ang, indexing="ij"); cun = np.abs(np.sin(A_ * 4)); z = sg * ((.55 * (1 - R_) ** .7 + .55 * cun * np.sin(np.clip(R_, 0, 1) * np.pi) ** .8 * (R_ > .22)) if not cd else (.25 * (1 - R_) - .3 * cun * np.sin(R_ * np.pi))); z = z * sm(1.0, .85, R_) + .35 * sg * np.exp(-(R_ / .16) ** 2); Q = c0 + (P - c0)[None] * R_[..., None]; Q[..., 2] += z; Nn = normais_grade(Q, True); Nn = Nn * np.sign((Nn[..., 2] * sg).mean()); cc = mix(v3(.42, .07, .06), v3(.62, .26, .20), cun.ravel()[:, None]); cc = mix(cc, v3(.78, .66, .50), sm(.20, .14, R_.ravel())[:, None]); cc = mix(cc, v3(.10, .02, .02), (np.exp(-((R_.ravel() - .24) / .06) ** 2) * .8)[:, None]); e_ = Q.reshape(-1, 3); b, w = pesos_z(np.full(len(e_), c0[2]), cd); M.junta(nome, e_, Nn.reshape(-1, 3), grade(nr, len(P), True), C=np.c_[cc, np.ones(len(e_))], UV=np.zeros((len(e_), 2)) + .5, K=np.c_[e_, 0 * w[:, :1]], K1=np.c_[Nn.reshape(-1, 3), np.full(len(e_), 2.)], B=b, W=w)
# ---------- peças de osso: rígidas no osso mais próximo
sel = X0[:, 2] < CORTE; arv = cKDTree(X0)
def peca(P, N, I, cor, i=None, B_=None, W_=None, tipo=0., uv_=None, nome="osso"):
	n = len(P); b = np.tile(B[i], (n, 1)) if B_ is None else np.tile(B_, (n, 1)); w = np.tile(W[i], (n, 1)) if W_ is None else np.tile(W_, (n, 1)); M.junta(nome, P, N, I, C=np.c_[np.broadcast_to(cor, (n, 3)), np.ones(n)], UV=np.zeros((n, 2)) if uv_ is None else uv_, K=np.c_[P, np.zeros(n)], K1=np.c_[N, np.full(n, tipo)], B=b, W=w)
def dente(base, dir_, L, r, curvo, osso_, k=9, m=7):
	q = np.linspace(0, 1, m); d = n3(dir_); C = base + d * (q * L)[:, None] + v3(0, 0, 1) * (q ** 2 * curvo)[:, None]; P, Nn, _ = tubo(C, r * (1 - q) ** .7 + .004, k); peca(P.reshape(-1, 3), Nn.reshape(-1, 3), grade(m, k, True), mix(v3(.50, .40, .24), v3(.86, .80, .64), np.repeat(q, k)[:, None]), B_=[IX[osso_], 0, 0, 0], W_=[1., 0, 0, 0], tipo=1.)
for an_, os_, sg, zt in ((FU, "cabeca", -1, .10), (FL, "queixo", 1, 0.)):
	for sx in (1, -1):
		for i in range(15):
			z = .42 + i * .235 + zt; s_ = BO[2] - z; y = BO[1] + s_ * np.tan(an_); zq = np.full(200, z); xs = np.linspace(0, 2.6, 200); d = corpo(np.c_[xs, np.full(200, y - sg * .12), zq]); j = np.where(d < 0)[0]
			if len(j) == 0: continue
			xf = xs[j[-1]]; L = (.17 + .15 * np.exp(-((i - 3.0) / 1.8) ** 2) + .10 * np.exp(-((i - 10) / 3) ** 2)) * rng.uniform(.85, 1.15); dente(v3(sx * (xf - (.26 if sg < 0 else .38)), y - sg * .10, z), v3(sx * .06, sg, .10), L * .92 + .10, .075, .06, os_)
z = 6.0; i = 0
while z < CORTE - .4:  # crista: escamas em quilha, baixas e inclinadas para trás
	h = np.interp(z, [6, 8, 12, 18, 23], [.16, .42, .50, .38, .22]) * (1 + .12 * (i % 2)); L = h * 1.35; tt = arv.query(v3(0, 3, z))[1]; b = X[arv.query(v3(0, ft(z) + .15, z))[1]] * v3(0, 1, 1); q = np.linspace(0, 1, 8); C = b + v3(0, -.10, 0) + v3(0, 1, 0) * (np.sin(q * 1.35) * h)[:, None] + v3(0, 0, 1) * ((q ** 1.5) * h * 1.1)[:, None]; Pp, Nn, _ = tubo(C, L * .5 * (1 - q) ** .62 + .004, 10, ref=(1, 0, 0), achat=1.0); Pp[..., 0] *= .42; Nn = n3(Nn * v3(2.4, 1, 1)); ii = arv.query(b)[1]; b_, w_ = pesos_z(np.array([z]), False); peca(Pp.reshape(-1, 3), Nn.reshape(-1, 3), grade(8, 10, True), mix(v3(.030, .026, .022), v3(.62, .40, .11), np.repeat(q ** 1.4, 10)[:, None]), B_=b_[0], W_=w_[0], tipo=2.); z += L * .80; i += 1
# ---------- patas
for tras, J, F, D, nm, e in ((False, PF, FF, DF, "F", 1.16), (True, PT, FT, DT, "T", 1.36)):
	Y, U_, vv = casca(lambda p: pata(p, tras), J[0] - v3(2.2, 2.9, 7), J[0] + v3(6.8, 2.6, 3.6), .092, 5, 3); Ny = normais(Y, U_); a, b, c, d = pata_v(Y, J, F, D, tras); lim = (Y - J[2]) @ F - .95 * e; Bp, Wp = pesos(np.stack([a, b, np.maximum(np.minimum(c, d), lim), np.maximum(d, -lim)], 1), np.arange(4), .42); ao_ = borra(oclusao(lambda p: np.minimum(pata(p, tras), corpo(p)), Y, Ny, (.05, .12, .25, .5, .9), 1.1), vv, 2); al = (Y - J[0]) @ n3(J[1] - J[0]); Y0 = Y.copy(); Y = Y + Ny * (.03 * ruido3(Y, 1.5, 9, 2))[:, None]
	fl = .5 + .5 * np.sin(np.where(Bp[:, 0] == 0, al * 2.7, 3 + Y[:, 1] * 3.0) + 1.2 * ruido3(Y0, .9, 3, 2)); ven = sm(.1, -.6, Ny[:, 1])
	for l, sx in (("D", 1), ("E", -1)):
		f = v3(sx, 1, 1); ids = np.array([IX[k + nm + l] for k in "abpd"]); M.junta("couro", Y * f, Ny * f, U_, C=np.c_[np.ones((len(Y), 3)), ao_], UV=np.c_[fl, ven], K=np.c_[Y0 * f, 0 * ao_], K1=np.c_[Ny * f, 0 * ao_], B=ids[Bp], W=Wp)
		for g, L, r, q in dedos(J[2], F, D, .62 * e):  # garras
			k = np.linspace(0, 1, 12); L2 = .62 * (1.25 if tras else 1.05); C = q[-1] - g * .10 + g * (np.sin(k * 1.55) * L2)[:, None] + v3(0, 1, 0) * (.13 * np.sin(k * np.pi) + .05 - (1 - np.cos(k * 1.55)) * .30)[:, None]; P, Nn, _ = tubo(C, r * .92 * (1 - k) ** .72 + .008, 10, achat=1.0); e_ = P.reshape(-1, 3) * f; peca(e_, Nn.reshape(-1, 3) * f, grade(12, 10, True), mix(v3(.075, .055, .040), v3(.016, .013, .013), np.repeat(k, 10)[:, None]), B_=[ids[3], 0, 0, 0], W_=[1., 0, 0, 0], tipo=3.)
print("  patas %.1fs" % (time.time() - t0))
# ---------- soltas: olho, pálpebra, língua bífida, lombo de terra
nr, na = 22, 40; R_, A_ = np.meshgrid(np.linspace(0, 1, nr) * 2.1, np.arange(na) / na * 2 * np.pi, indexing="ij"); dn = np.stack([np.sin(R_) * np.cos(A_), np.sin(R_) * np.sin(A_), -np.cos(R_)], -1).reshape(-1, 3); cn = 1 + .05 * np.exp(-(R_.ravel() / .7) ** 4); Tn = n3(np.array([1., 0, 0]) - dn * dn[:, :1]); M.junta("_olho", dn * cn[:, None] * RO, dn, grade(nr, na, True), UV=dn[:, :2] * .5 + .5, UV2=np.c_[R_.ravel(), A_.ravel()], T=np.c_[Tn, np.sign((np.cross(dn, Tn) * [0, 1, 0]).sum(-1) + 1e-9)])
nl, nc = 14, 34; Q, LO = np.meshgrid(np.linspace(0, 1, nl), np.linspace(-1.7, 1.7, nc), indexing="ij"); la = 2.5 - 2.5 * Q; d = np.stack([np.cos(la) * np.sin(LO), np.sin(la), -np.cos(la) * np.cos(LO)], -1); P = d * ((1.05 + .04 * sm(.8, .96, Q) - .05 * sm(.96, 1, Q)) * RO)[..., None]; Nn = normais_grade(P, fora=np.zeros(3)); e_ = P.reshape(-1, 3); M.junta("_palp", e_, Nn.reshape(-1, 3), grade(nl, nc), UV=np.c_[np.full(len(e_), .2), np.zeros(len(e_))], K=np.c_[e_ * 1.0 + 3, np.zeros(len(e_))], K1=np.c_[Nn.reshape(-1, 3), np.zeros(len(e_))])
nt, nu = 40, 10; tt = np.linspace(0, 1, nt); a = np.arange(nu) / nu * 2 * np.pi
for sx in (1, -1): Tt, Aa = np.meshgrid(tt, a, indexing="ij"); ab = sm(.55, 1, Tt); lar = mix(.16, .035, sm(.35, 1, Tt)); P = np.stack([np.cos(Aa) * lar + sx * (.055 * (1 - ab) + .62 * ab ** 1.3), np.sin(Aa) * lar * .62, Tt], -1).reshape(-1, 3); Nn = np.stack([np.cos(Aa), np.sin(Aa), 0 * Aa], -1).reshape(-1, 3); M.junta("_lingua", P, Nn, grade(nt, nu, True), UV=np.c_[Aa.ravel() / 6.2832, Tt.ravel()], K=np.ones((nt * nu, 4)))
nr, na = 26, 60; R_, A_ = np.meshgrid(np.linspace(0, 1, nr), np.arange(na) / na * 2 * np.pi, indexing="ij"); x, z = R_ * np.sin(A_) * 3.4, R_ * np.cos(A_) * 5.2; gr = ruido3(np.stack([x, 0 * x, z], -1).reshape(-1, 3), .9, 7, 4).reshape(R_.shape); tor = np.abs(ruido3(np.stack([x, 0 * x + 5, z], -1).reshape(-1, 3), 1.6, 17, 3)).reshape(R_.shape); y = 2.3 * (1 - R_ ** 2) ** 1.3 * (1 + .35 * gr) + tor * .50 * (1 - R_ ** 4) - .35 * R_; P = np.stack([x, y, z], -1); Nn = normais_grade(P, True); Nn = Nn * np.sign(Nn[..., 1].mean()); M.junta("_terra", P.reshape(-1, 3), Nn.reshape(-1, 3), grade(nr, na, True), UV=np.c_[x.ravel(), z.ravel()], K=np.c_[P.reshape(-1, 3), R_.ravel()], C=np.c_[np.ones((nr * na, 3)), mix(.35, 1, sm(0, .35, tor + .3 * (gr + .3))).ravel()])
for k in range(70):  # torrões
	an_ = rng.uniform(0, 6.283); rr = rng.uniform(.25, 1.05); c = v3(np.sin(an_) * rr * 3.4, 2.1 * (1 - min(rr, 1) ** 2) + .1, np.cos(an_) * rr * 5.2); r = rng.uniform(.18, .55); u, v = np.meshgrid(np.linspace(.001, np.pi - .001, 8), np.arange(10) / 10 * 6.283, indexing="ij"); d = np.stack([np.sin(u) * np.cos(v), np.cos(u), np.sin(u) * np.sin(v)], -1); P = c + d * (r * (1 + .5 * ruido3((d * 1.3 + k * 3).reshape(-1, 3), 1., 3, 2).reshape(u.shape)))[..., None]; Nn = normais_grade(P, True, fora=c); M.junta("_terra", P.reshape(-1, 3), Nn.reshape(-1, 3), grade(8, 10, True), UV=P.reshape(-1, 3)[:, [0, 2]], K=np.c_[P.reshape(-1, 3), np.full(80, .5)], C=np.ones((80, 4)) * .9)
hz = lambda i: float(fb(min(i * PASSO, 37.6))); M.grava(sys.argv[1], {"ossos": OS, "passo": PASSO, "olho": {"p": OL.tolist(), "r": RO, "d": DO.tolist()}, "boca": BO.tolist(), "fecha": float(np.radians(24.6)), "ventre": [hz(i) for i in range(16)]}); print("  tempo %.1fs" % (time.time() - t0))
