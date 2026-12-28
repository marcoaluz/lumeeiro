"""Evolução do Lumeeiro -> construido/heroi_forma.bin (depois assar.gd). Peças que nascem de dentro da casca do herói:
chifre (com ramos e fio), elmo, ombreira, crista, quilha (élitro), manopla2, joelho, filigrana (lanterna), sol (ouro), asas2.
uv2 = (fio aceso 0..1, andamento ao longo da peça 0..1). k0.w = hora de crescer."""
from forja import *
def raiz(P, p0): return np.broadcast_to(np.asarray(p0, F), P.shape)
# ---------- chifre ----------
CHB, CHBR = H.CH, H.CHR
CHL = curva([(0, .045, -.49), (0, .118, -.612), (0, .262, -.728), (0, .455, -.795), (0, .665, -.778), (0, .84, -.668)], 40); CHLR = [.074, .061, .053, .048, .043, .037, .030, .020, .0025]
RAMOS = [ # curva do lado direito, raios, hora
    (curva([(.004, .330, -.758), (.060, .375, -.812), (.112, .455, -.842), (.128, .560, -.825)], 14), [.032, .026, .017, .002], .30),
    (curva([(.004, .560, -.790), (.070, .610, -.800), (.150, .690, -.770), (.188, .800, -.695), (.180, .905, -.600)], 18), [.034, .029, .023, .015, .002], .62)]
FARPAS = [(curva([(.002, .195, -.690), (.018, .205, -.735), (.026, .245, -.772)], 7), [.022, .013, .002], .15), (curva([(.115, .640, -.790), (.150, .655, -.832), (.165, .700, -.862)], 7), [.016, .010, .0015], .80)]
def ang(w): return np.arctan2(w[:, 0], -(w[:, 2] * .85 - w[:, 1] * .5)) # 0 = frente do arco
def f_chifre(P):
    Q = esp(P); d, t, w = tubo(P, CHL, CHLR); an = ang(w); a = suave(.10, .26, t) * (1 - suave(.80, 1, t)); d = d - .0034 * np.cos(an * 6) * a - .013 * np.exp(-(an / .20) ** 2) * suave(.12, .3, t) * (1 - suave(.88, 1, t)) - .006 * np.exp(-((np.abs(an) - np.pi) / .3) ** 2) * a
    for c, h, s in ((.115, .014, .018), (.165, .017, .020), (.215, .010, .014)): d = d - h * g_(t, c, s)
    d = d + .005 * g_(t, .14, .008) + .005 * g_(t, .19, .008)
    for c, r, _ in RAMOS: e, u, wr = tubo(Q, c, r); d = smin(d, e - .0016 * np.cos(np.arctan2(wr[:, 1], wr[:, 0] + wr[:, 2]) * 4) * (1 - suave(.7, 1, u)), .030)
    for c, r, _ in FARPAS: d = smin(d, tubo(Q, c, r)[0], .014)
    d = smax(d, -(P[:, 1] - .052 + (P[:, 2] + .49) * .55) - .0, .01); return d + .0009 * fbm(P, 38, 2)
def quadro2(c):
    t = np.gradient(c, axis=0); return nz(t)
def desce_chifre(v, n):
    Q = esp(v); d, t, w = tubo(v, CHL, CHLR); i = t * 39; tl = quadro2(CHL); tb = quadro2(CHB); I = lambda A: np.stack([np.interp(i, np.arange(40), A[:, k]) for k in range(3)], 1); a = I(tl); b = I(tb); an = np.arctan2(b[:, 1], b[:, 2]) - np.arctan2(a[:, 1], a[:, 2]); c, s = np.cos(an), np.sin(an); wy = w[:, 1] * s * 0 + w[:, 1] * c + w[:, 2] * s; wz = -w[:, 1] * s + w[:, 2] * c
    rl = np.interp(t, np.linspace(0, 1, 9), CHLR); rb = np.interp(t, np.linspace(0, 1, 9), CHBR); k = (rb * .93 / rl)[:, None]; B0 = I(CHB) + np.stack([w[:, 0], wy, wz], 1) * k; q = np.zeros(len(v), F) + .0
    for j, (c_, r, h) in enumerate(RAMOS + FARPAS):
        e, u, _ = tubo(Q, c_, r); m = suave(.02, .22, u) * (e < d + .02); u0 = float(tubo(np.array([c_[0]], F), CHL, CHLR)[1][0]); p0 = np.array([np.interp(u0 * 39, np.arange(40), CHB[:, kk]) for kk in range(3)], F); B0 = B0 * (1 - m[:, None]) + p0 * m[:, None]; q = np.where(m > .02, h, q)
    return B0, q
def c_chifre(v, n, k):
    c, t, _ = tubo(v, CHL, CHLR); R = .52 + .36 * suave(.15, .95, t) + .06 * ruido(v, 9) + .25 * suave(.56, .74, k)
    for r in RAMOS: e, u, _ = tubo(esp(v), r[0], r[1]); R = np.where(e < c, .62 + .34 * suave(.2, 1, u), R)
    return R, .45 * suave(.38, .22, k)
def fio_chifre(p):
    """marca a crista que acende"""
    v = p.v + H.CAB; d, t, w = tubo(v, CHL, CHLR); f = np.maximum(np.exp(-(ang(w) / .15) ** 2), .8 * np.exp(-((np.abs(ang(w)) - np.pi) / .13) ** 2)) * suave(.24, .32, t); s = t.copy()
    for c, r, h in RAMOS:
        e, u, wr = tubo(esp(v), c, r); ta = quadro2(c)[np.clip((u * (len(c) - 1)).astype(int), 0, len(c) - 1)]; fr = nz(np.cross(ta, [0, 1., 0])); fr = nz(np.cross(fr, ta)); fr = np.where(True, V(.35, -.2, -1.), fr); x = (nz(wr) * nz(fr - ta * (fr * ta).sum(1, keepdims=True))).sum(1); m = (e < d) & (u > .12); f = np.where(m, suave(.86, .985, x) * suave(.12, .3, u), f); s = np.where(m, .45 + .55 * u, s)
    p.uv2 = np.stack([f, s], 1).astype(F); p.uv = np.stack([ang(w) / 6.28318 + .5, t], 1).astype(F); return p
# ---------- elmo: asas de têmpora ----------
ELMO = [(curva([(.128, .062, -.445), (.168, .086, -.385), (.200, .132, -.325), (.216, .204, -.282), (.212, .286, -.262)], 16), [.018, .022, .019, .013, .0016], .15), (curva([(.144, .026, -.395), (.184, .040, -.338), (.216, .076, -.290), (.236, .130, -.262)], 14), [.015, .018, .013, .0015], .45)]
def f_elmo(P):
    Q = esp(P); d = 1.
    for c, r, _ in ELMO: d = smin(d, tubo(Q * V(1, 1, 1), c, r)[0], .012)
    d = smin(d, tubo(Q, curva([(.0, .148, -.470), (.045, .136, -.500), (.100, .112, -.498), (.150, .080, -.440)], 14), [.012, .013, .012, .010])[0], .012); return d + .0007 * fbm(P, 44, 2)
def desce_elmo(v, n):
    Q = esp(v); m = np.full(len(v), 9., F); B0 = Q * V(.55, .55, 1) + V(0, 0, .02); q = np.zeros(len(v), F)
    for c, r, h in ELMO: e, u, _ = tubo(Q, c, r); s = e < m; m = np.where(s, e, m); B0 = np.where((s & (e < .02))[:, None], c[0] * V(.62, .6, 1) + V(0, 0, .02) + (Q - c[0]) * .1, B0); q = np.where(s & (e < .02), h, q)
    B0 = B0.astype(F); B0[:, 0] *= np.where(v[:, 0] < 0, -1, 1); return B0, q
# ---------- ombreira (nó do lado, x > 0) ----------
OC, OR, OA = V(.176, -.030, -.178), V(.138, .128, .150), nz(V(.60, .80, .0)); BANDAS = [(-.1, .74, .016, .0), (.66, 1.12, .009, .28), (1.03, 1.52, .003, .50)] # começo, fim (ângulo desde o alto), folga, hora
ESP_O = [(curva([(.258, .070, -.190), (.306, .128, -.182), (.352, .212, -.130), (.372, .318, -.040)], 14), [.036, .028, .017, .0015], .55), (curva([(.262, .052, -.098), (.312, .092, -.055), (.356, .150, .012), (.380, .218, .090)], 12), [.027, .021, .012, .0014], .72)]
def coord_ombro(P): q = (P - OC) / OR; r = np.linalg.norm(q, axis=1) + 1e-6; p = q / r[:, None]; return (r - 1) * .138, np.arccos(np.clip(p @ OA, -1, 1)), np.arctan2(p[:, 2], (np.cross(p, OA)[:, 2]) * -1)
def f_ombro(P):
    e, th, az = coord_ombro(P); d = 1.
    for a, b, fo, _ in BANDAS:
        b = b + .055 * np.cos(az * 3 + .6) * (1 if fo > .002 else .5); s = np.clip((th - a) / (b - a), 0, 1.3); of = fo + .012 * s ** 3; x = np.abs(e - of) - .0058; x = smax(x, (th - b) * .135, .005); x = smax(x, (a - th) * .135, .005); x = smin(x, np.sqrt((e - of - .002) ** 2 + ((th - b + .045) * .135) ** 2) - .0085, .006); x = smin(x, np.sqrt((e - of - .003) ** 2 + ((th - b + .17) * .135) ** 2) - .0036, .006); k = np.cos(az * 11); x = smin(x, np.sqrt((e - of - .005) ** 2 + ((th - b + .11) * .135) ** 2 + ((1 - k) * .030) ** 2) - .0062, .004); d = smin(d, x, .003)
    d = d - .007 * np.exp(-((P[:, 2] - OC[2]) / .010) ** 2) * suave(1.45, 1.2, th) * suave(.02, .0, np.abs(e - .012)); d = smax(d, .138 - P[:, 0] - .25 * (P[:, 1] + .03), .006)
    for c, r, _ in ESP_O: e2, u, w = tubo(P, c, r); d = smin(d, e2 - .0016 * np.cos(np.arctan2(w[:, 1], w[:, 0]) * 5) * (1 - suave(.6, 1, u)) - .005 * g_(u, .22, .035) - .003 * g_(u, .30, .025), .016)
    return d + .0007 * fbm(P, 40, 2)
def desce_ombro(v, n):
    B0 = V(.140, .000, -.170) + (v - V(.24, .0, -.18)) * .20; e, th, _ = coord_ombro(v); q = np.zeros(len(v), F)
    for a, b, fo, h in BANDAS: q = np.where((th > a + .06) & (np.abs(e - fo) < .02), h, q)
    for c, r, h in ESP_O: e2, u, _ = tubo(v, c, r); q = np.where((e2 < .006) & (u > .12), h, q)
    return B0, q
# ---------- crista: lâminas dos dois lados do dorso ----------
CRI = [(-.262, .070, .072, .25), (-.196, .092, .100, .40), (-.126, .102, .124, .55), (-.060, .098, .100, .70)]
def lam_crista(i): z, x, h, q = CRI[i]; y = .165 - .30 * abs(z + .165) ** 1.3; return curva([(x, y - .025, z), (x + .012, y + h * .35, z + .010), (x + .030, y + h * .75, z + .045), (x + .044, y + h, z + .105)], 12), [.024, .021, .013, .0014], q
def f_crista(P):
    Q = esp(P); d = tubo(Q, curva([(.060, .118, -.300), (.088, .150, -.225), (.102, .166, -.140), (.098, .150, -.045), (.080, .125, .015)], 18), [.008, .014, .016, .014, .006])[0]
    for i in range(4): c, r, _ = lam_crista(i); w = Q * 1.; e, u, wv = tubo(Q, c, r); d = smin(d, e + .30 * np.abs(wv[:, 0]) * (1 - suave(.7, 1, u)), .016)
    return d + .0008 * fbm(P, 40, 2)
def desce_crista(v, n):
    B0 = v * V(.8, .55, .9) + V(0, .02, -.012); q = np.zeros(len(v), F); m = np.full(len(v), .012, F); sg = np.where(v[:, 0] < 0, -1, 1)
    for i in range(4): c, r, h = lam_crista(i); e, u, _ = tubo(esp(v), c, r); s = (e < m) & (u > .15); b = c[0] * V(.8, .72, 1); B0 = np.where(s[:, None], b * np.stack([sg, sg * 0 + 1, sg * 0 + 1], 1), B0); q = np.where(s, h, q)
    return B0, q
# ---------- quilhas do élitro ----------
def sup_elitro(U, v):
    U = np.asarray(U, float); v = np.asarray(v, float); a = v * 1.86; w = tab(U, [0, .05, .14, .32, .6, .82, .94, 1], [.105, .165, .207, .224, .206, .142, .078, .012]); hh = tab(U, [0, .05, .16, .4, .65, .85, 1], [.085, .118, .142, .150, .132, .092, .026]); y0 = .004 - .055 * U ** 2; x = w * np.sin(a) * (1 + .10 * np.exp(-((U - .10) / .08) ** 2) * np.exp(-((v - .55) / .16) ** 2)) + .0012; y = y0 + hh * np.cos(a) * np.where(a > 1.57, .55, 1); z = .012 + U * .535 - .018 * np.sin(a) * suave(.8, 1, U); q = np.stack([np.sin(a) / w, np.cos(a) / hh, .25 * (U - .35) / .3], -1); return np.stack([x, y, z], -1).astype(F), nz(q).astype(F)
QUI = []
def _quilhas():
    for v0, u0, u1, h, q in ((.29, .05, .90, .020, .0), (.60, .06, .93, .026, .15), (.955, .04, .97, .014, .3)):
        U = np.linspace(u0, u1, 30); C, N = sup_elitro(U, v0 + .02 * np.sin(U * 6)); QUI.append((C + N * .004, np.interp(U, [u0, u0 + .1, .5, u1], [.004, .009, .010, .004]), q, h, C + N * h, N))
_quilhas(); ESP_E = []
for v0, us, hs in ((.60, (.20, .36, .52, .67, .80), (.050, .068, .076, .064, .046)), (.29, (.30, .47, .63, .77), (.034, .044, .042, .032))):
    for u, h in zip(us, hs): C, N = sup_elitro(u, v0 + .02 * np.sin(u * 6)); ESP_E.append((curva([C + N * .002, C + N * (h * .5 + .012) + V(0, 0, h * .30), C + N * (h * .80 + .012) + V(0, 0, h * 1.05)], 8), [.017, .011, .0013], .35 + .45 * u))
Cp, Np = sup_elitro(.93, .50); Cq, _ = sup_elitro(.985, .5); ESP_E.append((curva([Cp - V(0, .004, 0), Cq + V(.004, .004, .02), Cq + V(.016, .020, .090), Cq + V(.034, .058, .165)], 12), [.030, .024, .014, .0014], .6)); Cr, _ = sup_elitro(.80, .97); ESP_E.append((curva([Cr, Cr + V(.026, -.012, .040), Cr + V(.050, .004, .110)], 9), [.018, .012, .0013], .75))
def f_quilha(P):
    d = 1.
    for c, r, _, h, c2, N in QUI: d = smin(d, tubo(P, c, r)[0], .006); d = smin(d, tubo(P, (c + c2) / 2, r * .62)[0], .006); d = smin(d, tubo(P, c2, r * .34)[0], .005)
    for c, r, _ in ESP_E: d = smin(d, tubo(P, c, r)[0], .012)
    return d + .0006 * fbm(P, 46, 2)
def desce_quilha(v, n):
    m = np.full(len(v), 9., F); B0 = v.copy(); q = np.zeros(len(v), F)
    for c, r, h, _, c2, N in QUI: e, u, w = tubo(v, c, r); s = e < m; m = np.where(s, e, m); i = u * (len(c) - 1); ax = v - w; Ni = np.stack([np.interp(i, np.arange(len(c)), N[:, k]) for k in range(3)], 1); B0 = np.where(s[:, None], ax - Ni * .016 + w * .1, B0); q = np.where(s, h + .25 * u, q)
    for c, r, h in ESP_E: e, u, _ = tubo(v, c, r); s = (e < .004) & (u > .12); N = nz(c[-1] - c[0]); B0 = np.where(s[:, None], c[0] - V(.0, .014, 0) - N * .01, B0); q = np.where(s, h, q)
    return B0, q
# ---------- manopla e joelho ----------
def f_manopla2(P):
    y = P[:, 1]; r = np.sqrt((P[:, 0] - .004) ** 2 + P[:, 2] ** 2); an = np.arctan2(P[:, 2], P[:, 0]); R = tab(np.clip(y, -.16, .05), [-.16, -.12, -.05, .0, .05], [.036, .045, .053, .060, .074]); e = r - R; d = np.abs(e) - .0050; lim = np.abs(an) - (1.75 - 2.2 * np.abs(y + .05)); d = smax(d, lim * .045, .008); d = smax(d, y - .040 + .35 * np.abs(P[:, 2]), .006); d = smax(d, -y - .140 + .30 * np.abs(P[:, 2]), .006)
    d = smin(d, smax(np.sqrt(e ** 2 + (y - .036 + .35 * np.abs(P[:, 2])) ** 2) - .0075, lim * .045, .008), .008); d = smin(d, smax(np.sqrt(e ** 2 + (y + .136 - .30 * np.abs(P[:, 2])) ** 2) - .0065, lim * .045, .008), .008); d = d - .010 * np.exp(-(P[:, 2] / .007) ** 2) * (P[:, 0] > 0) * suave(-.135, -.11, y) * suave(.035, .01, y)
    for c, rr in ((curva([(.056, .010, 0), (.086, .040, .004), (.104, .088, .012), (.100, .140, .026)], 10), [.019, .015, .009, .0012]), (curva([(.052, -.045, 0), (.086, -.030, .004), (.112, .006, .010)], 9), [.017, .011, .0012]), (curva([(.046, -.095, 0), (.074, -.086, .003), (.098, -.058, .008)], 9), [.014, .009, .0012])): d = smin(d, tubo(P, c, rr)[0], .012)
    return d + .0007 * fbm(P, 50, 2)
def f_joelho(P):
    e = elip(P, (0, .000, -.004), (.030, .040, .032)); d = smax(np.abs(e) - .0045, P[:, 2] - .010, .006); d = smin(d, tubo(P, curva([(0, .022, -.022), (0, .056, -.034), (0, .098, -.034), (0, .140, -.018)], 10), [.018, .014, .009, .0012])[0], .012); d = smin(d, tubo(P, curva([(0, -.010, -.030), (0, -.06, -.022), (0, -.125, -.014)], 10), [.012, .010, .0022])[0], .010); return d + .0006 * fbm(P, 50, 2)
# ---------- filigrana da lanterna ----------
def sup_abd(U, W0, sobe=0.):
    U = np.asarray(U, float); a = np.asarray(W0, float) * 2 * np.pi; R = tab(np.clip(U, 0, 1), [0, .12, .35, .6, .78, .9, .97, 1], [.70, .93, 1, .93, .74, .50, .24, .0]); r = R * 1.036; x = np.sin(a) * .172 * r; y = np.cos(a) * .132 * r * np.where(np.cos(a) < 0, 1.06, .95) - .012 - .075 * U ** 1.8; P = np.stack([x, y, U * .475 - .01 * np.cos(a) * U], -1); n = nz(np.stack([np.sin(a) / .172, np.cos(a) / .132, 2.6 * (U - .30) * 1.6 * (U > .3) + 0 * a], -1)); return (P + n * sobe).astype(F)
FIL = []; CONTA = []
def _filigrana():
    L = 7; so = .007; z = np.linspace(0, 1, 66)
    for u, r in ((.275, .0088), (.305, .0042), (.575, .0046), (.865, .0062)): FIL.append((sup_abd(np.full(66, u), z, so), [r, r]))
    for k in range(L):
        c = (k + .5) / L
        for s in (1, -1): # ogivas: sobem juntas, abrem e fecham em ponta
            u = np.linspace(.29, .865, 40); a = np.where(u < .575, np.clip(np.sin((u - .29) / .285 * np.pi / 2), 0, 1) ** .8, np.clip(np.cos((u - .575) / .29 * np.pi / 2), 0, 1) ** .8); FIL.append((sup_abd(u, c + s * a * .5 / L, so), [.0052, .0044, .0050, .0044, .0050]))
            n = 34; t = np.linspace(0, 1, n); th = t * 7.4; rr = .066 * (1 - t) ** .8 + .008; U = .455 - .012 + rr * np.cos(th + .35) * 1.25; W = c + s * (.0 + .052 * (1 - np.exp(-t * 5)) * .55 + rr * np.sin(th + .35) * .42); FIL.append((sup_abd(U, W, so - .001), [.0040, .0034, .0030, .0052]))
            t = np.linspace(0, 1, 22); FIL.append((sup_abd(.60 + .17 * t, c + s * (.034 * np.sin(t * 3.14) * (1 - .3 * t)), so - .001), [.0024, .0036, .0024]))
        CONTA.append((sup_abd(.575, k / L, so + .003), .0120)); CONTA.append((sup_abd(.335, c, so + .002), .0095)); CONTA.append((sup_abd(.865, c, so + .002), .0085)); CONTA.append((sup_abd(.800, c, so), .0062))
    b = sup_abd(1., 0.)
    for k in range(4): a = k * np.pi / 2 + .785; o = V(np.sin(a), np.cos(a), 0); FIL.append((curva([sup_abd(.875, a / 6.28318, so), b + o * .046 + V(0, 0, .006), b + o * .040 + V(0, 0, .050), b + o * .010 + V(0, 0, .082), b + o * .002 + V(0, 0, .118)], 16), [.0050, .0075, .0065, .0052, .0014]))
_filigrana()
def f_filigrana(P):
    d = np.full(len(P), 1., F)
    for c, r in FIL: d = smin(d, tubo(P, c, r)[0], .0045)
    for c, r in CONTA: d = smin(d, np.linalg.norm(P - c, axis=1) - r, .005)
    return d
# ---------- sol: raios da armadura de ouro, atrás da cabeça ----------
RAIOS = []
for i, a in enumerate(np.linspace(.52, 2.05, 8)): L = .150 if i % 2 == 0 else .092; o = V(np.sin(a), np.cos(a), 0); b = V(0, .015, -.045) + o * V(.205, .150, 0); RAIOS.append((np.array([b, b + o * L * .5 + V(0, 0, .02), b + o * L + V(0, 0, .055)], F), [.0125, .0085, .0012] if i % 2 == 0 else [.009, .006, .0012], .15 + .09 * i))
def f_sol(P):
    Q = esp(P); a = np.linspace(.36, 2.2, 30); c = np.stack([np.sin(a) * .208, np.cos(a) * .153 + .015, 0 * a - .045 + .015 * np.sin(a)], 1); d = tubo(Q, c, [.004, .0095, .0095, .004])[0]; c2 = c + np.stack([np.sin(a) * .020, np.cos(a) * .020, 0 * a + .006], 1); d = smin(d, tubo(Q, c2, [.002, .005, .005, .002])[0], .008)
    for r in RAIOS: e, u, w = tubo(Q, r[0], r[1]); d = smin(d, e + .35 * np.abs(w[:, 2]), .008)
    return d + .0004 * fbm(P, 60, 2)
def asa2(comp=1.02, nu=34, nv=11, copias=12):
    """asa de trás, com cauda: a segunda ponta. uv2.y = ±3 (terceiro par no shader)"""
    def p(U, W0):
        fr = tab(U, [0, .12, .5, .85, 1], [-.018, -.03, -.02, .06, .17]); tr = tab(U, [0, .12, .30, .46, .58, .68, .80, 1], [.03, .13, .235, .30, .46, .40, .285, .21]); z = fr + (tr - fr) * W0; x = U * comp - .16 * np.clip(z - .28, 0, 1); return np.stack([x, .012 * np.sin(W0 * 9) * U + .02 * U * U - .10 * np.clip(z - .2, 0, 1), z], -1)
    b = grade(p, nu, nv); r = None
    for i in range(copias): m = Peca(b.v, b.f, b.n, b.cor, b.uv, np.tile([[i / max(copias - 1, 1), 3]], (len(b.v), 1))); r = m if r is None else r + m
    e = r.espelho(); e.k0[:] = 0; e.uv2 = r.uv2 * V(1, -1); return r + e
def faz():
    M = {}; C0 = H.CAB; t0 = time.time(); ouro = lambda a, b=.0: (lambda v, n, k: (a + .22 * suave(.55, .75, k) + .05 * ruido(v, 10), .5 * suave(.40, .22, k)))
    p = bloco("chifre", f_chifre, (-.24, .03, -.92), (.24, .96, -.40), .0050, c_chifre, alvo=20000, desce=desce_chifre, pivo=C0); M["forma_chifre"] = fio_chifre(p)
    M["forma_elmo"] = bloco("elmo", f_elmo, (-.31, -.09, -.56), (.31, .32, -.18), .0045, ouro(.62), alvo=9000, desce=desce_elmo, pivo=C0)
    p = bloco("ombro", f_ombro, (.10, -.20, -.36), (.43, .36, .13), .0042, ouro(.55), alvo=20000, desce=desce_ombro); M["forma_ombro"] = p
    M["forma_crista"] = bloco("crista", f_crista, (-.20, .07, -.34), (.20, .32, .09), .0044, ouro(.58), alvo=12000, desce=desce_crista)
    M["forma_quilha"] = bloco("quilha", f_quilha, (-.03, -.13, -.02), (.33, .27, .78), .0042, ouro(.72), alvo=16000, desce=desce_quilha, pivo=H.ELI)
    M["forma_manopla"] = bloco("manopla", f_manopla2, (-.05, -.16, -.09), (.13, .16, .09), .0036, ouro(.60), alvo=8000, desce=lambda v, n: (v * V(.45, 1, .45) * V(1, .9, 1), 0.)); M["forma_joelho"] = bloco("joelho", f_joelho, (-.05, -.14, -.06), (.05, .16, .04), .0034, ouro(.62), alvo=4500, desce=lambda v, n: (v * V(.25, .25, .25), 0.))
    p = bloco("filigrana", f_filigrana, (-.22, -.27, .08), (.22, .16, .64), .0028, lambda v, n, k: (.93 + .05 * ruido(v, 12), 0.), ao=.02, alvo=27000, erro=.01, desce=lambda v, n: (np.concatenate([v[:, :2] * V(.90, .90) + V(0, -.006), np.minimum(v[:, 2:], .43 + .1 * (v[:, 2:] - .43)) * .97], 1) * (1 - suave(.44, .50, v[:, 2:]) * V(1, 1, 0)) + V(0, -.087, 0) * suave(.44, .50, v[:, 2:]), .7 * suave(.12, .56, v[:, 2]))); p.uv2 = np.stack([0 * p.v[:, 0], p.v[:, 2] / .56], 1).astype(F); M["forma_filigrana"] = p
    M["forma_sol"] = bloco("sol", f_sol, (-.40, -.14, -.10), (.40, .36, .06), .0042, lambda v, n, k: (.93, 0.), alvo=9000, desce=lambda v, n: (v * V(.7, .6, 1) + V(0, .01, -.02), suave(.35, 2.1, np.arctan2(np.abs(v[:, 0]), v[:, 1] - .015)) * .6)); M["forma_asas"] = asa2()
    print("total", time.time() - t0, "s"); return M
if __name__ == "__main__":
    M = faz(); grava("heroi_forma", M)
    from boneco import *
    q = quadros(1.0); l = heroi(q); on = {"forma_chifre": "cabeca", "forma_elmo": "cabeca", "forma_ombro": "lado", "forma_crista": "torax", "forma_quilha": "elitro", "forma_manopla": "manopla", "forma_joelho": "tibia", "forma_filigrana": "abdome", "forma_sol": "torax"}
    for k, o in on.items():
        for m in q[o]: l.append(leva(M[k], m))
    ve(l, "/tmp/forma.png", ((.9, .25, -1), (1, .15, .05), (.35, .5, 1)), 620, 1.15); q = quadros(.62); l = heroi(q)
    for k, o in on.items():
        for m in q[o]: p = Peca(M[k].v + M[k].k0[:, :3], M[k].f, nz(M[k].k1[:, :3]), M[k].cor); l.append(leva(p, m))
    ve(l, "/tmp/forma0.png", ((.9, .25, -1), (1, .15, .05), (.35, .5, 1)), 420, 1.15)
