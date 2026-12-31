class_name Fase
extends Noite
## A regra das cinco terras novas (brejo, campo, gruta, copa, cerne) por cima da regra da noite: sementes que fogem, correntes de pólen, teias, estrelas cadentes,
## uma espreita diferente em cada lugar, cinco chefes, a entrega do lume e, no Cerne, a decisão final. Chame Mapa.troca(m) antes de criar.
var T := {}; var terra := 1; var aneis: Array[Dictionary] = []; var raios: Array[Dictionary] = []; var nuvens: Array[Dictionary] = []; var trilha := {}; var teias: Array[bool] = []; var vibra := 0.0; var baixo := 0.0; var temporal := 16.0; var festa := 0.0; var entrega := 0.0; var _solto := false; var _dep: Array = []
const ALTO_TEIU: Array[float] = [3.6, 3.7, 3.6, 3.3, 3.2, 3.1, 3.0, 3.0, 2.9, 2.4, 1.9, 1.5, 1.2, 1.0, 0.8, 0.7]; const ELO := 2.53; const PES := {"gafanhoto": 0.93, "aranhinha": 0.52, "barata": 0.28, "aleluia": 0.4}
const DONO := ["", "sapo", "teiu", "aranha", "mariposa", "breu"]
var solto := false; var esc := {}; var recusas := 0; var ult := 0.0; var solta := 0.0; var breu_t := 0.0
func _init(d: Dictionary, dificuldade := 1, semente := 0) -> void:
	super(d, dificuldade, semente); terra = Mapa.mundo; T = d.terras[Mapa.NOMES[terra]]; u_espera = 1e9; preciso = 3 if terra != Mapa.CERNE else 1
	for i in MapaTerras.teias().size(): teias.append(true)
	for s in sementes: s["base"] = s.pos; s["solta"] = terra != Mapa.GRUTA; s["queda"] = -1.0; s["t"] = _rg.randf() * 9.0
	_volta = chao(Mapa.INICIO, 4.0); h.pos = _volta
## traz das fases anteriores as melhorias e a contagem
func herda(m: Dictionary, conta := {}) -> void:
	evolui_de(conta)
	for k: String in m: for i in int(m[k]): _aplica(k)
	h.vida = h.vida_max; h.lume = h.lume_max; tempo = float(conta.get("tempo", 0.0)); mortes = int(conta.get("mortes", 0)); derrotados = int(conta.get("derrotados", 0)); melhor_seq = int(conta.get("melhor", 0))
## bichos mais fortes a cada terra, para acompanhar as melhorias
func nasce(tipo: String, p: Vector3, elite := false) -> void: super(tipo, p, elite); var b: Dictionary = bichos[-1]; b.vida *= 1.35 + 0.42 * terra; b.vida_max = b.vida; b.cd *= 0.65
## no Cerne o Pisco está preso; só volta a voar com o herói depois que a gaiola quebra
func pisco_aqui() -> bool: return super() and (terra != Mapa.CERNE or solto)
func arena(alt := 0.0) -> Vector3: return chao(Mapa.ARENA, alt)
func _tabela() -> Array: return T.ondas[mini(nf - 1, n_acesas())]
func _plano(v: Vector3) -> float: return Vector2(v.x, v.z).length()
func _seg(p: Vector3, a: Vector3, b: Vector3) -> float: var ab := b - a; return p.distance_to(a + ab * clampf((p - a).dot(ab) / maxf(0.001, ab.length_squared()), 0, 1))
func _na_roda(p: Vector3, raio := 34.0, alt := 0.0) -> Vector3: return chao(Mapa.ARENA + (Vector2(p.x, p.z) - Mapa.ARENA).limit_length(raio), alt)
func _pressa(f: int) -> float: return float(RITMO.get(chefe.tipo, 1.0)) * [1.25, 1.0, 0.86][dific] * [1.0, 0.88, 0.76][clampi(f - 1, 0, 2)] * lerpf(1.05, 0.9, _grau())
func _empurra(c: Vector3, r: float) -> void:
	var d: Vector3 = h.pos - c; var l := d.length(); if l < r and l > 0.01: h.pos = c + d / l * r

## o peso da mão de cada chefe, acertado com testes/dureza_teste.gd para a jornada subir sempre
## a vida a mais de cada chefe das terras, para o golpe especial não encurtar a luta
const FOLEGO := {"sapo": 1.05, "teiu": 1.15, "aranha": 1.75, "mariposa": 1.6, "breu": 1.35}
const RITMO := {"aranha": 0.68, "mariposa": 0.62, "breu": 0.84} # quanto menor, menos tempo para respirar entre um golpe e outro
const PESO := {"sapo": 0.72, "teiu": 1.45, "aranha": 2.4, "mariposa": 2.5, "breu": 1.45}
func machuca(dano: float, de: Vector3, forca := 9.0) -> bool: return super(dano * (1.0 + 0.13 * terra) * (float(PESO[chefe.tipo]) if chefe != null else (aperto(1) if u.is_empty() else 1.0)), de, forca)
# ---------------------------------------------------------------- passo
func passo(i: Dictionary) -> void:
	if etapa == Etapa.ESCOLHA: _escolha(i); return
	if etapa == Etapa.VENCIDA and terra >= Mapa.GRUTA: # daqui em diante quem conta é a cena
		ev.clear(); h.t += DT; festa = minf(1.0, festa + DT / 2.0); h.vel = Vector3.ZERO; h.vida = h.vida_max; return
	if etapa == Etapa.VENCIDA:
		ev.clear(); h.t += DT; festa = minf(1.0, festa + DT / 12.0); h.vida = h.vida_max; h.lume = h.lume_max; h.aceso = true; h.brilho = move_toward(h.brilho, 1.0, DT)
		var a: float = h.t * 0.35; var alvo := arena(11.0 + festa * 16.0) + Vector3(cos(a), 0, sin(a)) * lerpf(9.0, 17.0, festa); h.vel = (h.vel as Vector3).lerp((alvo - h.pos).limit_length(11.0), 0.03); h.pos += h.vel * DT; h.mira = (h.vel as Vector3).normalized() if h.vel.length() > 0.5 else h.mira; _colide_heroi(); return
	if h.get("enrolado", 0.0) > 0.0:
		h.enrolado -= DT; if i.get("investir", false): h.enrolado = 0.0; h.inv_cd = 0.0; _dep.append(["teia_rompe", h.pos, Vector3.UP, 0.6])
	super(i); ev.append_array(_dep); _dep.clear()
	if etapa in [Etapa.MORTO, Etapa.MELHORIA]: return
	_anda_aneis(); _anda_raios(); _anda_nuvens(); _teias_no_caminho()
	if etapa == Etapa.LUME: _lume(i)
	if etapa == Etapa.ULTIMA: _ultima(i)
	elif etapa == Etapa.REI: _rei(i)
	if terra == Mapa.BREJO and Mapa.molhado(h.pos.x, h.pos.z) and h.pos.y < 2.2 and _plano(h.vel) > 13.0 and int(h.t * 60.0) % 5 == 0: _e("gotejo", Vector3(h.pos.x, 0.05, h.pos.z), h.vel.normalized())
func _anda_aneis() -> void:
	if _meio: return
	for a in aneis:
		a.r += a.vel * DT; if a.get("bateu", false): continue
		var d: Vector3 = h.pos - a.pos; var toca: bool = absf(d.length() - a.r) < 1.6 if a.esfera else absf(_plano(d) - a.r) < 1.9 and h.pos.y - Mapa.altura(h.pos.x, h.pos.z) < 4.2
		if not toca: continue
		if a.get("breu", false): # não fere quase nada: apaga a lanterna
			if h.inv <= 0.0 and h.imune <= 0.3: a["bateu"] = true; h.cego = 2.4; h.lume *= 0.35; machuca(a.dano, a.pos, 8.0); _e("breu_cega", h.pos)
		elif h.imune <= 0.0 or h.esq > 0.0: a["bateu"] = true; machuca(a.dano, a.pos, 17.0)
	aneis = aneis.filter(func(a: Dictionary) -> bool: return a.r < a.max)
func _anel(p: Vector3, vel: float, ate: float, dano: float, esfera: bool) -> void: aneis.append({"id": _novo(), "pos": p, "r": 2.0, "vel": vel, "max": ate, "dano": dano, "esfera": esfera})
func _raio(p: Vector3, espera_: float, dano := 21.0) -> void: raios.append({"id": _novo(), "pos": chao(Vector2(p.x, p.z)), "t": 0.0, "dur": espera_, "r": 3.4, "dano": dano}); _e("raio_avisa", p)
func _anda_raios() -> void:
	if _meio: return
	for r in raios:
		r.t += DT; if r.t >= r.dur and not r.has("caiu"): r["caiu"] = true; _e("raio_cai", r.pos); if _plano(h.pos - r.pos) < r.r + 0.5 and h.pos.y < r.pos.y + 70.0: machuca(r.dano, r.pos + Vector3.UP * 3.0, 16.0)
	raios = raios.filter(func(r: Dictionary) -> bool: return not r.has("caiu"))
func _anda_nuvens() -> void:
	for q in nuvens:
		q.t -= DT; q.vel = (q.vel as Vector3) * 0.985; q.pos += (q.vel as Vector3 + Vector3.DOWN * 0.5) * DT; q.pos.y = maxf(q.pos.y, Mapa.altura(q.pos.x, q.pos.z) + 1.5)
		if q.t > 0.4 and h.pos.distance_to(q.pos) < 3.2: h.lume = maxf(0.0, h.lume - 14.0 * DT); if machuca(9.0, q.pos, 7.0): q.t = minf(q.t, 0.5)
	nuvens = nuvens.filter(func(q: Dictionary) -> bool: return q.t > 0.0)
## avisos na superfície para a tela: onde e em quanto tempo o golpe cai
func lista_marcas() -> Array:
	var l: Array = []; for r in raios: l.append({"pos": r.pos, "r": r.r, "k": r.t / r.dur, "tipo": "raio"})
	if not u.is_empty() and u.get("passo", "") == "tocaia": l.append({"pos": u.pos, "r": 7.0, "k": u.k, "tipo": "bolha"})
	if chefe != null:
		match String(chefe.acao):
			"nada", "sob": l.append({"pos": chao(Vector2(chefe.pos.x, chefe.pos.z)), "r": 8.0, "k": chefe.k, "tipo": "bolha"})
			"salto", "bote": if chefe.has("para") and chefe.tipo != "teiu": l.append({"pos": chefe.para, "r": 8.5, "k": chefe.k, "tipo": "sombra"})
			"cai": if chefe.has("para") and chefe.k < 0.9: l.append({"pos": chefe.para, "r": 9.5, "k": chefe.k / 0.86, "tipo": "sombra"})
			"ferrao": if chefe.k < 0.56: l.append({"pos": chefe.ponta, "r": 5.0, "k": chefe.k / 0.54, "tipo": "queda"})
			"varre": if chefe.k < 0.35: l.append({"pos": chao(Vector2(chefe.pos.x, chefe.pos.z)), "r": 30.0, "k": chefe.k / 0.35, "tipo": "queda"})
			"fio": if chefe.k > 0.25: l.append({"pos": chao(Vector2(chefe.pos.x, chefe.pos.z)), "r": 7.5, "k": (chefe.k - 0.25) / 0.75, "tipo": "queda"})
	return l
func _estoura(t: Dictionary) -> void:
	match String(t.tipo):
		"teia": t.t = 0; _e("teia_gruda", t.pos); if h.pos.distance_to(t.pos) < 2.3 and machuca(t.get("dano", 5.0), t.pos, 3.0): h["enrolado"] = 2.8
		"jato": t.t = 0; _e("respingo", t.pos, Vector3.UP, 0.45); if h.pos.distance_to(t.pos) < 2.4: machuca(t.get("dano", 12.0), t.pos, 12.0)
		_: super(t)

# ---------------------------------------------------------------- caminho da fase
func objetivo() -> Vector3:
	match etapa:
		Etapa.FINAL: return arena(9.0)
		Etapa.LUME: return arena(11.0 if terra == Mapa.COPA else 2.2 if terra == Mapa.GRUTA else 9.0)
		Etapa.ULTIMA, Etapa.REI: return (chefe.pos as Vector3) + Vector3.UP * 5.0
		Etapa.CHEFE: if chefe != null and chefe.acao == "devora": return (chefe.pos as Vector3) + Vector3.UP * 6.0
	if not trilha.is_empty(): return trilha.pts[mini(trilha.n, trilha.pts.size() - 1)]
	if terra == Mapa.COPA and etapa == Etapa.VOO and pegas < preciso:
		var k := semente_perto(); if k >= 0 and sementes[k].queda < 0.0: return (sementes[k].base as Vector3) + Vector3.UP * 6.0
	return super()
func _livre_de_corrente() -> bool: return trilha.is_empty()
func semente_perto() -> int:
	var m := -1; var d := 1e9
	for k in sementes.size(): if sementes[k].tem: var l: float = (sementes[k].base as Vector3).distance_to(h.pos); if l < d: d = l; m = k
	return m
func _sementes() -> void:
	if not trilha.is_empty(): _segue_trilha()
	elif terra == Mapa.CAMPO: _adianta_trilha()
	for k in sementes.size():
		var s: Dictionary = sementes[k]; if not s.tem: continue
		s.t += DT; var l: float = (s.pos as Vector3).distance_to(h.pos)
		if l < 38.0 and not _guarda.has(k) and u.is_empty() and trilha.is_empty() and bichos.size() < 3 and terra != Mapa.GRUTA: _guardas(k, s.pos)
		match terra:
			Mapa.BREJO: _fatuo(s, l)
			Mapa.COPA: _estrela(s, l)
			Mapa.GRUTA: if not s.solta: l = 99.0; if not teias[k]: s.solta = true
		if l > 2.1 or not trilha.is_empty(): continue
		s.tem = false
		if terra == Mapa.CAMPO: _faz_trilha(k)
		else: _pegou(s.pos)
func _guardas(k: int, p: Vector3) -> void:
	_guarda[k] = true; var g: Array = T.guardas[mini(T.guardas.size() - 1, n_acesas())]
	for j in g.size(): var a := j * TAU / g.size() + k; nasce(g[j], Mapa.colide(p + Vector3(cos(a) * 10, 4, sin(a) * 10), 1.6)[0])
func _pegou(p: Vector3) -> void: pegas += 1; h.lume = minf(h.lume_max, h.lume + 30); h.vida = minf(h.vida_max, h.vida + 12); _e("semente", p, Vector3.UP, pegas)
## brejo: o fogo-fátuo dança em volta do lugar dele e foge de quem chega devagar
func _fatuo(s: Dictionary, l: float) -> void:
	var b: Vector3 = s.base; var alvo := b + Vector3(sin(s.t * 0.7) * 6.0, sin(s.t * 1.3) * 1.4, cos(s.t * 0.53) * 6.0); var v := (alvo - (s.pos as Vector3)).limit_length(1.0) * 6.0
	s["folego"] = clampf(float(s.get("folego", 1.0)) + (DT * 0.30 if l > 15.0 else -DT * 0.30), 0.0, 1.0) # foge uns três segundos e cansa
	if l < 15.0 and h.aceso: var f: Vector3 = (s.pos as Vector3) - h.pos; f.y *= 0.2; v = f.normalized() * lerpf(3.0, 11.5, smoothstep(0.0, 0.25, s.folego)) + (b - s.pos) * 0.5 * float(s.folego)
	s["vel"] = (s.get("vel", Vector3.ZERO) as Vector3).lerp(v, 0.06); var p: Vector3 = s.pos + (s.vel as Vector3) * DT; p.y = clampf(p.y, Mapa.altura(p.x, p.z) + 1.6, b.y + 6.0); s.pos = Mapa.colide(p, 1.0)[0]
## copa: a estrela cai do alto quando você chega perto; se perder, cai outra
func _estrela(s: Dictionary, l: float) -> void:
	var b: Vector3 = s.base
	if s.queda < 0.0:
		s.pos = b + Vector3(26, 99, -20); var perto := (b - (h.pos as Vector3)).length() < 62.0; s.queda = s.queda + DT if perto and s.queda < -0.02 else (0.0 if perto else -0.6)
		if perto and s.queda >= -0.02: s.queda = 0.0; _e("estrela_cai", s.pos, Vector3.DOWN)
		return
	s.queda += DT; var k := clampf(s.queda / 2.6, 0, 1)
	if k < 1.0: s.pos = (b + Vector3(26, 99, -20)).lerp(b + Vector3.UP * 9.0, 1.0 - pow(1.0 - k, 1.6))
	else: s.pos = s.pos + Vector3(sin(s.t * 1.1) * 2.2, -1.5, cos(s.t * 0.9) * 2.2) * DT; if s.pos.y < Mapa.altura(s.pos.x, s.pos.z) + 1.2: s.queda = -4.0; _e("estrela_some", s.pos)
	if l < 2.1: s.queda = 0.0
## campo: tocar na gota de sol solta uma corrente de pólen; siga-a sem perder o ritmo
var _rumo := {} # a busca da gota mais próxima, feita aos poucos: traçar tudo no toque congelava o jogo por até 160 ms
func _adianta_trilha() -> void:
	var k := semente_perto(); if k < 0 or (sementes[k].base as Vector3).distance_to(h.pos) > 90.0: return
	if _rumo.get("k", -1) != k or _rumo.get("na", -1) != n_acesas(): _rumo = {"k": k, "na": n_acesas(), "s": _busca_trilha(k)}
	else: Mapa.busca_anda(_rumo.s, 24)
func _busca_trilha(k: int) -> Dictionary:
	var de: Vector3 = sementes[k].base; var fl := Vector2.ZERO; var md := 1e9
	for j in nf: if not acesas[j] and Mapa.FLORES[j].distance_to(Vector2(de.x, de.z)) < md: md = Mapa.FLORES[j].distance_to(Vector2(de.x, de.z)); fl = Mapa.FLORES[j]
	var ida := (fl - Vector2(de.x, de.z)).normalized().rotated(0.7 if k % 2 else -0.7) * 105.0; return Mapa.busca(de, Mapa.colide(chao((Vector2(de.x, de.z) + ida).limit_length(Mapa.RAIO - 20.0), 13.0), 2.0)[0], 5000)
func _faz_trilha(k: int) -> void:
	var s: Dictionary = _rumo.s if _rumo.get("k", -1) == k and _rumo.get("na", -1) == n_acesas() else _busca_trilha(k); _rumo = {}; Mapa.busca_anda(s, 5000)
	var de: Vector3 = sementes[k].base; var rota := PackedVector3Array(); rota.append(de); rota.append_array(Mapa.busca_rota(s)); var pts: Array[Vector3] = []; var falta := 11.0
	for j in rota.size() - 1:
		var a := rota[j]; var b := rota[j + 1]; var L := a.distance_to(b); var x := falta
		while x < L and pts.size() < 14: pts.append(a.lerp(b, x / L)); x += 8.5
		falta = x - L
	var ante := de
	for j in pts.size(): # sobe e desce em onda, sem entrar em nada e sem passar por trás de nada
		var p: Vector3 = Mapa.colide(pts[j] + Vector3.UP * (sin(j * 0.75) * 3.2 + 1.0), 1.5)[0]; pts[j] = p if Mapa.ve(ante, p) else Mapa.colide(pts[j], 1.0)[0]; ante = pts[j]
	trilha = {"pts": pts, "n": 0, "pegos": 0, "t": 0.0, "k": k}; _e("corrente_comeca", de)
func _segue_trilha() -> void:
	var pts: Array = trilha.pts; trilha.t += DT
	for j in range(trilha.n, mini(pts.size(), trilha.n + 3)):
		if (pts[j] as Vector3).distance_to(h.pos) < 3.0: trilha.n = j + 1; trilha.pegos += 1; trilha.t = 0.0; h.lume = minf(h.lume_max, h.lume + 3.0); _e("polen", pts[j], Vector3.UP, trilha.pegos); break
	if trilha.pegos > 0: h.rasante = maxf(h.rasante, 0.62)
	if trilha.n >= pts.size():
		var bom: bool = trilha.pegos >= pts.size() * 0.7; var k: int = trilha.k; trilha.clear()
		if bom: _e("corrente_completa", h.pos); _pegou(h.pos)
		else: sementes[k].tem = true; _e("corrente_perdida", h.pos)
	elif trilha.t > (3.4 if trilha.pegos > 0 else 5.0): sementes[trilha.k].tem = true; trilha.clear(); _e("corrente_perdida", h.pos)
## gruta: teia inteira segura quem passa; a investida (ou o clarão) rasga
func _teias_no_caminho() -> void:
	if terra != Mapa.GRUTA: return
	var lt := MapaTerras.teias()
	for i in lt.size():
		if not teias[i]: continue
		var q: Dictionary = lt[i]; var d: Vector3 = h.pos - (q.c as Vector3); var ao := d.dot(q.n); if d.length() > q.r + 1.5: if h.nova < 0.9 or d.length() > 15.0: continue
		if (absf(ao) < 1.3 and h.inv > 0.0) or h.nova > 0.9:
			teias[i] = false; vibra += 0.3; _e("teia_rasga", q.c, q.n, i); if i < sementes.size() and not _guarda.has(i): _guardas(i, q.c)
		elif absf(ao) < 0.7 and h.get("enrolado", 0.0) <= 0.0 and h.imune <= 0.0: h["enrolado"] = 2.4; h.vel = (h.vel as Vector3) * 0.2; vibra += 0.4; _e("teia_gruda", h.pos); h.imune = 0.3
func _flor_vencida() -> void: quedas = 0; acesas[flor] = true; _e("flor_acende", centro_flor(), Vector3.UP, flor); h.vida = minf(h.vida_max, h.vida + h.vida_max * 0.5); h.lume = h.lume_max; _oferece()
func _oferece() -> void:
	var l: Array = (dados.melhorias + dados.melhorias2).filter(func(m: Dictionary) -> bool: return tem(m.id) < (1 if m.id == "sombra" else 2) and (m.id != "companheira" or mudas >= 4)); var novas := l.filter(func(m: Dictionary) -> bool: return tem(m.id) == 0 and m in dados.melhorias2)
	for i in range(l.size() - 1, 0, -1): var j := _rg.randi() % (i + 1); var x: Variant = l[i]; l[i] = l[j]; l[j] = x
	opcoes = l.slice(0, 3); if not novas.is_empty() and not opcoes.any(func(m: Dictionary) -> bool: return m in novas): opcoes[0] = novas[_rg.randi() % novas.size()]
	if opcoes.is_empty():
		etapa = Etapa.VOO; flor = -1
		if n_acesas() == nf: _comeca_final()
	else: etapa = Etapa.MELHORIA; _e("oferta", h.pos)
func _comeca_final() -> void: etapa = Etapa.FINAL; u.clear(); flor = -1; chefe = null; exposto = 0; var d := (Mapa.INICIO - Mapa.ARENA).normalized(); _volta = Mapa.colide(chao(Mapa.ARENA + d * 58.0, 12.0), 1.0)[0]; _e("final", arena(10))
func _urutau_final() -> void: # no caminho da arena: o chefe acorda quando você chega
	if _plano(h.pos - arena()) < 40.0: _comeca_chefe(DONO[terra])
func renascer() -> void:
	aneis.clear(); raios.clear(); nuvens.clear(); if not trilha.is_empty(): sementes[trilha.k].tem = true
	trilha.clear(); h["enrolado"] = 0.0; h.queima = 0.0; breu_t = 0.0; solto = false; for k in nf: apagada[k] = false
	baixo = 0.0; vibra = 0.0; _aviso_chefe = 0.0; super(); u_espera = 1e9
func _lume(i: Dictionary) -> void:
	var p := objetivo(); var l: float = h.pos.distance_to(p)
	if terra == Mapa.COPA: # a última entrega é com calma: segure para dar a luz à Flor-Mãe
		entrega = minf(1.0, entrega + DT / 3.2) if l < 13.0 and i.get("interagir", false) else maxf(0.0, entrega - DT * 0.5); if entrega < 1.0: return
	elif l > (3.0 if terra != Mapa.GRUTA else 4.5): return
	festa = 0.0; etapa = Etapa.VENCIDA; for k in nf: abert[k] = 1.0
	bichos.clear(); tiros.clear(); _e("lume_da_terra", p)
func pode_entregar() -> bool: return terra == Mapa.COPA and etapa == Etapa.LUME and h.pos.distance_to(objetivo()) < 13.0

# ---------------------------------------------------------------- a espreita de cada terra
func _ameaca_alvo() -> float:
	if terra == Mapa.CERNE: return 0.0 if chefe == null else (0.25 if chefe.fase == 1 else 0.5) + (0.3 if chefe.acao in ["apaga", "some", "cai"] else 0.0)
	if chefe != null: return {"sapo": 0.12, "teiu": 0.0, "aranha": 0.3, "mariposa": 0.2}[chefe.tipo] + (0.45 if chefe.fase == 3 and chefe.tipo in ["aranha", "mariposa"] else 0.0) + (0.3 if chefe.acao in ["olhos", "fio", "nada"] else 0.0)
	if u.is_empty(): return 0.0
	return {"tocaia": 0.6, "surge": 0.9, "mergulha": 0.4, "grita": 0.45, "ronda": 0.55 + 0.3 * exposto, "bica": 1.0, "vai": 0.1, "desce": 0.5, "sente": 0.6 + 0.3 * exposto, "bote": 1.0, "sobe": 0.3}.get(u.passo, 0.0)
func _espreita() -> void:
	if demo: return
	var calmo := etapa == Etapa.VOO and bichos.is_empty() and trilha.is_empty() and not flor_perto() and n_acesas() < nf
	if u.is_empty():
		if etapa != Etapa.CHEFE: exposto = maxf(0, exposto - DT)
		match terra:
			Mapa.BREJO:
				baixo = baixo + DT if calmo and Mapa.molhado(h.pos.x, h.pos.z) and h.pos.y < 9.0 else maxf(0.0, baixo - DT * 0.4); if baixo > 7.0 and n_acesas() + pegas > 0: baixo = -26.0; u = {"tipo": "sapo", "passo": "tocaia", "acao": "some", "pos": Vector3(h.pos.x, 0, h.pos.z), "dir": Vector3.FORWARD, "olhar": Vector3.FORWARD, "t": 0.0, "k": 0.0, "dur": 1.55, "abertura": false}; _e("bolhas", u.pos)
			Mapa.CAMPO:
				temporal -= DT if calmo and n_acesas() >= 1 else 0.0; if temporal <= 0.0: temporal = _rg.randf_range(34, 52); u = {"tipo": "gaviao", "passo": "grita", "acao": "", "pos": h.pos + Vector3(60, 0, 40), "dir": Vector3.FORWARD, "t": 0.0, "k": 0.0, "dur": 2.8, "abertura": false}; _e("gaviao_grita", h.pos + Vector3(20, 50, 10))
			Mapa.GRUTA:
				if vibra >= 1.0 and calmo and n_acesas() >= 1: vibra = 0.0; _tecela_desce()
			Mapa.COPA:
				temporal -= DT if calmo and n_acesas() >= 1 else 0.0; if temporal <= 0.0: temporal = _rg.randf_range(17, 27); _e("trovao_longe", h.pos + Vector3(0, 40, -60)); for i in 5 + dific: _raio((h.pos as Vector3) + (h.vel as Vector3) * (0.9 + i * 0.32) + Vector3(_rg.randf_range(-7, 7), 0, _rg.randf_range(-7, 7)), 1.25 + i * 0.34)
		return
	u.t += DT; u.k = clampf(u.t / u.dur, 0, 1); var d: Vector3 = h.pos - u.pos; var fim: bool = u.t >= u.dur
	match String(u.passo):
		"tocaia":
			if u.k < 0.72: var v := Vector3(d.x, 0, d.z); u.pos += v.limit_length(1.0) * 19.0 * DT; u.pos.y = 0.0
			if not Mapa.molhado(u.pos.x, u.pos.z): u.clear(); return
			if fim: _u_passo("surge", "surge", 1.5); u.dir = Vector3(d.x, 0, d.z).normalized() if _plano(d) > 0.5 else Vector3.FORWARD; _e("respingo", u.pos, Vector3.UP, 1.6); _e("sapo_salto", u.pos)
		"surge":
			if u.k > 0.16 and u.k < 0.5 and not u.get("fez", false) and _plano(d) < 7.0 and h.pos.y < 13.0: u["fez"] = true; machuca(26.0, u.pos, 24.0)
			if fim: _u_passo("mergulha", "mergulha", 1.3); _e("sapo_mergulha", u.pos)
		"mergulha": if fim: _e("espreita_passou", h.pos); u.clear()
		"grita": u.pos = u.pos.lerp(h.pos, 0.012); if fim: _u_passo("ronda", "", 8.5)
		"ronda": # a sombra do gavião procura: entre no capim ou embaixo de uma flor
			var a: float = u.t * 0.9; var alvo: Vector3 = h.pos + Vector3(cos(a), 0, sin(a)) * lerpf(24.0, 7.0, exposto); var v := (alvo - (u.pos as Vector3)) * 0.05; u.pos += v; if v.length() > 0.02: u.dir = v.normalized()
			escondido = coberto(); exposto = clampf(exposto + (-DT / 1.4 if escondido else DT / (2.9 - 0.45 * dific)), 0, 1)
			if exposto >= 1.0: _u_passo("bica", "", 0.95); _e("gaviao_mergulha", h.pos + Vector3.UP * 30)
			elif fim: _u_passo("vai", "", 2.5); _e("espreita_passou", h.pos); h.lume = minf(h.lume_max, h.lume + 25)
		"bica":
			if u.k < 0.75: u.pos = u.pos.lerp(h.pos, 0.2)
			if fim: _e("golpe_chao", chao(Vector2(u.pos.x, u.pos.z)), Vector3.UP, 1.6); if _plano(d) < 5.5 and not coberto(): h.imune = 0.0 if h.inv <= 0 else h.imune; machuca(34.0, u.pos + Vector3.UP * 6, 26.0)
			if fim: exposto = 0; _u_passo("vai", "", 2.5)
		"vai": u.pos += (u.dir as Vector3) * 38.0 * DT; if fim: u.clear()
		"desce": u.pos = (u.alto as Vector3).lerp(u.baixo, smoothstep(0, 1, u.k)); if fim: _u_passo("sente", "fio", 7.5); _e("aranha_espia", u.pos)
		"sente": # ela não vê: sente o ar mexer
			var mexe := smoothstep(4.0, 11.0, (h.vel as Vector3).length()) + (0.8 if h.atirando else 0.0) + (1.5 if h.inv > 0 else 0.0); escondido = mexe < 0.15; exposto = clampf(exposto + (mexe * DT / (1.25 - 0.2 * dific) if mexe >= 0.15 else -DT / 1.8), 0, 1); u.dir = Vector3(d.x, 0, d.z).normalized() if _plano(d) > 0.5 else u.dir
			if exposto >= 1.0: u["de"] = u.pos; u["para"] = h.pos; _u_passo("bote", "bote", 0.85); _e("aranha_bote", u.pos)
			elif fim: u["de"] = u.pos; _u_passo("sobe", "fio", 2.4); _e("espreita_passou", h.pos); h.lume = minf(h.lume_max, h.lume + 25)
		"bote":
			if u.k < 0.6: u.para = h.pos
			u.pos = (u.de as Vector3).lerp(u.para, u.k * u.k); if fim: if h.pos.distance_to(u.pos) < 5.5: h.imune = 0.0 if h.inv <= 0 else h.imune; machuca(32.0, u.pos, 22.0)
			if fim: exposto = 0; u["de"] = u.pos; _u_passo("sobe", "fio", 2.2)
		"sobe": u.pos = (u.de as Vector3).lerp(u.alto, u.k * u.k); if fim: u.clear()
func _u_passo(p: String, a: String, dur: float) -> void: u.passo = p; u.acao = a; u.t = 0.0; u.k = 0.0; u.dur = dur
func _tecela_desce() -> void:
	var ida := (objetivo() - (h.pos as Vector3)); ida.y = 0; var p := Vector2(h.pos.x, h.pos.z) + Vector2(ida.x, ida.z).normalized() * 19.0; if p.length() > Mapa.RAIO - 30: p = p.limit_length(Mapa.RAIO - 30)
	var t := Mapa.teto(p.x, p.y); var c := Mapa.colide(Vector3(p.x, clampf(h.pos.y + 4.0, Mapa.altura(p.x, p.y) + 9.0, t - 12.0), p.y), 3.0); u = {"tipo": "aranha", "passo": "desce", "acao": "fio", "pos": Vector3(p.x, t + 6.0, p.y), "alto": Vector3(p.x, t + 6.0, p.y), "baixo": c[0], "ancora": Vector3(p.x, t, p.y), "cima": Vector3.UP, "dir": -ida.normalized(), "luz": 0.5, "t": 0.0, "k": 0.0, "dur": 2.6, "abertura": false}; _e("aranha_fio", c[0])
## abrigo do gavião: rente ao chão (dentro do capim) ou com alguma coisa por cima
func coberto() -> bool:
	if h.pos.y - Mapa.altura(h.pos.x, h.pos.z) < 2.3: return true
	for k in 9: if (Mapa.colide(h.pos + Vector3.UP * (2.0 + k * 3.2), 1.0)[1] as Vector3).length() > 0.01: return true
	return false

# ---------------------------------------------------------------- bichos de chão e nuvem
func _bicho_proprio(b: Dictionary, alvo: Vector3, d: Vector3, l: float, na_flor: bool) -> bool:
	if not b.tipo in ["aleluia", "gafanhoto", "aranhinha", "barata"]: return false
	var tp: Dictionary = TIPOS[b.tipo]; var sup := Mapa.altura(b.pos.x, b.pos.z) + float(PES[b.tipo])
	if b.tipo == "aleluia":
		if b.acao == "atordoado": b.k += DT / b.dur; if b.k >= 1: b.acao = "voa"
		var v := d / l * float(tp.vel) * (1.0 if h.aceso or na_flor else 0.25) + Vector3(sin(b.t * 3.1 + b.fase), sin(b.t * 4.3 + b.fase * 2.0) * 0.7, cos(b.t * 2.7 + b.fase)) * 9.0; b.vel = (b.vel as Vector3).lerp(v, 0.045)
		if b.cd <= 0.0 and b.pos.distance_to(h.pos) < 1.3: b.cd = 1.4; b.vel = -d / l * 12.0; machuca(tp.dano, b.pos, 3.0)
		elif b.cd <= 0.0 and na_flor and l < 3.5: b.cd = 1.6; flor_vida -= 0.5; _e("flor_dano", b.pos)
	else:
		if b.acao == "voa":
			b.vel = (b.vel as Vector3).lerp((d / l * float(tp.vel) * 1.4 if l > 26.0 else Vector3.ZERO) + Vector3.DOWN * 9.0, 0.05)
			if b.pos.y <= sup + 0.3: b.acao = "chao"; b.k = 0; b.cd = _rg.randf_range(0.5, 1.4)
		elif b.acao == "atordoado":
			b.k += DT / b.dur; b.vel = b.vel * 0.94 + Vector3.DOWN * 20.0 * DT; if b.k >= 1: b.acao = "voa"
		elif b.acao == "chao":
			var rumo := Vector3(d.x, 0, d.z).normalized(); var longe: float = {"gafanhoto": 0.0, "aranhinha": 0.35, "barata": 0.6}[b.tipo]; b.vel = (b.vel as Vector3).lerp(rumo * float(tp.vel) * longe * (1.0 if l > 9.0 else -0.4), 0.1); b.pos.y = lerpf(b.pos.y, sup, 0.3)
			if b.cd <= 0.0 and (_atacando() < 4 + dific + terra / 2 or l > 30.0): b.acao = "prepara"; b.k = 0.0; b.dur = {"gafanhoto": 0.6, "aranhinha": 0.5, "barata": 0.7}[b.tipo] * [1.3, 1.0, 0.85][dific]; b["longe"] = b.tipo == "barata" and l > 9.0 or b.tipo == "aranhinha" and l > 8.0 and _rg.randf() < 0.65; _e("prepara_" + b.tipo, b.pos, rumo, b.id)
		elif b.acao == "prepara":
			b.k += DT / b.dur; b.vel *= 0.8; b.pos.y = lerpf(b.pos.y, sup, 0.3); b["mirou"] = d / l
			if b.k >= 1.0:
				if b.longe:
					b.acao = "ataca"; b.k = 0.0; b.dur = 0.45; var n := (2 if terra == 1 else 3) if b.tipo == "barata" else 1
					for s in n: var tv := clampf(l / 30.0, 0.35, 1.5); var pp: Vector3 = alvo + (h.vel as Vector3 * tv * 0.55 if not na_flor else Vector3.ZERO) + Vector3(_rg.randf_range(-1, 1), 0, _rg.randf_range(-1, 1)) * s * 1.8; tiros.append({"id": _novo(), "tipo": "jato" if b.tipo == "barata" else "teia", "pos": b.pos + Vector3.UP, "vel": (pp - b.pos) / tv + Vector3.UP * 7.5 * tv, "t": 4.0, "dano": 11.0 if b.tipo == "barata" else 6.0})
					_e("barata_jato" if b.tipo == "barata" else "aranha_teia", b.pos, d / l)
				else:
					b.acao = "pula"; b.k = 0.0; var alc := minf(l, 27.0 if b.tipo == "gafanhoto" else 17.0); var tv := clampf(alc / 27.0, 0.45, 1.0); b.dur = tv * 1.6; var pp: Vector3 = b.pos + d / l * alc + (h.vel as Vector3 * tv * 0.5 if not na_flor else Vector3.ZERO); b.vel = (pp - b.pos) / tv + Vector3.UP * 13.0 * tv; b["acertou"] = false; _e(b.tipo + "_pula", b.pos, d / l)
		elif b.acao == "ataca":
			b.k += DT / b.dur; b.vel *= 0.9
			if b.k >= 1.0: b.acao = "chao"; b.k = 0.0; b.cd = _rg.randf_range(1.4, 2.8) * [1.4, 1.0, 0.75][dific] * aperto(2)
		elif b.acao == "pula":
			b.k += DT / b.dur; b.vel += Vector3.DOWN * 26.0 * DT
			if not b.get("acertou", false):
				if b.pos.distance_to(h.pos) < tp.raio * b.escala + 0.8: b["acertou"] = true; machuca(tp.dano * (1.5 if b.elite else 1.0), b.pos, 12.0)
				elif na_flor and l < 3.8: b["acertou"] = true; flor_vida -= 2.2 * [0.6, 1.0, 1.4][dific]; _e("flor_dano", b.pos)
			if b.vel.y < 0.0 and b.pos.y <= sup + 0.4: b.acao = "chao"; b.k = 0.0; b.vel = Vector3.ZERO; b.cd = _rg.randf_range(0.7, 1.9) * [1.4, 1.0, 0.75][dific] * aperto(2); _e("pousa", b.pos)
	for o in bichos:
		if o.id != b.id: var s: Vector3 = b.pos - o.pos; var q := s.length_squared(); if q < 6.0 and q > 0.001: b.vel += s / q * 0.35
	b.pos += b.vel * DT; var c := Mapa.colide(b.pos, minf(tp.raio * 0.8, float(PES[b.tipo]) - 0.02)); b.pos = c[0]; var n: Vector3 = c[1]; if n.length() > 0.01 and b.acao != "chao": n = n.normalized(); var vn: float = (b.vel as Vector3).dot(n); if vn < 0: b.vel -= n * vn
	var fr: Vector3 = b.vel.normalized() if b.acao == "pula" and b.vel.length() > 1.0 else d / l; if b.acao in ["chao", "prepara"]: fr.y *= 0.3; fr = fr.normalized()
	b.dir = (b.dir as Vector3).slerp(fr, 0.14).normalized() if (b.dir as Vector3).dot(fr) > -0.98 else (b.dir as Vector3).rotated(Vector3.UP, 0.2); return true

# ---------------------------------------------------------------- chefes: o que é comum
func _comeca_chefe(tipo: String) -> void:
	etapa = Etapa.CHEFE; _aviso_chefe = 1.0; flor = -1; bichos.clear(); var c := arena(); var v: float = float(T.chefe_vida) * float(FOLEGO.get(tipo, 1.0)) * [0.68, 1.0, 1.32][dific]; var d: Vector3 = h.pos - c; d.y = 0; d = d.normalized()
	chefe = {"tipo": tipo, "pos": c, "dir": d, "vida": v, "vida_max": v, "fase": 1, "acao": "surge", "k": 0.0, "t": 0.0, "dur": 2.6, "alvo": h.pos, "olhar": d, "abertura": false, "pts": [], "vel": Vector3.ZERO, "conta": 0, "dano_t": 0.0, "fez": false, "cima": Vector3.UP, "ponta": c, "solta": [], "cauda": true, "ancora": c, "luz": 0.35, "roubo": 0.0}
	match tipo:
		"teiu": for i in 16: chefe.pts.append(c + Vector3.DOWN * (7.0 + i * 0.3))
		"aranha": chefe.ancora = Vector3(c.x, Mapa.teto(c.x, c.z), c.z); chefe.dur = 3.4
		"mariposa": chefe.dur = 4.2; chefe.pos = c + Vector3(0, -30, -80)
		"breu": chefe.dur = 5.0; chefe.luz = 0.0; chefe.merge({"foco": h.pos, "clarao": 0.0, "garra": 1, "passo": "", "prox": 0.0, "lanterna": -1, "golpes": 0}); if terra == Mapa.CERNE: breu_t = 0.0
	_e("chefe", c, Vector3.UP, terra); _e("respingo" if tipo == "sapo" else "terra" if tipo == "teiu" else "poeira", c, Vector3.UP, 1.6)
func _bas(c: Dictionary) -> Basis: var up: Vector3 = c.get("cima", Vector3.UP); var d: Vector3 = c.dir; return Basis.looking_at(d if absf(d.dot(up)) < 0.98 else up.cross(Vector3.RIGHT), up)
func _abre(dur: float) -> void: _c_acao("atordoado", dur * lerpf(1.1, 0.9, _grau())); chefe.abertura = true
func alvos_chefe() -> Array:
	if chefe == null or chefe.acao == "morre": return []
	var c: Dictionary = chefe; var a: String = c.acao
	match String(c.tipo):
		"sapo": return [] if a == "nada" or a == "mergulha" and c.k > 0.45 or a == "surge" and c.k < 0.3 else [c.pos + (c.dir as Vector3) * 4.0 + Vector3.UP * 5.0, c.pos + (c.dir as Vector3) * 3.0 + Vector3.UP * 10.5]
		"teiu": return [] if a == "sob" else c.pts.slice(0, 10).filter(func(p: Vector3) -> bool: return p.y > Mapa.altura(p.x, p.z) - 0.6)
		"aranha": var B := _bas(c); var o: Vector3 = c.pos if a in ["surge", "fio"] else c.pos + (c.cima as Vector3) * 7.0; return [o + B * Vector3(0, 0, -5), o + B * Vector3(0, 1.0, 5)]
		"mariposa": var x := _bas(c).x; return [c.pos, c.pos + x * 6.0, c.pos - x * 6.0]
		"breu": var B := _bas(c); return [] if a in ["some", "surge"] or a == "cai" and c.k < 0.7 else [c.pos + B * Vector3(0, 5.5, -9), c.pos + B * Vector3(0, 7, 0), c.pos + B * Vector3(0, 8, 8)]
	return [c.pos]
func _raio_chefe() -> float: return {"sapo": 4.6, "teiu": 2.5, "aranha": 3.8, "mariposa": 3.4, "breu": 4.4}[chefe.tipo]
## no escuro o Breu quase não sente
func _mira_chefe() -> bool: return chefe.tipo != "breu" or chefe.luz > 0.14 or _dist_chefe(h.pos) < 14.0
func _fere_chefe(dano: float, onde: Vector3) -> void:
	if chefe != null and chefe.tipo == "breu":
		if chefe.passo != "" or etapa in [Etapa.ULTIMA, Etapa.REI]: _e("chefe_dano", onde, Vector3.UP, 1.0); chefe.dano_t = 0.12; return
		dano *= lerpf(0.14, 1.0, clampf(chefe.luz * 1.3, 0.0, 1.0)); if chefe.acao == "devora": chefe["soco"] = float(chefe.get("soco", 0.0)) + dano * 1.7
		if chefe.vida - dano * _sente() <= 0.0: _breu_cai(onde); return
	var antes: String = chefe.acao if chefe != null else ""; if antes == "surge" and chefe.k > 0.3: chefe.acao = "surge_"  # aqui a chegada já pode ser atingida
	super(dano, onde); if chefe == null: return
	if chefe.acao == "surge_": chefe.acao = antes
	if chefe.acao == "morre" and antes != "morre": chefe.dur = {"sapo": 4.2, "teiu": 4.2, "aranha": 8.0, "mariposa": 8.0, "breu": 7.0}[chefe.tipo]; aneis.clear(); raios.clear(); nuvens.clear(); chefe.solta = []; chefe["feixe"] = null; exposto = 0; h["enrolado"] = 0.0
	elif chefe.acao == "olhos" and dano >= 40.0: exposto = 0; _abre(2.8); _e("mariposa_canto", chefe.pos)
	elif chefe.acao == "coaxa" and dano >= 55.0 and chefe.k > 0.15 and not chefe.get("furou", false): chefe["furou"] = true; _abre(2.4); _e("papo_estoura", onde)
func _chefe() -> void:
	var c: Dictionary = chefe; c.t += DT; c.k = clampf(c.t / c.dur, 0, 1); c.dano_t = maxf(0, c.dano_t - DT); c["brecha"] = maxf(0.0, float(c.get("brecha", 0.0)) - DT); c.alvo = h.pos; var f: int = 1 if c.vida > c.vida_max * 0.64 else (2 if c.vida > c.vida_max * 0.30 else 3); if f > c.fase: _e("chefe_fase", c.pos, Vector3.UP, f); h.vida = minf(h.vida_max, h.vida + h.vida_max * [0.45, 0.3, 0.15][dific]); _solta_gotas(c.pos + Vector3.UP * 5.0, 8)
	c.fase = f
	if c.acao == "morre":
		if c.tipo == "aranha" and c.k > 0.28 and not c.fez: c.fez = true; _e("vidro_racha", c.pos + (c.cima as Vector3) * 7.0)
		if c.tipo == "aranha" and c.k > 0.42 and not c.get("livres", false): c["livres"] = true; _e("vagalumes_livres", c.pos + (c.cima as Vector3) * 8.0)
		if c.tipo != "breu": _ao_chao(c)
		if c.has("cima") and (c.cima as Vector3).dot(Vector3.UP) > -0.95: c.cima = (c.cima as Vector3).slerp(Vector3.UP, 0.05).normalized()
		elif c.has("cima"): c.cima = (c.cima as Vector3).rotated(Vector3.RIGHT, 0.12).normalized()
		if c.tipo != "teiu" and c.k < 0.40: # tomba para fora do meio: ali vai nascer a luz (e, na gruta, o Pisco)
			var o := arena(); var fora := Vector3(c.pos.x - o.x, 0, c.pos.z - o.z); var l := fora.length(); if l < 17.0: c.pos += (fora / l if l > 0.5 else -(c.dir as Vector3) * Vector3(1, 0, 1)) * minf(17.0 - l, 15.0 * DT)
		if c.k >= 1: _deita(c); chefe = null; _aviso_chefe = 0; h.vida = h.vida_max; h.lume = h.lume_max; etapa = Etapa.LUME; _volta = arena(12.0); _e("lume_nasce", arena(9.0))
		return
	match String(c.tipo):
		"sapo": _sapo(c)
		"teiu": Ataques.vigia(self, c); _teiu(c)
		"aranha": Ataques.vigia(self, c); _aranha(c)
		"mariposa": _mariposa(c)
		"breu": _breu(c)
func _chama(lista: Array, p: Vector3, teto_ := 5) -> void:
	for t: String in lista: if bichos.size() < teto_ + dific: nasce(t, Mapa.colide(p + Vector3(_rg.randf_range(-6, 6), _rg.randf_range(2, 7), _rg.randf_range(-6, 6)), 1.5)[0])

# ---------------------------------------------------------------- Sapo-Boi
func _boca(c: Dictionary) -> Vector3: return c.pos + (c.dir as Vector3) * 6.8 + Vector3.UP * 7.0
func _sapo(c: Dictionary) -> void:
	var d: Vector3 = h.pos - c.pos; var dh := _plano(d); var f: int = c.fase; var pr := _pressa(f)
	if not c.acao in ["nada", "mergulha"]: _empurra(c.pos + Vector3.UP * 5.0, 7.2)
	match String(c.acao):
		"surge":
			_vira(c, 2.0); if c.get("bote", false) and c.k > 0.14 and c.k < 0.5 and dh < 8.2 and d.y < 17.0: c["bote"] = false; machuca(27, c.pos, 26)
			if c.k >= 1:
				if c.get("baixo", false): c["baixo"] = false; c["bote"] = false; _abre(2.3)
				else: _c_acao("espera", 0.8)
		"espera":
			_vira(c, 2.8)
			if c.k >= 1:
				c.conta += 1; var r := _rg.randf()
				if c.conta % 4 == 0: _c_acao("coaxa", 5.2); c["furou"] = false; c["puls"] = 0; _e("sapo_enche", c.pos)
				elif f >= 2 and r < 0.26: _c_acao("mergulha", 1.1); _e("sapo_mergulha", c.pos)
				elif f >= 2 and r < 0.42 and bichos.size() < 3: _c_acao("cospe", 1.7)
				elif c.conta % 4 == 2 or d.y > 15.0 and r < 0.75: _c_acao("jorro", 2.5 * lerpf(1.0, pr, 0.6)); _e("sapo_jorro", c.pos)
				elif r < 0.72 and dh > 9.0: c["linguas"] = mini(f + 1, 3); _c_acao("lingua", 1.18 * pr); _e("sapo_mira", _boca(c))
				else: c["de"] = c.pos; c["para"] = _na_roda(h.pos + (h.vel as Vector3) * 0.5); _c_acao("salto", 1.55 * pr); _e("sapo_salto", c.pos)
		"lingua":
			var b := _boca(c)
			if c.k < 0.33: _vira(c, 3.4); b = _boca(c); c["mirou"] = ((h.pos as Vector3) + (h.vel as Vector3) * [0.04, 0.12, 0.18][dific] - b).normalized(); c["alc"] = clampf(b.distance_to(h.pos) + 8.0, 14.0, 54.0)
			if c.k < 0.45: c.ponta = b
			elif c.k < 0.60:
				if not c.get("bateu", false): c["bateu"] = true; _e("sapo_lingua", b, c.mirou)
				c.ponta = b + (c.mirou as Vector3) * float(c.alc) * smoothstep(0.45, 0.55, c.k); if not c.fez and _seg(h.pos, b, c.ponta) < 1.35 and machuca(15, h.pos + (c.mirou as Vector3), 1.0): c.fez = true; h.tranco = (b - (h.pos as Vector3)).normalized() * 30.0; h.lento = 1.0
			else: c.ponta = (c.ponta as Vector3).lerp(b, 0.14)
			if c.k >= 1:
				c["bateu"] = false; c.linguas -= 1; if c.linguas > 0: _c_acao("lingua", 0.86 * pr)
				else: _c_acao("espera", 0.75 * pr)
		"salto":
			var s := smoothstep(0.18, 0.86, c.k); c.pos = (c.de as Vector3).lerp(c.para, s); c.pos.y = Mapa.altura(c.pos.x, c.pos.z) + sin(PI * clampf((c.k - 0.18) / 0.68, 0, 1)) * 17.0
			if c.k > 0.86 and not c.fez: c.fez = true; _e("golpe_chao", c.pos, Vector3.UP, 1.8); _e("respingo", c.pos, Vector3.UP, 2.0); _anel(c.pos, 25.0, 44.0, 15.0, false); if dh < 9.0 and d.y < 11.0: machuca(24, c.pos, 24)
			if c.k >= 1:
				if f >= 2 and c.get("dobra", 0) < f - 1: c["dobra"] = int(c.get("dobra", 0)) + 1; c["de"] = c.pos; c["para"] = _na_roda(h.pos + (h.vel as Vector3) * 0.4); _c_acao("salto", 1.25 * pr); _e("sapo_salto", c.pos)
				else: c["dobra"] = 0; _abre(1.5)
		"coaxa": # o papo é o ponto fraco; as ondas de som se atravessam com a investida
			_vira(c, 1.0); c.abertura = c.k > 0.14 and c.k < 0.88; var q := int(c.k > 0.34) + int(c.k > 0.52) + int(c.k > 0.70); if q > int(c.puls): c.puls = q; _e("sapo_coaxa", c.pos + Vector3.UP * 5.5, Vector3.UP, 46.0); _anel(c.pos + Vector3.UP * 5.5, 25.0, 44.0, 8.0, true)
			if c.k >= 1: c.abertura = false; _c_acao("espera", 0.6)
		"cospe":
			if c.k > 0.4 and not c.fez: c.fez = true; _e("sapo_cospe", _boca(c)); _chama(["libelula", "mutuca", "mutuca", "mutuca"].slice(0, 2 + f), _boca(c) + Vector3.UP * 4)
			if c.k >= 1: _c_acao("espera", 0.6)
		"jorro": Ataques.jorro(self, c)
		"mergulha": if c.k >= 1: _c_acao("nada", [3.6, 3.0, 2.5][dific])
		"nada":
			if c.k < 0.86: var v := Vector3(d.x, 0, d.z).limit_length(1.0) * (15.0 + 2.0 * f); c.pos = _na_roda(c.pos + v * DT, 40.0); c.vel = v; if v.length() > 1: c.dir = v.normalized()
			if c.k >= 1: _c_acao("surge", 1.7); c["bote"] = true; c["baixo"] = true; _e("respingo", c.pos, Vector3.UP, 2.2); _e("sapo_salto", c.pos); _anel(c.pos, 22.0, 34.0, 13.0, false)
		"atordoado": if c.k >= 1: c.abertura = false; _c_acao("espera", 0.7)
	if c.acao != "salto": c.pos.y = lerpf(c.pos.y, Mapa.altura(c.pos.x, c.pos.z), 0.3)

# ---------------------------------------------------------------- Teiú
func _teiu(c: Dictionary) -> void:
	var cab: Vector3 = c.pts[0]; var f: int = c.fase; var pr := _pressa(f); var quente: float = 1.0 + 0.22 * float(c.get("brasa", 0.0) > 0.0); c["brasa"] = maxf(0.0, c.get("brasa", 0.0) - DT); var alvo: Vector3 = h.pos; var vel := 0.0; var gira := 3.9; var alto: float = ALTO_TEIU[0]; var d := alvo - cab; var dh := _plano(d); var livre := false; var fundo := false
	if Ataques.conta_alto(self, c, 8.5) > [2.8, 2.0, 1.5][dific] and c.acao == "corre" and c.modo == 0 and c.t > 0.4 and cab.distance_to(h.pos) < 40.0: c["alto_t"] = 0.0; _c_acao("sopro", 1.75 * pr); _e("teiu_inspira", cab) # ficou no alto: ele derruba
	elif Ataques.cacando(c) and c.acao == "corre" and c.modo == 0 and c.t > 0.4 and d.length() > 22.0: # fugiu para longe: por baixo da terra se estiver baixo, no sopro se estiver alto
		c.respostas = int(c.respostas) + 1; if Ataques.alto(self) < 14.0 or c.respostas % 3 == 0 or not Mapa.ve(cab + Vector3.UP * 3.0, h.pos): c["busca"] = true; _c_acao("cava", 1.35); _e("teiu_cava", cab)
		else: _c_acao("sopro", 1.95 * pr); _e("teiu_inspira", cab)
	if f >= 2 and c.cauda: # a cauda solta e continua lutando sozinha
		c.cauda = false; c.solta = c.pts.slice(9, 16); c["solta_t"] = 12.0; c["solta_v"] = Vector3(_rg.randf_range(-1, 1), 0, _rg.randf_range(-1, 1)).normalized() * 9.0; _e("cauda_solta", c.pts[9])
	match String(c.acao):
		"surge", "irrompe":
			livre = true; if c.t <= DT * 1.5: c["de"] = c.pos + Vector3.DOWN * 5.0; _e("terra", c.pos, Vector3.UP, 2.0); _e("teiu_irrompe", c.pos)
			var s: float = c.k; cab = (c.de as Vector3) + (c.dir as Vector3) * s * 17.0 + Vector3.UP * (sin(minf(1.0, s * 1.15) * PI) * 17.0 + 5.0 * s); cab.y = maxf(cab.y, Mapa.altura(cab.x, cab.z) + (alto if s > 0.5 else -9.0))
			if c.acao == "irrompe" and c.k < 0.42 and not c.fez and _plano(h.pos - c.pos) < 7.5 and h.pos.y - c.pos.y < 15.0: c.fez = true; machuca(27, c.pos, 26)
			if c.k >= 1:
				if c.acao == "irrompe": _abre(2.3)
				else: _t_corre(c, 0)
		"corre":
			if c.modo == 0:
				var a: float = c.t * 1.2 + c.conta * 2.0; alvo = h.pos + Vector3(cos(a), 0, sin(a)) * 21.0; vel = (17.0 + 2.0 * f) * quente
				if c.k >= 1: _t_escolhe(c, dh, f, pr)
			else: # arrancada: raspa a pata, trava a direção e vai
				vel = 3.0 if c.k < 0.28 else 39.0 * quente; gira = 6.0 if c.k < 0.28 else 1.1; if c.k > 0.28 and cab.distance_to(h.pos) < 3.4 and h.pos.y - Mapa.altura(h.pos.x, h.pos.z) < 8.0: machuca(23, cab, 24)
				if c.k >= 1 or c.k > 0.4 and (Vector2(cab.x, cab.z) - Mapa.ARENA).length() > Ataques.cerco(c, 42.0): # ferido, ele se vira e vem de novo
					c["voltas"] = int(c.get("voltas", 0)) + 1; if c.voltas < f: _t_corre(c, 1)
					else: c["voltas"] = 0; _t_corre(c, 0)
		"bote":
			if c.k < 0.36: gira = 7.0; vel = 2.0; alto = 5.6; c["para"] = h.pos + (h.vel as Vector3) * 0.14; c["de"] = cab
			elif c.k < 0.72:
				livre = true; var p: Vector3 = c.para; p.y = minf(p.y, Mapa.altura(p.x, p.z) + 15.0); p = (c.de as Vector3) + (p - (c.de as Vector3)).limit_length(17.0); cab = (c.de as Vector3).lerp(p, smoothstep(0.36, 0.54, c.k)); if not c.fez and cab.distance_to(h.pos) < 3.0: c.fez = true; machuca(24, cab, 20)
			if c.k >= 1:
				c["botes"] = int(c.get("botes", 0)) + 1; if c.botes < f and dh < 17.0: _c_acao("bote", 0.95 * pr); _e("teiu_bote", cab)
				else: c.botes = 0; _t_corre(c, 0)
		"sopro": gira = 7.0 if c.k < 0.36 else 0.6; vel = 0.5; alto = 5.4; Ataques.ventania(self, c, cab)
		"rabada": if c.k >= 1: _t_corre(c, 0)
		"cava":
			fundo = true; alvo = cab + (c.dir as Vector3) * 10.0; vel = 9.0; alto = lerpf(3.0, -7.0, smoothstep(0.1, 0.6, c.k)); if int(c.t * 60.0) % 9 == 0: _e("terra", chao(Vector2(cab.x, cab.z)), Vector3.UP, 0.5)
			if c.k >= 1: c.pos = chao(Vector2(cab.x, cab.z)); _c_acao("sob", [3.4, 2.8, 2.3][dific])
		"sob":
			fundo = true; var foge: bool = c.get("busca", false) # atrás de quem foge, sai na frente dele
			if c.k < 0.84: var on: Vector3 = Ataques.adiante(self, c, (1.0 - float(c.k)) * float(c.dur) + 0.3) if foge else h.pos; var v := Vector3(on.x - c.pos.x, 0, on.z - c.pos.z).limit_length(1.0) * (34.0 if foge else (19.0 + 2.0 * f) * quente); c.pos = _na_roda(c.pos + v * DT, Mapa.RAIO - 20.0 if foge else 42.0); c.vel = v; if v.length() > 2: c.dir = v.normalized()
			if int(c.t * 60.0) % 14 == 0: _e("terra", c.pos, Vector3.UP, 0.35)
			for i in 16: c.pts[i] = c.pos + Vector3.DOWN * (8.0 + i * 0.3)
			if c.k >= 1: c.erase("busca"); _c_acao("irrompe", 1.5)
			return
		"sol": # toma sol: se ninguém incomodar, volta em brasa
			c.abertura = c.k > 0.1; alto = 2.2
			if c.k >= 1:
				c.abertura = false; if float(c.sol_vida) - c.vida < c.vida_max * 0.07: c["brasa"] = 14.0; _e("teiu_brasa", cab); _t_corre(c, 1)
				else: _abre(1.3)
		"atordoado": alto = 1.6; if c.k >= 1: c.abertura = false; _t_corre(c, 0)
	if not livre and vel > 0.0:
		var fora := Vector2(alvo.x, alvo.z) - Mapa.ARENA; fora = fora.limit_length(Ataques.cerco(c, 40.0)); alvo = Vector3(Mapa.ARENA.x + fora.x, 0, Mapa.ARENA.y + fora.y)
		var q := Vector3(alvo.x - cab.x, 0, alvo.z - cab.z).normalized(); var dd := Vector3(c.dir.x, 0, c.dir.z).normalized(); c.dir = dd.rotated(Vector3.UP, clampf(dd.signed_angle_to(q, Vector3.UP), -gira * DT, gira * DT)); cab += (c.dir as Vector3) * vel * DT; c.vel = (c.dir as Vector3) * vel
	elif not livre and c.acao in ["bote", "atordoado", "sol"]: c.vel = Vector3.ZERO
	if not livre: var y := Mapa.altura(cab.x, cab.z) + alto; cab.y = lerpf(cab.y, y, 0.12)
	c.pts[0] = cab
	for i in range(1, 16):
		var p: Vector3 = c.pts[i]; var a: Vector3 = c.pts[i - 1]; var v := p - a; var l := v.length(); p = a + v / maxf(l, 0.01) * minf(l, ELO) if l > ELO * 0.9 else p
		var ch: float = Mapa.altura(p.x, p.z) + ALTO_TEIU[i] * (0.62 if c.acao in ["sol", "atordoado"] else 1.0); if fundo: ch = minf(ch, a.y) if a.y < Mapa.altura(a.x, a.z) else ch
		if p.y > ch: p.y = maxf(ch, p.y - 22.0 * DT)
		else: p.y = lerpf(p.y, ch, 0.05 if c.acao in ["irrompe", "surge"] else 0.2)
		c.pts[i] = p
	if c.acao == "rabada" and c.cauda: _t_rabada(c)
	for i in range(0, 9, 2): if c.pts[i].y > Mapa.altura(c.pts[i].x, c.pts[i].z): _empurra(c.pts[i], 3.0)
	c.pos = chao(Vector2(cab.x, cab.z)); _t_solta(c)
func _t_corre(c: Dictionary, modo: int) -> void: _c_acao("corre", [1.9, 1.45, 1.15][clampi(int(c.fase) - 1, 0, 2)] if modo == 0 else 1.75); c["modo"] = modo; if modo == 1: _e("teiu_sopro", c.pts[0])
func _t_escolhe(c: Dictionary, dh: float, f: int, pr: float) -> void:
	c.conta += 1; var r := _rg.randf()
	if c.conta % 6 == 0: _c_acao("sol", 4.2); c["sol_vida"] = c.vida; _e("teiu_sol", c.pts[0])
	elif dh < 15.0 and r < 0.5: _c_acao("bote", 1.35 * pr); _e("teiu_bote", c.pts[0])
	elif c.cauda and dh < 22.0 and r < 0.8: _c_acao("rabada", 1.6 * pr); c["alta"] = h.pos.y - Mapa.altura(h.pos.x, h.pos.z) > 5.0; c["lado"] = 1.0 if _rg.randf() < 0.5 else -1.0; _e("teiu_rabada", c.pts[8])
	elif r < 0.45 or not c.cauda and r < 0.55: _c_acao("cava", 1.35); _e("teiu_cava", c.pts[0])
	else: _t_corre(c, 1)
func _t_rabada(c: Dictionary) -> void:
	var q: Vector3 = c.pts[8]; var b := q - (c.pts[4] as Vector3); b.y = 0; b = b.normalized(); var a: float = c.lado * (-1.0 * smoothstep(0.0, 0.38, c.k) + 6.0 * smoothstep(0.42, 0.78, c.k)); var gira: float = c.lado * 6.0 * (smoothstep(0.42, 0.78, c.k) - smoothstep(0.42, 0.78, c.k - 0.05)); var volta := smoothstep(0.82, 1.0, c.k)
	for i in range(9, 16):
		var j := i - 8.0; var v := b.rotated(Vector3.UP, a - gira * j * 0.22); var p := q + v * j * ELO; p.y = Mapa.altura(p.x, p.z) + ALTO_TEIU[i] + j * (1.75 if c.alta else 0.45) * smoothstep(0.1, 0.4, c.k) * (1.0 - volta); c.pts[i] = (c.pts[i] as Vector3).lerp(p, 1.0 - volta * 0.7)
		if c.k > 0.43 and c.k < 0.8 and not c.fez and (c.pts[i] as Vector3).distance_to(h.pos) < 2.3: c.fez = true; machuca(22, c.pts[i], 28)
func _t_solta(c: Dictionary) -> void:
	if c.solta.is_empty(): return
	c.solta_t -= DT; if c.solta_t <= 0: c.solta = []; return
	var o: Vector3 = c.solta[3]; var v: Vector3 = c.solta_v; if _rg.randf() < 0.03: v = v.rotated(Vector3.UP, _rg.randf_range(-1.5, 1.5)); if _rg.randf() < 0.4: var p: Vector3 = h.pos - o; p.y = 0; v = p.normalized() * 11.0
	c.solta_v = v; o += v * DT * minf(1.0, c.solta_t * 0.3); o = _na_roda(o, 40.0); var e := v.normalized(); var lado := e.cross(Vector3.UP); var forca := minf(1.0, c.solta_t * 0.3)
	for i in 7: var p := o + e * (3.0 - i) * 2.2 + lado * sin(c.t * 0.0 + h.t * 15.0 + i * 1.1) * 1.7 * forca; p.y = Mapa.altura(p.x, p.z) + 0.9 + absf(sin(h.t * 8.0 + i * 0.8)) * 2.0 * forca; c.solta[i] = p; if p.distance_to(h.pos) < 1.9 and forca > 0.5: machuca(12, p, 14)

# ---------------------------------------------------------------- a Tecelã
func _aranha(c: Dictionary) -> void:
	var d: Vector3 = h.pos - c.pos; var dh := _plano(d); var f: int = c.fase; var pr := _pressa(f); c.luz = move_toward(c.luz, 1.0 if c.abertura else 0.3 + 0.12 * f, DT * 1.6)
	if not c.acao in ["fio", "surge"]: _empurra(c.pos + Vector3.UP * 7.0, 4.6)
	Ataques.conta_alto(self, c, 13.0)
	match String(c.acao):
		"surge": var ch := arena(); c.pos = Vector3(ch.x, lerpf(c.ancora.y - 5.0, ch.y + 7.0, smoothstep(0.0, 1.0, c.k)), ch.z); _vira(c, 3.0); if c.k >= 1: c.pos = ch; _a_anda(c)
		"anda":
			_vira(c, 3.2); var a: float = c.t * 0.8 + c.conta * 2.1; var alvo := _na_roda(h.pos + Vector3(cos(a), 0, sin(a)) * 17.0); var v: Vector3 = alvo - c.pos; v.y = 0; v = v.limit_length(1.0) * (12.0 + 2.5 * f); c.vel = (c.vel as Vector3).lerp(v, 0.1); c.pos = _na_roda(c.pos + (c.vel as Vector3) * DT, 38.0)
			if c.k >= 1:
				c.conta += 1; c.vel = Vector3.ZERO; var r := _rg.randf(); var foge := Ataques.cacando(c) and d.length() > 22.0
				if (foge or c.alto_t > [4.0, 3.0, 2.5][dific]) and c.conta - int(c.get("subiu", -9)) >= 2: c["subiu"] = c.conta; c["caca_alto"] = true; c["puls"] = 0; c["de"] = c.pos + Vector3.UP * 7.0; _c_acao("fio", 5.2 * pr); _e("aranha_fio", c.pos) # longe ou no alto: ela sobe e caça de cima
				elif c.conta % 5 == 0: _c_acao("danca", 4.6); c["puls"] = 0; _e("aranha_danca", c.pos)
				elif f >= 2 and r < 0.18 and bichos.size() < 3: _c_acao("ovos", 1.8); _e("aranha_ovos", c.pos)
				elif r < 0.45: _c_acao("teia", 1.7 * pr); c["puls"] = 0; _e("aranha_mira", c.pos)
				elif r < 0.72: c["de"] = c.pos; c["para"] = _na_roda(h.pos + (h.vel as Vector3) * 0.7); _c_acao("bote", 1.2 * pr); _e("aranha_bote", c.pos)
				else: c["de"] = c.pos + Vector3.UP * 7.0; _c_acao("fio", 5.2 * pr); _e("aranha_fio", c.pos)
		"bote":
			c.pos = (c.de as Vector3).lerp(c.para, smoothstep(0.28, 0.9, c.k)); c.pos.y = Mapa.altura(c.pos.x, c.pos.z) + sin(PI * clampf((c.k - 0.28) / 0.62, 0, 1)) * 13.0
			if c.k > 0.88 and not c.fez: c.fez = true; _e("golpe_chao", c.pos, Vector3.UP, 1.2); if dh < 8.4 and d.y < 12.0: machuca(24, c.pos, 22)
			if c.k >= 1:
				c["botes"] = int(c.get("botes", 0)) + 1; if c.botes < f + 1: c["de"] = c.pos; c["para"] = _na_roda(h.pos + (h.vel as Vector3) * 0.7); _c_acao("bote", 1.05 * pr); _e("aranha_bote", c.pos)
				else: c.botes = 0; _abre(1.4)
		"teia":
			_vira(c, 4.0); var q := int(c.k > 0.40) + int(c.k > 0.55) + int(c.k > 0.70); if q > int(c.puls):
				c.puls = q; var o: Vector3 = c.pos + Vector3.UP * 7.0; _e("aranha_teia", o)
				for s in range(-1 - int(f > 1), 2 + int(f > 1)): var tv := clampf(o.distance_to(h.pos) / 34.0, 0.35, 1.4); var pp: Vector3 = h.pos + (h.vel as Vector3) * tv * 0.6 - o; tiros.append({"id": _novo(), "tipo": "teia", "pos": o, "vel": pp.rotated(Vector3.UP, s * 0.17) / tv + Vector3.UP * 7.5 * tv, "t": 4.0, "dano": 7.0})
			if c.k >= 1:
				if h.get("enrolado", 0.0) > 0.4: c["de"] = c.pos; c["para"] = _na_roda(h.pos); _c_acao("bote", 1.25 * pr); _e("aranha_bote", c.pos) # pegou na teia: ela vem buscar. A investida rompe o fio
				else: _a_anda(c)
		"fio": # sobe, procura por cima e despenca onde a marca parou
			var x: Vector3 = c.pos; var alt := Mapa.teto(x.x, x.z) - 10.0; c.ancora = Vector3(x.x, Mapa.teto(x.x, x.z), x.z)
			if c.k < 0.25: x.y = lerpf(c.de.y, alt, smoothstep(0.0, 0.25, c.k))
			elif c.k < 0.78:
				var caca: bool = c.get("caca_alto", false); var on: Vector3 = Ataques.adiante(self, c, (0.96 - float(c.k)) * float(c.dur)) if caca else h.pos; var v := Vector3(on.x - x.x, 0, on.z - x.z).limit_length(1.0) * ((14.0 + 40.0 * smoothstep(0.25, 0.40, c.k)) if caca else 14.0 + 2.0 * f); x += v * DT; var q := _na_roda(x, Ataques.SOLTO if caca else 40.0); x.x = q.x; x.z = q.z; x.y = lerpf(x.y, minf(alt, Mapa.teto(x.x, x.z) - 8.0), 0.05)
				if caca: Ataques.fios(self, c)
			elif c.k > 0.93:
				x.y = lerpf(x.y, Mapa.altura(x.x, x.z) + 7.0, smoothstep(0.93, 1.0, c.k)); var hy: float = h.pos.y - x.y
				if c.get("caca_alto", false) and not c.fez and _plano(h.pos - x) < 6.5 and hy > -8.0 and hy < c.pos.y - x.y + 6.0: c.fez = true; machuca(20, x, 24) # quem está no caminho da queda leva, em qualquer altura
			c.pos = x; _vira(c, 3.0)
			if c.k >= 1: c.pos = chao(Vector2(x.x, x.z)); _e("golpe_chao", c.pos, Vector3.UP, 1.7); if _plano(h.pos - c.pos) < 8.0 and h.pos.y - c.pos.y < 13.0: machuca(29, c.pos, 26)
			if c.acao == "fio" and c.k >= 1: c.erase("caca_alto"); _anel(c.pos, 20.0, 26.0, 11.0, false); _abre(2.7)
		"ovos":
			if c.k > 0.55 and not c.fez: c.fez = true; _chama(["aranhinha", "aranhinha", "aranhinha", "aranhinha", "aranhinha"].slice(0, 2 + f), c.pos - (c.dir as Vector3) * 6.0)
			if c.k >= 1: _a_anda(c)
		"danca": # a lanterna de vidro acende: é a hora
			_vira(c, 1.2); c.abertura = c.k > 0.12 and c.k < 0.92; var q := int(c.k > 0.36) + int(c.k > 0.60) + int(c.k > 0.82); if q > int(c.puls):
				c.puls = q; _e("aranha_teia", c.pos + Vector3.UP * 7.0)
				for s in 9 + f: var a := s * TAU / (9 + f) + q * 0.35; tiros.append({"id": _novo(), "tipo": "teia", "pos": c.pos + Vector3.UP * 6.0, "vel": Vector3(cos(a) * 21.0, clampf((h.pos.y - c.pos.y - 6.0) * 0.8, -2, 9) + 6.0, sin(a) * 21.0), "t": 4.0, "dano": 7.0})
			if c.k >= 1: c.abertura = false; _a_anda(c)
		"atordoado": if c.k >= 1: c.abertura = false; _a_anda(c)
	if c.acao in ["anda", "teia", "danca", "ovos", "atordoado"]: c.pos.y = lerpf(c.pos.y, Mapa.altura(c.pos.x, c.pos.z), 0.3)
func _a_anda(c: Dictionary) -> void: _c_acao("anda", [1.2, 0.9, 0.7][clampi(int(c.fase) - 1, 0, 2)])

# ---------------------------------------------------------------- a Mariposa Imperatriz
func _mariposa(c: Dictionary) -> void:
	var d: Vector3 = h.pos - c.pos; var f: int = c.fase; var pr := _pressa(f); var o := arena(); var alvo: Vector3 = c.pos; var puxa := 0.045; var olha := Vector3(d.x, d.y * 0.4, d.z).normalized(); c.roubo = maxf(0.0, c.roubo - DT * 0.03)
	match String(c.acao):
		"surge": alvo = o + Vector3(0, 24, -30); c.pos = (o + Vector3(0, -30, -80)).lerp(alvo, smoothstep(0.0, 0.8, c.k)); if c.k >= 1: _c_acao("paira", 1.0)
		"paira":
			var a: float = h.t * 0.45 + c.conta; alvo = o + Vector3(cos(a) * 25.0, 15.0 + sin(h.t * 1.1) * 2.5, sin(a) * 25.0)
			if c.k >= 1: _m_escolhe(c, f, pr)
		"rasante":
			if c.k < 0.28: var r: Vector3 = (c.pos as Vector3) - h.pos; r.y = 0; c["de"] = Vector3(h.pos.x, 0, h.pos.z) + r.normalized() * 40.0 + Vector3.UP * (h.pos.y + 3.0); alvo = c.de; puxa = 0.09; c["para"] = h.pos + (h.pos - (c.pos as Vector3)).normalized() * 46.0
			else:
				if c.t - DT < c.dur * 0.28: c["de"] = c.pos; _e("mariposa_rasante", c.pos)
				var s := clampf((c.k - 0.28) / 0.62, 0, 1); var p := (c.de as Vector3).lerp(c.para, s); p.y = maxf(p.y, Mapa.altura(p.x, p.z) + 3.5); c.vel = (p - (c.pos as Vector3)) / DT; c.pos = p; alvo = p; olha = ((c.para as Vector3) - c.de).normalized()
				var q: Vector3 = _bas(c).inverse() * ((h.pos as Vector3) - c.pos); if not c.fez and absf(q.x) < 15.0 and absf(q.y) < 2.4 + (1.6 if absf(q.x) < 3 else 0.0) and absf(q.z) < 4.5: c.fez = true; machuca(23, c.pos, 26)
			if c.k >= 1:
				c["passadas"] = int(c.get("passadas", 0)) + 1; if c.passadas < f: _c_acao("rasante", 2.0 * pr)
				else: c.passadas = 0; _c_acao("paira", 1.3 * pr)
		"po":
			alvo = o + Vector3(sin(h.t * 0.6) * 16.0, 17.0, cos(h.t * 0.6) * 16.0); var q := int(c.k * (6 + 3 * f)); if q > int(c.get("n", 0)): c["n"] = q; var a := _rg.randf() * TAU; nuvens.append({"id": _novo(), "pos": c.pos + Vector3(cos(a), -0.3, sin(a)) * 7.0, "vel": (d.normalized() + Vector3(cos(a), 0, sin(a)) * 0.9) * _rg.randf_range(9, 19), "t": 8.5})
			if c.k >= 1: c["n"] = 0; _c_acao("paira", 1.0 * pr)
		"bebe": # bebe a luz do herói: apague-se e ela engasga
			c.abertura = true; alvo = h.pos + Vector3(-d.x, 0, -d.z).normalized() * 17.0 + Vector3.UP * 8.0; puxa = 0.035; var ve: bool = h.brilho > 0.22 and d.length() < 55.0 and Mapa.ve(c.pos, h.pos)
			if ve: h.lume = maxf(0.0, h.lume - 15.0 * DT); c.roubo = minf(1.0, c.roubo + DT / 5.0); c.vida = minf(c.vida_max, c.vida + c.vida_max * 0.006 * DT); c["fome"] = maxf(0.0, c.get("fome", 0.0) - DT)
			else: c["fome"] = float(c.get("fome", 0.0)) + DT
			if float(c.get("fome", 0.0)) > 1.5: c["fome"] = 0.0; _solta_gotas(c.pos, 4 + int(c.roubo * 12.0)); c.roubo = 0.0; _e("mariposa_engasga", c.pos); _abre(4.4)
			elif c.k >= 1: c.abertura = false; c["fome"] = 0.0; _c_acao("raio", 3.6); _e("mariposa_canto", c.pos)
		"olhos": # hipnose: não olhe para ela
			alvo = h.pos + Vector3(-d.x, 0, -d.z).normalized() * 25.0 + Vector3.UP * 5.0; puxa = 0.05; var para: Vector3 = -d.normalized(); if c.k > 0.16: h.tranco += para * 0.36; var olhando: bool = (h.mira as Vector3).dot(para) > 0.72; escondido = not olhando; exposto = clampf(exposto + (DT / (1.9 - 0.3 * dific) if olhando else -DT / 1.5), 0, 1)
			if exposto >= 1.0: exposto = 0; h.imune = 0.0; machuca(26, c.pos, 14); h.lento = 1.8; c.k = 1.0
			if c.k >= 1: exposto = 0; _c_acao("paira", 1.2 * pr)
		"raio":
			alvo = o + Vector3(0, 27, 0); var q := int(c.t / (0.46 * pr)); if q > int(c.get("n", 0)) and c.k > 0.12 and c.k < 0.9:
				c["n"] = q; _raio(h.pos + (h.vel as Vector3) * 0.85, 0.92); for s in f + 1: _raio(_na_roda(h.pos + Vector3(_rg.randf_range(-20, 20), 0, _rg.randf_range(-20, 20)), 44.0), 1.15)
			if c.k >= 1: c["n"] = 0; _c_acao("paira", 1.5 * pr)
		"atordoado": # cai de asas abertas na coroa
			alvo = _na_roda(c.pos, 26.0, 4.2); puxa = 0.06; olha = Vector3(c.dir.x, 0, c.dir.z).normalized(); if c.k >= 1: c.abertura = false; _c_acao("paira", 1.1)
	if not c.acao in ["surge"] and not (c.acao == "rasante" and c.k >= 0.28): var v := (alvo - (c.pos as Vector3)) * puxa / DT; v = v.limit_length(34.0); c.vel = (c.vel as Vector3).lerp(v, 0.08); c.pos += (c.vel as Vector3) * DT; c.pos.y = maxf(c.pos.y, Mapa.altura(c.pos.x, c.pos.z) + 3.5)
	if olha.length() > 0.1: olha = olha.normalized(); c.dir = (c.dir as Vector3).slerp(olha, 0.06).normalized() if (c.dir as Vector3).dot(olha) > -0.96 else (c.dir as Vector3).rotated(Vector3.UP, 0.08)
func _m_escolhe(c: Dictionary, f: int, pr: float) -> void:
	c.conta += 1; var r := _rg.randf()
	if c.conta % 4 == 2: _c_acao("bebe", 6.5); _ap_cd = 0.0; _e("mariposa_bebe", c.pos) # quem pede para apagar deixa apagar: a lanterna não pode estar descansando
	elif c.conta % 5 == 4 and f >= 2: _c_acao("olhos", 4.4); _e("mariposa_olhos", c.pos)
	elif r < 0.36: _c_acao("rasante", 2.3 * pr)
	elif r < 0.62: _c_acao("po", 2.4); _e("mariposa_po", c.pos)
	elif r < 0.78 and f >= 2 and bichos.is_empty(): _chama(["aleluia", "aleluia", "aleluia", "aleluia", "aleluia", "aleluia", "bruxa"], c.pos, 7); _c_acao("paira", 1.6)
	else: _c_acao("raio", 3.2); _e("mariposa_canto", c.pos)

# ---------------------------------------------------------------- o Breu, Escorpião-Rei
## luz é o que o fere: de perto a lanterna já o mostra, de longe só o clarão. No escuro ele se cura e some
func _breu(c: Dictionary) -> void:
	var d: Vector3 = h.pos - c.pos; var dh := _plano(d); var f: int = c.fase; var pr := _pressa(f); var visto: float = c.luz; var alc := 24.0 * (1.35 if mudas >= 5 else 1.0); var perto := maxf(0.0, d.length() - 9.0)
	var quer: float = h.brilho * (1.0 - smoothstep(alc * 0.4, alc, perto)); c.clarao = maxf(0.0, c.clarao - DT); if h.nova > 0.99 and perto < 34.0: c.clarao = 5.5; _e("breu_brilha", c.pos + Vector3.UP * 6.0)
	if c.clarao > 0.0: quer = 1.0
	if c.abertura: quer = maxf(quer, 0.55)
	if c.acao == "some" or c.passo != "": quer = 0.0
	c.luz = move_toward(c.luz, quer, DT * (3.2 if quer > c.luz else 0.6)); c.foco = h.pos; breu_t = maxf(0.0, breu_t - DT); if visto < 0.6 and c.luz >= 0.6 and h.t > float(c.get("canto", 0.0)): c["canto"] = h.t + 6.0; _e("breu_brilha", c.pos + Vector3.UP * 6.0)
	if not c.acao in ["some", "cai", "surge"] or c.acao == "cai" and c.k > 0.8: _empurra(c.pos + Vector3.UP * 4.0, 7.4)
	match String(c.acao):
		"surge":
			_vira(c, 2.0); if c.k > 0.645 and not c.fez: c.fez = true; _e("breu_pousou", c.pos, Vector3.UP, 1.8)
			if c.k >= 1: _b_anda(c)
		"espera": _vira(c, 2.5); if c.k >= 1: _b_anda(c)
		"anda":
			_vira(c, 2.8); var a: float = c.t * 0.5 + c.conta * 1.9; var alvo := _na_roda(h.pos + Vector3(cos(a), 0, sin(a)) * 15.0); var v: Vector3 = alvo - c.pos; v.y = 0; v = v.limit_length(1.0) * (11.0 + 2.5 * f); c.vel = (c.vel as Vector3).lerp(v, 0.08); c.pos = _na_roda(c.pos + (c.vel as Vector3) * DT, 38.0); if int(c.t * 60.0) % 20 == 0: _e("breu_passos", c.pos)
			if c.k >= 1: c.vel = Vector3.ZERO; _b_escolhe(c, dh, f, pr)
		"garra":
			if c.k < 0.40: _vira(c, 3.6)
			if c.k > 0.42 and c.k < 0.57 and not c.fez and dh < 23.0 and d.y < 13.5 and (Vector3(d.x, 0, d.z).normalized()).dot(c.dir) > 0.25: c.fez = true; machuca(25, c.pos + Vector3.UP * 4, 26)
			if c.k >= 1:
				c.golpes -= 1; c.garra = -c.garra; if c.golpes > 0 and dh < 25.0: _c_acao("garra", 0.95 * pr); _e("breu_garra", c.pos)
				else: _c_acao("espera", 0.7 * pr)
		"ferrao": # segue o herói, trava e crava; se errar, fica preso na madeira
			if c.k < 0.42: _vira(c, 2.4); c.ponta = _alcanca(c, _na_roda(h.pos + (h.vel as Vector3) * 0.18, 44.0))
			if c.k > 0.565 and not c.fez: c.fez = true; _e("breu_crava", c.ponta); _e("golpe_chao", c.ponta, Vector3.UP, 1.2); if _plano(h.pos - c.ponta) < 5.6 and h.pos.y - c.ponta.y < 24.0: machuca(31, c.ponta, 22)
			if c.k >= 1 or c.k > 0.66 and c.golpes <= 1:
				c.golpes -= 1; if c.golpes > 0: _c_acao("ferrao", 1.05 * pr); _e("breu_ferrao", c.pos)
				else: _c_acao("preso", [3.8, 3.1, 2.5][dific]); c.abertura = true
		"preso": if c.k >= 1: c.abertura = false; _e("breu_solta", c.ponta); _b_anda(c)
		"varre":
			if c.k > 0.35 and c.k < 0.75 and not c.fez and dh < 31.0 and dh > 5.0 and h.pos.y - c.pos.y < 7.5 and _na_cauda(c, d): c.fez = true; machuca(24, c.pos + Vector3.UP * 2, 30)
			if c.k >= 1: _b_anda(c)
		"corre":
			if c.k < 0.26: _vira(c, 5.0)
			else:
				c.vel = (c.dir as Vector3) * (44.0 + 4.0 * f); var ante: Vector3 = c.pos; c.pos = _na_roda(c.pos + (c.vel as Vector3) * DT, 41.0); if not c.fez and dh < 11.0 and d.y < 11.0 and Vector3(d.x, 0, d.z).normalized().dot(c.dir) > -0.2: c.fez = true; machuca(27, c.pos, 30)
				if (c.pos as Vector3).distance_to(ante) < 0.3 and c.k > 0.4: c.vel = Vector3.ZERO; _e("golpe_chao", c.pos + (c.dir as Vector3) * 10.0, Vector3.UP, 1.4); _abre(2.0) # bateu na beira do salão
			if c.k >= 1 and c.acao == "corre": c.vel = Vector3.ZERO; _c_acao("espera", 0.6 * pr)
		"cospe":
			_vira(c, 3.0); var q := int(c.k > 0.42) + int(c.k > 0.58) + int(c.k > 0.74); if q > int(c.get("puls", 0)):
				c["puls"] = q; var o: Vector3 = c.pos + Vector3.UP * 22.0; _e("breu_cospe", o)
				for s in range(-1, 2): var tv := clampf(o.distance_to(h.pos) / 34.0, 0.5, 1.5); var pp: Vector3 = h.pos + (h.vel as Vector3) * tv * 0.6 - o; tiros.append({"id": _novo(), "tipo": "gosma", "pos": o, "vel": pp.rotated(Vector3.UP, s * 0.22) / tv + Vector3.UP * 7.5 * tv, "t": 4.0, "dano": 12.0})
			if c.k >= 1: c["puls"] = 0; _b_anda(c)
		"laser": Ataques.laser(self, c)
		"apaga": # suga a luz do salão e solta uma onda de breu
			_vira(c, 1.0); if c.fez and not aneis.is_empty(): c["anel"] = aneis[-1].r
			if c.k > 0.6 and not c.fez: c.fez = true; breu_t = 10.0; aneis.append({"id": _novo(), "pos": c.pos + Vector3.UP * 6.0, "r": 3.0, "vel": 42.0, "max": 62.0, "dano": 7.0, "esfera": true, "breu": true}); _e("breu_onda", c.pos + Vector3.UP * 6.0)
			if c.k >= 1: if bichos.size() < 2 and f < 3: _chama(["bruxa", "aranhinha", "aranhinha"], c.pos + Vector3.UP * 6.0, 4)
			if c.k >= 1: _b_some(c, "cai")
		"some":
			if c.passo == "refaz":
				c.vida = lerpf(1.0, c.vida_max * 0.36, smoothstep(0.1, 0.95, c.k)); if c.k >= 1: _comeca_escolha()
			elif c.k >= 1:
				if c.depois == "devora": _b_devora(c)
				else: c["para"] = _na_roda(h.pos, 36.0); _c_acao("cai", 1.75 * pr); _e("breu_cai", c.para)
		"cai":
			if c.k < 0.55: c.para = _na_roda((c.para as Vector3).lerp(h.pos + (h.vel as Vector3) * 0.25, 0.16), 36.0)
			c.pos = c.para; c.pos.y = Mapa.altura(c.pos.x, c.pos.z) + 52.0 * (1.0 - smoothstep(0.35, 0.86, c.k)); if c.k < 0.6: _vira(c, 6.0)
			if c.k > 0.86 and not c.fez: c.fez = true; _e("golpe_chao", c.pos, Vector3.UP, 2.2); _anel(c.pos, 24.0, 40.0, 14.0, false); if dh < 10.0 and d.y < 14.0: machuca(30, c.pos, 28)
			if c.k >= 1: _abre(1.9)
		"devora": # terceira fase: come as lanternas da casa e se cura; o clarão ou uma boa surra o tiram dali
			var j: int = c.lanterna; c.abertura = c.k > 0.06; c.vida = minf(c.vida_max * 0.62, c.vida + c.vida_max * 0.13 * DT / c.dur); abert[j] = minf(abert[j], 1.0 - c.k); if int(c.t * 60.0) % 45 == 0: _e("breu_come", c.pos + (c.dir as Vector3) * 9.0 + Vector3.UP * 6.0)
			if h.nova > 0.99 and perto < 20.0 or float(c.get("soco", 0.0)) > c.vida_max * 0.05: apagada[j] = false; _abre(4.4); _e("breu_solta", c.pos); c["prox"] = h.t + 24.0
			elif c.k >= 1: apagada[j] = true; c.abertura = false; c["prox"] = h.t + 20.0; _e("lanterna_morre", chao(Mapa.FLORES[j], 7.0)); _b_some(c, "cai")
		"atordoado":
			if c.k >= 1:
				if c.passo == "caiu": c.passo = "refaz"; _c_acao("some", 4.2); _e("breu_refaz", c.pos)
				else:
					c.abertura = false
					if Vector2(c.pos.x, c.pos.z).distance_to(Mapa.ARENA) > 42.0: _b_some(c, "cai")
					else: _b_anda(c)
	if not c.acao in ["cai"]: c.pos.y = lerpf(c.pos.y, Mapa.altura(c.pos.x, c.pos.z), 0.3)
## o ferrão chega até 30 do corpo
func _alcanca(c: Dictionary, p: Vector3) -> Vector3:
	var d := Vector2(p.x - c.pos.x, p.z - c.pos.z).limit_length(30.0); return chao(Vector2(c.pos.x, c.pos.z) + d)
## a cauda dá a volta inteira, começando por trás: acerta quem está no ângulo em que ela passa
func _na_cauda(c: Dictionary, d: Vector3) -> bool:
	var g := smoothstep(0.35, 0.75, float(c.k)) * TAU * float(c.garra); var cauda := (-(c.dir as Vector3)).rotated(Vector3.UP, g); return Vector3(d.x, 0, d.z).normalized().dot(cauda) > 0.35
func _b_anda(c: Dictionary) -> void: _c_acao("anda", [2.0, 1.6, 1.25][clampi(int(c.fase) - 1, 0, 2)])
func _b_some(c: Dictionary, depois: String) -> void: c.abertura = false; c["depois"] = depois; _c_acao("some", 1.6); _e("breu_some", c.pos)
func _b_escolhe(c: Dictionary, dh: float, f: int, pr: float) -> void:
	c.conta += 1; var r := _rg.randf(); var alto: float = h.pos.y - Mapa.altura(h.pos.x, h.pos.z); var vivas: Array = range(nf).filter(func(k: int) -> bool: return not apagada[k]); c.golpes = f
	if f >= 3 and h.t > float(c.prox) and not vivas.is_empty(): c.lanterna = vivas[_rg.randi() % vivas.size()]; _b_some(c, "devora")
	elif f >= 2 and c.conta % 4 == 0: _c_acao("apaga", 2.7); _e("breu_apaga", c.pos)
	elif f >= 2 and r < 0.22: _b_some(c, "cai")
	elif c.conta % 5 == 2 or alto > 15.0 and r < 0.75: Ataques.comeca_laser(self, c, pr)
	elif alto > 17.0 or f >= 2 and r < 0.34: _c_acao("cospe", 2.0 * pr)
	elif dh < 23.0 and r < 0.50: c.garra = 1 if _rg.randf() < 0.5 else -1; c.golpes = mini(f, 2) + int(f == 3); _c_acao("garra", 1.25 * pr); _e("breu_garra", c.pos)
	elif dh < 24.0 and r < 0.60: _c_acao("varre", 2.1 * pr); _e("breu_varre", c.pos)
	elif dh < 34.0 and r < 0.90: _c_acao("ferrao", 1.5 * pr); _e("breu_ferrao", c.pos)
	else: _c_acao("corre", 1.9 * pr); _e("breu_corre", c.pos)
func _b_devora(c: Dictionary) -> void:
	var fl: Vector2 = Mapa.FLORES[c.lanterna]; var p := fl + (Mapa.ARENA - fl).normalized() * 15.0; c.pos = chao(p); c.dir = Vector3(fl.x - p.x, 0, fl.y - p.y).normalized(); c["soco"] = 0.0; c.alvo = chao(fl, 8.0); _c_acao("devora", [12.0, 9.5, 8.0][dific]); _e("breu_devora", c.pos)
## a "morte" dele: no escuro ele se refaz, e aí vem a decisão
func _breu_cai(onde: Vector3) -> void:
	chefe.vida = 1.0; bichos.clear(); tiros.clear(); aneis.clear(); chefe["feixe"] = null; chefe.passo = "caiu"; _c_acao("atordoado", 2.6); chefe.abertura = false; _e("breu_tomba", onde); solto = true
func _comeca_escolha() -> void:
	etapa = Etapa.ESCOLHA; var f: Vector3 = Vector3(h.mira.x, 0, h.mira.z).normalized(); var meio := arena(); h.pos = _na_roda(meio - f * 15.0, 34.0, 8.0); h.mira = f; h.vel = Vector3.ZERO # a tela apaga um instante e os três aparecem no meio do salão
	chefe.passo = "olha"; chefe.pos = _na_roda(meio + f * 15.0, 36.0); chefe.dir = Vector3(h.pos.x - chefe.pos.x, 0, h.pos.z - chefe.pos.z).normalized(); chefe.luz = 0.0; _c_acao("espera", 999.0)
	esc = {"t": 0.0, "k": 0.0, "pisco": h.pos + f * 6.0 + Vector3.UP * 3.0, "pisco_v": Vector3.ZERO}; h.aceso = true; h.cego = 0.0; h.inv = 0.0; h.forte = false; h.carga = 0.0; _e("escolha", h.pos)
func _escolha(i: Dictionary) -> void:
	ev.clear(); h.t += DT; esc.t += DT; chefe.t += DT; chefe.k = 0.0; chefe.luz = 0.10 + 0.05 * sin(esc.t * 0.9); chefe.foco = h.pos; h.brilho = move_toward(h.brilho, 0.45 + 0.55 * esc.k, DT); h.vida = maxf(h.vida, h.vida_max * 0.5)
	var B := Basis.looking_at(Vector3(h.mira.x, 0, h.mira.z).normalized(), Vector3.UP); var alvo := _na_roda(h.pos, 34.0, 8.0); h.vel = (h.vel as Vector3).lerp((alvo - h.pos).limit_length(3.0), 0.05); h.pos += h.vel * DT; _colide_heroi()
	var perto := smoothstep(0.0, 2.6, esc.t); var pq: Vector3 = h.pos + B * Vector3(1.5 - 0.55 * esc.k, 0.9 + sin(h.t * 1.7) * 0.12, -0.9); esc.pisco = (esc.pisco as Vector3).lerp(pq, 0.02 + 0.10 * perto); h["comp"] = esc.pisco
	if esc.t < 3.0: return
	if i.get("apagar", false) and esc.k < 0.6: # ainda não
		recusas += 1; etapa = Etapa.CHEFE; chefe.passo = ""; h.vida = h.vida_max; h.lume = h.lume_max; h.imune = 1.5; chefe["prox"] = h.t + 12.0; _b_some(chefe, "cai"); _e("recusa", h.pos, Vector3.UP, recusas); return
	esc.k = clampf(esc.k + (DT / 2.4 if i.get("interagir", false) else -DT * 0.5), 0.0, 1.0)
	if esc.k >= 1.0: etapa = Etapa.ULTIMA; ult = 0.0; solta = 0.0; chefe.passo = "luz"; chefe.vida = chefe.vida_max * 0.36; _c_acao("preso_luz", 14.0); _e("ultima", h.pos)
## o besouro com luz demais: quatorze segundos de voo, e a explosão chega de qualquer jeito
const ULTIMA := 14.0
func _ultima(i: Dictionary) -> void:
	ult += DT; var k := clampf(ult / ULTIMA, 0.0, 1.0); h.queima = (0.25 + 0.75 * k) * (1.0 - 0.8 * smoothstep(0.86, 1.0, k)); h.vida = h.vida_max * lerpf(1.0, 0.04, k); # os dois se gastam juntos
	h.lume = h.lume_max; h.aceso = true; h.brilho = 1.0; h.imune = 1.0; h.nova_cd = minf(h.nova_cd, 0.7); var c: Dictionary = chefe; c.t += DT; c.k = k; c.luz = 1.0; c.foco = h.pos; c.dano_t = maxf(0.0, c.dano_t - DT); c.vida = c.vida_max * lerpf(0.36, 0.015, k)
	var d: Vector3 = c.pos - h.pos; d.y = 0; c.vel = (c.vel as Vector3).lerp(d.normalized() * (5.0 if d.length() > 32.0 else 0.0), 0.04); c.pos = _na_roda(c.pos + (c.vel as Vector3) * DT, 37.0); _vira(c, 1.6); _empurra(c.pos + Vector3.UP * 5.0, 19.0) # perto o bastante para queimar, longe o bastante para caber no quadro
	solta = clampf(solta + (DT / 2.0 if i.get("interagir", false) and ult > 7.0 else -DT * 0.3), 0.0, 1.0)
	if ult >= ULTIMA: etapa = Etapa.REI; rei_t = 0.0; solta = 0.0; c.passo = "rei"; tiros.clear(); _c_acao("atordoado", 3.0); _e("rei_cai", h.pos)
## O Besouro Rei: a luz emprestada acabou e os dois caíram. A cena (CenaRei) traz a família e a força da mata; quando ela termina falta um golpe só, e é de quem joga.
## Se ninguém investir em 16 segundos, ele vai sozinho: o fim não se perde.
const REI := 16.0; var rei_t := 0.0
func _rei(i: Dictionary) -> void:
	rei_t += DT; var c: Dictionary = chefe; h.queima = 0.0; h.vida = h.vida_max; h.lume = h.lume_max; h.aceso = true; h.brilho = 1.0; h.imune = 1.0; h.cego = 0.0; h.nova_cd = maxf(h.nova_cd, 0.5); c.t += DT; c.vida = c.vida_max * 0.015; c.luz = 1.0; c.foco = h.pos; c.dano_t = 0.0
	if c.acao == "atordoado" and rei_t > 1.2: _c_acao("apaga", 5.0)
	if c.acao == "apaga": c.k = minf(0.42, (rei_t - 1.2) / 6.0) # ergue as pinças para o último bote, e não chega a dar
	else: c.k = minf(1.0, rei_t / 1.2)
	_vira(c, 1.6); var d: Vector3 = (c.pos as Vector3) + Vector3.UP * 5.0 - h.pos
	if rei_t > REI: h.mira = d.normalized(); h.vel = h.mira * 46.0; h.inv = maxf(h.inv, 0.2); h.pos += h.vel * DT * 0.6
	var investiu: bool = float(h.inv) > 0.0 or float(h.inv_cd) > float(h.get("inv_cd_max", 0.85)) - 0.3 # o casco dele rebate a investida no mesmo passo em que ela encosta
	if d.length() >= 19.0 or not (investiu or i.get("interagir", false) and rei_t > 1.0): _empurra(c.pos + Vector3.UP * 5.0, 11.0)
	else:
		etapa = Etapa.VENCIDA; festa = 0.0; c.passo = ""; c.vida = 0.0; _c_acao("morre", 7.0); tiros.clear(); _e("golpe_rei", (c.pos as Vector3) + Vector3.UP * 5.0, d.normalized()); _e("explosao_luz", h.pos)
## a cena acabou: os dois de pé, um de cada lado do salão
func levanta_rei() -> void:
	var f := Vector3(h.mira.x, 0, h.mira.z).normalized(); var meio := arena(); h.pos = _na_roda(meio - f * 17.0, 34.0, 7.0); h.vel = Vector3.ZERO; h.mira = f; h.inv = 0.0; h.inv_cd = 0.0; h.carga = 0.0; h.forte = false; chefe.pos = _na_roda(meio + f * 15.0, 34.0); chefe.dir = -f; chefe.vel = Vector3.ZERO; rei_t = 0.0; _c_acao("atordoado", 3.0)
