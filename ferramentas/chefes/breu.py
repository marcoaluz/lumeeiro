"""O Breu, o Escorpião-Rei: monta as peças de breu_forma.py, dá osso, pinta os atributos e grava. Uso: python3 breu.py saida.bin (depois, breu_forja.gd; veja breu.sh)
Superfícies: casca (tudo o que é dele), olho, coroa (chifres dos lumeeiros, fio de teia, cera), pelo (cerdas e musgo seco; sem níveis de detalhe).
CUSTOM0 = posição de repouso (3) + andar (0 ferrão .. 1 pinças: por onde a morte sobe). CUSTOM1 = normal de repouso (3) + tipo (0 casca, 1 membrana, 2 vidro do veneno, 3 pente).
COLOR = (quina, vão, velho, sombra). UV = (ao longo da peça, perto da junta). UV2 = (fino: quanto a luz atravessa, sorteio da peça)."""
import sys, time, numpy as np
from breu_forma import *
from malha import Malha, grade, tubo as tubo_malha
from esculpe import Forja
import pelo as pl
FINO = float(sys.argv[2]) if len(sys.argv) > 2 else 1.0
rng = np.random.default_rng(23); M = Forja(); MP = Malha(); OS = []; IX = {}; t0 = time.time(); PELE = []
def osso(nome, pai, pos): IX[nome] = len(OS); OS.append([nome, IX.get(pai, -1), [float(x) for x in pos]])
def onde(nome): return np.array(OS[IX[nome]][2])
def junta(sup, X, N, T, B, W, anda, tipo=0., ao=1., quina=0., vao=0., velho=0., along=0., junta_=0., fino=0., T4=None):
	n = len(X); v = lambda x: np.broadcast_to(np.asarray(x, float), (n,)); sorte = rng.random(); B = np.tile([B, 0, 0, 0], (n, 1)) if np.isscalar(B) else B; W = np.tile([1., 0, 0, 0], (n, 1)) if W is None else W
	M.junta(sup, X, N, T, C=np.stack([v(quina), v(vao), v(velho), v(ao)], 1), UV=np.stack([v(along), v(junta_)], 1), UV2=np.stack([v(fino), np.full(n, sorte)], 1), K=np.c_[X, v(anda)], K1=np.c_[N, v(tipo)], B=B, W=W, T=T4)
def velho_de(X, N):
	"""onde junta cera e musgo: por cima, nos vãos, mais no meio do dorso"""
	return sm(.25, .85, N[:, 1]) * sm(6.0, 7.2, X[:, 1]) * sm(4.6, 2.2, np.abs(X[:, 0]))
def escul(fb, h, alisa=5):
	f, lo, hi = fb[:3]; h = h * FINO; X, T, vz = malha(f, lo, hi, h, alisa); N, ao, q, v = acaba(f, X, T, vz, h); return X, N, T, ao, q, v
ESP = np.array([-1., 1, 1])
def poe(p, desl, nome, anda, L=None, tipo=0., espelho=False, esc=1.0, fino=0., velho=None, eixo=1):
	"""peça local -> superfície, presa a um osso. anda pode ser função do ponto já no lugar"""
	X, N, T, ao, q, v = p; f = ESP if espelho else np.ones(3); Y = X * esc * f + desl; n = N * f; T = T[:, ::-1] if espelho else T; t = np.clip(-X[:, eixo] / L, 0, 1) if L else 0 * ao; j = np.maximum(sm(.16, .0, t), sm(.86, 1., t)) if L else 0 * ao
	junta("casca", Y, n, T, IX[nome], None, anda(Y) if callable(anda) else anda, tipo(X) if callable(tipo) else tipo, ao * (1 - .45 * j), q, v, velho(Y, n) if velho else 0., t, j, fino(X) if callable(fino) else fino); return Y, n, T
def membrana(nome, c, r, anda, nr=12, na=18):
	"""couro da junta: elipsoide enrugado no osso de baixo"""
	a, b = np.meshgrid(np.linspace(.02, np.pi - .02, nr), np.arange(na) / na * 2 * np.pi, indexing="ij"); d = np.stack([np.sin(a) * np.cos(b), np.cos(a), np.sin(a) * np.sin(b)], -1).reshape(-1, 3); r = np.broadcast_to(np.asarray(r, float), (3,)); X = c + d * r; N = n3(d / r); junta("casca", X, N, grade(nr, na, True), IX[nome], None, anda, 1., .55, 0., .4, 0., .5, 1., 1.)
# ---------- ossos do corpo
TRO = v3(0, 5.35, -3.7); osso("raiz", "", (0, 0, 0)); osso("tronco", "raiz", TRO)
for i in range(7): osso("mes%d" % i, "tronco" if i == 0 else "mes%d" % (i - 1), (0, float(em(LADO, ZM[i])), ZM[i]))
an_corpo = lambda X: np.interp(X[:, 2], [-12, -3.5, 9], [.86, .66, .36])
poe(escul(prosoma(rng), .142), 0, "tronco", an_corpo, velho=velho_de); poe(escul((coxas, (-5.2, 2.5, -11.6), (5.2, 6.4, -1.9)), .20), 0, "tronco", an_corpo)
for i in range(7):
	Y, n, T = poe(escul(tergito(i, rng), .142), 0, "mes%d" % i, an_corpo, velho=velho_de)
	if i: poe(escul(esternito(i, rng), .21), 0, "mes%d" % i, an_corpo)
# pleura: couro contínuo por dentro das placas, dividido entre os ossos vizinhos
X, N, T, ao, q, v = escul((pleura, (-5.8, 2.9, -5.3), (5.8, 8.6, 9.5)), .22); zc = np.r_[TRO[2] - 1.2, [(ZM[i] + ZM[i + 1]) / 2 for i in range(7)]]; ids = np.array([IX["tronco"]] + [IX["mes%d" % i] for i in range(7)]); u = np.interp(X[:, 2], zc, np.arange(8)); a = np.minimum(u.astype(int), 6); w = u - a; B = np.zeros((len(X), 4)); W = np.zeros((len(X), 4)); B[:, 0] = ids[a]; B[:, 1] = ids[a + 1]; W[:, 0] = 1 - w; W[:, 1] = w; junta("casca", X, N, T, B, W, an_corpo(X), 1., ao * .75, 0., v, 0., .5, 1., 1.)
print("corpo %.1fs" % (time.time() - t0))
# ---------- quelíceras
qa, qb = quelicera(rng); qa = escul((qa, (-1.6, -1.2, -4.5), (1.5, 1.2, .9)), .105); qb = escul((qb, (-1.1, -.7, -2.6), (.9, .7, .8)), .09)
for l, s in (("D", 1), ("E", -1)): f = v3(s, 1, 1); osso("quel" + l, "tronco", QUEL * f); osso("qded" + l, "quel" + l, (QUEL + QDEDO) * f); poe(qa, QUEL * f, "quel" + l, .88, 4., espelho=s < 0, eixo=2, fino=-1.); poe(qb, (QUEL + QDEDO) * f, "qded" + l, .90, 2., espelho=s < 0, eixo=2, fino=-1.)
# ---------- cauda, reta para baixo a partir da ponta do sétimo tergito
CB = v3(0, 6.02, 8.75); p0 = CB.copy(); pai = "mes6"; ac = np.r_[0, np.cumsum(CSEG)]; tot = ac[-1] + 6.6
for i in range(5):
	nm = "cauda%d" % i; osso(nm, pai, p0); poe(escul(caudal(i, rng), .138), p0, nm, lambda X, y0=p0[1], o=ac[i]: .36 * (1 - (o + y0 - X[:, 1]) / tot), CSEG[i]); membrana(nm, p0, (1.42, 1.15, 1.30), .36 * (1 - ac[i] / tot)); pai = nm; p0 = p0 - (0, CSEG[i], 0)
osso("ferrao", pai, p0); membrana("ferrao", p0, (1.02, .95, .98), .08); fT = telson(rng); poe(escul(fT, .115), p0, "ferrao", lambda X: .36 * np.clip(6.6 - (p0[1] - X[:, 1]), 0, 7) / tot, 6.6, tipo=2., fino=lambda X: sm(-.2, -1.2, X[:, 1])); print("cauda %.1fs" % (time.time() - t0))
# ---------- braços
rb = np.random.default_rng(7); TROC = quilhado(BTRO, [-.3, 0, .5, 1, 1.2], [.60, .92, 1.06, .92, .60], [.56, .86, 1.0, .86, .56], 2.2, ((.3, 1.), (-.6, 1.)), rb, .8, .3, .13)
FEM = quilhado(BFEM, [-.05, .07, .4, .85, 1.05], [.60, .92, 1.12, 1.16, .80], [.56, .82, 1.0, 1.02, .72], 2.6, ((.72, 1.1), (-.72, 1.3), (2.45, 1.), (-2.45, 1.2)), rb, 1.2, .32, .20, ((v3(-.75, -4.35, -.62), v3(-1.45, -4.75, -1.05), .24),))
PAT = quilhado(BPAT, [-.05, .07, .4, .85, 1.05], [.66, 1.05, 1.48, 1.42, .92], [.60, .92, 1.26, 1.22, .80], 2.5, ((.0, .8), (.85, 1.1), (-.85, 1.3), (2.35, 1.), (-2.35, 1.2)), rb, 1.2, .32, .21, ((v3(-1.1, -1.35, -.1), v3(-2.15, -1.75, -.12), .36), (v3(-1.2, -3.6, -.1), v3(-1.9, -4.0, -.1), .24)))
pTR, pFE, pPA, pMA, pDE = escul(TROC, .15), escul(FEM, .145), escul(PAT, .145), escul(mao(rb), .138), escul(dedo(rb), .12)
for l, s in (("D", 1), ("E", -1)):
	f = v3(s, 1, 1); p = OMBRO * f; q = lambda a, b: (lambda X, y0=p[1], a=a, b=b: a + (b - a) * np.clip((y0 - X[:, 1]) / 13., 0, 1))
	osso("bra0" + l, "tronco", p); poe(pTR, p, "bra0" + l, .86, BTRO, espelho=s < 0); membrana("bra0" + l, p, (.92, .85, .88), .86); p = p - (0, BTRO, 0)
	osso("bra1" + l, "bra0" + l, p); poe(pFE, p, "bra1" + l, lambda X, y0=p[1]: .87 + .03 * (y0 - X[:, 1]) / 5, BFEM, espelho=s < 0); membrana("bra1" + l, p, (.80, .80, .74), .87); p = p - (0, BFEM, 0)
	osso("bra2" + l, "bra1" + l, p); poe(pPA, p, "bra2" + l, lambda X, y0=p[1]: .90 + .03 * (y0 - X[:, 1]) / 5, BPAT, espelho=s < 0); membrana("bra2" + l, p, (.92, .90, .84), .90); p = p - (0, BPAT, 0)
	osso("mao" + l, "bra2" + l, p); poe(pMA, p, "mao" + l, lambda X, y0=p[1]: .93 + .07 * np.clip((y0 - X[:, 1]) / 13, 0, 1), None, espelho=s < 0); membrana("mao" + l, p, (1.0, .95, .92), .93)
	osso("dedo" + l, "mao" + l, p + DEDO * f); poe(pDE, p + DEDO * f, "dedo" + l, lambda X, y0=p[1]: .93 + .07 * np.clip((y0 - X[:, 1]) / 13, 0, 1), None, espelho=s < 0); membrana("dedo" + l, p + (DEDO + (-.1, .15, 0)) * f, (.98, .80, .92), .95)
print("braços %.1fs" % (time.time() - t0))
# ---------- patas
PP = {n: escul(pata(n, L, rb), {"quad": .15, "femur": .125, "patela": .12, "tibia": .11, "meta": .095, "tarso": .085}[n], 4) for n, L in PSEG}; RJ = {"femur": .50, "patela": .40, "tibia": .33, "meta": .25, "tarso": .19}
for i in range(4):
	for l, s in (("D", 1), ("E", -1)):
		p = QUADRIL[i] * (s, 1, 1); pai = "tronco"; k = PTAM[i]; an = float(np.interp(QUADRIL[i][2], [-9, -3.7], [.84, .68])) + .02
		for n, L in PSEG:
			nm = "%s%d%s" % (n, i, l); osso(nm, pai, p); poe(PP[n], p, nm, an, L, espelho=s < 0, esc=k, fino=.35 if n in ("meta", "tarso") else .12); pai = nm
			if n in RJ: membrana(nm, p, (RJ[n] * k * .92, RJ[n] * k, RJ[n] * k * 1.25), an, 8, 12)
			p = p - (0, L * k, 0)
# ---------- pentes
pe = escul(pente(rng), .105, 3)
for l, s in (("D", 1), ("E", -1)): p = v3(s * .55, 3.35, -2.6); osso("pente" + l, "mes0", p); poe(pe, p, "pente" + l, .62, None, tipo=3., espelho=s < 0, fino=.8)
print("patas %.1fs" % (time.time() - t0))
# ---------- olhos: calotas lisas
for i, (c, r, d) in enumerate(OLHOS):
	for s in (1, -1):
		c_ = c * (s, 1, 1); ez = n3(d * (s, 1, 1)); c_ = c_ - ez * r * (.5 if i else 0); k_ = 1.12 if i else 1.0  # os três de lado ficam fundos na casca
		ex = n3(np.cross([0, 1., 0], ez)); ey = np.cross(ez, ex); nr, na = 14, 28; R, A = np.meshgrid(np.linspace(0.001, 1, nr) * 1.9, np.arange(na) / na * 2 * np.pi, indexing="ij"); dn = np.stack([np.sin(R) * np.cos(A), np.sin(R) * np.sin(A), np.cos(R)], -1).reshape(-1, 3); BO = np.stack([ex, ey, ez], 1); Nw = dn @ BO.T; n = len(Nw); M.junta("olho", c_ + Nw * r * k_ * .985, Nw, grade(nr, na, True), UV=dn[:, :2] * .5 + .5, UV2=np.tile([i, s], (n, 1)), K=np.c_[c_ + Nw * r, np.full(n, .8)], K1=np.c_[Nw, np.full(n, r)], B=np.tile([IX["tronco"], 0, 0, 0], (n, 1)), W=np.tile([1., 0, 0, 0], (n, 1)), T=np.c_[np.tile(ex, (n, 1)), np.ones(n)])
# ---------- a coroa. K (CUSTOM0) = (posição no chifre, altura 0..1); CUSTOM1 = (normal, tipo: 0 chifre, 1 fio, 2 cera); UV = (altura, qual), UV2 = (brasa, sorteio)
fc, eixo = chifre(); Xc, Tc, vc = malha(fc, (-.13, -.11, -.32), (.13, .56, .21), .0125 * FINO, 4); Nc, aoc, qc, voc = acaba(fc, Xc, Tc, vc, .0125 * FINO); ALTO = .455
CHIF = []; za = [-5.35, -3.35, -1.95, -.45, 1.15, 3.0, 5.0]; onde_ = ["tronco", "mes0", "mes1", "mes2", "mes3", "mes4", "mes5"]; HA = [3.3, 4.8, 6.1, 7.2, 6.6, 5.2, 3.7]; rc = np.random.default_rng(31); BRASA = 6  # o que ainda tem brasa: o maior da direita
for i in range(7):
	for s in (1, -1):
		j = len(CHIF); x = s * (1.75 + .70 * np.sin((i + .6) / 6.6 * np.pi) + rc.uniform(-.12, .12)); z = za[i] + rc.uniform(-.22, .22) + (.35 if s < 0 else 0); H = HA[i] * rc.uniform(.80, 1.12) * (1.12 if j == BRASA else 1.0) * (.62 if j == 9 else 1); y = float(no_dorso(np.array([x]), np.array([z]))[0]) if i else 7.55
		osso("chifre%02d" % j, onde_[i], (x, y - .05, z)); R = rot((0, 0, 1), -s * rc.uniform(.30, .56)) @ rot((1, 0, 0), mix(-.10, .42, i / 6) + rc.uniform(-.14, .14)) @ rot((0, 1, 0), np.pi + s * rc.uniform(-.7, .3)); k = H / ALTO; o = v3(x, y - .05, z); X = (Xc * k) @ R.T + o; N = Nc @ R.T; al = np.clip(Xc[:, 1] / ALTO, 0, 1); n = len(X); so = rc.random()
		if j == 9: pass
		M.junta("coroa", X, N, Tc, C=np.stack([qc, voc, 0 * al, aoc * mix(.45, 1, sm(0, .16, al))], 1), UV=np.c_[al, np.full(n, j / 13.)], UV2=np.c_[np.full(n, float(j == BRASA)), np.full(n, so)], K=np.c_[Xc * k + j * 7.3, al], K1=np.c_[N, 0 * al], B=np.tile([IX["chifre%02d" % j], 0, 0, 0], (n, 1)), W=np.tile([1., 0, 0, 0], (n, 1)))
		CHIF.append(dict(o=o, R=R, k=k, H=H, osso=IX[onde_[i]], z=z))
def no_chifre(j, h):
	"""ponto do eixo do chifre j na altura h (0..1) e raio ali"""
	c = CHIF[j]; t = np.interp(h, eixo[:, 1] / ALTO, np.linspace(0, 1, 40)); p = np.stack([np.interp(t, np.linspace(0, 1, 40), eixo[:, k]) for k in range(3)], -1); return (p * c["k"]) @ c["R"].T + c["o"], np.interp(t, np.linspace(0, 1, 9), [.066, .050, .041, .035, .030, .025, .019, .012, .0025]) * c["k"]
def fio(C, r, B, W, nu=5):
	P, N, _ = tubo_malha(C, np.broadcast_to(np.asarray(r, float), (len(C),)), nu); n = len(C) * nu; al = np.repeat(np.linspace(0, 1, len(C)), nu); rep = lambda x: np.repeat(np.asarray(x, float), nu, 0); M.junta("coroa", P.reshape(-1, 3), N.reshape(-1, 3), grade(len(C), nu, True), C=np.tile([0, 0, 0, .9], (n, 1)), UV=np.c_[al, rep(np.arange(len(C)) * .1)], UV2=np.c_[np.zeros(n), np.full(n, rng.random())], K=np.c_[P.reshape(-1, 3), al], K1=np.c_[N.reshape(-1, 3), np.ones(n)], B=rep(B), W=rep(W))
def so_osso(i, n): return np.tile([i, 0, 0, 0], (n, 1)), np.tile([1., 0, 0, 0], (n, 1))
def entre(a, b, n): t = np.linspace(0, 1, n); return np.tile([a, b, 0, 0], (n, 1)), np.stack([1 - t, t, 0 * t, 0 * t], 1)
def cera(c, r, osso_, sem):
	"""monte de cera velha que cola o chifre na placa"""
	nr, na = 9, 20; a, b = np.meshgrid(np.linspace(0, 1, nr), np.arange(na) / na * 2 * np.pi, indexing="ij"); ra = r * (1.0 + .30 * np.sin(b * 3 + sem) + .16 * np.sin(b * 7 + sem * 2)); X = np.stack([np.cos(b) * ra * a ** .8, .42 * r * (1 - a ** 1.5) - .16 * a, np.sin(b) * ra * a ** .8], -1); s = np.sign(c[0]); slope = np.arctan2(8.4 - float(no_dorso(np.array([abs(c[0]) + .6]), np.array([c[2]]))[0]), abs(c[0]) + .6); R = rot((0, 0, 1), -s * slope * 1.5); P = X @ R.T + c; from malha import normais_grade; N = normais_grade(P, True); N = N * np.sign((N * (P - (c - (0, 1.5, 0)))).sum(-1, keepdims=True)); n = nr * na; B, W = so_osso(osso_, n); M.junta("coroa", P.reshape(-1, 3), N.reshape(-1, 3), grade(nr, na, True), C=np.tile([0, 0, 0, .8], (n, 1)), UV=np.c_[a.ravel(), 0 * a.ravel()], UV2=np.c_[0 * a.ravel(), np.full(n, rng.random())], K=np.c_[P.reshape(-1, 3), a.ravel()], K1=np.c_[N.reshape(-1, 3), np.full(n, 2.)], B=B, W=W)
for j, c in enumerate(CHIF):
	cera(c["o"] + (0, -.10, 0), .098 * c["k"] * mix(1, .8, rng.random()), c["osso"], j * 1.7); vo = 4 + int(rng.integers(0, 3)); n = vo * 12; a = np.linspace(0, vo * 2 * np.pi, n); h = np.linspace(.06, .06 + .035 * vo, n) + .010 * np.sin(a * .37 + j); p, r = no_chifre(j, h); d = np.stack([np.cos(a), .25 * np.sin(a * .7 + j), np.sin(a)], -1) @ c["R"].T; B, W = so_osso(IX["chifre%02d" % j], n); fio(p + d * (r * 1.08 + .04)[:, None], .058, B, W, 4)
def corda(i, hi, j, hj, cai, r=.04):
	a, _ = no_chifre(i, hi); b, _ = no_chifre(j, hj); n = 14; t = np.linspace(0, 1, n); C = a + (b - a) * t[:, None] - v3(0, 1, 0) * (cai * 4 * t * (1 - t))[:, None] + v3(.05, 0, .05) * np.sin(t * 9 + i)[:, None]; B, W = entre(IX["chifre%02d" % i], IX["chifre%02d" % j], n); fio(C, r, B, W, 4)
for s in (0, 1):
	for i in range(6): a = i * 2 + s; corda(a, .22, a + 2, .20, rng.uniform(.15, .6)); (corda(a, .42, a + 2, .10, .2, .03) if i % 2 == 0 else corda(a, .12, a + 2, .40, .25, .03))
for i in range(7):  # de uma fileira à outra, como cama de gato
	corda(i * 2, .18, i * 2 + 1, .16, rng.uniform(.2, .5))
	if i < 6: corda(i * 2, .12, i * 2 + 3, .14, .3, .032); corda(i * 2 + 1, .14, i * 2 + 2, .12, .3, .032)
for j in range(14):  # amarras que descem pela placa até a beira
	c = CHIF[j]; s = np.sign(c["o"][0])
	for w in (-.35, .3):
		n = 14; t = np.linspace(0, 1, n); x = np.interp(t, [0, 1], [abs(c["o"][0]), float(em(LARG, c["z"])) * .97]); z = c["z"] + w * t * 1.6; y = no_dorso(x, z, 1.02) + .05 + .18 * np.exp(-t * 6); k = int(np.argmin(np.abs(np.array([o["z"] for o in CHIF]) - c["z"]))); B, W = so_osso(c["osso"], n); y = np.where(np.full(n, j < 2), np.interp(x, [1.4, 2.6, 4.1], [7.78, 7.3, 5.6]) + .06, y); fio(np.stack([s * x, y, z], 1), .036, B, W, 4)
	n = 10; a, _ = no_chifre(j, rng.uniform(.3, .5)); t = np.linspace(0, 1, n); q = rng.normal(0, .35, 2); B, W = so_osso(IX["chifre%02d" % j], n); fio(a + np.stack([q[0] * t ** 2, -rng.uniform(.8, 1.8) * t, q[1] * t ** 2], 1), np.linspace(.03, .008, n), B, W, 4)  # ponta solta
print("coroa %.1fs" % (time.time() - t0))
# ---------- cerdas (pinças, patas, cauda) e musgo seco (dorso)
def pele_de(filtro):
	Ps, Ns, Is, Bs, Ws, As, o = [], [], [], [], [], [], 0
	for p in M.sup["casca"]:
		m = filtro(p); 
		if m is None: continue
		Ps.append(p[0]); Ns.append(p[1]); Is.append(p[10] + o); Bs.append(p[8]); Ws.append(p[9]); As.append(m); o += len(p[0])
	return np.concatenate(Ps), np.concatenate(Ns), np.concatenate(Is), np.concatenate(Bs), np.concatenate(Ws), np.concatenate(As)
def de_ossos(pref): ids = {k for n, k in IX.items() if n.startswith(pref)}; return lambda p: (np.ones(len(p[0])) if int(p[8][0, 0]) in ids and p[7][0, 3] < .5 else None)
CERDA = np.array([.030, .022, .016]); MUSGO = np.array([.034, .034, .016])
def cerdas(pref, dens, comp, larg):
	P, N, I, B, W, a = pele_de(de_ossos(pref)); tri, q = pl.sorteia(P, N, I, dens, rng); p = (P[tri] * q[..., None]).sum(1); nn = n3((N[tri] * q[..., None]).sum(1)); k = tri[:, 0]; n = len(p); pl.fios(MP, "pelo", p, nn, nn * .85 + v3(0, -.55, 0) + rng.normal(0, .22, (n, 3)), comp * rng.uniform(.5, 1.5, n) ** 1.3, larg * rng.uniform(.8, 1.2, n), CERDA * rng.uniform(.6, 1.6, (n, 1)), 1., B[k], W[k], .25, rng)
cerdas(("mao", "dedo"), .55, .62, .026); cerdas(("bra1", "bra2"), .45, .55, .024); cerdas(("tibia", "meta", "tarso"), 2.4, .50, .022); cerdas(("femur", "patela"), .5, .5, .022); cerdas(("cauda", "ferrao"), .35, .65, .024)
P, N, I, B, W, vl = pele_de(lambda p: p[3][:, 2] if p[3][:, 2].max() > .1 else None); m = sm(.10, .42, ruido3(P, .55, 77, 3) + .35 * ruido3(P, 1.9, 78, 2)) * vl; perto = np.min([np.linalg.norm(P - c["o"], axis=1) - .10 * c["k"] for c in CHIF], 0); m = np.clip(m * 1.0 + sm(.9, .15, perto) * .8 * vl, 0, 1); tri, q = pl.sorteia(P, N, I, m * 62, rng); p = (P[tri] * q[..., None]).sum(1); nn = n3((N[tri] * q[..., None]).sum(1)); n = len(p); k = tri[:, 0]; g = np.stack([ruido3(p, 1.7, 50 + i, 2) for i in range(3)], -1)
pl.fios(MP, "pelo", p, nn, nn * .6 + g * .9 + v3(0, 0, .25) + rng.normal(0, .3, (n, 3)), rng.uniform(.16, .46, n), .045, mix(MUSGO * .6, MUSGO * 1.7, rng.random((n, 1))) * mix(np.ones(3), v3(1.3, .9, .6), sm(-.2, .5, ruido3(p, .8, 9))[:, None]), .8, B[k], W[k], .8, rng); print("musgo", n, "%.1fs" % (time.time() - t0))
for p in MP.sup["pelo"]: M.sup.setdefault("pelo", []).append([p[0], p[1], p[2], p[3], p[4], p[5], p[6], np.zeros((len(p[0]), 4)), p[7], p[8], p[9]])
# ---------- sementes da cinza: pontos da casca com osso, para a morte soltar pó de onde ele está
P, N, I, B, W, a = pele_de(lambda p: p[6][:, 3] if p[7][0, 3] != 1. else None); tri, q = pl.sorteia(P, N, I, 1.25, rng); p = (P[tri] * q[..., None]).sum(1); k = tri[:, 0]; o = rng.permutation(len(p))[:900]; bi = B[k][o, 0].astype(int); pos = np.array([OS[i][2] for i in bi]); CINZA = np.c_[p[o] - pos, bi, a[k][o]].round(3)
# grava: a pele vai sem a ordem de triângulos mexida para o pelo (lâminas têm área nula)
pelo_ = M.sup.pop("pelo"); M.grava(sys.argv[1], {}); 
import json
def anexa(arq, pelo_, meta):
	b = open(arq, "rb").read(); t = int(np.frombuffer(b[:4], "<i4")[0]); cab = json.loads(b[4:4 + t]); d = b[4 + t:]; ar = [np.concatenate([p[i] for p in pelo_]) for i in range(10)]; o = 0; ids = []
	for p in pelo_: ids.append(p[10] + o); o += len(p[0])
	I = np.concatenate(ids); cab["sup"].append({"nome": "~pelo", "n": len(ar[0]), "m": int(I.size), "of": len(d)}); d += b"".join(a.astype("<f4").tobytes() for a in ar[:8]) + ar[8].astype("<i4").tobytes() + ar[9].astype("<f4").tobytes() + I.astype("<i4").tobytes(); cab["meta"] = meta; c = json.dumps(cab).encode(); open(arq, "wb").write(np.array([len(c)], "<i4").tobytes() + c + d); print("  pelo", len(I) // 3)
L = lambda x: np.asarray(x, float).round(4).tolist()
anexa(sys.argv[1], pelo_, {"ossos": OS, "tro": L(TRO), "zm": ZM, "cseg": CSEG, "ponta": L(TPONTA), "braco": [BTRO, BFEM, BPAT], "ombro": L(OMBRO), "quadril": L(QUADRIL), "pseg": [[a, b] for a, b in PSEG], "ptam": PTAM, "olhos": [[L(c), r] for c, r, _ in OLHOS], "chifres": [[L(c["o"]), float(c["H"]), c["osso"], L(c["R"] @ v3(0, 1, 0))] for c in CHIF], "cinza": CINZA.tolist(), "dedo": L(DEDO), "teto": {"casca": 205000, "coroa": 26000, "olho": 6000}}); print("tudo %.1fs" % (time.time() - t0))
