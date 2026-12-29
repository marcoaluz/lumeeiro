"""O ambiente musical de cada terra (assets/audio/mus_calma*.ogg), pela música da ElevenLabs, e a emenda que faz dele um laço.

Uso:   python ferramentas/gerar_ambiente.py --listar          o que existe e o que falta
       python ferramentas/gerar_ambiente.py mata brejo        gera (GASTA CRÉDITO) só o que não tem bruto guardado, e emenda
       python ferramentas/gerar_ambiente.py --emenda          refaz só a emenda, de graça
O bruto fica em D:/DEV/lumeeiro/amostras-de-voz/ambiente-bruto (fora do projeto). Para gerar de novo uma terra, tire o bruto dela dali.
A chave ELEVENLABS_API_KEY vem do .env ou do ambiente. NUNCA a escreva em código, log ou relatório.
Licença (termos de música de 2026): jogo independente, até 500 mil dólares por jogo, pode em qualquer plano pago; acima disso, é outro contrato.
"""
import sys, os, re, json, subprocess, tempfile, urllib.request, urllib.error
import numpy as np
from scipy.io import wavfile
R = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); BRUTO = os.environ.get('AMBIENTE_BRUTO', 'D:/DEV/lumeeiro/amostras-de-voz/ambiente-bruto'); SEG = 92
CASA = ['cinematic ambient game score', 'D minor', 'slow, 54 bpm feel', 'beautiful and melancholic', 'quiet underlying tension', 'low sustained D drone', 'warm felt strings, close and intimate', 'soft wordless female voice humming very far away', 'lots of space and long natural reverb', 'instrumental, no lyrics', 'organic, recorded in a real hall', 'great production quality']
FORA = ['drum kit', 'electronic beat', 'synth lead', 'pop', 'trailer hits', 'sung words', 'cheerful', 'spoken voice', 'abrupt ending']
TERRAS = {
	'mata': ('a tiny firefly beetle alone in a gigantic night forest', ['wooden flute solo', 'nylon string guitar arpeggios', 'moonlit forest at night', 'Brazilian modal colour']),
	'brejo': ('a foggy swamp at night, dark water, something huge under the surface', ['clarinet in low register', 'soft marimba', 'murky and humid', 'bass clarinet drones']),
	'campo': ('a wide field of giant sunflowers and warm stones at the last light of the day, a predator in the grass', ['rustic fiddle, slow and lonely', 'ten string guitar viola caipira', 'open and golden', 'dry heat shimmer']),
	'gruta': ('a deep crystal cave, water drops, total darkness between the lights', ['glass harmonica', 'crystal singing bowls', 'celesta, sparse', 'cold and enormous', 'deep cave resonance']),
	'copa': ('above the clouds in the crown of the forest, moonlight and distant thunder', ['high violins, sustained and airy', 'harp', 'vast sky', 'slow swelling choir']),
	'cerne': ('inside the hollow heart of a dying ancient tree, an empty home where a family used to live', ['broken music box lullaby', 'solo cello', 'hollow wooden knocks far away', 'grief and dread'])}
PARTES = [(26, 'the place: sparse, almost silence, one lonely melody'), (34, 'the shadow: low strings descend chromatically, distant heartbeat pulse, unease grows'), (32, 'the memory: the melody returns warmer and tender, then settles back into the quiet drone')]
def arq(t): return f'{R}/assets/audio/mus_calma{"" if t == "mata" else "_" + t}.ogg'
def ff(): return os.environ.get('FFMPEG', 'ffmpeg')
def chave():
	k = os.environ.get('ELEVENLABS_API_KEY', '').strip()
	if not k:
		for l in open(R + '/.env', encoding='utf-8-sig'):
			m = re.match(r'\s*(?:export\s+)?ELEVENLABS_API_KEY\s*=\s*(.+)', l)
			if m: k = m[1].strip().strip('"\'')
	return k or sys.exit('Falta ELEVENLABS_API_KEY no .env')
def pede(caminho, d=None):
	q = urllib.request.Request('https://api.elevenlabs.io/v1/' + caminho, data=json.dumps(d).encode() if d else None, headers={'xi-api-key': chave(), 'Content-Type': 'application/json'})
	try: return urllib.request.urlopen(q, timeout=400).read()
	except urllib.error.HTTPError as e: sys.exit(f'A ElevenLabs recusou ({e.code}): {e.read()[:500].decode("utf8", "ignore")}')
def saldo(): d = json.loads(pede('user/subscription')); return d['character_limit'] - d['character_count']
def gera(t):
	lugar, jeito = TERRAS[t]; plano = {'chunks': [{'text': f'[{("Intro", "Middle", "Return")[i]}]', 'duration_ms': s * 1000, 'positive_styles': (CASA + jeito + [lugar] if i == 0 else jeito[:2] + CASA[1:6]) + [txt], 'negative_styles': FORA} for i, (s, txt) in enumerate(PARTES)]}
	antes = saldo(); x = pede('music?output_format=mp3_44100_128', {'composition_plan': plano, 'model_id': 'music_v2_5'}); open(f'{BRUTO}/{t}.mp3', 'wb').write(x); print(f'{t}: {len(x) // 1024} KB, gastou {antes - saldo()} créditos, sobram {saldo()}', flush=True)
def emenda(t, cruza=7.0, alvo=-21.0):
	"""Tira o silêncio das pontas e cruza o fim com o começo (potência constante): o laço não tem emenda."""
	from gerar_audio import lufs, limitar, db, SR
	with tempfile.TemporaryDirectory() as d:
		w = d + '/a.wav'; subprocess.run([ff(), '-y', '-loglevel', 'error', '-i', f'{BRUTO}/{t}.mp3', '-ar', str(SR), '-ac', '2', '-c:a', 'pcm_f32le', w], check=True); x = wavfile.read(w)[1].T.astype(float); j = SR // 10; e = np.sqrt((x[:, :x.shape[1] // j * j] ** 2).mean(0).reshape(-1, j).mean(1)); vivo = np.where(e > np.median(e) * .20)[0]; x = x[:, vivo[0] * j:(vivo[-1] + 1) * j]
		k = int(cruza * SR); u = np.linspace(0, np.pi / 2, k); y = x[:, :-k].copy(); y[:, :k] = y[:, :k] * np.sin(u) + x[:, -k:] * np.cos(u); y = limitar(y * db(alvo - lufs(y)), -1.5, True); wavfile.write(w, SR, y.T.astype(np.float32))
		subprocess.run([ff(), '-y', '-loglevel', 'error', '-i', w, '-map_metadata', '-1', '-c:a', 'libvorbis', '-q:a', '3', arq(t)], check=True); print(f'{t}: laço de {y.shape[1] / SR:.1f} s, {lufs(y):.1f} LUFS, {os.path.getsize(arq(t)) // 1024} KB', flush=True)
if __name__ == '__main__':
	q = [a for a in sys.argv[1:] if not a.startswith('--')]; os.makedirs(BRUTO, exist_ok=True)
	if '--listar' in sys.argv:
		for t in TERRAS: print(t, 'bruto' if os.path.exists(f'{BRUTO}/{t}.mp3') else 'sem bruto', 'pronta' if os.path.exists(arq(t)) else 'falta')
		sys.exit()
	for t in (q or list(TERRAS) if '--emenda' in sys.argv else q):
		if not os.path.exists(f'{BRUTO}/{t}.mp3'):
			if '--emenda' in sys.argv: continue
			gera(t)
		emenda(t)
