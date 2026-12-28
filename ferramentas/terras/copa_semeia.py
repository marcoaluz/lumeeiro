"""Splat da Copa (R musgo, G folhiço, B oclusão, A beira), sombras sobre as nuvens (R luar, G sol nascente, B vizinhança das ilhas) e a semeadura."""
import pickle
from PIL import ImageDraw
from scipy.ndimage import gaussian_filter, map_coordinates, distance_transform_edt
from bc_base import *
mapa = abre('copa'); OBS = mapa['obs']; FL = np.array(mapa['flores']); INI = np.array(mapa['inicio']); ARE = np.array(mapa['arena']); RAIO = mapa['raio']; IL = np.array(mapa['ilhas']); W = Semeia(707); r = W.r; U = r.uniform; poe = W.poe
LUA = nrm(np.array([-.26, .50, -.82])); SOL = nrm(np.array([.766, np.tan(np.radians(9.)), -.643]))
gx, gz = grade_mundo(); T = mata_geo.ALT; N = 1088; P = np.stack([gx.ravel(), T.ravel(), gz.ravel()], 1).astype(f4); D = dist_mapa(OBS); nz = lambda f, o, s=0.: ruido3(P * f + s, o).reshape(N, N); n1 = nz(.05, 4, 7); n2 = nz(.30, 3, 3); n3 = nz(.10, 3, 77)
CL = np.min([np.hypot(gx - f[0], gz - f[1]) for f in FL], 0); IN = np.hypot(gx - INI[0], gz - INI[1]); AR = np.hypot(gx - ARE[0], gz - ARE[1]); decl = np.hypot(*np.gradient(T, .5))
musgo = ss(-.25, .22, n1 + n2 * .3 + .4 * ss(6, .5, D)); oc = np.clip(.45 + .55 * ss(-.3, 4., D), 0, 1) * (.55 + .45 * ss(-2, 5, T)); beira = ss(4.5, -1., T); Image.fromarray((np.clip(np.dstack([musgo, ss(.1, .5, n3 + n2 * .4), oc, beira]), 0, 1) * 255).astype(np.uint8)[::2, ::2]).save(f'{TEX}/copa_splat.png')


def sombra(L, alcance):
    """Sombra das ilhas e dos galhos projetada no plano das nuvens, na direção L."""
    s = np.zeros((544, 544), f4); x, z = gx[::2, ::2], gz[::2, ::2]
    for t in np.arange(1., alcance, 2.0): h = alt(x + L[0] / L[1] * t, z + L[2] / L[1] * t); s = np.maximum(s, ss(-.5, 2.5, h - 1. - t))
    im = Image.new('L', (1088, 1088)); d = ImageDraw.Draw(im); q = lambda p: ((p[0] - L[0] / L[1] * max(p[1] - 1, 0)) * 2 + 544, (p[2] - L[2] / L[1] * max(p[1] - 1, 0)) * 2 + 544)
    for o in OBS:
        for a, b, ra in zip(o['pts'][:-1], o['pts'][1:], o['r']): d.line([q(a), q(b)], fill=255, width=max(1, int(ra * 4)))
    g = gaussian_filter(np.asarray(im).astype(f4)[::2, ::2] / 255, 1.6); return np.clip(np.maximum(gaussian_filter(s, 2.5), g * .8), 0, 1)
perto = np.exp(-distance_transform_edt(~(T[::2, ::2] > -2.)) / 7.); Image.fromarray((np.dstack([sombra(LUA, 42), sombra(SOL, 38), perto]) * 255).astype(np.uint8)).save(f'{TEX}/copa_sombra.png')
em = lambda M, p: alt(p[:, 0], p[:, 2], M)


def chao(n, ok, raio_=RAIO + 6):
    a = U(0, TAU, n); q = np.sqrt(r.random(n)) * raio_; x, z = np.cos(a) * q, np.sin(a) * q; p = np.stack([x, alt(x, z), z], 1); p = p[p[:, 1] > -4]; return p[r.random(len(p)) < ok(p)]
def normal(p): e = 1.2; return nrm(np.stack([alt(p[:, 0] - e, p[:, 2]) - alt(p[:, 0] + e, p[:, 2]), 0 * p[:, 0] + 2 * e, alt(p[:, 0], p[:, 2] - e) - alt(p[:, 0], p[:, 2] + e)], 1))
G_ = lambda M: (lambda p: em(M, p)); mu, dd, cl, ini, ar, h, q1, q3, de = map(G_, (musgo, D, CL, IN, AR, T, n1, n3, decl)); up0 = lambda p, k=.6: nrm(normal(p) * k + [0, 1 - k, 0]); limpo = lambda p: ss(47, 53, ar(p)) * ss(20, 28, cl(p)) * ss(8, 14, ini(p))


def folhagem():
    p = chao(31000, lambda p: ss(-3., -1., h(p)) * ss(-.6, 1., dd(p)) * np.maximum(.22 + .5 * ss(-.1, .4, q1(p)), .85 * ss(.25, .8, de(p))) * (.35 + .65 * limpo(p) + .4 * ss(.3, .7, de(p)))); n = len(p); li = np.maximum(limpo(p), ss(.35, .8, de(p))); e = (1.3 + 1.1 * r.random(n)) * (1 - li) + U(2.6, 5.4, n) * li; k = r.choice(3, n, p=[.42, .33, .25]); m = normal(p); u = nrm(m * U(.5, .95, n)[:, None] + np.array([0, 1, 0]) * .35 + r.normal(0, .14, (n, 3))); p = p + u * (e * .16)[:, None]; [poe(f'roseta{i}', p[k == i], u[k == i], e[k == i]) for i in range(3)]
    # beira: galhos folhudos que se debruçam sobre as nuvens
    p = chao(26000, lambda p: ss(-3.5, -1.5, h(p)) * ss(6., 2.5, h(p)) * .52); n = len(p); m = normal(p); f = nrm(m * [1, 0, 1] + r.normal(0, .25, (n, 3)) * [1, 0, 1]); k = r.random(n) < .5; e = U(6.5, 14, n); u = nrm(np.array([0, 1., 0]) + f * U(-.1, .35, n)[:, None]); [poe(f'ramada{j}', p[k == j] - m[k == j] * .3, u[k == j], e[k == j], frente=f[k == j]) for j in (0, 1)]
    # coroa da Árvore-Mãe: folhas gigantes em volta da arena
    a = np.arange(64) * TAU / 64 + r.normal(0, .04, 64); q = U(50, 58, 64); p = np.stack([np.cos(a) * q, 0 * a, np.sin(a) * q], 1) + [ARE[0], 0, ARE[1]]; p[:, 1] = alt(p[:, 0], p[:, 2]); m = normal(p); poe('roseta2', p, nrm(m * .8 + [0, .5, 0]), U(7, 11, 64)); a = a + .05; p = np.stack([np.cos(a) * (q + 4), 0 * a, np.sin(a) * (q + 4)], 1); p[:, 1] = alt(p[:, 0], p[:, 2]); f = np.stack([np.cos(a), 0 * a, np.sin(a)], 1); poe('ramada1', p, [0, 1., 0], U(15, 23, 64), frente=f)
    # miúdos do chão
    p = chao(60000, lambda p: ss(-.5, 1., h(p)) * ss(.3, .85, mu(p)) * ss(-1, .2, dd(p)) * ss(1.1, .6, de(p))); n = len(p); k = r.random(n) < .5; e = np.stack([U(.85, 1.25, n), U(.75, 1.35, n), U(.85, 1.25, n)], 1); [poe(f'tufo{i}', p[k == i], up0(p[k == i], .8), e[k == i]) for i in (0, 1)]
    p = chao(12000, lambda p: ss(.5, 2., h(p)) * ss(.5, .9, mu(p)) * .6); poe('capsulas', p, up0(p), U(1.1, 2.4, len(p))); p = chao(9000, lambda p: ss(0, 2., h(p)) * ss(.8, 2, dd(p)) * .10 * (.3 + .7 * limpo(p))); k = r.integers(0, 2, len(p)); e = U(3.5, 9, len(p)); [poe(f'samambaia{i}', p[k == i], up0(p[k == i], .5), e[k == i]) for i in (0, 1)]
    p = chao(9000, lambda p: ss(.5, 2., h(p)) * ss(0, .5, q3(p)) * .5); poe('trevos', p, up0(p), U(1.6, 3.8, len(p))); p = chao(9000, lambda p: ss(0, 1.5, h(p)) * (.10 + .25 * ss(.0, .5, q3(p)))); poe('lunar', p + [0, .3, 0], up0(p, .5), U(1.1, 2.5, len(p)))
    p = chao(9000, lambda p: ss(0, 1.5, h(p)) * ss(1.0, .5, de(p)) * .30); n = len(p); L = 2.2 + 3.6 * r.random(n) ** 1.8; c = np.stack([r.integers(0, 8, n) + r.random(n) * .9, r.normal(.5, .2, n).clip(0, 1), r.normal(.56, .22, n).clip(0, 1), r.random(n)], 1); p[:, 1] += .1 + L * .03 * r.random(n); poe('seca', p, nrm(normal(p) + r.normal(0, .18, (n, 3)) * [1, .2, 1]), np.stack([L * U(.4, .56, n), L, L], 1), c); p = chao(5000, lambda p: ss(0, 1.5, h(p)) * .12); p[:, 1] += .12; poe('graveto0', p, up0(p, .9), 3. + 7 * r.random(len(p)) ** 2)
    p = chao(5000, lambda p: ss(0, 1.5, h(p)) * limpo(p) * .07); k = r.random(len(p)) < .5; e = U(3.2, 7, len(p)); [poe(f'bromelia{j}', p[k == j], up0(p[k == j], .5), e[k == j]) for j in (0, 1)]; p = chao(5000, lambda p: ss(0, 1.5, h(p)) * limpo(p) * .05); k = r.random(len(p)) < .5; e = U(3.2, 6.5, len(p)); [poe(f'orquidea{j}', p[k == j], up0(p[k == j], .4), e[k == j]) for j in (0, 1)]


def galhos():
    G, gr = pickle.load(open(f'{CON}/copa_formas.pkl', 'rb')); O = {o['id']: o for o in OBS}
    for nome, sup in G.items():
        tp, id_ = nome.split('_')
        if tp == 'cipo': continue
        V3, A3, N3, P3, C3 = superficie(sup[0]); y = P3[:, 1]; livre = y > -1.; g = lambda w, dens, teto=10 ** 9: pega(r, V3, A3, N3, w * livre, dens, teto)
        p, m, i = g(ss(.45, .9, C3[:, 1]) * ss(.02, .45, N3[:, 1]), .42, 1500); n = len(p); k = r.random(n) < .5; e = np.stack([U(.8, 1.2, n), U(.45, .95, n), U(.8, 1.2, n)], 1); u = nrm(m * .8 + [0, .35, 0]); [poe(f'tufo{j}', p[k == j] - m[k == j] * .05, u[k == j], e[k == j]) for j in (0, 1)]
        p, m, i = g(ss(-.25, -.8, N3[:, 1]), .10, 95); k = r.random(len(p)) < .6; [poe(f'veu{j}', p[k == j] + m[k == j] * .05, [0, 1., 0], np.stack([U(1.8, 4., int((k == j).sum())), U(2., 9., int((k == j).sum())), U(1.8, 4., int((k == j).sum()))], 1)) for j in (0, 1)]
        p, m, i = g(ss(.2, .8, N3[:, 1]), .020, 26); poe('samambaia1', p, nrm(m * .4 + [0, .7, 0]), U(2., 4.6, len(p)))
        p, m, i = g((N3[:, 1] > -.3) * (N3[:, 1] < .95), .016, 26); k = np.arange(len(p)) % 2; [poe(f'bromelia{j}', p[k == j], nrm(m[k == j] * .6 + [0, .75, 0]), U(2.8, 6.4, int((k == j).sum()))) for j in (0, 1)]
        p, m, i = g((np.abs(N3[:, 1]) < .75) * 1., .010, 16); k = r.random(len(p)) < .5; [poe(f'orquidea{j}', p[k == j], nrm(m[k == j] * .7 + [0, .7, 0]), U(2.8, 5.6, int((k == j).sum()))) for j in (0, 1)]
        p, m, i = g(ss(-.2, .5, N3[:, 1]), .012, 22); poe('lunar', p + m * .2, nrm(m * .8 + [0, .5, 0]), U(1.0, 2.3, len(p))); p, m, i = g(ss(.0, .6, N3[:, 1]), .022, 30); k = r.random(len(p)) < .6; e = U(1.4, 2.9, len(p)); [poe(f'roseta{j}', p[k == j], nrm(m[k == j] * .8 + [0, .4, 0]), e[k == j]) for j in (0, 1)]
    for o in OBS:   # folhas nos ramos e nas pontas
        if not (o.get('familia') == 1 or o['t'] == TRONCO): continue
        C, Rr, s = curva(o['pts'], o['r'], .8); T_ = nrm(np.gradient(C, axis=0)); u = s / s[-1]; pt = o['t'] == TRONCO; n = int(s[-1] * (.55 if pt else .60)); q = np.clip((U(0, 1, n) ** .55) * .72 + .28 if not pt else U(.60, 1, n), 0, 1); j = np.minimum((q * (len(C) - 1)).astype(int), len(C) - 1); la = nrm(np.cross(T_[j], r.normal(0, 1, (n, 3)))); up = nrm(la * .9 + T_[j] * .5 + [0, .30, 0]); p = C[j] + la * Rr[j][:, None] * .9; ok = p[:, 1] > .5; k = r.integers(0, 2, n); e = U(1.2, 4.4, n); [poe(f'roseta{z}', p[(k == z) & ok], up[(k == z) & ok], e[(k == z) & ok]) for z in (0, 1)]; poe('roseta0', C[-1:] + T_[-1:] * .1, T_[-1:], U(2.4, 3.8, 1)); m = 3 if pt else 1; f = nrm(r.normal(0, 1, (m, 3)) * [1, 0, 1]); poe('ramada0', np.repeat(C[-4:-3], m, 0), [0, 1., 0], U(4.5, 8.5, m), frente=f)
    # ninhos: um na coroa, três em forquilhas
    k = [o for o in OBS if o['t'] == RAIZ_ and o.get('familia') == 0 and o['r'][0] > 3.8]; pn = []
    for o in k[:3]: i = 4; c = np.array(o['pts'][i]); pn.append(c + [0, o['r'][i] * .97, 0])
    poe('ninho', np.array(pn), [0, 1., 0], np.array([2.3, 2.0, 2.5])[:len(pn)])


if __name__ == '__main__': folhagem(); galhos(); grava('copa_semeadura', {}, W.fecha(lado=56))
