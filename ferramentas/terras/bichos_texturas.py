"""Asas novas -> assets/texturas/bicho_asa_libelula.png (metade de cima: anterior; de baixo: posterior) e bicho_asa_leque.png. R nervura, G brilho lento, B sorteio da célula, A recorte."""
import os, sys, numpy as np, imageio.v3 as iio
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")); from criaturas_texturas import nuvem, ss; from scipy.spatial import cKDTree; from scipy.ndimage import gaussian_filter as gf
D = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "assets", "texturas")
def grava(n, a): iio.imwrite(os.path.join(D, n + ".png"), (np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)); print(n, a.shape)
def linha(u, v, pts, w, asp=4.):
    """traço suave por pontos (u, v), afinando"""
    t = np.linspace(0, 1, len(pts)); s = np.linspace(0, 1, 700); x = np.interp(s, t, [p[0] for p in pts]); y = gf(np.interp(s, t, [p[1] for p in pts]), 30, mode="nearest"); dd, k = cKDTree(np.stack([x * asp, y], 1)).query(np.stack([u.ravel() * asp, v.ravel()], 1), distance_upper_bound=.05); ww = w * (1 - .55 * np.append(s, 1)[k]); return ss(1.3, .65, np.where(np.isinf(dd), 9, dd) / ww).reshape(u.shape)
def voronoi(u, v, dens, sem, asp=4., larg=.012):
    """células que miudam para a borda de trás: a densidade sai de uma deformação de v"""
    g = np.random.default_rng(sem); p = g.random((dens, 2)); p[:, 1] = p[:, 1] ** .72; 
    for _ in range(3): # relaxa
        q = np.random.default_rng(sem + 9).random((dens * 40, 2)); q[:, 1] **= .72; _, i = cKDTree(p * [asp, 1]).query(q * [asp, 1]); c = np.bincount(i, minlength=dens); p = np.stack([np.bincount(i, q[:, k], dens) / np.maximum(c, 1) for k in (0, 1)], 1)
    d, i = cKDTree(p * [asp, 1]).query(np.stack([u.ravel() * asp, v.ravel()], 1), k=2); e = (d[:, 1] - d[:, 0]).reshape(u.shape); return ss(larg, larg * .3, e), g.random(dens)[i[:, 0]].reshape(u.shape)
def libelula():
    H_, W = 512, 2048; o = []
    for k in (0, 1):
        v, u = np.mgrid[0:H_, 0:W]; u = (u + .5) / W; v = (v + .5) / H_; no = .52 if k == 0 else .42; ra = .135 + .03 * np.sin(u * 3); cel, cor = voronoi(u, v, 520 if k == 0 else 640, 3 + k); costa = v < ra
        grade_ = ss(.0032, .0014, np.abs((np.mod(u * 34 + .4 * v, 1) - .5) / 34)); ve = np.where(costa, grade_, cel * .62); cor = np.where(costa, np.mod(np.floor(u * 34 + .4 * v) * .618, 1), cor)
        for pts, w in (([(0, .03), (.5, .022), (1, .05)], .022), ([(0, .085), (no, .075), (no + .01, .03)], .013), ([(0, .13), (.3, .15), (.7, .155), (1, .10)], .017), ([(.02, .16), (.25, .25), (.6, .36), (1, .40)], .012), ([(.08, .20), (.3, .40), (.62, .60), (.93, .78)], .012), ([(.02, .24), (.14, .46), (.34, .72), (.62, .97)], .013), ([(.02, .30), (.07, .55), (.17, .80), (.34, .98)], .013), ([(.45, .165), (.62, .25), (1, .24)], .009), ([(.5, .17), (.72, .47), (.98, .60)], .009), ([(no, .02), (no, .15)], .016), ([(.04, .28), (.10, .30), (.13, .44)], .014)): ve = np.maximum(ve, linha(u, v, pts, w))
        bo = np.minimum(np.minimum(v, 1 - v), (1 - u) * 4); ve = np.maximum(ve, ss(.022, .008, bo)); ve = np.maximum(ve, .55 * ss(.07, .02, u)); o.append(np.dstack([ve, np.clip(.5 + .13 * nuvem(H_, W, 4, 3, 41 + k) + .25 * (1 - u), 0, 1), cor, ss(0, .010, bo)]))
    grava("bicho_asa_libelula", np.vstack(o)[::1, ::1])
def leque():
    N = 1024; v, u = np.mgrid[0:N, 0:N]; u = (u + .5) / N; v = (v + .5) / N; ve = np.zeros((N, N)); n = 15
    for i in range(n + 1): c = i / n; ve = np.maximum(ve, ss(.0075, .003, np.abs(v - c) * (.35 + .65 * u)) * (1.0 if i % 2 == 0 else .75))
    for i in range(n): c = (i + .5) / n; ve = np.maximum(ve, ss(.006, .002, np.abs(v - c - .010 * (1 - u)) * (.3 + .7 * u)) * ss(.42, .50, u) * .8)
    col = np.floor(v * n * np.where(u > .46, 2, 1)); de = np.mod(col * .618, 1); m = 15.; tr = np.mod(u * m + de, 1); ve = np.maximum(ve, ss(.10, .035, np.abs(tr - .5) * 1.) * .45); som = np.mod(np.floor(u * m + de) * .37 + col * .713, 1); bo = np.minimum(np.minimum(v, 1 - v) * 2, 1 - u); ve = np.maximum(ve, ss(.014, .005, bo)); grava("bicho_asa_leque", np.dstack([ve, np.clip(.5 + .16 * nuvem(N, N, 4, 3, 77), 0, 1), som, ss(0, .006, bo)]))
if __name__ == "__main__": libelula(); leque()
