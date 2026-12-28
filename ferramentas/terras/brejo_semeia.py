"""Splat do Brejo (R musgo, G lodo, B oclusão, A = lentilha-d'água na água / folhiço na terra) e a semeadura de tudo que é miúdo, em setores de 40."""
import pickle
from scipy.ndimage import gaussian_filter
from bc_base import *
mapa = abre('brejo'); OBS = mapa['obs']; FL = np.array(mapa['flores']); INI = np.array(mapa['inicio']); ARE = np.array(mapa['arena']); RAIO = mapa['raio']; W = Semeia(606); r = W.r; U = r.uniform
gx, gz = grade_mundo(); T = mata_geo.ALT; N = 1088; P = np.stack([gx.ravel(), T.ravel(), gz.ravel()], 1).astype(f4); D = dist_mapa([o for o in OBS if o['t'] != TALO]); Da = dist_mapa(OBS, y=0.)
nz = lambda f, o, s=0.: ruido3(P * f + s, o).reshape(N, N); n1 = nz(.045, 4, 7); n2 = nz(.30, 3, 3); n3 = nz(.09, 3, 77); n4 = nz(.02, 3, 31); CL = np.min([np.hypot(gx - f[0], gz - f[1]) for f in FL], 0); IN = np.hypot(gx - INI[0], gz - INI[1]); AR = np.hypot(gx - ARE[0], gz - ARE[1]); raio = np.hypot(gx, gz)
agua = T < 0; beira = np.abs(T)
musgo = ss(-.10, .30, n1 + n2 * .28 + .5 * ss(7, .5, D) + .25 * ss(1.0, 3.5, T) - .5 * ss(1.3, .2, T)); lodo = ss(.35, .65, ss(1.9, .4, T + n2 * .7) + .5 * ss(.35, .7, n3)) * (1 - musgo * .7); oc = np.clip(.35 + .65 * ss(-.3, 4.5, np.where(agua, Da, D)), 0, 1)
# lentilha: encosta na margem, enrosca nas raízes, foge das clareiras e da arena
lent = ss(.10, .55, n3 * .7 + n2 * .22 + .62 * ss(-3.4, -.3, T) + .38 * ss(5, .5, Da) + .35 * n4 - .30) * (1 - .92 * ss(44, 36, AR)) * (1 - .8 * ss(22, 14, CL)); folh = ss(-.2, .4, n1 * -1 + n2 * .4) * (1 - lodo * .7); A = np.where(agua, lent, folh)
Image.fromarray((np.clip(np.dstack([musgo, lodo, oc, A]), 0, 1) * 255).astype(np.uint8)).save(f'{TEX}/brejo_splat.png')
em = lambda M, p: alt(p[:, 0], p[:, 2], M)


def chao(n, ok, y=None, raio_=RAIO + 26):
    a = U(0, TAU, n); q = np.sqrt(r.random(n)) * raio_; x, z = np.cos(a) * q, np.sin(a) * q; p = np.stack([x, alt(x, z) if y is None else 0 * x + y, z], 1); f = ok(p); return p[r.random(n) < f]
def normal(p): e = .7; return nrm(np.stack([alt(p[:, 0] - e, p[:, 2]) - alt(p[:, 0] + e, p[:, 2]), 0 * p[:, 0] + 2 * e, alt(p[:, 0], p[:, 2] - e) - alt(p[:, 0], p[:, 2] + e)], 1))
G_ = lambda M: (lambda p: em(M, p)); mu, lo, dd, da, cl, ini, ar, h, q1, q3, le = map(G_, (musgo, lodo, D, Da, CL, IN, AR, T, n1, n3, lent)); up0 = lambda p, k=.6: nrm(normal(p) * k + [0, 1 - k, 0]); poe = W.poe


def espalha_discos(n, raios, ok, folga=.80, y=.0):
    """Discos que não se atropelam (vitórias-régias)."""
    ps = []; X = np.zeros((0, 2)); Rr = np.zeros(0)
    for _ in range(n):
        a = U(0, TAU); q = np.sqrt(r.random()) * RAIO; p = np.array([[np.cos(a) * q, y, np.sin(a) * q]]); e = raios(p); f = ok(p, e)[0]
        if r.random() > f or (len(X) and (np.hypot(*(X - p[0, [0, 2]]).T) < (Rr + e) * folga + .1).any()): continue
        X = np.vstack([X, p[0, [0, 2]]]); Rr = np.append(Rr, e)
    return np.stack([X[:, 0], 0 * Rr + y, X[:, 1]], 1), Rr


def semeia():
    # vitórias-régias: anel das flores, borda da arena, enseadas
    enseada = lambda p: ss(-.15, .35, em(n4, p) + .3 * em(n3, p)); 
    p, e = espalha_discos(9000, lambda p: float(U(2.4, 8.5) if r.random() < .5 else U(1.6, 4.0)), lambda p, e: (h(p) < -.7) * (da(p) > e * .92 + .3) * ss(36 + e, 40 + e, ar(p)) * np.maximum.reduce([.9 * ss(30, 20, cl(p)) * ss(3.2 + e, 4.5 + e, cl(p)), .75 * ss(66, 50, ar(p)), .55 * enseada(p)]))
    k = r.integers(0, 3, len(p)); [poe(f'vitoria{i}', p[k == i] + [0, .02, 0], [0, 1., 0], e[k == i]) for i in range(3)]; V = p[:, [0, 2]]; Ve = e; livre = lambda p, f=1.: (np.sqrt(((p[:, None, [0, 2]] - V[None]) ** 2).sum(-1)) - Ve[None]).min(1) > f if len(p) else np.zeros(0, bool)
    p = chao(2600, lambda p: (h(p) < -.35) * ss(1.2, 2.2, da(p)) * ss(38, 44, ar(p)) * np.maximum(ss(-.2, .3, em(n4, p) * -1 + .4 * em(n3, p)) * .5, .8 * ss(30, 18, cl(p)) * ss(5, 8, cl(p))), .015); p = p[livre(p, 1.2)]; k = r.random(len(p)) < .5; e = U(1.6, 3.8, len(p)); [poe(f'folhinhas{i}', p[k == i], [0, 1., 0], e[k == i]) for i in (0, 1)]; F = p
    # ninfeias no meio das folhas
    q = F[r.random(len(F)) < .75]; q = q + np.stack([r.normal(0, .8, len(q)), 0 * q[:, 0] + .10, r.normal(0, .8, len(q))], 1); q = q[livre(q, .9)]; a = U(0, TAU, len(V) * 2); vv = np.repeat(V, 2, 0) + np.stack([np.cos(a), np.sin(a)], 1) * (np.repeat(Ve, 2) + U(.7, 1.6, len(a)))[:, None]; vv = np.stack([vv[:, 0], 0 * a + .1, vv[:, 1]], 1); vv = vv[(da(vv) > 1.2) & livre(vv, .5) & (h(vv) < -.4) & (r.random(len(vv)) < .6)]; q = np.vstack([q, vv]); poe('ninfeia', q, nrm(r.normal(0, .12, (len(q), 3)) * [1, 0, 1] + [0, 1, 0]), U(.9, 2.1, len(q)))
    b = np.vstack([q[r.random(len(q)) < .35], chao(500, lambda p: (h(p) < -.4) * ss(24, 6, cl(p)) * (cl(p) > 2), .0)]); b = b * [1, 0, 1] + [0, .03, 0]; poe('boia', b + np.stack([r.normal(0, 1.5, len(b)), 0 * b[:, 0], r.normal(0, 1.5, len(b))], 1), [0, 1., 0], U(1.4, 3.0, len(b)))
    # folhas secas: boiando e no folhiço das ilhas
    p = chao(5200, lambda p: (h(p) < -.2) * (da(p) > .6) * (.08 + .5 * le(p) + .5 * ss(9, 1, da(p))) * ss(20, 40, ar(p)), .045); p = p[livre(p, .6)]; n = len(p); L = 1.6 + 3.4 * r.random(n) ** 1.8; c = np.stack([r.integers(0, 8, n) + r.random(n) * .9, r.normal(.50, .10, n).clip(.2, .8), r.normal(.52, .10, n).clip(.2, .8), r.random(n)], 1); poe('seca', p, nrm(r.normal(0, .04, (n, 3)) + [0, 1, 0]), np.stack([L * U(.4, .56, n), L * .5, L], 1), c)
    p = chao(9000, lambda p: (h(p) > .25) * ss(-1.5, 1., dd(p)) * (.30 + .7 * em(folh, p)) * (.4 + .6 * (1 - mu(p)))); n = len(p); L = 2.4 + 4.6 * r.random(n) ** 1.8; c = np.stack([r.integers(0, 8, n) + r.random(n) * .9, r.normal(.5, .2, n).clip(0, 1), r.normal(.56, .22, n).clip(0, 1), r.random(n)], 1); p[:, 1] += .08 + L * .03 * r.random(n); poe('seca', p, nrm(normal(p) + r.normal(0, .18, (n, 3)) * [1, .2, 1]), np.stack([L * U(.4, .56, n), L, L], 1), c)
    for k in (0, 1): p = chao(1100, lambda p: (h(p) > -.1) * ss(.5, 2.5, dd(p)) * .8); p[:, 1] += .12; poe(f'graveto{k}', p, nrm(normal(p) + r.normal(0, .1, (len(p), 3))), 3. + 9 * r.random(len(p)) ** 2)
    p = chao(4500, lambda p: (h(p) > .1) * ss(0, 1.5, dd(p)) * .5); poe('ciscos', p, normal(p), U(.8, 2.2, len(p)))
    # beira: taboas, capim, pneumatóforos, aguapés
    moita = lambda p: ss(-.05, .35, q3(p) + .35 * q1(p)); lv = lambda p: ss(27, 32, cl(p)) * ss(12, 17, ini(p)) * ss(46, 52, ar(p))
    p = chao(9000, lambda p: ss(-1.9, -.9, h(p)) * ss(1.3, .5, h(p)) * ss(.8, 1.8, da(p)) * moita(p) * np.maximum(lv(p), .0)); k = r.random(len(p)) < .5; e = U(9, 25, len(p)) * (.8 + .4 * ss(-.2, .5, q1(p))); p[:, 1] = np.maximum(p[:, 1], -.6); [poe(f'taboinha{i}', p[k == i], nrm(r.normal(0, .05, (int((k == i).sum()), 3)) + [0, 1, 0]), e[k == i]) for i in (0, 1)]
    p = chao(9000, lambda p: ss(-.5, .1, h(p)) * ss(3.4, 1.2, h(p)) * ss(.4, 1.4, dd(p)) * ss(-.25, .3, em(n2, p) + q1(p)) * ss(9, 15, ini(p)) * .8); k = r.random(len(p)) < .5; e = U(1.8, 6.0, len(p)); [poe(f'capim{i}', p[k == i], up0(p[k == i], .3), e[k == i]) for i in (0, 1)]
    p = chao(7000, lambda p: ss(-.9, -.2, h(p)) * ss(2.0, .7, h(p)) * (.25 + .75 * ss(16, 3, dd(p))) * ss(.2, .8, dd(p)) * .8); poe('pneuma', p, up0(p, .2), np.stack([U(1.5, 3, len(p)), U(1.2, 3.8, len(p)), U(1.5, 3, len(p))], 1))
    p = chao(9000, lambda p: ss(-2.6, -.7, h(p)) * (h(p) < -.12) * ss(.7, 1.5, da(p)) * ss(-.05, .35, em(n3, p) * -1 + .5 * em(n4, p)) * ss(42, 50, ar(p)) * ss(24, 30, cl(p)), .0); p = p[livre(p, .8)]; k = r.random(len(p)) < .72; e = U(1.6, 3.8, len(p)); poe('aguape0', p[k], nrm(r.normal(0, .06, (int(k.sum()), 3)) + [0, 1, 0]), e[k]); poe('aguape1', p[~k], [0, 1., 0], e[~k])
    p = chao(900, lambda p: ss(-.8, .2, h(p)) * ss(3.5, 1.5, h(p)) * ss(1.2, 3, dd(p)) * lv(p) * .55); p[:, 1] = np.maximum(p[:, 1], -.8); poe('muda', p, nrm(r.normal(0, .1, (len(p), 3)) + [0, 1, 0]), U(3, 8.5, len(p)))
    # ilhas: musgo, samambaias, ervas
    terra = lambda p: h(p) > .45
    p = chao(42000, lambda p: terra(p) * ss(.35, .9, mu(p)) * ss(-1.2, 0, dd(p))); n = len(p); k = r.random(n) < .5; e = np.stack([U(.85, 1.25, n), U(.75, 1.35, n), U(.85, 1.25, n)], 1); [poe(f'tufo{i}', p[k == i], up0(p[k == i], .8), e[k == i]) for i in (0, 1)]
    p = chao(6000, lambda p: terra(p) * ss(.55, .95, mu(p)) * ss(-1, .5, dd(p))); poe('capsulas', p, up0(p), U(1.1, 2.4, len(p)))
    p = chao(2900, lambda p: ss(.7, 1.6, h(p)) * lv(p) * ss(1.6, 4, dd(p)) * ss(-.3, .4, q1(p)) * .55); n = len(p); k = r.integers(0, 2, n); e = 5 + 11 * r.random(n) ** 1.5; [poe(f'samambaia{i}', p[k == i], up0(p[k == i], .4), e[k == i]) for i in (0, 1)]
    p = chao(700, lambda p: ss(.6, 1.4, h(p)) * lv(p) * ss(1.5, 3, dd(p)) * ss(-.1, .5, q1(p))); poe('baculo', p, up0(p, .3), U(3, 7.5, len(p)))
    p = chao(3200, lambda p: terra(p) * lv(p) * ss(.6, 2, dd(p)) * ss(.0, .5, q3(p) + .4 * mu(p) - .2)); poe('trevos', p, up0(p), U(1.8, 4.6, len(p))); p = chao(1300, lambda p: terra(p) * lv(p) * ss(1, 3, dd(p)) * .7); poe('erva', p, up0(p), U(2.5, 8, len(p)))
    p = chao(2000, lambda p: terra(p) * ss(-.2, 1, dd(p)) * ss(7, .5, dd(p)) * .55); poe('cogumelinhos', p, up0(p), .7 + 2.0 * r.random(len(p)) ** 2)
    # em cima dos mangues, toras e pedras
    G, apoio = pickle.load(open(f'{CON}/brejo_formas.pkl', 'rb'))
    for nome, sup in G.items():
        d = sup[0]; tp, id_ = nome.split('_'); V3, A3, N3, P3, C3 = superficie(d); y = P3[:, 1]; dh = y - np.maximum(alt(P3[:, 0], P3[:, 2]), 0.); dentro = d['UV2'][d['I']][:, :, 1].mean(1) if 'UV2' in d else 0 * A3; furo = d['UV2'][d['I']][:, :, 0].mean(1) if 'UV2' in d else 9 + 0 * A3; g = lambda w, dens, teto=10 ** 9: pega(r, V3, A3, N3, w, dens, teto)
        p, m, i = g(ss(.45, .9, C3[:, 1]) * ss(.02, .45, N3[:, 1] + .15) * (dh < 34) * (dh > .5) * (dentro < .5) * (furo > .8), .26, 2000); n = len(p); k = r.random(n) < .5; e = np.stack([U(.8, 1.2, n), U(.45, .95, n), U(.8, 1.2, n)], 1); u = nrm(m * .8 + [0, .35, 0]); [poe(f'tufo{j}', p[k == j] - m[k == j] * .05, u[k == j], e[k == j]) for j in (0, 1)]
        if tp == 'pedra': continue
        # barba-de-velho: curta sob as raízes, comprida nos galhos altos
        p, m, i = g(ss(-.25, -.75, N3[:, 1]) * (dh > 3.0) * (dh < 40) * (dentro < .5), .16, 150); k = r.random(len(p)) < .6; e = np.clip(dh[i] * U(.25, .75, len(p)), 1.2, 9.); [poe(f'veu{j}', p[k == j] + m[k == j] * .05, [0, 1., 0], np.stack([U(2.2, 4.6, int((k == j).sum())), e[k == j], U(2.2, 4.6, int((k == j).sum()))], 1)) for j in (0, 1)]
        p, m, i = g(ss(.2, -.6, N3[:, 1]) * (dh > 2) * (dh < 30) * (dentro < .5), .06, 80); poe('barba', p + m * .05, [0, 1., 0], np.stack([U(1, 2, len(p)), U(.8, 2.6, len(p)), U(1, 2, len(p))], 1))
        p, m, i = g(ss(.25, .8, N3[:, 1]) * (dh > 2.2) * (dh < 34) * (dentro < .5) * (furo > 1.5), .008, 16); poe('samambaia1', p, nrm(m * .4 + [0, .7, 0]), U(2.2, 5., len(p)))
        p, m, i = g((np.abs(N3[:, 1]) < .6) * (dh > 5) * (dh < 40) * (dentro < .5), .0030, 9); k = np.arange(len(p)) % 2; [poe(f'bromelia{j}', p[k == j], nrm(m[k == j] * .55 + [0, .8, 0]), U(3.2, 6.8, int((k == j).sum()))) for j in (0, 1)]
        p, m, i = g((np.abs(N3[:, 1]) < .7) * (dh > 3.5) * (dh < 30) * (dentro < .5), .0016, 5); poe(f'orquidea{r.integers(0, 2)}', p, nrm(m * .7 + [0, .7, 0]), U(3.2, 6., len(p)))
        p, m, i = g((np.abs(N3[:, 1]) < .5) * (dh > 3) * (dh < 36) * (dentro < .5) * (furo > 2.5), .0014, 7)
        for a, b in zip(p, m):
            k = r.integers(0, 3); lat = nrm(np.cross(b, [0, 1, 0]))
            for j in range(r.integers(3, 6)): q = a + lat * r.normal(0, .8) + np.array([0, (j - 2) * U(.7, 1.2), 0]); z = np.argmin(((P3 - q) ** 2).sum(1)); e = U(.6, 1.1); f = N3[z] * [1, 0, 1]; poe(f'orelha{k}', P3[z] - f * .15, [0, 1., 0], np.array([[e * 1.35, e, e]]), frente=f[None])
        if tp == 'tora': p, m, i = g((dentro > .5) * (dh > .4) * (furo > .8) * (np.abs(N3[:, 1]) < .95), .05, 80); poe('cogumelinhos', p, nrm(m * .75 + [0, .3, 0]), .7 + 1.3 * r.random(len(p)) ** 2)
        if tp == 'mangue':
            po = apoio[int(id_)]; n = min(46, len(po) * 2); q = po[r.integers(0, len(po), n)]; k = r.random(n) < .5; e = U(7, 24, n); [poe(f'veu{j}', q[k == j, :3] - np.stack([0 * q[k == j, 3], q[k == j, 3] * .7, 0 * q[k == j, 3]], 1), [0, 1., 0], np.stack([U(4.5, 9, int((k == j).sum())), e[k == j], U(4.5, 9, int((k == j).sum()))], 1)) for j in (0, 1)]
            q = po[r.integers(0, len(po), 26), :3] + r.normal(0, 2.2, (26, 3)) + [0, 4, 0]; poe('copa', q, nrm(r.normal(0, .25, (26, 3)) + [0, 1, 0]), U(13, 27, 26))
    # horizonte: paredão de mangue na névoa
    n = 210; a = np.arange(n) * 2.399963; q = RAIO + 14 + 64 * r.random(n) ** .8; p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]) - 5; e = U(2.4, 6.5, n); H = U(48, 98, n); inc = nrm(r.normal(0, .06, (n, 3)) * [1, 0, 1] + [0, 1, 0]); poe('tronco_longe', p, inc, np.stack([e, H, e], 1))
    t = np.repeat(p + inc * H[:, None], 4, 0) + r.normal(0, 1, (n * 4, 3)) * [9, 7, 9]; poe('copa', t, nrm(r.normal(0, .25, (n * 4, 3)) + [0, 1, 0]), U(20, 40, n * 4))   # cabeças: ninguém vê toco cortado contra o céu
    for o in OBS:
        if o['t'] == TRONCO: b_, c_ = np.array(o['pts'][1]), np.array(o['pts'][2]); k = U(.45, 1.02, 13); t = b_ + (c_ - b_) * k[:, None] + r.normal(0, 1, (13, 3)) * [7, 3, 7] * (1.25 - k)[:, None] * 1.4; poe('copa', t, nrm(r.normal(0, .25, (13, 3)) + [0, 1, 0]), U(20, 36, 13))
    n = 260; a = U(0, TAU, n); q = RAIO + 5 + 60 * r.random(n); p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1); y = alt(p[:, 0], p[:, 2]); p[:, 1] = y + U(6, 58, n); poe('copa', p, nrm(r.normal(0, .3, (n, 3)) + [0, 1, 0]), U(20, 46, n))
    n = 150; a = U(0, TAU, n); q = RAIO - 4 + 40 * r.random(n); p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]) - 1; poe('samambaia0', p, [0, 1., 0], U(12, 26, n)); n = 130; a = U(0, TAU, n); q = RAIO + 2 + 40 * r.random(n); p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]) + U(30, 70, n); poe('veu0', p, [0, 1., 0], np.stack([U(10, 18, n), U(18, 38, n), U(10, 18, n)], 1))


if __name__ == '__main__':
    semeia(); toras = [[*(f)] for f in []]; ex = W.fecha(('tronco_longe', 'copa'))
    # fogos-fátuos: longe das rotas, rente à água
    q = chao(3000, lambda p: (h(p) < -.5) * (da(p) > 4) * (cl(p) > 34) * (ar(p) > 54) * (ini(p) > 30), 0.); s = []
    for p in q:
        if all(np.hypot(p[0] - b[0], p[2] - b[2]) > 34 for b in s): s.append(p)
    ex['fatuos'] = np.array([[p[0], U(1.6, 4.2), p[2], U(.7, 1.3)] for p in s[:14]]); print('fátuos', len(s)); grava('brejo_semeadura', {}, ex)
