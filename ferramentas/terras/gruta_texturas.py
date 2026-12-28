"""Texturas da Gruta das Teias (assets/texturas/gruta_*). Uso: python3 gruta_texturas.py [rocha escorrido]"""
import sys, os, time
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..'))
from mata_ruido import *
from mata_texturas import n01, hexa
from PIL import Image
SAI = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'texturas'); f4 = np.float32
def salva(nome, a, q=86): Image.fromarray((np.clip(a, 0, 1) * 255 + .5).astype(np.uint8)).save(f'{SAI}/gruta_{nome}.jpg', quality=q, subsampling=0)


def rocha(N=2048):
    """Calcário molhado: degraus de camadas, fendas, poros e veios claros de calcita. 1 volta = 9 unidades. cor sRGB; rel = inclinação e altura."""
    x, y = grade(N); w1 = fbm(N, 1.8, 2, 60, seed=101) * .018; w2 = fbm(N, 1.8, 2, 60, seed=102) * .018; b, f, i, dx, dy = worley(x + w1, y + w2, 7, 7, 103, .95); r = rng(104); m = r.random(49)[i]; b2, f2, i2, dx2, dy2 = worley(x + w1 * 1.6, y + w2 * 1.6, 23, 23, 105, .95); m2 = r.random(529)[i2]; b3, _, i3, _, _ = worley(x + w1 * .8, y + w2 * .8, 80, 80, 106, 1.); m3 = r.random(6400)[i3]
    gr = fbm(N, 1.9, 1, 400, seed=107); med = fbm(N, 1.6, 6, 300, seed=108); fino = fbm(N, 1.0, 40, 900, seed=109); deg = n01(gr * .8 + dx * .5 * (m - .5) + dy * .4 * (m2 - .5)) * 9 + med * .22; lasca = (np.floor(deg) + ss(.72, 1, deg - np.floor(deg))) / 9; poro = ss(1.1, 2.2, fbm(N, 1.1, 20, 220, seed=110)) + .6 * ss(1.3, 2.4, fbm(N, 1., 60, 500, seed=111))
    h = lasca * .55 + .06 * ss(0, .10, b) + .05 * ss(0, .16, b2) + .02 * m3 * ss(0, .2, b3) + med * .018 + fino * .008 - poro * .06; tr = np.abs(fbm(N, 1.55, 2, 90, seed=112)); fen = np.exp(-(tr / .022) ** 2) * ss(-.2, .8, fbm(N, 1.5, 1, 8, seed=113)); h = (h - fen * .12).astype(f4); o = cavidade(h * 3, (3, 10, 28, 70), 1.7)
    C = mistura(hexa('4a4a52'), hexa('8a8782'), n01(gr * .5 + med * .5 + m2 * .8)); C = mistura(C, hexa('6e5a48'), ss(.3, 1.6, fbm(N, 1.6, 2, 40, seed=114)) * .55); C = mistura(C, hexa('2c2e38'), ss(.75, 1., m) * .45); ve = np.abs(fbm(N, 1.6, 2, 70, seed=115)); C = mistura(C, hexa('c9c2b4'), np.exp(-(ve / .018) ** 2) * ss(.2, 1., fbm(N, 1.5, 1, 9, seed=116)) * .8); C *= (1 + .10 * fino + .06 * (m3 - .5))[..., None] * (.22 + .86 * o)[..., None]
    nx, ny = relevo(h, 95); salva('rocha_cor', C, 84); salva('rocha_rel', np.dstack([nx, ny, n01(h, .3, 99.7)]), 82)


def escorrido(N=1024):
    """Pedra escorrida: calcita que desceu em lençóis; caneluras verticais e degrauzinhos ondulados. Vertical = queda. 1 volta = 6 unidades."""
    x, y = grade(N); w = fbm(N, 1.9, 1, 30, 1, .3, seed=121) * .03; ca = np.cos((x + w) * 6.2832 * 6) * .30 + np.cos((x + w * 1.6) * 6.2832 * 13 + 1.) * .18 + np.cos((x + w * 2) * 6.2832 * 29 + 2.) * .07; ond = fbm(N, 1.7, 2, 40, 1, .8, seed=122) * .30 + ca * .7; q = y * 26 + ond * 1.6; k = q - np.floor(q); deg = (k ** 1.8) * (1 - ss(.90, 1., k)); q2 = y * 71 + ond * 3 + fbm(N, 1.5, 4, 90, seed=123) * .4; k2 = q2 - np.floor(q2); fino = fbm(N, 1., 30, 500, seed=124); h = (.45 * ca + .26 * deg + .07 * k2 + .20 * n01(fbm(N, 1.7, 1, 20, 2., .5, seed=125)) + fino * .010).astype(f4); o = cavidade(h * 2, (2, 6, 18, 40), 1.6)
    C = mistura(hexa('6a5f58'), hexa('b8a890'), n01(ca + deg * .8)); C = mistura(C, hexa('8a5a38'), ss(.4, 1.8, fbm(N, 1.6, 1, 30, 2.2, .3, seed=126)) * .6); C = mistura(C, hexa('4a4a58'), ss(.6, 2., fbm(N, 1.6, 1, 30, 2., .3, seed=127)) * .6); C *= (.25 + .85 * o)[..., None] * (1 + .08 * fino)[..., None]; nx, ny = relevo(h, 42); salva('escorrido_cor', C, 86); salva('escorrido_rel', np.dstack([nx, ny, n01(h, .3, 99.7)]), 86)


TODAS = dict(rocha=rocha, escorrido=escorrido)
if __name__ == '__main__':
    for n in (sys.argv[1:] or TODAS): t = time.time(); TODAS[n](); print(n, round(time.time() - t, 1), 's', flush=True)
