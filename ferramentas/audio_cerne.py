"""O som do Cerne e da história do Breu: a quinta terra, o chefe final em três camadas, as músicas de cena, o ambiente e os efeitos.

Uso:   python3 ferramentas/audio_cerne.py                  (tudo)
       python3 ferramentas/audio_cerne.py voo_cerne pisco  (só estes grupos)
       python3 ferramentas/audio_cerne.py --lista | --prova
Também responde por ferramentas/gerar_audio.py, como as outras terras.

IDEIA MUSICAL: três temas e uma linha só
  O herói     é o motivo de sempre: Ré Lá Sol Dó Ré'. Sem terça.
  A colônia   é uma cantiga de ninar em três por quatro, na caixinha de música: Lá | Fá# Mi Dó# Lá | Mi Ré Si Sol | Ré Dó ...
              Em maior ela tem Fá#, no Cerne tem Fá natural: muda uma nota e a casa fica vazia.
  O Breu      desce de meio em meio tom: Ré Dó# Dó Si Sib Lá Sol# . Essa descida É O BAIXO da cantiga, arrancado dela.
O tema do herói, ao dobro do tempo, cabe por cima da cantiga e do baixo, nota contra nota (HERA sobre COLA): o Dó natural que sempre
pareceu estranho no motivo é o baixo da cantiga passando. Por isso os três brigam no chefe e só se encaixam no epílogo.
O Pisco     são as duas primeiras notas do herói, agudas e curtas: Ré Lá. Ele chama; quem responde Sol Dó Ré é o herói.
No sacrifício a flauta para no Dó. O Ré que falta é a primeira nota do epílogo.
"""
import sys
from audio_terras import *
from audio_terras_musica import cauda
from audio_terras_sons import mais, bolha, espuma, gotejo, terra_, chocalha, zune, estilhaco, subindo, gira, faisca, varia, ronco, _pingo
import gerar_audio as g

def salvar(nome, x, pico=None, q=1.7, **k):
    """O mesmo de sempre, um degrau mais leve: o Cerne inteiro cabe em 9 MB."""
    g.salvar(nome, x, pico, q, **k)
PESO = {'base': 1.3, 'impulso': .6, 'furia': .8, 'ultima': 1.2}  # qualidade do ogg por camada

_Faixa = Faixa
class Faixa(_Faixa):
    """Trilho que se desfaz ao ser fechado: o epílogo tem vinte e a máquina é dividida."""
    def fecha(s, *a, **k): y = _Faixa.fecha(s, *a, **k).astype(np.float32); s.b = np.zeros((2, 0), np.float32); return y
def arma(n, k): return [Faixa(n) for _ in range(k)]

# ------------------------------------------------------------------ andamento
def fixo(spb): return lambda b: np.asarray(b, float) * spb
class Regente:
    """Tempo que respira: pontos [(tempo, batidas por minuto)]; para = [(tempo, segundos a mais)] segura antes daquele tempo. 'crava' = (tempo, segundo) acerta a escala toda."""
    def __init__(s, pontos, para=(), crava=None):
        s.q = np.arange(0, pontos[-1][0] + 24, 1 / 48); d = 60 / np.interp(s.q, *zip(*pontos)) / 48
        for b, seg in para: i = int(round(b * 48)); k = min(i, 60); u = np.arange(k) + 1.; d[i - k:i] += seg * u / u.sum()
        s.x = np.concatenate([[0], np.cumsum(d)[:-1]])
        if crava: s.x *= crava[1] / np.interp(crava[0], s.q, s.x)
    def __call__(s, b): return np.interp(b, s.q, s.x) * SR
    def tempo_de(s, seg): return float(np.interp(seg, s.x, s.q))

# ------------------------------------------------------------------ escrita com fôlego
def frases(m):
    r = []; f = []
    for x in m:
        if f and x[0] - (f[-1][0] + f[-1][1]) > .01: r.append(f); f = []
        f.append(x)
    return r + [f] if f else r
def expressa(m, arco=.22, alto=.014, base=1.):
    """Dinâmica de quem canta: cada frase incha até dois terços e assenta; nota aguda pede mais ar."""
    r = []
    for f in frases(m):
        a, b = f[0][0], f[-1][0] + f[-1][1]; md = np.mean([x[2] for x in f])
        for t, d, n, v in f: u = (t + d * .4 - a) / max(1e-6, b - a); r.append((t, d, n, float(np.clip(v * base * (1 - arco + arco * np.sin(np.pi * u ** 1.25) * 1.25 + alto * (n - md)), .08, 1.))))
    return r
def respira(m, tempos, ar=.16):
    """Tira um tico das notas que acabam nesses tempos: ali se toma ar."""
    return [(t, d - ar if any(abs(t + d - x) < .01 for x in tempos) else d, n, v) for t, d, n, v in m]
def cantaR(F, m, R, som, g_=1., cedo=.04, pan=0., solto=0):
    for t, d, n, v in m: F.poe(R(t) - cedo * SR + (hum(solto) if solto else 0), som(n, float(R(t + d) - R(t)) / SR, v), g_, pan)
def linhaR(F, inst, m, R, g_=1., pan=0., sobra=.3, solto=10, **k):
    for f in frases(m):
        i = R(f[0][0]); ns = [(float(R(t) - i) / SR, float(R(t + d) - R(t)) / SR, n, v) for t, d, n, v in f]; F.poe(i + hum(solto), inst(ns, ns[-1][0] + ns[-1][1] + sobra, **k), g_, pan)
def padR(F, P, V, C, R, forca, som, g_=1., cedo=.2, sobra=.6):
    for (b, d, _), v in zip(P, V): F.poe(R(b * C) - cedo * SR, som(v, float(R((b + d) * C) - R(b * C)) / SR + sobra, forca(b) if callable(forca) else forca), g_)
def bateR(F, t0, R, passo, padrao, som, g_=1., pan=0., solto=4):
    for k, c in enumerate(padrao.replace(' ', '')):
        if c in FORCA: F.poe(R(t0 + k * passo) + hum(solto), som(FORCA[c] * rng.uniform(.88, 1.06)), g_, pan)
def de(m, a, b): return [x for x in m if a <= x[0] < b]

# ------------------------------------------------------------------ os temas
def COLA(t='F#'): return f'{t}5:2 E5:1 | C#5:2 A4:1 | E5:2 D5:1 | B4:2 G4:1 | D5:2 C5:1 | A4:1 D5:1 {t}5:1 | G#5:2 E5:1 | A5:2 A4:1'
def COLB(t='F#'): return f'{t}5:2 E5:1 | E5:1 C#5:1 A5:1 | A5:2 G5:1 | G5:2 D5:1 | Bb5:2 A5:1 | A5:1 {t}5:1 D5:1 | G5:1 {t}5:1 E5:1 | D5:3'
def HERA(t='F#'): return f'D5:3 | A5:1 G5:2 | C6:2 D6:1 | D6:2 B5:1 | D6:1 Bb5:1 G5:1 | {t}5:1 A5:1 D6:1 | E6:2 B5:1 | C#6:1 E6:1 A5:1'
def HERB(t='F#'): return f'D5:3 | A5:1 G5:2 | C6:2 D6:1 | D6:2 G6:1 | G6:2 D6:1 | A5:1 D6:1 {t}6:1 | E6:2 C#6:1 | D6:3'
def HARA(d='D'): return f'{d} A7/C# Am7/C G/B Gm/Bb {d}/A E7/G# A7 '
def HARB(d='D'): return f'{d} A7/C# Am7/C G/B Gm/Bb {d}/A A7sus {d} '

# ------------------------------------------------------------------ instrumentos novos
def ir_cerne(): return ir_mata(4.8, 3.4, 2.7, .7, .35, 41)     # madeira oca: o grave demora a morrer, o agudo a parede bebe
def ir_cerne_curta(): return ir_mata(2.9, 2.0, 1.8, .8, .2, 42)
def ir_manha(): return ir_mata(4.2, 2.1, 3.3, 1.5, .4, 43)
def caixinha(m, d=2.4, v=.6, torta=0.):
    """Caixinha de música: dente de aço preso numa ponta (parciais 1 : 6,27 : 17,5), o estalo do pino e a tábua embaixo. 'torta' em semitons."""
    m = round(float(m) + torta, 2); v = max(1, round(v * 6)) / 6; k = 2 ** (-(m - 78) / 22)
    def f():
        x = _parciais_c(m, d, v, ((1, 1, 2.3 * k), (1.003, .35, 1.7 * k), (2.0, .10, .9 * k), (3.01, .035, .5 * k), (6.27, .10 * v, .16), (9.8, .03 * v, .07)))
        return x + .07 * v * np.pad(casca(2300, .03, 1., .35), (0, max(0, len(x) - int(round(.03 * SR)))))[:len(x)] + .10 * v * np.pad(casca(560, .09, 1., .05), (0, max(0, len(x) - int(round(.09 * SR)))))[:len(x)]
    return guarda(('cxm', m, round(d, 2), v), f)
def _parciais_c(m, d, v, ps):
    t = T(d); f = hz(m); x = np.zeros(len(t))
    for r, a, t60 in ps:
        if f * r < 15000: x += a * np.sin(2 * np.pi * f * r * t + r) * np.exp(-6.9 * t / t60)
    return x * v * np.minimum(1, t / .0011) * rampa(len(t), .0008, min(.25, d * .3))
def dente(v=.5): v = max(1, round(v * 6)) / 6; return guarda(('dt', v), lambda: junta(.14, (0, casca(1850, .06, v, .5)), (0, casca(430, .12, .8 * v, .1)), (0, _parciais_c(83.4, .1, .18 * v, ((1, 1, .05),)))), 5)  # dente quebrado: o pino passa e não canta
def catraca(v=.4): v = max(1, round(v * 6)) / 6; return guarda(('ctr', v), lambda: junta(.05, (0, casca(3100, .025, v, .4)), (.009, casca(2300, .03, .6 * v, .3))), 6)
def oco(m, v=.8, d=.9):
    """Tronco escavado (tambor de fenda): duas línguas de madeira sobre um vão; a nota é curta e o vão responde."""
    v = max(1, round(v * 6)) / 6; m = round(float(m), 1)
    def f():
        t = T(d); f0 = hz(m); x = np.sin(2 * np.pi * np.cumsum(f0 * (1 + .05 * np.exp(-t * 50))) / SR) * np.exp(-t * 6.9 / .55) + .5 * np.sin(2 * np.pi * f0 * 1.51 * t + .4) * np.exp(-t * 6.9 / .22) + .22 * v * np.sin(2 * np.pi * f0 * 2.83 * t) * np.exp(-t * 6.9 / .10)
        return (x + .20 * v * np.pad(casca(880, .1, 1., .5), (0, len(t) - int(round(.1 * SR)))) + .30 * filt(branco(len(t)), 420) * np.exp(-t * 40)) * v * np.minimum(1, t / .0013) * rampa(len(t), .001, .1) * .8
    return guarda(('oc', m, v, d), f)
def osso(v=.7):
    """Dois ossos: seco, claro, sem nota."""
    v = max(1, round(v * 6)) / 6; return guarda(('os', v), lambda: junta(.16, (0, casca(rng.uniform(1250, 1450), .10, v, .55)), (.007, casca(rng.uniform(1900, 2250), .08, .55 * v, .4)), (0, grave(420, 240, .05, 50, .4 * v))), 6)
def quitina(v=.8, f=520):
    """Placa de casca grande batendo em placa: o tambor do Breu."""
    v = max(1, round(v * 6)) / 6; return guarda(('qt', v, f), lambda: junta(.5, (0, casca(f * rng.uniform(.95, 1.05), .30, v, .9)), (.004, casca(f * 1.9, .14, .5 * v, .7)), (0, grave(150, 58, .40, 13, 1.0 * v, 26)), (.012, casca(f * .62, .28, .5 * v, .3))), 5)
def prato(d=2.4, v=.6, sobe=False):
    """Pratos macios, sem ponta: ruído em faixas e parciais que não casam, fechados em 8 kHz."""
    n = int(d * SR); t = np.arange(n) / SR; e = (curva(n, ((0, 0), (.55, .22), (.96, 1), (1, 0))) if sobe else np.minimum(1, t / .004) * np.exp(-t * 3.2 / d)); y = np.zeros((2, n))
    for c in range(2):
        y[c] = banda(branco(n), 2200, 7000) * .55 * e ** 1.2 + banda(branco(n), 700, 2400) * .22 * e
        for _ in range(26): f = rng.uniform(900, 6800); y[c] += .05 * np.sin(2 * np.pi * f * t + rng.uniform(0, 6)) * e ** (1 + f / 6000)
    return filt(y, 7500, 'low', 1) * v
def naipe(ns, d, v=1., vozes=9, brilho=3300, vib=15, abre=1., porta=.055, a=.10, r=.32, liga=.80):
    """Naipe de arcos cantando ligado: cada arco com o seu portamento, vibrato e atraso; o brilho segue a força."""
    n = int(d * SR); y = np.zeros((2, n)); em = np.zeros(n); t = np.arange(n) / SR
    for k in range(vozes):
        j = rng.normal(0, .011, len(ns) + 1); js = []
        for i, (q, dd, m, w) in enumerate(ns): a0 = max(0., q + j[i]); lig = i + 1 < len(ns) and ns[i + 1][0] - (q + dd) < .02; js.append((a0, max(.04, (q + dd + (j[i + 1] if lig else 0)) - a0), m, w))
        p, e, q = contorno(js, n, a * rng.uniform(.8, 1.25), r, porta * rng.uniform(.6, 1.3), liga, .03, .26); V = np.clip((q - .16) / .4, 0, 1) * (q < 8); w = np.sin(2 * np.pi * np.cumsum(rng.uniform(5.0, 6.1) + deriva(n, 2, .3)) / SR + rng.uniform(0, 6))
        s = g._serra(hz(p + (V * w * vib + rng.uniform(-7, 7) + deriva(n, 3, 2.5)) / 100), rng.random()) * e; pan = ((k / max(1, vozes - 1) * 2 - 1) * .6 + rng.uniform(-.4, .4)) * abre; y += est(s, float(np.clip(pan, -1, 1)), .42); em += e / vozes
    fc = 320 + brilho * (.18 + .82 * em ** 1.15) * (.55 + .45 * v); y = np.stack([svf(y[c] + .02 * branco(n) * em, fc, .66) for c in range(2)]); y += .12 * filt(y, 2500, 'high', 1); return y * v / vozes ** .5
def coral(ns, d, v=1., vozes=9, vib=20, porta=.075, abre=1., escuro=0.):
    """Coro ligado, em vocalise: a boca abre com a força ('u' > 'o' > 'a')."""
    n = int(d * SR); y = np.zeros((2, n)); em = np.zeros(n)
    for k in range(vozes):
        j = rng.normal(0, .018, len(ns) + 1); js = []
        for i, (q, dd, m, w) in enumerate(ns): a0 = max(0., q + j[i]); lig = i + 1 < len(ns) and ns[i + 1][0] - (q + dd) < .02; js.append((a0, max(.05, (q + dd + (j[i + 1] if lig else 0)) - a0), m, w))
        p, e, q = contorno(js, n, .16, .45, porta * rng.uniform(.7, 1.3), .82, .03, .3); V = np.clip((q - .25) / .6, 0, 1) * (q < 8); w = np.sin(2 * np.pi * np.cumsum(rng.uniform(4.8, 5.8) + deriva(n, 2, .3)) / SR + rng.uniform(0, 6))
        y += est(g._serra(hz(p + (V * w * vib + rng.uniform(-10, 10) + deriva(n, 4, 6)) / 100), rng.random()) * e, rng.uniform(-.95, .95) * abre, .35); em += e / vozes
    y = filt(y, 1300, 'low', 1) + .05 * np.stack([branco(n), branco(n)]) * em; a = np.clip((em - .45) / .4, 0, 1) * (1 - escuro); z = 0
    for vg, w in (('a', a), ('o', np.clip(em / .45, 0, 1) * (1 - a)), ('u', (1 - np.clip(em / .45, 0, 1)) * (1 - a) + .15)):
        for f, k, Q in VOGAL[vg]: b, A = g._bp(f, Q); z = z + k * w * lfilter(b, A, y, axis=-1)
    return z * v * 3.4 / vozes ** .5
def trompa(ns, d, v=1., vozes=3, brilho=.7, vib=6):
    """Trompas em uníssono, ligadas: o metal só acende quando a frase cresce."""
    n = int(d * SR); y = np.zeros((2, n)); em = np.zeros(n)
    for k in range(vozes):
        p, e, q = contorno([(max(0, a + rng.normal() * .008), b, m, w) for a, b, m, w in ns], n, .085, .28, .04, .66, .04, .2); V = np.clip((q - .5) / .6, 0, 1) * (q < 8); s = g._serra(hz(p + (V * vib * np.sin(2 * np.pi * 5.1 * np.arange(n) / SR + k) + rng.uniform(-5, 5) + deriva(n, 4, 3)) / 100), rng.random()); y += est(s * e, rng.uniform(-.5, .5), .5); em += e / vozes
    fc = 200 + (420 + 2500 * v * brilho) * em ** 1.5; y = np.stack([svf(svf(y[c], fc, .8), fc * 1.6, .6) for c in range(2)]) / vozes ** .5; return np.tanh(y * 1.5 * v) * .75
def rugido(ms, d, v=.9, vg='o'):
    """Coro de homens no fundo do peito, com a oitava de baixo raspando."""
    y = coro(ms, d, v, vg, .06, min(.35, d * .4), 7, .06, 12); n = y.shape[1]; t = np.arange(n) / SR; e = rampa(n, .05, min(.3, d * .4))
    for m in ms[:1]: y = y + est(svf(g._serra(hz(m - 12) * (1 + deriva(n, 25, .008)), rng.random()), 420 + 260 * np.sin(np.pi * np.minimum(1, t / d)), 1.4) * e * .35 * v)
    return y
def coracao(v=1.): return junta(.62, (0, grave(72, 42, .36, 13, v, 22)), (0, .4 * grave(150, 90, .2, 22, v, 30)), (.27, grave(66, 40, .34, 14, .66 * v, 22)), (.27, .3 * grave(140, 85, .2, 22, .66 * v, 30)))
EQ_CX = (('high', 380), (2600, -1.5, .8), ('low', 9000, 1)); EQ_OCO = (('high', 45), (380, 1.5, .8)); EQ_NAIPE = ((330, -2.5, .8), ('high', 90), (4800, 1., .7)); EQ_CELLO = ((260, 1., .8), ('high', 55))
def camadas3(tema, d):
    """As camadas de um tema: o MESMO ganho limitador (o da soma) para todas; a soma sem a última também é conferida."""
    soma = sum(d.values()); p = np.abs(soma).max(); t = db(-3); m = np.abs(soma).max(0); red = 20 * np.log10(max(1e-9, (np.abs(limitar(soma, -3, True)) + 1e-9).max() / p)); print(f'  {tema}: soma {lufs(soma):.1f} LUFS, pico {20 * np.log10(p):.1f} dBFS, tempo acima do teto {100 * (m > t).mean():.2f}%')
    r = limitar(soma, -3, True); gan = np.where(np.abs(soma).max(0) > 1e-6, np.abs(r).max(0) / np.maximum(1e-6, np.abs(soma).max(0)), 1.)
    for k, x in d.items(): salvar(f'mus_{tema}_{k}', x * gan, q=PESO[k])

# ================================================================== MÚSICA: O CERNE
def toca_caixa(F, m, R, doente=(), g_=1., pan=.12, d=2.6, oitava=0):
    """Toca a cantiga dente a dente. 'doente' tem uma letra por nota: . canta, m mudo, t torto, g gago, a atrasado."""
    for i, (t, dd, n, v) in enumerate(m):
        s = doente[i] if i < len(doente) else '.'; p = R(t) + hum(4)
        if s == 'm': F.poe(p, dente(v), .9 * g_, pan); continue
        if s == 't': F.poe(p + .035 * SR, caixinha(n + oitava, d * .6, v * .75, rng.choice([-1, 1]) * rng.uniform(.28, .42)), g_, pan); continue
        if s == 'g':
            for k, (dt, w) in enumerate(((0, .55), (.17, .4), (.33, .8))): F.poe(R(t + dt) + hum(5), caixinha(n + oitava, d if k == 2 else .3, v * w), g_, pan)
            continue
        if s == 'a': p = R(t + .16)
        F.poe(p, caixinha(n + oitava, d, v), g_, pan)

def m_voo_cerne():
    """A casa vazia. O baixo do Breu desce sozinho; uma caixinha quebrada tenta lembrar a cantiga e, no fim da volta, por oito compassos, lembra inteira, em maior."""
    spb = 33000; C = 3; N = 32 * C * spb; R = fixo(spb); ir = ir_cerne(); cx, gv, co, bx, oc, cl, vc, hp, tp, vd, es, me = arma(N, 12); pz, mb, tb, os_, ce, tr = arma(N, 6)
    P = prog(HARA('Dm') + HARB('Dm') + 'Bb F/A Gm Dm/F EbM7 Bb/D C#o7 A7 ' + HARA('D')); V = conduz(P, 50, 70); G = conduz(P, 40, 58, 3)
    K1 = canto(COLA('F'), C, 0, .72, P); K2 = canto(COLB('F'), C, 8, .75, P); K4 = expressa(canto(COLA(), C, 24, .85, P), .15)
    toca_caixa(cx, dobra(K1, 12), R, '.mtm..mg.t..mt.a' + 'g'); toca_caixa(cx, dobra(K2, 12), R, '..t...m..g.....t..a'); toca_caixa(cx, dobra(K4, 12), R, '')
    for b, pat in ((16, '. . g'), (18, 'g . m'), (20, '. m g'), (22, 'm g .')):  # travou num dente só
        for k, q in enumerate(pat.split()): toca_caixa(cx, [(b * C + k, 1, nota('A6') if b < 22 else nota('E6'), .38)], R, q, .9)
    toca_caixa(cx, [(23 * C + 2, 1, nota('A5'), .6)], R)
    for b in range(24):  # a catraca anda, falha, para
        for k in range(6):
            if (b < 8 and rng.random() < .55) or (8 <= b < 16 and rng.random() < .8) or (16 <= b < 24 and rng.random() < .3): cx.poe(R(b * C + k * .5) + hum(9), catraca(.3), .5, .12)
    H2 = respira(expressa(canto(HERB('F').replace('E6:2 C#6:1', 'E6:3'), C, 8, .8, P)), (15 * C - 0, 12 * C)); linhaR(cl, clarinete, dobra(H2, -12), R, 1., -.15)
    B3 = respira(expressa(canto('D4:1.5 A4:.5 G4:1 | C5:2 A4:1 | Bb4:1.5 G4:.5 D4:1 | F4:3 | G4:1.5 D5:.5 C5:1 | Bb4:2 F4:1 | E4:1 G4:1 Bb4:1 | A4:3', C, 16, .9, P)), (18 * C, 20 * C, 22 * C)); linhaR(vc, naipe, dobra(B3, -12), R, 1., -.2, vozes=6, brilho=2000, vib=17)
    linhaR(vc, naipe, respira(expressa(canto('-:3 | -:3 | -:3 | -:2 D3:1 | G3:1.5 F3:.5 D3:1 | F3:3 | E3:2 D3:1 | C#3:3', C, 0, .55, P)), ()), R, .9, -.2, vozes=5, brilho=1500)
    H4 = respira(expressa(canto(HERA(), C, 24, .85, P)), (28 * C, 30 * C)); linhaR(tp, trompa, dobra(H4, -12), R, 1., -.1); linhaR(me, naipe, dobra(K4, 0), R, 1., .1, vozes=8, brilho=2600)
    forca = lambda b: .30 + .02 * (b % 8) + (.06 if 8 <= b < 16 else .10 if 16 <= b < 24 else .16 if b >= 24 else 0)
    padR(co, P, V, C, R, forca, lambda v, d, f: cordas(v if f > .4 else v[:3], d, f, 1., 1.1, 1300 if f < .46 else 2000, 4, 8), sobra=.9, cedo=.3)
    padR(gv, P[2:], G[2:], C, R, lambda b: .5 + .02 * (b % 8) + .1 * (b >= 16), lambda v, d, f: coro(v, d, f, 'u' if f < .6 else 'o', .8, .9, 6, .06, 14), sobra=.8, cedo=.25)
    for (b, d, c), v in zip(P, V):
        i = b * C; r = grave_de(c, 32); L = leque(c, 50, 8); s4 = b >= 24
        bx.poe(R(i) - .05 * SR, baixo(r, C * spb / SR + .35, .62 + .08 * (b >= 16)), 1.)
        for t, m, w in ((0, r + 12, .7), (2.5, r + 19 if (r + 7) % 12 in classes(c) else r + 12, .35)) if b % 2 == 0 else ((0, r + 12, .5), (1.5, r + 12, .25)): oc.poe(R(i + t) + hum(8), oco(m, w), 1., -.3 if t else .1)
        if s4 or b in (11, 15):
            for k, j in enumerate((0, 2, 3, 4, 5, 4) if b % 2 == 0 else (0, 2, 4, 6, 5, 3)): hp.poe(R(i + k * .5) + hum(8), harpa(L[j], 2.8, (.5 if k == 0 else .36) * rng.uniform(.88, 1.1)), 1., -.4 + .13 * k)
        # impulso: madeira que anda, em seis por oito por cima do três por quatro
        for k in range(6): pz.poe(R(i + k * .5) + hum(5), pizz([L[(0, 2, 3, 1, 3, 2)[k]]] + ([L[0] - 12] if k == 0 and L[0] - 12 >= 33 else []), .6, .72 if k in (0, 3) else .42), 1., -.15)
        for k in range(12):
            if k in (0, 3, 5, 6, 9, 10): mb.poe(R(i + k * .25) + hum(5), marimba(no_acorde(c, 62 + (0, 0, 0, 5, 0, 3, 7, 0, 0, 5, 3, 0)[k]), 1.0, (.62 if k in (0, 6) else .4) * rng.uniform(.88, 1.1)), .8, .35)
        bateR(tb, i, R, .5, 'X..x.o' if b % 2 == 0 else 'x.ox.x', lambda w: oco(38 if 2 in classes(c) else r + 12, w * .9), 1., .05); bateR(tb, i, R, .5, 'X.....' if b % 2 == 0 else 'x..o..', lambda w: alfaia(w * .8), .7)
        bateR(os_, i, R, .25, '..o..x..o.-x', osso, .8, .5); bateR(os_, i, R, .5, 'o-o-ox', lambda w: caxixi(w * .8), .7, -.5)
        if b % 2: tr.poe(R(i), tremolo([x + 12 for x in v[-2:]], C * spb / SR + .2, .4, 1.2, .6, 2800), 1.)
        if s4 or 8 <= b < 16:
            for k in range(6): ce.poe(R(i + k * .5 + .25) + hum(5), celesta(L[(3, 5, 4, 6, 5, 4)[k]] + 12, 1.3, .36), .8, .5 * np.sin(k * 1.4))
    for t, m in ((0, 'D5'), (12, 'A5'), (33, 'D6'), (48, 'F5'), (60, 'G5'), (72, 'A5')): vd.poe(R(t), vidro([nota(m)], 6.5, .5, 2.2, 3.), 1., rng.uniform(-.6, .6))  # o âmbar soa sozinho
    for t, f, d in ((4, 95, 1.9), (21, 130, 1.4), (37, 80, 2.2), (53, 115, 1.7), (68, 90, 2.)): es.poe(R(t), estala(.4, f, d), rng.uniform(.6, 1), rng.uniform(-.9, .9))
    x = mesa('voo_cerne', [('caixinha', cx.fecha(.55, EQ_CX, ir=ir), 0), ('clarinete', cl.fecha(.4, EQ_CLAR, ir=ir), -1), ('violoncelos', vc.fecha(.4, EQ_CELLO, ir=ir), 0), ('trompas', tp.fecha(.5, EQ_METAL, ir=ir), -2), ('violinos', me.fecha(.45, EQ_NAIPE, ir=ir), -4), ('coro grave', gv.fecha(.6, EQ_CORO, ir=ir), -3), ('cordas', co.fecha(.45, EQ_CORDAS, ir=ir), -5), ('baixo', bx.fecha(.2, EQ_BX, ir=ir), -4), ('tronco', oc.fecha(.5, EQ_OCO, ir=ir), -6), ('harpa', hp.fecha(.4, EQ_HARPA, ir=ir), -8), ('âmbar', vd.fecha(.7, EQ_VIDRO, ir=ir), -11), ('madeira', es.fecha(.8, (('low', 2400, 1), ('high', 60)), ir=ir), -13)], -19.2)
    y = mesa('  impulso', [('pizzicato', pz.fecha(.3, EQ_PZ, ir=ir), 0), ('marimba', mb.fecha(.35, ir=ir), -3), ('troncos', tb.fecha(.3, EQ_OCO, ir=ir), 0), ('ossos', os_.fecha(.35, (('high', 500), ('low', 6500, 1)), ir=ir), -10), ('celesta', ce.fecha(.45, EQ_VIDRO, ir=ir), -7), ('tremolo', tr.fecha(.4, EQ_CORDAS, ir=ir), -9)], -22.5)
    camadas3('voo_cerne', {'base': x, 'impulso': y})

def m_combate_cerne():
    spb = 21000; C = 4; N = 24 * C * spb; R = fixo(spb); ir = ir_cerne(); irc = ir_cerne_curta(); sp, bx, oc, os_, vc, co, cx = arma(N, 7); tp, lg, cr, al, qt, sx = arma(N, 6); AC = (0, 3, 6, 8, 11, 14)
    P = prog('Dm Dm C#o7 Dm/C G/B Gm/Bb A7 A7 | Dm Bb Gm A7 Dm Bb Eb A7 | ' + HARA('Dm')); V = conduz(P, 55, 74)
    for (b, d, c), v in zip(P, V):
        i = b * C; r = grave_de(c); L = leque(c, 38, 8)
        for k in range(16): a = k in AC; n = no_acorde(c, 50 + (0, 0, 3, 7, 0, 3, 12, 7, 0, 0, 3, 7, 12, 10, 7, 3)[k]); sp.poe(R(i + k * .25) + hum(3), curtinha([n, n - 12] if a and n >= 50 else [n], .95 if a else .48, .14, 2600), 1.)
        for t, m, w in ((0, r, 1.), (.75, r, .7), (1.5, r, .85), (2, r + 12, .6), (2.75, r, .8), (3.5, r + 12, .7)): bx.poe(R(i + t) + hum(3), baixo(m, .5, w, False), 1.)
        bateR(oc, i, R, .25, 'X..x..x.X..x..x.' if b % 2 == 0 else 'X..x..x.x.xx..xo', lambda w: oco(38 if 2 in classes(c) else 40 if 4 in classes(c) else 43, w), 1., -.1); bateR(oc, i, R, .25, '..o...o...o..o..', lambda w: oco(no_acorde(c, 50), w), .8, .35); bateR(oc, i, R, 1, 'X.x.', alfaia, .9)
        bateR(os_, i, R, .25, '....x..-....x.o-', osso, 1., .45); bateR(os_, i, R, .25, 'o-x-o-x-o-x-o-xo', lambda w: caxixi(w * .8), .7, -.45)
        for k in range(8): cx.poe(R(i + k * .5) + hum(4), caixinha(no_acorde(c, 81 + (0, 7, 3, 10, 7, 3, 12, 7)[k]), 1.1, .5 if k % 3 == 0 else .32, .3 if (b * 8 + k) % 11 == 7 else 0), .8, .6 * np.sin(k * 1.7))
        # fúria
        bateR(al, i, R, .25, 'X-ox-oX-ox-oX-xo', lambda w: atabaque('m', w), .8, -.3); bateR(al, i, R, .25, 'X..X..x.X..x..X.', lambda w: atabaque('g', w), 1., .2); bateR(qt, i, R, .5, 'X..x..x.' if b % 2 == 0 else 'X..x.xX.', quitina, 1., 0)
        if b % 8 == 7: bateR(al, i + 2, R, .25, 'xxxxXXXX', lambda w: atabaque('s', w), 1., .1); bateR(qt, i + 3, R, .25, 'xXXX', lambda w: quitina(w, 700), .8, -.2)
        for k in range(16): sx.poe(R(i + k * .25) + hum(3), curtinha([no_acorde(c, 74 + (0, 3, 7, 3, 0, 3, 7, 12, 7, 3, 0, 3, 7, 10, 7, 3)[k])], .9 if k in AC else .45, .12, 4600), 1.)
        for t in ((0, 1.5, 3) if b % 2 == 0 else (0, 1.5, 2.5, 3.5)): cr.poe(R(i + t) - .02 * SR, rugido([r + 12, r + 19] if (r + 7) % 12 in classes(c) else [r + 12, r + 18], .42, .95), .8)
    padR(co, P, V, C, R, .55, lambda v, d, f: cordas(v, d, f, .15, .3, 2200), cedo=.06, sobra=.25)
    M = canto('D4:1.5! A4:.5 G4:1 C5:1 | D5:3 -:1 | E5:1.5! C#5:.5 Bb4:1 G4:1 | A4:2 F4:2 | B4:1.5! D5:.5 G4:1 B4:1 | Bb4:2 D5:1 G4:1 | A4:1 C#5:1 E5:2 | A4:3 -:1', C, 0, .85, P); M2 = canto('D5:3! C5:1 | Bb4:2 F4:2 | G4:1.5! Bb4:.5 D5:1 C5:1 | C#5:2 E5:2 | F5:3! E5:1 | D5:2 Bb4:2 | G4:1 Bb4:1 Eb5:1 G5:1 | E5:2 C#5:2', C, 8, .9, P)
    M3 = canto('F5:3! E5:1 | C#5:3 A4:1 | E5:3! D5:1 | B4:3 G4:1 | D5:3! C5:1 | A4:1 D5:1 F5:2 | G#5:3! E5:1 | A5:4', C, 16, .95, P)  # a cantiga vira grito
    linhaR(vc, naipe, expressa(dobra(M, 0), .12), R, 1., -.1, vozes=8, brilho=2900); linhaR(vc, naipe, expressa(M2, .12), R, 1., -.1, vozes=8, brilho=2900); linhaR(vc, naipe, expressa(dobra(M3, -12), .1), R, 1., -.1, vozes=8, brilho=2600)
    for m in (M, M2, M3): cantaR(tp, m, R, lambda n, d, v: metais([n - 12, n] if n < 74 else [n - 12, n - 24], d + .03, v, .03, .12, 3, 1.05)); cantaR(lg, m, R, lambda n, d, v: cordas([n, n + 12], d + .1, .95, .05, .18, 4200, 6, 13))
    X3 = canto('D3:4 | C#3:4 | C3:4 | B2:4 | Bb2:4 | A2:4 | G#2:4 | A2:3 -:1', C, 16, .95, P); cantaR(tp, X3, R, lambda n, d, v: tuba([n], d * .9, v), .8)
    x = mesa('combate_cerne', [('violoncelos', vc.fecha(.3, EQ_CELLO, ir=irc), 0), ('ostinato', sp.fecha(.2, EQ_CORDAS, ir=irc), -2), ('cordas', co.fecha(.3, EQ_CORDAS, ir=irc), -7), ('baixo', bx.fecha(.08, EQ_BX, ir=irc), -4), ('troncos', oc.fecha(.25, EQ_OCO, ir=irc), -2), ('ossos', os_.fecha(.3, (('high', 500), ('low', 7000, 1)), ir=irc), -11), ('caixinha', cx.fecha(.45, EQ_CX, ir=ir), -8)], -18.)
    y = mesa('  furia', [('metais', tp.fecha(.34, EQ_METAL, ir=irc), 0), ('violinos', lg.fecha(.3, EQ_CORDAS, ir=irc), -2), ('homens', cr.fecha(.4, EQ_CORO, ir=ir), -3), ('tambores', al.fecha(.2, (('high', 55),), ir=irc), -3), ('casca', qt.fecha(.25, EQ_TAMB, ir=irc), -3), ('agudas', sx.fecha(.22, EQ_CORDAS, ir=irc), -8)], -17.2)
    camadas3('combate_cerne', {'base': x, 'furia': y})

def m_chefe_cerne():
    """O Breu, Escorpião-Rei, em três camadas. base: a descida nos trombones, sobre casca e osso. furia: homens, tambores, cordas.
    ultima: o tema do herói contra o tema do Breu, nota contra nota (Ré Lá Sol Dó sobre Ré Dó# Dó), e no meio a cantiga da colônia em coro cheio."""
    spb = 19000; C = 4; N = 32 * C * spb; R = fixo(spb); ir = ir_cerne(); irc = ir_cerne_curta(); lo, bx, tb, qt, os_, dn, ti, vo = arma(N, 8); al, sp, cr, th, ca, co = arma(N, 6); me, tr, hc, sn, tm, ag, tu = arma(N, 7); AC = (0, 3, 6, 9, 12, 14)
    P = prog('Dm,C G/B,Dm/A Bb,Fm/Ab Eb/G,A7/E Dm,C G/B,Dm/A Eb,Cm A7 | Fm,Eb Bb/D,Fm/C Db,Abm/B Gb/Bb,C7/G Gm,Dm/F Eb,Bb/D C#o7 A7 | ' + HARA('Dm') + '| Dm,C G/B,Dm/A Bb,Fm/Ab Eb/G,A7/E Bb C Eb A7'); V = conduz(P, 55, 74)
    X = canto('D4:1.5! C#4:.5 C4:2 | B3:1.5! Bb3:.5 A3:2 | Bb3:1.5! A3:.5 Ab3:2 | G3:1.5! F#3:.5 F3:1 E3:1 | D4:1.5! C#4:.5 C4:2 | B3:1.5! Bb3:.5 A3:2 | Eb4:1.5! D4:.5 C4:1 Bb3:1 | A3:3 C#4:1 | F4:1.5! E4:.5 Eb4:2 | D4:1.5! Db4:.5 C4:2 | Db4:1.5! C4:.5 B3:2 | Bb3:1.5! A3:.5 Ab3:1 G3:1 | G4:1.5! F#4:.5 F4:2 | Eb4:2! D4:2 | C#4:1 E4:1 G4:1 Bb4:1 | A4:3 -:1', C, 0, .95, P)
    X3 = canto('D3:4 | C#3:4 | C3:4 | B2:4 | Bb2:4 | A2:4 | G#2:4 | A2:4', C, 16, .8, P); X4 = canto('D4:1.5! C#4:.5 C4:2 | B3:1.5! Bb3:.5 A3:2 | Bb3:1.5! A3:.5 Ab3:2 | G3:1.5! F#3:.5 F3:1 E3:1 | Bb3:1.5! A3:.5 D4:2 | C4:1.5! B3:.5 E4:2 | Eb4:1.5! D4:.5 G4:2 | A4:1 G4:1 E4:1 C#4:1', C, 24, 1., P)
    H = canto('D5:1.5! A5:.5 G5:1 C6:1 | D6:3 A5:1 | Bb5:1.5! D6:.5 C6:1 Ab5:1 | G5:1 Bb5:1 A5:1 C#6:1 | D5:1.5! A5:.5 G5:1 C6:1 | D6:3 A5:1 | G5:1 Bb5:1 Eb6:1 C6:1 | C#6:2 E6:2 | F5:1.5! C6:.5 Bb5:1 Eb6:1 | F6:3 C6:1 | Db6:1.5! F6:.5 Eb6:1 B5:1 | Bb5:1 Db6:1 C6:1 E6:1 | G5:1.5! D6:.5 A5:1 F6:1 | G6:2 F6:1 D6:1 | E6:1 C#6:1 Bb5:1 G5:1 | A5:1 C#6:1 E6:2', C, 0, .95, P)
    K = canto('F5:3! E5:1 | C#5:3 A4:1 | E5:3! D5:1 | B4:3 G4:1 | D5:3! C5:1 | A4:1 D5:1 F5:2 | G#5:3! E5:1 | A5:4', C, 16, .9, P); H3 = canto('D5:4 | A5:2 G5:2 | C6:3 D6:1 | D6:2 B5:2 | D6:2 Bb5:1 G5:1 | F5:1 A5:1 D6:2 | E6:3 B5:1 | C#6:2 E6:2', C, 16, .8, P)
    H4 = canto('D5:1.5! A5:.5 G5:1 C6:1 | D6:3 A5:1 | Bb5:1.5! D6:.5 C6:1 Ab5:1 | G5:1 Bb5:1 A5:1 C#6:1 | F5:1.5! D6:.5 C6:1 Bb5:1 | E6:2! G5:1 C6:1 | Eb6:1.5! Bb5:.5 G5:1 Eb6:1 | E6:1 C#6:1 A5:2', C, 24, 1., P)
    raizes = {int(b): grave_de(c, 31) for b, d, c in P if b == int(b)}; meio = {int(b): grave_de(c, 31) for b, d, c in P}; cif = {int(b): c for b, d, c in P if b == int(b)}; cif2 = {int(b): c for b, d, c in P}
    for b in range(32):
        i = b * C; s = b // 8; quieto = s == 2; r1, r2 = raizes[b], meio[b]; c1, c2 = cif[b], cif2[b]
        for k in range(16):  # o passo dele: 3+3+3+3+2+2
            a = k in AC; r = r1 if k < 8 else r2; c = c1 if k < 8 else c2
            if quieto and not (k in (0, 6, 12) or (b >= 20 and a)): continue
            m = r + (0 if k % 3 != 2 or a else 1); lo.poe(R(i + k * .25) + hum(3), curtinha([m + 12] + ([m] if a and m >= 31 else []), (1. if a else .5) * (.75 if quieto else 1), .16, 2300), 1.)
            if a: bx.poe(R(i + k * .25) + hum(2), baixo(r, .45, (1. if k in (0, 12) else .8) * (.8 if quieto else 1), False), 1.)
        bateR(tb, i, R, .25, 'X..x..X..x..X.x.' if not quieto else 'x.....o.........', alfaia, 1.); bateR(ti, i, R, .25, 'X.....x...  ..x.x.' if not quieto else 'o...............', lambda w: timpano(no_acorde(c1, 40), w), 1.)
        bateR(qt, i, R, .25, '....X.......X..x' if not quieto else '........x.......', quitina, 1.); bateR(os_, i, R, .25, '..x..x..x..x..xx' if not quieto else 'x..x..x..x..x.x.', osso, 1., .4); bateR(os_, i, R, .25, 'o-.o-.o-.o-.o-o-', lambda w: osso(w * .7), .8, -.5)
        dn.poe(R(i) - .08 * SR, cordas([26, 38] if s in (0, 3) else [r1, r1 + 12] if s == 1 else [r1 + 12, 38], C * spb / SR + .25, .5, .15, .3, 700, 4, 3), 1.)
        if b % 8 == 7: bateR(tb, i + 2, R, .25, 'ooxxXXXX', alfaia, .9); bateR(qt, i + 3, R, .25, 'xxXX', lambda w: quitina(w, 760), .9, .2)
        # fúria
        bateR(al, i, R, .25, 'Xo-xo-Xo-xo-XoXo', lambda w: atabaque('m', w), .8, -.3); bateR(al, i, R, .25, '...X..x...X...X.', lambda w: atabaque('s', w), .9, .35); bateR(al, i, R, .25, 'X..X..X..X..X.X.', lambda w: atabaque('g', w), 1., .1); bateR(ca, i, R, .25, 'o-xo-xo-xo-xo-xo', caxixi, .7, .5)
        for k in range(16): c = c1 if k < 8 else c2; n = no_acorde(c, 62 + (0, 3, 7, 3, 7, 12, 7, 12, 15, 12, 7, 12, 7, 3, 7, 3)[k]); sp.poe(R(i + k * .25) + hum(3), curtinha([n, n + 12], .95 if k in AC else .5, .13, 4400), 1.)
        for k in (0, 3, 6, 9, 12, 14) if not quieto else (0, 6, 12): r = r1 if k < 8 else r2; cr.poe(R(i + k * .25) - .02 * SR, rugido([r + 12, r + 19] if (r + 7) % 12 in classes(c1 if k < 8 else c2) else [r + 12, r + 12 + 5], .30 if not quieto else .6, 1. if k in (0, 12) else .8, 'o'), 1.)
        # última
        bateR(tm, i, R, .25, 'X.xxX.xxX.xxXxXx' if not quieto else 'x.xxx.xxX.xxXxXX', lambda w: timpano(no_acorde(c1, 39), w * .85), 1.); bateR(tm, i, R, .5, 'X.X.X.XX', lambda w: alfaia(w), 1., .1); bateR(tm, i, R, 1, 'XXXX', lambda w: quitina(w, 420), .8, -.1)
        for k in range(16): c = c1 if k < 8 else c2; ag.poe(R(i + k * .25) + hum(3), curtinha([no_acorde(c, 86 + (0, 3, 7, 3, 0, 3, 7, 12, 7, 3, 0, 3, 7, 3, 0, 3)[k])], .9 if k % 4 == 0 else .5, .12, 5000), 1.)
        if b % 2 == 0: sn.poe(R(i), sino(62 if 2 in classes(c1) or b % 8 == 0 else 60 + (r1 % 12), 4.5, 1. if b % 8 == 0 else .7), 1., .2)
        if b % 8 == 0: sn.poe(R(i), prato(3.2, .8), .5)
        if b % 8 == 7: sn.poe(R(i), prato(4 * spb / SR, .8, True), .45)
    for m in (X, X4): cantaR(vo, m, R, lambda n, d, v: metais([n, n - 12], d + .03, v, .025, .12, 4, 1.15)); cantaR(vo, m, R, lambda n, d, v: tuba([n - 24 if n - 24 >= 27 else n - 12], d * .92, v), .7)
    cantaR(vo, X3, R, lambda n, d, v: trompas([n + 12, n], d * .96, v, .15, .5), 1.); cantaR(vo, X3, R, lambda n, d, v: rugido([n + 12], d * .97, .9), .8)
    padR(co, P, V, C, R, lambda b: .7 if b < 16 else .5 if b < 24 else .85, lambda v, d, f: cordas(v, d, f, .1, .25, 3000, 4, 9), cedo=.05, sobra=.15); cantaR(th, dobra(X, 12) + dobra(X4, 12), R, lambda n, d, v: metais([n], d + .03, v * .9, .03, .12, 3, 1.)); cantaR(th, dobra(X, 12) + dobra(X4, 12), R, lambda n, d, v: cordas([n, n + 12], d + .08, .9, .04, .14, 4000, 5, 12), .9)
    # última: herói por cima
    for m, w in ((H, .10), (H4, .08), (dobra(H3, 0), .15)): linhaR(me, naipe, expressa(m, w), R, 1., .05, vozes=11, brilho=4600, vib=16, a=.05, porta=.035); linhaR(me, naipe, expressa(dobra(m, -12), w), R, .9, -.05, vozes=8, brilho=3600, vib=15, a=.05, porta=.035); cantaR(tr, m, R, lambda n, d, v: metais([n - 12], d + .04, v, .025, .12, 4, 1.25))
    linhaR(hc, coral, expressa(K, .1), R, 1.1, vozes=12); linhaR(hc, coral, expressa(dobra(K, -12), .1), R, 1., vozes=10); linhaR(me, naipe, expressa(dobra(K, 12), .1), R, .8, .1, vozes=9, brilho=4400)
    for (b, d, c), v in zip(P, V):
        if not 16 <= b < 24: hc.poe(R(b * C) - .05 * SR, coro(v + [v[1] + 12], d * C * spb / SR + .15, 1., 'a', .08, .25, 6), 1.)
    cantaR(tu, X3, R, lambda n, d, v: metais([n, n + 12], d * .96, 1., .06, .3, 4, 1.1))
    x = mesa('chefe_cerne', [('trombones', vo.fecha(.32, EQ_METAL, ir=irc), 0), ('passo', lo.fecha(.16, EQ_CORDAS, ir=irc), -3), ('baixo', bx.fecha(.06, EQ_BX, ir=irc), -4), ('alfaia', tb.fecha(.16, EQ_TAMB, ir=irc), -2), ('casca', qt.fecha(.25, EQ_TAMB, ir=irc), -3), ('tímpano', ti.fecha(.22, EQ_TAMB, ir=irc), -5), ('ossos', os_.fecha(.3, (('high', 600), ('low', 7000, 1)), ir=irc), -9), ('fundo', dn.fecha(.25, EQ_CORDAS, ir=irc), -7)], -17.)
    y = mesa('  furia', [('homens', cr.fecha(.36, EQ_CORO, ir=ir), 0), ('tambores', al.fecha(.18, EQ_TAMB, ir=irc), -1), ('trompas e cordas', th.fecha(.32, EQ_METAL, ir=irc), 0), ('ostinato', sp.fecha(.2, EQ_CORDAS, ir=irc), -3), ('cordas', co.fecha(.28, EQ_CORDAS, ir=irc), -4), ('caxixi', ca.fecha(.18, (('high', 1000),), ir=irc), -13)], -18.4)
    z = mesa('  ultima', [('violinos', me.fecha(.34, EQ_NAIPE, ir=irc), 0), ('trompetes', tr.fecha(.34, EQ_METAL, ir=irc), -1), ('coro', hc.fecha(.45, EQ_CORO, ir=ir), -1), ('graves', tu.fecha(.3, EQ_METAL, ir=irc), -4), ('tambores', tm.fecha(.18, EQ_TAMB, ir=irc), -3), ('agudas', ag.fecha(.22, EQ_CORDAS, ir=irc), -9), ('sinos e pratos', sn.fecha(.3, EQ_SINO, ir=ir), -8)], -17.)
    arco = curva(N, tuple((b / 32, w) for b, w in ((0, .96), (8, 1.), (15.4, 1.02), (16.4, .70), (20, .74), (24, 1.13), (31, 1.13), (32, .96))))  # o meio recolhe para o fim cair inteiro
    camadas3('chefe_cerne', {'base': x * arco, 'furia': y * arco, 'ultima': z * arco})

def m_chegada_cerne():
    """Descer pelo tronco: o baixo desce de meio em meio tom, a madeira geme, as trompas mostram o tamanho do lugar; no fundo, quatro notas de uma caixinha."""
    C = 3; R = Regente([(0, 60), (12, 66), (24, 68), (30, 58), (36, 54)]); N = int(27 * SR); ir = ir_cerne(); gv, co, bx, tp, me, cx, es, oc, hp, ar = [Faixa(N, False) for _ in range(10)]
    P = prog(HARB('Dm')); V = conduz(P, 48, 70); G = conduz(P, 38, 57, 3); F_ = [.34, .4, .5, .66, .86, .95, .62, .45]
    for (b, d, c), v, w in zip(P, V, G): u = float(R((b + 1) * C) - R(b * C)) / SR; f = F_[b]; fim = b == 7; co.poe(R(b * C) - .3 * SR, cordas(v + ([v[1] + 12] if f > .6 else []), u + (.9 if not fim else 3.), f, .9 if f < .6 else .5, .9 if not fim else 2.4, 1200 + 2200 * f, 5, 10, 1.1), 1.); gv.poe(R(b * C) - .2 * SR, coro(w, u + (.8 if not fim else 2.6), min(1, f + .2), 'u' if f < .6 else 'o', .7, .8 if not fim else 2.2, 7, .07, 14), 1.); bx.poe(R(b * C) - .05 * SR, baixo(grave_de(c, 32), u + (.3 if not fim else 2.4), .5 + .45 * f), 1.)
    linhaR(tp, trompa, expressa(canto('D4:3 | A4:1 G4:2 | C5:2 D5:1 | D5:2 G5:1 | G5:2 D5:1 | A4:1 D5:1 F5:1 | E5:3 | D5:3', C, 0, .85, P), .35), R, 1., -.1, brilho=.85); linhaR(me, naipe, expressa(canto('A5:2 G5:1 | G5:2 D5:1 | Bb5:2 A5:1 | A5:1 F5:1 D5:1 | E5:3', C, 2, .85, P), .3), R, 1., .1, vozes=9, brilho=3200, sobra=.6)
    toca_caixa(cx, [(18.5, 1, nota('A5'), .55), (19.5, 1.6, nota('F6'), .7), (21.5, 1, nota('E6'), .6), (23, 1, nota('C#6'), .5), (24.4, 1, nota('A5'), .4)], R, '..g.t')
    for k in range(9): cx.poe((19.6 + k * .34 + .02 * k * k) * SR, catraca(.4 - .03 * k), .5, .12)
    for t, f, d in ((.3, 85, 2.4), (5.6, 120, 1.6), (13.5, 95, 2.), (21.4, 78, 2.6)): es.poe(t * SR, estala(.4, f, d), 1., rng.uniform(-.8, .8))
    for b, w in ((0, .7), (6, .5), (12, 1.), (15, .8), (21, .5)): oc.poe(R(b), oco(38, w), 1.); oc.poe(R(b), alfaia(w * .8), .8)
    for k, m in enumerate((86, 81, 77, 74, 69, 65, 62, 57, 53, 50, 45, 41)): hp.poe(R(k * .25), harpa(m, 2.6, .5 - .015 * k), 1., -.6 + .1 * k)
    ar.b += np.stack([svf(branco(N), curva(N, ((0, 260), (.5, 170), (1, 220))), 2.2, 1) * curva(N, ((0, .1), (.15, 1), (.6, .7), (1, .2))) for _ in range(2)])
    x = mesa('chegada_cerne', [('trompas', tp.fecha(.5, EQ_METAL, ir=ir), 0), ('violinos', me.fecha(.45, EQ_NAIPE, ir=ir), -2), ('cordas', co.fecha(.45, EQ_CORDAS, ir=ir), -4), ('coro grave', gv.fecha(.6, EQ_CORO, ir=ir), -3), ('baixo', bx.fecha(.2, EQ_BX, ir=ir), -4), ('caixinha', cx.fecha(.6, EQ_CX, ir=ir), -5), ('tronco', oc.fecha(.5, EQ_OCO, ir=ir), -6), ('harpa', hp.fecha(.5, EQ_HARPA, ir=ir), -9), ('madeira', es.fecha(.8, (('low', 2400, 1), ('high', 60)), ir=ir), -9), ('ar', ar.fecha(.4, ir=ir), -16)], -18.6)
    salvar('mus_chegada_cerne', cauda(x, 3.), alvo=-18.6, q=2)

# ================================================================== AS MÚSICAS DE CENA
def m_queda():
    """A noite em que a colônia caiu, casada com os planos da abertura. 0 a 18 s: a casa, a cantiga inteira. 18: o baixo da cantiga acorda e os dentes da caixinha
    começam a falhar. 30: o Breu se ergue, o tema dele devagar. 38: o pai voa, e a trompa dele toca Ré Lá Sol Dó: era dele, o motivo. 41,5: o ferrão crava antes do Ré.
    As lanternas se apagam. 51: sobra um dente."""
    C = 3; R0 = Regente([(0, 76), (6, 84), (21, 86), (24, 80), (36, 86)], para=((24, .35),), crava=(24, 17.6)); GOLPE = 41.5; R = lambda b: float(R0(b)) if b < 36 else (GOLPE + (b - 36) * .5) * SR; S1 = fixo(SR); N = int(60 * SR); ir = ir_cerne(); irm = ir_manha(); cx, hp, co, cl, me, bx, gv = [Faixa(N, False) for _ in range(7)]; vo, tb, qt, tr, cr, vi, ru, pe, cf = [Faixa(N, False) for _ in range(9)]; vs, cs, ts, ps, pt = [Faixa(N, False) for _ in range(5)]
    P = prog(HARA() + 'D A7/C# Am7/C G/B'); V = conduz(P, 52, 72); K = canto(COLA(), C, 0, .75, P); K2 = canto('F#5:2 E5:1 | E5:1 C#5:1 A5:1 | A5:2 G5:1 | G5:2 D5:1', C, 8, .8, P)
    toca_caixa(cx, dobra(expressa(K, .15), 12), R); toca_caixa(cx, dobra(expressa(K2, .15), 12), R, '.....t.mtg'); linhaR(cl, clarinete, respira(expressa(canto('-:3 | -:3 | -:3 | -:3 | D5:1 Bb4:1 G4:1 | F#4:1 A4:1 D5:1 | E5:2 B4:1 | C#5:3', C, 0, .7, P)), ()), R, 1., -.2)
    linhaR(me, naipe, expressa(K2, .1), R, 1., .1, vozes=8, brilho=2600)
    for (b, d, c), v in zip(P, V):
        u = float(R0((b + 1) * C) - R0(b * C)) / SR; f = .34 + .025 * b; L = leque(c, 50, 8); co.poe(R(b * C) - .2 * SR, cordas(v, u + .7, f, .8 if b else 1.2, .8, 1900, 5, 10), 1.); bx.poe(R(b * C), baixo(grave_de(c, 32), u + .2, .4 + .05 * b), 1.)
        for k, j in enumerate((0, 2, 4, 5, 4, 3)): hp.poe(R(b * C + k * .5) + hum(9), harpa(L[j], 2.6, (.5 if k == 0 else .36) * rng.uniform(.88, 1.1)), 1., -.4 + .13 * k)
    # a sombra entra por baixo no compasso 9 e irrompe no 13
    for b, m in ((8, 38), (9, 37), (10, 36), (11, 35)): u = float(R0((b + 1) * C) - R0(b * C)) / SR; vs.poe(R(b * C), metais([m, m - 12] if b > 9 else [m], u + .1, .28 + .10 * (b - 8), .4, .4, 4, .6), 1.); cs.poe(R(b * C), rugido([m + 12], u + .2, .4 + .1 * (b - 8), 'u'), .8); ts.poe(R(b * C), tremolo([m + 24, m + 31, m + 42] if b > 9 else [m + 24, m + 31], u + .1, .3 + .1 * (b - 8), u * .8, .2, 2200), .9)
    ini = float(R0(36)) / SR  # daqui até a pancada, em segundos
    for a, z, ns, f in ((ini, 30.2, (34, 46, 53, 58), .45), (30., 34.2, (38, 50, 57, 63), .6), (34., 38.3, (35, 47, 54, 59), .7), (38.2, 41.4, (33, 45, 52, 61), .9)): u = z - a; ts.poe(a * SR, tremolo([x + 12 for x in ns[1:]], u, f, u * .6, .25, 2400 + 1200 * f), 1.); cs.poe(a * SR, coro(ns[1:3], u, f, 'u', .8, .4, 7, .07), 1.); vs.poe(a * SR, cordas([ns[0], ns[0] + 12] if ns[0] < 40 else [ns[0]], u, f, 1., .4, 700, 5, 3), .9)
    X1 = [(30.0, 1.6, 50, .62), (31.6, .5, 49, .62), (32.1, 1.8, 48, .66), (34.0, 1.5, 47, .74), (35.5, .5, 46, .74), (36.0, 2.1, 45, .80)]; cantaR(vs, X1, S1, lambda n, d, v: metais([n, n - 12], d + .06, v, .12, .3, 4, .9)); cantaR(vs, X1, S1, lambda n, d, v: tuba([n - 12], d, v * .8), .8)
    for q, n, v, tt in ((ini + .7, 'Bb6', .55, 0), (ini + 2.0, 'A6', .45, -.3), (31.3, 'A5', .5, 0), (33.0, 'F6', .5, .3), (35.0, 'E6', .42, -.35), (37.0, 'C#6', .4, 0)): ps.poe(q * SR, caixinha(nota(n), 2.8, v, tt), 1., .12)
    for k in range(7): cs.poe((31. + 1.5 * k) * SR, coracao(.5 + .06 * k), 1.3)
    linhaR(pt, trompa, [(38.25, .95, 62, .85), (39.2, .35, 69, .85), (39.55, .7, 67, .9), (40.25, 1.05, 72, 1.)], S1, 1., -.1, vozes=4, brilho=1.2, sobra=.02); linhaR(pt, naipe, [(38.25, .95, 62, .7), (39.2, .35, 69, .7), (39.55, .7, 67, .8), (40.25, 1.05, 72, .95)], S1, .8, .1, vozes=8, brilho=3600, sobra=.02)
    for k in range(20): vs.poe((39.6 + .092 * k) * SR, timpano(38, .12 + .04 * k), .9)
    for k in range(6): ps.poe((42.5 + 1.05 * k) * SR, caixinha(nota(('D6', 'A5', 'F6', 'E6', 'C#6', 'A5')[k]), .9, .9, -.4 * (k % 2)), 1.6, (-1) ** k * .6); ps.poe((42.5 + 1.05 * k) * SR, dente(1.), 2., (-1) ** k * .6)  # cada lanterna que se apaga
    X = canto('D4:1.5! C#4:.5 C4:2 | B3:1.5! Bb3:.5 A3:2 | Ab3:1.5! G3:.5 F#3:2 | F3:1! E3:1 Eb3:2', 4, 9, 1.); ac = ((36, (50, 57, 63, 68)), (38, (48, 55, 61, 66)), (40, (47, 53, 59, 68)), (42, (45, 51, 57, 66)), (44, (44, 50, 56, 65)), (46, (42, 48, 57, 63)), (48, (41, 47, 53, 62)), (50, (39, 45, 51, 57)))
    cantaR(vo, X, R, lambda n, d, v: metais([n, n - 12], d + .04, v, .02, .12, 4, 1.25), 1.3); cantaR(vo, X, R, lambda n, d, v: tuba([n - 12], d, v), .9)
    for t, ns in ac: u = float(R(t + 2) - R(t)) / SR; tr.poe(R(t), tremolo([x + 12 for x in ns], u + .06, .95, .03, .08, 4200), 1.2); cr.poe(R(t), coro([x + 12 for x in ns[1:]], u + .08, .95, 'a', .04, .12, 6, .08), 1.1)
    for k in range(16): t = 36 + k; bateR(tb, t, R, .25, 'X.xx' if k % 2 == 0 else 'xoXx', alfaia, 1.); bateR(qt, t, R, .5, 'X.' if k % 3 == 0 else '.x', quitina, 1., rng.uniform(-.5, .5)); bateR(qt, t, R, .25, 'x-ox', lambda w: osso(w), .8, rng.uniform(-.8, .8))
    fr = 0
    for t, st in ((36.5, 0), (39, -1), (41, -2), (42.5, -3), (44, -4), (45, -5), (46, -6), (47, -8), (48, -10), (49, -12)):  # a cantiga corre em pedaços, cada vez mais curta e mais baixa
        for j, n in enumerate(notas('A4 F#5 E5 C#5')[:4 if t < 44 else 3]): vi.poe(R(t + j * (.5 if t < 41 else .375)), cordas([n + 12 + st, n + st], .30, .9, .015, .12, 4600, 6, 8), 1., (-1) ** fr * .5)
        fr += 1
    qd = R(52); ru.poe(R(36) - .35 * SR, junta(1.6, (.0, sopro_f(.4, ((0, 500), (1, 3800)), ((0, 0), (.9, .8), (1, 0)), 1.1)), (.35, grave(120, 32, 1.2, 3., 1.4, 9)), (.35, casca(260, .4, 1., .8)))); ru.poe(qd, junta(3.2, (0, grave(100, 28, 2.6, 1.6, 1.4, 6)), (0, casca(190, .6, 1.2, .8)), (.02, filt(branco(len(T(2.4))), 500) * np.exp(-T(2.4) * 3) * 1.6), (.05, terra_(2.2, 40, .5)))); ru.poe(R(36), prato(3., .9), .5)
    # sobra um dente
    for t, n, v, tt in ((51.6, 'F6', .62, 0), (52.8, 'E6', .55, 0), (54.6, 'C#6', .45, -.3), (57.0, 'A5', .26, 0)): pe.poe(t * SR, caixinha(nota(n), 3.4, v, tt), 1., .12)
    t = 50.6; d = .28
    while t < 58.4: pe.poe(t * SR, catraca(.34), .5, .12); t += d; d *= 1.115
    cf.poe(49.6 * SR, cordas([38, 45], 10., .35, 2.5, 5., 700, 5, 3), 1.); cf.poe(50. * SR, harmonicos(74, 9.5, .35, 3., 5.), .6)
    for t, v in ((51.9, .8), (53.6, .7), (55.5, .55), (57.7, .35)): cf.poe(t * SR, coracao(v), .8)
    x = mesa('queda, a casa', [('caixinha', cx.fecha(.4, EQ_CX, ir=irm), 0), ('violinos', me.fecha(.4, EQ_NAIPE, ir=irm), -4), ('clarinete', cl.fecha(.4, EQ_CLAR, ir=irm), -4), ('cordas', co.fecha(.36, EQ_CORDAS, ir=irm), -6), ('harpa', hp.fecha(.35, EQ_HARPA, ir=irm), -6), ('baixo', bx.fecha(.15, EQ_BX, ir=irm), -7)], -23)
    y = mesa('  a queda', [('trombones', vo.fecha(.34, EQ_METAL, ir=ir), 0), ('tremolo', tr.fecha(.3, EQ_CORDAS, ir=ir), -2), ('coro', cr.fecha(.42, EQ_CORO, ir=ir), -2), ('violinos', vi.fecha(.3, EQ_CORDAS, ir=ir), -2), ('tambores', tb.fecha(.2, EQ_TAMB, ir=ir), -2), ('casca', qt.fecha(.25, EQ_TAMB, ir=ir), -4), ('estrondo', ru.fecha(.3, (('high', 26),), ir=ir), -2)], -14.8)
    w = mesa('  a sombra', [('trombones', vs.fecha(.4, EQ_METAL, ir=ir), 0), ('homens', cs.fecha(.5, EQ_CORO, ir=ir), -4), ('tremolo', ts.fecha(.4, EQ_CORDAS, ir=ir), -5), ('caixinha', ps.fecha(.7, EQ_CX, ir=ir), -5), ('o pai', pt.fecha(.5, EQ_METAL, ir=ir), 1)], -22)
    k = int(GOLPE * SR); a = np.ones(N); a[k - int(.10 * SR):k] = np.linspace(1, .05, int(.10 * SR)); a[k:] = .05 + .75 * np.minimum(1, np.arange(N - k) / (.8 * SR)); w = w * a  # corta a trompa antes do Ré
    z = mesa('  o resto', [('caixinha', pe.fecha(.7, EQ_CX, ir=ir), 0), ('fundo', cf.fecha(.4, (('high', 30),), ir=ir), -3)], -27)
    i = int(R0(36)); x[:, i:] *= np.exp(-np.arange(N - i) / (.5 * SR)); salvar('mus_queda', cauda(x + y + z + w, 3.), alvo=-17.5, q=1.5)

def m_resgate():
    """O Pisco chama com duas notas. Silêncio. Chama de novo. A viola do herói completa o motivo: Sol Dó Ré. Daí em diante são dois."""
    C = 3; R = Regente([(0, 62), (9, 66), (12, 74), (24, 80), (36, 84), (42, 74), (48, 54)], para=((12, .3),)); N = int(41 * SR); ir = ir_gruta(); irm = ir_manha(); pi, vi, fl, cl, co, me, hp, bx, vd, tp, cr = [Faixa(N, False) for _ in range(11)]
    P = prog('D5 D5 D5 Gadd9 D D7/C G/B Gm/Bb D/A Em7/G F#m7 Bm7 Gadd9 D/F# A7sus D'); V = conduz(P, 52, 72)
    def pisca(t, v, ns=('D6', 'A6')):
        for k, n in enumerate(ns): pi.poe(R(t + k * .5) + hum(6), celesta(nota(n), 2., v * (1 - .1 * k)), .8, .35); pi.poe(R(t + k * .5) + hum(6), taca(nota(n), 2.6, v * .8), .7, .3)
    pisca(1, .30); pisca(4.5, .24); pisca(6.5, .42); vd.poe(0, vidro(notas('D5 A5'), 9.5, .4, 3.5, 3.), 1.)
    for t, n, v in ((9, 'G4', .7), (10, 'C5', .75), (11, 'D5', .85)): vi.poe(R(t) + hum(5), viola(nota(n), 3.4, v), 1., -.25)
    pisca(12.5, .45); T1 = respira(expressa(canto('D5:1.5 A5:.5 G5:1 | C6:1 D6:2 | B5:1.5 D6:.5 C6:1 | Bb5:2 A5:1', C, 4, .7, P)), (18, 21)); linhaR(fl, flauta, T1, R, 1., .1, vib=12); linhaR(cl, clarinete, respira(expressa(canto('F#4:2 A4:1 | A4:1 F#4:2 | G4:2 B4:1 | D5:2 C#5:1', C, 4, .55, P)), (18,)), R, .9, -.25)
    for t, n in ((16, ('A6', 'D7')), (22.5, ('D6', 'G6'))): pisca(t, .34, n)
    T2 = expressa(canto('D5:1.5! A5:.5 F#5:1 | G5:1.5 B5:.5 E6:1 | E6:2 C#6:1 | D6:1.5 C#6:.5 B5:1 | B5:1.5! A5:.5 D6:1 | F#6:2 E6:1 | D6:1 G5:1 E5:1 | D5:3', C, 8, .9, P), .3); linhaR(me, naipe, T2, R, 1., .05, vozes=10, brilho=3400); linhaR(me, naipe, dobra(T2, -12), R, .7, -.15, vozes=6, brilho=2500); linhaR(fl, flauta, forte(T2[:-1], .8), R, .6, .2)
    linhaR(tp, trompa, expressa(canto('A3:3 | B3:2 E4:1 | C#4:2 E4:1 | F#4:2 D4:1 | D4:2 B3:1 | A3:2 D4:1 | G4:2 G3:1 | F#4:3', C, 8, .7, P)), R, 1., -.2)
    F_ = [0, 0, .2, .26, .3, .34, .4, .42, .52, .6, .68, .78, .92, .95, .7, .5]
    for (b, d, c), v in zip(P, V):
        u = float(R((b + 1) * C) - R(b * C)) / SR; f = F_[b]; L = leque(c, 50, 8); fim = b == 15
        if b >= 2: co.poe(R(b * C) - .25 * SR, cordas(v + ([v[1] + 12] if f > .6 else []), u + (.8 if not fim else 4.), f, .7, .8 if not fim else 3.2, 1700 + 1900 * f, 5, 10), 1.)
        if b >= 4: bx.poe(R(b * C), baixo(grave_de(c, 32), u + (.2 if not fim else 3.), .4 + .4 * f, b >= 8), 1.)
        if b >= 11: cr.poe(R(b * C) - .1 * SR, coro(v[1:], u + (.5 if not fim else 3.), f * .8, 'o', .5, .7 if not fim else 2.6, 6), 1.)
        if b >= 4:
            for k, j in enumerate((0, 2, 3, 4, 5, 4) if b < 8 or fim else (0, 2, 4, 5, 6, 4)):
                (vi if b < 8 else hp).poe(R(b * C + k * .5) + hum(9), (viola if b < 8 else harpa)(L[j], 2.4, (.42 if k == 0 else .3) + .2 * f), 1., -.35 + .12 * k)
    pisca(46, .42); pisca(47.5, .36, ('F#6', 'D7')); vi.poe(R(45), viola(50, 5., .5), .8, -.2); vi.poe(R(45) + 900, viola(57, 5., .45), .7, -.1)
    x = mesa('resgate', [('violinos', me.fecha(.4, EQ_NAIPE, ir=irm), 0), ('pisco', pi.fecha(.6, EQ_VIDRO, ir=ir), -6), ('viola', vi.fecha(.3, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -5), ('flauta', fl.fecha(.45, EQ_FL, ir=irm), -4), ('clarinete', cl.fecha(.42, EQ_CLAR, ir=irm), -9), ('cordas', co.fecha(.4, EQ_CORDAS, ir=irm), -5), ('trompas', tp.fecha(.5, EQ_METAL, ir=irm), -7), ('coro', cr.fecha(.55, EQ_CORO, ir=irm), -9), ('harpa', hp.fecha(.35, EQ_HARPA, ir=irm), -8), ('baixo', bx.fecha(.15, EQ_BX, ir=irm), -7), ('vidro', vd.fecha(.6, EQ_VIDRO, ir=ir), -15)], -19)
    salvar('mus_resgate', cauda(x, 2.5), alvo=-19, q=2)

def m_escolha():
    """Tempo parado: um Lá que não acaba, um coração, a celesta que pergunta. Nenhum Fá: não se diz se é maior ou menor. O laço também não responde."""
    N = 24 * SR; ir = ir_gruta(); vd, co, ce, cf, hm, su = arma(N, 6)
    for t, m, d, v in ((0, 'A4', 14, .6), (12, 'A4', 14, .6), (3, 'D5', 11, .3), (15, 'D5', 11, .3)): vd.poe(t * SR, vidro([nota(m)], d, v, 2.4, 2.8), 1.)
    for t, ns, f in ((0, 'D3 A3 E4', .34), (8, 'D3 G3 Bb3', .36), (16, 'D3 G3 C#4', .34)): co.poe(t * SR - .8 * SR, cordas(notas(ns), 9.6, f, 2., 1.8, 1100, 5, 6), 1.)
    hm.poe(4 * SR, harmonicos(nota('A5'), 9, .3, 3., 4.), 1., .4); hm.poe(16 * SR, harmonicos(nota('E6'), 9, .22, 3., 4.), 1., -.4)
    for t, n, v in ((1.2, 'D6', .55), (1.95, 'A6', .5), (3.6, 'G6', .5), (6., 'C7', .4), (9.6, 'D6', .42), (10.35, 'Bb5', .4), (13.2, 'A5', .5), (13.95, 'E6', .5), (15.6, 'D6', .42), (18., 'C#6', .45), (18.75, 'E6', .4), (20.4, 'A5', .38)): ce.poe(t * SR + hum(12), celesta(nota(n), 3., v), 1., .3 * np.sin(t)); ce.poe(t * SR, taca(nota(n), 3.2, v * .6), .6, -.3 * np.sin(t))
    for k in range(20): cf.poe(k * 1.2 * SR, coracao(.9 if k % 4 else 1.), 1.)
    x = mesa('escolha', [('celesta', ce.fecha(.7, EQ_VIDRO, ir=ir), 0), ('nota', vd.fecha(.6, EQ_VIDRO, ir=ir), -1), ('cordas', co.fecha(.5, EQ_CORDAS, ir=ir), -3), ('coração', cf.fecha(.05, (('high', 28),), ir=ir_cerne_curta()), 1), ('harmônicos', hm.fecha(.8, (('high', 260),), ir=ir), -9)], -23)
    salvar('mus_escolha', x, alvo=-23, circ=True, q=1.5)

T_EXPLODE, T_VOLTA = 14.0, (17.1, 27.3, 38.2)  # as três frases da flauta; a segunda cai no plano 'colo' de epilogo.gd
def m_sacrificio():
    """O Pisco dá a luz: a cantiga, o herói e o baixo do Breu finalmente juntos, mais depressa a cada compasso, até não caber. Em 14,0 s estoura.
    Silêncio. Uma flauta de madeira sozinha conta o tema do herói, sem dizer se é maior ou menor; na última vez para no Dó, uma nota antes do fim."""
    C = 3; R = Regente([(0, 84), (12, 100), (24, 132)], crava=(24, T_EXPLODE)); N = int(52.5 * SR); ir = ir_cerne(); irm = ir_manha(); pi, vd, hp, me, tp, co, cr, bx, ti, sb, ex = [Faixa(N, False) for _ in range(11)]; fl = Faixa(N, False)
    P = prog('D A7/C# Am7/C G/B Gm/Bb D/A E7/G# A7sus,A7'); V = conduz(P, 52, 73); K = canto(COLA().replace('A5:2 A4:1', 'A5:1.5 G5:.5 E5:1'), C, 0, .9, P); H = canto(HERA().replace('C#6:1 E6:1 A5:1', 'D6:1.5 E6:.5 G6:1'), C, 0, .95, P); w = lambda b: .22 + .78 * (b / 8) ** 1.25
    cre = lambda m: [(t, d, n, min(1., v * w(t / 3))) for t, d, n, v in m]
    for t, n in ((.0, 'D6'), (.5, 'A6')): pi.poe(R(t), celesta(nota(n), 2., .6), .9, .3); pi.poe(R(t), taca(nota(n), 2.6, .5), .8, .3)
    for t, d, n, v in dobra(K, 12): pi.poe(R(t) + hum(4), celesta(n, 1.8, .4 + .5 * w(t / 3)), 1., .25); pi.poe(R(t) + hum(4), taca(n, 2.2, .35 + .4 * w(t / 3)), .8, .3)
    linhaR(me, naipe, cre(K), R, 1., .1, vozes=9, brilho=4200, sobra=.05); linhaR(me, naipe, cre(dobra(de(K, 12, 24), 12)), R, .9, .1, vozes=9, brilho=4800, sobra=.05); linhaR(tp, trompa, cre(dobra(H, -12)), R, 1., -.15, vozes=4, brilho=1., sobra=.05); linhaR(cr, coral, cre(de(H, 9, 24)), R, 1., 0., vozes=10, sobra=.05)
    vd.poe(0, vidro(notas('D5 A5'), 14., .8, 9., .1), 1.)
    for (b, d, c), v in zip(P, V):
        u = float(R((b + d) * C) - R(b * C)) / SR; f = w(b); L = leque(c, 38, 11); co.poe(R(b * C) - .15 * SR * (b > 0), cordas(v + ([v[1] + 12, v[2] + 12] if f > .5 else []), u + (.45 if b < 7 else .1), f, .5, .4 if b < 7 else .05, 1500 + 3600 * f, 5, 11, 1.15), 1.); bx.poe(R(b * C), baixo(grave_de(c, 32), u + .05, .35 + .6 * f), 1.)
        passo = .5 if b < 2 else .25
        for k in range(int(round(d * C / passo))): j = k % 20; hp.poe(R(b * C + k * passo) + hum(4), harpa(L[j if j < 11 else 20 - j] + 12 * (b > 4), 1.8, (.3 + .5 * f) * (1.15 if k % 4 == 0 else .9)), 1., -.5 + .05 * k)
    for k in range(48): q = 12 + k * .25; ti.poe(R(q) + hum(3), timpano(38 if k % 3 else 45, .10 + .85 * (k / 48) ** 1.6), 1.); ti.poe(R(q) + hum(3), alfaia(.05 + .7 * (k / 48) ** 2.), .6)
    n = int(6.2 * SR); u = np.arange(n) / n; sb.poe((T_EXPLODE - 6.2) * SR, np.stack([svf(branco(n), 300 + 5200 * u ** 2, 1.2, 1) * u ** 2.4 for _ in range(2)]) + est(np.sin(2 * np.pi * np.cumsum(73.4 * 2 ** (2 * u ** 2)) / SR) * u ** 2 * .5)); sb.poe((T_EXPLODE - 3.) * SR, prato(3.04, 1., True), 1.)
    x = mesa('sacrifício, a luz', [('violinos', me.fecha(.36, EQ_NAIPE, ir=irm), 0), ('trompas', tp.fecha(.4, EQ_METAL, ir=irm), -1), ('coro', cr.fecha(.45, EQ_CORO, ir=irm), -2), ('cordas', co.fecha(.36, EQ_CORDAS, ir=irm), -4), ('pisco', pi.fecha(.5, EQ_VIDRO, ir=irm), -8), ('harpa', hp.fecha(.3, EQ_HARPA, ir=irm), -8), ('baixo', bx.fecha(.12, EQ_BX, ir=irm), -5), ('tímpano', ti.fecha(.2, EQ_TAMB, ir=irm), -6), ('subida', sb.fecha(.2, (('high', 60),), ir=irm), -9), ('vidro', vd.fecha(.5, EQ_VIDRO, ir=irm), -14)], -15.5)
    i = int(T_EXPLODE * SR); x *= curva(N, ((0, .62), (T_EXPLODE * .55 / 52.5, .70), (T_EXPLODE * .985 / 52.5, 1.45), (1, 1.45))); k = int(.13 * SR); x[:, i - k:i] *= np.cos(np.linspace(0, np.pi / 2, k)); x[:, i:] = 0  # um piscar de vazio antes do estouro
    # o estouro: Ré e Lá, sem terça, em tudo; meio segundo depois já não há nada
    ex.poe(i, junta(1.6, (0, grave(130, 32, 1.5, 3.2, 1.5, 9)), (0, sopro_f(1.1, ((0, 8000), (.2, 2400), (1, 300)), ((0, 1), (.15, .6), (1, 0)), .7, 0) * 1.1), (0, est(alfaia(1.))), (0, est(quitina(1.)) * .6), (0, metais(notas('D2 A2 D3 A3 D4'), .9, 1., .01, .5, 4, 1.3) * 1.1), (0, cordas(notas('D3 A3 D4 A4 D5 A5 D6'), .9, 1., .008, .55, 5000, 5, 10) * 1.6), (0, coro(notas('D4 A4 D5 A5'), .9, 1., 'a', .01, .55, 7) * 1.1), (0, prato(1.4, 1.) * .7)))
    e = ex.fecha(.16, (('high', 28),), ir=ir_mata(1.4, .8, .7, .4, 0, 44)); e[:, i:] *= np.exp(-np.maximum(0, np.arange(N - i) / SR - .28) * 7.5); e = satura(e / np.abs(e).max() * 1.15, 1.2) * db(-1.6)
    # a flauta sozinha
    S = Regente([(0, 56), (16, 54), (17, 48), (24, 38)]); m = canto('D4:1.5 A4:.5 G4:1 C5:1 | D5:3 -:1 | B4:1.5 D5:.5 C5:1 B4:1 | A4:3 -:1', 4, 0, .8)
    m = expressa(m, .16, .004) + [(16., 1.5, 74, .50), (17.5, .5, 81, .46), (18., 1.2, 79, .42), (19.2, 5.2, 84, .37)]
    for f, t0 in zip(frases(m), T_VOLTA): a = S(f[0][0]); ns = [(float(S(t) - a) / SR, float(S(t + d) - S(t)) / SR, q, v) for t, d, q, v in f]; fl.poe(t0 * SR, flauta(ns, ns[-1][0] + ns[-1][1] + .7, vib=10, sopro=.17), 1.)
    z = fl.fecha(.85, EQ_FL, ir=ir_mata(5., 2., 3.8, 1.2, .5, 45)); z[:, :int((T_VOLTA[0] - .02) * SR)] = 0
    y = limitar(x * db(-16. - lufs(x[:, :i])), -3.); r = y + e + z * db(-23.5 - lufs(z)); salvar('mus_sacrificio', cauda(limitar(r, -1.2), 2.5), q=2)

def m_epilogo():
    """A mata volta. O Ré que faltava. Depois a cantiga da colônia em maior, sobre o baixo que era do Breu e agora só a embala; o herói por cima, nota contra nota,
    a orquestra inteira; um besourinho que tropeça no motivo; e a caixinha, que o termina."""
    C = 3; R = Regente([(0, 70), (9, 74), (12, 82), (24, 88), (34, 90), (36, 86), (66, 86), (72, 82), (78, 64), (81, 72), (84, 90), (100, 90), (106, 70), (108, 56), (117, 44)], para=((36, .30), (72, .20), (78, .45), (84, .35), (108, .5)), crava=(108, 77.5)); N = int(88 * SR); ir = ir_manha(); cx, vd, hp, co, fl, cl, fg, me, tp, cr, hc, bx, sn, ti, pz, tb, pa, vi, ce, vc = [Faixa(N, False) for _ in range(20)]
    # compassos: 0-3 a luz sobe | 4-7 a cantiga, curada | 8-11 a manhã | 12-27 todos (a mata, o reino, a estátua) | 28-35 o besourinho | 36-38 a caixinha
    H1 = 'Dadd9 Dadd9 Gadd9/D Dadd9 '; H2 = 'D A7/C# Am7/C G/B '; H3 = 'Bb F/A Gm7 A7sus '; H4 = HARA().replace('A7 ', 'A7sus,A7 ') + 'D A7/C# Am7/C G/B Gm6/Bb D/A A7sus,A7 D '; H5 = 'D D7/F# G G D/A A7 D D '; H6 = 'Gm6/Bb D/A D'
    P = prog(H1 + H2 + H3 + H4 + H5 + H6); V = conduz(P, 52, 73)
    f_ = [.18, .22, .26, .28] + [.36, .40, .45, .50] + [.60, .70, .80, .90] + [.88, .86, .86, .88, .92, .92, .94, .96, .95, .95, .96, .98, 1., .92, .8, .62] + [.3] * 8 + [.34, .3, .28]
    # 1: o Ré que faltava, e a manhã
    for F, som, w, pn in ((cx, caixinha, .8, .1), (ce, celesta, .5, -.2)): F.poe(.35 * SR, som(86, 3.5, w), 1., pn)
    for t, n, v in ((3, 'D6', .4), (3.5, 'A6', .36), (7, 'A6', .34), (7.5, 'D7', .32), (9, 'G6', .3), (10, 'C7', .3), (11, 'D7', .34)): ce.poe(R(t), celesta(nota(n), 2.2, v), 1., -.25); vd.poe(R(t), taca(nota(n), 2.8, v), .8, .3)
    linhaR(vi, lambda ns, d: junta(d + 3, *[(t, viola(n, 3.2, v)) for t, _, n, v in ns]), canto('-:3 | D4:1.5 A4:.5 G4:1 | C5:1 D5:2 | -:3', C, 0, .62, P), R, 1., -.25)
    for t, tp_, pn, w in ((2.6, 1, -.7, .5), (5.2, 0, .8, .35), (7.9, 2, -.4, .3), (10.2, 1, .6, .4), (63, 1, .7, .4), (66, 0, -.7, .4), (71.5, 2, .5, .28), (82, 1, -.6, .3)): pa.poe(t * SR, g.passaro(tp_), w, pn)
    # 2: a cantiga, curada
    K1 = expressa(canto(' | '.join(COLA().split(' | ')[:4]), C, 4, .85, P), .2); toca_caixa(cx, [(11., 1., 81, .55)] + dobra(K1, 12), R); 
    linhaR(fl, flauta, respira(expressa(canto(' | '.join(HERA().split(' | ')[:4]), C, 4, .7, P)), ()), R, 1., .15, vib=13); linhaR(cl, clarinete, expressa(K1, .1, base=.75), R, .8, -.25)
    # 3: a subida, por Sib e Fá, até o Lá suspenso
    M3 = expressa(canto('D5:1.5 F5:.5 Bb5:1 | A5:2 C6:1 | Bb5:1 D6:1 F6:1 | E6:1.5 D6:.5 E6:1', C, 8, .85, P), .12); linhaR(me, naipe, M3, R, 1., .1, vozes=10, brilho=3900); linhaR(me, naipe, dobra(M3, -12), R, .85, -.1, vozes=8, brilho=3000); linhaR(tp, trompa, expressa(canto('Bb3:2 D4:1 | F4:3 | D4:2 G4:1 | A4:1 D5:2', C, 8, .8, P)), R, 1., -.2)
    # 4: todos. Cantiga nos violinos em oitavas e no coro; herói nas trompas, nos violoncelos e, na volta, nos trompetes
    KA = expressa(canto(COLA(), C, 12, .95, P), .12); KB = expressa(canto(COLB(), C, 20, 1., P), .10); HA = expressa(canto(HERA(), C, 12, .9, P), .12); HB = expressa(canto(HERB(), C, 20, 1., P), .10)
    KA, KB, HA, HB = (respira(m, (48, 60, 72), .10) for m in (KA, KB, HA, HB))
    for m in (KA, KB): linhaR(me, naipe, dobra(m, 12), R, 1., .1, vozes=12, brilho=4600, vib=17, sobra=.5); linhaR(me, naipe, m, R, 1., -.05, vozes=10, brilho=3800, vib=16, sobra=.5); linhaR(hc, coral, m, R, 1., 0., vozes=12, sobra=.6)
    for m in (HA, HB): linhaR(tp, trompa, dobra(m, -12), R, 1.1, -.2, vozes=4, brilho=1.05, sobra=.5); linhaR(vc, naipe, dobra(m, -12), R, 1., -.3, vozes=8, brilho=2800, vib=17, sobra=.5)
    cantaR(tp, HB, R, lambda n, d, v: metais([n - 12], d + .08, v * .8, .05, .2, 3, 1.1), .6); toca_caixa(cx, [(11 * C + 2, 1, 81, .9)] + dobra(KA, 12) + dobra(KB, 12), R, (), 1.2)
    # 5: o besourinho: pizzicato, clarinete miúdo, e um tropeço
    B5 = canto('D5:1.5 A5:.5 G5:1 | B5:.5 C6:.5 D6:1.5 -:.5 | B5:1.5 D6:.5 C6:1 | B5:2 -:1 | A5:1.5 F#5:.5 A5:1 | G5:1 E5:1.5 -:.5 | F#5:1 E5:1 D5:1 | D5:2 -:1', C, 28, .72, P); linhaR(cl, clarinete, [(t + (.12 if abs(t - 87.5) < .01 else 0), d, n, v) for t, d, n, v in expressa(B5, .15)], R, 1.1, .2)
    linhaR(fg, fagote, expressa(canto('-:3 | -:3 | G3:1.5 B3:.5 A3:1 | G3:2 -:1 | F#3:1.5 A3:.5 F#3:1 | E3:2 C#3:1 | D3:2 -:1 | -:3', C, 28, .5, P)), R, .8, -.3)
    for t, ns, v in ((89., ('D6', 'A6'), .42), (95., ('G6', 'D7'), .38), (101., ('D6', 'A6'), .42), (102.5, ('F#6', 'D7'), .34)):  # o Pisco, velho, acha graça
        for k, n in enumerate(ns): ce.poe(R(t + k * .5), celesta(nota(n), 2., v), 1.1, -.3); vd.poe(R(t + k * .5), taca(nota(n), 2.6, v * .8), .8, .3)
    # 6: a caixinha termina o motivo
    toca_caixa(cx, [(108., 1.5, 86, .62), (109.5, .5, 93, .55), (110., 1, 91, .52), (111., 1.6, 96, .5), (113.4, 4, 98, .55)], R, (), 1.15, d=4.); toca_caixa(cx, [(113.4, 4, 86, .4), (113.4, 4, 78, .35)], R, (), 1., d=4.5)
    for (b, d, c), v in zip(P, V):
        i = b * C; bi = int(b); u = float(R((b + d) * C) - R(i)) / SR; f = f_[bi]; L = leque(c, 38, 10); fim = bi == 38; todos = 12 <= b < 28; miudo = 28 <= b < 36
        if not miudo: co.poe(R(i) - .25 * SR * (b > 0), cordas(v + ([v[1] + 12, v[2] + 12] if f > .85 else [v[1] + 12] if f > .5 else []), u + (.8 if not fim else 5.), f, .8 if f < .5 else .35, .8 if not fim else 4., 1700 + 2700 * f, 5, 11, 1.15), 1.)
        if not miudo and (b >= 4): bx.poe(R(i), baixo(grave_de(c, 32 if b < 12 else 31), u + (.15 if not fim else 4.), .36 + .55 * f), 1.)
        if 6 <= b < 28: cr.poe(R(i) - .12 * SR, coro(v[1:] + ([v[2] + 12] if f > .7 else []), u + .5, f * .9, 'u' if f < .5 else 'o' if f < .8 else 'a', .4, .6, 6), 1.)
        if b < 28 and b >= 2 or b >= 36 and not fim:
            q = .5 if b < 8 or b >= 36 else .25
            for k in range(int(round(d * C / q))): j = ((0, 2, 3, 4, 5, 4) if q == .5 else (0, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4))[k + (6 if b != bi and q == .25 else 3 if b != bi else 0)]; hp.poe(R(i + k * q) + hum(6), harpa(L[j] + 12 * todos, 2.4, (.30 + .3 * f) * (1.2 if k == 0 else .9)), 1., -.45 + .08 * k)
        if todos:
            r = grave_de(c, 36)
            if b == bi:
                ti.poe(R(i) + hum(3), timpano(r, .8 if bi % 2 == 0 else .55), 1.); ti.poe(R(i + 2) + hum(3), timpano(r, .35), 1.); bateR(tb, i, R, .5, 'X...x.' if bi % 2 == 0 else 'x..oxo', alfaia, 1.); bateR(tb, i, R, .5, 'o-xo-x', lambda w: caxixi(w * .8), .6, .4); sn.poe(R(i), sino(62 + (cifra(c)[0] - 2) % 12, 4.5, .9 if bi in (12, 20) else .5), 1., .3 if bi % 2 else -.3)
            for k in range(int(round(d * 6))): ce.poe(R(i + k * .5 + .25) + hum(4), celesta(L[(4, 6, 5, 7, 6, 5)[k]] + 24, 1.4, .4), .7, .6 * np.sin(k * 1.6))
        if miudo:
            r = grave_de(c, 38); pz.poe(R(i) + hum(5), pizz([r], .8, .7), 1.1)
            for k in (1, 2): pz.poe(R(i + k) + hum(7), pizz([x for x in v[-3:]], .5, .42), 1., .15)
            if b % 2: tb.poe(R(i + 2.5), oco(62, .3), .6, .4)
    for k in range(24): ti.poe(R(30 + k * .25), timpano(45, .10 + .03 * k), 1.); tb.poe(R(30 + k * .25), alfaia(.05 + .03 * k), .6)
    for t, w in ((36, 1.), (60, .8)): ti.poe(R(t), timpano(38, w), 1.2); sn.poe(R(t), prato(3.4, .8 * w), .55)
    sn.poe(R(36) - 2.4 * SR, prato(2.44, .8, True), .5); sn.poe(R(72) - 2.2 * SR, prato(2.24, .5, True), .45); sn.poe(R(72), prato(3.2, .5), .4)
    co.poe(R(98) - .4 * SR, cordas(notas('D4 A4 D5'), float(R(107) - R(98)) / SR + .8, .34, 1.6, 1.4, 2300), 1.)  # a lanterna do filhote pega
    vd.poe(R(113.4) - .2 * SR, vidro(notas('D5 A5 D6'), 7., .4, 1., 5.), 1.)
    for k, m in enumerate(notas('D3 A3 D4 F#4 A4 D5 F#5 A5')): hp.poe(R(113.4) + (.06 * k + .003 * k * k) * SR, harpa(m, 5., .5 - .02 * k), 1.1, -.5 + .13 * k)
    x = mesa('epílogo', [('violinos', me.fecha(.4, EQ_NAIPE + ((7000, 1.5, .7),), ir=ir), 0), ('trompas', tp.fecha(.45, EQ_METAL, ir=ir), -2), ('violoncelos', vc.fecha(.36, EQ_CELLO, ir=ir), -4), ('coro cantando', hc.fecha(.5, EQ_CORO, ir=ir), -4), ('coro', cr.fecha(.5, EQ_CORO, ir=ir), -8), ('cordas', co.fecha(.38, EQ_CORDAS, ir=ir), -6), ('caixinha', cx.fecha(.45, EQ_CX, ir=ir), -8), ('flauta', fl.fecha(.45, EQ_FL, ir=ir), -8), ('clarinete', cl.fecha(.42, EQ_CLAR, ir=ir), -8), ('fagote', fg.fecha(.36, EQ_FAG, ir=ir), -13), ('viola', vi.fecha(.3, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -10), ('harpa', hp.fecha(.35, EQ_HARPA, ir=ir), -9), ('celesta', ce.fecha(.5, EQ_VIDRO, ir=ir), -14), ('vidro', vd.fecha(.6, EQ_VIDRO, ir=ir), -17), ('baixo', bx.fecha(.14, EQ_BX, ir=ir), -6), ('pizzicato', pz.fecha(.35, EQ_PZ, ir=ir), -9), ('sinos e pratos', sn.fecha(.4, EQ_SINO, ir=ir), -11), ('tímpano', ti.fecha(.25, EQ_TAMB, ir=ir), -9), ('tambor', tb.fecha(.25, EQ_TAMB, ir=ir), -10), ('passarinhos', pa.fecha(1., (('high', 900),), ir=ir), -20)], -16.8)
    q = lambda b: float(R(b)) / N; x *= curva(N, ((0, 1.12), (q(12), 1.12), (q(30), .96), (q(36), 1.), (q(44), .84), (q(58), .92), (q(70), 1.14), (q(75), 1.10), (q(82), .95), (q(86), 1.1), (1, 1.1)))
    salvar('mus_epilogo', cauda(x, 2.8), alvo=-16.8, q=2)

# ================================================================== AMBIENTE: O OCO DA ÁRVORE
def amb_cerne_ar():
    """Ar oco: o tronco é um tubo de cem metros. O vento de fora passa pela boca dele e sobram só os harmônicos de Ré, quase voz."""
    n = 43 * SR; t = np.arange(n) / SR; k = lambda f: round(f * 43) / 43; raj = np.clip(1 + deriva_circ(n, 6, .4), .15, 2.2); boca = np.clip(deriva_circ(n, 9, 1.) - .2, 0, 2.2)
    y = np.stack([ruido_circ(n, lambda f: sino_f(f, 84, .8)) * raj + .55 * ruido_circ(n, lambda f: sum(a * np.exp(-((f - q) / (3 + q / 45)) ** 2) for q, a in ((73.4, 1.), (146.8, .8), (220.2, .6), (293.7, .3), (440.5, .14)))) * np.roll(raj, 9000 * c) ** 1.5 + .30 * ruido_circ(n, lambda f: np.exp(-((f - 196) / 6) ** 2) + .4 * np.exp(-((f - 392) / 9) ** 2)) * np.roll(boca, 14000 * c) ** 1.3 + .04 * ruido_circ(n, lambda f: sino_f(f, 900, .8)) * raj ** 2 for c in range(2)])
    y += sum(a * np.sin(2 * np.pi * k(f) * t + p) * (1 + .5 * np.sin(2 * np.pi * c / 43 * t + p)) for f, a, c, p in ((36.7, .35, 2, 1), (73.4, .4, 3, 0), (73.8, .3, 5, 1), (110., .14, 4, 2))); salvar('amb_cerne_ar', y, alvo=-30.5, circ=True, q=1.5)
def amb_cerne_madeira():
    """A madeira se acomoda: gemidos fundos, um estalo que corre pelo lenho, pancadas ocas de muito longe."""
    n = 47 * SR; F = Faixa(n); G = Faixa(n)
    for a, f, d, w in ((2.5, 88, 2.6, 1.), (10., 140, 1.5, .6), (17., 70, 3., .9), (25.5, 115, 2., .8), (33., 95, 2.4, .7), (41., 165, 1.3, .5)): F.poe(a * SR, mais(estala(rng.uniform(.3, .55), f, d), .25 * np.pad(casca(f * 5, .3, .6, .5), (int(d * .6 * SR), 0))), w, rng.uniform(-.8, .8))
    for a, m, w in ((6.2, 45, .5), (6.55, 43, .3), (21.3, 40, .6), (29.8, 47, .35), (30.4, 45, .3), (30.8, 40, .45), (38.5, 38, .6)): G.poe(a * SR, oco(m, w, 1.2), 1., rng.uniform(-.9, .9))
    for _ in range(16): F.poe(rng.random() * n, casca(rng.uniform(500, 1500), .06, rng.uniform(.1, .5), .4), .35, rng.uniform(-1, 1))
    a = F.fecha(1.1, (('low', 3200, 1), ('high', 55)), ir=ir_cerne()); b = G.fecha(2.2, (('low', 1200, 1),), ir=ir_cerne(), seco=.35); salvar('amb_cerne_madeira', a * db(-34 - lufs(a)) + b * db(-36 - lufs(b)), alvo=-33.5, circ=True, q=.5)
def amb_cerne_seiva():
    """A seiva sobe aos goles, dezesseis por volta: um empurrão surdo, um fio de bolhas que sobe de tom, um zumbido morno de Ré e Lá."""
    n = 37 * SR; F = Faixa(n); t = np.arange(n) / n; u = (t * 16) % 1; pul = np.exp(-u * 3.4) * np.minimum(1, u / .05); k = lambda f: round(f * 37)
    y = np.stack([sum(a * np.sin(2 * np.pi * k(f) * t + p + c) for f, a, p in ((73.4, .8, 0), (110.1, .5, 1), (146.8, .35, 2), (220.2, .16, 3), (293.7, .07, 4))) * (.30 + .9 * pul) for c in (0, .8)]) * .5 + .30 * np.stack([ruido_circ(n, lambda f: sino_f(f, 150, .7)) for _ in range(2)]) * pul ** 1.2
    for q in range(16):
        i = q * n / 16; pn = .7 * np.sin(q * 2.4); F.poe(i, grave(64, 40, .5, 9, .9), 1., pn * .3)
        for j in range(int(rng.integers(5, 10))): F.poe(i + (.10 + .11 * j * rng.uniform(.8, 1.2)) * SR, bolha(150 * 2 ** (j * .16 + rng.uniform(-.1, .1)), .12, .5, .55 * .9 ** j), .8, pn)
    z = F.fecha(.6, (('low', 1800, 1), ('high', 36)), ir=ir_cerne()); salvar('amb_cerne_seiva', y * db(-33 - lufs(y)) + z * db(-34 - lufs(z)), alvo=-32.5, circ=True, q=.5)
def pingo_resina(f=430, v=1.):
    """Gota de resina: grossa, sem respingo; bate no âmbar e o âmbar responde lá em cima."""
    return junta(.9, (0, casca(f * 1.8, .04, .22 * v, .1)), (.004, bolha(f, .17, .22, .9 * v)), (.03, bolha(f * .55, .2, .12, .5 * v)), (.012, taca(int(round(69 + 12 * np.log2(f * 4 / 440))), .85, .3)[:int(.85 * SR)] * .20 * v))
def amb_cerne_gotas():
    n = 41 * SR; F = Faixa(n)
    for pn, f, w, per in ((-.6, 440, 1., 6.833), (.75, 587, .7, 4.556), (.1, 330, .85, 10.25), (-.95, 659, .45, 8.2)):
        a = rng.random() * per
        while a < 41:
            if rng.random() < .85: F.poe((a + rng.normal() * .04) * SR, pingo_resina(f * rng.uniform(.98, 1.02)), w * rng.uniform(.6, 1), pn)
            a += per
    salvar('amb_cerne_gotas', F.fecha(1.3, (('low', 4200, 1), ('high', 130)), ir=ir_cerne()), alvo=-35, circ=True, q=.5)
def s_pontos_cerne():
    for k, f in enumerate((440, 587, 370)): salvar(f'pt_resina_{k + 1}', espaco(pingo_resina(f), .8, (('low', 4600, 1), ('high', 120)), ir=ir_cerne(), cauda=1.4).mean(0), pico=-9, q=1)
    for k, (f, d, m) in enumerate(((95, 1.7, 45), (140, 1.1, 50), (75, 2.1, 40))): salvar(f'pt_lenho_{k + 1}', espaco(junta(d + .4, (0, estala(.45, f, d) * .8), (d * .7, oco(m, .5) * .8)), .6, (('low', 3000, 1),), ir=ir_cerne(), cauda=1.4).mean(0), pico=-8, q=1)

# ================================================================== O BREU
def risca(d, rit, pa, a=1100, b=4300): return chocalha(d, rit, a, b, pa, 4.) + .35 * chocalha(d, rit, 420, 1200, pa, 3.)  # estridulação: a pinça raspando na cara
def garganta_breu(d, pm, pa, rouco=.5):
    """A voz dele: pulsos lentos numa carapaça oca, no fundo do que se ouve como voz. pm em notas midi."""
    n = int(d * SR); f = hz(curva(n, pm)) * (1 + deriva(n, 22, .02 * rouco)); ph = np.cumsum(f) / SR; p = np.exp(-(ph % 1) * 6) * (1 + .3 * np.sin(np.pi * np.floor(ph))); p -= filt(p, 20); y = .35 * filt(p, 240)
    for fc, k, Q in ((190, 1.2, 3), (430, 1.5, 4), (880, .9, 5), (1650, .45, 6)): b, a = g._bp(fc, Q); y += k * lfilter(b, a, p)
    return (y * 1.6 + .5 * np.sin(np.pi * ph) + .12 * rouco * banda(branco(n), 500, 2600) * np.exp(-(ph % 1) * 5)) * curva(n, pa)
def s_breu():
    ic, ik = ir_cerne(), ir_cerne_curta(); s = SR
    # surge: patas que descem a fibra cada vez mais perto; pousa em 1,9 s; as pinças abrem em 2,35 e 2,6
    x = junta(3.5, (0, sopro_f(1.95, ((0, 120), (.9, 700), (1, 200)), ((0, 0), (.9, .7), (1, 0)), 1.2)), (.2, estala(.6, 105, 1.5) * .6), *[(1.8 * (j / 16) ** .72, junta(.25, (0, casca(760 - 24 * j, .12, .22 + .045 * j, .8)), (0, grave(150, 80, .14, 24, .02 * j)))) for j in range(16)], (1.9, grave(92, 27, 1.5, 2.8, 1.5, 7)), (1.9, quitina(1.)), (1.905, casca(190, .5, 1.1, .7)), (1.95, terra_(1.2, 26, .4)), (2.35, casca(610, .22, .8, .9)), (2.6, casca(540, .26, 1., .9)), (2.61, osso(.8)), (1.95, garganta_breu(1.5, ((0, 38), (.4, 37), (.7, 36), (1, 34)), ((0, 0), (.2, .9), (.7, .7), (1, 0))) * .8))
    salvar('breu_surge', espaco(satura(x * .8, 1.4), .3, (('high', 24),), ir=ic, cauda=1.3), pico=-1.5)
    def passo(k):  # quatro patas por passo: a regra chama três vezes por segundo
        F = Faixa(int(.5 * s), False)
        for j in range(4): w = rng.uniform(.6, 1.); F.poe((j * (.048 + .006 * k) + rng.uniform(0, .008)) * s, junta(.4, (0, casca(rng.uniform(300, 520), .2, w, .8)), (0, grave(125, 56, .22, 18, .9 * w)), (.004, oco(47 + int(rng.integers(0, 5)), .5 * w, .35) * .5)), 1.)
        return espaco(F.b, .2, ir=ik, cauda=.3).mean(0)
    varia('breu_passos', 3, passo, pico=-5, q=2)
    x = junta(1.35, (0, estala(1.1, 380, .34) * .35), (.02, casca(620, .12, .3, .6)), (.12, sopro_f(.39, ((0, 260), (.8, 2300), (1, 800)), ((0, 0), (.82, 1), (1, 0)), 1.2) * 1.4), (.48, casca(330, .4, 1.3, .9)), (.498, casca(840, .16, .9, .9)), (.51, osso(1.)), (.48, grave(170, 44, .6, 8, 1.3)), (.60, casca(410, .3, .4, .4))); salvar('breu_garra', espaco(satura(x, 1.3), .16, ir=ik, cauda=.6), pico=-2)
    x = junta(1.05, *[(.05 + .052 * j, casca(430 + 95 * j, .10, .28 + .05 * j, .7)) for j in range(9)], (0, garganta_breu(.6, ((0, 36), (1, 43)), ((0, 0), (.8, .7), (1, 0))) * .45), (.18, sopro_f(.55, ((0, 420), (.8, 4300), (1, 1500)), ((0, 0), (.8, 1), (1, 0)), 2.) * 1.3), (.22, zune(.48, ((0, 60), (.85, 250), (1, 190)), ((0, 0), (.85, .8), (1, 0)), 1500, 1.6) * .55)); salvar('breu_ferrao', espaco(x, .14, ir=ik, cauda=.5), pico=-2.5)
    t = T(1.4); x = junta(1.7, (0, grave(140, 40, .7, 7, 1.4)), (0, casca(230, .4, 1.2, .8)), (.006, casca(1050, .08, .6, 1.)), (.02, estala(1.8, 420, .5) * .7), (.03, terra_(.7, 14, .4)), (.02, np.sin(2 * np.pi * 88 * t + 1.6 * np.sin(2 * np.pi * 176.5 * t)) * np.exp(-t * 3.2) * np.abs(np.sin(np.pi * np.cumsum(curva(len(t), ((0, 26), (1, 9)))) / SR)) * .55)); salvar('breu_crava', espaco(satura(x, 1.3), .2, ir=ik, cauda=.7), pico=-1.5)
    x = junta(1.1, (0, estala(2., 420, .14) * .9), (.07, casca(560, .22, 1.2, .9)), (.07, grave(110, 230, .22, 16, 1., 26)), (.085, casca(1400, .07, .7, 1.)), (.10, terra_(.7, 24, .6)), (.08, sopro_f(.5, ((0, 2600), (1, 500)), ((0, .8), (1, 0)), 1.2) * .6), (.12, garganta_breu(.6, ((0, 47), (1, 38)), ((0, 0), (.15, .7), (1, 0))) * .5)); salvar('breu_solta', espaco(x, .18, ir=ik, cauda=.6), pico=-3)
    n = int(1.75 * s); w = curva(n, ((0, 0), (.28, .25), (.53, 1), (.68, .8), (1, 0))); x = gira(svf(branco(n), 150 + 1500 * w ** 2, 1.3, 1) * w * 1.7 + .8 * np.sin(2 * np.pi * np.cumsum(38 + 40 * w) / SR) * w + .5 * chocalha(1.75, ((0, 18), (.5, 44), (1, 16)), 900, 3600, ((0, 0), (.5, 1), (1, 0)), 5.) + .35 * terra_(1.75, 30, .6)[:n], 0); salvar('breu_varre', espaco(x, .16, ir=ik, cauda=.6), pico=-2.5)
    F = Faixa(int(2.4 * s), False); F.poe(0, risca(.5, ((0, 26), (1, 70)), ((0, .1), (.85, 1), (1, 0))), .7); F.poe(0, garganta_breu(.6, ((0, 38), (1, 46)), ((0, 0), (.8, .9), (1, 0))), .7)
    for c in range(8):
        for j in range(4): w = rng.uniform(.6, 1.) * (1 if c < 6 else .75 - .2 * (c - 6)); F.poe((.45 + c * .175 + j * .036 + rng.uniform(0, .008)) * s, junta(.3, (0, casca(rng.uniform(320, 640), .13, w, .9)), (0, grave(135, 54, .2, 17, 1.1 * w))), 1.)
        F.poe((.55 + c * .175) * s, quitina(.5, 760), .5)
    n = int(1.7 * s); F.poe(.40 * s, svf(branco(n), 130 + 500 * curva(n, ((0, 0), (.5, 1), (1, 0))), .9, 0) * curva(n, ((0, 0), (.4, 1), (1, 0))), 1.2); salvar('breu_corre', espaco(satura(F.b * .8, 1.3), .16, ir=ik, cauda=.5), pico=-2.5)
    x = junta(1.7, (0, zune(.3, ((0, 90), (1, 230)), ((0, 0), (.85, .9), (1, 0)), 900, 1.8) * .7), (.22, sopro_f(.6, ((0, 900), (.2, 3000), (1, 700)), ((0, 0), (.1, 1), (.5, .5), (1, 0)), 2.) * 1.2), (.22, grave(230, 80, .3, 13, 1.)), (.3, gotejo(1.1, 24, 260, 1300, 1.3, 1.9, .6)), (.55, banda(branco(int(1.1 * s)), 2300, 6200) * curva(int(1.1 * s), ((0, 0), (.2, .30), (1, 0))) * (1 + deriva(int(1.1 * s), 60, .5)))); salvar('breu_cospe', espaco(x, .16, ir=ik, cauda=.6), pico=-3.5)
    # apaga: chupa a luz até 1,5 s, um vão, e solta o anel de breu
    n = int(1.6 * s); u = np.arange(n) / n; luzes = estilhaco(1.6, 40, 900, 3600, 1., 1.6, .30, .3)[:n]
    x = junta(1.7, (0, est(svf(branco(n), 3400 * (1 - u) ** 1.3 + 160, 2., 1) * u ** 1.6 * 1.5 + .5 * np.sin(2 * np.pi * np.cumsum(hz(86 - 40 * u ** 1.4)) / SR) * u ** 1.3 + luzes[::-1] * u)), (0, tremolo(notas('D3 Eb3 A3'), 1.6, .8, 1.4, .05, 1800) * .8)); salvar('breu_apaga', espaco(x, .2, (('high', 30),), ir=ic, cauda=.7), pico=-2)
    x = junta(2.3, (0, est(grave(76, 23, 2., 1.8, 1.6, 4))), (0, gira(svf(branco(int(1.7 * s)), curva(int(1.7 * s), ((0, 1500), (.3, 420), (1, 80))), .8, 0) * curva(int(1.7 * s), ((0, 1), (.2, .7), (1, 0))) * 1.6, 1.)), (0, coro(notas('D3 Eb3 Ab3'), 1.9, .9, 'u', .05, 1.5, 7) * .8), (0, est(quitina(1.)))); salvar('breu_onda', espaco(satura(x * .8, 1.3), .3, (('high', 22),), ir=ic, cauda=1.4), pico=-1.2)
    n = int(1.7 * s); x = junta(1.9, (0, est(sopro_f(1.7, ((0, 1700), (.4, 700), (1, 160)), ((0, 0), (.18, .9), (1, 0)), 1.1))), (0, est(folha(1.4, .3)[::-1] * .9)), (.1, est(sussurro(1.6, 6) * .5)), (0, vidro([62, 61], 1.7, .5, .1, 1.4) * .5), (0, est(garganta_breu(1.6, ((0, 38), (1, 30)), ((0, .7), (1, 0))) * .45)), *[(.1 + 1.2 * (k / 9) ** 1.4, est(casca(rng.uniform(500, 900), .06, .4 * (1 - k / 10)), rng.uniform(-.8, .8))) for k in range(9)]); salvar('breu_some', espaco(x, .4, ir=ic, cauda=1.2), pico=-5)
    x = junta(1.45, (.25, sopro_f(1.05, ((0, 240), (.85, 1700), (1, 420)), ((0, 0), (.5, .35), (.92, 1), (1, 0)), 1.1) * 1.4), (.25, np.sin(2 * np.pi * np.cumsum(curva(int(1.02 * s), ((0, 120), (1, 38)))) / SR) * curva(int(1.02 * s), ((0, 0), (.9, .8), (1, 0)))), (0, garganta_breu(1.2, ((0, 44), (1, 33)), ((0, .5), (.9, .8), (1, 0))) * .6), *[(.3 + .11 * j, casca(rng.uniform(420, 800), .08, .15 + .05 * j, .7)) for j in range(8)]); salvar('breu_cai', espaco(x, .2, (('high', 26),), ir=ic, cauda=.7), pico=-3)
    x = junta(2.1, (0, grave(112, 25, 1.8, 2.4, 1.7, 7)), (0, quitina(1.)), (.005, casca(170, .55, 1.2, .8)), (0, filt(branco(len(T(1.4))), 420) * np.exp(-T(1.4) * 4.5) * 2.2), (.04, estala(1.4, 210, .7) * .6), (.08, terra_(1.7, 46, .6)), *[(.14 + .07 * j * rng.uniform(.7, 1.3), casca(rng.uniform(380, 700), .14, .55 - .05 * j, .8)) for j in range(8)]); salvar('breu_pousa', espaco(satura(x * .8, 1.5), .28, (('high', 23),), ir=ic, cauda=1.), pico=-1)
    n = 3 * s; t = np.arange(n) / n; y = np.zeros(n)  # devora: a luz desce pela garganta, sem fim, e a barriga dele ronca
    for v in range(7): u = (t + v / 7) % 1; f = 73.42 * 2 ** ((1 - u) * 4.6); c = np.cumsum(f) / SR; c *= round(c[-1]) / c[-1]; y += np.sin(2 * np.pi * c + v) * np.sin(np.pi * u) ** 2 * (.5 + .5 * u)
    gole = np.maximum(0, np.sin(2 * np.pi * 3 * t)) ** 1.6; y = y * .55 * (.5 + .5 * gole) + ruido_circ(n, lambda f: sino_f(f, 330, .5)) * gole * .6 + .22 * ruido_circ(n, lambda f: sino_f(f, 1900, .4)) * np.roll(gole, 2600) * (1 + np.sin(2 * np.pi * 57 * t)) + .4 * np.sin(2 * np.pi * 110 * t + 2 * np.sin(2 * np.pi * 3 * t)) * (.4 + .6 * np.roll(gole, 9000)); y = y / np.abs(y).max() * curva(n, ((0, 0), (.12, 1), (.6, .8), (1, 0)))
    salvar('breu_devora', espaco(junta(3.3, (0, casca(430, .3, 1., .8)), (.09, casca(520, .25, .8, .8)), (.02, grave(120, 50, .4, 10, .9)), (.1, y)), .25, ir=ic, cauda=.9), pico=-3)
    m = int(.34 * s); f = curva(m, ((0, 520), (.5, 230), (1, 95))); x = junta(.8, (0, np.sin(2 * np.pi * np.cumsum(f) / SR) * curva(m, ((0, 0), (.2, .55), (1, 0)))), (.05, bolha(210, .2, -.35, .9)), (.16, grave(105, 46, .4, 10, 1.1, 18)), (.02, espuma(.35, ((0, 500), (.4, 800), (1, 240)), ((0, 0), (.3, .7), (1, 0)), 1.6, 40)), (.2, garganta_breu(.4, ((0, 38), (1, 34)), ((0, 0), (.3, .6), (1, 0))) * .4)); salvar('breu_come', espaco(filt(x, 1100, 'low', 1), .18, ir=ik, cauda=.4).mean(0), pico=-5)  # um gole surdo
    n = int(.85 * s); f = curva(n, ((0, 520), (.12, 930), (.5, 610), (1, 240))) * (1 + deriva(n, 40, .02)); x = junta(1.3, (0, casca(540, .3, 1.3, .9)), (.02, casca(1250, .12, .8, 1.)), (0, grave(180, 52, .5, 9, 1.1)), (.02, risca(.85, ((0, 96), (.3, 70), (1, 26)), ((0, .4), (.1, 1), (1, 0))) * 1.), (.02, satura(svf(g._serra(f, 0.) + .5 * g._serra(f * 1.494, .3), 2300, 1.6) * curva(n, ((0, 0), (.08, 1), (.5, .5), (1, 0))), 1.6) * .38), (.03, garganta_breu(.8, ((0, 45), (.2, 48), (1, 36)), ((0, .3), (.15, 1), (1, 0)), 1.) * .6), (.03, estilhaco(.6, 16, 1500, 4200, 1., 4., .22, .25))); salvar('breu_ferido', espaco(x, .24, ir=ic, cauda=.9), pico=-2.5)
    # brilha: a luz bate e a casca canta: vidro frio (Ré Lá Mi, e um Dó# que não resolve) que acende em um quarto de segundo
    F = Faixa(int(3.0 * s), False); F.poe(0, vidro(notas('D5 A5 E6'), 2.9, .85, .22, 2.1), 1.); F.poe(.06 * s, vidro(notas('C#6 A6'), 2.7, .5, .35, 2.), .8)
    for k, m in enumerate(notas('D5 A5 C#6 E6 A6 C#7')): F.poe((.02 + .045 * k) * s, taca(m, 2.4, .7 - .06 * k), .55, -.7 + .28 * k)
    n = int(2.6 * s); F.poe(0, sopro_f(1.3, ((0, 900), (.25, 3300), (1, 1500)), ((0, 0), (.18, .30), (1, 0)), 2.), 1.); F.poe(0, garganta_breu(1.6, ((0, 41), (.3, 43), (1, 38)), ((0, 0), (.15, .8), (1, 0))), .40); F.poe(.02 * s, risca(.7, ((0, 60), (1, 24)), ((0, .6), (1, 0))), .30); salvar('breu_brilha', espaco(F.b, .5, (('high', 60), ('low', 7500, 1)), ir=ic, cauda=1.4), pico=-3)
    # refaz: a morte de trás para a frente; em 3,55 s o coração dele volta
    a = junta(3.5, (0, casca(300, .6, 1.2, .9)), (0, estilhaco(2.4, 60, 700, 3600, 1., 2.6, .35, .4)), (0, terra_(3.2, 80, .7)), (0, filt(branco(len(T(3.4))), 700) * np.exp(-T(3.4) * 1.7) * .9), *[(.1 + .2 * j * rng.uniform(.8, 1.2), casca(rng.uniform(300, 900), .2, .8 - .06 * j, .8)) for j in range(11)])[::-1]
    F = Faixa(int(5.2 * s), False); F.poe(.03 * s, a, .9)
    for k, m in enumerate((33, 34, 35, 36, 37, 38)): d = .65 if k < 5 else 1.5; F.poe((.2 + .58 * k) * s, rugido([m + 12], d, .4 + .12 * k, 'u' if k < 4 else 'o'), .7); F.poe((.2 + .58 * k) * s, tremolo([m + 24, m + 30], d, .35 + .1 * k, .2, .12 if k < 5 else 1., 1900), .5)
    F.poe(3.55 * s, grave(80, 28, 1.6, 2.4, 1.4, 6), 1.); F.poe(3.55 * s, coracao(1.), 1.); F.poe(4.50 * s, coracao(.9), 1.); F.poe(3.56 * s, metais([26, 38, 39], 1.5, .8, .03, 1.1, 4, 1.), .7); F.poe(3.60* s, risca(.9, ((0, 30), (1, 14)), ((0, .8), (1, 0))), .4); salvar('breu_refaz', espaco(satura(F.b * .7, 1.3), .3, (('high', 24),), ir=ic, cauda=1.4), pico=-1.5)
    x = junta(2.6, *[(q, junta(.4, (0, garganta_breu(L, ((0, m + 1.5), (.25, m), (1, m - 2)), ((0, 0), (.12, 1), (.5, .5), (1, 0)), .9) * w), (0, risca(L * .8, ((0, 62), (1, 34)), ((0, .9), (1, 0))) * .55 * w), (0, casca(520 - 25 * k, .1, .3 * w, .7)))) for k, (q, L, m, w) in enumerate(((0, .2, 50, .8), (.24, .2, 49, .95), (.47, .2, 48, 1.), (.70, .2, 47, .95), (.94, .2, 46, .85), (1.2, .22, 45, .8)))], (1.52, garganta_breu(1., ((0, 44), (.3, 43), (1, 34)), ((0, 0), (.15, 1), (1, 0)), 1.)), (1.52, risca(.9, ((0, 40), (1, 12)), ((0, .7), (1, 0))) * .5), (0, est(np.zeros(10)).mean(0))); salvar('breu_risada', espaco(satura(x, 1.4), .45, (('high', 34),), ir=ic, cauda=1.6), pico=-2)
def s_breu_morre():
    """Sete segundos: rachas de luz da cauda à cabeça, a descida cromática que perde o chão, cinza e faísca; de 5,9 a 7,7 s os chifres da coroa caem, o maior por último."""
    F = Faixa(int(9.4 * SR), False); C = Faixa(int(9.4 * SR), False); s = SR; ic = ir_cerne(); esc = notas('D4 A4 D5 E5 A5 C#6 D6 E6 A6 D7')
    for k in range(13): t = 5. * (k / 13) ** .82; F.poe(t * s, junta(.8, (0, casca(rng.uniform(420, 900), .25, .5 + .045 * k, 1.)), (0, estilhaco(.7, 8 + k, 1300, 4300, 1., 4., .28, .25)), (.01, luz([esc[min(9, k * 10 // 13)]], .8, v=.45))), .9, .8 - 1.6 * k / 12)
    for k, (m, d) in enumerate(((50, .75), (49, .7), (48, .7), (47, .65), (46, .65), (45, .6), (44, .6), (43, .55), (41, 1.4))): t = .1 + sum((.75, .7, .7, .65, .65, .6, .6, .55, 1.4)[:k]) * .9; w = 1 - .07 * k; F.poe(t * s, rugido([m], d + .2, w, 'o' if k < 5 else 'u'), .8); F.poe(t * s, metais([m - 12, m], d + .1, w * .8, .03, .2, 3, .9), .6); F.poe(t * s, tremolo([m + 24, m + 31, m + 36], d + .1, w * .7, .1, .1, 3000), .6)
    F.poe(0, garganta_breu(5.4, ((0, 45), (.1, 49), (.5, 42), (1, 26)), ((0, .3), (.05, 1), (.6, .6), (1, 0)), 1.), .7); F.poe(0, risca(3.6, ((0, 88), (.4, 50), (1, 7)), ((0, .3), (.1, 1), (1, 0))), .5); F.poe(0, grave(110, 30, 1.6, 2.6, 1.3, 7), .9)
    n = int(1.2 * s); F.poe(4.0 * s, svf(branco(n), curva(n, ((0, 300), (1, 4200))), 1.4, 1) * curva(n, ((0, 0), (.92, 1), (1, 0))) ** 1.5, .7); F.poe(5.2 * s, junta(3., (0, grave(120, 27, 2.4, 1.9, 1.5, 7)), (0, sopro_f(2.4, ((0, 5200), (.15, 1700), (1, 260)), ((0, 1), (.1, .6), (1, 0)), .8, 0) * .9), (0, estilhaco(1.8, 60, 1200, 4800, 1., 2.8, .3, .35))), 1.)
    F.poe(5.2 * s, vidro(notas('D5 A5 E6 A6'), 3.6, .8, .03, 3.2), .8); F.poe(5.25 * s, subindo(notas('D5 E5 A5 D6 E6 A6 D7'), 3.4, 2.4, 60, .3, .5), .7); F.poe(5.4 * s, folha(2.6, .25), .5)
    for t, f, w in ((5.95, 610, .5), (6.2, 560, .6), (6.38, 640, .4), (6.66, 520, .7), (6.95, 590, .5), (7.12, 660, .3), (7.7, 400, 1.), (7.95, 480, .5), (8.1, 500, .3), (8.2, 505, .18)): C.poe(t * s, junta(.6, (0, casca(f, .3, w, .5)), (0, oco(57, .6 * w, .6) * .7), (0, grave(200, 110, .15, 22, .5 * w))), 1., .3 if f < 500 else -.35)
    a = np.ones(F.n); i, j = int(5.5 * s), int(6.15 * s); a[i:j] = np.linspace(1, .24, j - i); a[j:] = .24; salvar('breu_morre', espaco(satura(F.b * a * .6, 1.25) + C.b * 1.1, .38, (('high', 24),), ir=ic, cauda=1.6), pico=-1)

# ================================================================== O PISCO E OS FILHOTES
def pio(d, silabas, zumbe_=0., rouco=0., doce=.24):
    """Voz de bicho pequeno: cada sílaba (tempo, duração, nota, nota final, força, salto) é um assobio que sobe, floresce e fecha a boca."""
    y = np.zeros(int(d * SR))
    for t, L, m0, m1, v, sal in silabas:
        n = int(L * SR); u = np.arange(n) / n; q = np.arange(n) / SR; p = m0 + (m1 - m0) * (u * u * (3 - 2 * u)) + sal * np.sin(np.pi * np.minimum(1, u * 1.6)) + deriva(n, 30, .06) + .16 * np.sin(2 * np.pi * 27 * q) * np.clip((q - .09) / .08, 0, 1); ph = 2 * np.pi * np.cumsum(hz(p)) / SR; e = np.sin(np.pi * u ** .62) ** .9
        x = np.sin(ph) + doce * e * np.sin(2 * ph + .4) + .07 * e ** 2 * np.sin(3 * ph) + .10 * filt(branco(n), 200) * 7 * np.sin(ph) + .05 * banda(branco(n), 2500, 6000) * np.exp(-u * 9)
        if zumbe_: x = x * (1 - zumbe_ * .5 + zumbe_ * .5 * np.sin(2 * np.pi * 74 * q)) + rouco * np.sin(ph * .5) * (1 + filt(branco(n), 90) * 4)
        i = int(t * SR); k = min(n, len(y) - i); y[i:i + k] += (x * e * v)[:k]
    return y
def s_pisco():
    """As duas notas dele são Ré e Lá, as primeiras do motivo do herói."""
    ir = ir_mata(1.6, .7, 1.3, .8, 0, 46); fala = lambda nome, d, sil, pico=-7: salvar(nome, espaco(filt(pio(d, sil), 7000, 'low', 1), .16, (('high', 400),), ir=ir, cauda=.45).mean(0), pico=pico, q=3)
    fala('pisco_voz_1', .42, ((0, .09, 85, 86, .8, .6), (.13, .22, 91, 93, 1., 1.2))); fala('pisco_voz_2', .52, ((0, .07, 93, 93, .7, .8), (.10, .07, 91, 91, .7, .8), (.21, .24, 93, 98, .9, .5))); fala('pisco_voz_3', .5, ((0, .20, 86, 93, .8, 0), (.24, .20, 95, 91, .9, 1.))); fala('pisco_voz_4', .6, ((0, .06, 86, 87, .7, .5), (.08, .06, 90, 91, .75, .5), (.16, .06, 93, 94, .8, .5), (.26, .28, 98, 93, .9, .8)))
    fala('pisco_susto', .6, ((0, .11, 90, 101, 1., 0), (.12, .05, 98, 96, .7, .6), (.18, .05, 98, 96, .6, .6), (.24, .05, 97, 95, .5, .6), (.31, .14, 96, 91, .5, 0)), -5); fala('pisco_triste', 1.25, ((0, .38, 93, 92, .8, .5), (.42, .30, 89, 88, .65, .4), (.76, .44, 86, 81, .55, .3)), -8)
    # dá a luz: canta Ré Lá e se entrega; a voz afina e some, a luz fica
    F = Faixa(int(3.6 * SR), False); s = SR; F.poe(0, pio(1.9, ((.0, .3, 86, 86, .8, .5), (.36, .7, 93, 93, 1., .4), (1.15, .6, 91, 96, .5, 0))), .55, .1); F.poe(.1 * s, vidro(notas('D5 A5 D6'), 3.4, .7, 1.2, 1.6), .8)
    for k, m in enumerate(notas('D5 A5 B5 D6 E6 A6 B6 D7')): F.poe((.35 + .16 * k) * s, luz([m], 1.8, v=.5), .45, -.6 + .17 * k); F.poe((.35 + .16 * k) * s, celesta(m, 1.6, .5), .35, .6 - .17 * k)
    F.poe(.5 * s, sopro_f(2.2, ((0, 400), (.6, 2400), (1, 1400)), ((0, 0), (.6, .30), (1, 0)), 1.1), .8); F.poe(1.55 * s, cordas(notas('D4 A4 D5 A5'), 2., .6, .5, 1.3, 3000), .7); salvar('pisco_da_luz', espaco(F.b, .4, (('high', 120),), cauda=1.3), pico=-4)
    def tiro(k): m = (88, 90, 86)[k]; t = T(.15); f = hz(m) * (1 + .35 * np.exp(-t * 55)); y = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 34) + .16 * np.sin(4 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 55) + .16 * svf(branco(len(t)), 2200, 1.4, 1) * np.exp(-t * 60); return filt(y * np.minimum(1, t / .003) * rampa(len(t), .001, .03), 4500, 'low', 2)
    varia('pisco_tiro', 3, tiro, pico=-11, q=4)
    x = junta(1.7, (0, sopro_f(.9, ((0, 600), (.12, 4200), (1, 900)), ((0, 0), (.1, 1), (.4, .35), (1, 0)), .9) * .9), (.03, luz(notas('D5 A5 D6 A6'), 1.5, .018, .5)), (.03, vidro(notas('A5 D6'), 1.5, .7, .03, 1.2).mean(0) * .9), (.03, grave(150, 73, .5, 8, .7)), (.02, pio(.3, ((0, .22, 93, 98, .8, 0),)) * .5)); salvar('pisco_clarao', espaco(x, .3, cauda=.9), pico=-4)
    for k, sil in enumerate((((0, .10, 79, 81, .8, .8), (.13, .16, 84, 86, 1., .6)), ((0, .24, 81, 84, .9, 1.6),), ((0, .07, 81, 81, .7, .6), (.10, .07, 81, 82, .8, .6), (.20, .20, 86, 81, .9, .8)))): salvar(f'filhote_{k + 1}', espaco(filt(junta(.5, (0, pio(.45, sil, .7, .22, .34)), (0, casca(1900, .03, .12, .5)), (.02, chocalha(.3, ((0, 50), (1, 34)), 900, 2600, ((0, 0), (.3, .12), (1, 0)), 3.))), 5600, 'low', 1), .14, (('high', 260),), ir=ir, cauda=.4).mean(0), pico=-8, q=3)

# ================================================================== O HERÓI QUE MUDA, O ÂMBAR, AS LUZES
def s_muda():
    x = junta(1.25, *[(t, junta(.5, (0, casca(f, .2, v, 1.)), (0, casca(f * 2.6, .06, .5 * v, 1.)), (.004, luz([m], .45, v=.34 * v)))) for t, f, v, m in ((0, 760, .7, 69), (.21, 880, .6, 74), (.38, 690, .8, 76), (.52, 960, .7, 79), (.63, 820, .9, 81), (.72, 1080, .8, 86))], (0, estala(1.3, 620, .95) * .45), (.1, sopro_f(1., ((0, 400), (1, 2600)), ((0, 0), (.85, .4), (1, 0)), 1.2))); salvar('muda_racha', espaco(x, .2, cauda=.6), pico=-5)
    F = Faixa(int(2.2 * SR), False); s = SR; F.poe(0, casca(520, .4, 1.3, 1.)); F.poe(.01 * s, casca(1250, .12, .9, 1.)); F.poe(0, grave(150, 52, .7, 7, 1.2)); F.poe(0, sopro_f(1., ((0, 5200), (.2, 2000), (1, 400)), ((0, 1), (.15, .6), (1, 0)), .8, 0), .8)
    for k in range(16): F.poe((.03 + rng.beta(1.2, 3) * 1.) * s, casca(rng.uniform(700, 2100), .07, rng.uniform(.2, .7), .8), .6, rng.uniform(-.9, .9))  # pedaços da casca velha
    F.poe(.03 * s, cordas(notas('D3 A3 D4 A4 D5'), 1.9, .85, .03, 1.5, 4200), .9); F.poe(.03 * s, metais(notas('D3 A3'), 1.2, .7, .03, .9, 3, .9), .5); F.poe(.03 * s, luz(notas('D5 A5 D6'), 1.6, .02, .5), .8); salvar('muda_estoura', espaco(satura(F.b * .8, 1.2), .28, cauda=.9), pico=-2.5)
    x = junta(2.1, *[(t, casca(f, .09, v, .5)) for t, f, v in ((0, 900, .5), (.09, 1150, .45), (.17, 780, .55), (.30, 1020, .35))], (.05, grave(100, 62, .4, 10, .7)), *[(.30 + .11 * k, mais(luz([m], 1.4, v=.42), .45 * viola(m - 12, 1.4, .7))) for k, m in enumerate(notas('D5 A5 G5 C6'))], (.78, luz(notas('D6 A6'), 1.3, .02, .45)), (.78, cordas(notas('D4 A4 D5 A5'), 1.3, .55, .08, 1., 3000).mean(0) * .8), (.30, zumbe(1.2, 82, (1, .7, .5, .3, .2, .1), .02, 6, 1500, .15)* curva(int(1.2 * SR), ((0, 0), (.3, .12), (1, 0))))); salvar('muda_pronta', espaco(x, .3, cauda=.9), pico=-5)
def s_ambar():
    """Gota de âmbar: mel, vidro e madeira. Ré Mi Sol Lá: sobe sem dizer se é maior ou menor. O jogo toca em ordem."""
    for k, m in enumerate(notas('D6 E6 G6 A6')): t = T(.6); x = .9 * celesta(m, .6, .6) + .5 * taca(m, .6, .5) + .45 * marimba(m - 12, .6, .7) + .5 * np.pad(bolha(hz(m - 12), .07, .6, .8), (0, len(t) - len(T(.07)))) + .16 * np.pad(taca(m + 12, .5, .35), (len(t) - len(T(.5)), 0)) * (t > .1); salvar(f'ambar_{k + 1}', filt(x, 5600, 'low', 1) * np.minimum(1, t / .003) * rampa(len(t), .001, .12), pico=-9, q=4)
    x = junta(1.1, *[(.05 * k, mais(celesta(m, .8, .6) * .7, .4 * marimba(m - 12, .6, .6))) for k, m in enumerate(notas('A6 G6 E6 D6'))], (.2, casca(620, .15, .7, .5)), (.2, grave(170, 85, .25, 14, .8)), (.21, luz(notas('D5 A5'), .8, .01, .45))); salvar('ambar_gasta', espaco(x, .18, cauda=.5), pico=-7, q=3)
    x = junta(.5, (0, oco(57, .7, .4)), (.13, oco(55, .8, .4)), (0, celesta(75, .3, .3) * .3), (.13, celesta(74, .35, .3) * .3)); salvar('ambar_falta', filt(x, 2600, 'low', 1), pico=-9, q=3)
def s_poderes():
    n = int(.8 * SR); u = np.arange(n) / n; f = hz(50 + 24 * u ** 1.25); x = .55 * np.sin(2 * np.pi * np.cumsum(f) / SR) + .30 * np.sin(2 * np.pi * np.cumsum(f * 1.5) / SR) * u + .28 * svf(g._serra(f, 0.), 500 + 2600 * u ** 2, 1.4) + .30 * svf(branco(n), 500 + 3000 * u ** 1.5, 2.2, 1) * u; x = x * (.18 + .82 * u ** 1.3) * (1 + .22 * u * np.sin(2 * np.pi * np.cumsum(8 + 26 * u) / SR)) * rampa(n, .02, .015); salvar('chifre_carrega', junta(.8, (0, x), (0, estala(1.2, 700, .75) * .18)), pico=-6, q=3)  # termina no alto: solta emenda
    x = junta(1.5, (0, sopro_f(.8, ((0, 5000), (.2, 2000), (1, 400)), ((0, 1), (.2, .6), (1, 0)), .9, 0) * 1.1), (0, grave(190, 46, .8, 6, 1.4)), (0, casca(480, .25, 1., .8)), (.0, luz(notas('D5 A5 D6'), 1.1, .008, .6)), (.0, metais(notas('D3 A3 D4'), .8, .9, .01, .6, 3, 1.1).mean(0) * .9)); salvar('chifre_solta', espaco(satura(x, 1.3), .2, cauda=.8), pico=-2.5)
    n = int(.55 * SR); t = np.arange(n) / SR; f = hz(69) * (1 + 1.6 * np.exp(-t * 26)); x = junta(1., (0, (np.sin(2 * np.pi * np.cumsum(f) / SR) + .4 * np.sin(2 * np.pi * np.cumsum(f * 1.5) / SR) + .25 * svf(g._serra(f * .5, 0.), 1800, 1.2)) * np.exp(-t * 7) * np.minimum(1, t / .003)), (0, sopro_f(.4, ((0, 4200), (.3, 2400), (1, 900)), ((0, 1), (.3, .5), (1, 0)), 1.6) * .8), (0, grave(260, 90, .25, 14, .9)), (.03, luz(notas('A5 D6'), .8, .05, .3))); salvar('raio_luz', espaco(x, .16, (('low', 6500, 1),), cauda=.5), pico=-5, q=3)
    x = junta(.9, (0, sopro_f(.4, ((0, 700), (.25, 3000), (1, 900)), ((0, 0), (.2, 1), (1, 0)), 1.5) * .9), (0, grave(210, 80, .25, 16, .9)), *[(.016 * j * rng.uniform(.7, 1.3), casca(900 + 130 * j, .09, .75 - .05 * j, .7)) for j in range(9)], (.05, luz(notas('D5 G5 A5'), .6, .02, .3)), *[(.3 + .035 * j, casca(rng.uniform(1300, 2200), .04, .22 - .02 * j, .6)) for j in range(8)]); salvar('espinhos', espaco(x, .14, cauda=.4), pico=-4.5, q=3)
def s_explosao():
    """A luz que não coube. Um gole de 0,14 s, um piscar de vazio e o estouro aos 0,16 s, porque o jogo chama na hora do clarão (a subida longa está na música); depois vidro e coro."""
    F = Faixa(int(8.6 * SR), False); s = SR; c = .16; n = int(.14 * s); u = np.arange(n) / n
    F.poe(0, svf(branco(n), 260 + 6200 * u ** 2, 1.5, 1) * u ** 2.2 * 1.3 + .5 * np.sin(2 * np.pi * np.cumsum(hz(38 + 48 * u ** 1.6)) / SR) * u ** 1.8 + estilhaco(.5, 30, 1200, 4600, 1., 3., .4, .2)[:n][::-1] * u, 1.); 
    F.poe(c * s, grave(150, 24, 3.4, 1.1, 1.7, 8), 1.); F.poe(c * s, grave(64, 33, 2.4, 1.6, 1., 3), .8); F.poe(c * s, alfaia(1.), 1.1); F.poe(c * s, timpano(38, 1.), .9); F.poe(c * s, quitina(1.), .7); F.poe(c * s, sopro_f(3.2, ((0, 9000), (.08, 4200), (.3, 1500), (1, 200)), ((0, 1), (.06, .75), (.3, .28), (1, 0)), .7, 0), 1.3); F.poe((c + .02) * s, filt(branco(len(T(1.6))), 700) * np.exp(-T(1.6) * 3.6), 2.)
    F.poe(c * s, cordas(notas('D2 A2 D3 A3 D4 F#4 A4 D5 F#5 A5'), 6.2, 1., .01, 5.2, 5200, 5, 12), 1.4); F.poe(c * s, metais(notas('D2 D3 A3 D4 F#4'), 3.4, 1., .012, 2.6, 4, 1.2), .9); F.poe(c * s, coro(notas('D4 F#4 A4 D5 F#5 A5'), 7.6, 1., 'a', .03, 6.4, 8), 1.); F.poe((c + .2) * s, coro(notas('D5 A5'), 7.4, .6, 'u', 1.2, 5.6, 6), .6)
    F.poe((c + .03) * s, vidro(notas('D5 A5 D6 F#6 A6'), 7.8, .95, .05, 6.8), 1.1); F.poe(c * s, estilhaco(2.6, 110, 900, 5200, 1., 2.8, .5, .5), .8); F.poe(c * s, prato(4., 1.), .6); F.poe((c + .1) * s, subindo(notas('D5 F#5 A5 D6 E6 F#6 A6 D7'), 6.5, 5., 130, .34, .5), .7)
    for k, m in enumerate(notas('D6 A6 G6 C7 D7')): F.poe((c + 2.2 + (0, .75, 1.05, 1.6, 2.2)[k]) * s, taca(m, 3.4, .6 - .05 * k), .45, -.5 + .25 * k); F.poe((c + 2.2 + (0, .75, 1.05, 1.6, 2.2)[k]) * s, sino(m - 12, 3.4, .5), .22, .5 - .25 * k)
    cai = curva(F.n, ((0, 1.), ((c + .12) / 8.6, 1.), ((c + 1.3) / 8.6, .50), ((c + 3.6) / 8.6, .36), (1, .26)))  # o estouro bate e recua; a cauda fica embaixo
    x = espaco(satura(F.b * cai * .42, 1.25), .45, (('high', 24),), ir=ir_mata(5., 2.8, 4.2, 1.6, .8, 47), cauda=1.8); x = x / np.abs(x).max() * 1.5; salvar('explosao_luz', limitar(x, -1.8), pico=-1.8)
def s_historia():
    ig = ir_gruta(); im = ir_manha(); ic = ir_cerne(); s = SR
    # floresce: um sopro morno, botões que cedem, sinos miúdos subindo
    F = Faixa(int(3.8 * s), False); F.poe(0, sopro_f(2.6, ((0, 260), (.45, 1700), (1, 700)), ((0, 0), (.4, .8), (1, 0)), 1.), .9)
    for k in range(7): F.poe((.2 + .19 * k) * s, folha(.3, .45), .45, -.8 + .27 * k)
    for k, m in enumerate(notas('D5 E5 A5 B5 D6 E6 A6 B6 D7')): F.poe((.45 + .13 * k * (1 + .03 * k)) * s, sino(m, 2.2, .4), .30, .7 * np.sin(k * 1.9)); F.poe((.45 + .13 * k * (1 + .03 * k)) * s, celesta(m, 1.6, .5), .5, -.7 * np.sin(k * 1.9))
    F.poe(.5 * s, cordas(notas('D4 A4 D5 A5'), 2.8, .45, .8, 1.6, 2600), .7); salvar('floresce', espaco(F.b, .45, (('high', 110),), ir=im, cauda=1.4), pico=-5)
    # a estátua: a chama pega, o âmbar inteiro canta, e o Pisco, velho, chama como no primeiro dia: Ré Lá
    F = Faixa(int(5.6 * s), False); F.poe(0, casca(1500, .06, .4, .6)); F.poe(.02 * s, sopro_f(1.1, ((0, 300), (.3, 2200), (1, 900)), ((0, .1), (.25, .7), (1, 0)), .9), .7); F.poe(.15 * s, vidro(notas('D4 A4 D5 A5'), 5.2, .8, 1.1, 3.), 1.); F.poe(.3 * s, cordas(notas('D3 A3 D4 A4'), 4.8, .6, 1., 2.8, 2600, 5, 11), .9); F.poe(.9 * s, coro(notas('D4 A4 D5'), 4.2, .55, 'o', 1., 2.6, 6), .6)
    for t, n, v in ((.55, 'D5', .7), (1.05, 'A5', .7), (2.2, 'D6', .55), (2.7, 'A6', .5)): F.poe(t * s, sino(nota(n), 3.2, v), .45, -.25); F.poe(t * s, taca(nota(n), 3., v), .5, .25); F.poe(t * s, luz([nota(n)], 1.8, v=.4), .4)
    salvar('estatua_acende', espaco(F.b, .45, (('high', 50),), ir=im, cauda=1.5), pico=-3)
    x = junta(1.1, (0, casca(980, .2, 1.1, 1.)), (.012, casca(2100, .06, .8, 1.)), (0, estilhaco(.7, 16, 1100, 3600, 1., 4., .35, .25)), (.02, estala(1.5, 760, .5) * .5), (0, grave(200, 85, .25, 16, .7)), (.03, luz([81], .6, v=.25))); salvar('gaiola_racha', espaco(x, .3, ir=ic, cauda=1.), pico=-4)
    F = Faixa(int(3.4 * s), False); F.poe(0, casca(420, .5, 1.3, 1.)); F.poe(0, grave(150, 42, 1., 5, 1.2)); F.poe(0, estilhaco(2., 90, 800, 4200, 1., 2.6, .5, .4), .9, -.2); F.poe(.04 * s, estilhaco(1.8, 60, 1300, 5200, 1., 2.2, .4, .35), .7, .5); F.poe(0, sopro_f(1.1, ((0, 4200), (.3, 1600), (1, 400)), ((0, 1), (.2, .5), (1, 0)), .9, 0), .7); F.poe(.1 * s, terra_(1.6, 24, .4), .6, .2)
    F.poe(.18 * s, luz(notas('D5 A5 D6 A6'), 2.2, .05, .5), .8); F.poe(.18 * s, cordas(notas('D4 A4 D5 A5'), 2.6, .7, .1, 2., 3400), .8); F.poe(.75 * s, pio(.7, ((0, .12, 85, 86, .8, .6), (.16, .34, 91, 93, 1., 1.))), .28, .2); salvar('gaiola_quebra', espaco(satura(F.b * .85, 1.15), .34, (('high', 40),), ir=ic, cauda=1.3), pico=-2)
    # as três lanternas da casa: cada uma devolve um pedaço da cantiga
    for k, (mel_, ac) in enumerate(((((0, 'A5'), (.42, 'F#6'), (1.15, 'E6'), (1.55, 'C#6')), 'D2 D3 A3 D4 F#4 A4'), (((0, 'A5'), (.42, 'E6'), (1.15, 'D6'), (1.55, 'B5')), 'G2 D3 G3 B3 D4 G4'), (((0, 'A5'), (.36, 'D6'), (.72, 'F#6'), (1.1, 'A6'), (1.6, 'D7')), 'D2 D3 A3 D4 F#4 A4 D5'))):
        F = Faixa(int(5.0 * s), False); F.poe(0, casca(1500, .06, .4, .6)); F.poe(0, casca(700, .12, .3, .4)); F.poe(.02 * s, sopro_f(1., ((0, 250), (.3, 2400), (1, 1000)), ((0, .1), (.22, .9), (1, 0)), .8), .8); F.poe(.28 * s, grave(110, 36.7 if k != 1 else 49, 1.8, 2., 1., 8), .8); F.poe(.28 * s, oco(38 if k != 1 else 43, .9, 1.2), .8)
        F.poe(.26 * s, cordas(notas(ac), 4.2, .75 + .08 * k, .15, 3., 3200 + 400 * k, 5, 11), 1.); F.poe(.3 * s, coro(notas(ac)[2:], 4., .6 + .1 * k, 'o' if k < 2 else 'a', .3, 2.8, 6), .5)
        for t, m in mel_: F.poe((.45 + t) * s, caixinha(nota(m), 3., .8), .75, .15); F.poe((.45 + t) * s, luz([nota(m) - 12], 1.8, v=.4), .4, -.2)
        F.poe(1.2 * s, subindo(notas('D5 F#5 A5 D6 E6 F#6 A6') if k != 1 else notas('D5 G5 B5 D6 E6 G6 B6'), 3., 2.2, 26, .26, .5), .6); salvar(f'lanterna_colonia_{k + 1}', espaco(satura(F.b * .75, 1.1), .4, (('high', 30),), ir=ic, cauda=1.3), pico=-2)

FAZ = {k[2:]: f for k, f in list(globals().items()) if k.startswith('m_') and callable(f) and f.__module__ == __name__}
FAZ.update({k: f for k, f in list(globals().items()) if k.startswith('amb_cerne_') and callable(f)}, pontos_cerne=s_pontos_cerne, breu=s_breu, breu_morre=s_breu_morre, pisco=s_pisco, muda=s_muda, ambar=s_ambar, poderes=s_poderes, explosao=s_explosao, historia=s_historia)
if __name__ == '__main__':
    q = sys.argv[1:]
    if '--lista' in q: print(' '.join(FAZ)); sys.exit()
    for n in q or FAZ: g.semente(n); FAZ[n]()
