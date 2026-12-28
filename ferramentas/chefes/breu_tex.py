"""Texturas do Breu, ladrilhadas nos dois sentidos. Uso: python3 breu_tex.py   (grava em assets/texturas/)
chefe_breu_rel.webp: R,G = inclinação do relevo (granulação de tubérculos), B = altura (0 vão .. 1 topo do grão), A = distância às veias (0 em cima da veia)
chefe_breu_velho.webp: R = manchas largas, G = riscos e arranhões, B = ruído miúdo, A = trincas finas (0 em cima da trinca)"""
import os, numpy as np, cv2
from scipy.spatial import cKDTree
from malha import sm, mix
A = os.path.dirname(os.path.abspath(__file__)); SAI = os.path.join(A, "../../assets/texturas"); rng = np.random.default_rng(5)
def fbm(n, base, oit, g=.55):
	"""ruído periódico"""
	o = np.zeros((n, n)); a = 1; t = 0
	for k in range(oit):
		m = base * 2 ** k; q = rng.standard_normal((m, m)); q = np.pad(q, 3, mode="wrap"); s = n // m; z = cv2.resize(q, ((m + 6) * s, (m + 6) * s), interpolation=cv2.INTER_CUBIC)[3 * s:3 * s + n, 3 * s:3 * s + n]; o += z * a; t += a * a; a *= g
	return o / t ** .5
def grid(n): y, x = np.mgrid[0:n, 0:n].astype(float); return np.stack([x.ravel(), y.ravel()], 1)
def viz(P, C, n, k): return cKDTree(C % n, boxsize=n).query(P % n, k, workers=2)
def poisson(n, r, tenta):
	"""sementes afastadas de pelo menos r, com volta nas bordas"""
	p = rng.random((tenta, 2)) * n; t = cKDTree(p, boxsize=n); ok = np.ones(tenta, bool)
	for i, l in enumerate(t.query_ball_point(p, r)):
		if ok[i]:
			for j in l:
				if j > i: ok[j] = False
	return p[ok]
n = 1024; P = grid(n)
# ---------- granulação: três tamanhos de grão, cada um com o seu contorno torto
torto = np.stack([fbm(n, 32, 3).ravel(), fbm(n, 32, 3).ravel()], 1); alt = np.zeros(n * n); forma = np.zeros(n * n)
for r, esp, fica, h in ((21, 40, .55, 1.0), (11.5, 21, .75, .62), (5.6, 10.5, .85, .34)):
	C = poisson(n, esp, int(n * n / esp ** 2 * 3.5)); C = C[rng.random(len(C)) < fica]; R = r * rng.uniform(.62, 1.15, len(C)); d, i = viz(P + torto * r * .20, C, n, 2); u = d / R[i]; dom = np.where(u < 1, np.sqrt(np.maximum(1 - u ** 2, 0)), 0).max(1) * h * mix(.7, 1, (R[i[:, 0]] / r).clip(0, 1)); vale = np.exp(-((u[:, 0] - 1.12) / .16) ** 2) * .10 * h; livre = sm(.30, .06, alt); alt = np.maximum(alt, dom * np.where(r > 20, 1, livre)) - vale * livre; forma = np.maximum(forma, dom)
alt = alt.reshape(n, n); f1 = fbm(n, 64, 3); f2 = fbm(n, 8, 4); alt = alt + .045 * f1 + .06 * f2; alt = cv2.GaussianBlur(np.pad(alt, 8, mode="wrap"), (0, 0), 1.1)[8:-8, 8:-8]
gx = (np.roll(alt, -1, 1) - np.roll(alt, 1, 1)) / 2; gy = (np.roll(alt, -1, 0) - np.roll(alt, 1, 0)) / 2; F = 5.0
# ---------- veias: bordas de células tortas, galhos finos dentro das grossas
def bordas(cel, forca, sem):
	w = np.stack([fbm(n, 8, 4).ravel(), fbm(n, 8, 4).ravel()], 1) * forca; C = poisson(n, cel, int(n * n / cel ** 2 * 4)); d, _ = viz(P + w, C, n, 2); return (d[:, 1] - d[:, 0]).reshape(n, n)
v1 = bordas(150, 16, 1); v2 = bordas(52, 7, 2); veia = np.minimum(v1 / 42, .22 + v2 / 30 + .5 * sm(10, 60, v1)); b = np.clip((alt + .12) / 1.15, 0, 1)
im = np.stack([np.clip(.5 + gx * F, 0, 1), np.clip(.5 + gy * F, 0, 1), b, np.clip(veia, 0, 1)], -1); cv2.imwrite(os.path.join(SAI, "chefe_breu_rel.webp"), (im[..., [2, 1, 0, 3]] * 255 + .5).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, 101])
# ---------- tempo: manchas, riscos, trincas
n = 512; P = grid(n); man = fbm(n, 4, 5); man = np.clip(.5 + man * .26, 0, 1); ris = np.zeros((n * 3, n * 3), np.float32)
for _ in range(230):
	c = rng.random(2) * n; a = rng.normal(.6, .5) + (np.pi / 2 if rng.random() < .25 else 0); L = rng.uniform(14, 150) * rng.random(); k = rng.normal(0, .006); t = np.linspace(-.5, .5, 24); q = np.stack([c[0] + np.cos(a + k * t * L) * t * L, c[1] + np.sin(a + k * t * L) * t * L], 1); f = float(rng.uniform(.25, 1))
	for dx in range(3):
		for dy in range(3): cv2.polylines(ris, [np.round((q + (dx * n, dy * n)) * 16).astype(np.int32)], False, f, int(rng.random() < .12) + 1, cv2.LINE_AA, 4)
ris = ris[n:2 * n, n:2 * n] * np.clip(.4 + fbm(n, 16, 2) * .5, 0, 1); tr = np.minimum(bordas(64, 9, 3) / 16, .25 + bordas(23, 4, 4) / 9); mi = np.clip(.5 + fbm(n, 64, 3) * .22, 0, 1)
im = np.stack([man, np.clip(ris, 0, 1), mi, np.clip(tr, 0, 1)], -1); cv2.imwrite(os.path.join(SAI, "chefe_breu_velho.webp"), (im[..., [2, 1, 0, 3]] * 255 + .5).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, 101])
for x in ("chefe_breu_rel.webp", "chefe_breu_velho.webp"): print(x, os.path.getsize(os.path.join(SAI, x)) // 1000, "kB")
