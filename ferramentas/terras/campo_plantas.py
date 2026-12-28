"""Moldes das plantas do Campo de Sol, unitários, e o girassol-lampião.
Capim (campo_capim): COR r = altura 0..1, g = acaso da folha, b = oclusão, a = secura; UV = (través, ao comprido). Folha (campo_folha): COR r = balanço, g = acaso, b = oclusão. Miudeza (campo_miudo): COR rgb, a = translucidez; UV2 = (balanço, pétala que abre 1)."""
import os; os.environ['TERRA'] = 'campo'
from campo_geo import *
from campo_formas import lamina, bolinha, estame, bracteas, taca, PHI, papoula
import mata_plantas as mp
from mata_plantas import arco, fita


def folha_capim(M, p, az, el, dobra, L, w, n, na, g, seco=0., vinco=.35, larg0=.55, torce=0.):
    C, lado = arco(p, az, el, dobra, L, n, 1.5); t = np.linspace(0, 1, n); T = nrm(np.gradient(C, axis=0)); S = np.tile(lado, (n, 1)); U = np.cross(T, S); an = torce * t; S = S * np.cos(an)[:, None] + U * np.sin(an)[:, None]; pf = (larg0 + (1 - larg0) * ss(0, .35, t)) * np.clip(1 - t ** 3.2, 0, 1) ** .9 + .004; fita(M, C, S, w, lambda a, b: np.stack([a, b], -1), lambda X, Q: np.stack([C[:, 1:2] * 0 + Q, 0 * Q + g, .30 + .70 * ss(0, .45, Q), 0 * Q + seco], -1), vinco, lambda s: pf, na)


def capim(seed, n=9, alto=(.55, 1.1), larg=.055, seg=5, na=3, raio=.55, dob=(.3, 1.5), seco=.18):
    r = R(seed); M = Malha()
    for i in range(n): a = r.uniform(0, TAU); d = r.random() ** .6 * raio; L = r.uniform(*alto); folha_capim(M, [np.cos(a) * d, -.05, np.sin(a) * d], a + r.normal(0, .9), r.uniform(1.2, 1.55), r.uniform(*dob), L, larg * r.uniform(.7, 1.3), seg, na, r.random(), 1. if r.random() < seco else r.uniform(0, .35), torce=r.normal(0, .5))
    return M


def capim_alto(seed):
    r = R(seed); M = Malha()
    for i in range(7): a = i * TAU / 7 + r.normal(0, .3); d = r.uniform(.02, .10); L = r.uniform(.6, 1.08); folha_capim(M, [np.cos(a) * d, -.03, np.sin(a) * d], a + r.normal(0, .5), r.uniform(1.25, 1.52), r.uniform(.4, 2.1), L, .030 * r.uniform(.8, 1.35), 12, 3, r.random(), 1. if r.random() < .14 else r.uniform(0, .3), .42, .7, r.normal(0, 1.1))
    return M


def espiga(seed):
    """Pendão de capim: haste, espiguetas e pelos compridos que acendem na contraluz."""
    r = R(seed); M = Malha()
    for i in range(4):
        a = r.uniform(0, TAU); L = r.uniform(.72, 1.08); C, _ = arco([np.cos(a) * .05, -.02, np.sin(a) * .05], a, r.uniform(1.38, 1.54), r.uniform(.15, .75), L, 16); t = np.linspace(0, 1, 16); torno(M, C, np.linspace(.0065, .0028, 16), 5, cor=lambda T, S: np.concatenate([lerp(hx('8a8a3a'), hx('c9a860'), S[..., None]), .3 + 0 * S[..., None]], -1).reshape(-1, 4)); M.p[-1]['UV2'] = np.stack([np.repeat(t, 6), 0 * np.repeat(t, 6)], 1).astype(f4); T = nrm(np.gradient(C, axis=0)); ini = r.uniform(.62, .72)
        for k in range(58):
            s = ini + (1 - ini) * k / 57; p = np.array([np.interp(s, t, C[:, j]) for j in range(3)]); tt = nrm(np.array([np.interp(s, t, T[:, j]) for j in range(3)])); u = nrm(np.cross(tt, [np.cos(k * PHI), .1, np.sin(k * PHI)])); e = np.sin(np.clip((s - ini) / (1 - ini) * .93 + .07, 0, 1) * np.pi) ** .6; b = p + u * .012 * e; f = p + u * .034 * e + tt * .032; l = nrm(np.cross(u, tt)) * .0075; c = lerp(hx('b88a48'), hx('e6c98a'), r.random()); M.junta([p, b + l + tt * .01, f, b - l + tt * .01], np.tile(u, (4, 1)), [[0, 0], [1, .3], [0, 1], [0, .3]], [[0, 1, 2], [0, 2, 3]], C=np.append(c, .75), UV2=(s, 0))
            for z in range(2): q = nrm(u + tt * r.uniform(.5, 1.3) + r.normal(0, .25, 3)); h = r.uniform(.05, .105) * (.4 + .6 * e); w = nrm(np.cross(q, r.normal(0, 1, 3))) * .0011; M.junta([p + w, p - w, p + q * h], np.tile(u, (3, 1)), [[0, 0], [1, 0], [0, 1]], [[0, 1, 2]], C=np.append(hx('f2dca0'), 1.), UV2=(s, 0))
    return M


def florzinha(seed, npet=5, larg=.10, comp=.17):
    """Moita de florzinhas; pétalas (UV2.y = 1) tomam a cor da instância e só abrem quando a terra acorda."""
    r = R(seed); M = Malha()
    for i in range(5):
        a = r.uniform(0, TAU); d = r.random() ** .5 * .45; h = r.uniform(.55, 1.05); C, _ = arco([np.cos(a) * d, -.03, np.sin(a) * d], a + r.normal(0, .6), 1.5, r.uniform(.1, .6), h, 8); torno(M, C, np.linspace(.013, .008, 8), 5, cor=np.append(hx('6f8a34'), .4)); M.p[-1]['UV2'] = np.stack([np.repeat(np.linspace(0, 1, 8), 6), np.zeros(48)], 1).astype(f4); c = C[-1]; ac = r.random()
        for k in range(2): P, l = arco(C[2 + k * 2], r.uniform(0, TAU), .9, .8, .30, 6); fita(M, P, np.tile(l, (6, 1)), .035, lambda a, b: np.stack([a, b], -1), np.append(hx('7a9a3a'), .7), .3, lambda s: np.sin(np.clip(s * .9 + .1, 0, 1) * 3.0) ** .8, 3); M.p[-1]['UV2'] = np.broadcast_to(np.array([.4, 0], f4), (18, 2))
        for k in range(npet):   # K0 = centro da flor; K1 = eixo da dobra e fechamento
            az = k * TAU / npet + ac * 6; t = np.linspace(0, 1, 6); X, S = np.meshgrid(np.linspace(-1, 1, 5), t); w = larg * np.sin(np.clip(S * .84 + .10, 0, 1) * np.pi) ** .6; ra = .012 + comp * S; y = .05 * S - .06 * S ** 3 + .02 * X * X + .012 * np.cos(X * 6) * S; dv = np.array([np.cos(az), 0, np.sin(az)]); lt = np.array([-np.sin(az), 0, np.cos(az)]); V = c + ra[..., None] * dv + y[..., None] * np.array([0, 1, 0]) + (X * w)[..., None] * lt; ce = (.62 + .38 * ss(0, .4, S) - .10 * np.exp(-(X / .12) ** 2)); M.junta(V, np.broadcast_to([0., 1, 0], V.shape) - .5 * dv * S[..., None], np.stack([X * .5 + .5, S], -1), faixas(6, 5), C=np.stack([ce, S, 0 * S + ac, .95 + 0 * S], -1).reshape(-1, 4), UV2=(1, 1)); M.p[-1]['FC'] = c
        for k in range(7): q = np.sqrt((k + .5) / 7); bolinha(M, c + np.array([np.cos(k * PHI) * q * .032, .012 + .018 * (1 - q * q), np.sin(k * PHI) * q * .030]), [np.cos(k * PHI) * q, 1.2, np.sin(k * PHI) * q], .013, .018, hx('e8b020') * r.uniform(.8, 1.1), .3, 5, uv2=(1, 0))
    for p in M.p: p.pop('FC', None)
    return M


def trevo_flor(seed):
    """Flor de trevo: bola de tubinhos rosados, os de baixo caídos e secos."""
    r = R(seed); M = Malha()
    for i in range(3):
        a = i * 2.1 + r.normal(0, .3); d = r.uniform(.05, .4); h = r.uniform(.62, 1.); C, _ = arco([np.cos(a) * d, -.03, np.sin(a) * d], a, 1.5, r.uniform(.05, .45), h, 8); torno(M, C, np.linspace(.015, .011, 8), 5, cor=np.append(hx('7a8f3e'), .35)); M.p[-1]['UV2'] = np.stack([np.repeat(np.linspace(0, 1, 8), 6), np.zeros(48)], 1).astype(f4); c = C[-1] + [0, .03, 0]
        for k in range(64):
            z = 1 - 1.75 * (k + .5) / 64; q = np.sqrt(1 - z * z); D = np.array([np.cos(k * PHI) * q, z, np.sin(k * PHI) * q]); D = nrm(D + [0, .35 if z > -.3 else -.5, 0]); t = np.linspace(0, 1, 4)[:, None]; L = r.uniform(.085, .115); P = c + D * (.02 + L * t); l = nrm(np.cross(D, [0.1, 1, 0.2])); v = 1 - (k + .5) / 64; co = lerp(hx('8a5a4a'), hx('e8a8c8'), ss(.12, .35, v)); co = lerp(co, hx('f6e6ee'), ss(.55, 1, v)); fita(M, P, np.tile(l, (4, 1)), .016, lambda a, b: np.stack([a, b], -1), lambda X, S: np.concatenate([co * (.55 + .5 * S[..., None]), .8 + 0 * S[..., None]], -1), .8, lambda s: .5 + .5 * np.sin(np.clip(s * .8 + .1, 0, 1) * 3.1), 3); M.p[-1]['UV2'] = np.broadcast_to(np.array([1, 0], f4), (12, 2))
    return M


def folha_talo(kind, seed):
    """Folhas presas ao talo: base na origem, cresce para +Z, face para +Y. COR r balanço, g acaso, b oclusão."""
    r = R(seed); M = Malha(); n = 26; s = np.linspace(0, 1, n); nx = 11
    if kind == 'girassol': pec, W, cai, corda = .22, .40, 1.35, lambda q: np.sin(np.clip(q ** .62 * .97 + .03, 0, 1) * np.pi) ** .85 * (1 + .05 * np.abs(np.sin(q * 34))) * (1 + .35 * np.exp(-(q / .10) ** 2))
    elif kind == 'margarida': pec, W, cai, corda = .10, .13, 1.0, lambda q: (np.sin(np.clip(q ** 1.5 * .9 + .10, 0, 1) * np.pi) ** .7) * (1 + .30 * np.sin(q * 38)) + .03
    elif kind == 'papoula': pec, W, cai, corda = .10, .24, 1.2, lambda q: (np.sin(np.clip(q * .93 + .07, 0, 1) * np.pi) ** .8) * (.52 + .48 * np.abs(np.sin(q * 15.7)) ** .7) + .02
    else: pec, W, cai, corda = .04, .085, .9, lambda q: np.sin(np.clip(q * .92 + .08, 0, 1) * np.pi) ** .8 + .01
    q = np.clip((s - pec) / (1 - pec), 0, 1); w = np.where(s < pec, .018, np.maximum(.018, W * corda(q))); an = 1.05 - cai * s ** 1.2; d = np.stack([0 * s, np.sin(an), np.cos(an)], 1); C = np.concatenate([[np.zeros(3)], np.cumsum((d[1:] + d[:-1]) / 2 / (n - 1), 0)]); f = r.uniform(0, 7, 3); X, S = np.meshgrid(np.linspace(-1, 1, nx), s); U = np.stack([0 * s, np.cos(an), -np.sin(an)], 1); ond = .022 * np.sin(S * 17 + np.sign(X) * 1.3 + f[0]) * np.abs(X) ** 1.5 * (W / .3) + .10 * W * np.abs(X) - .05 * W * X * X; ond = ond * ss(pec, pec + .1, S); V = C[:, None] + np.stack([X * w[:, None], 0 * X, 0 * X], -1) + U[:, None] * ond[..., None]; V[..., 2] += (X ** 2 * .10 * (kind == 'girassol') * -np.exp(-((S - pec) / .10) ** 2))
    I = faixas(n, nx); N = normais(V.reshape(-1, 3), I); N *= np.sign((N * np.repeat(U, nx, 0)).sum(1, keepdims=True) + 1e-9); g = r.random(); M.junta(V, N, np.stack([X * .5 + .5, np.clip((S - pec) / (1 - pec), 0, 1)], -1), I, C=np.stack([S ** 1.4, 0 * S + g, .55 + .45 * S, (S < pec) * 1.], -1).reshape(-1, 4)); return M


def roseta(seed):
    """Dente-de-leão no chão: folhas serrilhadas em roseta."""
    r = R(seed); M = Malha(); n = 30; s = np.linspace(0, 1, n); nx = 5
    for i in range(11):
        az = i * PHI; L = r.uniform(.6, 1.05); C, lado = arco([0, .0, 0], az, r.uniform(.35, .95), r.uniform(.6, 1.3), L, n); k = 9; dente = 1 - .62 * ((s * k) % 1) * ss(.1, .3, s) * (1 - ss(.86, 1, s)); w = .11 * np.clip(s * 1.6 + .12, 0, 1) * np.clip(1.02 - s ** 5, 0, 1) * dente + .003; g = r.random(); fita(M, C, np.tile(lado, (n, 1)), 1., lambda a, b: np.stack([a, b], -1), lambda X, S: np.stack([S * .7, 0 * S + g, .35 + .65 * S, 0 * S], -1), .22, lambda q: w, nx)
    return M


def pelos(seed, n=11):
    """Canteiro de pelos de talo, 1 x 1, crescendo em +Y."""
    r = R(seed); M = Malha()
    for i in range(n): p = np.array([r.uniform(-.5, .5), 0, r.uniform(-.5, .5)]); d = nrm(np.array([r.normal(0, .35), 1, r.normal(0, .35)])); L = r.uniform(.35, 1.); w = nrm(np.cross(d, r.normal(0, 1, 3))) * .020; M.junta([p + w, p - w, p + d * L], np.tile(d, (3, 1)), [[0, 0], [1, 0], [0, 1]], [[0, 1, 2]], C=np.append(hx('e8e6c0'), 1.), UV2=(0, 0))
    return M


def longe_flor(seed):
    """Flor de fundo: talo e disco de pétalas, para a borda da colina. UV2.y = 1 nas pétalas."""
    r = R(seed); M = Malha(); t = np.linspace(0, 1, 5); C = np.stack([.08 * t ** 2, t, .03 * t], 1); torno(M, C, np.full(5, .011), 4, cor=np.append(hx('5f7a30'), .3), uv2=(0, 0)); c = C[-1]; th = np.linspace(0, TAU, 27); q = np.array([.04, .10, .17]); TH, Q = np.meshgrid(th, q); w = np.where(np.arange(27) % 2 == 0, 1., .80); V = c + np.stack([np.cos(TH) * Q * np.where(Q > .15, w, 1), .02 + .05 * np.sin(Q * 13) - .25 * Q, np.sin(TH) * Q * np.where(Q > .15, w, 1)], -1); M.junta(V, np.broadcast_to([0, 1., 0], V.shape), np.stack([TH, Q], -1), faixas(3, 27), C=np.stack([.7 + .3 * Q / .17, Q / .17, .5 + 0 * Q, .95 + 0 * Q], -1).reshape(-1, 4), UV2=(1, 1)); th = th[::3]; TH, Q = np.meshgrid(th, [0, .03, .045]); V = c + np.stack([np.cos(TH) * Q, .055 - Q * Q * 6, np.sin(TH) * Q], -1); M.junta(V, np.broadcast_to([0, 1., 0], V.shape), np.stack([TH, Q], -1), faixas(3, 9), C=np.append(hx('d8981c'), .3), UV2=(1, 0)); return M


def borboleta():
    """Quatro asas e corpo; a batida é no shader. UV2 = (lado -1/1 em 0..1, parte 0 corpo .5 traseira 1 dianteira); UV desenha o padrão."""
    M = Malha()
    def asa(pts, parte):
        p = np.array(pts, float); q = np.vstack([p, p[:1]]); u = np.linspace(0, 1, 33); d = np.r_[0, np.cumsum(np.linalg.norm(np.diff(q, axis=0), axis=1))]; d /= d[-1]; o = np.stack([np.interp(u, d, q[:, k]) for k in range(2)], 1)
        for _ in range(3): o = (np.roll(o[:-1], 1, 0) + 2 * o[:-1] + np.roll(o[:-1], -1, 0)) / 4; o = np.vstack([o, o[:1]])
        for l in (-1, 1): K = np.array([0, .35, .7, 1.]); V = np.array([[l * o[j, 0] * k, .0, o[j, 1] * k] for k in K for j in range(33)]); M.junta(V, np.tile([0, 1., 0], (len(V), 1)), np.stack([V[:, 0] * l, V[:, 2]], 1), faixas(4, 33), C=np.stack([np.repeat(K, 33), np.tile(u, 4), 0 * V[:, 0] + parte, 0 * V[:, 0] + 1], -1), UV2=(l * .5 + .5, parte))
    asa([(0, -.05), (.35, -.55), (.85, -.95), (1.05, -.80), (1.0, -.40), (.72, .02), (.25, .10)], 1.); asa([(0, .0), (.45, .05), (.80, .25), (.82, .62), (.55, .90), (.28, .78), (.08, .35)], .5)
    s = np.linspace(-.55, .55, 9); C = np.stack([0 * s, 0 * s, s], 1); torno(M, C, .055 * np.sin(np.linspace(.3, 2.9, 9)), 6, cor=(.1, 0, 0, 0), uv2=(.5, 0), cima=(0, 1, 0)); return M


def lampiao(k):
    """Girassol-lampião: [pétalas (mata_plantas.petalas: dobra no shader), miolo-brasa, corpo, folhas]. Coração a 7 do chão."""
    r = R(900 + k); M = Malha(); pf = lambda a, b: (lambda s: np.sin(np.clip(.06 + s ** a * .94, 0, 1) * np.pi) ** b + .02)
    n = [21, 18, 24][k]; murcha = (.95, -2.5); L = [7.6, 8.2, 7.2][k]
    mp.petalas(M, r, n, L, [1.02, 1.18, .92][k], murcha, (.10, -.42), (.9, .45), (2.35, 6.75), (0, .5), pf(.8, .75), nx=11, ny=24, var=.08); mp.petalas(M, r, n, L * .93, .95, (1.05, -2.6), (.42, -.50), (.95, .5), (2.25, 6.95), (.2, .7), pf(.8, .75), az0=TAU / n / 2, matiz=.35, nx=11, ny=24, var=.08); mp.petalas(M, r, n - 5, L * .74, .82, (1.2, -2.7), (.82, -.45), (1., .55), (2.1, 7.1), (.4, 1.), pf(.8, .75), az0=.1, matiz=.8, nx=9, ny=20, var=.10)
    m = Malha(); N = 760; q = np.sqrt((np.arange(N) + .5) / N); a = np.arange(N) * PHI
    for i in range(N):  # COR r = parte (0 brasa, 1 floreta da borda), g = raio, b = acaso
        t = q[i]; ro = t * 2.45; y = 7.0 + .55 * np.sin(np.clip(t * 1.2, 0, 1) * np.pi) - .25 * ss(.8, 1, t) - .15; nn = nrm(np.array([np.cos(a[i]) * (t - .4), .8, np.sin(a[i]) * (t - .4)])); borda = t > .72; b0 = m.n; bolinha(m, np.array([np.cos(a[i]) * ro, y, np.sin(a[i]) * ro]), nn, .074, (.18 if not borda else .34) * r.uniform(.85, 1.2), np.ones(3), 1, 6, topo=.6 if not borda else 1.25, ponta=None if not borda else .72); h = np.repeat([0, .6, .95, 1.], [6, 6, 6, 1]); m.p[-1]['C'] = np.stack([0 * h + borda, 0 * h + t, 0 * h + r.random(), h], 1).astype(f4)
    th = np.linspace(0, TAU, 49); K = np.linspace(0, 1, 7); TH, Q = np.meshgrid(th, K); V = np.stack([np.cos(TH) * Q * 2.5, 6.95 + .50 * np.sin(np.clip(Q * 1.2, 0, 1) * np.pi) - .30 * ss(.8, 1, Q) - .15, np.sin(TH) * Q * 2.5], -1); m.junta(V, np.broadcast_to([0, 1., 0], V.shape), np.stack([TH, Q], -1), faixas(7, 49), C=np.stack([0 * Q, Q, .5 + 0 * Q, 0 * Q], -1).reshape(-1, 4), UV2=(0, 0))
    t = np.linspace(0, 1, 26); C = np.stack([np.sin(t * 2.6 + k) * .7 * (1 - t), -1.2 + 7.6 * t, np.cos(t * 2.2 + k * 2) * .7 * (1 - t)], 1); c = Malha(); torno(c, C, .78 - .22 * t + .9 * ss(.90, 1, t), 24, 2, 3., lambda T, S, R_: .055 * R_ * np.cos(8 * T + S * .2), cor=lambda T, S: np.concatenate([lerp(hx('6a6a34'), hx('6f8f34'), S[..., None]) * (.5 + .5 * ss(0, .15, S))[..., None], .25 + 0 * S[..., None]], -1).reshape(-1, 4), uv2=(0, 0)); taca(c, [.7, 1.2, 2.2, 2.6, 2.5], [6.1, 6.25, 6.6, 6.9, 7.0], hx('6a8a30'), 32, .2); b = Malha(); bracteas(b, 21, .10, .50, -.09, .085, hx('7a9a38'), .055, k, 3); c.une(b, np.eye(3) * 7.2, np.array([0, 6.75, 0])); f = Malha()
    for i in range(5):
        az = i * PHI + k; y = .10 + .13 * i; p = np.array([np.interp(y, t, C[:, j]) for j in range(3)]); e = r.uniform(5.5, 7.5) * (1.1 - .5 * y); h = folha_talo('girassol', 40 + i + k * 7); A = np.array([[-np.sin(az), 0, np.cos(az)], [0, 1, 0], [np.cos(az), 0, np.sin(az)]]).T; f.une(h, A * e, p + np.array([np.cos(az), 0, np.sin(az)]) * .6)
    p = M.fecha(); p['_lod'] = False; return [p, m.fecha(), c.fecha(), f.fecha()]


if __name__ == '__main__':
    G = {'capim0': capim(1), 'capim1': capim(2, 8, (.6, 1.15), .048, 5, 3, .5, (.6, 2.0), .25), 'capim2': capim(3, 11, (.4, .95), .040, 4, 3, .7, (.2, 1.2), .15), 'capim_longe': capim(4, 7, (.6, 1.15), .11, 4, 2, .75, (.3, 1.3), .2), 'capim_alto0': capim_alto(5), 'capim_alto1': capim_alto(6), 'espiga': espiga(7), 'florzinha': florzinha(8), 'florzinha2': florzinha(9, 8, .055, .20), 'trevo_flor': trevo_flor(10), 'trevos': mp.trevos(3), 'roseta': roseta(11), 'pelos': pelos(12), 'longe_flor': longe_flor(13), 'borboleta': borboleta()}
    for i, k in enumerate(('margarida', 'girassol', 'dente', 'papoula', 'campanula')):
        if k != 'dente': G[f'folha_{i}'] = folha_talo(k, 20 + i)
    G = {k: [v.fecha()] for k, v in G.items()}
    for k in ('capim0', 'capim1', 'capim2', 'capim_longe', 'pelos', 'borboleta', 'longe_flor'): G[k][0]['_lod'] = False
    for i in range(3): G[f'lampiao{i}'] = lampiao(i)
    for k, v in G.items(): print(k, [len(d['I']) for d in v], end=' | ')
    grava('plantas', G)
