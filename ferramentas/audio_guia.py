"""As músicas da guia: a apresentação dos vigilantes, a memória da família e o Besouro Rei. Batem no segundo certo das cenas.

Uso:   python3 ferramentas/audio_guia.py                    (tudo)
       python3 ferramentas/audio_guia.py vigia rei          (só estas)
O ambiente longo de cada terra (mus_calma*) é outra oficina: ferramentas/gerar_ambiente.py.
"""
import sys
from audio_cerne import *
import audio_cerne as ac, gerar_audio as g
from audio_terras_musica import cauda

def pedal(n, v):
    """Ré e Lá graves que respiram: ciclos inteiros no laço, nenhuma emenda."""
    s = n / SR; t = np.arange(n) / SR; k = lambda f: round(f * s) / s; r = lambda c, p: .6 + .4 * np.sin(2 * np.pi * c * t / s + p)
    return np.stack([sum(a * np.sin(2 * np.pi * k(f) * t + p + e) * r(c, p) for f, a, c, p in ((36.7, .5, 5, 0), (73.4, .6, 7, 1), (73.7, .4, 11, 2), (110.1, .25, 9, 3), (146.8, .10, 13, 4))) for e in (0, .7)]).astype(np.float32) * v

def m_vigia():
    """Dezesseis segundos que só apertam: o Ré, o baixo do Breu descendo, o coração, a subida. As pancadas são do corte (vigia_golpe), porque as falas têm tamanhos diferentes."""
    N = int(17 * SR); ir = ir_cerne(); co, bx, qt, hm, tp, sb, cf, cr = [Faixa(N, False) for _ in range(8)]; s = SR
    pdl = pedal(N, .7) * curva(N, ((0, 0), (.10, .8), (.70, 1), (.76, .5), (1, 0)))
    for t, d, ns, f in ((.0, 4.8, 'D3 A3 Bb3', .32), (4.4, 2.5, 'D3 G#3 C4 E4', .55), (6.7, 2.5, 'C#3 G3 Bb3 E4', .62), (9.0, 6.2, 'D3 A3 Eb4 G#4 A4', .80)): co.poe(t * s, cordas(notas(ns), d, f, .5 if t else 1.6, .5, 1300 + 2400 * f, 5, 12, 1.15), 1.)
    linha(bx, naipe, mel('D3:2.2 C#3:2.2 C3:1.5 B2:1.5 Bb2:1.6 A2:3.4', 0, .8), s, 0, 1., 0., vozes=6, brilho=1700)
    for k in range(9): cf.poe((.4 + k * .86 if k < 5 else 4.4 + (k - 4) * .92) * s, coracao(.75 + .03 * k), 1.)
    for k in range(27): t = 9.2 + 5.2 * (k / 27) ** .82; qt.poe(t * s + hum(4), oco((38, 45, 43)[k % 3], .25 + .5 * k / 27, .6), .8, .5 * (-1) ** k)
    hm.poe(1.2 * s, harmonicos(nota('Eb6'), 3.6, .45, 2., 1.2), 1., .5); hm.poe(5.2 * s, harmonicos(nota('G#6'), 4., .5, 1.8, 1.2), 1., -.5); cr.poe(4.4 * s, coro(notas('D4 Eb4 A4'), 4.4, .55, 'o', 1.4, .8, 7), 1.); cr.poe(9.0 * s, coro(notas('D4 Eb4 G#4 A4 D5'), 6., .9, 'a', 3.2, .8, 7), 1.); sb.poe(1.9 * s, prato(2.54, .5, True), .7); sb.poe(9.3 * s, prato(5.4, .8, True), .8)
    x = mesa('vigia', [('cordas', co.fecha(.4, EQ_CORDAS, ir=ir), 0), ('graves', bx.fecha(.3, EQ_CELLO, ir=ir), -1), ('pancada', qt.fecha(.4, (('high', 28),), ir=ir), 0), ('metal', tp.fecha(.45, EQ_METAL, ir=ir), -3), ('coro', cr.fecha(.55, EQ_CORO, ir=ir), -4), ('harmônicos', hm.fecha(.8, (('high', 260),), ir=ir), -9), ('subida', sb.fecha(.3, (('high', 200),), ir=ir), -9), ('coração', cf.fecha(.08, (('high', 28),), ir=ir), -4), ('pedal', pdl, -8)], -17.5)
    salvar('mus_vigia', cauda(x, 1.6), alvo=-17.5, q=1.8)
    F = Faixa(int(4.4 * s), False); F.poe(0, junta(3.2, (0, grave(110, 30, 2.6, 2.2, 1.3, 8)), (0, est(quitina(1.))), (.01, est(alfaia(1.))), (0, est(timpano(38, 1.))))); F.poe(0, trompa([(0., 1.7, 50, .9)], 2.4, .9, vozes=4, brilho=.9), .8); F.poe(0, metais(notas('D2 A2 Eb3'), 1.5, .8, .02, .8, 3, .8), .6)
    salvar('vigia_golpe', espaco(satura(F.b * .8, 1.2), .35, (('high', 28),), ir=ir, cauda=1.2), pico=-3)

def m_rei_memoria():
    """Ele cai (0), o escuro (8,6), a família (14,0) e a mãe (cerca de 22). A caixinha toca a cantiga inteira pela primeira vez desde a queda, e para na dominante: quem resolve é mus_rei."""
    N = int(34 * SR); ir = ir_cerne(); s = SR; cx, co, cr, cf, vd, bx, fl, hp = [Faixa(N, False) for _ in range(8)]
    for t, d, ns, f in ((0., 4.4, 'D3 A3 F4 A4', .55), (3.6, 3.4, 'C3 G3 E4 G4', .42), (6.4, 4.2, 'Bb2 F3 D4', .30)): co.poe(t * s, cordas(notas(ns), d, f, .4, 1.6, 1900, 5, 10, 1.15), 1.)
    linha(fl, flauta, mel('A5:1.6 F5:.8 E5:1.6 D5:2.6', .9, .55), s, 0, 1., .1, vib=11, sopro=.2); vd.poe(8.0 * s, vidro(notas('D5 A5'), 6.4, .35, 1.8, 2.4), 1.)
    for t, w in ((8.8, .8), (10.1, .68), (11.6, .54), (13.4, .38)): cf.poe(t * s, coracao(w), 1.)
    C = 3; q = .60; t0 = 14.6; P = prog('D A7/C# Am7/C G/B Gm/Bb D/A E7/G# A7sus,A7'); V = conduz(P, 52, 71); K = canto(COLA().replace('A5:2 A4:1', 'A5:3'), C, 0, .7, P)
    for t, d, n, v in K: cx.poe((t0 + t * q) * s + hum(8), caixinha(n + 12, 3., v * (.7 + .3 * t / 24)), 1., .1)
    K2 = [((t0 + t * q), d * q, n, v * .8) for t, d, n, v in K if t >= 12]; linha(cr, coral, K2, s, 0, 1., 0., vozes=8, escuro=.6)
    for (b, d, c), v in zip(P, V):
        i = t0 + b * C * q; u = d * C * q; f = .22 + .05 * b; co.poe((i - .4) * s, cordas(v, u + 1.2, f, .8, 1.1, 1700 + 220 * b, 5, 9, 1.1), 1.); bx.poe(i * s, baixo(grave_de(c, 33), u + .2, .25 + .05 * b), 1.)
        for k, m in enumerate(leque(c, 50, 6)[:int(round(d * 6))]): hp.poe((i + k * q * .5) * s + hum(10), harpa(m, 2.6, .24 + .03 * b), 1., -.4 + .15 * k)
    x = mesa('rei, a memória', [('caixinha', cx.fecha(.6, EQ_CX, ir=ir), 0), ('cordas', co.fecha(.5, EQ_CORDAS, ir=ir), -3), ('coro', cr.fecha(.6, EQ_CORO, ir=ir), -4), ('flauta', fl.fecha(.7, EQ_FL, ir=ir), -3), ('harpa', hp.fecha(.4, EQ_HARPA, ir=ir), -9), ('coração', cf.fecha(.05, (('high', 28),), ir=ir), 0), ('vidro', vd.fecha(.7, EQ_VIDRO, ir=ir), -9), ('baixo', bx.fecha(.12, EQ_BX, ir=ir), -7)], -20)
    salvar('mus_rei_memoria', cauda(x, 2.8), alvo=-20, q=1.8)

T_COROA = 12.6  # o ouro fecha: plano 'floresta' (7,6) mais 5,0 do plano 'rei' em cena_rei.gd
def m_rei():
    """As cinco terras voltam uma a uma (viola, clarinete, rabeca, taças, violinos), o herói e a cantiga juntos em maior, a coroa em 12,6 s;
    depois não para: o último golpe se luta por cima da marcha, até 42 s."""
    C = 3; N = int(46 * SR); ir = ir_manha(); R = Regente([(0, 88), (15, 104), (18, 112), (90, 116)], crava=(18, T_COROA)); me, tp, cr, co, bx, ti, tb, ar, sn, sb, cl = [Faixa(N, False) for _ in range(11)]
    P = prog('Dadd9 Gadd9/D Bm7 G A7sus A7 ' + (HARA().replace('E7/G# A7 ', 'G6 A7 ') + HARB()) + 'D5'); V = conduz(P, 52, 74); M = min(23, len(P) - 1)
    up = 'D5:1.5 A5:.5 G5:1 | B5:3 | F#5:1.5 B5:.5 A5:1 | B5:2 D6:1 | E6:1.5 D6:.5 E6:1 | C#6:1.5 E6:.5 G6:1'; U = expressa(canto(up, C, 0, .8, P), .15)
    linhaR(cl, clarinete, dobra(de(U, 0, 6), -12), R, 1., -.3); linhaR(cl, flauta, de(U, 0, 9), R, 1., .2); linhaR(me, naipe, dobra(de(U, 6, 18), -12), R, .9, -.2, vozes=8); linhaR(me, naipe, de(U, 9, 18), R, 1., .1, vozes=10, brilho=4200)
    ha = HERA().split(' | '); ha[6:] = ['E6:2 D6:1', 'C#6:1 E6:1 G6:1']; ca = COLA().split(' | '); ca[6:] = ['G5:2 E5:1', 'A5:3']
    for j, (h, k) in enumerate(((' | '.join(ha), ' | '.join(ca)), (HERB(), COLB()))):
        H = expressa(canto(h, C, 6 + 8 * j, 1., P), .1); K = expressa(canto(k, C, 6 + 8 * j, .85, P), .1); linhaR(tp, trompa, dobra(H, -12), R, 1.1, -.15, vozes=5, brilho=1.1, sobra=.4); cantaR(tp, H, R, lambda n, d, v: metais([n - 12], d + .06, v * .8, .04, .16, 3, 1.1), .6); linhaR(me, naipe, H, R, 1., .1, vozes=12, brilho=4800, sobra=.4); linhaR(cr, coral, K, R, 1., 0., vozes=12, sobra=.5)
    for (b, d, c), v in zip(P, V):
        i = b * C; u = float(R((b + d) * C) - R(i)) / SR; cheio = b >= 6; f = .34 + .09 * b if not cheio else .92; L = leque(c, 38, 10); co.poe(R(i) - .15 * SR * (b > 0), cordas(v + ([v[1] + 12, v[2] + 12] if cheio else []), u + .5, f, .4, .5, 1800 + 2800 * f, 5, 11, 1.15), 1.); bx.poe(R(i), baixo(grave_de(c, 32), u + .1, .4 + .5 * f), 1.)
        if b >= 3: cr.poe(R(i) - .1 * SR, coro(v[1:], u + .4, f * .8, 'o' if not cheio else 'a', .3, .4, 6), .7)
        for k in range(12): j = (0, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4)[k]; ar.poe(R(i + k * .25) + hum(5), (viola if b < 1 else harpa)(L[j] + 12 * cheio, 1.8, (.28 + .3 * f) * (1.2 if k % 4 == 0 else .9)), 1., -.45 + .08 * k)
        if cheio:
            r = grave_de(c, 36); ti.poe(R(i) + hum(3), timpano(r, .9), 1.); ti.poe(R(i + 1.5) + hum(3), timpano(r, .5), 1.); ti.poe(R(i + 2.5) + hum(3), timpano(r, .6), 1.); bateR(tb, i, R, .25, 'X..x..X.x.xx', alfaia, 1.); bateR(tb, i, R, .5, 'o-xo-x', lambda w: caxixi(w), .5, .4); bateR(tb, i, R, .75, '.x.o', lambda w: oco(50, w * .8, .5), .6, -.4)
    for k in range(24): ti.poe(R(12 + k * .25) + hum(3), timpano(45, .10 + .75 * (k / 24) ** 1.6), 1.)
    sb.poe(R(18) - 3.6 * SR, prato(3.64, 1., True), .9)
    for t, w in ((18, 1.), (42, .9), (66, 1.)): sn.poe(R(t), prato(3.6, w), .7); sn.poe(R(t), sino(62, 5., .9 * w), 1., .2); sn.poe(R(t), sino(74, 4., .7 * w), 1., -.2); ti.poe(R(t), junta(2.4, (0, grave(120, 34, 1.9, 2.6, 1.3 * w, 8)), (0, est(timpano(38, w)))), 1.)
    for k, m in enumerate(notas('D5 F#5 A5 D6 E6 F#6 A6 D7')): sn.poe(R(18) + (.05 + .055 * k) * SR, celesta(m, 2.4, .8), .8, -.6 + .17 * k)
    x = mesa('o Besouro Rei', [('violinos', me.fecha(.4, EQ_NAIPE + ((7000, 1.5, .7),), ir=ir), 0), ('metal', tp.fecha(.42, EQ_METAL, ir=ir), 0), ('coro', cr.fecha(.5, EQ_CORO, ir=ir), -2), ('cordas', co.fecha(.38, EQ_CORDAS, ir=ir), -5), ('madeiras', cl.fecha(.5, EQ_CLAR, ir=ir), -3), ('mão', ar.fecha(.3, EQ_HARPA, ir=ir), -8), ('baixo', bx.fecha(.12, EQ_BX, ir=ir), -5), ('tímpano', ti.fecha(.2, EQ_TAMB, ir=ir), -4), ('tambor', tb.fecha(.2, EQ_TAMB, ir=ir), -5), ('pratos', sn.fecha(.4, EQ_SINO, ir=ir), -8), ('subida', sb.fecha(.3, (('high', 200),), ir=ir), -11)], -15.5)
    x *= curva(N, ((0, .60), (T_COROA * .6 / 46, .80), (T_COROA * .99 / 46, 1.0), (T_COROA / 46, 1.12), (1, 1.12))); salvar('mus_rei', cauda(x, 3.), alvo=-15.5, q=2)

FAZ = dict(vigia=m_vigia, rei_memoria=m_rei_memoria, rei=m_rei)
if __name__ == '__main__':
    q = sys.argv[1:]
    if '--lista' in q: print(' '.join(FAZ)); sys.exit()
    for n in q or FAZ: g.semente(n); FAZ[n]()
