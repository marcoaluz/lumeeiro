"""Asas da Mariposa Imperatriz: contorno e pintura (Thysania agrippina com ocelos). Espaço plano da asa direita: x para fora, z para trás (frente = -z), unidades do jogo.
Gera assets/texturas/chefe_mariposa_{a,t}.webp (cor; alfa = distância à borda) e chefe_mariposa_{a,t}d.webp (veia, borda até a raiz, brilho). a = asa da frente, t = de trás."""
import os, numpy as np
from scipy.interpolate import PchipInterpolator, CubicSpline
from scipy.ndimage import distance_transform_edt, gaussian_filter
from malha import ruido3, sm, mix
AQUI = os.path.dirname(os.path.abspath(__file__)); TX = os.path.join(AQUI, "../../assets/texturas")
# raiz, retângulo coberto pela textura (x0, z0, x1, z1), ângulo da ponta e do canto, raio da margem por ângulo (graus, 0 = para fora, negativo = para a frente)
ASA = {"a": {"raiz": (1.1, -2.2), "ret": (0., -12.4, 24.4, 6.4), "ang": (-22, 72), "R": ([-22, -18.5, -15, -8, 2, 14, 28, 42, 56, 72], [23.6, 23.7, 22.4, 19.6, 17.4, 15.4, 13.6, 12.4, 10.4, 7.6]), "nv": 9, "lob": .030},
	"t": {"raiz": (1.0, .2), "ret": (0., -3.4, 17.6, 18.2), "ang": (-10, 96), "R": ([-10, 0, 14, 30, 46, 60, 74, 84, 96], [12.4, 14.0, 15.6, 16.2, 16.4, 16.8, 17.2, 15.2, 11.6]), "nv": 8, "lob": .045}}
OCELO = (8.6, 7.4, 3.35)  # centro (x, z) e raio, na asa de trás
def margem(k, an):
	"""raio da margem num ângulo (graus), com os recortes entre as veias"""
	d = ASA[k]; f = PchipInterpolator(*d["R"]); a = np.clip(an, *d["ang"]); u = (a - d["ang"][0]) / (d["ang"][1] - d["ang"][0]); lob = mix(1., np.abs(np.sin(u * np.pi * d["nv"])) ** .8, sm(.02, .09, u)); return f(a) * (1 - d["lob"] * 1.6 * (1 - lob) + d["lob"] * .5 * lob), u
def costa(k, r):
	"""curva da borda da frente: ângulo mínimo em cada raio"""
	d = ASA[k]; R0 = np.interp(d["ang"][0], *d["R"]); q = np.clip(r / R0, 0, 1); return d["ang"][0] - (5.5 if k == "a" else 9.) * np.sin(q * np.pi) ** 1.0 * (1 - .35 * q)
def dorso(k, r): d = ASA[k]; q = np.clip(r / np.interp(d["ang"][1], *d["R"]), 0, 1); return d["ang"][1] + (6 if k == "a" else -4) * np.sin(q * np.pi)
def campo(k, x, z):
	"""(r/margem, posição 0..1 entre borda da frente e dorso, dentro?) em pontos do plano"""
	d = ASA[k]; dx, dz = x - d["raiz"][0], z - d["raiz"][1]; r = np.hypot(dx, dz); an = np.degrees(np.arctan2(dz, dx)); R, u = margem(k, an); a0, a1 = costa(k, r), dorso(k, r); return r / R, (an - a0) / np.maximum(a1 - a0, 1), (r < R) & (an > a0) & (an < a1), r, an, u
def ponto(k, q, v):
	"""malha: q 0..1 da raiz à margem, v 0..1 da borda da frente ao dorso (com sobra de 0.25 para o recorte da textura)"""
	d = ASA[k]; an = mix(d["ang"][0], d["ang"][1], v); 
	for _ in range(6): R, _u = margem(k, an); r = q * (R + .3); a0, a1 = costa(k, r), dorso(k, r); an = a0 + (a1 - a0) * v
	an = an + (v - .5) * 2 * .3 / np.maximum(r, .5) * 57.3 * np.clip(np.abs(v - .5) * 4 - 1, 0, 1); return d["raiz"][0] + r * np.cos(np.radians(an)), d["raiz"][1] + r * np.sin(np.radians(an))
def pinta(k, larg):
	from PIL import Image
	d = ASA[k]; x0, z0, x1, z1 = d["ret"]; esc = larg / (x1 - x0); alt = int(round((z1 - z0) * esc / 4)) * 4; xs = x0 + (np.arange(larg) + .5) / esc; zs = z0 + (np.arange(alt) + .5) / esc; X, Z = np.meshgrid(xs, zs); rho, v, dentro, r, an, u = campo(k, X, Z); P = np.stack([X, Z, 0 * X], -1); n = d["nv"]
	fora = distance_transform_edt(~dentro) / esc; den = distance_transform_edt(dentro) / esc; sd = np.where(dentro, den, -fora); n1 = ruido3(P, .55, 3, 4); n2 = ruido3(P, 2.2, 5, 3); n3_ = ruido3(P, 7., 8, 2); g = np.random.default_rng(3)
	pr = np.stack([rho * 26, v * 60, 0 * v], -1); risco = ruido3(pr, (1.0, .30, 1), 12, 3)  # riscos miúdos atravessados
	# ziguezague: linhas paralelas à margem com dentes nas veias
	dente = np.abs(((v * n * 2) % 2) - 1) - .5; fino = np.abs(((v * n * 6 + .3) % 2) - 1) - .5; f = rho + .034 * dente * sm(.10, .5, rho) + .008 * fino + .016 * n1 + .004 * n2
	creme = np.array([.830, .815, .785]); prata = np.array([.72, .765, .84]); sepia = np.array([.36, .270, .205]); cafe = np.array([.105, .072, .060]); ocre = np.array([.62, .50, .375])
	c = mix(creme, prata, sm(-.35, .45, n1 + .25 * np.sin(rho * 9))[..., None]); c = mix(c, ocre, (sm(.0, .5, ruido3(P, .8, 21, 3)) * .42)[..., None])
	L = [(.13, .004, .6), (.165, .007, .8), (.20, .003, .6), (.235, .004, .6), (.30, .0095, .95), (.322, .0035, .8), (.36, .0025, .5), (.405, .0045, .7), (.43, .0025, .5), (.462, .0035, .6), (.53, .0125, 1.), (.553, .0035, .85), (.578, .0025, .6), (.615, .0035, .6), (.64, .0025, .5), (.672, .006, .85), (.70, .003, .6), (.722, .0025, .5), (.762, .0135, 1.), (.788, .004, .9), (.812, .0028, .7), (.84, .0040, .75), (.862, .0025, .6), (.888, .0065, .9), (.914, .003, .7), (.934, .0025, .7), (.958, .0050, .85)]; tinta = np.zeros_like(rho); som = np.zeros_like(rho)
	for j, (p, w, a) in enumerate(L):
		ff = f + .010 * dente * np.sin(j * 1.7) + .004 * np.sin(v * 70 + j * 3); w2 = w * (1 + .6 * n2) * 1.05; q = np.abs(ff - p); tinta = np.maximum(tinta, sm(w2, w2 * .45, q) * a * (.72 + .5 * sm(-.3, .3, n3_ + n2 * .5))); 
		if w > .0065: som = np.maximum(som, sm(.075, 0, ff - p) * (ff > p) * .50)  # sombra que desfaz para fora de cada linha grossa
	c = mix(c, sepia, (som * (.75 + .5 * n1))[..., None].clip(0, 1)); c = mix(c, sepia * .8, (sm(.16, .46, risco) * .34 * sm(.06, .2, rho))[..., None]); c = mix(c, cafe, tinta[..., None].clip(0, 1)); c = mix(c, creme * 1.12, (sm(.022, .006, np.abs(f - .985 + .01 * dente)) * .8)[..., None])
	lun = np.exp(-(((v * n) % 1 - .5) / .20) ** 2 - ((f - .895) / .016) ** 2); c = mix(c, creme * 1.18, (lun * .8)[..., None])  # gotas claras perto da margem
	base = sm(.20, .02, rho); c = mix(c, sepia * .9, (base * .75)[..., None]); mv = sm(.35, .9, ruido3(P, .30, 33, 2) + .35); c = c * mix(np.array([1, 1, 1.]), np.array([.93, .94, 1.08]), mv[..., None])
	if k == "a": rim = np.exp(-((rho - .47) / .035) ** 2 - ((v - .20) / .10) ** 2); an_ = np.abs(np.hypot((rho - .47) / .035, (v - .20) / .11) - 1); c = mix(c, cafe, (sm(.30, .12, an_) * .95)[..., None]); c = mix(c, creme * 1.1, (sm(.62, .40, np.hypot((rho - .47) / .035, (v - .20) / .11)))[..., None])  # mancha em rim
	# veias: troncos até a célula, depois um ramo para cada recorte da margem
	ve = np.zeros_like(rho)
	for j in range(n + 1):
		vj = (j + .0) / n; tr = mix(.18 + .52 * vj, vj, sm(.02, .52, rho)) + .010 * np.sin(rho * 11 + j * 2.1); dv = np.abs(v - tr) * np.maximum(r, .1) * np.radians(d["ang"][1] - d["ang"][0]) * 1.0; w = mix(.120, .030, sm(0, 1, rho)); ve = np.maximum(ve, sm(w * 1.9, w * .5, dv) * sm(1.0, .97, rho) * (1 if 0 < j < n else .6))
	cel = np.abs(rho - .50 - .05 * np.sin(v * 9)) * R_med(k); ve = np.maximum(ve, sm(.09, .02, cel) * (v > .12) * (v < .72) * .8); ram = np.abs(ruido3(np.stack([rho * 22, v * 34, 0 * v], -1), 1., 44, 2)); ve = np.maximum(ve, sm(.035, .004, ram) * .28 * sm(.1, .3, rho)); c = mix(c, sepia * .75, (ve * .55)[..., None]); c *= (1 + .10 * n3_)[..., None]
	if k == "t":  # olheira: a pintura escurece em volta do ocelo
		dd = np.hypot(X - OCELO[0], Z - OCELO[1]) / OCELO[2]; c = mix(c, cafe * 1.3, (np.exp(-((dd - 1.12) / .17) ** 2) * .9)[..., None]); c = mix(c, creme * 1.1, (np.exp(-((dd - 1.36) / .06) ** 2) * (.6 + .4 * n2))[..., None].clip(0, 1))
	cst = np.maximum(r, .1) * np.radians(an - costa(k, r)); c = mix(c, cafe * 1.4, (sm(.34, .10, cst) * (.55 + .4 * np.sin(rho * 60) ** 2) * (.9 if k == 'a' else .4))[..., None].clip(0, 1))  # nervo da borda da frente
	alfa = np.clip(sd / 1.0 * .5 + .5, 0, 1); borda = np.clip(np.minimum(np.where(dentro, den, 0) / 5.0, 1.), 0, 1); prox = np.clip(1 - rho, 0, 1); des = np.clip(.62 * prox + .38 * borda * 1.0, 0, 1); im = np.concatenate([np.clip(c, 0, 1), alfa[..., None]], -1)
	fora_ = ~dentro  # sangra a cor para fora da borda
	idx = distance_transform_edt(fora_, return_distances=False, return_indices=True); im[..., :3] = im[..., :3][idx[0], idx[1]]; Image.fromarray((im * 255 + .5).astype(np.uint8)).save(os.path.join(TX, "chefe_mariposa_%s.webp" % k), quality=88, method=4)
	dado = np.stack([ve, des, np.clip(tinta * .7 + som * .3, 0, 1)], -1)[::2, ::2]; Image.fromarray((np.clip(dado, 0, 1) * 255 + .5).astype(np.uint8)).save(os.path.join(TX, "chefe_mariposa_%sd.webp" % k), quality=90, method=4); print("  asa", k, im.shape)
def R_med(k): return float(np.mean(ASA[k]["R"][1]))
if __name__ == "__main__": pinta("a", 2048); pinta("t", 1600)
