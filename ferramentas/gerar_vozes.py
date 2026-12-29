"""Opcional: grava a narração de Lumeeiro (um narrador só, do começo ao fim) com a ElevenLabs. O jogo usa os arquivos sozinho, sem mexer no código.
python ferramentas/gerar_vozes.py --voz ID_DA_VOZ
A chave ELEVENLABS_API_KEY vem do arquivo .env na raiz do projeto (que o git ignora). Se a variável de ambiente existir, ela vale mais.
Opções: --simular (só lista e conta caracteres)  --roteiro (escreve docs/ROTEIRO.md, para ler ou gravar)  --listar (mostra as vozes da conta)  --refazer
        --amostra 6 (grava só as 6 primeiras, para provar a voz antes de gastar crédito com o resto)
        --modelo eleven_v3 (mais expressivo e aceita direção de cena; o padrão é eleven_multilingual_v2, o mais estável)
        --ingles (a voz fala inglês, com as frases de data/narracao_en.json; a legenda continua em português)
        --contada CAMINHO (o jeito escolhido pelo dono: grava cada cena de uma vez, como história contada, guarda o bruto em CAMINHO e corta por frase. Pede numpy, scipy e soundfile.
                  Cena que já tem bruto não gasta de novo: apague o .wav dela para regravar)
        --cena NOMES (com --contada: só estas cenas, separadas por vírgula, inteiras. É o certo quando muda uma frase no meio de uma cena: a entonação corre junto)
                  Com --faltam, só grava as frases que ainda não têm arquivo: é o que se usa depois de mudar ou somar texto.)
        --pasta CAMINHO (grava em outro lugar; use nas amostras, para não deixar meia narração dentro do jogo)
A chave fica só no .env ou na variável de ambiente. NUNCA a escreva em código, log ou relatório."""
import hashlib,json,os,sys,urllib.request,urllib.error
R=os.path.join(os.path.dirname(os.path.abspath(__file__)),'..'); A=sys.argv[1:]
D=json.load(open(R+'/data/noite.json',encoding='utf-8')); 
# o roteiro inteiro, na ordem em que se ouve: (cena, frase, direção para a voz)
R_=[]; diz=lambda cena,l,d='': R_.extend((cena,str(x).replace('\n',' '),d) for x in l if x)
fr=lambda l: [x[1] for x in l]
E=D['terras']; F=D['falas']; M=D['mudas']
for i,pl in enumerate(D['abertura']): diz('Abertura',fr(pl),['calmo, com saudade','calmo, com saudade','calmo, com saudade','mais baixo, segredo','pausado, com peso','triste, sem chorar','triste, sem chorar','baixo','sóbrio','firme'][i])
diz('A Mata',D['conta'],'contando para crianças, perto do fogo'); diz('A Mata',F['canto']+[F['abre']]+F['passou']+[F['flor_caiu']],'sussurro')
diz('A Mata',[F['louva'][1],F['lacraia'][1],F['urutau'][1],F['final'][1],F['fuga'][1],*F['chefe_morre'].values()],'tenso'); diz('A Mata',D['final'],'o primeiro alívio, e a queda')
for k,(t,nome) in enumerate([('brejo','O Brejo'),('campo','O Campo de Sol'),('gruta','A Gruta das Teias'),('copa','A Copa'),('cerne','O Cerne')]):
    T=E[t]; diz('Troca de casca',[M[k]['fala']],'orgulho quieto'); diz(nome,fr(T['chegada']),'chegando a um lugar novo'); diz(nome,T['conta'],'perto, contando'); diz(nome,[T['perigo'],*T['passou']],'sussurro')
    diz(nome,[T['arena'][1],T['chefe'][1],*T['chefe_fase']],'tenso'); diz(nome,[T['chefe_morre'],*T['fim']],'alívio')
    if 'cena' in T: diz('Resgate do Pisco' if t=='gruta' else 'O rapto',fr(T['cena']),'terno, devagar' if t=='gruta' else 'da calma ao susto')
C=E['cerne']; diz('A luta final',C['refaz'],'grave'); diz('A decisão',C['escolha']['fala'],'quase parando'); diz('A decisão',C['escolha']['nao'],'com um meio sorriso'); diz('Última luz',fr(C['sacrificio']),'firme, crescendo')
for k,d in [('clarao','silêncio em volta, pausado'),('adeus','a mata conta a despedida da família; terno, quase um sussurro em "O último voltou"'),('seiva','olhando para cima'),('manha','aliviado, claro'),('mata','sorrindo'),('estatua','orgulho, com humor leve em "grande demais"'),('ovo','ternura; a última frase sem pressa'),('nome','a última do jogo: baixinho, quase no ouvido')]: diz('Final',fr(D['epilogo'][k]),d)
diz('Pisco ajuda',['O Pisco segurou ele no ar.'],'aliviado'); diz('Caiu',D['mortes'],'sem pena, com carinho')
# a guia ensina durante o jogo; os vigilantes têm uma cena curta antes da luta; o Rei é a última volta da história
for k,(t,nome) in enumerate([('brejo','O Brejo'),('campo','O Campo de Sol'),('gruta','A Gruta das Teias'),('copa','A Copa'),('cerne','O Cerne')]): diz('Guia, '+nome,[x for x in E[t]['dicas'].values() if '[' not in x],'ensinando, perto do ouvido')
diz('Guia',D['guia']['dicas'].values(),'ensinando, perto do ouvido'); diz('Guia, na luta',[x for l in D['guia']['sempre'].values() for x in l],'ensinando, com pressa mansa')
for c,pls in D['vigias'].items(): diz('Os vigilantes',[x[1] for pl in pls for x in pl],'tenso')
for pl,d in zip(C['rei'],['triste, sem chorar','sussurro','terno, uma lembrança de cada vez','terno, crescendo','firme, antiga, a mata inteira falando']): diz('O Besouro Rei',fr(pl),d)
diz('O Besouro Rei',[C['golpe'][1]],'firme, antiga, a mata inteira falando')
vistos=set(); R_=[x for x in R_ if not (x[1] in vistos or vistos.add(x[1]))]; falas=[x[1] for x in R_]
# --ingles: a voz fala inglês (data/narracao_en.json) e a legenda segue em português. O arquivo leva o nome da frase em português, que é o que o jogo procura.
EN=json.load(open(R+'/data/narracao_en.json',encoding='utf-8')) if '--ingles' in A else {}; falta=[t for t in falas if t not in EN] if EN else []; dito=lambda t: EN.get(t,t)
if falta: sys.exit('Sem tradução em data/narracao_en.json: '+' | '.join(falta))
if '--roteiro' in A: # escreve docs/ROTEIRO.md: o texto inteiro, na ordem, com a direção de cada trecho
    o=['# Lumeeiro: roteiro da narração','','Uma voz só, de mulher, grave e sussurrada: o espírito da mata. É a guia de quem joga. Quando conta a história, fala do besouro na terceira pessoa; quando ensina e avisa, fala direto com quem joga. Antiga, calma, perto do ouvido. Não é parente dele: a mãe é só uma lembrança que ela conta. No Cerne, com ele caído, ela diz quem é: "Eu sou a mata".','',f'{len(falas)} frases, {sum(map(len,falas))} caracteres. Os textos moram em `data/noite.json`; mudou lá, rode `python ferramentas/gerar_vozes.py --roteiro` de novo.','']; ant=None
    for c,t,d in R_:
        if c!=ant: o+=['',f'## {c}','']; ant=c; dant=None
        if d!=dant and d: o+=['',f'*{d}*','']; dant=d
        o+=[f'- {t}']
    open(R+'/docs/ROTEIRO.md','w',encoding='utf-8').write('\n'.join(o)+'\n'); print('docs/ROTEIRO.md escrito')
if '--simular' in A:
    for t in falas: print('-',dito(t))
print(f'{len(falas)} falas, {sum(len(dito(t)) for t in falas)} caracteres')
if '--simular' in A or '--roteiro' in A: sys.exit()
def do_env(nome): # variável de ambiente primeiro, depois o .env; aceita aspas, "export" e comentários
    if os.environ.get(nome,'').strip(): return os.environ[nome].strip()
    try: linhas=open(R+'/.env',encoding='utf-8-sig').read().splitlines()
    except OSError: return ''
    for l in linhas:
        k,_,v=l.strip().removeprefix('export ').partition('=')
        if k.strip()==nome: v=v.strip(); return v[1:-1] if len(v)>1 and v[0]==v[-1] and v[0] in '"\'' else v.split(' #')[0].strip()
    return ''
K=do_env('ELEVENLABS_API_KEY') or sys.exit('Falta ELEVENLABS_API_KEY no arquivo .env, na raiz do projeto.')
def api(c,d=None):
    q=urllib.request.Request('https://api.elevenlabs.io/v1/'+c,data=json.dumps(d).encode() if d else None,headers={'xi-api-key':K,'Content-Type':'application/json'})
    try: return urllib.request.urlopen(q,timeout=120).read()
    except urllib.error.HTTPError as e: sys.exit(f'ElevenLabs {e.code}: {e.read().decode()[:400]}')
if '--listar' in A:
    for v in json.loads(api('voices'))['voices']: print(v['voice_id'],v['name'],v.get('labels'))
    sys.exit()
if '--faltam' in A: R_=[x for x in R_ if not os.path.exists(f"{R}/assets/vozes/{hashlib.md5(x[1].encode()).hexdigest()[:10]}.ogg")]; print(len(R_),'frases novas,',sum(len(dito(x[1])) for x in R_),'caracteres')
if '--cena' in A: so=A[A.index('--cena')+1].split(','); R_=[x for x in R_ if x[0] in so]; print(len(R_),'frases nestas cenas,',sum(len(dito(x[1])) for x in R_),'caracteres')
if '--so-conta' in A: sys.exit()
if '--contada' in A: import narracao_contada; narracao_contada.faz(R_,dito,api,A[A.index('--voz')+1],A[A.index('--contada')+1],R+'/assets/vozes'); sys.exit()
voz=A[A.index('--voz')+1] if '--voz' in A else sys.exit('Escolha a voz com --voz ID (veja as opções com --listar).')
PV=A[A.index('--pasta')+1] if '--pasta' in A else R+'/assets/vozes'; os.makedirs(PV,exist_ok=True)
modelo=A[A.index('--modelo')+1] if '--modelo' in A else 'eleven_multilingual_v2'; v3='multilingual' not in modelo
# direção de cena para os modelos que entendem etiquetas entre colchetes
ETIQ=[('sussurro','[whispers]'),('segredo','[whispers]'),('SE REVELA','[softly, voice breaking]'),('saudade','[wistful]'),('triste','[sad]'),('tenso','[tense]'),('grave','[serious]'),('terno','[gently]'),('ternura','[gently]'),('sorri','[warmly]'),('orgulho','[warmly]'),('alívio','[relieved]'),('aliviado','[relieved]'),('devagar','[slowly]')]
if '--amostra' in A: R_=R_[:int(A[A.index('--amostra')+1])]
for i,(cena,t,d) in enumerate(R_):
    alvo=f"{PV}/{hashlib.md5(t.encode()).hexdigest()[:10]}.mp3"
    if os.path.exists(alvo) and '--refazer' not in A: continue
    c={'text':dito(t),'model_id':modelo,'voice_settings':{'stability':.5 if v3 else .55,'similarity_boost':.75,'style':.25}}
    if v3: c['text']=next((e+' ' for p,e in ETIQ if p in d),'')+dito(t)
    else: # as frases vizinhas da mesma cena dão continuidade à entonação
        if i>0 and R_[i-1][0]==cena: c['previous_text']=dito(R_[i-1][1])
        if i+1<len(R_) and R_[i+1][0]==cena: c['next_text']=dito(R_[i+1][1])
    b=api(f'text-to-speech/{voz}?output_format=mp3_44100_128',c)
    open(alvo,'wb').write(b); print(f'{i+1}/{len(R_)}',t[:50])
print('Pronto. Abra o projeto no Godot uma vez para importar os áudios.')
