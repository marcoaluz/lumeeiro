"""Moldes das plantas miúdas (unitários, escalados na semeadura) e das cinco flores-lampião.
Folhagem: COR r = balanço, g = acaso, b = oclusão, a = 1 caule; UV no atlas mata_plantas. Miudezas: COR rgb = cor, a = translucidez/brilho; UV2 = (balanço, tipo)."""
from mata_geo import *
R = np.random.default_rng
def hx(s): return np.array([int(s[i:i + 2], 16) / 255 for i in (0, 2, 4)], f4)
def ret(u0, v0, du, dv): return lambda a, b: np.stack([u0 + a * du, v0 + b * dv], -1)
PINA = [ret(0, .002 + .125 * k, 1, .121) for k in range(2)]; BROTO = [ret(.125 * k + .002, .252, .121, .246) for k in range(4)]; TREVO = ret(.502, .252, .246, .246); LEQUE = ret(.752, .252, .246, .246); VIVA = [ret(.25 * k + .001, .501, .248, .497) for k in range(2)]; COPA = ret(.502, .502, .496, .496)


def fita(M, C, lado, larg, mapa, cor, vinco=0., perfil=None, na=3, gira=False):
    """Faixa ao longo da curva C; lado [n,3]; larg = meia-largura; u do atlas através e v ao longo (gira troca)."""
    n = len(C); T = nrm(np.gradient(C, axis=0)); S = nrm(np.asarray(lado) - T * (np.asarray(lado) * T).sum(1, keepdims=True)); U = np.cross(T, S); x = np.linspace(-1, 1, na); s = np.linspace(0, 1, n); X, SS = np.meshgrid(x, s); w = larg * (np.ones(n) if perfil is None else perfil(s)); V = C[:, None] + S[:, None] * (X * w[:, None])[..., None] + U[:, None] * (np.abs(X) * w[:, None] * vinco)[..., None]
    N = U[:, None] - S[:, None] * (np.sign(X) * vinco)[..., None]; uv = mapa(SS, X * .5 + .5) if gira else mapa(X * .5 + .5, SS); M.junta(V, N, uv, faixas(n, na), C=cor(X, SS).reshape(-1, 4) if callable(cor) else cor); return V


def arco(p, az, el0, dobra, L, n=10, pot=1.2):
    t = np.linspace(0, 1, n); e = el0 - dobra * t ** pot; d = np.stack([np.cos(e) * np.cos(az), np.sin(e), np.cos(e) * np.sin(az)], 1); return np.asarray(p) + np.concatenate([[np.zeros(3)], np.cumsum((d[1:] + d[:-1]) / 2 * L / (n - 1), 0)]), np.array([-np.sin(az), 0, np.cos(az)])


def samambaia(seed, nf=9, npi=21):
    r = R(seed); M = Malha()
    for f in range(nf):
        az = f * TAU / nf * 1.0 + r.uniform(-.25, .25); L = r.uniform(.78, 1.05); C, lado = arco([np.cos(az) * .02, 0, np.sin(az) * .02], az, r.uniform(1.15, 1.45), r.uniform(1.1, 1.9), L, 14); g = r.random(); torno(M, C, np.linspace(.0085, .002, 14), 4, cor=lambda T, S: np.stack([S ** 1.5, 0 * S + g, .4 + .6 * S, 1 + 0 * S], -1).reshape(-1, 4)); M.p[-1]['UV'][:] = [.01, .0625]
        T = nrm(np.gradient(C, axis=0)); s = np.linspace(0, 1, 14)
        for i in range(npi):
            t = .15 + .84 * i / npi; pl = .34 * (1 - t) ** .75 * ss(.02, .30, t) + .015; p = np.array([np.interp(t, s, C[:, k]) for k in range(3)]); tt = nrm(np.array([np.interp(t, s, T[:, k]) for k in range(3)])); cima = np.cross(lado, tt) * -1; cima = cima if cima[1] > 0 else -cima
            for q in (-1, 1):
                d0 = nrm(lado * q + tt * .28 + cima * r.uniform(-.02, .12)); m = np.linspace(0, 1, 5)[:, None]; P = p + d0 * pl * m - np.array([0, 1, 0]) * pl * r.uniform(.12, .30) * m ** 2; fita(M, P, np.tile(tt * q, (5, 1)), pl * .082, PINA[(i + f) % 2], lambda X, S: np.stack([t ** 1.5 + .3 * S, 0 * S + g, (.35 + .65 * t) * (.6 + .4 * S), 0 * S], -1), .16, gira=True)
    return M


def trevos(seed):
    r = R(seed); M = Malha()
    for i in range(6):
        a = r.uniform(0, TAU); p = np.array([np.cos(a), 0, np.sin(a)]) * r.uniform(0, .5); h = r.uniform(.55, 1.05); C, _ = arco(p, r.uniform(0, TAU), 1.5, r.uniform(.1, .7), h, 6); g = r.random(); torno(M, C, np.full(6, .014), 4, cor=lambda T, S: np.stack([S, 0 * S + g, .4 + .6 * S, 1 + 0 * S], -1).reshape(-1, 4)); M.p[-1]['UV'][:] = [.62, .42]; a0 = r.uniform(0, TAU)
        for k in range(3):
            az = a0 + k * TAU / 3; L = .34 * h ** .5; P, lado = arco(C[-1], az, r.uniform(.2, .5), r.uniform(.4, .8), L, 5); fita(M, P, np.tile(lado, (5, 1)), L * .52, lambda a, b: TREVO(a, 1 - b), lambda X, S: np.stack([.8 + .4 * S, 0 * S + g, .65 + .35 * S, 0 * S], -1), .28)
    return M


def avenca(seed):
    r = R(seed); M = Malha()
    for i in range(5):
        az = i * TAU / 5 + r.uniform(-.4, .4); C, lado = arco([0, 0, 0], az, r.uniform(1.1, 1.4), r.uniform(1., 1.8), 1., 16); g = r.random(); torno(M, C, np.linspace(.008, .003, 16), 3, cor=lambda T, S: np.stack([S, 0 * S + g, 1 + 0 * S, 1 + 0 * S], -1).reshape(-1, 4)); M.p[-1]['UV'][:] = [.005, .0625]
        for j in range(3, 15):
            for q in (-1, 1):
                for z in range(2):
                    d = nrm(lado * q + r.normal(0, .25, 3)); p = C[j] + d * (.06 + z * .10) * (1.1 - j / 20); L = r.uniform(.085, .12) * (1.15 - j / 24); m = np.linspace(0, 1, 3)[:, None]; P = p + d * L * m - np.array([0, L * .3, 0]) * m ** 2; fita(M, P, np.cross(np.tile(d, (3, 1)), [0, 1, 0]), L * .55, lambda a, b: LEQUE(a, 1 - b), lambda X, S: np.stack([.5 + j / 16 + 0 * S, 0 * S + g, .7 + .3 * S, 0 * S], -1), .1, na=2)
    return M


def erva(seed):
    r = R(seed); M = Malha()
    for i in range(6):
        az = i * 2.4 + r.uniform(-.3, .3); el = r.uniform(.8, 1.35); C, _ = arco([0, 0, 0], az, el, .3, r.uniform(.35, .6), 5); g = r.random(); torno(M, C, np.linspace(.022, .013, 5), 5, cor=lambda T, S: np.stack([.3 * S, 0 * S + g, .4 + .6 * S, 1 + 0 * S], -1).reshape(-1, 4)); M.p[-1]['UV'][:] = [.125, .62]; L = r.uniform(.6, .95); P, lado = arco(C[-1], az, el - .3, r.uniform(1., 1.7), L, 10); fita(M, P, np.tile(lado, (10, 1)), L * .27, VIVA[i % 2], lambda X, S: np.stack([.3 + .8 * S, 0 * S + g, .7 + .3 * S, 0 * S], -1), .22, na=5)
    return M


def tufo(seed, n=46):
    r = R(seed); M = Malha()
    for i in range(n):
        a = r.uniform(0, TAU); d = r.random() ** .6; p = np.array([np.cos(a) * d, -.06, np.sin(a) * d]) * [.95, 1, .95]; h = r.uniform(.42, .95) * (1.12 - .55 * d * d); az = a + r.normal(0, .8); g = r.random(); C, lado = arco(p, az, 1.5 - .45 * d, r.uniform(.1, .7), h, 3); k = r.integers(4)
        for b in (0, 1): s = lado if b == 0 else np.array([np.cos(az), .0, np.sin(az)]); fita(M, C, np.tile(s, (3, 1)), h * .15, lambda a, b: BROTO[k](a, 1 - b), lambda X, S: np.stack([S, 0 * S + g, .30 + .70 * S, 0 * S], -1), na=2)
    for q in M.p: q['N'] = nrm(q['N'] * .25 + np.array([0, .9, 0]) + q['V'] * [.5, 0, .5]).astype(f4)
    return M


def barba(seed):
    r = R(seed); M = Malha()
    for i in range(13):
        p = np.array([r.uniform(-.5, .5), 0, r.uniform(-.14, .14)]); L = r.uniform(.35, 1.); t = np.linspace(0, 1, 6); az = r.uniform(0, TAU); C = p + np.stack([np.sin(t * 4 + az) * .035, -t * L, np.cos(t * 3 + az) * .035], 1); g = r.random(); k = r.integers(4); fita(M, C, np.tile([np.cos(az), 0, np.sin(az)], (6, 1)), .055, lambda a, b: BROTO[k](a, 1 - b * .98), lambda X, S: np.stack([S, 0 * S + g, .5 + .5 * S, 0 * S], -1), na=2, perfil=lambda s: 1.1 - .7 * s)
    return M


def copa(seed):
    """Moita de dossel: muitos ramos folhudos pequenos numa nuvem achatada, com vazios."""
    r = R(seed); M = Malha(); nuc = r.normal(0, .2, (9, 3)) * [1, .35, 1]
    for i in range(64):
        c = nuc[i % 9] + r.normal(0, .085, 3) * [1, .7, 1]; az = r.uniform(0, TAU); inc = r.uniform(-.8, .35); d = np.array([np.cos(az) * np.cos(inc), np.sin(inc), np.sin(az) * np.cos(inc)]); t = r.uniform(.17, .30); l = nrm(np.cross(d, [0, 1, 0]) + r.normal(0, .5, 3)); P = c + d * np.linspace(-.5, .5, 3)[:, None] * t - np.array([0, .20 * t, 0]) * np.array([1, 0, 1])[:, None]; fita(M, P, np.tile(l, (3, 1)), .5 * t, lambda a, b: COPA(a, 1 - b), lambda X, S: np.stack([.4 + 0 * S, 0 * S + r.random(), .8 + 0 * S, 0 * S], -1), .15)
    return M


# ---------------- miudezas (cor no vértice) ----------------
def cm(c, a=0.): c = np.asarray(c, f4); return np.append(c, a)
def graveto(seed):
    r = R(seed); M = Malha()
    def ramo(p, d, L, e, niv):
        n = 10; P = [np.array(p, float)]
        for i in range(n - 1): d = nrm(d + r.normal(0, .13, 3) * [1, .35, 1]); P.append(P[-1] + d * L / (n - 1))
        P = np.array(P); c = hx('5d4a38') * r.uniform(.7, 1.2); rr = np.linspace(e, e * .55, n) * (1 + .25 * (r.random(n) > .75)); torno(M, P, rr, 9 if niv == 0 else 6, 1, .35, lambda T, S, R_: .08 * R_ * np.cos(3 * T + S * 9), cor=lambda T, S: np.concatenate([np.broadcast_to(c * 1., (*S.shape, 3)) * (.8 + .3 * (np.sin(S * 40) > .8))[..., None], 0 * S[..., None]], -1).reshape(-1, 4), uv2=(0, 0))
        if niv < 2:
            for i in r.choice(np.arange(3, n - 1), 3 - niv, False): ramo(P[i], nrm(nrm(P[i] - P[i - 1]) + r.normal(0, .8, 3) * [1, .5, 1]), L * r.uniform(.3, .5), e * .5, niv + 1)
    ramo([-.5, .03, 0], np.array([1., 0, 0]), 1., .026, 0); return M


def pixidio(seed=0):
    """Fruto de jequitibá: taça lenhosa com boca larga."""
    M = Malha(); s = np.linspace(0, 1, 26); y = np.concatenate([np.linspace(0, 1, 15), np.linspace(.97, .12, 11)]); rr = np.concatenate([.10 + .36 * np.sin(np.linspace(.05, 1.9, 15)) ** .8, np.linspace(.29, .10, 11)]); rr[13:15] = [.36, .345]; C = np.stack([0 * y, y, 0 * y], 1); th = np.linspace(0, TAU, 25); TH, I_ = np.meshgrid(th, np.arange(26)); q = rr[:, None] * (1 + .03 * np.cos(6 * TH)); V = np.stack([np.cos(TH) * q, np.broadcast_to(y[:, None], TH.shape) * .95, np.sin(TH) * q], -1); dy = np.gradient(y); dr = np.gradient(rr); N = np.stack([np.cos(TH) * dy[:, None], np.broadcast_to(-dr[:, None], TH.shape), np.sin(TH) * dy[:, None]], -1); c = np.where((I_ > 14)[..., None], hx('2e1e14'), np.where((np.abs(I_ - 11) < 1)[..., None], hx('6e5a44'), hx('52402f'))) * (1 - .45 * (I_ > 18))[..., None]
    M.junta(V, N, np.stack([TH / TAU * 1.0, V[..., 1] * .35], -1), faixas(26, 25), C=np.concatenate([c, 0 * c[..., :1]], -1).reshape(-1, 4), UV2=(0, 0)); m = Malha(); A = np.array([[1, 0, 0], [0, .35, -.94], [0, .94, .35]]); m.une(M, A, [0, .33, -.4]); return m


def ciscos(seed):
    """Punhado de lascas, sementes e pedrinhas."""
    r = R(seed); M = Malha(); D, F = __import__('mata_formas').ico(1)
    for i in range(11):
        e = np.array([r.uniform(.05, .16), r.uniform(.03, .08), r.uniform(.05, .13)]); V = D * e * (1 + r.normal(0, .12, (len(D), 1))); a = r.uniform(0, TAU); A = np.array([[np.cos(a), 0, np.sin(a)], [0, 1, 0], [-np.sin(a), 0, np.cos(a)]]); p = np.array([r.normal(0, .42), .03, r.normal(0, .42)]); c = hx(['6b5038', '8a7a64', '4a3422', '9a8a70', '5a2f1a'][r.integers(5)]) * r.uniform(.7, 1.15); M.junta(V @ A.T + p, D / e @ A.T, D[:, [0, 2]] * .2, F, C=cm(c), UV2=(0, 0))
    return M


def capsulas(seed):
    """Hastes com cápsulas do musgo (esporófitos)."""
    r = R(seed); M = Malha()
    for i in range(9):
        a = r.uniform(0, TAU); d = r.random() ** .5 * .5; h = r.uniform(.6, 1.05); C, _ = arco([np.cos(a) * d, -.05, np.sin(a) * d], a + r.normal(0, .5), 1.5, r.uniform(.1, .5), h, 7); torno(M, C, np.linspace(.011, .008, 7), 4, 1, .3, cor=lambda T, S: np.concatenate([(hx('6a2a14') * (1 - S[..., None]) + hx('c06a2a') * S[..., None]), .6 + 0 * S[..., None]], -1).reshape(-1, 4)); M.p[-1]['UV2'] = np.stack([np.repeat(np.linspace(0, 1, 7), 5), np.ones(35)], 1).astype(f4)
        az = r.uniform(0, TAU); P, _ = arco(C[-1], az, r.uniform(-.2, .8), .5, .20, 9); s = np.linspace(0, 1, 9); torno(M, P, .038 * np.sin(np.clip(s * 1.05, 0, 1) * 3.0 + .12) ** .6 * (1 - .35 * s) + .001, 7, 1, .3, cor=lambda T, S: np.concatenate([np.where((S > .82)[..., None], hx('d08a3a'), hx('8a9a3a') * (1 - S[..., None]) + hx('b0702a') * S[..., None]), .7 + 0 * S[..., None]], -1).reshape(-1, 4), uv2=(1, 1))
    return M


def baculo(seed):
    """Brotos de samambaia enrolados."""
    r = R(seed); M = Malha()
    for i in range(3):
        az = i * 2.2 + r.uniform(-.3, .3); h = r.uniform(.6, 1.); C, _ = arco([np.cos(az) * .08, 0, np.sin(az) * .08], az, 1.5, .35, h, 14); t = np.linspace(0, 1, 60); vol = r.uniform(4.5, 5.6) * np.pi / 1.4; e = 1.15 + t * vol; pas = .30 * h * (1 - t) ** 1.25 + .006; d = np.stack([np.cos(e) * np.cos(az), np.sin(e), np.cos(e) * np.sin(az)], 1); S = C[-1] + np.cumsum(d * (pas * vol / 60)[:, None] * .62, 0); P = np.vstack([C, S]); rr = np.concatenate([np.linspace(.036, .030, 14), np.linspace(.030, .010, 60)]) * h ** .5
        torno(M, P, rr, 9, 1, .25, lambda T, S, R_: .22 * R_ * (np.cos(T * 2) > .6) * np.abs(np.sin(S * 60)), cor=lambda T, S: np.concatenate([(hx('5a4a22') * (1 - S[..., None]) + hx('86a040') * S[..., None]) * (.75 + .35 * (np.sin(S * 130) > 0))[..., None], .45 + 0 * S[..., None]], -1).reshape(-1, 4), uv2=(0, 1))
        for k in range(0, 60, 2):  # escamas/pínulas dobradas
            q = nrm(np.cross(d[k], [np.cos(az), 0, np.sin(az)])); l = .05 * h * (1 - t[k] * .6)
            for z in (-1, 1): a = S[k]; V = np.array([a + q * z * .015, a + q * z * l + d[k] * l * .7, a + q * z * l * .8 - d[k] * l * .3]); M.junta(V, np.tile(np.cross(q, d[k]), (3, 1)), [[0, 0], [.1, 0], [0, .1]], [[0, 1, 2]], C=cm(hx('93a850') if k % 4 else hx('8a6a3a'), .8), UV2=(0, 1))
    return M


def orelha(seed):
    """Orelha-de-pau: prateleira meia-lua, zonas concêntricas; cresce para +Z a partir de z=0."""
    r = R(seed); M = Malha(); th = np.linspace(-1.75, 1.75, 31); k = np.linspace(0, 1, 12); TH, K = np.meshgrid(th, k); f = r.uniform(0, 7, 3); w = 1 + .06 * np.cos(4 * TH + f[0]) + .05 * np.cos(7 * TH + f[1]); X = np.sin(TH) * K * w; Z = np.cos(TH) * K * w * .92; pal = [('3a2417', 'a0622c', 'e6cfa0'), ('4a3a2c', '8f7a5c', 'd8ccb0'), ('5a2412', 'c26a24', 'f0b860')][seed % 3]
    zona = .5 + .5 * np.sin(K * 26 + np.cos(3 * TH + f[2]) * .8); Y = .20 * (1 - K) + .025 * np.sin(K * 26) * K - .05 * K ** 6 + .03 * np.cos(5 * TH + f[0]) * K; c = hx(pal[0]) * (1 - zona[..., None]) + hx(pal[1]) * zona[..., None]; b = ss(.80, .95, K)[..., None]; c = c * (1 - b) + hx(pal[2]) * b; dY = np.gradient(Y, k, axis=0); N = np.stack([-np.sin(TH) * dY, 1 + 0 * K, -np.cos(TH) * dY], -1); M.junta(np.stack([X, Y, Z], -1), N, np.stack([TH, K], -1) * .3, faixas(12, 31), C=np.concatenate([c, .25 * b], -1).reshape(-1, 4), UV2=(0, 1))
    K2 = np.linspace(1, 0, 7); TH, K = np.meshgrid(th, K2); w = 1 + .06 * np.cos(4 * TH + f[0]) + .05 * np.cos(7 * TH + f[1]); Y = -.05 - .16 * (1 - K) ** .8 + .03 * np.cos(5 * TH + f[0]) * K; M.junta(np.stack([np.sin(TH) * K * w, Y, np.cos(TH) * K * w * .92], -1), np.stack([np.sin(TH) * .3, -1 + 0 * K, np.cos(TH) * .3], -1), np.stack([TH, K], -1) * .3, faixas(7, 31), C=np.concatenate([np.broadcast_to(hx(pal[2]), (*K.shape, 3)) * (.45 + .5 * K)[..., None], .35 * K[..., None]], -1).reshape(-1, 4), UV2=(0, 1)); return M


def bromelia(seed):
    r = R(seed); M = Malha(); n = 26; pal = [('2e5a2a', '7a2a3a'), ('4a6a34', '8a8a4a'), ('5a2a34', '3a5a30')][seed % 3]
    for i in range(n):
        k = i / n; az = i * 2.39996; L = .55 + .5 * k; C, lado = arco([np.cos(az) * .05, .12 * (1 - k), np.sin(az) * .05], az, 1.45 - 1.0 * k, .6 + 1.2 * k, L, 11); g = r.random(); V = []; s = np.linspace(0, 1, 11); x = np.linspace(-1, 1, 5); X, S = np.meshgrid(x, s); T = nrm(np.gradient(C, axis=0)); U = np.cross(T, lado); w = .075 * (1.25 - .3 * S) * (1 - S ** 5); P = C[:, None] + lado * (X * w)[..., None] - U[:, None] * ((X ** 2 - .4) * w * .55 * -np.sign(U[:, 1:2] + 1e-6))[..., None]; faixa = ss(.2, .9, np.sin(S * 38 + g * 5) + .6 * np.sin(X * 3)); c = hx(pal[0]) * (1 - .55 * faixa[..., None]) + hx(pal[1]) * .55 * faixa[..., None]; c = c * (.5 + .6 * S[..., None]); c = c * (1 - ss(.8, 1, np.abs(X))[..., None] * .4) + hx('b0b070') * ss(.8, 1, np.abs(X))[..., None] * .3
        M.junta(P, np.broadcast_to(U[:, None], P.shape) * np.sign(U[:, 1] + 1e-6)[:, None, None] - lado * (X * .5)[..., None], np.stack([X * .1, S], -1), faixas(11, 5), C=np.concatenate([c, .55 + 0 * S[..., None]], -1).reshape(-1, 4), UV2=np.stack([S * .5, 1 + 0 * S], -1).reshape(-1, 2))
    for i in range(16): az = i * 2.4; C, lado = arco([0, .15 + .022 * i, 0], az, .9, .5, .13, 4); fita(M, C, np.tile(lado, (4, 1)), .035, lambda a, b: np.stack([a, b], -1), cm(hx('c23a4a'), .7), .2, lambda s: np.sin(s * 2.6 + .4), 3); M.p[-1]['UV2'] = np.broadcast_to(np.array([.3, 1], f4), (12, 2))
    for q in M.p: q.setdefault('UV2', np.zeros((len(q['V']), 2), f4))
    return M


def orquidea(seed):
    r = R(seed); M = Malha(); cor = [('e8d8ea', 'b04a8a'), ('f0e6c8', 'c06a2a'), ('d8a0c0', '7a2050')][seed % 3]; mp = lambda a, b: np.stack([a, b], -1)
    def f2(C, l, w, c, a, **k): fita(M, C, np.tile(l, (len(C), 1)), w, mp, cm(c, a), k.get('v', .15), k.get('p', lambda s: np.sin(np.clip(s, 0, 1) ** .8 * 2.9 + .15) ** .7), 3); M.p[-1]['UV2'] = np.broadcast_to(np.array([k.get('b', .6), 1], f4), (len(C) * 3, 2))
    for i in range(4): C, l = arco([0, 0, 0], i * 1.6 + r.uniform(-.3, .3), 1.2, .9, .55, 7); f2(C, l, .055, hx('3f6a30'), .5, b=.2)
    az = r.uniform(0, TAU); C, l = arco([0, 0, 0], az, 1.45, 1.7, 1.25, 20); torno(M, C, np.linspace(.012, .005, 20), 5, cor=cm(hx('5a6a34'), .3), uv2=(.5, 1))
    for j in range(8, 20, 2):
        fr = nrm(np.array([np.cos(az + 1.57 * (1 if j % 4 else -1)), -.15, np.sin(az + 1.57 * (1 if j % 4 else -1))])); L = nrm(np.cross([0, 1, 0], fr)); U = np.cross(fr, L); o = C[j] + fr * .05; e = .10 * (1.2 - j / 40)
        for a, w in ((1.57, .5), (3.6, .45), (5.8, .45), (.25, .85), (2.9, .85)): d = L * np.cos(a) + U * np.sin(a); t = np.linspace(0, 1, 5)[:, None]; f2(o + d * e * t * 1.15 + fr * e * (.35 * t - .5 * t * t), np.cross(fr, d), e * w * .55, hx(cor[0]), .8, b=1)
        t = np.linspace(0, 1, 6)[:, None]; f2(o - U * e * .9 * t + fr * e * (.9 * t - .7 * t * t), L, e * .42, hx(cor[1]), .8, b=1, v=.6)
    return M


def cogumelinhos(seed):
    """Mesmas convenções de cor/UV do cogumelo grande, em miniatura."""
    r = R(seed); M = Malha()
    for i in range(7):
        a = r.uniform(0, TAU); d = r.random() ** .6 * .7; h = r.uniform(.35, 1.); C, _ = arco([np.cos(a) * d, -.05, np.sin(a) * d], a, 1.45, r.uniform(0, .45), h, 7); rr = h * .035 + .006; torno(M, C, np.linspace(rr * 1.3, rr, 7), 7, 1, 1, cor=lambda T, S: np.stack([.5 + .5 * S, 1 + 0 * S, S, .6 + 0 * S], -1).reshape(-1, 4), uv2=(0, 0)); cr = h * r.uniform(.16, .26); ry = cr * r.uniform(.6, 1.1); th = np.linspace(0, TAU, 19); al = np.linspace(0, 1.65, 7); TH, AL = np.meshgrid(th, al); ro = np.sin(AL); V = np.stack([np.cos(TH) * ro * cr, np.cos(AL) * ry, np.sin(TH) * ro * cr], -1) + C[-1]; M.junta(V, np.stack([np.cos(TH) * ro, np.cos(AL) * 1.2, np.sin(TH) * ro], -1), np.stack([TH / TAU * 3, AL / 1.6], -1), faixas(7, 19), C=np.stack([1 + 0 * ro, 0 * ro, ro, ss(.2, 1, ro) * .6 + .4], -1).reshape(-1, 4), UV2=(0, 0)); k = np.array([.98, .7, .15]); TH, K = np.meshgrid(th, k); V = np.stack([np.cos(TH) * K * cr, ry * (.35 * (1 - K) - .08), np.sin(TH) * K * cr], -1) + C[-1]; M.junta(V, np.stack([0 * K, -1 + 0 * K, 0 * K], -1), np.stack([TH / TAU * 24, 1 - K], -1), faixas(3, 19), C=np.stack([.5 + .5 * K, .5 + 0 * K, K, .8 + 0 * K], -1).reshape(-1, 4), UV2=(.6, 0))
    return M


# ---------------- flores-lampião ----------------
def petalas(M, r, n, L, W, fech, aberta, cup, base, ordem, perf, giro=0., babado=.0, matiz=0., nx=11, ny=26, var=.06, az0=0., azs=None):
    """fech/aberta = (ângulo inicial, dobra total) em rad acima do horizonte. K0 ângulos, K1 azimute/ordem/concavidade, K2 raio e altura da base, babado, acaso."""
    for i in range(n):
        x, s = np.linspace(-1, 1, nx), np.linspace(0, 1, ny); X, S = np.meshgrid(x, s); w = perf(S); w = w / perf(np.linspace(0, 1, 200)).max(); l = L * r.uniform(1 - var, 1 + var); w = w * W * r.uniform(1 - var, 1 + var); V = np.stack([X * w, 0 * X, S * l], -1); az = (azs[i] if azs is not None else az0 + i * TAU / n + r.normal(0, .04)); o = ordem[0] + (ordem[1] - ordem[0]) * i / max(1, n - 1); q = r.random()
        fe = (fech[0] + r.normal(0, .14), fech[1] * r.uniform(.8, 1.2)); ab = (aberta[0] + r.normal(0, .05), aberta[1] * r.uniform(.9, 1.1)); M.junta(V, np.broadcast_to([0., 1, 0], V.shape), np.stack([X * .5 + .5, S], -1), faixas(ny, nx), C=np.stack([.45 + .55 * ss(0, .35, S), 0 * S + matiz, 0 * S + r.random(), 0 * S + w / W], -1).reshape(-1, 4), K0=(fe[0], fe[1], ab[0], ab[1]), K1=(az, o, cup[0], cup[1]), K2=(base[0], base[1], babado, q), UV2=(l, W), vira=False)


def corpo_flor(k, r, h=6.2, folhas=4, Lf=9.):
    C = np.stack([np.sin(np.linspace(0, 2.6, 16) + k) * .5 * np.linspace(1, 0, 16), np.linspace(-1.2, h, 16), np.cos(np.linspace(0, 2.2, 16) + k * 2) * .5 * np.linspace(1, 0, 16)], 1); t = np.linspace(0, 1, 16); M = Malha(); ver = [hx('4a5a2e'), hx('5a3a2a'), hx('4f6a34'), hx('5a5a34'), hx('4a5a3a')][k]
    torno(M, C, .62 - .22 * t + .55 * ss(.86, 1, t), 26, 3, 3., lambda T, S, R_: .05 * R_ * np.cos(5 * T + S * .6), cor=lambda T, S: np.concatenate([np.broadcast_to(ver, (*S.shape, 3)) * (.5 + .6 * S[..., None]), .2 + 0 * S[..., None]], -1).reshape(-1, 4), uv2=(0, 1)); mp = lambda a, b: np.stack([a, b], -1)
    for i in range(6): P, l = arco([np.cos(i * TAU / 6) * .75, h - .25, np.sin(i * TAU / 6) * .75], i * TAU / 6, .15, 1.5, 2.6, 9); fita(M, P, np.tile(l, (9, 1)), .55, mp, lambda X, S: np.concatenate([np.broadcast_to(ver * 1.2, (*S.shape, 3)), .5 + 0 * S[..., None]], -1), .2, lambda s: np.sin(np.clip(s, 0, 1) ** .7 * 2.9 + .2), 5); M.p[-1]['UV2'] = np.broadcast_to(np.array([.1, 1], f4), (45, 2))
    F = Malha()
    for i in range(folhas):
        az = i * TAU / folhas + k + r.uniform(-.3, .3); L = Lf * r.uniform(.8, 1.1); y = r.uniform(.2, 2.2); p = np.array([np.interp(y, C[:, 1], C[:, 0]), y, np.interp(y, C[:, 1], C[:, 2])]); el = r.uniform(.7, 1.1); P, l = arco(p, az, el, r.uniform(1.0, 1.6), L, 18); g = r.random(); fita(F, P, np.tile(l, (18, 1)), L * .20, VIVA[(i + k) % 2], lambda X, S: np.stack([.15 * S, 0 * S + g, .55 + .45 * S, 0 * S], -1), .30, na=9)
    return M, F


def miolo(k, r, h=7.0):
    """COR r = parte (0 brasa, .5 filete, 1 antera), g = andamento, b = acaso. Mexe só no shader."""
    M = Malha(); rb = [1.25, 1.0, 1.1, .9, 1.15][k]; ry = [.8, 1.5, .8, .8, .7][k]; th = np.linspace(0, TAU, 65); al = np.linspace(0, 2.2, 30); TH, AL = np.meshgrid(th, al); d = np.stack([np.cos(TH) * np.sin(AL), np.cos(AL), np.sin(TH) * np.sin(AL)], -1); i = np.arange(420); phi = i * 2.399963; z = 1 - 1.55 * (i + .5) / 420; q = np.sqrt(1 - z * z); P = np.stack([np.cos(phi) * q, z, np.sin(phi) * q], 1); from scipy.spatial import cKDTree; dd, _ = cKDTree(P).query(d.reshape(-1, 3)); b = np.sqrt(np.clip(1 - (dd / .066) ** 2, 0, 1)).reshape(TH.shape); V = d * (1 + .10 * b)[..., None] * [rb, ry, rb] + [0, h - .1, 0]; M.junta(V, d / [rb, ry, rb], np.stack([TH / TAU, AL], -1), faixas(30, 65), C=np.stack([0 * b, b, AL / 2.2, 1 + 0 * b], -1).reshape(-1, 4))
    n, L, el, dob = [(70, 3.4, .55, -.5), (46, 2.4, 1.25, .2), (60, 1.0, .8, .6), (9, 1.6, 1.1, .8), (90, 3.0, 1.05, .9)][k]
    for i in range(n):
        az = i * 2.399963; e = el + r.normal(0, .13); l = L * r.uniform(.8, 1.12)
        if k == 2: p = np.array([np.cos(az) * .22, h + .6 + 3.6 * i / n, np.sin(az) * .22]); e = .5
        else: p = np.array([np.cos(az) * rb * .72, h + ry * .35, np.sin(az) * rb * .72])
        C, _ = arco(p, az, e, dob, l, 9); g = r.random(); torno(M, C, np.linspace(.055, .030, 9), 5, cor=lambda T, S: np.stack([.5 + 0 * S, S, g + 0 * S, 1 + 0 * S], -1).reshape(-1, 4)); an = C[-1] + np.linspace(-.5, .5, 6)[:, None] * nrm(np.array([-np.sin(az), .3, np.cos(az)])) * .42; torno(M, an, .10 * np.sin(np.linspace(.25, 2.9, 6)), 7, cor=lambda T, S: np.stack([1 + 0 * S, S, g + 0 * S, 1 + 0 * S], -1).reshape(-1, 4))
    if k == 2: C = np.stack([0 * np.linspace(0, 1, 14), np.linspace(h + .3, h + 4.9, 14), 0 * np.linspace(0, 1, 14)], 1); torno(M, C, np.linspace(.34, .14, 14), 12, cor=lambda T, S: np.stack([.5 + 0 * S, S, .5 + 0 * S, 1 + 0 * S], -1).reshape(-1, 4))
    return M


def flor(k):
    r = R(4000 + k); M = Malha(); P = lambda a, b: (lambda s: np.clip(s, 1e-4, 1) ** a * np.clip(1 - s, 0, 1) ** b + .10 * (1 - s)); murcha = (.55, -2.6)
    if k == 0:   # passiflora-lampião: largas em dois verticilos e coroa de filetes
        petalas(M, r, 5, 7.6, 2.1, murcha, (.30, -.55), (.9, .28), (1.0, 6.5), (0, .5), P(.6, .45), az0=.3); petalas(M, r, 5, 7.2, 1.7, (.7, -2.8), (.50, -.70), (.9, .35), (.9, 6.8), (.35, .8), P(.6, .5), az0=.93, matiz=.35); petalas(M, r, 64, 4.0, .11, (.9, -2.4), (.42, .75), (0, 0), (1.25, 7.0), (.55, 1.), lambda s: 1 - .55 * s, matiz=1., nx=3, ny=12)
    elif k == 1:  # tocha: lanças que abrem como lótus
        petalas(M, r, 9, 8.6, 1.25, murcha, (.28, -.35), (1., .5), (1.0, 6.3), (0, .45), P(.7, .8)); petalas(M, r, 9, 8.2, 1.15, (.75, -2.6), (.72, -.35), (1., .55), (.9, 6.6), (.25, .7), P(.7, .8), az0=.35, matiz=.4); petalas(M, r, 7, 7.0, 1.0, (.95, -2.5), (1.12, -.1), (1., .6), (.7, 6.9), (.5, 1.), P(.7, .8), az0=.1, matiz=.9)
    elif k == 2:  # sino de ipê: cinco pétalas enormes, babadas
        petalas(M, r, 5, 8.4, 4.0, (.8, -2.7), (.62, -.75), (.6, .16), (.7, 6.3), (0, .9), P(.75, .34), babado=.75, nx=21, ny=30, az0=.2); petalas(M, r, 5, 5.0, 1.3, (.7, -2.6), (.1, -1.1), (.8, .3), (.9, 6.1), (0, .6), P(.6, .7), az0=.83, matiz=1.)
    elif k == 3:  # orquídea: três sépalas, duas asas, um labelo
        petalas(M, r, 3, 7.6, 1.45, murcha, (.42, -.5), (.9, .3), (.8, 6.6), (0, .5), P(.7, .55), azs=[0., 2.35, -2.35]); petalas(M, r, 2, 7.4, 3.0, (.8, -2.7), (.75, -.65), (.6, .15), (.8, 6.8), (.3, .7), P(.8, .36), azs=[1.25, -1.25], babado=.45, nx=17, matiz=.25); petalas(M, r, 1, 6.4, 2.5, (.5, -2.4), (.25, -1.0), (.8, -.42), (.8, 6.7), (.6, .9), P(.35, .32), azs=[3.1416], babado=.9, nx=21, matiz=1.)
    else:         # estrela-da-noite: dezenas de tiras claras
        petalas(M, r, 14, 8.4, .62, murcha, (.02, -.75), (.9, .5), (1.0, 6.2), (0, .5), P(.5, .6), matiz=.0); petalas(M, r, 14, 7.8, .80, (.7, -2.7), (.42, -.45), (.9, .5), (.95, 6.5), (.2, .75), P(.55, .6), az0=.22, matiz=.4); petalas(M, r, 12, 6.6, .85, (.9, -2.6), (.86, -.2), (.9, .5), (.85, 6.8), (.45, 1.), P(.6, .55), az0=.1, matiz=.8)
    c, f = corpo_flor(k, r, folhas=[5, 6, 4, 4, 5][k], Lf=[8.5, 7.5, 10, 9.5, 8][k]); p = M.fecha(); p['_lod'] = False; m = miolo(k, r).fecha(); return [p, m, c.fecha(), f.fecha()]


def dicionario():
    G = {'samambaia0': samambaia(1), 'samambaia1': samambaia(2, 7, 17), 'trevos': trevos(3), 'avenca': avenca(4), 'erva': erva(5), 'tufo0': tufo(6), 'tufo1': tufo(7), 'barba': barba(8), 'copa': copa(9), 'graveto0': graveto(10), 'graveto1': graveto(11), 'pixidio': pixidio(), 'ciscos': ciscos(12), 'capsulas': capsulas(13), 'baculo': baculo(14), 'orelha0': orelha(0), 'orelha1': orelha(1), 'orelha2': orelha(2), 'bromelia0': bromelia(0), 'bromelia1': bromelia(1), 'orquidea0': orquidea(0), 'orquidea1': orquidea(2), 'cogumelinhos': cogumelinhos(16)}
    G = {k: [v.fecha()] for k, v in G.items()}
    for k in ('tufo0', 'tufo1', 'barba', 'copa'): G[k][0]['_lod'] = False
    M = Malha(); s, x = np.linspace(0, 1, 17), np.linspace(-1, 1, 9); X, S = np.meshgrid(x, s); M.junta(np.stack([X * .5, 0 * X, S - .5], -1), np.broadcast_to([0., 1, 0], (*X.shape, 3)), np.stack([X * .5 + .5, S], -1), faixas(17, 9)); G['seca'] = [M.fecha()]
    M = Malha(); torno(M, np.stack([[0] * 7, np.array([0, .04, .1, .2, .4, .7, 1.]), [0] * 7], 1), np.array([1.6, 1.25, 1.08, 1, .9, .8, .7]), 18, 6, .055, cor=(1, .3, .3, .5)); G['tronco_longe'] = [M.fecha()]
    for k in range(5): G[f'flor{k}'] = flor(k)
    return G


if __name__ == '__main__': grava('plantas', dicionario())
