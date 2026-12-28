"""Prévia do céu e do mar de nuvens da Copa em Python (mesmas contas dos shaders copa_ceu e copa_nuvens), para afinar luz sem abrir o Godot.
Uso: python3 copa_ve.py saida.png x y z  dx dy dz  fov sol [mae] """
import sys, math
import numpy as np
from numba import njit, prange
from PIL import Image
from bc_base import *
abre('copa'); TER = mata_geo.ALT
def mips(a):
    L = [a.astype(f4)]
    while L[-1].shape[0] > 1: b = L[-1]; L.append((b[::2, ::2] + b[1::2, ::2] + b[::2, 1::2] + b[1::2, 1::2]) / 4)
    n = a.shape[0]; o = np.zeros((len(L), n, n), f4)
    for i, b in enumerate(L): o[i, :b.shape[0], :b.shape[1]] = b
    return o
NV = [mips(np.asarray(Image.open(f'{TEX}/copa_nuvem.png'))[..., k] / 255.) for k in range(4)]; SB = np.asarray(Image.open(f'{TEX}/copa_sombra.png')).astype(f4) / 255; LU = np.asarray(Image.open(f'{TEX}/copa_lua.jpg').convert('RGB')).astype(f4)[..., 0] / 255; LU = np.where(LU <= .04045, LU / 12.92, ((LU + .055) / 1.055) ** 2.4).astype(f4)
@njit(fastmath=True)
def tx(M, u, v, l):
    l = min(max(l, 0.), 9.); i = int(l); s = 0.
    for k in range(2):
        q = i + k; n = 1024 >> q; w = (1 - (l - i)) if k == 0 else (l - i)
        if w <= 0: continue
        x = (u - math.floor(u)) * n - .5; y = (v - math.floor(v)) * n - .5; x0 = int(math.floor(x)); y0 = int(math.floor(y)); fx = x - x0; fy = y - y0; a = x0 % n; b = (x0 + 1) % n; c = y0 % n; d = (y0 + 1) % n
        s += w * ((M[q, c, a] * (1 - fx) + M[q, c, b] * fx) * (1 - fy) + (M[q, d, a] * (1 - fx) + M[q, d, b] * fx) * fy)
    return s
@njit(fastmath=True)
def ss1(a, b, x): t = min(max((x - a) / (b - a), 0.), 1.); return t * t * (3 - 2 * t)
@njit(fastmath=True)
def altn(R_, B_, A_, x, z, t, fino):
    l = math.log2(max(t * .0026, .02)); a = tx(R_, x / 310., z / 310., l + 1.72); b = tx(A_, z / 121., -x / 121., l + 3.08); h = -9.8 + 13.0 * a + 5.2 * (b - .45); lo = ss1(210., 460., math.hypot(x, z)); h += lo * (a * a * 34. - 3. + b * 5.)
    if fino > 0: h += (tx(B_, x / 23., z / 23., l + 5.5) - .5) * 1.5 * fino
    return h
@njit(fastmath=True)
def base(d, hor, mei, zen, lua, sold, lc, sc, ro_, le, sol):
    y = d[1]; ml = max(d @ lua, 0.); ms = max(d @ sold, 0.); hl = max(math.hypot(d[0], d[2]), 1e-4); sl = max(math.hypot(sold[0], sold[2]), 1e-4); la = (d[0] * sold[0] + d[2] * sold[2]) / hl / sl * .5 + .5; c = hor + (mei - hor) * ss1(-.02, .26, y); c = c + (zen - c) * ss1(.16, .80, y); c = c + lc * le * (ml ** 4 * .045 + ml ** 24 * .12) * (1 - sol)
    if sol > .001: f = math.exp(-(max(y + .01, 0.) * 3.6) ** 1.3); c = c + (ro_ * f * (.16 + .46 * la * la) + np.array([.42, .30, .55]) * math.exp(-(abs(y - .16) * 6.) ** 2) * (1 - la) * .35 + sc * (ms ** 5 * .34 + ms ** 28 * .8)) * sol
    return c
@njit(parallel=True, fastmath=True)
def pinta(W, H, ro, F, U, S, tf_, R_, G_, B_, A_, SB, LU, TER, cor, sold, lua, luz, sol, le, mae, mr, passos):
    hor, mei, zen, cha, lc, sc, ro_ = cor; out = np.zeros((H, W, 3)); our = np.array([1., .60, .20]) ** 2.2
    for j in prange(H):
        for i in range(W):
            d = F + S * ((i + .5) / W * 2 - 1) * tf_ * W / H + U * (1 - (j + .5) / H * 2) * tf_; d = d / math.sqrt(d @ d); y = d[1]; c = base(d, hor, mei, zen, lua, sold, lc, sc, ro_, le, sol); ml = max(d @ lua, 0.); ms = max(d @ sold, 0.); an = math.acos(min(max(d @ lua, -1.), 1.)); ex = np.array([lua[2], 0., -lua[0]]); ex = ex / math.sqrt(ex @ ex); ey = np.cross(lua, ex); q0 = (d @ ex) / .105; q1 = (d @ ey) / .105; lr = math.hypot(q0, q1)
            if lr < 1.0 and d @ lua > 0: g = LU[int((-q1 * .496 + .5) * 1023), int((-q0 * .496 + .5) * 1023)]; m = (1 - .7 * sol); c = c + (lc * le * (.03 + g * g * 1.15) * (.62 + .38 * math.sqrt(1 - lr * lr)) * (1 - .75 * sol) - c) * m
            c = c + lc * le * math.exp(-max(an - .105, 0.) * 13) * .13 * (1 - sol)
            az = math.atan2(d[0], -d[2]) / 6.28318; h1 = tx(R_, az * 3, .31, 1.); h2 = tx(A_, az * 5, .77, 1.); h3 = tx(A_, az * 9 + .4, y * 3 + .2, 1.); to = .022 + .125 * h1 ** 2.2 + .020 * h2 + .012 * (h3 - .5); m = 1 - ss1(to - .012, to + .006, y); pr = min(max((to - y) / .09, 0.), 1.); hl = max(math.hypot(d[0], d[2]), 1e-4); dl = max((d[0] * lua[0] + d[2] * lua[2]) / hl / math.hypot(lua[0], lua[2]), 0.)
            bo = lc * le * (.10 + .34 * dl ** 5) * (1 - sol) + (sc * (.35 + 2.2 * ms ** 7) + ro_ * .25) * sol; mc = (hor * .92 * .75 + cha * .25) * (.80 + .35 * h3) + bo * math.exp(-pr * 5) * (.45 + .85 * h3); c = c + (mc - c) * m * (.94 - .14 * sol); c = c + (hor * .55 + cha * .45 + bo * .3 - c) * (1 - ss1(-.03, .012, y)) * .75; sr = math.acos(min(max(d @ sold, -1.), 1.)); c = c + sc * sol * ((1 - ss1(.050, .060, sr)) * 9 + math.exp(-sr * 15) * 1.5 + math.exp(-sr * 5) * .3)
            # ilhas: só relevo escuro
            tmax = 1200.; t = .5; cg = np.zeros(3)
            for k in range(220):
                p = ro + d * t; 
                if abs(p[0]) > 270 or abs(p[2]) > 270 or t > 520: break
                h = TER[int(p[2] * 2 + 544), int(p[0] * 2 + 544)]
                if p[1] < h: tmax = t; gx = TER[int(p[2] * 2 + 544), min(int(p[0] * 2 + 546), 1087)] - h; gz_ = TER[min(int(p[2] * 2 + 546), 1087), int(p[0] * 2 + 544)] - h; n = np.array([-gx, 1., -gz_]); n = n / math.sqrt(n @ n); cg = np.array([.010, .022, .018]) * (1 + 3 * max(n @ luz, 0.) * (1 - sol)) + sc * sol * .04 * max(n @ sold, 0.); break
                t += max((p[1] - h) * .6, .25 + t * .006)
            if tmax < 1000: c = cg
            ry = y if abs(y) > 1e-4 else -1e-4; ta = (36. - ro[1]) / ry; tb = (-17. - ro[1]) / ry; t = max(min(ta, tb), 0.); tf = min(min(max(ta, tb), tmax), 1000.)
            if -17 < ro[1] < 36: t = 0.
            if tf <= t: out[j, i] = c; continue
            jit = (52.9829189 * ((i * .06711056 + j * .00583715) % 1)) % 1; ant = t; den_ = False; T = 1.; C = np.zeros(3); ls = np.zeros(3); ao = 1.; tm = 0.
            for k in range(passos):
                p = ro + d * t; h = altn(R_, B_, A_, p[0], p[2], t, 1.); ac = p[1] - h
                if ac > 0 and not den_:
                    ant = t; t += max(ac * 1.15, .35 + t * .010) * (.85 + .3 * jit)
                    if t > tf: break
                    continue
                if not den_:
                    a = ant; b = t
                    for _ in range(4):
                        m = (a + b) / 2; pm = ro + d * m
                        if pm[1] - altn(R_, B_, A_, pm[0], pm[2], m, 1.) > 0: a = m
                        else: b = m
                    t = b; p = ro + d * t; den_ = True; tm = t; e = .9 + t * .01; hx = altn(R_, B_, A_, p[0] + e, p[2], t, .6) - altn(R_, B_, A_, p[0] - e, p[2], t, .6); hz = altn(R_, B_, A_, p[0], p[2] + e, t, .6) - altn(R_, B_, A_, p[0], p[2] - e, t, .6); n = np.array([-hx, 2 * e, -hz]); n = n / math.sqrt(n @ n); s0 = s1_ = s2_ = 0.
                    if max(abs(p[0]), abs(p[2])) < 268: iz = int(p[2] + 272); ix = int(p[0] + 272); s0 = SB[iz, ix, 0]; s1_ = SB[iz, ix, 1]; s2_ = SB[iz, ix, 2]
                    o1 = altn(R_, B_, A_, p[0] + luz[0] * 7, p[2] + luz[2] * 7, t, 0.) - p[1] - luz[1] * 7; o2 = altn(R_, B_, A_, p[0] + luz[0] * 20, p[2] + luz[2] * 20, t, 0.) - p[1] - luz[1] * 20; so = 1 - min(max(max(o1, o2) * .22 + .10, 0.), .85); va = tx(G_, p[0] / 310, p[2] / 310, 2.); ao = ss1(-.30, .16, (p[1] + 9.8) / 13.0 - va) * (1 - .45 * s2_); di = min(max((n @ luz + .35) / 1.35, 0.), 1.); ls = lc * le * di * di * .80 * so * (1 - .8 * s0) * (1 - sol)
                    if sol > .001: hs = math.hypot(sold[0], sold[2]); sx = sold[0] / hs; sz = sold[2] / hs; o1 = altn(R_, B_, A_, p[0] + sx * 9, p[2] + sz * 9, t, 0.) - p[1] - 2.2; o2 = altn(R_, B_, A_, p[0] + sx * 30, p[2] + sz * 30, t, 0.) - p[1] - 6.; so = 1 - min(max(max(o1, o2) * .2 + .1, 0.), .9); ds = min(max((n[0] * sold[0] + n[1] * .30 + n[2] * sold[2] + .25) / 1.25, 0.), 1.); ls = ls + sc * sol * ds * so * (1 - .72 * s1_) * 2.3
                    if mae > 0: dm = math.hypot(p[0], p[2]); x = (dm - mr) / 14; ls = ls + our * mae * (math.exp(-dm / 150) * .85 * (1 - ss1(mr - 40, mr + 4, dm)) + math.exp(-x * x) * .9) * (.45 + .55 * min(max(-(n[0] * p[0] + n[2] * p[2]) / max(dm, 1.) + n[1] * .5, 0.), 1.))
                den = min(max(-ac / (1.1 + t * .006), .05), 1.) * (.30 + .70 * ss1(1.5, 9., t)); ds = .55 + t * .012; a = (1 - math.exp(-den * ds * 1.05)) * ss1(0., 1., (tf - t) / ds + .4); fn = min(max(-ac * .16, 0.), 1.); w = fn * .6 + (1 - ao) * .6; am = (cha + (mei * 1.4 + cha * .25 - cha) * w) * (.16 + .74 * ao); cc = am + ls * (1 - fn * .5) + lc * le * (1 - sol) * math.exp(min(ac * .9, 0.)) * (.04 + .95 * ml ** 7) * .55 + sc * sol * math.exp(min(ac * .8, 0.)) * ms ** 6 * 2.4 + ro_ * sol * .10 * ao
                C = C + T * a * cc; T *= 1 - a; t += ds
                if T < .03 or t > tf: break
            A = 1 - T
            if A > .004: hd = np.array([d[0] / hl, .03, d[2] / hl]); fr = (1 - math.exp(-max(tm - 25, 0.) * .0030)) * .86; ar = base(hd, hor, mei, zen, lua, sold, lc, sc, ro_, le, sol) * .92; cc = C / A; cc = cc + (ar * .7 + cha * .3 - cc) * fr; A *= 1 - ss1(640., 1000., tm); c = c * (1 - A) + cc * A
            out[j, i] = c
    return out
def agx(x):  # aproximação do AgX do Godot
    M = np.array([[.842479, .0784336, .0792237], [.0423282, .878469, .0791661], [.0423757, .0784336, .879142]]); I = np.array([[1.19688, -.0980209, -.0990297], [-.0528969, 1.15190, -.0989612], [-.0529716, -.0980435, 1.15107]]); v = np.maximum(x, 0) @ M.T; v = np.clip((np.log2(np.maximum(v, 1e-10)) + 12.47393) / (4.026069 + 12.47393), 0, 1); a, b = v * v, None; b = a * a; v = 15.5 * b * a - 40.14 * b * v + 31.96 * b - 6.868 * a * v + .4298 * a + .1191 * v - .00232; return np.clip(v @ I.T, 0, 1)
lin = lambda c: np.array([((v + .055) / 1.055) ** 2.4 if v > .04045 else v / 12.92 for v in c])
NOITE = [(.17, .23, .40), (.07, .11, .27), (.02, .035, .13), (.17, .23, .38), (.72, .82, 1.), (1, .5, .25), (.98, .56, .50)]; DIA = [(.90, .60, .46), (.46, .43, .66), (.13, .22, .52), (.42, .36, .54), (.85, .85, 1.), (1., .66, .34), (.98, .50, .44)]
def foto(saida, ro, d, fov, sol, mae=0., mr=460., W=640, H=360, noite=NOITE, dia=DIA, passos=40, expo=None):
    s = sol * sol * (3 - 2 * sol); cor = np.array([lin(a) * (1 - s) + lin(b) * s for a, b in zip(noite, dia)]); alt_ = np.radians(-3 + 10.5 * sol); sd = np.array([.766 * np.cos(alt_), np.sin(alt_), -.643 * np.cos(alt_)]); n = lambda v: np.array(v, float) / np.linalg.norm(v); F = n(d); S = n(np.cross(F, [0, 1, 0])); U = np.cross(S, F); im = pinta(W, H, np.array(ro, float), F, U, S, np.tan(np.radians(fov) / 2), *NV, SB, LU, TER, cor, sd, n([-.28, .36, -.89]), n([-.26, .5, -.82]), s, 2.0 * (1 - s) + .4 * s, mae, mr, passos)
    x = agx(im * (expo or (1.22 * 1.2 * (1 - s) + .96 * s))); l = (x @ [.2126, .7152, .0722])[..., None]; x = l + (x - l) * 1.14; x = (x - .5) * 1.14 + .5; r = Image.fromarray((np.clip(x, 0, 1) * 255).astype(np.uint8)); r.save(saida) if saida else None; return r
if __name__ == '__main__':
    a = sys.argv; v = [float(x) for x in a[2:]]; foto(a[1], v[:3], v[3:6], v[6], v[7], v[8] if len(v) > 8 else 0.)
