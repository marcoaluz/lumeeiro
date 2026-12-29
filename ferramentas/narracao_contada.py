"""A narração como história contada: a ElevenLabs grava uma cena inteira por vez (a entonação corre de uma frase para a outra) e aqui ela é cortada
frase por frase, pelos tempos de cada letra, encorpada e gravada em assets/vozes. Quem chama é gerar_vozes.py --contada. O eco não entra no arquivo: mora no
barramento "Voz" de scripts/som.gd, para a cauda atravessar uma frase para a outra."""
import base64,hashlib,json,os,wave
from concurrent.futures import ThreadPoolExecutor
import numpy as np, soundfile as sf
from scipy.signal import butter,sosfilt,sosfiltfilt,lfilter,resample_poly
TX=24000; SAI=48000
ETIQ=[('DESPEDE','[tenderly, almost a whisper, voice breaking]'),('ensinando','[softly, guiding, close to the ear]'),('lembrança','[tenderly, remembering]'),('sussurro','[whispers]'),('segredo','[whispers]'),('SE REVELA','[softly, voice breaking]'),('saudade','[wistful]'),('triste','[sorrowful]'),('crianças','[softly, telling an old story by the fire]'),('contando','[softly, telling an old story]'),('chegando','[slowly, with wonder]'),('tenso','[ominous]'),('grave','[slowly, ominous]'),('ternura','[gently]'),('terno','[gently, slowly]'),('meio sorriso','[wry]'),('sorri','[warmly]'),('orgulho','[quietly proud]'),('alívio','[relieved, slowly]'),('aliviado','[relieved, slowly]'),('susto','[calm, then rising dread]'),('quase parando','[very slowly, solemn]'),('firme','[resolute, epic]'),('silêncio','[slowly, solemn]'),('olhando','[in awe]'),('carinho','[gently]')]
def letras(t):
    """só letras e números, sem o que está entre colchetes: é assim que o texto pedido casa com o que foi falado"""
    o=[]; d=0
    for i,c in enumerate(t):
        if c=='[': d+=1
        elif c==']': d-=1
        elif d==0 and c.isalnum(): o.append((c.lower(),i))
    return o
def takes(R):
    g=[]; junto={'A decisão':'O fim da luta','A luta final':'O fim da luta','Última luz':'O fim da luta','Pisco ajuda':'Caiu'} # frase solta demais sai sem fôlego: as cenas curtas vão juntas
    for c,t,d in R:
        c=junto.get(c,c); x=next((x for x in reversed(g) if x[0]==c),None)
        if x is None or sum(len(y[0]) for y in x[1])>800: x=(c,[]); g.append(x)
        x[1].append((t,d))
    return g
def texto(fr,dito):
    o='';ant=None
    for t,d in fr:
        e=next((e for p,e in ETIQ if p in d),''); o+=('\n\n' if o else '')+(e+' ' if e and d!=ant else '')+dito(t); ant=d
    return o
def corpo(x):
    """peso de narrador: tira o ronco, engorda o grave, abre um pouco o ar e segura os picos"""
    f=lambda k,w,t: butter(k,w,t,fs=TX,output='sos')
    x=sosfiltfilt(f(2,65,'high'),x); x=x+.42*sosfilt(f(1,190,'low'),x)+.18*sosfilt(f(1,3800,'high'),x)
    e=np.sqrt(lfilter([.0012],[1,-.9988],x*x)+1e-9); alto=np.percentile(e,90); x=x*np.minimum(1,(np.maximum(e,1e-6)/(alto*.7))**-.45)
    v=np.sqrt(np.mean(x[e>alto*.25]**2)); return np.tanh(x*(.115/v)*1.05)*.97
def corta(x,al,fr,dito):
    """[(frase, começo, fim)] em segundos; o corte cai no silêncio mais longo entre uma frase e a outra"""
    L=letras(''.join(al['characters'])); s=al['character_start_times_seconds']; e=al['character_end_times_seconds']; k=0; T=[]
    for t,_ in fr:
        q=[c for c,_i in letras(dito(t))]; assert [c for c,_i in L[k:k+len(q)]]==q,('não casou',dito(t)); T.append((s[L[k][1]],e[L[k+len(q)-1][1]])); k+=len(q)
    h=TX//100; r=np.sqrt(np.convolve(x*x,np.ones(h*2)/(h*2),'same'))[::h]; piso=max(.004,np.percentile(r,12)*1.6); dur=len(x)/TX
    def vao(a,b):
        a=max(0,int(a*100)); b=min(len(r),max(a+2,int(b*100))); m=(0,(a+b)//2,(a+b)//2); i=a
        while i<b:
            j=i
            while j<b and r[j]<piso: j+=1
            if j-i>m[0]: m=(j-i,i,j)
            i=max(j,i+1)
        return m[1]/100,m[2]/100,m[0]/100
    V=[vao(0,T[0][0]+.2)]+[vao(T[i][1]-.25,T[i+1][0]+.25) for i in range(len(T)-1)]+[vao(T[-1][1]-.2,dur)]; o=[]
    for i,(t,_) in enumerate(fr):
        a=max(0,V[i][1]-.06); b=min(dur,V[i+1][0]+.22 if V[i+1][2]>.3 else (V[i+1][0]+V[i+1][1])/2)
        o.append((t,a,b)); 
        if V[i][2]<.12 and i>0: print('   corte apertado:',dito(t)[:60])
    return o
def grava(a,b):
    w=wave.open(a,'wb'); w.setnchannels(1); w.setsampwidth(2); w.setframerate(TX); w.writeframes(b); w.close()
def faz(R,dito,api,voz,bruto,saida):
    os.makedirs(bruto,exist_ok=True); os.makedirs(saida,exist_ok=True); G=list(enumerate(takes(R)))
    nome=lambda fr: f"{bruto}/{hashlib.md5(chr(10).join(t for t,_ in fr).encode()).hexdigest()[:10]}" # o bruto leva o nome do texto: mudar uma cena não embaralha as outras
    def pede(x):
        i,(c,fr)=x; b=nome(fr)
        if os.path.exists(b+'.wav'): return
        d=json.loads(api(f'text-to-speech/{voz}/with-timestamps?output_format=pcm_24000',{'text':texto(fr,dito),'model_id':'eleven_v3','voice_settings':{'stability':.5,'similarity_boost':.75}}))
        json.dump(d['alignment'],open(b+'.json','w')); grava(b+'.wav',base64.b64decode(d['audio_base64'])); print('gravado',i,c,flush=True)
    with ThreadPoolExecutor(3) as e: list(e.map(pede,G))
    tot=0;K=0
    for i,(c,fr) in G:
        b=nome(fr); w=wave.open(b+'.wav'); x=np.frombuffer(w.readframes(w.getnframes()),'<i2')/32768; y=corpo(x)
        for t,p,q in corta(x,json.load(open(b+'.json')),fr,dito):
            z=y[int(p*TX):int(q*TX)].copy(); n=min(len(z)//4,int(.012*TX)); m=min(len(z)//4,int(.09*TX)); z[:n]*=np.linspace(0,1,n); z[-m:]*=np.linspace(1,0,m)**2
            if not .5<len(z)/TX<.6+len(dito(t))*.19: print(f'   duração estranha {len(z)/TX:.1f} s:',dito(t)[:70])
            sf.write(f"{saida}/{hashlib.md5(t.encode()).hexdigest()[:10]}.ogg",resample_poly(z,2,1),SAI,format='OGG',subtype='VORBIS',compression_level=.35); tot+=len(z)/TX; K+=1
    print(f'{K} frases, {tot/60:.1f} min de voz')
