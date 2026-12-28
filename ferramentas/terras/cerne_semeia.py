"""Splat do Cerne (R resina preta, G serragem dourada, B oclusão do chão, A micélio) e a semeadura: lascas, orelhas, âmbar, casinhas, escadas, lanterninhas, cascas, piche, raízes finas e o jardim que vive onde o luar toca."""
from cerne_lugar import *
import pickle
N = 544; S = Semeia(5055); r = S.r; U = r.uniform; e_ = np.arange(N) - 271.75; gx, gz = np.meshgrid(e_, e_); H = alt(gx, gz).astype(f4); H.tofile(f'{CON}/relevo.f32'); P = np.stack([gx.ravel(), H.ravel(), gz.ravel()], 1).astype(f4); D = np.full(N * N, 40., f4)
for o in OBS:
    p = np.array(o['pts']); m = max(o['r']) + 13; w = ((gx > p[:, 0].min() - m) & (gx < p[:, 0].max() + m) & (gz > p[:, 2].min() - m) & (gz < p[:, 2].max() + m)).ravel(); a = np.array(o['pts'][:-1], f4); b = np.array(o['pts'][1:], f4); D[w] = np.minimum(D[w], dist_seg(P[w], a, b, np.array(o['r'][:-1], f4), np.array(o['r'][1:], f4), np.zeros(len(a), np.int32), -1)[0])
D = D.reshape(N, N); ru = lambda f, s, o=4: ruido3((P * f + s).astype(f4), o).reshape(N, N); n1, n2, n3 = ru(.035, 7), ru(.25, 3, 3), ru(.08, 60, 3); CL = np.min([np.hypot(gx - f[0], gz - f[1]) for f in FL], 0); AR = np.hypot(gx - ARE[0], gz - ARE[1]); IN = np.hypot(gx - INI[0], gz - INI[1]); RR = np.hypot(gx, gz); LU = np.max([ss(f['raio'] * 2.1, f['raio'] * .5, np.hypot(gx - f['alvo'][0], (gz - f['alvo'][2]) / 1.25)) for f in FEIXES], 0)
GA = np.full((N, N), 60.)
for o in TORAS: p = np.array(o['pts'])[:, [0, 2]]; t = np.linspace(p[0], p[-1], 30); GA = np.minimum(GA, np.min([np.hypot(gx - q[0], gz - q[1]) for q in t], 0))
res = ss(.06, .42, ru(.055, 210) + n2 * .16 + .30 * ss(6, .5, D) - .45 * LU - .30 * ss(30, 20, AR) - .20) * ss(46, 60, AR); ser = np.clip(ss(.16, .80, -n1 + n2 * .30 + .55 * ss(20, 7, GA) + .25 * ss(3.5, .5, D) - .10) * (1 - res * .7) * (1 - .6 * ss(48, 38, AR)), 0, 1); mic = np.clip(ss(.05, .55, n3 + .35 * ss(6, .5, D) + .5 * ss(105, 135, RR) - .15) * ss(30, 48, AR) * (1 - res * .5), 0, 1); aoc = .38 + .62 * ss(-.3, 4.5, D)
Image.fromarray((np.clip(np.dstack([res, ser, aoc, .1 + .9 * mic]), 0, 1) * 255).astype(np.uint8)).save(f'{TEX}/cerne_splat.png', optimize=True)
em = lambda M, p: map_coordinates(M, [p[:, 2] + 271.75, p[:, 0] + 271.75], order=1, mode='nearest')
def lugar(n, ok, raio=137.):
    a = U(0, TAU, n); q = np.sqrt(r.random(n)) * raio; x, z = np.cos(a) * q, np.sin(a) * q; p = np.stack([x, alt(x, z), z], 1); return p[r.random(n) < ok(p)]
cm = lambda n, y=None: np.stack([r.random(n), r.random(n) if y is None else np.broadcast_to(y, n), r.random(n), r.random(n)], 1); livre = lambda p: ss(20, 28, em(CL, p)) * ss(45, 51, em(AR, p)) * ss(12, 18, em(IN, p))
# obstáculos em moldes
for o in OBS:
    p = np.array(o['pts']); a = p[-1] - p[0]; h = np.linalg.norm(a)
    if o['t'] == PONTA: S.poe(f'lasca{o["id"] % 3}', p[:1], a[None], np.array([[o['r'][0], h, o['r'][0]]]))
    if o['t'] == PEDRA: S.poe(f'ambar{o["id"] % 3}', (p[:1] + p[1:]) / 2, [0, 1, 0], np.array([o['r'][0]]), np.array([[r.random(), (o['id'] % 5) / 5 + .1, r.random(), r.random()]]))
    if o['t'] == COGUMELO: S.poe(f'orelhao{o["id"] % 3}', np.array([o['c']]), [0, 1, 0], np.array([[o['rx'], o['ry'], o['rx']]]), frente=nrm((p[1] - p[0]) * [1, 0, 1]))
    if o['t'] == COGUMELO:   # filhotes em escadinha embaixo da grande, na mesma fibra
        d = nrm((p[1] - p[0]) * [1, 0, 1]); m = 5; a = np.arctan2(d[2], d[0]) + r.normal(0, .5, m); pe = p[0] + (np.array(o['c']) - p[0]) * (1 - .62 * o['rx'] / np.linalg.norm(np.array(o['c']) - p[0])); rf = np.linalg.norm(pe - p[0]); q = np.stack([p[0][0] + np.cos(a) * rf * .97, p[0][1] + U(-7, 5, m), p[0][2] + np.sin(a) * rf * .97], 1); e = o['rx'] * U(.16, .36, m); S.poe(f'orelha{o["id"] % 3}', q, [0, 1, 0], e, frente=np.stack([np.cos(a), 0 * a, np.sin(a)], 1))
# casinhas, escadas de lascas, soleiras
for c in CASAS:
    p, n = np.array(c['p']), np.array(c['n']); u = nrm(np.array([0, 1., 0]) - n * n[1]); S.poe(f'casa{c["v"]}', p[None] + n * (.10 if c['em'] == 'parede' else .02), u[None], np.array([c['e']]), np.array([[r.random(), c['vila'] / 3 + .1, r.random(), r.random()]]), frente=n)
def degraus(pts, ns, larg):
    pts = np.array(pts); ns = np.array(ns); m = len(pts); up = np.tile([0, 1., 0], (m, 1)) + r.normal(0, .07, (m, 3)); fr = nrm(ns * [1, 0, 1] + r.normal(0, .10, (m, 3)) + [0, .10, 0]); k = r.integers(0, 2, m)
    for v in (0, 1): S.poe(f'degrau{v}', pts[k == v], up[k == v], larg * U(.8, 1.25, (k == v).sum()), frente=fr[k == v])
for i, c in enumerate(CASAS):
    p, n = np.array(c['p']), np.array(c['n'])
    if c['em'] == 'parede':   # escada: do chão, ou da casa vizinha mais baixa, até a soleira
        viz = [q for q in CASAS if q['em'] == 'parede' and q['vila'] == c['vila'] and q['p'][1] < p[1] - 3 and np.linalg.norm(np.array(q['p']) - p) < 24]; az1 = np.arctan2(p[2], p[0]); y1 = p[1] - c['e'] * 1.35
        if viz: q = min(viz, key=lambda q: np.linalg.norm(np.array(q['p']) - p)); az0 = np.arctan2(q['p'][2], q['p'][0]) + .010 * np.sign(az1 - np.arctan2(q['p'][2], q['p'][0])); y0 = q['p'][1] + q['e'] * 1.6
        elif y1 < 16: az0 = az1 + r.choice([-1, 1]) * U(.03, .07); y0 = chao(np.cos(az0) * 133, np.sin(az0) * 133) + 1.
        else: continue
        m = int(np.hypot((az1 - az0) * 145, y1 - y0) / .85) + 1; t = np.linspace(0, 1, m); t = t[r.random(m) > .10]; az = az0 + (az1 - az0) * t + .004 * np.sin(t * 9); y = y0 + (y1 - y0) * t; Q = parede(az, y); degraus(Q, [normal_parede(q) for q in Q], .95)
for o in FIBRAS:   # escadas em caracol nas fibras que têm casa
    cs = [c for c in CASAS if c['em'] == o['id']]
    if not cs: continue
    C, Rr, s = curva(o['pts'], o['r'], .5); ymax = max(c['p'][1] for c in cs) + 2; y = np.arange(chao(*C[4][[0, 2]]) + 1.2, ymax, .42); y = y[r.random(len(y)) > .08]; a = r.uniform(0, 7) + np.cumsum(np.full(len(y), .20)); cc = np.stack([np.interp(y, C[:, 1], C[:, k]) for k in range(3)], 1); R_ = np.interp(y, C[:, 1], Rr); d = np.stack([np.cos(a), 0 * a, np.sin(a)], 1); Q = cc + d * R_[:, None]; ok = np.array([min(np.linalg.norm(q - np.array(c['p'])) - c['e'] * 1.3 for c in cs) > 0 for q in Q]); degraus(Q[ok], d[ok], 1.0)
# lanterninhas: nos varais, debaixo das costelas, das orelhas e das galerias
pe = np.array(json.load(open(f'{CON}/pendentes.json'))); S.poe('pendente2', pe[:, :3], [0, 1, 0], pe[:, 3])
pp = []
for o in COSTELAS:
    C, Rr, s = curva(o['pts'], o['r'], .5); m = C[int(len(C) * .5)]; vila = np.hypot(*(FL - m[[0, 2]]).T).min() < 66
    for k in r.choice(np.arange(int(len(C) * .15), int(len(C) * .78)), 9 if vila else 2, replace=False): pp.append([*(C[k] - [0, Rr[k] * .96, 0] + r.normal(0, .3, 3) * [1, 0, 1]), U(.8, 1.5)])
for o in OBS:
    if o['t'] == COGUMELO and r.random() < .75: c = np.array(o['c']); [pp.append([c[0] + np.cos(a) * o['rx'] * .7, c[1] - o['ry'] * .30, c[2] + np.sin(a) * o['rx'] * .7, U(.7, 1.3)]) for a in U(0, TAU, r.integers(1, 4))]
pp = np.array(pp); k = r.integers(0, 2, len(pp)); [S.poe(f'pendente{v}', pp[k == v][:, :3], [0, 1, 0], pp[k == v][:, 3]) for v in (0, 1)]
# cascas vazias: perto das vilas e dos lampiões, olhando para a luz que se foi
for f in FL:
    m = 9; a = U(0, TAU, m); q = U(6.5, 25, m); p = np.stack([f[0] + np.cos(a) * q, 0 * a, f[1] + np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]) - .06; ok = em(D, p) > 1.; p = p[ok]; fr = nrm(np.stack([p[:, 0] - f[0], 0 * p[:, 0], p[:, 2] - f[1]], 1) + r.normal(0, .5, (len(p), 3))); k = r.integers(0, 2, len(p)); [S.poe(f'casca{v}', p[k == v], normal(p[k == v]) + r.normal(0, .10, ((k == v).sum(), 3)), U(.95, 1.45, (k == v).sum()), frente=fr[k == v]) for v in (0, 1)]
# piche: teias entre fibras, costelas e parede; pingos
A = []; [A.extend([(c, rr, o['id']) for c, rr in zip(*curva(o['pts'], o['r'], 3.)[:2])]) for o in FIBRAS + COSTELAS]; AP = np.array([a[0] for a in A]); AR_ = np.array([a[1] for a in A]); AI = np.array([a[2] for a in A]); n = 0
for _ in range(9000):
    if n >= 46: break
    i, j = r.integers(0, len(A), 2); a, b = AP[i], AP[j]; d = np.linalg.norm(a - b)
    if AI[i] == AI[j] or not 9 < d < 34 or max(a[1], b[1]) > 62 or abs(a[1] - b[1]) > d * .75: continue
    v = (b - a) / d; p0, p1 = a + v * AR_[i] * .8, b - v * AR_[j] * .8; m = (p0 + p1) / 2; L = np.linalg.norm(p1 - p0)
    if L < 6 or m[1] - chao(m[0], m[2]) < L * .30 or np.hypot(m[0], m[2]) < 50 or (dist_seg(np.linspace(p0, p1, 9)[1:-1].astype(f4), *SEG, -1)[0] < .4).any(): continue
    up = nrm(np.array([0, 1, 0]) - v * v[1]); S.poe(f'piche{n % 2}', m[None], up[None], np.array([L]), frente=np.cross(v, up)); n += 1
print('teias de piche', n)
for o in COSTELAS:
    C, Rr, s = curva(o['pts'], o['r'], .5); k = r.choice(np.arange(6, int(len(C) * .85)), 7, replace=False); S.poe('pingos0', C[k] - np.stack([0 * k, Rr[k] * .90, 0 * k], 1), [0, 1, 0], np.stack([Rr[k] * .9, U(1.5, 7, 7), Rr[k] * .9], 1))
oc = np.array([[*o['c'], o['rx'], o['ry']] for o in OBS if o['t'] == COGUMELO]); oc = oc[r.random(len(oc)) < .6]; S.poe('pingos1', oc[:, :3] - np.stack([0 * oc[:, 3], oc[:, 4] * .30, 0 * oc[:, 3]], 1), [0, 1, 0], np.stack([oc[:, 3] * 1.3, U(1.2, 5, len(oc)), oc[:, 3] * 1.3], 1))
# raízes finas: descem das costelas, da parede e do alto
for o in COSTELAS:
    C, Rr, s = curva(o['pts'], o['r'], .5); k = r.integers(4, int(len(C) * .82), 13); p = C[k] - np.stack([0 * k, Rr[k] * .85, 0 * k], 1) + r.normal(0, .35, (13, 3)) * [1, 0, 1]; vao = p[:, 1] - alt(p[:, 0], p[:, 2]); S.poe('radicela', p, [0, 1, 0], np.minimum(U(3, 15, 13), vao * .8))
a = U(-np.pi, np.pi, 260); y = U(9, 78, 260); p = parede(a, y); S.poe('radicela', p - np.stack([np.cos(a), 0 * a, np.sin(a)], 1) * .2, [0, 1, 0], U(4, 15, 260))
# chão
p = lugar(420, lambda p: livre(p) * ss(.4, 1.6, em(D, p)) * ss(-.2, .4, em(n1, p)) * .8, 131); m = len(p); h = .5 + 2.6 * r.random(m) ** 2; e = h * U(.12, .22, m) + .04; p[:, 1] -= .1; k = r.integers(0, 3, m); [S.poe(f'lasca{v}', p[k == v], np.stack([r.normal(0, .28, m), 1 + 0 * h, r.normal(0, .28, m)], 1)[k == v], np.stack([e, h, e], 1)[k == v]) for v in range(3)]
p = lugar(6500, lambda p: ss(-.6, .4, em(D, p)) * (.10 + .9 * em(ser, p)) * ss(10, 40, em(AR, p)) * .8); S.poe('ciscos', p, normal(p), U(.6, 1.9, len(p)))
p = lugar(9000, lambda p: ss(-.2, .8, em(D, p)) * ss(.05, .5, em(mic, p) * .8 + .35 * ss(5, .8, em(D, p)) - .15) * ss(47, 54, em(AR, p)) * .42); m = len(p); S.poe('cogumelinhos', p, nrm(normal(p) * .4 + [0, .6, 0]), np.where(r.random(m) < .08, 2.1, 1.) * (.45 + 1.0 * r.random(m) ** 2))
p = lugar(90000, lambda p: em(LU, p) ** 1.2 * ss(-.2, .8, em(D, p)) * ss(20, 30, em(AR, p))); S.poe('capsulas', p, nrm(normal(p) + [0, .5, 0]), U(.6, 1.5, len(p))); print('luar', len(p))
p = lugar(90000, lambda p: em(LU, p) ** 1.2 * ss(-.2, .8, em(D, p)) * ss(20, 30, em(AR, p)) * .9); k = r.random(len(p)) < .5; S.poe('tufo0', p[k], normal(p[k]), U(.7, 1.5, k.sum())); S.poe('tufo1', p[~k], normal(p[~k]), U(.7, 1.5, (~k).sum()))
p = lugar(26000, lambda p: em(LU, p) * ss(.6, 2, em(D, p)) * ss(30, 40, em(AR, p)) * .30); S.poe('samambaia1', p, nrm(normal(p) + [0, .6, 0]), U(1.6, 4.2, len(p)))
p = lugar(26000, lambda p: em(LU, p) * ss(.6, 2, em(D, p)) * ss(24, 34, em(AR, p)) * .35); S.poe('trevos', p, nrm(normal(p) + [0, .6, 0]), U(1.2, 2.6, len(p)))
# orelhinhas e cogumelos subindo pela madeira
for nome, sup in pickle.load(open(f'{CON}/formas.pkl', 'rb')).items():
    if nome.startswith('varal'): continue
    d = sup[0]; I = d['I']; V = d['V'][I]; g = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); Ar = np.linalg.norm(g, axis=1) / 2; Nm = nrm(d['N'][I].mean(1)); Pm = V.mean(1); dh = Pm[:, 1] - alt(Pm[:, 0], Pm[:, 2]); fora = np.linalg.norm(d['UV2'][I].mean(1), axis=1) > 2.6 if not nome.startswith('galeria') else True; lat = ss(.5, .1, np.abs(Nm[:, 1])); par = nome.startswith('parede')
    for q, esp, w, tot, reps in (('orelha', (.6, 2.3), Ar * (dh > 1) * (Pm[:, 1] < 52) * lat * fora, 11, 3 if par else 2), ('cogumelinhos', (.5, 1.3), Ar * (dh > .2) * (Pm[:, 1] < 22) * ss(-.3, .4, Nm[:, 1]) * fora, 18, 1), ('pingos', (.7, 1.8), Ar * (Pm[:, 1] > 8) * (Pm[:, 1] < 60) * lat * d['C'][I].mean(1)[:, 1] * fora, 9, 2)):
        t = w.sum()
        if t < 1: continue
        for _ in range(reps):
            c0 = Pm[r.choice(len(Ar), p=w / t)]; w2 = w * np.exp(-((Pm - c0) ** 2 * [1, .35, 1]).sum(1) / 9); i = r.choice(len(Ar), tot, p=w2 / w2.sum()); b = r.dirichlet([1, 1, 1], tot); p = (V[i] * b[..., None]).sum(1); nn = nrm(Nm[i])
            if q == 'orelha': k = int(r.integers(0, 3)); S.poe(f'orelha{k}', p - nn * .08, [0, 1, 0], U(*esp, tot) * (1.4 if par else 1.), frente=nrm(nn * [1, 0, 1]))
            elif q == 'pingos': S.poe('pingos0', p + nn * .05, [0, 1, 0], np.stack([U(.3, .8, tot), U(1.2, 5, tot), U(.3, .8, tot)], 1))
            else: S.poe(q, p, nrm(nn * .8 + [0, .35, 0]), U(*esp, tot))
json.dump(dict(feixes=FEIXES), open(f'{CON}/feixes.json', 'w')); fx = np.array([[*f['alvo'], f['raio'], *f['boca'], 0.] for f in FEIXES])
if __name__ == '__main__': ex = S.fecha(setor=52.); ex['feixes'] = fx; grava('semeadura', {}, ex)
