"""Splat do chão (R musgo, G areia, B oclusão, A trilha) e a semeadura de toda a vegetação em setores de 40 unidades."""
import json, pickle
from mata_geo import *
from mata_formas import OBS, TRONCO, RAIZ_, TORA, COGUMELO, PEDRA, segs
FLORES = np.array([(96, 122), (146, -14), (72, -138), (-80, -132), (-142, 20)], float); INICIO = np.array([0, 192.]); r = np.random.default_rng(2026); N = 1088
gx, gz = np.meshgrid((np.arange(N) - 544) * .5, (np.arange(N) - 544) * .5); P = np.stack([gx.ravel(), ALT.ravel(), gz.ravel()], 1).astype(f4)
S = segs(OBS); D = np.full(N * N, 50., f4); Dalto = D.copy()   # distância do chão a cada obstáculo (só na vizinhança)
for k, o in enumerate(OBS):
    p = np.array(o['pts']); m = max(o['r']) + 12; w = (gx > p[:, 0].min() - m) & (gx < p[:, 0].max() + m) & (gz > p[:, 2].min() - m) & (gz < p[:, 2].max() + m); w = w.ravel(); q = S[4] == k; d, _, _ = dist_seg(P[w], S[0][q], S[1][q], S[2][q], S[3][q], S[4][q], -1); D[w] = np.minimum(D[w], d)
    if o['t'] in (TRONCO, TORA, PEDRA): Dalto[w] = np.minimum(Dalto[w], d)
D = D.reshape(N, N); Dalto = Dalto.reshape(N, N); dchap = np.zeros((N, N), f4)
for o in OBS:
    if o['t'] == COGUMELO: c = o['c']; q = np.hypot(gx - c[0], gz - c[2]) / (o['rx'] * 1.1); dchap = np.maximum(dchap, ss(1.1, .3, q) * .5 * ss(16, 3, o['c'][1] - ALT))
rota = [INICIO, *FLORES, INICIO]; w1 = ruido3(P * .035, 3).reshape(N, N) * 7; w2 = ruido3(P * .035 + 50, 3).reshape(N, N) * 7; Tr = np.full((N, N), 1e3)
for a, b in list(zip(rota[:-1], rota[1:])) + [(INICIO, np.array([12., 60.]))]:
    ab = b - a; t = np.clip(((gx + w1 - a[0]) * ab[0] + (gz + w2 - a[1]) * ab[1]) / ab.dot(ab), 0, 1); Tr = np.minimum(Tr, np.hypot(gx + w1 - a[0] - ab[0] * t, gz + w2 - a[1] - ab[1] * t))
CL = np.min([np.hypot(gx - f[0], gz - f[1]) for f in FLORES], 0); IN = np.hypot(gx - INICIO[0], gz - INICIO[1]); n1 = ruido3(P * .045 + 7, 4).reshape(N, N); n2 = ruido3(P * .30 + 3, 3).reshape(N, N); n3 = ruido3(P * .09 + 77, 3).reshape(N, N); decl = np.hypot(*np.gradient(ALT, .5))
trilha = ss(8.5, 3.5, Tr + n2 * 2) * ss(18, 26, CL); musgo = ss(-.05, .32, n1 + n2 * .28 + .55 * ss(7, .5, D) - .30 * trilha + .18 * ss(.3, .9, decl)); areia = ss(.30, .62, n3 + n2 * .35 + .50 * trilha) * (1 - musgo * .8); oc = np.clip((.35 + .65 * ss(-.3, 4.5, D)) * (1 - dchap), 0, 1)
Image.fromarray((np.clip(np.dstack([musgo, areia, oc, trilha]), 0, 1) * 255).astype(np.uint8)).save(f'{TEX}/mata_splat.png')
def em(M, p): return alt(p[:, 0], p[:, 2], M)
MM = {}


def poe(nome, p, up, esc, cus=None, yaw=None, frente=None):
    """p base, up normal, esc [n] ou [n,3], cus [n,4], frente = direção do +Z do molde."""
    n = len(p); up = nrm(np.asarray(up, float)); yaw = r.uniform(0, TAU, n) if yaw is None else yaw; a = np.stack([np.cos(yaw), 0 * yaw, np.sin(yaw)], 1) if frente is None else np.asarray(frente, float); z = a - up * (a * up).sum(1, keepdims=True); ruim = np.linalg.norm(z, axis=1) < .1; z[ruim] = np.cross(up[ruim], [1, 0, .3]); z = nrm(z); x = np.cross(up, z); e = np.asarray(esc, float); e = np.repeat(e[:, None], 3, 1) if e.ndim == 1 else e
    b = np.stack([x * e[:, :1], up * e[:, 1:2], z * e[:, 2:3]], -1); T = np.concatenate([b, np.asarray(p)[..., None]], -1).reshape(n, 12); c = r.random((n, 4)) if cus is None else cus; MM.setdefault(nome, []).append(np.concatenate([T, c], 1).astype(f4))


def chao(n, ok, raio=262):
    a = r.uniform(0, TAU, n); q = np.sqrt(r.random(n)) * raio; x, z = np.cos(a) * q, np.sin(a) * q; p = np.stack([x, alt(x, z), z], 1); f = ok(p); return p[r.random(n) < f]
def normal(p): e = .7; return nrm(np.stack([alt(p[:, 0] - e, p[:, 2]) - alt(p[:, 0] + e, p[:, 2]), 0 * p[:, 0] + 2 * e, alt(p[:, 0], p[:, 2] - e) - alt(p[:, 0], p[:, 2] + e)], 1))
F = lambda M: (lambda p: em(M, p)); mu, ar, tri, dd, da, cl, ini = map(F, (musgo, areia, trilha, D, Dalto, CL, IN)); U = lambda a, b, n: r.uniform(a, b, n); up0 = lambda p, k=.6: nrm(normal(p) * k + [0, 1 - k, 0])


def semeia():
    # serrapilheira
    p = chao(21000, lambda p: ss(-1.5, 1.0, dd(p)) * (1 - .45 * tri(p)) * (.35 + .65 * (1 - mu(p))) * (.75 + .25 * ss(8, 25, ini(p)))); n = len(p); L = 3 + 6 * r.random(n) ** 1.8; tipo = r.choice(8, n, p=[.17, .14, .16, .15, .10, .12, .08, .08]); c = np.stack([tipo + r.random(n) * .9, r.normal(.5, .20, n).clip(0, 1), r.normal(.56, .22, n).clip(0, 1), r.random(n)], 1); inc = nrm(normal(p) + r.normal(0, .20, (n, 3)) * [1, .2, 1]); p[:, 1] += .10 + L * .03 * r.random(n); poe('seca', p, inc, np.stack([L * U(.40, .56, n), L, L], 1), c)
    p = chao(9000, lambda p: ss(.0, 1.5, dd(p)) * .55); n = len(p); poe('ciscos', p, normal(p), U(.8, 2.4, n))
    for k in (0, 1): p = chao(1700, lambda p: ss(.5, 2.5, dd(p)) * .8); n = len(p); p[:, 1] += .12; poe(f'graveto{k}', p, nrm(normal(p) + r.normal(0, .10, (n, 3))), 3.5 + 10 * r.random(n) ** 2)
    p = chao(330, lambda p: ss(1.5, 4, dd(p)) * .6 * ss(9, 14, ini(p))); n = len(p); poe('pixidio', p, nrm(normal(p) + r.normal(0, .35, (n, 3))), U(1.1, 2.3, n))
    # musgo
    p = chao(74000, lambda p: ss(.35, .9, mu(p)) * ss(-1.2, .0, dd(p)) * (1 - .8 * tri(p))); n = len(p); h = U(.75, 1.25, n) * (.75 + .45 * em(n1, p).clip(-.5, 1)); k = r.random(n) < .5; e = np.stack([U(.85, 1.25, n), h, U(.85, 1.25, n)], 1); [poe(f'tufo{i}', p[k == i], up0(p[k == i], .8), e[k == i]) for i in (0, 1)]
    p = chao(13000, lambda p: ss(.55, .95, mu(p)) * ss(-1, .5, dd(p)) * ss(.0, .5, em(n3, p))); poe('capsulas', p, up0(p), U(1.1, 2.6, len(p)))
    # samambaias: densas fora das trilhas, moldura das clareiras
    moldura = lambda p: ss(26.5, 30, cl(p)) * ss(12, 17, ini(p)); lv = lambda p: moldura(p) * (1 - ss(.02, .3, tri(p)))
    p = chao(2600, lambda p: lv(p) * ss(2.2, 5, dd(p)) * ss(-.25, .5, em(n1, p) + .5 * ss(36, 29, cl(p)))  * .62); n = len(p); e = 6 + 12 * r.random(n) ** 1.5; k = r.integers(0, 2, n); [poe(f'samambaia{i}', p[k == i], up0(p[k == i], .4), e[k == i]) for i in (0, 1)]
    p = chao(900, lambda p: lv(p) * ss(1.5, 3, dd(p)) * ss(-.1, .5, em(n1, p))); poe('baculo', p, up0(p, .3), U(3, 8.5, len(p)))
    p = chao(5200, lambda p: lv(p) * ss(.6, 2, dd(p)) * ss(.05, .5, em(n3, p) + .4 * mu(p) - .2)); poe('trevos', p, up0(p), U(1.8, 5.0, len(p)))
    p = chao(1500, lambda p: lv(p) * ss(.6, 2.5, dd(p)) * ss(9, 1, dd(p))); poe('avenca', p, up0(p), U(2.5, 6.5, len(p)))
    p = chao(1400, lambda p: lv(p) * ss(1, 3, dd(p)) * .8); poe('erva', p, up0(p), U(2.5, 8, len(p)))
    p = chao(3600, lambda p: ss(-.2, 1, dd(p)) * ss(7, .5, dd(p)) * .55 * (1 - tri(p))); poe('cogumelinhos', p, up0(p), .7 + 2.0 * r.random(len(p)) ** 2)
    # em cima dos obstáculos
    G = pickle.load(open(f'{CON}/formas.pkl', 'rb'))
    for nome, sup in G.items():
        d = sup[0]; I = d['I']; V = d['V'][I]; g = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); A = np.linalg.norm(g, axis=1) / 2; Nm = nrm(d['N'][I].mean(1)); Pm = V.mean(1); Cm = d['C'][I].mean(1); dh = Pm[:, 1] - alt(Pm[:, 0], Pm[:, 2]); dentro = d['UV2'][I][:, :, 1].mean(1) if 'UV2' in d else 0 * A; furo = d['UV2'][I][:, :, 0].mean(1) if 'UV2' in d else 9 + 0 * A; tp = nome.split('_')[0]
        def pega(w, dens, teto=10 ** 9):
            q = A * w; t = q.sum(); n = int(min(teto, t * dens)); 
            if n < 1 or t <= 0: return None
            i = r.choice(len(A), n, p=q / t); b = r.dirichlet([1, 1, 1], n); return (V[i] * b[..., None]).sum(1), Nm[i], i
        z = pega(ss(.45, .9, Cm[:, 1]) * ss(.02, .45, Nm[:, 1] + (.35 if tp == 'tronco' else 0)) * (dh < 34) * (dh > .3) * (dentro < .5) * (furo > .8), .30, 2600)
        if z: p, m, i = z; n = len(p); k = r.random(n) < .5; e = np.stack([U(.8, 1.2, n), U(.45, .95, n), U(.8, 1.2, n)], 1); u = nrm(m * .8 + [0, .35, 0]); [poe(f'tufo{j}', p[k == j] - m[k == j] * .05, u[k == j], e[k == j]) for j in (0, 1)]
        if tp in ('raiz', 'tora', 'tronco', 'mae'):
            z = pega(ss(.5, .9, Cm[:, 1]) * ss(.3, .8, Nm[:, 1]) * (dh > .5) * (dh < 40) * (dentro < .5) * (furo > 1), .018, 90)
            if z: poe('capsulas', z[0], nrm(z[1] * .4 + [0, .7, 0]), U(.9, 2., len(z[0])))
            z = pega(ss(-.35, -.8, Nm[:, 1]) * (dh > 4) * (dh < 40) * (dentro < .5), .22 if tp == 'raiz' else .05, 220)
            if z: p, m, i = z; e = U(.8, 3.2, len(p)) * np.clip((dh[i] - 2.5) / 4, .3, 1); poe('barba', p + m * .05, np.tile([0, 1., 0], (len(p), 1)), np.stack([U(1, 2, len(p)), e, U(1, 2, len(p))], 1))
            z = pega(ss(.25, .8, Nm[:, 1]) * (dh > 3) * (dh < 40) * (dentro < .5) * (furo > 1.5), .0045, 14)
            if z: poe('samambaia1', z[0], nrm(z[1] * .4 + [0, .7, 0]), U(2.5, 5.5, len(z[0])))
            z = pega((np.abs(Nm[:, 1]) < .5) * (dh > 7) * (dh < 46) * (dentro < .5), .0016 if tp != 'mae' else .0010, 14)
            if z:
                p, m, i = z; k = r.integers(0, 2)
                for j in range(2): q = np.arange(len(p)) % 2 == j; poe(f'bromelia{j}', p[q], nrm(m[q] * .55 + [0, .8, 0]), U(3.5, 7.5, q.sum()))
            z = pega((np.abs(Nm[:, 1]) < .7) * (dh > 5) * (dh < 34) * (dentro < .5), .0009, 6)
            if z: q = r.integers(0, 2); poe(f'orquidea{q}', z[0], nrm(z[1] * .7 + [0, .7, 0]), U(3.5, 6.5, len(z[0])))
        if tp in ('tronco', 'tora', 'mae'):   # orelhas-de-pau em colônias
            z = pega((np.abs(Nm[:, 1]) < .45) * (dh > 5) * (dh < 48) * (dentro < .5) * (Cm[:, 1] < .5) * (furo > 2.5), .0010 if tp != 'tora' else .004, 9)
            if z:
                for p, m, i in zip(*z):
                    k = r.integers(0, 3); lat = nrm(np.cross(m, [0, 1, 0]))
                    for j in range(r.integers(3, 7)):
                        q = p + lat * r.normal(0, 1.0) + np.array([0, (j - 2) * r.uniform(.7, 1.3), 0]); b = np.argmin(((Pm - q) ** 2).sum(1)); e = r.uniform(.6, 1.15) * (1.0 if dh[i] < 22 else 2.0); f = Nm[b] * [1, 0, 1]; poe(f'orelha{k}', (Pm[b] - f * .15)[None], np.array([[0, 1., 0]]), np.array([[e * 1.35, e, e]]), frente=f[None])
        if tp == 'tora':   # fungos-guia dentro do túnel
            z = pega((dentro > .5) * (dh > .4) * (furo > .8) * (np.abs(Nm[:, 1]) < .95), .055, 95)
            if z: poe('cogumelinhos', z[0], nrm(z[1] * .75 + [0, .3, 0]), .7 + 1.3 * r.random(len(z[0])) ** 2)
    # horizonte e dossel
    n = 230; a = np.arange(n) * 2.399963; q = 262 + 70 * r.random(n) ** .8; p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]) - 5; e = U(3.5, 11, n); poe('tronco_longe', p, np.tile([0, 1., 0], (n, 1)) + r.normal(0, .02, (n, 3)), np.stack([e, U(150, 200, n), e], 1))
    n = 170; a = r.uniform(0, TAU, n); q = 250 + 45 * r.random(n); p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]) - 1; poe('samambaia0', p, np.tile([0, 1., 0], (n, 1)), U(16, 34, n))
    T = [o for o in OBS if o['t'] == TRONCO]; n = 330; a = r.uniform(0, TAU, n); q = np.sqrt(r.random(n)) * 320; p = np.stack([np.cos(a) * q, U(105, 165, n), np.sin(a) * q], 1); poe('copa', p, nrm(np.stack([r.normal(0, .3, n), 1 + 0 * a, r.normal(0, .3, n)], 1)), U(42, 80, n))
    q = [(o['pts'][1] + np.array([r.normal(0, 14), r.uniform(45, 95), r.normal(0, 14)])) for o in T for _ in range(3)]; poe('copa', np.array(q), np.tile([0, 1., 0], (len(q), 1)), U(22, 42, len(q)))


def cipos():
    """Lianas: abraçam os troncos e pendem do alto. Uma malha por tronco."""
    from mata_plantas import torno; G = {}
    for o in OBS:
        if o['t'] != TRONCO: continue
        M = Malha(); p = np.array(o['pts']); mae = o['id'] == 0
        for j in range(5 if mae else r.integers(1, 4)):
            a0 = r.uniform(0, TAU); y = np.arange(-1, 60 if not mae else 90, 1.2); base = alt([p[0, 0]], [p[0, 2]])[0]; yy = base + y; seg = yy < p[1, 1]; t1 = np.clip((yy - p[0, 1]) / (p[1, 1] - p[0, 1]), 0, 1); t2 = np.clip((yy - p[1, 1]) / (p[2, 1] - p[1, 1]), 0, 1); c = p[0] + (p[1] - p[0]) * t1[:, None] + (p[2] - p[1]) * t2[:, None]; R = o['r'][0] + (o['r'][1] - o['r'][0]) * t1 + (o['r'][2] - o['r'][1]) * t2; e = r.uniform(.16, .34) * (1.8 if mae else 1); a = a0 + y * r.uniform(-.05, .05) + .25 * np.sin(y * .13 + a0); C = np.stack([c[:, 0] + np.cos(a) * (R + e * .3), yy, c[:, 2] + np.sin(a) * (R + e * .3)], 1); torno(M, C, np.full(len(y), e), 8, 1, 3., lambda T, S, R_: .15 * R_ * np.cos(2 * T + S * .8), cor=lambda T, S: np.stack([.75 + 0 * S, .5 * ss(.2, 1, np.cos(T)), .3 + 0 * S, .5 + 0 * S], -1).reshape(-1, 4), cima=(1, 0, 0))
        for j in range(r.integers(1, 4)):   # penduradas, bem acima do voo baixo
            a = r.uniform(0, TAU); d = o['r'][1] + r.uniform(2, 8); x, z = p[1, 0] + np.cos(a) * d, p[1, 2] + np.sin(a) * d; h0 = alt([x], [z])[0] + r.uniform(20, 42); y = h0 + 90 * np.linspace(0, 1, 110) ** 2.1; k = np.exp(-(y - h0) / 5); C = np.stack([x + np.sin(y * .10 + a) * 1.0 + np.sin((y - h0) * .9) * k * 1.6, y + k * 1.5 * np.cos((y - h0) * .9), z + np.cos(y * .08) * 1.0 + np.cos((y - h0) * .9) * k * 1.2], 1); anda = np.concatenate([[0], np.cumsum(np.linalg.norm(np.diff(C, axis=0), axis=1))]); fina = .05 + .95 * ss(0, 1, np.sqrt(np.minimum(anda / 3.2, 1))); torno(M, C, (.18 + .06 * np.sin(y * .7) ** 2) * fina, 7, 1, 3., cor=(.8, .35, .3, .5), cima=(1, 0, 0))
        G[f'cipo_{o["id"]}'] = [M.fecha()]
    grava('cipos', G)


def teias():
    """[centro, lado, cima, tamanho] entre tronco e raiz."""
    L = []
    for o in OBS:
        if o['t'] != TRONCO or r.random() > .42 or o['id'] == 0: continue
        a = r.uniform(0, TAU); y = r.uniform(7, 15); e = r.uniform(3.2, 5.5); b = np.array(o['pts'][0]); d = np.array([np.cos(a), 0, np.sin(a)]); R = o['r'][0] + (o['r'][1] - o['r'][0]) * min(1, (y + 4) / 26); c = b + d * (R + e * .86) + [0, y + 4, 0]; L.append([*c, *d, *nrm(np.array([r.normal(0, .15), 1, r.normal(0, .15)])), e])
    return np.array(L)


if __name__ == '__main__':
    semeia(); cipos(); ex = {'teias': teias(), 'furos': np.array([[*f, *t['eixo'], t['R']] for t in json.load(open(f'{CON}/toras.json')) for f in t['furos']])}; ind = {}
    for k, v in MM.items():
        B = np.concatenate(v); B = B[r.permutation(len(B))]; p = B[:, [3, 7, 11]]; T = 1000 if k in ('tronco_longe', 'copa') else 40; s = np.floor((p[:, 0] + 280) / T).astype(int) * 100 + np.floor((p[:, 2] + 280) / T).astype(int); q = np.argsort(s, kind='stable'); B = B[q]; s = s[q]; ini_ = np.flatnonzero(np.r_[True, np.diff(s) != 0]); fim = np.r_[ini_[1:], len(s)]; ex['mm_' + k] = B; ex['se_' + k] = np.array([[a, b, *(B[a:b][:, [3, 7, 11]].min(0)), *(B[a:b][:, [3, 7, 11]].max(0)), np.linalg.norm(B[a:b][:, [1, 5, 9]], axis=1).max(), np.linalg.norm(B[a:b][:, [2, 6, 10]], axis=1).max()] for a, b in zip(ini_, fim)]); ind[k] = (len(B), len(ini_))
    print(ind); grava('semeadura', {}, ex)
