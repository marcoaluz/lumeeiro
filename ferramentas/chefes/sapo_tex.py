"""Pele do Sapo-Boi: ladrilho 1024 (4 x 4 unidades). RG = inclinação do relevo, B = altura, A = tom por grão. Uso: python3 sapo_tex.py saida.webp"""
import sys, numpy as np, cv2
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter
n = 1024; rng = np.random.default_rng(5); y, x = np.mgrid[0:n, 0:n] / n; P = np.c_[x.ravel(), y.ravel()]
def poisson(m, r):
	S = rng.random((m, 2)); t = cKDTree(S, boxsize=1); ok = np.ones(m, bool)
	for i, l in enumerate(t.query_ball_point(S, r)):
		if ok[i]:
			for j in l:
				if j > i: ok[j] = False
	return S[ok]
def borra(a, s): return gaussian_filter(a, s, mode="wrap")
sm = lambda a, b, v: (lambda t: t * t * (3 - 2 * t))(np.clip((v - a) / (b - a), 0, 1))
H = np.zeros(n * n); A = np.zeros(n * n)
for m, r, amp in ((260, .034, 1.0), (2600, .0125, .42), (16000, .0052, .16)):  # três tamanhos de grão
	S = poisson(m, r * 1.35); R = r * rng.uniform(.55, 1.15, len(S)); T = rng.random(len(S)); d, i = cKDTree(S, boxsize=1).query(P, k=2); u = d[:, 0] / R[i[:, 0]]; h = np.sqrt(np.clip(1 - u ** 2, 0, 1)) ** .8 * (R[i[:, 0]] / r); H = np.maximum(H + h * amp * .35, h * amp); A += T[i[:, 0]] * amp * (u < 1.1)
	if r < .01: H -= .10 * sm(.0016, .0, d[:, 1] - d[:, 0])  # sulcos de couro
H = H.reshape(n, n); ru = borra(rng.standard_normal((n, n)), 22); H += ru / ru.std() * .10; ru = borra(rng.standard_normal((n, n)), 1.3); H += ru / ru.std() * .018; H = borra(H, .8); A = borra(A.reshape(n, n), 1.0)
gx = (np.roll(H, -1, 1) - np.roll(H, 1, 1)) * .5; gy = (np.roll(H, -1, 0) - np.roll(H, 1, 0)) * .5; k = 6.0  # inclinação de verdade = (RG * 2 - 1) / k por texel
im = np.stack([np.clip(gx * k * .5 + .5, 0, 1), np.clip(gy * k * .5 + .5, 0, 1), np.clip((H - np.percentile(H, 1)) / np.ptp(np.percentile(H, [1, 99.7])), 0, 1), np.clip(A / A.max(), 0.02, 1)], -1); print("satura", (np.abs(gx * k) > 1).mean()); cv2.imwrite(sys.argv[1], (im[..., [2, 1, 0, 3]] * 255 + .5).astype(np.uint8), [cv2.IMWRITE_WEBP_QUALITY, 93])
