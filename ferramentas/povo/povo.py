"""Povo da colônia e o ovo -> construido/povo_colonia.bin. Cada besouro é UMA malha (até ~9 mil triângulos) mais as asas; a pose sai do shader povo_corpo.gdshader.
cor = película, oclusão, tecido, curvatura (a do herói); uv = do olho, da lanterna ou do élitro; uv2 = (livre, matéria: 0 casca 1 olho 2 lanterna 3 pano)
k0 = pivô 1 + parte (0 corpo 1 cabeça 2 antena 3 4 5 pernas 6 élitro 8 abdome); k1 = pivô 2 + peso do 2º osso. Origem no chão, entre as patas; frente = -Z."""
from forja import *; from boneco import euler, M4, leva
Y0 = .30
TIPOS = { # cabeça, olho, largura e comprimento do corpo, chifre, película, pescoço (z), perna, lanterna
    "pai": dict(cab=1.08, olho=.060, lar=1.12, comp=1.06, chifre="pai", R=.26, perna=1.06, lan=1.),
    "mae": dict(cab=1.02, olho=.068, lar=1.04, comp=1.0, chifre="mae", R=.80, perna=1.0, lan=1.06),
    "irmao": dict(cab=1.04, olho=.068, lar=.92, comp=.92, chifre="irmao", R=.60, perna=1.05, lan=.95),
    "irma": dict(cab=1.10, olho=.076, lar=.90, comp=.86, chifre="irma", R=.42, perna=.98, lan=1.),
    "filhote": dict(cab=1.42, olho=.086, lar=.90, comp=.66, chifre="filhote", R=.54, perna=.74, lan=1.18)}
def rig(p, parte, piv=(0, 0, 0), piv2=(0, 0, 0), peso=0., mat=0, livre=0.):
    m = len(p.v); u = np.ones((m, 1), F); p.k0 = np.concatenate([np.tile(np.asarray(piv, F), (m, 1)), u * parte], 1); p.k1 = np.concatenate([np.tile(np.asarray(piv2, F), (m, 1)), np.broadcast_to(np.asarray(peso, F).reshape(-1, 1), (m, 1))], 1); p.uv2 = np.stack([np.zeros(m) + livre, np.zeros(m) + mat], 1).astype(F); return p
def chifres(t, k):
    """[(curva, raios)] no referencial da cabeça (centro na origem)"""
    e = lambda p: curva(np.asarray(p, float) * k, 18)
    return {"pai": [(e([(0, .06, -.07), (0, .15, -.17), (0, .30, -.25), (0, .46, -.25), (0, .60, -.17)]), np.array([.062, .046, .036, .026, .003]) * k), (e([(.004, .33, -.255), (.06, .40, -.28), (.10, .50, -.25)]), np.array([.026, .018, .002]) * k)],
            "mae": [(e([(.050, .095, -.06), (.085, .165, -.075), (.080, .235, -.055), (.045, .285, -.030)]), np.array([.026, .021, .013, .002]) * k)],
            "irmao": [(e([(0, .07, -.08), (0, .15, -.165), (0, .26, -.20), (0, .35, -.17)]), np.array([.044, .032, .023, .003]) * k), (e([(.003, .22, -.195), (.035, .265, -.215), (.050, .32, -.20)]), np.array([.016, .010, .0015]) * k)],
            "irma": [(e([(0, .08, -.08), (0, .145, -.13), (0, .215, -.135), (0, .262, -.10)]), np.array([.034, .025, .016, .002]) * k)],
            "filhote": [(e([(0, .085, -.055), (0, .125, -.085), (0, .160, -.085)]), np.array([.030, .022, .010]) * k)]}[t]
def besouro(nome, q):
    k, lar, comp = q["cab"], q["lar"], q["comp"]; Y = Y0 * q["perna"]; ZC = -.30 * comp - .085 * k; CB = V(0, Y + .045 * k + .01, ZC); NE = V(0, Y + .03, -.27 * comp); ro = q["olho"] * k ** .4; OL = V(.080 * k, .010 * k, -.062 * k); out = []; R0 = q["R"]
    cor = lambda b=0.: (lambda v, n, c: (R0 + .10 * ruido(v, 9) + .22 * suave(.56, .74, c) + b, .55 * suave(.40, .22, c)))
    ch = chifres(q["chifre"], k)
    def f_cab(P):
        Q = esp(P); d = elip(Q, (0, .002, .0), V(.128, .112, .118) * k); d = smin(d, elip(Q, (0, -.036 * k, -.082 * k), V(.074, .058, .068) * k), .045); d = smin(d, elip(Q, V(.070, -.052, -.052) * k, V(.046, .040, .052) * k), .035); d = smin(d, tubo(Q, curva(V(.012, .088, -.098) * k + np.array([(0, 0, 0), (.055, .012, .010), (.108, -.010, .045), (.122, -.048, .085)], F) * k, 12), np.array([.012, .017, .017, .007]) * k)[0], .016)
        d = smax(d, -elip(Q, OL, V(1, 1, 1) * ro * 1.06), .008); d = smax(d, -tubo(Q, curva(np.array([(0, -.062, -.146), (.026, -.058, -.138), (.048, -.044, -.122), (.060, -.026, -.110)], F) * k, 10), np.array([.0062, .0060, .0048, .0016]) * k)[0], .004)
        for c, r in ch:
            e, u, w = tubo(Q, c, r); d = smin(d, e - .007 * k * g_(u, .20, .05) * (nome != "filhote"), .026 * k)
        return d
    p = bloco(nome + " cabeça", f_cab, V(-.17, -.13, -.32) * k, V(.17, .64 if nome == "pai" else .36, .13) * k, .0075 * k, cor(), ao=.07, alvo=2700, erro=.02); p.v = p.v + CB; out.append(rig(p, 1, NE))
    for s in (1, -1): # olhos
        o = Peca.de(H.olho()).simplifica(260, .05, .5, 0, True); z = -nz(V(.52 if nome != "filhote" else .44, .06, -.86)); x = nz(np.cross([0, 1, 0], z)); m = np.diag([s, 1., 1., 1.]) @ M4(np.stack([x, np.cross(z, x), z], 1) * ro, OL); o = leva(o, m); o.v = o.v + CB; o.cor[:] = V(.5, 1, 0, .5); o.uv[:, 0] *= s; out.append(rig(o, 1, NE, mat=1))
    # antenas: haste e leque de três dedos (o filhote tem uma bolinha grande demais)
    for s in (1, -1):
        b = V(.046 * k * s, .082 * k, -.088 * k) + CB; L = 1.0 if nome != "filhote" else 1.15; c = curva([b, b + V(.035 * s, .060, -.050) * L, b + V(.090 * s, .105, -.060) * L, b + V(.150 * s, .120, -.030) * L], 12); fim = c[-1]
        def f_ant(P):
            d = tubo(P, c, [.0095, .0075, .0070])[0]
            if nome == "filhote": return smin(d, elip(P, fim, (.024, .024, .024)), .008)
            for i, a in enumerate(((.055, .038, .030), (.066, .008, .044), (.060, -.022, .050))): d = smin(d, tubo(P, [fim, fim + V(a[0] * s, a[1], a[2])], [.006, .0085])[0], .004)
            return d
        p = bloco("antena", f_ant, np.minimum(b, fim) - .075, np.maximum(b, fim) + V(.09, .06, .08), .0062, cor(.18), alvo=230, erro=.1); out.append(rig(p, 2, b, NE, 1.))
    # tórax com ombros marcados
    def f_tor(P):
        Q = esp(P); q_ = Q - V(0, Y, 0); d = elip(q_, V(0, .022, -.135) * V(1, 1, comp), V(.200 * lar, .150, .165 * comp)); d = smin(d, elip(q_, V(.115 * lar, -.005, -.15 * comp), V(.105, .040, .110 * comp)), .05); a = np.sqrt((q_[:, 0] / (.196 * lar)) ** 2 + ((q_[:, 1] - .02) / .146) ** 2); d = smin(d, np.sqrt(((a - 1) * .165) ** 2 + (q_[:, 2] + .015) ** 2) - .012, .02); d = d + .008 * np.exp(-(Q[:, 0] / .010) ** 2) * suave(.05, .1, q_[:, 1])
        if nome in ("pai", "irmao"): d = smin(d, tubo(q_, curva(np.array([(.17 * lar, .02, -.12 * comp), (.235 * lar, .035, -.09 * comp), (.285 * lar, .080, -.02)], F), 8), [.032, .022, .002])[0], .03)
        return d
    out.append(rig(bloco("tórax", f_tor, (-.36, Y - .17, -.34), (.36, Y + .20, .05), .0085, cor(), ao=.08, alvo=1300, erro=.03), 0))
    # abdome-lanterna
    la = q["lan"]; ZA = .20 * comp
    def f_abd(P):
        q_ = (P - V(0, Y - .035, ZA)) / V(.168 * lar * la, .128 * la, .30 * comp * la ** .5); r = np.linalg.norm(q_, axis=1); U = np.clip((q_[:, 2] + 1) / 2, 0, 1); s = np.mod(U * 7, 1); return (r - 1) * .125 + .006 * np.exp(-(np.minimum(s, 1 - s) / .06) ** 2)
    p = bloco("abdome", f_abd, (-.24, Y - .20, ZA - .36 * comp), (.24, Y + .13, ZA + .36 * comp), .0095, lambda v, n, c: (.5, 0.), alvo=1100, erro=.03); q_ = (p.v - V(0, Y - .035, ZA)) / V(1, 1, .30 * comp * la ** .5); p.uv = np.stack([np.clip((q_[:, 2] + 1) / 2, 0, 1), np.arctan2(p.v[:, 0], p.v[:, 1] - Y + .035) / 6.28318 + .5], 1).astype(F); out.append(rig(p, 8, (0, Y + .02, -.02), mat=2))
    # élitros
    for s in (1, -1):
        def f_eli(P):
            Q = P * V(s, 1, 1); q_ = Q - V(0, Y - .018, ZA - .01); e = elip(q_, (0, 0, 0), V(.208 * lar, .182, .305 * comp)); an = np.arctan2(q_[:, 0], q_[:, 1]); d = np.abs(e + .0035 * np.cos(an * 22) * (e > -.004)) - .0082; d = smax(d, -Q[:, 0] + .002, .006); return smax(d, -(Q[:, 1] - Y + .045), .010)
        p = bloco("élitro", f_eli, np.minimum(V(0, Y - .07, ZA - .33 * comp), V(s * .26, 9, 9)), np.maximum(V(0, Y + .19, ZA + .33 * comp), V(s * .26, -9, -9)), .0078, lambda v, n, c: (R0 + .30 * np.exp(-((np.abs(v[:, 0]) - .10) / .035) ** 2) + .25 * suave(.56, .72, c), 0.), alvo=900, erro=.03); p.uv = np.stack([np.clip((p.v[:, 2] - ZA + .3) / .6, 0, 1), np.abs(p.v[:, 0]) / .24], 1).astype(F); out.append(rig(p, 6, V(.05 * s, Y + .125, -.045 * comp)))
    # pernas: do quadril ao joelho e ao pé, no chão
    pe = q["perna"]
    for parte, zq, xj, zj, xp, zp, r in ((3, -.215 * comp, .225, -.30 * comp, .245, -.42 * comp, 1.0), (4, -.085 * comp, .275, -.07 * comp, .330, -.055 * comp, .95), (5, .045 * comp, .255, .13 * comp, .310, .27 * comp, 1.05)):
        for s in (1, -1):
            a = V(.120 * lar * s, Y - .095, zq); j = V(xj * lar ** .5 * s, Y * .66, zj); b = V(xp * lar ** .5 * s, .018, zp); w_ = .5 * (a + j) + V(0, .012, 0); fr = nz(V(.35 * s, 0, -1.)) * .045 * pe
            def f_per(P):
                g = 1.25 if nome == "filhote" else 1.; d = tubo(P, curva([a, w_, j], 8), np.array([.030, .035, .021]) * r * g)[0]; d = smin(d, tubo(P, curva([j, .5 * (j + b) + V(.006 * s, 0, 0), b + V(0, .012, 0)], 8), np.array([.020, .019, .014]) * r * g)[0], .008); d = smin(d, tubo(P, [b, b + fr], np.array([.0155, .0085]) * g)[0], .008); return smin(d, tubo(P, [j + V(0, .004, 0), j + V(.020 * s, .034, .006)], [.013, .0015])[0], .008)
            mn = np.min([a, j, b, b + fr], 0) - .05; mx = np.max([a, j, b], 0) + .055; p = bloco("perna", f_per, mn, mx, .0095, cor(.12), alvo=190, erro=.1); t = tubo(p.v, [a, j, b], [.02, .02])[1]; out.append(rig(p, parte, a, j, suave(.42, .58, t)))
    # volta de pano no pescoço: o mesmo tecido da echarpe do herói
    def volta(U, W0): a = U * 6.28318; b = W0 * 6.28318; r = .024 + .006 * np.sin(a * 3 + 1) + .003 * np.sin(b * 3 + a * 4); return np.stack([np.sin(a) * (.128 * lar ** .5 * k ** .3 + np.cos(b) * r), Y + .022 + np.cos(a) * (.112 * k ** .3 + np.cos(b) * r), -.285 * comp + np.sin(b) * r * 1.3 + .015 * np.cos(a)], -1)
    g = Peca.de(grade(volta, 33, 8, True)).fora(); g.uv = np.stack([.1 + .8 * np.abs(g.uv[:, 1] * 2 - 1), .06 + .42 * np.abs(g.uv[:, 0] * 2 - 1)], 1).astype(F); g.cor[:] = V(.5, .85, 1, .5); out.append(rig(g, 0, mat=3))
    r = None
    for p in out: r = p if r is None else r + p
    print(nome, len(r.f), "tri", flush=True); return r
def asas():
    def p(U, W0): fr = tab(U, [0, .12, .5, .85, 1], [-.018, -.040, -.055, -.018, .050]); tr = tab(U, [0, .12, .35, .6, .85, 1], [.03, .11, .22, .25, .175, .070]); return np.stack([U * .72, .03 * U * U, fr + (tr - fr) * W0], -1)
    b = grade(p, 8, 4); r = None
    for i in range(6): m = Peca(b.v, b.f, b.n, b.cor, b.uv, np.tile([[i / 5, 1]], (len(b.v), 1))); r = m if r is None else r + m
    e = r.espelho(); e.uv2 = r.uv2 * V(1, -1); r = r + e; r.k0[:] = 0; return r
def ovo():
    """casca: uv = (altura 0..1, volta 0..1); o shader racha e abre em pétalas"""
    def p(U, W0): t = U * np.pi; a = W0 * 6.28318; r = .40 * np.sin(t) * (1 + .16 * np.cos(t)); return np.stack([np.sin(a) * r, .12 + .60 * (1 - np.cos(t)), np.cos(a) * r], -1)
    m = Peca.de(grade(p, 49, 85, True)).fora(); m.cor[:, 1] = .45 + .55 * suave(.0, .35, m.uv[:, 0]); m.cor[:, [0, 2, 3]] = .5; return m
def ninho():
    g = np.random.default_rng(4); la = []
    for i in range(26): a = i / 26 * 6.28 + g.uniform(-.1, .1); r = g.uniform(.42, .66); la.append((V(np.cos(a) * r, g.uniform(.05, .16), np.sin(a) * r), euler((g.uniform(-.5, .5), -a + 1.57 + g.uniform(-.5, .5), g.uniform(-.5, .5))).astype(F), V(g.uniform(.10, .19), .012, g.uniform(.022, .040))))
    def f(P):
        r = np.sqrt(P[:, 0] ** 2 + P[:, 2] ** 2); d = np.sqrt((r - .50) ** 2 + ((P[:, 1] - .05) * 1.2) ** 2) - .15 + .045 * fbm(P, 7, 3); d = smin(d, elip(P, (0, .02, 0), (.52, .10, .52)), .06)
        for c, R, h in la: q = np.abs((P - c) @ R) - h; d = smin(d, np.linalg.norm(np.maximum(q, 0), axis=1) + np.minimum(q.max(1), 0) - .006, .012)
        return d
    p = bloco("ninho", f, (-.86, -.12, -.86), (.86, .34, .86), .016, None, ao=.08, alvo=5200, erro=.03); p.uv2[:] = 0; return p
if __name__ == "__main__":
    M = {n: besouro(n, q) for n, q in TIPOS.items()}; M["asas"] = asas(); M["ovo"] = ovo(); M["ninho"] = ninho(); grava("povo_colonia", M, True)
    l = []; x = 0.
    for n, d, e in (("pai", 0, 1.3), ("mae", 1.0, 1.2), ("irmao", 1.9, 1.05), ("irma", 2.65, .9), ("filhote", 3.25, .62)): l.append(leva(Peca(M[n].v, M[n].f, M[n].n, M[n].cor), M4(euler((0, .5, 0)), (-d * 1.0, 0, 0), e)))
    ve(l, "/tmp/povo.png", ((0, .25, -1),), 1100, 1.25); ve([M["filhote"]], "/tmp/fil.png", ((.5, .2, -1), (1, .15, .1), (-.4, .5, 1)), 420, 1.2)
