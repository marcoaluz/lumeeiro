"""Louva-a-deus entre folha seca e orquídea. Frente -Z, pés em y=0, altura 9. Uso: python3 louva.py saida.bin
K = (junta fraca, fio da lâmina, translucidez, tipo: 0 casca, 1 olho, 2 ocelo, 3 lóbulo de pétala). Asas: superfície própria, abertas em leque pelo shader."""
import sys, numpy as np
from malha import *
M = Malha(); rng = np.random.default_rng(5); OS = []; IX = {}
def osso(nome, pai, pos): IX[nome] = len(OS); OS.append([nome, IX.get(pai, -1), [float(x) for x in pos]])
T0 = np.array([0, 4.25, .9]); PR = np.array([0, 4.75, -.15]); PES = np.array([0, 7.45, -1.75]); CAB = np.array([0, 7.75, -2.05])
osso("raiz", "", (0, 0, 0)); osso("torax", "raiz", T0); osso("pro", "torax", PR); osso("cabeca", "pro", CAB)
AB = [np.array(p) for p in ((0, 4.35, 1.6), (0, 4.55, 2.7), (0, 4.95, 3.8), (0, 5.6, 4.8))]
for i, p in enumerate(AB): osso("abd%d" % i, "torax" if i == 0 else "abd%d" % (i - 1), p)
CO = np.array([.55, 6.55, -1.45]); LCO, LFE, LTI = 2.1, 3.3, 2.0
for l, s in (("D", 1), ("E", -1)):
	f = np.array([s, 1, 1]); c = CO * f; osso("coxa" + l, "pro", c); osso("femur" + l, "coxa" + l, c + (0, -LCO, 0)); osso("tibia" + l, "femur" + l, c + (0, -LCO - LFE, 0))
QU = {"A": np.array([.55, 4.1, .35]), "B": np.array([.6, 4.1, 1.35])}; LF, LT, LS = 3.7, 3.9, 1.15
for n, h in QU.items():
	for l, s in (("D", 1), ("E", -1)): f = np.array([s, 1, 1]); q = h * f; osso("pf" + n + l, "torax", q); osso("pt" + n + l, "pf" + n + l, q + (0, -LF, 0)); osso("ps" + n + l, "pt" + n + l, q + (0, -LF - LT, 0))
CLARO = np.array([.58, .43, .32]); ROSA = np.array([.52, .20, .18]); FOLHA = np.array([.36, .235, .135]); ESC = np.array([.115, .068, .045]); CREME = np.array([.80, .72, .60])
def bw(nome, n): return np.tile([IX[nome], 0, 0, 0], (n, 1)), np.tile([1., 0, 0, 0], (n, 1))
def mancha(P, a, b, e=.9, sem=0): r = ruido3(P, e, sem, 4); r2 = ruido3(P, e * 4, sem + 3, 3); return mix(np.asarray(a), np.asarray(b), sm(-.45, .5, r + .4 * r2)[:, None]) * (1 - .45 * sm(.25, .55, r2))[:, None]
def poe(P, N, I, cor, ao, k, B, W, uv): n = len(P); M.junta("casca", P, N, I, C=np.c_[np.broadcast_to(cor, (n, 3)), np.broadcast_to(ao, n)], K=np.broadcast_to(k, (n, 4)), B=B, W=W, UV=uv)
def cano(C, R, nu, nome, ca, cb, achat=1., ref=(0, 0, 1), junta=None, sem=0, fecha=True):
	P, N, _ = tubo(C, R, nu, ref, achat); nv = len(C); e = P.reshape(-1, 3); t = np.repeat(np.linspace(0, 1, nv), nu); B, W = bw(nome, len(e)) if isinstance(nome, str) else nome(e); j = np.zeros(len(e)) if junta is None else junta(t); poe(e, N.reshape(-1, 3), grade(nv, nu, True), mancha(e, ca, cb, .9, sem), 1 - .5 * j, np.stack([j, 0 * j, 0 * j, 0 * j], -1), B, W, np.stack([np.tile(np.arange(nu) / nu, nv) * 2, t * 3], -1))
def lamina(raiz, D, X, contorno, nome, cor, borda, nv=22, nu=11, curv=.12, k3=1., sem=0, ond=.06, esp=.03):
	"""lóbulo de pétala / folha: contorno(t) -> (x mínimo, x máximo) ao longo de D"""
	D = n3(np.asarray(D, float)); X = np.asarray(X, float); X = n3(X - D * (X @ D)); Z = np.cross(D, X); L = contorno[0]; t = np.linspace(0, 1, nv); u = np.linspace(0, 1, nu); T, U = np.meshgrid(t, u, indexing="ij"); a, b = contorno[1](T), contorno[2](T); x = mix(a, b, U); q = np.abs(U - .0) if contorno[3] else np.abs(U * 2 - 1); z = curv * q ** 2 + ond * np.sin(T * 13 + U * 3) * q ** 2 - .03 * np.exp(-((U - (0 if contorno[3] else .5)) / .05) ** 2); P = np.asarray(raiz, float) + D * (T * L)[..., None] + X * x[..., None] + Z * z[..., None]; N = normais_grade(P); e = P.reshape(-1, 3); nn = N.reshape(-1, 3); qq = q.ravel(); c = mix(mancha(e, cor, cor * .72, 1.2, sem), np.broadcast_to(borda, (len(e), 3)), (sm(.62, 1, qq) * .85)[:, None]); B, W = bw(nome, len(e)) if isinstance(nome, str) else nome(e); uv = np.stack([U.ravel() * (1 if contorno[3] else 2) - (0 if contorno[3] else 1), T.ravel() * 2], -1); k = np.stack([0 * qq, 0 * qq, np.full(len(e), k3), np.full(len(e), 3.)], -1); poe(e, nn, grade(nv, nu), c, 1 - .25 * (1 - qq), k, B, W, uv)
# ---------- pronoto: haste com escudo de folha
C = curva([PR + (0, -.25, .35), PR + (0, .35, -.05), (0, 6.2, -1.05), (0, 7.05, -1.55), PES + (0, .15, -.05)], 40); q = np.linspace(0, 1, 40); R = np.interp(q, [0, .15, .45, .72, .85, 1], [.60, .50, .36, .50, .42, .30]); cano(C, R, 26, "pro", FOLHA, CLARO * .8, 1.15, junta=lambda t: sm(.06, 0, t) + sm(.95, 1, t))
ax = n3(np.array([0, 7.3, -1.7]) - PR); 
for s in (-1, 1): lamina(PR + ax * .55 + (0, .12, .30), ax, (s, 0, .0), (2.75, lambda t: 0 * t, lambda t: .12 + 1.35 * np.sin(np.clip(t * 1.02, 0, 1) ** .72 * np.pi) ** .8 * (1 + .10 * np.sin(t * 24)) , True), "pro", FOLHA * 1.05, CLARO, 34, 12, .30, .8, 3 + s)
# ---------- tórax e abdome segmentado, erguido como folha enrolada
C = curva([T0 + (0, .45, -1.25), T0 + (0, .10, -.5), T0 + (0, -.05, .3), AB[0] + (0, 0, .25)], 22); cano(C, np.interp(np.linspace(0, 1, 22), [0, .3, .7, 1], [.42, .78, .82, .66]), 28, "torax", FOLHA, CLARO * .75, .9, sem=4)
def pab(P):
	z = P[:, 2]; ys = [1.0, 2.1, 3.2, 4.3, 5.6]; B = np.zeros((len(P), 4)); W = np.zeros((len(P), 4)); j = np.clip(np.searchsorted(ys, z) - 1, 0, 3); f = sm(0, 1, (z - np.array(ys)[j]) / 1.1); B[:, 0] = [IX["abd%d" % max(0, k - 1)] for k in j]; B[:, 1] = [IX["abd%d" % k] for k in j]; W[:, 0] = 1 - f; W[:, 1] = f; return B, W
C = curva([(0, 4.3, 1.1), AB[0], AB[1], AB[2], AB[3], (0, 6.5, 5.55)], 90); q = np.linspace(0, 1, 90); seg = (q * 7.6) % 1; R = np.interp(q, [0, .12, .4, .7, .9, 1], [.55, .80, 1.05, .86, .45, .08]) * (1 + .10 * seg ** 2 - .07 * np.exp(-(seg / .10) ** 2)); cano(C, R, 34, pab, FOLHA * .9, CLARO * .8, .72, junta=lambda t: .55 * np.exp(-(((t * 7.6) % 1) / .07) ** 2) * (t > .1), sem=6)
for i in range(7):
	t = (i + .75) / 7.6; c = C[int(t * 89)]; d = n3(C[min(89, int(t * 89) + 3)] - c); r = R[int(t * 89)]
	for s in (-1, 1): lamina(c + (s * r * .82, .05, 0), d * .75 + np.array([s * .55, .15, 0]), (s * .5, .4, -.5), (1.15 * (1 - .08 * i), lambda t: -.42 * np.sin(np.clip(t, 0, 1) ** .6 * np.pi) ** .8, lambda t: .42 * np.sin(np.clip(t, 0, 1) ** .6 * np.pi) ** .8, False), pab, ROSA * .8, CREME, 12, 9, .10, 1., 10 + i)
# ---------- cabeça triangular
hx = lambda p: CAB + np.asarray(p, float)
th, ph = np.meshgrid(np.linspace(0, np.pi, 40), np.arange(56) / 56 * 2 * np.pi, indexing="ij"); d = np.stack([np.sin(th) * np.sin(ph), np.cos(th), -np.sin(th) * np.cos(ph)], -1); y = d[..., 1]; larg = mix(.16, 1.02, sm(-1.0, .55, y)) * mix(1, .86, sm(.6, 1, y)); P = np.stack([d[..., 0] / np.maximum(np.sin(th), .15) * np.sin(th) ** .75 * larg, .36 + .62 * y - .45 * sm(0, -1, y), d[..., 2] * mix(.24, .44, sm(-1, .2, y)) - .16 * sm(-.2, -1, y)], -1); P[..., 1] += .16 * np.exp(-(P[..., 0] / .12) ** 2) * sm(.3, 1, y) + .10 * sm(.55, .95, np.abs(P[..., 0])); P[..., 2] -= .06 * np.exp(-((np.abs(P[..., 0]) - .22) / .06) ** 2) * sm(-.3, .4, y) * (d[..., 2] < 0); N = normais_grade(P, True, np.array([0, .3, 0])); e = P.reshape(-1, 3); B, W = bw("cabeca", len(e)); poe(hx(e), N.reshape(-1, 3), grade(40, 56, True), mancha(e, CLARO, FOLHA, 2.0, 8) * mix(1, .45, sm(-.2, -.75, e[:, 1]))[:, None], 1, np.zeros(4), B, W, np.stack([ph.ravel() / 3.14, th.ravel()], -1))
C = curva([hx((0, .85, .05)), hx((0, 1.25, .02)), hx((.03, 1.62, -.10)), hx((-.02, 1.95, -.05))], 16); cano(C, np.linspace(.20, .012, 16) * (1 + .15 * np.sin(np.linspace(0, 9, 16))), 14, "cabeca", CLARO, ROSA, .55, sem=2)  # chifre de folha
for s in (-1, 1):
	t, f = np.meshgrid(np.linspace(0, np.pi, 30), np.arange(40) / 40 * 2 * np.pi, indexing="ij"); d = np.stack([np.sin(t) * np.cos(f), np.cos(t), np.sin(t) * np.sin(f)], -1).reshape(-1, 3); ax3 = np.array([.44, .62, .47]); A = rot((0, 0, 1), -s * .38) @ rot((0, 1, 0), s * .2); P = (d * ax3) @ A.T; N = n3((d / ax3)) @ A.T; tip = np.maximum(0, d[:, 1]) ** 6; P = P + (A @ np.array([0, .20, 0])) * tip[:, None]; B, W = bw("cabeca", len(d)); poe(hx(P + (s * .86, .52, -.08)), N, grade(30, 40, True), mix(np.array([.50, .47, .30]), np.array([.42, .20, .20]), sm(-.3, .8, d[:, 1])[:, None]), 1, np.array([0, 0, 0, 1.]), B, W, np.stack([f.ravel() / 6.2832 * 34, t.ravel() / 3.14159 * 30], -1))
	C = curva([(s * .20, -.38, -.18), (s * .24, -.62, -.24), (s * .10, -.80, -.24)], 10); cano(np.array([hx(c) for c in C]), np.linspace(.12, .02, 10), 10, "cabeca", ESC, FOLHA)
	C = curva([(s * .14, -.45, -.10), (s * .24, -.75, -.02), (s * .16, -1.02, -.12), (s * .12, -1.15, -.22)], 14); cano(np.array([hx(c) for c in C]), .045 * (1 + .3 * np.sin(np.linspace(0, 12, 14)) ** 2), 8, "cabeca", CLARO, FOLHA)
for x, y_ in ((-.13, .66), (.13, .66), (0, .80)): t, f = np.meshgrid(np.linspace(0, np.pi, 8), np.arange(12) / 12 * 6.2832, indexing="ij"); d = np.stack([np.sin(t) * np.cos(f), np.cos(t), np.sin(t) * np.sin(f)], -1).reshape(-1, 3); B, W = bw("cabeca", len(d)); poe(hx(d * .07 + (x, y_, -.36)), d, grade(8, 12, True), (.05, .03, .02), 1, np.array([0, 0, 0, 2.]), B, W, None)
# ---------- patas raptoriais (modeladas penduradas em -Y; interior = -Z)
def espinho(p, d, L, r, nome, fio=1.): q = np.linspace(0, 1, 6); d = n3(np.asarray(d, float)); C = np.asarray(p) + d * (q * L)[:, None] + np.array([0, -.12 * L, 0]) * (q ** 2)[:, None]; P, N, _ = tubo(C, r * (1 - q) + .006, 7); e = P.reshape(-1, 3); B, W = bw(nome, len(e)); t = np.repeat(q, 7); poe(e, N.reshape(-1, 3), grade(6, 7, True), mix(ROSA * .7, ESC * .6, sm(.2, .9, t)[:, None]), 1, np.stack([0 * t, t * fio, 0 * t, 0 * t], -1), B, W, None)
for l, s in (("D", 1), ("E", -1)):
	c = CO * (s, 1, 1); q = np.linspace(0, 1, 26); cano(c + np.stack([0 * q, -q * LCO, 0 * q], -1), np.interp(q, [0, .12, .5, .9, 1], [.26, .34, .28, .24, .20]), 18, "coxa" + l, CLARO, ROSA * .9, .75, junta=lambda t: sm(.10, 0, t), sem=11)
	f0 = c + (0, -LCO, 0); q = np.linspace(0, 1, 40); cano(f0 + np.stack([0 * q, -q * LFE, .16 * np.sin(q * np.pi)], -1), np.interp(q, [0, .06, .28, .6, .9, 1], [.20, .26, .50, .42, .25, .19]), 22, "femur" + l, CLARO, FOLHA, .58, (1, 0, 0), junta=lambda t: sm(.05, 0, t) + sm(.96, 1, t), sem=12)
	lamina(f0 + (0, -.25, .30), (0, -1, 0), (0, 0, 1), (2.5, lambda t: 0 * t, lambda t: .05 + .75 * np.sin(np.clip(t, 0, 1) ** .7 * np.pi) ** .9, True), "femur" + l, ROSA, CREME, 24, 9, .05, 1., 20)
	for i in range(13): t = .10 + i / 13 * .80; g = 1 if i % 3 else 1.75; espinho(f0 + (s * .11 * (1 if i % 2 else -1), -t * LFE, -.22 - .20 * np.sin(t * 2.9)), (s * .18 * (1 if i % 2 else -1), -.28, -1), .30 * g, .055 * g ** .5, "femur" + l)
	k0 = f0 + (0, -LFE, 0); q = np.linspace(0, 1, 30); C = k0 + np.stack([0 * q, -q * LTI, -.10 * np.sin(q * np.pi) - .42 * q ** 5], -1); cano(C, np.interp(q, [0, .08, .4, .8, 1], [.17, .22, .19, .12, .02]), 16, "tibia" + l, ROSA * .9, ESC * 1.4, .7, (1, 0, 0), junta=lambda t: sm(.07, 0, t), sem=13)
	for i in range(15): t = .10 + i / 15 * .74; espinho(k0 + (s * .06 * (1 if i % 2 else -1), -t * LTI, -.16), (s * .12 * (1 if i % 2 else -1), -.45, -1), .24 + .10 * t, .04, "tibia" + l)
	espinho(k0 + (0, -LTI * .93, -.32), (0, -.55, -1), .75, .10, "tibia" + l, 1.); C = curva([k0 + (0, -LTI * .86, .02), k0 + (s * .1, -LTI * 1.05, .30), k0 + (s * .14, -LTI * 1.35, .42), k0 + (s * .1, -LTI * 1.6, .30)], 14); cano(C, np.linspace(.06, .025, 14) * (1 + .25 * np.sin(np.linspace(0, 16, 14))), 8, "tibia" + l, CLARO, ROSA)
	for n, h in QU.items():
		q0 = h * (s, 1, 1); q = np.linspace(0, 1, 26); cano(q0 + np.stack([0 * q, -q * LF, 0 * q], -1), np.interp(q, [0, .06, .3, .9, 1], [.19, .24, .17, .13, .17]), 14, "pf" + n + l, CLARO, FOLHA, junta=lambda t: sm(.05, 0, t) + sm(.97, 1, t), sem=14)
		for lado_ in (-1, 1): lamina(q0 + (0, -.95, 0), (0, -1, 0), (lado_, 0, .1), (2.35, lambda t: 0 * t, lambda t: .04 + .62 * np.sin(np.clip(t, 0, 1) ** .85 * np.pi) ** .85, True), "pf" + n + l, ROSA * 1.02, CREME, 20, 8, .16, 1., 30)
		t0 = q0 + (0, -LF, 0); cano(t0 + np.stack([0 * q, -q * LT, .06 * np.sin(q * 3)], -1), np.interp(q, [0, .05, .3, .95, 1], [.14, .17, .11, .085, .10]), 12, "pt" + n + l, FOLHA, CLARO, junta=lambda t: sm(.05, 0, t), sem=15); lamina(t0 + (0, -.5, 0), (0, -1, 0), (0, 0, 1), (1.2, lambda t: 0 * t, lambda t: .03 + .30 * np.sin(np.clip(t, 0, 1) * np.pi), True), "pt" + n + l, FOLHA, CREME, 12, 6, .04, 1., 33)
		s0 = t0 + (0, -LT, 0); q = np.linspace(0, 1, 22); cano(s0 + np.stack([0 * q, -q * LS, 0 * q], -1), .085 * (1 - .35 * q) * (1 + .35 * np.abs(np.sin(q * 5 * np.pi))), 9, "ps" + n + l, FOLHA, ESC, sem=16)
		for g in (-1, 1): C = curva([s0 + (0, -LS * .97, 0), s0 + (g * .12, -LS * 1.12, -.02), s0 + (g * .20, -LS * 1.14, .06)], 7); cano(C, np.linspace(.045, .006, 7), 6, "ps" + n + l, ESC, ESC * .5)
# ---------- asas em leque: posição feita no shader a partir de K=(fração do ângulo, raio, -, -); UV2.x: 0 tégmina, 1 asa traseira
for tipo, nr, na in ((0, 30, 22), (1, 34, 57)):
	r = np.linspace(0, 1, nr); a = np.linspace(0, 1, na); R_, A = np.meshgrid(r, a, indexing="ij"); n = nr * na; P = np.stack([np.cos(A * 1.6) * R_, 0 * R_, np.sin(A * 1.6) * R_], -1).reshape(-1, 3) * 6; M.junta("asa%d" % tipo, P, np.tile([0, 1., 0], (n, 1)), grade(nr, na), UV=np.stack([A.ravel(), R_.ravel()], -1), K=np.stack([A.ravel(), R_.ravel(), np.full(n, float(tipo)), 0 * A.ravel()], -1))
M.grava(sys.argv[1], {"ossos": OS, "comp": [LCO, LFE, LTI, LF, LT, LS]})
