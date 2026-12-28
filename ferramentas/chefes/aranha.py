"""A Tecelã: aranha de veludo negro-azulado com desenho de prata e abdômen de vidro lapidado. Frente -Z, superfície em y=0, corpo a 7.
Uso: python3 aranha.py saida.bin   (gera também assets/texturas/chefe_aranha_vidro.png)
Superfícies: pele (com ossos), pelo e pelo_l (de perto e de longe), olho, vidro e gaiola (no espaço do abdômen, sem osso), manso_* (versão "Menos aflição").
K da pele = (tipo: 0 couro, 1 quitina de joia, 2 ponta de vidro, 3 presa; andamento na peça, sorteio, junta)"""
import sys, os, numpy as np
from scipy.spatial import HalfspaceIntersection, ConvexHull
from malha import *
from pelo import *
AQUI = os.path.dirname(os.path.abspath(__file__)); rng = np.random.default_rng(11); M = Malha(); OS = []; IX = {}
def osso(nome, pai, pos): IX[nome] = len(OS); OS.append([nome, IX.get(pai, -1), [float(x) for x in pos]])
TOR = np.array([0, 7.0, -2.5]); PED = np.array([0, 7.15, .55]); ABD = np.array([0, .95, 5.05])  # pedicelo e centro do vidro em relação a ele
osso("raiz", "", (0, 0, 0)); osso("torax", "raiz", TOR); osso("abdome", "torax", PED)
AZ = np.array([.026, .037, .100]); BREU = np.array([.007, .009, .022]); PRATA = np.array([.50, .57, .72]); OURO = np.array([.55, .36, .14])
def bw(nome, n): return np.tile([IX[nome], 0, 0, 0], (n, 1)), np.tile([1., 0, 0, 0], (n, 1))
def pele(P, N, I, cor, B, W, tipo=0., and_=0., ao=1., uv=None, junta_=0.):
	n = len(P); v = lambda x: np.broadcast_to(np.asarray(x, float), (n,)); M.junta("pele", P, N, I, C=np.c_[np.broadcast_to(cor, (n, 3)), v(ao)], UV=uv, K=np.stack([v(tipo), v(and_), rng.random(n), v(junta_)], -1), B=B, W=W); return np.asarray(P, float), n3(np.asarray(N, float)), I, B, W
# ---------- cefalotórax: superelipsoide com a cabeça erguida, sulcos entre as patas e a fóvea
def carap(th, ps):
	"""th 0 = frente (-Z), pi = trás; ps em volta do eixo, 0 = direita, pi/2 = alto"""
	d = np.stack([np.sin(th) * np.cos(ps), np.sin(th) * np.sin(ps), -np.cos(th)], -1); up = d[..., 1]; r = 1 / (np.abs(d[..., 0] / 2.95) ** 2.3 + np.abs(d[..., 1] / np.where(up > 0, 1.75, 1.45)) ** 2.3 + np.abs(d[..., 2] / np.where(d[..., 2] < 0, 3.25, 3.05)) ** 2.4) ** (1 / 2.33); p = d * r[..., None]; x, y, z = p[..., 0], p[..., 1], p[..., 2]
	cabe = sm(-.7, -2.5, z) * sm(-.6, .7, y); p[..., 0] = x * (1 - .24 * sm(-.4, -3.0, z)); p[..., 1] = y + .62 * cabe * sm(2.3, .5, np.abs(x))  # testa alta e estreita
	a = np.arctan2(np.abs(x), -(z - .75)); alto = sm(.1, .9, y); rad = np.hypot(x, z - .75); s = 0
	for q in (.62, 1.18, 1.75, 2.35): s = s + np.exp(-((a - q) / .10) ** 2)
	p[..., 1] -= .20 * s * alto * sm(.45, 1.2, rad) * sm(3.0, 2.0, rad) + .32 * np.exp(-(x / .16) ** 2 - ((z - .75) / .55) ** 2) * alto; return p
def carap_n(th, ps):
	d = .015; a = carap(th, ps + d) - carap(th, ps - d); b = carap(np.minimum(th + d, np.pi), ps) - carap(np.maximum(th - d, 0), ps); n = n3(np.cross(a, b)); o = carap(th, ps); return n * np.sign((n * o).sum(-1, keepdims=True) + 1e-9)
def desenho(p):
	"""renda de prata no dorso (0..1): fio do meio, raios em ziguezague e barra na borda. p em relação ao tórax"""
	x, y, z = p[:, 0], p[:, 1], p[:, 2]; ax = np.abs(x); zz = z - .75; a = np.arctan2(ax, -zz); r = np.hypot(ax, zz); dor = sm(.0, .45, y)
	meio = sm(.24, .10, np.abs(ax - .30 - .16 * np.sin(z * 2.6))) * sm(-2.9, -2.2, z) * sm(2.3, 1.7, z); gota = sm(.20, .06, np.abs(np.hypot(x, (z + 1.35) * .8) - .56)); raio = 0
	for q in (.90, 1.46, 2.05, 2.72): raio = np.maximum(raio, sm(.15, .06, np.abs((a - q) * r + .16 * np.sin(r * 7.5))) * sm(.75, 1.1, r) * sm(2.75, 2.35, r))
	arco = sm(.13, .05, np.abs(r - 1.75 - .16 * np.abs(np.sin(a * 5.4)))) * sm(.75, 1.0, a) * .9; borda = sm(.45, .10, np.abs(y - .05)) * sm(.5, 1.6, a) * .9; return np.clip(np.maximum.reduce([meio, gota, raio, arco]) * dor + borda, 0, 1)
nt, np_ = 44, 64; th = np.linspace(.02, np.pi - .02, nt); ps = np.arange(np_) / np_ * 2 * np.pi; T, S = np.meshgrid(th, ps, indexing="ij"); P = carap(T.ravel(), S.ravel()); N = carap_n(T.ravel(), S.ravel()); B, W = bw("torax", len(P)); ao = mix(.35, 1, sm(-1.3, .3, P[:, 1]))
OLHOS = [((.80, .42, -3.02), .80, (.16, .06, -1), .0), ((2.02, .62, -2.42), .50, (.80, .12, -.62), .35), ((1.30, 1.50, -2.55), .30, (.45, .55, -.75), .65), ((1.72, 1.86, -1.30), .46, (.80, .62, .05), 1.)]
def olho_dist(p):
	d = np.full(len(p), 9.)
	for c, r, _, _ in OLHOS:
		for s in (1, -1): d = np.minimum(d, np.linalg.norm(p - np.array(c) * (s, 1, 1), axis=1) - r)
	return d
base = pele(P + TOR, N, grade(nt, np_, True), BREU, B, W, 0., 0., ao)
def rumo_t(p, n): q = p - TOR; f = np.stack([q[:, 0] * .55, 0 * q[:, 0] - .25, np.full(len(q), 1.)], -1); c = sm(-2.3, -3.2, q[:, 2]); return f * (1 - c)[:, None] + np.stack([q[:, 0] * .8, -.9 + 0 * c, .1 + 0 * c], -1) * c[:, None]
def cor_t(p, n): q = p - TOR; g = desenho(q); m = ruido3(p, 1.3, 3, 3); c = mix(BREU * 2.6, AZ * 1.35, sm(-.4, .5, m)[:, None]); c = mix(c, PRATA * rng.uniform(.75, 1.2, (n, 1)), (g * (rng.random(n) < .96))[:, None]); cil = sm(.34, .10, olho_dist(q)) * sm(-.3, .6, q[:, 1]); return mix(c, PRATA * 1.05, (cil * .85)[:, None])
veste(M, "pelo", base, lambda p: 175. * sm(-.02, .10, olho_dist(p - TOR)), lambda p: mix(.20, .34, sm(-2.4, .6, (p - TOR)[:, 2])) * mix(.9, 1.7, sm(.3, -.9, (p - TOR)[:, 1])), .034, rumo_t, cor_t, rng, deita=.70, tufo=.26, longe="pelo_l", ao=lambda p: mix(.45, 1, sm(-1.4, .2, (p - TOR)[:, 1])))
# juba curta na nuca, onde o tórax encontra o pedicelo
k = 1500; a = rng.uniform(0, 2 * np.pi, k); t_ = rng.uniform(2.35, 2.95, k); p = carap(t_, a); nn = carap_n(t_, a); B, W = bw("torax", k); fios(M, "pelo", p + TOR, nn, nn * .5 + np.array([0, .25, .9]) + rng.normal(0, .15, (k, 3)), rng.uniform(.5, 1.0, k), .045, mix(AZ * 1.2, PRATA * .8, (rng.random((k, 1)) < .3) * 1.), .8, B, W, .5, rng)
# olhos: cabochões com aro
for i, (c, r, d, cor) in enumerate(OLHOS):
	for s in (1, -1):
		c_ = np.array(c) * (s, 1, 1); ez = n3(np.array(d) * (s, 1, 1)); ex = n3(np.cross([0, 1., 0], ez)); ey = np.cross(ez, ex); BO = np.stack([ex, ey, ez], 1); nr, na = 18, 36; Rr, A = np.meshgrid(np.linspace(0, 1, nr) * 1.75, np.arange(na) / na * 2 * np.pi, indexing="ij"); dn = np.stack([np.sin(Rr) * np.cos(A), np.sin(Rr) * np.sin(A), np.cos(Rr)], -1).reshape(-1, 3); q = c_ + dn @ BO.T * r; Nw = dn @ BO.T; B, W = bw("torax", len(q)); tn = np.tile(ex, (len(q), 1)); M.junta("olho", q + TOR, Nw, grade(nr, na, True), T=np.c_[tn, np.ones(len(q))], UV=dn[:, :2] * .5 + .5, K=np.tile([cor, r, s, i], (len(q), 1)), B=B, W=W)
		ar, at = np.meshgrid(np.linspace(0, 1, 9) * 2 * np.pi, np.arange(40) / 40 * 2 * np.pi, indexing="ij"); R0 = r * 1.0; q = np.stack([(R0 + r * .13 * np.cos(ar) + .02) * np.cos(at), (R0 + r * .13 * np.cos(ar) + .02) * np.sin(at), r * .16 * np.sin(ar) + r * .10], -1); N_ = np.stack([np.cos(ar) * np.cos(at), np.cos(ar) * np.sin(at), np.sin(ar)], -1); B, W = bw("torax", q.shape[0] * 40); pele((q.reshape(-1, 3) @ BO.T) + c_ + TOR, N_.reshape(-1, 3) @ BO.T, grade(9, 40, True), BREU * .8, B, W, 1., .5)
# ---------- peças em tubo com pelo
def cano(C, R, nu, nome, tipo=0., achat=1., ref=(0, 0, 1), cor=BREU, jun=None, and0=0., and1=1.):
	P, N, Tg = tubo(C, R, nu, ref, achat); nv = len(C); e = P.reshape(-1, 3); t = np.repeat(np.linspace(0, 1, nv), nu); B, W = bw(nome, len(e)); return pele(e, N.reshape(-1, 3), grade(nv, nu, True), cor, B, W, tipo, mix(and0, and1, t), 1 - .5 * (0 * t if jun is None else jun(t)), np.stack([np.tile(np.arange(nu) / nu, nv), t], -1), 0 if jun is None else jun(t))
def ao_longo(d): d = np.asarray(d, float); return lambda p, n: np.tile(d, (len(p), 1))
# quelíceras: dois punhos de quitina de joia com presas
QC, QP = np.array([.80, -.75, -2.75]), np.array([1.02, -3.25, -3.35])
for l, s in (("D", 1), ("E", -1)):
	f = np.array([s, 1, 1]); a, b = QC * f + TOR, QP * f + TOR; osso("quel" + l, "torax", a); osso("presa" + l, "quel" + l, b + (-s * .12, .12, -.12)); q = np.linspace(0, 1, 30); C = curva([a + (0, .55, .5), a + (s * .10, -.55, -.20), (a + b) / 2 + (s * .16, 0, -.32), b], 30); R = np.interp(q, [0, .15, .4, .75, .93, 1], [.55, .86, .98, .80, .55, .20]); cn = cano(C, R, 26, "quel" + l, 1., .92, and0=0, and1=1)
	veste(M, "pelo", cn, lambda p: mix(70., 14., sm(1.0, -1.2, (p - a)[:, 1] + 1.2)), .42, .035, ao_longo((0, -1., -.25)), lambda p, n: mix(BREU * 2.2, AZ * 1.2, rng.random((n, 1))), rng, deita=.6, longe="pelo_l", ao=.8)
	k = 420; tt = rng.uniform(.80, .97, k); j = (tt * 29).astype(int); an = rng.uniform(0, 2 * np.pi, k); dr = np.stack([np.cos(an), 0 * an, np.sin(an)], -1); B, W = bw("quel" + l, k); fios(M, "pelo", C[j] + dr * R[j][:, None] * .9, dr, dr * .45 + (-s * .3, -1., -.1) + rng.normal(0, .12, (k, 3)), rng.uniform(.4, .85, k), .035, mix(OURO * .5, OURO * 1.3, rng.random((k, 1))), .9, B, W, .3, rng)  # franja ruiva na boca
	r0 = OS[IX["presa" + l]][2]; r0 = np.array(r0); q = np.linspace(0, 1, 26); C = curva([r0 + (s * .10, .15, .05), r0 + (-s * .02, -.55, -.42), r0 + (-s * .22, -1.25, -.40), r0 + (-s * .46, -1.95, .10)], 26); cano(C, np.interp(q, [0, .1, .6, 1], [.34, .36, .20, .012]), 16, "presa" + l, 3.)
# palpos: três peças, a última em escova de prata
PA = [np.array(x) for x in ((1.62, -.55, -2.35), (2.10, .25, -3.75), (2.20, -1.05, -4.85), (1.95, -2.55, -5.15))]
for l, s in (("D", 1), ("E", -1)):
	f = np.array([s, 1, 1]); pp = [x * f + TOR for x in PA]
	for i in range(3):
		nm = "palpo%d%s" % (i, l); osso(nm, "torax" if i == 0 else "palpo%d%s" % (i - 1, l), pp[i]); d = pp[i + 1] - pp[i]; C = pp[i] + d * np.linspace(-.04, 1.04, 14)[:, None]; R = np.interp(np.linspace(0, 1, 14), [0, .5, .92, 1], [[.34, .40, .32, .2], [.30, .36, .34, .2], [.34, .46, .30, .05]][i]); cn = cano(C, R, 16, nm)
		veste(M, "pelo", cn, [80, 90, 190][i], [.30, .34, .62][i], .034, ao_longo(d), (lambda p, n: mix(BREU * 2.4, AZ * 1.3, rng.random((n, 1)))) if i < 2 else (lambda p, n: mix(AZ, PRATA, sm(.25, .8, rng.random((n, 1))))), rng, deita=.6, longe="pelo_l")
# ---------- patas: modeladas retas para baixo (-Y), dorso em -Z; o script dobra tudo
SEG = [("coxa", 1.25), ("femur", 6.7), ("patela", 1.55), ("tibia", 5.5), ("meta", 5.6), ("tarso", 2.3)]; TAM = [1.10, 1.0, .90, 1.10]; QUA = [np.array(x) for x in ((1.62, -.62, -1.55), (2.12, -.68, -.65), (2.18, -.70, .30), (1.75, -.62, 1.25))]
PERF = {"coxa": ([0, .3, .8, 1], [.50, .62, .56, .44]), "femur": ([0, .08, .32, .8, .95, 1], [.36, .46, .56, .37, .43, .33]), "patela": ([0, .25, .7, 1], [.36, .46, .43, .32]), "tibia": ([0, .1, .4, .9, 1], [.29, .36, .31, .25, .22]), "meta": ([0, .06, .5, .95, 1], [.20, .24, .175, .155, .13]), "tarso": ([0, .1, .6, .9, 1], [.14, .18, .12, .05, .008])}
def anel(t, nome):
	"""onde há anel de pelo de prata em cada peça (0..1)"""
	g = {"coxa": [], "femur": [(.62, .022), (.975, .035)], "patela": [(.80, .12)], "tibia": [(.44, .022), (.965, .035)], "meta": [(.50, .020), (.965, .030)], "tarso": []}[nome]; r = 0 * t
	for c, w in g: r = np.maximum(r, np.exp(-((t - c) / w) ** 2))
	return r
for i in range(4):
	for l, s in (("D", 1), ("E", -1)):
		o = QUA[i] * (s, 1, 1) + TOR; y0 = o.copy(); pai = "torax"
		for nome, comp in SEG:
			c = comp * TAM[i]; nm = "%s%d%s" % (nome, i, l); osso(nm, pai, y0); pai = nm; nv = {"coxa": 7, "femur": 13, "patela": 8, "tibia": 11, "meta": 10, "tarso": 11}[nome]; q = np.linspace(0, 1, nv); esp = .06; C = y0 + np.stack([0 * q, -c * mix(-esp / comp, 1 + esp / comp * (nome != "tarso"), q), (-.10 * np.sin(q * np.pi) if nome in ("femur", "tibia") else 0 * q)], -1); R = np.interp(q, *PERF[nome]) * mix(1, TAM[i], .5)
			vid = nome == "tarso"; cn = cano(C, R, 12 if nome != "tarso" else 10, nm, 2. if vid else 0., 1., (1, 0, 0), jun=lambda t: sm(.05, 0, t) + sm(.95, 1, t)); ty = lambda p, y0=y0, c=c: np.clip((y0[1] - p[:, 1]) / c, 0, 1); an = lambda p, nome=nome: anel(ty(p), nome)
			de = {"coxa": 75, "femur": 95, "patela": 120, "tibia": 105, "meta": 95, "tarso": 60}[nome]; cp = {"coxa": .24, "femur": .20, "patela": .20, "tibia": .19, "meta": .15, "tarso": .11}[nome]
			veste(M, "pelo", cn, (lambda p, an=an, de=de: de * (1.05 + 2.6 * an(p))) if not vid else (lambda p, ty=ty: 60 * sm(.42, .05, ty(p))), lambda p, an=an, cp=cp: cp * (1 + 1.5 * an(p)), .034, ao_longo((0, -1, 0)), lambda p, n, an=an: mix(mix(BREU * 2.2, AZ * 1.25, rng.random((n, 1))), PRATA * rng.uniform(.6, 1.15, (n, 1)), (an(p) > rng.random(n) * .8 + .12)[:, None] * 1.), rng, deita=.64, tufo=.20, longe="pelo_l")
			if nome in ("femur", "tibia", "meta"):  # espinhos e cerdas compridas
				k = {"femur": 16, "tibia": 20, "meta": 16}[nome]; t = np.sort(rng.uniform(.06, .94, k)); a = rng.uniform(0, 2 * np.pi, k); dr = np.stack([np.cos(a), 0 * a, np.sin(a)], -1); b = y0 + np.stack([0 * t, -c * t, 0 * t], -1); rr = np.interp(t, *PERF[nome])[:, None]; B, W = bw(nm, k); fios(M, "pelo", b + dr * rr * .9, dr, dr + (0, -.85, 0), rng.uniform(.65, 1.15, k), rng.uniform(.05, .08, k), BREU * 1.4, 1., B, W, .12, rng, .35)
			y0 = y0 + (0, -c, 0)
# ---------- abdômen: forma, lapidação, costelas
AX = np.array([3.95, 3.70, 4.95])
def forma(u, f):
	"""u 0 = frente (pedicelo), pi = fiandeiras; f em volta. Espaço do vidro (centro na origem)"""
	r = np.sin(u) ** .94 * (1 + .09 * np.cos(u)); z = -AX[2] * np.cos(u); return np.stack([AX[0] * r * np.cos(f), AX[1] * r * np.sin(f) + .28 - .42 * (z / AX[2] - .05) ** 2, z], -1)
def forma_n(u, f): d = .01; a = forma(u, f + d) - forma(u, f - d); b = forma(u + d, f) - forma(u - d, f); n = n3(np.cross(a, b)); o = forma(u, f); return n * np.sign((n * o).sum(-1, keepdims=True))
nf = 168; i = np.arange(nf) + .5; u = np.arccos(1 - 2 * i / nf); f = i * np.pi * (1 + 5 ** .5) + rng.normal(0, .10, nf); u = np.clip(u + rng.normal(0, .045, nf), .12, np.pi - .12); Pn = forma(u, f); Nn = n3(forma_n(u, f) + rng.normal(0, .030, (nf, 3))); H = (Nn * Pn).sum(1)
hs = HalfspaceIntersection(np.c_[Nn, -H], np.zeros(3)); V = hs.intersections; FAC = []
for j in range(nf):
	m = np.abs(V @ Nn[j] - H[j]) < 1e-6; q = V[m]
	if len(q) < 3: continue
	c = q.mean(0); ex = n3(np.cross(Nn[j], [.3, 1, .2])); ey = np.cross(Nn[j], ex); a = np.arctan2((q - c) @ ey, (q - c) @ ex); q = q[np.argsort(a)]; dd = np.linalg.norm(q - np.roll(q, 1, 0), axis=1); q = q[dd > .02]
	if len(q) >= 3: FAC.append((q, Nn[j], q.mean(0), j))
print("  facetas", len(FAC))
def faceta(q, n, c, j):
	"""caco inteiro: face, chanfro, lados e costas. K = (centro do caco, sorteio); UV = (distância à borda, parte: 0 face 1 chanfro 2 lado 3 costas)"""
	m = len(q); r = rng.random(); e = np.roll(q, -1, 0) - q; lado = n3(np.cross(e, n)); lado *= np.sign((lado * (q - c)).sum(1, keepdims=True)); raio = ((q - c) * lado).sum(1).min(); b = min(.13, raio * .45)
	d = q - c; k = (raio - b) / raio; q1 = c + d * k; q0 = q - n * .075; q2 = c + d * .97 - n * .20; P, N, I, U = [], [], [], []; o = 0
	def ad(p, nn, i, uv): nonlocal o; P.append(p); N.append(nn); I.append(np.array(i) + o); U.append(uv); o += len(p)
	ids = np.arange(m); nx = (ids + 1) % m; ad(np.r_[q1, [c]], np.tile(n, (m + 1, 1)), np.stack([ids, nx, np.full(m, m)], 1), np.r_[np.tile([b, 0.], (m, 1)), [[raio, 0.]]])
	for z in range(m):
		w = (z + 1) % m; nb = n3(n + lado[z] * .85); ad(np.array([q0[z], q0[w], q1[w], q1[z]]), np.tile(nb, (4, 1)), [[0, 1, 2], [0, 2, 3]], np.array([[0, 1.], [0, 1], [b, 1], [b, 1]])); ad(np.array([q0[z], q0[w], q2[w], q2[z]]), np.tile(lado[z], (4, 1)), [[0, 1, 2], [0, 2, 3]], np.array([[0, 2.], [0, 2], [.2, 2], [.2, 2]]))
	ad(np.r_[q2, [c - n * .20]], np.tile(-n, (m + 1, 1)), np.stack([ids, nx, np.full(m, m)], 1), np.r_[np.tile([0, 3.], (m, 1)), [[raio, 3.]]]); P, N, I, U = map(np.concatenate, (P, N, I, U)); g = len(P); M.junta("vidro", P, N, I, C=np.tile([rng.random(), rng.random(), rng.random(), 1], (g, 1)), UV=U, UV2=np.tile([raio, j], (g, 1)), K=np.tile([*c, r], (g, 1)))
for x in FAC: faceta(*x)
# costelas: oito nervuras que seguram o vidro, com veios que se espalham por cima; na morte elas se abrem como pétalas
def gaiola(C, R, nu, f0, tipo, and_, nome="gaiola"):
	P, N, _ = tubo(C, R, nu); nv = len(C); e = P.reshape(-1, 3); t = np.repeat(and_, nu); M.junta(nome, e, N.reshape(-1, 3), grade(nv, nu, True), C=np.tile([*(BREU * 1.1), 1], (len(e), 1)), UV=np.stack([np.tile(np.arange(nu) / nu, nv), np.repeat(np.linspace(0, 1, nv), nu)], -1), K=np.stack([np.full(len(e), f0), t, np.full(len(e), tipo), rng.random(len(e))], -1))
NC = 8; FC = (np.arange(NC) + .5) / NC * 2 * np.pi + .02
for c, f0 in enumerate(FC):
	n = 52; t = np.linspace(0, 1, n); u = mix(.30, np.pi - .30, t); fz = f0 + .05 * np.sin(t * 9 + c); C = forma(u, fz) + forma_n(u, fz) * .10; R = np.interp(t, [0, .06, .3, .5, .8, .95, 1], [.30, .24, .135, .12, .135, .20, .24]) * (1 + .10 * np.sin(t * 60 + c)); no = np.exp(-(((t * 6) % 1 - .5) / .09) ** 2); gaiola(C, R * (1 + .55 * no), 8, f0, 0., t)
	for k in range(6):  # espinhos nos nós
		j = int((k + .5) / 6 * (n - 1)); p = C[j]; nn = forma_n(u[j], fz[j]); q = np.linspace(0, 1, 6); h = .55 * (1 - .5 * abs(k - 2.5) / 2.5); gaiola(p + nn * (q * h)[:, None] + np.array([0, .0, .25]) * (q ** 2 * h)[:, None], np.interp(q, [0, .3, 1], [.13, .08, .004]), 7, f0, 0., np.full(6, t[j]))
	for k in range(11):  # veios
		j = int(rng.uniform(.08, .92) * (n - 1)); sd = 1 if k % 2 else -1; L = rng.uniform(.35, .95); m = 11; q = np.linspace(0, 1, m); uu = u[j] + (rng.uniform(-.25, .45) * q + .05 * np.sin(q * 11 + k)) * L; ff = fz[j] + sd * (L * .62 * q + .05 * np.sin(q * 8 + k * 2)) * np.minimum(1.6, 1 / np.maximum(np.sin(uu), .3)) * .62; uu = np.clip(uu, .2, np.pi - .2); CC = forma(uu, ff) + forma_n(uu, ff) * .03; gaiola(CC, mix(.075, .012, q ** .7), 5, f0, 0., np.interp(uu, u, t))
		if L > .6: h = m // 2; q2 = np.linspace(0, 1, 9); u3 = np.clip(uu[h] - sd * 0 + (.22 if k % 3 else -.22) * q2, .2, np.pi - .2); f3 = ff[h] + sd * .16 * q2; gaiola(forma(u3, f3) + forma_n(u3, f3) * .03, mix(.045, .01, q2), 5, f0, 0., np.interp(u3, u, t))
# tampa da frente (gola) e fiandeiras
def tampa(u0, u1, esp, tipo, n=16, nu=56):
	t = np.linspace(0, 1, n); a = np.arange(nu) / nu * 2 * np.pi; T, A = np.meshgrid(t, a, indexing="ij"); U = mix(u0, u1, T); P = forma(U.ravel(), A.ravel()) + forma_n(U.ravel(), A.ravel()) * (esp * np.sin(np.clip(T.ravel() * 1.0, 0, 1) * np.pi * .5 + np.pi * .5 * 0) * sm(1.0, .75, T.ravel()) + .06 + .05 * np.cos(A.ravel() * 8) * T.ravel())[:, None]; P = P.reshape(n, nu, 3); N = normais_grade(P, True, fora=np.zeros(3)); e = P.reshape(-1, 3); M.junta("gaiola", e, N.reshape(-1, 3), grade(n, nu, True), C=np.tile([*(BREU * 1.2), 1], (len(e), 1)), UV=np.stack([A.ravel() / 6.283, T.ravel()], -1), K=np.stack([A.ravel(), 0 * T.ravel() + (0 if u0 < 1 else 1), np.full(len(e), tipo), rng.random(len(e))], -1)); return P, N
Pg, Ng = tampa(.02, .46, .16, 1.); Pf, Nf = tampa(np.pi - .02, np.pi - .40, .10, 1.)
for k in range(6):
	a = k * np.pi / 3 + .52; q = np.linspace(0, 1, 14); o = forma(np.array(np.pi - .06), np.array(0.)) ; g = 1.25 if k % 2 else .9; C = o + np.stack([np.cos(a) * (.34 + .16 * q), np.sin(a) * (.30 + .12 * q), -.15 + g * q], -1); gaiola(C, np.interp(q, [0, .2, .8, 1], [.24, .27, .16, .05]), 10, a, 1., np.ones(14))
# pelo da gola: fica no osso do abdômen (esqueleto), no espaço do corpo
CV = PED + ABD; k = 3400; u = rng.uniform(.10, .52, k); f = rng.uniform(0, 2 * np.pi, k); p = forma(u, f); nn = forma_n(u, f); d = n3(forma(u + .05, f) - p); B, W = bw("abdome", k); g = (np.abs(np.sin(f * 8)) > .72) | (u > .47); fios(M, "pelo", p + CV + nn * .10, nn, nn * .42 + d * .9 + rng.normal(0, .14, (k, 3)), mix(.35, .95, sm(.1, .5, u)) * rng.uniform(.75, 1.2, k), .040, np.where(g[:, None], PRATA * rng.uniform(.6, 1.1, (k, 1)), AZ * rng.uniform(.6, 1.4, (k, 1))), .9, B, W, .30, rng)
m = rng.random(k) < .25; fios(M, "pelo_l", (p + CV + nn * .10)[m], nn[m], (nn * .42 + d * .9)[m], .75, .09, np.where(g[m][:, None], PRATA * .8, AZ), .9, B[m], W[m], .30, rng)
C = np.stack([0 * np.linspace(0, 1, 12), mix(TOR[1] + .05, PED[1] + .5, np.linspace(0, 1, 12)), mix(TOR[2] + 2.5, PED[2] + .75, np.linspace(0, 1, 12))], -1); P, N, _ = tubo(C, np.interp(np.linspace(0, 1, 12), [0, .5, 1], [.75, .48, .85]), 20); e = P.reshape(-1, 3); w1 = np.repeat(np.linspace(0, 1, 12), 20); B = np.zeros((len(e), 4)); B[:, 0] = IX["torax"]; B[:, 1] = IX["abdome"]; W = np.zeros((len(e), 4)); W[:, 1] = sm(.2, .8, w1); W[:, 0] = 1 - W[:, 1]; pele(e, N.reshape(-1, 3), grade(12, 20, True), BREU, B, W)
# ---------- mapa do vidro: para cada direção a partir do centro, (distância à borda da faceta, sorteio da faceta, veio escuro)
def mapa_vidro(larg=1024, alt=512):
	from PIL import Image
	lo = ((np.arange(larg) + .5) / larg * 2 - 1) * np.pi; la = (np.arange(alt) + .5) / alt * np.pi; LA, LO = np.meshgrid(la, lo, indexing="ij"); D = np.stack([np.sin(LA) * np.sin(LO), np.cos(LA), -np.sin(LA) * np.cos(LO)], -1).reshape(-1, 3); ed = np.zeros(len(D)); fi = np.zeros(len(D), int); Q = np.zeros_like(D); C = Nn @ Nn.T; si = np.sqrt(np.maximum(1 - C ** 2, 1e-4))
	for a in range(0, len(D), 40000):
		d = D[a:a + 40000]; c = d @ Nn.T; t = np.where(c > 1e-4, H / np.maximum(c, 1e-4), 1e9); i = t.argmin(1); q = d * t[np.arange(len(d)), i][:, None]; g = (H - q @ Nn.T) / si[i]; g[np.arange(len(d)), i] = 9; ed[a:a + 40000] = g.min(1); fi[a:a + 40000] = i; Q[a:a + 40000] = q
	so = rng.random(nf); w = np.stack([ruido3(Q, .55, 60 + k, 3) for k in range(3)], -1); v = np.abs(ruido3(Q + w * 1.6, .62, 71, 4, .55)); v2 = np.abs(ruido3(Q + w * 1.1, 1.5, 72, 3)); ve = np.clip(sm(.055, .004, v) + .55 * sm(.045, .004, v2) * sm(.20, .05, v), 0, 1); 
	def trinca(q, e):  # distância à borda de células sorteadas no espaço (F2 - F1)
		from scipy.spatial import cKDTree
		pt = rng.uniform(-6.5, 6.5, (int(e), 3)); d, _ = cKDTree(pt).query(q, 2); return d[:, 1] - d[:, 0]
	gr = Q + w * .55; t1 = trinca(gr, 900); t2 = trinca(gr, 9000); tr = np.minimum(t1 / .9, .16 + t2 / .9 + sm(.10, .5, t1) * 1.2); im = np.stack([np.clip(ed / .8, 0, 1), so[fi], ve, np.clip(tr, 0, 1)], -1).reshape(alt, larg, 4); Image.fromarray((im * 255 + .5).astype(np.uint8)).save(os.path.join(AQUI, "../../assets/texturas/chefe_aranha_vidro.png"))
mapa_vidro()
M.grava(sys.argv[1], {"com_osso": ["pele", "pelo", "pelo_l", "olho"], "sem_k": ["pelo", "pelo_l"], "ossos": OS, "seg": [[a, b] for a, b in SEG], "tam": TAM, "ped": PED.tolist(), "vidro": ABD.tolist(), "eixos": AX.tolist(), "olhos": [[list(c), r] for c, r, _, _ in OLHOS]})
