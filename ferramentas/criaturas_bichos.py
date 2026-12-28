"""Inimigos comuns -> assets/malhas/heroi_bichos.glb. Um corpo por bicho: a pose sai do shader.
UV = pivô.xy, UV2 = (pivô.z, código + peso): 0 corpo, 1..3 pernas (frente, meio, trás), 4 abdômen, 5 cabeça.
Cor: R tom, G oclusão, B tecido (0 quitina, .25 couro, .5 especial [calor/ferrão], .75 pelo, 1 olho), A curvatura."""
import sys, os, time; sys.path.insert(0, os.path.dirname(__file__)); from criaturas_base import *; from criaturas_heroi import tab
SAI = os.path.join(os.path.dirname(__file__), "..", "assets", "malhas", "heroi_bichos.glb")
def pinta(m, R, G, B, A, piv=(0, 0, 0), cod=0, peso=0.):
    k = len(m.v); u = np.ones(k); m.cor = np.stack([np.clip(R, 0, 1) * u, G * u, B * u, A * u], 1).astype(F); piv = np.asarray(piv, F); m.uv = np.tile(piv[:2], (k, 1)).astype(F); m.uv2 = np.stack([piv[2] * u, cod + np.clip(peso, 0, .98) * u], 1).astype(F); m.tan = None; return m
def corpo(f, lo, hi, h, cor, piv=(0, 0, 0), cod=0, peso=lambda v: 0., ao=.1, cv=1.):
    m = malha(f, lo, hi, h); a = oclusao(f, m, ao); k = np.clip(.5 + curvatura(f, m, h * 1.5) * .5 * cv, 0, 1); R, B = cor(m.v, m.n, k); return pinta(m, R, a, B, k, piv, cod, peso(m.v))
def olhos(c, r, n=26):
    def p(U, W0): t = U * 2.4; a = W0 * 2 * np.pi; return np.stack([np.sin(t) * np.cos(a), np.sin(t) * np.sin(a), -np.cos(t)], -1)
    b = grade(p, n, n + 9, True); b.n = b.v.copy(); o = V(.8, .25, -.55); o /= np.linalg.norm(o); z = -o; x = np.cross(V(0, 1, 0), z); x /= np.linalg.norm(x); y = np.cross(z, x); q = b.v @ np.stack([x, y, z]); m = Malha(q * np.asarray(r, F) + np.asarray(c, F), b.f, q / np.asarray(r, F)); m.n /= np.linalg.norm(m.n, axis=1, keepdims=True); pinta(m, .5, .5 + .5 * suave(2.4, 1.5, np.repeat(np.linspace(0, 2.4, n), n + 9)), 1., .5, (0, 0, 0), 5); return m + m.espelho()
def pernas(defs, r0, esp_=0., h=.012, R=.3, nl=6):
    t = None
    for cod, pts in defs:
        c = curva(pts, 22); L = np.linalg.norm(np.diff(c, axis=0), axis=1).sum()
        def f(P):
            d, u, w = tubo(P, c, np.maximum(np.array([1.1, 1.35, 1.2, .8, .95, .62, .5, .42, .36, .12]) * r0, h * .80)); d = d + r0 * .16 * np.sin(u * 60) * suave(.7, .78, u)
            for i in range(esp_): k = 9 + int(i * 9 / max(esp_, 1)); b = c[k]; tg = c[k + 1] - c[k]; tg /= np.linalg.norm(tg); s = np.cross(tg, [1, 0, 0]) * (1 if i % 2 else -1) + tg * .9; d = smin(d, tubo(P, [b, b + s * r0 * 3.0], [r0 * .6, r0 * .08])[0], r0 * .5)
            return d
        lo, hi = c.min(0) - r0 * 4, c.max(0) + r0 * 4; m = malha(f, lo, hi, h); _, u, _ = tubo(m.v, c, [r0]); k = np.clip(.5 + curvatura(f, m, h * 1.5) * .4, 0, 1); pinta(m, R + .25 * suave(.4, 1, u), .55 + .45 * suave(0, .25, u), .22 * suave(.12, 0, u), k, pts[0], cod, u * .98); m = m + m.espelho(); t = m if t is None else t + m
    return t
def espelha_uv(m): m.uv = m.uv * np.array([-1, 1], F); return m
_esp0 = Malha.espelho
def _esp(s): m = _esp0(s); m.uv = m.uv * np.array([-1, 1], F) if m.uv2 is not None and getattr(s, "pose", True) else m.uv; return m
Malha.espelho = _esp
def asas(defs, copias):
    """defs: [(comp, corda, varrida, raiz)]. uv textura; uv2 = (cópia, lado*(1+índice))"""
    r = None
    for j, (comp, corda, var, z0) in enumerate(defs):
        def p(U, W0): fr = tab(U, [0, .12, .5, .85, 1], np.array([-.08, -.16, -.22, -.05, .22]) * corda); tr = tab(U, [0, .12, .35, .6, .85, 1], np.array([.12, .45, .86, 1, .66, .28]) * corda); return np.stack([U * comp, .05 * corda * np.sin(W0 * 9) * U + .05 * comp * U * U, z0 + fr + (tr - fr) * W0 + var * U * comp], -1)
        b = grade(p, 13, 6)
        for i in range(copias):
            m = Malha(b.v, b.f, b.n, b.uv, b.cor, np.tile([[i / max(copias - 1, 1), 1 + j]], (len(b.v), 1)), b.tan); e = _esp0(m); e.uv2 = e.uv2 * np.array([1, -1], F)
            for x in (m, e): r = x if r is None else r + x
    return r
g2 = lambda x, c, s: np.exp(-((x - c) / s) ** 2)
# ---------- MUTUCA ----------
def mutuca():
    def f(P):
        Q = esp(P); d = elip(Q, (0, .03, -.06), (.185, .175, .20)); d = smin(d, elip(Q, (0, .10, .02), (.13, .10, .16)), .05); d = smin(d, elip(Q, (0, -.02, -.285), (.12, .115, .075)), .04); a = elip(rot(P, 'x', -.12, (0, 0, .1)), (0, -.0, .30), (.165, .105, .27)); s = P[:, 2]; a = a + .007 * np.cos((s - .1) * 62) * suave(.1, .2, s); d = smin(d, a, .045)
        d = smin(d, tubo(P, curva([(0, -.10, -.31), (0, -.20, -.36), (0, -.31, -.385)], 9), [.035, .024, .017, .003])[0], .025); d = smin(d, tubo(Q, curva([(.02, -.09, -.33), (.045, -.16, -.37), (.03, -.22, -.40)], 8), [.02, .018, .004])[0], .012); d = smin(d, tubo(Q, curva([(.025, .06, -.345), (.05, .085, -.40), (.085, .11, -.43)], 8), [.016, .015, .013])[0], .012); return smin(d, tubo(Q, [(.15, .03, .06), (.20, -.0, .10)], [.012, .012])[0], .02)
    def c(v, n, k): s = v[:, 2]; fx = g2(np.mod((s - .1) * 9.87, 1), .5, .16) * suave(.1, .16, s); return .22 + .5 * fx + .2 * g2(np.abs(v[:, 0]), .055, .018) * (v[:, 1] > .1) * (s < .1), np.where((s > -.26) & (s < .08), .24, .0) * suave(.0, .1, v[:, 1])
    m = corpo(f, (-.26, -.36, -.48), (.26, .26, .62), .0165, c); p = np.clip(suave(-.27, -.18, m.v[:, 2]) * suave(.14, .06, m.v[:, 2]) + .12, 0, 1); q = pelos(m, p, 520, .05, .0015, (0, .0, .5), 3); q.cor[:, 2] = .75; q.uv = q.uv * 0
    o = olhos((.082, .012, -.315), (.098, .118, .085)); l = pernas([(1, [(.09, -.10, -.16), (.17, -.12, -.24), (.20, -.26, -.27), (.17, -.36, -.22)]), (2, [(.11, -.12, -.04), (.23, -.13, -.02), (.27, -.30, .02), (.25, -.42, .09)]), (3, [(.10, -.11, .06), (.21, -.11, .15), (.24, -.27, .25), (.21, -.38, .38)])], .017, 2, .0125, .25); return m + o + l + q
# ---------- VESPA ----------
def vespa():
    def f(P):
        Q = esp(P); d = elip(Q, (0, .05, -.40), (.165, .185, .24)); d = smin(d, elip(Q, (0, .10, -.52), (.13, .11, .10)), .05); d = smin(d, elip(Q, (0, .0, -.20), (.10, .11, .11)), .05); d = d + .008 * g2(np.sqrt((P[:, 2] + .33) ** 2 + (P[:, 1] - .2) ** 2 * .3), .06, .012)
        cb = elip(Q, (0, .02, -.70), (.135, .125, .085)); cb = smin(cb, elip(Q, (0, -.07, -.735), (.07, .06, .055)), .035); cb = smin(cb, tubo(Q, curva([(.055, -.10, -.735), (.095, -.165, -.79), (.05, -.20, -.845), (.008, -.185, -.86)], 12), [.034, .028, .018, .003])[0], .012); d = smin(d, cb, .02)
        d = smin(d, tubo(Q, curva([(.035, .10, -.755), (.07, .22, -.83), (.16, .30, -.80), (.27, .30, -.66), (.36, .25, -.52)], 18), [.018, .0155, .0165, .017, .016, .014])[0], .012); return smin(d, tubo(P, curva([(0, .0, -.18), (0, .035, -.06), (0, .0, .06)], 9), [.05, .024, .024, .042])[0], .035)
    def c(v, n, k): z = v[:, 2]; ant = (v[:, 1] > .13) & (z < -.60); fx = np.maximum(g2(z, -.50, .022) * (v[:, 1] > .0), g2(z, -.27, .018) * (v[:, 1] > .0)); fx = np.maximum(fx, suave(-.06, -.09, v[:, 1]) * (z < -.68)); return np.where(ant, .12, .08 + .9 * fx), np.where((z > -.62) & (z < -.22) & ~ant, .12, 0.)
    m = corpo(f, (-.42, -.24, -.92), (.42, .36, .10), .0175, c)
    def ab(U, W0):
        a = W0 * 2 * np.pi; R = tab(U, [0, .06, .2, .42, .65, .85, .95, 1], [.10, .42, .86, 1, .82, .46, .22, .03]); s = np.mod(U * 7, 1); r = R * (1 + .055 * (s ** .7 * (1 - suave(.9, .99, s)) - .5) * (U < .97)); return np.stack([np.sin(a) * .175 * r, np.cos(a) * .165 * r * np.where(np.cos(a) > 0, 1.05, .95) + .06 * np.sin(U * 2.6) - .16 * U * U - .0, .04 + U * .82], -1)
    b = grade(ab, 78, 33, True, 1e-3, 2e-3); U = b.uv[:, 0]; s = np.mod(U * 7, 1); fx = suave(.42, .50, s + .10 * np.cos(b.uv[:, 1] * 4 * np.pi)); pinta(b, .06 + .92 * fx * (U < .9), 1 - .6 * np.exp(-(np.minimum(s, 1 - s) / .07) ** 2), .5 * suave(.88, .97, U), .5, (0, .02, .02), 4, U * .9)
    fer = lambda P: tubo(P, curva([(0, -.05, .82), (0, -.10, .98), (0, -.18, 1.16), (0, -.30, 1.30)], 14), [.034, .024, .021, .015, .002])[0] + .003 * np.cos(np.arctan2(P[:, 0], P[:, 1]) * 4); e = corpo(fer, (-.06, -.36, .74), (.06, .0, 1.36), .009, lambda v, n, k: (.5, .5 + 0 * k), (0, .02, .02), 4, lambda v: .9 + 0 * v[:, 0])
    p = suave(-.62, -.56, m.v[:, 2]) * suave(-.18, -.26, m.v[:, 2]); q = pelos(m, p, 560, .045, .0015, (0, .1, .5), 3); q.cor[:, 2] = .75; q.uv = q.uv * 0; o = olhos((.105, .045, -.715), (.052, .092, .062), 20)
    l = pernas([(1, [(.08, -.10, -.46), (.20, -.13, -.60), (.22, -.32, -.62), (.16, -.44, -.52)]), (2, [(.09, -.12, -.36), (.27, -.14, -.34), (.32, -.42, -.24), (.27, -.64, -.12)]), (3, [(.08, -.10, -.26), (.24, -.08, -.08), (.28, -.42, .12), (.22, -.74, .34)])], .021, 3, .0135, .1); return m + b + e + o + l + q
# ---------- BOMBARDEIRO ----------
def bombardeiro():
    def f(P):
        Q = esp(P); d = elip(Q, (0, .02, -.55), (.60, .36, .34)); d = smin(d, elip(rot(Q, 'z', -.25, (.4, 0, 0)), (.42, -.06, -.52), (.34, .07, .30)), .10); x, y, z = Q[:, 0], Q[:, 1], P[:, 2]; d = d + .03 * np.exp(-(x / .03) ** 2) * (y > 0) + .028 * g2(z, -.68 + 0, .018) * (y > -.1)
        d = smin(d, elip(Q, (0, -.10, -.95), (.30, .22, .22)), .05); d = smin(d, tubo(Q, curva([(.14, -.17, -1.08), (.27, -.21, -1.24), (.19, -.22, -1.40), (.04, -.20, -1.47)], 14), [.085, .075, .05, .006])[0], .04); d = smin(d, tubo(Q, curva([(.20, -.21, -1.27), (.13, -.21, -1.31)], 5), [.03, .006])[0], .03)
        d = smin(d, tubo(Q, curva([(.10, .04, -1.05), (.13, .19, -1.12), (.11, .32, -1.20)], 9), [.07, .05, .008])[0], .06); d = smin(d, tubo(Q, curva([(.22, -.02, -1.08), (.40, .08, -1.22), (.58, .06, -1.16), (.70, -.02, -1.02)], 14), [.034, .031, .036, .046, .036])[0], .02)
        for a, b, r in (((.55, .10, -.60), (.80, .24, -.56), .10), ((.60, .02, -.38), (.88, .10, -.22), .09)): d = smin(d, tubo(Q, [a, b], [r, .006])[0], .06)
        return smin(d, elip(Q, (0, -.22, -.35), (.46, .24, .5)), .08) + .004 * fbm(P, 9, 3)
    m = corpo(f, (-.95, -.52, -1.52), (.95, .46, .16), .036, lambda v, n, k: (.55 + .1 * ruido(v, 4) + .35 * suave(.55, .8, k) - .35 * suave(-1.0, -1.1, v[:, 2]) * (v[:, 1] < .05), .0 + .22 * suave(-.12, -.3, v[:, 1])), ao=.2)
    def el(P):
        Q = esp(P); x, y, z = Q[:, 0], Q[:, 1], P[:, 2]; o = elip(Q, (0, -.06, .32), (.72, .60, .80)); i = elip(Q, (0, -.08, .33), (.655, .535, .735)); d = smax(o, -i, .02); d = smax(d, -(y + .12 + .10 * z), .03); d = smax(d, .014 + .10 * np.clip(z - .45, 0, 1) - x, .02)
        for k in range(4): a = np.arctan2(x, y + .08); d = d + .016 * np.exp(-((a - (.35 + k * .36)) / .022) ** 2)
        for k in range(3):
            for j in range(3): a = .52 + k * .36; zz = .05 + j * .25 + .1 * (k % 2); e = V(np.sin(a) * .70, np.cos(a) * .58 - .06, 0) * np.sqrt(max(0, 1 - ((zz - .32) / .80) ** 2)); e[2] = zz; dn = e * V(1.9, 2.8, 0); dn[2] = .5; dn /= np.linalg.norm(dn); d = smin(d, tubo(Q, [e - dn * .03, e + dn * .085], [.055, .010])[0], .035)
        return d
    b = corpo(el, (-.78, -.40, -.52), (.78, .66, 1.16), .036, lambda v, n, k: (.62 + .1 * ruido(v, 4) + .3 * suave(.55, .8, k), np.where((n * (v - V(0, -.08, .33))).sum(-1) < 0, .3, 0.)), ao=.12)
    def ve(U, W0): a = W0 * 2 * np.pi; R = tab(U, [0, .1, .4, .75, .93, 1], [.62, .85, 1, .78, .42, .03]); s = np.mod(U * 6, 1); r = R * (1 + .07 * (s ** .7 * (1 - suave(.9, .99, s)) - .5) * (U < .96)); return np.stack([np.sin(a) * .60 * r, np.cos(a) * .44 * r - .14, -.20 + U * 1.40], -1)
    v = grade(ve, 72, 41, True, 1e-3, 2e-3); U = v.uv[:, 0]; s = np.mod(U * 6, 1); pinta(v, .35, 1 - .7 * np.exp(-(np.minimum(s, 1 - s) / .08) ** 2), .5, .5, (0, -.1, .0), 4, U * .9); o = olhos((.235, -.02, -1.03), (.085, .085, .075), 16)
    l = pernas([(1, [(.30, -.30, -.70), (.62, -.30, -.92), (.74, -.60, -1.02), (.62, -.86, -1.06)]), (2, [(.36, -.34, -.42), (.80, -.32, -.42), (.98, -.66, -.36), (.92, -.96, -.26)]), (3, [(.32, -.34, -.12), (.74, -.32, .10), (.90, -.64, .34), (.80, -.92, .60)])], .062, 5, .032, .5); return m + b + v + o + l
# ---------- BRUXA ----------
def bruxa():
    def f(P):
        Q = esp(P); d = elip(Q, (0, .05, -.30), (.23, .22, .29)); d = smin(d, elip(Q, (0, .02, -.63), (.155, .145, .12)), .05); a = elip(rot(P, 'x', -.10, (0, 0, 0)), (0, -.03, .30), (.19, .17, .52)) + .012 * np.cos(P[:, 2] * 46) * suave(0, .2, P[:, 2]); d = smin(d, a, .08); t = curva([(0, -.10, -.70), (0, -.19, -.78), (0, -.28, -.76), (0, -.29, -.69), (0, -.23, -.68), (0, -.22, -.73)], 20); return smin(d, tubo(P, t, [.022, .018, .014, .010])[0], .015)
    m = corpo(f, (-.30, -.36, -.92), (.30, .32, .86), .028, lambda v, n, k: (.35 + .3 * g2(np.mod(v[:, 2] * 7.3, 1), .5, .2) * (v[:, 2] > .05) + .25 * suave(-.5, -.42, v[:, 2]) * (v[:, 2] < -.05), .3 + 0 * k)); q = pelos(m, np.where(m.v[:, 2] > .1, .45, 1.) * (m.v[:, 1] > -.19 + 0 * m.v[:, 2]), 2300, .15, .0055, (0, -.05, 1.0), 3, ruidoso=.42); q.cor[:, 2] = .75; q.uv = q.uv * 0
    def ant(P):
        c = curva([(.06, .10, -.70), (.16, .24, -.86), (.36, .36, -.95), (.58, .40, -.88)], 24); return tubo(P, c, [.017, .015, .0125, .0115])[0]
    a = corpo(ant, (0, .05, -1.0), (.62, .45, -.62), .014, lambda v, n, k: (.7, 0 * k)); c = curva([(.06, .10, -.70), (.16, .24, -.86), (.36, .36, -.95), (.58, .40, -.88)], 34); fl = None
    for i in range(3, 33):
        tg = c[min(i + 1, 33)] - c[i - 1]; tg /= np.linalg.norm(tg); L = .16 * np.sin((i - 2) / 31 * np.pi) ** .6 + .015
        for s in (1, -1): dr = np.cross(tg, V(.3, .2, 1.)); dr = dr / np.linalg.norm(dr) * s + tg * .55; dr /= np.linalg.norm(dr); w = np.cross(dr, tg) * .0; x = tg * .0042; y = np.cross(tg, dr) * .0042; b, e = c[i], c[i] + dr * L; vs = np.array([b + x, b + y, b - x, b - y, e], F); ns = np.array([x, y, -x, -y, dr * .004], F) / .0042; tt = np.array([[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]]); z = Malha(vs, tt, ns); pinta(z, .8, 1, 0., .5, (0, 0, 0), 5); fl = z if fl is None else fl + z
    a = a + fl; a = a + a.espelho(); o = olhos((.115, .045, -.675), (.072, .078, .07), 18); l = pernas([(1, [(.10, -.12, -.46), (.18, -.22, -.56), (.15, -.38, -.52), (.12, -.44, -.42)]), (2, [(.11, -.14, -.30), (.23, -.26, -.26), (.20, -.46, -.12), (.15, -.54, .02)]), (3, [(.10, -.13, -.14), (.22, -.24, .04), (.18, -.40, .26), (.13, -.44, .46)])], .024, 2, .013, .4); return m + a + o + l + q
def asas_bruxa():
    """uv textura (metade esquerda anterior, direita posterior). uv2 = (distância à raiz 0..1, lado)"""
    r = None
    for j in (0, 1):
        def p(U, W0):
            if j == 0: fr = tab(U, [0, .3, .7, .93, 1], [-.42, -.72, -.98, -.96, -.80]); tr = tab(U, [0, .25, .55, .85, 1], [.02, .30, .36, .16, -.36]); x = U * 2.15
            else: fr = tab(U, [0, .3, .7, 1], [-.12, .0, .16, .52]); tr = tab(U, [0, .25, .55, .82, 1], [.42, 1.02, 1.38, 1.30, .92]); x = U * 1.62
            o = .035 * np.sin(W0 * np.pi * 9) * (U > .98); return np.stack([.09 + x + o, (.06 if j == 0 else .02) + .10 * np.sin(U * 2.6) - .05 * W0 + .012 * np.sin(W0 * 26) * U, fr + (tr - fr) * W0 - .05], -1)
        m = grade(p, 30, 24); U = m.uv[:, 0].copy(); m.uv = np.stack([(U + j) * .5 * .998 + .001 * 0, m.uv[:, 1]], 1).astype(F); m.uv2 = np.stack([(m.v[:, 0]) / 2.2, 1 + 0 * U + j], 1).astype(F); e = _esp0(m); e.uv2 = e.uv2 * np.array([1, -1], F); r = (m + e) if r is None else r + m + e
    return r
def coroa():
    def f(P):
        a = np.arctan2(P[:, 0], P[:, 2]); r = np.sqrt(P[:, 0] ** 2 + P[:, 2] ** 2); d = np.sqrt((r - .5 - .02 * np.sin(a * 5)) ** 2 + (P[:, 1] - .03 * np.sin(a * 3 + 1)) ** 2) - .042 - .010 * np.sin(a * 9 + P[:, 1] * 30)
        for i in range(9): t = i / 9 * 6.28318; L = .52 if i % 3 == 0 else .30; e = V(np.sin(t), 0, np.cos(t)); d = smin(d, tubo(P, curva([e * .5, e * (.5 + L * .28) + V(0, L * .5, 0), e * (.5 + L * .22) + V(0, L, 0)], 8), [.050, .034, .004])[0], .035)
        return d
    return corpo(f, (-.72, -.12, -.72), (.72, .58, .72), .030, lambda v, n, k: (.9, .5 * suave(.12, .5, v[:, 1])))
if __name__ == "__main__":
    M = {}; t = time.time()
    for n, fn in (("mutuca", mutuca), ("vespa", vespa), ("bombardeiro", bombardeiro), ("bruxa", bruxa), ("coroa", coroa)): M[n] = fn(); print(n, round(time.time() - t, 1))
    M["mutuca_asas"] = asas([(.66, .25, .55, .06)], 6); M["vespa_asas"] = asas([(1.02, .25, .42, -.36), (.68, .18, .62, -.22)], 6); M["bombardeiro_asas"] = asas([(1.55, .52, .22, -.12)], 6); M["bruxa_asas"] = asas_bruxa(); glb(SAI, M)
