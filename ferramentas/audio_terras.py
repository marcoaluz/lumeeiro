"""Instrumentos e ferramentas de escrita da música das quatro terras (brejo, campo, gruta, copa).

Continua gerar_audio.py: mesmo centro em RÉ, mesmo motivo (Ré Lá Sol Dó Ré'), mesma regra (os chefes o tocam de trás para a frente).
Aqui ficam os timbres novos, a condução de vozes, os ritmos e a mesa de mistura; as peças estão em audio_terras_musica.py.
A mesa acerta cada naipe por volume PERCEBIDO (LUFS), porque ninguém ouviu nada disto ao escrever: o equilíbrio é medido, não achado.
"""
import itertools, re
import numpy as np
import gerar_audio as g
from gerar_audio import *

class _Sorte:  # 'rng' troca a cada grupo (semente); este apelido segue sempre o atual
    def __getattr__(s, k): return getattr(g.rng, k)
rng = _Sorte()

class Faixa(g.Faixa):
    """Trilho em 32 bits: as peças grandes têm quinze trilhos e a máquina é dividida."""
    def __init__(s, n, circ=True): s.b = np.zeros((2, n), np.float32); s.n = n; s.circ = circ

# ------------------------------------------------------------------ harmonia
QUAL = {'': (0, 4, 7), 'm': (0, 3, 7), '7': (0, 4, 7, 10), 'm7': (0, 3, 7, 10), 'M7': (0, 4, 7, 11), 'sus': (0, 5, 7), '7sus': (0, 5, 7, 10), '9': (0, 4, 7, 10, 2), 'm9': (0, 3, 7, 10, 2), 'add9': (0, 4, 7, 2), 'madd9': (0, 3, 7, 2),
    'm6': (0, 3, 7, 9), '6': (0, 4, 7, 9), 'L': (0, 4, 7, 11, 6), '7b9': (0, 4, 7, 10, 1), 'o': (0, 3, 6), 'o7': (0, 3, 6, 9), 'm7b5': (0, 3, 6, 10), 'mM7': (0, 3, 7, 11), '5': (0, 7)}
def cifra(c):
    """'Bbm6/F' -> (classe da fundamental, graus, classe do baixo)."""
    r, q, b = re.match(r'^([A-G][b#]?)([^/]*)(?:/([A-G][b#]?))?$', c).groups(); k = nota(r + '0') % 12; return k, QUAL[q], nota((b or r) + '0') % 12
def classes(c): r, q, _ = cifra(c); return [(r + x) % 12 for x in q]
def prog(txt):
    """'Dm Bb,C A7' -> [(compasso, duração, cifra)]; a vírgula divide o compasso."""
    r = []
    for b, w in enumerate(txt.replace('|', ' ').split()):
        cs = w.split(','); r += [(b + i / len(cs) if i else b, 1 / len(cs), c) for i, c in enumerate(cs)]
    return r
def grave_de(c, lo=31): b = cifra(c)[2]; return lo + (b - lo) % 12
def conduz(P, lo, hi, n=4):
    """Condução de vozes: escolhe, acorde a acorde, a abertura que menos se move e que não deixa a cor de fora."""
    r = []; antes = None
    for _, _, c in P:
        raiz, q, _ = cifra(c); pcs = [(raiz + x) % 12 for x in q]; peso = {p: (1.5 if x == 7 else 2.5 if x == 0 else 7.) for p, x in zip(pcs, q)}; cand = [m for m in range(lo, hi + 1) if m % 12 in pcs]; melhor = None
        for v in itertools.combinations(cand, min(n, len(cand))):
            tem = {m % 12 for m in v}; custo = sum(w for p, w in peso.items() if p not in tem) + sum(3. for a, b in zip(v, v[1:]) if b - a < 2) + sum(1. for a, b in zip(v, v[1:]) if b - a == 2 and a < 57) + sum(.5 * max(0, b - a - 9) for a, b in zip(v, v[1:]))
            custo += .22 * sum(abs(a - b) for a, b in zip(v, antes)) if antes else .1 * abs(np.mean(v) - (lo + hi) / 2)
            if melhor is None or custo < melhor[0]: melhor = (custo, v)
        antes = melhor[1]; r.append(list(antes))
    return r
def leque(c, lo, n=6):
    """Acorde aberto de baixo para cima (fundamental, quinta, e daí todas as notas do acorde): a mão da viola e da harpa."""
    raiz, q, b = cifra(c); x = lo + (b - lo) % 12; r = [x]; pcs = {(raiz + k) % 12 for k in q}; m = x + 5
    while len(r) < n:
        if m % 12 in pcs and (len(r) > 1 or m % 12 != b): r.append(m)
        m += 1
    return r
def no_acorde(c, m):
    """A nota do acorde mais perto de m."""
    p = classes(c); return min((k for k in range(m - 6, m + 7) if k % 12 in p), key=lambda k: abs(k - m))

# ------------------------------------------------------------------ escrita
FORCA = {'X': 1., 'x': .72, 'o': .48, '-': .28}
def bate(F, t0, spb, passo, padrao, som, g_=1., pan=0., solto=4):
    """Ritmo por desenho: 'X..x..o.' (X forte, x médio, o leve, - fantasma, . silêncio)."""
    for k, c in enumerate(padrao.replace(' ', '')):
        if c in FORCA: F.poe((t0 + k * passo) * spb + hum(solto), som(FORCA[c] * rng.uniform(.88, 1.06)), g_, pan)
def canta(F, m, spb, som, g_=1., cedo=.04, pan=0.):
    """Melodia nota a nota num naipe: som(nota, segundos, força)."""
    for t, d, n, v in m: F.poe(t * spb - cedo * SR, som(n, d * spb / SR, v), g_, pan)
CANTOS = []  # (melodia, tempos do compasso, harmonia): a prova confere nota contra acorde
def canto(txt, C, b0=0, v=.8, P=None):
    """Melodia escrita em compassos: cada um tem de fechar exatamente C tempos."""
    r = []
    for b, c in enumerate(txt.split('|')):
        m = mel(c, (b0 + b) * C, v); s = sum(float(w.split(':')[1].rstrip('!')) for w in c.split())
        if abs(s - C) > 1e-6: raise ValueError(f'compasso {b0 + b + 1} com {s} tempos em vez de {C}: {c}')
        r += m
    if P: CANTOS.append((r, C, P))
    return r
def dobra(m, st): return [(t, d, n + st, v) for t, d, n, v in m]
def forte(m, k): return [(t, d, n, min(1., v * k)) for t, d, n, v in m]
def terca(m, escala):
    """Segunda voz caipira: uma terça acima, dentro da escala (lista de classes)."""
    r = []
    for t, d, n, v in m:
        e = sorted(escala, key=lambda p: min((n - p) % 12, (p - n) % 12))[0]; i = escala.index(e); p = escala[(i + 2) % len(escala)]; r.append((t, d, n + (p - n) % 12, v * .8))
    return r
def ecoa(F, atraso, ganho=.45, voltas=5, fc=2600, abre=.5):
    """Eco no compasso, com os lados trocando; num laço ele dá a volta."""
    y = F.b.copy(); z = F.b
    for k in range(1, voltas + 1):
        z = filt(z, fc, 'low', 1) * ganho; z = z * (1 - abre) + z[::-1] * abre; a = int(round(k * atraso))
        if F.circ: y += np.roll(z, a, axis=1)
        elif a < F.n: y[:, a:] += z[:, :-a]
    F.b = y; return F
def mesa(nome, partes, alvo):
    """Cada parte: (nome, sinal, volume percebido em relação ao canto principal). Mostra o que foi medido."""
    y = 0; o = []
    for p, x, d in partes:
        L = lufs(x)
        if L < -90: continue
        y = y + x * db(-20 + d - L); o.append(f'{p} {d:+.0f}')
    print(f'  {nome}: ' + ', '.join(o), flush=True); return y * db(alvo - lufs(y))

# ------------------------------------------------------------------ sopros
def clarinete(ns, d, v=1.0, vib=7, sopro=.05):
    """Clarinete: só harmônicos ímpares no grave (chalumeau, oco e aveludado), mais redondo no agudo."""
    n = int(d * SR); p, e, q = contorno(ns, n, .045, .12, .02, .62, incha=.3); V = np.clip((q - .5) / .8, 0, 1) * (q < 8); w = np.sin(2 * np.pi * np.cumsum(5 + deriva(n, 2, .3)) / SR)
    ph = 2 * np.pi * np.cumsum(hz(p + (V * w * vib + deriva(n, 4, 2.5)) / 100)) / SR; b = e ** 1.2; r = np.clip((p - 64) / 14, 0, 1)
    x = np.sin(ph) + .62 * b * (1 - .5 * r) * np.sin(3 * ph + .2) + .38 * b ** 1.3 * (1 - .65 * r) * np.sin(5 * ph + .6) + .17 * b ** 1.6 * (1 - .7 * r) * np.sin(7 * ph + 1) + .08 * b ** 2 * (1 - .7 * r) * np.sin(9 * ph) + (.03 + .13 * r) * b * np.sin(2 * ph + .4) + (.02 + .05 * r) * b * np.sin(4 * ph)
    at = np.exp(-q * 34) * (q < 8); return e * (x + sopro * (filt(branco(n), 140) * 8 * np.sin(ph) + .5 * banda(branco(n), 1500, 5200) * (.35 + 2.5 * at))) * v
def fagote(ns, d, v=1.0, vib=12):
    """Fagote: serra com os formantes da palheta dupla (perto de 470 e 1150 Hz)."""
    n = int(d * SR); p, e, q = contorno(ns, n, .04, .10, .02, .6, incha=.22); V = np.clip((q - .35) / .6, 0, 1) * (q < 8); w = np.sin(2 * np.pi * np.cumsum(5.4 + deriva(n, 2, .3)) / SR)
    s = g._serra(hz(p + (V * w * vib + deriva(n, 6, 3)) / 100), rng.random()); s = filt(s, 3200, 'low', 1); x = .42 * filt(s, 260) + .05 * s
    for f, k, Q in ((470, 1., 2.2), (1150, .42, 3.6), (2050, .15, 5)): b, a = g._bp(f, Q); x += k * lfilter(b, a, s)
    x += .05 * banda(branco(n), 900, 4200) * np.exp(-q * 40) * (q < 8); return x * e * v * 1.3
def tuba(ms, d, v=.8, a=.03, r=.10):
    x = metais(ms, d, v, a, r, 2, .30); t = np.arange(x.shape[1]) / SR; e = rampa(len(t), a, r); return x + est(sum(np.sin(2 * np.pi * hz(m) * t + 1.2 * np.exp(-t * 30)) + .3 * np.sin(4 * np.pi * hz(m) * t) for m in ms) * e * .42 * v)
def trompas(ms, d, v=.7, a=.06, r=.22): return metais(ms, d, v, a, r, 3, .62)

# ------------------------------------------------------------------ cordas dedilhadas e vidro
def harpa(m, d=2.6, v=.6):
    m = int(m); v = round(v * 6) / 6
    def f():
        t60 = np.clip(3.6 * 2 ** (-(m - 52) / 20), .8, 6); y = corda(m, d, t60, .18 + .42 * v, .32, .5, .10); t = np.arange(len(y)) / SR; return (y / np.abs(y).max() + .35 * np.sin(2 * np.pi * hz(m) * t) * np.exp(-t * 6.9 / t60)) * np.minimum(1, t / .0015) * rampa(len(t), .001, .2) * v
    return guarda(('hp', m, round(d, 2), v), f)
def pizz(ms, d=.75, v=.7):
    """Naipe em pizzicato: três dedos por nota, quase juntos, corpo de caixa."""
    v = round(v * 6) / 6; ms = tuple(int(m) for m in ms)
    def f():
        n = int(d * SR); y = np.zeros((2, n))
        for m in ms:
            for k in range(3):
                x = corda(m + rng.uniform(-.05, .05), d, np.clip(.75 * 2 ** (-(m - 50) / 22), .22, 1.1), .14 + .36 * v, .2, .5, .22); i = int(rng.uniform(0, .010) * SR); y[:, i:] += est(x[:n - i] / np.abs(x).max(), rng.uniform(-.7, .7), .5)
        z = y * 1.
        for fc, k, Q in ((230, .5, 3), (520, .5, 3.5), (1100, .3, 4)): b, a = g._bp(fc, Q); z += k * lfilter(b, a, y, axis=-1)
        return z * v * rampa(n, .001, .12) / len(ms) ** .5
    return guarda(('pz', ms, round(d, 2), v), f)
def rasgado(ns, d=.5, v=.7, desce=True):
    """Viola rasgada: a mão varre todas as cordas."""
    v = round(v * 6) / 6; ns = tuple(int(x) for x in (ns if desce else ns[::-1]))
    def f():
        n = int(d * SR); y = np.zeros(n); q = .0085 if desce else .006
        for k, m in enumerate(ns): x = viola(m, max(.3, d), min(1., v * (1 - .05 * k))); i = int(k * q * SR); y[i:] += x[:n - i]
        return y / len(ns) ** .6 * rampa(n, .001, .10) + .10 * v * np.pad(banda(branco(int(.05 * SR)), 1800, 7000) * np.exp(-T(.05) * 60), (0, n - int(.05 * SR)))
    return guarda(('rg', ns, round(d, 2), v, desce), f)
def _parciais(m, d, v, ps, ataque=.0012, bate_=0.):
    t = T(d); f = hz(m); x = np.zeros(len(t))
    for r, a, t60 in ps:
        if f * r < 17000: x += a * np.sin(2 * np.pi * f * r * t + r) * np.exp(-6.9 * t / t60) * (1 + bate_ * np.sin(2 * np.pi * (1.1 + .37 * r) * t))
    return x * v * np.minimum(1, t / ataque) * rampa(len(t), .0008, min(.25, d * .3))
def taca(m, d=2.6, v=.6):
    """Taça de cristal tocada com a unha."""
    m = int(m); v = round(v * 6) / 6; k = 2 ** (-(m - 72) / 26); return guarda(('tc', m, round(d, 2), v), lambda: _parciais(m, d, v, ((1, 1, 3.2 * k), (2.0, .10, 1.5 * k), (2.756, .22 * v, 1.1 * k), (4.25, .14 * v, .5 * k), (6.6, .06 * v, .22 * k)), .0014, .12))
def celesta(m, d=1.6, v=.6): m = int(m); v = round(v * 6) / 6; return guarda(('ce', m, round(d, 2), v), lambda: _parciais(m, d, v, ((1, 1, 1.5 * 2 ** (-(m - 72) / 30)), (2.0, .16, .9), (3.98, .22 * v, .4), (9.6, .05 * v, .12)), .0012))
def sino(m, d=5., v=.7):
    """Sino tubular: a nota que se ouve nasce dos parciais 2:3:4 dela mesma."""
    m = int(m); v = round(v * 6) / 6; return guarda(('si', m, round(d, 2), v), lambda: _parciais(m, d, v, ((.5, .22, 6.), (1, .75, 5.5), (2, 1., 4.2), (3.0, .62 * (.4 + .6 * v), 3.0), (4.16, .42 * v, 2.0), (5.43, .30 * v, 1.3), (6.79, .20 * v, .8), (8.21, .12 * v, .5)), .0016, .10) * .6 + .12 * v * np.pad(casca(1300, .1, .6, .3), (0, len(T(d)) - len(T(.1)))))
def vidro(ms, d, v=.6, a=.9, r=1.6):
    """Harmônica de vidro: dedo molhado na borda. Senoides que batem de leve e um fio de atrito."""
    n = int(d * SR); e = rampa(n, a, r); y = np.zeros((2, n)); t = np.arange(n) / SR
    for m in ms:
        for k in range(3):
            ph = 2 * np.pi * np.cumsum(hz(m + rng.uniform(-.05, .05) + deriva(n, 3, .025))) / SR + rng.uniform(0, 6); x = (np.sin(ph) + .13 * np.sin(2 * ph) + .05 * np.sin(3 * ph)) * (1 + .22 * np.sin(2 * np.pi * rng.uniform(3.2, 5.2) * t + k)); y += est(x, rng.uniform(-.9, .9), .33)
    return (y + .010 * np.stack([banda(branco(n), 2500, 7000) for _ in range(2)]) * len(ms) ** .5) * e * v / len(ms) ** .5
def tremolo(ms, d, v=.6, a=.3, r=.4, brilho=3600):
    """Cordas em tremolo de arco (cada lado com o seu tremor)."""
    x = cordas(ms, d, v, a, r, brilho, 5, 4); n = x.shape[1]
    for c in range(2): x[c] *= .45 + .55 * np.abs(np.sin(np.pi * np.cumsum(12.5 + deriva(n, 6, .8)) / SR + c)) ** .8 * 1.3
    return x
def curtinha(ms, v=.7, d=.15, brilho=4200): return guarda(('sp', tuple(int(m) for m in ms), round(v * 6), round(d, 2), brilho), lambda: cordas(ms, d, max(1 / 6, round(v * 6) / 6), .007, .06, brilho, 5, 0), 4)

# ------------------------------------------------------------------ percussão
def timpano(m, v=.8): v = round(v * 6) / 6; return guarda(('ti', int(m), v), lambda: membrana(hz(m), 1.9, .06, 30, ((1, 1, 1), (1.504, .55, .7), (1.742, .14, .4), (2.0, .34, .5), (2.494, .16, .35), (3.0, .08, .25)), 1.7, .22 * v, 500 + 900 * v, v))
def platinela(d=.16, v=.6, t60=.12):
    n = int(d * SR); t = np.arange(n) / SR; y = np.zeros(n)
    for _ in range(26): i = int(rng.exponential(.006) * SR); f = rng.uniform(4200, 11000); u = t[:max(1, n - i)]; y[i:i + len(u)] += (rng.uniform(.2, 1) * np.sin(2 * np.pi * f * u + rng.uniform(0, 6)) * np.exp(-6.9 * u / (t60 * rng.uniform(.5, 1.4))))[:n - i]
    return filt(y, 9500, 'low', 1) * v * .13
def pandeiro(tp='p', v=.6):
    """g: polegar no couro; t: tapa; p: só platinelas."""
    v = max(1, round(v * 6)) / 6
    def f():
        if tp == 'g': return junta(.4, (0, membrana(108, .4, .16, 34, t60=.34, pele=.25, fc=1500, v=v)), (.002, platinela(.2, v * .35)))
        if tp == 't': return junta(.25, (0, banda(branco(int(.12 * SR)), 600, 3600) * np.exp(-T(.12) * 55) * .5 * v), (0, membrana(255, .2, .1, 40, t60=.13, pele=.2, fc=3500, v=v * .5)), (.001, platinela(.2, v * .8, .10)))
        return platinela(.16, v)
    return guarda(('pd', tp, v), f, 5)
def triangulo(v=.6, aberto=False):
    v = max(1, round(v * 6)) / 6; return guarda(('tr', v, aberto), lambda: sum(a * np.sin(2 * np.pi * f * T(.5 if aberto else .09) + f) * np.exp(-T(.5 if aberto else .09) * q) for f, a, q in ((3960, 1, 8 if aberto else 60), (5210, .6, 10 if aberto else 70), (7430, .5, 12 if aberto else 80), (9870, .25, 16 if aberto else 90))) * v * .3 * rampa(len(T(.5 if aberto else .09)), .001, .02))
def zabumba(v=.8, vara=False):
    v = max(1, round(v * 6)) / 6
    if vara: return guarda(('zv', v), lambda: junta(.2, (0, banda(branco(int(.08 * SR)), 900, 4200) * np.exp(-T(.08) * 70) * .5 * v), (0, membrana(210, .2, .1, 40, t60=.12, pele=.2, fc=3500, v=v * .4))))
    return guarda(('zb', v), lambda: membrana(66, .55, .38, 28, t60=.42, pele=.28, fc=900, v=v))
def reco(v=.6, d=.22, f=780):
    """Reco-reco de bambu, a garganta seca do brejo."""
    v = max(1, round(v * 6)) / 6
    def h():
        n = int(d * SR); y = np.zeros(n); t = .0; k = 0
        while t < d - .03: i = int(t * SR); c = casca(f * rng.uniform(.94, 1.06), .03, .6 + .4 * np.sin(np.pi * t / d), .5); y[i:i + len(c)] += c[:n - i]; k += 1; t += .0125 * (1 - .25 * t / d)
        return y * v * .5
    return guarda(('rc', v, round(d, 2), f), h)
def bigorna(m, v=.6): return guarda(('lg', int(m), round(v * 6)), lambda: _parciais(m, .3, max(.1, v), ((1, .8, .10), (2.7, .4, .05), (5.1, .2, .03)), .0006) + casca(1700, .3, .25 * v, .8)[:int(.3 * SR)])  # col legno: madeira do arco na corda
def coaxo(tp, st=0.):
    """O sapo da mata, em outra altura (st semitons)."""
    def f():
        x = g.sapo(tp); q = 2 ** (st / 12); return np.interp(np.arange(0, len(x) - 1, q), np.arange(len(x)), x)
    return guarda(('sa', tp, st), f)
def sussurro(d=2.5, silabas=6):
    """Vozes sem voz: ar moldado em vogais e chiados. Não diz nada, mas parece que diz."""
    n = int(d * SR); y = np.zeros(n); t = .05
    for _ in range(silabas):
        L = rng.uniform(.12, .38); m = int(L * SR); i = int(t * SR)
        if i + m >= n: break
        u = np.arange(m) / m; e = np.sin(np.pi * u ** .7) ** 1.2; a, b = [((620, 1100), (380, 850), (330, 2100), (480, 1700))[int(rng.integers(4))] for _ in range(2)]; r = branco(m)
        s = svf(r, a[0] + (b[0] - a[0]) * u, 5, 1) + .7 * svf(r, a[1] + (b[1] - a[1]) * u, 7, 1) + (.35 * banda(branco(m), 3200, 7500) * np.exp(-u * 7) if rng.random() < .55 else 0); y[i:i + m] += s * e * rng.uniform(.5, 1); t += L * rng.uniform(.7, 1.1) + (rng.uniform(.1, .3) if rng.random() < .3 else 0)
    return y
def sopro_mar(n, circ=True, fundo=.25):
    """Vento da copa: ondas largas, dos dois lados."""
    raj = np.clip(1 + g.deriva_circ(n, 11, .5), .1, 2.6); return np.stack([ruido_circ(n, lambda f: sino_f(f, 260, 1.4)) * raj + fundo * ruido_circ(n, lambda f: sino_f(f, 1500, 1.)) * raj ** 2 for _ in range(2)])

EQ_CLAR = ((380, -1.5, .8), ('high', 110), ('low', 8000, 1)); EQ_FAG = ((250, 1., .8), ('high', 55)); EQ_HARPA = ((180, -3, .8), ('high', 60), (3000, 1.5, .8)); EQ_VIDRO = (('high', 240), (2600, -2, .8), ('low', 7500, 1)); EQ_SINO = (('high', 130), (900, -2, 1.), ('low', 7500, 1)); EQ_METAL = ((350, -2, .8), ('high', 50)); EQ_TAMB = (('high', 30),); EQ_PZ = ((300, 1.5, .8), ('high', 60), ('low', 6500, 1))
def ir_brejo(): return ir_mata(2.8, 1.9, 2.4, .5, .3, 21)      # névoa: abafa cedo
def ir_campo(): return ir_mata(2.0, .9, 1.4, .8, .25, 22)      # céu aberto: quase seco
def ir_gruta(): return ir_mata(6.0, 3.4, 5.2, 2.2, .5, 23)     # pedra: comprida e fria
def ir_copa(): return ir_mata(4.6, 2.4, 3.8, 1.5, .9, 24)      # acima das nuvens: larga
