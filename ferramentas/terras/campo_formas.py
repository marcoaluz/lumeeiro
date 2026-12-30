"""Obstáculos do Campo de Sol, por cima das formas de colisão de MapaTerras: cabeças de flor (moldes unitários, raio 1), talos únicos, cupinzeiros, pedras e toras secas.
Pétala (campo_petala): COR r = oclusão, g = andamento base..ponta, b = acaso, a = balanço; UV no próprio ladrilho; UV2 = (azimute, ordem).
Miudeza (campo_miudo): COR rgb, a = translucidez; UV2 = (balanço, brilho). Talo (campo_talo): COR = oclusão, andamento, acaso, família/4; UV2 = (balanço, fase)."""
import os; os.environ['TERRA'] = 'campo'
from campo_geo import *
import mata_formas as mf
PHI = 2.39996323; RY = [.20, .24, 1.0, .55, .80]


def lamina(M, curva_, larg, az, nx, cor_ac, s, canal=.0, babado=None, uvw=1., ordem=0., pend=.4, desvio=0.):
    """Pétala por curva: curva_(s) -> (raio, altura); larg(s) = meia-largura; az azimute; canal = concavidade; babado(x, s) = desvio na normal."""
    x = np.linspace(-1, 1, nx); X, S = np.meshgrid(x, s); rr, yy = curva_(s); w = larg(s); g = lambda a: np.gradient(a, s); tr, ty = g(rr), g(yy); l = np.hypot(tr, ty) + 1e-9; nr, ny_ = -ty / l, tr / l; b = np.sin(X * canal * 1.4) / 1.4 if canal > .01 else X; q = (np.abs(X) ** 2) * canal * .55
    lat = b * w[:, None] + desvio * w[:, None] * S ** 2; alt_ = q * w[:, None] + (babado(X, S) if babado else 0); P = np.stack([rr[:, None] + nr[:, None] * alt_, yy[:, None] + ny_[:, None] * alt_, lat], -1); I = faixas(len(s), nx); V = P.reshape(-1, 3); N = normais(V, I); N *= np.sign(N[:, 1:2] * np.sign(ny_.mean()) + 1e-9) if abs(ny_.mean()) > .3 else 1; ca, sa = np.cos(az), np.sin(az); A = np.array([[ca, 0, -sa], [0, 1, 0], [sa, 0, ca]])
    C = np.stack([.42 + .58 * ss(0, .35, S), S, 0 * S + cor_ac, pend * S ** 1.5], -1).reshape(-1, 4); M.junta(V @ A.T, N @ A.T, np.stack([X * .5 * uvw + .5, S], -1), I, C=C, UV2=np.broadcast_to([az / TAU % 1, ordem], (len(V), 2)))


def bolinha(M, p, n, e, h, cor, tr, lados=6, uv2=(0, 0), topo=.7, ponta=None):
    """Botãozinho do miolo: prisma baixo de topo abaulado, na direção n."""
    n = nrm(np.asarray(n, float)); a = nrm(np.cross(n, [.3, 0, 1.])); b = np.cross(n, a); th = np.arange(lados) * TAU / lados; d = np.cos(th)[:, None] * a + np.sin(th)[:, None] * b; V = [p - n * h * .3 + d * e * .85, p + n * h * .6 + d * e, p + n * h * .92 + d * e * topo, (p + n * h * (1.02 if ponta is None else ponta))[None]]; V = np.vstack(V); I = []
    for k in range(2):
        for i in range(lados): j = (i + 1) % lados; q = k * lados; I += [[q + i, q + j, q + lados + i], [q + j, q + lados + j, q + lados + i]]
    I += [[2 * lados + i, 2 * lados + (i + 1) % lados, 3 * lados] for i in range(lados)]; N = np.vstack([d * .95 + n * .1, d * .7 + n * .5, d * .3 + n, n[None]]); c = np.vstack([np.tile(np.append(cor * .30, tr), (lados, 1)), np.tile(np.append(cor * .8, tr), (lados, 1)), np.tile(np.append(cor * 1.05, tr), (lados + 1, 1))]); M.junta(V, N, V[:, [0, 2]] * 3, I, C=c, UV2=uv2)


def estame(M, p, d, L, dob, e, cor, ant, tr=.4, n=6, bal=.3):
    t = np.linspace(0, 1, n)[:, None]; d = nrm(np.asarray(d, float)); C = p + d * L * t + np.array([0, -1, 0]) * dob * L * t ** 2; torno(M, C, np.linspace(e, e * .6, n), 4, cor=np.append(cor, tr), uv2=(bal, 0)); k = nrm(np.cross(d, [0, 1, .1])); a = C[-1] + np.linspace(-.5, .5, 5)[:, None] * k * e * 7; torno(M, a, e * 2.6 * np.sin(np.linspace(.35, 2.8, 5)), 5, cor=np.append(ant, .15), uv2=(bal, 0))


def bracteas(M, n, r0, r1, y0, y1, cor, larg=.06, seed=0, camadas=2):
    r = R(seed)
    for c in range(camadas):
        for i in range(n):
            az = (i + .5 * c) * TAU / n + r.normal(0, .05); s = np.linspace(0, 1, 6); k = 1 - .16 * c; X, S = np.meshgrid(np.linspace(-1, 1, 3), s); rr = r0 + (r1 * k - r0) * S; yy = y0 + (y1 - y0) * S ** 1.6 - .03 * c - .02 * np.abs(X) - .05 * ss(.75, 1, S); w = larg * np.sin(np.clip(S * .8 + .2, 0, 1) * np.pi) ** .7 * (1.15 - .4 * S); d = np.array([np.cos(az), 0, np.sin(az)]); l = np.array([-np.sin(az), 0, np.cos(az)]); V = rr[..., None] * d + yy[..., None] * np.array([0, 1, 0]) + (X * w)[..., None] * l; cc = np.broadcast_to(cor * r.uniform(.8, 1.15), (*S.shape, 3)) * (.65 + .5 * S[..., None]); M.junta(V, np.broadcast_to(d * .4 + [0, -1, 0], V.shape), np.stack([X, S], -1), faixas(6, 3), C=np.concatenate([cc, .35 + 0 * S[..., None]], -1).reshape(-1, 4), UV2=(0, 0))


def taca(M, rs, ys, cor, ns=24, tr=.1):
    """Receptáculo sob a flor: torno de perfil (raio, altura)."""
    th = np.linspace(0, TAU, ns + 1); TH, K = np.meshgrid(th, np.arange(len(rs))); rs, ys = np.array(rs), np.array(ys); V = np.stack([np.cos(TH) * rs[:, None], np.broadcast_to(ys[:, None], TH.shape), np.sin(TH) * rs[:, None]], -1); I = faixas(len(rs), ns + 1); N = normais(V.reshape(-1, 3), I); s = np.sign((N * (V.reshape(-1, 3) * [1, 0, 1] + [0, -.15, 0])).sum(1, keepdims=True)); M.junta(V, N * np.where(s == 0, 1, s), np.stack([TH, K * .3], -1), I, C=np.append(cor, tr), UV2=(0, 0))


def margarida(v):
    r = R(100 + v); P = Malha(); M = Malha(); n = [21, 26][v]; s = np.linspace(0, 1, 15); ondas = r.uniform(0, 7, 3)
    for c in (0, 1):
        for i in range(n):
            az = (i + .5 * c) * TAU / n + r.normal(0, .03); L = r.uniform(.94, 1.04) - .05 * c; cai = r.uniform(.05, .16) + .05 * c; ac = r.random(); f = r.uniform(0, 7); den = r.uniform(.6, 1.3)
            cv = lambda s, L=L, cai=cai, c=c: (.27 + (L - .27) * s, .115 - .025 * c + .10 * s - (cai + .10) * s ** 2.2); lg = lambda s: .076 * (np.sin(np.clip(.16 + s * .84, 0, 1) * np.pi) ** .42 * (.62 + .5 * s) * (1 - .55 * ss(.9, 1., s)) + .004)
            bb = lambda X, S, f=f, den=den: .006 * np.cos(X * 8.5) * ss(.05, .3, S) + .010 * np.sin(S * 5 + f) * X - .016 * den * ss(.85, 1, S) * np.cos(X * 6.3)
            lamina(P, cv, lg, az, 9, ac, s, .42, bb, ordem=c, desvio=r.normal(0, .35))
    N = 330; i = np.arange(N); q = np.sqrt((i + .5) / N); az = i * PHI
    for k in range(N):
        ro = q[k] * .315; y = .195 * np.sqrt(max(0, 1 - (ro / .40) ** 2)) - .012; nn = np.array([np.cos(az[k]) * ro * 1.6, .32, np.sin(az[k]) * ro * 1.6]); cor = lerp(hx('8a9a20'), hx('e8a010'), ss(.12, .5, q[k])) * r.uniform(.85, 1.12); cor = lerp(cor, hx('f6c020'), ss(.55, .95, q[k])); bolinha(M, np.array([np.cos(az[k]) * ro, y, np.sin(az[k]) * ro]), nn, .0155 * (.75 + .35 * q[k]), .024 * (.7 + .6 * q[k]), cor, .25, 5)
    taca(M, [.05, .10, .24, .33, .34, .30], [-.17, -.12, .0, .06, .10, .13], hx('5f7a2e')); bracteas(M, 17, .10, .37, -.10, .085, hx('6f8f36'), .042, v); return [P.fecha(), M.fecha()]


def girassol(v):
    r = R(200 + v); P = Malha(); M = Malha(); s = np.linspace(0, 1, 17)
    for c, n in enumerate((17, 17, 13)):
        for i in range(n):
            az = (i + c * .37) * TAU / n + r.normal(0, .05); L = r.uniform(.90, 1.05) - .07 * c; ac = r.random(); f = r.uniform(0, 7); sobe = [.02, .12, .24][c] + r.normal(0, .035); tor = r.normal(0, .5); pt = r.uniform(.6, 1)
            cv = lambda s, L=L, sobe=sobe, c=c, pt=pt: (.40 + (L - .40) * s - .03 * s ** 3 * (c == 2), .07 + .02 * c + (sobe + .10) * s - .15 * pt * s ** 2.4); lg = lambda s: .098 * np.sin(np.clip(.10 + s ** .85 * .90, 0, 1) * np.pi) ** .72 + .001
            bb = lambda X, S, f=f, tor=tor: .008 * np.cos(X * 7) + .020 * np.sin(S * 6 + f) * X * tor + .012 * np.sin(S * 9 + f * 2) * S; lamina(P, cv, lg, az, 9, ac, s, .62, bb, ordem=c * .5, desvio=r.normal(0, .5))
    N = 560; i = np.arange(N); q = np.sqrt((i + .5) / N); az = i * PHI
    for k in range(N):
        t = q[k]; ro = t * .435; y = .175 - .055 * np.cos(np.clip(t * 1.7, 0, np.pi)) * 1. - .06 * ss(.75, 1, t); y = .15 + .07 * np.sin(np.clip(t * 1.25, 0, 1.) * np.pi) ** 1. - .05 * ss(.8, 1, t); nn = np.array([np.cos(az[k]) * (t - .45) * .9, .8, np.sin(az[k]) * (t - .45) * .9]); cor = lerp(hx('7a8430'), hx('4a2c12'), ss(.10, .42, t)); cor = lerp(cor, hx('7a3f10'), ss(.45, .7, t)); cor = lerp(cor, hx('e09a18'), ss(.70, .92, t) * r.uniform(.6, 1)) * r.uniform(.8, 1.15); al = .026 + .030 * ss(.55, .9, t); bolinha(M, np.array([np.cos(az[k]) * ro, y, np.sin(az[k]) * ro]), nn, .0145, al, cor, .2, 5, topo=.55 if t < .6 else 1.1, ponta=None if t < .6 else .72)
    taca(M, [.06, .13, .33, .45, .46, .42], [-.20, -.15, -.02, .06, .10, .13], hx('5a7a2c')); bracteas(M, 19, .14, .56, -.14, .07, hx('668a30'), .062, 10 + v, 3); return [P.fecha(), M.fecha()]


def papoula(v):
    r = R(300 + v); P = Malha(); M = Malha(); s = np.linspace(0, 1, 26); nx = 27
    for c in (0, 1):
        for i in range(2 if v == 0 else 3):
            n = 2 if v == 0 else 3; az = i * TAU / n + c * TAU / n * .5 + r.normal(0, .10); ac = r.random(); f = r.uniform(0, 7, 6); ab = [.80, .62][c] if v == 0 else [.58, .50][c]; rim = r.uniform(.24, .34) + .06 * c; X, S = np.meshgrid(np.linspace(-1, 1, nx), s); lob = 1 + .035 * np.cos(X * 5 + f[0]) + .025 * np.cos(X * 11 + f[1]) - .10 * np.abs(X) ** 3
            an = X * ab * (1.15 - .25 * S) * np.pi / 2 * 1.05; ro = (.05 + .97 * S ** .92 * lob) * (1 - .04 * c); y = -.10 + rim * 1.25 * S ** 1.9 + .035 * c - .20 * ss(.72, 1.05, S) * (.5 + .7 * np.cos(X * 2 + f[2]))  # tigela de borda virada
            am = ss(.25, 1, S); y = y + am * (.030 * np.sin(X * 13 + f[3] + S * 3) + .020 * np.sin(X * 27 + f[4] - S * 5) + .018 * np.sin(S * 17 + X * 6 + f[5])) + .012 * np.sin(X * 41 + S * 9) * am ** 3; ro = ro + am * .014 * np.sin(X * 19 + f[1] + S * 4); q = an + az; V = np.stack([np.cos(q) * ro, y, np.sin(q) * ro], -1); I = faixas(len(s), nx); N = normais(V.reshape(-1, 3), I); N *= np.sign(N[:, 1:2] + 1e-9)
            P.junta(V, N, np.stack([X * .5 + .5, S], -1), I, C=np.stack([.5 + .5 * ss(0, .3, S), S, 0 * S + ac, .8 * S ** 1.4], -1).reshape(-1, 4), UV2=np.broadcast_to([az / TAU % 1, c * .5], (V.size // 3, 2)))
    th = np.linspace(0, TAU, 27); ys = np.array([-.12, -.02, .10, .22, .31, .335, .34, .345]); rs = np.array([.05, .085, .115, .12, .10, .13, .08, .0]); taca(M, rs, ys, hx('8aa05a'), 26, .3)
    for k in range(9): a = k * TAU / 9; C = np.array([[np.cos(a) * q, .352 - .018 * (q / .13) ** 2, np.sin(a) * q] for q in np.linspace(.005, .128, 5)]); torno(M, C, np.full(5, .010), 5, cor=np.append(hx('4a2a4a'), .1), uv2=(0, 0))
    for k in range(120): a = k * PHI; el = r.uniform(.45, 1.15); p = np.array([np.cos(a) * .075, -.03 + .05 * r.random(), np.sin(a) * .075]); estame(M, p, [np.cos(a) * np.cos(el), np.sin(el), np.sin(a) * np.cos(el)], r.uniform(.25, .42), r.uniform(-.1, .2), .0042, hx('3a1c40'), hx('2a1830') if r.random() < .7 else hx('6a5a30'))
    taca(M, [.05, .08, .06], [-.17, -.13, -.09], hx('6f8f36')); return [P.fecha(), M.fecha()]


def campanula(v):
    r = R(400 + v); P = Malha(); M = Malha(); f = r.uniform(0, 7, 6); nl = 5; ns = 91; s = np.linspace(0, 1, 34); th = np.linspace(0, TAU, ns); TH, S = np.meshgrid(th, s); lobo = np.abs(np.sin(TH * nl / 2)) ; k = ss(.62, 1, S); prof = np.interp(s, [0, .06, .18, .38, .6, .76, .9, 1.], [.10, .30, .47, .56, .60, .67, .84, 1.04])[:, None]; yy = np.interp(s, [0, .06, .18, .38, .6, .76, .9, 1.], [-.28, -.24, -.10, .16, .44, .62, .72, .70])[:, None]
    rec = (1 - lobo ** .75) * k; ro = prof * (1 - .42 * rec) + .012 * np.cos(TH * 10) * ss(.1, .5, S) - .02 * np.cos(TH * nl) * ss(.1, .4, S) + .014 * np.sin(TH * 17 + f[0]) * k; y = yy - .30 * rec * ss(.6, 1, S) + .02 * np.sin(TH * 9 + f[1]) * k; V = np.stack([np.cos(TH) * ro, y + 0 * TH, np.sin(TH) * ro], -1); I = faixas(len(s), ns); N = normais(V.reshape(-1, 3), I); N *= np.sign((N * (V.reshape(-1, 3) * [1, 0, 1])).sum(1, keepdims=True) + 1e-9); u = (TH * nl / TAU) % 1.; u = np.abs(((TH * nl / TAU - .5) % 2) - 1); P.junta(V, N, np.stack([u, S], -1), I, C=np.stack([.55 + .45 * S, S, .5 + .12 * np.sin(TH * 3 + f[2]), .5 * S ** 2], -1).reshape(-1, 4), UV2=np.stack([TH / TAU, 0 * TH], -1).reshape(-1, 2))
    C = np.array([[0, t, 0] for t in np.linspace(-.2, .58, 10)]); torno(M, C, np.linspace(.035, .022, 10), 8, cor=np.append(hx('d8d0ee'), .5), uv2=(0, 0))
    for i in range(3): a = i * TAU / 3; t = np.linspace(0, 1, 7)[:, None]; d = np.array([np.cos(a), 0, np.sin(a)]); torno(M, np.array([0, .57, 0]) + d * .13 * np.sin(t * 2.2) + np.array([0, 1, 0]) * (.10 * np.sin(t * 2.6)), np.linspace(.020, .013, 7), 6, cor=np.append(hx('efe6ff'), .5), uv2=(.1, 0))
    for i in range(5): a = i * TAU / 5 + .3; estame(M, np.array([np.cos(a) * .10, -.18, np.sin(a) * .10]), [np.cos(a) * .35, 1, np.sin(a) * .35], .50, .0, .011, hx('e8e0f4'), hx('e8c860'), .5)
    taca(M, [.05, .11, .15, .12], [-.40, -.34, -.27, -.22], hx('5c7a34'))
    for i in range(5):
        a = i * TAU / 5 + TAU / 10; t = np.linspace(0, 1, 8); X, S = np.meshgrid(np.linspace(-1, 1, 3), t); rr = .13 + .36 * S ** .8; yy = -.30 + .34 * S + .05 * np.abs(X); w = .055 * (1 - S) ** .6 + .002; d = np.array([np.cos(a), 0, np.sin(a)]); l = np.array([-np.sin(a), 0, np.cos(a)]); V = rr[..., None] * d + yy[..., None] * np.array([0, 1, 0]) + (X * w)[..., None] * l; M.junta(V, np.broadcast_to(d + [0, -.8, 0], V.shape), np.stack([X, S], -1), faixas(8, 3), C=np.append(hx('6a8a3a'), .35), UV2=(0, 0))
    return [P.fecha(), M.fecha()]


def dente(v):
    """Esfera de sementes: haste, semente e guarda-chuva de fiapos (disco cônico; os fios saem no shader campo_fiapo: UV polar, COR b = acaso)."""
    r = R(500 + v); P = Malha(); M = Malha(); N = 210; i = np.arange(N); z = 1 - 2 * (i + .5) / N * .97; q = np.sqrt(1 - z * z); D = np.stack([np.cos(i * PHI) * q, z, np.sin(i * PHI) * q], 1); D = nrm(D + r.normal(0, .035, D.shape)); falta = r.random(N) < [.03, .22][v]
    for k in range(N):
        if falta[k] and D[k, 0] > -.2 + .5 * (v == 0): continue
        d = D[k]; a = nrm(np.cross(d, [.2, .1, 1.])); b = np.cross(d, a); L = r.uniform(.70, .78); C = d * np.array([.10, .20, .24, L])[:, None]; torno(M, C, np.array([.0075, .0095, .0032, .0026]), 4, cor=lambda T, S: np.where((S < .3)[..., None], np.append(hx('7a4e26'), .1), np.append(hx('d9cfae'), .6)).reshape(-1, 4), uv2=(0, 0))
        n = 12; th = np.arange(n + 1) * TAU / n; rr = np.array([0, .10, .19]) * r.uniform(.9, 1.1); hh = np.array([0, .10, .235]) * r.uniform(.85, 1.1); TH, K = np.meshgrid(th, np.arange(3)); V = d * (L + hh[:, None, None]) + (np.cos(TH)[..., None] * a + np.sin(TH)[..., None] * b) * rr[:, None, None]; P.junta(V, np.broadcast_to(d, V.shape), np.stack([TH / TAU, K / 2], -1), faixas(3, n + 1), C=np.stack([.6 + 0 * TH, K / 2, 0 * TH + r.random(), 0 * TH + .2], -1).reshape(-1, 4), UV2=np.broadcast_to([r.random(), r.integers(26, 34)], (V.size // 3, 2)))
    taca(M, [.0, .06, .09, .075, .0], [-.09, -.06, .0, .06, .085], hx('b8a878')); bracteas(M, 13, .05, .24, -.09, -.26, hx('7f9a4a'), .03, v, 1); return [P.fecha(), M.fecha()]


def fase(o): return (o['id'] * .6180339) % 1
def peso(o): return min(.38, o['alto'] * .012)
def talo(M, o):
    C, r, s = curva(o['pts'], o['r'], .95); C = C[:-1]; r = r[:-1]; s = s[:-1]; L = s[-1]; f = o['fam']; t = s / L; ns = int(np.clip(r[0] * 17, 9, 18)); no = np.zeros_like(s)
    if f == 1: r = r * (1 + .5 * ss(.94, 1, t))
    if f == 2: r = r * .92
    if f == 0: r = r * (1 + .45 * ss(.96, 1, t))
    g = [7, 9, 3, 6, 5][f]; torno(M, C, r, ns, 2, 3., lambda T, S, R_: .055 * R_ * np.cos(g * T + S * .05), cor=lambda T, S: np.stack([.40 + .60 * ss(0, .06, S), S, 0 * S + fase(o), 0 * S + f / 4], -1).reshape(-1, 4)); M.p[-1]['UV2'] = np.stack([np.repeat(t ** 1.7 * peso(o), ns + 1), np.full(len(t) * (ns + 1), fase(o))], 1).astype(f4); return C, r, t


def cupim(o):
    """Cupinzeiro: torres de barro fundidas, costelas de chuva, bocas de galeria. COR: r oclusão, g boca (escuro), b acaso, a capim na base."""
    r = R(o['id']); P = np.array(o['pts']); r0, r1, r2 = o['r']; H = P[2, 1] - P[0, 1]; nv = 120; ns = 156; t = np.linspace(0, 1.0, nv); th = np.linspace(0, TAU, ns + 1); topo = .90; TH, T = np.meshgrid(th, t); k = P[1, 1] - P[0, 1]; y = T * (H + r2 * .9)
    cy = np.stack([np.interp(y, [0, k, H], P[:, i]) for i in range(3)], -1); cy[..., 1] = P[0, 1] + y; Rr = np.interp(y, [0, k * .35, k, H * .82, H], [r0 * 1.02, r0 * .92, r1, lerp(r1, r2, .60), r2]); fim = np.clip((H + r2 * .9 - y) / (r2 * 1.5), 0, 1); Rr = Rr * np.sqrt(np.clip(1 - (1 - fim) ** 2, 0, 1)); d = np.stack([np.cos(TH), 0 * TH, np.sin(TH)], -1); f = r.uniform(0, 7, 6); lim = .38; B = cy + d * Rr[..., None]
    cost = np.abs(np.sin(TH * 4.5 + f[0] + .5 * np.sin(y * .22 + f[1]))) ** .7 - .6; n1 = ruido3((B * .28).reshape(-1, 3).astype(f4), 4).reshape(TH.shape); n2 = ruido3((B * np.array([1.1, .55, 1.1])).reshape(-1, 3).astype(f4) + 9, 4).reshape(TH.shape); n3 = ruido3((B * 3.1).reshape(-1, 3).astype(f4) + 31, 3).reshape(TH.shape); des = cost * .30 + n1 * .34 + n2 * .22 + n3 * .07; furo = np.zeros(TH.shape)
    for j in range(26): a = r.uniform(0, TAU); yy = r.uniform(.12, .93) * H; e = r.uniform(.25, .62) * (1.25 - .4 * yy / H); da = (TH - a + np.pi) % TAU - np.pi; q = np.hypot(da * np.maximum(Rr, 1), (y - yy) * .8) / e; furo = np.maximum(furo, ss(1.15, .55, q)); des = des + .16 * np.exp(-((q - 1.35) / .35) ** 2)
    V = cy + d * (Rr + np.clip(des, -lim, lim) - furo * .75)[..., None]; I = faixas(nv, ns + 1); N = normais(V.reshape(-1, 3), I).reshape(V.shape); N[:, -1] = N[:, 0] = nrm(N[:, 0] + N[:, -1]); N = N * np.sign((N * d).sum(-1, keepdims=True).mean() + 1e-9); dh = V[..., 1] - alt(V[..., 0], V[..., 2]); ao = (.35 + .65 * ss(-.3, 3., dh)) * (.62 + .38 * ss(-.35, .25, des)) * (1 - .55 * furo); M = Malha(); V, N, uv, cor = desce_pe(V, N, np.stack([TH / TAU * round(TAU * r1 / 6), y / 6], -1), np.stack([ao, furo, np.clip(n1 * .5 + .5, 0, 1), ss(2.6, .2, dh + n2 * 1.5)], -1)); dh = V[..., 1] - alt(V[..., 0], V[..., 2]); I = faixas(len(V), ns + 1); I = I[~(dh < -1.4).ravel()[I].all(1)]; M.junta(V, N, uv, I, C=cor.reshape(-1, 4)); return M


def seca(M):
    """Pedra e tora ao sol: pouco musgo (só do lado frio), mais líquen."""
    for p in M.p: c = p['C'].copy(); c[:, 1] *= .30; c[:, 2] = np.clip(c[:, 2] * 1.15 + .15, 0, 1); p['C'] = c
    return M


if __name__ == '__main__':
    G = {}
    for f, (nome, n) in enumerate(((margarida, 2), (girassol, 2), (dente, 2), (papoula, 2), (campanula, 2))):
        for v in range(n): G[f'cab_{f}_{v}'] = nome(v)
    grava('cabecas', G); G = {}; T = {}
    for o in OBS:
        if o['t'] == TALO: M = Malha(); T[o['id']] = [a.tolist() for a in talo(M, o)]; G[f'talo_{o["id"]}'] = [M.fecha()]
        elif o['t'] == TRONCO: G[f'cupim_{o["id"]}'] = [cupim(o).fecha()]
        elif o['t'] == PEDRA: G[f'pedra_{o["id"]}'] = [seca(mf.pedra(o)).fecha()]
        elif o['t'] == TORA: m, inf = mf.tora(o); G[f'tora_{o["id"]}'] = [seca(m).fecha()]
    grava('formas', G); json.dump(T, open(f'{CON}/talos.json', 'w')); import pickle; pickle.dump({k: v for k, v in G.items() if not k.startswith('talo')}, open(f'{CON}/formas.pkl', 'wb'))
    for k, v in G.items():
        if not k.startswith('talo'): print(k, len(v[0]['I']), end=' | ')
