"""Malhas do Lumeeiro -> assets/malhas/heroi.glb. Cor do vértice: R espessura da película (0 violeta .5 esmeralda .85 cobre), G oclusão, B tecido (0 carapaça .. 1 couro escuro), A curvatura (.5 neutra)."""
import sys, os, time; sys.path.insert(0, os.path.dirname(__file__)); from criaturas_base import *
SAI = os.path.join(os.path.dirname(__file__), "..", "assets", "malhas", "heroi.glb"); H = float(os.environ.get("PASSO", "0.0042"))
CAB = V(0, .0, -.29); ABD = V(0, 0, .03); ELI = V(.055, .125, .0); OLHO = V(.112, .004, -.452); ROLHO = V(.064, .070, .068)
g_ = lambda x, c, s: np.exp(-((x - c) / s) ** 2)
def monta(nome, f, lo, hi, h, pivo, cor, ao=.06, cv=1.0, forca=1.0):
    t = time.time(); m = malha(f, lo, hi, h); a = oclusao(f, m, ao, forca); k = np.clip(.5 + curvatura(f, m, h * 1.6) * .5 * cv, 0, 1); R, B = cor(m.v, m.n, k); m.cor = np.stack([np.clip(R, 0, 1) * np.ones(len(a)), a, np.clip(B, 0, 1) * np.ones(len(a)), k], 1).astype(F); m.v = m.v - pivo; print(nome, round(time.time() - t, 1), "s"); return m
# ---------- cabeça-elmo ----------
CH = curva([(0, .045, -.49), (0, .105, -.60), (0, .225, -.695), (0, .385, -.735), (0, .56, -.665)], 40); CHR = [.066, .050, .041, .035, .030, .025, .019, .012, .0025]
def chifre(P):
    d, t, w = tubo(P, CH, CHR); an = np.arctan2(w[:, 0], w[:, 2] * .8 + w[:, 1] * .6); a = suave(.10, .3, t) * (1 - suave(.75, 1, t))
    d = d - .0035 * np.cos(an * 5) * a - .016 * g_(t, .17, .028) - .006 * g_(t, .235, .018) + .004 * g_(t, .205, .012); return d, t
def f_cab(P):
    Q = esp(P); d = elip(Q, (0, .0, -.405), (.135, .118, .135)); d = smin(d, elip(Q, (0, -.032, -.508), (.086, .078, .098)), .06); d = smin(d, elip(Q, (.078, -.062, -.44), (.052, .058, .10)), .045)
    quilha = tubo(Q, curva([(0, .115, -.33), (0, .118, -.42), (0, .07, -.54), (0, -.02, -.612), (0, -.085, -.60)], 16), [.012, .020, .024, .017, .008])[0]; d = smin(d, quilha, .03)
    d = smax(d, -elip(Q, OLHO, ROLHO * 1.09), .012)
    sob = tubo(Q, curva([(.030, .098, -.525), (.095, .090, -.512), (.160, .064, -.447), (.166, .035, -.37), (.150, .02, -.31)], 20), [.016, .024, .025, .019, .008])[0]; d = smin(d, sob, .018)
    zig = tubo(Q, curva([(.066, -.062, -.55), (.125, -.068, -.485), (.158, -.045, -.41), (.150, -.0, -.33)], 16), [.012, .017, .017, .010])[0]; d = smin(d, zig, .02)
    for i, y in enumerate((-.018, -.044, -.070)): d = smax(d, -tubo(Q, [(.022 + i * .002, y + .004, -.632), (.092 - i * .006, y - .004, -.548)], [.0058, .0068])[0], .006)
    c, _ = chifre(P); d = smin(d, c, .045); farpa = tubo(Q, curva([(.006, .355, -.728), (.030, .378, -.752), (.052, .425, -.768)], 8), [.017, .011, .002])[0]; d = smin(d, farpa, .018)
    md = tubo(Q, curva([(.036, -.088, -.52), (.058, -.112, -.585), (.040, -.116, -.632), (.010, -.106, -.650)], 14), [.024, .020, .013, .003])[0]; d = smin(d, md, .008); d = smin(d, elip(Q, (0, .0, -.30), (.085, .080, .05)), .02)
    gola = np.abs(np.sqrt((P[:, 0] / 1.12) ** 2 + (P[:, 1] - .005) ** 2) - .108); d = smin(d, np.sqrt(gola ** 2 + (P[:, 2] + .345) ** 2) - .012, .022)
    return d + .0010 * fbm(P, 38, 2)
def c_cab(v, n, k):
    c, t = chifre(v); no = 1 - suave(0, .03, c); R = .50 + .06 * ruido(v, 9) + .30 * suave(.15, .95, t) * no + .3 * suave(.56, .72, k); R = R + .22 * np.exp(-((v[:, 1] + .04) / .05) ** 2) * suave(-.50, -.60, v[:, 2]); B = .9 * suave(-.335, -.30, v[:, 2]) + .55 * suave(.40, .22, k); return R, B
# ---------- tórax ----------
def f_tor(P):
    Q = esp(P); d = elip(Q, (0, .030, -.165), (.215, .155, .165)); q = rot(Q, 'z', -.30, (.12, .0, 0)); d = smin(d, elip(q, (.115, -.006, -.155), (.160, .026, .142)), .075)
    d = smin(d, tubo(Q, curva([(.20, -.015, -.13), (.265, -.018, -.06), (.315, .012, .02), (.335, .05, .085)], 14), [.045, .034, .018, .003])[0], .05)
    for z, rx, ry, r in ((-.315, .150, .122, .015), (-.012, .195, .140, .013)): a = np.sqrt((Q[:, 0] / rx) ** 2 + ((Q[:, 1] - .015) / ry) ** 2); rr = (a - 1) * (rx * ry) ** .5; d = smin(d, np.sqrt(rr ** 2 + (Q[:, 2] - z - .05 * (Q[:, 0] / .2) ** 2) ** 2) - r * suave(-.10, .03, Q[:, 1]) - .001, .022)
    d = smin(d, tubo(P, curva([(0, .145, -.16), (0, .195, -.215), (0, .238, -.285), (0, .255, -.345)], 14), [.058, .036, .024, .017])[0], .05); d = smin(d, tubo(Q, curva([(0, .250, -.325), (.026, .268, -.372), (.058, .305, -.405)], 9), [.018, .013, .0025])[0], .016)
    top = suave(.03, .10, Q[:, 1]); d = d + .007 * np.exp(-(Q[:, 0] / .010) ** 2) * top * suave(-.16, -.10, P[:, 2]) + .009 * np.exp(-((Q[:, 0] - .095) ** 2 + (Q[:, 2] + .095) ** 2 * 1.4) / .034 ** 2) * top + .007 * np.exp(-((Q[:, 0] - .125) ** 2 + (Q[:, 2] + .215) ** 2 * 1.4) / .026 ** 2) * top
    d = smin(d, elip(Q, (0, -.055, -.14), (.155, .105, .155)), .035); d = smin(d, elip(Q, (0, .012, .035), (.165, .118, .095)), .02)
    for c, r in (((.115, -.095, -.245), .045), ((.12, -.11, -.10), .047), ((.105, -.105, .055), .046)): d = smin(d, elip(Q, c, (r, r * .9, r)), .02)
    esc = elip(Q, (0, .118, .045), (.062, .045, .070)); esc = smax(esc, (Q[:, 0] * .85 + (Q[:, 2] - .10) * .52), .02); d = smin(d, esc, .012); return d + .0010 * fbm(P, 34, 2)
def c_tor(v, n, k):
    x = np.abs(v[:, 0]); top = suave(-.03, .04, v[:, 1] + .25 * (x > .15) * .2); R = .50 + .05 * ruido(v, 8) + .34 * suave(.12, .27, x) + .30 * suave(.56, .75, k) + .25 * suave(.20, .30, v[:, 1]); R = R - .22 * np.exp(-((x - .095) / .05) ** 2 - ((v[:, 2] + .13) / .11) ** 2)
    m = suave(-.02, .0, v[:, 2]) * (1 - suave(.125, .14, v[:, 1] + (x < .05) * .03)) * (x < .19); B = np.maximum(m * .95, .45 * (1 - top)); return R, np.maximum(B, .5 * suave(.40, .2, k))
# ---------- membros (articulação na origem, osso para -Y) ----------
def f_braco(P): d = tubo(P, curva([(0, 0, 0), (.006, -.06, -.004), (.004, -.13, 0), (0, -.175, 0)], 14), [.030, .036, .039, .034, .022, .024])[0]; d = smin(d, tubo(P, curva([(.028, -.03, 0), (.042, -.085, .002), (.034, -.14, 0)], 10), [.006, .013, .006])[0], .02); d = smin(d, tubo(P, [(.02, -.135, -.01), (.052, -.165, -.016)], [.014, .003])[0], .015); return d + .0008 * fbm(P, 50, 2)
def f_manopla(P):
    d = tubo(P, curva([(0, .0, 0), (.004, -.05, 0), (.002, -.12, 0), (0, -.172, 0)], 14), [.023, .038, .043, .036, .026, .021])[0]; y = P[:, 1]; r = np.sqrt(P[:, 0] ** 2 + P[:, 2] ** 2)
    d = smin(d, np.sqrt((r - .046) ** 2 + (y + .035 - P[:, 0] * .35) ** 2) - .0085, .016); d = smin(d, np.sqrt((r - .038) ** 2 + (y + .115) ** 2) - .005, .012); d = d + .0045 * g_(y, -.083, .006) + .0045 * g_(y, -.098, .005)
    for a, L in ((-.045, .034), (-.085, .030), (-.13, .024)): d = smin(d, tubo(P, curva([(.030, a, .0), (.050, a - .008, .003), (.050 + L * .8, a - .008 - L * .8, .004)], 7), [.019, .012, .0022])[0], .013)
    return d + .0008 * fbm(P, 50, 2)
def f_mao(P):
    d = elip(P, (0, -.022, 0), (.021, .026, .023))
    for pts in ([(.012, -.032, -.012), (.022, -.062, -.026), (.012, -.092, -.040)], [(-.010, -.034, -.013), (-.014, -.066, -.028), (-.006, -.096, -.042)], [(.0, -.030, .014), (.004, -.056, .026), (.0, -.080, .018)]): d = smin(d, tubo(P, curva(pts, 9), [.0125, .0105, .008, .002])[0], .008)
    return d
def f_femur(P): d = tubo(P, curva([(0, 0, 0), (0, -.07, -.006), (0, -.15, -.002), (0, -.205, 0)], 14), [.022, .032, .033, .027, .017, .019])[0]; d = smin(d, tubo(P, [(.0, -.155, -.018), (.0, -.19, -.048)], [.012, .002])[0], .012); return d + .0007 * fbm(P, 50, 2)
def f_tibia(P):
    d = tubo(P, curva([(0, 0, 0), (0, -.08, .006), (0, -.16, .004), (0, -.225, 0)], 14), [.018, .017, .0175, .020, .025])[0]
    for i, y in enumerate((-.06, -.095, -.13, -.165, -.2)): s = 1 if i % 2 else -1; d = smin(d, tubo(P, [(.006 * s, y, .012), (.022 * s, y - .026, .036)], [.0065, .0012])[0], .006)
    for s in (1, -1): d = smin(d, tubo(P, [(.012 * s, -.218, .008), (.022 * s, -.262, .018)], [.008, .0014])[0], .007)
    return d
def f_tarso(P):
    d = 1.0
    for i in range(5): y = -.012 - i * .027; d = smin(d, elip(P, (0, y, .003 * i), (.0125 - .0009 * i, .0165, .012 - .0008 * i)), .005)
    for s in (1, -1): d = smin(d, tubo(P, curva([(.003 * s, -.128, .012), (.016 * s, -.150, .008), (.022 * s, -.163, -.010)], 8), [.007, .005, .001])[0], .004)
    return d
def c_membro(r0, junta):
    def c(v, n, k): j = np.maximum(suave(-.012, .004, v[:, 1]), suave(junta - .018, junta - .036, -v[:, 1] * -1) if False else suave(-junta + .012, -junta - .004, v[:, 1])); return r0 + .10 * ruido(v, 14) + .30 * suave(.56, .75, k), np.maximum(j * .9, .5 * suave(.4, .2, k))
    return c
# ---------- por parâmetros ----------
def tab(x, xs, ys): 
    from scipy.interpolate import PchipInterpolator; return PchipInterpolator(xs, ys)(x)
def elitro():
    def p(U, W0):
        W1 = np.mod(W0, 1); fora = W1 <= .5; v = np.where(fora, W1 * 2, 2 - W1 * 2); a = v * 1.86; w = tab(U, [0, .05, .14, .32, .6, .82, .94, 1], [.105, .165, .207, .224, .206, .142, .078, .012]); hh = tab(U, [0, .05, .16, .4, .65, .85, 1], [.085, .118, .142, .150, .132, .092, .026]); y0 = .004 - .055 * U ** 2
        x = w * np.sin(a) * (1 + .10 * np.exp(-((U - .10) / .08) ** 2) * np.exp(-((v - .55) / .16) ** 2)) + .0012; y = y0 + hh * np.cos(a) * np.where(a > 1.57, .55, 1); z = .012 + U * .535 - .018 * np.sin(a) * suave(.8, 1, U); C = np.stack([x, y, z], -1); q = np.stack([np.sin(a) / w, np.cos(a) / hh, .25 * (U - .35) / .3], -1); q = q / np.linalg.norm(q, axis=-1, keepdims=True)
        bv = np.sqrt(np.clip(1 - np.abs(2 * v - 1) ** 14, 0, 1)); bu = np.sqrt(np.clip(1 - np.abs(2 * U - 1) ** 26, 0, 1)); e = .0075 * bv * bu
        sulco = np.zeros_like(U)
        for i in range(8): sulco += np.exp(-((v - (.085 + i * .098)) / .0075) ** 2)
        fade = suave(.03, .12, U) * (1 - suave(.86, .97, U)); borda = .0035 * (np.exp(-((v - .965) / .018) ** 2) + np.exp(-((v - .03) / .015) ** 2)) * fade
        o = np.where(fora, e - .0021 * sulco * fade + borda, -e); return C + q * o[..., None]
    nv = 221; m = grade(p, 131, nv, True, 2e-3, 1.2e-3); U, W1 = m.uv[:, 0], np.mod(m.uv[:, 1], 1); fora = (W1 <= .5) & (m.uv[:, 1] < 1); v = np.where(fora, W1 * 2, 2 - W1 * 2); v = np.where(m.uv[:, 1] >= 1, 0, v); m.uv = np.stack([U, v], 1).astype(F); m.uv2 = np.stack([1. - fora, 0 * U], 1).astype(F)
    banda = np.exp(-((v - (.44 + .05 * np.sin(U * 5))) / .105) ** 4) * suave(.02, .12, U) * (1 - suave(.84, .97, U)); R = .50 + .36 * banda - .20 * np.exp(-((np.abs(v - .44) - .135) / .035) ** 2) * suave(.04, .14, U) * (1 - suave(.82, .92, U)) + .40 * suave(.90, .985, v) + .04 * ruido(m.v, 9); sul = 0
    for i in range(8): sul = sul + np.exp(-((v - (.085 + i * .098)) / .011) ** 2)
    ao = np.where(fora, 1 - .45 * np.clip(sul, 0, 1) * suave(.03, .12, U) * (1 - suave(.86, .97, U)), .55); m.cor = np.stack([np.clip(R, 0, 1), ao, np.where(fora, 0, .62), np.where(fora, .5 - .1 * np.clip(sul, 0, 1), .5)], 1).astype(F); m.v = m.v - ELI; return m
def abdome():
    N = 7
    def p(U, W0):
        a = W0 * 2 * np.pi; s = np.mod(U * N, 1); i = np.floor(U * N); R = tab(U, [0, .12, .35, .6, .78, .9, .97, 1], [.70, .93, 1, .93, .74, .50, .24, .0]); lip = (.5 + .5 * s ** .7) * (1 - suave(.90, .995, s)) + .5 * suave(.90, .995, s); r = R * (1 + .075 * (lip - .5) * (1 - suave(.94, 1, U)))
        lat = 1 - .035 * np.exp(-((np.abs(np.cos(a)) - .12) / .12) ** 2); x = np.sin(a) * .172 * r * lat; y = np.cos(a) * .132 * r * lat * np.where(np.cos(a) < 0, 1.06, .95) - .012 - .075 * U ** 1.8; return np.stack([x, y, U * .475 - .01 * np.cos(a) * U], -1)
    m = grade(p, 210, 113, True, 9e-4, 1.5e-3); s = np.mod(m.uv[:, 0] * N, 1); ao = 1 - .75 * np.exp(-(np.minimum(np.abs(s - 1), s) / .06) ** 2) * (m.uv[:, 0] < .96); m.cor = np.stack([0 * s + .5, ao, 0 * s, 0 * s + .5], 1).astype(F); return m
def olho():
    """calota com uv = projeção azimutal: hexágonos quase iguais. eixo -Z local; a escala fica no nó"""
    def p(U, W0): t = U * 2.25; a = W0 * 2 * np.pi; return np.stack([np.sin(t) * np.cos(a), np.sin(t) * np.sin(a), -np.cos(t)], -1)
    m = grade(p, 36, 57, True); r = m.uv[:, 0] * 2.25; a = m.uv[:, 1] * 2 * np.pi; m.n = m.v.copy(); m.uv = np.stack([r * np.cos(a), r * np.sin(a)], 1).astype(F); m.tan = None; return m
def palpebra():
    def p(U, W0): W1 = np.mod(W0, 1); fora = W1 <= .5; v = np.where(fora, W1 * 2, 2 - 2 * W1); az = (U - .5) * 3.3; el = v * 2.0; e = .028 * np.sqrt(np.clip(1 - np.abs(2 * v - 1) ** 10, 0, 1)); r = 1.075 + np.where(fora, e, -e) + .03 * np.exp(-((v - .06) / .05) ** 2) * fora; return np.stack([np.sin(az) * r, np.cos(az) * np.sin(el) * r, -np.cos(az) * np.cos(el) * r], -1)
    m = grade(p, 41, 45, True, 2e-3, 3e-3); m.cor = np.stack([0 * m.v[:, 0] + .70, 0 * m.v[:, 0] + .9, 0 * m.v[:, 0], 0 * m.v[:, 0] + .5], 1).astype(F); m.tan = None; return m
def antena(P):
    d = 1.0; c = curva([(0, 0, 0), (.035, .05, -.05), (.11, .105, -.055), (.20, .125, .0)], 10)
    for i in range(9): r = .0085 - .0004 * i; d = smin(d, tubo(P, [c[i], c[i] * .25 + c[i + 1] * .75], [r * .75, r * 1.12])[0], .0022)
    for j, (dx, dy, dz) in enumerate(((.075, .055, .045), (.09, .030, .060), (.095, .002, .070), (.09, -.024, .074))): b = c[-1] + V(0, .0, .0) + V(-.003, -.002, .004) * j; d = smin(d, tubo(P, curva([b, b + V(dx, dy, dz) * .55 + V(.0, .012, -.006), b + V(dx, dy, dz)], 9), [.0045, .0088, .0085, .0022])[0], .003)
    return d
def asa(comp=.80, corda=.27, nu=22, nv=8, copias=18):
    """lâmina repetida: uv2.x = cópia 0..1 (o shader espalha as cópias pelo arco do batimento = borrão)"""
    def p(U, W0): fr = tab(U, [0, .12, .5, .85, 1], [-.020, -.045, -.060, -.020, .055]); tr = tab(U, [0, .12, .35, .6, .85, 1], [.03, .12, corda * .86, corda, corda * .66, .075]); return np.stack([U * comp, .012 * np.sin(W0 * 9) * U + .03 * U * U, fr + (tr - fr) * W0], -1)
    b = grade(p, nu, nv); r = None
    for i in range(copias): m = Malha(b.v, b.f, b.n, b.uv, b.cor, np.tile([[i / max(copias - 1, 1), 0]], (len(b.v), 1)), b.tan); r = m if r is None else r + m
    return r
def asas2():
    a = asa(); a.uv2[:, 1] = 1; b = a.espelho(); b.uv2 = a.uv2 * np.array([1, -1], F); return a + b
def gola():
    """volta de pano no pescoço, com pregas"""
    def p(U, W0):
        a = U * 2 * np.pi; b = W0 * 2 * np.pi; r = .034 + .007 * np.sin(a * 3 + 1) + .0045 * np.sin(b * 5 + a * 4 + np.sin(a * 2) * 2) + .003 * np.sin(b * 11 - a * 7); cx, cy = np.sin(a) * (.142 + .010 * np.sin(a * 2 + .5)), np.cos(a) * .120 + .012; return np.stack([cx + np.sin(a) * np.cos(b) * r, cy + np.cos(a) * np.cos(b) * r, -.318 + .018 * np.sin(a * 2) - .03 * np.cos(a) * -1 + np.sin(b) * r * 1.25], -1)
    m = grade(p, 121, 45, True); m.uv = np.stack([.06 + .88 * np.abs(m.uv[:, 1] * 2 - 1), .04 + .42 * np.abs(m.uv[:, 0] * 2 - 1)], 1).astype(F); return m
if __name__ == "__main__":
    M = {}; M["cabeca"] = cab = monta("cabeca", f_cab, (-.24, -.15, -.80), (.24, .60, -.24), H, CAB, c_cab); M["torax"] = tor = monta("torax", f_tor, (-.36, -.19, -.45), (.36, .33, .16), H * 1.25, V(0, 0, 0), c_tor)
    M["braco"] = br = monta("braco", f_braco, (-.05, -.21, -.05), (.07, .04, .05), H * .8, 0, c_membro(.52, .175)); M["manopla"] = mp = monta("manopla", f_manopla, (-.06, -.20, -.06), (.11, .035, .06), H * .72, 0, c_membro(.62, .172)); M["mao"] = monta("mao", f_mao, (-.05, -.11, -.06), (.05, .015, .05), H * .6, 0, lambda v, n, k: (.74 + .2 * suave(-.05, -.09, v[:, 1]), .35 * suave(-.05, -.0, v[:, 1])))
    M["femur"] = fe = monta("femur", f_femur, (-.05, -.24, -.06), (.05, .035, .05), H * .85, 0, c_membro(.48, .205)); M["tibia"] = ti = monta("tibia", f_tibia, (-.04, -.28, -.04), (.04, .03, .05), H * .72, 0, c_membro(.56, .225)); M["tarso"] = monta("tarso", f_tarso, (-.035, -.18, -.03), (.035, .015, .035), H * .62, 0, lambda v, n, k: (.60, .25))
    M["antena"] = monta("antena", antena, (-.02, -.05, -.10), (.33, .22, .11), H * .55, 0, lambda v, n, k: (.70, .15))
    M["elitro"] = elitro(); M["abdome"] = abdome(); M["olho"] = olho(); M["palpebra"] = palpebra(); M["asas"] = asas2(); M["gola"] = gola()
    x = np.abs(tor.v[:, 0]); y, z = tor.v[:, 1], tor.v[:, 2]; peso = suave(.02, -.06, y) * .8 + np.exp(-((z + .325) / .03) ** 2) * .9 + (tor.cor[:, 2] > .7) * (y > -.02) * .9; M["pelo_torax"] = pelos(tor, np.clip(peso, 0, 1) * suave(.2, .5, tor.cor[:, 1]), 1900, .044, .0010, (0, -.1, .9), 2)
    v = cab.v + CAB; peso = np.exp(-((v[:, 2] + .33) / .035) ** 2) + .55 * suave(-.045, -.09, v[:, 1]) * suave(-.36, -.42, v[:, 2]); M["pelo_cabeca"] = pelos(cab, np.clip(peso, 0, 1), 850, .034, .0010, (0, -.1, .7), 3)
    M["pelo_braco"] = pelos(br, suave(.0, -.03, br.v[:, 0]) * .9 + .1, 110, .024, .0008, (0, -1.2, 0), 4); M["pelo_manopla"] = pelos(mp, suave(.012, -.02, mp.v[:, 0]) * .9 + .08, 150, .024, .0008, (0, -1.3, 0), 5); M["pelo_femur"] = pelos(fe, .2 + .8 * suave(.0, .02, fe.v[:, 2]), 90, .020, .0007, (0, -1.3, 0), 6); M["pelo_tibia"] = pelos(ti, .3 + .7 * suave(.0, .012, ti.v[:, 2]), 130, .022, .0007, (0, -1.4, .1), 7)
    ab = M["abdome"]; ang = ab.uv[:, 1] * 2 * np.pi; M["pelo_abdome"] = pelos(ab, np.clip(np.exp(-((np.abs(np.sin(ang)) - 1) / .12) ** 2) + .15 * (ab.uv[:, 0] > .55), 0, 1) * suave(.3, .6, ab.cor[:, 1]), 520, .024, .0007, (0, -.05, 1.2), 8)
    glb(SAI, M)
