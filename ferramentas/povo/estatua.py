"""Estátua do Lumeeiro -> construido/estatua_ambar.bin. Esculpida de um bloco só, com a luz já calculada por dentro do âmbar.
corpo: cor = (luz que chega do peito, oclusão, quão fino é, curvatura); uv = (luz que chega da lanterna, distância ao peito 0..1); uv2 livre.
Uso: python3 estatua.py [passo]. Unidades do herói no molde; ESC leva para as do mundo (9 de altura). Sai virada para +Z, de onde vem o caminho."""
from forja import *; from boneco import euler, M4, leva
import heroi_forma as HF
TH = 1.02; C = V(0, .52, 0); RB = euler((TH, 0, 0)); MB = M4(RB, C); ESC = 5.23; PEITO = V(0, .60, -.10)
def aponta(o, a, polo=(0, 0, -1)): y = nz(np.asarray(o, float) - np.asarray(a, float)); x = nz(np.cross(y, polo)); return np.stack([x, y, np.cross(x, y)], 1)
def ik(o, a, l1, l2, polo):
    o, a = np.asarray(o, float), np.asarray(a, float); d = a - o; D = min(np.linalg.norm(d), l1 + l2 - .002); d = nz(d); c = (l1 * l1 + D * D - l2 * l2) / (2 * l1 * D); p = np.asarray(polo, float); p = nz(p - d * (p @ d)); return o + d * l1 * c + p * l1 * max(0, 1 - c * c) ** .5, o + d * D
def noc(p): return (MB @ np.append(np.asarray(p, float), 1))[:3]
PARTES = [] # (função, matriz 4x4 com escala uniforme, centro e raio locais que a contêm, k da fusão)
def poe(f, m, c, r, k=.022):
    s = np.linalg.norm(m[:3, 0]); mi = np.linalg.inv(m); PARTES.append((f, mi, s, (m @ np.append(np.asarray(c, float), 1))[:3], r * s, k))
def espelhado(m): return np.diag([-1., 1, 1, 1]) @ m
def f_abd(P):
    U = np.clip(P[:, 2] / .475, 0, 1); R = tab(U, [0, .12, .35, .6, .78, .9, .97, 1], [.70, .93, 1, .93, .74, .50, .24, .03]); y = P[:, 1] + .012 + .075 * U ** 1.8; q = np.sqrt((P[:, 0] / .172) ** 2 + (y / .132) ** 2) + 1e-6; d = (q - R) * .150; d = smax(d, np.maximum(-P[:, 2], P[:, 2] - .472), .03); s = np.mod(U * 7, 1); return d + .0075 * np.exp(-(np.minimum(s, 1 - s) / .055) ** 2)
def f_eli(P):
    e = elip(P, (-.004, -.030, .262), (.218, .172, .300)); d = np.abs(e) - .0095; d = smax(d, -P[:, 0], .01); d = smax(d, -.030 - P[:, 1] + .02, .012); an = np.arctan2(P[:, 0], P[:, 1] + .03); d = d + .0035 * np.cos(an * 26) * suave(.02, .1, P[:, 2]) * suave(.54, .44, P[:, 2]) * (e > 0); return d
def asa_d(L, W, cauda=0.):
    fr = lambda u: tab(u, [0, .12, .5, .85, 1], [-.02, -.05, -.07, -.02, .07]) * W / .27; tr = lambda u: tab(u, [0, .12, .35, .6, .85, 1], [.03, .12, .235, .27, .18, .085]) * W / .27
    vs = [([0, .4, .75, 1], [.05, .04, .04, .14]), ([0, .3, .62, .95], [.14, .16, .13, .30]), ([0, .25, .55, .97], [.2, .30, .34, .52]), ([.02, .22, .5, .86], [.26, .48, .58, .82]), ([.02, .15, .35, .62], [.32, .60, .78, .95])]
    def f(P):
        u = np.clip(P[:, 0] / L, 0, 1); a, b = fr(u), tr(u) + cauda * np.exp(-((u - .62) / .13) ** 2); z = P[:, 2]; v = np.clip((z - a) / (b - a + 1e-6), 0, 1); y = P[:, 1] - (.05 * u * u + .012 * np.sin(v * 9) * u); e = np.maximum(np.maximum(a - z, z - b), np.maximum(-P[:, 0], P[:, 0] - L)); esp_ = .0088 + .006 * (1 - u) ** 2
        for xs, ys in vs: vv = np.interp(u, xs, ys); esp_ = esp_ + .0062 * np.exp(-(((v - vv) * (b - a)) / (.0065 * (1.35 - u))) ** 2) * (u > xs[0]) * (u < xs[-1])
        esp_ = esp_ + .0045 * suave(-.018, -.006, e); return smax(np.abs(y) - esp_, e, .008)
    return f
def fita(c, up, larg, esp_=.010, onda=.0):
    c = np.asarray(c, F); n = len(c)
    def f(P):
        d, t, w = tubo(P, c, [0, 0]); i = np.clip((t * (n - 1)).astype(int), 0, n - 2); tg = nz(c[1:] - c[:-1])[i]; lado = nz(np.cross(tg, np.asarray(up, F))); no = np.cross(lado, tg); x = (w * lado).sum(1); y = (w * no).sum(1); L = larg * (1 + .35 * t); y = y + .010 * np.sin(x / L * 5 + t * 9) + .22 * x * x / L; z = (w * tg).sum(1); q = np.maximum(np.abs(x) - L, 0); return np.sqrt(np.maximum(np.abs(y) - esp_, 0) ** 2 + q ** 2 + z ** 2) + np.minimum(np.maximum(np.abs(y) - esp_, np.abs(x) - L), 0) - .003 + .0025 * np.cos(x / L * 14)
    return f
def f_lamp(P):
    """lanterna erguida: anel de pé, seis hastes em ogiva, tampa de flor e argola. origem na base"""
    r = np.sqrt(P[:, 0] ** 2 + P[:, 2] ** 2); a = np.arctan2(P[:, 2], P[:, 0]); y = P[:, 1]; d = smax(elip(P, (0, .004, 0), (.062, .020, .062)), -y - .02, .01); d = smin(d, np.sqrt((r - .064) ** 2 + (y - .016) ** 2) - .009, .01); aa = np.mod(a + np.pi / 6, np.pi / 3) - np.pi / 6; q = np.stack([r * np.cos(aa), y, r * np.sin(aa)], 1); d = smin(d, tubo(q, curva([(.060, .012, 0), (.078, .070, 0), (.070, .130, 0), (.030, .180, 0), (.0, .196, 0)], 14), [.0080, .0070, .0065, .0070, .009])[0], .010)
    d = smin(d, elip(P, (0, .190, 0), (.040, .016, .040)), .012); d = smin(d, np.sqrt((np.sqrt(P[:, 0] ** 2 + (y - .235) ** 2) - .022) ** 2 + P[:, 2] ** 2) - .0065, .008); return smin(d, np.sqrt((r - .078) ** 2 + (y - .072) ** 2) - .0055, .006)
def monta():
    PARTES.clear(); I = np.eye(3); cab = MB @ M4(euler((-.62, .10, 0)), H.CAB); I4 = M4(I, -H.CAB); poe(H.f_tor, MB, (0, .05, -.15), .46); poe(f_abd, MB @ M4(euler((-.12, 0, 0)), H.ABD), (0, -.03, .24), .32, .03); poe(lambda P: smax(H.f_cab(P), P[:, 1] - .078 + (P[:, 2] + .49) * .8 - .06, .015), cab @ I4, (0, 0, -.44), .26, .02); poe(HF.f_chifre, cab @ I4, (0, .48, -.72), .60, .014); poe(HF.f_elmo, cab @ I4, (0, .1, -.38), .40, .010)
    olho = lambda P: np.linalg.norm(P, axis=1) - 1.; pal = lambda P: smax(np.abs(np.linalg.norm(P, axis=1) - 1.08) - .05, -(P[:, 1] * .75 + P[:, 2] * -.35 - .32), .03)
    for s in (1, -1):
        L = np.diag([s, 1., 1., 1.]); z = -nz(V(.70, .06, -.72)); x = nz(np.cross([0, 1, 0], z)); y = np.cross(z, x); O = cab @ I4 @ L @ M4(np.stack([x, y, z], 1) * .0665, H.OLHO); poe(olho, O, (0, 0, 0), 1.02, .004); poe(pal, O, (0, 0, 0), 1.2, .004)
        poe(HF.f_ombro, MB @ L, (.26, .06, -.12), .36, .008); poe(f_eli, MB @ L @ M4(euler((0, 1.10, 0)) @ euler((-.42, 0, 0)) @ euler((0, 0, .55)), H.ELI), (.10, 0, .27), .40, .012)
        poe(H.antena, cab @ I4 @ L @ M4(euler((.15, .1, .1)), (.062, .040, -.490)), (.15, .08, .0), .28, .006); r = noc((.112 * s, .110, .0))
        for d, f, tam, k in (((.72 * s, .66, .22), asa_d(1.02, .30), 1.05, .012), ((.93 * s, .10, .36), asa_d(.84, .27, .16), 1.0, .012)):
            X = nz(np.asarray(d, float)); up = nz(np.cross(X, np.cross(V(0, .25, 1.), X))); Zc = np.cross(X, up); Zc = Zc if Zc[1] < 0 else -Zc; Y = np.cross(Zc, X); poe(f, M4(np.stack([X, Y, Zc], 1), r), (.5, 0, .1), .66, k)
        cr = V(.135 * s, -.085, -.245); E = 1.18; o = noc(cr); al = V(.262, 1.005, -.230) if s > 0 else V(-.045, .655, -.352); pol = (.75, -.1, -.25) if s > 0 else (-.85, -.55, -.15); cot, fim = ik(o, al, .172 * E, .170 * E, pol)
        A = lambda p, q, e, up=(0, 0, -1): M4(aponta(p, q, up), p, e); poe(H.f_braco, A(o, cot, E), (0, -.08, 0), .13, .018); poe(H.f_manopla, A(cot, fim, E), (.02, -.08, 0), .14, .012); m = M4(aponta(fim, fim + (V(.03, .5, -.05) if s > 0 else V(.45, -.10, .35)), (0, 0, -1)), fim, E); poe(H.f_mao, m, (0, -.05, 0), .09, .012)
        for cr, e, an, pol, pe in ((V(.125 * s, -.105, .055), 1.10, V(.235 * s, .120, .010), (.55 * s, .2, -.8), V(.262 * s, .012, -.115)), (V(.140 * s, -.110, -.10), 1.05, V(.300 * s, .235 if s > 0 else .150, -.300), (.75 * s, .55, -.35), V(.325 * s, .130 if s > 0 else .035, -.395))):
            o = noc(cr); j, f = ik(o, an, .203 * e, .222 * e, pol); poe(H.f_femur, A(o, j, e), (0, -.1, 0), .15, .018); poe(H.f_tibia, A(j, f, e), (0, -.12, .01), .17, .012); poe(H.f_tarso, A(f, pe, e, (0, 1, 0)), (0, -.08, 0), .11, .01)
    fim = ik(noc((.135, -.085, -.245)), V(.262, 1.005, -.230), .172 * 1.18, .170 * 1.18, (.75, -.1, -.25))[1]; global LAMP; LAMP = fim + V(.012, .108, -.012); poe(f_lamp, M4(I, LAMP, 1.35), (0, .12, 0), .16, .008)
    g = lambda P: np.sqrt((np.sqrt((P[:, 0] / 1.15) ** 2 + (P[:, 1] - .012) ** 2) - .124) ** 2 + ((P[:, 2] + .318) * .8) ** 2) - .034 + .005 * np.sin(np.arctan2(P[:, 0], P[:, 1]) * 7 + P[:, 2] * 60); poe(g, MB, (0, 0, -.32), .22, .012); n0 = noc((-.02, .150, -.30)); n1 = noc((.05, .150, -.29))
    poe(fita(curva([n0, n0 + V(-.05, .015, .12), n0 + V(-.20, -.06, .27), n0 + V(-.36, -.03, .38), n0 + V(-.52, -.13, .50), n0 + V(-.66, -.10, .66)], 30), (0, 1, -.35), .052), np.eye(4), n0 + V(-.33, -.05, .33), .56, .012); poe(fita(curva([n1, n1 + V(-.02, .0, .13), n1 + V(-.10, -.13, .26), n1 + V(-.20, -.17, .40), n1 + V(-.36, -.30, .48)], 26), (0, 1, -.5), .042), np.eye(4), n1 + V(-.16, -.14, .24), .40, .012)
def f_est(P):
    D = np.full(len(P), 9., F)
    for f, mi, s, c, r, k in PARTES:
        lb = np.linalg.norm(P - c.astype(F), axis=1) - r; m = lb < np.minimum(D, .30) + k
        if not m.any():
            D = np.minimum(D, np.maximum(lb, .02)); continue
        q = (P[m] @ mi[:3, :3].T.astype(F) + mi[:3, 3].astype(F)).astype(F); D2 = np.minimum(D, np.maximum(lb, .02)); D2[m] = smin(D[m], np.asarray(f(q) * s, F), k); D = D2
    return D + .0016 * fbm(P, 9, 2) + .0010 * np.abs(ruido(P, 26)) # marcas de quem esculpiu
def dentro(V0, N, alvo, n=40):
    """comprimento dentro do âmbar no caminho reto da superfície até a luz"""
    p = V0 - N * .004; d = alvo - p; L = np.linalg.norm(d, axis=1); s = np.zeros(len(p), F)
    for i in range(n): s += f_est((p + d * ((i + .5) / n)).astype(F)) < 0
    return s / n * L, L
def fino(V0, N, n=14, alc=.30):
    s = np.zeros(len(V0), F); vivo = np.ones(len(V0), bool)
    for i in range(n): x = alc * ((i + .5) / n) ** 1.6; vivo &= f_est((V0 - N * x).astype(F)) < 0; s = np.where(vivo, x, s)
    return s
# ---------- pedestal ----------
def raizes():
    g = np.random.default_rng(5); r = []
    for k in range(11):
        a = k / 11 * 6.28318 + g.uniform(-.12, .12); L = g.uniform(4.0, 5.6); tw = .95 + g.uniform(-.2, .2); p = []
        for t in np.linspace(0, 1, 7): h = 3.92 * (1 - t) ** 1.45 - .25 * t; R = 1.42 + 1.20 * max(0, 1 - t / .40) ** 1.7 + .10 * np.sin(t * 9 + k * 1.7) + (L - 1.42) * max(0, t - .25) ** 1.7 * 1.63; an = a + tw * (1 - t) + .22 * np.sin(t * 6 + k * 2); p.append((np.cos(an) * R, h - .10, np.sin(an) * R))
        r.append((curva(p, 34), [.50, .46, .44, .42, .34, .22, .07], a))
    for k in range(7): a = k / 7 * 6.28318 + .4; r.append((curva([(np.cos(a + 1.5) * 1.45, 3.5, np.sin(a + 1.5) * 1.45), (np.cos(a + .8) * 1.62, 2.5, np.sin(a + .8) * 1.62), (np.cos(a + .2) * 1.72, 1.3, np.sin(a + .2) * 1.72), (np.cos(a - .3) * 2.3, .1, np.sin(a - .3) * 2.3)], 24), [.20, .22, .20, .10], a))
    return r
RZ = raizes(); PLACA = V(0, 2.05, -2.02)
def f_ped(P):
    d = tubo(P, [(0, -.3, 0), (0, 1.5, 0), (0, 2.45, 0)], [1.6, 1.25, 1.5])[0]
    for c, r, a in RZ: e, t, w = tubo(P, c, r); d = smin(d, e - .030 * np.cos(np.arctan2(w[:, 1], w[:, 0]) * 5 + t * 14) * (r[0] / .5), .16)
    topo = elip(P, (0, 3.70, -.15), (2.70, .34, 2.60)); d = smin(d, topo, .22); d = smin(d, elip(P, (1.70, 4.06, -2.02), (.62, .58, .62)), .40); d = smin(d, elip(P, (-1.70, 3.82, -2.02), (.60, .34, .60)), .30); d = d + .05 * fbm(P, 1.1, 3) + .018 * np.abs(ruido(P * V(2.4, .5, 2.4), 2.2))
    q = P - PLACA; q = q @ euler((-.16, 0, 0)).astype(F); x = np.sqrt(np.maximum(np.abs(q[:, 0]) - .98, 0) ** 2 + np.maximum(np.abs(q[:, 1]) - .24, 0) ** 2 + np.maximum(np.abs(q[:, 2]) - .10, 0) ** 2) - .16; return smin(d, x, .16)
def pedestal(h):
    p = bloco("pedestal", f_ped, (-6.2, -.4, -6.2), (6.2, 4.75, 6.2), h, None, ao=.5, alvo=15000, erro=.01); q = (p.v - PLACA) @ euler((-.16, 0, 0)).astype(F); pl = (q[:, 2] < -.20) & (np.abs(q[:, 0]) < 1.16) & (np.abs(q[:, 1]) < .42); p.uv = np.stack([.5 - q[:, 0] / 2.2, .5 - q[:, 1] / .55], 1).astype(F); p.uv2 = np.stack([pl * 1., np.clip(p.v[:, 1] / 4.2, 0, 1)], 1).astype(F); return p
# ---------- plantas ----------
def petala(L, W, curva_, n=(8, 5)):
    def p(U, W0): s = W0 * 2 - 1; w = W * np.sin(np.pi * np.clip(U * .86 + .06, 0, 1)) ** .8; return np.stack([s * w, U * L * np.cos(curva_ * U) , U * L * np.sin(curva_ * U) - .25 * w * s * s], -1)
    return p
def flor(tipo):
    """uv = (0 talo/folha .. 1 pétala, ao longo); uv2.x = balanço (altura), uv2.y = miolo"""
    r = None; alt, L, W, np_, abre, curv = ((.62, .26, .105, 6, .95, .9), (.36, .15, .070, 5, 1.25, .35))[tipo]
    for k in range(np_): m = Peca.de(grade(petala(L, W, curv), 7, 5)); m.uv = np.stack([1 + 0 * m.uv[:, 0], m.uv[:, 0]], 1).astype(F); m = leva(m, M4(euler((0, k / np_ * 6.28318, 0)) @ euler((abre, 0, 0)), (0, alt, 0))); m.uv2 = np.stack([0 * m.v[:, 0] + 1, m.uv[:, 1]], 1).astype(F); r = m if r is None else r + m
    b = lambda P: smin(tubo(P, curva([(0, 0, 0), (.02, alt * .5, .012), (0, alt, 0)], 8), [.011, .008, .010])[0], elip(P, (0, alt + .012, 0), (.030, .030, .030)), .02); t = bloco("talo", b, (-.05, -.01, -.05), (.06, alt + .06, .05), .014); t = t.simplifica(110, .1); t.uv = np.stack([1. * (t.v[:, 1] > alt - .005) * 2, t.v[:, 1] / alt], 1).astype(F); t.uv2 = np.stack([t.v[:, 1] / alt, 0 * t.v[:, 0] + 1], 1).astype(F); r = r + t
    for k in range(2 + tipo): m = Peca.de(grade(petala(.26 - .06 * tipo, .045, 1.1), 6, 3)); m.uv = np.stack([0 * m.uv[:, 0], m.uv[:, 0]], 1).astype(F); m = leva(m, M4(euler((0, k * 2.5 + 1, 0)) @ euler((.75, 0, 0)), (0, .02, 0))); m.uv2 = np.stack([m.v[:, 1] / alt, 0 * m.v[:, 0]], 1).astype(F); r = r + m
    r.cor[:, 1] = .5 + .5 * suave(0, alt * .5, r.v[:, 1]); return r
def tufo():
    g = np.random.default_rng(3); r = None
    for k in range(13): a = g.uniform(0, 6.28); L = g.uniform(.16, .40); m = Peca.de(grade(petala(L, .010, g.uniform(.4, 1.2)), 5, 2)); m.uv = np.stack([0 * m.uv[:, 0], m.uv[:, 0]], 1).astype(F); q = leva(m, M4(euler((0, a, 0)) @ euler((g.uniform(.05, .55), 0, 0)), (np.cos(a) * g.uniform(0, .10), 0, np.sin(a) * g.uniform(0, .10)))); q.uv2 = np.stack([q.uv[:, 1], 0 * q.uv[:, 0]], 1).astype(F); q.cor[:, 1] = .35 + .65 * q.uv[:, 1]; r = q if r is None else r + q
    return r
def trepadeira():
    """cipó que sobe pelo pedestal e abraça a perna. uv2.x = andamento 0 embaixo .. 1 no alto (cresce por ele)"""
    r = None; g = np.random.default_rng(8)
    for a0, volta, y1 in ((.6, 1.5, 4.3), (3.4, -1.3, 4.0), (4.9, 1.1, 3.4)):
        c = []
        for t in np.linspace(0, 1, 26):
            y = .05 + t * y1; a = a0 + volta * t; R = 5.0; d = V(np.cos(a), 0, np.sin(a))
            for _ in range(60): R -= max(.02, .7 * float(f_ped((d * R + V(0, y, 0))[None].astype(F))[0]))
            c.append(d * (R + .045) + V(0, y, 0))
        c = curva(c, 60); tr = lambda P: tubo(P, c, [.050, .040, .030, .014])[0]; m = bloco("cipó", tr, c.min(0) - .1, c.max(0) + .1, .034); m = m.simplifica(1300, .1); m.uv[:] = 0; m.uv2 = np.stack([tubo(m.v, c, [.05, .05])[1], 0 * m.v[:, 0]], 1).astype(F); r = m if r is None else r + m
        for k in range(24): t = g.uniform(.05, .98); i = int(t * 59); o = nz(c[i] * V(1, 0, 1)); lado = nz(np.cross(o, [0, 1, 0])); d = nz(lado * g.choice([-1, 1]) + V(0, g.uniform(-.3, .8), 0) + o * .5); y = d; z = nz(np.cross(np.cross(d, o), d)); x = np.cross(y, z); f = Peca.de(grade(petala(g.uniform(.24, .40), .13, .5), 5, 4)); f = leva(f, M4(np.stack([x, y, z], 1), c[i])); f.uv = np.stack([0 * f.uv[:, 0], f.uv[:, 0]], 1).astype(F); f.uv2 = np.stack([0 * f.uv[:, 0] + t, 0 * f.uv[:, 0]], 1).astype(F); r = r + f
    return r
VIRA = M4(euler((0, np.pi, 0)))
if __name__ == "__main__":
    h = float(sys.argv[1]) if len(sys.argv) > 1 else .0075; t0 = time.time(); monta(); p = bloco("estátua", f_est, (-1.05, -.03, -1.0), (1.05, 1.72, 1.10), h, None, ao=.10, alvo=int(sys.argv[2]) if len(sys.argv) > 2 else 66000, erro=.01); print("altura", p.v[:, 1].min(), p.v[:, 1].max(), p.v[:, 0].min(), p.v[:, 0].max(), time.time() - t0, flush=True)
    if h > .01: ve(p, "/tmp/est.png", ((.5, .12, -1), (-.8, .15, -.6), (.35, .3, 1)), 640, 1.15); sys.exit()
    L1, D1 = dentro(p.v, p.n, PEITO); L2, D2 = dentro(p.v, p.n, LAMP + V(0, .11, 0), 26); es = fino(p.v, p.n); p.cor[:, 0] = np.exp(-L1 * 4.6) / (1 + (D1 / .55) ** 2); p.cor[:, 2] = np.exp(-es * 9.); p.uv = np.stack([np.exp(-L2 * 7.) / (1 + (D2 / .22) ** 2), np.clip(D1 / 1.25, 0, 1)], 1).astype(F); print("luz por dentro", time.time() - t0, flush=True)
    p.v = p.v * ESC + V(0, 3.98, 0); ch = lambda P: elip(P, (0, .045, 0), (.030, .052, .030)); c = bloco("chama", ch, (-.04, -.02, -.04), (.04, .11, .04), .006).simplifica(400); c.v = (c.v * 1.35 + LAMP) * ESC + V(0, 3.98, 0)
    M = {"estatua": leva(p, VIRA), "chama": leva(c, VIRA), "pedestal": leva(pedestal(.075), VIRA), "flor0": flor(0), "flor1": flor(1), "tufo": tufo(), "trepadeira": leva(trepadeira(), VIRA)}
    for k in ("estatua", "chama", "pedestal", "trepadeira"): M[k].k0 = np.zeros((len(M[k].v), 4), F)
    json.dump({"peito": (VIRA[:3, :3] @ (PEITO * ESC + V(0, 3.98, 0))).tolist(), "lanterna": (VIRA[:3, :3] @ ((LAMP + V(0, .10, 0)) * ESC + V(0, 3.98, 0))).tolist()}, open("/tmp/est.json", "w")); print(open("/tmp/est.json").read()); grava("estatua_ambar", M); ve([M["pedestal"], M["estatua"], M["trepadeira"]], "/tmp/est.png", ((.5, .12, 1), (1, .15, .1), (-.5, .3, 1)), 640, 1.1); print(time.time() - t0)
