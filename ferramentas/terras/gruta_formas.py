"""Obstáculos da Gruta das Teias (colunas, raízes, pedras), moldes de ponta, cristal e miudezas, e a flor de cristal.
Rocha (gruta_rocha): COR r = oclusão, g = quanto é pedra escorrida, b = acaso, a = molhado. Cristal (gruta_cristal): COR r = altura, g = acaso da face, b = borda da face, a = 1; UV = (través da face, altura).
Flor (gruta_flor): K0 = azimute, ordem, raio da base, altura da base; K1 = elevação fechada, aberta, comprimento, acaso; V = pétala deitada em +Z."""
import os; os.environ['TERRA'] = 'gruta'
from campo_geo import *
import mata_formas as mf, mata_plantas as mp
TETO = np.fromfile(f'{CON}/teto.f32', f4).reshape(1088, 1088); PHI = 2.39996323


def segs_de(L): return mf.segs(L)
def pedra_cor(ao, esc, n, mol): return np.stack([np.clip(ao, 0, 1), np.clip(esc, 0, 1), np.clip(n, 0, 1), np.clip(mol, 0, 1)], -1).reshape(-1, 4)


def coluna(o):
    """Coluna de calcita: caneluras, lábios de escorrimento e degraus, fundida com o chão e o teto."""
    r = R(o['id']); C, Rr, s = curva(o['pts'], o['r'], .55); L = s[-1]; ns = int(np.clip(o['r'][1] * TAU / .34, 72, 120)); th = np.linspace(0, TAU, ns + 1); TH, S = np.meshgrid(th, s); f = r.uniform(0, 7, 8); d = np.stack([np.cos(TH), 0 * TH, np.sin(TH)], -1); P = (C[:, None] + d * Rr[:, None, None]).reshape(-1, 3).astype(f4); n1 = ruido3(P * .16, 4).reshape(TH.shape); n2 = ruido3(P * np.array([.9, .28, .9], f4) + 9, 4).reshape(TH.shape); n3 = ruido3(P * 2.4 + 21, 3).reshape(TH.shape)
    w = TH + .10 * np.sin(S * .23 + f[0]) + n1 * .22; ca = np.cos(w * 9 + f[1]) * .5 + np.cos(w * 17 + f[2]) * .3 + np.cos(w * 31 + f[3]) * .14; q = S * .42 + ca * .35 + n1 * 1.3; k = q - np.floor(q); lab = k ** 2.2 * (1 - ss(.86, 1., k)); des = np.clip(ca * .17 + lab * .30 + n1 * .22 + n2 * .16 + n3 * .05 - .06, -.40, .42); V = C[:, None] + d * (Rr[:, None] + des)[..., None]; I = faixas(len(s), ns + 1); N = normais(V.reshape(-1, 3), I).reshape(V.shape); N[:, -1] = N[:, 0] = nrm(N[:, 0] + N[:, -1]); N *= np.sign((N * d).sum(-1).mean()); dh = V[..., 1] - alt(V[..., 0], V[..., 2]); dt = alt(V[..., 0], V[..., 2], TETO) - V[..., 1]; ao = (.35 + .65 * ss(-.4, 4, dh)) * (.45 + .55 * ss(-.4, 4, dt)) * (.62 + .38 * ss(-.25, .25, des)); M = Malha(); V, N, uv, cor = desce_pe(V, N, np.stack([TH / TAU * max(1, round(TAU * o['r'][2] / 6)), S / 6], -1), pedra_cor(ao, .62 + n1 * .5, n2 * .5 + .5, .55 + .5 * lab + n1 * .3).reshape(*TH.shape, 4)); dh = V[..., 1] - alt(V[..., 0], V[..., 2]); dt = alt(V[..., 0], V[..., 2], TETO) - V[..., 1]; I = faixas(len(V), ns + 1); I = I[~((dh < -1.6) | (dt < -1.6)).ravel()[I].all(1)]; M.junta(V, N, uv, I, C=cor.reshape(-1, 4)); return M


def ponta(v, n=30, ns=26):
    """Molde de estalagmite/estalactite: raio 1 na base (y 0), bico em y 1; anéis de gotejo."""
    r = R(700 + v); f = r.uniform(0, 7, 6); t = np.linspace(0, 1, n) ** 1.1; pr = np.interp(t, [0, .5, 1], [1., .50, .10]); pr = pr * (1 + .10 * np.sin(t * 21 + f[0]) * (1 - t)) + .20 * np.exp(-(t / .06) ** 2); q = t * [6, 9, 5, 8][v % 4]; k = q - np.floor(q); lab = k ** 2 * (1 - ss(.85, 1, k)); th = np.linspace(0, TAU, ns + 1); TH, T = np.meshgrid(th, t); ca = np.cos(TH * 6 + f[1] + T * 2) * .07 + np.cos(TH * 11 + f[2]) * .035; ro = pr[:, None] * (1 + ca * (1 - .5 * T) + lab[:, None] * .16); y = T.copy(); y[-1] = 1.0; ro[-1] *= .25; X = np.stack([np.cos(TH) * ro + .05 * np.sin(T * 3 + f[3]) * T, y, np.sin(TH) * ro], -1); E = X * [1, 6, 1]; I = faixas(n, ns + 1); N = normais(E.reshape(-1, 3), I).reshape(X.shape); N[:, -1] = N[:, 0]; N *= np.sign((N * np.stack([np.cos(TH), 0 * TH, np.sin(TH)], -1)).sum(-1).mean()); N[..., 1] /= 6; M = Malha(); M.junta(X, N, np.stack([TH / TAU * 2, T * 2], -1), I, C=pedra_cor(.45 + .55 * ss(0, .25, T), .85 + 0 * T, .5 + .5 * np.sin(TH * 2 + f[4]), .55 + .45 * T + .2 * lab[:, None])); return M


def prisma(M, eixo0, d, r, h, omb, lados, rng_, sem, afina=.94, cor_a=1.):
    """Cristal: prisma com ponta, cada face com vértices próprios. Coordenadas em um só passe de escala."""
    d = nrm(np.asarray(d, float)); a = nrm(np.cross(d, [.31, .1, .95])); b = np.cross(d, a); ang = (np.arange(lados) + rng_.uniform(-.13, .13, lados)) * TAU / lados + sem; rr = r * rng_.uniform(.86, 1.06, lados); oo = np.clip(omb + rng_.uniform(-.07, .05, lados), .4, .95); tip = eixo0 + d * h + (a * rng_.normal(0, .10) + b * rng_.normal(0, .10)) * r; P = lambda i, t, e: eixo0 + d * h * t + (a * np.cos(ang[i]) + b * np.sin(ang[i])) * rr[i] * e
    for i in range(lados):
        j = (i + 1) % lados; fc = rng_.random(); t = np.array([0, .3, .65, 1.]); V = np.array([[P(i, oo[i] * q, lerp(1, afina, q)), P(j, oo[j] * q, lerp(1, afina, q))] for q in t]).reshape(-1, 3); n = nrm(np.cross(V[2] - V[0], V[1] - V[0])); n = n * np.sign(n @ (V.mean(0) - eixo0 - d * h * omb * .5)); h_ = ((V - eixo0) @ d) / h; M.junta(V, np.tile(n, (8, 1)), np.stack([np.tile([0, 1.], 4), h_], 1), faixas(4, 2), C=np.stack([h_, 0 * h_ + fc, 0 * h_, 0 * h_ + cor_a], 1))
        T = np.array([P(i, oo[i], afina), P(j, oo[j], afina), tip]); n = nrm(np.cross(T[1] - T[0], T[2] - T[0])); n = n * np.sign(n @ (T.mean(0) - eixo0 - d * h * omb * .7)); h_ = ((T - eixo0) @ d) / h; M.junta(T, np.tile(n, (3, 1)), [[0, h_[0]], [1, h_[1]], [.5, 1]], [[0, 1, 2]], C=np.stack([h_, 0 * h_ + fc * .7 + .3, [0, 0, 0.], 0 * h_ + cor_a], 1))


def cristal(v): M = Malha(); r = R(800 + v); prisma(M, np.zeros(3), [0, 1, 0], 1., 1., .84, [6, 6, 7][v], r, r.uniform(0, 1)); return M
def drusinha(seed, n=15):
    """Moita de cristaizinhos, unitária."""
    r = R(seed); M = Malha()
    for i in range(n): a = r.uniform(0, TAU); q = r.random() ** .7 * .75; p = np.array([np.cos(a) * q, -.08, np.sin(a) * q]); h = r.uniform(.25, .95) * (1.15 - .7 * q); prisma(M, p, [np.cos(a) * q * 1.1, 1, np.sin(a) * q * 1.1], h * r.uniform(.10, .17), h, .8, 6, r, r.uniform(0, 1))
    return M


def canudos(seed):
    """Canudos de calcita que pendem do teto (cresce em -Y a partir de 0), com gota na ponta."""
    r = R(seed); M = Malha()
    for i in range(12): a = r.uniform(0, TAU); q = r.random() ** .6 * .8; L = r.uniform(.25, 1.) ** 1.3; e = r.uniform(.018, .034); t = np.linspace(0, 1, 5); C = np.stack([np.cos(a) * q + 0 * t, .06 - t * L, np.sin(a) * q + .01 * np.sin(t * 5)], 1); torno(M, C, e * (1.9 - 1.0 * np.minimum(1, t * 3)), 6, 1, 1., cor=lambda T, S: pedra_cor(.6 + .4 * S, 1 + 0 * S, .7 + 0 * S, .6 + .4 * S), cima=(1, 0, 0))
    return M
def cascalho(seed):
    r = R(seed); M = Malha(); D, F = mf.ico(1)
    for i in range(9): e = r.uniform(.05, .20, 3) * [1, .7, 1]; V = D * (1 + r.normal(0, .16, (len(D), 1))) * e; a = r.uniform(0, TAU); A = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]); V = V @ A.T + [r.normal(0, .42), .03, r.normal(0, .42)]; M.junta(V, normais(V, F) * np.sign((normais(V, F) * (V - V.mean(0))).sum(1, keepdims=True)), D[:, [0, 2]] * .3, F, C=pedra_cor(.5 + .5 * (D[:, 1] * .5 + .5), .2 + 0 * D[:, 0], .3 + .5 * r.random() + 0 * D[:, 0], .6 + 0 * D[:, 0]))
    return M
def cortina(seed):
    """Cortina de calcita pregueada: lençol fino que pende (largura 1 em X, altura 1 para -Y)."""
    r = R(seed); M = Malha(); f = r.uniform(0, 7, 4); x = np.linspace(-.5, .5, 60); t = np.linspace(0, 1, 16); X, T = np.meshgrid(x, t); on = np.sin(X * 24 + f[0]) * .045 + np.sin(X * 9 + f[1]) * .09; bai = .55 + .30 * np.sin(X * 5 + f[2]) + .13 * np.sin(X * 24 + f[0]) ; bai = np.clip(bai * (1 - (np.abs(X) * 2) ** 4 * .8), .06, 1); V = np.stack([X, .05 - T * bai, on * (.3 + .7 * T ** .6)], -1); I = faixas(16, 60); N = normais(V.reshape(-1, 3), I); M.junta(V, N, np.stack([X * 1.6, T * bai * 1.2], -1), I, C=pedra_cor(.45 + .55 * T, 1 + 0 * T, .5 + .5 * np.sin(X * 40), .5 + .5 * T)); return M
def radicela(seed):
    """Raizinhas finas que pendem do teto."""
    r = R(seed); M = Malha()
    for i in range(7):
        a = r.uniform(0, TAU); q = r.random() * .4; L = r.uniform(.35, 1.); t = np.linspace(0, 1, 14); C = np.stack([np.cos(a) * q + np.cumsum(r.normal(0, .014, 14)), .04 - t * L, np.sin(a) * q + np.cumsum(r.normal(0, .014, 14))], 1); torno(M, C, .012 * (1 - .8 * t) + .002, 4, 1, .5, cor=(.7, .3, .5, .5), cima=(1, 0, 0))
        for k in range(3, 13, 2): b = r.uniform(0, TAU); l = r.uniform(.05, .16); P = C[k] + np.linspace(0, 1, 4)[:, None] * np.array([np.cos(b) * l, -l * .8, np.sin(b) * l]); torno(M, P, np.array([.004, .003, .002, .001]), 3, 1, .5, cor=(.8, .3, .5, .5), cima=(1, 0, 0))
    return M
def veu(seed):
    """Teia velha: lençol caído entre dois pontos (X -0.5..0.5), barriga para -Y; alfa no shader."""
    r = R(seed); M = Malha(); X, T = np.meshgrid(np.linspace(-.5, .5, 22), np.linspace(0, 1, 14)); f = r.uniform(0, 7, 3); ba = (1 - (2 * X) ** 2); V = np.stack([X, -.16 * ba - T * (.45 + .30 * np.sin(X * 6 + f[0])) * (.4 + .6 * ba), .10 * np.sin(X * 7 + f[1]) * T + .06 * np.sin(T * 5 + f[2])], -1); I = faixas(14, 22); N = normais(V.reshape(-1, 3), I); M.junta(V, N, np.stack([X + .5, T], -1), I, C=np.stack([T, .5 + X, ba, 1 + 0 * T], -1).reshape(-1, 4)); return M


def flor(k):
    """Flor de cristal: [lâminas que abrem, coração, druse do pé]. Coração a 7."""
    r = R(950 + k); G = Malha()
    def lam(n, L, W, az0, ord0, ord1, rb, yb, fe, ab, lad=6):
        for i in range(n):
            m = Malha(); l = L * r.uniform(.90, 1.08); w = W * r.uniform(.88, 1.1); q = R(int(r.integers(1e6))); prisma(m, np.array([0, 0, -.12 * l]), [0, 0, 1], w, l * 1.12, r.uniform(.66, .78), lad, q, r.uniform(0, 1), .80); d = m.fecha(); V = d['V'] * [1, .42, 1]; n_ = nrm(d['N'] / np.array([1, .42, 1])); az = az0 + i * TAU / n + r.normal(0, .05); o = ord0 + (ord1 - ord0) * r.random(); G.junta(V, n_, d['UV'], d['I'], C=d['C'], UV2=(l, w), K0=(az, o, rb, yb), K1=(fe + r.normal(0, .04), ab + r.normal(0, .06), l, r.random()), K2=(0, 0, 0, 0), vira=False)
    a = [(9, 7.6, 1.05), (7, 8.2, 1.30), (11, 7.2, .90)][k]; lam(a[0], a[1], a[2], 0, .0, .35, 1.05, 6.3, 1.36, .16); lam(a[0], a[1] * .80, a[2] * .82, TAU / a[0] / 2, .15, .55, .95, 6.6, 1.42, .52); lam(a[0] - 2, a[1] * .56, a[2] * .62, .3, .35, .8, .75, 6.8, 1.48, .92); lam(a[0] * 2, a[1] * .30, .20, .1, .5, 1., .6, 7.0, 1.5, 1.15)
    M = Malha(); D, F = mf.ico(2); f = r.normal(size=(18, 3)); f = nrm(f); q = np.min([1 / np.maximum(D @ p, .35) * .86 for p in f], 0); V = D * np.minimum(q, 1.15)[:, None] * [.95, 1.35, .95]; T = V[F].reshape(-1, 3); n_ = np.repeat(nrm(np.cross(V[F][:, 1] - V[F][:, 0], V[F][:, 2] - V[F][:, 0])), 3, 0); n_ *= np.sign((n_ * T).sum(1, keepdims=True)); M.junta(T + [0, 7.1, 0], n_, np.tile([[0, 0], [1, 0], [.5, 1]], (len(F), 1)), np.arange(len(T)).reshape(-1, 3), C=np.stack([T[:, 1] * .3 + .5, np.repeat(r.random(len(F)), 3), 0 * T[:, 0], 1 + 0 * T[:, 0]], 1))
    P = Malha()   # pedestal: feixe de cristais que sobe do chão e segura a flor
    for i in range(9): a = i * TAU / 9 + r.normal(0, .1); prisma(P, np.array([np.cos(a) * .62, -1.2, np.sin(a) * .62]), [np.cos(a) * .035, 1, np.sin(a) * .035], .40 * r.uniform(.8, 1.2), 7.7 * r.uniform(.86, 1.02), .9, 6, r, r.uniform(0, 1), .8)
    for i in range(34): a = i * PHI; q = 1.0 + 3.6 * r.random() ** .8; h = r.uniform(1.0, 4.2) * (1.35 - q / 5.5); prisma(P, np.array([np.cos(a) * q, -.7, np.sin(a) * q]), [np.cos(a) * .22 * q, 1, np.sin(a) * .22 * q], h * r.uniform(.09, .15) + .06, h, .82, 6, r, r.uniform(0, 1))
    p = G.fecha(); p['_lod'] = False; return [p, M.fecha(), P.fecha()]


if __name__ == '__main__':
    G = {}
    for o in OBS:
        if o['t'] == TRONCO: G[f'coluna_{o["id"]}'] = [coluna(o).fecha()]
        elif o['t'] == PEDRA:
            m = mf.pedra(o); c = m.p[0]['C'].copy(); m.p[0]['C'] = np.stack([c[:, 0], .10 + .5 * c[:, 2], c[:, 3], .5 + .3 * c[:, 2]], 1).astype(f4); G[f'pedra_{o["id"]}'] = [m.fecha()]
        elif o['t'] == RAIZ_: m = Malha(); mf.casca_tubo(m, o, segs_de([dict(pts=[[0, -500, 0], [0, -501, 0]], r=[.1, .1])]), 5, 1.2, 34, .5, .42, seed=o['id']); c = m.p[0]['C'].copy(); c[:, 1] *= .35; c[:, 0] = .5 + .5 * c[:, 0]; m.p[0]['C'] = c; G[f'raiz_{o["id"]}'] = [m.fecha()]
    grava('formas', G); import pickle; pickle.dump(G, open(f'{CON}/formas.pkl', 'wb')); print({k: len(v[0]['I']) for k, v in list(G.items())[::9]})
    P = {f'ponta{v}': [ponta(v).fecha()] for v in range(4)} | {f'cristal{v}': [cristal(v).fecha()] for v in range(3)} | {'drusinha0': [drusinha(1).fecha()], 'drusinha1': [drusinha(2, 9).fecha()], 'canudos': [canudos(3).fecha()], 'cascalho': [cascalho(4).fecha()], 'cortina': [cortina(5).fecha()], 'radicela': [radicela(6).fecha()], 'veu': [veu(7).fecha()], 'cogumelinhos': [mp.cogumelinhos(16).fecha()]}
    for k in ('cristal0', 'cristal1', 'cristal2', 'drusinha0', 'drusinha1', 'veu', 'canudos'): P[k][0]['_lod'] = False
    for k in range(3): P[f'flor{k}'] = flor(k)
    print({k: [len(d['I']) for d in v] for k, v in P.items()}); grava('plantas', P)
