"""Formas do Sapo-Boi (volumes). Sentado, frente -Z, y = 0 é a flor d'água; solas em -0,9. Boca modelada aberta 24 graus: girando a mandíbula de volta, os lábios se encostam."""
from esculpe import *
from malha import curva
BO = v3(0, 6.75, -.9); FU = np.radians(5.0); FL = FU - np.radians(24)  # dobradiça da boca, plano do lábio de cima e do de baixo
OL = v3(3.45, 10.45, -3.75); RO = 1.80; DO = n3(v3(.64, .10, -.76))
# braço (esquerda = espelho) e perna meio aberta
AR = [v3(4.4, 4.4, -2.0), v3(7.1, 1.9, -1.5), v3(5.5, .15, -5.6)]
QD = v3(2.1, 3.0, 4.3); JO = QD + 7.0 * n3(v3(.80, .20, -.57)); CA = JO + 6.7 * n3(v3(.50, -.30, .81)); PE = CA + 3.7 * n3(v3(.62, -.06, -.78))
def boca(p):
	s = -(p[:, 2] - BO[2]); y = p[:, 1] - BO[1] + .035 * np.abs(p[:, 0]) ** 1.5 * sm(-1, 3, s) * .55; du = y * np.cos(FU) - s * np.sin(FU); dl = -(y * np.cos(FL) - s * np.sin(FL)); return np.maximum(du, dl)
def cavidade(p):
	"""céu da boca, soalho e goela"""
	c = elip(p, (0, 7.05, -3.5), (4.0, 1.15, 3.1)); b = elip(p, (0, 5.75, -3.5), (3.9, .95, 3.0), rot((1, 0, 0), -np.radians(19))); g = cone(p, (0, 6.7, -2.0), (0, 5.6, 1.8), 1.9, 1.0); return une(.6, c, b, g)
def lingua_baixa(p): return elip(p, (0, 5.25, -4.2), (2.2, .62, 2.5), rot((1, 0, 0), -np.radians(16)))
def espelha(p): return np.concatenate([np.abs(p[:, :1]), p[:, 1:]], 1)
def cabeca_v(q):
	"""crânio e focinho"""
	d = elip(q, (0, 8.15, -2.4), (5.9, 2.75, 4.9)); d = une(1.2, d, elip(q, (0, 7.95, -5.6), (4.0, 1.65, 2.95)), elip(q, (3.9, 7.4, -1.3), (2.35, 1.75, 3.1)), elip(q, (0, 9.9, -1.9), (2.9, 1.25, 2.9)))
	d = une(.7, d, cone(q, (2.4, 9.9, -5.0), (1.25, 8.85, -7.4), .62, .45), elip(q, (1.15, 8.65, -7.75), (.55, .45, .5)))  # quina do olho à narina
	return une(.45, d, cadeia(q, BEICO, np.linspace(.51, .40, 13), .3))  # beiço de cima
BEICO = [v3(0, 7.45, -8.25), v3(2.4, 7.32, -7.35), v3(4.4, 7.05, -5.1), v3(5.75, 6.75, -2.2)]; BEICO = list(curva([b * (-1, 1, 1) for b in BEICO[:0:-1]] + BEICO, 25)[12:]); BEICO_I = [(rot((1, 0, 0), FL - FU) @ (b * (.975, 1, .975) - BO) + BO + v3(0, -.36, -.12)) for b in BEICO]  # o de baixo é o de cima girado na dobradiça
def mandibula(q): d = elip(q, (0, 5.45, -3.1), (5.4, 1.30, 4.6), rot((1, 0, 0), -np.radians(18))); d = une(.8, d, elip(q, (0, 4.15, -6.3), (3.2, .72, 1.45))); return une(.45, d, cadeia(q, BEICO_I, np.linspace(.47, .38, 13), .3))
def capuz(q):
	"""pálpebra grossa com chifre baixo"""
	d = elip(q, OL - DO * .30 + v3(-.05, .05, .15), (2.25, 2.05, 2.25)); d = une(.7, d, elip(q, OL + v3(.15, 1.32, -.30), (2.05, .70, 2.0), rot((0, 0, 1), .16) @ rot((1, 0, 0), .14))); return une(.7, d, cadeia(q, [OL + v3(.75, 1.25, -.1), OL + v3(1.30, 2.05, .15), OL + v3(1.55, 2.75, .75)], [.95, .60, .16]))
def glandula(q): return elip(q, (4.45, 8.75, 1.15), (1.45, 1.30, 2.9), rot((1, 0, 0), .34) @ rot((0, 1, 0), .20))
def tronco_v(q):
	pel = elip(q, (0, 3.0, 4.9), (4.6, 3.8, 3.7)); bar = elip(q, (0, 2.3, 1.0), (6.7, 3.5, 5.4)); lad = elip(q, (4.0, 2.7, 1.6), (3.0, 2.9, 3.9)); dor = elip(q, (0, 6.2, 1.9), (5.0, 3.3, 5.4), rot((1, 0, 0), .42)); return pel, bar, lad, dor
def peito_v(q): return une(1.2, elip(q, (0, 4.2, -1.7), (5.3, 3.8, 3.5)), elip(q, (3.8, 4.8, -1.9), (2.0, 2.0, 1.9)))
def garganta(q): return une(.55, elip(q, (0, 4.6, -4.1), (4.5, 1.55, 3.0)), elip(q, (0, 3.35, -3.6), (4.1, 1.45, 2.3)), elip(q, (0, 1.75, -2.7), (4.6, 1.4, 2.4)))
def corpo(p):
	q = espelha(p); pel, bar, lad, dor = tronco_v(q); d = une(1.8, pel, bar, lad, dor); d = une(1.6, d, peito_v(q)); d = une(1.3, d, garganta(q)); d = une(1.0, d, une(1.1, cabeca_v(q), mandibula(q))); d = une(.75, d, glandula(q)); d = une(.55, d, capuz(q))
	d = une(.8, d, cone(q, (0, 9.2, -.4), (0, 7.9, 4.4), .55, .7))  # espinha
	s = q - OL; d = tira(.18, d, np.minimum(np.linalg.norm(s, axis=1) - RO * 1.07, elip(q, OL + DO * 1.7 + v3(0, -.10, 0), (1.72, 1.28, 1.6), base_olho() @ rot((0, 0, 1), .20))))
	d = tira(.30, d, np.linalg.norm(q - v3(1.12, 8.62, -8.05), axis=1) - .20)  # narina
	d = tira(.22, d, np.maximum(boca(p), -(BO[2] + .05 - p[:, 2]) )); d = tira(.35, d, np.maximum(cavidade(q), p[:, 2] * 0 - 9)); return une(.35, d, np.maximum(lingua_baixa(q), boca(p) * 0 - 9))
def base_olho():
	"""colunas: lado, cima, para trás"""
	z = -DO; x = n3(np.cross([0, 1., 0], z)); return np.stack([x, np.cross(z, x), z], 1)
def braco_v(p):
	o, c, m = AR; a = une(.5, cone(p, o, c, 1.75, 1.25), elip(p, mix(o, c, .35) + v3(.1, .3, .1), (1.8, 1.5, 1.7))); b = une(.5, cone(p, c, m, 1.28, .86), elip(p, mix(c, m, .36) + v3(.12, .1, 0), (1.42, 1.42, 1.9), base_dir(m - c))); return a, b
def base_dir(d, cima=(0, 1, 0)):
	z = n3(np.asarray(d, float)); x = n3(np.cross(cima, z)); return np.stack([x, np.cross(z, x), z], 1)
DEDOS_M = [(-62, 2.0, .40), (-30, 2.75, .44), (0, 2.65, .43), (30, 1.95, .38)]  # ângulo para dentro, comprimento, grossura
def mao_v(p):
	m = AR[2]; f = n3(v3(-.42, 0, -.90)); ch = -.42; palma = elip(p, m + f * .55 + v3(0, -.42, 0), (1.05, .52, 1.10), base_dir(f)); d = une(.5, palma, elip(p, m, (.78, .72, .85))); ds = []
	for a, L, r in DEDOS_M:
		g = rot((0, 1, 0), np.radians(-a)) @ f; b = m + f * .55 + g * .55 + v3(0, ch, 0); ds.append(une(.12, cadeia(p, [b, b + g * L * .30 + v3(0, .30, 0), b + g * L * .68 + v3(0, .02, 0), b + g * L + v3(0, -.18, 0)], [r * 1.05, r * 1.0, r * .82, r * .72]), elip(p, b + g * L * .98 + v3(0, -.16, 0), (r * .92, r * .80, r * 1.1), base_dir(g))))
	return d, une(.16, *ds)
def braco(p): a, b = braco_v(p); m, d = mao_v(p); return une(.35, une(.6, a, b), une(.35, m, d))
DEDOS_P = [(-46, 2.2, .34), (-24, 3.3, .37), (-3, 4.5, .40), (17, 6.0, .42), (38, 4.0, .36)]  # ângulo para fora, comprimento, grossura
FP = n3((PE - CA) * v3(1, 0, 1)); CHAO_P = PE[1] - .30
def perna_v(p):
	cx = une(.9, cone(p, QD, JO, 1.7, 1.40), elip(p, mix(QD, JO, .45) + v3(0, .05, 0), (2.35, 2.15, 3.7), base_dir(JO - QD))); cn = une(.7, cone(p, JO, CA, 1.30, .72), elip(p, mix(JO, CA, .34) + v3(.1, 0, 0), (1.42, 1.45, 2.5), base_dir(CA - JO))); ta = une(.4, cone(p, CA, PE, .78, .62), elip(p, CA + v3(0, .05, 0), (.86, .84, .86))); return cx, cn, ta
def dedo_p(g, L, r, b, q): return [b, b + g * L * .28 + v3(0, .34, 0) * q, b + g * L * .64 + v3(0, .06, 0) * q, b + g * L + v3(0, -.10, 0)], [r * 1.1, r * 1.0, r * .82, r * .66]
def pe_v(p):
	d = elip(p, PE + FP * .5 + v3(0, -.10, 0), (1.05, .48, 1.35), base_dir(FP)); ds = []; pts = []
	for a, L, r in DEDOS_P: g = rot((0, 1, 0), np.radians(-a)) @ FP; b = PE + FP * .7 + g * .45 + v3(0, -.10, 0); c, rr = dedo_p(g, L, r, b, 1); ds.append(une(.1, cadeia(p, c, rr), elip(p, c[-1] - g * .05, (r * .85, r * .7, r * 1.0), base_dir(g)))); pts.append((g, L, b))
	w = []
	for i in range(4):  # membrana: leque fino entre os dedos, com a borda recortada
		(g0, L0, b0), (g1, L1, b1) = pts[i], pts[i + 1]; n = 5
		for k in range(1, n): t = k / n; g = n3(mix(g0, g1, t)); L = mix(L0, L1, t) * (.97 - .30 * np.sin(np.pi * t) ** .8); b = mix(b0, b1, t); w.append(cadeia(p, [b, b + g * L * .35 + v3(0, .16, 0), b + g * L + v3(0, -.12, 0)], [.19, .17, .15]))
	return d, une(.14, *ds), une(.32, *w)
def perna(p): a, b, c = perna_v(p); d, e, w = pe_v(p); x = une(.55, une(.45, a, b), c); return une(.3, x, une(.3, d, e, w))
