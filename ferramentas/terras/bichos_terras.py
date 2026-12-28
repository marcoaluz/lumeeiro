"""Inimigos comuns das quatro terras -> construido/bichos_terras.bin (depois: ferramentas/terras/bichos_assar.gd -> assets/malhas/bichos_terras.res).
Uso: python3 ferramentas/terras/bichos_terras.py [nomes]   Frente = -Z, 1 unidade = altura do herói."""
import time; from bichos_base import *
PRETO = cor(.055, .050, .055)
def faixa(x, a, b, s=.02): return suave(a - s, a + s, x) * suave(b + s, b - s, x)
def segmentos(u, n, forca=.05, fim=.97): s = np.mod(u * n, 1); return 1 + forca * (s ** .7 * (1 - suave(.86, .99, s)) - .5) * (u < fim), s
def antena(pts, raio, tinta, piv, aneis=0, n=26, nl=6):
    p, t, a = haste(curva(pts, n), raio, nl, ond=(lambda T, A: 1 + .16 * np.cos(T * aneis * 6.28318)) if aneis else None); return p.pinta(tinta(t), .8, .0, .4).rig(11, piv, t).par()
def rastro(meia, z0, comp):
    """fita de luz atrás do corpo; o comprimento sai do shader (asa2.w)"""
    r = None
    for q in (0, 1):
        ri, U, W0 = superf(lambda U, W0: np.stack([(W0 - .5) * 2 * meia * (q == 0), (W0 - .5) * 2 * meia * (q == 1), z0 + U * comp], -1), 6, 3); k = len(ri.v); ri.uv = np.stack([U, W0], 1).astype(F); ri.uv2 = np.tile(np.array([[0, 4.]], F), (k, 1)); ri.k0 = np.tile(np.array([0, 0, z0, 5.], F), (k, 1)); r = ri if r is None else r + ri
    return r
# ---------- LIBÉLULA: 5 de comprimento, quatro asas de vidro ----------
def libelula():
    lima, agua = cor(.62, .78, .20), cor(.10, .60, .80); esm = cor(.02, .22, .19)
    def f(P):
        Q = esp(P); d = elip(rot(P, 'x', .22), (0, .0, -.10), (.345, .43, .60)); d = smin(d, elip(Q, (.16, .30, -.10), (.13, .13, .42)), .08); d = smin(d, elip(P, (0, .06, -.70), (.20, .20, .13)), .06); d = smin(d, elip(P, (0, .02, .50), (.17, .19, .20)), .10); return d + .016 * g2(P[:, 2] + .35 * P[:, 1], .10, .022) + .016 * g2(P[:, 2] + .35 * P[:, 1], -.30, .022) + .02 * np.exp(-(P[:, 0] / .03) ** 2) * (P[:, 1] > .2)
    def c(v, n, k):
        s = v[:, 2] + .35 * v[:, 1]; lado = suave(.10, .22, np.abs(v[:, 0])) * suave(.42, .30, v[:, 1]); t = np.maximum(faixa(s, -.52, -.38, .02), faixa(s, -.10, .06, .02)) * lado; t = np.maximum(t, faixa(s, .30, .40, .02) * lado); t = np.maximum(t, g2(np.abs(v[:, 0]), .10, .022) * suave(.22, .30, v[:, 1]) * (v[:, 2] < .1)); bo = np.maximum.reduce([g2(s, q, .020) for q in (-.535, -.365, -.115, .075, .285)]) * lado; r = mist(esm, lima, t * (.78 + .22 * fbm(v, 7, 2))); r = mist(r, PRETO, np.maximum(bo * .85, suave(-.22, -.40, v[:, 1]) * .7)); return r, .9 * (1 - t) * (1 - .6 * bo), .24 + .12 * t, 0.
    m = bloco(f, (-.42, -.50, -.86), (.42, .52, .74), .030, c)
    def fc(P): Q = esp(P); d = elip(Q, (0, -.10, -1.10), (.17, .20, .14)); d = smin(d, elip(Q, (0, -.02, -1.17), (.12, .09, .08)), .05); d = smin(d, elip(Q, (0, .02, -.95), (.24, .22, .12)), .06); return smin(d, elip(Q, (.07, -.27, -1.12), (.09, .08, .10)), .03) + .012 * g2(P[:, 1], -.145, .014)
    m = m + bloco(fc, (-.32, -.42, -1.42), (.32, .28, -.78), .024, lambda v, n, k: (mist(mist(cor(.62, .84, .30), cor(.16, .55, .55), suave(.02, .10, v[:, 1])), PRETO, suave(-.22, -.26, v[:, 1])), .25, .28)).rig(5, (0, .02, -.78))
    def io(q, v): return mist(mist(cor(.50, .70, .16), cor(.04, .50, .50), suave(-.55, .10, q[:, 1])), cor(.09, .12, .58), suave(.10, .75, q[:, 1]))
    m = m + olho_composto((.150, .075, -.99), (.265, .305, .265), (.72, .40, -.57), io, 28, 2.45).rig(5, (0, .02, -.78)).par()
    C = 3.42
    def ab(U, W0): a = W0 * 2 * np.pi; r = tab(U, [0, .06, .14, .24, .5, .78, .90, .97, 1], [.150, .195, .150, .098, .118, .132, .150, .105, .02]); k, _ = segmentos(U, 10, .10, .98); r = r * k; return np.stack([np.sin(a) * r * 1.04, np.cos(a) * r * (1 + .10 * np.exp(-(np.angle(np.exp(1j * a)) / .3) ** 2)), .50 + U * C], -1)
    b, U, W0 = superf(ab, 150, 21, True); s = np.mod(U * 10, 1); i = np.floor(U * 10); alto = np.cos(W0 * 6.28318); lat = np.abs(np.sin(W0 * 6.28318)); r = mist(cor(.02, .30, .24), cor(.03, .24, .44), suave(.2, .9, U)); man = suave(.30, .16, np.hypot((s - .42) * 1.1, (lat - .72) * .95)) * (i > 0); r = mist(r, agua, man); faz = faixa(U, .70, .895, .006); r = mist(r, cor(.16, .74, .92), faz * suave(.90, .80, s) * .92); r = mist(r, PRETO, suave(.88, .95, s) * .95); r = mist(r, cor(.60, .80, .25), suave(-.62, -.86, alto) * (U < .28) * .8)
    b.pinta(r, 1 - .55 * np.exp(-(np.minimum(s, 1 - s) / .05) ** 2), .85 * (1 - man * .7) * (1 - .7 * faz), .24, 0, .15 * np.maximum(man * .6, faz)); m = m + b.rig(6, (0, .02, .50), U, (0, 0, C))
    gr, t, a = haste(curva([(.045, .03, 3.88), (.10, .05, 4.05), (.085, .02, 4.24)], 12), [.030, .036, .030, .006], 6); m = m + gr.pinta(PRETO, 1, .4, .3).rig(6, (0, .02, .50), 1., (0, 0, C)).par()
    pn = lambda v, n, t, a: (mist(cor(.05, .06, .05), cor(.16, .30, .10), g2(t, .12, .1)), .3)
    for cod, q in ((1, [(.15, -.34, -.46), (.30, -.62, -.72), (.36, -.72, -.86), (.27, -.88, -1.04), (.17, -1.04, -1.14)]), (2, [(.17, -.38, -.22), (.36, -.70, -.34), (.42, -.80, -.42), (.32, -1.05, -.62), (.20, -1.22, -.74)]), (3, [(.17, -.36, .04), (.38, -.70, .10), (.44, -.82, .10), (.34, -1.14, -.10), (.20, -1.36, -.26)])): m = m + perna(cod, q, .46, [.055, .048, .040, .036, .030, .026, .022, .012], pn, 22, 7, espinhos=10, comp_e=.10).par()
    fr = [(0, -.05), (.10, -.075), (.45, -.09), (.62, -.10), (.88, -.06), (1, .10)]; t1 = [(0, .06), (.08, .13), (.30, .27), (.62, .36), (.85, .33), (.96, .22), (1, .12)]; t2 = [(0, .10), (.07, .36), (.22, .56), (.45, .55), (.75, .43), (.94, .26), (1, .12)]
    w = asa(2.85, fr, t1, (.17, .34, -.30), 0, 3, -.10, .02, 24, 8, .06, uvy=(.0, .498)) + asa(2.66, fr, t2, (.17, .33, .10), 1, 3, .06, .02, 24, 9, .06, uvy=(.502, 1)); h = pelame(t0 := bloco(f, (-.42, -.50, -.86), (.42, .52, .74), .05, c), suave(-.75, -.5, t0.v[:, 2]) * suave(.6, .3, t0.v[:, 2]), 5200, .060, .0026, (0, .0, .45), sem=4, tinta=lambda p, g: np.tile(cor(.40, .46, .34), (len(p), 1)), bagunca=.4); return {"corpo": m, "pelo": h, "asa": w + rastro(.055, 4.25, 3.4)}
# ---------- BARATA-D'ÁGUA: couraça oval molhada, pinças na frente ----------
def _domo(x, z): return .40 * np.sqrt(np.clip(1 - (x / 1.16) ** 2 - ((z - .18) / 1.86) ** 2, 0, 1)) - .035
def barata():
    cf, esc, mel, crm = cor(.30, .185, .085), cor(.085, .050, .032), cor(.56, .37, .15), cor(.80, .66, .40)
    def f(P):
        Q = esp(P); d = smax(elip(P, (0, -.33, .18), (1.24, .70, 1.86)), elip(P, (0, .40, .18), (1.24, .74, 1.84)), .05); s = np.abs(P[:, 0]); g = suave(-.02, .10, P[:, 1]); d = d + .030 * g2(P[:, 2] - .16 * s ** 2, -.62, .026) * g + .020 * np.exp(-(s / .02) ** 2) * suave(-.62, -.72, P[:, 2]) * g - .05 * elipse(P[:, 0], P[:, 2] + .98, .34, .22) * g + .022 * g2(np.hypot(s - .42, (P[:, 2] + .98) * 1.3), .24, .05) * g
        tri = np.clip((.36 - (P[:, 2] + .58) * .62) - s, -.2, .2); d = d - .045 * suave(0, .05, tri) * suave(-.60, -.55, P[:, 2]) * g; d = smin(d, elip(Q, (0, .0, -1.62), (.36, .17, .26)), .07); d = smin(d, tubo(P, curva([(0, -.05, -1.78), (0, -.16, -1.90), (0, -.30, -1.84)], 8), [.10, .07, .01])[0], .05); return d + .012 * g2(np.mod(P[:, 2] * 3.1, 1), .5, .12) * suave(.0, -.1, P[:, 1]) * (P[:, 2] > -.2) + .003 * fbm(P, 8, 2)
    def c(v, n, k):
        x, y, z = np.abs(v[:, 0]), v[:, 1], v[:, 2]; r = mist(cf, esc, suave(.30, .70, .5 + .55 * fbm(v, 3.2, 3))); r = mist(r, mel, suave(.62, .80, .5 + .5 * fbm(v + 9, 6.5, 2)) * .45); b = suave(.84, 1.02, np.sqrt((x / 1.16) ** 2 + ((z - .18) / 1.80) ** 2)); r = mist(r, mist(crm, esc, suave(.45, .55, np.mod(z * 2.6, 1)) * suave(.99, .93, np.mod(z * 2.6, 1))), b * (z > -.55)); r = mist(r, mel, b * (z <= -.55) * .8); r = mist(r, mel, g2(x, .30 + .1 * z, .045) * (z < -.66) * (y > .05) * .8); r = mist(r, cor(.075, .045, .03), ((x < .36 - (z + .58) * .62) & (z > -.60) & (y > .1)) * .75); r = mist(r, cor(.44, .30, .16), suave(-.03, -.12, y) * .8); r = mist(r, esc, np.maximum(g2(x, .0, .055), g2(x, .17, .045)) * suave(-1.42, -1.50, z) * suave(-.02, .04, y) * .85); r = mist(r, esc, suave(.05, .12, y) * suave(-.40, -.2, z) * (x > .36 - (z + .58) * .62) * .6); return r, .0, .20 + .25 * suave(0, -.1, y), 0.
    m = bloco(f, (-1.26, -.38, -2.0), (1.26, .46, 2.12), .046, c, .16)
    m = m + olho_composto((.27, .055, -1.60), (.125, .12, .20), (.85, .45, -.25), lambda q, v: mist(cor(.13, .035, .02), cor(.035, .02, .02), suave(-.3, .4, q[:, 1])), 14, 2.0).par()
    for lado in (1, -1): # hemiélitros: a esquerda cruza por cima da direita
        def el(U, W0):
            z = -.52 + U * 2.44; zz = (z - .18) / 1.86; larg = 1.16 * np.sqrt(np.clip(1 - zz * zz, 0, 1)) * .985; inn = np.interp(U, [0, .30, .42, .8, 1], [.36, .02, -.22, -.34, -.10]); x = inn + (np.maximum(larg, inn + .01) - inn) * W0; return np.stack([x, _domo(np.abs(x), z) + (.030 if lado > 0 else .014) + .010 * np.sin(np.pi * W0) - .02 * suave(.90, 1, W0) - .02 * suave(.95, 1, U), z], -1)
        e, U, W0 = superf(el, 46, 24); x, z = e.v[:, 0], e.v[:, 2]; e.n *= np.sign(e.n[:, 1:2] + 1e-9); fc = np.cross(e.v[e.f[:, 1]] - e.v[e.f[:, 0]], e.v[e.f[:, 2]] - e.v[e.f[:, 0]]); e.f = e.f if fc[:, 1].sum() > 0 else e.f[:, ::-1]
        mem = suave(.64, .70, U + .10 * W0); nerv = np.maximum.reduce([g2(W0, .22 + .10 * U, .018), g2(W0, .48 - .05 * U, .018), g2(W0, .72, .016), g2(np.mod(U * 9 + W0 * 2, 1), .5, .06) * .5]) * (1 - mem); r = mist(cf, esc, suave(.28, .72, .5 + .55 * fbm(e.v, 3.0, 3))); r = mist(r, mel, suave(.60, .80, .5 + .5 * fbm(e.v + 9, 7., 2)) * .5); r = mist(r, mel, nerv * .75); r = mist(r, mel, suave(.86, .94, W0) * .7 * (1 - mem)); r = mist(r, cor(.085, .050, .035), mem * .9); r = mist(r, mel, g2(np.mod(W0 * 9, 1), .5, .12) * mem * .5); e.pinta(r, .85 + .15 * suave(0, .1, W0), .06 * mem, .19 - .05 * mem)
        i = len(e.v); vir = Peca(e.v - e.n * .018, e.f[:, ::-1], -e.n, e.c * cor(.6, .5, .4, 1), e.uv, e.uv2); e = e + vir
        if lado < 0: e = e.espelho()
        e.rig(7, (.70 * lado, .22, -.46), 1., (0, 0, 0), 1.18, (-.30, 1 * lado, .38 * lado)); m = m + e
    pf = lambda v, n, t, a: (mist(mist(mist(cf, esc, suave(.35, .7, .5 + .5 * fbm(v, 5, 2))), mel, np.maximum(g2(np.mod(t * 7 + .2, 1), .5, .13), .7 * g2(t, .50, .02)) * (t < .85) * .8), esc, suave(.86, .97, t)), .20); hot = lambda p, t0: p
    fr = perna(1, [(.40, -.13, -1.12), (.80, -.06, -1.52), (1.02, .02, -1.98), (.86, .01, -2.42), (.56, -.02, -2.78), (.26, -.05, -2.96)], .50, [.15, .22, .255, .235, .175, .085, .135, .118, .100, .078, .050, .010], pf, 46, 13, (1.0, .74), 16, .085, (.07, .04, .03), faixa_e=(.14, .46), ond=lambda T, A: 1 - .16 * np.exp(-(np.angle(np.exp(1j * (A - 1.57))) / .35) ** 2) * faixa(T, .08, .44, .03)); fr.uv2[:, 1] = suave(.62, .98, fr.k2[:, 3]); m = m + fr.par()
    cha = lambda p: p
    for cod, q in ((2, [(.62, -.18, -.30), (1.02, -.10, -.36), (1.46, -.06, -.26), (1.80, -.18, .16), (2.02, -.26, .62), (2.06, -.28, .92)]), (3, [(.58, -.18, .30), (1.00, -.10, .66), (1.36, -.06, 1.12), (1.52, -.18, 1.74), (1.52, -.26, 2.30), (1.46, -.28, 2.66)])):
        p = perna(cod, q, .48, [.12, .13, .12, .10, .085, .095, .10, .085, .055, .012], pf, 26, 9, (1.35, .62), 0); m = m + p.par()
        pe = pelagem(p, faixa(p.k2[:, 3], .54, .93, .03), 260, .20, .012, lambda P_, n: np.tile(cor(.5, 0, .8), (len(P_), 1)) * 1.2, 3 + cod, .3, lambda P_, g: np.tile(cor(.55, .38, .20), (len(P_), 1)), .15); m_p = pe.par(); pelos_ = m_p if cod == 2 else pelos_ + m_p
    si, t, a = haste(curva([(.05, -.02, 1.98), (.08, -.05, 2.22), (.06, -.10, 2.44)], 8), [.05, .04, .012], 6, (1.4, .6)); m = m + si.pinta(esc, 1, .1, .3).par()
    w = asa(2.35, [(0, -.06), (.3, -.10), (.7, -.10), (1, .14)], [(0, .30), (.12, .72), (.4, .98), (.75, .80), (1, .22)], (.55, .24, -.18), 0, 5, .10, .02, 12, 6, .04); return {"corpo": m, "pelo": pelos_, "asa": w}
def elipse(x, z, a, b): return np.clip(1 - np.hypot(x / a, z / b), 0, 1)
# ---------- GAFANHOTO: coxas enormes, asas que abrem em cor ----------
def gafanhoto():
    ver, cla, esc, vm, crm = cor(.245, .43, .075), cor(.56, .68, .20), cor(.085, .16, .040), cor(.80, .075, .045), cor(.86, .80, .52)
    def f(P):
        Q = esp(P); d = tubo(P, [(0, .02, -.80), (0, .0, -.30), (0, -.03, .20)], [.31, .36, .34])[0]; d = d + .02 * np.cos(P[:, 2] * 20) * suave(-.02, .1, P[:, 2]) * .3; pr = elip(Q, (0, .07, -.52), (.385, .41, .52)); pr = smin(pr, tubo(P, [(0, .40, -.86), (0, .47, -.40), (0, .40, .16)], [.05, .06, .02])[0], .09); pr = pr + .020 * g2(P[:, 2], -.62, .018) * suave(-.1, .1, P[:, 1]) + .016 * g2(P[:, 2], -.42, .016) * suave(-.1, .1, P[:, 1]); d = smin(d, pr, .03); return smin(d, elip(Q, (.26, -.20, .10), (.16, .18, .20)), .08)
    def c(v, n, k):
        x, y, z = np.abs(v[:, 0]), v[:, 1], v[:, 2]; r = mist(ver, esc, .35 + .4 * fbm(v, 5, 3)); r = mist(r, cla, suave(-.05, -.22, y)); r = mist(r, crm, g2(y - .10 + .10 * z, .16, .030) * suave(.15, .25, x) * .95); r = mist(r, esc, g2(y - .02 + .10 * z, .16, .05) * suave(.15, .25, x) * .8); r = mist(r, cla, g2(x, .0, .035) * (y > .3) * .9); r = mist(r, cla, suave(.62, .8, k) * .35); r = mist(r, cor(.20, .11, .05), suave(.60, .72, .5 + .5 * fbm(v + 4, 12, 2)) * suave(-.15, .05, y) * .75); return r, .10, .40, 0.
    m = bloco(f, (-.50, -.48, -1.08), (.50, .60, .52), .030, c, .12)
    def fc(P): Q = esp(P); q = rot(P, 'x', .30, (0, 0, -1.02)); d = elip(q, (0, .08, -1.06), (.235, .40, .235)); d = smin(d, elip(q, (0, -.25, -1.10), (.18, .17, .17)), .10); d = d + .012 * g2(np.abs(P[:, 0]), .075, .014) * (P[:, 2] < -1.08) * (P[:, 1] > -.1); d = smin(d, elip(esp(q), (.10, -.36, -1.10), (.09, .11, .10)), .03); return smin(d, tubo(Q, curva([(.09, -.32, -1.20), (.13, -.45, -1.24), (.10, -.56, -1.16)], 7), [.03, .026, .012])[0], .02)
    m = m + bloco(fc, (-.32, -.62, -1.46), (.32, .56, -.72), .026, lambda v, n, k: (mist(mist(mist(ver, cla, suave(.1, -.25, v[:, 1]) * .8), crm, g2(np.abs(v[:, 0]) - .02 - .10 * (.3 - v[:, 1]), .10, .022) * (v[:, 2] < -1.06) * .8), cor(.40, .10, .05), suave(-.30, -.40, v[:, 1]) * .7) * (1 - .62 * (np.maximum(g2(np.abs(v[:, 0]) - .115 - .02 * v[:, 1], 0, .018) * (v[:, 2] < -1.02), g2(v[:, 1] - .06 + .5 * (v[:, 2] + 1.0), 0, .035) * (np.abs(v[:, 0]) > .14)))[:, None]), .08, .36)).rig(5, (0, .0, -.86))
    m = m + olho_composto((.178, .225, -1.12), (.095, .165, .125), (.92, .15, -.35), lambda q, v: mist(cor(.62, .26, .08), cor(.22, .06, .035), .5 + .5 * np.sin(q[:, 0] * 11)), 20, 2.1).rig(5, (0, .0, -.86)).par()
    m = m + antena([(.075, .36, -1.28), (.13, .52, -1.52), (.30, .74, -1.86), (.52, .84, -2.14)], [.030, .024, .024, .022, .008], lambda t: mist(cor(.62, .22, .08), cor(.20, .06, .04), t), (.075, .36, -1.28), 14)
    C = 1.75
    def ab(U, W0): a = W0 * 2 * np.pi; r = tab(U, [0, .2, .6, .88, 1], [.30, .315, .235, .13, .02]); k, _ = segmentos(U, 8, .09, .97); r = r * k; return np.stack([np.sin(a) * r * .92, np.cos(a) * r * np.where(np.cos(a) > 0, 1.12, 1.0) - .02 + .10 * U ** 2, .08 + U * C], -1)
    b, U, W0 = superf(ab, 84, 27, True); s = np.mod(U * 8, 1); alto = np.cos(W0 * 6.28318); r = mist(cla, ver, suave(-.35, .3, alto)); r = mist(r, cor(.70, .20, .07), suave(.35, .9, alto) * suave(.1, .5, U) * .85); r = mist(r, esc, g2(s, .2, .16) * faixa(alto, .05, .55, .12)); r = mist(r, crm, suave(.84, .93, s) * .6); b.pinta(r, 1 - .5 * np.exp(-(np.minimum(s, 1 - s) / .06) ** 2), .05, .42); m = m + b.rig(6, (0, -.02, .08), U, (0, 0, C))
    # tégminas: folhas verdes deitadas em telhado, que abrem para os lados
    def tg_(U, W0): L = 2.25; lar = tab(U, [0, .08, .35, .75, .94, 1], [.10, .26, .36, .33, .20, .03]); x = .06 + .27 * (1 - U * .75) * np.sin(W0 * 1.4) + .02 * U; y = .405 - .10 * U - lar * W0 * .92 + .012 * np.sin(U * 40) * 0; return np.stack([x, y, -.28 + U * L], -1)
    e, U, W0 = superf(tg_, 50, 14); fora = (e.n[:, 0] < 0).mean() > .5; e.n = -e.n if fora else e.n; fc_ = np.cross(e.v[e.f[:, 1]] - e.v[e.f[:, 0]], e.v[e.f[:, 2]] - e.v[e.f[:, 0]]); e.f = e.f if (fc_ * e.n[e.f].mean(1)).sum() > 0 else e.f[:, ::-1]
    nerv = np.maximum.reduce([g2(W0, .20, .03), g2(W0, .45 + .1 * U, .03), g2(W0, .72 + .05 * U, .025), g2(np.mod(U * 26 + W0 * 1.5, 1), .5, .14) * .45]); man = suave(.25, .6, fbm(e.v, 5.5, 2)) * suave(.2, .5, U); r = mist(mist(cor(.25, .44, .09), cor(.45, .50, .16), U * .8), cor(.62, .72, .26), nerv * .6); r = mist(r, cor(.20, .13, .05), man * .75); e.pinta(r, .9, .06, .40); vir = Peca(e.v - e.n * .012, e.f[:, ::-1], -e.n, e.c, e.uv, e.uv2); e = e + vir; m = m + e.rig(7, (.10, .34, -.28), 1., (0, 0, 0), 1.42, (-.22, 1, .22)).par()
    def pt(v, n, t, a):
        r = mist(ver, cla, .3 + .3 * np.cos(a)); ch = np.abs(np.mod(t * 30 + np.abs(np.sin(a)) * 2.2, 1) - .5) * 2; r = mist(r, crm, suave(.55, .85, ch) * faixa(t, .06, .40, .02) * .75); r = mist(r, esc, np.maximum(g2(t, .17, .022), g2(t, .29, .020)) * .9); r = mist(r, vm, faixa(t, .03, .44, .02) * suave(.30, -.10, np.sin(a)) * .97); r = mist(r, PRETO, faixa(t, .435, .49, .008)); r = mist(r, crm, faixa(t, .50, .55, .008)); return mist(r, vm, suave(.56, .60, t)), .36
    q = perna(3, [(.30, -.16, .02), (.44, .14, .42), (.58, .52, .98), (.63, .69, 1.24), (.64, .30, 1.38), (.62, -.42, 1.52), (.60, -.80, 1.62), (.60, -.90, 1.96)], .455, [.13, .235, .225, .165, .105, .080, .092, .058, .050, .048, .048, .046, .042, .018], pt, 60, 14, (1.15, .62), 18, .11, (.95, .85, .70), faixa_e=(.56, .86)); q.uv2[:, 1] = faixa(q.k2[:, 3], .03, .44, .02) * .20 * (q.c[:, 0] > q.c[:, 1] * 2.2); m = m + q.par()
    pn = lambda v, n, t, a: (mist(ver, cor(.55, .40, .14), suave(.4, .9, t)), .40)
    for cod, p in ((1, [(.24, -.26, -.62), (.46, -.18, -.86), (.56, -.24, -.98), (.54, -.62, -1.10), (.52, -.90, -1.18), (.52, -.92, -1.36)]), (2, [(.28, -.28, -.22), (.56, -.16, -.24), (.68, -.22, -.24), (.70, -.62, -.16), (.68, -.90, -.10), (.70, -.92, .08)])): m = m + perna(cod, p, .36, [.085, .080, .066, .052, .046, .042, .040, .030, .014], pn, 26, 8, espinhos=8, comp_e=.06, cor_e=(.25, .12, .05), faixa_e=(.45, .75)).par()
    w = asa(2.05, None, None, (.14, .32, -.12), 0, 3, 0, .03, 16, 22, .035, (-.42, 1.42)); return {"corpo": m, "asa": w}
# ---------- ABELHA: mamangava peluda, pólen nas patas ----------
def abelha():
    our, ama, crm = cor(1.0, .56, .06), cor(1.0, .74, .12), cor(1.0, .93, .74)
    def f(P): Q = esp(P); d = elip(P, (0, .05, -.20), (.36, .345, .35)); return smin(d, elip(P, (0, -.02, .16), (.16, .16, .14)), .08)
    m = bloco(f, (-.42, -.36, -.62), (.42, .46, .36), .026, lambda v, n, k: (mist(cor(.52, .26, .04), PRETO, suave(-.05, -.22, v[:, 1])), 0, .85))
    def fc(P): Q = esp(P); d = elip(P, (0, -.05, -.66), (.245, .265, .15)); d = smin(d, elip(P, (0, -.25, -.73), (.12, .11, .10)), .05); d = smin(d, tubo(Q, curva([(.08, -.27, -.76), (.10, -.36, -.82), (.02, -.40, -.86)], 8), [.05, .035, .006])[0], .02); return smin(d, tubo(P, curva([(0, -.30, -.72), (0, -.46, -.70), (0, -.60, -.60)], 8), [.03, .022, .008])[0], .02)
    h = bloco(fc, (-.32, -.64, -.96), (.32, .26, -.46), .022, lambda v, n, k: (mist(PRETO, cor(.98, .86, .46), suave(.12, .07, np.abs(v[:, 0])) * faixa(v[:, 1], -.22, -.02, .03) * (v[:, 2] < -.7) * .95), 0, .30)).rig(5, (0, -.02, -.52)); m = m + h
    m = m + olho_composto((.205, -.02, -.66), (.085, .185, .115), (.90, .22, -.38), lambda q, v: mist(cor(.16, .07, .10), cor(.05, .03, .06), suave(-.4, .5, q[:, 1])), 18, 2.1).rig(5, (0, -.02, -.52)).par()
    m = m + antena([(.07, .10, -.79), (.13, .24, -.90), (.20, .22, -1.02), (.27, .10, -1.12), (.30, -.01, -1.16)], [.026, .020, .028, .030, .029, .014], lambda t: np.tile(PRETO, (len(t), 1)), (.07, .10, -.79), 9, 22)
    C = .98
    def ab(U, W0): a = W0 * 2 * np.pi; r = tab(U, [0, .08, .28, .55, .80, .94, 1], [.12, .29, .43, .42, .27, .12, .02]); k, _ = segmentos(U, 6, .05, .96); return np.stack([np.sin(a) * r * k * 1.05, np.cos(a) * r * k * .95 - .02 - .10 * U * U, .20 + U * C], -1)
    b, U, W0 = superf(ab, 60, 33, True); u2 = U + .015 * np.cos(W0 * 6.28318); fx = np.maximum(faixa(u2, .10, .27, .008), faixa(u2, .44, .60, .008)); cd = suave(.76, .80, u2); r = mist(PRETO, cor(.70, .42, .05), fx); r = mist(r, cor(.72, .64, .48), cd); s = np.mod(U * 6, 1); b.pinta(r, 1 - .5 * np.exp(-(np.minimum(s, 1 - s) / .07) ** 2), 0, .62); b.rig(6, (0, -.02, .20), U, (0, 0, C)); m = m + b
    fe, t, a = haste(curva([(0, -.12, 1.14), (0, -.15, 1.30), (0, -.22, 1.48)], 10), [.040, .026, .014, .002], 6); m = m + fe.pinta(cor(.25, .10, .04), 1, .1, .25, calor=1.).rig(6, (0, -.02, .20), 1., (0, 0, C))
    pn = lambda v, n, t, a: (np.tile(cor(.075, .060, .055), (len(t), 1)), .36); ps = []
    for cod, p in ((1, [(.17, -.22, -.42), (.34, -.28, -.56), (.38, -.36, -.62), (.32, -.54, -.62), (.26, -.64, -.68)]), (2, [(.20, -.25, -.20), (.44, -.30, -.18), (.48, -.40, -.16), (.42, -.66, -.06), (.36, -.80, .0)]), (3, [(.18, -.24, .02), (.42, -.26, .18), (.47, -.36, .26), (.45, -.62, .46), (.40, -.84, .58)])): q = perna(cod, p, .44, [.060, .060, .055, .050, .055, .066, .045, .036, .014], pn, 20, 8, (1.25, .8)); ps.append(q); m = m + q.par()
    q = ps[2]; jo = q.k1[0, :3]; ex = q.k2[0, :3]; piv = q.k0[0, :3]; g = np.random.default_rng(5) # cestinha de pólen: um cacho de grãos
    def bol(P): d = elip(P, (.51, -.55, .40), (.135, .19, .155)); return d - .028 * np.maximum(0, np.cos(P[:, 0] * 62) * np.cos(P[:, 1] * 62) * np.cos(P[:, 2] * 62)) - .02 * fbm(P, 9, 2)
    po = bloco(bol, (.30, -.80, .18), (.72, -.30, .62), .020, lambda v, n, k: (mist(cor(.92, .42, .02), cor(1.0, .72, .12), suave(.42, .62, k)), 0, .85, .10), .05); m = m + po.rig(3, piv, .7, jo, 1., ex).par()
    tx = lambda p, g: mist(mist(np.tile(our, (len(p), 1)), ama, g.uniform(0, 1, len(p)) * .7), cor(.10, .07, .06), suave(-.02, -.20, p[:, 1]) + .9 * g2(np.hypot(p[:, 0], p[:, 2] + .16), 0, .13) * (p[:, 1] > .2)); h1 = pelame(m0 := bloco(f, (-.42, -.36, -.62), (.42, .46, .36), .040, lambda v, n, k: (our, 0, .5)), 1. * np.ones(len(m0.v)), 9500, .165, .0036, (0, .05, .34), sem=3, var=.35, tinta=tx, bagunca=.42)
    def tb(p, g): u = np.clip((p[:, 2] - .20) / C, 0, 1); q = mist(np.tile(cor(.085, .070, .065), (len(p), 1)), mist(ama, our, u), np.maximum(faixa(u, .09, .28, .006), faixa(u, .43, .61, .006))); return mist(q, crm, suave(.755, .775, u))
    h2 = pelame(b, (.25 + .75 * np.maximum(fx, cd)) * suave(.0, .06, U), 8500, .120, .0034, (0, -.02, .85), sem=4, var=.35, tinta=tb, bagunca=.34); h3 = pelame(h, suave(-.30, -.05, h.v[:, 1]) * suave(.0, .06, np.abs(h.v[:, 0]) + .06) * suave(-.93, -.70, h.v[:, 2]) + .02, 1800, .095, .0034, (0, .35, -.1), sem=5, tinta=lambda p, g: mist(np.tile(ama, (len(p), 1)), cor(.10, .08, .07), suave(.10, .02, p[:, 1])), bagunca=.4); hp = sum((pelame(q, faixa(q.k2[:, 3], .08, .85, .05), 420, .085, .0032, (.3, -.2, .3), sem=6 + i, tinta=lambda p, g: np.tile(cor(.16, .11, .08), (len(p), 1)), bagunca=.4) for i, q in enumerate(ps)), None).par()
    w = asa(1.22, [(0, -.03), (.3, -.06), (.8, -.05), (1, .10)], [(0, .06), (.2, .22), (.55, .34), (.85, .30), (1, .12)], (.20, .30, -.16), 0, 6, .12, .03, 10, 5, .05) + asa(.84, [(0, -.02), (.5, -.04), (1, .08)], [(0, .06), (.3, .20), (.7, .22), (1, .10)], (.20, .27, .04), 1, 4, .26, .03, 8, 4, .05); ar = None
    for i in range(3): # zumbido: arcos de ar que tremem para fora da ponta das asas
        r0 = .62 + .20 * i
        def arco(U, W0): an = (W0 - .5) * .95; rr = r0 + .72 + (U - .5) * .17; return np.stack([.10 + rr * np.cos(an) * .92, .34 + rr * np.sin(an) * .78, -.02 + 0 * U + .10 * (W0 - .5)], -1)
        x, U, W0 = superf(arco, 3, 20); k = len(x.v); x.uv = np.stack([U, W0], 1).astype(F); x.uv2 = np.tile(np.array([[i / 3., 3.]], F), (k, 1)); x.k0 = np.tile(np.array([0, 0, 0, 4.], F), (k, 1)); ar = x if ar is None else ar + x
    e = ar.espelho(); e.k0[:, 3] *= -1; w = w + ar + e; return {"corpo": m, "pelo": h1 + h2 + h3 + hp, "asa": w}
# ---------- ARANHINHA: saltadora, quatro olhos na frente ----------
def aranhinha():
    gra, crm, cor_, tea = cor(.17, .125, .165), cor(.92, .84, .70), cor(1.0, .36, .13), cor(.02, .46, .42)
    def f(P): Q = esp(P); d = elip(Q, (0, .10, -.30), (.47, .39, .56)); d = smax(d, -(P[:, 2] + .775), .16); d = smin(d, elip(Q, (.22, .20, -.60), (.20, .20, .18)), .10); return smin(d, elip(P, (0, .02, .22), (.15, .15, .14)), .08)
    def c(v, n, k): x, y, z = np.abs(v[:, 0]), v[:, 1], v[:, 2]; r = mist(gra, crm, np.maximum(g2(y - .06 + .25 * (z + .4), -.02, .055) * (x > .2), g2(x, .0, .05) * (z > -.45) * (y > .25)) * .9); return mist(r, crm, suave(.0, -.04, y) * (z < -.62) * .55), 0, .7
    m = bloco(f, (-.56, -.36, -.90), (.56, .56, .42), .028, c, .12); cef = m
    for p, r, d, b in (((.180, .175, -.765), .176, (.10, .03, -1), (.08, .80, .55)), ((.395, .235, -.640), .100, (.62, .10, -.78), (.10, .72, .62)), ((.400, .420, -.215), .085, (.86, .50, -.1), (.12, .80, .85)), ((.420, .380, -.430), .038, (.86, .50, -.3), (.1, .8, .8))): m = m + olho_lente(p, (r, r, r), d, b, 18 if r > .1 else 11).par()
    def qf(P): d = elip(rot(P, 'x', .12, (.13, -.2, -.8)), (.130, -.20, -.80), (.112, .235, .125)); return smin(d, tubo(P, curva([(.12, -.36, -.84), (.10, -.46, -.86), (.03, -.52, -.82)], 8), [.050, .034, .006])[0], .03)
    m = m + bloco(qf, (-.01, -.58, -.98), (.28, .08, -.62), .020, lambda v, n, k: (mist(tea, cor(.10, .04, .04), suave(-.36, -.42, v[:, 1])), .9 * suave(-.42, -.36, v[:, 1]), .22, suave(-.34, -.44, v[:, 1])), .05).rig(9, (.13, -.02, -.74), 1., (0, 0, 0), .55, (0, .15, 1)).par()
    C = 1.02
    def ab(U, W0): a = W0 * 2 * np.pi; r = tab(U, [0, .08, .30, .55, .82, .95, 1], [.10, .28, .45, .43, .24, .11, .02]); return np.stack([np.sin(a) * r * 1.06, np.cos(a) * r * .92 + .10 - .06 * U, .24 + U * C], -1)
    b, U, W0 = superf(ab, 54, 35, True); al = np.cos(W0 * 6.28318); x = np.abs(np.sin(W0 * 6.28318)) * tab(U, [0, .3, .55, 1], [.6, 1, 1, .4]); do = suave(.05, .25, al); r = mist(cor(.42, .34, .33), gra, suave(-.5, .1, al)); r = mist(r, cor_, do * suave(.62, .52, x) * suave(.10, .20, U) * suave(.95, .88, U)); r = mist(r, PRETO, do * faixa(x, .0, .20 - .10 * U, .03) * suave(.15, .3, U)); r = mist(r, crm, do * g2(U, .11, .045)); 
    for uu, xx, rr in ((.40, .30, .085), (.64, .26, .070)): h = np.hypot((U - uu) * 1.25, (x - xx) * .55); r = mist(r, PRETO, suave(rr * 1.25, rr, h) * do); r = mist(r, crm, suave(rr * .62, rr * .42, h) * do)
    b.pinta(r, 1., 0, .7).rig(6, (0, .08, .24), U, (0, 0, C)); m = m + b
    fi, t, a = haste([(.04, .04, 1.18), (.05, .03, 1.27), (.05, .02, 1.36)], [.034, .028, .012], 6); m = m + fi.pinta(gra, 1, 0, .5).rig(6, (0, .08, .24), 1., (0, 0, C)).par()
    pa, t, a = haste(curva([(.24, -.10, -.70), (.33, -.14, -.92), (.32, -.30, -1.06), (.27, -.42, -1.06)], 14), [.060, .070, .075, .080, .085, .03], 8); pa.pinta(mist(gra, crm, suave(.35, .6, t)), .9, 0, .7).rig(9, (.24, -.10, -.70), t, (0, 0, 0), .35, (0, .4, 1)); m = m + pa.par(); ps = []
    pn = lambda v, n, t, a: (mist(gra, crm, np.maximum(faixa(t, .30, .37, .012), faixa(t, .60, .68, .012)) * .85 + g2(np.cos(a), 1, .25) * .15), .6)
    for cod, p, g in ((1, [(.30, -.10, -.54), (.66, .28, -.86), (.86, .30, -1.14), (.98, -.10, -1.46), (.96, -.50, -1.62)], 1.28), (2, [(.36, -.10, -.36), (.80, .26, -.46), (1.02, .24, -.60), (1.24, -.18, -.78), (1.32, -.52, -.88)], 1.0), (3, [(.36, -.10, -.14), (.76, .24, .02), (.98, .22, .12), (1.22, -.16, .30), (1.30, -.52, .40)], .95), (4, [(.30, -.10, .06), (.62, .30, .42), (.80, .30, .68), (1.00, -.12, 1.04), (1.08, -.52, 1.22)], 1.02)): q = perna(cod, p, .46, np.array([.105, .118, .112, .100, .096, .090, .076, .062, .048, .040, .034, .016]) * g, pn, 26, 9); ps.append(q); m = m + q.par()
    tc = lambda p, g: mist(mist(np.tile(gra * 1.05, (len(p), 1)), crm, np.maximum(g2(p[:, 1] - .06 + .25 * (p[:, 2] + .4), -.02, .06) * (np.abs(p[:, 0]) > .22), g2(np.abs(p[:, 0]), 0, .05) * (p[:, 2] > -.45) * (p[:, 1] > .25))), cor(1., .50, .22), g2(p[:, 1], .37, .06) * (p[:, 2] < -.62) * .9); livre = np.ones(len(cef.v))
    for p, r in (((.180, .175, -.765), .200), ((.395, .235, -.640), .125), ((.400, .420, -.215), .105)): livre *= suave(r * .9, r * 1.1, np.linalg.norm(esp(cef.v) - V(*p), axis=1))
    fio = pelame(cef, livre, 8000, .085, .0034, (0, .10, .32), sem=3, tinta=tc, bagunca=.34) + pelame(b, suave(0, .05, U), 8500, .100, .0034, (0, .02, .80), sem=4, bagunca=.28) + sum((pelame(q, suave(.02, .10, q.k2[:, 3]) * suave(1, .8, q.k2[:, 3]), 1900 if i else 2600, .078, .0032, (.25, -.35, 0), sem=6 + i, var=.5, bagunca=.42) for i, q in enumerate(ps)), None).par() + pelame(pa, suave(.05, .2, t), 1500, .095, .0032, (0, -.2, -.3), sem=12, tinta=lambda p, g: np.tile(crm, (len(p), 1)), bagunca=.35).par(); return {"corpo": m, "pelo": fio}
# ---------- NOVELO: a aranhinha com "menos aflição" ----------
def novelo():
    g = np.random.default_rng(8); m = None; pal = [cor(1.0, .80, .46), cor(1.0, .66, .34), cor(1.0, .90, .68), cor(.98, .56, .42)]
    b, U, W0 = superf(lambda U, W0: np.stack([np.sin(U * np.pi) * np.cos(W0 * 6.28318), np.cos(U * np.pi), np.sin(U * np.pi) * np.sin(W0 * 6.28318)], -1) * .50, 20, 29, True); b.pinta(cor(.95, .50, .22), .45, 0, .8, calor=.0); m = b.rig(0)
    for i in range(24): # cada volta de lã é um círculo levemente torto
        d = g.normal(0, 1, 3); d /= np.linalg.norm(d); x = np.cross(d, [.2, .9, .3]); x /= np.linalg.norm(x); y = np.cross(d, x); off = g.uniform(-.34, .34); a = np.linspace(0, 6.4, 46); rr = np.sqrt(.545 ** 2 - off ** 2) + .012 * np.sin(a * 3 + i); q = (np.cos(a) * rr)[:, None] * x + (np.sin(a) * rr)[:, None] * y + d * off; f, t, an = haste(q, [.046, .046], 6, cima=d, ond=lambda T, A: 1 + .16 * np.cos(A * 2 + T * 190)); f.pinta(pal[i % 4], .72 + .28 * suave(-1, 1, np.cos(an) * 0 + (f.v * f.n).sum(1) * 2), 0, .75, calor=.6); m = m + f.rig(0)
    for i in range(6): # fitas
        an = i / 6 * 6.28318 + .3; o = V(np.cos(an) * .22, np.sin(an) * .22, .44); L = 1.5 + .5 * (i % 2)
        def ft(U, W0): return np.stack([o[0] * (1 + .9 * U) + (W0 - .5) * .115 * np.cos(U * 3 + i) * (1 - U * .5), o[1] * (1 + .9 * U) + (W0 - .5) * .115 * np.sin(U * 3 + i) * (1 - U * .5), o[2] + U * L], -1)
        f, U, W0 = superf(ft, 26, 3); f.pinta(mist(pal[(i + 1) % 4], cor(.98, .36, .30), U * .7), 1, 0, .7, calor=.35 + .3 * U); f = f + Peca(f.v, f.f[:, ::-1], -f.n, f.c, f.uv, f.uv2); f.rig(10, o, np.tile(U, 2), (0, 0, L), i / 6.); m = m + f
    return {"corpo": m}
# ---------- ALELUIA: cupim de asas, barata de desenhar ----------
def aleluia():
    ab_, U, W0 = superf(lambda U, W0: np.stack([np.sin(W0 * 6.28318) * (r := tab(U, [0, .10, .20, .26, .42, .50, .72, .93, 1], [.02, .075, .080, .055, .085, .070, .092, .055, .005]) * (1 + .07 * np.cos(U * 80) * (U > .5))), np.cos(W0 * 6.28318) * r * .9, -.27 + U * .60], -1), 26, 9, True); r = mist(cor(.40, .16, .04), cor(.95, .50, .12), suave(.45, .6, U)); ab_.pinta(r, 1, .1, .35, calor=.35 + .5 * suave(.5, .7, U)); m = ab_.rig(0)
    w = asa(1.02, [(0, -.02), (.3, -.05), (.8, -.06), (1, .05)], [(0, .03), (.25, .13), (.7, .19), (.92, .16), (1, .07)], (.05, .06, -.08), 0, 2, .10, .02, 6, 3, .0) + asa(.94, [(0, -.02), (.3, -.04), (.8, -.05), (1, .05)], [(0, .03), (.25, .14), (.7, .20), (.92, .16), (1, .07)], (.05, .05, .0), 1, 2, .22, .02, 6, 3, .0)
    return {"corpo": m, "asa": w + rastro(.045, .22, 2.0)}
# ---------- SEMENTES E PÓLEN ----------
def casulo():
    seda, mel = cor(.96, .93, .86), cor(1., .74, .38); r = lambda y: .30 * np.sqrt(np.clip(1 - (y / .66) ** 2, 0, 1)) ** .85
    b, U, W0 = superf(lambda U, W0: np.stack([np.sin(W0 * 6.28318) * r((U * 2 - 1) * .65) * .93, (U * 2 - 1) * .62, np.cos(W0 * 6.28318) * r((U * 2 - 1) * .65) * .93], -1), 26, 25, True); m = b.pinta(cor(1., .50, .14), 1, 0, .6, calor=1.).rig(0); g = np.random.default_rng(3)
    for i in range(30): # voltas de seda em diagonal, umas por cima das outras
        t = np.linspace(0, 1, 60); vo = g.uniform(2.2, 4.4) * (1 if i % 2 else -1); f0 = g.uniform(0, 6.283); y = np.sin((t - .5) * np.pi) * g.uniform(.50, .63) * (1 if i % 3 else -1); a = f0 + t * vo * 6.283; rr = r(y) + .012 + .010 * (i % 4) / 3; q, tt, an = haste(np.stack([np.cos(a) * rr, y, np.sin(a) * rr], 1), [.004, .0095, .0095, .004], 4); m = m + q.pinta(mist(seda, mel, g.uniform(0, .5) * np.ones(len(q.v))), .9, 0, .55, calor=.10).rig(0)
    for i, d in enumerate(((.25, 1., .1), (-.7, .75, .35), (.6, .8, -.6), (.1, -1., .2), (-.5, -.8, -.4))): d = np.array(d) / np.linalg.norm(d); q, tt, an = haste(curva([d * .45, d * 1.4 + V(0, -.08, 0), d * 2.9], 14), [.026, .015, .011, .008], 4); m = m + q.pinta(seda, 1, 0, .5, calor=.10).rig(0)
    return {"corpo": m}
def estrela():
    m = None; ei = [np.array(d, float) for d in ((1, 0, 0), (-1, 0, 0), (0, 1, 0), (0, -1, 0), (0, 0, 1), (0, 0, -1))]; di = [np.array((x, y, z), float) / 3 ** .5 for x in (1, -1) for y in (1, -1) for z in (1, -1)]
    for l, c, w in ((ei, .62, .105), (di, .30, .10)):
        for d in l:
            x = np.cross(d, [.31, .87, .2]); x /= np.linalg.norm(x); y = np.cross(d, x)
            for j in range(4): a, b = j * np.pi / 2, (j + 1) * np.pi / 2; p, q = (x * np.cos(a) + y * np.sin(a)) * w, (x * np.cos(b) + y * np.sin(b)) * w; t = d * c; n = np.cross(q - p, t - p); n /= np.linalg.norm(n); n = n if n @ (p + q) > 0 else -n; f = [[0, 1, 2]] if np.cross(q - p, t - p) @ n > 0 else [[0, 2, 1]]; k = Peca([p, q, t], f, [n] * 3).pinta(cor(.80, .86, 1.), 1, .35, .12, calor=.55); m = k if m is None else m + k
    return {"corpo": m.rig(0)}
def polen():
    b, U, W0 = superf(lambda U, W0: np.stack([np.sin(U * np.pi) * np.cos(W0 * 6.28318), np.cos(U * np.pi), np.sin(U * np.pi) * np.sin(W0 * 6.28318)], -1) * .24, 14, 19, True); m = b.pinta(cor(1., .66, .10), 1, 0, .5, calor=.55).rig(0)
    for i in range(54): y = 1 - 2 * (i + .5) / 54; a = i * 2.39996; d = np.array([np.cos(a) * np.sqrt(1 - y * y), y, np.sin(a) * np.sqrt(1 - y * y)]); m = m + espinho(d * .225, d, .115, .034, 4).pinta(cor(1., .84, .34), 1, 0, .4, calor=.8).rig(0)
    return {"corpo": m}
TODOS = {"casulo": casulo, "estrela": estrela, "polen": polen, "libelula": libelula, "barata": barata, "gafanhoto": gafanhoto, "abelha": abelha, "aranhinha": aranhinha, "novelo": novelo, "aleluia": aleluia}
if __name__ == "__main__":
    import pickle; R = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."); D = os.path.join(R, "construido"); os.makedirs(D, exist_ok=True); cache = os.path.join(D, "bichos_terras.pkl"); M = pickle.load(open(cache, "rb")) if os.path.exists(cache) else {}
    for n in (sys.argv[1:] or TODOS): t = time.time(); M[n] = {s: {k: getattr(p, k) for k in ("v", "f", "g") + CAMPOS[1:]} for s, p in TODOS[n]().items()}; print(n, round(time.time() - t, 1), "s", flush=True)
    pickle.dump(M, open(cache, "wb")); grava(os.path.join(D, "bichos_terras"), {n: {s: Peca(**p) for s, p in M[n].items()} for n in TODOS if n in M})
