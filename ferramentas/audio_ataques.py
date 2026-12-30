"""Os sons dos golpes novos dos chefes: espinhos, bola, gosma, guincho, jato, ventania e a luz do ferrão.

Uso:   python3 ferramentas/audio_ataques.py              (todos)
       python3 ferramentas/audio_ataques.py guincho jato (só estes)
"""
import sys
from audio_cerne import *
import gerar_audio as g
from audio_terras_sons import faisca, gira, zune, espuma, splash, bolha, ronco

def _ar(d, f, a, q=1.2): return sopro_f(d, f, a, q)
def s_espinho():
    """Três estalos secos quase juntos e o assobio do que sai da garra."""
    ir = ir_mata(); x = junta(1.1, *[(.018 * k, est(quitina(.8, 620 + 140 * k), -.3 + .3 * k)) for k in range(3)], *[(.02 + .018 * k, est(_ar(.34, ((0, 5200 - 500 * k), (1, 1500)), ((0, 0), (.06, 1), (1, 0)), 2.4) * .7, -.4 + .4 * k)) for k in range(3)], (0, grave(230, 90, .22, 12., .7, 24)))
    salvar('louva_espinho', espaco(satura(x * .8, 1.3), .22, (('high', 90),), ir=ir, cauda=.6), pico=-3)
def s_bola():
    """Vinte e seis placas batendo uma na outra enquanto ela se fecha, e o tranco da roda pegando giro."""
    ir = ir_mata(); r = junta(1.3, *[(.75 * (k / 25) ** .7, est(quitina(.45 + .4 * k / 25, 430 + 11 * k), -.5 + k / 25) * (.4 + .5 * k / 25)) for k in range(26)])
    n = int(1.1 * SR); u = np.linspace(0, 1, n); x = junta(2.2, (0, r), (.72, grave(120, 38, .9, 4., 1.3, 10)), (.70, est(alfaia(.9)) * .8), (.60, svf(branco(n), 250 + 1500 * u, 1.2, 1) * u * (1 - u) * 2.6 * (.6 + .4 * np.sin(2 * np.pi * (6 + 16 * u) * u))))
    salvar('lacraia_bola', espaco(satura(x * .75, 1.5), .24, (('high', 36),), ir=ir, cauda=.8), pico=-2)
def s_gosma():
    ir = ir_mata(); x = junta(1.3, (0, est(splash(.8, .7, .5)) * .8), (0, grave(210, 55, .5, 7., 1., 14)), *[(.03 + .045 * k, est(bolha(260 + 130 * ((k * 5) % 7), .10, .7, .8), -.6 + .2 * k)) for k in range(7)], (0, banda(branco(len(T(.10))), 300, 3400) * np.exp(-T(.10) * 40) * 1.2))
    salvar('gosma_estoura', espaco(satura(x * .8, 1.4), .2, (('high', 45),), ir=ir, cauda=.6), pico=-3)
def s_guincho():
    """Primeiro o ar entrando; depois o grito, duas serras quase iguais que se roem, subindo além do que é confortável."""
    ir = ir_mata(); d = 1.35; x = junta(1.7, (0, _ar(d, ((0, 380), (.9, 2300), (1, 2600)), ((0, 0), (.85, 1), (1, 0)), 1.6) * .8), (0, g._serra(curva(int(d * SR), ((0, 62), (1, 108))), 0.) * curva(int(d * SR), ((0, 0), (.9, .30), (1, 0)))))
    salvar('urutau_puxa', espaco(x, .25, (('high', 70),), ir=ir, cauda=.6), pico=-5)
    d = 1.15; n = int(d * SR); t = np.arange(n) / SR; f = curva(n, ((0, 900), (.05, 1750), (.55, 1620), (1, 820))) * (1 + .035 * np.sin(2 * np.pi * 31 * t)); e = curva(n, ((0, 0), (.02, 1), (.6, .85), (1, 0)))
    voz = g._serra(f, 0.) + g._serra(f * 1.031, .3) + .7 * g._serra(f * 1.497, .6) + .5 * g._serra(f * .5, .1); v = svf(voz, 2600 + 1500 * e, 1.4) * e * .42 + banda(branco(n), 1800, 6500) * e * .35 * (.6 + .4 * np.sin(2 * np.pi * 57 * t))
    x = junta(2.6, (0, v), (0, grave(240, 70, .8, 5., .9, 9)), (0, est(faisca(.5, 40, 2., 1., .4)))); salvar('urutau_guincho', espaco(satura(x * .9, 1.8), .36, (('high', 110), ('low', 7800)), ir=ir, cauda=1.1), pico=-2)
def s_tonto():
    """Ouvido apitando e sininhos rodando em volta da cabeça."""
    ir = ir_mata(); n = int(1.7 * SR); t = np.arange(n) / SR; ap = np.sin(2 * np.pi * 3100 * t) * curva(n, ((0, 0), (.03, .16), (1, 0)))
    x = junta(2.2, (0, ap), *[(.16 * k, est(celesta([88, 91, 86, 93][k % 4], .9, .6), np.sin(k * 1.3)) * (.6 - .045 * k)) for k in range(10)], (0, grave(130, 60, .5, 6., .6, 9))); salvar('tonto', espaco(x, .4, (('high', 120),), ir=ir, cauda=1.), pico=-7)
def s_jato():
    ir = ir_mata(2.8, 1.9, 2.4, .5, .3, 21); d = 1.5; n = int(d * SR); e = curva(n, ((0, 0), (.03, 1), (.82, .85), (1, 0))); a = espuma(d, ((0, 900), (.05, 2600), (1, 1500)), ((0, 0), (.03, 1), (.82, .85), (1, 0))); a = a if a.ndim == 1 else a.mean(0)
    x = junta(2.2, (0, a[:n] * 1.1), (0, banda(branco(n), 160, 900) * e * .8), (0, svf(branco(n), 420 + 260 * np.sin(2 * np.pi * 9 * np.arange(n) / SR), 1.1) * e * .7), (0, grave(170, 48, .6, 5., 1.2, 12)), (0, est(splash(1., .9, .8)) * .7)); salvar('sapo_jato', espaco(satura(x * .8, 1.4), .2, (('high', 45),), ir=ir, cauda=.6), pico=-2)
def s_ventania():
    ir = ir_mata(2.0, .9, 1.4, .8, .25, 22); x = junta(1.9, (0, _ar(1.1, ((0, 300), (.10, 1700), (.5, 900), (1, 260)), ((0, 0), (.05, 1), (.45, .7), (1, 0)), 1.1) * 1.3), (0, _ar(1.0, ((0, 2600), (.2, 4800), (1, 1200)), ((0, 0), (.05, .8), (1, 0)), 2.) * .4), (0, est(ronco(.7, 92, .2, .7)) * .6), (0, grave(140, 42, .8, 4.5, 1.2, 11)))
    salvar('teiu_ventania', espaco(satura(x * .85, 1.5), .18, (('high', 36),), ir=ir, cauda=.6), pico=-2)
def s_laser():
    """A carga sobe em quinta e estremece; o tiro é um estalo com um fio que canta e cai."""
    ir = ir_cerne_curta(); d = .95; n = int(d * SR); u = np.linspace(0, 1, n); f = 110 * 2 ** (1.9 * u ** 1.4); t = np.arange(n) / SR; voz = g._serra(f, 0.) + .8 * g._serra(f * 1.5, .2) + .6 * g._serra(f * 2.01, .5)
    x = junta(1.5, (0, svf(voz, 500 + 4200 * u ** 1.6, 1.8) * u ** 1.2 * .5 * (.65 + .35 * np.sin(2 * np.pi * (9 + 30 * u) * t))), (0, est(faisca(d, 90, 2.4, 1., .6)) * .7), (0, _ar(d, ((0, 600), (1, 4200)), ((0, 0), (.95, .8), (1, 0)), 1.8) * .5)); salvar('breu_carrega', espaco(x, .25, (('high', 60),), ir=ir, cauda=.7), pico=-4)
    for k in (1, 2):
        d = .42; n = int(d * SR); e = np.exp(-np.arange(n) / SR * 8.5); f = curva(n, ((0, 2300 + 200 * k), (.12, 760), (1, 240))); v = (g._serra(f, 0.) + .7 * g._serra(f * 1.51, .3)) * e
        x = junta(1.5, (0, svf(v, 5200 * e + 500, 1.3) * .6), (0, banda(branco(len(T(.05))), 900, 9000) * np.exp(-T(.05) * 70) * 2.2), (0, grave(190, 38, .8, 5., 1.4, 13)), (.01, est(faisca(.35, 40, 1., 2.6, .8)))); salvar('breu_laser_%d' % k, espaco(satura(x * .85, 1.7), .28, (('high', 32),), ir=ir, cauda=.9), pico=-1.5)

FAZ = dict(espinho=s_espinho, bola=s_bola, gosma=s_gosma, guincho=s_guincho, tonto=s_tonto, jato=s_jato, ventania=s_ventania, laser=s_laser)
if __name__ == '__main__':
    for n in sys.argv[1:] or FAZ: g.semente(n); FAZ[n]()
