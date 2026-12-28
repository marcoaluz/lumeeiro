"""Texturas próprias da Copa (assets/texturas/copa_*): folhas grandes, mar de nuvens, lua e Via Láctea. Tudo original, por código.
Uso: python3 copa_texturas.py [nomes...]"""
import os, sys
import numpy as np
from PIL import Image
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from mata_ruido import *
from mata_folhas import hexa, n01, nz, sangra
import mata_texturas as T
SAI = T.SAI; f4 = np.float32
def im(a): return Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8))


def folha(W, H, k):
    """Folha larga e lustrosa (base em cima). k: 0 figueira, 1 magnólia estreita, 2 calateia listrada, 3 folha nova avermelhada."""
    x, s = np.meshgrid(np.linspace(-1, 1, W, dtype=f4), np.linspace(0, 1, H, dtype=f4)); x = x + .03 * np.sin(s * 3 + k) * s; xa = np.abs(x); a, b = [(.62, .95), (.75, .85), (.50, .80), (.70, 1.15)][k]; q = np.clip((s - .035) / .95, 0, 1); w = q ** a * (1 - q) ** b; w = w / w.max() * [.94, .74, .90, .82][k]; w = w * (1 + .018 * np.sin(q * [26, 18, 34, 22][k]) * ss(.05, .3, q)); t = xa / np.maximum(w, 1e-3)
    N = [10, 15, 22, 11][k]; inc = [.42, .34, .55, .46][k]; f = (s - inc * xa + .16 * xa * xa) * N + (x > 0) * .4 + nz(W, H, 2, 1, 8, 800 + k) * .04; d = np.abs(f - np.round(f)); mid = np.exp(-(xa / (.026 * (1.25 - s))) ** 2); sec = np.exp(-(d / [.055, .05, .06, .055][k]) ** 2) * ss(1.02, .82, t); b1, _, _, _, _ = worley((x * .5 + .5) * .5 + nz(W, H, 1.6, 2, 30, 810 + k) * .004, s, 40, 80, 820 + k, .95); ter = np.exp(-(b1 / .09) ** 2)
    pal = [('123a22', '2f6a34', '9cc07a'), ('0f3326', '2a5f3c', '8fb488'), ('143f2a', '3f7a44', 'a8c890'), ('3a2a20', '6a5a34', 'c89a6a')][k]; m = n01(nz(W, H, 1.7, 1, 50, 830 + k)); C = mistura(hexa(pal[0]), hexa(pal[1]), m * .7 + .25 * (1 - t.clip(0, 1)))
    if k == 2: C = mistura(C, hexa('a4c49a'), ss(.60, .92, np.cos(f * 6.2832) * .5 + .5) * ss(.95, .5, t) * .55)
    C = mistura(C, hexa(pal[2]), np.maximum(mid * .85, sec * .42)); C *= (1 - .12 * ter)[..., None]; bo = ss(.93, 1., t); C = mistura(C, hexa(pal[2]) * .8, bo * .35); velho = ss(1.7, 2.4, nz(W, H, 1.5, 4, 40, 840 + k)); C = mistura(C, hexa('6a4a20'), velho * .8); furo = nz(W, H, 1.7, 2, 30, 850 + k) > [2.75, 9, 2.9, 2.6][k]
    A = ((t < 1) & ~furo).astype(f4); A = np.maximum(A, (xa < .024) & (s < .10)); C = mistura(C, hexa('7a8a4a'), (xa < .03) * ss(.06, .03, s)); h = .17 * mid + .10 * sec - .09 * np.cos(f * 6.2832) * .5 + .025 * ter + .02 * nz(W, H, 1.6, 3, 60, 860 + k); return sangra(C, A), A, h.astype(f4), np.clip(.85 - .55 * mid - .40 * sec - .14 * ter, 0, 1)


def folhas():
    C, A, h, t = [np.concatenate(z, 1) for z in zip(*[folha(512, 1024, k) for k in range(4)])]; nx, ny = relevo(h, 46); Image.fromarray(np.dstack([(np.clip(C, 0, 1) * 255).astype(np.uint8), (np.clip(A, 0, 1) * 255).astype(np.uint8)])).save(f'{SAI}/copa_folhas_cor.webp', quality=90, alpha_quality=95, method=4, exact=True); im(np.dstack([nx, ny, t])).save(f'{SAI}/copa_folhas_rel.jpg', quality=90, subsampling=0)


def nuvem(N=1024):
    """Mar de nuvens sem costura: R = altura em bolhas (cúmulos), G = altura borrada (sombra dos vales), B = fiapos, A = segunda camada de bolhas, menor."""
    x, y = grade(N); wx, wy = fbm(N, 1.9, 1, 14, seed=901) * .016, fbm(N, 1.9, 1, 14, seed=902) * .016
    def bolha(n, s, jit=1.): _, f1, _, _, _ = worley(x + wx, y + wy, n, n, s, jit, 2); return np.sqrt(np.clip(1 - (f1 / .86) ** 2, 0, 1))
    grande = n01(fbm(N, 2.2, 1, 9, seed=903), .5, 99.5); b = bolha(7, 904) * .50 + bolha(15, 905) * .27 + bolha(31, 906) * .14 + bolha(63, 907) * .07 + bolha(120, 912) * .03; h = grande * .42 + b * (.30 + .60 * grande); h = n01(borra(h, 1.2), .2, 99.8); b2 = n01(borra(bolha(13, 908) * .5 + bolha(27, 909) * .3 + bolha(56, 910) * .16 + bolha(110, 913) * .06 + .35 * n01(fbm(N, 2., 2, 12, seed=914)), 1.), .2, 99.8); fi = n01(fbm(N, 1.35, 3, 300, seed=911), .5, 99.5)
    im(np.dstack([h, borra(h, 34), fi, b2])).save(f'{SAI}/copa_nuvem.png')


def lua(N=1024):
    """Rosto da lua: mares, crateras com raios. Cinza, a cor vem da luz."""
    x, y = np.meshgrid(np.linspace(-1, 1, N, dtype=f4), np.linspace(-1, 1, N, dtype=f4)); r = np.hypot(x, y); z = np.sqrt(np.clip(1 - r * r, 0, 1)); g = rng(950); alb = .80 + .035 * fbm(N, 1.8, 3, 200, seed=951); mares = fbm(N, 2.1, 1, 6, seed=952) * .34 + .9 * np.exp(-((x + .28) ** 2 + (y + .22) ** 2) / .10) + .8 * np.exp(-((x - .22) ** 2 / .05 + (y + .30) ** 2 / .06)) + .5 * np.exp(-((x + .45) ** 2 + (y - .15) ** 2) / .07) - .25; alb = alb - .30 * ss(.10, .85, mares + fbm(N, 1.7, 5, 90, seed=953) * .10); h = np.zeros((N, N), f4)
    for n, lo, hi in ((7, .045, .09), (34, .016, .045), (700, .003, .012)):
        for _ in range(n):
            a = g.uniform(0, 6.2832); q = np.sqrt(g.random()) * .97; cx, cy = q * np.cos(a), q * np.sin(a); R = lo * (hi / lo) ** g.random(); f = max(.25, np.sqrt(max(1 - q * q, 0))); X0, X1 = int((cx - 2 * R + 1) / 2 * N), int((cx + 2 * R + 1) / 2 * N) + 1; Y0, Y1 = int((cy - 2 * R + 1) / 2 * N), int((cy + 2 * R + 1) / 2 * N) + 1; S = (slice(max(Y0, 0), min(Y1, N)), slice(max(X0, 0), min(X1, N))); dx, dy = x[S] - cx, y[S] - cy; u = (dx * np.cos(a) + dy * np.sin(a)) / f; v = -dx * np.sin(a) + dy * np.cos(a); d = np.hypot(u, v) / R; h[S] += R * 3 * (np.exp(-((d - 1) / .16) ** 2) * .55 - .6 * ss(1.0, .55, d) + (.35 * np.exp(-(d / .18) ** 2) if R > .03 else 0)); alb[S] += .02 * np.exp(-((d - 1) / .22) ** 2) - .03 * ss(.95, .7, d)
    for cx, cy, R, L in ((-.12, .62, .050, .9), (-.38, -.05, .034, .45), (.52, .10, .026, .35)):
        dx, dy = x - cx, y - cy; d = np.hypot(dx, dy); a = np.arctan2(dy, dx); raio = n01(sum(np.cos(a * k_ + g.uniform(0, 7)) * g.uniform(.4, 1) for k_ in (5, 9, 14, 23, 37)), 40, 99) ** 1.5; alb += .20 * raio * np.exp(-d / (L * .45)) * ss(R * .8, R * 1.6, d) + .16 * np.exp(-(d / (R * 1.4)) ** 2)
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * N / 4; gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * N / 4; luz = 1 + .22 * np.clip(-gx * .7 - gy * .5, -1.2, 1.2) * .35; c = np.clip(alb * luz * (.72 + .28 * z ** .6), 0, 1.2); im(np.where(r < 1.02, c, c.mean() * .7)).convert('L').save(f'{SAI}/copa_lua.jpg', quality=92)


def lactea(W=1024, H=512):
    """Faixa da Via Láctea em coordenada galáctica: u = longitude (dá a volta), v = latitude (-45 a 45 graus). RGB = cor da poeira de estrelas."""
    N = 1024; b = np.linspace(-1, 1, H, dtype=f4)[:, None]; l = np.linspace(0, 1, W, endpoint=False, dtype=f4)[None]; n1 = fbm(N, 1.7, 1, 40, seed=961)[:H]; n2 = fbm(N, 1.4, 4, 300, seed=962)[:H]; n3 = fbm(N, 1.9, 1, 20, 1., 2.2, seed=963)[:H]; bojo = .45 * np.exp(-((l - .5) / .16) ** 2); larg = .15 + .12 * bojo + .03 * n1; faixa = np.exp(-(np.abs(b + .03 * n3) / larg) ** 1.6); fenda = ss(.0, 1.1, n3 * .8 + n1 * .5 + n2 * .25 + 1.3 * np.exp(-((b + .035 * n3 - .02) / .060) ** 2) - .55) * np.exp(-(b / .22) ** 2); br = faixa * (.55 + .30 * n01(n1) + .22 * n01(n2) + .75 * bojo) * (1 - .80 * fenda); borda = ss(1., .72, np.abs(b)); br = br * borda; c1, c2, c3 = hexa('9fb4e8'), hexa('f0d8b8'), hexa('b07a9a'); C = mistura(np.broadcast_to(c1, (H, W, 3)), np.broadcast_to(c2, (H, W, 3)), np.clip(bojo * 1.1 * np.exp(-(b / .3) ** 2) + .15, 0, 1) * np.ones((H, W), f4)); C = mistura(C, np.broadcast_to(c3, (H, W, 3)), ss(.9, 2., nz(N, N, 1.6, 4, 40, 964)[:H, :W]) * .5)
    im(C * br[..., None] * .85).save(f'{SAI}/copa_lactea.jpg', quality=93, subsampling=0)


TODAS = dict(folhas=folhas, nuvem=nuvem, lua=lua, lactea=lactea)
if __name__ == '__main__':
    import time
    for n in (sys.argv[1:] or TODAS): t = time.time(); TODAS[n](); print(n, round(time.time() - t, 1), 's', flush=True)
