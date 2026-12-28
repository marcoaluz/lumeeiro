"""Moldes da Copa (medida 1) e as flores: três flores-da-lua e a Flor-Mãe.
Folhas: atlas copa_folhas (4 colunas), COR r = balanço, g = acaso, b = oclusão, a = 1 no cabo; UV2 = (0, espécie)."""
from bc_base import *
import brejo_plantas as bp
FO = [lambda a, b, k=k: np.stack([(k + .012 + a * .976) / 4, .004 + b * .992], -1) for k in range(4)]; mpa = lambda a, b: np.stack([a, b], -1)


def lamina(M, p, az, el, dobra, L, larg, k, g, bal=(.3, 1.), n=8, na=5, vinco=.30, sobe=None):
    C, l = mp.arco(p, az, el, dobra, L, n, 1.35)
    if sobe is not None: C = C @ sobe.T; l = sobe @ l
    x = np.linspace(-1, 1, na); s = np.linspace(0, 1, n); X, S = np.meshgrid(x, s); T = nrm(np.gradient(C, axis=0)); lado = nrm(l - T * (T @ l)[:, None]); U = np.cross(T, lado); U = U * np.where((U[:, 1:2]).mean() < 0, -1, 1); V = C[:, None] + lado[:, None] * (X * larg)[..., None] + U[:, None] * (np.abs(X) ** 1.5 * larg * vinco + .035 * L * np.sin(S * 9 + g * 20) * X * X)[..., None]; N = U[:, None] - lado[:, None] * (np.sign(X) * np.abs(X) ** .5 * vinco * .9)[..., None]; M.junta(V, N, FO[k](X * .5 + .5, S), faixas(n, na), C=np.stack([bal[0] + (bal[1] - bal[0]) * S, 0 * S + g, .45 + .55 * S, 0 * S], -1).reshape(-1, 4), UV2=(0, k))


def roseta(seed, especies, n=9, aberta=1.):
    """Ponteiro de galho com folhas em volta: a unidade da folhagem das ilhas."""
    r = R(seed); M = Malha(); C, _ = mp.arco([0, -.35, 0], r.uniform(0, 7), 1.5, .15, .5, 4); g0 = r.random(); torno(M, C, np.linspace(.030, .018, 4), 5, cor=(.2, g0, .5, 1.), uv2=(0, 0)); M.p[-1]['UV'][:] = [.125, .02]
    for i in range(n): az = i * 2.39996 + r.uniform(-.25, .25); t = i / n; L = r.uniform(.72, 1.05) * (1 - .45 * t); lamina(M, [np.cos(az) * .03, .02 + .16 * t, np.sin(az) * .03], az, (.12 + 1.05 * t) * aberta + r.uniform(-.1, .1), r.uniform(.5, 1.0), L, L * r.uniform(.25, .30), especies[r.integers(len(especies))] if t < .75 else (3 if r.random() < .5 else especies[0]), r.random())
    return M


def ramada(seed, especies, n=15):
    """Galho folhudo que se debruça na beira da ilha; cresce para +Z e cai."""
    r = R(seed); M = Malha(); C, _ = mp.arco([0, 0, 0], np.pi / 2, .45, 1.35, 1., 12, 1.5); torno(M, C, np.linspace(.022, .007, 12), 6, cor=(.4, .5, .6, 1.), uv2=(0, 0)); M.p[-1]['UV'][:] = [.125, .02]
    for i in range(n): t = .10 + .90 * i / n; q = t * 11; j = min(10, int(q)); p = C[j] + (C[j + 1] - C[j]) * (q - j); lado = 1 if i % 2 else -1; az = np.pi / 2 + lado * r.uniform(.6, 1.35) * (1 - .55 * t); L = r.uniform(.26, .38) * (1.05 - .3 * t); lamina(M, p, az, r.uniform(-.1, .55), r.uniform(.6, 1.2), L, L * .29, especies[r.integers(len(especies))], r.random(), (.4 + .3 * t, .7 + .5 * t), 6, 5)
    return M


def lunar(seed):
    """Ipomeia-branca que só abre no lume: aberta em V, fechada (parafuso) em K0/K1. COR r = raio, g = 0, b = acaso, a = 1 pétala, 0 miolo."""
    r = R(seed); M = Malha(); na, nr = 36, 9; th = np.linspace(0, TAU, na + 1); s = np.linspace(0, 1, nr); TH, S = np.meshgrid(th, s); lob = 1 - .055 * (np.abs(np.sin(TH * 2.5)) < .22); rad = .05 + .07 * ss(0, .42, S) + .55 * ss(.40, 1, S) ** 1.0 * (1 + .03 * np.cos(5 * TH)) * lob; y = .55 * np.minimum(S / .5, 1) ** .9 + .10 * ss(.45, .8, S) - .09 * ss(.72, 1, S) + .012 * np.cos(5 * TH) * S; V = np.stack([np.cos(TH) * rad, y, np.sin(TH) * rad], -1); N = grade_n(V); N *= np.sign(N[-3, :, 1].mean()); tor = S * 3.2; rf = .045 + .055 * np.sin(np.clip(S * 1.1, 0, 1) * np.pi) * (1 + .30 * np.cos(5 * TH)); rf = rf * (1 - .85 * ss(.8, 1, S)); F = np.stack([np.cos(TH + tor) * rf, S * .95, np.sin(TH + tor) * rf], -1); NF = np.stack([np.cos(TH + tor), .15 + 0 * S, np.sin(TH + tor)], -1)
    M.junta(V, N, np.stack([(TH / TAU * 5) % 1.0001, S], -1), faixas(nr, na + 1), C=np.stack([S, 0 * S, 0 * S + r.random(), 1 + 0 * S], -1).reshape(-1, 4), K0=np.concatenate([F, 0 * S[..., None]], -1).reshape(-1, 4), K1=np.concatenate([NF, 0 * S[..., None]], -1).reshape(-1, 4), K2=np.zeros((nr * (na + 1), 4), f4), vira=False)
    for i in range(5): az = i * TAU / 5; C = np.stack([np.cos(az) * .02 * np.ones(4), np.linspace(.35, .66, 4), np.sin(az) * .02 * np.ones(4)], 1); torno(M, C, np.array([.007, .007, .012, .010]), 5, cor=(1, 0, .5, 0.)); d = M.p[-1]; d['K0'] = np.concatenate([d['V'] * [1, .8, 1], np.zeros((len(d['V']), 1))], 1).astype(f4); d['K1'] = np.concatenate([d['N'], np.zeros((len(d['V']), 1))], 1).astype(f4); d['K2'] = np.zeros((len(d['V']), 4), f4)
    return M


def ninho(seed):
    """Ninho de graveto e palha com três ovos."""
    r = R(seed); M = Malha()
    for i in range(210):
        a = r.uniform(0, TAU); t = r.random(); Rr = .62 + .30 * t + r.normal(0, .05); y = .02 + .42 * t ** 1.2 + r.normal(0, .03); L = r.uniform(.4, 1.0); s = np.linspace(-.5, .5, 5) * L; k = r.uniform(-.25, .25); C = np.stack([np.cos(a + s / Rr) * (Rr + k * s * s), y + r.uniform(-.25, .25) * s, np.sin(a + s / Rr) * (Rr + k * s * s)], 1); c = hx(['6a5638', '8a7448', '4e3e28', '9a8a5c'][r.integers(4)]) * r.uniform(.7, 1.15); torno(M, C, np.array([.6, 1, 1, .9, .4]) * r.uniform(.010, .022), 4, 1, .3, cor=np.append(c, .1), uv2=(0, 0))
    th = np.linspace(0, TAU, 25); s = np.linspace(0, 1, 6); TH, S = np.meshgrid(th, s); M.junta(np.stack([np.cos(TH) * .66 * S, .03 + .22 * S ** 2, np.sin(TH) * .66 * S], -1), np.stack([-np.cos(TH) * S * .5, 1 + 0 * S, -np.sin(TH) * S * .5], -1), np.stack([TH, S], -1), faixas(6, 25), C=np.append(hx('4a3a24'), 0), UV2=(0, 0))
    D, F = mf.ico(3)
    for i in range(3): a = i * 2.1; e = np.array([.15, .195, .15]); A = nrm(np.array([np.cos(a) * .5, .5, np.sin(a) * .5])); q = np.stack([nrm(np.cross(A, [0, 0, 1.])), A, nrm(np.cross(nrm(np.cross(A, [0, 0, 1.])), A))], 1); V = (D * e) @ q.T + [np.cos(a) * .20, .20, np.sin(a) * .20]; pin = ss(.25, .55, ruido3((D * 5 + i * 9).astype(f4), 3))[:, None]; c = hx('b8d4d0') * (1 - pin * .55) + hx('5a4a3a') * pin * .55; M.junta(V, (D / e) @ q.T, D[:, [0, 2]], F, C=np.concatenate([c, .25 + 0 * pin], 1), UV2=(0, 1))
    return M


def flor(k):
    """Flor-da-lua: dama-da-noite de muitas pétalas brancas, sépalas finas em chicote, estames em cascata. Coração a 7 do chão."""
    r = R(7100 + k); M = Malha(); P = lambda a, b: (lambda s: np.clip(s, 1e-4, 1) ** a * np.clip(1 - s, 0, 1) ** b + .08 * (1 - s)); fe = lambda a, L, b, al=.2: fecha_em(a, L, b, al); n = [13, 11, 15][k]
    mp.petalas(M, r, 18, 9.4, .42, fe(.95, 9.4, 1., .9), (-.05, -.55), (.9, .3), (1.0, 6.0), (0, .35), P(.35, .7), matiz=0., az0=.1, nx=5, ny=20, var=.12); mp.petalas(M, r, n, 8.6, 1.25, fe(1.05, 8.6, .95), (.22, -.10), (1.1, .45), (.95, 6.3), (.05, .55), P(.55, .60), matiz=.05, az0=.3); mp.petalas(M, r, n, 8.0, 1.35, fe(1.10, 8., .85), (.55, .20), (1.1, .5), (.85, 6.55), (.2, .75), P(.55, .55), az0=.12, matiz=.25); mp.petalas(M, r, n - 2, 6.9, 1.2, fe(1.16, 6.9, .75), (.92, .30), (1.1, .55), (.75, 6.75), (.4, 1.), P(.55, .6), az0=.4, matiz=.6)
    m = mp.miolo(4, r); t = np.linspace(0, 1, 18); C = np.stack([np.sin(t * 2.0 + k) * .9 * (1 - t), -1.4 + 7.6 * t, np.cos(t * 2.2 + k) * .8 * (1 - t)], 1); B = Malha(); torno(B, C, .52 - .10 * t + .60 * ss(.86, 1, t), 26, 3, 3., lambda T, S, Rx: .07 * Rx * np.cos(5 * T + S * .4), cor=lambda T, S: np.concatenate([hx('2f4a34') * (1 - S[..., None]) + hx('6a7a5a') * S[..., None], .25 + 0 * S[..., None]], -1).reshape(-1, 4), uv2=(0, 1))
    for i in range(9): Pp, l = mp.arco([np.cos(i * TAU / 9) * .85, 5.9, np.sin(i * TAU / 9) * .85], i * TAU / 9, -.15, -.6 if i % 2 else .8, 3.2, 9); mp.fita(B, Pp, np.tile(l, (9, 1)), .34, mpa, np.append(hx('7a6a5a') if i % 2 else hx('5a6a44'), .5), .2, lambda s: np.sin(np.clip(s, 0, 1) ** .6 * 2.8 + .25), 3); B.p[-1]['UV2'] = np.broadcast_to(np.array([.1, 1], f4), (27, 2))
    F = Malha()
    for i in range(6): az = i * TAU / 6 + k; y = r.uniform(.2, 2.6); p = [np.interp(y, C[:, 1], C[:, 0]), y, np.interp(y, C[:, 1], C[:, 2])]; L = r.uniform(5., 8.); lamina(F, p, az, r.uniform(.5, 1.0), r.uniform(1.0, 1.7), L, L * .20, [0, 1, 2][(i + k) % 3], r.random(), (0., .12), 18, 9)
    p = M.fecha(); p['_lod'] = False; return [p, m.fecha(), B.fecha(), F.fecha()]


def mae():
    """Flor-Mãe: botão de 16 que abre em seis voltas. Pétalas com as mesmas curvas do shader da mata, mas fechadas em botão (sem murchar). Superfícies: pétalas, miolo, cálice, folhas da coroa."""
    r = R(7777); M = Malha(); P = lambda a, b: (lambda s: np.clip(s, 1e-4, 1) ** a * np.clip(1 - s, 0, 1) ** b + .10 * (1 - s)); y0 = 2.6
    V = [(6, 14.6, 4.7, fecha_em(.80, 14.6, 2.3), (-.02, .10), (.95, .20), 2.3, 0., .30, .30), (7, 14.8, 4.3, fecha_em(.86, 14.8, 2.1), (.20, .16), (1.0, .24), 2.1, .3, .45, .25), (8, 14.2, 3.8, fecha_em(.92, 14.2, 1.9), (.42, .24), (1.0, .28), 1.9, .5, .6, .2), (8, 13.0, 3.2, fecha_em(.98, 13., 1.7), (.66, .30), (1.0, .32), 1.7, .2, .75, .15), (8, 11.4, 2.7, fecha_em(1.05, 11.4, 1.5), (.92, .32), (1.05, .36), 1.5, .45, .88, .1), (6, 9.4, 2.2, fecha_em(1.12, 9.4, 1.2), (1.18, .30), (1.1, .42), 1.2, .1, 1., .05)]
    for v, (n, L, W, fe, ab, cup, b, az0, fim, bab) in enumerate(V): mp.petalas(M, r, n, L, W, fe, ab, cup, (b, y0 + .25 * v), (.10 * v, fim), P(.55, .42), az0=az0, matiz=v / 5., nx=15, ny=34, var=.035, babado=bab)
    m = Malha(); th = np.linspace(0, TAU, 81); al = np.linspace(0, 1.9, 34); TH, AL = np.meshgrid(th, al); d = np.stack([np.cos(TH) * np.sin(AL), np.cos(AL), np.sin(TH) * np.sin(AL)], -1); i = np.arange(520); z = 1 - 1.35 * (i + .5) / 520; q = np.sqrt(1 - z * z); from scipy.spatial import cKDTree; dd, _ = cKDTree(np.stack([np.cos(i * 2.399963) * q, z, np.sin(i * 2.399963) * q], 1)).query(d.reshape(-1, 3)); b = np.sqrt(np.clip(1 - (dd / .058) ** 2, 0, 1)).reshape(TH.shape); e = [2.0, 2.7, 2.0]; m.junta(d * (1 + .09 * b)[..., None] * e + [0, y0 + 1.6, 0], d / e, np.stack([TH / TAU, AL], -1), faixas(34, 81), C=np.stack([0 * b, b, AL / 1.9, 1 + 0 * b], -1).reshape(-1, 4))
    for i in range(170):
        az = i * 2.399963; an = i / 170; l = r.uniform(3.6, 5.6); C, _ = mp.arco([np.cos(az) * 1.5, y0 + 1.7 + 1.1 * (1 - an), np.sin(az) * 1.5], az, 1.25 - .55 * an + r.normal(0, .08), -.5 + .9 * r.random(), l, 9); g = r.random(); torno(m, C, np.linspace(.075, .040, 9), 5, cor=lambda T, S: np.stack([.5 + 0 * S, S, g + 0 * S, 1 + 0 * S], -1).reshape(-1, 4)); an_ = C[-1] + np.linspace(-.5, .5, 6)[:, None] * nrm(np.array([-np.sin(az), .3, np.cos(az)])) * .75; torno(m, an_, .15 * np.sin(np.linspace(.25, 2.9, 6)), 7, cor=lambda T, S: np.stack([1 + 0 * S, S, g + 0 * S, 1 + 0 * S], -1).reshape(-1, 4))
    B = Malha(); t = np.linspace(0, 1, 16); C = np.stack([0 * t, -3 + 6.2 * t, 0 * t], 1); torno(B, C, 2.0 - .5 * t + 1.3 * ss(.55, 1, t), 60, 6, 3., lambda T, S, Rx: .05 * Rx * np.cos(9 * T), cor=lambda T, S: np.concatenate([hx('3a4a2a') * (1 - S[..., None]) + hx('7a8a4a') * S[..., None], .25 + 0 * S[..., None]], -1).reshape(-1, 4), uv2=(0, 1))
    for i in range(9): Pp, l = mp.arco([np.cos(i * TAU / 9) * 2.2, y0 - .2, np.sin(i * TAU / 9) * 2.2], i * TAU / 9 + .2, -.10, -1.15 if i % 3 else .5, 6.4, 14); mp.fita(B, Pp, np.tile(l, (14, 1)), 1.25, mpa, lambda X, S: np.concatenate([hx('4a5a2c') * (1 - S[..., None] * .6) + hx('a08a4a') * S[..., None] * .6, .5 + 0 * S[..., None]], -1), .25, lambda s: np.sin(np.clip(s, 0, 1) ** .65 * 2.8 + .25), 5); B.p[-1]['UV2'] = np.broadcast_to(np.array([.05, 1], f4), (70, 2))
    F = Malha()
    for i in range(22): v = i % 2; az = i * TAU / 22 + r.uniform(-.1, .1); L = r.uniform(11, 14) if v else r.uniform(8, 10.5); lamina(F, [np.cos(az) * 2.0, -.6 + .7 * (1 - v), np.sin(az) * 2.0], az, (.18 if v else .55) + r.uniform(-.08, .08), r.uniform(.45, .8), L, L * .21, [0, 2, 1][i % 3], r.random(), (0., .06), 22, 11)
    p = M.fecha(); p['_lod'] = False; return [p, m.fecha(), B.fecha(), F.fecha()]


def dicionario():
    G = {'roseta0': roseta(1, [0, 0, 1]), 'roseta1': roseta(2, [1, 1, 0], 11), 'roseta2': roseta(3, [2, 2, 0], 8, .9), 'ramada0': ramada(4, [0, 1]), 'ramada1': ramada(5, [1, 0, 2], 17), 'lunar': lunar(6), 'ninho': ninho(7), 'veu0': bp.veu(41), 'veu1': bp.veu(42, 7)}
    G = {k: [v.fecha()] for k, v in G.items()}
    for k in ('veu0', 'veu1'): G[k][0]['_lod'] = False
    for k in range(3): G[f'flor{k}'] = flor(k)
    G['mae'] = mae()
    for k, v in G.items(): print(k, [len(d['I']) for d in v], end='; ')
    return G


if __name__ == '__main__': grava('copa_plantas', dicionario())
