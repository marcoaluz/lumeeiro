"""Gera TODO o áudio de Lumeeiro por síntese (nenhuma amostra gravada, nenhuma melodia existente).

Uso:   python3 ferramentas/gerar_audio.py                 (tudo; uns 20 minutos)
       python3 ferramentas/gerar_audio.py voo tiros       (só estes grupos)
       python3 ferramentas/gerar_audio.py voo_brejo sapo  (as terras: audio_terras*.py; o Cerne e o Breu: audio_cerne.py)
       python3 ferramentas/gerar_audio.py --lista
Precisa de numpy, scipy e ffmpeg com libvorbis; numba é opcional e deixa umas 50 vezes mais rápido.

IDEIA MUSICAL
O centro é sempre RÉ, para trocar de tema a qualquer instante. Um motivo de cinco notas atravessa tudo: Ré Lá Sol Dó Ré', de
propósito SEM a terça: à noite a harmonia o pinta com Fá natural (dórico), no amanhecer com Fá sustenido (mixolídio, a
luz da viola caipira em cebolão em Ré). Os chefes tocam o motivo de trás para a frente. E o canto do Urutau é o mesmo motivo derretido:
as mesmas notas postas em ordem descendente (Ré Dó Lá Sol Ré), dentro da faixa medida na ave de verdade.
"""
import os, subprocess, sys, tempfile, zlib
import numpy as np
from scipy import fft as sfft
from scipy.io import wavfile
from scipy.signal import butter, lfilter, sosfilt
try:
    from numba import njit
except ImportError:
    def njit(*a, **k): return a[0] if a and callable(a[0]) else (lambda f: f)

SR = 44100
OUT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'assets', 'audio'))
rng = np.random.default_rng(1)

# ------------------------------------------------------------------ utilidades
def semente(nome):
    global rng; rng = np.random.default_rng(zlib.crc32(nome.encode())); _cache.clear()
def T(d): return np.arange(int(round(d * SR))) / SR
def hz(m): return 440.0 * 2 ** ((np.asarray(m, float) - 69) / 12)
def db(x): return 10 ** (x / 20)
_N = {'C': 0, 'D': 2, 'E': 4, 'F': 5, 'G': 7, 'A': 9, 'B': 11}
def nota(s):
    m = _N[s[0]]; i = 1
    while s[i] in '#b': m += 1 if s[i] == '#' else -1; i += 1
    return m + 12 * (int(s[i:]) + 1)
def notas(s): return [nota(x) for x in s.split()]
def mel(txt, t0=0.0, v=.8):
    """'D5:1.5 A5:.5 -:1 | ...' -> [(tempo, duração, midi, força)]; '!' no fim acentua."""
    r = []; t = t0
    for w in txt.replace('|', ' ').split():
        n, d = w.split(':'); ac = d.endswith('!'); d = float(d.rstrip('!'))
        if n != '-': r.append((t, d, nota(n), min(1., v * (1.2 if ac else 1.))))
        t += d
    return r
def filt(x, fc, tipo='low', o=2): return sosfilt(butter(o, fc, tipo, fs=SR, output='sos'), x, axis=-1)
def banda(x, a, b, o=2): return sosfilt(butter(o, [a, b], 'band', fs=SR, output='sos'), x, axis=-1)
def branco(n): return rng.standard_normal(int(n))
def rampa(n, a, r, pot=1.0):
    e = np.ones(n); a = max(1, min(int(a * SR), n // 2)); r = max(1, min(int(r * SR), n - a))
    e[:a] = np.sin(np.linspace(0, np.pi / 2, a)) ** 2; e[n - r:] *= np.cos(np.linspace(0, np.pi / 2, r)) ** (2 * pot); return e
def deriva(n, ritmo, prof):
    """Passeio aleatório suave (respiração humana): 'ritmo' valores por segundo."""
    k = max(2, int(n / SR * ritmo) + 3); return np.interp(np.linspace(0, k - 1, n), np.arange(k), rng.standard_normal(k)) * prof
def deriva_circ(n, k, prof):
    """O mesmo, mas periódico em n: soma de poucas senoides de ciclos inteiros."""
    t = np.arange(n) / n * 2 * np.pi; y = np.zeros(n)
    for i in range(1, k + 1): y += rng.standard_normal() * np.sin(i * t + rng.uniform(0, 6.28)) / i ** .5
    return y / (y.std() + 1e-9) * prof
def curva(n, pontos):
    """pontos [(fração, valor)] com interpolação suave."""
    x = np.array([p[0] for p in pontos]) * (n - 1); y = np.array([p[1] for p in pontos], float)
    q = np.arange(n); i = np.clip(np.searchsorted(x, q, 'right') - 1, 0, len(x) - 2)
    u = np.clip((q - x[i]) / np.maximum(1e-9, x[i + 1] - x[i]), 0, 1); u = u * u * (3 - 2 * u); return y[i] + (y[i + 1] - y[i]) * u
def ruido_circ(n, forma):
    """Ruído periódico em n (emenda perfeita) com o espectro forma(f)."""
    f = sfft.rfftfreq(n, 1 / SR); X = (rng.standard_normal(len(f)) + 1j * rng.standard_normal(len(f))) * forma(f)
    X[0] = 0; x = sfft.irfft(X, n); return x / (x.std() + 1e-12)
def sino_f(f, c, larg): return np.exp(-(np.log2(np.maximum(f, 1) / c) / larg) ** 2)
def est(x, pan=0.0, g=1.0):
    a = (pan + 1) * np.pi / 4; return np.stack([x * np.cos(a), x * np.sin(a)]) * g * 1.4142
def junta(d, *partes):
    """Soma partes (tempo, sinal) mono ou estéreo num sinal de d segundos."""
    e = any(np.ndim(s) == 2 for _, s in partes); n = int(d * SR); y = np.zeros((2, n)) if e else np.zeros(n)
    for t, s in partes:
        if e and np.ndim(s) == 1: s = np.stack([s, s])
        i = int(t * SR); k = min(s.shape[-1], n - i)
        if k > 0: y[..., i:i + k] += s[..., :k]
    return y

# ------------------------------------------------------------------ núcleos rápidos
@njit(cache=True)
def _ks(exc, n, D, c, g, s):
    """Karplus-Strong: atraso inteiro D + passa-tudo de Thiran (afinação fina) + perda de dois pontos."""
    L = np.zeros(D + 1); y = np.zeros(n); p = 0; x1 = 0.; y1 = 0.; u1 = 0.
    for i in range(n):
        u = L[p]; w = g * ((1 - s) * u + s * u1); u1 = u
        a = c * w + x1 - c * y1; x1 = w; y1 = a
        o = a + (exc[i] if i < len(exc) else 0.); L[p] = o; y[i] = o; p += 1
        if p >= D: p = 0
    return y
@njit(cache=True)
def _serra(f, fase):
    """Dente de serra com polyBLEP (sem serrilhado audível)."""
    y = np.empty(len(f)); p = fase
    for i in range(len(f)):
        d = f[i] / 44100.; v = 2 * p - 1
        if p < d: t = p / d; v -= t + t - t * t - 1
        elif p > 1 - d: t = (p - 1) / d; v -= t * t + t + t + 1
        y[i] = v; p += d
        if p >= 1: p -= 1
    return y
@njit(cache=True)
def _svf(x, fc, q, modo):
    """Filtro de estado variável com corte por amostra. modo 0 grave, 1 banda, 2 agudo."""
    y = np.empty(len(x)); a = 0.; b = 0.; k = 1 / q
    for i in range(len(x)):
        g = np.tan(np.pi * min(fc[i], 19000.) / 44100.); h = 1 / (1 + g * (g + k))
        v3 = x[i] - b; v1 = h * (a + g * v3); v2 = b + g * v1; a = 2 * v1 - a; b = 2 * v2 - b
        y[i] = v2 if modo == 0 else (k * v1 if modo == 1 else x[i] - k * v1 - v2)
    return y
@njit(cache=True)
def _ganho_lim(p, teto, solta):
    g = np.empty(len(p)); a = 1.
    for i in range(len(p)):
        alvo = teto / p[i] if p[i] > teto else 1.
        a = alvo if alvo < a else a + (alvo - a) * solta
        g[i] = a
    return g
def svf(x, fc, q=.75, modo=0): return _svf(np.asarray(x, float), np.broadcast_to(np.asarray(fc, float), (len(x),)).copy(), q, modo)

# ------------------------------------------------------------------ medida e acabamento
def lufs(x):
    """ITU-R BS.1770 integrado (com portões), para mono ou estéreo."""
    x = np.atleast_2d(x)
    def bq(f0, G, Q, alto):
        w = 2 * np.pi * f0 / SR; al = np.sin(w) / (2 * Q); c = np.cos(w); A = 10 ** (G / 40)
        if alto: b = [(1 + c) / 2, -(1 + c), (1 + c) / 2]; a = [1 + al, -2 * c, 1 - al]
        else:
            r = 2 * np.sqrt(A) * al; b = [A * ((A + 1) + (A - 1) * c + r), -2 * A * ((A - 1) + (A + 1) * c), A * ((A + 1) + (A - 1) * c - r)]
            a = [(A + 1) - (A - 1) * c + r, 2 * ((A - 1) - (A + 1) * c), (A + 1) - (A - 1) * c - r]
        return np.array(b) / a[0], np.array(a) / a[0]
    b, a = bq(1681.97, 3.99984, .70718, False); y = lfilter(b, a, x, axis=-1); b, a = bq(38.135, 0, .50033, True); y = lfilter(b, a, y, axis=-1)
    if x.shape[0] == 1: y = np.concatenate([y, y])  # mono toca nos dois lados
    n = int(.4 * SR); h = n // 4; e = (y ** 2).sum(0)
    if len(e) < n: e = np.concatenate([e, np.zeros(n - len(e))])
    c = np.concatenate([[0], np.cumsum(e)]); i = np.arange(0, len(e) - n + 1, h); z = (c[i + n] - c[i]) / n + 1e-15; L = -.691 + 10 * np.log10(z)
    z1 = z[L > -70]
    if len(z1) == 0: return -99.
    r = -.691 + 10 * np.log10(z1.mean()) - 10; return -.691 + 10 * np.log10(z[(L > -70) & (L > r)].mean())
def limitar(x, teto=-1.5, circ=False, solta=.09):
    x = np.atleast_2d(x); t = db(teto); p = np.abs(x).max(0)
    if p.max() <= t: return x
    k = int(.004 * SR); n = len(p)
    w = np.concatenate([p, p, p]) if circ else np.concatenate([p, np.zeros(k)])
    from scipy.ndimage import maximum_filter1d
    g = _ganho_lim(maximum_filter1d(w, 2 * k + 1), t, 1 / (solta * SR))
    g = np.convolve(g, np.ones(k) / k, 'same'); g = np.minimum(g, 1); return x * (g[n:2 * n] if circ else g[:n])
def satura(x, g): return np.tanh(x * g) / np.tanh(g)
FFMPEG = os.environ.get('FFMPEG', 'ffmpeg')
def salvar(nome, x, pico=None, q=3.0, alvo=None, circ=False, teto=-1.5):
    """pico em dBFS (efeitos) ou alvo em LUFS (trilha e ambiente). Ogg Vorbis 44,1 kHz."""
    x = np.atleast_2d(np.asarray(x, float))
    if alvo is not None: x = limitar(x * db(alvo - lufs(x)), teto, circ)
    if pico is not None: x = x / (np.abs(x).max() + 1e-12) * db(pico)
    os.makedirs(OUT, exist_ok=True)
    with tempfile.TemporaryDirectory() as pasta:  # uma pasta, e não um arquivo aberto: no Windows ninguém mais abre um arquivo temporário aberto
        tmp = os.path.join(pasta, 'a.wav'); wavfile.write(tmp, SR, x.T.astype(np.float32))
        subprocess.run([FFMPEG, '-y', '-loglevel', 'error', '-i', tmp, '-map_metadata', '-1', '-fflags', '+bitexact', '-flags:a', '+bitexact', '-c:a', 'libvorbis', '-q:a', str(q), f'{OUT}/{nome}.ogg'], check=True)
    print(f'{nome:22s} {x.shape[1] / SR:6.2f} s  {"estéreo" if len(x) > 1 else "mono   "}  {lufs(x):6.1f} LUFS  pico {20 * np.log10(np.abs(x).max() + 1e-9):5.1f}  {os.path.getsize(f"{OUT}/{nome}.ogg") / 1024:6.0f} KB', flush=True)

# ------------------------------------------------------------------ espaço: a mata grande
_irs = {}
def ir_mata(dur=2.6, graves=1.5, medios=2.3, agudos=.7, eco=0.0, s=5):
    """Resposta de mata: primeiras reflexões nos troncos (esparsas), depois cauda difusa que perde agudo depressa."""
    k = (dur, graves, medios, agudos, eco, s)
    if k in _irs: return _irs[k]
    r = np.random.default_rng(s); n = int(dur * SR); t = np.arange(n) / SR; h = np.zeros((2, n))
    for c in range(2):
        b = r.standard_normal(n)
        faixas = ((60, 350, graves, .8), (350, 1200, medios, 1.), (1200, 3800, medios * .62, .55), (3800, 9000, agudos * .6, .22))
        for a, z, rt, g in faixas: h[c] += banda(b, a, z) * 10 ** (-3 * t / rt) * g
        h[c] *= np.minimum(1, t / .035) ** 1.3  # a mata responde devagar, não como sala
        for i in range(46):
            q = int((.008 + .23 * r.random() ** 1.6) * SR); g = r.uniform(-1, 1) * np.exp(-q / SR * 7) * 1.1
            m = 200; h[c, q:q + m] += g * np.exp(-np.arange(m) / r.uniform(3, 16)) * .5
        if eco:
            for q, g in ((.43, .62), (.97, .4), (1.62, .24)):  # encosta e copa devolvem o som
                i = int((q + r.uniform(-.006, .006)) * SR); m = int(.09 * SR); e = filt(r.standard_normal(m), 1700) * np.hanning(m); h[c, i:i + m] += e * g * eco * 2.4
    h /= np.sqrt((h ** 2).sum(1).mean()); _irs[k] = h; return h
def resp_eq(n, eq):
    """Resposta complexa de uma cadeia de filtros ('low'|'high', fc, ordem) ou (fc, ganho_dB, Q)."""
    w = np.exp(-2j * np.pi * sfft.rfftfreq(n, 1 / SR) / SR); H = np.ones(len(w), complex)
    for e in eq:
        if isinstance(e[0], str):
            for s in butter(e[2] if len(e) > 2 else 2, e[1], e[0], fs=SR, output='sos'): H *= (s[0] + s[1] * w + s[2] * w * w) / (s[3] + s[4] * w + s[5] * w * w)
        else:
            f, G, Q = e; A = 10 ** (G / 40); o = 2 * np.pi * f / SR; al = np.sin(o) / (2 * Q); c = np.cos(o)
            H *= ((1 + al * A) - 2 * c * w + (1 - al * A) * w * w) / ((1 + al / A) - 2 * c * w + (1 - al / A) * w * w)
    return H
def espaco(x, molhado=.25, eq=(), ir=None, circ=False, seco=1.0, corpo=None, cauda=None):
    """Equaliza e reverbera por FFT. circ=True: a cauda dá a volta no laço (emenda perfeita)."""
    x = np.atleast_2d(x); x = np.concatenate([x, x]) if len(x) == 1 else x; ir = ir_mata() if ir is None else ir; n0 = x.shape[1]
    if circ: n = n0
    else: n = sfft.next_fast_len(n0 + ir.shape[1])
    if ir.shape[1] > n: ir = ir[:, :n]
    X = sfft.rfft(x, n); H = resp_eq(n, eq)
    if corpo is not None: H = H * sfft.rfft(corpo, n)
    y = sfft.irfft(X * H * (seco + molhado * sfft.rfft(ir, n)), n)
    if circ: return y
    m = n0 + (ir.shape[1] if cauda is None else int(cauda * SR)); y = y[:, :m] if m <= y.shape[1] else y; k = min(int(.25 * SR), y.shape[1] // 3); y[:, -k:] *= np.cos(np.linspace(0, np.pi / 2, k)) ** 2; return y

class Faixa:
    """Trilho estéreo em amostras; se circular, o que passa do fim volta para o começo."""
    def __init__(s, n, circ=True): s.b = np.zeros((2, n)); s.n = n; s.circ = circ
    def poe(s, i, x, g=1.0, pan=0.0):
        x = est(x, pan) if np.ndim(x) == 1 else x; i = int(round(i)); m = x.shape[1]
        if s.circ:
            i %= s.n; j = 0
            while j < m: k = min(m - j, s.n - i); s.b[:, i:i + k] += g * x[:, j:j + k]; j += k; i = 0
        elif i < s.n: i0 = max(0, -i); k = min(m, s.n - i); s.b[:, i + i0:i + k] += g * x[:, i0:k]
    def fecha(s, molhado=.25, eq=(), **k): return espaco(s.b, molhado, eq, circ=s.circ, **k) if s.circ else espaco(s.b, molhado, eq, **k)[:, :s.n]

# ------------------------------------------------------------------ instrumentos
_cache = {}
def guarda(ch, f, var=3):
    ch = ch + (int(rng.integers(var)),)
    if ch not in _cache: _cache[ch] = f()
    return _cache[ch]
def corda(m, d, t60=2.5, brilho=.6, ponto=.14, abaf=.45, chiado=.25):
    """Uma corda dedilhada. Afinação corrigida pelo atraso dos filtros do laço."""
    P = SR / hz(m); n = int(d * SR); s = abaf; D = int(np.floor(P - s - .4)); de = P - s - D; c = (1 - de) / (1 + de); g = 10 ** (-3 / (hz(m) * t60))
    k = int(P) + 2; e = np.zeros(k * 2); e[0] = 1; e[:k] += branco(k) * chiado * .35
    a = np.exp(-2 * np.pi * (500 + 6500 * brilho) / SR); e = lfilter([1 - a], [1, -a], e); q = max(1, int(P * ponto)); e2 = e.copy(); e2[q:] -= e[:-q] * .9
    y = _ks(e2, n, D, c, min(g, .99995), s); y -= filt(y, 35); f = min(n // 3, int(.07 * SR)); y[-f:] *= np.linspace(1, 0, f) ** 1.5; return y
def viola(m, d, v=.8):
    """Par de cordas da viola de dez: uníssono quase afinado nas agudas, oitava nas graves, a segunda corda um tico depois."""
    m = int(m); v = round(v * 8) / 8; d = round(d, 2)
    def f():
        t60 = np.clip(4.2 * 2 ** (-(m - 50) / 17), .7, 5); b = .22 + .6 * v; n = int(d * SR); a = rng.uniform(.004, .010); i = int(a * SR); y = corda(m - .022, d, t60, b)
        y2 = corda(m + .025, d, t60 * .9, b * .9, .12); y[i:] += .8 * y2[:n - i]
        if m <= 57: y3 = corda(m + 12.02, d, t60 * .7, b, .11); j = int(a * .5 * SR); y[j:] += .55 * y3[:n - j]
        return y / np.abs(y).max() * v
    return guarda(('v', m, d, v), f)
def _corpo_viola():
    t = T(.22); h = np.zeros(len(t)); h[0] = 1
    for f, a, q in ((104, .010, 26), (198, .016, 30), (262, .009, 34), (392, .012, 40), (545, .010, 52), (760, .008, 64), (1180, .007, 90), (2100, .004, 140)): h += a * np.sin(2 * np.pi * f * t) * np.exp(-t * q)
    return h
CORPO_VIOLA = _corpo_viola()
def marimba(m, d=1.6, v=.8):
    v = round(v * 6) / 6
    def f():
        t = T(d); f0 = hz(m); r = 1.15 * 2 ** (-(m - 60) / 15); w = lambda q: 6.9 / q
        x = np.sin(2 * np.pi * f0 * t) * np.exp(-t * w(r)) + .22 * v * np.sin(2 * np.pi * f0 * 3.97 * t + .4) * np.exp(-t * w(r * .28)) + .07 * v * np.sin(2 * np.pi * f0 * 9.7 * t) * np.exp(-t * w(r * .1)) * (f0 * 9.7 < 18000)
        x += .16 * filt(branco(len(t)), 900 + 1500 * v) * np.exp(-t * 170); return x * v * np.minimum(1, t / .0012) * rampa(len(t), .001, .08)
    return guarda(('m', int(m), d, v), f)
def contorno(ns, n, a=.07, r=.14, porta=.045, liga=.55, folga=.02, incha=.25):
    """Linha melódica única: altura contínua (portamento) e fôlego contínuo. ns em segundos."""
    p = np.zeros(n); e = np.zeros(n); q = np.full(n, 9.); ini = 0
    for k, (t, d, m, v) in enumerate(ns):
        i = int(t * SR); j = min(n, int((t + d) * SR)); lig = k > 0 and t - (ns[k - 1][0] + ns[k - 1][1]) < folga; pr = k + 1 < len(ns) and ns[k + 1][0] - (t + d) < folga
        p[ini:j] = m; ini = j; L = j - i
        if L <= 0: continue
        u = np.arange(L) / SR; aa = min(a, d * .4); s = (liga if lig else 0); x = v * (s + (1 - s) * np.minimum(1, u / aa) ** .8) * (1 - incha * .5 + incha * np.sin(np.pi * np.minimum(1, u / d) ** .8))
        rr = min(r, d * .45)
        if not pr: x *= np.clip((d - u) / rr, 0, 1) ** 1.3
        else: x *= 1 - (1 - liga) * .5 * np.clip(1 - (d - u) / .05, 0, 1)
        e[i:j] = x; q[i:j] = u
    p[ini:] = ns[-1][2]; al = 1 - np.exp(-1 / (porta * SR)); z = lfilter([al], [1, al - 1], p - p[0]) + p[0]; be = 1 - np.exp(-1 / (.009 * SR)); return z, lfilter([be], [1, be - 1], e), q
def flauta(ns, d, v=1.0, vib=16, sopro=.12):
    """Flauta de madeira: quase senoide, sopro em volta da nota, ataque com chiado, vibrato de diafragma que nasce depois."""
    n = int(d * SR); p, e, q = contorno(ns, n, .055, .13, .03); V = np.clip((q - .35) / .7, 0, 1) * (q < 8); w = np.sin(2 * np.pi * np.cumsum(5 + deriva(n, 2, .25)) / SR)
    f = hz(p + (V * w * vib + deriva(n, 5, 3)) / 100); ph = 2 * np.pi * np.cumsum(f) / SR; am = e * (1 + .16 * V * w); br = e ** 1.4
    x = am * np.sin(ph) + .30 * am * br * np.sin(2 * ph + .3) + .17 * am * br * np.sin(3 * ph + 1) + .05 * br * am * np.sin(4 * ph) + .02 * am * br * np.sin(5 * ph)
    at = np.exp(-q * 26) * (q < 8); s = filt(branco(n), 110) * 9; x += sopro * e * (s * np.sin(ph) * .7 + .4 * filt(branco(n), 90) * 9 * np.sin(2 * ph)) * (1 + 3 * at)
    x += (.035 + .10 * at) * e * banda(branco(n), 1800, 7000); return x * v
def arco(f, e, brilho, asp=.05, fase=None):
    """Corda friccionada: serra com tremor de período e ruído de arco preso ao ciclo; o brilho segue a pressão do arco."""
    n = len(f); x = _serra(f, rng.random() if fase is None else fase); nz = filt(branco(n), 5500); x = x + asp * nz * (1.2 + x) * 1.2
    return svf(x, 350 + brilho * (.35 + .65 * e / (e.max() + 1e-9)), .7) * e
def rabeca(ns, d, v=1.0, vib=20, solta=None):
    """Rabeca: som áspero e anasalado, pouco vibrato, portamento, e a corda solta vizinha zunindo junto."""
    n = int(d * SR); p, e, q = contorno(ns, n, .075, .16, .045, .6); V = np.clip((q - .3) / .5, 0, 1) * (q < 8); w = np.sin(2 * np.pi * np.cumsum(5.6 + deriva(n, 2, .4)) / SR)
    f = hz(p + (V * w * vib + deriva(n, 9, 5)) / 100); x = arco(f, e, 5200, .10)
    if solta is not None: x += .2 * arco(hz(solta + deriva(n, 3, .03)), e, 2600, .1)
    for fc, g, Q in ((285, .5, 4), (460, .7, 5), (820, .5, 4), (1350, .55, 4), (2700, .8, 2.6)): b, a = _bp(fc, Q); x = x * .97 + g * lfilter(b, a, x)
    return filt(x, 170, 'high') * v * .5
def _bp(f, Q): w = 2 * np.pi * f / SR; al = np.sin(w) / (2 * Q); return np.array([al, 0, -al]) / (1 + al), np.array([1, -2 * np.cos(w) / (1 + al), (1 - al) / (1 + al)])
def cordas(ms, d, v=.7, a=.5, r=.6, brilho=2600, vozes=4, vib=9, abre=1.0, forma=None):
    """Naipe de cordas em estéreo. Cada nota: várias vozes, cada uma com vibrato e deriva próprios."""
    n = int(d * SR); e = rampa(n, a, r) if forma is None else forma(n); y = np.zeros((2, n)); t = np.arange(n) / SR
    for m in ms:
        for k in range(vozes):
            pan = (rng.uniform(-1, 1) * .5 + (k / max(1, vozes - 1) * 2 - 1) * .5) * abre; c = rng.uniform(-7, 7) + vib * np.sin(2 * np.pi * rng.uniform(4.6, 6.1) * t + rng.uniform(0, 6)) * np.minimum(1, t / .6) + deriva(n, 3, 2.5)
            y += est(_serra(hz(m + c / 100), rng.random()), pan, .42 * 2 ** (-(m - 55) / 40))
    s = np.stack([branco(n), branco(n)]) * .03 * len(ms) ** .5
    fc = 260 + brilho * (.3 + .7 * e) * (.5 + .5 * v); return np.stack([svf(y[c] + s[c], fc, .65) for c in range(2)]) * e * v / (len(ms) * vozes) ** .5
def harmonicos(m, d, v=.5, a=1.5, r=2., gliss=0., vib=5):
    """Cordas em harmônicos: quase senoide com sopro de arco, vidro frio."""
    n = int(d * SR); e = rampa(n, a, r) * (1 + deriva(n, 3, .10)); y = np.zeros((2, n)); t = np.arange(n) / SR
    for k in range(4):
        f = hz(m + gliss * (t / d) ** 2 + rng.uniform(-.07, .07) + (vib * np.sin(2 * np.pi * rng.uniform(4, 6) * t + k) + deriva(n, 4, 4)) / 100); ph = 2 * np.pi * np.cumsum(f) / SR + rng.uniform(0, 6)
        x = np.sin(ph) + .18 * np.sin(2 * ph) + .1 * np.sin(3 * ph) + .3 * filt(branco(n), 60) * 10 * np.sin(ph) * .25; y += est(x, rng.uniform(-.9, .9), .3)
    return (y + .012 * np.stack([banda(branco(n), 3000, 8000) for _ in range(2)])) * e * v
VOGAL = {'a': ((720, 1., 7), (1150, .55, 9), (2600, .22, 12), (3300, .14, 14)), 'o': ((430, 1., 7), (790, .5, 9), (2500, .10, 12), (3200, .07, 14)), 'u': ((330, 1., 6), (680, .22, 9), (2400, .04, 12), (3100, .03, 14))}
def coro(ms, d, v=.7, vg='o', a=.6, r=.8, vozes=6, sopro=.05, vib=22):
    n = int(d * SR); e = rampa(n, a, r); y = np.zeros((2, n)); t = np.arange(n) / SR
    for m in ms:
        for k in range(vozes):
            at = rng.uniform(0, .07); c = rng.uniform(-11, 11) + vib * np.sin(2 * np.pi * rng.uniform(4.8, 5.9) * t + rng.uniform(0, 6)) * np.clip((t - .3) / .8, 0, 1) + deriva(n, 4, 6) - 45 * np.exp(-np.maximum(0, t - at) * 14)
            y += est(_serra(hz(m + c / 100), rng.random()), rng.uniform(-.95, .95), .35)
    y = filt(y, 1300, 'low', 1) + sopro * np.stack([branco(n), branco(n)]) * len(ms) ** .5; z = np.zeros_like(y)
    for f, g, Q in VOGAL[vg]: b, A = _bp(f, Q); z += g * lfilter(b, A, y, axis=-1)
    return z * e * v * 3.4 / (len(ms) * vozes) ** .5
def metais(ms, d, v=.7, a=.05, r=.18, vozes=3, brilho=1.0):
    """Trompas e trombones contidos: o brilho abre com a força, como metal de verdade."""
    n = int(d * SR); t = np.arange(n) / SR; e = rampa(n, a, r) * (.78 + .22 * np.exp(-t * 5) + .10 * np.minimum(1, t / max(.3, d))); y = np.zeros((2, n))
    for m in ms:
        for k in range(vozes):
            c = rng.uniform(-6, 6) - 60 * np.exp(-t * 32) + 7 * np.sin(2 * np.pi * 5.1 * t + k) * np.clip((t - .5) / .6, 0, 1) + deriva(n, 4, 3); y += est(_serra(hz(m + c / 100), rng.random()), rng.uniform(-.55, .55), .5)
    fc = 180 + (500 + 2700 * v * brilho) * e ** 1.6; y = np.stack([svf(svf(y[c], fc, .8), fc * 1.6, .6) for c in range(2)]) * e / (len(ms) * vozes) ** .5
    return np.tanh(y * 1.6 * v) * .75
def baixo(m, d, v=.8, arcado=True):
    """Contrabaixo: arco (longo) ou beliscado."""
    if arcado:
        x = cordas([m], d, v, .12, .25, 700, 3, 5, .25); t = T(d)[:x.shape[1]]; return x * 1.3 + est(np.sin(2 * np.pi * hz(m) * t) * rampa(len(t), .12, .25) * .35 * v)
    def f():
        t60 = 1.5; y = corda(m, d, t60, .12, .3, .5, .5); t = np.arange(len(y)) / SR; return (y / np.abs(y).max() + .5 * np.sin(2 * np.pi * hz(m) * t) * np.exp(-t * 4.5)) * rampa(len(y), .002, .08) * v
    return guarda(('b', int(m), round(d, 2), round(v * 6)), f)

# percussão de mão
def membrana(f0, d, queda=.35, vq=28, modos=((1, 1, 1), (1.59, .5, .6), (2.14, .3, .45), (2.65, .18, .35), (3.16, .1, .3)), t60=.6, pele=.3, fc=1800, v=.8):
    t = T(d); x = np.zeros(len(t)); g = 1 + queda * np.exp(-t * vq)
    for r, a, q in modos: x += a * np.sin(2 * np.pi * np.cumsum(f0 * r * g) / SR) * np.exp(-t * 6.9 / (t60 * q))
    return (x + pele * filt(branco(len(t)), fc) * np.exp(-t * 60) * 1.8) * np.minimum(1, t / .0015) * rampa(len(t), .001, .05) * v
def alfaia(v=.9): v = round(v * 6) / 6; return guarda(('al', v), lambda: membrana(56, .95, .55 * v, 24, t60=.75, pele=.35 * v, fc=700 + 1300 * v, v=v) + .10 * v * np.pad(marimba(76, .1, .8), (0, int(.95 * SR) - int(.1 * SR))))
def atabaque(tp='g', v=.8):
    v = round(v * 6) / 6
    def f():
        if tp == 'g': return membrana(98, .6, .22, 30, t60=.45, pele=.35, fc=1500, v=v)
        if tp == 'm': return membrana(156, .4, .15, 40, t60=.32, pele=.4, fc=2400, v=v)
        t = T(.22); return (banda(branco(len(t)), 700, 4200) * np.exp(-t * 42) * .55 + membrana(312, .22, .1, 40, t60=.16, pele=.2, fc=4000, v=.6)) * v
    return guarda(('at', tp, v), f)
def caxixi(v=.6, longo=False):
    v = round(v * 6) / 6
    def f():
        d = .22 if longo else .12; n = int(d * SR); y = np.zeros(n)
        for k in range(70 if longo else 36):  # sementes
            i = int(min(.97, rng.beta(2.2, 4.5)) * (n - 260)); q = np.arange(240); y[i:i + 240] += rng.uniform(.2, 1) * np.sin(2 * np.pi * rng.uniform(3400, 7400) / SR * q + rng.uniform(0, 6)) * np.exp(-q / rng.uniform(14, 40))
        return filt(y, 9000) * v * .32 * rampa(n, .012, .05)
    return guarda(('cx', v, longo), f, 5)
def madeira(m=79, v=.6): return guarda(('md', m, round(v * 6)), lambda: (lambda t: (np.sin(2 * np.pi * hz(m) * t) * np.exp(-t * 55) + .5 * np.sin(2 * np.pi * hz(m) * 2.41 * t) * np.exp(-t * 80)) * v)(T(.16)))
def berimbau(m, d, v=.7, chia=True):
    x = corda(m, d, 1.6, .5, .08, .4, .4); t = np.arange(len(x)) / SR; x /= np.abs(x).max()
    if chia: x += .25 * np.tanh(x * 7) * np.exp(-t * 22)
    for f, g in ((hz(m), .5), (hz(m) * 2, .4)): b, a = _bp(f, 9); x += g * lfilter(b, a, x)
    return x * v + .3 * np.pad(caxixi(v), (0, max(0, len(x) - int(.12 * SR))))[:len(x)]

# ------------------------------------------------------------------ TRILHA
# 'spb' = amostras por tempo, inteiro: cada laço tem número exato de amostras e as camadas nunca se desencontram.
def acordes(txt): return [notas(c) for c in txt.split('|')]
def hum(ms=7): return rng.normal() * ms * SR / 1000 / 2
def linha(fx, inst, m, spb, t0=0., g=1., pan=0., cauda=.6, **k):
    """Toca uma melodia (tempos) num instrumento de linha contínua, quebrando em frases nas pausas."""
    frase = []; fr = []
    for x in m:
        if frase and x[0] - (frase[-1][0] + frase[-1][1]) > .01: fr.append(frase); frase = []
        frase.append(x)
    if frase: fr.append(frase)
    for F in fr:
        i = F[0][0]; ns = [((t - i) * spb / SR, d * spb / SR, n, v) for t, d, n, v in F]; fx.poe((t0 + i) * spb + hum(12), inst(ns, ns[-1][0] + ns[-1][1] + cauda * .2, **k), g, pan)
def ponteio(fx, ch, t0, spb, padrao, passo, v=.55, pan=0., dur=2.2, acento=(), g=1.):
    """Viola dedilhada: 'padrao' escolhe a corda do acorde em cada passo; None descansa."""
    for k, c in enumerate(padrao):
        if c is None: continue
        w = v * (1.35 if k in acento else 1) * rng.uniform(.86, 1.08); fx.poe((t0 + k * passo) * spb + hum(), viola(ch[c % len(ch)] + 12 * (c // len(ch)), dur, min(1, w)), g, pan + rng.uniform(-.06, .06))
def mistura(*ps): return sum(ps)

M_TITULO = 'D5:1.5 A5:.5 G5:1 C6:1 | D6:3 -:1'  # O MOTIVO
EQ_VIOLA = ((120, -3, .8), (3200, 2.5, .8), ('high', 75)); EQ_FL = ((700, 1.5, .8), ('high', 180), ('low', 9500, 1)); EQ_CORDAS = ((320, -2.5, .8), ('high', 45), (5200, 1.5, .7)); EQ_CORO = ((280, -2, .9), ('high', 110)); EQ_BX = (('high', 30), (90, 1.5, .9), ('low', 2600, 1))

def m_titulo():
    spb = 40000; N = 96 * spb; vi, fl, rb, co, cr, bx, mb = (Faixa(N) for _ in range(7))
    pad = acordes('D3 A3 E4 F4|D3 A3 E4 F4|D3 B3 D4 G4|D3 B3 D4 G4|F3 A3 C4 E4|E3 G3 C4 E4|D3 A3 D4 F4|E3 G3 C4 E4|D3 F3 A3 D4|E3 G3 C4 E4|F3 A3 D4 F4|G3 B3 D4 G4|F3 Bb3 D4 A4|G3 C4 E4 G4|E3 A3 D4 G4|E3 A3 D4 E4|D3 A3 E4 F4 A4|D3 A3 E4 F4 A4|D3 G3 B3 G4|E3 G3 C4 G4|F3 A3 C4 A4|G3 C4 E4 G4|D3 A3 D4 F4|D3 A3 D4 G4')
    bs = notas('D2 D2 D2 D2 F2 C2 D2 A1 Bb1 C2 D2 G1 Bb1 C2 A1 A1 D2 D2 B1 C2 F2 E2 D2 D2')
    arp = acordes('D3 A3 D4 E4 F4 A4|D3 A3 D4 E4 F4 A4|D3 G3 B3 D4 G4 B4|D3 G3 B3 D4 G4 B4|F3 C4 E4 F4 A4 C5|C3 G3 C4 E4 G4 C5|D3 A3 D4 F4 A4 D5|A3 C4 E4 G4 A4 C5|Bb2 F3 Bb3 D4 F4 A4|C3 G3 C4 E4 G4 C5|D3 A3 D4 F4 A4 D5|G3 B3 D4 G4 B4 D5|Bb2 F3 Bb3 D4 F4 A4|C3 G3 C4 E4 G4 C5|A2 E3 A3 D4 E4 G4|A2 E3 A3 D4 E4 G4|D3 A3 D4 E4 F4 A4|D3 A3 D4 E4 F4 A4|B2 G3 B3 D4 G4 B4|C3 G3 C4 E4 G4 C5|F3 C4 F4 A4 C5 F5|E3 G3 C4 E4 G4 C5|D3 A3 D4 F4 A4 D5|D3 A3 D4 G4 A4 D5')
    pads = ([0, 2, 4, 3, 5, 4, 3, 2], [0, 1, 3, 4, 5, 3, 4, 2], [0, 2, 3, 5, 4, 3, 2, 1])
    for b in range(24):
        ponteio(vi, arp[b], b * 4, spb, pads[b % 3 if b < 16 else (b + 1) % 3], .5, .5 if b < 16 else .6, -.18, 2.8, (0, 4))
        if b in (7, 15, 23): ponteio(vi, arp[b], b * 4 + 3, spb, [5, 4, 5, 3], .25, .42, .25, 2.)
        forca = (.30, .30, .34, .34, .4, .4, .36, .34, .46, .5, .52, .5, .56, .58, .5, .46, .7, .7, .68, .74, .66, .56, .44, .34)[b]
        co.poe(b * 4 * spb - .25 * SR, cordas(pad[b], 4 * spb / SR + .8, forca, .7, .9, 2100), 1.)
        if b % 2 == 0 or bs[b] != bs[b - 1] or b > 7: bx.poe(b * 4 * spb, baixo(bs[b], 4 * spb / SR + .2, .45 + forca * .4), 1.)
        if b >= 16: cr.poe(b * 4 * spb - .2 * SR, coro(pad[b][1:4], 4 * spb / SR + .7, forca * .8, 'o' if b < 19 else 'a', .8, .9, 5), 1.)
    linha(fl, flauta, mel(M_TITULO + ' | B5:1.5 D6:.5 C6:1 B5:1 | A5:3 -:1 | A5:1.5 C6:.5 A5:1 G5:1 | E5:2 G5:2 | D5:3 -:1'), spb, 0, 1., .12)
    linha(rb, rabeca, mel('-:2 C5:1 E5:1 | F5:1.5 D5:.5 F5:1 A5:1 | G5:2.5 E5:.5 G5:1 | A5:1.5 F5:.5 A5:1 D6:1 | B5:3 -:1 | D6:1.5 C6:.5 Bb5:1 A5:1 | G5:1.5 A5:.5 G5:1 E5:1 | D5:2 E5:2 | E5:3 -:1', 28, .75), spb, 0, 1., .3, solta=62)
    linha(fl, flauta, mel('-:4 | A5:1 G5:1 -:2 | -:4 | -:1 D6:.5 E6:.5 D6:2 | -:4', 36, .5), spb, 0, .8, -.3)
    linha(fl, flauta, mel(M_TITULO.replace('D6:3 -:1', 'D6:2 C6:1 A5:1') + ' | B5:1.5 G5:.5 B5:1 D6:1 | E6:2 C6:2 | A5:1.5 C6:.5 A5:1 F5:1 | G5:2 E5:2 | D5:3 -:1', 64, .9), spb, 0, 1., .1)
    linha(rb, rabeca, mel('D4:1.5 A4:.5 G4:1 C5:1 | D5:2 C5:1 A4:1 | G4:2 B4:2 | C5:2 E5:2 | F4:2 A4:2 | E4:2 C5:2 | A4:3 -:1', 64, .7), spb, 0, .8, .35, solta=50)
    for t, n, g in ((6, 'D6', .4), (6.5, 'A5', .3), (14, 'B5', .35), (15, 'D6', .3), (30, 'E6', .3), (30.5, 'C6', .3), (31, 'A5', .3), (92, 'D5', .45), (92.75, 'A5', .4), (93.5, 'G5', .4), (94.25, 'C6', .4), (95, 'D6', .45)): mb.poe(t * spb + hum(), marimba(nota(n), 1.8, g * 1.6), .8, rng.uniform(-.5, .5))
    x = vi.fecha(.20, EQ_VIOLA, corpo=CORPO_VIOLA) * .42 + fl.fecha(.42, EQ_FL) * .30 + rb.fecha(.34, EQ_CORDAS) * .46 + co.fecha(.34, EQ_CORDAS) * .95 + cr.fecha(.5, EQ_CORO) * .36 + bx.fecha(.12, EQ_BX) * .55 + mb.fecha(.5) * .32
    salvar('mus_titulo', x, alvo=-19, circ=True)

ARP16 = [0, 2, 3, 1, 4, 3, 2, 5, 3, 2, 4, 3, 1, 3, 4, 2]
def m_voo():
    spb = 30000; N = 128 * spb; vi, fl, rb, co, tp, cr, bx = (Faixa(N) for _ in range(7)); mb, tb, cx = (Faixa(N) for _ in range(3))
    prog = 'Dm Dm G G F C Dm C  Dm Dm G G F C Dm C  Bb Bb Fa Fa Gm C Dm Dm  G As Bb C Dm G Dm Dm'.split()
    P = dict(zip('Dm G F C Bb Fa Gm As'.split(), acordes('D3 A3 D4 F4|D3 G3 B3 D4|F3 A3 C4 E4|E3 G3 C4 E4|D3 F3 Bb3 A4|F3 A3 C4 F4|G3 Bb3 D4 F4|E3 A3 D4 G4')))
    A = dict(zip('Dm G F C Bb Fa Gm As'.split(), acordes('D3 A3 D4 E4 F4 A4|D3 G3 B3 D4 G4 B4|F3 A3 C4 E4 F4 A4|C3 G3 C4 D4 E4 G4|Bb2 F3 A3 Bb3 D4 F4|A2 F3 A3 C4 F4 A4|G2 D3 Bb3 D4 F4 G4|A2 E3 A3 D4 E4 G4')))
    B = dict(zip('Dm G F C Bb Fa Gm As'.split(), notas('D2 D2 F2 C2 Bb1 A1 G1 A1'))); f = [.42] * 4 + [.5, .5, .46, .5] + [.55] * 4 + [.62, .6, .55, .5] + [.5, .55, .55, .6, .62, .66, .6, .5] + [.7, .72, .8, .86, .82, .74, .62, .48]
    for b, c in enumerate(prog):
        ponteio(vi, A[c], b * 4, spb, ARP16 if b % 4 != 3 else ARP16[:12] + [5, 4, 3, 5], .25, .34 + .16 * f[b], -.22, 1.7, (0, 3, 6, 8, 11, 14))
        co.poe(b * 4 * spb - .2 * SR, cordas(P[c], 4 * spb / SR + .7, f[b], .5, .7, 2700), 1.); bx.poe(b * 4 * spb, baixo(B[c], 4 * spb / SR + .15, .3 + f[b] * .6), 1.)
        if b >= 24 or b in (10, 11, 14, 15): cr.poe(b * 4 * spb - .2 * SR, coro(P[c][1:], 4 * spb / SR + .6, f[b] * .8, 'a' if b >= 26 else 'o', .7, .8, 5), 1.)
        mo = [P[c][0] + 12, P[c][1] + 12, P[c][2] + 12, P[c][3] + 12]
        for k in range(16):
            if k in (5, 13) or (k in (2, 10) and b % 2): continue
            w = (.75 if k in (0, 3, 6, 8, 11, 14) else .38) * rng.uniform(.85, 1.1); mb.poe((b * 4 + k * .25) * spb + hum(5), marimba(mo[(0, 2, 1, 3, 2, 1, 2, 0, 3, 2, 1, 3, 2, 0, 3, 1)[k]], 1.2, w), .8, .35 * np.sin(k * 1.7))
            cx.poe((b * 4 + k * .25) * spb + hum(5), caxixi((.7 if k % 4 == 2 else .32) * rng.uniform(.8, 1.1), k % 8 == 6), .7, .4)
        for t, tipo, w in ((0, 'a', .75), (.75, 'm', .4), (1.5, 'a', .55), (2, 'm', .35), (2.75, 'g', .5), (3.5, 'm', .4), (3.75, 'm', .3)): tb.poe((b * 4 + t) * spb + hum(6), alfaia(w) if tipo == 'a' else atabaque(tipo, w), .9, {'a': 0, 'm': -.3, 'g': .2}[tipo])
    tema = 'D4:3 A4:1 | G4:2 C5:2 | D5:4 | -:1 B4:1 D5:1 E5:1 | C5:3 A4:1 | G4:2 E4:2 | A4:4 | -:2 G4:1 C5:1'
    tema2 = 'D5:3 A5:1 | G5:2 C6:2 | D6:3 C6:1 | B5:2 G5:2 | A5:3 C6:1 | G5:2 E5:2 | F5:1 E5:1 D5:2 | -:4'
    for t, d, n, v in mel(tema, 0, .7): tp.poe(t * spb, metais([n, n - 12], d * spb / SR + .12, .42 * v / .7, .14, .3, 2, .6), 1., .15)
    for t, d, n, v in mel(tema, 0, .7) + mel(tema2, 32, .75): co.poe(t * spb - .05 * SR, cordas([n], d * spb / SR + .25, .8, .16, .3, 3600, 7, 13), .85)
    linha(fl, flauta, mel(tema2, 32, .8), spb, 0, 1., .15); linha(fl, flauta, mel('-:4 | -:4 | -:2 A5:.5 B5:.5 D6:1 | E6:1.5 D6:.5 B5:2 | -:4 | -:2.5 G5:.5 A5:.5 C6:.5 | D6:4', 0, .5), spb, 0, .8, -.35)
    linha(rb, rabeca, mel('F5:1.5 D5:.5 F5:2 | A5:3 F5:1 | C5:1.5 F5:.5 A5:2 | G5:1 F5:1 C5:2 | D5:1.5 Bb4:.5 D5:1 F5:1 | E5:2 G5:2 | A5:4 | -:2 A4:1 C5:1', 64, .8), spb, 0, 1., .25, solta=57)
    fim = 'B4:1 D5:1 G5:2 | A5:2 E5:2 | F5:1 A5:1 D6:2 | E6:2 C6:1 G5:1 | A5:3 F5:1 | G5:2 B5:2 | D5:1.5 A5:.5 G5:1 C6:1 | D6:3 -:1'
    for t, d, n, v in mel(fim, 96, .8): co.poe(t * spb - .05 * SR, cordas([n, n - 12], d * spb / SR + .25, .95, .14, .3, 3800, 6, 13), .95); tp.poe(t * spb, metais([n - 12], d * spb / SR + .1, .55, .1, .25, 3, .8), .9, -.15)
    linha(fl, flauta, mel(fim, 96, .8), spb, 0, .7, .15)
    x = vi.fecha(.18, EQ_VIOLA, corpo=CORPO_VIOLA) * .40 + fl.fecha(.4, EQ_FL) * .25 + rb.fecha(.32, EQ_CORDAS) * .46 + co.fecha(.32, EQ_CORDAS) * .92 + cr.fecha(.5, EQ_CORO) * .36 + bx.fecha(.12, EQ_BX) * .52 + tp.fecha(.42, ((400, -2, .8), ('high', 80))) * .42
    y = mb.fecha(.3, ((500, 1, .8),)) * .40 + tb.fecha(.2, (('high', 35),)) * .50 + cx.fecha(.25, (('high', 900),)) * .42; g = db(-18.5 - lufs(x)); h = db(-22.5 - lufs(y)); camadas('voo', {'base': x * g, 'impulso': y * h})

def camadas(tema, d, q=3.0):
    """Salva camadas que somam sem estourar: o MESMO ganho limitador (o da soma) vale para todas."""
    soma = sum(d.values()); p = np.abs(soma).max(); print(f'  {tema}: soma {lufs(soma):.1f} LUFS, pico {20 * np.log10(p):.1f} dBFS')
    for k, x in d.items(): salvar(f'mus_{tema}_{k}', limitar(x, -3, True), q=q)

def m_combate():
    spb = 20000; N = 128 * spb; vi, bx, mb, dr, al, at, cx, md, sp, tp, cr, lg = (Faixa(N) for _ in range(12))
    prog = 'Dm Dm Bb A Dm F Gm A  Dm C Bb C Dm C Bb A  Gm Gm Dm Dm Eb Eb Dm A  Dm C Bb C Dm Gm A Dm'.split()
    R = dict(zip('Dm C Bb A F Gm Eb'.split(), notas('D3 C3 Bb2 A2 F3 G2 Eb3'))); E = {'Dm': (0, 7, 12, 15), 'Gm': (0, 7, 12, 15), 'A': (0, 7, 12, 14), 'C': (0, 7, 12, 16), 'Bb': (0, 7, 12, 16), 'F': (0, 7, 12, 16), 'Eb': (0, 7, 12, 16)}
    AC = (0, 3, 6, 8, 11, 14); pv = [0, 0, 2, 0, 1, 0, 2, 3, 0, 0, 2, 0, 3, 2, 1, 2]
    for b, c in enumerate(prog):
        r = R[c]; g = E[c]; sec = b // 8
        for k in range(16):
            i = (b * 4 + k * .25) * spb; a = k in AC
            vi.poe(i + hum(4), viola(r + g[pv[k]], .8, (.78 if a else .42) * rng.uniform(.9, 1.08)), 1., -.25)
            if k in (0, 3, 6, 8, 11, 14): bx.poe(i + hum(3), baixo(r - 12, .62, (.95 if k in (0, 8) else .7), False), 1.)
            if (k + b) % 2 == 0 or a: mb.poe(i + hum(4), marimba(r + 12 + g[(0, 1, 2, 1, 3, 2, 1, 2)[k % 8]], .9, (.62 if a else .34)), .9, .4)
            # percussão: alfaia no baque, atabaque conversa, caxixi costura
            cx.poe(i + hum(4), caxixi((.75 if k % 4 == 2 else .4 if k % 2 == 0 else .28) * rng.uniform(.85, 1.1), k % 8 == 4), .8, .45)
        bt = ((0, .95), (.75, .55), (1.5, .8), (2.5, .85), (3.25, .5)) if b % 2 == 0 else ((0, .95), (.75, .6), (1.5, .8), (2, .45), (2.75, .85), (3.5, .7))
        for t, v in bt: al.poe((b * 4 + t) * spb + hum(4), alfaia(v), 1., -.05)
        for t, tipo, v in ((.5, 'm', .5), (1, 's', .75), (1.25, 'm', .4), (1.75, 'g', .6), (2.25, 'm', .45), (3, 's', .8), (3.5, 'g', .6), (3.75, 'm', .5)): at.poe((b * 4 + t) * spb + hum(5), atabaque(tipo, v * rng.uniform(.85, 1.1)), .9, {'g': -.35, 'm': -.15, 's': .3}[tipo])
        if b % 8 == 7:
            for k in range(12): at.poe((b * 4 + 1 + k * .25) * spb + hum(4), atabaque('mgs'[(k * 2 + k // 3) % 3], .45 + .045 * k), 1., -.4 + k * .07)
            for k in range(4): al.poe((b * 4 + 3 + k * .25) * spb, alfaia(.6 + .1 * k), 1., 0)
        for t in ((0, .75, 1.5, 2, 2.75, 3.5) if sec % 2 else (1.5, 3.5)): md.poe((b * 4 + t) * spb + hum(4), madeira(83, .5), .6, .55)
        tri = [r + 12 + x for x in (0, 7, 12)] if sec != 2 else [r + 12 + g[1], r + 12 + g[3]]
        if sec in (1, 3):
            for k in range(16): sp.poe((b * 4 + k * .25) * spb + hum(4), cordas([r + 12 + g[(0, 2, 1, 2, 3, 2, 1, 2)[k % 8]] + (12 if sec == 3 else 0)], .16, .95 if k in AC else .55, .008, .07, 4600, 5, 0), 1.)
        else: lg.poe(b * 4 * spb - .1 * SR, cordas(tri + [r + 12 + g[3]], 4 * spb / SR + .3, .8, .2, .35, 3400, 4, 10), .8)
        if sec == 2 or b in (30, 31): cr.poe(b * 4 * spb - .1 * SR, coro([r + 12 + g[1], r + 12 + g[3]], 4 * spb / SR + .3, .8, 'o', .25, .4, 6), .8)
        dr.poe(b * 4 * spb - .1 * SR, cordas([38, 45], 4 * spb / SR + .3, .34, .3, .4, 900, 4, 4), .8)
    h = 'D4:1.5! A4:.5 G4:1 C5:1 | D5:3 -:1 | D5:.5 C5:.5 A4:1 Bb4:1 G4:1 | A4:3 -:1 | D4:1.5! A4:.5 G4:1 C5:1 | D5:1 F5:2 E5:1 | D5:1 C5:1 Bb4:1 G4:1 | A4:4 | F4:2 A4:2 | G4:2 E4:2 | F4:2 D4:2 | E4:2 G4:2 | A4:2 D5:2 | C5:2 G4:2 | Bb4:2 F4:2 | A4:2 C#5:2'
    h3 = 'D4:1.5! A4:.5 G4:1 C5:1 | D5:2 C5:1 G4:1 | D5:1.5 F5:.5 D5:1 C5:1 | E5:3 -:1 | D5:1.5! A5:.5 G5:1 C6:1 | D6:2 Bb5:1 G5:1 | A5:2 C#5:1 E5:1 | D5:2 -:2'
    for t, d, n, v in mel(h, 0, .75) + mel(h3, 96, .85):
        tp.poe(t * spb + hum(4), metais([n - 12, n] if n < 75 else [n - 24, n - 12], d * spb / SR + .04, v, .03, .12, 3, 1.), 1., -.1)
        if t >= 96: lg.poe(t * spb, cordas([n, n + 12] if n < 74 else [n], d * spb / SR + .15, .95, .06, .18, 4400, 6, 14), .8)
    cv = 'Bb4:3 A4:1 | G4:4 | A4:3 G4:1 | F4:4 | G4:3 Bb4:1 | Eb5:2 D5:1 Bb4:1 | A4:4 | C#5:2 E5:2'
    for t, d, n, v in mel(cv, 64, .9): cr.poe(t * spb - .05 * SR, coro([n, n - 12], d * spb / SR + .25, .95, 'a', .12, .3, 7), 1.); lg.poe(t * spb, cordas([n, n + 12], d * spb / SR + .15, .8, .08, .2, 3600, 5, 12), .6)
    base = vi.fecha(.12, EQ_VIOLA + ((180, 1.5, .8),), corpo=CORPO_VIOLA) * .42 + bx.fecha(.06, EQ_BX) * .55 + mb.fecha(.22) * .30 + dr.fecha(.3, EQ_CORDAS) * .9
    per = al.fecha(.14, (('high', 32),)) * .62 + at.fecha(.2, (('high', 60),)) * .46 + cx.fecha(.18, (('high', 1200),)) * .40 + md.fecha(.35) * .16
    cor = sp.fecha(.24, EQ_CORDAS) * .75 + lg.fecha(.3, EQ_CORDAS) * .75 + tp.fecha(.36, ((350, -2, .8), ('high', 70))) * .62 + cr.fecha(.42, EQ_CORO) * .42
    camadas('combate', {'base': base * db(-20.5 - lufs(base)), 'percussao': per * db(-20 - lufs(per)), 'metais': cor * db(-19.5 - lufs(cor))})

def m_chefe():
    spb = 11250; C = 7; N = 32 * C * spb; lo, bb, al, at, cx, tp, cr, sp, bx, dn = (Faixa(N) for _ in range(10))  # tempo = colcheia; compasso 7/8 (2+2+3)
    raiz = notas('D3 D3 D3 Eb3 D3 D3 F3 Eb3 D3 Bb2 C3 Eb3 Ab2 G2 F3 Eb3 D3 D3 Eb3 Eb3 F3 F3 Eb3 A2 D3 Eb3 F3 Ab3 G3 F3 Eb3 A2')
    for b, r in enumerate(raiz):
        sec = b // 8; i0 = b * C; quieto = sec == 2
        for k, (d, v) in enumerate(((0, 1), (0, .5), (1 if b % 2 else 12, .8), (0, .5), (0, .95), (7, .6), (6 if b % 4 == 3 else 5, .7))):
            if quieto and k in (1, 3, 5): continue
            lo.poe((i0 + k) * spb + hum(3), cordas([r - 12 + d, r + d], .22, v, .006, .09, 2300, 5, 0, .6), 1.); bx.poe((i0 + k) * spb, baixo(r - 12, .5, v * .9, False), .9 if k in (0, 2, 4) else .5)
        for t, v in (((0, 1), (2, .75), (4, .95), (5.5, .5)) if not quieto else ((0, 1), (4, .7))): al.poe((i0 + t) * spb + hum(3), alfaia(v), 1.)
        for t, tp_, v in ((1, 'm', .5), (2, 's', .7), (3, 'g', .6), (3.5, 'm', .4), (5, 's', .8), (6, 'g', .7), (6.5, 'g', .55)):
            if not quieto or t in (3, 6): at.poe((i0 + t) * spb + hum(4), atabaque(tp_, v), .9, {'g': -.4, 'm': -.2, 's': .35}[tp_])
        for k in range(14): cx.poe((i0 + k * .5) * spb + hum(3), caxixi(.7 if k in (0, 4, 8) else .3, k == 12), .7, .45)
        for t, m, v in ((0, 50, .8), (1.5, 50, .5), (2, 51 if b % 2 else 53, .7), (4, 50, .8), (5, 50, .5), (6, 51, .6)): bb.poe((i0 + t) * spb + hum(3), berimbau(m, .6, v), .8, -.3)
        dn.poe(i0 * spb - .1 * SR, cordas([26, 38, 39] if b % 8 == 7 else [26, 38], C * spb / SR + .3, .5, .2, .3, 700, 5, 3), 1.)
        if sec in (1, 3):
            g3 = (0, 3, 7) if r % 12 in (2, 7, 0) else (0, 4, 7)
            for k in range(14): sp.poe((i0 + k * .5) * spb + hum(3), cordas([r + 12 + g3[(0, 1, 2, 1, 0, 2, 1)[k % 7]] + (12 if sec == 3 else 0)], .13, .9 if k in (0, 4, 8) else .5, .006, .06, 5000, 5, 0), 1.)
        if quieto or sec == 3: cr.poe(i0 * spb - .1 * SR, coro([r, r + 7, r + 12] if quieto else [r + 12, r + 19], C * spb / SR + .3, .9, 'o' if quieto else 'a', .2, .4, 7), 1.)
    # o motivo ao contrário: Ré' Dó Sol Lá Ré
    ret = 'D5:4! C5:3 | G4:2 A4:2 D4:3'; al4 = ' | Eb4:4 D4:3 | -:7 | '
    for t, d, n, v in mel(ret + al4 + 'F4:2 G4:2 Ab4:3 | A4:4 Eb5:3 | D5:7 | -:7', 0, .9) + mel(ret + ' | C5:4 G4:3 | Bb4:2 Eb5:2 Db5:3 | C5:4 Ab4:3 | B4:2 D5:2 G4:3 | F4:4 A4:3 | Bb4:7', 56, .9) + mel('D5:4! C5:3 | G4:2 A4:2 Eb5:3 | F5:4 C5:3 | Eb5:2 Ab4:2 C5:3 | D5:4 B4:3 | F5:2 C5:2 A4:3 | G4:2 Bb4:2 Eb5:3 | E5:4 C#5:3', 168, 1.):
        tp.poe(t * spb, metais([n - 24, n - 12], d * spb / SR + .03, v, .025, .14, 4, 1.15), 1., .05)
        if t >= 168: tp.poe(t * spb, metais([n], d * spb / SR + .03, .8, .025, .14, 3, 1.), .7, -.2)
    base = lo.fecha(.16, EQ_CORDAS) * .95 + bx.fecha(.05, EQ_BX) * .5 + al.fecha(.16, (('high', 32),)) * .62 + bb.fecha(.2, (('high', 90),)) * .22 + dn.fecha(.25, EQ_CORDAS) * .8 + tp.fecha(.36, ((350, -2, .8), ('high', 50))) * .62
    fu = at.fecha(.2, (('high', 60),)) * .48 + cx.fecha(.18, (('high', 1200),)) * .34 + sp.fecha(.24, EQ_CORDAS) * .72 + cr.fecha(.42, EQ_CORO) * .60
    camadas('chefe', {'base': base * db(-17 - lufs(base)), 'furia': fu * db(-19.5 - lufs(fu))})

def m_espreita():
    N = 60 * SR; hm, so, pu, fl, ra = (Faixa(N) for _ in range(5))  # sem compasso: respiração
    for t, m, d, v, g in ((0, 'D6', 11, .5, 0), (5, 'A5', 12, .42, -.35), (14, 'Eb6', 9, .4, 0), (19, 'D6', 13, .5, -1), (30, 'A6', 9, .28, 0), (33, 'D5', 13, .5, 0), (41, 'Ab5', 10, .42, .9), (48, 'D6', 11, .45, 0), (52, 'E6', 9, .32, -2)): hm.poe(t * SR, harmonicos(nota(m), d, v, 3, 4, g), 1.)
    for t in (2, 10.5, 18, 27.5, 36, 45, 53.5):  # sopro sem nota: alguém respirando no escuro
        n = int(5.2 * SR); e = curva(n, ((0, 0), (.32, 1), (.46, .15), (.62, .7), (1, 0))); so.poe(t * SR, svf(branco(n), 420 + 900 * e + deriva(n, 3, 60), 1.6, 1) * e * .22, 1., rng.uniform(-.6, .6))
    b = 0.
    while b < 59.0:
        for q, v in ((0, 1), (.27, .62)): n = int(.5 * SR); t = np.arange(n) / SR; pu.poe((b + q) * SR, np.sin(2 * np.pi * (36.7 * t + 1.1 * (1 - np.exp(-t * 30)))) * np.exp(-t * 9) * v + .28 * np.sin(2 * np.pi * 73.4 * t) * np.exp(-t * 14) * v, .5)
        b += 60 / 24
    linha(fl, flauta, mel('-:23 D6:1.4 C6:1.2 A5:1.6 | -:20 G5:1.4 D5:2.2', 0, .4), SR, 0, .7, -.5, vib=8, sopro=.45)
    for t, m in ((8.5, 38), (25, 39), (39.5, 38), (50, 44)): ra.poe(t * SR, cordas([m, m + 12], 7, .4, 2.5, 3.5, 500, 4, 3), 1.)
    ir = ir_mata(4.0, 2.2, 3.6, 1., .6, 9); x = hm.fecha(.9, (('high', 200),), ir=ir) * .34 + so.fecha(.5, ir=ir) * .55 + pu.fecha(.15) * .6 + fl.fecha(1.2, EQ_FL, ir=ir, seco=.25) * .14 + ra.fecha(.5, EQ_CORDAS, ir=ir) * .8
    salvar('mus_espreita', x, alvo=-27, circ=True)

def passaro(tp, d=1.0):
    """Pássaros do amanhecer: claros, curtos, agudos (nunca parecidos com o Urutau)."""
    n = int(d * SR); t = np.arange(n) / SR; y = np.zeros(n)
    if tp == 0: sil = [(k * .17, .13, 2700 + 260 * ((k * 5) % 4), 500 * (-1) ** k) for k in range(5)]
    elif tp == 1: sil = [(0, .3, 2250, 260), (.36, .22, 2900, -420), (.62, .3, 2500, 140)]
    else: sil = [(k * .075, .05, 4100 - 60 * k, 900) for k in range(11)]
    for a, L, f, g in sil:
        i = int(a * SR); m = int(L * SR); u = np.arange(m) / m; fr = f + g * (u - .5) + 45 * np.sin(2 * np.pi * 28 * u * L); s = np.sin(2 * np.pi * np.cumsum(fr) / SR); k = min(m, n - i); y[i:i + k] += (s * np.sin(np.pi * u) ** .8)[:k]
    return y
def m_amanhecer():
    spb = 36000; N = int(18 * 4 * spb + 7 * SR); vi, fl, rb, co, cr, bx, mb, tp, tb, pa = (Faixa(N, False) for _ in range(10))
    prog = 'D D D G D A Bb C D As D A Bm G Df C Gf D'.split(); K = 'D G A Bb C As Bm Df Gf'.split()
    P = dict(zip(K, acordes('D3 A3 E4 F#4|D3 G3 B3 G4|E3 A3 C#4 A4|D3 F3 Bb3 F4|E3 G3 C4 G4|E3 A3 D4 G4|D3 F#3 B3 F#4|F#3 A3 D4 A4|G3 B3 D4 A4'))); B = dict(zip(K, notas('D2 G1 A1 Bb1 C2 A1 B1 F#1 G1')))
    A = dict(zip(K, acordes('D3 A3 D4 F#4 A4 D5|G2 D3 G3 B3 D4 G4|A2 E3 A3 C#4 E4 A4|Bb2 F3 Bb3 D4 F4 Bb4|C3 G3 C4 E4 G4 C5|A2 E3 A3 D4 E4 G4|B2 F#3 B3 D4 F#4 B4|F#3 A3 D4 F#4 A4 D5|G2 D3 G3 B3 D4 A4')))
    f = [.18, .24, .36, .42, .46, .5, .6, .72, .85, .8, .92, .92, .92, .95, 1., 1., .8, .6]
    # viola sozinha, em terças de dupla caipira
    for t, d, n, v in mel('D4:1.5 A4:.5 G4:1 C5:1 | D5:3 -:1', 0, .7):
        vi.poe(t * spb + hum(), viola(n, 3.2, .75), 1., -.12); vi.poe(t * spb + 300 + hum(), viola(n + (4 if n % 12 in (2, 7, 0) else 3), 3.2, .6), .8, .12)
    vi.poe(0, viola(38, 5, .6), .7); vi.poe(0, viola(45, 5, .5), .5); vi.poe(4 * spb, viola(38, 5, .6), .7)
    for b, c in enumerate(prog):
        L = 4 * spb / SR
        if b >= 2 and b < 17: ponteio(vi, A[c], b * 4, spb, [0, 2, 3, 4, 5, 4, 3, 2] if b < 8 else ARP16, .5 if b < 8 else .25, .42 + .12 * f[b], -.2, 2.4, (0, 4) if b < 8 else (0, 3, 6, 8, 11, 14))
        co.poe(b * 4 * spb - .2 * SR * (b > 0), cordas(P[c] + ([P[c][1] + 12, P[c][3] + 12] if b >= 8 else []), L + (.8 if b < 17 else 5.), f[b], .9 if b < 2 else .4, .8 if b < 17 else 4.5, 2300 + 2000 * f[b]), 1.2)
        if b >= 2: bx.poe(b * 4 * spb, baixo(B[c], L + (.1 if b < 17 else 4), .35 + .5 * f[b]), 1.)
        if b >= 6: cr.poe(b * 4 * spb - .15 * SR, coro(P[c][1:] + ([P[c][3] + 12] if b >= 8 else []), L + (.6 if b < 17 else 4.6), f[b] * .85, 'a' if b >= 8 else 'o', .5, .7 if b < 17 else 4.2, 6), 1.)
        if 8 <= b < 17:
            for k in range(16): mb.poe((b * 4 + k * .25) * spb + hum(5), marimba(A[c][ARP16[k]] + 12, 1.2, (.7 if k in (0, 3, 6, 8, 11, 14) else .4)), .8, .4 * np.sin(k))
            for t, v in ((0, .85), (.75, .4), (1.5, .6), (2.5, .7), (3.5, .5)): tb.poe((b * 4 + t) * spb + hum(5), alfaia(v), 1.)
            for k in range(8): tb.poe((b * 4 + k * .5) * spb + hum(5), caxixi(.6 if k % 2 else .35), .5, .4)
    for k in range(10): tb.poe((30 + k * .2) * spb, alfaia(.25 + .07 * k), .9)
    linha(fl, flauta, mel('D5:1.5 A5:.5 G5:1 C6:1 | B5:3 A5:1 | A5:1.5 F#5:.5 A5:1 D6:1 | C#6:2 E5:1 A5:1 | Bb5:1.5 D6:.5 F6:1 D6:1 | E6:4', 8, .8), spb, 0, 1., .12)
    linha(rb, rabeca, mel('-:4 | G4:2 B4:2 | F#4:2 A4:2 | E4:1 A4:1 C#5:2 | D5:2 F5:2 | G5:2 C5:2', 8, .7), spb, 0, .8, .35, solta=50)
    g = 'D5:3 A5:1 | G5:2 C6:2 | D6:3 A5:1 | E6:2 C#6:2 | D6:1.5 B5:.5 F#5:1 B5:1 | B5:1 A5:1 G5:1 D6:1 | F#6:2 D6:1 A5:1 | E6:2 G5:1 C6:1 | B5:1 D6:1 G5:1 A5:1'
    for t, d, n, v in mel(g, 32, .9): co.poe(t * spb - .05 * SR, cordas([n, n - 12], d * spb / SR + .25, 1., .12, .3, 4600, 7, 14), 1.15); tp.poe(t * spb, metais([n - 12, n - 24], d * spb / SR + .08, .72, .07, .25, 3, .9), .9)
    linha(fl, flauta, mel(g, 32, .85), spb, 0, .8, .15)
    linha(fl, flauta, mel('D5:1.5 A5:.5 G5:1 C6:1 | D6:7', 68, .75), spb, 0, 1., .1); vi.poe(68 * spb, viola(38, 5, .8), .9); vi.poe(68 * spb + 900, viola(45, 5, .7), .8)
    for k, m in enumerate(notas('D3 A3 D4 F#4 A4 D5')): vi.poe((72 + k * .09) * spb, viola(m, 5, .7), .9, -.3 + k * .12)
    for k, m in enumerate(notas('D5 A5 G5 C6 D6')): mb.poe((73 + k * .75) * spb, marimba(m, 2.5, .5), .8, -.4 + k * .2)
    for t, tipo, pn, g_ in ((5.5, 1, -.7, .5), (9, 0, .8, .4), (13.2, 2, -.5, .3), (15, 1, .6, .45), (22, 0, -.8, .35), (27, 2, .7, .3), (69.5, 1, .7, .5), (71, 0, -.7, .5), (73, 2, .5, .35), (74.5, 1, -.5, .45), (76, 0, .8, .4)): pa.poe(t * spb, passaro(tipo), g_, pn)
    x = vi.fecha(.2, EQ_VIOLA, corpo=CORPO_VIOLA) * .44 + fl.fecha(.42, EQ_FL) * .30 + rb.fecha(.34, EQ_CORDAS) * .46 + co.fecha(.34, EQ_CORDAS + ((7000, 2, .7),)) * .95 + cr.fecha(.5, EQ_CORO) * .42 + bx.fecha(.12, EQ_BX) * .55 + mb.fecha(.35) * .30 + tp.fecha(.42, ((350, -2, .8), ('high', 70))) * .42 + tb.fecha(.2, (('high', 35),)) * .42 + pa.fecha(1., (('high', 900),)) * .06
    x[:, -int(3 * SR):] *= np.cos(np.linspace(0, np.pi / 2, int(3 * SR))) ** 1.5; salvar('mus_amanhecer', x, alvo=-17.5)

def m_fim():
    spb = 36000; N = 72 * spb; vi, fl, rb, co, bx, mb = (Faixa(N) for _ in range(6))  # valsa caipira, dupla em terças
    prog = 'D D G G D A D D Bm Bm G Df G A D C G Dc G Df Em A D D'.split(); K = 'D G A Bm Df C Dc Em'.split()
    P = dict(zip(K, acordes('A3 D4 F#4|B3 D4 G4|A3 C#4 E4|B3 D4 F#4|A3 D4 F#4|G3 C4 E4|A3 C4 F#4|B3 E4 G4'))); B = dict(zip(K, notas('D3 G2 A2 B2 F#2 C3 D3 E3')))
    m = 'D4:1.5 A4:.5 G4:1 | C5:1 D5:2 | B4:1.5 D5:.5 C5:1 | B4:3 | A4:1.5 F#4:.5 A4:1 | G4:1 E4:2 | F#4:1 E4:1 D4:1 | D4:3 | F#4:1.5 B4:.5 D5:1 | C#5:1 B4:2 | B4:1.5 G4:.5 B4:1 | A4:3 | B4:1 D5:1 E5:1 | C#5:2 A4:1 | D5:3 | C5:1.5 G4:.5 E4:1'
    esc = [2, 4, 6, 7, 9, 11, 0]
    for t, d, n, v in mel(m, 0, .7):
        vi.poe(t * spb + hum(), viola(n, 2.6, .72), 1., -.15); i = esc.index(n % 12) if n % 12 in esc else esc.index(0) if n % 12 == 0 else 6; pc = esc[(i + 2) % 7]; vi.poe(t * spb + 260 + hum(), viola(n + (pc - n) % 12, 2.6, .55), .85, .15)
    for b, c in enumerate(prog):
        vi.poe(b * 3 * spb + hum(), viola(B[c], 2.4, .55), .8, 0)
        for q in (1, 2):
            for k, n in enumerate(P[c]): vi.poe((b * 3 + q) * spb + k * 420 + hum(4), viola(n, 1.3, .32), .7, .3)
        bx.poe(b * 3 * spb, baixo(B[c] - 12, 3 * spb / SR, .4), .8)
        if b >= 8: co.poe(b * 3 * spb - .2 * SR, cordas(P[c], 3 * spb / SR + .6, .36 + .2 * (b >= 16), .5, .6, 2300), 1.)
    linha(rb, rabeca, mel('D4:3 | F#4:3 | G4:3 | F#4:3 | G4:2 B4:1 | E5:3 | F#5:3 | E5:3', 24, .55), spb, 0, .8, .3, solta=50)
    linha(fl, flauta, mel('D5:1.5 A5:.5 G5:1 | C6:1 D6:2 | B5:1.5 A5:.5 G5:1 | F#5:3 | G5:1 F#5:1 E5:1 | E5:2 C#5:1 | D5:3 | -:3', 48, .8), spb, 0, 1., .1)
    for k, n in enumerate(notas('D5 A5 G5 C6 D6')): mb.poe((69 + k * .5) * spb + hum(), marimba(n, 2.2, .5), .8, -.4 + .2 * k)
    x = vi.fecha(.24, EQ_VIOLA, corpo=CORPO_VIOLA) * .46 + fl.fecha(.42, EQ_FL) * .28 + rb.fecha(.34, EQ_CORDAS) * .42 + co.fecha(.34, EQ_CORDAS) * .8 + bx.fecha(.12, EQ_BX) * .5 + mb.fecha(.5) * .3
    salvar('mus_fim', x, alvo=-19.5, circ=True)

# ------------------------------------------------------------------ O CANTO DO URUTAU
# Medidas da ave real (Nyctibius griseus; Pérez-Granados & Schuchmann 2020, 40 cantos): 3 a 6 notas, 3,3 s, de 539 a 1296 Hz,
# energia dominante em 1036 Hz, começa forte e cai em degraus deslizantes, cada vez mais baixo.
# (nota, sobe até [semitons], cai até, duração, força em dB, pausa depois)
CANTO = ((nota('D6'), 1.35, -1.6, 1.30, 0.0, .20), (nota('C6'), .9, -1.9, .92, -2.2, .24), (nota('A5'), .8, -1.5, .86, -4.6, .30), (nota('G5'), .7, -2.0, .98, -7.4, .42), (nota('D5'), .8, -1.4, 1.75, -12.0, 0.))
def garganta(estica=1.0, peito=0.0, sopro=.10, tremor=1.0, rouco=0.0, n_notas=5):
    """Voz da ave: quase senoide que ataca por baixo, floresce acima da nota e escorre para baixo ('uáá-ôu').
    'peito' soma a oitava de baixo, que cai no registro da voz humana: é ela que arrepia de perto."""
    dur = sum((d + p) * estica for _, _, _, d, _, p in CANTO[:n_notas]) + .1; n = int(dur * SR); y = np.zeros(n); t0 = 0.
    for m, sobe, cai, d, g, pausa in CANTO[:n_notas]:
        L = int(d * estica * SR); u = np.arange(L) / L; t = np.arange(L) / SR
        p = m + curva(L, ((0, -1.1), (.17, sobe), (.40, 0), (.66, -.5), (1, cai)))  # a nota: sobe, floresce, escorre
        chora = np.clip((u - .38) / .4, 0, 1); w = np.sin(2 * np.pi * np.cumsum(5.3 + 1.1 * u + deriva(L, 3, .35)) / SR)
        p += (chora * w * 26 * tremor + deriva(L, 7, 5) + deriva(L, 38, 2.5 + 10 * rouco)) / 100
        a = curva(L, ((0, 0), (.10, .72), (.26, 1), (.55, .66), (.80, .34), (1, 0))) * (1 + .20 * tremor * chora * np.roll(w, 900)) * (1 + deriva(L, 24, .03))
        ph = 2 * np.pi * np.cumsum(hz(p)) / SR; b = a ** 1.7
        x = np.sin(ph) + (.15 + .10 * peito) * b * np.sin(2 * ph + .5) + (.06 + .07 * peito) * b * np.sin(3 * ph) + .025 * b * np.sin(4 * ph + 1)
        ar = filt(branco(L), 85) * 10; x += sopro * (ar * np.sin(ph) + .5 * filt(branco(L), 140) * 8 * np.sin(2 * ph)) + sopro * .30 * banda(branco(L), 900, 4200)
        if peito:  # vogal humana uma oitava abaixo: "u -> a -> ô"
            h = np.zeros(L); f0 = hz(p) / 2; F1 = curva(L, ((0, 380), (.24, 820), (.6, 560), (1, 360))); F2 = curva(L, ((0, 800), (.24, 1280), (.6, 900), (1, 700)))
            for k in range(1, 9): fk = f0 * k; h += np.sin(k * ph / 2 + k * k * .7) * (np.exp(-((fk - F1) / 190) ** 2) + .55 * np.exp(-((fk - F2) / 230) ** 2) + .05) / k ** .35
            x = x * (1 - .25 * peito) + peito * .62 * h * (1 + rouco * filt(branco(L), 70) * 5)
        i = int(t0 * SR); y[i:i + L] += x * a * db(g); t0 += (d + pausa) * estica
    return y
def suspiro(d, f0=700, f1=1500): n = int(d * SR); e = curva(n, ((0, 0), (.8, 1), (1, 0))); return svf(branco(n), f0 + (f1 - f0) * e, 1.3, 1) * e
def s_urutau_canto_longe():
    x = garganta(1.0, 0, .05); y = espaco(x * .30, 1.25, (('low', 1900, 1), ('high', 420)), ir=ir_mata(5.0, 1.8, 4.6, .6, 1., 3)); salvar('urutau_canto_longe', y, pico=-5)
def s_urutau_canto_medio():
    x = garganta(1.12, .28, .09); y = espaco(x * .75, .72, (('low', 5200, 1), ('high', 180)), ir=ir_mata(4.6, 1.8, 4.0, .8, .8, 4)); salvar('urutau_canto_medio', y, pico=-3)
def s_urutau_canto_perto():
    x = garganta(1.32, .85, .15, 1.15, .5); ins = suspiro(.85) * .16; y = junta(len(x) / SR + 1.0, (0, ins), (.95, x))
    t = np.arange(len(y)) / SR; y += .10 * np.sin(2 * np.pi * 55 * t) * np.minimum(1, filt(np.abs(y), 3) * 3)
    y = espaco(satura(y, 1.3), .36, ((240, 2.5, .8), ('high', 45)), ir=ir_mata(4.6, 2.2, 3.6, .9, .7, 4)); salvar('urutau_canto_perto', y, pico=-1.5)

# ------------------------------------------------------------------ AMBIENTE (laços de tamanhos primos entre si: a soma nunca se repete)
def grilo(f, pulsos=3, vao=.032, larg=.015, corpo=.2):
    """Um cri: pulsos curtos de senoide com batida das asas."""
    d = pulsos * vao + .03; t = T(d); y = np.zeros(len(t))
    for k in range(pulsos): u = np.clip((t - k * vao) / larg, 0, 1); y += np.sin(np.pi * u) ** 1.4 * (.7 + .3 * k / max(1, pulsos - 1)) * np.sin(2 * np.pi * (f + 60 * u) * t)
    return y + corpo * y * np.sin(2 * np.pi * f * .5 * t)
def sapo(tp):
    if tp == 0:  # sapo-martelo: bigorna de madeira
        t = T(.22); return sum(a * np.sin(2 * np.pi * f * t) * np.exp(-t * q) for f, a, q in ((640, 1, 28), (1290, .5, 34), (1985, .3, 46), (3120, .15, 70))) * np.minimum(1, t / .002)
    if tp == 1:  # perereca: assobio que sobe
        t = T(.16); return np.sin(2 * np.pi * (1500 * t + 2100 * t * t)) * np.sin(np.pi * t / .16) ** .7
    if tp == 2:  # cururu: trinado grave e longo
        n = int(2.6 * SR); t = np.arange(n) / SR; g = np.maximum(0, np.sin(2 * np.pi * 13.5 * t)) ** 1.5; return (np.sin(2 * np.pi * 540 * t + .8 * np.sin(2 * np.pi * 13.5 * t)) + .3 * np.sin(2 * np.pi * 1080 * t)) * g * curva(n, ((0, 0), (.2, 1), (.8, .9), (1, 0)))
    t = T(.34); return sum(np.sin(2 * np.pi * 118 * k * t + .2 * k) * (np.exp(-((118 * k - 480) / 170) ** 2) + .5 * np.exp(-((118 * k - 1100) / 220) ** 2)) for k in range(1, 16)) * curva(len(t), ((0, 0), (.15, 1), (.6, .7), (1, 0))) * (1 + .5 * np.sin(2 * np.pi * 34 * t))
def estala(dens=1., f=420, d=.7):
    """Madeira que range: gruda e solta, cada soltada bate nas ressonâncias do tronco."""
    n = int(d * SR); e = np.zeros(n); t = .02
    while t < d - .12: k = t / d; e[int(t * SR)] = rng.uniform(.4, 1) * np.sin(np.pi * min(1, k * 1.1)) ** .6; t += (1 / (18 + 55 * np.sin(np.pi * k) ** 2)) * rng.uniform(.75, 1.3) / dens
    y = np.zeros(n)
    for r, q, g in ((1, 14, 1), (2.13, 18, .7), (3.7, 22, .4), (5.9, 20, .22), (9.1, 16, .1)): b, a = _bp(f * r, q); y += g * lfilter(b, a, e) * 12
    return y + .02 * e
def folha(d=.5, seca=.6):
    n = int(d * SR); y = np.zeros(n)
    for _ in range(int(70 * d * 2)): i = int(rng.beta(1.6, 2.6) * (n - 900)); m = int(rng.uniform(30, 700)); y[i:i + m] += rng.uniform(.1, 1) ** 2 * branco(m) * np.exp(-np.arange(m) / (m * .25))
    return banda(y, 900, 3500 + 6500 * seca)
def amb_vento():
    n = 47 * SR; y = np.zeros((2, n)); raj = 1 + deriva_circ(n, 9, .42)
    for c in range(2):
        r2 = np.clip(raj + deriva_circ(n, 14, .18), .15, 2.4); y[c] = ruido_circ(n, lambda f: sino_f(f, 170, 1.5) / np.maximum(f, 30) ** .3) * r2 + .30 * ruido_circ(n, lambda f: sino_f(f, 900, 1.1)) * r2 ** 2 + .13 * ruido_circ(n, lambda f: sino_f(f, 3600, .9)) * np.clip(raj, 0, 3) ** 3
        y[c] += .22 * ruido_circ(n, lambda f: np.exp(-((f - 392) / 9) ** 2) + .6 * np.exp(-((f - 587) / 10) ** 2)) * np.clip(raj - .7, 0, 2) ** 2  # a copa quase canta (Sol, Ré)
    salvar('amb_vento', y, alvo=-30, circ=True, q=1)
def amb_folhas():
    n = 41 * SR; F = Faixa(n)
    for _ in range(46): F.poe(rng.random() * n, folha(rng.uniform(.25, 1.1), rng.uniform(.2, 1)), rng.uniform(.05, 1) ** 2.2, rng.uniform(-1, 1))
    for _ in range(7): F.poe(rng.random() * n, estala(rng.uniform(.5, 1.1), rng.uniform(260, 640), rng.uniform(.4, 1.1)), rng.uniform(.1, .5), rng.uniform(-1, 1))
    salvar('amb_folhas', F.fecha(.9, (('low', 7000, 1), ('high', 160))), alvo=-34, circ=True, q=1)
def amb_breu():
    """Noite fechada: um grilo sozinho e errado, madeira, um zumbido fundo. Pouco e estranho."""
    n = 43 * SR; F = Faixa(n); t = np.arange(n) / SR; k = lambda f: round(f * 43) / 43
    dr = sum(np.sin(2 * np.pi * k(f) * t + p) * (1 + .5 * np.sin(2 * np.pi * c / 43 * t + p)) * a for f, a, c, p in ((73.4, 1, 3, 0), (73.9, .8, 5, 1), (110.2, .4, 4, 2), (155.6, .16, 7, 3)))
    G = Faixa(n); G.b += est(dr * .035)
    for a in (3., 4.6, 6.5, 13.8, 15.1, 27., 28.9, 30.2, 39.): F.poe(a * SR, grilo(3150, 2, .05, .02), .16, -.7)
    for a, f in ((9.5, 210), (21, 330), (34.5, 180)): F.poe(a * SR, estala(.45, f, 1.5), .5, rng.uniform(-.8, .8))
    for a in (18., 36.5): F.poe(a * SR, garganta(.5, 0, .3, n_notas=1)[:int(.7 * SR)] * .05, 1, .8)
    salvar('amb_breu', F.fecha(1.3, (('low', 4200, 1), ('high', 150)), ir=ir_mata(3.6, 1.8, 3., .8, .5, 8)) + G.b, alvo=-35, circ=True, q=1)
def amb_grilos():
    n = 37 * SR; L = Faixa(n); P = Faixa(n)
    for k in range(17):  # coro distante: cada um no seu passo
        f = rng.uniform(3300, 5200); per = n / round(n / (rng.uniform(.42, 1.1) * SR)); s = grilo(f, int(rng.integers(2, 5)), rng.uniform(.024, .04), .013); pn = rng.uniform(-1, 1); g = rng.uniform(.1, .5); i = rng.random() * SR; on = deriva_circ(n, 5, 1.)
        for j in range(int(round(n / per))):
            a = (i + j * per); w = np.clip(.6 + on[int(a) % n], 0, 1.3)
            if w > .05: L.poe(a + rng.normal() * 160, s, g * w, pn)
    for f, pn, g, per0, pu in ((2450, -.75, .5, 1.25, 4), (2870, .65, .42, .82, 3)):  # dois pertinho, graves: são do tamanho do herói
        on = deriva_circ(n, 4, 1.); per = n / round(n / (per0 * SR)); s = grilo(f, pu, .044, .022, .35)
        for j in range(int(round(n / per))):
            if on[int(j * per) % n] > -.35: P.poe(j * per + rng.normal() * 300, s, g * rng.uniform(.8, 1.05), pn)
    t = np.arange(n) / SR; tr = np.stack([ruido_circ(n, lambda f: np.exp(-((f - 4700) / 120) ** 2)) * (1 + .8 * np.sin(2 * np.pi * round(47 * 37) / 37 * t)) * np.clip(1 + deriva_circ(n, 6, .5), 0, 2) for _ in range(2)]) * .015
    x = L.fecha(1.1, (('low', 6500, 1), ('high', 900)), ir=ir_mata(3.0, 1., 2.6, 1.2, .3, 12)) * .5 + P.fecha(.35, (('high', 700),)) * .30 + tr; salvar('amb_grilos', x, alvo=-33, circ=True, q=2)
def amb_sapos():
    n = 53 * SR; F = Faixa(n)
    for tp, pn, per, g, k in ((0, -.6, 1.9, .8, 6), (0, .7, 2.3, .6, 5), (1, .3, 1.1, .5, 8), (1, -.9, 1.45, .42, 7), (2, .85, 9.5, .7, 1), (2, -.3, 13.2, .6, 1), (3, .1, 2.7, .7, 4), (3, -.8, 3.4, .55, 4)):
        a = rng.random() * 6
        while a < 52:  # em turnos: canta um pouco, escuta um pouco
            for j in range(k):
                if rng.random() < .85: F.poe((a + j * per * rng.uniform(.96, 1.05)) * SR, sapo(tp), g * rng.uniform(.7, 1), pn)
            a += k * per + rng.uniform(3, 9)
    salvar('amb_sapos', F.fecha(1.2, (('low', 2600, 1), ('high', 160)), ir=ir_mata(3.4, 1.6, 3., .8, .6, 14)), alvo=-34, circ=True, q=1)
def amb_vida():
    """Mata acesa: bacurau ao longe, esperanças, asas pequenas, e luzinhas que tilintam no motivo."""
    n = 59 * SR; F = Faixa(n); G = Faixa(n)
    for a in (4, 5.6, 7.3, 26, 27.7, 44, 45.5, 47.2):  # bacurau: "cu-ri-an-go", sempre para cima
        for q, d, f0, f1 in ((0, .09, 1250, 1350), (.13, .08, 1500, 1560), (.24, .10, 1500, 1700), (.37, .22, 1900, 1500)): m = int(d * SR); u = np.arange(m) / m; F.poe((a + q) * SR, np.sin(2 * np.pi * np.cumsum(f0 + (f1 - f0) * u) / SR) * np.sin(np.pi * u) ** .8, .32, .55)
    for _ in range(26):  # esperança: raspadinha
        a = rng.random() * n; pn = rng.uniform(-1, 1); f = rng.uniform(5200, 7600)
        for j in range(int(rng.integers(2, 6))): m = int(.05 * SR); F.poe(a + j * .11 * SR, banda(branco(m), f * .85, min(f * 1.15, 15000)) * np.sin(np.pi * np.arange(m) / m) * (1 + np.sin(np.arange(m) * .06)), .28, pn)
    for _ in range(30): m = nota(('D6', 'A5', 'G5', 'C6', 'D7', 'A6', 'E6')[int(rng.integers(7))]); G.poe(rng.random() * n, marimba(m, 1.6, .5), rng.uniform(.05, .22), rng.uniform(-1, 1))
    for _ in range(8): m = int(rng.uniform(.5, 1.3) * SR); u = np.arange(m) / m; f = rng.uniform(150, 260) * (1 + .12 * np.sin(np.pi * u)); s = _serra(f, 0.) * np.sin(np.pi * u) ** 2; pa = np.linspace(-1, 1, m) * rng.choice([-1, 1]); a = (pa + 1) * np.pi / 4; F.poe(rng.random() * n, filt(np.stack([s * np.cos(a), s * np.sin(a)]), 1500), .16)
    salvar('amb_vida', F.fecha(.9, (('low', 8000, 1), ('high', 130)), ir=ir_mata(3.4, 1.4, 3., 1., .5, 15)) + G.fecha(1.3, (('low', 4200, 1),)) * .8, alvo=-34, circ=True, q=2)
def s_pontos():
    """Sons soltos que som.gd espalha em volta do herói, em 3D."""
    for k, (f, p, v, l) in enumerate(((2350, 4, .046, .024), (2700, 3, .040, .02), (3050, 5, .034, .018))): salvar(f'pt_grilo_{k + 1}', junta(1.9, *[(j * (.42 + .05 * k) + .01, grilo(f, p, v, l, .35) * (1, .9, .95, .7)[j]) for j in range(4)]), pico=-8, q=2)
    for k, (dn, f, d) in enumerate(((.6, 240, 1.3), (1., 410, .8), (.4, 170, 1.7))): salvar(f'pt_estalo_{k + 1}', espaco(estala(dn, f, d), .3, (('low', 6000, 1),), cauda=1.).mean(0), pico=-6, q=2)
    for k, (d, s) in enumerate(((.7, .9), (1.1, .4), (.45, .7))): salvar(f'pt_folha_{k + 1}', folha(d, s), pico=-8, q=2)
    for k in range(3): salvar(f'pt_sapo_{k + 1}', espaco(junta(1.6, *[(j * .55, sapo((0, 1, 3)[k]) * (1 - .15 * j)) for j in range(2)]), .4, (('low', 3500, 1),), cauda=1.).mean(0), pico=-8, q=2)

# ------------------------------------------------------------------ EFEITOS
def luz(ms, d, esp=.03, v=.6, brilho=1.0, sobe=0.):
    """A voz da luz do herói: âmbar que canta. Parciais de vidro morno sobre fundamental de madeira, nunca estridente."""
    t = T(d); y = np.zeros(len(t))
    for k, m in enumerate(ms):
        i = int(k * esp * SR); u = t[:len(t) - i]; f = hz(m) * (1 + sobe * (1 - np.exp(-u * 6))); q = 4.2 / d
        s = np.sin(2 * np.pi * f * u) * np.exp(-u * q * 1.3) + .30 * brilho * np.sin(2 * np.pi * f * 2.004 * u + .4) * np.exp(-u * q * 2) + .10 * brilho * np.sin(2 * np.pi * f * 3.01 * u) * np.exp(-u * q * 3.4); y[i:] += s * np.minimum(1, u / .004) * v
    return y * rampa(len(t), .001, min(.1, d * .3))
def sopro_f(d, pts_f, pts_a, q=1.2, modo=1): n = int(d * SR); return svf(branco(n), curva(n, pts_f), q, modo) * curva(n, pts_a)
def casca(f=900, d=.18, v=1., aspero=.5):
    """Quitina: estalo seco e oco, entre unha e tampa de besouro."""
    t = T(d); x = sum(a * np.sin(2 * np.pi * f * r * t + r) * np.exp(-t * q) for r, a, q in ((1, 1, 42), (1.47, .7, 55), (2.31, .5, 75), (3.62, .3, 100), (5.2, .15, 140))); return (x + aspero * banda(branco(len(t)), 1500, 7000) * np.exp(-t * 130)) * v * rampa(len(t), .0006, .03)
def grave(f0, f1, d, q=6., v=1., cai=12): t = T(d); return np.sin(2 * np.pi * np.cumsum(f1 + (f0 - f1) * np.exp(-t * cai)) / SR) * np.exp(-t * q) * np.minimum(1, t / .003) * rampa(len(t), .001, .08) * v
def zumbe(d, f0, harm, fm=.02, rit=9, brilho=2600, asp=.1):
    """Asas de inseto em laço: ciclos inteiros em d segundos, então emenda sozinho."""
    n = int(d * SR); t = np.arange(n) / n; c = round(f0 * d); ph = 2 * np.pi * c * t + fm * c / max(1, rit * d) * np.sin(2 * np.pi * round(rit * d) * t) + deriva_circ(n, 30, .5)
    y = sum(a * np.sin(k * ph + k * k * .3) for k, a in enumerate(harm, 1)); y *= 1 + deriva_circ(n, 40, .13); y += asp * ruido_circ(n, lambda f: sino_f(f, brilho, .8)) * (.4 + np.maximum(0, np.sin(ph))); return y

def s_lacos():
    y = zumbe(3.0, 73.4, (1, .85, .75, .42, .3, .2, .13, .1, .06), .012, 5, 1500, .22); n = len(y); g = np.sin(2 * np.pi * round(24 * 3) * np.arange(n) / n); salvar('asas', filt(np.tile(y * (1 + .22 * g), 3), 3200, 'low', 1)[n:2 * n], pico=-9, q=2)
    n = 7 * SR; raj = np.clip(1 + deriva_circ(n, 25, .22), .2, 2)
    y = np.stack([ruido_circ(n, lambda f: sino_f(f, 420, 1.3)) * raj + .35 * ruido_circ(n, lambda f: sino_f(f, 1700, .9)) * raj ** 2 for _ in range(2)]); salvar('vento_voo', y, pico=-9, q=1)
    n = 5 * SR; F = Faixa(n)  # rasante: ar rasgado e folhas que batem dos lados
    F.b += np.stack([ruido_circ(n, lambda f: sino_f(f, 900, 1.1)) * np.clip(1 + deriva_circ(n, 60, .35), .2, 2.4) + .5 * ruido_circ(n, lambda f: sino_f(f, 3300, .7)) * np.clip(1 + deriva_circ(n, 90, .6), 0, 3) for _ in range(2)]) * .5
    for k in range(34): d = rng.uniform(.06, .16); F.poe(rng.random() * n, sopro_f(d, ((0, 1200), (.5, 3600), (1, 800)), ((0, 0), (.3, 1), (1, 0)), 1.1), rng.uniform(.4, 1.4), rng.choice([-.9, .9]) * rng.uniform(.5, 1))
    salvar('vento_rasante', F.b, pico=-8, q=2)
    salvar('zumbido_mutuca', filt(np.tile(zumbe(2.5, 208, (1, .8, .6, .5, .35, .3, .2, .15, .1, .08), .035, 11, 3200, .12), 3), 170, 'high')[int(2.5 * SR):int(5 * SR)], pico=-8, q=2)
    y = zumbe(2.6, 116, (1, .9, .9, .7, .6, .5, .35, .3, .22, .18, .12, .1), .018, 7, 2400, .16); salvar('zumbido_vespa', satura(y / np.abs(y).max(), 2.2), pico=-8, q=2)
    n = int(4.4 * SR); y = zumbe(4.4, 46.5, (1, .7, .5, .35, .2, .12), .03, 3, 900, .4); t = np.arange(n) / n; w = sum(np.sin(2 * np.pi * round(f * 4.4) * t + 3 * np.sin(2 * np.pi * 2 * t + k)) for k, f in enumerate((311, 329, 466))) * .10 * (1 + np.sin(2 * np.pi * 3 * t)); salvar('zumbido_bruxa', y * (.6 + .4 * np.sin(2 * np.pi * round(8 * 4.4) * t) ** 2) + w, pico=-8, q=2)
    n = int(2.4 * SR); F = Faixa(n)  # 26 pares de patas em onda
    for k in range(120): F.poe(k * n / 120 + rng.normal() * 60, casca(rng.uniform(420, 1500) * (1 + .3 * np.sin(k / 120 * 4 * np.pi)), .07, rng.uniform(.25, 1) * (.6 + .4 * np.sin(k / 120 * 8 * np.pi)), .9), 1.)
    y = F.b.mean(0) + .25 * ruido_circ(n, lambda f: sino_f(f, 260, .9)) * (1 + .5 * np.sin(2 * np.pi * 4 * np.arange(n) / n)); salvar('lacraia_corre', y, pico=-6, q=2)

def s_tiros():
    """Toca centenas de vezes: curto, macio, sem energia entre 3 e 6 kHz, altura pequena variando."""
    for k, m in enumerate((74, 76, 72)):
        t = T(.13); f = hz(m) * (1 + .9 * np.exp(-t * 55)); x = np.sin(2 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 38) + .25 * np.sin(4 * np.pi * np.cumsum(f) / SR) * np.exp(-t * 60)
        x += .30 * svf(branco(len(t)), 1500 + 1200 * np.exp(-t * 40), 1.2, 1) * np.exp(-t * 48); salvar(f'tiro_{k + 1}', filt(x * np.minimum(1, t / .0025) * rampa(len(t), .001, .03), 4200, 'low', 2), pico=-9, q=4)
def s_impactos():
    for k, (m, f) in enumerate(((62, 1500), (59, 1250), (64, 1750))): t = T(.2); x = .8 * grave(260, 120, .2, 26) + .5 * banda(branco(len(t)), f * .6, f * 1.8) * np.exp(-t * 60) + .22 * luz([m + 12], .2, v=.8)[:len(t)]; salvar(f'impacto_{k + 1}', x, pico=-6, q=4)
    for k, f in enumerate((980, 1180, 840)): salvar(f'impacto_casca_{k + 1}', junta(.3, (0, casca(f, .24, 1., .7)), (.018, casca(f * 1.32, .16, .45, .3)), (0, grave(210, 110, .16, 30, .5))), pico=-6, q=4)
def s_heroi():
    x = junta(.75, (0, sopro_f(.7, ((0, 500), (.18, 2600), (1, 400)), ((0, 0), (.1, 1), (.35, .5), (1, 0)), .9) * 1.3), (0, grave(150, 62, .45, 9)), (.0, casca(620, .16, .5)), (.02, luz([62, 69], .5, .05, .35))); salvar('investida', espaco(x, .12, cauda=.6), pico=-4)
    # nova: a mata inspira, silêncio de um piscar, e explode em luz (Ré Lá Ré com o motivo em cima)
    n = int(.62 * SR); a = svf(branco(n), curva(n, ((0, 300), (1, 5200))), 1.5, 1) * curva(n, ((0, 0), (.85, 1), (1, 0))) ** 1.5 + .3 * np.sin(2 * np.pi * np.cumsum(curva(n, ((0, 147), (1, 587)))) / SR) * curva(n, ((0, 0), (.9, 1), (1, 0)))
    ac = coro([62, 69, 74, 81], 2.2, .9, 'a', .02, 1.9, 6).mean(0); st = cordas([50, 57, 62, 69, 74], 2.2, .9, .015, 2., 4200, 4).mean(0)
    x = junta(3., (0, a * .8), (.66, grave(120, 41, 1.6, 2.6, 1.3, 9)), (.66, sopro_f(1.9, ((0, 7000), (.25, 2200), (1, 300)), ((0, 1), (.12, .6), (1, 0)), .7, 0) * .7), (.66, luz(notas('D4 A4 G4 C5 D5 A5 D6'), 2.2, .022, .33)), (.66, ac * .55), (.66, st * .9)); salvar('nova', espaco(satura(x * .7, 1.2), .35, (('high', 30),), cauda=1.6), pico=-1.5)
    x = junta(.6, (0, casca(420, .3, .9, .9)), (0, grave(180, 58, .5, 9, 1.2)), (.02, sopro_f(.4, ((0, 2400), (1, 300)), ((0, 1), (1, 0)), .8) * .7), (.03, (luz([65, 66], .4, .01, .4) * (1 + .6 * np.sin(T(.4) * 2 * np.pi * 31))))); salvar('dano', filt(satura(x, 1.6), 3000, 'low', 1), pico=-3)
    salvar('cura', espaco(junta(1.3, (0, luz(notas('A4 D5 E5 A5'), 1.2, .085, .5, .6)), (0, sopro_f(1., ((0, 600), (1, 1800)), ((0, 0), (.4, .25), (1, 0)), 1.))), .35, cauda=1.), pico=-6)
    t = T(.42); x = luz([86], .42, v=.8, brilho=.45) + .5 * marimba(74, .42, .5) + .25 * np.sin(2 * np.pi * hz(98) * t) * np.exp(-t * 22); salvar('recolhe', filt(x, 5200, 'low', 1) * np.minimum(1, t / .003), pico=-9, q=4)
    n = int(.9 * SR); f = curva(n, ((0, 440), (1, 98))); x = np.sin(2 * np.pi * np.cumsum(f) / SR) * curva(n, ((0, .2), (.1, .6), (1, 0))) + svf(branco(n), curva(n, ((0, 3200), (.5, 500), (1, 120))), .9, 0) * curva(n, ((0, .7), (.3, .5), (1, 0))); salvar('apaga', espaco(x, .25, cauda=.7), pico=-6)
    x = junta(1., (0, casca(1500, .06, .3, .6)), (0, sopro_f(.8, ((0, 250), (.35, 2600), (1, 1200)), ((0, .1), (.25, .8), (1, 0)), .8)), (.05, luz(notas('D4 A4 D5'), .9, .05, .5))); salvar('acende', espaco(x, .25, cauda=.8), pico=-5)
    b = lambda v: junta(.36, (0, grave(74, 44, .36, 13, v, 22)), (0, .45 * grave(150, 92, .22, 22, v, 30)), (0, .10 * v * filt(branco(int(.05 * SR)), 500) * 3)); salvar('batimento', junta(.75, (0, b(1.)), (.25, b(.68))), pico=-3, q=3)
    x = junta(2.6, (0, luz(notas('D5 C5 A4 G4 D4'), 2.2, .19, .55, .5)), (0, grave(110, 36, 2.2, 1.9, 1., 3)), (.0, casca(300, .4, .8, .8)), (.1, sopro_f(2.2, ((0, 1800), (1, 150)), ((0, .7), (.3, .4), (1, 0)), .8, 0)), (.2, cordas([38, 50, 53, 57], 2.3, .6, .3, 1.7, 1400).mean(0))); salvar('morre', espaco(x, .4, cauda=1.6), pico=-3)
    x = junta(3., (0, sopro_f(1.4, ((0, 200), (.9, 2600), (1, 2600)), ((0, 0), (.85, .5), (1, 0)), 1.1)), (.5, luz(notas('D4 A4 G4 C5 D5'), 2.2, .16, .5)), (.9, coro([62, 69, 74], 2., .6, 'a', .7, 1.2, 5).mean(0) * .5)); salvar('renasce', espaco(x, .4, cauda=1.4), pico=-4)
def s_flor():
    """A flor acende: raiz que acorda, pétalas que se abrem uma a uma, o motivo inteiro, e a mata toda em Ré maior."""
    N = int(6. * SR); F = Faixa(N, False); s = SR
    F.poe(0, grave(36, 73, 1.6, .8, .8, 1.5) * curva(int(1.6 * s), ((0, 0), (.8, 1), (1, 0))), 1.); F.poe(0, sopro_f(1.5, ((0, 180), (1, 3200)), ((0, 0), (.9, .7), (1, 0)), 1.1), .8)
    for k in range(5): F.poe((.15 + k * .24) * s, folha(.3, .4) * .8 + casca(260 + 60 * k, .3, .18, .2), .7, -.8 + .4 * k)
    for k, (n, t) in enumerate(zip(notas('D4 A4 G4 C5 D5'), (.35, .70, .95, 1.2, 1.5))): F.poe(t * s, luz([n, n + 12], 2., .0, .5), .55, -.4 + .2 * k); F.poe(t * s, marimba(n, 1.8, .8), .4, -.4 + .2 * k); F.poe(t * s, viola(n, 2.4, .8), .35, .4 - .2 * k)
    F.poe(1.5 * s, grave(110, 36.7, 2.2, 1.6, 1.2, 8), .9); F.poe(1.5 * s, alfaia(1.), .8)
    F.poe(1.42 * s, cordas(notas('D2 D3 A3 D4 F#4 A4 D5 F#5'), 4.2, .95, .12, 3.2, 4800, 5, 12), 1.25); F.poe(1.45 * s, coro(notas('D4 F#4 A4 D5 A5'), 4., .95, 'a', .12, 3., 7), .55); F.poe(1.5 * s, metais(notas('D3 A3 D4 F#4'), 3.6, .72, .06, 2.8, 3, .8), .5)
    for k, n in enumerate(notas('D5 F#5 A5 D6 E6 A6 F#6 D6 A6 D7')): F.poe((1.62 + k * .13) * s, luz([n], 1.4, v=.4, brilho=.6), .3, np.sin(k * 2.1) * .8)
    salvar('flor_acende', espaco(satura(F.b * .55, 1.1), .42, (('high', 28),), cauda=1.4), pico=-1, q=4)
    x = junta(1.4, (0, casca(330, .4, .8, .9)), (0, grave(130, 55, .7, 6, 1.)), (.03, luz(notas('F5 E5 Bb4'), 1.1, .09, .55) * (1 + .4 * np.sin(2 * np.pi * 17 * T(1.1)))), (.02, folha(.8, .8) * .9)); salvar('flor_dano', espaco(x, .3, cauda=.9), pico=-3)
def s_mortes():
    n = int(.42 * SR); f = curva(n, ((0, 260), (.2, 330), (1, 70))); z = svf(_serra(f * (1 + .05 * np.sin(np.arange(n) * .009)), 0.), 2400, 1.) * curva(n, ((0, .8), (.6, .4), (1, 0))); salvar('morte_mutuca', junta(.5, (0, casca(1300, .15, .9, .9)), (0, z * .55), (.05, luz([81, 86], .35, .04, .3))), pico=-5)
    n = int(.7 * SR); f = curva(n, ((0, 150), (.15, 230), (1, 40))); z = svf(_serra(f, 0.) + .6 * _serra(f * 1.51, .3), 1900, 1.3) * curva(n, ((0, .9), (.5, .5), (1, 0))) * (1 + .5 * np.sin(np.arange(n) * .02)); salvar('morte_vespa', espaco(junta(.85, (0, casca(760, .25, 1., .9)), (0, satura(z, 1.5) * .7), (.09, casca(1100, .12, .5)), (.17, casca(900, .12, .35)), (.05, luz([74, 81], .6, .05, .3))), .15, cauda=.4), pico=-4)
    x = junta(1.2, (0, grave(140, 42, 1., 5, 1.3)), (0, sopro_f(.9, ((0, 6000), (.2, 1500), (1, 200)), ((0, 1), (.15, .7), (1, 0)), .8, 0) * 1.1), (0, casca(330, .4, 1.1, .8)), *[(.06 + k * .05 * rng.uniform(.6, 1.4), casca(rng.uniform(450, 1500), .12, rng.uniform(.2, .5))) for k in range(9)], (.05, luz([62, 69, 74], .9, .05, .3))); salvar('morte_bombardeiro', espaco(satura(x, 1.4), .2, cauda=.7), pico=-2.5)
    n = int(1.3 * SR); f = curva(n, ((0, 520), (.12, 700), (1, 130))); t = np.arange(n) / SR; w = (np.sin(2 * np.pi * np.cumsum(f) / SR) + .7 * np.sin(2 * np.pi * np.cumsum(f * 1.06) / SR) + .4 * np.sin(2 * np.pi * np.cumsum(f * 1.5) / SR)) * curva(n, ((0, 0), (.08, 1), (.5, .5), (1, 0))) * (1 + .5 * np.sin(2 * np.pi * 12 * t)); salvar('morte_bruxa', espaco(junta(1.5, (0, w * .5), (0, folha(1., .2) * 1.2), (0, grave(90, 40, .8, 6, .8)), (.1, luz([74, 79], .9, .08, .25))), .45, cauda=1.1), pico=-4)
def s_ameacas():
    n = int(.62 * SR); f = curva(n, ((0, 120), (1, 520))); x = satura(svf(_serra(f, 0.) + .5 * _serra(f * 2.01, .2), 700 + f * 5, 1.2), 1.8) * curva(n, ((0, .15), (.85, 1), (1, 0))); salvar('vespa_prepara', x, pico=-5)
    n = int(1.05 * SR); t = np.arange(n) / SR; b = curva(n, ((0, 0), (.9, 1), (1, 0))); x = svf(branco(n), 300 + 1500 * b, 2., 1) * b * (1 + .8 * np.sin(2 * np.pi * np.cumsum(9 + 30 * b) / SR)) + .7 * np.sin(2 * np.pi * np.cumsum(70 + 90 * b) / SR) * b; e = np.zeros(n)
    for k in range(26): i = int((1 - (1 - k / 26) ** 1.6) * n * .92); c = casca(rng.uniform(500, 900) * (1 + k / 30), .06, .35 * k / 26); e[i:i + len(c)] += c[:n - i]
    salvar('bombardeiro_prepara', x + e, pico=-5)
    x = junta(.6, (0, grave(210, 90, .3, 14)), (0, sopro_f(.55, ((0, 2600), (.3, 1100), (1, 500)), ((0, 1), (.3, .6), (1, 0)), .9)), (0, casca(500, .1, .5))); salvar('brasa', x, pico=-6)
    es = [(rng.uniform(.05, 1.) ** 1.3, casca(rng.uniform(1200, 4200), .04, rng.uniform(.1, .4), 1.)) for _ in range(34)]; x = junta(1.6, (0, grave(130, 38, 1.2, 4.5, 1.3)), (0, sopro_f(1.2, ((0, 5200), (.15, 1300), (1, 180)), ((0, 1), (.1, .8), (1, 0)), .7, 0) * 1.2), *es); salvar('brasa_explode', espaco(satura(x, 1.5), .22, cauda=.8), pico=-2.5)
    salvar('farpa', junta(.22, (0, sopro_f(.2, ((0, 3000), (1, 900)), ((0, 1), (1, 0)), 1.6)), (0, casca(1700, .06, .5))), pico=-8); salvar('gosma_bate', junta(.5, (0, sopro_f(.35, ((0, 400), (.3, 1300), (1, 250)), ((0, 1), (.3, .6), (1, 0)), 2.2, 0)), (0, grave(170, 80, .3, 14)), *[(.05 + .05 * k, grave(420 + 90 * k, 260, .05, 40, .35)) for k in range(5)]), pico=-6)
def s_jogo():
    salvar('melhoria', espaco(junta(1.9, (0, luz(notas('D4 A4 G4 C5 D5'), 1.6, .10, .5)), *[(.10 * k, viola(m, 1.6, .7) * .45) for k, m in enumerate(notas('D4 A4 G4 C5 D5'))], (.42, coro([74, 78, 81], 1.4, .5, 'a', .2, 1., 5).mean(0) * .5)), .35, cauda=1.2), pico=-4)
    x = junta(3., (0, alfaia(1.)), (.28, alfaia(.7)), (.56, alfaia(1.)), (.56, metais(notas('D2 D3 A3'), 1.9, .9, .04, 1.2, 4, 1.).mean(0) * .9), (.56, cordas([38, 50, 51], 2., .8, .05, 1.4, 2200).mean(0)), (.1, sopro_f(.6, ((0, 300), (1, 2600)), ((0, 0), (.85, .5), (1, 0)), 1.1))); salvar('onda_comeca', espaco(x, .3, (('high', 32),), cauda=1.2), pico=-2.5)
    x = junta(3.2, *[(.16 * k, marimba(m, 1.8, .8) * .5 + viola(m, 1.8, .8) * .5) for k, m in enumerate(notas('D4 A4 G4 C5'))], (.64, cordas(notas('D3 A3 D4 F#4 A4 D5'), 2.4, .85, .05, 1.8, 3800).mean(0) * 1.2), (.64, luz(notas('D5 F#5 A5 D6'), 2.2, .05, .4)), (.64, alfaia(.9)), (.64, coro(notas('D4 F#4 A4'), 2.2, .7, 'a', .06, 1.6, 6).mean(0) * .5)); salvar('onda_vence', espaco(x, .35, cauda=1.3), pico=-3)
    salvar('golpe_chao', espaco(junta(1.5, (0, grave(95, 30, 1.3, 4., 1.5, 10)), (0, filt(branco(int(1.2 * SR)), 420) * np.exp(-T(1.2) * 6) * 2.2), (.03, folha(1.1, .3) * 1.3), (.01, casca(210, .4, .7, .8))), .25, (('high', 24),), cauda=.8), pico=-1.5)
    salvar('passo_menu', junta(.12, (0, marimba(79, .12, .4) * .8), (0, casca(1900, .03, .10, .3))), pico=-15, q=4); salvar('clique', junta(.35, (0, marimba(74, .35, .6)), (.05, marimba(81, .3, .5) * .7)), pico=-11, q=4)
    n = int(.4 * SR); t = np.arange(n) / SR; x = banda(branco(n), 1500, 7500) * (np.exp(-t * 90) + .7 * np.exp(-np.maximum(0, t - .11) * 80) * (t > .11)); salvar('foto', junta(.5, (0, x * .7), (0, casca(900, .1, .4)), (.11, casca(1200, .1, .4))), pico=-9, q=4)
def s_chefes():
    x = junta(.95, (0, sopro_f(.34, ((0, 500), (.7, 3800), (1, 1500)), ((0, 0), (.75, 1), (1, .1)), 1.5) * 1.3), (.20, casca(240, .5, 1.2, .8)), (.21, grave(170, 48, .6, 7, 1.2)), (.235, casca(520, .2, .6))); salvar('louva_golpe', espaco(x, .2, cauda=.6), pico=-2.5)
    x = junta(1.2, (0, casca(180, .4, 1., .4)), (0, grave(60, 130, .4, 7, .9, 14)), (.05, sopro_f(1., ((0, 300), (.35, 1700), (1, 250)), ((0, 0), (.25, 1), (1, 0)), .9) * 1.2)); salvar('louva_salto', espaco(x, .2, cauda=.6), pico=-3)
    n = int(1.9 * SR); t = np.arange(n) / SR; r = np.abs(np.sin(np.pi * np.cumsum(curva(n, ((0, 14), (.2, 34), (1, 20)))) / SR)) ** 3; x = junta(2.1, (0, folha(.5, 1.) * 1.8), (.02, banda(branco(n), 350, 5200) * r * curva(n, ((0, 0), (.08, 1), (.6, .7), (1, 0)))), (.02, satura(svf(_serra(curva(n, ((0, 90), (.15, 180), (1, 130))), 0.) + _serra(curva(n, ((0, 95), (.15, 191), (1, 137))), .4), 1100, 2.), 2) * curva(n, ((0, 0), (.1, .8), (1, 0))) * .8)); salvar('louva_asas', espaco(x, .25, cauda=.8), pico=-2.5)
    x = junta(.8, (0, sopro_f(.3, ((0, 300), (.7, 900), (1, 2200)), ((0, 0), (.8, 1), (1, 0)), 2.5)), (.26, sopro_f(.45, ((0, 2600), (.3, 900), (1, 300)), ((0, 1), (.4, .5), (1, 0)), 1.6, 0) * 1.1), (.26, grave(260, 90, .3, 12)), *[(.3 + .04 * k, grave(500 - 40 * k, 200, .05, 40, .3)) for k in range(7)]); salvar('lacraia_cospe', x, pico=-4)
    x = junta(2.2, *[(rng.uniform(0, .5), casca(rng.uniform(160, 700), .4, rng.uniform(.4, 1), .8)) for _ in range(14)], (.0, grave(120, 34, 1.8, 2.6, 1.3, 5)), (.3, folha(1.5, .4) * 1.4), (.55, grave(80, 30, 1.4, 4, 1.3)), (.5, luz(notas('D4 A4 D5'), 1.6, .1, .35))); salvar('chefe_cai', espaco(x, .35, cauda=1.3), pico=-1.5)
def s_urutau_outros():
    n = int(1.15 * SR); e = curva(n, ((0, 0), (.30, 1), (.55, .35), (1, 0)))  # penas de coruja: quase só ar e pressão
    x = svf(branco(n), 160 + 620 * e, .8, 0) * e * 1.4 + .9 * np.sin(2 * np.pi * np.cumsum(28 + 20 * e) / SR) * e + .12 * banda(branco(n), 1200, 4000) * e ** 3; salvar('urutau_asas', espaco(x, .25, (('high', 22),), cauda=.6), pico=-3)
    n = int(1.9 * SR); e = curva(n, ((0, 0), (.62, 1), (.72, .7), (1, 0))); f = curva(n, ((0, 2400), (.62, 900), (1, 160))); x = svf(branco(n), f, 2.6, 1) * e * 1.2 + .5 * svf(branco(n), f * .5, 1.5, 1) * e + .22 * np.sin(2 * np.pi * np.cumsum(f * .5) / SR) * e; salvar('urutau_mergulha', espaco(junta(2., (0, x), (1.18, grave(70, 28, .7, 5, 1.3))), .3, cauda=.9), pico=-2)
    # grito: o lamento rasgado ("seco, áspero, de pano rasgando")
    n = int(2.2 * SR); t = np.arange(n) / SR; p = curva(n, ((0, 84), (.10, 91), (.4, 87), (1, 72))) + deriva(n, 30, .25); f = hz(p); a = curva(n, ((0, 0), (.06, 1), (.55, .8), (1, 0))); r = 1 + .75 * np.sin(2 * np.pi * np.cumsum(62 + 14 * np.sin(2 * np.pi * 3 * t)) / SR); ph = 2 * np.pi * np.cumsum(f) / SR
    v = np.sin(ph + 1.4 * np.sin(ph * .5)) + .6 * np.sin(1.49 * ph) + .5 * np.sin(ph * .5) + .8 * filt(branco(n), 320) * 5 * np.sin(ph); x = satura(v * r * a * .8, 1.7) + .5 * banda(branco(n), 900, 5200) * a * r * .8 + .8 * svf(_serra(f / 8, 0.), 500, 1.2) * a; salvar('urutau_grito', espaco(x, .4, ((3400, -4, 1.), ('high', 40), ('low', 8500, 1)), ir=ir_mata(4., 2., 3.4, .8, .7, 4), cauda=2.4), pico=-1)

FAZ = dict(titulo=m_titulo, voo=m_voo, combate=m_combate, chefe=m_chefe, espreita=m_espreita, amanhecer=m_amanhecer, fim=m_fim, amb_vento=amb_vento, amb_folhas=amb_folhas, amb_breu=amb_breu, amb_grilos=amb_grilos, amb_sapos=amb_sapos, amb_vida=amb_vida, pontos=s_pontos,
    canto_longe=s_urutau_canto_longe, canto_medio=s_urutau_canto_medio, canto_perto=s_urutau_canto_perto, urutau=s_urutau_outros, lacos=s_lacos, tiros=s_tiros, impactos=s_impactos, heroi=s_heroi, flor=s_flor, mortes=s_mortes, ameacas=s_ameacas, jogo=s_jogo, chefes=s_chefes)
if __name__ == '__main__':
    import gerar_audio as G, audio_terras_musica, audio_terras_sons, audio_cerne  # as terras; a semente tem de ser a do módulo que elas usam
    semente = G.semente; FAZ = {**G.FAZ, **audio_terras_musica.FAZ, **audio_terras_sons.FAZ, **audio_cerne.FAZ}
    q = sys.argv[1:]
    if '--lista' in q: print(' '.join(FAZ)); sys.exit()
    for n in q or FAZ: semente(n); FAZ[n]()
    a = [f'{OUT}/{x}' for x in os.listdir(OUT) if x.endswith('.ogg')]; print(len(a), 'arquivos,', round(sum(map(os.path.getsize, a)) / 2 ** 20, 2), 'MB')
