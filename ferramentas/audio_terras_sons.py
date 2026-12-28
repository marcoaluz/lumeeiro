"""Ambiente e efeitos das quatro terras (brejo, campo, gruta, copa), dos bichos, dos chefes e das luzes novas. Usa gerar_audio.py e audio_terras.py.

Mesma casa da mata: luz é vidro morno sobre madeira (nunca estridente), casca é estalo seco, coisa grande tem peso abaixo de 60 Hz.
Matéria nova: água (bolhas que sobem de tom), pedra e cristal (parciais inarmônicos com eco comprido), seda, pó, raio.
"""
from audio_terras import *

# ------------------------------------------------------------------ matéria
def mais(*xs):
    """Soma sinais mono de tamanhos diferentes."""
    y = np.zeros(max(map(len, xs)))
    for x in xs: y[:len(x)] += x
    return y
def bolha(f, d=.09, sobe=.5, v=1.):
    """Uma bolha: senoide curta que sobe de tom ao chegar à flor d'água."""
    t = T(d); u = t / d; return np.sin(2 * np.pi * np.cumsum(f * (1 + sobe * u * u)) / SR) * np.minimum(1, t / .004) * np.exp(-u * 4.2) * rampa(len(t), .001, .01) * v
def gotejo(d, n, f0, f1, a=1.4, b=2.6, v=.5):
    """n bolhas e gotas espalhadas em d segundos (a, b: onde se juntam)."""
    m = int(d * SR); y = np.zeros(m)
    for _ in range(n):
        f = f0 * (f1 / f0) ** rng.random(); x = bolha(f, rng.uniform(.03, .11) * (500 / f) ** .3, rng.uniform(.15, 1.1), rng.uniform(.15, 1) ** 1.6 * v); i = int(rng.beta(a, b) * max(1, m - len(x))); y[i:i + len(x)] += x[:m - i]
    return y
def espuma(d, pf, pa, q=.8, grao=70):
    """Água em movimento: ruído rasgado em grãos."""
    n = int(d * SR); r = branco(n) * (.35 + np.abs(filt(branco(n), grao)) * 9); return svf(r, curva(n, pf), q, 0) * curva(n, pa)
def splash(d=1.8, peso=1., brilho=1.):
    """Queda na água: tapa, coroa que sobe, oco que fecha, pingos."""
    return junta(d, (0, banda(branco(int(.22 * SR)), 250, 1200 + 3200 * brilho) * np.exp(-T(.22) * 26) * .9), (0, grave(120, 48, .5, 8, 1.1 * peso, 20)), (.03, espuma(min(d - .05, 1.3), ((0, 900), (.12, 2400 + 3600 * brilho), (.5, 1700), (1, 500)), ((0, .1), (.12, 1), (.4, .42), (1, 0))) * .8),
        (.16, np.sin(2 * np.pi * np.cumsum(np.linspace(85, 190, int(.22 * SR))) / SR) * np.hanning(int(.22 * SR)) * .8 * peso), (.2, gotejo(d - .25, int(26 * d), 420, 2600, 1.3, 2.4, .5)))
def terra_(d, n, v=1.):
    """Torrões e pedrinhas que caem."""
    m = int(d * SR); y = np.zeros(m)
    for _ in range(n): x = casca(rng.uniform(140, 900), rng.uniform(.05, .14), rng.uniform(.15, 1) ** 1.5, .9); i = int(rng.beta(1.2, 2.6) * max(1, m - len(x))); y[i:i + len(x)] += x[:m - i]
    return (y + .35 * filt(np.abs(y) * branco(m), 1800)) * v
def chocalha(d, rit, fa, fb, pa, afia=3.):
    """Asas duras batendo: ruído cortado por um ritmo que muda (rit = pontos em Hz)."""
    n = int(d * SR); return banda(branco(n), fa, fb) * np.abs(np.sin(np.pi * np.cumsum(curva(n, rit)) / SR)) ** afia * curva(n, pa)
def zune(d, pf, pa, corte=2400, q=1.1, bate_=0., g_=1.6):
    n = int(d * SR); f = curva(n, pf) * (1 + deriva(n, 30, .008)); x = svf(g._serra(f, 0.) + .5 * g._serra(f * 2.01, .3), corte, q) * curva(n, pa)
    return satura(x * (1 + bate_ * np.sin(np.arange(n) / SR * 2 * np.pi * 24)), g_)
def estilhaco(d, n, f0, f1, a=1., b=3., v=.4, t60=.25):
    """Lascas de vidro."""
    m = int(d * SR); y = np.zeros(m)
    for _ in range(n):
        f = f0 * (f1 / f0) ** rng.random(); k = int(rng.uniform(.4, 1.3) * t60 * SR); u = np.arange(k) / SR; x = (np.sin(2 * np.pi * f * u) + .5 * np.sin(2 * np.pi * f * 1.62 * u + 1) + .25 * np.sin(2 * np.pi * f * 2.41 * u)) * np.exp(-6.9 * u / (k / SR)) * rng.uniform(.1, 1) ** 1.5; i = int(rng.beta(a, b) * max(1, m - k)); y[i:i + k] += x[:m - i]
    return y * v
def subindo(ms, d, espalha, n, v=.3, brilho=.5):
    """Luzinhas: n notas da lista, cada vez mais agudas, espalhadas no tempo, em estéreo."""
    m = int(d * SR); y = np.zeros((2, m))
    for k in range(n):
        u = k / n; t = (u + rng.uniform(-.06, .06)) * espalha; nn = ms[int(np.clip(u * len(ms) + rng.normal() * 1.6, 0, len(ms) - 1))]; x = luz([nn], rng.uniform(.5, 1.3), v=rng.uniform(.3, 1) * v, brilho=brilho); i = int(max(0, t) * SR)
        if i < m: k2 = min(len(x), m - i); y[:, i:i + k2] += est(x[:k2], rng.uniform(-.9, .9))
    return y
def gira(x, voltas=1., de=-1, ate=1):
    """Passa de um ouvido ao outro."""
    n = len(x); p = np.linspace(de, ate, n) if voltas == 0 else np.sin(np.linspace(0, 2 * np.pi * voltas, n)) * .85; a = (p + 1) * np.pi / 4; return np.stack([x * np.cos(a), x * np.sin(a)]) * 1.4142
def varia(nome, n, f, **k):
    for i in range(n): salvar(f'{nome}_{i + 1}' if n > 1 else nome, f(i), **k)
IRS = {'brejo': ir_brejo, 'campo': ir_campo, 'gruta': ir_gruta, 'copa': ir_copa}

# ================================================================== AMBIENTE: BREJO
def amb_brejo_ar():
    """Névoa: quase nenhum vento, um sopro fundo, e a água lambendo as raízes."""
    n = 43 * SR; raj = np.clip(1 + deriva_circ(n, 7, .35), .2, 2); y = np.stack([ruido_circ(n, lambda f: sino_f(f, 130, 1.2) / np.maximum(f, 30) ** .3) * raj + .12 * ruido_circ(n, lambda f: sino_f(f, 700, .8)) * raj ** 2 for _ in range(2)]); F = Faixa(n)
    for _ in range(34): d = rng.uniform(.5, 1.3); F.poe(rng.random() * n, espuma(d, ((0, 260), (.4, rng.uniform(500, 1100)), (1, 240)), ((0, 0), (.35, 1), (1, 0)), 1.6, 25), rng.uniform(.15, .7), rng.uniform(-1, 1))
    z = F.fecha(.5, (('low', 2200, 1), ('high', 130)), ir=ir_brejo()); salvar('amb_brejo_ar', y * db(-31 - lufs(y)) + z * db(-35 - lufs(z)), alvo=-30.5, circ=True, q=1)
def amb_brejo_coro():
    """O coro: martelos, pererecas, cururus, e dois untanhas roucos e graves que respondem um ao outro."""
    n = 53 * SR; F = Faixa(n); L = Faixa(n)
    for tp, st, pn, per, w, k, pausa in ((0, 0, -.7, 1.7, .7, 7, 5), (0, -3, .6, 2.05, .6, 6, 6), (1, 0, .3, .9, .4, 9, 6), (1, 2, -.95, 1.25, .34, 8, 7), (1, -4, .9, 1.6, .4, 6, 5), (2, 0, .85, 8.5, .6, 1, 4), (2, -4, -.3, 11.7, .6, 1, 5), (3, -6, .15, 2.4, .9, 5, 5), (3, -10, -.8, 3.1, 1., 4, 7), (3, 0, .5, 1.9, .5, 6, 8)):
        a = rng.random() * 5
        while a < 51:
            for j in range(k):
                if rng.random() < .88: F.poe((a + j * per * rng.uniform(.96, 1.05)) * SR, coaxo(tp, st), w * rng.uniform(.65, 1), pn)
            a += k * per + rng.uniform(.5, 1.4) * pausa
    for _ in range(420): L.poe(rng.random() * n, coaxo((0, 1, 1, 3)[int(rng.integers(4))], float(rng.integers(-5, 6))), rng.uniform(.04, .3) ** 1.4, rng.uniform(-1, 1))  # a multidão, longe
    salvar('amb_brejo_coro', F.fecha(.9, (('low', 3000, 1), ('high', 110)), ir=ir_brejo()) + L.fecha(1.8, (('low', 2100, 1), ('high', 250)), ir=ir_brejo(), seco=.2) * .9, alvo=-32.5, circ=True, q=1)
def amb_brejo_insetos():
    n = 37 * SR; t = np.arange(n) / SR; L = Faixa(n)
    for k in range(13):
        f = rng.uniform(2700, 4300); per = n / round(n / (rng.uniform(.3, .8) * SR)); s = g.grilo(f, int(rng.integers(2, 4)), rng.uniform(.02, .034), .012); pn = rng.uniform(-1, 1); w = rng.uniform(.12, .5); i = rng.random() * SR; on = deriva_circ(n, 5, 1.)
        for j in range(int(round(n / per))):
            a = i + j * per; q = np.clip(.5 + on[int(a) % n], 0, 1.2)
            if q > .05: L.poe(a + rng.normal() * 160, s, w * q, pn)
    tr = np.stack([ruido_circ(n, lambda f, c=c: np.exp(-((f - c) / 90) ** 2)) * (1 + .7 * np.sin(2 * np.pi * round(29 * 37) / 37 * t)) * np.clip(1 + deriva_circ(n, 6, .5), 0, 2) for c in (3500, 3720)]) * .02
    P = Faixa(n)  # pernilongo que passa
    for _ in range(5): d = rng.uniform(2.2, 4); m = int(d * SR); u = np.arange(m) / m; f = rng.uniform(430, 560) * (1 + .05 * np.sin(2 * np.pi * u * rng.uniform(1, 3)) + deriva(m, 6, .01)); s = filt(g._serra(f, 0.), 2600) * np.sin(np.pi * u) ** 3; pa = np.linspace(-1, 1, m) * rng.choice([-1, 1]); a = (pa + 1) * np.pi / 4; P.poe(rng.random() * n, np.stack([s * np.cos(a), s * np.sin(a)]), .10)
    salvar('amb_brejo_insetos', L.fecha(.9, (('low', 5200, 1), ('high', 900)), ir=ir_brejo()) * .5 + tr + P.fecha(.3, ir=ir_brejo()) * .35, alvo=-35, circ=True, q=2)
def amb_brejo_bolhas():
    n = 41 * SR; F = Faixa(n)
    for _ in range(26): c = rng.random() * n; pn = rng.uniform(-1, 1); F.poe(c, gotejo(rng.uniform(.4, 1.8), int(rng.integers(2, 9)), rng.uniform(140, 300), rng.uniform(380, 900), 1.2, 1.6, 1.), rng.uniform(.15, 1) ** 1.5, pn)
    for _ in range(9): F.poe(rng.random() * n, junta(.6, (0, bolha(rng.uniform(700, 1100), .06, .8)), (.02, espuma(.4, ((0, 1500), (1, 400)), ((0, .5), (1, 0))) * .3)), rng.uniform(.2, .6), rng.uniform(-1, 1))
    salvar('amb_brejo_bolhas', F.fecha(.8, (('low', 3200, 1), ('high', 110)), ir=ir_brejo()), alvo=-35, circ=True, q=1)

# ================================================================== AMBIENTE: CAMPO
def amb_campo_vento():
    """Vento morno no capim gigante: chia em ondas que atravessam."""
    n = 47 * SR; t = np.arange(n) / n * 2 * np.pi; raj = np.clip(1 + deriva_circ(n, 12, .5), .12, 2.6); y = np.zeros((2, n))
    for c in range(2):
        r = np.roll(raj, int((c * 2 - 1) * .35 * SR)); y[c] = ruido_circ(n, lambda f: sino_f(f, 240, 1.3)) * r * .8 + .42 * ruido_circ(n, lambda f: sino_f(f, 2300, .8)) * r ** 2 + .24 * ruido_circ(n, lambda f: sino_f(f, 5200, .6)) * r ** 2.5 * (1 + .4 * np.sin(round(7 * 47) * t + c))
    F = Faixa(n)
    for _ in range(30): F.poe(rng.random() * n, folha(rng.uniform(.3, 1.2), rng.uniform(.5, 1)), rng.uniform(.05, .8) ** 2, rng.uniform(-1, 1))
    z = F.fecha(.3, (('low', 8000, 1),), ir=ir_campo()); salvar('amb_campo_vento', y * db(-31 - lufs(y)) + z * db(-38 - lufs(z)), alvo=-30.5, circ=True, q=1)
def cigarra(d, f, rit=128., sobe=.18, fim=.25):
    """Cigarra: címbalos que estalam depressa, incham e murcham com a altura caindo."""
    n = int(d * SR); t = np.arange(n) / SR; ff = f * curva(n, ((0, .93), (sobe, 1), (1 - fim, 1.), (1, .90))); e = curva(n, ((0, 0), (sobe, .8), (.5, 1), (1 - fim, .9), (1, 0)))
    p = np.maximum(0, np.sin(2 * np.pi * np.cumsum(rit * ff / f) / SR)) ** 2; ph = 2 * np.pi * np.cumsum(ff) / SR; return (np.sin(ph + .9 * p) + .45 * np.sin(1.31 * ph) + .22 * np.sin(1.93 * ph) + .35 * filt(branco(n), 260) * 6 * np.sin(ph)) * (.18 + p) * e
def amb_campo_cigarras():
    n = 43 * SR; F = Faixa(n); L = Faixa(n)
    for a, d, f, w, pn in ((1, 7.5, 4300, .5, -.7), (9.5, 9, 3900, .45, .8), (16, 6.5, 4550, .4, -.2), (23, 10, 4150, .5, .5), (31, 8, 4400, .42, -.9), (37, 6, 3800, .36, .2)): F.poe(a * SR, cigarra(d, f, rng.uniform(110, 145)), w, pn)
    for _ in range(14): L.poe(rng.random() * n, cigarra(rng.uniform(5, 10), rng.uniform(3300, 5200), rng.uniform(90, 160)), rng.uniform(.1, .35), rng.uniform(-1, 1))
    salvar('amb_campo_cigarras', F.fecha(.5, (('low', 6000, 1), ('high', 1200)), ir=ir_campo()) * .7 + L.fecha(1.4, (('low', 4200, 1), ('high', 1200)), ir=ir_campo(), seco=.35), alvo=-37, circ=True, q=1)
def passarinho(tp):
    """Pássaros do campo: tico-tico, bem-te-vi (três notas), canarinho. Longe, claros."""
    if tp == 0: sil = [(0, .16, 3300, -260), (.22, .14, 2900, 120), (.42, .07, 3700, 200), (.50, .07, 3700, 200), (.58, .07, 3700, 200), (.66, .12, 3450, -500)]
    elif tp == 1: sil = [(0, .20, 2350, 420), (.27, .12, 2900, -160), (.44, .42, 2750, -900)]
    elif tp == 2: sil = [(k * .085, .06, 3900 + 480 * np.sin(k * 1.9), 700 * (-1) ** k) for k in range(15)]
    else: sil = [(0, .34, 2050, 90), (.5, .34, 1980, 70), (1., .5, 2120, -160)]
    d = max(a + L for a, L, _, _ in sil) + .05; n = int(d * SR); y = np.zeros(n)
    for a, L, f, k in sil: i = int(a * SR); m = int(L * SR); u = np.arange(m) / m; ph = 2 * np.pi * np.cumsum(f + k * (u - .5) + 30 * np.sin(2 * np.pi * 26 * u * L)) / SR; y[i:i + m] += (np.sin(ph) + .12 * np.sin(2 * ph)) * np.sin(np.pi * u) ** .7
    return y
def amb_campo_passaros():
    n = 59 * SR; F = Faixa(n); G = Faixa(n)
    for tp, pn, w, ts in ((1, -.7, .8, (3, 5.6, 21, 23.4, 47, 49.8)), (0, .8, .6, (8, 10.7, 13.2, 33, 35.4, 54)), (2, -.2, .4, (17, 29, 42)), (3, .45, .5, (25.5, 28.6, 38.8, 56)), (1, .95, .3, (12, 14.8, 40)), (0, -.95, .3, (1, 26.5, 45, 51.5))):
        for a in ts: F.poe((a + rng.uniform(-.2, .2)) * SR, passarinho(tp), w * rng.uniform(.8, 1), pn)
    for _ in range(26): m = nota(('D6', 'A5', 'F#5', 'B5', 'D7', 'A6', 'E6')[int(rng.integers(7))]); G.poe(rng.random() * n, marimba(m, 1.4, .5), rng.uniform(.04, .18), rng.uniform(-1, 1))
    salvar('amb_campo_passaros', F.fecha(1.3, (('low', 5200, 1), ('high', 900)), ir=ir_mata(2.8, 1., 2.2, 1.1, .5, 31), seco=.5) + G.fecha(.9, (('low', 4200, 1),), ir=ir_campo()) * .8, alvo=-34.5, circ=True, q=1)
def amb_campo_zumbido():
    """Abelhas trabalhando em volta: passam, param numa flor, seguem."""
    n = 31 * SR; F = Faixa(n)
    for _ in range(15):
        d = rng.uniform(1.8, 4.5); m = int(d * SR); u = np.arange(m) / m; f = rng.uniform(165, 250) * (1 + .10 * np.sin(2 * np.pi * u * rng.uniform(.6, 2) + rng.uniform(0, 6)) + deriva(m, 7, .012)); s = svf(g._serra(f, 0.) + .5 * g._serra(f * 2.003, .4), 1500, .8) * np.sin(np.pi * u) ** 2 * (1 + .2 * np.sin(2 * np.pi * 19 * u * d)); pa = np.linspace(-1, 1, m) * rng.choice([-1, 1]) * rng.uniform(.3, 1); a = (pa + 1) * np.pi / 4; F.poe(rng.random() * n, np.stack([s * np.cos(a), s * np.sin(a)]), rng.uniform(.08, .5))
    salvar('amb_campo_zumbido', F.fecha(.35, (('low', 3200, 1), ('high', 120)), ir=ir_campo()), alvo=-36, circ=True, q=1)

# ================================================================== AMBIENTE: GRUTA
def amb_gruta_ar():
    """Ar grave: a caverna é uma garrafa que alguém sopra de muito longe. Ré e Lá quase escondidos."""
    n = 47 * SR; t = np.arange(n) / SR; k = lambda f: round(f * 47) / 47; raj = np.clip(1 + deriva_circ(n, 6, .4), .15, 2.2)
    y = np.stack([ruido_circ(n, lambda f: sino_f(f, 95, .9)) * raj + .5 * ruido_circ(n, lambda f: np.exp(-((f - 146.8) / 7) ** 2) + .7 * np.exp(-((f - 220) / 8) ** 2) + .3 * np.exp(-((f - 311) / 9) ** 2)) * raj ** 1.5 + .05 * ruido_circ(n, lambda f: sino_f(f, 1300, .9)) * raj ** 2 for _ in range(2)])
    y += sum(a * np.sin(2 * np.pi * k(f) * t + p) * (1 + .5 * np.sin(2 * np.pi * c / 47 * t + p)) for f, a, c, p in ((73.4, .5, 3, 0), (73.75, .4, 5, 1), (110.1, .2, 4, 2))); salvar('amb_gruta_ar', y, alvo=-30.5, circ=True, q=1)
def gota(f=1300, fundo=1.):
    """Gota em poça de pedra: tique, bolha, e a pedra responde."""
    return junta(.5, (0, casca(f * 2.2, .03, .25, .4)), (.012, bolha(f, .10, .35)), (.03, bolha(f * .52, .16, .22, .5 * fundo)), (0, grave(260, 170, .12, 30, .2)))
def amb_gruta_gotas():
    n = 53 * SR; F = Faixa(n)
    for pn, f, w, per in ((-.7, 1250, 1., 5.3), (.8, 1700, .7, 3.533), (.2, 980, .8, 7.571), (-.95, 2100, .4, 2.65), (.5, 1480, .5, 10.6)):
        a = rng.random() * per
        while a < 53:
            if rng.random() < .8: F.poe((a + rng.normal() * .03) * SR, gota(f * rng.uniform(.97, 1.04)), w * rng.uniform(.6, 1), pn)
            a += per
    ecoa(F, .43 * SR, .34, 4, 2600); salvar('amb_gruta_gotas', F.fecha(1.5, (('low', 5000, 1), ('high', 220)), ir=ir_gruta()), alvo=-34.5, circ=True, q=1)
def amb_gruta_estalos():
    """Pedra que assenta, cristal que canta sozinho, e às vezes uma voz sem voz."""
    n = 59 * SR; F = Faixa(n); G = Faixa(n)
    for a, f, d in ((4, 150, 1.3), (13.5, 230, .9), (22, 120, 1.7), (34, 190, 1.1), (45.5, 140, 1.5), (52, 260, .8)): F.poe(a * SR, mais(estala(rng.uniform(.4, .8), f, d), .6 * terra_(d, 9, .3)), rng.uniform(.5, 1), rng.uniform(-.9, .9))
    for a, m in ((2, 'D6'), (9, 'A6'), (17, 'G5'), (26, 'Eb6'), (31, 'D6'), (39, 'A5'), (48, 'C7'), (56, 'D5')): m_ = nota(m); G.poe(a * SR, vidro([m_], 4.5, .5, 1.6, 2.4), 1., rng.uniform(-.8, .8)); G.poe((a + 1.2) * SR, taca(m_ + 12, 2.6, .3), .5, rng.uniform(-.8, .8))
    for a in (20, 42.5): F.poe(a * SR, sussurro(2.6, 7), .10, rng.choice([-.9, .9]))
    ecoa(F, .62 * SR, .35, 4, 2000); a = F.fecha(1.4, (('low', 4200, 1), ('high', 90)), ir=ir_gruta()); b = G.fecha(1.2, (('low', 5000, 1), ('high', 250)), ir=ir_gruta()); salvar('amb_gruta_estalos', a * db(-34 - lufs(a)) + b * db(-36 - lufs(b)), alvo=-33.5, circ=True, q=1)

# ================================================================== AMBIENTE: COPA
def amb_copa_vento():
    """Vento largo, acima das nuvens: três massas de ar que se cruzam, e um assobio nos galhos (Ré, Lá)."""
    n = 53 * SR; y = np.zeros((2, n)); a, b, c_ = (np.clip(1 + deriva_circ(n, k, .55), .08, 2.8) for k in (7, 11, 17))
    for c in range(2):
        d = int((c * 2 - 1) * .6 * SR); y[c] = ruido_circ(n, lambda f: sino_f(f, 110, 1.1)) * np.roll(a, d) + .7 * ruido_circ(n, lambda f: sino_f(f, 420, .9)) * np.roll(b, -d) ** 1.5 + .22 * ruido_circ(n, lambda f: sino_f(f, 2100, 1.)) * np.roll(c_, d) ** 2.2
        y[c] += .30 * ruido_circ(n, lambda f: np.exp(-((f - 587) / 10) ** 2) + .7 * np.exp(-((f - 440) / 9) ** 2) + .4 * np.exp(-((f - 880) / 14) ** 2)) * np.clip(np.roll(b, -d) - .8, 0, 2) ** 2
    salvar('amb_copa_vento', y, alvo=-29.5, circ=True, q=1)
def amb_copa_folhas():
    n = 41 * SR; F = Faixa(n); raj = np.clip(deriva_circ(n, 9, 1.) + .3, 0, 2.5); y = np.stack([ruido_circ(n, lambda f: sino_f(f, 3000, .8)) * np.roll(raj, k) ** 1.6 * (1 + .6 * g.deriva_circ(n, 300, 1.) * .5) for k in (0, 9000)])
    for _ in range(40): F.poe(rng.random() * n, folha(rng.uniform(.4, 1.4), rng.uniform(.1, .6)), rng.uniform(.1, 1) ** 2, rng.uniform(-1, 1))
    for a, f in ((6, 160), (19, 120), (31, 200)): F.poe(a * SR, estala(.4, f, 1.8), .5, rng.uniform(-.8, .8))
    z = F.fecha(.8, (('low', 6500, 1), ('high', 90)), ir=ir_copa()); salvar('amb_copa_folhas', y * db(-37 - lufs(y)) + z * db(-35 - lufs(z)), alvo=-34, circ=True, q=1)
def trovao(d=6., perto=0., n_ondas=5):
    """Trovão: rolos de ruído grave que chegam em ondas; de perto traz o estalo."""
    n = int(d * SR); y = np.zeros(n); t = 0.
    for k in range(n_ondas):
        L = rng.uniform(1.2, 2.6); m = min(int(L * SR), n - int(t * SR)); u = np.arange(m) / m; e = np.minimum(1, u / .08) * np.exp(-u * 3.2) * (1 + .5 * filt(branco(m), 7) * 9); y[int(t * SR):int(t * SR) + m] += svf(branco(m), 60 + (170 + 500 * perto) * np.exp(-u * 3), .8, 0) * e * rng.uniform(.5, 1) * (1 - .10 * k); t += rng.uniform(.35, .95)
        if int(t * SR) >= n - SR // 3: break
    return y * rampa(n, .02, 1.5)
def amb_copa_trovao():
    n = 61 * SR; F = Faixa(n)
    for a, w, pn in ((5, .8, -.6), (19, 1., .5), (33, .55, .9), (44, .9, -.9), (54, .4, .1)): F.poe(a * SR, trovao(7., 0., 6), w, pn)
    for a, pn in ((11, .8), (26, -.7), (39.5, .3), (50, -.4)):  # uma ave alta, sozinha
        for q, f in ((0, 1180), (.6, 1050)): m = int(.42 * SR); u = np.arange(m) / m; F.poe((a + q) * SR, np.sin(2 * np.pi * np.cumsum(f * (1 + .06 * np.sin(np.pi * u) - .05 * u)) / SR) * np.sin(np.pi * u) ** 1.2, .014, pn)
    salvar('amb_copa_trovao', F.fecha(1., (('low', 1500, 1), ('high', 26)), ir=ir_copa()), alvo=-33.5, circ=True, q=1)

def s_pontos_terras():
    """Sons soltos que som.gd espalha em 3D: cada terra tem os seus."""
    for k, (tp, st) in enumerate(((3, -5), (0, -2), (1, -3))): salvar(f'pt_ra_{k + 1}', espaco(junta(1.7, *[(j * (.62, .4, .36)[k], coaxo(tp, st) * (1 - .15 * j)) for j in range(2 + (k > 0))]), .4, (('low', 3200, 1),), ir=ir_brejo(), cauda=.9).mean(0), pico=-8, q=2)
    for k in range(3): salvar(f'pt_bolha_{k + 1}', espaco(gotejo(.5 + .3 * k, 3 + 2 * k, 190, 620, 1.2, 1.5, 1.), .3, (('low', 3000, 1),), ir=ir_brejo(), cauda=.6).mean(0), pico=-9, q=2)
    for k in range(4): salvar(f'pt_passaro_{k + 1}', espaco(passarinho(k), .6, (('low', 6000, 1), ('high', 500)), ir=ir_mata(2.4, 1., 1.8, 1., .4, 31), cauda=1.2).mean(0), pico=-10, q=2)
    for k, (f, d) in enumerate(((4250, 3.2), (3800, 4.2))): salvar(f'pt_cigarra_{k + 1}', filt(cigarra(d, f, 125 - 20 * k), 6500, 'low', 1), pico=-11, q=2)
    for k, (f, d) in enumerate(((205, 1.5), (150, 1.9), (240, 1.2))):  # zunido que passa, com o tom caindo
        n = int(d * SR); u = np.arange(n) / n; ff = f * (1.10 - .20 / (1 + np.exp(-(u - .5) * 14))) * (1 + deriva(n, 9, .008)); salvar(f'pt_zunido_{k + 1}', svf(g._serra(ff, 0.) + .4 * g._serra(ff * 2.01, .4), 700 + 1700 * np.sin(np.pi * u) ** 4, .9) * np.sin(np.pi * u) ** 4, pico=-9, q=2)
    for k, f in enumerate((1250, 1700, 960, 2050)): F = Faixa(int(1.2 * SR), False); F.poe(0, gota(f)); ecoa(F, .43 * SR, .32, 2, 2400); salvar(f'pt_gota_{k + 1}', espaco(F.b, .7, (('low', 5200, 1), ('high', 180)), ir=ir_gruta(), cauda=2.2).mean(0), pico=-9, q=2)
    for k, m in enumerate(notas('D6 A5 Eb6')): salvar(f'pt_cristal_{k + 1}', espaco(junta(2.4, (0, vidro([m], 2.2, .6, .6, 1.4).mean(0)), (.3, taca(m + 12, 1.6, .4) * .6), (.7, taca(m + 7, 1.6, .35) * .4)), .8, (('high', 260), ('low', 6000, 1)), ir=ir_gruta(), cauda=2.6).mean(0), pico=-11, q=2)
    for k, (f, d) in enumerate(((160, 1.1), (230, .7), (110, 1.5))): salvar(f'pt_pedra_{k + 1}', espaco(mais(estala(.6, f, d) * .7, terra_(d, 7, .6)), .6, (('low', 4200, 1),), ir=ir_gruta(), cauda=2.2).mean(0), pico=-8, q=2)
    for k, d in enumerate((2.6, 3.4, 2.1)): salvar(f'pt_rajada_{k + 1}', junta(d, (0, sopro_f(d, ((0, 260), (.45, 900 + 300 * k), (1, 220)), ((0, 0), (.42, 1), (1, 0)), 1.1)), (.2 * d, folha(d * .7, .4) * .3)), pico=-9, q=2)

# ================================================================== LAÇOS PRESOS A BICHOS E CHEFES
def s_lacos_terras():
    n = int(2.4 * SR); t = np.arange(n) / n; ph = 2 * np.pi * round(31 * 2.4) * t + .5 * np.sin(2 * np.pi * 3 * t); y = ruido_circ(n, lambda f: sino_f(f, 2600, .7)) * np.maximum(0, np.sin(ph)) ** 3 * .8 + zumbe(2.4, 62, (1, .9, .8, .6, .5, .4, .3, .2, .15), .02, 6, 1800, .1) * .8; salvar('zumbido_libelula', y, pico=-8, q=2)  # quatro asas de papel celofane
    salvar('zumbido_abelha', filt(np.tile(zumbe(2.2, 232, (1, .75, .55, .5, .3, .22, .14, .1), .03, 9, 2600, .12), 3), 3600, 'low', 1)[len(T(2.2)):2 * len(T(2.2))], pico=-8, q=2)
    n = int(3.1 * SR); y = np.zeros(n)
    for k in range(9): f = rng.uniform(150, 330); y += zumbe(3.1, f, (1, .5, .4, .2, .1), .04, 7, 3000, .2) * np.clip(1 + deriva_circ(n, 12, .6), 0, 2) / 9 ** .5
    salvar('zumbido_aleluia', y + .8 * ruido_circ(n, lambda f: sino_f(f, 4200, .6)) * np.clip(1 + deriva_circ(n, 120, .8), 0, 3) * .4, pico=-8, q=2)
    # teiú: galope de quatro patas na terra seca, cauda arrastando
    n = int(1.8 * SR); F = Faixa(n)
    for c in range(4):
        for j, (q, w) in enumerate(((0, 1.), (.07, .75), (.21, .95), (.29, .7))): i = (c * .45 + q) * SR + rng.normal() * 200; F.poe(i, junta(.3, (0, grave(130, 58, .26, 16, 1.1 * w, 26)), (0, filt(branco(int(.12 * SR)), 1500) * np.exp(-T(.12) * 45) * 1.2 * w), (.01, terra_(.25, 6, .5 * w))), 1.)
    y = F.b.mean(0) + .30 * ruido_circ(n, lambda f: sino_f(f, 900, .8)) * (.5 + .5 * np.sin(2 * np.pi * 4 * np.arange(n) / n + 1)) ** 2; salvar('teiu_corre', y, pico=-5, q=2)
    n = int(2.4 * SR); F = Faixa(n)  # cavando: garras que rasgam, torrões, tudo abafado
    for k in range(10): d = .24; F.poe(k * n / 10 + rng.normal() * 500, espuma(d, ((0, 500), (.4, rng.uniform(1100, 1900)), (1, 350)), ((0, 0), (.3, 1), (1, 0)), 1.2, 180) * 1.1 + grave(90, 52, d, 12, .7), rng.uniform(.8, 1.1)); F.poe(k * n / 10 + .1 * SR, terra_(.35, 6, .5), 1.)
    y = F.b.mean(0) + .5 * ruido_circ(n, lambda f: sino_f(f, 75, .7)); salvar('teiu_cava', y, pico=-5, q=2)
    n = int(2.4 * SR); F = Faixa(n)  # Tecelã: oito agulhas; em ondas de quatro e quatro, nunca iguais
    for c in range(6):
        for j in range(4): w = rng.uniform(.6, 1.); f = rng.uniform(420, 760); F.poe((c * .4 + j * .062 + rng.normal() * .006) * SR, junta(.35, (0, casca(f, .16, w, .9)), (0, grave(190, 95, .12, 26, .5 * w)), (.004, _pingo(rng.uniform(1900, 3300), .3, .16 * w))), 1.)
    salvar('aranha_passos', F.fecha(.25, ir=ir_mata(1.4, .6, 1., .6, 0., 33)).mean(0), pico=-5, q=2)
    n = 3 * SR; t = np.arange(n) / n; y = np.zeros(n)  # sorvendo luz: um tom que sobe sem nunca chegar
    for v in range(7):
        u = (t + v / 7) % 1; f = 73.42 * 2 ** (u * 5); c = np.cumsum(f) / SR; c *= round(c[-1]) / c[-1]; y += np.sin(2 * np.pi * c + v) * np.sin(np.pi * u) ** 2 * (1 - .5 * u)
    gole = np.maximum(0, np.sin(2 * np.pi * 4 * t)) ** 1.5; y = y * .6 * (.6 + .4 * gole) + ruido_circ(n, lambda f: sino_f(f, 520, .45)) * gole * .5 + .16 * ruido_circ(n, lambda f: sino_f(f, 2600, .4)) * np.roll(gole, 3000); salvar('mariposa_bebe', y, pico=-7, q=2)
    n = 4 * SR; t = np.arange(n) / SR; k = lambda f: round(f * 4) / 4  # fogo-fátuo: chama fria que cantarola
    y = sum(a * np.sin(2 * np.pi * k(f) * t + 1.2 * np.sin(2 * np.pi * c / 4 * t)) * (1 + .5 * np.sin(2 * np.pi * (c + 1) / 4 * t + f)) for f, a, c in ((587.33, .5, 1), (880, .32, 2), (1174.66, .14, 3))) + .8 * ruido_circ(n, lambda f: sino_f(f, 640, .8)) * np.clip(1 + deriva_circ(n, 36, .6), 0, 3) * .45; salvar('fatuo', y, pico=-10, q=2)
def _pingo(f, d, v): t = T(d); return (np.sin(2 * np.pi * f * t) + .4 * np.sin(2 * np.pi * f * 2.76 * t)) * np.exp(-t * 6.9 / d) * v

# ================================================================== BICHOS
def s_bichos_terras():
    salvar('libelula_prepara', junta(.8, (0, chocalha(.75, ((0, 26), (1, 78)), 900, 4600, ((0, .1), (.85, 1), (1, 0)), 3.) * 1.1), (0, zune(.75, ((0, 88), (1, 236)), ((0, .1), (.85, .8), (1, 0)), 1500, 1.4) * .7)), pico=-5)
    n = int(.62 * SR); salvar('libelula_ataca', espaco(junta(.7, (0, sopro_f(.6, ((0, 900), (.35, 4200), (1, 700)), ((0, .1), (.3, 1), (1, 0)), 1.5) * 1.3), (0, zune(.6, ((0, 260), (.35, 330), (1, 120)), ((0, .4), (.3, 1), (1, 0)), 2100, 1.2) * .6), (0, chocalha(.55, ((0, 80), (1, 44)), 1200, 5200, ((0, .5), (.3, 1), (1, 0))) * .5)), .12, cauda=.4), pico=-4)
    varia('barata_jato', 2, lambda k: junta(.95, (0, grave(210 + 30 * k, 90, .14, 24, .8)), (.02, sopro_f(.55, ((0, 1500), (.15, 2900 - 300 * k), (1, 800)), ((0, .6), (.12, 1), (.6, .6), (1, 0)), 2.2) * 1.1), (.03, espuma(.6, ((0, 2600), (1, 700)), ((0, .8), (1, 0)), 1., 110) * .7), (.1, gotejo(.8, 16, 500, 1900, 1.4, 2., .4))), pico=-5)
    varia('gafanhoto_pula', 2, lambda k: junta(.62, (0, casca(1500 - 200 * k, .10, .9, 1.)), (.012, casca(760 + 90 * k, .16, .8, .5)), (0, grave(170, 80, .16, 26, .7)), (.03, chocalha(.42, ((0, 70), (1, 120 + 20 * k)), 1300, 5000, ((0, .2), (.15, 1), (1, 0)), 2.) * .7), (.02, sopro_f(.4, ((0, 700), (.3, 2600), (1, 900)), ((0, .2), (.2, .8), (1, 0)), 1.2) * .6)), pico=-5)
    salvar('abelha_prepara', zune(.62, ((0, 220), (.7, 345), (1, 380)), ((0, .15), (.85, 1), (1, 0)), 2600, 1.1, .35) + .15 * chocalha(.62, ((0, 40), (1, 60)), 2500, 6000, ((0, 0), (.85, 1), (1, 0))), pico=-6)
    varia('aranhinha_pula', 2, lambda k: junta(.45, *[(j * .011 * rng.uniform(.7, 1.3), casca(rng.uniform(1300, 2300), .05, rng.uniform(.3, .7), .8)) for j in range(8)], (.08, casca(880 + 140 * k, .10, .8, .5)), (.08, sopro_f(.3, ((0, 900), (.3, 3000), (1, 1000)), ((0, .3), (.25, 1), (1, 0)), 1.6) * .8), (.08, grave(260, 420, .12, 26, .4, 30))), pico=-6)
    # aleluia: revoada de asas de papel
    n = int(2. * SR); y = np.zeros((2, n))
    for _ in range(260): f = rng.uniform(1800, 5200); d = rng.uniform(.05, .16); u = T(d); s = banda(branco(len(u)), f * .7, f * 1.3) * np.abs(np.sin(np.pi * rng.uniform(55, 95) * u)) ** 2 * np.hanning(len(u)); i = int(rng.beta(1.6, 1.9) * (n - len(s))); y[:, i:i + len(s)] += est(s, rng.uniform(-.9, .9), rng.uniform(.2, 1))
    salvar('aleluia_nuvem', espaco(y + est(zune(2., ((0, 130), (.5, 190), (1, 140)), ((0, 0), (.45, 1), (1, 0)), 900, .8) * .35), .2, cauda=.4), pico=-6)
def s_mortes_terras():
    lz = lambda ms, d=.6, v=.3: luz(notas(ms), d, .05, v)
    salvar('morte_libelula', espaco(junta(1.05, (0, casca(980, .2, .9, .9)), (0, chocalha(.7, ((0, 70), (1, 9)), 900, 5000, ((0, 1), (.5, .5), (1, 0)), 4.) * .9), (0, zune(.5, ((0, 230), (1, 52)), ((0, .9), (1, 0)), 1700) * .5), (.04, estilhaco(.5, 12, 2200, 5200, 1., 3., .16, .12)), (.05, lz('D5 A5', .7))), .15, cauda=.5), pico=-4)
    salvar('morte_barata', espaco(junta(1.1, (0, casca(420, .35, 1.1, 1.)), (.05, casca(610, .2, .6, .8)), (0, grave(150, 55, .5, 9, 1.1)), (.02, espuma(.6, ((0, 1800), (1, 350)), ((0, 1), (.3, .5), (1, 0)), 1.2, 90) * .8), (.1, gotejo(.9, 14, 300, 1300, 1.3, 2.2, .5)), (.05, lz('D4 A4', .8))), .15, cauda=.5), pico=-3)
    salvar('morte_gafanhoto', junta(.72, (0, casca(1150, .2, .9, .9)), (.05, casca(860, .16, .7, .8)), (.12, casca(620, .16, .5, .7)), (0, chocalha(.4, ((0, 95), (1, 22)), 1100, 4600, ((0, .9), (1, 0)), 2.5) * .7), (0, grave(180, 75, .3, 14, .7)), (.05, lz('G4 D5', .5))), pico=-4.5)
    salvar('morte_abelha', junta(.55, (0, casca(1500, .14, .8, .8)), (0, zune(.4, ((0, 330), (.2, 400), (1, 95)), ((0, .9), (.5, .5), (1, 0)), 2300) * .55), (.05, luz(notas('F#5 A5'), .42, .05, .34))), pico=-5)
    salvar('morte_aranhinha', junta(.62, (0, casca(700, .2, .9, .9)), (.02, espuma(.25, ((0, 1500), (1, 300)), ((0, 1), (1, 0)), 1.8, 120) * .7), *[(.08 + .035 * j * (1 + j * .12), casca(1900 - 170 * j, .05, .42 - .04 * j, .7)) for j in range(8)], (.04, luz(notas('Eb5 D5'), .5, .07, .3))), pico=-5)
    varia('morte_aleluia', 3, lambda k: junta(.26, (0, casca(2100 + 260 * k, .05, .45, .9)), (0, banda(branco(int(.16 * SR)), 1500, 4800) * np.exp(-T(.16) * 30) * .4), (.01, luz([86 + (0, 3, 5)[k]], .24, v=.35, brilho=.4))), pico=-9)

# ================================================================== ÁGUA E SAPO-BOI
def s_agua():
    salvar('respingo', espaco(splash(1.9, 1., .7), .2, ir=ir_brejo(), cauda=.6), pico=-3); varia('respingo_leve', 3, lambda k: junta(.55, (0, banda(branco(int(.12 * SR)), 500, 3800) * np.exp(-T(.12) * 45) * .6), (.01, bolha(520 + 130 * k, .09, .7, .8)), (.02, espuma(.35, ((0, 2800), (1, 700)), ((0, .7), (1, 0))) * .5), (.06, gotejo(.45, 6, 600, 2000, 1.2, 2.2, .5))), pico=-7)
    varia('bolhas', 2, lambda k: espaco(junta(1.6, (0, gotejo(1.5, 20 + 6 * k, 170, 780, 1.3, 1.5, 1.)), (0, np.sin(2 * np.pi * np.cumsum(curva(int(1.4 * SR), ((0, 70), (1, 130)))) / SR) * curva(int(1.4 * SR), ((0, 0), (.4, .35), (1, 0))))), .2, (('low', 3200, 1),), ir=ir_brejo(), cauda=.4), pico=-6)
def ronco(d, f, incha=.4, rouco=.5):
    """Garganta de sapo do tamanho de uma casa: pulsos glotais lentos num papo que ressoa."""
    n = int(d * SR); t = np.arange(n) / SR; ff = curva(n, ((0, f * .82), (.25, f * 1.08), (.7, f), (1, f * .78))) * (1 + deriva(n, 18, .03 * rouco)); ph = np.cumsum(ff) / SR; e = curva(n, ((0, 0), (.12, .8), (incha, 1), (.75, .8), (1, 0)))
    p = np.exp(-(ph % 1) * 7) * (1 + .35 * np.sin(np.pi * np.floor(ph))); p = p - filt(p, 18); y = .40 * filt(p, 260)
    for fc, k, Q in ((150, 1., 3), (330, 1.6, 3.5), (640, 1.5, 4), (1150, .8, 5), (1900, .3, 5)): b, a = g._bp(fc * (1 + .05 * np.sin(fc)), Q); y += k * lfilter(b, a, p)
    return (y * 1.6 + .10 * banda(branco(n), 300, 1800) * np.exp(-(ph % 1) * 5) + .6 * np.sin(2 * np.pi * np.cumsum(ff * .5) / SR) + .3 * np.sin(2 * np.pi * np.cumsum(np.full(n, 31.)) / SR)) * e
def s_sapo():
    x = junta(2.3, (0, satura(ronco(1.7, 58) * .9, 2.)), (0, grave(70, 30, 1.6, 2.2, .55, 4)), (.03, filt(branco(int(1.4 * SR)), 240) * curva(int(1.4 * SR), ((0, 0), (.15, 1), (1, 0))) * 1.1)); salvar('sapo_coaxa', espaco(x, .38, (('high', 24), (5000, -4, .8)), ir=ir_mata(3.6, 2.4, 3., .7, .8, 34), cauda=1.7), pico=-1)
    x = junta(.85, (0, sopro_f(.16, ((0, 400), (.8, 3400), (1, 2400)), ((0, 0), (.8, 1), (1, .3)), 1.7) * 1.2), (0, zune(.15, ((0, 180), (1, 620)), ((0, 0), (.7, .6), (1, 0)), 1800) * .5), (.14, banda(branco(int(.1 * SR)), 350, 2600) * np.exp(-T(.1) * 50) * 1.4), (.14, grave(300, 95, .2, 18, 1.1)), (.15, bolha(420, .12, 1.2, .7)), (.26, np.sin(2 * np.pi * np.cumsum(curva(int(.4 * SR), ((0, 520), (1, 130))) * (1 + .12 * np.sin(T(.4) * 2 * np.pi * 22))) / SR) * curva(int(.4 * SR), ((0, .5), (1, 0))) * .5), (.24, espuma(.4, ((0, 1500), (1, 300)), ((0, .6), (1, 0)), 1.6) * .5)); salvar('sapo_lingua', espaco(x, .15, ir=ir_brejo(), cauda=.4), pico=-3)
    x = junta(1.4, (0, grave(48, 96, .5, 6, 1.2, 10)), (0, satura(ronco(.4, 74, .3), 1.6) * .5), (.05, espuma(1., ((0, 500), (.2, 2600), (1, 350)), ((0, .2), (.15, 1), (1, 0))) * .9), (.1, sopro_f(1.1, ((0, 220), (.4, 900), (1, 180)), ((0, 0), (.3, 1), (1, 0)), .9) * 1.2), (.15, gotejo(1.1, 22, 400, 1900, 1.4, 1.9, .5))); salvar('sapo_salto', espaco(x, .2, ir=ir_brejo(), cauda=.6), pico=-3)
    x = junta(1.15, (0, satura(ronco(.32, 92, .5), 1.8) * .7), (0, gotejo(.35, 7, 200, 520, 1., 1., .7)), (.30, grave(240, 70, .3, 13, 1.2)), (.30, sopro_f(.5, ((0, 2600), (.25, 1100), (1, 300)), ((0, 1), (.3, .6), (1, 0)), 1.5, 0) * 1.1), (.32, espuma(.6, ((0, 2400), (1, 500)), ((0, 1), (1, 0)), 1.4) * .8), (.4, gotejo(.7, 14, 350, 1500, 1.2, 2., .5))); salvar('sapo_cospe', espaco(x, .15, ir=ir_brejo(), cauda=.5), pico=-3)
    x = junta(3., (0, splash(2., 1.5, .35) * 1.1), (0, grave(80, 32, 1.6, 2.6, 1.2, 4)), (.35, gotejo(2.3, 60, 110, 460, 1.4, 2.1, .9)), (.3, filt(branco(int(2. * SR)), 320) * curva(int(2. * SR), ((0, 0), (.15, 1), (1, 0))) * 1.6)); salvar('sapo_mergulha', espaco(x, .25, ir=ir_brejo(), cauda=.8), pico=-2)

# ================================================================== TEIÚ
def s_teiu():
    ch = lambda d, pf, pa: banda(branco(int(d * SR)), 1100, 7000) * curva(int(d * SR), pa) * .5 + svf(branco(int(d * SR)), curva(int(d * SR), pf), 1.8, 1) * curva(int(d * SR), pa)  # o chiado do lagarto
    x = junta(1.05, (0, ch(.34, ((0, 900), (1, 2600)), ((0, 0), (.8, 1), (1, .2))) * .8), (.1, sopro_f(.3, ((0, 300), (.7, 1500), (1, 700)), ((0, 0), (.7, 1), (1, 0)), 1.) * 1.1), (.33, casca(260, .35, 1.3, .9)), (.335, casca(1250, .08, .7, 1.)), (.33, grave(190, 60, .4, 10, 1.2)), (.345, casca(520, .18, .6, .7))); salvar('teiu_bote', espaco(x, .15, ir=ir_campo(), cauda=.5), pico=-2.5)
    n = int(.95 * SR); w = curva(n, ((0, 0), (.45, 1), (.6, .8), (1, 0))); x = junta(1.35, (0, gira(svf(branco(n), 180 + 1300 * w ** 2, 1.2, 1) * w * 1.6 + .7 * np.sin(2 * np.pi * np.cumsum(42 + 46 * w) / SR) * w, 0)), (.44, est(banda(branco(int(.12 * SR)), 900, 6000) * np.exp(-T(.12) * 50) * 1.1)), (.44, est(grave(130, 48, .6, 7, 1.))), (.5, est(terra_(.8, 22, .5)))); salvar('teiu_rabada', espaco(x, .15, ir=ir_campo(), cauda=.5), pico=-2.5)
    x = junta(2.6, (0, grave(110, 30, 1.8, 2.6, 1.5, 6)), (0, filt(branco(int(1.5 * SR)), 520) * np.exp(-T(1.5) * 4.2) * 2.6), (0, casca(170, .5, 1.1, .9)), (.02, sopro_f(1.1, ((0, 3800), (.2, 1500), (1, 260)), ((0, 1), (.15, .8), (1, 0)), .8, 0) * .9), (.1, terra_(2.3, 90, .75)), (.12, ch(1., ((0, 1300), (.4, 2300), (1, 800)), ((0, 0), (.3, 1), (1, 0))) * .55), (.1, satura(ronco(.9, 66, .3, 1.), 2.) * .45)); salvar('teiu_irrompe', espaco(x, .22, (('high', 24),), ir=ir_campo(), cauda=.7), pico=-1.5)
    x = junta(1.7, *[(.06 + .085 * j, junta(.09, (0, casca(1300, .04, .35, .8)), (.01, sopro_f(.07, ((0, 1500), (1, 4200)), ((0, 0), (.4, 1), (1, 0)), 1.6) * .8))) for j in range(4)], (.45, ch(1.2, ((0, 1400), (.4, 900), (1, 600)), ((0, 0), (.25, 1), (.6, .5), (1, 0))) * .9), (.45, np.sin(2 * np.pi * np.cumsum(curva(int(1.2 * SR), ((0, 74), (1, 52)))) / SR) * curva(int(1.2 * SR), ((0, 0), (.3, .16), (1, 0))))); salvar('teiu_sopro', espaco(x, .12, ir=ir_campo(), cauda=.4), pico=-5)
    x = junta(2., (0, casca(300, .3, 1.2, 1.)), (.01, casca(720, .2, .9, .9)), (0, grave(220, 60, .4, 10, 1.1)), (.02, espuma(.3, ((0, 2200), (1, 400)), ((0, 1), (1, 0)), 1.6) * .8), *[(.28 + .15 * j * (1 + .05 * j), junta(.2, (0, grave(170 + 25 * (j % 3), 80, .16, 20, 1.5 * .88 ** j)), (0, banda(branco(int(.1 * SR)), 500, 3000) * np.exp(-T(.1) * 40) * 1. * .88 ** j))) for j in range(9)], (.3, terra_(1.5, 24, .3))); salvar('cauda_solta', espaco(satura(x, 1.6), .15, ir=ir_campo(), cauda=.5), pico=-3)

# ================================================================== A TECELÃ
def s_aranha():
    ig = ir_gruta(); chia = lambda d, f0, f1: chocalha(d, ((0, 44), (.5, 85), (1, 50)), f0, f1, ((0, 0), (.15, 1), (1, 0)), 2.)
    x = junta(1.05, (0, chia(.5, 1100, 4200) * .9), (0, zune(.45, ((0, 160), (.5, 420), (1, 210)), ((0, .1), (.6, .7), (1, 0)), 1900, 2.) * .4), (.05, sopro_f(.35, ((0, 400), (.7, 2400), (1, 900)), ((0, 0), (.75, 1), (1, 0)), 1.2)), *[(.38 + .022 * j, casca(rng.uniform(260, 620), .22, rng.uniform(.6, 1.1), .9)) for j in range(4)], (.38, grave(150, 46, .5, 8, 1.2)), (.4, _pingo(2350, .5, .18))); salvar('aranha_bote', espaco(x, .16, ir=ig, cauda=1.), pico=-2.5)
    x = junta(.95, (0, sopro_f(.32, ((0, 700), (.25, 3600), (1, 1200)), ((0, 0), (.15, 1), (1, 0)), 2.4) * 1.3), (.02, corda(50, .8, .7, .7, .1) * .8), (.03, corda(57.4, .6, .4, .8, .08) * .5), (.0, grave(210, 85, .2, 18, .8)), (.1, sopro_f(.6, ((0, 1800), (1, 400)), ((0, .5), (1, 0)), 1.2) * .5)); salvar('aranha_teia', espaco(x, .16, ir=ig, cauda=.9), pico=-4)
    n = int(1.7 * SR); p = curva(n, ((0, 74), (.5, 67), (1, 62))) + deriva(n, 12, .12); x = junta(2., (0, corda(62, .9, .6, .8, .08) * .5), (0, arco(hz(p), curva(n, ((0, 0), (.2, .8), (.8, .6), (1, 0))), 2600, .22) * .5), (0, np.sin(2 * np.pi * np.cumsum(hz(p + 24.05)) / SR) * curva(n, ((0, 0), (.3, .3), (1, 0))) * (1 + .4 * np.sin(T(1.7)[:n] * 2 * np.pi * 9))), (.1, chia(1.4, 1600, 4200) * .16)); salvar('aranha_fio', espaco(x, .35, (('high', 140),), ir=ig, cauda=1.5), pico=-5)
    x = junta(2.1, *[(.05 + .16 * j * rng.uniform(.8, 1.2), junta(.35, (0, bolha(rng.uniform(150, 260), .2, .9, 1.)), (0, espuma(.22, ((0, 1100), (1, 260)), ((0, 1), (1, 0)), 1.8) * .7), (.02, grave(140, 70, .2, 18, .6)))) for j in range(5)], *[(.8 + rng.uniform(0, 1.1), casca(rng.uniform(1500, 3000), .04, rng.uniform(.15, .45), .8)) for _ in range(38)], (.7, chia(1.2, 1700, 5000) * .25)); salvar('aranha_ovos', espaco(x, .25, ir=ig, cauda=1.2), pico=-4)
    n = int(3.4 * SR); d = np.zeros(n); t = .05; k = 0
    while t < 3.1: c = casca(rng.uniform(420, 900), .1, .35 + .5 * t / 3.1, .8); i = int(t * SR); d[i:i + len(c)] += c[:n - i]; k += 1; t += .26 * (1 - t / 3.9)
    x = junta(4., (0, est(d * .8)), (0, tremolo(notas('D4 F4 A4 C#5'), 3.5, .8, 2.2, .6, 3200) * .9), (.2, vidro(notas('D5 A5 C#6 F6'), 3.4, .8, 2., 1.) * .8), (0, est(np.sin(2 * np.pi * np.cumsum(curva(n, ((0, 55), (1, 110)))) / SR) * curva(n, ((0, 0), (.85, .28), (1, 0)))))); salvar('aranha_danca', espaco(x, .35, (('high', 40),), ir=ig, cauda=2.), pico=-4)
    x = junta(2.1, *[(t_, junta(.6, (0, casca(rng.uniform(1700, 2600), .07, v, 1.)), (0, estilhaco(.5, 9, 1700, 5600, 1., 5., .28 * v, .22)), (0, _pingo(rng.uniform(900, 1500), .55, .4 * v)))) for t_, v in ((0, 1.), (.09, .5), (.42, .7), (.50, .45), (.86, 1.), (.93, .6), (1.0, .5), (1.32, .6))], (.1, estala(1.2, 900, 1.6) * .35)); salvar('vidro_racha', espaco(x, .3, (('high', 160), ('low', 9000, 1)), ir=ig, cauda=1.8), pico=-4)
    # vagalumes livres: o vidro cede, um suspiro, e centenas de luzinhas sobem em Ré maior; o motivo passa lá no alto
    F = Faixa(int(5.6 * SR), False); s = SR; esc = notas('D4 F#4 A4 D5 E5 F#5 A5 B5 D6 E6 F#6 A6 D7 F#7')
    F.poe(0, subindo(esc, 5.4, 4.2, 190, .34, .5), .8); F.poe(.0, espaco(sopro_f(1.6, ((0, 300), (.6, 2600), (1, 1600)), ((0, 0), (.6, .35), (1, 0)), 1.), .3), .8)
    F.poe(.25 * s, cordas(notas('D3 A3 D4 F#4 A4'), 4.9, .7, 1.8, 2.4, 3000, 5, 11), .9); F.poe(.5 * s, coro(notas('D4 F#4 A4 D5 F#5'), 4.6, .8, 'a', 1.7, 2.2, 7), .55)
    for t_, d_, n_, v in mel('D5:.55 A5:.25 G5:.42 C6:.42 D6:1.6', 1.35, .9): F.poe(t_ * s, celesta(n_, 2., v), .75, -.1); F.poe(t_ * s, vidro([n_], d_ + .9, .8, .12, .8), .7)
    z = chocalha(4.4, ((0, 30), (.5, 46), (1, 60)), 2200, 6500, ((0, 0), (.25, 1), (1, 0)), 1.5); F.poe(.2 * s, gira(z, 1.5), .05); salvar('vagalumes_livres', espaco(F.b, .55, (('high', 60),), ir=ig, cauda=2.2), pico=-2.5, q=4)
    x = junta(.95, *[(.045 * j * rng.uniform(.7, 1.3), corda(rng.uniform(52, 70), .6, .35, .8, .1) * rng.uniform(.4, .8)) for j in range(6)], (0, banda(branco(int(.5 * SR)), 1300, 6000) * np.abs(np.sin(np.pi * np.cumsum(curva(int(.5 * SR), ((0, 60), (1, 160)))) / SR)) ** 4 * curva(int(.5 * SR), ((0, 1), (1, 0))) * .7), (0, sopro_f(.5, ((0, 2600), (1, 600)), ((0, 1), (1, 0)), 1.1) * .5)); salvar('teia_rompe', espaco(x, .18, ir=ig, cauda=.8), pico=-4)
    varia('teia_gruda', 2, lambda k: junta(.55, (0, banda(branco(int(.1 * SR)), 250, 2000) * np.exp(-T(.1) * 55) * 1.1), (0, grave(190, 80, .2, 18, .9)), (.05, np.sin(2 * np.pi * np.cumsum(curva(int(.36 * SR), ((0, 170 + 30 * k), (.6, 330), (1, 240)))) / SR) * curva(int(.36 * SR), ((0, .5), (.7, .35), (1, 0))) * .7), (.04, espuma(.4, ((0, 700), (.5, 1500), (1, 500)), ((0, .4), (.5, .7), (1, 0)), 2.5, 140) * .6)), pico=-5)

# ================================================================== MARIPOSA, RAIO E GAVIÃO
def s_mariposa():
    ic = ir_copa()
    def asa(k): n = int(1.45 * SR); e = curva(n, ((0, 0), (.32 + .04 * k, 1), (.6, .35), (1, 0))); return espaco(svf(branco(n), 130 + 430 * e, .8, 0) * e * 1.3 + .9 * np.sin(2 * np.pi * np.cumsum(25 + 15 * e) / SR) * e + .09 * banda(branco(n), 1600, 5200) * e ** 3, .25, (('high', 21),), ir=ic, cauda=.7)
    varia('mariposa_asas', 2, asa, pico=-4)
    n = int(1.8 * SR); y = np.zeros((2, n))
    for _ in range(150): d = rng.uniform(.08, .3); f = rng.uniform(1900, 5600); u = T(d); s = np.sin(2 * np.pi * f * (1 - .05 * u / d) * u) * np.hanning(len(u)) * rng.uniform(.03, .16); i = int(rng.beta(1.5, 2.2) * (n - len(s))); y[:, i:i + len(s)] += est(s, rng.uniform(-1, 1))
    x = junta(2.2, (0, est(sopro_f(1.9, ((0, 700), (.25, 2600), (1, 500)), ((0, 0), (.18, 1), (.5, .5), (1, 0)), .9) * 1.)), (0, y), (0, est(chocalha(.7, ((0, 17), (1, 9)), 250, 1500, ((0, 0), (.2, 1), (1, 0)), 2.) * 1.2))); salvar('mariposa_po', espaco(x, .35, ir=ic, cauda=1.), pico=-5)
    n = int(3.2 * SR); t = np.arange(n) / SR; e = curva(n, ((0, 0), (.5, 1), (.85, .9), (1, 0))); y = np.zeros((2, n))  # hipnose: dois ouvidos fora de fase, tudo girando devagar
    for k, (m, a) in enumerate(((38, .9), (45, .6), (50, .5), (56, .34), (62, .34), (68, .22), (74, .2))):
        for c in range(2): y[c] += a * np.sin(2 * np.pi * np.cumsum(hz(m + .25 * np.sin(2 * np.pi * .9 * t + k)) + (c * 2 - 1) * (1.4 + .3 * k)) / SR + k) * (1 + .7 * np.sin(2 * np.pi * (1.25 + .15 * k) * t + c * np.pi / 2 + k)) / 1.7
    x = junta(3.3, (0, y * e * .6), (0, coro(notas('D4 Ab4 D5'), 3.2, .7, 'u', 1.4, .8, 6)), (.05, gira(sopro_f(3., ((0, 400), (.5, 1700), (1, 500)), ((0, 0), (.6, .4), (1, 0)), 3.), 2.))); salvar('mariposa_olhos', espaco(x, .4, (('high', 30),), ir=ic, cauda=1.6), pico=-3)
    ns = [(0, .62, 74, .95), (.62, .5, 72, .8), (1.12, .42, 67, .7), (1.54, .55, 69, .8), (2.09, 1.6, 62, .75)]  # o canto dela: o motivo de trás para a frente, voz de moça e de vidro
    p, a, q = contorno(ns, int(3.8 * SR), .14, .5, .06, .7); n = len(p); w = np.sin(2 * np.pi * np.cumsum(5.2 + deriva(n, 2, .3)) / SR) * np.clip((q - .2) / .5, 0, 1) * (q < 8); f = hz(p + (w * 32 + deriva(n, 8, 5)) / 100); s = filt(g._serra(f, 0.), 1500, 'low', 1) + .06 * branco(n); v = np.zeros(n)
    for fc, k, Q in ((640, 1., 4.5), (1150, .8, 6), (2700, .5, 9)): b, a_ = g._bp(fc, Q); v += k * lfilter(b, a_, s)
    x = junta(4.4, (0, est(v * a * 1.6)), (0, est(np.sin(2 * np.pi * np.cumsum(f * 2) / SR) * a * .12)), *[(t_, vidro([m, m + 12], d + 1., .5, .2, .9) * .6) for t_, d, m, _ in ns], (.2, coro(notas('D3 F3 A3'), 3.8, .5, 'u', 1.2, 1.6, 6) * .5)); salvar('mariposa_canto', espaco(x, .6, (('high', 110),), ir=ic, cauda=2.2), pico=-3)
    n = int(2.3 * SR); e = curva(n, ((0, 0), (.5, 1), (.62, .8), (1, 0))); x = svf(branco(n), 160 + 1300 * e ** 1.5, 1., 1) * e * 1.5 + .9 * np.sin(2 * np.pi * np.cumsum(30 + 34 * e) / SR) * e + .3 * chocalha(2.3, ((0, 7), (.5, 13), (1, 7)), 300, 2400, ((0, 0), (.5, 1), (1, 0)), 1.5); salvar('mariposa_rasante', espaco(gira(x, 0), .25, (('high', 24),), ir=ic, cauda=.8), pico=-2.5)
def faisca(d, n, a, b, v=.5):
    """Estalos elétricos: impulsos secos com um corpo de 2 a 5 kHz."""
    m = int(d * SR); y = np.zeros(m)
    for _ in range(n): L = int(rng.uniform(.002, .012) * SR); i = int(rng.beta(a, b) * (m - L - 1)); y[i:i + L] += branco(L) * np.exp(-np.arange(L) / (L * .3)) * rng.uniform(.1, 1) ** 1.5
    return banda(y, 700, 6500) * v * 2
def s_ceu():
    ic = ir_copa(); n = int(1.15 * SR); t = np.arange(n) / SR; u = t / t[-1]; f = curva(n, ((0, 98), (1, 196))); x = svf(g._serra(f, 0.) * (.6 + .4 * np.sign(np.sin(2 * np.pi * 50 * t))), 700 + 2300 * u, 1.6) * u ** 1.4 * .6 + faisca(1.15, 130, 2.4, 1., .8) * (.3 + .7 * u) + .3 * np.sin(2 * np.pi * np.cumsum(curva(n, ((0, 587), (1, 1174)))) / SR) * u ** 2; salvar('raio_avisa', espaco(x * rampa(n, .02, .04), .12, ir=ic, cauda=.3), pico=-5)
    x = junta(3.8, (0, banda(branco(int(.05 * SR)), 300, 9000) * np.exp(-T(.05) * 70) * 2.2), (.018, banda(branco(int(.16 * SR)), 500, 7000) * np.exp(-T(.16) * 26) * 1.4), (.05, faisca(.5, 70, 1., 3.5, .9)), (0, grave(140, 32, 1.6, 3., 1.6, 9)), (.03, filt(branco(int(1.2 * SR)), 900) * np.exp(-T(1.2) * 5) * 2.4), (.10, trovao(3.6, .8, 5) * 1.5)); salvar('raio_cai', espaco(satura(x * .7, 1.7), .3, (('high', 24),), ir=ic, cauda=1.2), pico=-1)
    salvar('trovao_longe', espaco(trovao(5.6, 0., 6), .8, (('low', 700, 1), ('high', 25)), ir=ic, cauda=1.4), pico=-6, q=2)
    # gavião: assobio rasgado que cai ("pii-iéeer"), devolvido pelas nuvens
    n = int(1.35 * SR); t = np.arange(n) / SR; p = curva(n, ((0, 2350), (.10, 3150), (.35, 2950), (1, 1950))) * (1 + deriva(n, 45, .010)); a = curva(n, ((0, 0), (.06, 1), (.5, .85), (1, 0))); ph = 2 * np.pi * np.cumsum(p) / SR; r = 1 + .55 * np.sin(2 * np.pi * np.cumsum(92 + 20 * np.sin(2 * np.pi * 5 * t)) / SR)
    v = (np.sin(ph) + .45 * np.sin(.5 * ph + .6) + .3 * np.sin(1.5 * ph) + .5 * filt(branco(n), 420) * 4 * np.sin(ph)) * r * a; x = junta(1.7, (0, satura(v * .7, 1.5) + .16 * banda(branco(n), 1400, 6000) * a)); salvar('gaviao_grita', espaco(x, .55, ((3000, -3, 1.), ('high', 500), ('low', 6500, 1)), ir=ic, cauda=2.2), pico=-3)
    n = int(1.7 * SR); e = curva(n, ((0, 0), (.66, 1), (.76, .7), (1, 0))); f = curva(n, ((0, 1700), (.66, 780), (1, 170))); x = svf(branco(n), f, 3.2, 1) * e * 1.3 + .5 * svf(branco(n), f * 1.9, 4., 1) * e + .16 * np.sin(2 * np.pi * np.cumsum(f * .5) / SR) * e; salvar('gaviao_mergulha', espaco(junta(1.9, (0, x), (1.1, grave(80, 32, .6, 6, 1.1)), (1.08, chocalha(.5, ((0, 14), (1, 9)), 250, 2200, ((0, 1), (1, 0)), 2.) * .8)), .25, ir=ic, cauda=.8), pico=-2)
    n = int(1.9 * SR); e = curva(n, ((0, 0), (.45, 1), (1, 0))); x = svf(branco(n), 90 + 330 * e, .9, 0) * e * 1.4 + .6 * np.sin(2 * np.pi * np.cumsum(36 + 12 * e) / SR) * e; salvar('sombra_passa', espaco(gira(x, 0), .3, (('high', 24),), ir=ic, cauda=.7), pico=-6)

# ================================================================== LUZES
def s_luzes():
    # pólen: Ré5 exato; o jogo sobe o tom a cada grão
    t = T(.55); x = luz([74], .55, v=.7, brilho=.5) + .5 * celesta(74, .55, .6) + .35 * marimba(74, .55, .5) + .10 * banda(branco(len(t)), 1800, 5000) * np.exp(-t * 60); salvar('polen', filt(x, 6000, 'low', 1) * np.minimum(1, t / .003), pico=-9, q=4)
    x = junta(2.1, *[(.075 * k, est(luz([m], 1.3, v=.5) + .5 * viola(m - 12, 1.3, .7), -.4 + .13 * k)) for k, m in enumerate(notas('D5 F#5 A5 B5 D6 F#6 A6'))], (.5, cordas(notas('D4 A4 D5 F#5'), 1.5, .7, .06, 1.1, 3600) * .7), (.5, est(luz(notas('D6 A6 D7'), 1.4, .04, .35)))); salvar('corrente_completa', espaco(x, .35, cauda=1.), pico=-5)
    x = junta(1.7, (0, folha(.7, .8) * .8), (.05, chocalha(.6, ((0, 60), (1, 24)), 1400, 4800, ((0, .3), (.3, 1), (1, 0)), 3.) * .5), (.02, corda(57, .7, .4, .6, .1) * .35), (.35, luz(notas('A4 D5 F#5 A5'), 1.2, .07, .5)), (.35, sopro_f(1.1, ((0, 500), (.4, 1900), (1, 700)), ((0, 0), (.4, .35), (1, 0)), 1.))); salvar('casulo_abre', espaco(x, .35, ir=ir_gruta(), cauda=1.4), pico=-5)
    n = int(1.3 * SR); f = curva(n, ((0, 2350), (1, 587.33))); q = np.sin(2 * np.pi * np.cumsum(f) / SR) * curva(n, ((0, 0), (.2, .35), (.9, .8), (1, 0))) * (1 + .35 * np.sin(2 * np.pi * 17 * np.arange(n) / SR)); x = junta(2.7, (0, q * .5 + .3 * svf(branco(n), f * 1.5, 5., 1) * curva(n, ((0, 0), (.85, 1), (1, 0)))), (0, estilhaco(1.3, 34, 2300, 4700, 1.6, 1.2, .10, .3)), (1.24, luz(notas('D5 A5 D6'), 1.3, .03, .6)), (1.24, sino(74, 1.4, .5) * .5), (1.24, grave(130, 73, .5, 8, .7))); salvar('estrela_cai', espaco(x, .4, ir=ir_copa(), cauda=1.3), pico=-5)
    x = junta(1.35, (0, estilhaco(.7, 26, 1100, 3800, 1., 4., .35, .25)), (0, casca(900, .2, 1., .9)), (0, grave(170, 52, .7, 7, 1.2)), (.0, sopro_f(.8, ((0, 4200), (1, 400)), ((0, 1), (1, 0)), .9) * .8), (.03, luz(notas('A5 F5 D5 Bb4'), 1., .07, .45) * (1 + .4 * np.sin(2 * np.pi * 23 * T(1.))))); salvar('escudo_quebra', espaco(x, .25, cauda=.8), pico=-3)
    x = junta(1.4, (0, sopro_f(.9, ((0, 300), (.8, 2300), (1, 1500)), ((0, 0), (.75, .8), (1, 0)), 1.2)), (.1, luz(notas('D4 A4 D5 F#5'), 1.2, .12, .5)), (.55, casca(1300, .1, .3, .5)), (.5, vidro(notas('D5 A5'), .9, .5, .08, .6).mean(0) * .6)); salvar('escudo_volta', espaco(x, .3, cauda=.9), pico=-6)
    def tiro(k): m = (81, 83, 79)[k]; t = T(.16); f = hz(m) * (1 + .5 * np.exp(-t * 60)); y = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 32) + .2 * np.sin(4 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 50) + .2 * svf(branco(len(t)), 2000, 1.4, 1) * np.exp(-t * 55); return filt(y * np.minimum(1, t / .003) * rampa(len(t), .001, .03), 4500, 'low', 2)
    varia('companheira_tiro', 3, tiro, pico=-11, q=4)
    F = Faixa(int(3.6 * SR), False); s = SR  # chegada de terra: a porta que se abre, sem dizer se é maior ou menor
    F.poe(0, sopro_f(.8, ((0, 200), (1, 2600)), ((0, 0), (.9, .6), (1, 0)), 1.1), .7); F.poe(.62 * s, grave(100, 36.7, 1.8, 2.2, 1.2, 8), .9); F.poe(.62 * s, alfaia(1.), .8); F.poe(.58 * s, cordas(notas('D2 D3 A3 D4 G4 A4'), 2.8, .85, .1, 2.2, 3400, 5, 11), 1.1); F.poe(.6 * s, trompas(notas('D3 A3'), 2.4, .7, .08, 1.8), .6)
    for t_, d_, n_, v in mel('D5:.36 A5:.14 G5:.25 C6:.25 D6:1.', .62, .9): F.poe(t_ * s, sino(n_, 2.2, v), .5, -.2); F.poe(t_ * s, luz([n_], 1.4, v=.5), .5, .2)
    salvar('terra_nova', espaco(F.b, .4, (('high', 28),), ir=ir_mata(3., 1.8, 2.4, 1., .5, 35), cauda=1.), pico=-2.5)
def s_momentos():
    """Avisos, respiros e recompensas que a regra emite entre um golpe e outro."""
    ib, ic, ig = ir_brejo(), ir_campo(), ir_gruta()
    n = int(1.05 * SR); u = np.arange(n) / n; f = 92 + 210 * u ** 1.6  # papo enchendo: borracha molhada que estica, cada vez mais fina
    x = junta(1.1, (0, zune(1.05, ((0, 92), (.6, 170), (1, 305)), ((0, .1), (.85, .9), (1, 0)), 1300, 1.8) * .5), (0, svf(branco(n), 300 + 900 * u, 1.6, 1) * curva(n, ((0, .1), (.8, .8), (1, 0)))), (0, np.sin(2 * np.pi * np.cumsum(f * .5) / SR) * curva(n, ((0, .3), (.9, 1), (1, 0))) * .8), *[(t, bolha(300 + 260 * t, .07, .9, .35)) for t in (.18, .41, .60, .76, .88)]); salvar('sapo_enche', espaco(x, .15, ir=ib, cauda=.4), pico=-4)
    salvar('sapo_mira', espaco(junta(.62, (0, satura(ronco(.55, 84, .8, .8), 1.6) * .6), (.05, bolha(240, .14, .8, .9)), (.24, bolha(320, .12, .9, .9)), (.38, bolha(430, .10, 1., 1.)), (.1, espuma(.45, ((0, 500), (1, 1700)), ((0, .1), (.85, .7), (1, 0)), 1.8) * .6)), .12, ir=ib, cauda=.3), pico=-5)
    x = junta(1.9, (0, banda(branco(int(.06 * SR)), 250, 7000) * np.exp(-T(.06) * 60) * 1.8), (0, grave(240, 46, .8, 6, 1.5, 14)), (.02, sopro_f(1.1, ((0, 3200), (.3, 1500), (1, 260)), ((0, 1), (.3, .55), (1, 0)), 1.3, 0)), (.05, zune(.9, ((0, 330), (1, 62)), ((0, .7), (.6, .4), (1, 0)), 1400, 1.6) * .5), (.04, espuma(.8, ((0, 2600), (1, 400)), ((0, 1), (1, 0)), 1.3) * .8), (.1, gotejo(1.6, 30, 260, 1500, 1.2, 2.3, .6)), (.05, luz(notas('D4 A4 D5'), 1.2, .05, .3))); salvar('papo_estoura', espaco(satura(x, 1.4), .22, ir=ib, cauda=.8), pico=-1.5)
    n = int(2.1 * SR); e = curva(n, ((0, 0), (.16, .5), (.24, .2), (.42, 1), (1, 0)))  # teiú deita ao sol: inspira, solta o peso, suspira
    x = junta(2.6, (0, svf(branco(n), 380 + 900 * e, 1.3, 1) * e), (.3, satura(ronco(1.6, 47, .3, .6), 1.4) * .45), (.42, grave(95, 48, .5, 9, .8)), (.45, terra_(.9, 14, .3)), (.7, luz(notas('D4 F#4 A4'), 1.7, .16, .28, .5))); salvar('teiu_sol', espaco(x, .2, ir=ic, cauda=.7), pico=-6)
    es = [(rng.uniform(.05, 1.) ** 1.2, casca(rng.uniform(1300, 3800), .035, rng.uniform(.1, .4), 1.)) for _ in range(30)]; x = junta(1.2, (0, satura(ronco(.35, 88, .5, 1.), 2.) * .5), (.12, grave(200, 62, .5, 9, 1.)), (.12, sopro_f(.95, ((0, 3600), (.25, 1500), (1, 380)), ((0, .7), (.12, 1), (.5, .6), (1, 0)), .9, 0) * 1.2), *es); salvar('teiu_brasa', espaco(satura(x, 1.4), .15, ir=ic, cauda=.5), pico=-3.5)
    n = int(.7 * SR); p = curva(n, ((0, 55), (1, 69))) + deriva(n, 14, .15); x = junta(.8, (0, arco(hz(p), curva(n, ((0, .1), (.85, 1), (1, 0))), 2400, .3) * .7), (0, estala(1.6, 700, .66) * .5), *[(.10 + .13 * k * (1 - .06 * k), casca(1150 + 170 * k, .06, .35 + .08 * k, .8)) for k in range(5)]); salvar('aranha_mira', espaco(x, .22, ir=ig, cauda=.8), pico=-5)
    x = junta(1.7, *[(t, junta(.4, (0, casca(620 * q, .12, .5, .8)), (.003, _pingo(2300 * q, .35, .2)))) for t, q in ((.0, 1.), (.09, 1.12), (.62, .94), (.71, 1.06), (.79, 1.2))], (.25, sussurro(1.3, 4) * .3), (.2, chocalha(1.2, ((0, 24), (1, 38)), 1500, 4200, ((0, 0), (.5, .3), (1, 0)), 3.) * .4)); salvar('aranha_espia', espaco(x, .5, ir=ig, cauda=1.6), pico=-9)
    x = junta(2.1, *[(t, junta(.6, (0, zune(.28, ((0, 520 * q), (.4, 760 * q), (1, 240 * q)), ((0, .3), (.3, 1), (1, 0)), 1900, 1.4) * .6), (0, sopro_f(.3, ((0, 700), (.3, 2400), (1, 600)), ((0, .4), (.2, 1), (1, 0)), 1.5)), (.04, luz([int(m)], .45, v=.5)))) for t, q, m in ((0, 1., 81), (.30, .9, 77), (.68, .8, 74))], (.75, chocalha(1.1, ((0, 16), (1, 7)), 250, 1900, ((0, .2), (.2, 1), (1, 0)), 2.) * .9), (.7, subindo(notas('D6 A5 F5 D5'), 1.3, 1., 16, .3).mean(0)), (.95, grave(90, 40, .8, 5, .9))); salvar('mariposa_engasga', espaco(x, .3, ir=ir_copa(), cauda=1.), pico=-3)
    salvar('estrela_some', espaco(junta(1.2, (0, luz(notas('A6 F#6 D6'), 1., .11, .3, .3)), (0, sopro_f(1., ((0, 2600), (1, 700)), ((0, .35), (1, 0)), 1.6) * .3)), .5, ir=ir_copa(), cauda=1.), pico=-12)
    salvar('corrente_comeca', espaco(junta(1., (0, luz([74, 74 + 7], .9, .10, .6, .5)), (0, celesta(74, .8, .5) * .4), (.10, celesta(81, .8, .5) * .4), (0, sopro_f(.6, ((0, 700), (.5, 2400), (1, 1200)), ((0, 0), (.3, .4), (1, 0)), 1.1))), .25, cauda=.7), pico=-7)
    salvar('corrente_perdida', espaco(filt(junta(1.1, (0, luz(notas('A4 G4 D4'), .95, .13, .5, .3)), (.0, sopro_f(.8, ((0, 1500), (1, 260)), ((0, .5), (1, 0)), 1., 0) * .5)), 2200, 'low', 1), .25, cauda=.6), pico=-9)
    salvar('teia_rasga', espaco(junta(1.15, (0, banda(branco(int(.95 * SR)), 1100, 5200) * np.abs(np.sin(np.pi * np.cumsum(curva(int(.95 * SR), ((0, 32), (.6, 95), (1, 150)))) / SR)) ** 5 * curva(int(.95 * SR), ((0, .3), (.5, 1), (1, 0)))), *[(.06 + .10 * j * rng.uniform(.8, 1.2), corda(rng.uniform(47, 62), .7, .4, .7, .1) * rng.uniform(.4, .8)) for j in range(8)], (0, sopro_f(.95, ((0, 500), (1, 2200)), ((0, .2), (.7, .8), (1, 0)), 1.1) * .6)), .2, ir=ig, cauda=.9), pico=-4)
    F = Faixa(int(2.8 * SR), False); F.poe(0, sopro_f(1.5, ((0, 500), (.3, 900), (1, 300)), ((0, 0), (.25, .5), (1, 0)), 1.1), .6); F.poe(.15 * SR, cordas(notas('D3 A3 D4 G4'), 1.1, .5, .4, .6, 1800), .8); F.poe(.95 * SR, cordas(notas('D3 A3 D4 F#4'), 1.8, .55, .4, 1.2, 2000), .8); F.poe(.95 * SR, luz(notas('F#5 A5'), 1.5, .12, .3), .7, .2); F.poe(.2 * SR, harpa(62, 2., .5), .5, -.2); F.poe(.95 * SR, harpa(66, 2., .5), .5, -.1)
    salvar('espreita_passou', espaco(F.b, .4, cauda=1.2), pico=-7)
    varia('pousa', 3, lambda k: junta(.2, (0, casca(820 + 210 * k, .07, .5, .6)), (.022, casca(1150 + 160 * k, .05, .3, .6)), (0, grave(200, 105, .10, 34, .4))), pico=-12)
    F = Faixa(int(3. * SR), False); F.poe(0, sopro_f(1.3, ((0, 300), (.9, 2200), (1, 1500)), ((0, 0), (.8, .5), (1, 0)), 1.1), .7); F.poe(0, vidro(notas('D4 A4'), 2.7, .6, .9, 1.4), .6)  # lume nasce: um fio de luz que toma corpo
    for t, m in ((.25, 'D5'), (.60, 'A5'), (.85, 'G5'), (1.1, 'D6')): F.poe(t * SR, luz([nota(m)], 1.6, v=.5), .7, .15); F.poe(t * SR, celesta(nota(m), 1.4, .5), .35, -.2)
    F.poe(1.05 * SR, cordas(notas('D4 A4 D5'), 1.8, .5, .3, 1.3, 2800), .7); salvar('lume_nasce', espaco(F.b, .4, cauda=1.2), pico=-5)
    # o lume da terra: o chefe cai e devolve a luz. O motivo inteiro, sem pressa; no Dó o acorde se inclina (Dó maior) e no Ré' tudo se abre
    F = Faixa(int(5. * SR), False); s = SR; tt = (.15, .85, 1.12, 1.6, 2.15)
    F.poe(0, cordas(notas('D3 A3 D4 F#4'), 1.75, .55, .5, .5, 2600, 5, 11), 1.); F.poe(1.55 * s, cordas(notas('C3 G3 C4 E4 G4'), .85, .7, .15, .35, 3000, 5, 11), 1.); F.poe(2.1 * s, cordas(notas('D3 A3 D4 F#4 A4 D5'), 2.9, .95, .12, 2., 4200, 6, 13), 1.25); F.poe(2.12 * s, coro(notas('D4 F#4 A4 D5'), 2.8, .9, 'a', .25, 1.9, 7), .75); F.poe(2.12 * s, trompas(notas('D3 A3'), 2.6, .6, .15, 1.8), .5); F.poe(2.12 * s, grave(100, 36.7, 1.8, 2., .9, 8), .8)
    for t, m, d in zip(tt, ('D5', 'A5', 'G5', 'C6', 'D6'), (.7, .27, .48, .55, 2.2)): m = nota(m); F.poe(t * s, cordas([m, m - 12], d + .3, .85, .07, .3 if d < 1 else 1.6, 4000, 6, 14), .85); F.poe(t * s, luz([m], 1.8, v=.5), .5, .2); F.poe(t * s, sino(m, 2.6, .6), .28, -.3); F.poe(t * s, harpa(m - 12, 2.4, .7), .45, .3)
    for k, m in enumerate(leque('D', 50, 11)): F.poe((2.1 + .045 * k) * s, harpa(m, 2.4, .6), .4, -.6 + .11 * k)
    F.poe(2.3 * s, subindo(notas('D5 F#5 A5 D6 E6 F#6 A6 D7'), 2.7, 1.9, 60, .3, .5), .6); salvar('lume_da_terra', espaco(F.b, .5, (('high', 30),), ir=ir_mata(3.6, 2., 3., 1.3, .5, 38), cauda=1.6), pico=-2, q=4)
def _flor(nome, abre, canto_, acorde, extra, ir, pico=-1.2, d=6.):
    """As quatro flores-lampião: a mesma cena da flor da mata (raiz que acorda, pétalas, motivo, clarão), cada uma na voz da sua terra."""
    F = Faixa(int(d * SR), False); s = SR; abre(F, s); tc = 1.5
    F.poe(0, grave(36, 73, 1.6, .8, .8, 1.5) * curva(int(1.6 * s), ((0, 0), (.8, 1), (1, 0))), .8)
    for k, (n, t) in enumerate(zip(notas('D4 A4 G4 C5 D5'), (.35, .70, .95, 1.2, 1.5))): canto_(F, s, k, n, t); F.poe(t * s, luz([n, n + 12], 2., .0, .5), .45, -.4 + .2 * k)
    F.poe(tc * s, grave(110, 36.7, 2.2, 1.6, 1.2, 8), .85); F.poe(1.42 * s, cordas(notas(acorde), d - 1.8, .9, .12, d - 2.8, 4400, 5, 12), 1.15); extra(F, s, tc); salvar(nome, espaco(satura(F.b * .55, 1.1), .4, (('high', 28),), ir=ir, cauda=1.5), pico=pico, q=4)
def s_flores_terras():
    def b1(F, s): F.poe(0, espuma(1.5, ((0, 300), (.8, 1900), (1, 900)), ((0, 0), (.8, .8), (1, .2)), 1.1), .8); F.poe(.1 * s, gotejo(1.8, 44, 180, 900, 1.6, 1.2, .8), .6, -.3); F.poe(.3 * s, gotejo(1.6, 30, 260, 1300, 1.4, 1.2, .8), .5, .5)
    def b2(F, s, k, n, t): F.poe(t * s, clarinete([(0, (.35, .25, .25, .3, 1.9)[k], n, .9)], 2.2), .5, -.2 + .1 * k); F.poe(t * s, harpa(n, 2.4, .7), .5, .3 - .15 * k)
    def b3(F, s, c):
        F.poe(1.45 * s, coro(notas('D4 F#4 A4 D5'), 4., .95, 'u', .3, 2.8, 8), .75); F.poe(c * s, alfaia(1.), .8); F.poe(c * s, splash(1.4, .8, .8), .28, .1)
        for k, n in enumerate(notas('D5 F#5 A5 D6 E6 A6 F#6 D6')): F.poe((1.65 + k * .17) * s, luz([n], 1.4, v=.4, brilho=.5), .3, np.sin(k * 2.1) * .8); F.poe((1.7 + k * .17) * s, bolha(hz(n) / 2, .10, .3), .10, -np.sin(k * 2.1) * .8)
        for k, (tp, st) in enumerate(((3, -4), (0, 0), (3, -7), (1, -3), (0, -3))): F.poe((2.5 + k * .42) * s, coaxo(tp, st), .16, (-1) ** k * .8)  # o brejo responde
    _flor('ninfeia_acende', b1, b2, 'D2 D3 A3 D4 F#4 A4 D5 F#5', b3, ir_brejo())
    def c1(F, s):
        F.poe(0, sopro_f(1.5, ((0, 260), (1, 3600)), ((0, 0), (.9, .7), (1, 0)), 1.), .8)
        for k in range(9): F.poe((.1 + k * .15) * s, mais(folha(.32, .6) * .9, casca(320 + 45 * k, .25, .16, .3)), .6, -.8 + .2 * k)
    def c2(F, s, k, n, t): F.poe(t * s, viola(n, 2.4, .9), .5, -.3); F.poe((t + .004) * s, viola(n + (4 if n % 12 in (2, 7, 0) else 3), 2.4, .75), .42, .2); F.poe(t * s, flauta([(0, (.34, .24, .24, .3, 1.7)[k], n + 12, .8)], 2.), .28, .1)
    def c3(F, s, c):
        F.poe(c * s, rasgado(leque('D', 38, 7), 2.6, 1.), 1.); F.poe((c + .3) * s, rasgado(leque('D', 50, 6), 2., .75, False), .6, .3); F.poe(1.5 * s, metais(notas('D3 A3 D4 F#4 A4'), 3.4, .8, .05, 2.6, 3, .9), .6); F.poe(1.46 * s, coro(notas('D4 F#4 A4 D5 A5'), 3.6, .9, 'a', .15, 2.6, 6), .45); F.poe(c * s, zabumba(1.), .9)
        for k in range(14): F.poe((c + .28 * k * .5) * s, pandeiro('p', .8 * .9 ** k), .5, .4)
        for k, n in enumerate(notas('D5 F#5 A5 D6 E6 A6 F#6 D6 A6 D7')): F.poe((1.6 + k * .11) * s, luz([n], 1.3, v=.4, brilho=.7), .3, np.sin(k * 2.1) * .8)
        for t, tp, pn in ((3., 2, -.7), (3.7, 0, .7)): F.poe(t * s, passarinho(tp), .05, pn)
    _flor('girassol_acende', c1, c2, 'D2 D3 A3 D4 F#4 A4 D5 F#5 A5', c3, ir_mata(2.6, 1.3, 2., 1., .4, 36))
    def g1(F, s):
        F.poe(0, estala(.8, 520, 1.4), .4, -.4); F.poe(.2 * s, estilhaco(1.4, 40, 1300, 4200, 2., 1.2, .22, .35), .7, .3)
        for k in range(6): F.poe((.15 + k * .2) * s, junta(.4, (0, casca(1400 + 160 * k, .08, .5, .8)), (0, _pingo(900 + 170 * k, .4, .3))), .5, -.8 + .32 * k)
    def g2(F, s, k, n, t): F.poe(t * s, taca(n + 12, 3.2, .9), .5, -.3 + .15 * k); F.poe(t * s, vidro([n, n + 12], 2.4, .8, .1, 1.6), .6)
    def g3(F, s, c):
        F.poe(1.46 * s, vidro(notas('D4 A4 D5 F#5 A5 D6'), 4.2, .95, .1, 3.2), 1.1); F.poe(1.5 * s, coro(notas('D4 A4 D5 F#5'), 4., .8, 'u', .4, 2.8, 7), .5); F.poe(c * s, sino(62, 4.5, 1.), .55); F.poe(c * s, timpano(38, 1.), .7)
        for k, n in enumerate(notas('D6 A5 F#6 D6 A6 E6 F#6 D7 A6 F#6 D6 A5')): F.poe((1.6 + k * .15) * s, taca(n, 2., .5 * .95 ** k), .35, np.sin(k * 1.9) * .85)
    _flor('cristal_acende', g1, g2, 'D2 D3 A3 D4 F#4 A4', g3, ir_gruta())
    def l1(F, s): F.poe(0, sopro_f(1.6, ((0, 180), (.7, 1500), (1, 2600)), ((0, 0), (.85, .8), (1, 0)), .8), .9); [F.poe((.12 + k * .26) * s, mais(folha(.45, .25), sopro_f(.4, ((0, 400), (.5, 1200), (1, 500)), ((0, 0), (.4, .5), (1, 0)), 1.)), .55, -.7 + .35 * k) for k in range(5)]
    def l2(F, s, k, n, t): F.poe(t * s, sino(n, 3.4, .75), .42, -.3 + .15 * k); F.poe(t * s, harpa(n, 2.6, .75), .5, .3 - .15 * k); F.poe(t * s, celesta(n + 12, 1.6, .5), .3, .2)
    def l3(F, s, c):
        F.poe(1.44 * s, coro(notas('D3 A3 D4 F#4 A4 D5 F#5'), 4.2, .95, 'a', .3, 3., 7), .75); F.poe(1.5 * s, trompas(notas('D3 A3 F#4'), 3.6, .75, .1, 2.8), .5); F.poe(c * s, sino(50, 4.5, .9), .5); F.poe(c * s, timpano(38, 1.), .7)
        for k, n in enumerate(leque('D', 50, 12)): F.poe((c + .05 * k) * s, harpa(n, 2.6, .6), .45, -.6 + .1 * k)
        for k, n in enumerate(notas('D6 F#6 A6 D7 A6 F#6 E6 D6')): F.poe((2.3 + k * .2) * s, celesta(n, 1.8, .5 * .93 ** k), .35, np.sin(k * 2.3) * .8)
    _flor('flor_da_lua_acende', l1, l2, 'D2 D3 A3 D4 F#4 A4 D5 F#5 A5', l3, ir_copa())
    # A flor-mãe: a mata, o brejo, o campo, a gruta e a copa num acorde só. Duas ondas: a flor cede, e a Árvore inteira acende.
    F = Faixa(int(8.6 * SR), False); s = SR; c1_, c2_ = 1.9, 3.7
    F.poe(0, grave(28, 73, 2., .5, 1., 1.2) * curva(int(2. * s), ((0, 0), (.9, 1), (1, 0))), 1.); F.poe(0, sopro_f(1.95, ((0, 140), (1, 4200)), ((0, 0), (.95, 1), (1, 0)), 1.), 1.); F.poe(0, tremolo(notas('D3 A3 D4 A4'), 2., .9, 1.7, .2, 3000), .8)
    for k in range(8): F.poe((.15 + k * .21) * s, mais(folha(.4, .4) * .9, casca(180 + 45 * k, .4, .25, .3)), .7, -.8 + .23 * k); F.poe((.2 + k * .2) * s, timpano(38, .25 + .09 * k), .5)
    for k, (n, t) in enumerate(zip(notas('D4 A4 G4 C5 D5'), (.55, .95, 1.2, 1.55, c1_))): F.poe(t * s, viola(n, 2.6, .9), .45, -.3); F.poe(t * s, sino(n, 3.6, .8), .32, .2); F.poe(t * s, clarinete([(0, (.4, .25, .3, .3, 1.6)[k], n, .9)], 2.), .3, -.1); F.poe(t * s, taca(n + 12, 3., .8), .28, .3)
    for c, ac, w, d in ((c1_, 'G2 D3 G3 B3 D4 G4 B4', .85, 2.1), (c2_, 'D2 A2 D3 A3 D4 F#4 A4 D5 F#5 A5', 1., 4.7)):
        F.poe(c * s, grave(120, 36.7, 3., 1.2, 1.4, 7), 1. * w); F.poe(c * s, alfaia(1.), 1.); F.poe(c * s, timpano(38, 1.), .8); r = d - .5 if c > 2 else .7; F.poe((c - .06) * s, cordas(notas(ac), d, w, .1, r, 5000, 5, 13), 1.5); F.poe((c - .03) * s, coro(notas(ac)[3:], d, w, 'a', .12, r, 7), .8); F.poe(c * s, metais(notas(ac)[1:6], d * .85, .85 * w, .05, r * .8, 3, 1.), .75); F.poe(c * s, sino(62 if c > 2 else 67, 4.6, 1.), .4)
    F.poe(c2_ * s, rasgado(leque('D', 38, 7), 3., 1.), .6)
    for t_, d_, n_, v in mel('D5:.42 A5:.2 G5:.3 C6:.3 D6:2.', c2_ + .25, 1.): F.poe(t_ * s, cordas([n_, n_ + 12], d_ + .6, .95, .05, .5, 5200, 6, 14), .7); F.poe(t_ * s, sino(n_, 3., .8), .3, .3)
    F.poe(c2_ * s, subindo(notas('D5 F#5 A5 D6 E6 F#6 A6 D7'), 4.6, 3.4, 120, .4, .6), .55)
    x = espaco(satura(F.b * .5, 1.15), .42, (('high', 26),), ir=ir_mata(4.6, 2.6, 3.8, 1.5, .8, 37), cauda=1.9); salvar('flor_mae_abre', limitar(x / np.abs(x).max() * 1.6, -1.), pico=-.8, q=5)

FAZ = {k: f for k, f in list(globals().items()) if callable(f) and (k in ('amb_brejo_ar', 'amb_brejo_coro', 'amb_brejo_insetos', 'amb_brejo_bolhas', 'amb_campo_vento', 'amb_campo_cigarras', 'amb_campo_passaros', 'amb_campo_zumbido', 'amb_gruta_ar', 'amb_gruta_gotas', 'amb_gruta_estalos', 'amb_copa_vento', 'amb_copa_folhas', 'amb_copa_trovao'))}
FAZ.update(pontos_terras=s_pontos_terras, lacos_terras=s_lacos_terras, bichos_terras=s_bichos_terras, mortes_terras=s_mortes_terras, agua=s_agua, sapo=s_sapo, teiu=s_teiu, aranha=s_aranha, mariposa=s_mariposa, ceu=s_ceu, luzes=s_luzes, momentos=s_momentos, flores_terras=s_flores_terras)
