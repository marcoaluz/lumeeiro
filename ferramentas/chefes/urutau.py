"""Escultura do Urutau. Pose de modelagem: corpo em pé ao longo de +Y, barriga para -Z, asas abertas em ±X (plano XY), cabeça inclinada 45 graus. Origem = quadril.
Uso: python3 urutau.py saida.bin"""
import sys, numpy as np
from scipy.interpolate import PchipInterpolator
from malha import *
rng = np.random.default_rng(4); M = Malha(); OS = []; IX = {}
def osso(nome, pai, pos): IX[nome] = len(OS); OS.append([nome, IX.get(pai, -1), [float(x) for x in pos]]); return IX[nome]
# ---------- esqueleto
osso("raiz", "", (0, 0, 0)); osso("quadril", "raiz", (0, 0, 0)); osso("espinha", "quadril", (0, 3.4, .1)); osso("peito", "espinha", (0, 6.6, .1)); osso("pesc1", "peito", (0, 8.8, .15)); osso("pesc2", "pesc1", (0, 10.1, .1)); osso("cabeca", "pesc2", (0, 11.4, 0))
CC = np.array([0, 12.7, -.55]); RC = rot((1, 0, 0), np.radians(45)); cab = lambda p: np.asarray(p, float) @ RC.T + CC; cabd = lambda d: np.asarray(d, float) @ RC.T
osso("queixo", "cabeca", cab((0, -.55, .9))); RO = 1.40; DO = n3(np.array([.70, .19, -.69])); PO = np.array([1.74, .42, -1.36])
for l, s in (("D", 1), ("E", -1)):
	e = cab(PO * (s, 1, 1)); osso("olho" + l, "cabeca", e); osso("palpS" + l, "cabeca", e); osso("palpI" + l, "cabeca", e)
# asa direita: ângulos no plano (graus) da pose de modelagem
AU, AF, AM = -16., 10., -10.; ag = lambda a: np.array([np.cos(np.radians(a)), np.sin(np.radians(a)), 0]); OMB = np.array([2.5, 7.4, .9]); COT = OMB + ag(AU) * 4.1; PUN = COT + ag(AF) * 5.9; DED = PUN + ag(AM) * 3.0; REM = []
for i in range(10): t = i / 9; REM.append(("P%d" % i, "mao", PUN + (DED - PUN) * min(1, (i + .2) / 7.4) + ag(AM) * max(0, i - 7) * .12, mix(-84, -9, t ** .92), mix(6.9, 9.6, sm(0, .8, t)) * (1 if i < 9 else .9), 1.55))
for i in range(12): t = i / 11; REM.append(("S%d" % i, "ante", PUN + (COT - PUN) * (i + .55) / 12, mix(-85, -94, t), mix(6.6, 5.7, t), 1.72))
for i in range(4): t = i / 3; REM.append(("T%d" % i, "umero", COT + (OMB - COT) * (i + .4) / 4.6, mix(-93, -84, t), mix(5.5, 4.6, t), 1.85))
for l, s in (("D", 1), ("E", -1)):
	f = np.array([s, 1, 1]); osso("umero" + l, "peito", OMB * f); osso("ante" + l, "umero" + l, COT * f); osso("mao" + l, "ante" + l, PUN * f)
	for nm, pai, p, *_ in REM: osso(nm + l, pai + l, p * f)
osso("rabo", "quadril", (0, -1.2, .95))
for i in range(10): osso("R%d" % i, "rabo", ((i - 4.5) * .17, -1.35, 1.0 + abs(i - 4.5) * -.05))
for l, s in (("D", 1), ("E", -1)):
	osso("coxa" + l, "quadril", (s * .95, -.3, -2.0)); osso("tarso" + l, "coxa" + l, (s * .95, -2.2, -2.0))
	for k in range(4): osso("dedo%d%s" % (k, l), "tarso" + l, (s * .95, -4.0, -2.0))
# ---------- pintura: casca de árvore em escala de corpo
def tinta(P, n, claro=1.0):
	P = np.asarray(P); q = P * (1.0, .16, 1.0); a = ruido3(q, 1.15, 3, 4); b = ruido3(P, .35, 9, 3); c = ruido3(q, 2.6, 5, 3); k = np.ones((len(P), 3)); sulco = sm(.02, .30, a + .35 * c)
	k *= mix(1.12, .40, sulco)[:, None]; k *= mix(np.array([1, 1, 1.]), np.array([1.14, .86, .64]), (sm(.05, .5, b) * .8)[:, None]); liq = sm(.18, .48, ruido3(P, (.8, .4, .8), 21, 3)); k = mix(k, np.array([1.22, 1.30, 1.12]), (liq * .55)[:, None]); return k * claro * rng.uniform(.82, 1.14, (len(P), 1))
CEL = {"prim": (0, 0, 256, 2048), "chan": (256, 0, 256, 2048), "sec": (512, 0, 256, 2048), "cauda": (768, 0, 256, 2048), "A": (1024, 0, 512, 1024), "B": (1536, 0, 512, 1024), "C": (1024, 1024, 512, 1024), "cab": (1536, 1024, 512, 1024)}; NC = list(CEL)
def penas(P, D, N, L, Wd, cel, cor, B, W, nu=2, nv=3, sobe=.1, curva_=.25, cam=.13, fofo=1.0, ao=1.0, Nm=None, mist=.55, lado=None):
	"""P raiz, D direção, N para fora. cel: índice(s) da célula. nu x nv quadros"""
	P, D, N = (np.atleast_2d(np.asarray(x, float)) for x in (P, D, N)); n = len(P); v = lambda x: np.broadcast_to(np.asarray(x, float), (n,)); L, Wd, sobe, curva_, cam, fofo, ao = map(v, (L, Wd, sobe, curva_, cam, fofo, ao)); cel = np.broadcast_to(cel, (n,)).astype(int); cor = np.broadcast_to(cor, (n, 3)); B = np.broadcast_to(B, (n, 4)); W = np.broadcast_to(W, (n, 4))
	D = n3(D); N = n3(N - D * (N * D).sum(-1, keepdims=True)); X = np.cross(D, N); t = np.linspace(0, 1, nv + 1); s = np.linspace(-1, 1, nu + 1); tt, ss = np.meshgrid(t, s, indexing="ij"); tt = tt.ravel()[None]; ss = ss.ravel()[None]; e = lambda x: x[:, None]
	alt = e(L) * (e(sobe) * tt - e(curva_) * tt ** 2) + e(Wd) * e(cam) * (1 - ss ** 2); lar = e(Wd) * .5 * ss
	Q = P[:, None] + D[:, None] * (tt * e(L))[..., None] + X[:, None] * lar[..., None] + N[:, None] * alt[..., None]; dt = D[:, None] + N[:, None] * (e(sobe) - 2 * e(curva_) * tt)[..., None]; ds = X[:, None] + N[:, None] * (-4 * e(cam) * ss * np.ones_like(tt))[..., None]; G = n3(np.cross(ds, dt)); G *= np.sign((G * N[:, None]).sum(-1, keepdims=True))
	Nf = n3(G * (1 - mist) + (N if Nm is None else n3(Nm))[:, None] * mist); C = np.array([CEL[k] for k in NC], float)[cel]; mir = rng.choice([-1, 1], n) if lado is None else v(lado); u = (C[:, 0:1] + (e(mir) * ss * .485 + .5) * C[:, 2:3]) / 2048; w = (C[:, 1:2] + (1 - tt * .992 - .004) * C[:, 3:4]) / 2048
	Tn = X[:, None] * e(mir)[..., None]; Tn = n3(Tn - Nf * (Tn * Nf).sum(-1, keepdims=True)); sw = np.sign((np.cross(Nf, Tn) * D[:, None]).sum(-1, keepdims=True)); m = (nu + 1) * (nv + 1); r = lambda x: np.repeat(x, m, 0); one = np.ones((n, m))
	I = grade(nv + 1, nu + 1)[None] + (np.arange(n) * m)[:, None, None]; K = np.stack([e(L) * one, e(rng.random(n) * .98 + np.floor(papo(P) * 15)) * one, e(fofo) * one, tt * one], -1); U2 = np.stack([ss * one, tt * e(L / np.maximum(Wd, .01))], -1)
	M.junta("pena", Q.reshape(-1, 3), Nf.reshape(-1, 3), I.reshape(-1, 3), np.concatenate([Tn, sw], -1).reshape(-1, 4), np.concatenate([r(cor), r(ao[:, None])], 1), np.stack([u, w], -1).reshape(-1, 2), U2.reshape(-1, 2), K.reshape(-1, 4), r(B), r(W))
def papo(P): return sm(3.3, .9, np.linalg.norm((np.asarray(P) - np.array([0, 9.3, -2.2])) * (.85, .8, .8), axis=-1))
def b1(nome, n=1): return np.tile([IX[nome], 0, 0, 0], (n, 1))
W1 = np.array([[1., 0, 0, 0]])
COL = [("quadril", -9), ("quadril", 1.0), ("espinha", 4.6), ("peito", 7.4), ("pesc1", 9.4), ("pesc2", 10.7), ("cabeca", 12.2)]
def peso_y(y):
	y = np.asarray(y); n = len(y); B = np.zeros((n, 4)); W = np.zeros((n, 4)); W[:, 0] = 1; ys = np.array([c[1] for c in COL]); j = np.clip(np.searchsorted(ys, y) - 1, 0, len(COL) - 2); f = np.clip((y - ys[j]) / (ys[j + 1] - ys[j]), 0, 1); f = f * f * (3 - 2 * f); id_ = np.array([IX[c[0]] for c in COL]); B[:, 0] = id_[j]; B[:, 1] = id_[j + 1]; W[:, 0] = 1 - f; W[:, 1] = f; return B, W
# ---------- corpo
PF = PchipInterpolator([-3.4, -2.2, -.6, 1.5, 4, 6.5, 8.2, 9.6, 10.3, 11, 12.4], [.4, 1.5, 2.4, 3.0, 3.45, 3.35, 2.8, 2.35, 1.95, 1.0, .2]); py = [-3.4, -2.2, -.6, 1.5, 4, 6.5, 8.2, 9.6, 11, 12.4]; pa = [.55, 1.7, 2.65, 3.2, 3.55, 3.5, 3.15, 2.85, 2.8, 2.75]; pf = [.4, 1.5, 2.4, 3.0, 3.45, 3.35, 2.8, 2.4, 2.25, 2.1]; pb = [.4, 1.2, 1.75, 2.0, 2.2, 2.3, 2.15, 2.05, 2.05, 2.0]; fa, ff, fb = (PchipInterpolator(py, q) for q in (pa, pf, pb)); ff = PF
def corpo(y, f):
	c, s = np.cos(f), np.sin(f); e = 2 / 2.25; return np.stack([fa(y) * np.sign(s) * np.abs(s) ** e, y, .1 - np.sign(c) * np.abs(c) ** e * np.where(c > 0, ff(y), fb(y))], -1)
def corpo_n(y, f): d = .02; a = corpo(y, f + d) - corpo(y, f - d); b = corpo(y + d, f) - corpo(y - d, f); n = n3(np.cross(a, b)); o = corpo(y, f) - np.stack([0 * y, y, 0 * y + .1], -1); return n * np.sign((n * o).sum(-1, keepdims=True))
yy = np.linspace(-3.4, 12.2, 34); ff_ = np.arange(36) / 36 * 2 * np.pi; Y, FF = np.meshgrid(yy, ff_, indexing="ij"); P = corpo(Y.ravel(), FF.ravel()); N = corpo_n(np.clip(Y.ravel(), -3.3, 12.2), FF.ravel()); P = P - N * .12; B, W = peso_y(P[:, 1]); n = len(P); M.junta("base", P, N, grade(34, 36, True), C=np.c_[np.tile([.16, .13, .11], (n, 1)), np.ones(n)], K=np.c_[papo(P), np.zeros((n, 3))], B=B, W=W)
ys = []; y = -2.9
while y < 12.4: ys.append(y); y += mix(.30, .20, sm(6, 11, y))
Ps, Ds, Ns, Ls, Ws, Cs, Fs = [], [], [], [], [], [], []
for i, y in enumerate(ys):
	L = float(np.interp(y, [-3, 0, 3, 7, 10, 12.4], [2.2, 2.0, 1.75, 1.45, 1.15, .95])); wd = L * .50; per = 2 * np.pi * np.sqrt((fa(y) ** 2 + ((ff(y) + fb(y)) / 2) ** 2) / 2); k = max(8, int(per / (wd * .52))); f = (np.arange(k) + .5 * (i % 2) + rng.uniform(-.22, .22, k)) / k * 2 * np.pi; yv = np.full(k, y) + rng.uniform(-.13, .13, k); p = corpo(yv, f); nn = corpo_n(yv, f); d = corpo(yv - .05, f) - p; X = np.cross(nn, n3(d)); d = n3(d) + X * rng.normal(0, .13, (k, 1)); Ps.append(p); Ds.append(d); Ns.append(nn); Ls.append(L * rng.uniform(.8, 1.2, k)); Ws.append(wd * rng.uniform(.88, 1.15, k)); Fs.append(f)
P, D, N, L, Wd, F_ = map(np.concatenate, (Ps, Ds, Ns, Ls, Ws, Fs)); fica = ~((P[:, 1] > 10.4) & (np.cos(F_) > -.15)); P, D, N, L, Wd, F_ = (x[fica] for x in (P, D, N, L, Wd, F_)); n = len(P); cor_ = tinta(P, n); fr = np.cos(F_)
col = sm(1.1, .2, np.abs(P[:, 1] - 7.7 + .5 * np.cos(P[:, 0] * 1.4) + ruido3(P, .9, 31) * .9)) * sm(.05, .55, fr); cor_ = mix(cor_, np.array([.30, .25, .23]), (col * .85 * (rng.random(n) < .72))[:, None])  # colar escuro do peito
cor_ *= mix(1, 1.16, sm(-1, 2, 4 - P[:, 1]) * sm(0, .7, fr))[:, None]; ce = np.where(col > .4, NC.index("C"), rng.choice([NC.index(c) for c in "ABC"], n, p=[.62, .13, .25])); B, W = peso_y(P[:, 1]); penas(P, D, N, L, Wd, ce, cor_, B, W, 2, 3, sobe=rng.uniform(.10, .20, n), curva_=.10, fofo=mix(1.2, .8, sm(5, 11, P[:, 1])))
# ---------- cabeça (coordenadas da cabeça: -Z bico, +Y coroa)
TB = 1.38  # canto da boca
def crânio(th, ps):
	d = np.stack([np.sin(th) * np.cos(ps), np.sin(th) * np.sin(ps), -np.cos(th)], -1); up = d[..., 1]; r = 1 / (np.abs(d[..., 0] / 3.35) ** 2.5 + np.abs(d[..., 1] / np.where(up > 0, 2.05, 1.95)) ** 2.5 + np.abs(d[..., 2] / np.where(d[..., 2] < 0, 3.0, 2.7)) ** 2.3) ** (1 / 2.4); p = d * r[..., None]
	for s in (-1, 1): e = np.linalg.norm(p - PO * (s, 1, 1) - DO * (s, 1, 1) * .55, axis=-1); p = p - d * (sm(1.75, .75, e) * .55)[..., None]; q = np.linalg.norm((p - np.array([s * 1.95, 1.72, -1.75])) * (.62, 1.1, .75), axis=-1); p = p + np.array([s * .28, .42, -.30]) * sm(1.25, .1, q)[..., None]  # órbita e sobrancelha
	p[..., 1] += -.22 - .34 * sm(0, TB, th) * sm(1.9, .9, th) * sm(-.6, .1, -np.abs(np.sin(ps))) ; p[..., 2] -= .55 * sm(.42, 0, th); return p
BOCA = lambda th: np.radians(-19) * sm(.1, .9, th)
def crânio_n(th, ps): d = .02; a = crânio(th, ps + d) - crânio(th, ps - d); b = crânio(th + d, ps) - crânio(th - d, ps); n = n3(np.cross(a, b)); o = crânio(th, ps); return n * np.sign((n * o).sum(-1, keepdims=True))
def peso_cab(th, ps, baixo):
	b0 = BOCA(th); dist = np.minimum(np.abs(np.angle(np.exp(1j * (ps - b0)))), np.abs(np.angle(np.exp(1j * (ps - np.pi + b0))))); w = np.where(baixo, sm(TB + .5, TB - .2, th) * np.where(th < TB - .12, 1, sm(0, .7, dist)), 0); y = cab(crânio(th, ps))[..., 1]; n = len(th); B = np.zeros((n, 4)); W = np.zeros((n, 4)); B[:, 0] = IX["cabeca"]; B[:, 1] = IX["queixo"]; nuca = sm(1.9, 2.7, th) * .5; B[:, 2] = IX["pesc2"]; W[:, 1] = w * (1 - nuca); W[:, 2] = nuca; W[:, 0] = 1 - W[:, 1] - nuca; return B, W
th = np.linspace(.03, np.pi - .05, 40)
for baixo in (False, True):
	T, q = np.meshgrid(th, np.linspace(0, 1, 40), indexing="ij"); b0 = BOCA(T); a0, a1 = (np.pi - b0, 2 * np.pi + b0) if baixo else (b0, np.pi - b0); PS = a0 + (a1 - a0) * q; t_, p_ = T.ravel(), PS.ravel(); p = crânio(t_, p_); nn = crânio_n(t_, p_); B, W = peso_cab(t_, p_, baixo); M.junta("base", cab(p - nn * .10), cabd(nn), grade(40, 40), C=np.tile([.13, .105, .09, 1], (len(p), 1)), K=np.c_[papo(cab(p)), np.zeros((len(p), 3))], B=B, W=W)
Ps, Ts = [], []; t = .20
i = 0
while t < 2.75:
	L = np.interp(t, [.2, .6, 1.2, 2, 2.75], [.36, .52, .74, 1.05, 1.35]); per = 2 * np.pi * 2.75 * max(.25, np.sin(t)); k = int(per / (L * .50 * .5)); Ps.append((np.arange(k) + .5 * (i % 2) + rng.uniform(-.25, .25, k)) / k * 2 * np.pi); Ts.append(np.full(k, t) + rng.uniform(-.03, .03, k)); t += L * .26 / 2.7; i += 1
ps, th_ = np.concatenate(Ps), np.concatenate(Ts); p = crânio(th_, ps); nn = crânio_n(th_, ps); d = n3(crânio(th_ + .05, ps) - p); ok = np.ones(len(p), bool); L = np.interp(th_, [.2, .6, 1.2, 2, 2.75], [.36, .52, .74, 1.05, 1.35]) * rng.uniform(.8, 1.2, len(p)); sob = np.zeros(len(p)); peri = np.zeros(len(p))
b0 = BOCA(th_); sy = (p - np.stack([0 * th_, crânio(th_, np.where(np.cos(ps) > 0, b0, np.pi - b0))[:, 1], 0 * th_], -1))[:, 1]; baixo = np.sin(ps - b0 * np.sign(np.cos(ps))) < 0; ok &= ~((np.abs(sy) < .10) & (th_ < TB))
for s in (-1, 1):
	c = PO * (s, 1, 1); ex = DO * (s, 1, 1); v = p - c; ax = (v * ex).sum(-1, keepdims=True); r = v - ax * ex; rr = np.linalg.norm(r, axis=-1); perto = (ax[:, 0] > -1.0); ok &= ~(perto & (rr < RO * .98)); f = sm(RO * 2.0, RO * 1.05, rr) * perto; rad = n3(r); d = n3(d * (1 - f * .85)[:, None] + rad * (f * 1.0)[:, None]); L = L * mix(1, .75, f); br = f * sm(.15, .75, rad[:, 1]); sob = np.maximum(sob, br); peri = np.maximum(peri, f)
p, nn, d, L, th_, ps, baixo, sob, peri = (x[ok] for x in (p, nn, d, L, th_, ps, baixo, sob, peri)); n = len(p); L *= 1 + sob * .55; ct = tinta(cab(p) * 1.35 + 7, n); ct *= mix(1, .72, sm(.3, .9, nn[:, 1]) * sm(.5, 1.2, th_) * sm(2.2, .4, np.abs(p[:, 0])))[:, None]; big = sm(.55, .15, np.abs(sy[ok] + .42)) * baixo * sm(.4, .8, th_) * sm(1.7, 1.1, th_); ct = mix(ct, np.array([1.3, 1.24, 1.12]), (big * .7)[:, None]); ct = mix(ct, np.array([.42, .36, .32]), (sm(.55, .95, peri) * .55)[:, None]); ct = mix(ct, np.array([1.35, 1.28, 1.12]), (sob * .45)[:, None])
B, W = peso_cab(th_, ps, baixo); penas(cab(p), cabd(d), cabd(nn), L, L * mix(.52, .40, sob), np.where(rng.random(n) < .55, NC.index("cab"), NC.index("A")), ct, B, W, 2, 2, sobe=.12 + sob * .30 + rng.uniform(0, .07, n), curva_=.10, fofo=mix(.55, 1.2, sm(1.2, 2.5, th_)))
# viseira: três fileiras de penas duras por cima do olho, caindo para o bico
for s in (-1, 1):
	ez = -n3(DO * (s, 1, 1)); ex = n3(np.cross([0, 1., 0], ez)); ey = np.cross(ez, ex); c = PO * (s, 1, 1); lx = 1 if ex[0] > 0 else -1
	for fi, (rr, cp, av, k) in enumerate(((.92, .66, .72, 30), (1.10, .80, .42, 28), (1.22, 1.0, .22, 26))):
		a = np.linspace(np.radians(10 if s * lx > 0 else 34), np.radians(146 if s * lx > 0 else 170), k) + rng.uniform(-.04, .04, k); rad = ex * np.cos(a)[:, None] + ey * np.sin(a)[:, None]; dentro = -np.cos(a) * s * lx; di = np.maximum(0, dentro)[:, None]; P = c - ey * .26 * di + rad * (RO * rr * (1 - .14 * di)) - ez * (.80 - .22 * fi); D = rad * (.75 + .3 * fi) - ez * av + np.array([s * .25, .10, .25]) * (.5 + .5 * np.maximum(0, -dentro))[:, None]; N = rad * .8 - ez * .6; penas(cab(P), cabd(D), cabd(N), cp * mix(.62, 1.0, np.sin(a)) * rng.uniform(.85, 1.2, k), .34, NC.index("cab") if fi else NC.index("C"), tinta(cab(P) * 1.35 + 7, k) * (.50 + .22 * fi), b1("cabeca", k), W1, 2, 3, sobe=.05, curva_=-.12, fofo=.5)
# cerdas do canto da boca
for s in (-1, 1):
	k = 26; t = rng.uniform(.55, TB + .1, k); a = np.where(s > 0, BOCA(t), np.pi - BOCA(t)); p = crânio(t, a); nn = crânio_n(t, a); d = n3(nn * .8 + np.stack([np.full(k, s * .3), rng.uniform(-.5, .25, k), rng.uniform(-.8, .1, k)], -1)); penas(cab(p), cabd(d), cabd(np.tile([0, 1., 0], (k, 1))), rng.uniform(.5, 1.25, k), .045, NC.index("cab"), np.tile([.12, .1, .09], (k, 1)), b1("cabeca", k), W1, 1, 3, sobe=0, curva_=.22, cam=0, fofo=.2)
# ---------- pele: bico, boca, pálpebras, pernas
def pele(P, N, I, cor, B, W, tipo=0.0, uv=None): n = len(P); M.junta("pele", P, N, I, C=np.c_[np.broadcast_to(cor, (n, 3)), np.ones(n)], UV=uv, K=np.tile([tipo, 0, 0, 0], (n, 1)) if np.ndim(tipo) == 0 else tipo, B=B, W=W)
def bico(baixo):
	nz, nu = 14, 17; t = np.linspace(0, 1, nz); a = np.linspace(0, np.pi, nu); T, A = np.meshgrid(t, a, indexing="ij"); s = -1 if baixo else 1; w = mix(1.05, .05, T ** 1.25); h = mix(.42 if not baixo else .26, .05, T ** 1.6); z = -2.62 - T * (1.28 if not baixo else 1.0); base = -.22 - .02 * T - (0 if baixo else .55 * sm(.62, 1, T) ** 1.4) + (-.12 * sm(.5, 1, T) if baixo else 0); P = np.stack([w * np.cos(A), base + s * h * np.sin(A) ** .8, z - .12 * np.sin(A) * (1 - T)], -1); N = normais_grade(P, fora=np.array([0, -.22, -3.0])); e = P.reshape(-1, 3); c = mix(np.array([.085, .07, .056]), np.array([.022, .018, .017]), sm(.2, .8, T.ravel())[:, None]); pele(cab(e), cabd(N.reshape(-1, 3)), grade(nz, nu), c, b1("queixo" if baixo else "cabeca", len(e)), np.tile(W1, (len(e), 1)), 1.0)
bico(False); bico(True)
nu, nv = 41, 41; u = np.linspace(-1, 1, nu); v = np.linspace(0, 1, nv); V, U = np.meshgrid(v, u, indexing="ij"); tb = np.abs(U) * TB; ang = np.where(U > 0, BOCA(tb), np.pi - BOCA(tb)); R = crânio(np.maximum(tb, .03), ang); R = R * np.array([.985, 1, .985]); prof = np.sin(V * np.pi) ** .8; G_ = np.array([0, -.35, 1.75]); P = R * (1 - prof[..., None]) + G_ * prof[..., None]; P[..., 0] = R[..., 0] * mix(1, .25, sm(.80, 1, prof)); arco = np.sin(np.clip(prof, 0, 1) * np.pi * .5) * np.cos(U * np.pi / 2) ** .6 * .75 * np.sin(V * np.pi) ** .5; P[..., 1] += np.where(V < .5, arco, -arco * .9); 
for s_ in (-1, 1): dd2 = (P[..., 0] - s_ * PO[0]) ** 2 + (P[..., 2] - PO[2]) ** 2; rb = RO * 1.32; P[..., 1] = np.where(V < .5, np.minimum(P[..., 1], PO[1] - np.sqrt(np.maximum(rb ** 2 - dd2, 0)) * sm(.02, .10, V) + 9 * (dd2 >= rb ** 2)), P[..., 1])  # o céu da boca abaula por baixo dos olhos, como no bicho de verdade
N = normais_grade(P); mid = P.mean((0, 1)); N = N * np.sign(((mid - P) * N).sum(-1).mean()); e = P.reshape(-1, 3); wj = np.where(V > .5, sm(.5, .72, V), 0).ravel(); B = np.zeros((len(e), 4)); B[:, 0] = IX["cabeca"]; B[:, 1] = IX["queixo"]; W = np.zeros((len(e), 4)); W[:, 0] = 1 - wj; W[:, 1] = wj; pf_ = prof.ravel(); c = mix(np.array([.062, .024, .022]), np.array([.010, .003, .005]), sm(.0, .34, pf_)[:, None]); pele(cab(e), cabd(N.reshape(-1, 3)), grade(nv, nu), c, B, W, np.c_[np.full(len(e), 2.0), pf_, U.ravel(), V.ravel()])
for l, s in (("D", 1), ("E", -1)):
	ez = -n3(DO * (s, 1, 1)); ex = n3(np.cross([0, 1., 0], ez)); ey = np.cross(ez, ex); BO = np.stack([ex, ey, ez], 1); c = PO * (s, 1, 1)  # olho mira em -ez
	nr, na = 22, 40; r = np.linspace(0, 1, nr) * 2.0; a = np.arange(na) / na * 2 * np.pi; Rr, A = np.meshgrid(r, a, indexing="ij"); d = np.stack([np.sin(Rr) * np.cos(A), np.sin(Rr) * np.sin(A), -np.cos(Rr)], -1); corn = 1 + .07 * np.exp(-(Rr / .62) ** 4); P = (d * corn[..., None] * RO).reshape(-1, 3); dn = d.reshape(-1, 3); Tn = np.tile([1., 0, 0], (len(P), 1)); Tn = n3(Tn - dn * (Tn * dn).sum(-1, keepdims=True)); T4 = np.c_[(Tn @ BO.T) @ RC.T, np.full(len(P), 0.)]; Nw = cabd(dn @ BO.T); bt = cabd(np.tile([0, 1., 0], (len(P), 1)) @ BO.T); T4[:, 3] = np.sign((np.cross(Nw, T4[:, :3]) * bt).sum(-1)); T4[T4[:, 3] == 0, 3] = 1
	M.junta("olho", cab(c + P @ BO.T), Nw, grade(nr, na, True), T=T4, UV=dn[:, :2] * .5 + .5, UV2=np.c_[Rr.ravel(), A.ravel()], K=np.tile([s, 0, 0, 0], (len(P), 1)), B=b1("olho" + l, len(P)), W=np.tile(W1, (len(P), 1)))
	for sup in (True, False):  # pálpebras fechadas: a de cima cobre 62%, com a fenda
		nl, nc = 12, 41; q = np.linspace(0, 1, nl); lo = np.linspace(-1.5, 1.5, nc); Q, LO = np.meshgrid(q, lo, indexing="ij"); marg = -.28 + .10 * np.cos(LO * 1.0)
		if sup: fen = .30 * np.exp(-((LO + .42 * s) / .085) ** 2) + .24 * np.exp(-((LO - .30 * s) / .07) ** 2) + .10 * np.exp(-((LO - .80 * s) / .06) ** 2); la = mix(1.75, marg + fen, Q)
		else: la = mix(-1.65, marg - .02, Q)
		d = np.stack([np.cos(la) * np.sin(LO), np.sin(la), -np.cos(la) * np.cos(LO)], -1); esp = 1.10 + (.05 if sup else .035) * sm(.55, .97, Q) - .035 * sm(.97, 1, Q) + .015 * np.sin(Q * 40 + LO * 3); P = d * esp[..., None] * RO; N = normais_grade(P, fora=np.zeros(3)); e = P.reshape(-1, 3); wb = c + e @ BO.T; ct = mix(tinta(cab(wb) * 1.5, len(e)) / 1 * np.array([.09, .075, .062]), np.array([.02, .016, .013]), sm(.86, 1, Q.ravel())[:, None]); nm = ("palpS" if sup else "palpI") + l; pele(cab(wb), cabd(N.reshape(-1, 3) @ BO.T), grade(nl, nc), ct, b1(nm, len(e)), np.tile(W1, (len(e), 1)), 3.0, uv=np.stack([LO.ravel(), Q.ravel()], -1))
		for row, qq in enumerate(np.linspace(.06, .80, 8 if sup else 4)):  # peninhas na pálpebra
			k = 25 if sup else 21; lo_ = np.linspace(-1.35, 1.35, k) + (row % 2) * .05 + rng.uniform(-.02, .02, k); lt = mix(1.75, -.18, qq) if sup else mix(-1.65, -.30, qq); d = np.stack([np.cos(lt) * np.sin(lo_), np.full(k, np.sin(lt)), -np.cos(lt) * np.cos(lo_)], -1); dd = np.stack([-np.sin(lt) * np.sin(lo_), np.full(k, np.cos(lt)), np.sin(lt) * np.cos(lo_)], -1) * (-1 if sup else 1); wb = c + d @ BO.T * RO * 1.20; penas(cab(wb), cabd(dd @ BO.T), cabd(d @ BO.T), .36 * rng.uniform(.8, 1.1, k), .20, NC.index("cab"), tinta(cab(wb) * 1.35 + 7, k), b1(nm, k), W1, 1, 2, sobe=.12, curva_=.30, fofo=.15)
	# perna: coxa emplumada, tarso escamado, dedos com garras
	cx = np.array([s * .95, 0, -2.0]); q = np.linspace(0, 1, 12); C = cx + np.stack([0 * q, mix(-1.7, -4.0, q), 0 * q], -1); P, N, _ = tubo(C, mix(.50, .40, q) * (1 + .05 * np.sin(q * 40)), 14); e = P.reshape(-1, 3); pele(e, N.reshape(-1, 3), grade(12, 14, True), (.30, .25, .20), b1("tarso" + l, len(e)), np.tile(W1, (len(e), 1)), 4.0, uv=np.stack([np.tile(np.arange(14) / 14, 12), np.repeat(q * 5, 14)], -1))
	for k, (an, cp) in enumerate(((-28, 2.5), (2, 3.0), (30, 2.5), (180, 1.7))):
		dr = np.array([np.sin(np.radians(an)), 0, -np.cos(np.radians(an))]); q = np.linspace(0, 1, 16); C = cx + np.array([0, -4.0, 0]) + dr * (q * cp)[:, None] + np.array([0, 1, 0]) * (.12 + .28 * np.sin(q * np.pi) - .30 * q)[:, None]; P, N, _ = tubo(C, mix(.36, .22, q) * (1 + .16 * np.cos(q * 6 * np.pi) ** 2), 10); e = P.reshape(-1, 3); nm = "dedo%d%s" % (k, l); pele(e, N.reshape(-1, 3), grade(16, 10, True), (.32, .26, .205), b1(nm, len(e)), np.tile(W1, (len(e), 1)), 4.0, uv=np.stack([np.tile(np.arange(10) / 10, 16), np.repeat(q * 6, 10)], -1))
		q = np.linspace(0, 1, 14); cu = q * 1.9; C = C[-1] + dr * (np.sin(cu) * .85)[:, None] + np.array([0, 1, 0]) * (.10 * np.sin(q * np.pi) - (1 - np.cos(cu)) * .75)[:, None]; P, N, _ = tubo(C, .25 * (1 - q) ** .75 + .012, 10, achat=.7); e = P.reshape(-1, 3); pele(e, N.reshape(-1, 3), grade(14, 10, True), mix(np.array([.12, .095, .075]), np.array([.03, .026, .026]), np.repeat(q, 10)[:, None]), b1(nm, len(e)), np.tile(W1, (len(e), 1)), 5.0)
	k = 70; a = rng.uniform(0, 2 * np.pi, k); h = np.sort(rng.uniform(0, 1, k)); dn = np.stack([np.cos(a), 0 * a, np.sin(a)], -1); P = cx + dn * mix(1.15, .55, h)[:, None] + np.array([0, 1, 0]) * mix(-.2, -2.3, h)[:, None]; penas(P, np.array([0, -1., 0]) + dn * .12, dn, rng.uniform(1.0, 1.7, k), .75, NC.index("A"), tinta(P, k), b1("coxa" + l, k), W1, 2, 3, sobe=.05, curva_=.08, fofo=.8)
# ---------- asas
def arco(q):
	"""q 0 ombro .. 1 ponta da mão -> ponto no eixo do braço"""
	c = np.array([0, 4.1, 10.0, 13.0]) / 13.0; J = np.stack([OMB, COT, PUN, DED]); return np.stack([np.interp(q, c, J[:, k]) for k in range(3)], -1)
rq = []  # posição de cada rêmige no braço
for nm, pai, p, *_ in REM: qs = np.linspace(0, 1, 800); rq.append(qs[np.argmin(np.linalg.norm(arco(qs) - p, axis=1))])
rq = np.array(rq); rq[7:10] = [.955, .98, 1.0]; ordem = np.argsort(rq); ra = np.array([r[3] for r in REM]); rl = np.array([r[4] for r in REM])
for l, s in (("D", 1), ("E", -1)):
	f = np.array([s, 1, 1]); mm = lambda x: np.asarray(x) * f; ids = np.array([IX[r[0] + l] for r in REM])
	for i, (nm, pai, p, an, Lr, wr) in enumerate(REM):
		ti = nm[0]; j = int(nm[1:]); cel = "chan" if ti == "P" and j >= 5 else "prim" if ti == "P" else "sec"; z = .05 * (i if ti == "P" else i) * (1 if ti != "P" else -1) + (.02 if ti == "P" else -.4); d = ag(an); X = np.array([-d[1], d[0], 0]); N = n3(np.array([0, 0, 1.]) + X * -.16); penas([mm(p + np.array([0, 0, z * .55]))], [mm(d)], [mm(N)], Lr * 1.03, wr * (1.0 if ti != "P" else 1.05), NC.index(cel), tinta(mm(p)[None] + np.array([[i * 3.1, 0, 5.]]), 1)[0] * .25 + .72, b1(nm + l), W1, 4, 14, sobe=.02, curva_=.055, cam=.07, fofo=.25, lado=[-s if ti != "x" else s], mist=.1)
	C = arco(np.linspace(0, 1, 30)); C[:, 2] -= .05; q = np.linspace(0, 1, 30); P, N, _ = tubo(C, np.interp(q, [0, .1, .32, .77, 1], [.62, .55, .34, .24, .10]), 14); e = P.reshape(-1, 3); qv = np.repeat(q, 14); B = np.zeros((len(e), 4)); W = np.zeros((len(e), 4)); a, b = 4.1 / 13, 10 / 13; w1 = sm(a - .04, a + .04, qv); w2 = sm(b - .03, b + .03, qv); B[:, 0], B[:, 1], B[:, 2] = IX["umero" + l], IX["ante" + l], IX["mao" + l]; W[:, 0] = 1 - w1; W[:, 1] = w1 * (1 - w2); W[:, 2] = w2; M.junta("base", mm(e), mm(N.reshape(-1, 3)), grade(30, 14, True), C=np.tile([.15, .12, .10, 1], (len(e), 1)), B=B, W=W)
	for cima in (True, False):
		fil = [(1.12, .62, .40), (1.0, .75, .46), (.78, .85, .5), (.52, 1.0, .58), (.22, 1.15, .64), (-.12, 1.3, .72), (-.50, 1.55, .82), (-.92, 1.85, .95), (-1.4, 2.7, 1.15)] if cima else [(1.10, .62, .42), (.85, .8, .5), (.5, 1.0, .6), (.1, 1.2, .7), (-.4, 1.5, .85), (-1.0, 2.2, 1.05)]
		for k, (off, Lc, wc) in enumerate(fil):
			m = int(13 / (wc * .46)); q = np.clip((np.arange(m) + .5 * (k % 2) + rng.uniform(-.2, .2, m)) / m, 0, 1); p = arco(q); an = np.interp(q, rq[ordem], ra[ordem]); j = np.clip(np.searchsorted(rq[ordem], q), 1, len(rq) - 1); f1 = np.clip((q - rq[ordem][j - 1]) / np.maximum(rq[ordem][j] - rq[ordem][j - 1], 1e-4), 0, 1); d = np.stack([np.cos(np.radians(an)), np.sin(np.radians(an)), 0 * an], -1); af = mix(1, .55, sm(.7, 1, q)); zz = (np.interp(off, [-1.5, -.5, .3, .95, 1.12], [.10, .42, .52, .16, .02]) if cima else np.interp(off, [-1.2, 0, .85, 1.1], [-.14, -.40, -.15, -.02])) * af * mix(1.5, 1, sm(0, .4, q)); P = p - d * (off * af)[:, None] + np.stack([0 * q, 0 * q, zz], -1); inc = np.interp(off, [-1.5, .2, 1.05], [.05, .1, .55]) if cima else .1; N = np.tile([0, 0, 1. if cima else -1.], (m, 1)) - d * inc; N0 = N.copy()
			B = np.zeros((m, 4)); W = np.zeros((m, 4)); B[:, 0] = ids[ordem][j - 1]; B[:, 1] = ids[ordem][j]; W[:, 0] = 1 - f1; W[:, 1] = f1; dd = d + np.stack([-d[:, 1], d[:, 0], 0 * q], -1) * rng.normal(0, .06, (m, 1)); ct = tinta(mm(P) * (1, .7, 1) + (0, 0, 11), m); ct *= (mix(.55, 1.05, k / 8) if cima else 1.12)  # ombro escuro
			penas(mm(P), mm(dd), mm(N), Lc * af * rng.uniform(.88, 1.14, m), wc * af ** .5, np.where(rng.random(m) < (.28 if cima else .1), NC.index("C"), np.where(rng.random(m) < .16, NC.index("B"), NC.index("A"))), ct, B, W, 2, 3, sobe=.10, curva_=.10 if cima else .12, fofo=.8)
	k = 90; q = rng.uniform(0, 1, k); y = rng.uniform(3.4, 8.6, k); fi = s * mix(np.pi * .60, np.pi * .93, q); p = corpo(y, fi); nn = corpo_n(y, fi); p = p + nn * .18; d = np.stack([s * mix(.35, .02, q), np.full(k, -1.), 0 * q], -1); Bq = np.zeros((k, 4)); Bq[:, 0] = IX["peito"]; Bq[:, 1] = IX["umero" + l]; Wq = np.zeros((k, 4)); Wq[:, 1] = mix(.55, .1, q); Wq[:, 0] = 1 - Wq[:, 1]; penas(p, d, nn, rng.uniform(2.2, 3.1, k), rng.uniform(.95, 1.25, k), np.where(rng.random(k) < .45, NC.index("C"), NC.index("A")), tinta(p + (0, 0, 4), k), Bq, Wq, 2, 4, sobe=.10, curva_=.07, fofo=1.0)  # escapulares
# ---------- cauda
for i in range(10):
	c = i - 4.5; p = np.array([c * .17, -1.35, 1.0 - abs(c) * .05]); penas([p], [[c * .012, -1, .02]], [[c * .03, 0, 1.]], mix(8.9, 7.6, (abs(c) / 4.5) ** 1.5), 1.75, NC.index("cauda"), [.9 + .05 * (i % 3)] * 3, b1("R%d" % i), W1, 4, 12, sobe=0, curva_=.03, cam=.06, fofo=.25, lado=[np.sign(c)], mist=.1)
for cima in (True, False):
	k = 60; x = rng.uniform(-1, 1, k); y = rng.uniform(-2.6, -.6, k); P = np.stack([x * 1.1, y, np.where(cima, 1.45 - .3 * x * x - (y + .6) * -.12, .75 + 0 * x)], -1); penas(P, np.stack([x * .12, 0 * x - 1, 0 * x], -1), np.tile([0, 0, 1. if cima else -1], (k, 1)), rng.uniform(2.0, 3.4, k), 1.05, NC.index("A"), tinta(P, k), b1("rabo", k), W1, 2, 3, sobe=.05, curva_=.06, fofo=.6)
M.grava(sys.argv[1], {"ossos": OS, "asa": {"a": [AU, AF, AM], "rem": [[r[0], r[3]] for r in REM]}, "olho": {"r": RO, "dir": cabd(DO).tolist()}, "cab": CC.tolist()})
