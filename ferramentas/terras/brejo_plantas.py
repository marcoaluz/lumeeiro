"""Moldes do Brejo (medida 1, escalados na semeadura) e as três ninfeias-lampião.
Pintadas no vértice (brejo_planta): COR rgb, a = translucidez; UV2 = (balanço, tipo: 0 lâmina com nervuras, 1 veludo, 2 haste lisa, 3 folha larga)."""
from bc_base import *
import brejo_formas as bf
mpa = lambda a, b: np.stack([a, b], -1)


def vitoria(seed, na=96):
    """Vitória-régia de raio 1: prato de borda erguida, dois cortes, costelas por baixo. COR r = oclusão, g = face (0 cima, 1 baixo), b = raio desenrolado, a = acaso."""
    r = R(seed); M = Malha(); th = np.linspace(0, TAU, na + 1); hb = r.uniform(.105, .15); s = np.concatenate([np.linspace(0, .84, 8), np.linspace(.87, 1., 8)[0:]]); f = r.uniform(0, 7, 4)
    TH, Sx = np.meshgrid(th, s); on = np.cos(3 * TH + f[0]) * .4 + np.cos(5 * TH + f[1]) * .3 + np.cos(8 * TH + f[2]) * .22 + np.cos(13 * TH + f[3]) * .12; corte = np.exp(-(np.minimum(np.abs(TH), TAU - np.abs(TH)) / .055) ** 2) + np.exp(-((TH - np.pi) / .045) ** 2) * .8
    def sup(TH, Sx, on, corte, fora):
        ang = ss(.84, .905, Sx) * (1.36 + .16 * on); t = np.clip((Sx - .84) / .16, 0, 1); rad = np.minimum(Sx, .84) / .84 * .90 + t * .16 * np.cos(ang) * .75; alt_ = t * hb * np.sin(np.minimum(ang, 1.5)) * (1 + .16 * on) * (1 - .55 * corte * t); rad = rad * (1 - .10 * corte * ss(.6, 1, Sx)) * (1 + .012 * on); y = .020 + alt_ + .007 * np.cos(rad * 9 + f[0]) * (1 - t) - .006 * (1 - Sx) + .005 * on * Sx; return np.stack([np.cos(TH) * rad, y, np.sin(TH) * rad], -1)
    V = sup(TH, Sx, on, corte, 0); N = grade_n(V); N *= np.sign(N[0:1, :, 1:2].mean() + 1e-9); N = np.where(((N * np.stack([-np.cos(TH) * .4, 0 * TH + 1, -np.sin(TH) * .4], -1)).sum(-1) < 0)[..., None], -N, N); uv = np.stack([(np.cos(TH) * Sx / 1.02 * .5 + .5) * .5, np.sin(TH) * Sx / 1.02 * .5 + .5], -1); ao = .55 + .45 * np.where(Sx < .84, ss(.95, .6, Sx) * .5 + .5, ss(.84, 1, Sx)); q = r.random(); C = np.stack([ao, 0 * Sx, Sx, 0 * Sx + q], -1).reshape(-1, 4); I = faixas(len(s), na + 1); M.junta(V, N, uv, I, C=C)
    nerv = np.maximum(0, np.cos(TH * 24)) ** 4 * .016 * ss(.5, .9, Sx) * (1 - .6 * ss(.95, 1, Sx)); V2 = V - N * (.008 + nerv)[..., None]; uv2 = uv.copy(); uv2[..., 0] += .5; M.junta(V2, -N, uv2, I, C=np.stack([.35 + .65 * ss(.0, hb, V[..., 1]), 0 * Sx + 1, Sx, 0 * Sx + q], -1).reshape(-1, 4)); return M


def folhinhas(seed):
    """Moita de folhas de ninfeia, chatas, com um talho. Mesmo material da vitória-régia."""
    r = R(seed); M = Malha(); ps = []
    for i in range(9):
        for _ in range(20):
            e = r.uniform(.20, .40); a = r.uniform(0, TAU); d = r.random() ** .5 * .8; p = np.array([np.cos(a) * d, np.sin(a) * d])
            if all(np.hypot(*(p - q)) > (e + w) * .72 for q, w in ps): break
        ps.append((p, e)); a0 = r.uniform(0, TAU); th = np.linspace(.13, TAU - .13, 23); s = np.array([0, .4, .75, .93, 1.]); TH, Sx = np.meshgrid(th, s); on = np.cos(3 * TH + a0) * .6 + np.cos(5 * TH + i) * .4; V = np.stack([p[0] + np.cos(TH + a0) * Sx * e * (1 + .02 * on), .006 + .005 * (i % 4) + e * (.045 * ss(.7, 1, Sx) * (.6 + on * .7)), p[1] + np.sin(TH + a0) * Sx * e * (1 + .02 * on)], -1); N = np.stack([-np.cos(TH + a0) * ss(.7, 1, Sx) * .2, 1 + 0 * TH, -np.sin(TH + a0) * ss(.7, 1, Sx) * .2], -1); M.junta(V, N, np.stack([(np.cos(TH) * Sx * .80 * .5 + .5) * .5, np.sin(TH) * Sx * .80 * .5 + .5], -1), faixas(5, 23), C=np.stack([.8 + .2 * Sx, 0 * Sx, Sx * .8, 0 * Sx + r.random()], -1).reshape(-1, 4))
    return M


def ninfeia(seed):
    """Ninfeia miúda: aberta em V, fechada em K0 (posição) e K1 (normal). COR r = matiz ao longo, g = verticilo, b = acaso, a = 1 pétala / 0 miolo."""
    r = R(seed); M = Malha()
    def pet(az, L, W, a0, a1, f0, f1, ver, base, mi=1.):
        n, m = 8, 5; s = np.linspace(0, 1, n); x = np.linspace(-1, 1, m); X, S = np.meshgrid(x, s); w = W * (np.clip(S, .02, 1) ** .55 * np.clip(1.0 - S, 0, 1) ** .55 * 1.75 + .12 * (1 - S))
        def pos(e0, e1, cup): an = e0 + e1 * s; c = np.concatenate([[[0, 0]], np.cumsum(np.stack([np.cos(an), np.sin(an)], 1)[1:] * L / (n - 1), 0)]); nn = np.stack([-np.sin(an), np.cos(an)], 1); lx = X * w; h = cup * lx * lx / max(W, 1e-3); rr = base[0] + c[:, None, 0] + nn[:, None, 0] * h; yy = base[1] + c[:, None, 1] + nn[:, None, 1] * h; return np.stack([rr * np.cos(az) - lx * np.sin(az), yy, rr * np.sin(az) + lx * np.cos(az)], -1)
        A = pos(a0, a1, .5); F = pos(f0, f1, 1.1); NA = grade_n(A); NF = grade_n(F); cima = np.array([-np.cos(az) * np.sin(a0), np.cos(a0), -np.sin(az) * np.sin(a0)]); sg = np.sign((NA * cima).sum(-1).mean()); sf = np.sign((NF * np.array([-np.cos(az), .2, -np.sin(az)])).sum(-1).mean()); q = r.random()
        M.junta(A, NA * sg, np.stack([X * .5 + .5, S], -1), faixas(n, m), C=np.stack([S, 0 * S + ver, 0 * S + q, 0 * S + mi], -1).reshape(-1, 4), K0=np.concatenate([F, 0 * S[..., None] + q], -1).reshape(-1, 4), K1=np.concatenate([NF * sf, 0 * S[..., None]], -1).reshape(-1, 4), K2=np.zeros((n * m, 4), f4), vira=False)
    for v, (n, L, W, a0, a1, f0, f1) in enumerate([(5, 1.0, .20, .05, .25, 1.05, .75), (9, .98, .17, .35, .35, 1.15, .6), (9, .88, .15, .72, .35, 1.25, .5), (7, .72, .12, 1.05, .30, 1.35, .4)]):
        for i in range(n): pet((i + v * .5) * TAU / n + r.normal(0, .06), L * r.uniform(.92, 1.05), W, a0 + r.normal(0, .06), a1, f0, f1, v / 3, (.06, .08 + .03 * v))
    for i in range(26): az = i * 2.4; e = r.uniform(.7, 1.3); pet(az, r.uniform(.24, .34), .028, e, -.3, 1.45, .1, 1., (.05, .14), 0.)
    return M


def aguape(seed, flor):
    """Aguapé: roseta de folhas redondas e brilhantes com bojo no cabo; às vezes a espiga lilás."""
    r = R(seed); M = Malha(); fita2 = bf.fita2
    for i in range(9):
        az = i * 2.4 + r.uniform(-.3, .3); el = r.uniform(.75, 1.35) if i > 2 else r.uniform(1.25, 1.5); H = r.uniform(.42, .72) * (1.1 if i < 3 else .9); C, l = mp.arco([np.cos(az) * .05, -.03, np.sin(az) * .05], az, el, -.25, H, 9); t = np.linspace(0, 1, 9); torno(M, C, .018 + .050 * np.exp(-((t - .38) / .22) ** 2) * r.uniform(.7, 1.2), 8, 1, .5, cor=lambda T, S: np.concatenate([hx('7a9a4a') * (1 - S[..., None] * .4), .6 + 0 * S[..., None]], -1).reshape(-1, 4)); M.p[-1]['UV2'] = np.stack([np.repeat(t * .4, 9), np.full(81, 2.)], 1).astype(f4)
        L = r.uniform(.30, .42); u = np.linspace(0, 1, 9); x = np.linspace(-1, 1, 7); X, S = np.meshgrid(x, u); w = L * .55 * np.sin(np.clip(S * .97 + .03, 0, 1) ** .62 * np.pi) ** .62; e2 = el - .75; d = np.array([np.cos(az) * np.cos(e2), np.sin(e2), np.sin(az) * np.cos(e2)]); up = nrm(np.cross(l, d)); up *= np.sign(up[1] + 1e-9); P = C[-1] + d * (S * L)[..., None] + l * (X * w)[..., None] + up * ((X * w) ** 2 * 1.5 - (S - .4) ** 2 * L * .55 + .09 * L)[..., None]; N = grade_n(P); N *= np.sign((N * up).sum(-1).mean()); g = r.uniform(.85, 1.15); c = (hx('2f6a2a') * (1 - S[..., None]) + hx('5f9a3a') * S[..., None]) * g; M.junta(P, N, np.stack([X * .5 + .5, S], -1), faixas(9, 7), C=np.concatenate([c, .5 + 0 * S[..., None]], -1).reshape(-1, 4), UV2=np.stack([.4 + .2 * S, 3 + 0 * S], -1).reshape(-1, 2))
    if flor:
        C, _ = mp.arco([0, 0, 0], r.uniform(0, 7), 1.5, .2, 1.0, 10); torno(M, C, np.linspace(.022, .012, 10), 7, 1, .5, cor=np.append(hx('6a8a44'), .4)); M.p[-1]['UV2'] = np.stack([np.repeat(np.linspace(0, .7, 10), 8), np.full(80, 2.)], 1).astype(f4)
        for j in range(11):
            az = j * 2.4; p = C[-1] - [0, .032 * j, 0]; fr = np.array([np.cos(az), .25, np.sin(az)])
            for k in range(6): b = k * TAU / 6 + j; la = nrm(np.cross(fr, [0, 1, 0])); cu = np.cross(la, fr); dd = la * np.cos(b) + cu * np.sin(b); q = np.linspace(0, 1, 4)[:, None]; P = p + fr * .035 + dd * .105 * q + fr * (.05 * q - .03 * q * q); mp.fita(M, P, np.tile(np.cross(fr, dd), (4, 1)), .036, mpa, np.append(hx('b49ae0') if k else hx('8a6ad0'), .85), .1, lambda s: np.sin(np.clip(s, 0, 1) ** .8 * 2.7 + .25), 3); M.p[-1]['UV2'] = np.broadcast_to(np.array([.75, 3], f4), (12, 2))
            M.p[-1]['C'] = np.broadcast_to(np.append(hx('f0c840'), .9).astype(f4), (12, 4)).copy() if j % 2 == 0 else M.p[-1]['C']
    return M


def taboinha(seed, espigas):
    """Moita só visual de taboas, medida 1."""
    r = R(seed); M = Malha()
    for i in range(espigas):
        a = r.uniform(0, TAU); p = np.array([np.cos(a) * r.uniform(.02, .16), -.03, np.sin(a) * r.uniform(.02, .16)]); h = r.uniform(.8, 1.05); inc = r.normal(0, .06, 3) * [1, 0, 1]; e = h * .17; m = Malha(); bf.taboa(m, (np.array([p, p + inc * .45 + [0, h * .55, 0], p + inc + [0, h - e, 0], p + inc * 1.12 + [0, h, 0]]) * 20).tolist(), [.3, .3, .42, .42], e * 20, h * 20, r, 3, 6, .6); M.une(m, np.eye(3) / 20)
    for i in range(13): az = i * 2.4 + r.uniform(-.3, .3); d = r.random() ** .5 * .20; L = r.uniform(.55, 1.1); C, l = mp.arco([np.cos(az) * d, -.03, np.sin(az) * d], az + r.normal(0, .5), r.uniform(1.3, 1.52), r.uniform(.1, .7) if r.random() < .7 else r.uniform(1.4, 2.6), L, 8, 2.2); g = r.uniform(.75, 1.15); bf.fita2(M, C, np.tile(l, (8, 1)), .0165, hx('2c4220') * g, hx('7d8f3e') * g if r.random() > .25 else hx('8a7038') * g, .8, vinco=.35, tr=.55)
    return M


def capim(seed):
    r = R(seed); M = Malha()
    for i in range(24): az = r.uniform(0, TAU); d = r.random() ** .5 * .22; L = r.uniform(.5, 1.05); C, l = mp.arco([np.cos(az) * d, -.03, np.sin(az) * d], az + r.normal(0, .4), r.uniform(1.1, 1.5), r.uniform(.5, 1.7), L, 6, 1.6); g = r.uniform(.7, 1.2); bf.fita2(M, C, np.tile(l, (6, 1)), .012, hx('2a3f1c') * g, hx('8a9a48') * g, 1., vinco=.3, na=2 if i % 3 else 3, tr=.6)
    return M


def pneuma(seed):
    """Raízes que respiram: dedos que furam o lodo."""
    r = R(seed); M = Malha()
    for i in range(8): a = r.uniform(0, TAU); d = r.random() ** .5 * .8; h = r.uniform(.25, 1.); C, _ = mp.arco([np.cos(a) * d, -.12, np.sin(a) * d], a, 1.5, r.uniform(-.3, .3), h + .12, 6); q = np.linspace(0, 1, 6); torno(M, C, .055 * h ** .5 * np.array([1.25, 1, .92, .8, .55, .08]), 7, 1, .5, lambda T, S, Rx: .10 * Rx * np.cos(3 * T + S * 20), cor=lambda T, S: np.concatenate([(hx('3a3a22') * (1 - S[..., None]) + hx('8a7458') * S[..., None]), 0 * S[..., None]], -1).reshape(-1, 4)); M.p[-1]['UV2'] = np.zeros((48, 2), f4)
    return M


def muda(seed):
    """Mudinha de mangue com folhas do atlas da mata (material de folhagem)."""
    r = R(seed); M = Malha(); C, _ = mp.arco([0, -.05, 0], r.uniform(0, 7), 1.5, .25, 1., 9); g0 = r.random(); torno(M, C, np.linspace(.022, .010, 9), 6, cor=lambda T, S: np.stack([.4 * S, 0 * S + g0, .5 + .5 * S, 1 + 0 * S], -1).reshape(-1, 4)); M.p[-1]['UV'][:] = [.125, .62]
    for j in range(7):
        k = 3 + j * .8; p = np.array([np.interp(k, np.arange(9), C[:, i]) for i in range(3)])
        for q in (0, 1): az = j * 1.57 + q * np.pi + r.uniform(-.2, .2); L = r.uniform(.30, .42) * (1 - .05 * j); P, l = mp.arco(p, az, r.uniform(.3, .8), r.uniform(.4, .9), L, 6); g = r.random(); mp.fita(M, P, np.tile(l, (6, 1)), L * .27, mp.VIVA[(j + q) % 2], lambda X, S: np.stack([.4 + .3 * S, 0 * S + g, .7 + .3 * S, 0 * S], -1), .25, na=3)
    return M


def veu(seed, n=9):
    """Cortina de barba-de-velho, medida 1 para baixo. Atlas brejo_barba (4 mechas)."""
    r = R(seed); M = Malha()
    for i in range(n):
        p = np.array([r.normal(0, .22), .02, r.normal(0, .10)]); L = r.uniform(.40, 1.) ** .8; t = np.linspace(0, 1, 7); az = r.uniform(0, TAU); C = p + np.stack([np.sin(t * 3 + az) * .035 * t, -t * L, np.cos(t * 3 + az) * .035 * t], 1); k = r.integers(4); g = r.random()
        for z in (0, 1): a2 = az + z * 1.57; mp.fita(M, C, np.tile([np.cos(a2), 0, np.sin(a2)], (7, 1)), .085, lambda a, b: np.stack([(k + .02 + a * .96) / 4, .005 + b * .98], -1), lambda X, S: np.stack([S ** 1.3, 0 * S + g, .55 + .45 * S, 0 * S], -1), na=2, perfil=lambda s: .9 + .25 * np.sin(s * 3.))
    for q in M.p: q['N'] = nrm(q['N'] * .5 + q['V'] * [1.5, 0, 1.5] + [0, .15, 0]).astype(f4)
    return M


def boia(seed):
    """Pétalas caídas que boiam em volta das ninfeias."""
    r = R(seed); M = Malha()
    for i in range(6): a = r.uniform(0, TAU); d = r.random() ** .5; az = r.uniform(0, TAU); L = r.uniform(.22, .36); s = np.linspace(-.5, .5, 5); C = np.stack([np.cos(a) * d + np.cos(az) * s * L, .025 + .35 * L * s ** 2 * 1.2, np.sin(a) * d + np.sin(az) * s * L], 1); c = [hx('f0c8d0'), hx('e89ab0'), hx('f4e8d0')][i % 3]; mp.fita(M, C, np.tile([-np.sin(az), 0, np.cos(az)], (5, 1)), L * .30, mpa, np.append(c, .8), .22, lambda t: np.sin(np.clip(t, 0, 1) ** .8 * 2.8 + .2), 3); M.p[-1]['UV2'] = np.broadcast_to(np.array([.0, 3], f4), (15, 2))
    return M


def flor(k):
    """Ninfeia-lampião: quatro voltas de pétalas em taça, miolo de brasa a 7 unidades da água, haste grossa e sépalas."""
    r = R(6100 + k); M = Malha(); P = lambda a, b: (lambda s: np.clip(s, 1e-4, 1) ** a * np.clip(1 - s, 0, 1) ** b + .12 * (1 - s)); n = [9, 8, 10][k]; fe = lambda a, L, b: fecha_em(a, L, b, .22)
    mp.petalas(M, r, 5, 8.0, 1.9, fe(1.02, 8., 1.), (.02, .30), (1.15, .45), (1.0, 6.1), (0, .35), P(.55, .5), matiz=0., az0=.2, nx=13)
    mp.petalas(M, r, n, 8.4, 1.75, fe(1.06, 8.4, .95), (.26, .42), (1.1, .50), (.95, 6.35), (.05, .55), P(.55, .55), matiz=.1); mp.petalas(M, r, n, 7.8, 1.55, fe(1.12, 7.8, .85), (.58, .45), (1.1, .55), (.85, 6.6), (.2, .75), P(.55, .6), az0=.35, matiz=.35)
    mp.petalas(M, r, n - 1, 6.6, 1.25, fe(1.18, 6.6, .75), (.92, .42), (1.1, .6), (.75, 6.8), (.4, 1.), P(.55, .65), az0=.15, matiz=.7)
    m = mp.miolo([0, 3, 4][k] if k else 0, r); t = np.linspace(0, 1, 18); C = np.stack([np.sin(t * 2.4 + k) * 1.1 * (1 - t), -1.5 + 7.8 * t, np.cos(t * 2.1 + k * 2) * 1.0 * (1 - t)], 1); B = Malha(); torno(B, C, .60 - .14 * t + .55 * ss(.88, 1, t), 26, 3, 3., lambda T, S, Rx: .045 * Rx * np.cos(6 * T + S * .5), cor=lambda T, S: np.concatenate([hx('5a2a2a') * (1 - S[..., None]) + hx('5a6a34') * S[..., None], .3 + 0 * S[..., None]], -1).reshape(-1, 4), uv2=(0, 1))
    for i in range(420): j = r.integers(1, 17); a = r.uniform(0, TAU); b = C[j] + (C[j + 1] - C[j]) * r.random(); d = np.array([np.cos(a), .15, np.sin(a)]); rr = np.interp(b[1], C[:, 1], .60 - .14 * t); torno(B, np.array([b + d * rr * .95, b + d * (rr + r.uniform(.10, .26))]), np.array([.018, .004]), 3, cor=np.append(hx('b08a6a'), .6), uv2=(0, 1))
    for i in range(5): Pp, l = mp.arco([np.cos(i * TAU / 5) * .8, 5.95, np.sin(i * TAU / 5) * .8], i * TAU / 5 + .5, -.05, -.5, 4.6, 10); mp.fita(B, Pp, np.tile(l, (10, 1)), 1.05, mpa, lambda X, S: np.concatenate([hx('3f5a2a') * (1 - S[..., None] * .5) + hx('7a3a2a') * S[..., None] * .5, .5 + 0 * S[..., None]], -1), .2, lambda s: np.sin(np.clip(s, 0, 1) ** .7 * 2.8 + .25), 5); B.p[-1]['UV2'] = np.broadcast_to(np.array([.1, 1], f4), (50, 2))
    p = M.fecha(); p['_lod'] = False; return [p, m.fecha(), B.fecha()]


def dicionario():
    G = {f'vitoria{i}': vitoria(20 + i) for i in range(3)} | {'folhinhas0': folhinhas(30), 'folhinhas1': folhinhas(31), 'ninfeia': ninfeia(32), 'aguape0': aguape(33, False), 'aguape1': aguape(34, True), 'taboinha0': taboinha(35, 2), 'taboinha1': taboinha(36, 3), 'capim0': capim(37), 'capim1': capim(38), 'pneuma': pneuma(39), 'muda': muda(40), 'veu0': veu(41), 'veu1': veu(42, 7), 'boia': boia(43)}
    G = {k: [v.fecha()] for k, v in G.items()}
    for k in ('veu0', 'veu1'): G[k][0]['_lod'] = False
    for k in range(3): G[f'flor{k}'] = flor(k)
    for k, v in G.items(): print(k, [len(d['I']) for d in v], end='; ')
    return G


if __name__ == '__main__': grava('brejo_plantas', dicionario())
