"""O Cerne: parede, fibras, costelas e galerias (uma malha cada) e os moldes que se repetem: lascas, orelhas-de-pau, âmbar, casinhas, lanternas, cascas, piche, o lampião da colônia e a gaiola.
Lenho (cerne_lenho): COR r = oclusão, g = resina preta, b = micélio e líquen, a = acaso; UV ao longo da fibra (8 unidades por volta); UV2 = lugar da casinha mais perto (parede, fibra, costela) ou (distância ao furo, 1 por dentro) na galeria.
Obra da colônia (cerne_obra): COR r = oclusão, g = matéria (0 madeira, .25 madeira no escuro, .5 âmbar, .75 fio, 1 quitina), b = acaso, a = quanto acende."""
from cerne_lugar import *
import pickle, sys
AZ = lambda a: np.array([np.cos(a), 0, np.sin(a)])
def cor4(ao, g, b, a): return np.stack([np.clip(x, 0, 1) for x in np.broadcast_arrays(np.asarray(ao, float), g, b, a)], -1).reshape(-1, 4)
def crista(p, o=3): return 1 - np.abs(ruido3(p.astype(f4), o))
def grade_normais(V, volta=False):
    """Normais de uma grade [n,m,3]; volta = a última coluna repete a primeira."""
    W = np.concatenate([V[:, -2:-1], V, V[:, 1:2]], 1) if volta else V; gx = np.gradient(W, axis=1); gy = np.gradient(W, axis=0); N = nrm(np.cross(gx, gy)); return N[:, 1:-1] if volta else N


# ================= parede =================
def forma_parede():
    nc = 640; yr = np.concatenate([np.arange(0, 50, 1.5), np.arange(50, 112, 2.6), 112 + np.cumsum(np.linspace(3.2, 13, 24))]); yr = yr[yr < 304]; az = np.linspace(-np.pi, np.pi, nc + 1); yb = alt(np.cos(az) * 130, np.sin(az) * 130) - .9; AZ_, YR = np.meshgrid(az, yr); Y = YR + yb * (1 - ss(0, 30, YR)); V0 = parede(AZ_, Y); V0[:, -1] = V0[:, 0]; N0 = grade_normais(V0, True); N0 *= np.sign(-(N0 * V0 * [1, 0, 1]).sum(-1, keepdims=True)); P = V0.reshape(-1, 3); S = Y.shape
    f1 = crista(P * [.085, .0055, .085], 3).reshape(S); f2 = crista(P * [.26, .018, .26] + 7, 3).reshape(S); f3 = ruido3((P * [.55, .20, .55] + 31).astype(f4), 3).reshape(S); n1 = ruido3((P * .045 + 60).astype(f4), 4).reshape(S); n2 = ruido3((P * [.07, .011, .07] + 90).astype(f4), 4).reshape(S); q = (f1 ** 3) * .85 + (f2 ** 3) * .50 + f3 * .12 - .55
    nos = np.zeros(S); r = R(77)
    for _ in range(26):   # nós enormes
        a, y, rk = r.uniform(-np.pi, np.pi), r.uniform(8, 120), r.uniform(2.6, 6.5) ; c = parede(np.array(a), np.array(y));
        if min(np.linalg.norm(c - np.array(k['p'])) for k in CASAS) < rk * 2 + 4: continue
        d = V0 - c; dd = np.sqrt((d ** 2 * [1, .42, 1]).sum(-1)) / rk; w = ss(1.35, .95, dd); q = q * (1 - w) + w * (.30 * np.cos(dd * 13) + .5 * ss(1, .55, dd) - .1) - .8 * np.exp(-((dd - 1.12) / .13) ** 2); nos = np.maximum(nos, w)
    A = .36 + 3.4 * ss(66, 120, Y) ; uv2, dc = perto_casa(V0, 'parede'); lim = ss(1.55, 2.5, dc); d = np.clip(q, -1., 1.) * A * lim * ss(0, 5, YR) - .25 * (1 - ss(0, 5, YR)); V = V0 + N0 * d[..., None]; V[:, -1] = V[:, 0]; N = grade_normais(V, True); N *= np.sign((N * N0).sum(-1, keepdims=True))
    ao = (.42 + .58 * ss(-.95, .25, q)) * (.55 + .45 * ss(-.2, 6, YR)) * (.45 + .55 * ss(1.05, 2., dc)); res = ss(.02, .46, n2 + .30 * ss(25, 95, Y) - .10 + .10 * f3 - .35 * (1 - ss(2., 5., dc))); mic = ss(.0, .5, n1 * .9 + .42 * ss(34, 3, YR) - .12); uv = np.stack([(AZ_ / TAU + .5) * 118, Y / 8], -1); G = {}; k = nc // 16
    for i in range(16): c = slice(i * k, i * k + k + 1); M = Malha(); M.junta(V[:, c], N[:, c], uv[:, c] - [np.floor(uv[0, i * k, 0]), 0], faixas(S[0], k + 1), C=cor4(ao[:, c], res[:, c], mic[:, c], .5 + .5 * n1[:, c] + .3 * nos[:, c]), UV2=uv2[:, c].reshape(-1, 2)); G[f'parede_{i}'] = [M.fecha()]
    return G


# ================= fibras e costelas =================
def feixe(o, ns, passos, alto_de=68., estica=0.):
    """Tubo de madeira feito de cordões torcidos. passos(s, y) = distância entre anéis."""
    r = R(5000 + o['id']); C, Rr, s = curva(o['pts'], o['r'], .25)
    if estica: d = nrm(C[-1] - C[-8]); t = np.arange(1, estica / 2) * 2.; C = np.vstack([C, C[-1] + d * t[:, None]]); Rr = np.concatenate([Rr, Rr[-1] * (1 + .010 * t)]); s = np.concatenate([s, s[-1] + t])
    ks = [0.]
    while ks[-1] < s[-1]: ks.append(ks[-1] + passos(np.interp(ks[-1], s, C[:, 1])))
    ks = np.array(ks); ks[-1] = s[-1]; C = np.stack([np.interp(ks, s, C[:, i]) for i in range(3)], 1); Rr = np.interp(ks, s, Rr); L, U, T = quadros(C, (1, 0, 0) if o['t'] == TRONCO else (0, 1, 0)); th = np.linspace(0, TAU, ns + 1); TH, S = np.meshgrid(th, ks); d = L[:, None] * np.cos(TH)[..., None] + U[:, None] * np.sin(TH)[..., None]; V0 = C[:, None] + d * Rr[:, None, None]; P = V0.reshape(-1, 3); n1 = ruido3((P * .16 + 3).astype(f4), 4).reshape(TH.shape); n2 = ruido3((P * [.42, .10, .42] + 40).astype(f4), 3).reshape(TH.shape); n3 = ruido3((P * [.12, .020, .12] + 77).astype(f4), 4).reshape(TH.shape)
    k = int(r.integers(4, 7)); k2 = 2 * k + int(r.integers(1, 4)); tw = r.uniform(.016, .034) * r.choice([-1, 1]); f = r.uniform(0, 7, 4); fi = k * (TH + tw * S) + f[0] + n1 * .8; fj = k2 * (TH + tw * 1.25 * S) + f[1] + n1 * 1.1; q = np.abs(np.cos(fi / 2)) ** .75 * 1.15 + np.abs(np.cos(fj / 2)) ** .8 * .42 + n2 * .20 - 1.05; q[:, -1] = q[:, 0]
    A = np.minimum(.17 * Rr, .36)[:, None] * (1 + 0 * TH); sobe = ss(alto_de, alto_de + 40, V0[..., 1]); A = A + sobe * .22 * Rr[:, None]; uv2, dc = perto_casa(V0, o['id']); lim = ss(1.5, 2.3, dc); D = np.clip(q, -1.1, .95) * A * lim; V = V0 + d * D[..., None]; V[:, -1] = V[:, 0]; N = grade_normais(V, True); N *= np.sign((N * d).sum(-1).mean())
    dh = V[..., 1] - alt(V[..., 0], V[..., 2]); ao = (.38 + .62 * ss(-.95, .30, q)) * (.45 + .55 * ss(-.5, 3.5, dh)) * (.45 + .55 * ss(1.05, 1.9, dc)); res = ss(.05, .5, n3 + .16 * ss(20, 90, V[..., 1]) - .02 + n2 * .10 - .3 * (1 - ss(2., 4., dc))); mic = ss(.02, .5, n1 * .8 + .5 * ss(16, .5, dh) - .16); nt = max(1, round(TAU * float(np.median(Rr)) / 6.2)); uv = np.stack([(TH + tw * S) / TAU * nt + o['id'] * .37, S / 8 + o['id'] * .13], -1); I = faixas(len(ks), ns + 1); I = I[~(dh < -1.7).ravel()[I].all(1)]; M = Malha(); M.junta(V, N, uv, I, C=cor4(ao, res, mic, .5 + .5 * n1), UV2=uv2.reshape(-1, 2)); return M


# ================= galerias caídas (o que os cupins e as larvas deixaram) =================
def galeria(o):
    M = Malha(); r = R(o['id']); C, Rr, s = curva(o['pts'], o['r'], .9); L, U, T = quadros(C); ns = 100; th = np.linspace(0, TAU, ns + 1); Ls = s[-1]; rn = r.random(ns); ext = lambda t, f: (np.abs(np.sin(t * 3 + f)) * .8 + np.abs(np.sin(t * 7.3 + f * 2)) * .7 + np.abs(np.sin(t * 17 + f)) * .5 + np.append(rn, rn[0]) * .7) - .9; e0 = ext(th, 1.); e1 = ext(th, 2.); e0[-1] = e0[0]; e1[-1] = e1[0]
    furos = [(np.pi / 2 + r.uniform(-1.2, 1.2), Ls * (.12 + .76 * (i + r.uniform(.2, .8)) / 5), r.uniform(1.0, 1.9), r.uniform(1.2, 2.8)) for i in range(5)]; TH, SS = np.meshgrid(th, s); Sv = -e0[None] + (Ls + e0 + e1)[None] * (SS / Ls); cx = np.stack([np.interp(Sv, s, C[:, i]) for i in range(3)], -1) + np.where(Sv < 0, Sv, np.where(Sv > Ls, Sv - Ls, 0))[..., None] * T[0]; sd = np.full(TH.shape, 9.)
    for a, b, ra, rb in furos: w = np.hypot((TH - a) * Rr[0] / ra, (Sv - b) / rb); sd = np.minimum(sd, (w - 1) * min(ra, rb))
    boca = np.minimum(Sv + e0, Ls + e1 - Sv); fino = np.clip(np.minimum(sd * 1.3, boca / 2.2), 0, 1) ** .6; d = L[0] * np.cos(TH)[..., None] + U[0] * np.sin(TH)[..., None]; Ro = Rr[:, None]; oco = o['oco']; meio = (Ro + oco) / 2; P3 = (d * 3 + Sv[..., None] * T[0] * .10); n1 = ruido3(P3.reshape(-1, 3).astype(f4), 3).reshape(TH.shape); fa = np.cos(TH * 9 + n1 * 2) * .5 + np.cos(TH * 21 + n1 * 3 + 1) * .3
    for lado in (0, 1):
        sulco = np.exp(-(((Sv * .62 + np.sin(TH * 2) * .8 + n1 * .8) % 1. - .5) / .20) ** 2) if lado else 0 * TH; rr = (Ro + n1 * .20 + fa * .13) if not lado else (oco + n1 * .22 + sulco * .24 - .1); rr = meio + (rr - meio) * np.maximum(fino, .04); V = cx + d * rr[..., None]; V[:, -1] = V[:, 0]; N = grade_normais(V, True); N *= np.sign((N * d).sum(-1).mean()) * (1 if not lado else -1); dh = V[..., 1] - alt(V[..., 0], V[..., 2]); ao = (.40 + .60 * ss(-.4, 3, dh)) * (.75 + .25 * fa) if not lado else (.36 + .40 * ss(9, 0, boca) + .25 * ss(3, 0, sd)) * (1 - .35 * sulco); nt = 6
        res = ss(.12, .55, n1 * .7 + .3 * ss(.2, 1., d[..., 1]) - (.25 if lado else .0)); mic = ss(-.1, .6, n1 * .6 + .35 * ss(4, 0, dh) + .2 * lado); I = faixas(len(s), ns + 1); I = I[~((sd < -.75) | (dh < -1.5)).ravel()[I].all(1)]; M.junta(V, N, np.stack([TH / TAU * nt, Sv / 8. + o['id'] * .3], -1), I, C=cor4(ao, res, mic, .5 + .5 * n1), UV2=np.stack([sd, np.full_like(sd, lado)], -1).reshape(-1, 2))
    return M


# ================= moldes =================
def fim(M, lod=True): d = M.fecha(); d['_lod'] = lod; return d
def malha_sup(V, I, uv, C, M=None, **k):
    N = normais(V, I); M = M or Malha(); M.junta(V, N, uv, I, C=C, **k); return M
def lasca(v, n=20, ns=16):
    """Lasca em pé: raio 1 embaixo, bico em y 1; faces quebradas, fibras que se soltam."""
    r = R(600 + v); f = r.uniform(0, 7, 6); t = np.linspace(0, 1, n) ** 1.05; pr = np.interp(t, [0, .06, .5, 1], [1.12, .96, .55, .06]); th = np.linspace(0, TAU, ns + 1); TH, T = np.meshgrid(th, t); quina = np.max([np.cos(TH - a) for a in f[0] + np.arange(4) * TAU / 4 + r.uniform(-.3, .3, 4)], 0); ro = pr[:, None] * (.78 + .30 * quina + .10 * np.cos(TH * 7 + f[1])) * (1 + .10 * np.sin(T * 9 + f[2] + TH * 2)); y = T + (.10 * np.cos(TH * 3 + f[3]) + .06 * np.cos(TH * 7 + f[4])) * T ** 3 * .8; X = np.stack([np.cos(TH) * ro, y, np.sin(TH) * ro], -1); X[:, -1] = X[:, 0]; N = grade_normais(X * [1, 7, 1], True); N *= np.sign((N * np.stack([np.cos(TH), 0 * TH, np.sin(TH)], -1)).sum(-1).mean()); N[..., 1] /= 7; M = Malha(); M.junta(X, N, np.stack([TH / TAU, T * 1.3], -1), faixas(n, ns + 1), C=cor4(.45 + .55 * ss(0, .2, T), .25 + .5 * np.sin(TH + f[5]), .7 - .7 * T, .5 + .4 * np.sin(TH * 2 + f[4])), UV2=(9, 9)); return M


def orelhao(v):
    """Orelha-de-pau grande: nasce em z -0,62 (a pele da fibra) e avança para +Z num disco de raio 1; altura 1 = ry. Anéis de crescimento em volta do pé, beira grossa e clara, barriga funda que a prende na madeira. COR rgb, a = quanto acende."""
    r = R(640 + v); M = Malha(); f = r.uniform(0, 7, 6); pal = [('24130c', '7c4722', 'e0b47c'), ('2a1c14', '86603a', 'dcc094'), ('34140a', '96461a', 'e8a458')][v]; A0 = np.array([0., -.66]); th = np.linspace(0, TAU, 73); w = 1 + .045 * np.cos(4 * th + f[0]) + .035 * np.cos(7 * th + f[1]) + .02 * np.cos(13 * th + f[2]); B = np.stack([np.sin(th) * w, np.cos(th) * w], 1); hx3 = lambda s: hx(s) ** 1.0
    k = np.concatenate([np.linspace(0, .93, 30), [.965, .985, 1.]]); K, TH = np.meshgrid(k, th, indexing='ij'); X = A0[0] + (B[:, 0] - A0[0]) * K; Z = A0[1] + (B[:, 1] - A0[1]) * K; ro = np.minimum(np.hypot(X, Z), 1.); n = 6.5; ph = K * n + .30 * np.cos(3 * TH + f[4]) + .15 * np.cos(8 * TH + f[5]); dg = ph - np.floor(ph); deg = ss(0, .75, dg) - ss(.80, 1., dg); Y = np.sqrt(np.clip(1 - (ro * .97) ** 2, 0, 1)) * .72 + .16 + .24 * deg * ss(.05, .3, K) * (.4 + .6 * K) + .35 * np.exp(-(K / .22) ** 2); Y = np.where(K > .95, Y * np.interp(K, [.95, 1.], [1., .45]), Y); Y += .05 * np.cos(TH * 23 + f[3] + K * 5) * ss(.2, .6, K)
    zona = .5 + .5 * np.cos((ph - .35) * TAU); i = np.floor(ph); tom = np.abs(np.sin(i * 12.9 + f[0])); b = ss(.84, .95, K)[..., None]; c = hx3(pal[0]) * (1 - zona[..., None]) + hx3(pal[1]) * zona[..., None] * (.65 + .5 * tom[..., None]); c = c * (1 - b) + hx3(pal[2]) * b; V = np.stack([X, Y, Z], -1); V[:, -1] = V[:, 0]; N = grade_normais(V * [1, .26, 1], True); N *= np.sign(N[..., 1].mean()); N[..., 1] *= .26; N = nrm(N * [1, 1 / .26, 1]); M.junta(V, N, np.stack([X * .5, Z * .5], -1), faixas(len(k), 73), C=np.concatenate([c, 0 * b], -1).reshape(-1, 4), UV2=(0, .6))
    k = np.array([1., .985, .95, .85, .7, .5, .3, .12, 0.]); K, TH = np.meshgrid(k, th, indexing='ij'); X = A0[0] + (B[:, 0] - A0[0]) * K; Z = A0[1] + (B[:, 1] - A0[1]) * K; y0 = (np.sqrt(np.clip(1 - .97 ** 2, 0, 1)) * .72 + .16) * .45; Y = np.interp(K, [0, .12, .3, .5, .7, .85, .95, .985, 1.], [-3.1, -2.7, -1.75, -1.0, -.62, -.46, -.36, -.18, y0]); V = np.stack([X, Y, Z], -1); V[:, -1] = V[:, 0]; N = grade_normais(V * [1, .26, 1], True); N *= -np.sign(N[..., 1].mean()); M.junta(V, N, np.stack([X * 5, Z * 5], -1), faixas(9, 73), C=np.concatenate([np.broadcast_to(hx3(pal[2]), (*K.shape, 3)) * (.40 + .60 * K)[..., None], (ss(1., .9, K) * (.25 + .6 * K))[..., None]], -1).reshape(-1, 4), UV2=np.stack([ss(1., .95, K), 0 * K + 1], -1).reshape(-1, 2)); return M


def ambar(v):
    """Bolha de âmbar: união das duas esferas da colisão, com escorridos e covinhas. COR r = altura, g = acaso, b = casca de madeira presa embaixo."""
    r = R(660 + v); D, F = mf.ico(4); a = np.array([0, -.25, 0]); b = np.array([0, .25, 0])
    def raio(c, R_): bq = D @ c; return bq + np.sqrt(np.maximum(bq ** 2 - (c @ c - R_ ** 2), 0))
    q = np.maximum(raio(a, 1.), raio(b, .85)); n = ruido3((D * 1.3 + v * 9).astype(f4), 3) * .05 + ruido3((D * 3.2 + v * 5).astype(f4), 3) * .025; go = np.zeros(len(D))
    for i in range(7): p = nrm(r.normal(size=3) * [1, .5, 1]); az = np.arctan2(D[:, 2], D[:, 0]) - np.arctan2(p[2], p[0]); az = (az + np.pi) % TAU - np.pi; go = np.maximum(go, np.exp(-(az * np.hypot(D[:, 0], D[:, 2]) / .13) ** 2) * ss(p[1] - .9, p[1] - .6, D[:, 1]) * ss(p[1] + .25, p[1] - .1, D[:, 1]))
    P = D * (q + n + go * .055)[:, None]; N = normais(P, F); N *= np.sign((N * D).sum(1, keepdims=True)); M = Malha(); M.junta(P, N, D[:, [0, 2]] * .5 + .5, F, C=cor4(P[:, 1] * .4 + .5, r.random(len(P)) * .2 + .4, ss(-.35, -.9, D[:, 1] + n * 4), 1)); return M


# ---------------- peças de madeira da colônia
def giro(ax, a):
    c, s_ = np.cos(a), np.sin(a); return {'x': np.array([[1, 0, 0], [0, c, -s_], [0, s_, c]]), 'y': np.array([[c, 0, s_], [0, 1, 0], [-s_, 0, c]]), 'z': np.array([[c, -s_, 0], [s_, c, 0], [0, 0, 1]])}[ax]
def caixa(M, c, e, g=0., A=None, ao=1., ac=0., r=None, b=None):
    """Tábua: caixa com quinas levemente gastas."""
    A = np.eye(3) if A is None else A; e = np.asarray(e, float) / 2; b = (r or R(1)).random() if b is None else b
    for ax in range(3):
        for s_ in (-1, 1):
            u, v = (ax + 1) % 3, (ax + 2) % 3; P = np.zeros((4, 3)); P[:, ax] = s_ * e[ax]; P[:, u] = np.array([-1, 1, 1, -1]) * e[u]; P[:, v] = np.array([-1, -1, 1, 1]) * e[v]; n = np.zeros(3); n[ax] = s_; lg = int(np.argmax(e)); uv = np.stack([P[:, u if u != lg else v] * .4 + b * 3, P[:, lg if lg != ax else v] * .4 + b], 1); M.junta(P @ A.T + c, np.tile(A @ n, (4, 1)) + (P @ A.T) * .25 / e.max(), uv, [[0, 1, 2], [0, 2, 3]], C=cor4(np.full(4, ao), g, b, ac))
def tubo(M, C, r_, ns=7, g=0., ao=1., ac=0., b=.5, cima=(0, 1, 0)):
    C = np.asarray(C, float); r_ = np.broadcast_to(np.asarray(r_, float), len(C)).copy(); torno(M, C, r_, ns, 1, 2.5, cor=lambda T, S: cor4(ao + 0 * T, g, b, ac), cima=cima)
def bola(M, c, e, g=.5, ao=1., ac=1., b=.5, n=1, A=None):
    D, F = mf.ico(n); A = np.eye(3) if A is None else A; e = np.asarray(e, float) * np.ones(3); M.junta(D * e @ A.T + c, nrm(D / e) @ A.T, D[:, [0, 1]] * .3 + .5, F, C=cor4(ao + 0 * D[:, 0], g, b, ac))
def anel(M, c, R0, r_, fundo, g=0., ns=40, nq=9, dente=0., ao=1., b=.5, A=None, ry=1.):
    """Aro no plano XY, frente em +Z."""
    th = np.linspace(0, TAU, ns + 1); q = np.linspace(0, TAU, nq + 1); TH, Q = np.meshgrid(th, q); w = r_ * (1 + dente * np.cos(TH * 14)); X = np.stack([np.cos(TH) * (R0 + np.cos(Q) * w), np.sin(TH) * (R0 * ry + np.cos(Q) * w), np.sin(Q) * fundo], -1); N = grade_normais(X, True); cen = np.stack([np.cos(TH) * R0, np.sin(TH) * R0 * ry, 0 * TH], -1); N *= np.sign((N * (X - cen)).sum(-1).mean()); A = np.eye(3) if A is None else A; M.junta(X @ A.T + c, N @ A.T, np.stack([Q / TAU * .5, TH / TAU * 2.5 * R0], -1), faixas(nq + 1, ns + 1), C=cor4(ao * (.55 + .45 * ss(-.8, .4, np.sin(Q))), g, b, 0))
def disco(M, c, R0, g=0., ns=28, esp=.1, A=None, ao=1., ac=0., b=.5, barr=0.):
    """Rodela com frente em +Z e espessura."""
    A = np.eye(3) if A is None else A; th = np.linspace(0, TAU, ns + 1); k = np.array([0, .55, .97, 1., 1., .97, 0]); z = np.array([barr, barr * .6, 0, -.12 * esp, -.9 * esp, -esp, -esp]); nz = np.array([1, 1, .8, .1, -.1, -.8, -1.]); TH, K = np.meshgrid(th, k); X = np.stack([np.cos(TH) * K * R0, np.sin(TH) * K * R0, np.broadcast_to(z[:, None], TH.shape)], -1); rr = np.sqrt(1 - np.minimum(np.abs(nz), 1) ** 2); N = np.stack([np.cos(TH) * rr[:, None], np.sin(TH) * rr[:, None], np.broadcast_to(nz[:, None], TH.shape)], -1); M.junta(X @ A.T + c, N @ A.T, np.stack([X[..., 0] * .42 + b, X[..., 1] * .42 + b], -1), faixas(7, ns + 1), C=cor4(ao + 0 * TH, g, b, ac))
def lampiao(M, c, e, ac=1., ns=10):
    """Lanterninha de besouro: gota de âmbar entre um chapéu de cúpula e um pé, com três ripas."""
    c = np.asarray(c, float); t = np.linspace(0, 1, 7); C = c + np.stack([0 * t, -.18 - t * .80, 0 * t], 1) * e; torno(M, C, e * (.10 + .30 * np.sin(np.clip(t * 1.02, 0, 1) * np.pi) ** .7), ns, 1, 1, cor=lambda T, S: cor4(1 + 0 * T, .5, .4, ac), cima=(1, 0, 0)); t = np.linspace(0, 1, 5); torno(M, c + np.stack([0 * t, .04 - .24 * t, 0 * t], 1) * e, e * np.array([.05, .20, .33, .40, .37]), ns, 1, 1, cor=lambda T, S: cor4(.8 + 0 * T, 1., .5, 0), cima=(1, 0, 0)); t = np.linspace(0, 1, 4); torno(M, c + np.stack([0 * t, -.93 - .20 * t, 0 * t], 1) * e, e * np.array([.24, .27, .16, .02]), ns, 1, 1, cor=lambda T, S: cor4(.8 + 0 * T, 1., .5, 0), cima=(1, 0, 0))
    for i in range(3): a = i * TAU / 3 + .3; q = np.linspace(0, 1, 5); P = c + np.stack([np.cos(a) * (.30 + .13 * np.sin(q * np.pi)), -.16 - .80 * q, np.sin(a) * (.30 + .13 * np.sin(q * np.pi))], 1) * e; tubo(M, P, .028 * e, 4, 0., .8)


def casa(v):
    """Casinha escavada: raio da porta = 1, frente em +Z, plano da parede em z 0. 0 porta entreaberta, 1 porta fechada e janela, 2 janelão com varanda, 3 arrombada."""
    r = R(680 + v); M = Malha(); anel(M, [0, 0, -.02], 1.17, .24, .34, dente=.05, b=.95); anel(M, [0, 0, .06], 1.40, .09, .16, dente=.0, ns=36, nq=6, b=.8)
    for i in range(9): a = (i + .5) * TAU / 9; tubo(M, [[np.cos(a) * 1.18, np.sin(a) * 1.18, .1], [np.cos(a) * 1.18, np.sin(a) * 1.18, .36]], [.075, .06], 6, 0., .9, b=.2)    # cavilhas do aro
    if v != 1:  # o oco da casa
        pf = np.array([[1.02, .06], [1.10, -.3], [1.12, -.9], [1.0, -1.45], [.62, -1.75], [.0, -1.85]]); th = np.linspace(0, TAU, 33); TH, I_ = np.meshgrid(th, np.arange(6)); X = np.stack([np.cos(TH) * pf[I_, 0], np.maximum(np.sin(TH) * pf[I_, 0], -.74), pf[I_, 1]], -1); N = grade_normais(X, True); N *= np.sign(-(N * (X - [0, 0, -.8])).sum(-1).mean()); M.junta(X, N, np.stack([TH / TAU * 2, X[..., 2] * .5], -1), faixas(6, 33), C=cor4(.95 - .55 * ss(0, -1.7, X[..., 2]), .25, .5, .8 * ss(-.2, -1.2, X[..., 2])))
        if v != 2: caixa(M, [.28, .10, -1.42], [1.1, .06, .34], .25, ao=.7, r=r); [bola(M, [.0 + .24 * i, .24, -1.42], [.085, .12, .085], .5, .8, 1.) for i in range(3)]; bola(M, [-.42, -.62, -1.0], [.44, .15, .30], .25, .7, 0, .9, 2); bola(M, [-.44, -.52, -1.0], [.36, .11, .26], .75, .8, 0, .3, 2); tubo(M, [[0, .98, -.9], [0, .62, -.9]], .012, 4, .75); lampiao(M, [0, .62, -.9], .42)
    if v in (0, 1, 3):
        ang = [1.95, 0., 2.45][[0, 1, 3].index(v)]; P = Malha()
        for i in range(5):  # tábuas
            x0 = -.92 + i * .368; x1 = x0 + .352; x = np.array([x0, x1]); h = np.sqrt(np.maximum(.975 ** 2 - (np.clip(np.abs((x0 + x1) / 2) + .10, 0, .97)) ** 2, .02)); quebra = (v == 3) * r.uniform(0, .7); caixa(P, [(x0 + x1) / 2 + .98, -quebra * .5 * h, 0], [.340, 2 * h * (1 - quebra * .45), .10 + .03 * (i % 2)], .125, r=r, ao=.95)
        for y in (-.5, .5): caixa(P, [.98, y, .075], [1.62, .13, .06], 0., r=r)
        if v != 3: anel(P, [.98, 0, .04], .27, .05, .07, 1., 20, 6); disco(P, [.98, 0, .055], .25, .5, 16, .05, ac=1., barr=.03)
        bola(P, [1.70, 0, .12], .07, 1., 1., 0.); A = giro('y', -ang) @ (giro('z', -.16) if v == 3 else np.eye(3)); M.une(P, A, np.array([-.98, 0, .08 if v == 1 else .16]))
    if v == 2:  # janelão com cruzeta
        disco(M, [0, 0, -.10], 1.0, .5, 32, .04, ac=1.); caixa(M, [0, 0, -.02], [.10, 1.95, .10], 0., r=r); caixa(M, [0, 0, -.02], [1.95, .10, .10], 0., r=r); caixa(M, [0, -1.30, .42], [2.3, .10, .72], 0., r=r)
        for i in range(7): x = -1.05 + i * .35; tubo(M, [[x, -1.28, .72], [x, -.86, .72]], .035, 5, 0.)
        caixa(M, [0, -.84, .72], [2.3, .07, .09], 0., r=r)
    if v == 1: anel(M, [1.98, .30, .05], .44, .10, .14, 0., 26, 7); disco(M, [1.98, .30, .04], .42, .5, 22, .04, ac=1.); caixa(M, [1.98, .30, .09], [.05, .84, .05], 0., r=r); caixa(M, [1.98, .30, .09], [.84, .05, .05], 0., r=r)
    if v != 2:  # soleira em meia-lua e telhadinho de orelha-de-pau
        for y, R1, e, z0, inc in ((-1.16, 1.25, .11, -.05, 0.), (1.42, 1.30, .10, -.05, .30)):
            th = np.linspace(0, np.pi, 17); k = np.array([0, .6, 1, 1, .6, 0]); yy = np.array([0, 0, -.02, -1, -1.0, -1.0]) * e; TH, K = np.meshgrid(th, k); X = np.stack([np.cos(TH) * K * R1, yy[:, None] + 0 * TH + (inc * .9 * (1 - K * np.sin(TH)) if inc else 0) + .03 * np.cos(TH * 5) * K, np.sin(TH) * K * R1 * .62 + z0], -1); I = faixas(6, 17); N = normais(X.reshape(-1, 3), I); M.junta(X + [0, y, 0], N * np.sign(N[17 + 8, 1]), np.stack([X[..., 0] * .4, X[..., 2] * .8], -1), I, C=cor4(.9 + 0 * TH, 0., .7 if inc else .3, 0))
    if v in (0, 1, 3): x = -1.55 if v == 1 else 1.55; tubo(M, [[x, .85, -.1], [x * 1.02, .98, .25], [x * 1.03, 1.0, .55]], [.06, .05, .035], 6, 0.); tubo(M, [[x * 1.03, 1.0, .52], [x * 1.03, .80, .52]], .014, 4, .75); lampiao(M, [x * 1.03, .78, .52], .52)
    return M


def degrau(v):
    """Lasca fincada: entra em -Z, aponta para +Z (comprimento 1)."""
    r = R(700 + v); M = Malha(); z = np.array([-.25, 0, .35, .7, .92, 1.]); w = np.array([.19, .20, .19, .17, .12, .04]); h = np.array([.07, .07, .06, .05, .035, .01]); th = np.linspace(0, TAU, 9); TH, Z = np.meshgrid(th, z); f = r.uniform(0, 7); X = np.stack([np.cos(TH) * w[:, None] * (1 + .12 * np.cos(TH * 3 + f)), np.sign(np.sin(TH)) * np.abs(np.sin(TH)) ** .6 * h[:, None], Z + .05 * np.cos(TH * 2 + f) * (Z > .5)], -1); X[:, -1] = X[:, 0]; I = faixas(6, 9); N = normais(X.reshape(-1, 3), I); N *= np.sign((N * (X.reshape(-1, 3) - np.stack([0 * Z, 0 * Z, Z], -1).reshape(-1, 3))).sum()); M.junta(X, N, np.stack([X[..., 0] * .5 + X[..., 1] * .5, Z * .3], -1), I, C=cor4(.6 + .4 * ss(-.1, .4, Z), 0., .5, 0)); return M
def pendente(v):
    """Lanterninha pendurada em fio: origem no alto do fio."""
    M = Malha(); t = np.linspace(0, 1, 4); L = [1.5, 2.6, .30][v]; tubo(M, np.stack([.02 * np.sin(t * 5), -t * L, 0 * t], 1), .014, 4, .75, cima=(1, 0, 0)); lampiao(M, [0, -L, 0], .8, ns=9); return M
def casca(v):
    """A casca de quem morava aqui: élitros e peito, sem o chifre. Frente = -Z, deitada no chão."""
    r = R(720 + v); M = Malha(); u = np.linspace(-1, 1, 13); t = np.linspace(0, 1, 15)
    for s_ in (-1, 1):
        X, T = np.meshgrid(np.linspace(0, 1, 11), t); pf = np.sin(np.clip(.16 + T * .86, 0, 1) * np.pi) ** .55; a = X * 1.62; V = np.stack([np.sin(a) * .47 * pf, np.cos(a) * .44 * pf + .02 * np.cos(X * 26) * pf, -.42 + T * 1.12], -1); A = np.eye(3);
        if s_ > 0: A = giro('y', [.10, .42][v]) @ giro('z', [-.05, -.30][v])
        V = V * [s_, 1, 1] @ A.T + ([0, 0, 0] if s_ < 0 else [[.02, 0, 0], [.16, -.03, .05]][v]); N = grade_normais(V); N *= np.sign((N * (V - V.mean((0, 1)) * [1, 0, 1])).sum(-1).mean()); M.junta(V, N, np.stack([X * .5, T], -1), faixas(15, 11), C=cor4(.55 + .45 * ss(1., .4, X), 1., .3 + .2 * v, 0))
    X, T = np.meshgrid(u, np.linspace(0, 1, 9)); pf = (1 - (1 - T) ** 2.2 * .55); V = np.stack([np.sin(X * 1.5) * .44 * pf, np.cos(X * 1.5) * .40 * pf + .02, -.86 + T * .42], -1); N = grade_normais(V); N *= np.sign(N[..., 1].mean()); M.junta(V, N, np.stack([X * .5, T * .4], -1), faixas(9, 13), C=cor4(.6 + .4 * ss(1, .5, np.abs(X)), 1., .62, 0)); bola(M, [0, .16, -.96], [.20, .15, .17], 1., .9, 0., .7, 2); disco(M, [0, .33, -.86], .085, 0., 12, .05, giro('x', -1.1), b=.9)   # o toco claro do chifre levado
    return M


# ---------------- a resina preta do Breu
def corda(M, a, b, bar, e0, e1, r, n=16, ns=6, **k):
    t = np.linspace(0, 1, n)[:, None]; P = np.asarray(a, float) * (1 - t) + np.asarray(b, float) * t - np.array([0, 1, 0]) * bar * 4 * t * (1 - t) + np.cumsum(r.normal(0, .006, (n, 3)), 0) * np.sin(t * np.pi); q = t[:, 0]; torno(M, P, e0 * (np.abs(q * 2 - 1) ** 1.6 * 1.6 + .55 + .25 * np.sin(q * 19 + r.uniform(0, 7))) * (1 - q) + e1 * (np.abs(q * 2 - 1) ** 1.6 * 1.6 + .55) * q, ns, 1, 1, cor=lambda T, S: cor4(1 + 0 * T, .5, S, 1), cima=(.2, 1, .1), **k); return P
def piche(v):
    """Teia de piche entre dois apoios em X -0,5 e 0,5: cordões que cederam, ligados por fios e películas, com pingos."""
    r = R(740 + v); M = Malha(); Ps = []
    for i in range(4): Ps.append(corda(M, [-.5, r.uniform(-.24, .24), r.uniform(-.05, .05)], [.5, r.uniform(-.24, .24), r.uniform(-.05, .05)], r.uniform(.05, .26), r.uniform(.007, .014), r.uniform(.007, .014), r, 22))
    for i in range(15): a, b = r.choice(4, 2, replace=False); j = r.integers(2, 20); q = int(np.clip(j + r.integers(-3, 4), 1, 20)); corda(M, Ps[a][j], Ps[b][q], .012, .0035, .0035, r, 7, 5)
    for i in range(9): p = Ps[r.integers(4)][r.integers(3, 19)]; L = .05 + .26 * r.random() ** 2; t = np.linspace(0, 1, 8); torno(M, p + np.stack([.006 * np.sin(t * 6 + i), -t * L, 0 * t], 1), np.array([.009, .005, .0035, .003, .003, .005, .008, .002]), 6, 1, 1, cor=lambda T, S: cor4(1 + 0 * T, .5, S, 1), cima=(1, 0, 0))
    for i in range(5):  # películas entre dois cordões
        a, b = r.choice(4, 2, replace=False); j = int(r.integers(1, 16)); q = np.linspace(0, 1, 6)[:, None, None]; A, B = Ps[a][j:j + 5], Ps[b][j:j + 5]; X = A[None] * (1 - q) + B[None] * q; X = X + (X.mean((0, 1)) - X) * .35 * (4 * q * (1 - q)); N = grade_normais(X); M.junta(X, N, np.zeros((*X.shape[:2], 2)), faixas(6, 5), C=cor4(1 + 0 * X[..., 0], 1., .5, 1))
    return M
def pingos(v):
    """Pingos de piche que pendem de um teto (y 0 para baixo)."""
    r = R(750 + v); M = Malha()
    for i in range(7): a = r.uniform(0, TAU); q = .42 * r.random() ** .7; L = .18 + .82 * r.random() ** 2; t = np.linspace(0, 1, 10); e = r.uniform(.7, 1.3) * (1.1 - q); torno(M, np.stack([np.cos(a) * q + .012 * np.sin(t * 7 + i), .05 - t * L, np.sin(a) * q + 0 * t], 1), e * np.array([.16, .075, .040, .026, .020, .017, .018, .026, .034, .006]), 7, 1, 1, cor=lambda T, S: cor4(1 + 0 * T, .5, S, 1), cima=(1, 0, 0))
    return M


# ---------------- o lampião da colônia (uma das três "flores")
def lampiao_grande():
    """[élitros que se abrem, âmbar, madeira]. Coração da luz a 7. Élitro: K0 = azimute, raio e altura da dobradiça, acaso; molde em pé com a base na origem, costas para +Z."""
    r = R(800); E = Malha(); n = 6; al = 4.35; za = lambda y: 1.95 * np.sin(np.clip((y + .55) / 5.35, 0, 1) * np.pi) ** .62   # raio do bojo na altura y acima da dobradiça
    for i in range(n):
        az = i * TAU / n; x = np.linspace(-1, 1, 15); t = np.linspace(0, 1, 24); X, T = np.meshgrid(x, t); y = T * al; ra = za(y) + .10; meia = np.sin(np.clip(.10 + T * .93, 0, 1) * np.pi) ** .62 * (np.pi / n) * 1.08; a = X * meia
        for lado, e in ((0, .0), (1, -.09)):
            ro = ra + e + (.05 * np.cos(X * np.pi * 5) * (1 - X ** 6) if not lado else 0) - .05 * X ** 8; V = np.stack([np.sin(a) * ro, y, np.cos(a) * ro - za(0) - .10], -1); N = grade_normais(V); s_ = np.sign((N * np.stack([np.sin(a), 0 * a, np.cos(a)], -1)).sum(-1).mean()); N = N * s_ * (1 if not lado else -1); E.junta(V, N, np.stack([X * .5 + .5, T], -1), faixas(24, 15), C=cor4(1 - .3 * T, float(lado), np.abs(X), 1), K0=(az, za(0) + .10, 4.86, r.random()))
    G = Malha(); t = np.linspace(0, 1, 26); y = 4.95 + t * 4.05; rg = 1.62 * np.sin(np.clip(.06 + t * .93, 0, 1) * np.pi) ** .60; torno(G, np.stack([0 * t, y, 0 * t], 1), rg, 40, 1, 1, cor=lambda T, S: cor4(S, .5, .5, 1), cima=(1, 0, 0))
    M = Malha()   # pé de raízes trançadas
    for i in range(9):
        a0 = i * TAU / 9 + r.normal(0, .12); gi = r.choice([-1, 1]) * r.uniform(.8, 1.5); q = np.linspace(0, 1, 22); ra = np.interp(q, [0, .25, .7, 1], [r.uniform(3.4, 4.9), 1.75, .82, 1.45]); yy = np.interp(q, [0, .12, .3, 1], [-1.1, -.15, .55, 4.55]); a = a0 + gi * q ** 1.3; e = np.interp(q, [0, .3, 1], [.24, .30, .15]) * r.uniform(.8, 1.2); C = np.stack([np.cos(a) * ra, yy + .10 * np.sin(q * 9 + i), np.sin(a) * ra], 1); torno(M, C, e, 10, 1, 2.5, lambda T, S, Q: .12 * Q * np.cos(T * 3 + S * 2), cor=lambda T, S: cor4(.45 + .55 * ss(.1, .4, S), 0., .3 + .05 * i, 0))
        for j in range(2): k = r.integers(1, 6); b = a[k] + r.normal(0, .8); t = np.linspace(0, 1, 6)[:, None]; torno(M, C[k] + (AZ(b) * 1.5 - np.array([0, .5, 0])) * t, np.linspace(.10, .03, 6), 5, 1, 2, cor=lambda T, S: cor4(.6 + 0 * T, 0., .4, 0))
    A = giro('x', -np.pi / 2); disco(M, [0, 4.86, 0], 1.95, 0., 44, .34, A, ao=.9); anel(M, [0, 4.72, 0], 1.95, .13, .17, 0., 44, 8, .06, A=A); anel(M, [0, 4.98, 0], 1.45, .10, .12, 1., 40, 7, A=A)
    for i in range(6):  # ripas que seguram o vidro
        a = (i + .5) * TAU / 6; q = np.linspace(0, 1, 14); yy = 4.9 + q * 4.2; ra = 1.72 * np.sin(np.clip(.07 + q * .90, 0, 1) * np.pi) ** .60 + .02; tubo(M, np.stack([np.cos(a) * ra, yy, np.sin(a) * ra], 1), .062 + .03 * np.cos(q * TAU), 7, 0., .9, b=.6)
    for y, e in ((5.75, .045), (7.0, .05), (8.2, .045)): anel(M, [0, y, 0], 1.72 * np.sin(np.clip(.07 + (y - 4.9) / 4.2 * .90, 0, 1) * np.pi) ** .60 + .03, e, e, 1., 40, 6, A=A)
    t = np.linspace(0, 1, 12); th = np.linspace(0, TAU, 49); TH, T = np.meshgrid(th, t); ro = 1.50 * np.cos(T * 1.45) ** .8 + .02; esc = .06 * np.abs(np.sin(TH * 9 + np.floor(T * 7) * np.pi / 2)) * (1 - T); X = np.stack([np.cos(TH) * (ro + esc), 8.78 + T * 1.02 - .05 * ((T * 7) % 1), np.sin(TH) * (ro + esc)], -1); X[:, -1] = X[:, 0]; N = grade_normais(X, True); N *= np.sign((N * (X - [0, 8.4, 0])).sum(-1).mean()); M.junta(X, N, np.stack([TH / TAU * 5, T], -1), faixas(12, 49), C=cor4(.55 + .45 * ((T * 7) % 1), 0., .75, 0)); anel(M, [0, 8.80, 0], 1.42, .13, .12, 0., 44, 7, .05, A=A)   # cúpula de escamas
    q = np.linspace(0, 1, 16); C = np.stack([0 * q, 9.70 + 1.45 * q - .25 * q ** 3, -.10 - .95 * q ** 2 + .30 * q], 1); tubo(M, C, .20 * (1 - q) ** .7 + .035, 10, 1., 1.)      # o brasão: um chifre de lumeeiro, com a forquilha
    for s_ in (-1, 1): t = np.linspace(0, 1, 6)[:, None]; tubo(M, C[-3] + np.array([s_ * .30, .26, -.18]) * t + np.array([0, .10, 0]) * t ** 2, np.linspace(.07, .02, 6), 7, 1.)
    for i in range(3):  # braços com lanterninhas
        a = i * TAU / 3 + .52; d = AZ(a); q = np.linspace(0, 1, 8)[:, None]; tubo(M, np.array([0, 9.05, 0]) + d * (1.2 + 1.35 * q) + np.array([0, 1, 0]) * (.42 * np.sin(q * 2.6)), np.linspace(.085, .04, 8), 7, 0.); p = d * 2.52 + [0, 9.24, 0]; tubo(M, [p, p - [0, .55, 0]], .018, 4, .75, cima=(1, 0, 0)); lampiao(M, p - [0, .55, 0], .85)
    e = E.fecha(); e['_lod'] = False; return [e, fim(G, False), M.fecha()]


# ---------------- a gaiola do Pisco
def gaiola():
    """Pivô no centro da gaiola (raio 3). Cada caco tem o seu centro em K0 (xyz, acaso); K1 = (1 no cordão que a segura, 0..). COR como no piche."""
    r = R(830); M = Malha(); Rg = 3.0
    def cacos(P, e, ns, seg, preso=0.):
        n = len(P)
        for i in range(0, n - 1, seg):
            q = P[i:min(i + seg + 1, n)];
            if len(q) < 2: continue
            k0 = len(M.p); torno(M, q, e[i:i + len(q)], ns, 1, 1, cor=lambda T, S: cor4(1 + 0 * T, .5, S, 1), cima=(.31, .2, .9)); c = q.mean(0); M.p[k0]['K0'] = np.broadcast_to(np.array([*c, r.random()], f4), (len(M.p[k0]['V']), 4)); M.p[k0]['K1'] = np.broadcast_to(np.array([preso, 0, 0, 0], f4), (len(M.p[k0]['V']), 4))
    for i in range(11):  # barras: de um polo ao outro, tortas e grossas nas pontas
        a = i * TAU / 11 + r.normal(0, .08); q = np.linspace(.04, .96, 26); el = (q - .5) * np.pi; aa = a + .28 * np.sin(q * 5 + i) + r.normal(0, .1); ro = Rg * (1 + .05 * np.sin(q * 11 + i * 2)); P = np.stack([np.cos(el) * np.cos(aa) * ro, np.sin(el) * ro * 1.12, np.cos(el) * np.sin(aa) * ro], 1); cacos(P, .10 + .20 * np.abs(q * 2 - 1) ** 2.2 + .035 * np.sin(q * 23 + i), 8, 3)
    for y in (-1.7, -.2, 1.5):  # aros que cederam
        th = np.linspace(0, TAU, 40); ro = np.sqrt(np.maximum(Rg ** 2 - (y / 1.12) ** 2, .1)); P = np.stack([np.cos(th) * ro, y + .22 * np.sin(th * 3 + y) + .10 * np.sin(th * 7), np.sin(th) * ro], 1); cacos(P, .085 + .03 * np.sin(th * 5), 7, 4)
    for i in range(16):  # fios soltos entre barras
        a, b = r.uniform(0, TAU), r.uniform(-1.1, 1.1); d = a + r.uniform(.3, .7); f = b + r.uniform(-.4, .4); q = np.linspace(0, 1, 7); el = b + (f - b) * q; az = a + (d - a) * q; ro = Rg * (1 - .10 * np.sin(q * np.pi)); cacos(np.stack([np.cos(el) * np.cos(az) * ro, np.sin(el) * ro * 1.12, np.cos(el) * np.sin(az) * ro], 1), np.full(7, .035), 5, 3)
    for i in range(14): a = r.uniform(0, TAU); el = r.uniform(-1.4, -.2); p = np.array([np.cos(el) * np.cos(a), np.sin(el) * 1.12, np.cos(el) * np.sin(a)]) * Rg; L = r.uniform(.5, 2.6); q = np.linspace(0, 1, 7); cacos(p + np.stack([.04 * np.sin(q * 6), -q * L, 0 * q], 1), np.array([.10, .055, .035, .028, .034, .055, .012]), 7, 6)
    for i in range(3): q = np.linspace(0, 1, 60); a = i * TAU / 3 + q * 26; cacos(np.stack([np.cos(a) * (.26 - .10 * q) , 3.2 + q * 118, np.sin(a) * (.26 - .10 * q)], 1), .19 + .06 * np.sin(q * 60 + i), 7, 59, 1.)     # o cordão que some no escuro
    for i in range(5):  # tirantes
        a = i * TAU / 5 + .4; q = np.linspace(0, 1, 16)[:, None]; A = np.array([np.cos(a) * .4, 3.3, np.sin(a) * .4]); B = np.array([np.cos(a) * 9, 46 + 9 * np.sin(i * 2.), np.sin(a) * 9]); cacos(A * (1 - q) + B * q + AZ(a) * 2.2 * np.sin(q * np.pi), np.full(16, .055), 6, 15, 1.)
    d = M.fecha(); d['_lod'] = False; return [d]


def varais():
    """Fios com lanterninhas entre casas vizinhas da mesma vila, e entre as costelas da vila."""
    r = R(900); G = {}; pend = []
    for v in range(3):
        cs = [c for c in CASAS if c['vila'] == v]; M = Malha(); usados = 0; pares = sorted([(np.linalg.norm(np.array(a['p']) - np.array(b['p'])), i, j) for i, a in enumerate(cs) for j, b in enumerate(cs) if i < j]); grau = [0] * len(cs)
        for d, i, j in pares:
            if usados >= 15 or not 5 < d < 30 or grau[i] > 1 or grau[j] > 1: continue
            a, b = [np.array(c['p']) + np.array(c['n']) * (c['e'] * .5 + .1) + np.array([0, c['e'] * 1.75, 0]) for c in (cs[i], cs[j])]; t = np.linspace(0, 1, 18)[:, None]; P = a + (b - a) * t - np.array([0, 1, 0]) * min(3.2, d * .13) * 4 * t * (1 - t); fora = nrm((np.array(cs[i]['n']) + np.array(cs[j]['n'])) * [1, 0, 1]); P = P + fora * .9 * np.sin(t * np.pi)
            if dist_seg(P[2:-2].astype(f4), *SEG, -1)[0].min() < .3: continue
            rp = raio_parede(np.arctan2(P[:, 2], P[:, 0]), P[:, 1]);
            if (np.hypot(P[:, 0], P[:, 2]) > rp + .2).any(): continue
            usados += 1; grau[i] += 1; grau[j] += 1; tubo(M, P, .030, 5, .75, cima=(.3, .9, .1)); n = max(2, int(d / 3.2))
            pend += [[*[float(np.interp((k + 1) / (n + 1), t[:, 0], P[:, q])) for q in range(3)], float(r.uniform(.72, 1.1))] for k in range(n)]
        G[f'varal_{v}'] = [M.fecha()]; print('varal', v, usados)
    json.dump(pend, open(f'{CON}/pendentes.json', 'w')); return G


if __name__ == '__main__':
    q = sys.argv[1:] or ['formas', 'plantas']
    if 'formas' in q:
        G = forma_parede(); pf = lambda y: .95 if y < 30 else (2.2 if y < 75 else 5.5); pc = lambda y: 1.05
        for o in FIBRAS: G[f'fibra_{o["id"]}'] = [feixe(o, int(np.clip(o['r'][1] * TAU / .42, 48, 68)), pf, 66., 95.).fecha()]
        for o in COSTELAS: G[f'costela_{o["id"]}'] = [feixe(o, int(np.clip(o['r'][4] * TAU / .46, 30, 44)), pc, 900.).fecha()]
        for o in TORAS: G[f'galeria_{o["id"]}'] = [galeria(o).fecha()]
        G |= varais(); pickle.dump(G, open(f'{CON}/formas.pkl', 'wb')); grava('formas', G); [print(k, sum(len(d['V']) for kk, g in G.items() if kk.startswith(k) for d in g)) for k in ('parede', 'fibra', 'costela', 'galeria', 'varal')]
    if 'plantas' in q:
        P = {f'lasca{v}': [fim(lasca(v))] for v in range(3)} | {f'orelhao{v}': [fim(orelhao(v))] for v in range(3)} | {f'ambar{v}': [fim(ambar(v))] for v in range(3)} | {f'casa{v}': [fim(casa(v))] for v in range(4)} | {f'degrau{v}': [fim(degrau(v), False)] for v in range(2)} | {f'pendente{v}': [fim(pendente(v), False)] for v in range(3)} | {f'casca{v}': [fim(casca(v))] for v in range(2)} | {f'piche{v}': [fim(piche(v), False)] for v in range(2)} | {f'pingos{v}': [fim(pingos(v), False)] for v in range(2)}
        P['lampiao'] = lampiao_grande(); P['gaiola'] = gaiola(); print({k: [(len(d['V']), len(d['I'])) for d in v] for k, v in P.items()}); grava('plantas', P)
