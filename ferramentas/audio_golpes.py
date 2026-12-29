"""Os sons dos golpes especiais: o raio, o trovão, o abalo e o enxame.

Uso:   python3 ferramentas/audio_golpes.py              (todos)
       python3 ferramentas/audio_golpes.py raio trovao  (só estes)
"""
import sys
from audio_cerne import *
import gerar_audio as g
from audio_terras_sons import faisca, gira, trovao

def s_raio():
    """A ponta do chifre junta a luz (0,22 s) e o feixe canta em quinta por um segundo e meio."""
    ir = ir_mata(); n = int(2.0 * SR); t = np.arange(n) / SR; e = curva(n, ((0, 0), (.10, .35), (.115, 1), (.72, .85), (1, 0))); f = curva(n, ((0, 220), (.11, 587), (.75, 587), (1, 440)))
    voz = sum(a * g._serra(f * r * (1 + deriva(n, 7, .002)), 0.) for r, a in ((1, .5), (1.5, .35), (2.003, .3))); x = svf(voz, 900 + 4200 * e, 2.2) * e * .55 + banda(branco(n), 2500, 9000) * e * .22 * (.7 + .3 * np.sin(2 * np.pi * 31 * t))
    x = junta(2.3, (0, x), (0, faisca(.24, 60, 2.6, 1., .8)), (.21, grave(190, 52, .7, 5., 1.1, 14)), (.22, est(celesta(86, 1.6, .7)) * .5), (.24, est(celesta(93, 1.5, .5)) * .4)); salvar('especial_raio', espaco(satura(x * .8, 1.4), .28, (('high', 60),), ir=ir, cauda=.8), pico=-3)
def s_trovao():
    ir = ir_mata()
    for k in (1, 2, 3):
        x = junta(1.9, (0, banda(branco(len(T(.04))), 400, 9500) * np.exp(-T(.04) * 80) * 2.4), (.012 * k, banda(branco(len(T(.13))), 600, 7500) * np.exp(-T(.13) * 30) * 1.4), (.03, faisca(.34, 50, 1., 3.2, .9)), (0, grave(150 + 14 * k, 40, .9, 5., 1.3, 11)), (.02, filt(branco(len(T(.7))), 1100) * np.exp(-T(.7) * 8) * 1.7))
        salvar('trovao_%d' % k, espaco(satura(x * .7, 1.6), .26, (('high', 30),), ir=ir, cauda=.9), pico=-2)
    n = int(.7 * SR); u = np.linspace(0, 1, n); x = junta(1.5, (0, faisca(.7, 110, 2.6, 1., .9) * (.3 + .7 * u)), (0, svf(g._serra(curva(n, ((0, 98), (1, 294))), 0.), 700 + 2600 * u, 1.6) * u ** 1.3 * .5), (.3, trovao(1.2, .6, 2) * .5)); salvar('especial_trovao', espaco(x, .25, (('high', 40),), ir=ir, cauda=.6), pico=-4)
def s_abalo():
    """A pancada no chão e os espinhos rasgando a terra para fora; o casulo se abre em lascas."""
    ir = ir_mata(); r = junta(1.3, *[(.05 + .035 * k, banda(branco(len(T(.09))), 500 + 90 * k, 3800 + 120 * k) * np.exp(-T(.09) * 34) * (1.1 - .05 * k)) for k in range(14)])
    x = junta(2.4, (0, grave(130, 30, 1.7, 3., 1.7, 9)), (0, est(alfaia(1.))), (0, est(quitina(1.)) * .8), (.02, filt(branco(len(T(.9))), 480) * np.exp(-T(.9) * 5) * 2.2), (0, r * .8)); salvar('especial_abalo', espaco(satura(x * .75, 1.6), .26, (('high', 26),), ir=ir, cauda=1.), pico=-1.5)
    x = junta(2.0, (0, est(quitina(1.))), (.02, r * .9), (0, grave(170, 44, 1.1, 4., 1.2, 10)), (.05, est(celesta(81, 1.5, .6)) * .4)); salvar('especial_abre', espaco(satura(x * .8, 1.4), .28, (('high', 30),), ir=ir, cauda=.9), pico=-2.5)
def s_enxame():
    ir = ir_mata(); L = notas('D5 F5 A5 C6 D6 F6 A6 D7')
    x = junta(2.2, (0, gira(banda(branco(len(T(1.0))), 900, 5000) * np.sin(np.pi * np.linspace(0, 1, len(T(1.0)))) ** 2 * .5, 1.5)), *[(.03 + .055 * k, est(celesta(m, 1.3, .7), -.6 + .17 * k) * .55) for k, m in enumerate(L)], (0, grave(220, 90, .5, 7., .6, 9))); salvar('especial_enxame', espaco(x, .34, (('high', 90),), ir=ir, cauda=1.), pico=-4)
    for k, m in ((1, 86), (2, 89), (3, 93)): x = junta(.7, (0, est(celesta(m, .6, .8))), (0, banda(branco(len(T(.05))), 1500, 7000) * np.exp(-T(.05) * 60)), (0, grave(260, 120, .16, 18., .6, 20))); salvar('especial_vaga_%d' % k, espaco(x, .2, (('high', 140),), ir=ir, cauda=.4), pico=-6)
    n = int(.42 * SR); u = np.linspace(0, 1, n); x = junta(2.6, (0, svf(branco(n), 300 + 3000 * u ** 2, 1.4, 1) * u ** 2 * .9), (.40, grave(160, 34, 1.7, 3., 1.5, 9)), (.40, filt(branco(len(T(1.2))), 1500) * np.exp(-T(1.2) * 4.5) * 1.6), *[(.42 + .05 * k, est(celesta(m, 1.6, .7), -.5 + .15 * k) * .4) for k, m in enumerate(L)]); salvar('especial_sol_fim', espaco(satura(x[..., int(.30 * SR):] * .8, 1.4), .32, (('high', 30),), ir=ir, cauda=1.2), pico=-2)
def s_avisos():
    ir = ir_mata(); x = junta(1.8, *[(.07 * k, est(celesta(m, 1.4, .8), -.2 + .2 * k) * .8) for k, m in enumerate(notas('A5 D6 A6'))], (0, grave(147, 146, .5, 5., .4, 5))); salvar('especial_pronto', espaco(x, .32, (('high', 120),), ir=ir, cauda=.9), pico=-6)
    x = junta(.5, (0, est(madeira(62, .7))), (.09, est(madeira(57, .6)))); salvar('especial_falta', espaco(x, .15, (('high', 90),), ir=ir, cauda=.3), pico=-10)
    x = junta(3.4, (0, est(quitina(.7)) * .6), (.05, coro(notas('D4 A4 D5'), 2.4, .6, 'a', .5, 1.2, 6) * .6), (0, grave(98, 73, 1.8, 2.4, .8, 4)), *[(.10 + .09 * k, est(celesta(m, 2.2, .7), -.5 + .2 * k) * .5) for k, m in enumerate(notas('D5 F#5 A5 D6 F#6 A6'))]); salvar('especial_aprende', espaco(x, .4, (('high', 50),), ir=ir, cauda=1.4), pico=-3.5)

FAZ = dict(raio=s_raio, trovao=s_trovao, abalo=s_abalo, enxame=s_enxame, avisos=s_avisos)
if __name__ == '__main__':
    for n in sys.argv[1:] or FAZ: g.semente(n); FAZ[n]()
