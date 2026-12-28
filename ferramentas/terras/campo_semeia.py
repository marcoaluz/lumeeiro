"""Splat do chão do Campo (R relva viva, G terra nua, B oclusão, A trilha) e a semeadura de toda a vegetação em setores de 40."""
import os; os.environ['TERRA'] = 'campo'
from campo_geo import *
from campo_formas import fase, peso
import pickle
FL = np.array(LUGAR['flores'], float); INI = np.array(LUGAR['inicio'], float); ARE = np.array(LUGAR['arena'], float); RA = LUGAR['raio']; N = 544; S = Semeia(2027); r = S.r
e_ = np.arange(N) - 271.75; gx, gz = np.meshgrid(e_, e_); H = alt(gx, gz).astype(f4); H.tofile(f'{CON}/relevo.f32'); P = np.stack([gx.ravel(), H.ravel(), gz.ravel()], 1).astype(f4)
def segs(L):
    A, B, a, b, g = [], [], [], [], []
    for k, o in enumerate(L):
        for i in range(len(o['pts']) - 1): A.append(o['pts'][i]); B.append(o['pts'][i + 1]); a.append(o['r'][i]); b.append(o['r'][i + 1]); g.append(k)
    return np.array(A, f4), np.array(B, f4), np.array(a, f4), np.array(b, f4), np.array(g, np.int32)
Q = segs(OBS); D = np.full(N * N, 40., f4); Dg = D.copy(); Dc = D.copy()
for k, o in enumerate(OBS):
    p = np.array(o['pts']); m = max(o['r']) + 14; w = ((gx > p[:, 0].min() - m) & (gx < p[:, 0].max() + m) & (gz > p[:, 2].min() - m) & (gz < p[:, 2].max() + m)).ravel(); q = Q[4] == k; d, _, _ = dist_seg(P[w], Q[0][q], Q[1][q], Q[2][q], Q[3][q], Q[4][q], -1); D[w] = np.minimum(D[w], d)
    if o['t'] != TALO: Dg[w] = np.minimum(Dg[w], d)
    if o['t'] == TRONCO: Dc[w] = np.minimum(Dc[w], d)
D, Dg, Dc = [x.reshape(N, N) for x in (D, Dg, Dc)]; w1 = ruido3(P * .03, 3).reshape(N, N) * 8; w2 = ruido3(P * .03 + 50, 3).reshape(N, N) * 8; Tr = np.full((N, N), 1e3)
for a, b in ((INI, ARE), (ARE, FL[0]), (ARE, FL[1]), (ARE, FL[2]), (INI, FL[0]), (INI, FL[2]), (FL[0], FL[1]), (FL[1], FL[2])): ab = b - a; t = np.clip(((gx + w1 - a[0]) * ab[0] + (gz + w2 - a[1]) * ab[1]) / ab.dot(ab), 0, 1); Tr = np.minimum(Tr, np.hypot(gx + w1 - a[0] - ab[0] * t, gz + w2 - a[1] - ab[1] * t))
CL = np.min([np.hypot(gx - f[0], gz - f[1]) for f in FL], 0); IN = np.hypot(gx - INI[0], gz - INI[1]); AR = np.hypot(gx - ARE[0], gz - ARE[1]); LON = np.hypot(gx, gz); ru = lambda f, s, o=4: ruido3((P * f + s).astype(f4), o).reshape(N, N); n1 = ru(.035, 7); n2 = ru(.28, 3, 3); n3 = ru(.085, 77, 3); n4 = ru(.055, 140, 3); decl = np.hypot(*np.gradient(H))
trilha = ss(9, 3.5, Tr + n2 * 2) * ss(16, 25, CL) * ss(30, 46, AR); terra = np.clip(ss(.40, .72, n3 + n2 * .3 + .42 * trilha + .20 * ss(.45, .9, decl)) + ss(7, .5, Dc + n2 * 2.5), 0, 1); viva = ss(-.48, .12, n1 + n2 * .22 - .25 * terra - .12 * trilha); oc = np.clip(.45 + .55 * ss(-.3, 3.5, D), 0, 1)
Image.fromarray((np.clip(np.dstack([viva, terra, oc, trilha]), 0, 1) * 255).astype(np.uint8)).save(f'{TEX}/campo_splat.png', optimize=True)
def em(M, p): return map_coordinates(M, [p[:, 2] + 271.75, p[:, 0] + 271.75], order=1, mode='nearest')
F = lambda M: (lambda p: em(M, p)); vi, te, tri, dd, dg, cl, ini, arn, lon, N1, N3, N4 = map(F, (viva, terra, trilha, D, Dg, CL, IN, AR, LON, n1, n3, n4)); U = r.uniform; up0 = lambda p, k=.5: nrm(normal(p) * k + [0, 1 - k, 0])
def chao(n, ok, raio=262, de=0.):
    a = U(0, TAU, n); q = np.sqrt(U((de / raio) ** 2, 1, n)) * raio; x, z = np.cos(a) * q, np.sin(a) * q; p = np.stack([x, alt(x, z), z], 1); return p[r.random(n) < ok(p)]
aberto = lambda p: ss(28, 35, cl(p)) * ss(47, 54, arn(p)) * ss(13, 20, ini(p)); livre = lambda p: aberto(p) * (1 - ss(.02, .35, tri(p)))
# relva rasteira
p = chao(62000, lambda p: ss(-.6, .5, dg(p)) * (1 - .82 * te(p)) * (.55 + .45 * vi(p)) * (1 - .35 * tri(p))); n = len(p); k = r.integers(0, 3, n); e = U(1.5, 2.7, n) * (1 + .45 * em(n1, p).clip(-.6, 1)) * (1 - .30 * tri(p)) * (.72 + .28 * ss(20, 40, arn(p))); sc = np.stack([e * U(.9, 1.5, n), e * U(.8, 1.2, n), e * U(.9, 1.5, n)], 1); c = np.stack([r.random(n), (1 - vi(p)) * .8, r.random(n), r.random(n)], 1); [S.poe(f'capim{i}', p[k == i], up0(p[k == i]), sc[k == i], c[k == i]) for i in range(3)]
p = chao(30000, lambda p: ss(-.6, .5, dg(p)) * (1 - .8 * te(p)) * (.5 + .5 * vi(p)), 272); n = len(p); e = U(2.6, 4.4, n) * (1 + .5 * em(n1, p).clip(-.6, 1)); S.poe('capim_longe', p, up0(p), np.stack([e * 1.5, e, e * 1.5], 1), np.stack([r.random(n), (1 - vi(p)) * .8, r.random(n), r.random(n)], 1))
# capim médio e gigante em moitas
moita = lambda p, a, b: ss(a, b, N4(p) + .25 * N3(p)); p = chao(15000, lambda p: livre(p) * ss(.4, 1.6, dg(p)) * (.12 + .88 * moita(p, -.05, .35)) * (1 - .7 * te(p))); n = len(p); e = U(4, 8.5, n); S.poe('capim1', p, up0(p, .3), np.stack([e * .8, e, e * .8], 1), np.stack([r.random(n), (1 - vi(p)) * .7, r.random(n), r.random(n)], 1))
p = np.concatenate([chao(7500, lambda p: livre(p) * ss(1.0, 3, dg(p)) * moita(p, .10, .45) * .62), chao(900, lambda p: ss(28.5, 31, cl(p)) * ss(41, 33, cl(p)) * (1 - tri(p)) * ss(1, 3, dg(p)) * .55)]); n = len(p); k = r.random(n) < .5; e = 9 + 17 * r.random(n) ** 1.3; c = np.stack([r.random(n), (1 - vi(p)) * .6, r.random(n), r.random(n)], 1); [S.poe(f'capim_alto{i}', p[k == i], up0(p[k == i], .2), e[k == i], c[k == i]) for i in (0, 1)]
n = 1100; a = U(0, TAU, n); q = U(214, 262, n); p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]); k = r.random(n) < .5; [S.poe(f'capim_alto{i}', p[k == i], up0(p[k == i], .2), U(13, 25, (k == i).sum())) for i in (0, 1)]
p = chao(5200, lambda p: livre(p) * ss(.6, 2, dg(p)) * moita(p, -.15, .4) * .6); S.poe('espiga', p, up0(p, .2), 6.5 + 12 * r.random(len(p)) ** 1.6)
# flores miúdas em manchas de cor. custom: x acaso, y cor (0..1), z e w acaso
def manchas(nome, n, f, cor, e0, e1, dens=1.): p = chao(n, lambda p: ss(.5, 1.6, dg(p)) * f(p) * dens * (1 - .6 * te(p))); m = len(p); S.poe(nome, p, up0(p, .35), U(e0, e1, m), np.stack([r.random(m), (cor(p) + r.normal(0, .045, m)) % 1, r.random(m), r.random(m)], 1))
b1 = ru(.045, 300, 3); b2 = ru(.05, 410, 3); b3 = ru(.022, 520, 2); perto = lambda p: .30 + .70 * ss(60, 20, np.minimum(cl(p), arn(p) - 18)); COR = lambda p: np.floor(np.clip(em(b3, p) * .9 + .5, 0, .999) * 5) / 5 + .1
manchas('florzinha', 13000, lambda p: ss(.02, .40, em(b1, p)) * perto(p), COR, 2.4, 5.4, .75); manchas('florzinha2', 9000, lambda p: ss(.08, .45, em(b2, p)) * perto(p), lambda p: (COR(p) + .4) % 1, 2.6, 6.0, .7)
manchas('trevo_flor', 7000, lambda p: ss(-.05, .45, em(b1, p) * -.6 + N3(p) * .6), COR, 2.6, 5.0, .55); manchas('trevos', 11000, lambda p: ss(-.1, .4, em(b1, p) * -.6 + N3(p) * .5) * (1 - .6 * tri(p)), COR, 1.8, 4.4, .75); manchas('roseta', 1500, lambda p: ss(1.2, 3, dd(p)), COR, 2.2, 5.0, .5)
# miudezas de chão da mata
p = chao(8500, lambda p: ss(-1, 1, dg(p)) * (.35 + .65 * te(p)) * .55); n = len(p); L = 2.4 + 5 * r.random(n) ** 2; tipo = r.choice(8, n, p=[.16, .14, .08, .20, .16, .06, .14, .06]); c = np.stack([tipo + r.random(n) * .9, r.normal(.5, .20, n).clip(0, 1), r.normal(.56, .22, n).clip(0, 1), r.random(n)], 1); q = p.copy(); q[:, 1] += .12 + L * .05 * r.random(n); S.poe('seca', q, nrm(normal(p) + r.normal(0, .25, (n, 3)) * [1, .2, 1]), np.stack([L * U(.40, .56, n), L, L], 1), c)
p = chao(6000, lambda p: ss(.0, 1.5, dg(p)) * (.2 + .8 * te(p)) * .7); S.poe('ciscos', p, normal(p), U(.8, 2.6, len(p)))
for k in (0, 1): p = chao(900, lambda p: ss(.5, 2.5, dg(p)) * .7); p[:, 1] += .12; S.poe(f'graveto{k}', p, nrm(normal(p) + r.normal(0, .10, (len(p), 3))), 3.5 + 8 * r.random(len(p)) ** 2)
# flores de fundo na borda da colina
n = 1500; a = U(0, TAU, n); q = 206 + 60 * r.random(n) ** .8; p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]) - .3; e = 9 + 19 * r.random(n) ** 1.5; S.poe('longe_flor', p, up0(p, .2) + r.normal(0, .16, (n, 3)) * [1, 0, 1], np.stack([e, e * U(.8, 1.3, n), e], 1), np.stack([r.random(n), COR(p), r.random(n), r.random(n)], 1))
# folhas e pelos nos talos: custom = fase, peso do balanço ali, acaso, acaso
T = json.load(open(f'{CON}/talos.json'))
for o in OBS:
    if o['t'] != TALO: continue
    C, rr, t = [np.array(x) for x in T[str(o['id'])]]; f = o['fam']; h = o['alto']; pe = peso(o); Tg = nrm(np.gradient(C, axis=0)); a0 = U(0, TAU)
    if f == 2: S.poe('roseta', np.array([[C[0, 0], alt(C[:1, 0], C[:1, 2])[0] + .1, C[0, 2]]]), [0, 1, 0], np.array([min(11., h * .42)]), np.array([[r.random(), .1, r.random(), r.random()]])); continue
    nf = [r.integers(4, 8), r.integers(6, 11), r.integers(4, 7), 0, 0][f] if f < 3 else [0, 0, 0, r.integers(4, 7), r.integers(8, 13)][f]
    for i in range(nf):
        s = [lerp(.03, .55, (i + r.random() * .5) / nf), lerp(.08, .86, (i + r.random() * .4) / nf), 0, lerp(.02, .40, i / nf), lerp(.05, .88, i / nf)][f]; p = np.array([np.interp(s, t, C[:, k]) for k in range(3)]); a = a0 + i * 2.39996; fr = np.array([np.cos(a), .0, np.sin(a)]); e = h * [.26 * (1.2 - s), .30 * (1.22 - .75 * s), 0, .30 * (1.1 - s), .20 * (1.25 - s)][f] * U(.85, 1.15); q = p + fr * np.interp(s, t, rr) * .8
        if f == 1: e = min(e, 11.)
        S.poe(f'folha_{f}', q[None], np.array([[0, 1., 0]]) + r.normal(0, .08, (1, 3)), np.array([e]), np.array([[o['id'] * .6180339 % 1, s ** 1.7 * pe, r.random(), r.random()]]), frente=fr[None])
    L = np.linalg.norm(np.diff(C, axis=0), axis=1).sum(); m = int(TAU * rr.mean() * L * [.45, 1.0, 0, 1.25, .9][f]); s = r.random(m); p = np.stack([np.interp(s, t, C[:, k]) for k in range(3)], 1); tg = np.stack([np.interp(s, t, Tg[:, k]) for k in range(3)], 1); d = r.normal(0, 1, (m, 3)); d = nrm(d - tg * (d * tg).sum(1, keepdims=True)); R0 = np.interp(s, t, rr); ok = p[:, 1] + d[:, 1] * R0 > alt(p[:, 0], p[:, 2]) + .1; cp = [.16, .30, 0, .46, .26][f] * U(.7, 1.3, m); S.poe('pelos', (p + d * R0[:, None] * .97)[ok], d[ok], np.stack([np.minimum(R0, .9), cp, np.minimum(R0, .9)], 1)[ok], np.stack([0 * s + o['id'] * .6180339 % 1, s ** 1.7 * pe, r.random(m), r.random(m)], 1)[ok], frente=tg[ok])
# relva que sobe nas pedras, toras e cupinzeiros
for nome, sup in pickle.load(open(f'{CON}/formas.pkl', 'rb')).items():
    d = sup[0]; I = d['I']; V = d['V'][I]; g = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); A = np.linalg.norm(g, axis=1) / 2; Nm = nrm(d['N'][I].mean(1)); Pm = V.mean(1); dh = Pm[:, 1] - alt(Pm[:, 0], Pm[:, 2]); den = d['UV2'][I][:, :, 1].mean(1) if 'UV2' in d else 0 * A; w = A * ss(.35, .85, Nm[:, 1]) * (dh > .3) * (den < .5); tt = w.sum(); m = int(min(260, tt * .16))
    if m < 1 or nome.startswith('cupim'): continue
    i = r.choice(len(A), m, p=w / tt); b = r.dirichlet([1, 1, 1], m); p = (V[i] * b[..., None]).sum(1); q = r.random(m) < .6; e = U(.9, 1.8, m); S.poe('capim2', p[q], nrm(Nm[i][q] * .5 + [0, .5, 0]), e[q], np.stack([r.random(m), U(.3, .9, m), r.random(m), r.random(m)], 1)[q])
# borboletas em volta das cabeças
cab = [o for o in OBS if o['t'] == TALO and o['alto'] > 14]; q = r.choice(len(cab), 54); p = np.array([cab[i]['c'] for i in q]) + np.stack([U(-7, 7, 54), U(1, 7, 54), U(-7, 7, 54)], 1); S.poe('borboleta', p, [0, 1, 0], U(.8, 1.7, 54))
if __name__ == '__main__': grava('semeadura', {}, S.fecha(grandes=('borboleta',), largos=('seca', 'ciscos', 'graveto0', 'graveto1', 'espiga', 'florzinha2', 'trevo_flor', 'roseta', 'folha_0', 'folha_1', 'folha_3', 'folha_4', 'longe_flor', 'capim_alto0', 'capim_alto1', 'capim_longe')))
