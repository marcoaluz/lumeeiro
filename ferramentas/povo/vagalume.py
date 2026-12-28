"""Pisco, o último vaga-lume -> construido/vagalume_pisco.bin. Unidades do herói; quem dá o tamanho é scripts/vagalume_modelo.gd.
cor = tinta sRGB + oclusão; uv = (película, aspereza); uv2 = (translúcido, curvatura). No lenço uv2.x = quanto balança; no olho e na lanterna, uv própria."""
from forja import *
CAB = V(0, .02, -.25); ABD = V(0, -.01, .0); ELI = V(.045, .100, -.075); OLHO = V(.083, .030, -.372)
MARR, ESC, CREM, PELE, OURO = V(.40, .20, .09), V(.17, .085, .045), V(.93, .70, .40), V(.52, .30, .16), V(.86, .56, .22)
def mist(a, b, t): t = np.clip(np.asarray(t, F), 0, 1)[..., None]; return np.asarray(a, F) * (1 - t) + np.asarray(b, F) * t
def pinta(p, rgb, filme=.0, rug=.4, transl=0.): m = len(p.v); u = np.ones(m, F); k = p.cor[:, 3].copy(); ao = p.cor[:, 1].copy(); p.cor = np.concatenate([np.clip(np.broadcast_to(rgb, (m, 3)), 0, 1), ao[:, None]], 1).astype(F); p.uv = np.stack([u * filme, u * rug], 1).astype(F); p.uv2 = np.stack([u * transl, k], 1).astype(F); return p
def faz_sdf(nome, f, lo, hi, h, alvo, tinta, pivo=(0, 0, 0), ao=.05, erro=.01):
    p = bloco(nome, f, lo, hi, h, None, ao=ao); r = tinta(p.v, p.n, p.cor[:, 3]); p = pinta(p, *r).simplifica(alvo, erro, .5, .35); p.v = p.v - np.asarray(pivo, F); return p
# ---------- cabeça ----------
def f_cab(P):
    Q = esp(P); d = elip(Q, (0, .012, -.325), (.130, .116, .112)); d = smin(d, elip(Q, (.062, -.050, -.378), (.050, .044, .050)), .035); d = smin(d, elip(Q, (0, -.046, -.415), (.050, .036, .038)), .030)
    d = smin(d, tubo(Q, curva([(.022, .088, -.418), (.080, .118, -.392), (.140, .096, -.345), (.156, .040, -.318)], 14), [.008, .016, .016, .007])[0], .020)
    d = smax(d, -elip(Q, OLHO, V(.079, .082, .078)), .010); d = smax(d, -tubo(Q, curva([(0, -.0640, -.458), (.024, -.0610, -.450), (.046, -.050, -.436), (.062, -.031, -.420), (.066, -.018, -.412)], 14), [.0066, .0064, .0052, .0038, .0012])[0], .005)
    d = smin(d, elip(Q, (.0, -.014, -.456), (.013, .009, .010)), .012)
    d = smin(d, elip(Q, (.040, .106, -.385), (.020, .017, .020)), .012); return d + .0011 * fbm(P, 30, 2)
def t_cab(v, n, k):
    Q = esp(v); r = np.linalg.norm((Q - OLHO) / V(.086, .090, .085), axis=1); c = mist(PELE, V(.66, .42, .24), suave(-.01, -.07, v[:, 1]) * suave(-.32, -.40, v[:, 2])); c = mist(c, V(.80, .44, .26), .55 * np.exp(-(np.linalg.norm((Q - V(.074, -.046, -.405)) / V(.034, .024, .04), axis=1)) ** 2)); c = mist(c, ESC, suave(.03, .09, v[:, 1]) * .75); c = mist(c, ESC * .8, suave(1.16, 1.02, r) * .8); c = mist(c, ESC * .5, suave(.44, .30, k)); return c * (1 + .12 * ruido(v, 40)[:, None]), .18, .46, .12
# ---------- capuz (pronoto) ----------
def f_cap(P):
    Q = esp(P); zz = (P[:, 2] + .205) / .21; e = elip(Q, (0, -.005, -.205), (.218, .176, .222)); yb = .070 - .125 * suave(.07, .205, Q[:, 0]) + .042 * suave(-.30, -.43, P[:, 2]) + .015 * suave(-.12, -.02, P[:, 2]); y = Q[:, 1] - yb; d = smax(np.abs(e) - .0062, -y, .006); d = smin(d, np.sqrt(e ** 2 + y ** 2) - .0098, .010); d = smax(d, P[:, 2] + .045 + .25 * Q[:, 0] ** 2 * 4, .008)
    d = d - .005 * np.exp(-(Q[:, 0] / .012) ** 2) * suave(.1, .14, P[:, 1]) + .006 * np.exp(-((Q[:, 0] - .055) ** 2 + (P[:, 2] + .17) ** 2) / .032 ** 2) * (P[:, 1] > .05); return d + .0010 * fbm(P, 28, 2)
def t_cap(v, n, k):
    x = np.abs(v[:, 0]); m = np.exp(-((x / .085) ** 2 + ((v[:, 2] + .175) / .125) ** 2) ** 1.4); c = mist(CREM, V(.82, .46, .20), .5 + .5 * ruido(v, 16)); c = mist(c, ESC, m * .97); c = mist(c, V(.98, .82, .56), suave(.56, .70, k) * .6); return c, .16, .34, .95 * (1 - m)
# ---------- tórax, membros ----------
def f_tor(P):
    Q = esp(P); d = elip(Q, (0, .000, -.115), (.138, .118, .150)); d = smin(d, elip(Q, (0, -.045, -.10), (.110, .085, .125)), .03)
    for c in ((.088, -.080, -.185), (.100, -.092, -.090), (.086, -.086, .010)): d = smin(d, elip(Q, c, (.036, .033, .036)), .018)
    d = d + .006 * np.exp(-((P[:, 2] + .045) / .008) ** 2); return d + .0010 * fbm(P, 30, 2)
def t_tor(v, n, k): return mist(MARR * .75, ESC, suave(-.02, .05, v[:, 1])) * (1 + .15 * ruido(v, 30)[:, None]), .15, .5, .05
def f_braco(P): return tubo(P, curva([(0, 0, 0), (.004, -.055, 0), (0, -.115, 0)], 10), [.022, .026, .024, .018])[0] + .0007 * fbm(P, 45, 2)
def f_ante(P): d = tubo(P, curva([(0, 0, 0), (.003, -.05, -.002), (0, -.108, 0)], 10), [.018, .024, .024, .019])[0]; return smin(d, np.sqrt((np.sqrt(P[:, 0] ** 2 + P[:, 2] ** 2) - .020) ** 2 + (P[:, 1] + .100) ** 2) - .006, .008) + .0006 * fbm(P, 45, 2)
def f_mao(P):
    d = elip(P, (0, -.020, 0), (.022, .024, .020))
    for q in ([(.010, -.032, -.008), (.016, -.052, -.016), (.012, -.070, -.024)], [(-.008, -.034, -.008), (-.012, -.055, -.018), (-.008, -.072, -.026)], [(.002, -.026, .012), (.004, -.044, .022), (.0, -.058, .020)]): d = smin(d, tubo(P, curva(q, 7), [.0115, .0105, .0075])[0], .008)
    return d
def f_femur(P): return tubo(P, curva([(0, 0, 0), (0, -.06, -.004), (0, -.125, 0)], 10), [.020, .025, .024, .016])[0] + .0007 * fbm(P, 45, 2)
def f_tibia(P):
    d = tubo(P, curva([(0, 0, 0), (0, -.06, .004), (0, -.130, 0)], 10), [.014, .0135, .014, .017])[0]
    for i, y in enumerate((-.045, -.075, -.105)): d = smin(d, tubo(P, [(0, y, .010), (.004 * (-1) ** i, y - .016, .026)], [.005, .001])[0], .005)
    return d
def f_pe(P):
    d = 1.
    for i in range(3): d = smin(d, elip(P, (0, -.010 - i * .020, .001 * i), (.0135 - .001 * i, .0145, .0125)), .005)
    for s in (1, -1): d = smin(d, tubo(P, curva([(.003 * s, -.058, -.004), (.012 * s, -.070, -.012), (.013 * s, -.074, -.026)], 6), [.0075, .006, .0015])[0], .004)
    return d
t_mem = lambda a, b: (lambda v, n, k: (mist(a, b, suave(-.03, -.11, v[:, 1])) * (1 + .12 * ruido(v, 40)[:, None]), .14, .42, .08))
# ---------- por parâmetros ----------
def elitro():
    def p(U, W0):
        W1 = np.mod(W0, 1); fora = W1 <= .5; v = np.where(fora, W1 * 2, 2 - W1 * 2); a = v * 1.80; w = tab(U, [0, .05, .16, .40, .70, .88, .96, 1], [.070, .112, .148, .172, .166, .122, .070, .012]); hh = tab(U, [0, .05, .16, .45, .75, .92, 1], [.050, .072, .092, .102, .088, .050, .014]); y0 = .004 - .045 * U ** 2; x = w * np.sin(a) + .001; y = y0 + hh * np.cos(a) * np.where(a > 1.57, .5, 1); z = .008 + U * .515; C = np.stack([x, y, z], -1); q = nz(np.stack([np.sin(a) / w, np.cos(a) / hh, .25 * (U - .35) / .3], -1)); bv = np.sqrt(np.clip(1 - np.abs(2 * v - 1) ** 14, 0, 1)); bu = np.sqrt(np.clip(1 - np.abs(2 * U - 1) ** 26, 0, 1)); e = .0062 * bv * bu
        fade = suave(.03, .14, U) * (1 - suave(.78, .95, U)); cost = sum(np.exp(-((v - c) / .020) ** 2) for c in (.20, .44, .68)); o = np.where(fora, e + .0042 * cost * fade + .0045 * np.exp(-((v - .965) / .020) ** 2) * suave(.02, .1, U) - .0010 * np.cos(v * 95) * fade, -e); return C + q * o[..., None]
    m = Peca.de(grade(p, 91, 141, True, 2e-3, 1.6e-3)).fora(); U, W1 = m.uv[:, 0], np.mod(m.uv[:, 1], 1); fora = (W1 <= .5) & (m.uv[:, 1] < 1); v = np.where(fora, W1 * 2, 2 - W1 * 2); v = np.where(m.uv[:, 1] >= 1, 0, v)
    b = np.maximum(suave(.84, .93, v + .02 * ruido(m.v, 14)), suave(.05, .02, v) * .8); b = np.maximum(b, suave(.93, .985, U)); c = mist(MARR, V(.27, .115, .050), suave(.0, .7, U) * .75 + .25 * ruido(m.v, 9)); c = mist(c, V(.60, .32, .13), sum(np.exp(-((v - q) / .022) ** 2) for q in (.20, .44, .68)) * .6 * suave(.04, .12, U) * (1 - suave(.8, .93, U))); c = mist(c, CREM, b); c = np.where(fora[:, None], c, V(.55, .30, .14)); m.cor[:, 1] = np.where(fora, .92, .6); m.cor[:, 3] = .5; m = pinta(m, c, np.where(fora, .22, .0), np.where(fora, .36, .6), .25 + .6 * b); m.uv2[:, 1] = v * fora + (1 - fora) * -1; return m.simplifica(11000, .01, .6, .5, True)
def abdome():
    N = 7
    def p(U, W0):
        a = W0 * 2 * np.pi; s = np.mod(U * N, 1); R = tab(U, [0, .12, .35, .58, .78, .90, .97, 1], [.62, .84, .96, 1.04, .90, .62, .30, .0]); lip = (.5 + .5 * s ** .7) * (1 - suave(.90, .995, s)) + .5 * suave(.90, .995, s); r = R * (1 + .070 * (lip - .5) * (1 - suave(.94, 1, U))); x = np.sin(a) * .148 * r; y = np.cos(a) * .124 * r * np.where(np.cos(a) < 0, 1.08, .95) - .012 - .050 * U ** 1.8; return np.stack([x, y, U * .455 - .01 * np.cos(a) * U], -1)
    m = Peca.de(grade(p, 170, 97, True, 9e-4, 1.5e-3)).fora(); s = np.mod(m.uv[:, 0] * N, 1); m.cor[:, 1] = 1 - .75 * np.exp(-(np.minimum(np.abs(s - 1), s) / .06) ** 2) * (m.uv[:, 0] < .96); m.cor[:, :1] = .5; m.cor[:, 2] = 0; return m.simplifica(17000, .004, .5, .3, True)
def olho(): m = Peca.de(H.olho()); return m.simplifica(1500, .01, .5, 0, True)
def palpebra(baixo=False):
    m = Peca.de(H.palpebra()).fora(); m.cor[:, 1] = .95; c = mist(PELE * .8, ESC, suave(.2, 1., m.v[:, 1]))
    if baixo: m.v = m.v * V(1, -1, 1); m.n = m.n * V(1, -1, 1); m.f = m.f[:, ::-1]; c = np.broadcast_to(V(.60, .37, .21), m.v.shape)
    return pinta(m, c, .12, .45, .1).simplifica(1900, .02, .5, .2, True)
def antena(i):
    """três pedaços encadeados ao longo de +Y; o balanço vem dos nós"""
    L, r0, r1, n = ((.105, .0105, .0088, 3), (.120, .0088, .0076, 4), (.130, .0076, .0062, 5))[i]
    def f(P):
        d = 1.
        for k in range(n): a, b = L * k / n, L * (k + 1) / n; q = (k + .5) / n; r = r0 + (r1 - r0) * q; d = smin(d, tubo(P, [(0, a, 0), (0, a + (b - a) * .8, 0)], [r * .62, r * 1.18])[0], .0030)
        if i == 2: d = smin(d, elip(P, (0, L + .004, 0), (.0115, .016, .0115)), .006)
        return d
    return faz_sdf(f"antena{i}", f, (-.02, -.015, -.02), (.02, L + .028, .02), .0022, 1700, lambda v, n_, k: (mist(ESC * 1.2, V(.62, .36, .16), suave(.5, .62, k) + (i == 2) * .6 * suave(L * .7, L, v[:, 1])), .10, .45, .1), ao=.02)
def asas():
    def p(U, W0): fr = tab(U, [0, .12, .5, .85, 1], [-.018, -.040, -.050, -.015, .050]); tr = tab(U, [0, .12, .35, .6, .85, 1], [.03, .11, .205, .235, .165, .070]); return np.stack([U * .66, .010 * np.sin(W0 * 9) * U + .03 * U * U, fr + (tr - fr) * W0], -1)
    b = grade(p, 20, 7); r = None
    for i in range(16): m = Peca(b.v, b.f, b.n, b.cor, b.uv, np.tile([[i / 15, 1]], (len(b.v), 1))); r = m if r is None else r + m
    e = r.espelho(); e.uv2 = r.uv2 * V(1, -1); r = r + e; r.k0[:] = 0; return r
# ---------- lencinho de folha ----------
def folha(p, nu, nv, larg=None):
    """lâmina com duas faces (o shader não corta o verso). uv = da folha: x atravessa, y do cabo à ponta; uv2.x = balanço"""
    m = Peca.de(grade(p, nu, nv, False, 2e-3, 2e-3)); m.uv = m.uv[:, ::-1].copy(); m.uv2 = np.stack([m.uv[:, 1], 0 * m.uv[:, 0]], 1).astype(F); m.cor[:, 1] = .85; return m
def lenco():
    def volta(U, W0): a = U * 2 * np.pi; b = W0 * 2 * np.pi; r = .021 + .005 * np.sin(a * 3 + 1) + .0034 * np.sin(b * 4 + a * 5); return np.stack([np.sin(a) * (.122 + np.cos(b) * r), np.cos(a) * (.104 + np.cos(b) * r) - .012, -.232 + .030 * np.cos(a) + np.sin(b) * r * 1.25], -1)
    g = Peca.de(grade(volta, 73, 21, True)).fora(); g.uv = np.stack([np.abs(g.uv[:, 1] * 2 - 1), .10 + .5 * np.abs(g.uv[:, 0] * 2 - 1)], 1).astype(F); g.uv2[:] = 0; g.cor[:, 1] = .8
    def bib(U, W0): # babador: a folha dobrada cai do pescoço para o peito
        s = W0 * 2 - 1; w = .118 * (1 - U ** 1.5) * (1 + .10 * np.sin(U * 40)) ; x = s * w; y = -.095 - U * .135 + .020 * np.abs(s) * (1 - U) + .008 * np.sin(s * 9 + U * 4); z = -.262 - .034 * np.sin(np.clip(U * 1.5, 0, 1) * 1.57) + .085 * s * s * (1 - U * .5) + .035 * U; return np.stack([x, y, z], -1)
    def ponta(c, d, giro, comp, larg):
        d = nz(np.asarray(d, float)); lado = nz(np.cross(d, giro)); no = np.cross(lado, d)
        def q(U, W0): s = W0 * 2 - 1; w = larg * np.sin(np.pi * np.clip(U * .93 + .07, 0, 1) ** .8) ** .9 * (1 + .06 * np.sin(U * 46)); arc = -.35 * comp * U * U; return np.asarray(c) + d * (U * comp)[..., None] + lado * (s * w)[..., None] + no * (arc + .30 * w * s * s + .006 * np.sin(U * 13 + s * 3))[..., None]
        return folha(q, 29, 11)
    n = (.088, -.092, -.258); def_ = lambda P: smin(elip(P, n, (.025, .021, .022)), tubo(P, [(.070, -.100, -.262), (.104, -.080, -.248)], [.014, .016])[0], .008); no = bloco("nó", def_, (.03, -.14, -.31), (.14, -.04, -.20), .0045); no = no.simplifica(500); no.uv = np.stack([.5 + 0 * no.v[:, 0], .2 + (no.v[:, 1] + .11) * 4], 1).astype(F); no.uv2[:] = 0
    b = folha(bib, 31, 25); b.uv2[:, 0] *= .45; return g + b + no + ponta(n, (.75, -.55, .55), (0, 1, .3), .185, .046) + ponta(n, (.35, -.90, .25), (.4, .3, -1), .155, .040)
# ---------- velhice ----------
def f_beng(P):
    c = curva([(.052, .034, .0), (.040, .064, 0), (.006, .070, 0), (-.012, .036, 0), (0, -.04, .004), (.010, -.16, -.004), (-.004, -.30, .004), (.004, -.44, 0)], 40); d, t, w = tubo(P, c, [.0100, .0135, .0140, .0125, .0120, .0110, .0085, .0040]); d = d - .0022 * np.sin(t * 60) * np.exp(-((np.mod(t * 7, 1) - .5) / .2) ** 2)
    for i, u in enumerate((.36, .46, .55, .64, .73, .82)): a = i * 2.4; o = V(np.cos(a), .55, np.sin(a)); p0 = np.array([np.interp(u * 39, np.arange(40), c[:, k]) for k in range(3)]); d = smin(d, tubo(P, curva([p0, p0 + o * .016, p0 + o * .026 + V(0, .012, 0)], 6), [.0085, .0045, .0008])[0], .008)
    return d + .0006 * fbm(P, 60, 2)
def faz():
    M = {}; M["cabeca"] = c = faz_sdf("cabeça", f_cab, (-.20, -.15, -.50), (.20, .16, -.19), .0040, 17000, t_cab, CAB); M["capuz"] = faz_sdf("capuz", f_cap, (-.25, -.11, -.46), (.25, .20, -.02), .0042, 15000, t_cap); M["torax"] = t = faz_sdf("tórax", f_tor, (-.19, -.16, -.29), (.19, .15, .08), .0052, 7000, t_tor)
    for n, f, y, al, tt in (("braco", f_braco, -.15, 1300, t_mem(ESC * 1.1, PELE)), ("ante", f_ante, -.14, 1500, t_mem(PELE, V(.62, .38, .20))), ("mao", f_mao, -.09, 1700, t_mem(V(.60, .36, .18), V(.74, .48, .26))), ("femur", f_femur, -.16, 1200, t_mem(ESC, PELE * .8)), ("tibia", f_tibia, -.16, 1600, t_mem(PELE * .8, V(.55, .32, .16))), ("pe", f_pe, -.09, 1400, t_mem(V(.50, .28, .14), V(.62, .38, .2)))): M[n] = faz_sdf(n, f, (-.045, y, -.045), (.045, .035, .045), .0030, al, tt, ao=.03)
    M["elitro"] = elitro(); M["abdome"] = ab = abdome(); M["olho"] = olho(); M["palpebra"] = palpebra(); M["palpebra_baixo"] = palpebra(True); M["asas"] = asas(); M["lenco"] = lenco()
    for i in range(3): M[f"antena{i}"] = antena(i)
    # pelos: gola fofa no peito e na barriga do tórax; tufos brancos da velhice
    pe = lambda m, w, q, comp, r, d, s, **k: Peca.de(pelos(m, np.clip(w, 0, 1).astype(F), q, comp, r, d, s, **k)); y, z = t.v[:, 1], t.v[:, 2]; M["pelo_torax"] = pe(t, suave(.06, -.04, y) * .9 + np.exp(-((z + .22) / .05) ** 2), 950, .046, .0012, (0, -.25, .7), 2); v = c.v + CAB; M["pelo_cabeca"] = pe(c, .8 * suave(.07, .11, v[:, 1]) * suave(-.42, -.36, v[:, 2]) + .5 * suave(-.06, -.09, v[:, 1]) * suave(-.40, -.34, v[:, 2]), 420, .030, .0010, (0, .3, .6), 3)
    Q = np.abs(v[:, 0]); sob = np.exp(-(((v[:, 1] - .114) / .016) ** 2 + ((Q - .088) / .040) ** 2)); M["velho_sobr"] = pe(c, sob, 300, .062, .0015, lambda p, n: np.stack([np.sign(p[:, 0]) * .9, 0 * p[:, 0] - .55, 0 * p[:, 0] - .5], 1), 5, curva_=.9); M["velho_barba"] = pe(c, suave(-.066, -.084, v[:, 1]) * suave(-.37, -.40, v[:, 2]) * (Q < .045), 260, .080, .0014, (0, -1.6, -.1), 6, curva_=.6)
    a = M["antena1"]; M["velho_bigode1"] = pe(a, .05 + .95 * suave(.03, .12, a.v[:, 1]), 60, .040, .0011, (0, .5, 0), 7, curva_=.3); a = M["antena2"]; M["velho_bigode2"] = pe(a, .4 + .6 * suave(0, .08, a.v[:, 1]), 130, .070, .0011, (0, .7, 0), 8, curva_=.3)
    M["bengala"] = faz_sdf("bengala", f_beng, (-.06, -.46, -.05), (.08, .10, .05), .0032, 5000, lambda v, n, k: (mist(V(.30, .17, .09), V(.72, .50, .28), suave(.54, .72, k)) * (1 + .25 * ruido(v * V(1, .3, 1), 60)[:, None]), .05, .5, .05), ao=.03); return M
if __name__ == "__main__":
    t0 = time.time(); M = faz(); grava("vagalume_pisco", M); print(time.time() - t0, "s"); from boneco import euler, M4, leva
    def monta(ab=.9):
        l = [M["torax"], M["capuz"], M["lenco"], leva(M["cabeca"], M4(np.eye(3), CAB)), leva(M["abdome"], M4(euler((-.1, 0, 0)), ABD))]
        for s in (1, -1):
            L = np.diag([s, 1., 1., 1.]); l.append(leva(M["elitro"], L @ M4(euler((0, 1.0 * ab, 0)) @ euler((-.3 * ab, 0, 0)) @ euler((0, 0, .5 * ab)), ELI)))
            z = -nz(V(.50, .04, -.86)); x = nz(np.cross([0, 1, 0], z)); y = np.cross(z, x); O = L @ M4(np.stack([x, y, z], 1) * .076, OLHO); l.append(leva(M["olho"], O)); l.append(leva(M["palpebra"], O @ M4(euler((1.0, 0, 0))))); A = L @ M4(euler((-.25, 0, -.45)), (.040, .108, -.388))
            for i, (dy, r) in enumerate(((0, 0), (.105, .35), (.12, .35))): A = A @ M4(euler((r, 0, -.12)), (0, dy, 0)); l.append(leva(M[f"antena{i}"], A))
            for o, ns, ls, r in (((.090, -.085, -.185), ("braco", "ante", "mao"), (.115, .108), ((.5, 0, .5), (1.0, 0, -.4), (.2, 0, 0))), ((.102, -.097, -.090), ("femur", "tibia", "pe"), (.125, .130), ((.1, 0, 1.0), (-.3, 0, -.8), (.4, 0, 0))), ((.088, -.092, .010), ("femur", "tibia", "pe"), (.125, .130), ((-.7, 0, .8), (.2, 0, -.7), (.5, 0, 0)))):
                a = L @ M4(euler(r[0]), o); b = a @ M4(euler(r[1]), (0, -ls[0], 0)); c = b @ M4(euler(r[2]), (0, -ls[1], 0)); l += [leva(M[n], m) for n, m in zip(ns, (a, b, c))]
        return l
    ve(monta(), "/tmp/pisco.png", ((.55, .22, -1), (1, .15, .05), (.35, .5, 1)), 620, 1.3)
