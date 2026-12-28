"""Formas do Teiú (volumes). Esticado ao longo de +Z: focinho em z = 0, ponta da cauda em 38; eixo do corpo em x = y = 0, chão em y = -2,6. Boca modelada aberta 22 graus."""
from esculpe import *
from scipy.interpolate import PchipInterpolator
EC = v3(1.24, 1.20, 1.20)  # escala da cabeça de rei
BO = v3(0, -.28, 3.95) * EC; FU = np.radians(2.0); FL = FU - np.radians(22); OL = v3(1.00, .60, 2.55) * EC; RO = .56; DO = n3(v3(.86, .10, -.50)); CORTE = 23.3
ZS = [-.02, .25, .8, 1.6, 2.6, 3.6, 4.6, 5.6, 6.8, 8.0, 10, 13, 16, 18.5, 20.5, 22.2, 24, 27, 31, 35, 37.4, 38.05]
WS = [.02, .52, .86, 1.12, 1.46, 1.80, 1.98, 1.96, 2.00, 2.18, 2.42, 2.72, 2.60, 2.25, 1.98, 1.70, 1.50, 1.16, .74, .38, .16, .02]
HT = [.02, .40, .66, .92, 1.25, 1.46, 1.58, 1.64, 1.74, 1.88, 2.08, 2.28, 2.22, 2.02, 1.78, 1.58, 1.42, 1.10, .70, .36, .15, .02]
HB = [.02, .42, .62, .78, .98, 1.18, 1.40, 1.56, 1.76, 1.98, 2.22, 2.42, 2.36, 2.12, 1.86, 1.64, 1.46, 1.12, .72, .37, .16, .02]
fw, ft, fb = (PchipInterpolator(ZS, q, extrapolate=False) for q in (WS, HT, HB))
def tubo_v(p):
	"""corpo inteiro: seções elípticas, mais quadradas no lombo"""
	z = np.clip(p[:, 2], -.02, 38.05); w, t, b = fw(z), ft(z), fb(z); h = np.where(p[:, 1] > 0, t, b); e = 2.25; r = ((np.abs(p[:, 0]) / w) ** e + (np.abs(p[:, 1]) / h) ** e) ** (1 / e); d = (r - 1) * np.minimum(w, h); f = np.maximum(-p[:, 2], p[:, 2] - 38.05); return np.where(f > 0, np.sqrt(np.maximum(d, 0) ** 2 + f ** 2), d * .93)
def espelha(p): return np.concatenate([np.abs(p[:, :1]), p[:, 1:]], 1)
def boca(p): s = -(p[:, 2] - BO[2]); y = p[:, 1] - BO[1] - .10 * np.sin(np.clip(s, 0, 4) * 1.75) * sm(0, .8, s); du = y * np.cos(FU) - s * np.sin(FU); dl = -(y * np.cos(FL) - s * np.sin(FL)); return np.maximum(du, dl)
def cavidade(p): return une(.25, elip(p, (0, -.10, 2.0), (.86, .52, 1.75)), elip(p, (0, -.86, 2.0), (.80, .20, 1.6), rot((1, 0, 0), -np.radians(20))), cone(p, (0, -.45, 3.0), (0, -.7, 5.6), .62, .35))
def cabeca_v(q):
	d = une(.35, elip(q, (0, .30, 1.35), (.88, .62, 1.5)), elip(q, (0, .42, 3.1), (1.28, .98, 1.9)))
	d = une(.30, d, cone(q, (.94, 1.04, 1.85), (1.17, 1.20, 3.45), .27, .32), cone(q, (.42, .62, .75), (.80, .92, 1.9), .20, .22))  # arcada da sobrancelha até a narina
	d = une(.45, d, elip(q, (1.42, -.28, 4.15), (.98, 1.18, 1.28)), elip(q, (1.30, .52, 4.35), (.78, .72, 1.05)))  # bochecha forte
	d = une(.25, d, cadeia(q, [v3(.0, -.20, .12), v3(.62, -.16, .62), v3(.98, -.12, 1.7), v3(1.32, -.22, 3.1), v3(1.55, -.30, 3.8)], [.17, .20, .20, .20, .16], .2)); return d
def mandibula(q): return une(.3, elip(q, (0, -1.02, 2.0), (1.0, .42, 1.95), rot((1, 0, 0), -np.radians(18))), cadeia(q, [v3(.05, -1.60, .42), v3(.60, -1.42, .82), v3(1.0, -1.08, 1.9), v3(1.38, -.55, 3.3)], [.22, .24, .26, .30], .2), elip(q, (1.25, -.85, 3.9), (.85, .72, 1.1)))
def papada(q): return elip(q, (0, -1.35, 4.3), (1.18, .92, 1.75))
def corpo(p):
	q = espelha(p); c = q / EC; d = tubo_v(p); d = une(.55, d, une(.35, cabeca_v(c), mandibula(c), papada(c)) * 1.2); d = une(.7, d, elip(q, (1.45, .1, 8.1), (1.0, 1.35, 1.35)), elip(q, (1.35, .0, 19.9), (1.05, 1.35, 1.6)), elip(q, (0, -1.25, 7.0), (1.65, .80, .80)))  # ombro, quadril, dobra da garganta
	d = une(.35, d, cone(q, (0, 1.60, 6.2), (0, 2.12, 12.5), .16, .24), cone(q, (0, 2.12, 12.5), (0, 1.45, 22.5), .24, .18))  # espinha
	d = tira(.14, d, np.minimum(np.linalg.norm(q - OL, axis=1) - RO * 1.05, elip(q, OL + DO * .50, (.66, .46, .6), base_olho() @ rot((0, 0, 1), .22)))); d = une(.10, d, np.maximum(np.abs(np.linalg.norm(q - OL, axis=1) - RO * 1.16) - .085, np.abs(elip(q, OL + DO * .42, (.74, .54, .7), base_olho() @ rot((0, 0, 1), .22))) - .085))
	d = tira(.10, d, elip(q, v3(.52, .42, .42) * EC, (.12, .10, .20), rot((0, 1, 0), .5))); d = tira(.20, d, elip(q, v3(1.98, .42, 4.95) * EC, (.36, .50, .30)))  # narina e ouvido
	d = tira(.12, d, np.maximum(boca(p), p[:, 2] - BO[2] - .05)); return tira(.2, d, cavidade(c) * 1.2)
def base_olho(): z = -DO; x = n3(np.cross([0, 1., 0], z)); return np.stack([x, np.cross(z, x), z], 1)
def base_dir(d, cima=(0, 1, 0)): z = n3(np.asarray(d, float)); x = n3(np.cross(cima, z)); return np.stack([x, np.cross(z, x), z], 1)
# ---------- patas (direitas): raiz, cotovelo, punho; dedos em leque com garra
PF = [v3(1.55, -.55, 8.0), v3(3.75, -.10, 9.25), v3(4.05, -2.05, 8.05)]; PT = [v3(1.35, -.45, 20.1), v3(4.05, .15, 18.4), v3(4.35, -1.95, 20.45)]
PF = [PF[0], PF[1], PF[2]]; FF = n3(v3(.38, 0, -.92)); FT = n3(v3(.45, 0, -.89))
DF = [(-58, 1.15, .23), (-27, 1.70, .245), (0, 1.95, .25), (26, 1.75, .235), (58, 1.15, .21)]; DT = [(-46, 1.25, .24), (-21, 1.95, .265), (0, 2.65, .275), (21, 3.15, .27), (62, 1.65, .23)]
def dedos(P, F, D, palma): 
	o = []
	for a, L, r in D: g = rot((0, 1, 0), np.radians(-a)) @ F; b = P + F * palma + g * .28 + v3(0, -.30, 0); o.append((g, L, r, [b, b + g * L * .34 + v3(0, .26, 0), b + g * L * .70 + v3(0, .12, 0), b + g * L + v3(0, -.10, 0)]))
	return o
def pata_v(p, J, F, D, tras):
	o, c, m = J; e = 1.36 if tras else 1.16; a = une(.35, cone(p, o, c, .95 * e, .62 * e), elip(p, mix(o, c, .42) + v3(0, .05, 0), (.98 * e, .88 * e, 1.5 * e), base_dir(c - o))); b = une(.3, cone(p, c, m, .58 * e, .34 * e), elip(p, mix(c, m, .34) + v3(.05, 0, 0), (.66 * e, .66 * e, .98 * e), base_dir(m - c))); pl = une(.2, elip(p, m, (.40 * e, .36 * e, .42 * e)), elip(p, m + F * .42 + v3(0, -.24, 0), (.58 * e, .27, .66 * e), base_dir(F))); ds = [cadeia(p, q, [r * 1.05, r * 1.12, r * .92, r * .72], .05) for g, L, r, q in dedos(m, F, D, .62 * e)]; return a, b, pl, une(.07, *ds)
def pata(p, tras): a, b, c, d = pata_v(p, *((PT, FT, DT, True) if tras else (PF, FF, DF, False))); return une(.18, une(.3, une(.35, a, b), c), d)

# ---------- mapa da pele: u = ângulo (0 lombo, 1 ventre), v = z por trechos (cabeça ganha mais pontos)
VZ, VV = [-.1, 7.2, 23.3, 38.1], [0., .28, .74, 1.]
def uv(p): t = np.arctan2(np.abs(p[:, 0]), p[:, 1]) / np.pi; return np.c_[t, np.interp(p[:, 2], VZ, VV)]
