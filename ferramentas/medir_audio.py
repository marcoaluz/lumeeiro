"""Mede o que o ouvido não pôde conferir: emendas, contagem de amostras, afinação, canto do Urutau, cansaço dos sons repetidos e a mistura gravada
por testes/som_teste.tscn.  Uso: python3 ferramentas/medir_audio.py [pasta com Master.wav, Musica.wav...] [terra]
     --so-mistura: só a gravação; --familias: só o volume percebido de cada efeito como o jogo o toca (arquivo + dB de som.gd)."""
import os, re, subprocess, sys
import numpy as np
sys.dont_write_bytecode = True; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import gerar_audio as g, audio_terras as at
SR = g.SR
def le(n):
    c = f'{g.OUT}/{n}.ogg'; k = int(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'stream=channels', '-of', 'csv=p=0', c], capture_output=True, text=True).stdout.strip().strip(','))
    return np.frombuffer(subprocess.run(['ffmpeg', '-v', 'error', '-i', c, '-f', 'f32le', '-'], capture_output=True).stdout, np.float32).reshape(-1, k).T.astype(float)
def dB(x): return 20 * np.log10(np.sqrt((np.asarray(x) ** 2).mean()) + 1e-9)
def f0(x, a, b, jan=4096, passo=1024):
    """Trajetória da altura por FFT com pico parabólico."""
    w = np.hanning(jan); r = []; N = jan * 4; fr = np.fft.rfftfreq(N, 1 / SR); m = (fr > a) & (fr < b)
    for i in range(0, len(x) - jan, passo):
        S = np.abs(np.fft.rfft(x[i:i + jan] * w, N)); k = max(1, np.argmax(S * m)); y0, y1, y2 = np.log(S[k - 1:k + 2] + 1e-12); r.append((i / SR, (k + .5 * (y0 - y2) / (y0 - 2 * y1 + y2 + 1e-12)) * SR / N, 20 * np.log10(S[k] * 2 / w.sum() + 1e-9)))
    return np.array(r)
def lacos():
    print('LAÇOS  nome, amostras, salto na emenda / salto típico (p99.9), nível dos 50 ms antes e depois')
    ns = [f[:-4] for f in sorted(os.listdir(g.OUT)) if f.endswith('.ogg') and (f.startswith(('mus_', 'amb_', 'zumb', 'vento', 'asas', 'lacraia_corre', 'teiu_corre', 'teiu_cava', 'aranha_passos', 'mariposa_bebe', 'fatuo', 'breu_passos', 'breu_corre', 'breu_devora')) and not re.search('amanhecer|chegada|final|queda|resgate|sacrificio|epilogo', f))]
    for n in ns:
        x = le(n); d = np.abs(np.diff(x, axis=1)); s = np.abs(x[:, 0] - x[:, -1]).max(); q = np.quantile(d, .999); k = int(.05 * SR); print(f'  {n:22s} {x.shape[1]:8d}  {s / q:5.2f}   {dB(x[:, -k:]):6.1f} {dB(x[:, :k]):6.1f}' + ('   <-- VER' if s > 1.3 * q else ''))
def afinacao():
    print('AFINAÇÃO (cents, fundamental medido contra o temperado)'); g.semente('af')
    for nome, f, ms in (('viola', lambda m: g.viola(m, 2.5, .7), (38, 45, 50, 57, 62, 69, 74, 81)), ('marimba', lambda m: g.marimba(m, 1.5, .7), (50, 62, 74, 86)), ('baixo', lambda m: g.baixo(m, 1.5, .8, False), (33, 38, 45)), ('flauta', lambda m: g.flauta([(0, 2., m, .8)], 2.4, vib=0), (62, 74, 86)), ('rabeca', lambda m: g.rabeca([(0, 2., m, .8)], 2.4, vib=0), (50, 62, 74)), ('cordas', lambda m: g.cordas([m], 2.5, vib=0).mean(0), (38, 57, 74)), ('metais', lambda m: g.metais([m], 2.).mean(0), (38, 50, 62)), ('coro', lambda m: g.coro([m], 2.5, vib=0).mean(0), (50, 62, 74)),
        ('clarinete', lambda m: at.clarinete([(0, 2., m, .8)], 2.4, vib=0), (50, 62, 74)), ('fagote', lambda m: at.fagote([(0, 2., m, .8)], 2.4, vib=0), (38, 50, 62)), ('harpa', lambda m: at.harpa(m, 2.), (38, 62, 86)), ('pizz', lambda m: at.pizz([m], 1.5).mean(0), (38, 50, 62)), ('taça', lambda m: at.taca(m), (62, 74, 86)), ('sino', lambda m: at.sino(m), (50, 62, 74)), ('vidro', lambda m: at.vidro([m], 2.).mean(0), (62, 74, 86)), ('PÓLEN', lambda m: np.pad(le('polen').mean(0), (int(.3 * SR), SR)), (74,))):
        r = []
        for m in ms: x = f(m); x = x[int(.35 * SR):int(1.35 * SR)]; N = 2 ** 19; S = np.abs(np.fft.rfft(x * np.hanning(len(x)), N)); fr = np.arange(len(S)) * SR / N; h = g.hz(m); k = (fr > h * .94) & (fr < h * 1.06); r.append(1200 * np.log2((fr[k] * S[k] ** 2).sum() / (S[k] ** 2).sum() / h))
        print(f'  {nome:8s}', ' '.join(f'{c:+5.1f}' for c in r))
def urutau():
    print('URUTAU (ave real: 539 a 1296 Hz, dominante 1036 Hz, 3 a 6 notas em 3,3 s, caindo em altura e volume)')
    for n, est, seco in (('longe', 1.0, lambda: g.garganta(1.0, 0, .05)), ('medio', 1.12, lambda: g.garganta(1.12, .28, .09)), ('perto', 1.32, lambda: g.garganta(1.32, .85, .15, 1.15, .5))):
        g.semente('canto_' + n); x = seco(); r = f0(x, 420, 1500); t = 0; o = []
        for m, _, _, d, _, p in g.CANTO:
            a = r[(r[:, 0] >= t * est + .02) & (r[:, 0] < (t + d) * est - .09)]; o.append(f'{a[:, 1].max():.0f}>{a[-1, 1]:.0f}Hz {a[:, 2].max():.0f}dB'); t += d + p
        S = np.abs(np.fft.rfft(x)) ** 2; fr = np.fft.rfftfreq(len(x), 1 / SR); b = lambda u, v: 10 * np.log10(S[(fr >= u) & (fr < v)].sum() / S.sum()); y = le('urutau_canto_' + n)
        print(f'  {n:6s} voz {len(x) / SR:.1f} s | ' + ' | '.join(o) + f' | dominante {fr[np.argmax(S * (fr > 420))]:.0f} Hz | 200-450 Hz {b(200, 450):.1f} dB | cauda 2 s depois: {dB(y[:, int((len(x) / SR + 1.5) * SR):int((len(x) / SR + 2.5) * SR)]) - dB(y):.1f} dB')
def cansaco():
    print('SONS REPETIDOS: centro espectral, fração de energia de 2,5 a 6 kHz, duração até -30 dB')
    for n in ('tiro_1', 'tiro_2', 'tiro_3', 'recolhe', 'impacto_1', 'impacto_casca_1', 'asas', 'batimento', 'vespa_prepara', 'dano'):
        x = le(n).mean(0); S = np.abs(np.fft.rfft(x)) ** 2; f = np.fft.rfftfreq(len(x), 1 / SR); e = np.sqrt(np.convolve(x ** 2, np.ones(220) / 220, 'same')); k = np.nonzero(e > e.max() * .0316)[0][-1]; print(f'  {n:16s} {(S * f).sum() / S.sum():6.0f} Hz  {100 * S[(f > 2500) & (f < 6000)].sum() / S.sum():5.1f}%  {k / SR * 1000:5.0f} ms')
def familias():
    """O que chega ao ouvido: LUFS do arquivo + dB da tabela E/L. Fora da faixa da família ganha uma seta."""
    s = open(os.path.join(g.OUT, '..', '..', 'scripts', 'som.gd')).read(); F = {}
    for n, d, k in re.findall(r'"(\w+)": \[(-?[\d.]+), [\d.]+, [\d.]+, \d+(?:, [\d.]+, (\d+))?\]', s): k = int(k or 1); F[n] = np.mean([g.lufs(le(n if k == 1 else f'{n}_{i + 1}')) for i in range(k)]) + float(d)
    print('FAMÍLIAS (LUFS como o jogo toca, de perto)')
    for nome, r, a, b in (('mortes', 'morte_', -32, -18), ('luzes', 'polen|corrente|casulo|estrela|lume|escudo|cura|melhoria|terra_nova|espreita', -32, -15), ('flores', r'\w*_acende$|flor_mae', -18, -10), ('sapo', 'sapo|papo', -24, -14), ('teiú', 'teiu|cauda', -27, -15), ('Tecelã', 'aranha_|vidro|vagalumes|teia', -30, -15), ('mariposa e céu', 'mariposa|raio|trovao|gaviao|sombra', -28, -15), ('louva, lacraia, urutau', 'louva|lacraia|urutau', -27, -11), ('prepara e ataca', r'\w+_(prepara|ataca|jato|pula|nuvem)$', -29, -19), ('Breu', 'breu_', -27, -10), ('Pisco e filhotes', 'pisco_|filhote', -37, -17), ('casca, âmbar e poderes', 'muda_|ambar|chifre|raio_luz|espinhos', -30, -16), ('cenas', 'explosao|floresce|estatua|gaiola|lanterna', -28, -9), ('zumbidos e laços', 'zumbido|fatuo', -38, -28), ('soltos', 'pt_', -40, -26)):
        x = {n: v for n, v in F.items() if re.match(r, n)}; print(f'  {nome}: ' + ', '.join(f'{n} {v:.0f}' + ('' if a <= v <= b else ' <-- VER') for n, v in sorted(x.items(), key=lambda q: q[1])))
TERRA = ((4, 12, 'chegada'), (18, 23, 'fim da chegada'), (24, 28, 'voo'), (28, 30.5, 'pólen'), (31.5, 34.5, 'rasante'), (36.5, 40, 'combate leve'), (40, 45, 'combate médio'), (46, 50, 'combate cheio')) + tuple((51 + 2.1 * k, 53 + 2.1 * k, f'golpe {k + 1}') for k in range(7)) + ((67, 71, 'flor'), (72, 76, 'voo depois'))
def mistura(p, terra=''):
    from scipy.io import wavfile
    B = {}
    for n in ('Master', 'Musica', 'Efeitos', 'Ambiente', 'Canto'): sr, x = wavfile.read(f'{p}/{n}.wav'); B[n] = x.T.astype(float) / 32768
    print('MISTURA gravada no motor,', sr, 'Hz; nível RMS por trecho (dBFS), pico do Master em dBFS'); print('   trecho s        Master  Musica Efeitos Ambiente Canto   LUFS   pico')
    for a, b, r in TERRA if terra else ((1, 4, 'exploração'), (4.5, 7, 'rasante'), (9, 13, 'combate leve'), (13, 18, 'combate médio'), (18, 22.8, 'combate cheio'), (23, 25, 'nova'), (25, 27.8, 'combate cheio'), (29, 35, 'canto médio'), (36, 39.8, 'silêncio'), (41, 48, 'canto perto'), (51.5, 56, 'flor')):
        s = slice(int(a * sr), int(b * sr)); print(f'   {a:4.1f} a {b:4.1f}  ' + ' '.join(f'{dB(B[n][:, s]):7.1f}' for n in B) + f'  {g.lufs(B["Master"][:, s]):6.1f} {20 * np.log10(np.abs(B["Master"][:, s]).max() + 1e-9):6.1f}  {r}')
    if terra: return
    M, E = B['Musica'], B['Efeitos']; s = slice(int(18 * sr), int(22.8 * sr))
    for u, v in ((60, 250), (250, 1000), (1000, 2500), (2500, 6000), (6000, 12000)): print(f'   combate cheio {u:5d}-{v:5d} Hz: música {dB(g.banda(M[:, s], u, v)):6.1f}  efeitos {dB(g.banda(E[:, s], u, v)):6.1f}')
    d = np.abs(np.diff(B['Master'][0])); o = []
    for _ in range(6): k = int(d.argmax()); o.append(f'{d[k]:.3f} em {k / sr:.2f} s'); d[max(0, k - sr // 2):k + sr // 2] = 0
    print('   maiores degraus de amostra no Master:', ', '.join(o))
if __name__ == '__main__':
    if '--familias' in sys.argv: familias(); sys.exit()
    if '--so-mistura' not in sys.argv: lacos(); afinacao(); familias(); urutau(); cansaco()
    p = [a for a in sys.argv[1:] if a[0] != '-']
    if p: mistura(*p[:2])
