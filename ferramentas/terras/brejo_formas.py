"""Obstáculos do Brejo: mangues com raiz-escora fundida, toras boiando, pedras e as taboas que colidem. Tudo por cima das formas de Mapa.
Cor da casca: r = oclusão, g = musgo, b = líquen, a = acaso."""
import pickle
from bc_base import *
mapa = abre('brejo'); OBS = mapa['obs']


def corta_agua(M, y=-.9):
    """Some com o que está bem abaixo da flor d'água (a água é opaca)."""
    d = M.p[-1]; k = M.n - len(d['V']); I = M.I[-1] - k; f = (d['V'][:, 1] < y)[I].all(1); M.I[-1] = I[~f] + k


def tronco(o, raizes):
    """Tronco suspenso: a base é uma meia-esfera de onde saem as escoras."""
    M = Malha(); r = R(o['id'] + 5000); S = mf.segs([o] + raizes); P = np.array(o['pts']); r0, r1, r2 = o['r']; k = float(np.clip(r1 * .5, 1.5, 3.2)); ns = int(np.clip(TAU * r1 / .36, 60, 116)); f = r.uniform(0, 7, 5)
    fi = np.linspace(-1.5, 0, 7)[:-1]; y = np.concatenate([r0 * np.sin(fi), np.arange(0, 44, .8), 44 + 91 * np.linspace(0, 1, 15) ** 1.3]); Rr = np.concatenate([r0 * np.cos(fi), np.interp(y[6:], [0, 20, 135], [r0, r1, r2])]); C = np.stack([np.interp(y, P[:, 1] - P[0, 1], P[:, i]) for i in range(3)], 1); C[:, 1] = P[0, 1] + y
    th = np.linspace(0, TAU, ns + 1); TH, Y = np.meshgrid(th, y); d = np.stack([np.cos(TH), 0 * TH, np.sin(TH)], -1); lob = (np.cos(3 * TH + f[0] + Y * .05) * .5 + np.cos(5 * TH + f[1] - Y * .04) * .4 + np.cos(8 * TH + f[2] + Y * .02) * .25) * min(.07 * r1, .32); V = C[:, None] + d * (np.maximum(Rr, .02)[:, None] + lob * ss(-1, 2, Y))[..., None]
    N = d.copy(); m = Y < 0; N[..., 1] = np.where(m, np.sin(np.arcsin(np.clip(Y / r0, -1, 0))), 0); N[m] = nrm(N[m] * [1, 1, 1] + 0); V, N, dv = mf.funde(V, nrm(N), S, 0, k); nt = max(2, round(TAU * r1 / 8.)); uv = np.stack([TH / TAU * nt, Y / 8. + o['id'] * .31], -1); h = textura('casca', uv[..., 0], uv[..., 1]); V = V + N * ((h - .70) * .60)[..., None]
    m, l, a = mf.musgo_de(V, N, -.05); alt_ = V[..., 1]; baixo = ss(26, 3, alt_ + a * 9); nor = ss(-.3, .9, -N[..., 2] + a * .5); m = np.clip(np.maximum(m, ss(.40, .8, baixo * .72 + nor * .32 + a * .32)), 0, 1); l = np.maximum(l, ss(.15, .5, a + .15)) * (1 - m); ao = (.45 + .55 * ss(-r0, 3, Y)) * (.45 + .55 * ss(0, k, np.abs(dv))); I = faixas(len(y), ns + 1); I = I[~(dv < -1.1).ravel()[I].all(1)]
    M.junta(V, N, uv, I, C=np.stack([np.clip(ao, 0, 1), m, l, np.clip(a * .5 + .5, 0, 1)], -1).reshape(-1, 4))
    for i, q in enumerate(raizes): mf.casca_tubo(M, q, S, i + 1, k, int(np.clip(q['r'][0] * TAU / .30, 14, 30)), .55, .42, 6., seed=q['id']); corta_agua(M)
    # galhos altos, acima do teto de voo: só silhueta e apoio das barbas
    pontas = []
    for i in range(r.integers(4, 7)):
        a = i * 2.4 + r.uniform(-.5, .5); y0 = P[0, 1] + r.uniform(42, 74); c = np.array([np.interp(y0, P[:, 1], P[:, k_]) for k_ in range(3)]); L = r.uniform(14, 30); e = r.uniform(.2, .7); g = [c]; dd = np.array([np.cos(a) * np.cos(e), np.sin(e), np.sin(a) * np.cos(e)])
        for _ in range(7): dd = nrm(dd + r.normal(0, .16, 3) + [0, .02, 0]); g.append(g[-1] + dd * L / 7)
        g = np.array(g); rr = np.linspace(r1 * .34, .22, 8); C2, R2, _ = curva(g, rr, 1.1); torno(M, C2, R2, 12, 2, 6., lambda T, S_, Rx: .10 * Rx * np.cos(3 * T + S_ * .5), cor=lambda T, S_: np.stack([.8 + 0 * S_, ss(-.2, .8, np.sin(T)) * .8, .4 + 0 * S_, .5 + 0 * S_], -1).reshape(-1, 4)); pontas += [(C2[j], R2[j]) for j in range(3, len(C2))]
    return M, S, pontas


def cipos(o, raizes, S):
    """Raizinhas que pendem das escoras até a água, e lianas que descem do alto."""
    M = Malha(); r = R(o['id'] + 8000); cor = lambda T, S_: np.stack([.7 + 0 * S_, .55 * ss(-.2, .9, np.cos(T)), .25 + 0 * S_, .5 + 0 * S_], -1).reshape(-1, 4)
    for q in raizes:
        p = np.array(q['pts'])
        for _ in range(r.integers(1, 5)):
            t = r.uniform(.08, .6) * 8; i = int(t); a = p[i] + (p[i + 1] - p[i]) * (t - i); rr = q['r'][i]; fundo = max(float(alt([a[0]], [a[2]])[0]), 0.) - .5; H = a[1] - rr * .5 - fundo
            if H < 2: continue
            solta = r.random() < .45; H2 = H * (r.uniform(.35, .8) if solta else 1); n = int(np.clip(H2 / .9, 5, 16)); s = np.linspace(0, 1, n); f = r.uniform(0, 7, 2); am = r.uniform(.15, .7); C = np.stack([a[0] + np.sin(s * 3 + f[0]) * am * s + r.normal(0, .8) * s, a[1] - rr * .5 - s * H2, a[2] + np.cos(s * 3.4 + f[1]) * am * s + r.normal(0, .8) * s], 1); e = r.uniform(.05, .15); torno(M, C, np.linspace(e, e * (.35 if solta else .8), n), 5, 1, 3., cor=cor, cima=(1, 0, 0))
    P = np.array(o['pts'])
    for j in range(r.integers(1, 4)):   # lianas longas que terminam acima do voo baixo
        a = r.uniform(0, TAU); d = o['r'][1] + r.uniform(2, 9); h0 = r.uniform(16, 34); y = h0 + 60 * np.linspace(0, 1, 60) ** 1.7; c = np.stack([np.interp(y, P[:, 1], P[:, k]) for k in (0, 2)], 1); k = np.exp(-(y - h0) / 4); C = np.stack([c[:, 0] + np.cos(a) * d + np.sin(y * .1 + a) + np.sin((y - h0) * .9) * k * 1.2, y, c[:, 1] + np.sin(a) * d + np.cos(y * .08 + a) + np.cos((y - h0) * .9) * k], 1); torno(M, C, .13 + .05 * np.sin(y * .7) ** 2, 6, 1, 3., cor=cor, cima=(1, 0, 0))
    return M if M.n else None


def fita2(M, C, lado, larg, cor0, cor1, bal, tipo=0., vinco=.25, na=3, perfil=None, tr=.6):
    """Lâmina de folha comprida pintada no vértice; UV = (través, comprimento), UV2 = (balanço, tipo)."""
    s = np.linspace(0, 1, len(C)); X, S = np.meshgrid(np.linspace(-1, 1, na), s); c = cor0 * (1 - S[..., None]) + cor1 * S[..., None]; mp.fita(M, C, lado, larg, lambda a, b: np.stack([a, b], -1), np.concatenate([c, tr + 0 * S[..., None]], -1).reshape(-1, 4), vinco, perfil or (lambda t: (1 - t ** 4) * (.75 + .25 * np.minimum(1, t * 4))), na); M.p[-1]['UV2'] = np.stack([bal * S ** 1.4, tipo + 0 * S], -1).reshape(-1, 2).astype(f4)


def taboa(M, pts, rs, e, h, r, folhas=5, ns=9, det=1.):
    """Uma taboa em medida de mundo: haste, espiga de veludo, ponteira e folhas em espada."""
    P = np.array(pts); C, _, u = curva([P[0], P[1], P[2]], [1, 1, 1], max(.8, h / 16) / det); n = len(C); t = np.linspace(0, 1, n); rh = max(.11, h * .0085); cor = lambda c0, c1, al: (lambda T, S: np.concatenate([c0 * (1 - S[..., None]) + c1 * S[..., None], al + 0 * S[..., None]], -1).reshape(-1, 4))
    torno(M, C, np.linspace(rh * 1.5, rh, n), ns, 1, 2., cor=cor(hx('3a4a22'), hx('6f7f3a'), .25)); M.p[-1]['UV2'] = np.stack([np.repeat(t ** 2 * .25, ns + 1), np.full(n * (ns + 1), 2.)], 1).astype(f4)
    a, b = P[2], P[3]; q = np.linspace(0, 1, int(10 * det) + 3); re = float(rs[3]) * .86; perf = re * np.clip(np.minimum(q / .09, (1 - q) / .09), 0, 1) ** .45 * (1 + .05 * np.sin(q * 19 + r.uniform(0, 7))) + .02; Ce = a + (b - a) * q[:, None]; torno(M, Ce, perf, ns + 4, 3, 1.2, cor=cor(hx('4a2a16'), hx('6a3d1e'), 0.)); M.p[-1]['UV2'] = np.stack([np.full(len(q) * (ns + 5), .25), np.ones(len(q) * (ns + 5))], 1).astype(f4)
    q = np.linspace(0, 1, 6); d = nrm(b - a); Ct = b + d * e * .75 * q[:, None]; torno(M, Ct, np.array([.4, .5, .55, .5, .35, .08]) * re * .5, 6, 1, 1., cor=cor(hx('8a7a4a'), hx('b09a5a'), .2)); M.p[-1]['UV2'] = np.tile(np.array([.27, 1.], f4), (42, 1))
    for i in range(folhas):
        az = i * 2.4 + r.uniform(-.4, .4); L = h * r.uniform(.70, 1.12); m = int(9 * det) + 4; Cf, l = mp.arco(P[0] + np.array([np.cos(az), 0, np.sin(az)]) * rh, az, r.uniform(1.36, 1.52), r.uniform(.12, .9) if r.random() < .75 else r.uniform(1.3, 2.4), L, m, 2.2); g = r.uniform(.8, 1.15); fita2(M, Cf, np.tile(l, (m, 1)), h * .0135 * r.uniform(.8, 1.2) + .07, hx('2f4420') * g, hx('7d8f3e') * g if r.random() > .2 else hx('8a7038') * g, .55, vinco=.35, tr=.55)


if __name__ == '__main__':
    G = {}; apoio = {}; i = 0; tal = []
    while i < len(OBS):
        o = OBS[i]; i += 1
        if o['t'] == TRONCO:
            rs = []
            while i < len(OBS) and OBS[i]['t'] == RAIZ_: rs.append(OBS[i]); i += 1
            M, S, po = tronco(o, rs); G[f'mangue_{o["id"]}'] = [M.fecha()]; apoio[o['id']] = np.array([[*p, q] for p, q in po]); c = cipos(o, rs, S)
            if c: G[f'cipo_{o["id"]}'] = [c.fecha()]
        elif o['t'] == TORA: m, inf = mf.tora(o); [None for _ in [0]]; d = m.fecha(); d['I'] = d['I'][~(d['V'][:, 1] < -.9)[d['I']].all(1)]; G[f'tora_{o["id"]}'] = [d]
        elif o['t'] == PEDRA: G[f'pedra_{o["id"]}'] = [mf.pedra(o).fecha()]
        elif o['t'] == TALO: tal.append(o)
    grupos = []
    for o in tal:
        p = np.array(o['pts'][0])
        for g in grupos:
            if np.linalg.norm(np.array(g[0]['pts'][0]) - p) < 13: g.append(o); break
        else: grupos.append([o])
    for k, g in enumerate(grupos):
        M = Malha(); r = R(9000 + k); [taboa(M, o['pts'], o['r'], o['espiga'], o['alto'], r, r.integers(5, 8), 10) for o in g]; G[f'taboa_{k}'] = [M.fecha()]
    grava('brejo_formas', G); pickle.dump(({k: v for k, v in G.items() if k.split('_')[0] in ('mangue', 'tora', 'pedra')}, apoio), open(f'{CON}/brejo_formas.pkl', 'wb'))
