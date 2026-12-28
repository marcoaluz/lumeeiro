"""Splat da Gruta (R pedra escorrida no chão, G areia fina, B oclusão do chão, A oclusão do teto) e a semeadura: pontas, cristais, canudos, cortinas, véus, cascalho, cogumelos."""
import os; os.environ['TERRA'] = 'gruta'
from campo_geo import *
import pickle
TETO = np.fromfile(f'{CON}/teto.f32', f4).reshape(1088, 1088); FL = np.array(LUGAR['flores'], float); INI = np.array(LUGAR['inicio'], float); ARE = np.array(LUGAR['arena'], float); RA = LUGAR['raio']; N = 544; S = Semeia(3031); r = S.r; U = r.uniform
e_ = np.arange(N) - 271.75; gx, gz = np.meshgrid(e_, e_); H = alt(gx, gz).astype(f4); HT = alt(gx, gz, TETO).astype(f4); H.tofile(f'{CON}/relevo.f32'); HT.tofile(f'{CON}/teto_m.f32'); P = np.stack([gx.ravel(), H.ravel(), gz.ravel()], 1).astype(f4); PT = np.stack([gx.ravel(), HT.ravel(), gz.ravel()], 1).astype(f4)
D = np.full(N * N, 40., f4); DT = D.copy()
for o in OBS:
    p = np.array(o['pts']); m = max(o['r']) + 13; w = ((gx > p[:, 0].min() - m) & (gx < p[:, 0].max() + m) & (gz > p[:, 2].min() - m) & (gz < p[:, 2].max() + m)).ravel(); a = np.array(o['pts'][:-1], f4); b = np.array(o['pts'][1:], f4); q = (a, b, np.array(o['r'][:-1], f4), np.array(o['r'][1:], f4), np.zeros(len(a), np.int32)); D[w] = np.minimum(D[w], dist_seg(P[w], *q, -1)[0]); DT[w] = np.minimum(DT[w], dist_seg(PT[w], *q, -1)[0])
D = D.reshape(N, N); DT = DT.reshape(N, N); ru = lambda f, s, o=4: ruido3((P * f + s).astype(f4), o).reshape(N, N); n1, n2, n3 = ru(.035, 7), ru(.25, 3, 3), ru(.08, 60, 3); CL = np.min([np.hypot(gx - f[0], gz - f[1]) for f in FL], 0); AR = np.hypot(gx - ARE[0], gz - ARE[1]); IN = np.hypot(gx - INI[0], gz - INI[1]); vao = HT - H; decl = np.hypot(*np.gradient(H))
esc = np.clip(ss(.0, .45, n1 + n2 * .2 + .5 * ss(6, .5, D) + .5 * ss(.35, .9, decl)), 0, 1); are = ss(.15, .5, -n1 + n2 * .25 - .4 * ss(5, 1, D) - .6 * ss(.25, .6, decl)); aoc = np.clip((.40 + .60 * ss(-.3, 4.5, D)) * (.35 + .65 * ss(2, 16, vao)), 0, 1); aot = np.clip((.40 + .60 * ss(-.3, 4.5, DT)) * (.35 + .65 * ss(2, 16, vao)), 0, 1)
Image.fromarray((np.clip(np.dstack([esc, are, aoc, aot]), 0, 1) * 255).astype(np.uint8)).save(f'{TEX}/gruta_splat.png', optimize=True)
em = lambda M, p: map_coordinates(M, [p[:, 2] + 271.75, p[:, 0] + 271.75], order=1, mode='nearest')
def normal_t(p, e=.7): return nrm(np.stack([alt(p[:, 0] + e, p[:, 2], TETO) - alt(p[:, 0] - e, p[:, 2], TETO), 0 * p[:, 0] - 2 * e, alt(p[:, 0], p[:, 2] + e, TETO) - alt(p[:, 0], p[:, 2] - e, TETO)], 1))
def lugar(n, ok, teto=False, raio=None):
    a = U(0, TAU, n); q = np.sqrt(r.random(n)) * (raio or RA + 4); x, z = np.cos(a) * q, np.sin(a) * q; p = np.stack([x, alt(x, z, TETO if teto else None), z], 1); return p[(r.random(n) < ok(p)) & (em(vao, p) > 4)]
cm = lambda n, fam=None: np.stack([r.random(n), (r.integers(0, 3, n) if fam is None else np.broadcast_to(fam, n)) / 3 + .1, r.random(n), r.random(n)], 1); livre = lambda p: ss(24, 30, em(CL, p)) * ss(44, 50, em(AR, p)) * ss(12, 18, em(IN, p))
for o in OBS:   # obstáculos em moldes
    p = np.array(o['pts']); a = p[-1] - p[0]; h = np.linalg.norm(a)
    if o['t'] == PONTA: S.poe(f'ponta{o["id"] % 4}', p[:1], a[None], np.array([[o['r'][0], h, o['r'][0]]]), np.array([[r.random(), .1 if o['cima'] > 0 else .9, r.random(), r.random()]]))
    if o['t'] == CRISTAL: S.poe(f'cristal{o["id"] % 3}', p[:1], a[None], np.array([[o['r'][0], h, o['r'][0]]]), cm(1, o['fam']))
gr = []   # moitas: o primeiro cristal de cada família seguida é o maior
for i, o in enumerate(OBS):
    if o['t'] == CRISTAL and (OBS[i - 1]['t'] != CRISTAL or np.hypot(o['pts'][0][0] - gr[-1][0][0], o['pts'][0][2] - gr[-1][0][2]) > 5.5): gr.append((np.array(o['pts'][0]), o['fam'], np.linalg.norm(np.array(o['pts'][-1]) - o['pts'][0])))
json.dump([[*g[0].tolist(), int(g[1]), float(g[2])] for g in gr], open(f'{CON}/drusas.json', 'w')); print('drusas', len(gr))
for c, fam, h in gr:
    n = 26; a = U(0, TAU, n); q = 1.5 + 8.5 * r.random(n) ** 1.6; p = np.stack([c[0] + np.cos(a) * q, 0 * a, c[2] + np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]) - .05; e = U(.8, 2.6, n) * (1.3 - q / 14); k = r.random(n) < .5; up = nrm(normal(p) + np.stack([np.cos(a), 0 * a, np.sin(a)], 1) * .35); [S.poe(f'drusinha{i}', p[k == i], up[k == i], e[k == i], cm(n, fam)[k == i]) for i in (0, 1)]
p = lugar(1500, lambda p: ss(.25, .6, em(n3, p)) * ss(-.5, .5, em(D, p)) * ss(18, 24, em(CL, p)) * ss(38, 46, em(AR, p)) * .5); fam = np.floor(np.clip(em(ru(.02, 300, 2), p) * .9 + .5, 0, .99) * 3); S.poe('drusinha0', p, normal(p), U(.5, 1.7, len(p)), np.stack([r.random(len(p)), fam / 3 + .1, r.random(len(p)), r.random(len(p))], 1))
p = lugar(1300, lambda p: ss(.2, .6, em(n3, p)) * .55, True); fam = np.floor(np.clip(em(ru(.02, 300, 2), p) * .9 + .5, 0, .99) * 3); S.poe('drusinha1', p, normal_t(p), U(.9, 3.0, len(p)), np.stack([r.random(len(p)), fam / 3 + .1, r.random(len(p)), r.random(len(p))], 1))
n = 90; a = U(0, TAU, n); q = U(45, 55, n); p = np.stack([ARE[0] + np.cos(a) * q, 0 * a, ARE[1] + np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2]); S.poe('drusinha0', p, nrm(normal(p) + np.stack([np.cos(a), 0 * a, np.sin(a)], 1) * -.25), U(1.2, 4.2, n), cm(n, np.floor(a / TAU * 6) % 3))   # coroa de cristal em volta da arena
# teto
p = lugar(15000, lambda p: ss(-.35, .4, em(n1, p)) * .75, True); S.poe('canudos', p, [0, 1, 0], np.stack([U(1.2, 3.2, len(p)), 1.2 + 5.5 * r.random(len(p)) ** 1.8, U(1.2, 3.2, len(p))], 1), cm(len(p)))
p = lugar(2600, lambda p: ss(-.1, .5, em(n3, p)) * .6, True); n = len(p); p[:, 1] += .3; S.poe('cortina', p, [0, 1, 0], np.stack([U(3, 9, n), U(3, 10, n), U(3, 7, n)], 1), cm(n))
p = lugar(900, lambda p: ss(-.3, .3, em(n2, p)) * .55, True); n = len(p); p[:, 1] += .6; S.poe('veu', p, [0, 1, 0], np.stack([U(6, 15, n), U(4, 11, n), U(5, 10, n)], 1), cm(n))
for v in range(4):
    p = lugar(650, lambda p: ss(-.2, .4, em(n1, p)) * .8, True); n = len(p); h = 1.2 + 4.5 * r.random(n) ** 1.7; e = h * U(.10, .17, n) + .1; p[:, 1] += .25; S.poe(f'ponta{v}', p, [0, -1, 0], np.stack([e, h, e], 1), np.stack([r.random(n), .9 + 0 * h, r.random(n), r.random(n)], 1))
    p = lugar(420, lambda p: livre(p) * ss(-.2, .4, em(n1, p)) * ss(.3, 1.5, em(D, p)) * .8); n = len(p); h = .7 + 2.0 * r.random(n) ** 1.7; e = h * U(.16, .28, n) + .08; p[:, 1] -= .12; S.poe(f'ponta{v}', p, nrm(np.stack([r.normal(0, .06, n), 1 + 0 * h, r.normal(0, .06, n)], 1)), np.stack([e, h, e], 1), np.stack([r.random(n), .1 + 0 * h, r.random(n), r.random(n)], 1))
for o in OBS:   # raízes trazem raizinhas do teto
    if o['t'] == RAIZ_: c = np.array(o['pts'][0]); n = 34; a = U(0, TAU, n); q = 1 + 17 * r.random(n); p = np.stack([c[0] + np.cos(a) * q, 0 * a, c[2] + np.sin(a) * q], 1); p[:, 1] = alt(p[:, 0], p[:, 2], TETO) + .2; S.poe('radicela', p, [0, 1, 0], U(3, 11, n) * (1.2 - q / 24))
p = lugar(420, lambda p: .5 + 0 * p[:, 0], True); p[:, 1] += .2; S.poe('radicela', p, [0, 1, 0], U(2, 7, len(p)))
# chão
p = lugar(7000, lambda p: ss(-.6, .4, em(D, p)) * (.35 + .65 * ss(5, .5, em(D, p))) * .8); S.poe('cascalho', p, normal(p), U(.7, 3.0, len(p)), cm(len(p)))
p = lugar(14000, lambda p: ss(-.2, .8, em(D, p)) * ss(.05, .45, em(n3, p) + .45 * ss(5, .8, em(D, p)) + .3 * ss(RA - 46, RA - 24, np.hypot(p[:, 0], p[:, 2]))) * (1 - .8 * ss(46, 40, em(AR, p))) * .55); n = len(p); S.poe('cogumelinhos', p, nrm(normal(p) * .4 + [0, .6, 0]), np.where(r.random(n) < .08, 2.2, 1.) * (.5 + 1.1 * r.random(n) ** 2))
# cogumelos e drusinhas subindo pelas colunas e pedras
for nome, sup in pickle.load(open(f'{CON}/formas.pkl', 'rb')).items():
    d = sup[0]; I = d['I']; V = d['V'][I]; g = np.cross(V[:, 1] - V[:, 0], V[:, 2] - V[:, 0]); A = np.linalg.norm(g, axis=1) / 2; Nm = nrm(d['N'][I].mean(1)); Pm = V.mean(1); dh = Pm[:, 1] - alt(Pm[:, 0], Pm[:, 2])
    for q, esp, w, dens, teto in (('cogumelinhos', (.5, 1.4), A * (dh > .3) * (dh < 14) * ss(-.3, .4, Nm[:, 1]), .05, 26), ('drusinha1', (.5, 1.5), A * (dh > 1) * (dh < 26), .008, 9)):
        t = w.sum(); m = int(min(teto, t * dens))
        if m < 1 or r.random() < .25: continue
        c0 = Pm[r.choice(len(A), p=w / t)]; w2 = w * np.exp(-((Pm - c0) ** 2).sum(1) / 14); i = r.choice(len(A), m, p=w2 / w2.sum()); b = r.dirichlet([1, 1, 1], m); S.poe(q, (V[i] * b[..., None]).sum(1), nrm(Nm[i] * .8 + ([0, .35, 0] if q[0] == 'c' else [0, 0, 0])), U(*esp, m), cm(m, r.integers(0, 3)))
if __name__ == '__main__': grava('semeadura', {}, S.fecha(setor=52.))
