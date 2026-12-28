"""As peças das quatro terras: voo, combate, chefe e chegada de cada uma, e o fim do jogo. Instrumentos e escrita: audio_terras.py.

Tudo é variação do mesmo motivo (Ré Lá Sol Dó Ré'):
  brejo  12/8 arrastado, clarinete e fagote, sapo no contratempo. Dórico sujo de blues (Mib e Láb de passagem).
  campo  viola em terças, flauta, pandeiro; mixolídio claro, em 126 batidas por minuto.
  gruta  o motivo em vidro, aumentado, com eco no compasso; os acordes andam de terça menor em terça menor (Ré, Fá, Láb).
  copa   o motivo inteiro sobre um baixo que desce Ré Dó Si Sib Lá: cordas, trompas, sinos e coro.
Os chefes viram o motivo de trás para a frente (Ré' Dó Sol Lá Ré).
"""
from audio_terras import *

def pad(F, P, V, C, spb, forca, som, g_=1., cedo=.2, sobra=.6):
    """Acordes longos: forca é um número ou uma função do compasso."""
    for (b, d, _), v in zip(P, V): F.poe(b * C * spb - cedo * SR, som(v, d * C * spb / SR + sobra, forca(b) if callable(forca) else forca), g_)
def mus(tema, terra, base, impulso, nome2, alvo, alvo2, q=3.0): camadas(f'{tema}_{terra}', {'base': base * db(alvo - lufs(base)), nome2: impulso * db(alvo2 - lufs(impulso))}, q)
def arma(*xs): return [Faixa(xs[0]) for _ in range(xs[1])]

# ================================================================== BREJO
def m_voo_brejo():
    spb = 13500; C = 12; N = 24 * C * spb; cl, fg, co, cr, bx, vi, sp, tb = arma(N, 8); mb, at, cx, bb, rc = arma(N, 5); ir = ir_brejo()
    P = prog('Dm9 Dm7 G9 Dm7 BbM7 Am7 EbL A7sus | Dm7 F6 Gm7 Dm7 BbM7 Gm7 EbM7 A7 | Gm9 Dm9 BbM7 F Gm7 Am7 Bb,C Dm9'); V = conduz(P, 50, 69)
    A = canto('D4:5 A4:1 G4:3 C5:3 | D5:8 -:1 C5:1 A4:2 | B4:5 G4:1 A4:3 B4:3 | A4:9 -:3 | D5:5 C5:1 A4:3 F4:3 | E4:5 G4:1 C5:3 A4:3 | G4:5 Bb4:1 D5:3 C5:3 | A4:8 -:4', C, 0, .8, P)
    B = canto('F3:5 A3:1 D4:3 C4:3 | A3:5 C4:1 F4:3 D4:3 | D4:5 Bb3:1 G3:3 Bb3:3 | A3:9 -:3 | Bb3:5 D4:1 F4:3 D4:3 | G3:5 Bb3:1 D4:3 Bb3:3 | G3:5 Bb3:1 Eb4:3 D4:3 | C#4:6 E4:3 A3:3', C, 8, .85, P)
    B2 = canto('A4:12 | C5:9 -:3 | Bb4:6 D5:6 | F5:9 -:3 | D5:12 | Bb4:6 G4:6 | Bb4:12 | A4:6 G4:6', C, 8, .5, P)
    D = canto('D5:5 Bb4:1 A4:3 G4:3 | F4:5 A4:1 D5:3 E5:3 | F5:5 D5:1 C5:3 Bb4:3 | A4:9 -:3 | Bb4:5 C5:1 D5:3 G5:3 | E5:5 C5:1 A4:3 G4:3 | F4:3 Bb4:3 G4:3 C5:3 | D5:9 -:3', C, 16, .85, P)
    linha(cl, clarinete, A, spb, 0, 1., .12); linha(cl, clarinete, B2, spb, 0, .8, .2); linha(cl, clarinete, D, spb, 0, 1., .12); linha(fg, fagote, B, spb, 0, 1., -.2)
    linha(fg, fagote, canto('-:12 | -:9 D3:2 F3:1 | G3:8 -:4 | -:6 A3:2 G3:1 F3:3 | D3:8 -:4 | C3:8 -:4 | Eb3:8 -:4 | E3:5 C#3:1 A2:3 -:3', C, 0, .55, P), spb, 0, .8, -.25); linha(fg, fagote, dobra(canto('-:12 | -:12 | -:12 | -:6 F4:2 E4:1 C4:3 | D4:9 -:3 | C4:9 -:3 | D4:6 E4:6 | F4:5 E4:1 D4:6', C, 16, .6, P), 0), spb, 0, .8, -.25)
    pad(co, P, V, C, spb, lambda b: .34 + .02 * (b % 8) + .14 * (b >= 16), lambda v, d, f: cordas(v, d, f, .9, .9, 1500))
    pad(cr, P[16:], [v[1:] for v in V[16:]], C, spb, .5, lambda v, d, f: coro(v, d, f, 'u', .9, .9, 5))
    for (b, d, c) in P:
        r = grave_de(c); q = r + 7 if (r + 7) % 12 in classes(c) else r + 12; meio = d < 1; L = leque(c, 50)
        for t, m, v, u in (((0, r, .85, 1.6), (5, q, .45, .5), (6, r, .7, 1.5), (11, r + 12, .4, .5)) if not meio else ((0, r, .8, 1.5), (5, q, .45, .5))): bx.poe((b * C + t) * spb + hum(6), baixo(m, u, v, False), 1.)
        for k, i in enumerate((0, None, 2, 3, None, 2, 4, None, 3, 2, None, 1) if not meio else (0, None, 2, 3, None, 4)):
            if i is not None: vi.poe((b * C + k) * spb + hum(9), viola(L[i], 2.4, (.42 if k % 6 == 0 else .3) * rng.uniform(.85, 1.1)), 1., -.35)
    for b in range(24):
        i = b * C
        bate(tb, i, spb, 1, 'X....-x....o' if b % 2 else 'X....-x..-..', alfaia, .9); bate(tb, i, spb, 1, '...-.....-..', lambda v: atabaque('g', v), .7, -.3)
        for t, tp, st, w, pn in ((3, 3, -3, .9, -.55), (9, 3, 0 if b % 2 else -5, .8, .55)): sp.poe((i + t) * spb + hum(8), coaxo(tp, st), w * rng.uniform(.8, 1.1), pn)
        if b % 2: sp.poe((i + 8) * spb, coaxo(0, 0), .5, .8); sp.poe((i + 11) * spb, coaxo(0, 0), .4, .8)
        if b % 4 == 3: sp.poe((i + 5) * spb, coaxo(1, -5), .22, -.8); sp.poe((i + 6) * spb, coaxo(1, -5), .16, -.8)
        # impulso: a mesma levada, com mais mãos
        L = leque(P[min(b, 22)][2] if b < 23 else 'Dm9', 62)
        for k in range(12):
            if k in (4, 10): continue
            mb.poe((i + k) * spb + hum(5), marimba(L[(0, 2, 3, 1, 0, 4, 3, 2, 1, 4, 0, 2)[k]], 1.3, (.7 if k in (0, 3, 6, 9) else .4) * rng.uniform(.85, 1.1)), .8, .35 * np.sin(k * 1.9))
        bate(at, i, spb, 1, 'o.-x.oo.-x.x', lambda v: atabaque('m', v), .8, -.3); bate(at, i, spb, 1, '...o.....x..', lambda v: atabaque('s', v), .7, .3); bate(cx, i, spb, 1, 'o.ox.oo.ox.o', caxixi, .7, .45)
        for t, m, w in ((0, 50, .6), (2, 50, .35), (3, 52, .5), (6, 50, .6), (8, 52, .35), (9, 50, .45), (11, 52, .4)): bb.poe((i + t) * spb + hum(6), berimbau(m, .7, w), .8, .2)
        bate(rc, i, spb, 1, '..-..o..-..x', reco, .7, -.6)
    x = mesa('voo_brejo', [('clarinete', cl.fecha(.42, EQ_CLAR, ir=ir), 0), ('fagote', fg.fecha(.36, EQ_FAG, ir=ir), -1), ('cordas', co.fecha(.36, EQ_CORDAS, ir=ir), -5), ('coro', cr.fecha(.6, EQ_CORO, ir=ir), -8), ('baixo', bx.fecha(.12, EQ_BX, ir=ir), -5), ('viola', vi.fecha(.4, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -8), ('sapos', sp.fecha(.55, (('low', 2600, 1), ('high', 140)), ir=ir), -11), ('tambor', tb.fecha(.25, EQ_TAMB, ir=ir), -7)], -18.8)
    y = mesa('  impulso', [('marimba', mb.fecha(.3, ir=ir), 0), ('atabaque', at.fecha(.25, (('high', 60),), ir=ir), -3), ('caxixi', cx.fecha(.25, (('high', 900),), ir=ir), -8), ('berimbau', bb.fecha(.25, (('high', 80),), ir=ir), -5), ('reco', rc.fecha(.3, (('high', 300), ('low', 5000, 1)), ir=ir), -11)], -22.5)
    mus('voo', 'brejo', x, y, 'impulso', -18.8, -22.5)

def m_combate_brejo():
    spb = 7875; C = 12; N = 28 * C * spb; mb, bx, fg, tb, co, cl = arma(N, 6); tp, lg, at, cx, al, rc, sp, cr = arma(N, 8); ir = ir_brejo()
    P = prog('Dm Dm F Gm Dm Dm Bb A7 | Dm C Bb A7 Gm Dm Eb A7 | Gm Gm Dm Dm Eb Eb A7 A7 | Dm C Bb A7'); V = conduz(P, 55, 74)
    for (b, d, c) in P:
        i = b * C; r = grave_de(c); L = leque(c, 50)
        for t, m, w in ((0, r, 1.), (2, r, .5), (3, r + 12, .7), (5, r + 7 if (r + 7) % 12 in classes(c) else r, .6), (6, r, .9), (8, r, .5), (9, r + 12, .65), (11, r - 1 if b % 2 else r + 7, .55)): bx.poe((i + t) * spb + hum(3), baixo(m, .5, w, False), 1.)
        for k in range(12): mb.poe((i + k) * spb + hum(4), marimba(L[(0, 2, 3, 1, 3, 2, 4, 3, 2, 1, 2, 3)[k]] + 12, .9, (.75 if k in (0, 2, 5, 6, 8, 11) else .4) * rng.uniform(.9, 1.08)), .9, .4)
        fg.poe(i * spb, sum_linhas([(0, 1.4, r + 12, 1.), (2, .8, r + 12, .6), (3, 1.4, r + 15 if 'm' in c else r + 16, .8), (5, .8, r + 12, .6), (6, 1.4, r + 19, .9), (8, .8, r + 17, .6), (9, 1.4, r + 15 if 'm' in c else r + 16, .8), (11, .8, r + 11 if b % 2 else r + 12, .6)], spb, fagote, C), 1., -.3)
        bate(tb, i, spb, 1, 'X.-o.xX.-..o', alfaia, 1., -.05); bate(tb, i, spb, 1, '...x..-..x.o', lambda v: atabaque('m', v), .7, -.35); bate(cx, i, spb, .5, 'x.-.o.x.-.o.x.-.o.x.-.o.', caxixi, .7, .45)
        bate(at, i, spb, 1, 'x.oX.ox.oX.x', lambda v: atabaque('s', v), .8, .3); bate(at, i, spb, 1, '.o..o..o..o.', lambda v: atabaque('m', v), .8, -.2); bate(al, i, spb, 1, 'X..x.xX..x.x', alfaia, 1.); bate(rc, i, spb, 1, '..x..x..x..x', lambda v: reco(v, .14), .7, -.6)
        for t, st, pn in ((3, -4, -.6), (9, -7, .6)): sp.poe((i + t) * spb, coaxo(3, st), .8, pn)
        if b % 8 == 7: bate(at, i + 6, spb, .5, 'o-ooxoxxxXxX', lambda v: atabaque('m', v), 1., .1)
        for k in range(12): lg.poe((i + k) * spb + hum(3), curtinha([no_acorde(c, 74 + (0, 3, 7, 3, 0, 3, 7, 10, 7, 3, 7, 3)[k])], .85 if k % 3 == 0 else .5), 1.)
    pad(co, P, V, C, spb, .55, lambda v, d, f: cordas(v, d, f, .15, .3, 2400), cedo=.06, sobra=.25)
    M = canto('D4:5! A4:1 G4:3 C5:3 | D5:9 -:3 | C5:5 A4:1 F4:3 C5:3 | Bb4:9 -:3 | D4:5! A4:1 G4:3 C5:3 | D5:6 F5:6 | D5:5 C5:1 Bb4:3 F4:3 | A4:9 -:3 | A4:5! F4:1 D4:3 A4:3 | G4:5 E4:1 C4:3 G4:3 | F4:5 D4:1 Bb3:3 F4:3 | E4:6 C#4:6 | D5:5! Bb4:1 G4:3 D5:3 | F5:5 D5:1 A4:3 F4:3 | G4:3 Bb4:3 Eb5:3 G5:3 | E5:9 -:3', C, 0, .85, P)
    M2 = canto('D5:9! Bb4:3 | G5:9 -:3 | A4:9 D5:3 | F5:9 -:3 | Eb5:9! Bb4:3 | G5:6 Eb5:6 | C#5:6 E5:6 | A5:9 -:3 | D5:5! A5:1 G5:3 F5:3 | E5:5 G5:1 E5:3 C5:3 | D5:5 F5:1 D5:3 Bb4:3 | C#5:6 E5:6', C, 16, .9, P)
    linha(cl, clarinete, [x for x in dobra(M, 0) if x[0] >= 8 * C], spb, 0, 1., .15)
    canta(tp, [(t, d, n, v) for t, d, n, v in M if t < 8 * C], spb, lambda n, d, v: metais([n - 12, n], d + .04, v, .03, .12, 3, .9)); canta(tp, M2, spb, lambda n, d, v: metais([n - 12] + ([n] if n < 76 else [n - 24]), d + .04, v, .03, .12, 3, 1.)); canta(co, M2, spb, lambda n, d, v: cordas([n, n - 12], d + .15, .9, .06, .2, 3800, 5, 12), 1.2)
    canta(cr, [x for x in M2 if x[1] >= 6], spb, lambda n, d, v: coro([n - 12, n], d + .2, v, 'o', .1, .3, 6)); linha(cl, clarinete, dobra(M2, 0), spb, 0, .8, .2)
    x = mesa('combate_brejo', [('baixo', bx.fecha(.06, EQ_BX, ir=ir), -3), ('marimba', mb.fecha(.22, ir=ir), -5), ('fagote', fg.fecha(.18, EQ_FAG, ir=ir), -5), ('clarinete', cl.fecha(.3, EQ_CLAR, ir=ir), 0), ('cordas', co.fecha(.28, EQ_CORDAS, ir=ir), -4), ('tambor', tb.fecha(.16, EQ_TAMB, ir=ir), -4), ('caxixi', cx.fecha(.18, (('high', 1000),), ir=ir), -13)], -18.6)
    y = mesa('  furia', [('metais', tp.fecha(.34, EQ_METAL, ir=ir), 0), ('cordas', lg.fecha(.2, EQ_CORDAS, ir=ir), -6), ('coro', cr.fecha(.42, EQ_CORO, ir=ir), -7), ('atabaque', at.fecha(.2, (('high', 60),), ir=ir), -4), ('alfaia', al.fecha(.15, EQ_TAMB, ir=ir), -4), ('reco', rc.fecha(.2, (('high', 300), ('low', 5000, 1)), ir=ir), -12), ('sapos', sp.fecha(.4, (('low', 2600, 1), ('high', 120)), ir=ir), -12)], -17.5)
    mus('combate', 'brejo', x, y, 'furia', -18.6, -17.5)
def sum_linhas(ns, spb, inst, C):
    """Um compasso de notas curtas num instrumento de fôlego."""
    return inst([(t * spb / SR, d * spb / SR * .8, m, v) for t, d, m, v in ns], C * spb / SR + .1, vib=0)

def m_chefe_brejo():
    """Sapo-Boi: tuba e tambor gingando em 12/8; ele é enorme, mas dança."""
    spb = 9600; C = 12; N = 24 * C * spb; tu, tb, tp, bx, sp, cl, ti, md = arma(N, 8); at, cx, lg, cr, th, co = arma(N, 6); ir = ir_brejo()
    P = prog('Dm Dm Dm Dm Gm Gm Dm Dm Eb Eb Dm Dm | Bb Bb A7 A7 | Dm Dm F F Ab G7 Eb A7'); V = conduz(P, 53, 72)
    for (b, d, c) in P:
        i = b * C; r = grave_de(c, 31); quieto = 12 <= b < 16; me = 3 if 'm' in c else 4
        rif = ((0, 1.7, 0, 1.), (2, .8, 0, .6), (3, 1.7, me, .85), (5, .8, 5, .6), (6, 1.7, 6, 1.), (8, .8, 5, .6), (9, 1.7, me, .8), (11, .8, 0, .6)) if b % 2 == 0 else ((0, 1.7, 0, 1.), (2, .8, -2, .6), (3, 2.6, 0, .9), (6, 1.7, me, .9), (8, .8, 1, .7), (9, 2.4, 0, .85))
        if quieto: rif = ((0, 1.5, 0, .7), (5, .8, 7, .5), (6, 1.5, 0, .6))
        for t, u, st, w in rif: tu.poe((i + t) * spb + hum(4), tuba([r + st], u * spb / SR, w), 1.); bx.poe((i + t) * spb + hum(3), baixo(r + st, .5, w, False), .8)
        bate(tb, i, spb, 1, 'X.-.-xX.o..x' if not quieto else 'x.....o.....', alfaia, 1.)
        if not quieto or b % 2 == 0: ti.poe(i * spb, timpano(r if r >= 36 else r + 12, .8 if not quieto else .4), 1.); ti.poe((i + 9) * spb, timpano(38 if c != 'Dm' else 45, .5 if not quieto else .25), .8)
        for t, st, w, pn in ((3, -7, 1., -.5), (9, -9, .9, .5)): sp.poe((i + t) * spb + hum(5), coaxo(3, st), w * (1 if not quieto else .7), pn)
        if b % 2: sp.poe((i + 5) * spb, coaxo(0, -7), .5, .7); sp.poe((i + 11) * spb, coaxo(0, -7), .5, .7)
        bate(md, i, spb, 1, '..x..x..x.xx' if not quieto else '..o..o..o..o', lambda v: madeira(74, v), .8, .4)
        # fúria: tercinas de mão, cordas e coro
        bate(at, i, spb, 1, 'xo-Xo-xo-Xox', lambda v: atabaque('m', v), .9, -.3); bate(at, i, spb, 1, '...X..-..X.x', lambda v: atabaque('s', v), .9, .3); bate(cx, i, spb, 1, 'o-xo-xo-xo-x', caxixi, .7, .5)
        for k in range(12): lg.poe((i + k) * spb + hum(3), curtinha([no_acorde(c, 62 + (0, 3, 7, 8, 7, 3, 0, 3, 7, 10, 8, 7)[k]) if k % 3 != 1 else no_acorde(c, 64) - 1, 74 + (r + 7 - 74) % 12], .95 if k % 3 == 0 else .5), 1.)
        cr.poe(i * spb - .05 * SR, coro([50 + (r - 50) % 12, 57 + (r + 7 - 57) % 12, 62 + (r - 62) % 12], C * spb / SR * .96, .9, 'o', .12, .3, 7), 1.)
    M = canto('D4:5! C4:1 G3:3 A3:3 | D3:9 -:3 | D4:5! C4:1 G3:3 Ab3:3 | A3:6 -:6 | G4:5! F4:1 D4:3 Bb3:3 | G3:9 -:3 | D4:5 C4:1 Ab3:3 F3:3 | D3:9 -:3 | Eb4:5! D4:1 Bb3:3 G3:3 | Eb4:3 D4:3 Bb3:6 | A3:5 C4:1 D4:3 F4:3 | D4:9 -:3', C, 0, .9, P); M3 = canto('D4:5! C4:1 G4:3 A4:3 | D5:9 -:3 | F4:5! Eb4:1 C4:3 A3:3 | F4:9 -:3 | Ab4:5! Gb4:1 Eb4:3 C4:3 | G4:5 F4:1 D4:3 B3:3 | Eb4:6 G4:6 | A4:6 C#5:6', C, 16, 1., P)
    for m in (M, M3): canta(tp, m, spb, lambda n, d, v: metais([n, n - 12] if n - 12 >= 38 else [n], d + .03, v, .025, .12, 4, 1.05)); canta(th, m, spb, lambda n, d, v: metais([n + 12], d + .03, v * .85, .025, .12, 3, .9)); canta(co, m, spb, lambda n, d, v: cordas([n + 12, n + 24], d + .1, v, .04, .15, 4200, 5, 12))
    q1 = canto('Bb4:2 A4:1 F4:2 D4:1 Bb3:6 | -:6 F4:2 E4:1 D4:3 | C#4:5 E4:1 G4:3 Bb4:3 | A4:9 -:3', C, 12, .8, P); linha(cl, clarinete, q1, spb, 0, 1., .2); linha(cl, fagote, dobra(canto('-:6 D4:2 C4:1 Bb3:3 | F4:9 -:3 | -:6 E4:2 D4:1 C#4:3 | E4:2 C#4:1 A3:2 G3:1 E3:6', C, 12, .8, P), -12), spb, 0, 1., -.25)
    x = mesa('chefe_brejo', [('tuba', tu.fecha(.18, (('high', 32), (120, 1., .9)), ir=ir), -1), ('baixo', bx.fecha(.06, EQ_BX, ir=ir), -6), ('trombones', tp.fecha(.34, EQ_METAL, ir=ir), 0), ('madeiras', cl.fecha(.4, EQ_CLAR, ir=ir), -3), ('alfaia', tb.fecha(.16, EQ_TAMB, ir=ir), -3), ('tímpano', ti.fecha(.25, EQ_TAMB, ir=ir), -6), ('sapos', sp.fecha(.4, (('low', 2400, 1), ('high', 70)), ir=ir), -8), ('madeirinha', md.fecha(.3, ir=ir), -15)], -17)
    y = mesa('  furia', [('atabaque', at.fecha(.2, (('high', 60),), ir=ir), -1), ('caxixi', cx.fecha(.18, (('high', 1000),), ir=ir), -11), ('cordas', lg.fecha(.22, EQ_CORDAS, ir=ir), -3), ('coro', cr.fecha(.42, EQ_CORO, ir=ir), -4), ('trompas', th.fecha(.36, EQ_METAL, ir=ir), -2), ('violinos', co.fecha(.3, EQ_CORDAS, ir=ir), -3)], -19.3)
    mus('chefe', 'brejo', x, y, 'furia', -17, -19.3)

# ================================================================== CAMPO
MIXO = [2, 4, 6, 7, 9, 11, 0]  # Ré mixolídio
def m_voo_campo():
    spb = 21000; C = 4; N = 48 * C * spb; vi, fl, rb, co, bx, pd, tp, ce = arma(N, 8); zb, tr, rg, mb = arma(N, 4); ir = ir_campo()
    P = prog('D5 D G D G D/F# C A | D5 D G D G D/F# C D | Bm G D A Bm G Em A | D D7sus G G C C Asus A | D5 D G D G D/F# C D | Bb C D D Bb C Asus A'); V = conduz(P, 55, 74)
    A1 = 'D5:1.5 A5:.5 G5:1 C6:1 | D6:3 C6:.5 A5:.5 | B5:1.5 G5:.5 A5:.5 B5:.5 D6:1 | A5:3 -:1 | B5:1 A5:.5 G5:.5 B5:1 D6:1 | A5:1 F#5:.5 A5:.5 D6:1 A5:1 | '; A = canto(A1 + 'G5:1 E5:.5 G5:.5 C6:1 B5:.5 G5:.5 | A5:3 -:1', C, 0, .75, P); A2 = canto(A1 + 'G5:1 E5:.5 G5:.5 C6:.5 D6:.5 E6:1 | D6:3 -:1', C, 8, .8, P); A3 = canto(A1 + 'G5:1 E5:.5 G5:.5 C6:.5 D6:.5 E6:1 | D6:3 -:1', C, 32, .9, P)
    B = canto('F#5:1 D5:.5 F#5:.5 B5:1.5 A5:.5 | G5:1 D5:.5 G5:.5 B5:1.5 A5:.5 | F#5:1 A5:.5 B5:.5 A5:1 F#5:1 | E5:3 -:1 | F#5:1 D5:.5 F#5:.5 B5:1 C#6:1 | D6:1.5 B5:.5 G5:1 B5:1 | E6:1 D6:.5 B5:.5 G5:1 B5:1 | C#6:2 B5:1 A5:1', C, 16, .85, P)
    D = canto('D4:3 A4:1 | G4:2 C5:2 | D5:4 | -:1 B4:1 D5:1 G5:1 | E5:3 C5:1 | G4:2 E5:2 | D5:4 | C#5:4', C, 24, .85, P)
    E = canto('D6:1.5 C6:.5 Bb5:1 F5:1 | E5:1 G5:1 C6:2 | D6:4 | -:2 A5:.5 B5:.5 C6:.5 A5:.5 | D6:1.5 C6:.5 Bb5:1 D6:1 | E6:1.5 D6:.5 C6:1 G5:1 | A5:4 | -:1 A5:.5 G5:.5 E5:.5 C#5:.5 A4:1', C, 40, .85, P)
    def dupla(m, w=.75, g_=1.):  # viola em terças: primeira e segunda voz
        for t, d, n, v in m: vi.poe(t * spb + hum(), viola(n - 12, 2., v * w + .15), g_, -.2)
        for t, d, n, v in terca(m, MIXO): vi.poe(t * spb + 200 + hum(), viola(n - 12, 2., v * w + .1), g_ * .85, .15)
    dupla(A); dupla(A3, .8); linha(fl, flauta, A2, spb, 0, 1., .15); linha(fl, flauta, A3, spb, 0, 1., .15); linha(rb, rabeca, B, spb, 0, 1., .25, solta=62); linha(fl, flauta, E, spb, 0, 1., .1)
    linha(fl, flauta, canto('-:4 | -:4 | -:4 | -:1 E6:.5 F#6:.5 E6:.5 C#6:.5 A5:1 | -:4 | -:4 | -:4 | -:1 A5:.5 B5:.5 C#6:.5 E6:.5 A5:1', C, 16, .5, P), spb, 0, .8, -.3); linha(fl, flauta, canto('-:4 | -:4 | -:2 G5:.25 A5:.25 B5:.25 C6:.25 D6:1 | -:4 | -:4 | -:2 G5:.5 A5:.5 C6:.5 D6:.5 | -:4 | -:4', C, 24, .5, P), spb, 0, .8, -.3)
    canta(co, D, spb, lambda n, d, v: cordas([n, n + 12], d + .2, .95, .14, .3, 4000, 6, 13), 1.2); canta(tp, D, spb, lambda n, d, v: trompas([n, n - 12], d + .1, .7, .08, .25)); canta(co, dobra(A3, 0), spb, lambda n, d, v: cordas([n], d + .1, .6, .05, .15, 4200, 5, 10), .7); canta(co, dobra(E, -12), spb, lambda n, d, v: cordas([n, n + 12], d + .2, .7, .1, .25, 4200, 5, 12), .9)
    pad(co, P, V, C, spb, lambda b: .30 + .14 * (b >= 8) + .14 * (b >= 24), lambda v, d, f: cordas(v, d, f, .35, .5, 2900), sobra=.45)
    for (b, d, c) in P:
        i = b * C; L = leque(c, 38); r = grave_de(c); q = r + 7 if (r + 7) % 12 in classes(c) else r + 12; cheio = 8 <= b < 16 or 16 <= b < 32 or b >= 40
        pt = (0, 2, 3, 1, 4, 3, 2, 5, 3, 2, 4, 3, 1, 3, 4, 2)
        for k in range(16 if cheio else 8):  # dedilhado corrido sob os outros; quando a viola canta, ela só acompanha
            u = .25 if cheio else .5; a = k in ((0, 3, 6, 8, 11, 14) if cheio else (0, 3, 6)); vi.poe((i + k * u) * spb + hum(4), viola(L[pt[k]] + (12 if cheio else 0), 1.3, (.52 if a else .30) * rng.uniform(.88, 1.08)), .9, -.25 if k % 2 else .1)
        for t, m, w, u in ((0, r, .9, .9), (1.5, r, .55, .4), (2, q, .75, .8), (3.5, r + 12 if b % 2 else q, .45, .35)): bx.poe((i + t) * spb + hum(4), baixo(m, u, w, False), 1.)
        bate(pd, i, spb, .5, 'x...o...' if b < 8 else 'x..oo.-.', lambda v: pandeiro('g', v), .9, .1); bate(pd, i, spb, .25, '..o-..o-..o-..oo', lambda v: pandeiro('p', v), .8, .2); bate(pd, i, spb, .5, '..o...o.', lambda v: pandeiro('t', v), .7, .1)
        # impulso: baião inteiro
        bate(zb, i, spb, .25, 'X..x..o.X..x....', zabumba, 1.); bate(zb, i, spb, .25, '....x.......x.o.', lambda v: zabumba(v, True), .8, -.1); bate(zb, i, spb, .25, 'x-oXx-oXx-oXx-oX', lambda v: pandeiro('p', v), .8, .35); bate(zb, i, spb, .5, 'x.xxx.xx', lambda v: pandeiro('t', v * .8), .6, .3)
        for k in range(8): tr.poe((i + k * .5) * spb + hum(3), triangulo(.7 if k % 2 else .45, k % 2 == 1), .6, -.5)
        bate(rg, i, spb, .25, '..x..xx...x..xx.', lambda v: rasgado(L[1:6], .3, v, v > .7), .9, -.35)
        for k in range(8): mb.poe((i + k * .5) * spb + hum(4), marimba(L[(1, 3, 2, 4, 3, 5, 4, 2)[k]] + 12, .9, .55 if k % 2 == 0 else .4), .7, .4)
        if b % 8 == 7: bate(zb, i + 2, spb, .25, 'ooxxxXXX', lambda v: pandeiro('t', v), .9, .2)
    x = mesa('voo_campo', [('viola', vi.fecha(.16, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -2), ('flauta', fl.fecha(.42, EQ_FL, ir=ir), 0), ('rabeca', rb.fecha(.3, EQ_CORDAS, ir=ir), -1), ('cordas', co.fecha(.34, EQ_CORDAS + ((7000, 2, .7),), ir=ir), -4), ('trompas', tp.fecha(.42, EQ_METAL, ir=ir), -5), ('baixo', bx.fecha(.08, EQ_BX, ir=ir), -5), ('pandeiro', pd.fecha(.2, (('high', 70),), ir=ir), -9)], -18.4)
    y = mesa('  impulso', [('zabumba e pandeiro', zb.fecha(.16, EQ_TAMB, ir=ir), 0), ('triângulo', tr.fecha(.3, (('high', 2500),), ir=ir), -11), ('rasgado', rg.fecha(.18, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -4), ('marimba', mb.fecha(.25, ir=ir), -4)], -22)
    mus('voo', 'campo', x, y, 'impulso', -18.4, -22)

def m_combate_campo():
    spb = 17400; C = 4; N = 36 * C * spb; vi, bx, rb, fl, pd, zb, rg, co = arma(N, 8); tp, sp, zz, tr, lg, cr = arma(N, 6); ir = ir_campo()
    P = prog('D5 D C G D5 D Bb C | D5 D C G D5 D Bb A | Bm Bm G G Em Em A A | Gm Gm D D Bb C D D | D C Bb A'); V = conduz(P, 55, 74)
    pv = (0, 2, 3, 1, 2, 3, 4, 2, 0, 3, 2, 4, 1, 3, 2, 3)
    for (b, d, c) in P:
        i = b * C; L = leque(c, 38); r = grave_de(c); q = r + 7 if (r + 7) % 12 in classes(c) else r
        for k in range(16): vi.poe((i + k * .25) * spb + hum(3), viola(L[pv[k]] + 12 * (k % 2), .8, (.8 if k in (0, 3, 6, 8, 11, 14) else .42) * rng.uniform(.9, 1.06)), 1., -.25)
        bate(rg, i, spb, .25, 'X..x..x...x.x.x.', lambda v: rasgado(L[1:6], .32, v, v > .8), .9, .3)
        for t, m, w in ((0, r, 1.), (.75, r, .7), (1.5, q, .7), (2, r, .9), (2.75, r + 12, .7), (3.5, q, .65)): bx.poe((i + t) * spb + hum(3), baixo(m, .5, w, False), 1.)
        bate(zb, i, spb, .25, 'X..x..x.X..x..o.', zabumba, 1.); bate(zb, i, spb, .25, '....X.......X..o', lambda v: zabumba(v, True), .8, -.1); bate(pd, i, spb, .25, 'x-oxx-oxx-oxx-ox', lambda v: pandeiro('p', v), .8, .3)
        bate(zz, i, spb, .25, 'xo-xo-xox-oxo-xX', lambda v: atabaque('m', v), .9, -.3); bate(zz, i, spb, .25, '...x..x....x..x.', lambda v: atabaque('s', v), .9, .3); bate(zz, i, spb, .5, 'X..xX.x.', alfaia, 1.); bate(tr, i, spb, .5, 'oxoxoxox', lambda v: triangulo(v, v > .6), .6, -.5)
        for k in range(16): sp.poe((i + k * .25) * spb + hum(3), curtinha([no_acorde(c, 74 + (0, 4, 7, 4, 0, 4, 7, 12, 7, 4, 0, 4, 7, 4, 0, 4)[k])], .95 if k in (0, 3, 6, 8, 11, 14) else .5, .13, 4800), 1.)
        if b % 8 == 7: bate(zb, i + 2, spb, .25, 'xxxxXXXX', lambda v: zabumba(v, True), .9)
    pad(co, P, V, C, spb, .5, lambda v, d, f: cordas(v, d, f, .1, .25, 3000), cedo=.05, sobra=.2)
    A1 = 'D5:1.5! A5:.5 G5:1 C6:1 | D6:1 A5:.5 F#5:.5 A5:2 | G5:1.5 E5:.5 C5:1 E5:1 | D5:1 G5:.5 B5:.5 G5:2 | D5:1.5! A5:.5 G5:1 C6:1 | D6:1 F#5:1 A5:2 | '; A = canto(A1 + 'Bb5:1.5 A5:.5 F5:1 D5:1 | E5:1 G5:1 C6:2', C, 0, .85, P); A2 = canto(A1 + 'Bb5:1 D6:.5 C6:.5 Bb5:1 F5:1 | A5:1 G5:.5 E5:.5 C#5:2', C, 8, .9, P)
    B = canto('F#5:1.5! D5:.5 B4:1 F#5:1 | B5:1 A5:.5 F#5:.5 D5:2 | G5:1.5! D5:.5 B4:1 G5:1 | B5:1 D6:.5 B5:.5 G5:2 | G5:1.5! E5:.5 B4:1 G5:1 | B5:1 A5:.5 G5:.5 E5:2 | A5:1 C#6:1 E6:1 C#6:1 | A5:4', C, 16, .9, P)
    D = canto('D5:3! Bb4:1 | G5:4 | F#5:3 D5:1 | A5:4 | Bb5:2! F5:1 D5:1 | C6:2 G5:1 E5:1 | D6:2 C6:1 A5:1 | F#5:2 A5:2 | D6:1.5! A5:.5 F#5:1 A5:1 | C6:1.5 G5:.5 E5:1 G5:1 | Bb5:1.5 F5:.5 D5:1 F5:1 | E5:1 A5:1 C#6:2', C, 24, .95, P)
    linha(rb, rabeca, A, spb, 0, 1., .2, solta=62); linha(fl, flauta, A2, spb, 0, 1., .1); linha(rb, rabeca, dobra(A2, -12), spb, 0, .8, .3, solta=50); linha(rb, rabeca, B, spb, 0, 1., .2, solta=62); linha(fl, flauta, D, spb, 0, 1., .1); linha(rb, rabeca, dobra(D, -12), spb, 0, 1., .3, solta=50)
    baixa8 = lambda n: [n - 12] if n < 80 else [n - 24, n - 12]
    canta(tp, [x for x in A if x[1] >= 1], spb, lambda n, d, v: metais([n - 12, n - 24], d, v * .8, .03, .12, 3, .9)); canta(tp, B, spb, lambda n, d, v: metais([n - 12], d + .03, v * .9, .03, .12, 3, 1.)); canta(tp, D, spb, lambda n, d, v: metais(baixa8(n), d + .04, v, .03, .12, 3, 1.05)); canta(lg, D, spb, lambda n, d, v: cordas([n, n - 12], d + .12, .95, .05, .18, 4600, 6, 13)); canta(lg, B, spb, lambda n, d, v: cordas([n], d + .1, .8, .05, .15, 4600, 6, 12), .8)
    canta(cr, [x for x in D if x[1] >= 1], spb, lambda n, d, v: coro([n - 12], d + .15, v, 'a', .06, .2, 7))
    x = mesa('combate_campo', [('viola', vi.fecha(.12, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -2), ('rasgado', rg.fecha(.14, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -6), ('baixo', bx.fecha(.06, EQ_BX, ir=ir), -4), ('rabeca', rb.fecha(.26, EQ_CORDAS, ir=ir), 0), ('flauta', fl.fecha(.36, EQ_FL, ir=ir), -1), ('cordas', co.fecha(.28, EQ_CORDAS, ir=ir), -7), ('zabumba', zb.fecha(.14, EQ_TAMB, ir=ir), -4), ('pandeiro', pd.fecha(.18, (('high', 300),), ir=ir), -11)], -18.4)
    y = mesa('  furia', [('metais', tp.fecha(.34, EQ_METAL, ir=ir), 0), ('cordas', sp.fecha(.22, EQ_CORDAS, ir=ir), -5), ('violinos', lg.fecha(.3, EQ_CORDAS, ir=ir), -1), ('coro', cr.fecha(.4, EQ_CORO, ir=ir), -7), ('tambores', zz.fecha(.18, EQ_TAMB, ir=ir), -3), ('triângulo', tr.fecha(.25, (('high', 2500),), ir=ir), -15)], -17.8)
    mus('combate', 'campo', x, y, 'furia', -17.6, -16.6)

def m_chefe_campo():
    """Teiú: percussão seca e viola rasgada, correndo. Ré frígio maior, a cor do sertão rachado de sol."""
    spb = 15750; C = 4; N = 40 * C * spb; rg, vi, bx, sc, rb, zb, tu = arma(N, 7); at, co, tp, sp, cx, al = arma(N, 6); ir = ir_campo()
    P = prog('D D Eb D D D Eb D | D D Eb D Gm Dm Eb D | D D D D Eb Eb D D | Gm Gm D D Cm Cm Eb D | D D Eb D Gm Dm Eb D')
    R = canto('D4:.5! Eb4:.5 F#4:.5 G4:.5 A4:.5 G4:.5 F#4:.5 Eb4:.5 | D4:1 D4:.5 C4:.5 D4:2 | Eb4:.5! F4:.5 G4:.5 Bb4:.5 G4:.5 F4:.5 Eb4:1 | F#4:.5 Eb4:.5 D4:3', C, 0, .85, P); R = R + [(t + 16, d, n, v) for t, d, n, v in R]
    m1 = 'D5:1.5! C5:.5 G4:1 A4:1 | D4:1 F#4:.5 G4:.5 A4:1 C5:1 | Bb4:1.5! G4:.5 Eb4:1 G4:1 | F#4:2 A4:2 | Bb4:1! D5:.5 C5:.5 Bb4:1 G4:1 | A4:1 D5:.5 C5:.5 A4:1 F4:1 | G4:.5 A4:.5 Bb4:.5 G4:.5 Eb4:1 G4:1 | F#4:1 Eb4:1 D4:2'
    M1 = canto(m1, C, 8, .9, P); M4 = canto('G5:1.5! F5:.5 D5:1 C5:1 | Bb4:1 D5:1 G5:2 | F#5:1.5! Eb5:.5 D5:1 C5:1 | D5:4 | Eb5:1.5! D5:.5 C5:1 G4:1 | Eb5:1 G5:1 C6:2 | Bb5:1 G5:1 Eb5:1 G5:1 | F#5:2 A5:2', C, 24, .95, P); M5 = canto(m1, C, 32, 1., P)
    for (b, d, c) in P:
        i = b * C; L = leque(c, 50); r = grave_de(c); seco = 16 <= b < 24
        bate(rg, i, spb, .25, ('X..x..X.x..x..x.' if b % 2 == 0 else 'X..x..X.x.xxx.x.') if not seco else ('X...............' if b % 2 == 0 else 'X..X..X.........'), lambda v: rasgado(L[:6], .42 if v > .9 else .24, v, v > .9 or rng.random() < .5), 1., -.15)
        for t, m, w in ((0, r, 1.), (.75, r, .75), (1.5, r + 12, .8), (2, r, .9), (2.75, r, .7), (3.5, r + (1 if b % 4 == 2 else 12), .7)): bx.poe((i + t) * spb + hum(3), baixo(m, .4, w, False), 1.)
        bate(sc, i, spb, .25, 'X..x..x...x.x...', lambda v: madeira(86, v), .9, .45); bate(sc, i, spb, .25, 'x-xox-xox-xox-xo', lambda v: pandeiro('p', v), .7, .3); bate(sc, i, spb, .25, '....x..o....x.o.', lambda v: pandeiro('t', v), .8, -.3); bate(sc, i, spb, .5, 'o.x.o.xx', lambda v: reco(v, .1, 1150), .6, -.55)
        bate(zb, i, spb, .25, 'X..X..x.X..o..x.', zabumba, 1.); bate(zb, i, spb, .25, '....X.......X...', lambda v: zabumba(v, True), .9, -.1)
        if seco: bate(zb, i, spb, .25, 'x.xxo.xXx.xxoxXX' if b % 2 else 'x.xxo.x.x.xxo.xX', lambda v: atabaque('s' if v > .8 else 'm', v), .9, .1)
        if b % 8 == 7: bate(zb, i + 2, spb, .25, 'xxXxxXXX', lambda v: atabaque('s', v), 1., .2)
        # fúria
        bate(at, i, spb, .25, 'xo-xo-xoxo-xo-xx', lambda v: atabaque('m', v), .9, -.35); bate(at, i, spb, .25, '..x..x....x..x.X', lambda v: atabaque('g', v), .9, .3); bate(al, i, spb, .5, 'X.xX..x.', alfaia, 1.); bate(cx, i, spb, .25, 'x-oxx-oxx-oxx-ox', caxixi, .7, .5)
        for k in range(16): sp.poe((i + k * .25) * spb + hum(3), curtinha([no_acorde(c, 62 + (0, 4, 7, 4, 1, 4, 7, 12, 7, 4, 1, 4, 7, 4, 0, 1)[k] + (12 if b >= 24 else 0))], .95 if k in (0, 3, 6, 8, 11, 14) else .5, .12, 4800), 1.)
        if seco or b < 8: tu.poe(i * spb, metais([r, r + 12], .75 * spb / SR, .9, .02, .1, 4, 1.1), 1.); tu.poe((i + .75) * spb, metais([r, r + 12], .5 * spb / SR, .7, .02, .08, 4, 1.), 1.)
        if seco: co.poe(i * spb, tremolo([62 + (r - 62) % 12, 69 + (r + 7 - 69) % 12, 74 + (r + 1 - 74) % 12] if b % 2 else [62 + (r - 62) % 12, 69 + (r + 7 - 69) % 12], C * spb / SR, .6 + .05 * (b - 16), .3, .15), .9)
    for t, d, n, v in R + M5: vi.poe(t * spb + hum(3), viola(n, .9, min(1., v + .05)), 1., -.3); vi.poe(t * spb + 150 + hum(3), viola(n + 12, .7, v * .7), .7, .2)
    linha(rb, rabeca, M1, spb, 0, 1., .25, solta=50); linha(rb, rabeca, M4, spb, 0, 1., .25, solta=62); linha(rb, rabeca, dobra(M5, 12), spb, 0, 1., .25, solta=62)
    canta(tp, M4, spb, lambda n, d, v: metais([n - 12, n - 24], d + .02, v, .025, .1, 3, 1.1)); canta(tp, M5, spb, lambda n, d, v: metais([n - 12, n], d + .02, v, .025, .1, 3, 1.1)); canta(tp, [x for x in M1 if x[1] >= 1], spb, lambda n, d, v: metais([n - 12], d, .7, .025, .1, 3, 1.)); canta(co, M4 + dobra(M5, 12), spb, lambda n, d, v: cordas([n, n - 12], d + .08, v, .03, .12, 4800, 5, 12))
    x = mesa('chefe_campo', [('rasgado', rg.fecha(.14, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -1), ('viola', vi.fecha(.16, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), 0), ('baixo', bx.fecha(.05, EQ_BX, ir=ir), -4), ('rabeca', rb.fecha(.24, EQ_CORDAS, ir=ir), 0), ('percussão seca', sc.fecha(.12, (('high', 180),), ir=ir), -7), ('zabumba', zb.fecha(.12, EQ_TAMB, ir=ir), -2), ('trombones', tu.fecha(.3, EQ_METAL, ir=ir), -5)], -17)
    y = mesa('  furia', [('tambores', at.fecha(.16, (('high', 60),), ir=ir), -2), ('alfaia', al.fecha(.14, EQ_TAMB, ir=ir), -3), ('caxixi', cx.fecha(.15, (('high', 1000),), ir=ir), -11), ('cordas', sp.fecha(.2, EQ_CORDAS, ir=ir), -4), ('violinos', co.fecha(.28, EQ_CORDAS, ir=ir), -2), ('metais', tp.fecha(.32, EQ_METAL, ir=ir), 0)], -19)
    mus('chefe', 'campo', x, y, 'furia', -17, -19)

# ================================================================== GRUTA
def m_voo_gruta():
    spb = 38000; C = 4; N = 24 * C * spb; vd, tc, hp, cr, co, dr, su, bx = arma(N, 8); ce, pz, tb, lg = arma(N, 4); ir = ir_gruta(); E = .75 * spb
    P = prog('Dm9 Dm9 Fm9 Fm9 EbL EbL A7sus A7b9 | Dm9 Bbm6 Dm9 Bbm6 Gm9 Ebm9 BbM7 A7b9 | Dm C/D Bb/D Gm/D EbL Dsus Dm9 Dm9'); V = conduz(P, 53, 74)
    A = canto('D5:3 A5:1 | G5:2 C6:2 | F5:3 C6:1 | Bb5:2 G5:2 | D6:3 A5:1 | G5:2 Bb5:2 | A5:4 | -:1 G5:1 E5:1 C#5:1', C, 0, .75, P); B = canto('A4:3 D5:1 | Db5:3 Bb4:1 | C5:2 E5:2 | F5:3 Db5:1 | D5:2 A4:2 | Bb4:2 F5:2 | D5:3 A4:1 | Bb4:2 G4:1 C#5:1', C, 8, .8, P)
    D = canto('D5:1.5 A5:.5 G5:1 C6:1 | D6:3 -:1 | F6:1.5 D6:.5 Bb5:2 | Bb5:1.5 A5:.5 G5:2 | G5:1.5 Bb5:.5 D6:2 | A5:1.5 G5:.5 D5:2 | -:4 | -:4', C, 16, .8, P)
    for m, k in ((A, 1.), (D, 1.)):
        for t, d, n, v in m: tc.poe(t * spb + hum(), taca(n, 3.2, v), k, .25 * np.sin(n)); vd.poe(t * spb - .1 * SR, vidro([n], d * spb / SR + .9, v * .8, .35, .9), .9)
    canta(cr, B, spb, lambda n, d, v: coro([n], d + .5, v, 'u', .35, .6, 7, .07), 1.); canta(vd, dobra(B, 12), spb, lambda n, d, v: vidro([n], d + .8, .35, .6, 1.), .7); canta(cr, [x for x in dobra(D, -12)], spb, lambda n, d, v: coro([n], d + .4, .55, 'u', .3, .5, 6, .07), .8)
    for (b, d, c) in P:
        i = b * C; L = leque(c, 38, 9); r = grave_de(c, 26); ultimo = b >= 22
        dr.poe(i * spb - .4 * SR, cordas([r if r >= 28 else r + 12, r + 12], C * spb / SR + 1.2, .5, 1.2, 1.4, 480, 4, 3), 1.)
        sobe = (0, 2, 4, 6, 7, 5, 3, 1) if b % 2 == 0 else (0, 3, 5, 7, 8, 6, 4, 2)
        for k, j in enumerate(sobe if not ultimo else (8, 7, 6, 5, 4, 3, 2, 1)): hp.poe((i + k * .5) * spb + hum(8), harpa(L[j] + (12 if b >= 16 else 0), 3., (.5 if k % 4 == 0 else .36) * rng.uniform(.85, 1.1)), 1., -.4 + .1 * k)
        # impulso: relógio de cristal, pizzicato miúdo e um tambor que anda
        for k in range(16):
            if k in (6, 14) or (k == 9 and b % 2): continue
            ce.poe((i + k * .25) * spb + hum(4), celesta(L[(3, 5, 4, 6, 5, 7, 6, 4, 8, 6, 7, 5, 6, 4, 5, 3)[k]] + 12, 1.2, (.55 if k in (0, 3, 6, 8, 11, 14) else .32) * rng.uniform(.85, 1.1)), .8, .5 * np.sin(k * 1.3))
        for k in range(8): pz.poe((i + k * .5) * spb + hum(5), pizz([L[(0, 2, 1, 3, 0, 3, 1, 2)[k]] + (12 if k % 2 else 0)], .6, .7 if k in (0, 3, 6) else .45), 1.)
        bate(tb, i, spb, .5, 'X.-.x.-o', lambda v: timpano(38, v * .8), 1.); bate(tb, i, spb, .25, '..-...o...-...o.', lambda v: bigorna(74, v), .5, .5); bate(tb, i, spb, .5, 'o-o-o-ox', lambda v: caxixi(v * .8), .5, -.5)
        if b % 2: lg.poe(i * spb, tremolo([v_ + 12 for v_ in V[b][-2:]], C * spb / SR + .2, .42, 1.6, .5, 3200), 1.)
    pad(co, P, [v[-3:] for v in V], C, spb, lambda b: .34 + .012 * b, lambda v, d, f: harmonicos(v[0] + 12, d, f, 1.4, 1.6) * .7 + harmonicos(v[2] + 12, d, f * .8, 1.8, 1.6) * .6 + cordas(v, d, f * .8, 1.3, 1.3, 1100, 3), sobra=1.2)
    for t in (6.5, 14, 27, 31, 46, 59, 68, 79, 90.5): su.poe(t * spb, sussurro(rng.uniform(1.8, 3.2), 7), rng.uniform(.6, 1), rng.uniform(-.9, .9))
    for t, n, w in ((3.5, 'A6', .3), (11, 'G6', .3), (23.25, 'D7', .22), (39, 'E6', .3), (55.5, 'A6', .25), (89, 'D6', .4), (90, 'A6', .35), (91, 'G6', .3), (92, 'C7', .25), (93.5, 'D6', .3)): tc.poe(t * spb, taca(nota(n), 3., w), 1., rng.uniform(-.8, .8))
    ecoa(tc, E, .46, 6, 3000); ecoa(hp, E, .30, 4, 2200); ecoa(su, E, .5, 5, 2400); ecoa(ce, E, .34, 4, 3000)
    x = mesa('voo_gruta', [('taça', tc.fecha(.55, EQ_VIDRO, ir=ir), 0), ('vidro', vd.fecha(.6, EQ_VIDRO, ir=ir), -4), ('harpa', hp.fecha(.4, EQ_HARPA, ir=ir), -5), ('coro', cr.fecha(.8, EQ_CORO, ir=ir), -2), ('cordas', co.fecha(.5, EQ_CORDAS, ir=ir), -6), ('fundo', dr.fecha(.4, (('high', 34),), ir=ir), -6), ('sussurro', su.fecha(1., (('high', 260),), ir=ir), -12)], -19.8)
    y = mesa('  impulso', [('celesta', ce.fecha(.4, EQ_VIDRO, ir=ir), 0), ('pizzicato', pz.fecha(.3, EQ_PZ, ir=ir), -1), ('tambor', tb.fecha(.35, EQ_TAMB, ir=ir), -2), ('tremolo', lg.fecha(.5, EQ_CORDAS, ir=ir), -7)], -23)
    mus('voo', 'gruta', x, y, 'impulso', -19.8, -23)

def m_combate_gruta():
    spb = 19200; C = 4; N = 32 * C * spb; sp, pz, bx, ti, ce, dr, md = arma(N, 7); tp, lg, cr, al, sn, tr, su = arma(N, 7); ir = ir_gruta(); irc = ir_mata(3.2, 1.8, 2.6, 1.2, .3, 25)
    P = prog('Dm Dm Fm Fm Abm Abm Bo7 A7 | Dm Dm Fm Fm Abm Abm Bo7 A7 | Bbm Bbm Gm Gm Eb5 Eb A7b9 A7b9 | Dm Dm Fm Fm Abm Bo7 Eb A7'); V = conduz(P, 55, 74); AC = (0, 3, 6, 8, 11, 14)
    for (b, d, c) in P:
        b = int(b); i = b * C; r = grave_de(c); quieto = 16 <= b < 20
        for k in range(16):
            a = k in AC; n = no_acorde(c, 50 + (0, 3, 7, 3, 0, 7, 12, 7, 3, 0, 3, 7, 12, 10, 7, 3)[k])
            if not quieto or a: sp.poe((i + k * .25) * spb + hum(3), curtinha([n, n + 12] if a else [n], .95 if a else .5, .14, 3000), 1.)
        for k, v in ((0, .95), (1.5, .7), (2.75, .6), (3.5, .7)): pz.poe((i + k) * spb + hum(3), pizz(V[b][:3] if k else [r + 12, r + 24], .6, v), 1.)
        for t, m, w in ((0, r, 1.), (.75, r, .65), (1.5, r, .8), (2.5, r + 12, .7), (3, r + (1 if b % 2 else 0), .8)): bx.poe((i + t) * spb + hum(3), baixo(m, .5, w, False), 1.)
        bate(ti, i, spb, .5, 'X..x..o.' if not quieto else 'x.......', lambda v: timpano(38 if r % 12 in (2, 9, 7, 10) else 41, v), 1.); bate(ti, i, spb, .5, 'X..xX.x.' if not quieto else 'o...o...', alfaia, .8); bate(md, i, spb, .25, 'x..o..x.-.x..o..', lambda v: bigorna(79, v), .9, .4); bate(md, i, spb, .25, 'o-x-o-x-o-x-o-xo', lambda v: caxixi(v * .8), .7, -.45)
        for k in range(8): ce.poe((i + k * .5 + .25 * (b % 2)) * spb, taca(no_acorde(c, 81 + (0, 7, 3, 10, 7, 3, 12, 7)[k]), 1.4, .55 if k % 3 == 0 else .35), .8, .6 * np.sin(k * 1.7))
        dr.poe(i * spb - .1 * SR, cordas([26 if r % 12 == 2 else r, 38 + (r - 38) % 12], C * spb / SR + .2, .5, .15, .3, 700, 4, 3), 1.)
        bate(al, i, spb, .25, 'X..x..X.x..xX.xx', lambda v: atabaque('g', v), 1., -.3); bate(al, i, spb, .25, '..x..x.x..x..xxX', lambda v: atabaque('m', v), .8, .3)
        tr.poe(i * spb, tremolo([v_ + 12 for v_ in V[b][1:]], C * spb / SR + .1, .55 + .4 * (b % 2), .5, .2, 4200), 1.)
        if b % 4 == 0: sn.poe(i * spb, sino(62 + (r - 62) % 12, 4., .8), 1., .2)
        if quieto: su.poe(i * spb, sussurro(2.4, 7), 1., -.6 if b % 2 else .6)
    M = canto('D4:1.5! A4:.5 G4:1 C5:1 | D5:4 | F4:1.5! C5:.5 Bb4:1 Eb5:1 | F5:4 | Ab4:1.5! Eb5:.5 Db5:1 Gb5:1 | Ab5:4 | F5:1.5 D5:.5 B4:1 Ab4:1 | A4:2 C#5:2', C, 8, .9, P); M0 = canto('D4:4! | C4:2 A3:2 | F4:4 | Eb4:2 C4:2 | Ab4:4! | Gb4:2 Eb4:2 | F4:2 D4:1 B3:1 | C#4:2 E4:2', C, 0, .75, P)
    Q = canto('Db5:3 F5:1 | Bb4:4 | D5:3 Bb4:1 | G4:4 | Eb5:1.5! Bb5:.5 Ab5:1 Db6:1 | Eb6:4 | E5:1 G5:1 Bb5:1 G5:1 | C#5:2 E5:2', C, 16, .85, P); M4 = canto('D5:1.5! A5:.5 G5:1 C6:1 | D6:3 A5:1 | F5:1.5! C6:.5 Bb5:1 Eb6:1 | F6:3 C6:1 | Ab5:1.5! Eb5:.5 Db5:1 Gb5:1 | F5:1.5 D5:.5 B4:1 Ab4:1 | G4:1 Bb4:1 Eb5:1 G5:1 | E5:2 C#5:2', C, 24, .95, P)
    canta(sp, M0, spb, lambda n, d, v: cordas([n, n - 12], d + .1, v, .06, .2, 2600, 6, 12), .9); canta(sp, M, spb, lambda n, d, v: cordas([n], d + .1, .7, .05, .2, 2800, 5, 12), .7)
    canta(cr, Q[:9], spb, lambda n, d, v: coro([n], d + .3, v, 'u', .2, .4, 7, .07)); canta(cr, M4, spb, lambda n, d, v: coro([n, n - 12] if n < 80 else [n - 12, n - 24], d + .2, v, 'a', .08, .25, 7))
    for m in (M, Q[9:], M4): canta(tp, m, spb, lambda n, d, v: metais([n - 12, n - 24] if n > 73 else [n, n - 12], d + .03, v, .03, .12, 3, 1.05)); canta(lg, m, spb, lambda n, d, v: cordas([n, n + 12] if n < 77 else [n, n - 12], d + .1, .95, .05, .18, 4200, 6, 13))
    ecoa(ce, .75 * spb, .4, 4, 3000)
    x = mesa('combate_gruta', [('cordas', sp.fecha(.2, EQ_CORDAS, ir=irc), 0), ('pizzicato', pz.fecha(.25, EQ_PZ, ir=irc), -4), ('baixo', bx.fecha(.08, EQ_BX, ir=irc), -4), ('tímpano', ti.fecha(.2, EQ_TAMB, ir=irc), -4), ('vidro', ce.fecha(.4, EQ_VIDRO, ir=ir), -5), ('fundo', dr.fecha(.3, EQ_CORDAS, ir=irc), -6), ('madeira', md.fecha(.35, (('high', 400),), ir=ir), -13), ('sussurro', su.fecha(.9, (('high', 260),), ir=ir), -13)], -18.8)
    y = mesa('  furia', [('metais', tp.fecha(.36, EQ_METAL, ir=irc), 0), ('violinos', lg.fecha(.32, EQ_CORDAS, ir=irc), -2), ('coro', cr.fecha(.5, EQ_CORO, ir=ir), -1), ('tambores', al.fecha(.2, (('high', 60),), ir=irc), -3), ('tremolo', tr.fecha(.35, EQ_CORDAS, ir=irc), -6), ('sino', sn.fecha(.4, EQ_SINO, ir=ir), -9)], -18)
    mus('combate', 'gruta', x, y, 'furia', -17.8, -16.8)

def m_chefe_gruta():
    """A Tecelã: quase valsa. Três compassos de três e um de dois: falta sempre uma pata no chão."""
    spb = 20000; C = 11; N = 12 * C * spb; pz, ce, vd, dr, ti, md, vc = arma(N, 7); tr, sp, cr, al, lg, tp, sn = arma(N, 7); ir = ir_gruta(); irc = ir_mata(3.2, 1.8, 2.6, 1.2, .3, 25); K = (0, 3, 6, 9)
    H = ['Dm Dm Bbm6 A7', 'Dm Dm Eb A7', 'Gm Dm Eo7 A7', 'Dm Bb Eb A7b9', 'Fm Fm Dbm6 C7', 'Fm Fm Gb C7', 'Bbm Fm Gb A7', 'Eb Dm Eo7 A7', 'Dm Dm Bbm6 A7', 'Dm Dm Eb A7', 'Gm Dm Eo7 A7', 'Dm Bb Eb A7b9']
    P = [(b + K[j] / 11, (3 if j < 3 else 2) / 11, c) for b, h in enumerate(H) for j, c in enumerate(h.split())]; V = conduz(P, 57, 74, 3)
    m = 'D6:2! C6:1 G5:2 A5:1 Bb5:2 G5:1 A5:1 C#6:1 | D6:2! C6:1 G5:2 A5:1 Bb5:1 G5:1 Eb5:1 E5:2 | G5:2 Bb5:1 A5:2 F5:1 G5:1 Bb5:1 Db6:1 C#6:2 | D6:1 C6:1 A5:1 Bb5:2 D6:1 G5:1 Bb5:1 Eb6:1 C#6:1 E6:1'
    A = canto(m, C, 0, .8, P); A2 = canto(m, C, 8, .95, P); B = canto('F4:2 Eb4:1 Bb3:2 C4:1 Db4:2 Bb3:1 C4:2 | F4:2 Eb4:1 C4:2 Ab3:1 Gb4:2 Db4:1 E4:2 | Bb4:2 Ab4:1 C5:2 Ab4:1 Gb4:1 Bb4:1 Db5:1 C#5:1 E5:1 | G4:2 Bb4:1 A4:2 F4:1 G4:1 Bb4:1 Db5:1 E5:2', C, 4, .85, P)
    for q, ((b, d, c), v) in enumerate(zip(P, V)):
        i = b * C; r = grave_de(c); L = int(round(d * 11)); ff = b >= 8
        pz.poe(i * spb + hum(4), pizz([r + 12, r] if r >= 33 else [r + 12], .9, .9), 1.15)
        for k in range(1, L): pz.poe((i + k) * spb + hum(6), pizz(v, .5, .55 if k == 1 else .42), 1.)
        if q % 4 == 3: pz.poe((i + 1.5) * spb, pizz([v[-1] + 12], .4, .5), .8)
        dr.poe(i * spb - .1 * SR, cordas([r, r + 12], L * spb / SR + .3, .42, .3, .4, 600, 4, 3), 1.)
        if q % 2 == 0: ti.poe(i * spb, timpano(38 if r % 12 in (2, 9, 7, 10) else 41, .6), 1.)
        bate(md, i, spb, .5, 'o..-.o' if L == 3 else 'o-xx', lambda w: bigorna(81, w), 1., .5)
        for k in range(L * 2):  # aranha correndo: vidro em colcheias que não param
            ce.poe((i + k * .5) * spb + hum(4), celesta(no_acorde(c, 86 + (0, 3, 7, 3, 10, 7)[k % 6]), .9, .42 if k % 2 == 0 else .26), .6, .7 * np.sin(k + q))
        # fúria
        tr.poe(i * spb, tremolo([x + 12 for x in v], L * spb / SR + .1, .7 if not ff else .9, .12, .12, 4400), 1.)
        for k in range(L * 4 if ff else L * 2): u = .25 if ff else .5; sp.poe((i + k * u) * spb + hum(3), curtinha([no_acorde(c, 62 + (0, 3, 7, 12, 7, 3)[k % 6]), no_acorde(c, 74 + (0, 3, 7, 12, 7, 3)[k % 6])], .95 if k * u % 1 == 0 else .5, .12, 4600), 1.)
        bate(al, i, spb, .5, 'X.o.xo' if L == 3 else 'X.Xx', alfaia, 1.); bate(al, i, spb, .5, '..x.xx' if L == 3 else 'xxXX', lambda w: atabaque('m', w), .8, .3); bate(al, i, spb, .5, 'x-ox-o' if L == 3 else 'xoxo', caxixi, .6, -.5)
        tp.poe(i * spb, metais([r + 12, r], min(2., L) * spb / SR * .7, .85, .02, .12, 4, 1.1), 1.)
        cr.poe(i * spb - .05 * SR, coro([x for x in v] + ([v[-1] + 12] if ff else []), L * spb / SR + .15, .85, 'u' if not ff else 'a', .1, .25, 6, .07), 1.)
        if q % 16 == 0: sn.poe(i * spb, sino(62 if b < 4 or b >= 8 else 65, 5., .9), 1.)
    for t, d, n, v in A + A2: ce.poe(t * spb + hum(3), taca(n, 2.4, v), 1.5, .1); ce.poe(t * spb + hum(3), celesta(n, 1.6, v), 1., -.1); vd.poe(t * spb - .05 * SR, vidro([n], d * spb / SR + .5, v, .12, .5), 1.)
    linha(vc, rabeca, B, spb, 0, 1., -.1, vib=26); canta(vc, B, spb, lambda n, d, v: cordas([n, n - 12], d + .15, .8, .07, .22, 2600, 5, 14), .6)
    canta(lg, A2, spb, lambda n, d, v: cordas([n, n - 12], d + .1, 1., .05, .18, 4600, 6, 15)); canta(lg, dobra(B, 12), spb, lambda n, d, v: cordas([n, n + 12], d + .12, .9, .06, .2, 4200, 6, 14)); canta(lg, dobra(A, -12), spb, lambda n, d, v: cordas([n], d + .1, .8, .06, .2, 3600, 6, 14))
    ecoa(ce, 1.5 * spb, .32, 4, 2800)
    x = mesa('chefe_gruta', [('vidro', ce.fecha(.35, EQ_VIDRO, ir=ir), 0), ('harmônica', vd.fecha(.5, EQ_VIDRO, ir=ir), -5), ('pizzicato', pz.fecha(.2, EQ_PZ, ir=irc), 0), ('violoncelo', vc.fecha(.3, EQ_CORDAS, ir=irc), 0), ('fundo', dr.fecha(.3, EQ_CORDAS, ir=irc), -4), ('tímpano', ti.fecha(.25, EQ_TAMB, ir=irc), -6), ('madeira', md.fecha(.35, (('high', 500),), ir=ir), -11)], -17.5)
    y = mesa('  furia', [('tremolo', tr.fecha(.3, EQ_CORDAS, ir=irc), -4), ('cordas', sp.fecha(.2, EQ_CORDAS, ir=irc), -4), ('violinos', lg.fecha(.32, EQ_CORDAS, ir=irc), 0), ('coro', cr.fecha(.5, EQ_CORO, ir=ir), -3), ('tambores', al.fecha(.18, EQ_TAMB, ir=irc), -1), ('metais', tp.fecha(.34, EQ_METAL, ir=irc), -3), ('sino', sn.fecha(.4, EQ_SINO, ir=ir), -9)], -18.6)
    mus('chefe', 'gruta', x, y, 'furia', -17.5, -18.6)

# ================================================================== COPA
def m_voo_copa():
    spb = 30000; C = 4; N = 32 * C * spb; co, me, tp, cr, sn, bx, hp, fl, ve = arma(N, 9); ti, sp, h2, s2, cx = arma(N, 5); ir = ir_copa()
    P = prog('D C G/B Gm/Bb D/A E/G# G A | D C G/B Gm/Bb D/A E/G# Bb,C D | Bm7 F#m7 GM7 D/F# Em7 Bm7 Gm6 A7sus,A7 | D C G/B Gm/Bb F C/E Gm7 A7sus'); V = conduz(P, 50, 71, 4)
    A = canto('D5:3 A5:1 | G5:2 C6:2 | D6:3 B5:1 | D6:2 Bb5:1 G5:1 | F#5:1.5 A5:.5 D6:2 | E6:2 B5:1 G#5:1 | B5:2 D6:1 G5:1 | A5:3 -:1', C, 0, .75, P); A2 = canto('D5:3 A5:1 | G5:2 C6:2 | D6:3 G6:1 | G6:2 D6:1 Bb5:1 | A5:1.5 D6:.5 F#6:2 | E6:2 D6:1 B5:1 | D6:2 E6:2 | D6:3 -:1', C, 8, .9, P)
    B = canto('F#5:1.5 A5:.5 D6:1 B5:1 | C#6:2 A5:1 F#5:1 | B5:1.5 A5:.5 G5:1 D5:1 | F#5:3 -:1 | G5:1.5 B5:.5 E6:1 D6:1 | D6:2 B5:1 F#5:1 | Bb5:1.5 D6:.5 G5:1 E5:1 | E5:2 C#5:2', C, 16, .8, P); D = canto('A5:3 D6:1 | E6:2 C6:2 | B5:1 D6:1 G6:2 | F6:1 D6:1 Bb5:2 | A5:1.5 C6:.5 F6:2 | E6:2 C6:1 G5:1 | Bb5:2 D6:1 F6:1 | E6:2 -:2', C, 24, 1., P)
    f = lambda b: .42 + .02 * min(b, 7) if b < 8 else .66 if b < 16 else .46 if b < 24 else .85
    pad(co, P, V, C, spb, f, lambda v, d, w: cordas(v + [v[1] + 12] if w > .5 else v, d, w, .6, .8, 2700, 5, 10, 1.15), cedo=.25, sobra=.7)
    for m, w, g_ in ((A, .75, .9), (A2, .95, 1.), (D, 1., 1.05)): canta(me, m, spb, lambda n, d, v: cordas([n, n - 12], d + .3, w, .16, .32, 4000, 7, 14, 1.1), g_)
    linha(fl, flauta, B, spb, 0, 1., .1); linha(fl, flauta, A2, spb, 0, .55, .2); canta(me, dobra(B, -12), spb, lambda n, d, v: cordas([n], d + .25, .6, .18, .3, 2600, 6, 12), .7)
    H = canto('D4:4 | E4:4 | D4:2 B3:2 | G3:2 Bb3:2 | A3:4 | B3:2 G#3:2 | B3:2 D4:2 | C#4:1 E4:1 A4:2 | F#4:3 A4:1 | G4:2 E4:2 | G4:3 B4:1 | Bb4:2 G4:2 | A4:4 | B4:2 G#4:2 | F4:2 G4:2 | F#4:4', C, 0, .7, P) + canto('F#4:3 A4:1 | G4:2 E4:2 | D4:2 B4:2 | Bb4:2 D4:2 | C4:2 F4:2 | G4:2 E4:2 | D4:2 G4:2 | A4:1 G4:1 E4:2', C, 24, .85, P)
    canta(tp, [x for x in H if x[0] >= 4 * C], spb, lambda n, d, v: trompas([n], d + .15, v, .12, .3), 1.); canta(tp, D, spb, lambda n, d, v: trompas([n - 12], d + .1, .8, .08, .25), .8)
    pad(cr, P[8:16], V[8:16], C, spb, .6, lambda v, d, w: coro(v, d, w, 'o', .6, .8, 6), sobra=.6); pad(cr, P[17:25], V[17:25], C, spb, .5, lambda v, d, w: coro(v[1:], d, w, 'u', .8, .9, 6), sobra=.7); pad(cr, P[25:], V[25:], C, spb, .95, lambda v, d, w: coro(v + [v[-2] + 12], d, w, 'a', .35, .6, 7), sobra=.5)
    for (b, d, c), v in zip(P, V):
        i = b * C; r = grave_de(c); L = leque(c, 38, 9); w = f(int(b))
        bx.poe(i * spb - .05 * SR, baixo(r, d * C * spb / SR + .2, .45 + .45 * w), 1.)
        for k in range(int(8 * d)): hp.poe((i + k * .5) * spb + hum(7), harpa(L[(0, 2, 4, 5, 7, 5, 4, 2)[k]] + (12 if b >= 16 else 0), 2.6, (.5 if k == 0 else .34) * rng.uniform(.88, 1.1)), 1., -.45 + .1 * k)
        # impulso: a mesma paisagem, mais depressa
        for k in range(int(16 * d)): sp.poe((i + k * .25) * spb + hum(4), curtinha([L[(2, 4, 5, 7, 5, 4, 3, 5, 2, 4, 5, 8, 7, 5, 4, 5)[k]] + 12], .85 if k in (0, 3, 6, 8, 11, 14) else .45, .17, 3800), 1.)
        for k in range(int(8 * d)): h2.poe((i + k * .5 + .25) * spb + hum(5), celesta(L[(4, 6, 5, 7, 6, 8, 7, 5)[k]] + 12, 1.4, .45 if k % 2 else .32), .8, .6 * np.sin(k * 1.4))
    for b, n, w in ((0, 'D5', .7), (1, 'G4', .45), (2, 'D5', .5), (4, 'A4', .5), (6, 'D5', .45), (8, 'D5', .85), (9, 'G4', .55), (10, 'B4', .55), (12, 'A4', .6), (14, 'F4', .55), (15, 'D5', .8), (15.5, 'A4', .5), (19, 'D5', .4), (23, 'A4', .4), (24, 'D5', 1.), (25, 'C5', .7), (26, 'D5', .8), (27, 'Bb4', .7), (28, 'F4', .8), (29, 'C5', .7), (30, 'G4', .7), (31, 'A4', .8), (31.5, 'E5', .5)): sn.poe(b * C * spb + hum(4), sino(nota(n), 5., w), 1., .3 if b % 2 else -.2)
    for b in range(32):
        i = b * C; r = grave_de(next(c for q, _, c in P if int(q) == b)); r += 12 * (r < 36); bate(ti, i, spb, .5, 'X..o..x.' if b % 2 == 0 else 'x..o.xoo', lambda v: timpano(r, v * .85), 1.); bate(ti, i, spb, .5, 'x.o.x.oo', lambda v: alfaia(v * .7), .7); bate(cx, i, spb, .25, 'o--xo--xo--xo-xo', lambda v: caxixi(v * .9), .8, .4)
        if b % 4 == 3: bate(ti, i + 2, spb, .25, '-ooxxxXX', lambda v: timpano(38, v), .8)
    ve.b += sopro_mar(N) * .1; ecoa(hp, .75 * spb, .22, 3, 2400)
    x = mesa('voo_copa', [('violinos', me.fecha(.36, EQ_CORDAS, ir=ir), 0), ('cordas', co.fecha(.36, EQ_CORDAS, ir=ir), -4), ('trompas', tp.fecha(.45, EQ_METAL, ir=ir), -4), ('coro', cr.fecha(.5, EQ_CORO, ir=ir), -4), ('flauta', fl.fecha(.5, EQ_FL, ir=ir), -2), ('sinos', sn.fecha(.4, EQ_SINO, ir=ir), -8), ('harpa', hp.fecha(.35, EQ_HARPA, ir=ir), -8), ('baixo', bx.fecha(.15, EQ_BX, ir=ir), -5), ('vento', ve.fecha(.2, ir=ir), -19)], -18.4)
    y = mesa('  impulso', [('cordas', sp.fecha(.25, EQ_CORDAS, ir=ir), 0), ('celesta', h2.fecha(.4, EQ_VIDRO, ir=ir), -5), ('tímpano', ti.fecha(.25, EQ_TAMB, ir=ir), -2), ('caxixi', cx.fecha(.3, (('high', 1000),), ir=ir), -11)], -22)
    mus('voo', 'copa', x, y, 'impulso', -18.4, -22)

def m_combate_copa():
    spb = 18400; C = 4; N = 32 * C * spb; sp, bx, ti, hp, co, me, sn = arma(N, 7); tp, cr, lg, al, sx, cx = arma(N, 6); ir = ir_copa(); irc = ir_mata(3., 1.6, 2.4, 1.2, .4, 26)
    P = prog('Dm Dm Bb C Dm F Gm A | Dm C Bb F Gm Dm Eb A | Bb C Dm Dm/C Bb Gm Eb A7 | Dm C G/B Gm/Bb Dm/A E/G# Gm A7'); V = conduz(P, 55, 74); AC = (0, 3, 6, 8, 11, 14)
    for (b, d, c), v in zip(P, V):
        i = b * C; r = grave_de(c); L = leque(c, 50)
        for k in range(16): a = k in AC; sp.poe((i + k * .25) * spb + hum(3), curtinha([L[(1, 3, 2, 3, 4, 3, 2, 3, 1, 3, 2, 3, 5, 4, 3, 2)[k]] + 12] + ([L[1]] if a else []), .95 if a else .5, .14, 4000), 1.)
        for t, m, w in ((0, r, 1.), (.75, r, .6), (1.5, r, .8), (2, r + 12, .7), (2.75, r, .65), (3.5, r + 12, .7)): bx.poe((i + t) * spb + hum(3), baixo(m, .5, w, False), 1.)
        bate(ti, i, spb, .25, 'X..x..x.X..x....', lambda w: timpano(r if r >= 36 else r + 12, w), 1.); bate(ti, i, spb, .5, 'X...X..x', alfaia, .9); bate(cx, i, spb, .25, 'x-oxo-xox-oxo-xo', caxixi, .7, .45)
        for k in range(8): hp.poe((i + k * .5) * spb + hum(4), harpa(L[(0, 2, 4, 5, 3, 5, 4, 2)[k]] + 12, 1.4, .6 if k % 3 == 0 else .4), 1., -.4)
        bate(al, i, spb, .25, 'xo-xo-xox-oxo-xX', lambda w: atabaque('m', w), .8, -.3); bate(al, i, spb, .25, 'X..x..X.x..X..x.', lambda w: atabaque('g', w), 1., .2)
        if b % 8 == 7: bate(al, i + 2, spb, .25, 'xxxxXXXX', lambda w: atabaque('s', w), 1., .1); bate(ti, i + 2, spb, .25, 'ooxxxXXX', lambda w: timpano(45, w), .9)
        for k in range(16): sx.poe((i + k * .25) * spb + hum(3), curtinha([no_acorde(c, 86 + (0, 3, 7, 3, 0, 3, 7, 12, 7, 3, 0, 3, 7, 3, 0, 3)[k])], .9 if k in AC else .45, .12, 5000), 1.)
        if b % 2 == 0: sn.poe(i * spb, sino(62 + (r - 62) % 12, 4., .8 if b % 8 == 0 else .5), 1., .2)
    pad(co, P, V, C, spb, .6, lambda v, d, w: cordas(v, d, w, .12, .3, 3000, 4, 9), cedo=.05, sobra=.2)
    A = canto('D5:1.5! A5:.5 G5:1 C6:1 | D6:3 A5:1 | Bb5:1.5! F5:.5 D5:1 F5:1 | G5:1 C6:1 E6:2 | D6:1.5! A5:.5 F5:1 A5:1 | C6:2 A5:1 F5:1 | Bb5:1.5 A5:.5 G5:1 D5:1 | C#5:2 E5:2', C, 0, .85, P); B = canto('F5:3! E5:1 | E5:2 G5:2 | D5:3! F5:1 | A5:4 | Bb5:3! A5:1 | A5:2 D6:2 | G5:2 Bb5:1 Eb6:1 | E6:2 C#6:2', C, 8, .9, P)
    D = canto('D6:3! Bb5:1 | C6:2 E6:2 | D6:1.5 C6:.5 A5:2 | A5:3 C6:1 | D6:3! F6:1 | G6:2 D6:1 Bb5:1 | Bb5:2 G5:2 | A5:1 C#6:1 E6:1 G6:1', C, 16, .95, P); E = canto('D6:3! A6:1 | G6:2 C6:2 | D6:3! B5:1 | D6:2 Bb5:1 G5:1 | F5:1.5 A5:.5 D6:2 | E6:2 B5:1 G#5:1 | Bb5:2 D6:1 G5:1 | A5:1 C#6:1 E6:2', C, 24, 1., P)
    canta(me, A + B, spb, lambda n, d, v: cordas([n, n - 12], d + .1, v, .05, .18, 4000, 6, 13)); canta(me, D + E, spb, lambda n, d, v: cordas([n - 12], d + .1, .7, .05, .18, 3400, 6, 13), .8)
    canta(lg, D + E, spb, lambda n, d, v: cordas([n, n - 12], d + .12, 1., .05, .2, 4800, 7, 14)); canta(tp, [x for x in A if x[1] >= 1] + B, spb, lambda n, d, v: metais([n - 12, n - 24], d + .02, v * .85, .03, .13, 3, 1.)); canta(tp, D + E, spb, lambda n, d, v: metais([n - 12, n - 24], d + .03, v, .03, .13, 4, 1.1))
    pad(cr, P, V, C, spb, lambda b: .7 if b < 16 else .95, lambda v, d, w: coro(v[1:] + ([v[2] + 12] if w > .8 else []), d, w, 'o' if w < .8 else 'a', .1, .3, 7), cedo=.06, sobra=.2)
    x = mesa('combate_copa', [('violinos', me.fecha(.3, EQ_CORDAS, ir=irc), 0), ('ostinato', sp.fecha(.22, EQ_CORDAS, ir=irc), -3), ('cordas', co.fecha(.3, EQ_CORDAS, ir=irc), -7), ('baixo', bx.fecha(.08, EQ_BX, ir=irc), -4), ('tímpano', ti.fecha(.2, EQ_TAMB, ir=irc), -3), ('harpa', hp.fecha(.25, EQ_HARPA, ir=irc), -9), ('sinos', sn.fecha(.35, EQ_SINO, ir=ir), -9), ('caxixi', cx.fecha(.2, (('high', 1000),), ir=irc), -13)], -18.4)
    y = mesa('  furia', [('metais', tp.fecha(.36, EQ_METAL, ir=irc), 0), ('coro', cr.fecha(.45, EQ_CORO, ir=ir), -1), ('violinos', lg.fecha(.32, EQ_CORDAS, ir=irc), 0), ('agudas', sx.fecha(.25, EQ_CORDAS, ir=irc), -8), ('tambores', al.fecha(.2, (('high', 55),), ir=irc), -3)], -17.8)
    mus('combate', 'copa', x, y, 'furia', -17.7, -16.6)

def m_chefe_copa():
    """Mariposa Imperatriz: valsa trágica. Ela não é má: tem fome de luz."""
    spb = 17000; C = 3; N = 56 * C * spb; cr, me, bx, vl, hp, ti, sn, fd = arma(N, 8); tp, lg, ca, al, tr, s2 = arma(N, 6); ir = ir_copa(); irc = ir_mata(3.4, 1.9, 2.8, 1.2, .5, 27)
    P = prog('Dm Dm Gm/D Gm/D A7/C# A7/C# Dm Dm Bb Bb Eb/G Eb/G A7 A7 Dm A7 | Dm Dm Gm/D Gm/D A7/C# A7/C# D7 D7 Gm Gm Eb/G Eb/G A7 A7 Dm D7 | Gm C7 F Bb Em7b5 A7 Dm D7 Gm C7 F Bb Eb Eo7 A7 A7 | Dm Dm Gm Bb Eb/G A7 Dm A7'); V = conduz(P, 55, 74, 3)
    A = canto('D5:2 C5:1 | G4:1 A4:2 | D5:2 Bb4:1 | G4:3 | C#5:2 E5:1 | A4:3 | F5:2 E5:1 | D5:3 | F5:2 D5:1 | Bb4:3 | G5:2 Eb5:1 | Bb4:3 | A5:1 G5:1 E5:1 | C#5:2 E5:1 | D5:3 | A4:1 C#5:1 E5:1', C, 0, .8, P); A2 = canto('D6:2! C6:1 | G5:1 A5:2 | D6:2 Bb5:1 | G5:3 | C#6:2! E6:1 | A5:3 | F#6:2 E6:1 | D6:1 C6:1 A5:1 | Bb5:2! D6:1 | G6:3 | G6:2 Eb6:1 | Bb5:3 | A5:1 C#6:1 E6:1 | G6:2 E6:1 | D6:3 | A5:1 C6:1 F#5:1', C, 16, .95, P)
    B = canto('Bb5:2! A5:1 | G5:2 E5:1 | A5:2 G5:1 | F5:2 D5:1 | G5:2 F5:1 | E5:2 C#5:1 | F5:2 E5:1 | F#5:2 A5:1 | Bb5:2! D6:1 | E6:2 C6:1 | C6:2 A5:1 | D6:2 Bb5:1 | G5:2 Bb5:1 | Db6:2 Bb5:1 | A5:3 | C#6:1 E6:1 G6:1', C, 32, .9, P); D = canto('D6:2! C6:1 | G5:1 A5:2 | D6:2 Bb5:1 | F6:3 | Eb6:2 Bb5:1 | C#6:2 E5:1 | D5:3 | -:3', C, 48, 1., P)
    vog = lambda n: 'a' if n >= 72 else 'o'
    canta(cr, A, spb, lambda n, d, v: coro([n, n - 12], d + .2, v, 'o', .12, .28, 7), 1.); canta(me, A, spb, lambda n, d, v: cordas([n], d + .15, .7, .09, .22, 3000, 7, 16), .7)
    canta(me, A2, spb, lambda n, d, v: cordas([n, n - 12], d + .15, .95, .07, .22, 4000, 7, 17), 1.); canta(cr, dobra(A2, -12), spb, lambda n, d, v: coro([n], d + .2, v, vog(n), .1, .28, 7), .9); canta(me, B, spb, lambda n, d, v: cordas([n, n - 12], d + .15, .9, .07, .22, 3800, 7, 17), 1.); canta(cr, D, spb, lambda n, d, v: coro([n, n - 12], d + .2, 1., 'a', .08, .3, 7), 1.); canta(me, D, spb, lambda n, d, v: cordas([n, n - 12], d + .15, 1., .06, .22, 4200, 7, 17), 1.)
    for (b, d, c), v in zip(P, V):
        i = b * C; r = grave_de(c); L = leque(c, 50); s = int(b) // 8
        bx.poe(i * spb + hum(3), baixo(r, 1.0, .95 if b % 2 == 0 else .75, False), 1.); fd.poe(i * spb - .06 * SR, cordas([r, r + 12], C * spb / SR + .25, .5, .12, .3, 800, 4, 4), 1.)
        for k in (1, 2): vl.poe((i + k) * spb + hum(4), cordas(v, .30, .7 if k == 1 else .55, .02, .12, 2600, 5, 5), 1.)
        for k in range(6): hp.poe((i + k * .5) * spb + hum(5), harpa(L[(0, 2, 3, 5, 4, 3)[k] if b % 2 == 0 else (1, 3, 5, 4, 3, 2)[k]] + 12, 1.8, .6 if k == 0 else .4), 1., -.5 + .12 * k)
        bate(ti, i, spb, .5, 'x.....' if s in (0, 1) else 'X...oo' if b % 2 else 'X...o.', lambda w: timpano(38 if 38 % 12 in classes(c) else 33 + 12, w * .85), 1.)
        if b % 8 == 0: sn.poe(i * spb, sino(62 if 2 in classes(c) else 57, 5., .9), 1., -.2)
        # fúria
        bate(al, i, spb, .5, 'X.o.xo', alfaia, 1.); bate(al, i, spb, .25, 'x.oxo.x.oxxx' if b % 4 == 3 else 'x.o.o.x.o.o.', lambda w: atabaque('m', w), .8, .3); bate(ca, i, spb, .5, 'x-oxoo', caxixi, .7, .5)
        for k in range(12): s2.poe((i + k * .25) * spb + hum(3), curtinha([no_acorde(c, 74 + (0, 3, 7, 12, 7, 3, 0, 3, 7, 12, 15, 12)[k])], .95 if k % 4 == 0 else .5, .12, 4800), 1.)
        tp.poe(i * spb, metais([r + 12, r], .55, .9, .02, .14, 4, 1.05), 1.)
        tr.poe(i * spb - .04 * SR, coro([x for x in v] + [v[1] + 12], C * spb / SR + .15, .9, 'a', .08, .25, 7), 1.)
    con = canto('F4:3 | F4:2 E4:1 | D4:3 | Bb3:2 D4:1 | E4:3 | G4:2 E4:1 | D4:3 | A4:3 | D4:3 | F4:3 | Eb4:3 | G4:3 | E4:3 | A4:2 G4:1 | F4:3 | E4:3', C, 0, .85, P) + canto('A4:3 | F4:2 E4:1 | G4:3 | Bb4:2 G4:1 | A4:3 | G4:2 E4:1 | F#4:3 | A4:2 F#4:1 | G4:3 | Bb4:3 | Eb4:3 | G4:3 | E4:2 G4:1 | A4:3 | F4:3 | F#4:3', C, 16, .9, P) + canto('D5:3 | C5:3 | C5:3 | Bb4:3 | Bb4:3 | A4:3 | A4:3 | A4:3 | G4:3 | G4:3 | F4:3 | F4:3 | Eb4:3 | E4:3 | E4:3 | C#4:3 | D4:3 | F4:3 | G4:3 | Bb4:3 | G4:3 | E4:3 | D4:3 | C#4:3', C, 32, .9, P)
    canta(lg, con, spb, lambda n, d, v: trompas([n, n - 12], d + .1, v, .05, .2), 1.); canta(lg, dobra(A, 12) + A2 + B, spb, lambda n, d, v: cordas([n, n + 12] if n < 84 else [n], d + .1, 1., .05, .18, 5000, 6, 16), 1.)
    x = mesa('chefe_copa', [('coro', cr.fecha(.45, EQ_CORO, ir=ir), 0), ('violinos', me.fecha(.32, EQ_CORDAS, ir=irc), 0), ('valsa', vl.fecha(.22, EQ_CORDAS, ir=irc), -6), ('baixo', bx.fecha(.08, EQ_BX, ir=irc), -3), ('fundo', fd.fecha(.25, EQ_CORDAS, ir=irc), -5), ('harpa', hp.fecha(.3, EQ_HARPA, ir=irc), -6), ('tímpano', ti.fecha(.22, EQ_TAMB, ir=irc), -4), ('sinos', sn.fecha(.35, EQ_SINO, ir=ir), -9)], -17.2)
    y = mesa('  furia', [('metais', tp.fecha(.32, EQ_METAL, ir=irc), -2), ('trompas e violinos', lg.fecha(.34, EQ_CORDAS, ir=irc), 0), ('coro', tr.fecha(.45, EQ_CORO, ir=ir), -2), ('tambores', al.fecha(.18, EQ_TAMB, ir=irc), -1), ('cordas', s2.fecha(.24, EQ_CORDAS, ir=irc), -6), ('caxixi', ca.fecha(.2, (('high', 1000),), ir=irc), -13)], -18.6)
    mus('chefe', 'copa', x, y, 'furia', -17.2, -18.6)

# ================================================================== CHEGADAS (uns 25 s, sem laço: a terra se abre e a música de voo entra por cima da cauda)
def cauda(x, seg):
    k = min(x.shape[1], int(seg * SR)); x[:, -k:] *= np.cos(np.linspace(0, np.pi / 2, k)) ** 1.4; return x
def m_chegada_brejo():
    spb = 13500; N = int(25.5 * SR); cl, fg, co, bx, sp, tb, hp, cr = [Faixa(N, False) for _ in range(8)]; ir = ir_brejo(); C = 12  # sete compassos lentos: névoa, um sapo, outro sapo, e o clarinete
    P = prog('Dm Dm9 Bb EbL Gm9 A7sus Dm9'); V = conduz(P, 50, 69)
    pad(co, P[:6], V[:6], C, spb, lambda b: .3 + .09 * b, lambda v, d, f: cordas(v, d, f, 1.2, 1., 1300)); co.poe(6 * C * spb - 9000, cordas([38] + V[6], 3.6, .7, .8, 2.6, 1500), 1.); pad(cr, P[3:], V[3:], C, spb, .55, lambda v, d, f: coro(v[1:], d, f, 'u', .9, .9, 6))
    linha(cl, clarinete, canto('-:12 | -:9 A4:1 G4:1 E4:1 | D4:5 A4:1 G4:3 C5:3 | D5:9 -:3 | D5:5 Bb4:1 A4:3 G4:3 | A4:8 C5:1 E5:3 | D5:7 -:5', C, 0, .85, P), spb, 0, 1., .12); linha(fg, fagote, canto('-:12 | D3:5 A3:1 G3:3 F3:3 | Bb2:9 -:3 | -:3 G3:3 Bb3:3 A3:3 | G3:9 -:3 | A2:9 -:3 | D3:9 -:3', C, 0, .75, P), spb, 0, 1., -.25)
    for b in range(7):
        i = b * C; r = grave_de(P[b][2]); bx.poe(i * spb, baixo(r, 2.4, .8, False), 1.); bate(tb, i, spb, 1, ('X...........', 'X....-x.....', 'X....-x....o', 'X....-x....o', 'X....ox..-.o', 'X..o.ox..x.x', 'X...........')[b], alfaia, 1.)
        for t, st, pn in ((3, -4, -.6), (9, -7, .6)):
            if 0 < b < 6 or t == 9: sp.poe((i + t) * spb, coaxo(3, st), .5 + .08 * b, pn)
        if b in (2, 4): sp.poe((i + 7) * spb, coaxo(1, -5), .2, -.8); sp.poe((i + 8) * spb, coaxo(1, -5), .15, .8)
        for k, j in enumerate((0, 2, 3, 4, 5, 4)): hp.poe((i + k * 2) * spb + hum(8), harpa(leque(P[b][2], 50)[j], 3., .4), 1., -.4 + .15 * k)
    x = mesa('chegada_brejo', [('clarinete', cl.fecha(.5, EQ_CLAR, ir=ir), 0), ('fagote', fg.fecha(.4, EQ_FAG, ir=ir), -2), ('cordas', co.fecha(.4, EQ_CORDAS, ir=ir), -4), ('coro', cr.fecha(.6, EQ_CORO, ir=ir), -7), ('baixo', bx.fecha(.15, EQ_BX, ir=ir), -6), ('harpa', hp.fecha(.4, EQ_HARPA, ir=ir), -9), ('sapos', sp.fecha(.6, (('low', 2600, 1), ('high', 120)), ir=ir), -9), ('tambor', tb.fecha(.3, EQ_TAMB, ir=ir), -5)], -18)
    salvar('mus_chegada_brejo', cauda(x, 3.), alvo=-18)
def m_chegada_campo():
    spb = 24000; N = int(25.5 * SR); C = 4; vi, fl, co, tp, cr, bx, pd, sn, pa = [Faixa(N, False) for _ in range(9)]; ir = ir_campo()  # depois da noite, o sol na cara
    P = prog('D D G G/B Bb C D5 D G A D'); V = conduz(P, 55, 74); F = [.35, .45, .6, .7, .85, .95, 1., 1., .9, .9, .8]
    for (b, d, c), v in zip(P[:10], V): co.poe(b * C * spb - 6000, cordas(v + [v[1] + 12], C * spb / SR + .5, F[b], .5, .6, 2200 + 2400 * F[b], 5, 11), 1.); bx.poe(b * C * spb, baixo(grave_de(c), C * spb / SR + .1, .5 + .4 * F[b]), 1.)
    co.poe(10 * C * spb - 5000, cordas([50, 57, 62, 66, 69, 74], 3.6, .8, .3, 2.6, 4000), 1.); bx.poe(10 * C * spb, baixo(38, 3.4, .7), 1.)
    for k in range(64): L = leque(P[k // 16][2], 38, 8); vi.poe(k * .25 * spb + hum(4), viola(L[(0, 2, 3, 4, 5, 6, 7, 6, 5, 4, 3, 2, 4, 5, 6, 7)[k % 16]] + (12 if k >= 32 else 0), 1.8, .35 + .008 * k), 1., -.2)
    for b in range(4, 10):
        for k in range(16): L = leque(P[b][2], 38, 8); vi.poe((b * 4 + k * .25) * spb + hum(4), viola(L[ARP16[k] + 1] + 12, 1.4, .72 if k in (0, 3, 6, 8, 11, 14) else .45), 1., -.2)
        bate(pd, b * 4, spb, .5, 'X..xx.x.', lambda v: pandeiro('g', v), 1.); bate(pd, b * 4, spb, .25, 'x-oxx-oxx-oxx-ox', lambda v: pandeiro('p', v), .8, .3); bate(pd, b * 4, spb, .5, '..X...X.', lambda v: pandeiro('t', v), .8, -.1); bate(pd, b * 4, spb, .25, 'X..x..o.X..x....', zabumba, .9)
    for k in range(8): pd.poe((14 + k * .25) * spb, pandeiro('t', .4 + .07 * k), 1.)
    M = canto('-:4 | -:4 | D5:1.5 A5:.5 G5:1 B5:1 | D6:3 -:1 | D5:1.5 F5:.5 Bb5:1 D6:1 | E6:2 C6:1 E6:1 | D5:1.5! A5:.5 G5:1 C6:1 | D6:3 A5:1 | B5:1.5 A5:.5 G5:1 D6:1 | C#6:2 B5:1 A5:1 | D6:3 -:1', C, 0, .9, P)
    linha(fl, flauta, M, spb, 0, 1., .12); canta(co, [x for x in M if x[0] >= 24], spb, lambda n, d, v: cordas([n, n - 12], d + .15, 1., .08, .25, 4600, 7, 13), 1.2); canta(tp, [x for x in M if 16 <= x[0] < 40], spb, lambda n, d, v: metais([n - 12], d + .06, .8, .05, .2, 3, .9))
    for t, d, n, v in terca([x for x in M if x[0] >= 24], MIXO): vi.poe(t * spb + hum(), viola(n - 12, 2.2, .9), 1.1, .2)
    pad(cr, P[4:10], V[4:10], C, spb, .8, lambda v, d, f: coro(v[1:] + [v[1] + 12], d, f, 'a', .35, .5, 6)); sn.poe(24 * spb, sino(74, 4., .7), 1.); sn.poe(40 * spb, sino(74, 4., .5), 1.)
    for t, tp_, pn in ((1.5, 1, -.7), (4, 0, .7), (6.5, 2, -.4), (10, 1, .6), (39.8, 0, -.6), (42, 1, .5)): pa.poe(t * spb, passaro(tp_), .5, pn)
    x = mesa('chegada_campo', [('violinos e naipe', co.fecha(.36, EQ_CORDAS + ((7000, 2, .7),), ir=ir), 0), ('flauta', fl.fecha(.45, EQ_FL, ir=ir), -2), ('viola', vi.fecha(.2, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -2), ('trompas', tp.fecha(.4, EQ_METAL, ir=ir), -5), ('coro', cr.fecha(.5, EQ_CORO, ir=ir), -7), ('baixo', bx.fecha(.12, EQ_BX, ir=ir), -6), ('pandeiro', pd.fecha(.18, EQ_TAMB, ir=ir), -6), ('sino', sn.fecha(.4, EQ_SINO, ir=ir), -13), ('passarinhos', pa.fecha(1., (('high', 900),), ir=ir), -19)], -17.3)
    salvar('mus_chegada_campo', cauda(x, 2.6), alvo=-17.3)
def m_chegada_gruta():
    spb = 38000; N = int(26.5 * SR); C = 4; tc, hp, vd, dr, cr, su, co, pg = [Faixa(N, False) for _ in range(8)]; ir = ir_gruta()  # descida: a harpa escorre, uma gota, vozes sem voz, e o motivo em vidro
    P = prog('Dm9 Fm9 BbM7 A7b9 Dm9 Dm9'); V = conduz(P, 53, 74)
    for b in range(6):
        L = leque(P[b][2], 38, 10); m = (8, 8, 8, 8, 6, 3)[b]
        for k in range(m * 2): hp.poe((b * C + k * .25) * spb + hum(7), harpa(L[9 - (k % 10)] + 12, 2.8, (.55 if k == 0 else .36) * rng.uniform(.85, 1.1)), 1., .5 - .06 * k)
        dr.poe(b * C * spb - 9000, cordas([26 + (P[b][2][0] == 'F') * 3 if b != 2 else 34, 38 + (P[b][2][0] == 'F') * 3 if b != 2 else 46], C * spb / SR + 1.4, .55, 1.4, 1.4, 460, 4, 3), 1.)
        co.poe(b * C * spb, harmonicos(V[b][3] + 12, C * spb / SR + 1.4, .45, 1.6, 1.8) + .8 * cordas(V[b][:3], C * spb / SR + 1.4, .35, 1.4, 1.3, 1000, 3), 1.)
    M = canto('-:4 | -:4 | D5:1.5 A5:.5 G5:1 C6:1 | -:1 A5:1 G5:1 E5:1 | D6:3 A5:1 | G5:1.5 A5:.5 D5:2', C, 0, .9, P)
    for t, d, n, v in M: tc.poe(t * spb, taca(n, 3.4, v), 1., .2 * np.sin(n)); vd.poe(t * spb - 3000, vidro([n], d * spb / SR + 1., .7, .3, 1.1), 1.)
    canta(cr, canto('-:4 | -:2 C5:2 | D5:4 | C#5:2 Bb4:2 | A4:3 C5:1 | D5:4', C, 0, .7, P), spb, lambda n, d, v: coro([n], d + .7, v, 'u', .5, .9, 7, .08))
    for t, pn in ((1.5, -.8), (5, .7), (9.5, -.5), (13.5, .8), (17.5, -.7)): su.poe(t * spb, sussurro(2.6, 7), .9, pn)
    for t, n in ((2.2, 98), (3.1, 93), (6.4, 91), (7.7, 98), (12.5, 96), (18.8, 98), (21.4, 93), (22.3, 98)): pg.poe(t * spb, taca(n, 1.6, .5), 1., rng.uniform(-.8, .8))
    ecoa(tc, .75 * spb, .5, 6, 3000); ecoa(hp, .75 * spb, .32, 4, 2200); ecoa(su, .75 * spb, .5, 5, 2400); ecoa(pg, .75 * spb, .5, 6, 5000)
    x = mesa('chegada_gruta', [('taça', tc.fecha(.6, EQ_VIDRO, ir=ir), 0), ('vidro', vd.fecha(.6, EQ_VIDRO, ir=ir), -4), ('harpa', hp.fecha(.45, EQ_HARPA, ir=ir), -3), ('coro', cr.fecha(.9, EQ_CORO, ir=ir), -4), ('cordas', co.fecha(.5, EQ_CORDAS, ir=ir), -7), ('fundo', dr.fecha(.4, (('high', 34),), ir=ir), -5), ('sussurro', su.fecha(1., (('high', 260),), ir=ir), -10), ('gotas', pg.fecha(.8, (('high', 500),), ir=ir), -14)], -19.5)
    salvar('mus_chegada_gruta', cauda(x, 3.5), alvo=-19.5)
def m_chegada_copa():
    spb = 32000; N = int(28 * SR); C = 4; me, co, tp, cr, sn, bx, hp, ti, ve = [Faixa(N, False) for _ in range(9)]; ir = ir_copa()  # furar as nuvens: um crescendo só, até a lua
    P = prog('Bm7 Gm6 D/A C G/B Gm/Bb A7sus D'); V = conduz(P, 50, 71); F = [.35, .42, .5, .62, .74, .86, .98, 1.]
    for (b, d, c), v in zip(P, V):
        fim = b == 7; L = (C * spb / SR + .7) if not fim else 5.4; co.poe(b * C * spb - 9000, cordas(v + [v[1] + 12], L, F[b], .6, .8 if not fim else 3.6, 2000 + 2600 * F[b], 5, 11, 1.15), 1.); bx.poe(b * C * spb - 2000, baixo(grave_de(c), L - .4, .45 + .5 * F[b]), 1.); cr.poe(b * C * spb - 8000, coro(v[1:] + ([v[2] + 12] if b > 3 else []), L, F[b] * .9, 'u' if b < 3 else 'o' if b < 6 else 'a', .6, .8 if not fim else 3.4, 7), 1.)
        for k in range(16 if not fim else 10): L2 = leque(c, 38, 9); hp.poe((b * C + k * .25) * spb + hum(5), harpa(L2[(0, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4, 5, 6, 7, 8)[k]] + 12 * (b > 3), 2.4, (.3 + .3 * F[b]) * (1.2 if k % 4 == 0 else .8)), 1., -.45 + .05 * k)
    M = canto('F#5:3 D5:1 | E5:2 Bb5:2 | A5:3 F#5:1 | D5:1.5 A5:.5 G5:1 C6:1 | D6:3 B5:1 | D6:2 G6:2 | E6:2 D6:1 C#6:1 | D6:4', C, 0, .9, P)
    for t, d, n, v in M: b = int(t // C); me.poe(t * spb - 3000, cordas([n, n - 12], d * spb / SR + (.3 if b < 7 else 2.4), .5 + .5 * F[b], .14, .3 if b < 7 else 2.4, 3000 + 1600 * F[b], 7, 14, 1.1), 1.)
    canta(tp, canto('-:4 | -:4 | -:4 | E4:2 G4:2 | G4:2 D4:2 | Bb4:2 D5:2 | D5:2 E5:2 | F#4:4', C, 0, .85, P), spb, lambda n, d, v: trompas([n, n - 12], d + .3, v, .12, .5)); canta(tp, canto('-:4 | -:4 | -:4 | -:4 | -:4 | -:4 | -:4 | D4:1.5 A4:.5 G4:1 C5:1', C, 0, .7, P), spb, lambda n, d, v: trompas([n], d + .1, v, .07, .25))
    for b, n, w in ((3, 'D5', .6), (4, 'B4', .6), (5, 'D5', .7), (6, 'A4', .8), (7, 'D5', 1.), (7.25, 'A5', .5), (7.5, 'D6', .4)): sn.poe(b * C * spb, sino(nota(n), 5., w), 1., rng.uniform(-.3, .3))
    for k in range(16): ti.poe((24 + k * .25) * spb, timpano(33 + 12, .2 + .045 * k), 1.)
    ti.poe(28 * spb, timpano(38, 1.), 1.4); ve.b += sopro_mar(N) * curva(N, ((0, .2), (.75, 1), (1, .3)))
    x = mesa('chegada_copa', [('violinos', me.fecha(.38, EQ_CORDAS, ir=ir), 0), ('cordas', co.fecha(.38, EQ_CORDAS, ir=ir), -4), ('trompas', tp.fecha(.45, EQ_METAL, ir=ir), -3), ('coro', cr.fecha(.55, EQ_CORO, ir=ir), -4), ('sinos', sn.fecha(.4, EQ_SINO, ir=ir), -8), ('baixo', bx.fecha(.15, EQ_BX, ir=ir), -5), ('harpa', hp.fecha(.35, EQ_HARPA, ir=ir), -7), ('tímpano', ti.fecha(.3, EQ_TAMB, ir=ir), -8), ('vento', ve.fecha(.2, ir=ir), -17)], -17.8)
    salvar('mus_chegada_copa', cauda(x, 3.2), alvo=-17.8)

# ================================================================== O FIM DO JOGO
def m_final():
    """A luz chega à Árvore. Cada terra devolve o seu pedaço do motivo (brejo no clarinete, campo na viola, gruta no vidro, copa nos sinos),
    e as quatro tocam juntas o tema inteiro, em Ré maior, com o baixo que desce Ré Dó Si Sib e volta. No fim sobra a viola, como no amanhecer."""
    spb = 33000; C = 4; N = int(22.4 * C * spb); vi, cl, fg, fl, tc, hp, me, co, cr, tp, bx, sn, ti, tb, ce, rb = [Faixa(N, False) for _ in range(16)]; ir = ir_mata(4.2, 2.2, 3.4, 1.3, .6, 28)
    P = prog('D5 Gadd9 Bm7 Gm6 A7sus A | D C G/B Gm/Bb D/A E/G# G A | D/F# G Bm E7 Gm6 A7sus,A7 | D D'); V = conduz(P, 52, 73); F = [.25, .3, .38, .46, .56, .7, .85, .85, .88, .9, .9, .95, .95, .95, 1., 1., 1., 1., .95, 1., .85, .5]
    # 1 a 6: um de cada vez
    for t, d, n, v in canto('D4:1.5 A4:.5 G4:1 C5:1', C, 0, .8, P): vi.poe(t * spb + hum(), viola(n, 3., .75), 1., -.15)
    vi.poe(0, viola(38, 4.5, .6), .8); vi.poe(0, viola(45, 4.5, .5), .6)
    linha(cl, clarinete, canto('D5:3 B4:1 | F#4:1.5 D5:.5 B4:1 A4:1', C, 1, .8, P), spb, 0, 1., -.2); linha(fg, fagote, canto('G3:2 B3:2 | D4:2 F#3:2 | E3:2 G3:2', C, 1, .6, P), spb, 0, 1., .25)
    for t, d, n, v in canto('Bb5:1.5 D6:.5 G5:1 E5:1 | D5:1 A5:1 G5:1 D6:1', C, 3, .8, P): tc.poe(t * spb, taca(n, 3., v), 1., .3); ce.poe(t * spb, celesta(n + 12, 1.6, .3), 1., -.3)
    linha(fl, flauta, canto('-:4 | E5:1 A5:1 C#6:1 E6:1', C, 4, .8, P), spb, 0, 1., .1); linha(rb, rabeca, canto('Bb4:2 D5:2 | E5:2 D5:2 | C#5:2 A4:2', C, 3, .6, P), spb, 0, 1., .3)
    # 7 a 20: todos
    A = canto('D5:3! A5:1 | G5:2 C6:2 | D6:3 B5:1 | D6:2 Bb5:1 G5:1 | F#5:1.5 A5:.5 D6:2 | E6:2 B5:1 G#5:1 | B5:1.5 D6:.5 G6:1 F#6:1 | E6:2 C#6:1 A5:1 | A6:2! F#6:1 D6:1 | G6:1.5 F#6:.5 D6:1 B5:1 | F#6:2 D6:1 B5:1 | G#5:1 B5:1 E6:1 D6:1 | D6:2 Bb5:1 G5:1 | E6:2 C#6:2 | D6:4', C, 6, 1., P)
    for t, d, n, v in A: b = int(t // C); u = 2.2 if b >= 20 else .25; me.poe(t * spb - 2500, cordas([n, n - 12] + ([n - 24] if b >= 14 else []), d * spb / SR + u, 1., .1, u + .05, 4400, 7, 14, 1.1), 1.)
    linha(fl, flauta, forte(A[:-1], .85), spb, 0, .8, .2)
    H = canto('F#4:2 D5:2 | E4:2 G4:2 | G4:2 D5:2 | Bb4:2 D4:2 | A4:2 F#4:2 | B4:2 E4:2 | D5:2 B4:2 | A4:1 C#5:1 E5:2 | D5:2 A4:2 | B4:2 G4:2 | D5:2 F#4:2 | E4:2 G#4:2 | Bb4:2 E4:2 | A4:2 G4:2 | F#4:4', C, 6, .95, P); canta(tp, H, spb, lambda n, d, v: trompas([n, n - 12], d + .12, v, .07, .25))
    for (b, d, c), v in zip(P, V):
        i = b * C; w = F[int(b)]; L = leque(c, 38, 9); r = grave_de(c); dur = d * C * spb / SR
        if b >= 21: continue
        if b >= 1: co.poe(i * spb - 8000, cordas(v + [v[1] + 12] * (w > .6), dur + (.7 if b < 20 else 4.4), w, .6 if b < 6 else .3, .8 if b < 20 else 3.6, 1800 + 2600 * w, 5, 11, 1.15), 1.)
        if b >= 3: bx.poe(i * spb, baixo(r, dur + (.15 if b < 20 else 3.6), .4 + .55 * w), 1.)
        if b >= 5: cr.poe(i * spb - 6000, coro(v[1:] + [v[2] + 12] * (b >= 6), dur + (.5 if b < 20 else 4.), w * .95, 'o' if b < 6 else 'a', .3, .6 if b < 20 else 3.4, 7), 1.)
        for k in range(int(16 * d) if b >= 2 else 0):
            if b < 20: hp.poe((i + k * .25) * spb + hum(5), harpa(L[(0, 2, 3, 4, 5, 6, 7, 8, 7, 6, 5, 4, 5, 6, 7, 8)[k]] + 12 * (b > 5), 2.2, (.3 + .3 * w) * (1.2 if k % 4 == 0 else .8)), 1., -.5 + .06 * k)
        if 6 <= b < 20:
            for k in range(int(16 * d)): vi.poe((i + k * .25) * spb + hum(4), viola(L[ARP16[k] + 1] + 12 * (ARP16[k] < 4), 1.5, .8 if k in (0, 3, 6, 8, 11, 14) else .5), 1., -.25)
            if d == 1:
                bate(tb, i, spb, .5, 'X..x.X.x' if b % 2 else 'X..x.xo.', alfaia, 1.); bate(tb, i, spb, .25, 'x-oxx-oxx-oxx-ox', lambda q: pandeiro('p', q), .8, .4); bate(ti, i, spb, 1, 'X.x.', lambda q: timpano(r if r >= 36 else r + 12, q), 1.)
    for k in range(12): ti.poe((21 + k * .25) * spb, timpano(45, .2 + .06 * k), 1.); tb.poe((21 + k * .25) * spb, alfaia(.2 + .05 * k), .7)
    for b, n, w in ((5, 'A4', .5), (6, 'D5', 1.), (7, 'G4', .7), (8, 'B4', .8), (9, 'Bb4', .7), (10, 'A4', .8), (12, 'G4', .8), (13, 'A4', .8), (14, 'D5', 1.), (15, 'G4', .8), (16, 'B4', .8), (18, 'Bb4', .8), (19, 'A4', .9), (20, 'D5', 1.), (20.25, 'A5', .7), (20.5, 'F#5', .6), (20.75, 'D6', .6)): sn.poe(b * C * spb, sino(nota(n), 5., w), 1., .3 if int(b) % 2 else -.3)
    ti.poe(80 * spb, timpano(38, 1.), 1.5); tb.poe(80 * spb, alfaia(1.), 1.2)
    # sobra a viola: o motivo, e as luzinhas subindo
    for t, d, n, v in canto('D4:1.5 A4:.5 G4:1 C5:1', C, 21, .8): vi.poe(t * spb + hum(), viola(n, 3.4, .8), 1.4, -.12); vi.poe(t * spb + 300, viola(n + (4 if n % 12 in (2, 7, 0) else 3), 3.4, .55), 1.1, .12)
    for k, n in enumerate(notas('D3 A3 D4 F#4 A4 D5')): vi.poe((88 + k * .07) * spb, viola(n, 4., .7), 1.3, -.3 + .12 * k)
    for k, n in enumerate(notas('D5 A5 G5 C6 D6 A6 G6 D7')): ce.poe((84.5 + k * .5) * spb, celesta(n, 2., .5), 1.6, .5 * (-1) ** k); tc.poe((84.5 + k * .5) * spb, taca(n, 2.6, .35), 1., -.4 * (-1) ** k)
    x = mesa('final', [('violinos', me.fecha(.36, EQ_CORDAS + ((7000, 1.5, .7),), ir=ir), 0), ('cordas', co.fecha(.36, EQ_CORDAS, ir=ir), -5), ('trompas', tp.fecha(.42, EQ_METAL, ir=ir), -4), ('coro', cr.fecha(.5, EQ_CORO, ir=ir), -4), ('viola', vi.fecha(.22, EQ_VIOLA, ir=ir, corpo=CORPO_VIOLA), -6), ('flauta', fl.fecha(.42, EQ_FL, ir=ir), -6), ('clarinete', cl.fecha(.42, EQ_CLAR, ir=ir), -8), ('fagote', fg.fecha(.4, EQ_FAG, ir=ir), -12), ('rabeca', rb.fecha(.4, EQ_CORDAS, ir=ir), -12), ('taça', tc.fecha(.6, EQ_VIDRO, ir=ir), -9), ('celesta', ce.fecha(.5, EQ_VIDRO, ir=ir), -13), ('harpa', hp.fecha(.3, EQ_HARPA, ir=ir), -8), ('baixo', bx.fecha(.12, EQ_BX, ir=ir), -5), ('sinos', sn.fecha(.4, EQ_SINO, ir=ir), -9), ('tímpano', ti.fecha(.25, EQ_TAMB, ir=ir), -8), ('tambor', tb.fecha(.2, EQ_TAMB, ir=ir), -8)], -16.8)
    salvar('mus_final', cauda(x, 3.), alvo=-16.8, q=4)

FAZ = {k[2:]: f for k, f in list(globals().items()) if k.startswith('m_') and k.split('_')[-1] in ('brejo', 'campo', 'gruta', 'copa', 'final') and callable(f)}
