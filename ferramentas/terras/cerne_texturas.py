"""Texturas do Cerne (assets/texturas/cerne_*). Uso: python3 cerne_texturas.py [lenho arena garra]
lenho_cor = madeira viva do miolo; lenho_rel = inclinação xy, altura, canais de seiva (A); arena = inclinação xy, altura, canais de seiva (A) do grande anel do centro."""
import sys, os, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from mata_ruido import *
from mata_texturas import n01, hexa
from PIL import Image
SAI = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'texturas'); f4 = np.float32; TAU = 2 * np.pi
def im8(a): return Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8))
def alfa(v): return .10 + .90 * np.clip(v, 0, 1)   # o importador apaga a cor onde o alfa é quase zero; o shader desfaz a conta
def amostra(T, x, y):
    """Lê a imagem periódica T em coordenadas 0..1."""
    n, m = T.shape; return map_coordinates(T, [y * n - .5, x * m - .5], order=1, mode='grid-wrap')


def lenho(N=1024, S=2):
    """Miolo vivo: fibras longas que desviam dos nós, figura ondulada, poros, veios de resina clara. Vertical = ao longo da fibra. 1 volta = 8 unidades."""
    n = N * S; x, y = grade(n); nos = [(.27, .22, .050), (.71, .58, .036), (.46, .83, .026), (.93, .10, .020), (.08, .66, .018)]
    X = x + fbm(n, 2.2, 1, 6, 1.6, .7, seed=201) * .012 + fbm(n, 2., 3, 20, 1.5, .6, seed=202) * .003; no = np.zeros_like(x); rn = np.full_like(x, 9.); ang = np.zeros_like(x)
    for cx, cy, a in nos:
        dx = x - cx; dx -= np.round(dx); dy = (y - cy); dy -= np.round(dy); r = np.sqrt(dx * dx + (dy / 1.9) ** 2) + 1e-5; w = ss(.42, .06, r); X = X - dx * np.minimum((a / r) ** 2, 1.) * w * .92; q = r / a; m = q < rn; rn = np.where(m, q, rn); ang = np.where(m, np.arctan2(dy / 1.9, dx), ang)
    fa = fbm(n, 1.25, 6, 900, 9., .10, seed=203); fb = fbm(n, 1.6, 2, 90, 5., .16, seed=204); fc = fbm(n, .9, 60, 900, 12., .22, seed=205); A = amostra(fa, X, y); B = amostra(fb, X, y); F = amostra(fc, X, y)
    b1 = .5 + .5 * np.cos((X * 11 + B * .10) * TAU); an = (X * 11 + B * .10); k = an - np.floor(an); tardio = ss(.55, .97, k) * (1 - ss(.97, 1., k))            # lenho tardio: a faixa escura e dura de cada anel
    fig = amostra(fbm(n, 1.8, 6, 30, .55, 2.2, seed=206), X * 1., y)                                                                                                          # figura: ondinhas atravessadas que cintilam
    poro = ss(1.25, 2.1, amostra(fbm(n, .8, 50, 700, 6., .35, seed=207), X, y)) * (1 - .6 * tardio)
    gr = np.exp(-np.maximum(rn - .15, 0) * 1.6); ann = .5 + .5 * np.cos(np.minimum(rn, 1.25) * 24 + 1.2 * np.cos(ang * 3) + B * .5); dn = ss(1.18, .92, rn); fen = np.abs(amostra(fbm(n, 1.5, 3, 60, 7., .20, seed=208), X, y)); trinca = np.exp(-(fen / .030) ** 2) * ss(.5, 1.5, fbm(n, 1.6, 1, 9, 1., .5, seed=209)); beira = np.exp(-((rn - 1.08) / .10) ** 2)
    h = .50 + .10 * A + .14 * tardio + .07 * B + .014 * fig + .035 * F - .22 * poro - .55 * trinca; h = h * (1 - dn) + dn * (.62 + .10 * ann - .30 * ss(.35, .0, rn) + .03 * A) - .22 * beira + .10 * np.exp(-((rn - 1.45) / .25) ** 2); h = h.astype(f4); o = cavidade(h, (3, 8, 20, 52), 1.9)
    # canais de seiva: fios que seguem a fibra, se dividem e contornam os nós
    v = np.zeros_like(x); r = rng(210)
    for i in range(9):
        c = (i + r.uniform(.2, .8)) / 9; on = .020 * np.sin(y * TAU + r.uniform(0, 7)) + .010 * np.sin(y * TAU * 2 + r.uniform(0, 7)) + .005 * np.sin(y * TAU * 5 + r.uniform(0, 7)); d = X - c - on; d -= np.round(d); e = r.uniform(.0016, .0036) * (1 + .5 * np.sin(y * TAU * r.integers(1, 4) + r.uniform(0, 7))); v = np.maximum(v, np.exp(-(d / e) ** 2) + .24 * np.exp(-(d / (e * 5)) ** 2))
        on2 = on + .030 * np.sin(y * TAU * .5 * 2 + r.uniform(0, 7)) ** 2; d = X - c - on2; d -= np.round(d); v = np.maximum(v, .7 * np.exp(-(d / (e * .6)) ** 2) + .12 * np.exp(-(d / (e * 3.5)) ** 2))
    v = np.maximum(v * (1 - dn), .8 * np.exp(-((rn - 1.10) / .06) ** 2)); h -= .05 * v
    C = mistura(hexa('8f6238'), hexa('c99a5e'), n01(A * .6 + B * .5 + fig * .12)); C = mistura(C, hexa('5a3118'), tardio * .72); C = mistura(C, hexa('b8602c'), ss(.2, 1.6, fbm(n, 1.8, 1, 9, 2.5, .4, seed=211)) * .42); C = mistura(C, hexa('3a2214'), np.clip(poro * .8 + trinca, 0, 1) * .85); C = mistura(C, mistura(hexa('3e2010'), hexa('8a4e24'), ann), dn * .9); C = mistura(C, hexa('24120a'), beira * .7)
    ambar = ss(1.1, 2., fbm(n, 1.7, 2, 26, 3., .5, seed=212)) * ss(.6, .2, np.abs(k - .5)); C = mistura(C, hexa('e0a040'), ambar * .45); C *= (.34 + .74 * o)[..., None] * (1 + .10 * F + .025 * fig)[..., None]
    nx, ny = relevo(h, 26 * S); f = lambda a: np.asarray(a, f4).reshape(N, S, N, S, *np.shape(a)[2:]).mean((1, 3)); im8(f(C)).save(f'{SAI}/cerne_lenho_cor.jpg', quality=88, subsampling=0)
    im8(np.dstack([f(nx), f(ny), f(n01(h, .3, 99.7)), alfa(f(v))])).save(f'{SAI}/cerne_lenho_rel.webp', quality=90, alpha_quality=88, method=5, exact=True)


RAIO_A = 56.
def arena(N=1024, S=2):
    """O grande anel de crescimento da arena: anéis largos, rachas em raio, galerias de besouro gravadas em leque na beira (como um friso de templo) e marcas de garras."""
    n = N * S; e = (np.arange(n, dtype=f4) + .5) / n * 2 - 1; gx, gz = np.meshgrid(e * RAIO_A, e * RAIO_A); w1 = fbm(n, 2.2, 1, 9, seed=221); w2 = fbm(n, 1.8, 3, 60, seed=222); fino = fbm(n, 1.1, 30, 500, seed=223); r0 = np.hypot(gx, gz); th = np.arctan2(gz, gx); r = r0 + w1 * .75 * ss(2, 20, r0) + .5 * np.sin(th * 3 + 1.) * ss(3, 25, r0) + .10 * w2; g = rng(224); px = 2 * RAIO_A / n
    # anéis: larguras irregulares, cada um com degrau de lenho tardio
    bordas = [0.]
    while bordas[-1] < RAIO_A * 1.5: bordas.append(bordas[-1] + g.uniform(.9, 2.6) * (1.5 if len(bordas) % 7 == 0 else 1.))
    b = np.array(bordas); i = np.clip(np.searchsorted(b, r.ravel()) - 1, 0, len(b) - 2).reshape(r.shape); k = (r - b[i]) / (b[i + 1] - b[i]); lb = (b[i + 1] - b[i]); alt_i = g.uniform(-.5, .5, len(b))[i]; h = .30 * ss(.62, .95, k) * (1 - ss(.965, 1., k)) + .10 * alt_i * ss(0, .12, k) + .04 * np.cos(k * TAU * np.round(lb * 2.2)); v = .75 * np.exp(-((1 - k) * lb / .055) ** 2) * (np.arange(len(b)) % 3 == 1)[i]
    # rachas em raio (raios medulares), que se abrem para fora
    tr = np.zeros_like(r); sv = np.zeros_like(r)
    for q in range(22):
        a0 = q * TAU / 22 + g.uniform(-.1, .1); de, ate = g.uniform(3, 16), g.uniform(30, 55); d = th - a0 - .035 * np.sin(r0 * .23 + q) - .012 * np.sin(r0 * .9 + q * 2); d = (d + np.pi) % TAU - np.pi; m = ss(de, de + 7, r0) * (1 - ss(ate - 8, ate, r0)); la = (.05 + .16 * g.random()) * (.4 + .6 * m); dd = np.abs(d) * r0; tr = np.maximum(tr, m * np.exp(-(dd / la) ** 2)); sv = np.maximum(sv, m * np.exp(-(dd / (la * 1.1)) ** 2))
    # friso: leques de galerias de besouro entre 36 e 47
    fr = np.zeros_like(r); nl = 18; a = (th / TAU * nl) % 1. - .5; idl = np.floor(th / TAU * nl).astype(int) % nl; la = a * TAU / nl * r0; ra = r0 - 41.8
    mae = np.exp(-(np.maximum(np.abs(ra) - 4.6, 0) ** 2 + (la - .25 * np.sin(ra * .8 + idl)) ** 2) / .20 ** 2 / 1.6); fr = np.maximum(fr, mae)                              # galeria-mãe, ao longo do raio
    for s in (-1, 1):
        for j in range(13):
            y0 = -4.4 + j * .73; L = 3.9 * (1 - (abs(y0) / 6.2) ** 2) * g.uniform(.8, 1.05); u = np.clip(la * s / L, 0, 1); cy = y0 + (y0 * .42) * u ** 1.4 + .10 * np.sin(u * 9 + j); esp = .055 + .085 * u; dd = np.hypot(np.maximum(la * s - L, 0) + np.maximum(-la * s, 0), ra - cy); fr = np.maximum(fr, np.exp(-(dd / esp) ** 2 * .9))
    for ri, es in ((35.4, .16), (47.9, .20), (48.6, .10)): fr = np.maximum(fr, np.exp(-((r0 - ri - .12 * w1) / es) ** 2))
    fr *= .55 + .45 * ss(-1.2, .2, w2 + .4 * w1)
    # garras: três ou quatro riscos fundos, curvos, com rebarba
    ga = np.zeros_like(r); re = np.zeros_like(r)
    for q in range(34):
        a0 = g.uniform(0, TAU); d0 = 34 * np.sqrt(g.random()) + 2; cx, cz = np.cos(a0) * d0, np.sin(a0) * d0; di = g.uniform(0, TAU); L = g.uniform(3., 8.5); cu = g.uniform(-.05, .05); X = (gx - cx) * np.cos(di) + (gz - cz) * np.sin(di); Z = -(gx - cx) * np.sin(di) + (gz - cz) * np.cos(di) + cu * X * X
        for j in range(g.integers(2, 5)):
            t = np.clip((X / L + 1) / 2 + g.uniform(-.06, .06), 0, 1); lg = .20 * np.sin(t * np.pi) ** .55 * (1.15 - .5 * t) + .001; dd = np.abs(Z - j * g.uniform(.95, 1.25) - .05 * w2) / lg; fora = (t > .002) & (t < .998); ga = np.maximum(ga, np.where(fora, np.exp(-dd ** 2), 0)); re = np.maximum(re, np.where(fora, np.exp(-((dd - 1.9) / .7) ** 2), 0))
    nuc = np.exp(-(r0 / 1.1) ** 2); h = h + .012 * fino + .05 * w2 - .30 * tr - .42 * fr - .75 * ga + .16 * re - .5 * nuc; v = np.clip(np.maximum(np.maximum(v * .9, sv * .9), np.maximum(fr * .95, nuc)) * (1 - ga * .7), 0, 1); f = lambda a: np.asarray(a, f4).reshape(N, S, N, S).mean((1, 3)); nx, ny = relevo(h.astype(f4), 1.15 / px); H = n01(h, .2, 99.8)
    im8(np.dstack([f(nx), f(ny), f(H), alfa(f(v))])).save(f'{SAI}/cerne_arena.webp', quality=91, alpha_quality=90, method=5, exact=True); im8(f(ga)).save('/tmp/garras.png')


TODAS = dict(lenho=lenho, arena=arena)
if __name__ == '__main__':
    for n in (sys.argv[1:] or TODAS): t = time.time(); TODAS[n](); print(n, round(time.time() - t, 1), 's', flush=True)
