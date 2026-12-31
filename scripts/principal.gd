extends Node3D
## Liga tudo: a regra (Noite), os modelos, a câmera, as telas e o som. A regra anda a 60 passos por segundo; o desenho anda na taxa da tela, interpolado.
## Args de teste após "--": --robo (joga sozinho) --acelera=N passos por quadro --fotos=/pasta --cada=segundos de jogo --dific=1 --etapa=flores já acesas --pericia=0.8 --direto (pula título) --fim=segundos
enum Modo { TITULO, ABERTURA, JOGO, PAUSA, CARTAS, MORTE, FINAL, FOTO, OPCOES, CREDITOS, CHEGADA, PASSAGEM, EVOLUI, CENA }
const CHEFES := [["louva", "lacraia", "urutau"], ["sapo"], ["teiu"], ["aranha"], ["mariposa"], ["breu"]]; const SEMENTES := ["lume", "fatuo", "sol", "casulo", "estrela", "lume"]
var modo := Modo.TITULO; var dados: Dictionary; var n: Noite; var ui: Interface; var cam: CameraVoo; var mata: Node3D; var clima: Clima; var fx: Efeitos; var heroi: HeroiModelo
var _bichos := {}; var _reserva := {}; var _chefes := {}; var _sem: Array[SementeModelo] = []; var _acum := 0.0; var _ant := Vector3.ZERO; var _ant_pts: Array = []; var _giro := Vector2.ZERO; var _aperto := {}; var _t := 0.0; var _lento := 0.0; var _ritmo := 1.0; var _alvo_ritmo := 1.0
var _demo := false; var _ajuda: Label; var _abre: Abertura; var _abre_volta := false; var _tit_t := 0.0; var _tit_k := 0; var _fim_t := 0.0; var _fim_k := 0; var _tema := ""; var _ditas := {}; var _dica_t := 0.0; var _rg := RandomNumberGenerator.new(); var _bh := Basis.IDENTITY; var _volta_op := "titulo"; var _final_ok := false; var _perigo := 0.0; var _rasa_t := 0.0; var _args := {}; var _foto_t := 0.0; var _foto_n := 0; var _pronto := false; var _asa_t := 0.0; var _falou_canto := 0; var _luta_t := 0.0; var _vis := {}; var _voz: AudioStreamPlayer; var _halos: MultiMesh; var mar: MarDeCopas; var _alvo_foco := 60.0; var polen: PolenTrilha; var _orbe: SementeModelo; var _pisco: VagalumeModelo; var _ambar: AmbarGotas; var _cena: Cena; var _fundo: Epilogo; var _placar := {}; var _depois_evo := Callable(); var _fila_voz: Array = []; var _marcadas: Array = []; var _muda_nova := {}; var _capa: CanvasLayer; var _cheg: Chegada; var _terras: PalcoTerras

func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): _args[s.get_slice("=", 0).trim_prefix("--")] = s.get_slice("=", 1) if "=" in s else "1"
	if _args.has("robo") or _args.has("direto"): Dados.caminho = "user://teste.json"; Dados.jogo.noite = {}
	if _args.has("qualidade"): Dados.opcoes.qualidade = int(_args.qualidade)
	if _args.has("escala"): Dados.opcoes.escala = float(_args.escala)
	dados = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("template") and not FileAccess.file_exists(Dados.caminho_opcoes): Dados.opcoes.tela_cheia = true
	print("Lumeeiro %s | %s | Vulkan %s | qualidade %s | resolução %s" % [ProjectSettings.get_setting("application/config/version"), RenderingServer.get_video_adapter_name(), RenderingServer.get_video_adapter_api_version(), Dados.opcoes.qualidade, Dados.opcoes.escala]) # fica em user://logs, ajuda a investigar problema de imagem
	var gn: Dictionary = Dados.jogo.noite; if Dados.jogo.venceu and int(Dados.jogo.terra_max) < 1: Dados.jogo.terra_max = 1; if gn.is_empty(): Dados.jogo.noite = _passaporte_padrao(1)
	var m0 := clampi(int(_args.get("terra", str(int(Dados.jogo.noite.get("fase", 0))))), 0, 5); var com_marca := (_args.is_empty() or _args.has("marca")) and DisplayServer.get_name() != "headless"; var marca: Marca = null
	_abre_capa(-2 if com_marca else -1); _capa.get_child(0).modulate.a = 1.0
	cam = CameraVoo.new(); add_child(cam); cam.make_current(); get_viewport().disable_3d = true; _aplica_opcoes(true); await _respira()
	if com_marca: marca = Marca.new(); add_child(marca); await marca.surge(dados.marca)
	_halos = MultiMesh.new(); _halos.transform_format = MultiMesh.TRANSFORM_3D; _halos.use_colors = true; var hq := QuadMesh.new(); hq.size = Vector2(3.4, 3.4); _halos.mesh = hq; _halos.instance_count = 48; _halos.visible_instance_count = 0
	var hi := MultiMeshInstance3D.new(); hi.multimesh = _halos; hi.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); hi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var hm := ShaderMaterial.new(); hm.shader = preload("res://shaders/bicho_halo.gdshader"); hi.material_override = hm; add_child(hi)
	fx = Efeitos.new(); add_child(fx); fx.montar(); heroi = HeroiModelo.new(); add_child(heroi); heroi.montar(); polen = PolenTrilha.new(); add_child(polen); _pisco = VagalumeModelo.new(); add_child(_pisco); _pisco.montar(); _pisco.visible = false; _guia = Guia.new(); add_child(_guia); _guia.montar(); gfx = GolpesFx.new(); add_child(gfx); gfx.montar(fx); afx = AtaquesFx.new(); add_child(afx); afx.montar(fx); _ambar = AmbarGotas.new(); add_child(_ambar); await _respira()
	_terras = PalcoTerras.new(self); ui = Interface.new(); add_child(ui); _liga(); await _monta_terra(m0)
	if _args.has("robo") or _args.has("direto"): _nova_ja(int(_args.get("dific", "1"))) if m0 == 0 else _entra_terra(m0, _passaporte_padrao(m0))
	else:
		if marca != null: await marca.sai()
		_titulo()
		if com_marca: ui.aguarda(1.2) # até a cortina abrir
	if _args.has("cena"): _ensaia(String(_args.cena))
	if _args.has("limpo"): ui.visible = false
	if _args.has("robo") or _args.has("fotos"): _capa.queue_free(); _capa = null
	if _args.has("testafoto"): # tira uma foto do modo foto e sai
		for i in 3: await get_tree().process_frame
		cam.look_at_from_position(heroi.global_position + Vector3(2.4, 0.7, -3.0), heroi.global_position); modo = Modo.FOTO; clima.mostrar({"h": _estado(), "cam": cam.global_transform, "t": 1.0, "ameaca": 0.0, "prog": 0.0}, 0.0)
		var im: Image = await clima.foto(cam, int(_args.testafoto)); im.save_png(String(_args.fotos) + "/foto.png"); print("FOTO GRANDE ", im.get_size(), " ", Time.get_ticks_msec() / 1000, "s"); get_tree().quit()
	if _args.has("robo") or _args.has("fotos"): return
	_fecha_capa(1.4)
## teste: começa direto numa cena
func _ensaia(q: String) -> void:
	var fim := func() -> void:
		if _args.has("depois"): # --depois: segue até o placar, os créditos e a volta ao título
			_placar = {"tempo": 4210.0, "derrotados": 812, "mortes": 3, "melhor_sequencia": 47}; _fim_de_tudo()
			for q2 in ["placar", "creditos", "titulo"]:
				if _args.has("passo"):
					for i in 4: await get_tree().process_frame
				else: await get_tree().create_timer(5.0).timeout
				print("DEPOIS ", q2, " ", Modo.keys()[modo])
				if _args.has("fotos"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/9%s.jpg" % [_args.fotos, q2], 0.9)
				if q2 != "titulo": _avancar()
		print("ENSAIO OK"); get_tree().quit()
	_atualiza_forma(); if q == "final": n.h.pos = (n as Fase).arena(8.0) + Vector3(0, 0, 14); n._comeca_chefe("breu"); n.chefe.pos = (n as Fase).arena(0.0) + Vector3(0, 0, -8); n.chefe.dir = Vector3(0, 0, 1); n.h.mira = Vector3(0, 0, -1); _toca_cena(Epilogo.new(), fim); return
	if q == "muda": n.mudas = clampi(int(_args.get("muda", "1")), 1, 5)
	if q == "vigia" or q == "rei":
		if n is Fase: n.h.pos = (n as Fase).arena(8.0) + Vector3(0, 0, 36 if q == "vigia" else 14); n.h.mira = Vector3(0, 0, -1); n._comeca_chefe(Fase.DONO[Mapa.mundo])
		else:
			var tv: String = _args.get("vigia", "louva"); n.flor = 3; n.acesas[3] = true; n.h.pos = n.chao(Mapa.FLORES[3] + Vector2(9, 12), 7.0)
			if tv == "urutau": n._comeca_final(); n.h.pos = n.chao(Vector2(0, 74), 8.0); n._nasce_urutau()
			else: n._comeca_chefe(tv)
		n.ev.clear(); _ant = n.h.pos
		if q == "rei": n.etapa = Noite.Etapa.REI; heroi.forma({"rei": 0.0, "ja": true}); _toca_cena(CenaRei.new(), fim); return
		var v := CenaVigia.new(); v.tipo = n.chefe.tipo; _toca_cena(v, fim); return
	var c := CenaMeio.new(); c.qual = q; _ensaia_estilo(); c._forma_nova = n.forma(); _toca_cena(c, fim)
## monta uma terra inteira (relevo, cenário, luz, chefes, bichos, sementes), liberando a anterior
func _monta_terra(m: int) -> void:
	_pronto = false
	if mata != null:
		_limpa(); get_viewport().disable_3d = true; n = null
		for t: String in _reserva: for b: Node in _reserva[t]: b.queue_free()
		for x: Node in _chefes.values() + _sem + [mata, clima, mar, _orbe, _sant]: if x != null and is_instance_valid(x): x.queue_free()
		_reserva.clear(); _chefes.clear(); _sem.clear(); mata = null; clima = null; mar = null; _orbe = null; _sant = null; await get_tree().process_frame; await get_tree().process_frame
	Mapa.troca(m); Mapa.obstaculos(); Mapa.sementes(); var nome: String = Mapa.NOMES[m]
	clima = Clima.new() if m == 0 else (load("res://scripts/clima_%s.gd" % nome) as GDScript).new(); add_child(clima); clima.montar(cam); await _respira()
	mata = Mata.new() if m == 0 else (load("res://scripts/terra_%s.gd" % nome) as GDScript).new(); add_child(mata); mata.montar(int(Dados.opcoes.qualidade)); await _respira()
	if m == 0: mar = MarDeCopas.new(); add_child(mar); mar.montar(); mar.coroa((ResourceLoader.load("res://assets/mata/plantas.res").get_meta("malhas") as Dictionary)["copa"], mata.mats["copa"])
	_vis["aracno"] = bool(Dados.opcoes.aracno); _vis.erase("q"); _vis.erase("alto")
	for t: String in CHEFES[m]: var c := ChefeModelo.criar(t); add_child(c); c.visible = false; _chefes[t] = c; await _respira()
	for t: String in _tipos_da_terra(m): _reserva[t] = []; for i in 3 if t != "aleluia" else 14: var b := BichoModelo.criar(t); add_child(b); b.visible = false; _reserva[t].append(b)
	for i in Mapa.sementes().size(): var x := SementeModelo.new(); x.tipo = SEMENTES[m]; add_child(x); x.global_position = Mapa.sementes()[i]; _sem.append(x)
	_sant = Santuario.new(); add_child(_sant); _sant.montar(); Santuario.limpa(mata); MiniMapa.imagem(); await _respira()
	_orbe = SementeModelo.new(); _orbe.tipo = SEMENTES[m] if m != Mapa.GRUTA else "lume"; add_child(_orbe); _orbe.scale = Vector3.ONE * 2.6; _orbe.visible = false
	Som.terra(nome); _aplica_opcoes(true); await _aquece(); _pronto = true
func _tipos_da_terra(m: int) -> Array:
	if m == 0: return ["mutuca", "vespa", "bombardeiro", "bruxa"]
	var l := {"sapo": ["libelula", "mutuca"], "aranha": ["aranhinha"], "mariposa": ["aleluia", "bruxa"], "teiu": [], "breu": ["bruxa", "aranhinha"]}[CHEFES[m][0]] as Array; var T: Dictionary = dados.terras[Mapa.NOMES[m]]
	for fl: Array in T.ondas: for o: Array in fl: for k in range(0, o.size(), 2): if not o[k] in l: l.append(o[k])
	for g: Array in T.guardas: for t: String in g: if not t in l: l.append(t)
	return l
# ---------------------------------------------------------------- passagem entre terras
## cortina: sem nome (m = -1) é a de abrir o jogo; com nome, apresenta a terra enquanto ela é montada
func _abre_capa(m: int) -> void:
	if _capa != null and is_instance_valid(_capa): _capa.queue_free()
	_capa = CanvasLayer.new(); _capa.layer = 50; add_child(_capa); var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.modulate.a = 0.0; _capa.add_child(c); var f := ColorRect.new(); f.color = Color(0.012, 0.018, 0.017); f.set_anchors_preset(Control.PRESET_FULL_RECT); c.add_child(f)
	var letra := func(t: String, fonte: String, tam: int, cor: Color, y: float) -> void:
		var l := Label.new(); l.text = t; l.add_theme_font_override("font", load("res://assets/fontes/%s.ttf" % fonte)); l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_color", cor); l.set_anchors_preset(Control.PRESET_FULL_RECT); l.offset_top = y; l.offset_bottom = y; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; c.add_child(l)
	if m < -1: return # só o escuro
	if m < 0: letra.call("acendendo a mata", "Titulo", 30, Color(0.86, 0.62, 0.34), 0.0)
	else: letra.call(_nome_terra(m), "Titulo", 112, Color(0.95, 0.91, 0.82), -46.0); letra.call("Onde tudo começou" if m == 0 else String(dados.terras[Mapa.NOMES[m]].sub), "Texto", 34, Color(0.86, 0.62, 0.34), 62.0)
func _fecha_capa(s := 1.2) -> void:
	if _capa == null: return
	var c := _capa; _capa = null; var tw := create_tween(); tw.tween_interval(0.25); tw.tween_property(c.get_child(0), "modulate:a", 0.0, s); tw.tween_callback(c.queue_free)
func _nome_terra(m: int) -> String: return "A Mata" if m == 0 else String(dados.terras[Mapa.NOMES[m]].nome)
## leva o jogo para a terra m e então chama `faz`. Se já está nela, vai direto
func _vai_para(m: int, faz: Callable, apresenta := false) -> void:
	if Mapa.mundo == m and mata != null and not apresenta: faz.call(); return
	modo = Modo.PASSAGEM; ui.limpar(); ui.cinema = true; _musica(""); Som.intensidade(0); _abre_capa(m); var t0 := Time.get_ticks_msec(); var mudo := _args.has("robo")
	if not mudo: var tw := create_tween(); tw.tween_property(_capa.get_child(0), "modulate:a", 1.0, 0.5); await tw.finished; Som.tocar("terra_nova")
	if Mapa.mundo != m: await _monta_terra(m)
	while not mudo and Time.get_ticks_msec() - t0 < 3400: await get_tree().process_frame
	faz.call(); _fecha_capa(0.0 if mudo else 1.2)
## o que segue com o jogador de uma terra para a outra
func _passaporte(m: int) -> Dictionary: return {"fase": m, "nova": true, "melh": n.melh.duplicate(), "tempo": n.tempo, "mortes": n.mortes, "derrotados": n.derrotados, "melhor": n.melhor_seq, "dific": n.dific, "ambar": n.ambar, "arv": n.arv.duplicate(), "gp": n.gp.guarda(), "mudas": maxi(n.mudas, m), "estilo": n.estilo}
func _passaporte_padrao(m: int) -> Dictionary:
	var g: Dictionary = Dados.jogo.passaportes; if g.has(str(m)):
		var s := (g[str(m)] as Dictionary).duplicate(true); if not s.has("mudas"): s["mudas"] = m; s["ambar"] = 380 * m # jornada guardada por uma versão antiga: o âmbar que ela teria juntado
		return s
	var l := {}; var k := 0; for x: String in ["faisca", "carapaca", "chifre", "lanterna", "asa", "nova", "leque", "escudo", "faisca", "perfura", "vento", "folego", "chifre", "perfura", "eco", "carapaca"]: k += 1; if k <= 4 * m: l[x] = int(l.get(x, 0)) + 1
	return {"fase": m, "nova": true, "melh": l, "dific": int(Dados.opcoes.dificuldade), "mudas": m, "ambar": 380 * m, "arv": {}}
## uma terra acabou: ele troca de casca, gasta o âmbar e segue viagem
func _acaba_terra() -> void:
	var m := Mapa.mundo + 1; n.mudas = maxi(n.mudas, m); n._recalcula(); _muda_nova = dados.mudas[n.mudas - 1]; ui.cinema = true
	if _pressa(): _atualiza_forma(); n.compra_auto(); _proxima(m); return
	var segue := func() -> void: _abre_evolucao(_proxima.bind(m), true)
	if m == 4: _atualiza_forma(); segue.call() # o Pisco já se apresentou na cena
	else: var c := CenaMeio.new(); c.qual = "muda"; c._forma_nova = n.forma(); _toca_cena(c, segue)
## o robô não assiste às cenas, a não ser que peçam (--cenas)
func _pressa() -> bool: return _args.has("robo") and not _args.has("cenas")
var _cena_fim := Callable()
var _sant: Santuario;
## a cena curta de cada vigilante, antes da luta: uma vez por jornada (quem morre e volta não vê de novo). Devolve true se ela vai tocar
var _vistos := {}
func _apresenta(tipo: String) -> bool:
	if _pressa() or _demo or _vistos.has(tipo) or n.sem_fim or _args.has("sobra"): return false
	_vistos[tipo] = true; var c := CenaVigia.new(); c.tipo = tipo; _limpa_bichos(); ui.limpa_recados(); _toca_cena(c, func() -> void:
		var d: Vector3 = (n.chefe.pos as Vector3) - n.h.pos; _ant = n.h.pos; cam.aponta(Vector3(d.x, 3.0, d.z).normalized()); cam.corta(n.h.pos); _comeca_de_novo(); ui.aviso(_nome_chefe(tipo)[0], _nome_chefe(tipo)[1] if not n is Fase else (n as Fase).T.chefe[1], 5.0))
	return true
## a luz emprestada acabou: a família, a mata e a coroa. Depois da cena falta um golpe
func _coroa() -> void:
	_limpa_bichos(); ui.limpa_recados(); var volta := func() -> void:
		var f := n as Fase; f.levanta_rei(); _ant = n.h.pos; heroi.forma({"rei": 1.0, "ja": true}); cam.aponta((n.h.mira as Vector3)); cam.corta(n.h.pos); _comeca_de_novo(); ui.aviso(f.T.golpe[0], "", 4.0); _conta(f.T.golpe[1], 4.0); Som.tocar("breu_risada", f.chefe.pos)
	if _pressa(): volta.call()
	else: _toca_cena(CenaRei.new(), volta)
func _toca_cena(c: Cena, depois: Callable) -> void:
	modo = Modo.CENA; _fila_voz.clear(); _marcadas.clear(); if _voz != null: _voz.stop()
	_cena = c; _cena_fim = depois; add_child(c); c.comeca(self); if not _args.has("robo"): Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
func _acaba_cena() -> void:
	var c := _cena; var f := _cena_fim; _cena = null
	if c is Epilogo: # a estátua continua atrás do placar; quem pulou a cena fica só com o lugar vazio
		n = null; heroi.visible = false
		if (c as Epilogo).pode_fundo(): _fundo = c; _fundo.vira_fundo()
		else: c.desmonta(); c.queue_free()
		if _args.has("robo") and not _args.has("cena"): print("FIM DA JORNADA"); get_tree().quit()
		print("CENA ACABOU"); f.call(); return
	c.desmonta(); c.queue_free(); heroi.visible = true; _bh = heroi.global_basis; print("CENA ACABOU"); f.call()
func _atualiza_forma() -> void: heroi.forma(n.forma())
## a tela de evolução: `depois` é o que acontece ao sair dela
func _abre_evolucao(depois: Callable, viagem := false) -> void:
	modo = Modo.EVOLUI; _depois_evo = depois; ui.cinema = true; ui.evolucao(_dados_evolucao(viagem)); _rato(false); Som.intensidade(0); if viagem: _musica("espreita" if n.mudas == 5 else "titulo")
	if _args.has("robo"): n.compra_auto(); _atualiza_forma(); _fecha_evolucao.call_deferred()
func _dados_evolucao(viagem: bool) -> Dictionary:
	var l: Array = []
	for r: String in n.arv: var e: Dictionary = dados.evolucao[r]; var nv := n.ramo(r); l.append({"id": r, "nome": e.nome, "icone": e.icone, "nivel": nv, "prox": e.niveis[nv] if nv < e.niveis.size() else {}, "paga": n.custo(r) >= 0 and n.custo(r) <= n.ambar and not n.travado(r), "abre": (dados.santuario.abre % _nome_terra(n.abre_em(r))) if n.travado(r) else "", "estilo": dados.estilos[r], "meu": n.estilo == Noite.ESTILOS[r], "livre": nv >= 2})
	return {"ambar": n.ambar, "ramos": l, "viagem": viagem, "muda": _muda_nova if viagem else {}, "aqui": _gasta_aqui(viagem), "recado": "" if _gasta_aqui(viagem) else String(dados.santuario.viagem if viagem else dados.santuario.sossego if n.perto_santuario() else dados.santuario.longe), "golpes": Especial.RAMO.keys().map(_dado_golpe)}
## o âmbar só se gasta no santuário; trocar de estilo ou de golpe já aprendido vale em qualquer lugar
func _gasta_aqui(viagem: bool) -> bool: return not viagem and n.no_santuario()
func _dado_golpe(id: String) -> Dictionary:
	var g := Especial.golpe_de(id); var f := n.gp.ficha(n, id); var d := {"id": id, "nome": f.nome, "desc": f.desc, "corpo": f.get("corpo", ""), "custo": n.gp.custo(n, id), "tem": id in n.gp.tem, "livre": n.gp.livre(n, id), "paga": n.gp.paga(n, id), "ativo": n.gp.ativo == id if id == g else n.gp.via.get(g, "") == id}
	if id == g and not d.tem and not d.livre and n.ramo(Especial.RAMO[g]) >= 1: d["espera"] = dados.santuario.golpe_abre
	if id == g: d["vias"] = Especial.VIAS[g].map(_dado_golpe)
	return d
func _comprou(r: String) -> void:
	if r.begins_with("estilo:"):
		if n.escolhe_estilo(r.trim_prefix("estilo:")): _atualiza_forma(); heroi.evento("melhoria"); Som.tocar("melhoria")
		else: Som.tocar("ambar_falta")
		ui.evolucao_nova(_dados_evolucao(ui.evolucao_viagem())); return
	var troca := r.begins_with("golpe:") and r.trim_prefix("golpe:") in n.gp.tem
	if not troca and not _gasta_aqui(ui.evolucao_viagem()): Som.tocar("ambar_falta"); ui.evolucao_nova(_dados_evolucao(ui.evolucao_viagem())); return
	if r.begins_with("golpe:"):
		var q := n.gp.pega(n, r.trim_prefix("golpe:"))
		if q == "": Som.tocar("ambar_falta")
		else: _atualiza_forma(); heroi.evento("melhoria"); Som.tocar("ambar_gasta" if q == "compra" else "melhoria"); if q == "compra": Som.tocar("especial_aprende")
		ui.evolucao_nova(_dados_evolucao(ui.evolucao_viagem())); return
	if n.compra(r): Som.tocar("ambar_gasta"); _atualiza_forma(); heroi.evento("melhoria")
	else: Som.tocar("ambar_falta")
	ui.evolucao_nova(_dados_evolucao(ui.evolucao_viagem()))
## ensaio: --golpe=raio --via=prisma já começa com o golpe, com a carga cheia
func _ensaia_estilo() -> void: # --estilo=muralha já começa com aquele besouro (na cena da troca de casca, ele aparece no estouro)
	if not _args.has("estilo") or not String(_args.estilo) in Noite.ESTILOS.values(): return
	var r: String = Noite.ESTILOS.find_key(String(_args.estilo)); n.robo["estilo"] = String(_args.estilo); n.arv[r] = maxi(3, n.ramo(r)); n.estilo = String(_args.estilo); n._recalcula(); n.h.vida = n.h.vida_max
func _ensaia_golpe() -> void:
	if String(_args.get("cena", "")) != "muda": _ensaia_estilo() # na troca de casca, a carapaça só nasce no estouro
	if not _args.has("golpe"): return
	n.robo["golpe"] = String(_args.golpe); var g := String(_args.golpe); if not Especial.RAMO.has(g): return
	n.arv[Especial.RAMO[g]] = 3; n._recalcula(); n.h.vida = n.h.vida_max; var am := n.ambar; n.ambar = 9999; n.gp.pega(n, g); if _args.has("via"): n.robo["via"] = String(_args.via); n.gp.pega(n, String(_args.via))
	n.ambar = am; n.gp.carga = 1.0
func _fecha_evolucao() -> void: var f := _depois_evo; _depois_evo = Callable(); _muda_nova = {}; if f.is_valid(): f.call()
## fim de uma terra: guarda e segue viagem
func _proxima(m: int) -> void:
	var s := _passaporte(m); Dados.jogo.terra_max = maxi(int(Dados.jogo.terra_max), m); Dados.jogo.passaportes[str(m)] = s.duplicate(true); Dados.jogo.noite = s; Dados.salvar(); _vai_para(m, _entra_terra.bind(m, s), true)
## começa a terra m do início, com as melhorias do passaporte
func _entra_terra(m: int, s: Dictionary) -> void:
	_limpa(); var f := Fase.new(dados, int(s.get("dific", Dados.opcoes.dificuldade)), int(_args.get("semente", "0"))); n = f; f.herda(s.get("melh", {}), s); Dados.jogo.noite = s
	if _args.has("etapa") or _args.has("chefe"): for i in mini(int(_args.get("etapa", "3")), n.nf): n.acesas[i] = true; n.abert[i] = 1.0; n.pegas = 3
	if n.n_acesas() == n.nf: n._comeca_final(); n.h.pos = n._volta
	if _args.has("chefe"): n.h.pos = f.arena(10.0) + Vector3(0, 0, 30)
	_ensaia_golpe(); _ditas = {}; for k: String in ["voar", "voar_c", "subir", "rasante", "tiro", "investir", "investir_c", "nova", "apagar", "acender"]: _ditas[k] = true
	mata.ja(false); _ant = n.h.pos; _prepara_terra(); _atualiza_forma(); var d := (n.objetivo() - (n.h.pos as Vector3)).normalized(); cam.aponta(Vector3(d.x, -0.02, d.z).normalized()); cam.corta(n.h.pos); m = m
	if _args.has("robo") and not _args.has("chegada"): _comeca()
	else: _demo = false; modo = Modo.CHEGADA; _cheg = Chegada.new(); add_child(_cheg); _cheg.comeca(self); if not _args.has("robo"): Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
func _acaba_chegada() -> void:
	_cheg.desmonta(); _cheg.queue_free(); _cheg = null; for t: String in _chefes: _chefes[t].visible = false
	heroi.visible = true; _bh = heroi.global_basis; _comeca(); ui.aviso(_nome_terra(Mapa.mundo), dados.terras[Mapa.NOMES[Mapa.mundo]].sub, 4.0)
## deixa o cenário de acordo com a regra (teias já rasgadas, flores já acesas)
func _prepara_terra() -> void:
	if n is Fase and Mapa.mundo == Mapa.GRUTA: mata.inteiras((n as Fase).teias)
func _regra(dif: int, semente := 0) -> Noite: return Noite.new(dados, dif, semente) if Mapa.mundo == 0 else Fase.new(dados, dif, semente)
func _respira() -> void:
	if _args.has("robo"): print("carga %.1fs" % (Time.get_ticks_msec() / 1000.0))
	await get_tree().process_frame; await get_tree().process_frame
## mostra tudo uma vez atrás da capa, para a placa de vídeo preparar os materiais antes de o jogo começar (sem engasgo na primeira luta)
func _aquece() -> void:
	get_viewport().disable_3d = false
	if _args.has("robo") or _args.has("fotos") or DisplayServer.get_name() == "headless": return
	var o := Vector3(Mapa.INICIO.x, 0, Mapa.INICIO.y); o.y = Mapa.altura(o.x, o.z) + 7.0; cam.look_at_from_position(o, o + Vector3(0.1, -0.1, -1)); var f := o + Vector3(0, 0, -14); heroi.global_position = f; var k := 0
	for t: String in _reserva: var b: BichoModelo = _reserva[t][0]; b.visible = true; b.global_position = f + Vector3(k * 3 - 5, 2, 0); k += 1
	for t: String in (["respingo", "gotejo", "coaxo", "terra", "petalas", "teia_rompe", "teia_gruda", "raio_cai", "po_nuvem", "polen", "vagalumes"] if Mapa.mundo > 0 else []) + ["investida", "tiro", "nova", "impacto", "impacto_casca", "dano", "cura", "morte_mutuca", "morte_vespa", "morte_bombardeiro", "morte_bruxa", "brasa_explode", "golpe_chao", "poeira", "flor_acende", "melhoria", "renasce"]: fx.solta(t, f, Vector3.UP)
	for t: String in _reserva: if Mapa.mundo > 0: fx.solta("morte_" + t, f, Vector3.UP)
	fx.projeteis([{"pos": f, "vel": Vector3.UP, "tipo": "lume", "id": 1}, {"pos": f + Vector3.UP, "vel": Vector3.UP, "tipo": "brasa", "id": 2}, {"pos": f - Vector3.UP, "vel": Vector3.UP, "tipo": "gosma", "id": 3}, {"pos": f - Vector3.UP * 2, "vel": Vector3.UP, "tipo": "farpa", "id": 4}], 0.016)
	for t: String in _chefes: _chefes[t].visible = true; _chefes[t].global_position = f + Vector3(0, 0, -20); await _respira(); _chefes[t].visible = false
	for g: Vector2 in Mapa.FLORES: var a := Vector3(g.x, Mapa.altura(g.x, g.y) + 8, g.y); cam.look_at_from_position(a + Vector3(14, 3, 14), a); await _respira()
	fx.projeteis([], 0.016); for t: String in _reserva: _reserva[t][0].visible = false
func _liga() -> void:
	ui.nova_noite.connect(func() -> void: _tit_k = 0; _nova(int(Dados.opcoes.dificuldade))); ui.escolheu_fase.connect(_escolheu_fase)
	ui.comprou.connect(_comprou); ui.fechou_evolucao.connect(_fecha_evolucao); ui.continuar_noite.connect(_continuar); ui.noite_sem_fim.connect(_sem_fim); ui.voltar.connect(_voltar); ui.ir.connect(_ir); ui.escolheu.connect(_escolheu); ui.avancar.connect(_avancar); ui.mudou_opcoes.connect(_aplica_opcoes); ui.tirar_foto.connect(_foto)
	ui.toque.connect(func(q: String) -> void: Som.tocar("passo_menu" if q in ["foco", "muda"] else "clique"))
	Input.joy_connection_changed.connect(func(qual: int, ligado: bool) -> void: if not ligado and qual == Dados.pad: Dados.pad = -1; if modo == Modo.JOGO and not _args.has("robo"): _pausa()) # pilha acabou no meio da luta
	get_window().focus_exited.connect(func() -> void: if modo == Modo.JOGO and not _args.has("robo"): _pausa())
func _aplica_opcoes(primeira := false) -> void:
	var o: Dictionary = Dados.opcoes; _nitidez(_nitidez_boa()); _vis["teto"] = clampf(o.escala, 0.5, 1.0); _vis["ruim"] = -3.0
	if DisplayServer.get_name() != "headless" and not _args.has("fotos"):
		var m := DisplayServer.window_get_mode(); var cheia: bool = o.tela_cheia
		if cheia and m != DisplayServer.WINDOW_MODE_FULLSCREEN: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		elif not cheia and m == DisplayServer.WINDOW_MODE_FULLSCREEN: DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if o.sincronia else DisplayServer.VSYNC_DISABLED); Engine.max_fps = int(o.limite)
	if clima != null and mata != null and _vis.get("q", -1) != int(o.qualidade): _vis.q = int(o.qualidade); clima.qualidade(o.qualidade); mata.qualidade(o.qualidade); _nitidez(_nitidez_boa()); if fx != null: fx.qualidade(o.qualidade)
	if clima != null: clima.brilho_tela = clampf(float(o.brilho), 0.5, 2.0)
	if n != null and not primeira: n.dific = int(o.dificuldade) if modo != Modo.TITULO else n.dific
	Som.volumes()
## resolução interna do 3D (a interface fica sempre na resolução da tela)
func _nitidez(v: float) -> void:
	if is_equal_approx(float(_vis.get("esc", -1.0)), v): return
	var vp := get_viewport(); _vis["esc"] = v; vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_BILINEAR if v > 0.99 else Viewport.SCALING_3D_MODE_FSR; vp.scaling_3d_scale = v
## placa sofrendo por 3 s seguidos? baixa a resolução interna em degraus pequenos; se nem assim, baixa a qualidade, mas nunca no meio de uma luta (as plantas mudam de lugar). O jogador continua mandando no teto pelas opções
## a nitidez que já se mostrou boa nesta placa: sem lembrar, cada terra começaria pesada e a imagem mudaria de novo diante do jogador
func _nitidez_boa() -> float:
	var teto := clampf(Dados.opcoes.escala, 0.5, 1.0); var s: Array = _vis.get("sabe", []); return float(s[2]) if s.size() == 3 and s[0] == int(Dados.opcoes.qualidade) and is_equal_approx(s[1], teto) else teto
func _folego(dt: float) -> void:
	if not _args.is_empty() or DisplayServer.get_name() == "headless" or modo != Modo.JOGO or not get_window().has_focus(): return
	var q := Engine.get_frames_per_second(); var hz := DisplayServer.screen_get_refresh_rate(); var pouco := minf(56.0, (hz if hz > 20.0 else 60.0) * 0.93) if int(Dados.opcoes.limite) != 30 else 26.0; _vis["ruim"] = float(_vis.get("ruim", 0.0)) + dt if q > 1 and q < pouco else maxf(0.0, float(_vis.get("ruim", 0.0)) - dt * 0.5)
	if _vis.ruim > 1.5 and float(_vis.esc) > float(_vis.teto) - 0.35 and float(_vis.esc) > 0.52: _nitidez(maxf(0.5, float(_vis.esc) - 0.06)); _vis["sabe"] = [int(Dados.opcoes.qualidade), float(_vis.teto), float(_vis.esc)]; _vis["ruim"] = -1.0
	elif _vis.ruim > 4.0 and int(Dados.opcoes.qualidade) > 0 and n.bichos.is_empty() and n.chefe == null and n.u.is_empty(): Dados.opcoes.qualidade = int(Dados.opcoes.qualidade) - 1; Dados.gravar(Dados.caminho_opcoes, Dados.opcoes); _aplica_opcoes(); _vis["ruim"] = -6.0; ui.dica("Qualidade ajustada para sua placa. Dá para mudar em Opções, Imagem.", 5.0)
func _rato(preso: bool) -> void:
	if _args.has("robo"): return
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if preso else Input.MOUSE_MODE_VISIBLE

# ---------------------------------------------------------------- idas e vindas
func _limpa() -> void:
	if _fundo != null: _fundo.desmonta(); _fundo.queue_free(); _fundo = null
	heroi.visible = true; heroi.forma({"rei": 0.0, "ja": true})
	_fila_voz.clear(); _fala_guia = ""; _guia_t = {}; _marcadas.clear(); if _voz != null: _voz.stop()
	if gfx != null: gfx.apaga(); afx.apaga()
	if _pisco != null: _pisco.visible = false
	if _ambar != null: _ambar.mostrar([], [], Vector3.ZERO, 0.0)
	for b: BichoModelo in _bichos.values(): b.queue_free()
	_bichos.clear(); _assentou.clear(); for c: ChefeModelo in _chefes.values(): c.visible = false
	_acum = 0; _lento = 0; _ritmo = 1; _alvo_ritmo = 1; _aperto.clear(); _final_ok = false; _fim_t = 0; _fim_k = 0; _ditas = {}; _luta_t = 0; get_tree().paused = false; clima.foco(-1.0)
func _titulo() -> void:
	_limpa(); _demo = true; modo = Modo.TITULO; n = _regra(0, 7); n.demo = true; mata.ja(false); _prepara_terra(); n.u_espera = 1e9; for i in n.sementes.size(): n._guarda[i] = true
	_ant = n.h.pos; _tit_t = 0; var o: Vector3 = n.h.pos; cam.corta_cinema(Mapa.colide(o + Vector3(6, 3, -9), 1.0)[0], o, 50); _atualiza_forma(); var fs: Array = []; for i in 6: fs.append([_nome_terra(i), i <= int(Dados.jogo.terra_max)])
	ui.titulo(not Dados.jogo.noite.is_empty(), Dados.jogo.venceu, int(Dados.jogo.recorde_onda), _nome_terra(int(Dados.jogo.noite.get("fase", 0))) if not Dados.jogo.noite.is_empty() and int(Dados.jogo.terra_max) > 0 else "", fs); _musica("titulo"); _rato(false)
func _nova(dific: int) -> void: _vai_para(0, _nova_ja.bind(dific))
func _escolheu_fase(i: int) -> void:
	if i == 0: _nova(int(Dados.opcoes.dificuldade)); return
	var s := _passaporte_padrao(i); s.dific = int(Dados.opcoes.dificuldade); _vai_para(i, _entra_terra.bind(i, s), true)
func _nova_ja(dific: int) -> void:
	_vistos.clear()
	_limpa(); n = Noite.new(dados, dific); if _args.has("semente"): n._rg.seed = int(_args.semente)
	if _args.has("etapa"): for i in int(_args.etapa): n.acesas[i] = true; n.abert[i] = 1.0; n.pegas = 3
	if n.n_acesas() == 5: n._comeca_final(); n.h.pos = n._volta
	if _args.has("altura"): n.h.pos = Vector3(0, float(_args.altura), 33); n._nasce_urutau(); n._comeca_fuga()
	if _args.has("luta"): # --luta=louva|lacraia|espreita: começa direto na cena, para testar
		var fl := clampi(n.n_acesas() - 1, 0, 4); n.h.pos = n.chao(Mapa.FLORES[fl], 9.0) + Vector3(14, 0, 14); n.flor = fl
		if _args.luta == "espreita": n.flor = -1; n._comeca_espreita()
		else: n._comeca_chefe(_args.luta)
	_ensaia_golpe(); _atualiza_forma(); _troca_lacraia(); _ant = n.h.pos; cam.aponta(Vector3(0.25, -0.02, -1).normalized()); cam.corta(n.h.pos + Vector3(0, 2, 6))
	if _args.has("abertura"): _demo = false; _abertura(false)
	elif _args.has("robo") or _args.has("direto"): _comeca()
	else: _demo = false; _abertura(false)
## a história encenada; volta: true quando foi pedida no título
func _abertura(volta: bool) -> void:
	_abre_volta = volta; modo = Modo.ABERTURA; _abre = Abertura.new(); add_child(_abre); _abre.comeca(self); if not _args.has("robo"): Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
func _acaba_abertura() -> void:
	clima.brilho_tela = clampf(float(Dados.opcoes.brilho), 0.5, 2.0); _abre.desmonta(); _abre.queue_free(); _abre = null; for t: String in _chefes: _chefes[t].visible = false
	heroi.visible = true; mata.ja(false); clima.progresso(0.0); clima.flores([0, 0, 0, 0, 0]); clima.ameaca(0.0); clima.ja(); _bh = heroi.global_basis
	if _abre_volta: _titulo()
	else: _comeca()
## "Menos aflição" troca a lacraia por um embuá de madeira e musgo; o modelo é escolhido ao nascer
func _troca_lacraia() -> void:
	if _vis.get("aracno", false) == bool(Dados.opcoes.aracno) or not (_chefes.has("lacraia") or _chefes.has("aranha")): return
	_vis["aracno"] = bool(Dados.opcoes.aracno); var t := "lacraia" if _chefes.has("lacraia") else "aranha"; _chefes[t].queue_free(); var c := ChefeModelo.criar(t); add_child(c); c.visible = false; _chefes[t] = c
func _T() -> Dictionary: return (n as Fase).T if n is Fase else {}
func _nome_chefe(t: String) -> Array: return _T().chefe if n is Fase else dados.falas.lacraia_mansa if t == "lacraia" and _vis.get("aracno", false) else dados.falas[t]
func _continuar() -> void:
	if modo == Modo.MORTE: _renasce(); return
	if Dados.jogo.noite.is_empty(): _nova(int(Dados.opcoes.dificuldade)); return
	var g: Dictionary = Dados.jogo.noite; var m := int(g.get("fase", 0)); if g.get("nova", false): _vai_para(m, _entra_terra.bind(m, g), true)
	else: _vai_para(m, _retoma_ja)
func _retoma_ja() -> void:
	_limpa(); n = _regra(int(Dados.jogo.noite.get("dific", 1))); mata.ja(false); _prepara_terra(); _troca_lacraia(); n.retomar(Dados.jogo.noite); _atualiza_forma(); _ant = n.h.pos; cam.aponta((n.objetivo() - n.h.pos).normalized()); cam.corta(n.h.pos + Vector3(0, 2, 6)); for k: String in ["voar", "subir", "semente", "tiro", "rasante", "investir"]: _ditas[k] = true
	_comeca()
func _sem_fim() -> void: _vai_para(0, _sem_fim_ja)
func _sem_fim_ja() -> void:
	_limpa(); n = Noite.new(dados, int(Dados.opcoes.dificuldade)); for i in range(1, 5): n.acesas[i] = true; n.abert[i] = 1.0
	n.mudas = clampi(int(Dados.jogo.terra_max), 0, 5); n._recalcula(); _atualiza_forma(); n.comeca_sem_fim(); _ant = n.h.pos; cam.corta(n.h.pos); cam.aponta((n.centro_flor() - n.h.pos).normalized()); _comeca(); ui.aviso(dados.falas.sem_fim[0], dados.falas.sem_fim[1], 4.0)
func _comeca() -> void: _demo = false; modo = Modo.JOGO; ui.hud(); _rato(true); _tema = ""; _t = 0
func _pausa() -> void: modo = Modo.PAUSA; ui.pausa(); _rato(false); Som.intensidade(0)
func _voltar() -> void:
	match modo:
		Modo.PAUSA, Modo.FOTO: _ajuda_foto(false); clima.foco(-1.0); ui.foto_modo(false); _comeca_de_novo()
		Modo.OPCOES, Modo.CREDITOS:
			if _volta_op == "titulo": _titulo()
			else: _pausa()
		_: _titulo()
func _comeca_de_novo() -> void: modo = Modo.JOGO; ui.hud(); _rato(true); _aperto.clear(); _acum = 0
func _ir(t: String) -> void:
	match t:
		"titulo", "sair_partida": _guarda_noite(); _titulo()
		"historia": _vai_para(0, func() -> void: _limpa(); n = Noite.new(dados, 0, 7); _abertura(true))
		"pausa": _pausa()
		"evoluir": _abre_evolucao(_pausa)
		"opcoes": _volta_op = "pausa" if modo == Modo.PAUSA else "titulo"; modo = Modo.OPCOES if modo != Modo.PAUSA else modo; ui.opcoes(_volta_op)
		"creditos": _volta_op = "titulo"; modo = Modo.CREDITOS; ui.creditos()
		"foto": modo = Modo.FOTO; cam.solta = true; ui.foto_modo(true); _rato(false); _ajuda_foto(true); _alvo_foco = cam.global_position.distance_to(heroi.global_position)
		"sair", "sair_jogo": _encerra()
		"jogo", "voltar": _comeca_de_novo()
		"renascer", "continuar": _renasce()
func _renasce() -> void: n.renascer(); _ant = n.h.pos; _limpa_bichos(); cam.aponta((n.objetivo() - n.h.pos).normalized() * Vector3(1, 0.2, 1)); cam.corta(n.h.pos); _comeca()
func _limpa_bichos() -> void:
	for id: int in _bichos: _bichos[id].queue_free()
	_bichos.clear()
func _escolheu(i: int) -> void: n.escolhe(i); _guarda_noite(); _eventos(); _comeca_de_novo()
func _avancar() -> void:
	match modo:
		Modo.FINAL: modo = Modo.CREDITOS; _volta_op = "titulo"; ui.creditos(); _musica("fim")
		Modo.CREDITOS: _titulo()
func _guarda_noite() -> void:
	if n == null or _demo or n.sem_fim or n.etapa != Noite.Etapa.VOO and n.etapa != Noite.Etapa.FINAL and n.etapa != Noite.Etapa.LUME: return
	Dados.jogo.noite = n.guardar(); Dados.salvar()

# ---------------------------------------------------------------- entrada
func _unhandled_input(e: InputEvent) -> void:
	if not _pronto: return
	if e is InputEventMouseMotion and (modo == Modo.JOGO or modo == Modo.FOTO and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT)): var s: float = 0.0021 * float(Dados.opcoes.sensibilidade); _giro += Vector2(e.screen_relative.x, e.screen_relative.y * (-1.0 if Dados.opcoes.inverter_y else 1.0)) * s
	if modo == Modo.CHEGADA:
		if (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.is_pressed() and not e.is_echo(): _cheg.toque(); get_viewport().set_input_as_handled()
		return
	if modo == Modo.CENA:
		if (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.is_pressed() and not e.is_echo(): _cena.toque(); get_viewport().set_input_as_handled()
		return
	if modo == Modo.ABERTURA:
		if (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.is_pressed() and not e.is_echo(): _abre.toque(); get_viewport().set_input_as_handled()
		return
	if modo != Modo.JOGO: return
	for a: String in ["investir", "nova", "apagar", "especial"]: if e.is_action_pressed(a) and not e.is_echo(): _aperto[a] = _t
	if e.is_action_pressed("pausa"): _pausa(); get_viewport().set_input_as_handled()
	elif e.is_action_pressed("evoluir") and not n.etapa in [Noite.Etapa.ESCOLHA, Noite.Etapa.ULTIMA, Noite.Etapa.REI, Noite.Etapa.MORTO, Noite.Etapa.AMANHECE, Noite.Etapa.VENCIDA, Noite.Etapa.MELHORIA]: Som.tocar("clique"); _abre_evolucao(_comeca_de_novo); get_viewport().set_input_as_handled()
	elif e.is_action_pressed("interagir") and not e.is_echo() and not n.sem_fim and n.no_santuario() and not n.pode_acender(): Som.tocar("clique"); _abre_evolucao(_comeca_de_novo); get_viewport().set_input_as_handled()
	elif e.is_action_pressed("foto"): _ir("foto"); get_viewport().set_input_as_handled()
func _controle() -> bool: return ui.aparelho() > 0
func _entrada() -> Dictionary:
	if _args.has("robo"): var r := Robo.joga(n, float(_args.get("pericia", "0.8"))); cam.aponta(cam.frente().slerp(r.mira, 0.14) if cam.frente().dot(r.mira) > -0.95 else cam.frente().rotated(Vector3.UP, 0.1)); return r
	var f := cam.frente(); var d := f.cross(Vector3.UP).normalized(); var x := Input.get_axis("esquerda", "direita"); var z := Input.get_axis("tras", "frente"); var y := Input.get_axis("descer", "subir"); var mv := (f * z + d * x + Vector3.UP * y).limit_length(1.0)
	var i := {"mover": mv, "mira": _mira(), "investir": _usa("investir"), "nova": _usa("nova"), "apagar": _usa("apagar"), "especial": _usa("especial"), "atirar": Input.is_action_pressed("atirar"), "interagir": Input.is_action_pressed("interagir"), "segura": Input.is_action_pressed("investir")}
	return i
func _usa(a: String) -> bool: # guarda o aperto por um instante, para não perder comando no meio de outro
	if not _aperto.has(a): return false
	if a == "investir" and n.h.inv_cd > 0 and _t - _aperto[a] < 0.18: return false
	if _t - _aperto[a] > 0.2 or a != "nova" or n.h.nova_cd <= 0: _aperto.erase(a)
	return true
func _mira() -> Vector3: # do olho da câmera para o ponto sob a mira, e daí para o herói
	var tam := get_viewport().get_visible_rect().size; var o := cam.project_ray_origin(tam * Vector2(0.5, 0.44)); var d := cam.project_ray_normal(tam * Vector2(0.5, 0.44)); var l := 70.0
	for b in n.bichos: if b.acao != "morre": var v: Vector3 = b.pos - o; var p := v.dot(d); if p > 6 and p < l and (v - d * p).length() < 1.6 + p * 0.02: l = p
	return (o + d * l - n.h.pos).normalized()

# ---------------------------------------------------------------- o quadro
func _process(dt: float) -> void:
	if not _pronto: return
	_folego(dt); dt = minf(dt, 0.1); if _args.has("passo"): dt = float(_args.passo)
	_t += dt; Dados.joga = modo != Modo.TITULO and modo != Modo.PAUSA and not _args.has("robo")
	match modo:
		Modo.TITULO, Modo.OPCOES, Modo.CREDITOS:
			if n != null: _quadro_titulo(dt)
			elif _fundo != null: _fundo.fundo(dt)
		Modo.PAUSA: Som.ouvinte(cam.global_transform)
		Modo.FOTO: _quadro_foto(dt)
		Modo.ABERTURA:
			if _abre.quadro(dt):
				_acaba_abertura(); if _args.has("ensaio"): print("ENSAIO OK"); get_tree().quit()
		Modo.CHEGADA: if _cheg.quadro(dt): _acaba_chegada()
		Modo.CENA: if _cena.quadro(dt): _acaba_cena()
		Modo.PASSAGEM, Modo.EVOLUI: pass
		_:
			if n != null: _quadro_jogo(dt)
			elif _fundo != null: _fundo.fundo(dt)
	if n == null: # trocando de terra, ou no epílogo, que já não tem regra rodando
		if _args.has("fotos") and modo == Modo.CENA: _fotografa()
		return
	if _args.has("salta"): _fotografa_saltando()
	elif _args.has("fotos"): _fotografa()
	if _args.has("robo"): _relata()
	if _args.has("contar"): _conta_ruins()
	if _args.has("medecam"): _mede_camera()
func _quadro_jogo(dt: float) -> void:
	_ritmo = move_toward(_ritmo, _alvo_ritmo, dt * 5.0); _lento -= dt
	if _lento <= 0: _alvo_ritmo = 1.0
	var joga := modo == Modo.JOGO or modo == Modo.MORTE or modo == Modo.FINAL; var passos := 0
	if modo == Modo.JOGO and _args.is_empty(): var rx := Input.get_axis("olhar_e", "olhar_d"); var ry := Input.get_axis("olhar_c", "olhar_b"); var s: float = Dados.opcoes.sensibilidade * (0.55 if n.quente() else 1.0) * (0.45 if Input.is_action_pressed("mirar") else 1.0); _giro += Vector2(rx * absf(rx) * 2.9, ry * absf(ry) * 2.0 * (-1.0 if Dados.opcoes.inverter_y else 1.0)) * dt * s
	if modo == Modo.JOGO: cam.gira(_giro)
	_giro = Vector2.ZERO
	if joga:
		_acum += dt * _ritmo
		if _args.has("acelera"): _acum = Noite.DT * int(_args.acelera) + 0.0001
		while _acum >= Noite.DT and passos < maxi(8, int(_args.get("acelera", "0"))):
			passos += 1; _acum -= Noite.DT; _ant = n.h.pos; if n.chefe != null: n.chefe["pp"] = n.chefe.pos; _ant_pts = n.chefe.pts.duplicate()
			for b in n.bichos: b["pp"] = b.pos
			var i := _entrada() if modo == Modo.JOGO else {"mover": Vector3.UP * 0.6 if modo == Modo.FINAL else Vector3.ZERO, "mira": n.h.mira}; if n.etapa == Noite.Etapa.AMANHECE: i = _rumo_do_sol()
			n.passo(i); _eventos(); if modo != Modo.JOGO and modo != Modo.MORTE and modo != Modo.FINAL: break
		if passos >= 8 and not _args.has("acelera"): _acum = 0
	var a := clampf(_acum / Noite.DT, 0, 1); _mostra(a, dt * _ritmo); _camera(a, dt); _hud(a, dt); _climax(dt); _aulas(dt)
## no fim ele voa sozinho: fura a copa e plana de frente para o sol
func _rumo_do_sol() -> Dictionary:
	var p: Vector3 = n.h.pos; var alvo := Clima.SOL_AZ * 110.0 + Vector3.UP * 214.0; var d := alvo - p; var lado := Vector3(p.x, 0, p.z); if p.y < 200: d = Vector3.UP * 20.0 + lado.normalized() * 5.0
	elif lado.length() < 60 and lado.normalized().dot(Clima.SOL_AZ) < 0.5: d += lado.normalized().cross(Vector3.UP) * 60.0 + lado.normalized() * 25.0
	return {"mover": d.limit_length(12.0) / 12.0 * 0.8, "mira": (Clima.SOL_AZ + Vector3.UP * 0.12).normalized()}
func _estado() -> Dictionary:
	var h: Dictionary = n.h; return {"pos": heroi.global_position, "vel": h.vel, "vel_local": heroi.global_basis.inverse() * (h.vel as Vector3), "mira": h.mira, "lume": h.lume / h.lume_max, "vida": h.vida / h.vida_max, "aceso": h.aceso, "brilho": h.brilho, "investida": h.inv, "atirando": h.atirando, "nova": h.nova, "rasante": h.rasante, "veloz": smoothstep(13.0, 40.0, (h.vel as Vector3).length()), "morto": h.morto, "t": h.t, "prog": n.progresso(), "carga": h.carga, "forte": h.forte, "muda": h.muda, "queima": h.queima, "deitado": h.deitado, "garra": h.garra, "especial": n.gp.carga if n.gp.ativo != "" else 0.0, "solta": 1.0 - smoothstep(0.0, 1.0, float(n.gp.vivo.t) / float(n.gp.vivo.dur)) if not n.gp.vivo.is_empty() else 0.0}
func _mostra(a: float, dt: float) -> void:
	dt = minf(dt, 0.05)  # as molas dos modelos estouram com passo grande
	var h: Dictionary = n.h; var p: Vector3 = h.pos if _ant.distance_to(h.pos) > 6 else _ant.lerp(h.pos, a); var olha: Vector3 = h.mira
	if h.inv > 0: olha = h.inv_dir
	elif (h.vel as Vector3).length() > 10 and not h.atirando: olha = (h.mira as Vector3).slerp((h.vel as Vector3).normalized(), 0.45) if (h.mira as Vector3).dot((h.vel as Vector3).normalized()) > -0.2 else h.mira
	olha.y = clampf(olha.y, -0.85, 0.85); if Vector2(olha.x, olha.z).length() < 0.05: olha -= _bh.z * 0.3
	var alvo := Basis.looking_at(olha.normalized(), Vector3.UP); _bh = _bh.orthonormalized().slerp(alvo, 1.0 - exp(-dt * (22.0 if h.inv > 0 else 11.0))); heroi.global_transform = Transform3D(_bh, p); var est := _estado(); heroi.mostrar(est, dt); gfx.mostrar(n.gp, p, heroi.golpes.ponta(), dt); afx.mostrar(n, p, _chefes.breu.bicho.ferrao() if _chefes.has("breu") else p, dt); cam.tonta = move_toward(cam.tonta, 1.0 if h.tonto > 0.0 else 0.0, dt * 3.0)
	var am: float = n.ameaca; var j := {"h": est, "cam": cam.global_transform, "t": h.t, "ameaca": am, "prog": n.progresso()}
	mata.mostrar(j, dt); clima.progresso(n.progresso()); clima.flores(n.abert); clima.ameaca(am)
	if mar != null: clima.amanhecer(n.sol)
	if n is Fase: _terras.mostra(dt)
	else: fx.marcas(n.lista_marcas(), dt)
	var fuga := n.etapa == Noite.Etapa.FUGA; var dia := n.etapa == Noite.Etapa.AMANHECE; if mar != null: mar.mostrar(fuga, dia, dt)
	clima.acima(smoothstep(168.0, 186.0, cam.global_position.y) if fuga or dia else 0.0); clima.mostrar(j, dt)
	if (cam.global_position.y > 164.0 and (fuga or dia)) != bool(_vis.get("alto", false)): _vis["alto"] = not bool(_vis.get("alto", false)); mata.alto(_vis.alto)
	for i in n.nf: mata.flor(i, n.abert[i] if n.flor != i or n.etapa != Noite.Etapa.ONDAS else 0.12 + 0.10 * n.onda, n.flor_vida / 100.0 if n.flor == i and n.etapa == Noite.Etapa.ONDAS else 1.0)
	for i in _sem.size():
		if n is Fase: _sem[i].global_position = n.sementes[i].pos
		_sem[i].mostrar(n.sementes[i].tem and not n.sem_fim and float(n.sementes[i].get("queda", 0.0)) > -0.5, p, dt)
	_mostra_bichos(a, dt); _mostra_chefe(a, dt)
	var pj: Array = []; for t in n.tiros: pj.append({"pos": t.pos - t.vel * Noite.DT * (1.0 - a), "vel": t.vel, "tipo": t.tipo, "id": t.id, "lanca": t.get("lanca", false), "pisco": t.get("pisco", false), "jeito": t.get("jeito", "")})
	if n is Fase: for q in (n as Fase).nuvens: pj.append({"pos": q.pos, "vel": q.vel, "tipo": "po", "id": q.id, "t": q.t})
	fx.projeteis(pj, dt); var fg: Array = []; for g in n.gotas: if not g.has("ambar"): fg.append({"pos": g.pos - g.vel * Noite.DT * (1.0 - a), "id": g.id})
	fx.fagulhas(fg, dt); _mostra_ambar(p); _mostra_pisco(p, dt); Som.ouvinte(cam.global_transform); Som.estado(est, am, dt); Som.progresso(n.progresso())
func _mostra_ambar(p: Vector3) -> void:
	var l: Array = []; if not n.sem_fim and not _demo: for q in n.pepitas: if q.tem: l.append(q.pos)
	if _sant != null and not n.sem_fim: _sant.mostrar(p, not _demo and _pode_evoluir(), n.h.t, Noite.DT)
	_ambar.mostrar(l, n.gotas.filter(func(g: Dictionary) -> bool: return g.has("ambar")), p, n.h.t)
## o Pisco voa ao lado; na decisão final chega perto e oferece a luz
func _mostra_pisco(p: Vector3, dt: float) -> void:
	_pisco.visible = n.pisco_aqui() and n.h.has("comp") and not _demo; if not _pisco.visible: return
	var q: Vector3 = n.h.comp; var v: Vector3 = n.h.get("comp_v", Vector3.ZERO); var d: Vector3 = n.h.mira; var hum := "voa"; var br := 1.0
	if n.etapa == Noite.Etapa.ESCOLHA: d = p - q; v = Vector3.ZERO; hum = "da_luz"; br = 1.0 - 0.25 * float((n as Fase).esc.k)
	elif n.etapa == Noite.Etapa.ULTIMA: br = lerpf(0.5, 0.08, clampf((n as Fase).ult / 4.0, 0, 1)); hum = "triste"
	elif n.etapa == Noite.Etapa.REI: br = 0.7; hum = "olha"
	if Vector2(d.x, d.z).length() < 0.05: d = Vector3.FORWARD
	_pisco.global_transform = Transform3D(Basis.looking_at(Vector3(d.x, clampf(d.y, -0.5, 0.5), d.z).normalized()), q); _pisco.mostrar({"pos": q, "vel": v, "dir": d, "brilho": br, "humor": hum, "t": n.h.t}, dt)
const NASCE := 0.55; const SAI := 0.35; var _idade := {}; var _saindo: Array = [] # ninguém brota pronto nem some num quadro só
const COR_BICHO := {"mutuca": Color(1.0, 0.30, 0.12), "vespa": Color(1.0, 0.62, 0.12), "bombardeiro": Color(1.0, 0.42, 0.10), "bruxa": Color(0.66, 0.50, 1.0), "libelula": Color(0.35, 0.95, 1.0), "barata": Color(1.0, 0.55, 0.25), "gafanhoto": Color(0.75, 1.0, 0.35), "abelha": Color(1.0, 0.78, 0.25), "aranhinha": Color(0.75, 0.55, 1.0), "aleluia": Color(1.0, 0.85, 0.55)}
func _mostra_bichos(a: float, dt: float) -> void:
	var vivos := {}; var nh := 0
	for b in n.bichos:
		vivos[b.id] = true; var m: BichoModelo = _bichos.get(b.id)
		if m == null: m = _reserva[b.tipo].pop_back() if not _reserva[b.tipo].is_empty() else null; if m == null: m = BichoModelo.criar(b.tipo); add_child(m)
		if not _bichos.has(b.id): m.visible = true; _bichos[b.id] = m; _idade[b.id] = 0.0; if not _demo: fx.solta("poeira", b.pos, Vector3.UP, 0.6)
		_idade[b.id] = minf(1.0, float(_idade[b.id]) + dt / NASCE); var cr := maxf(0.04, smoothstep(0.0, 1.0, _idade[b.id]))
		var pa: Vector3 = b.get("pp", b.pos); var p: Vector3 = b.pos if pa.distance_to(b.pos) > 4 else pa.lerp(b.pos, a); if n is Fase: p.y += _terras.assenta(b, p)
		var d: Vector3 = b.dir; var up := Vector3.UP if absf(d.y) < 0.97 else Vector3.BACK; m.global_transform = Transform3D(Basis.looking_at(d, up).scaled_local(Vector3.ONE * float(b.escala) * cr), p)
		m.mostrar({"id": b.id, "tipo": b.tipo, "pos": p, "vel": b.vel, "dir": d, "vida": b.vida / b.vida_max, "acao": b.acao, "k": clampf(b.k, 0, 1), "elite": b.elite, "escala": b.escala, "alvo": b.alvo, "t": b.t}, dt)
		if b.acao != "morre" and nh < 48: var c: Color = COR_BICHO[b.tipo]; c.a = 0.30 + (0.9 * clampf(b.k, 0, 1) if b.acao == "prepara" else 0.0); _halos.set_instance_transform(nh, Transform3D(Basis.from_scale(Vector3.ONE * float(b.escala) * cr), p)); _halos.set_instance_color(nh, c); nh += 1
	_halos.visible_instance_count = nh
	for id: int in _bichos.keys(): if not vivos.has(id): _saindo.append([_bichos[id], 1.0, (_bichos[id] as Node3D).transform]); _bichos.erase(id); _idade.erase(id)
	for s: Array in _saindo: s[1] -= dt / SAI; (s[0] as Node3D).transform = (s[2] as Transform3D).scaled_local(Vector3.ONE * maxf(0.03, float(s[1]))); if s[1] <= 0.0: (s[0] as Node).queue_free()
	_saindo = _saindo.filter(func(s: Array) -> bool: return s[1] > 0.0)
	Som.enxame(n.bichos.filter(func(b: Dictionary) -> bool: return b.acao != "morre"))
func _mostra_chefe(a: float, dt: float) -> void:
	var c: Dictionary = n.chefe if n.chefe != null else {}; if c.is_empty() and not n.u.is_empty() and _chefes.has(n.u.tipo): c = n.u
	var fica := n.corpos.map(func(x: Dictionary) -> String: return x.tipo); for t: String in _chefes: if c.get("tipo", "") != t and not t in fica: _chefes[t].visible = false
	_mostra_corpos(dt)
	if c.is_empty(): return
	var m: ChefeModelo = _chefes[c.tipo]; var pa: Vector3 = c.get("pp", c.pos); var p: Vector3 = c.pos if pa.distance_to(c.pos) > 5 else pa.lerp(c.pos, a); var e := c.duplicate(); e.pos = p; e.vida = float(c.get("vida", 1.0)) / float(c.get("vida_max", 1.0)); e.k = clampf(c.get("k", 0.0), 0, 1); e["fase"] = c.get("fase", 1); e["vel"] = c.get("vel", Vector3.ZERO); e["alvo"] = c.get("alvo", n.h.pos); e["pts"] = c.get("pts", []); m.visible = true
	if not n.u.is_empty() and n.chefe == null and not n is Fase:
		if c.acao == "canto": # chega do alto, sem barulho, e vira toco
			var k := clampf((c.t - 1.0) / 2.4, 0, 1); m.visible = k > 0; e.acao = "voa" if k < 0.72 else "pousa"; e.k = clampf((k - 0.72) / 0.28, 0, 1); p += (Vector3.UP * 75.0 - c.dir * 95.0) * pow(1.0 - k, 1.7); e.vel = (c.dir * 95.0 + Vector3.DOWN * 75.0) * 0.5
		elif c.acao == "voa": e.vel = c.dir * 26.0 + Vector3.UP * 17.0
	_assentou.erase(m.get_instance_id())
	if c.acao == "some" and c.tipo != "louva": m.visible = c.k < 0.98 # o louva-a-deus camuflado continua lá, quase transparente
	e["abertura"] = bool(c.get("abertura", false)) or float(c.get("brecha", 0.0)) > 0.0
	if not (c.pts if c.has("pts") else []).is_empty() and _ant_pts.size() == c.pts.size():
		var pts: Array = []; for i in c.pts.size(): pts.append((_ant_pts[i] as Vector3).lerp(c.pts[i], a))
		e.pts = pts
	_posa_chefe(m, c, p)
	if c.tipo == "lacraia":
		if c.acao in ["corre", "enrola", "bola"]: Som.tocar("lacraia_corre", p)
	e.pos = p; m.mostrar(e, dt)
	if c.tipo == "urutau" and c.acao in ["voa", "persegue"]: _asa_t -= dt; if _asa_t <= 0: _asa_t = 0.95; Som.tocar("urutau_asas", p)
func _posa_chefe(m: ChefeModelo, c: Dictionary, p: Vector3) -> void:
	var d: Vector3 = c.dir; d = d.normalized() if d.length() > 0.1 else Vector3.FORWARD
	if n is Fase: m.visible = _terras.posa(m, c, p)
	else: m.global_transform = Transform3D(Basis.looking_at(d, Vector3.UP if absf(d.y) < 0.97 else Vector3.BACK), p) if c.tipo != "lacraia" else Transform3D.IDENTITY
## os vencidos continuam deitados no lugar. O modelo assenta por uns segundos e depois não custa mais nada: fica a última pose
var _assentou := {}
func _mostra_corpos(dt: float) -> void:
	for c in n.corpos:
		var m: ChefeModelo = _chefes.get(c.tipo); if m == null: continue
		m.visible = true; var id := m.get_instance_id(); var q: float = _assentou.get(id, 0.0); if q > 3.0: continue
		_assentou[id] = q + dt; var e := c.duplicate(); e.vida = 0.0; _posa_chefe(m, c, c.pos)
		if m.bicho.acao != "morre": for i in 90: m.mostrar(e, 0.033) # jogo retomado: já aparece deitado
		m.mostrar(e, dt)
func _camera(a: float, dt: float) -> void:
	var h: Dictionary = n.h; var p := heroi.global_position; var v := smoothstep(13.0, 40.0, (h.vel as Vector3).length())
	if n.etapa == Noite.Etapa.AMANHECE:
		_fim_t += dt; var sd := Clima.SOL_AZ.rotated(Vector3.UP, lerpf(-0.42, 0.30, smoothstep(0.0, 26.0, _fim_t))); var la := sd.cross(Vector3.UP); cam.cinema(p - sd * 7.6 + Vector3.UP * 1.5, p + sd * 6.0 - la * 3.4 + Vector3.UP * 0.9, 50, dt, 1.6); return
	if n is Fase and _terras.camera(dt): return
	if modo == Modo.MORTE or n.etapa == Noite.Etapa.MORTO: cam.cinema(p + cam.global_basis.z * 4.5 + Vector3.UP * 2.0, p, 46, dt, 1.2); return
	cam.recua = 0.0
	if n.chefe != null and n.chefe.tipo == "breu": cam.recua = 1.0 - smoothstep(26.0, 60.0, p.distance_to(n.chefe.pos))
	cam.segue(p, h.vel, v, h.inv, (1.0 - h.brilho) if not h.aceso else 0.0, dt)

# ---------------------------------------------------------------- telas em jogo
func _tela(p: Vector3) -> Dictionary:
	var tam := get_viewport().get_visible_rect().size; var atras := cam.is_position_behind(p); var s := cam.unproject_position(p); if atras: s = tam * 0.5 - (s - tam * 0.5).normalized() * tam.length()
	return {"pos": s, "fora": atras or not Rect2(tam * 0.05, tam * 0.9).has_point(s), "dist": p.distance_to(n.h.pos), "k": 0.0}
func _pode_evoluir() -> bool: return (n.pode_comprar() or n.gp.pode_algo(n)) and not n.etapa in [Noite.Etapa.ESCOLHA, Noite.Etapa.ULTIMA, Noite.Etapa.REI]
## o que o mapa do canto mostra: o chão vem pronto de `MiniMapa`; aqui vão as marcas, em posição do mundo
func _dados_mapa() -> Dictionary:
	var E := Noite.Etapa; if not Dados.opcoes.get("minimapa", true) or n.etapa in [E.FUGA, E.ESCOLHA, E.ULTIMA, E.REI, E.AMANHECE]: return {}
	var l: Array = []; for k in n.nf: l.append(["flor_acesa" if n.acesas[k] else "flor", Mapa.FLORES[k], k == n.flor])
	if not n.sem_fim: var s := Mapa.santuario(); l.append(["santuario", Vector2(s.x, s.z), _pode_evoluir()])
	if n.etapa in [E.VOO, E.FINAL, E.LUME]: var o := n.objetivo(); l.append(["objetivo", Vector2(o.x, o.z), true])
	for b in n.bichos: if b.acao != "morre": l.append(["inimigo", Vector2(b.pos.x, b.pos.z), false])
	if n.chefe != null and n.chefe.acao != "morre": l.append(["chefe", Vector2(n.chefe.pos.x, n.chefe.pos.z), true])
	var f := -cam.global_basis.z; return {"imagem": MiniMapa.imagem(), "meio": MiniMapa.meio, "pos": Vector2(n.h.pos.x, n.h.pos.z), "giro": atan2(f.x, -f.z), "mira": atan2(n.h.mira.x, -n.h.mira.z), "marcas": l}
func _hud(_a: float, dt: float) -> void:
	if modo != Modo.JOGO: return
	var h: Dictionary = n.h; var mk: Array = []; var ob := ""; var E := Noite.Etapa; var nova_ := n is Fase; var pn: Array = _terras.painel(mk) if nova_ else ["", "", 0.0]; ob = pn[0]
	match n.etapa if not nova_ else -1:
		E.VOO:
			var alvo := n.objetivo(); var sem := n.pegas < 3; var m := _tela(alvo); m.tipo = "objetivo" if sem else "flor"; if n.u.is_empty() or n.u.acao == "canto": mk.append(m)
			if sem: ob = ["Encontre três sementes de lume", "Faltam duas sementes", "Falta uma semente"][clampi(n.pegas, 0, 2)]
			else: var f := _flor_de(alvo); ob = "Leve o lume até a " + String(dados.flores[f].nome)
			if not n.u.is_empty() and n.u.acao != "voa": ob = "Não deixe que ele veja a sua luz"
		E.ONDAS: ob = "Defenda a flor" if not n.sem_fim else "Aguente"
		E.CHEFE: ob = ""
		E.FINAL: if n.chefe == null: var m := _tela(n.objetivo()); m.tipo = "objetivo"; mk.append(m); ob = "Voe até a Árvore-Mãe"
		E.FUGA: ob = "Suba até furar a copa"
	for b in n.bichos:
		if b.acao == "morre": continue
		var m := _tela(b.pos); if m.dist > 95 and not m.fora: continue
		m.tipo = "inimigo"; m.k = b.vida / b.vida_max; if b.acao == "prepara" and not b.get("na_flor", false): m.tipo = "perigo"; m.k = b.k
		if not m.fora and m.tipo == "inimigo" and m.k > 0.99: continue
		mk.append(m)
	if not nova_ and n.chefe != null and n.chefe.acao in ["golpe", "gira", "bote", "salto", "mergulha"]: var m := _tela(n.chefe.pos + Vector3.UP * 4); m.tipo = "perigo"; m.k = clampf(n.chefe.k / {"golpe": 0.5, "gira": 0.45, "bote": 0.45, "salto": 0.86, "mergulha": 1.0}[n.chefe.acao], 0, 1); mk.append(m)
	if not nova_ and n.u.get("acao", "") in ["mergulha", "grita"]: var m := _tela(n.u.pos); m.tipo = "perigo"; m.k = n.u.k if n.u.acao == "mergulha" else 0.1; mk.append(m)
	var ch: Variant = null; if n.chefe != null and n.chefe.acao != "morre" and not n.etapa in [E.FUGA, E.ESCOLHA, E.ULTIMA, E.REI]: ch = {"nome": _nome_chefe(n.chefe.tipo)[0], "vida": maxf(0, n.chefe.vida / n.chefe.vida_max), "aberta": n._guarda_aberta()}
	var tam := get_viewport().get_visible_rect().size; var it: String = pn[1]; if not nova_ and (n.pode_acender() or n.inter > 0): it = "Segure para acordar a flor"
	if it == "" and not n.sem_fim and n.perto_santuario() and n.etapa in [E.VOO, E.LUME, E.FINAL]: it = String(dados.santuario.usar) if n.no_santuario() else "[ ]" + String(dados.santuario.sossego)
	if not n.sem_fim and n.bichos.is_empty() and n.chefe == null and n.u.is_empty() and n.etapa in [E.VOO, E.LUME, E.FINAL] and not n.perto_santuario() and (_pode_evoluir() or h.pos.distance_to(Mapa.santuario()) < 60.0): var ms := _tela(Mapa.santuario() + Vector3.UP * Santuario.ALTO); ms.tipo = "santuario"; mk.append(ms)
	var d := {"vida": h.vida / h.vida_max, "vida_max": h.vida_max / 20.0, "lume": h.lume / h.lume_max, "aceso": h.aceso, "investida_pronta": 1.0 - h.inv_cd / h.inv_cd_max, "carga": h.carga, "especial_id": (n.gp.via_ativa() if n.gp.via_ativa() != "" else n.gp.ativo), "especial_pronta": n.gp.carga if n.gp.vivo.is_empty() else 0.0, "ambar": n.ambar, "pode_evoluir": _pode_evoluir(), "evoluir_txt": "[Tab] Evoluir" if n.sem_fim else String(dados.santuario.levar), "apagar_pronta": n.apagar_pronta() if h.cego <= 0.0 else 0.0, "mapa": _dados_mapa(), "calado": n.etapa == E.ESCOLHA, "nova_pronta": (1.0 - h.nova_cd / 2.6) if h.lume >= n.custo_nova() else minf(0.98, h.lume / n.custo_nova()), "rasante": h.rasante, "sequencia": n.seq, "ameaca": n.ameaca if not (n is Fase and n.chefe != null and n.exposto < 0.02 and n.chefe.acao != "olhos") else 0.0, "exposto": n.exposto, "sem_aviso": n.etapa == E.FUGA, "escondido": n.escondido, "onda": n.onda if n.etapa == E.ONDAS else 0, "ondas": 0 if n.sem_fim else (3 if not n is Fase else (_T().ondas[mini(n.nf - 1, n.n_acesas())] as Array).size()), "restam": n.bichos.size() + n._pend.size() if n.etapa == E.ONDAS else 0, "flor": clampf(n.flor_vida / 100.0, 0, 1) if n.etapa == E.ONDAS and not n.sem_fim else -1.0, "chefe": ch, "marcadores": mk, "mira": tam * Vector2(0.5, 0.44), "mira_quente": n.quente(), "objetivo": ob, "interagir": it, "interagir_k": pn[2] if nova_ else n.inter}
	ui.quadro(d, dt)
func _flor_de(p: Vector3) -> int:
	var m := 0; for k in n.nf: if Vector2(p.x, p.z).distance_to(Mapa.FLORES[k]) < Vector2(p.x, p.z).distance_to(Mapa.FLORES[m]): m = k
	return m
func _climax(dt: float) -> void:
	var E := Noite.Etapa; var luta := not n.bichos.is_empty(); _luta_t = 5.0 if luta else _luta_t - dt; var tema := "voo"; var inte := 0.0
	match n.etapa:
		E.ONDAS: tema = "combate"; inte = clampf(n.bichos.size() / 9.0 + n.onda * 0.12, 0.15, 1.0)
		E.CHEFE: tema = "chefe" if n.chefe != null and n.chefe.acao != "morre" else ""; inte = ((n.chefe.fase - 1) * 0.5) if n.chefe != null else 0.0
		E.FINAL: tema = "espreita" if n.chefe == null or n.chefe.acao == "tronco" else "chefe"; inte = 0.4 if n.chefe != null and n.chefe.fase == 1 else 1.0
		E.FUGA: tema = "chefe"; inte = 1.0
		E.AMANHECE: tema = "amanhecer"
		E.MORTO: tema = ""
		_: tema = "espreita" if not n.u.is_empty() and n.u.acao != "voa" else ("combate" if _luta_t > 0 and n.etapa == E.VOO else "calma" if n.etapa == E.VOO and not n.sem_fim and (n.pegas < ceili(n.preciso * 0.6) or _tema == "calma" and n.pegas < n.preciso) else "voo"); inte = 0.3 if tema == "combate" else 0.0
	if n is Fase:
		var ct := _terras.climax(); if modo == Modo.PASSAGEM or modo == Modo.FINAL: return
		if not ct.is_empty(): tema = ct[0]; inte = ct[1]
	_musica(tema); Som.intensidade(inte)
	if n.etapa == E.AMANHECE:
		var fr: Array = dados.final; if _fim_t > 5.0 and _fim_k == 0: _fim_k = 1; _conta(fr[0], 5.5)
		elif _fim_t > 12.0 and _fim_k == 1: _fim_k = 2; _conta(fr[1], 5.5)
		elif _fim_t > 19.0 and _fim_k == 2: _fim_k = 3; _conta(fr[2], 5.0)
		elif _fim_t > 25.0 and not _final_ok:
			_final_ok = true; Dados.jogo.venceu = true; print("AMANHECEU")
			if _args.has("robo") and not _args.has("jornada"): get_tree().quit()
			else: _acaba_terra()
			return
	if n.etapa == E.MORTO and n.h.morto >= 1 and modo == Modo.JOGO:
		modo = Modo.MORTE; if n.sem_fim: Dados.jogo.recorde_onda = maxi(int(Dados.jogo.recorde_onda), n.onda)
		Dados.jogo.mortes = int(Dados.jogo.mortes) + 1; Dados.salvar(); _rato(false); ui.morte(dados.mortes[_rg.randi() % dados.mortes.size()] if not n.sem_fim else "Você segurou até a onda %d." % n.onda, true)
		if _args.has("robo"): _renasce()
	if n.etapa == E.MELHORIA and modo == Modo.JOGO and n.h.t > 0:
		if _vis.get("carta", -1.0) < 0: _vis["carta"] = 1.5
		_vis.carta -= dt if not _args.has("acelera") else 1.0; if _vis.carta <= 0: _vis.carta = -1.0; modo = Modo.CARTAS; ui.melhorias(n.opcoes); _rato(false); if _args.has("robo"): _escolheu(0)
## a jornada inteira acabou
## a explosão: guarda o placar e entrega a tela ao epílogo
func _comeca_final_cena() -> void:
	_placar = {"tempo": n.tempo, "derrotados": n.derrotados, "mortes": n.mortes, "melhor_sequencia": n.melhor_seq}; Dados.jogo.venceu = true; Dados.jogo.completou = true; Dados.jogo.noite = {}; Dados.salvar(); _final_ok = true
	if _pressa(): _fim_de_tudo()
	else: _toca_cena(Epilogo.new(), _fim_de_tudo)
func _fim_de_tudo() -> void:
	modo = Modo.FINAL; Dados.jogo.venceu = true; Dados.jogo.completou = true; Dados.jogo.noite = {}; Dados.salvar(); _rato(false); ui.final(_placar)
## narração opcional: se existir assets/vozes/<md5>.ogg ou .mp3 (ferramentas/gerar_vozes.py), toca junto com a legenda
static func voz_de(t: String) -> String:
	if t == "": return ""
	for e: String in ["ogg", "mp3"]: var c := "res://assets/vozes/%s.%s" % [t.md5_text().left(10), e]; if ResourceLoader.exists(c): return c
	return ""
func _narra(t: String) -> void:
	var c := voz_de(t); if c == "": return
	if _voz == null: _voz = AudioStreamPlayer.new(); _voz.bus = "Voz"; add_child(_voz)
	_voz.stream = load(c); _voz.play(); Som.narra(_voz)
## legenda com voz. Se o narrador ainda está falando, espera a vez (no máximo duas frases na fila)
func _conta(t: String, s := 4.0) -> void:
	if t == "": return
	if _voz != null and _voz.playing:
		if _fila_voz.size() < 2: _fila_voz.append([t, s])
	else:
		ui.legenda(t, s); _narra(t)
	if _voz != null and _voz.playing and _voz.stream != null and ui.legenda_atual() == t: ui.legenda(t, maxf(s, _voz.stream.get_length() + 0.6))
## frase marcada para daqui a pouco
func _conta_em(espera: float, t: String, s := 6.0) -> void: if t != "": _marcadas.append([espera, t, s])
func _fila_da_voz(dt: float) -> void:
	for m: Array in _marcadas.duplicate(): m[0] -= dt; if m[0] <= 0.0: _marcadas.erase(m); _conta(m[1], m[2])
	if not _fila_voz.is_empty() and (_voz == null or not _voz.playing): var q: Array = _fila_voz.pop_front(); _conta(q[0], q[1])
func _musica(t: String) -> void: if t != _tema: _tema = t; Som.musica(t)
func _texto(k: String) -> String:
	if n is Fase and _T().dicas.has(k): return _T().dicas[k]
	return dados.dicas.get(k + "_c", dados.dicas[k]) if _controle() or k == "investir" and Dados.teclas(k).size() < 2 else dados.dicas[k] # tecla trocada é uma só: "[K] ou [K]" não
func _diz(k: String, s := 6.0) -> bool:
	if _ditas.has(k) or _dica_t > 0: return false
	_ditas[k] = true; _dica_t = s + 0.8; ui.dica(_texto(k), s); _guia_dica(k); return true
# ---- a guia: a voz ensina, e uma luz aparece com ela
var _guia: Guia; var _fala_guia := ""; var _guia_t := {}; var _parado := 0.0; var _marco := ""
## a voz não lê tecla: ou há uma frase própria em `guia.dicas`, ou ela lê a dica inteira
func _guia_dica(k: String) -> void:
	var G: Dictionary = dados.guia.dicas; var t: String = ""; var nome: String = Mapa.NOMES[Mapa.mundo]
	if G.has(nome + "." + k): t = G[nome + "." + k]
	elif n is Fase and _T().dicas.has(k): t = _T().dicas[k]
	else: t = G.get(k, "")
	if t == "" or _demo: return
	if k in ["apagar", "olhos", "bebe", "tecela"]: _fila_voz.clear()
	if _voz != null and _voz.playing and not k in ["apagar", "olhos", "bebe", "tecela"]: return # não atropela a história; a dica escrita está na tela
	_fala_guia = t; _narra(t) # a dica escrita, com a tecla, já está na tela: não se escreve duas vezes
## frases que podem voltar: cada uma tem o seu descanso, e entre duas quaisquer passam ao menos 11 segundos
func _guia_diz(k: String, descanso: float) -> void:
	if _demo or _t < float(_guia_t.get(k, 0.0)) or _t < float(_guia_t.get("", 0.0)) or _voz != null and _voz.playing or not _fila_voz.is_empty(): return
	var l: Array = dados.guia.sempre[k]; var i := int(_guia_t.get(k + "#", 0)); _guia_t[k + "#"] = i + 1; _guia_t[k] = _t + descanso * (1.0 + 0.5 * i); _guia_t[""] = _t + 11.0; _fala_guia = l[i % l.size()]; ui.legenda(_fala_guia, 3.6); _narra(_fala_guia)
func _guia_atenta(dt: float) -> void:
	var h: Dictionary = n.h; var E := Noite.Etapa; var m := "%d %d %d" % [n.etapa, n.n_acesas(), n.pegas]; _parado = _parado + dt if m == _marco else 0.0; var novo := m != _marco; _marco = m
	if h.vida < h.vida_max * 0.28 and n.etapa in [E.ONDAS, E.CHEFE, E.VOO]: _guia_diz("ferido", 45.0)
	if n.etapa == E.VOO:
		if n.pegas >= n.preciso and n.u.is_empty() and _parado > 1.6: _guia_diz("cheia", 150.0)
		if _parado > 75.0 and n.u.is_empty() and n.bichos.is_empty(): _guia_diz("perdido", 60.0)
	elif n.etapa == E.ONDAS:
		if n.flor_vida < 38.0: _guia_diz("flor_fraca", 30.0)
		elif _parado > 4.0 and not novo: _guia_diz("defenda", 200.0)
	elif n.etapa == E.CHEFE and n.chefe != null and float(n.chefe.get("brecha", 0.0)) > 0.6: _guia_diz("brecha", 50.0)
	if n.gp.pronto() and _ditas.has("especial") and (n.bichos.size() >= 4 or n.chefe != null and n.chefe.acao != "morre"): _guia_diz("especial", 110.0)
	if h.lume < h.lume_max * 0.10 and n.etapa in [E.ONDAS, E.VOO, E.CHEFE] and h.aceso: _guia_diz("lume", 90.0)
func _guia_luz(dt: float) -> void:
	if _guia == null: return
	var fala := _fala_guia != "" and modo == Modo.JOGO and (_voz != null and _voz.playing or ui.legenda_atual() == _fala_guia); if not fala and (_voz == null or not _voz.playing): _fala_guia = ""
	_guia.mostrar(fala, heroi.global_position, n.objetivo(), cam.global_transform, dt)
## ensina só o que faz falta, na hora em que faz falta
func _aulas(dt: float) -> void:
	_dica_t -= dt; if modo == Modo.JOGO: _fila_da_voz(dt)
	_guia_luz(dt); if modo != Modo.JOGO or n.sem_fim: return
	_guia_atenta(dt)
	if n is Fase: _terras.aulas()
	var h: Dictionary = n.h; if n.etapa == Noite.Etapa.VOO and n.u.is_empty() and n.n_acesas() == 0 and not n is Fase:
		if h.t > 0.8: _diz("voar", 5.0)
		if h.t > 7: _diz("semente", 5.0)
		if h.t > 14: _diz("subir", 4.5)
		if n.pegas > 0 and n.bichos.is_empty(): _diz("rasante", 6.0)
	if n.pode_comprar() and n.bichos.is_empty() and n.chefe == null and not n.sem_fim: _diz("ambar", 7.0)
	if n.no_santuario() and not n.sem_fim: _diz("santuario", 6.0)
	if n.etapa == Noite.Etapa.VOO and n.bichos.is_empty() and h.t > 24.0: _diz("pepita", 5.0)
	if n.mudas >= 1 and not n.bichos.is_empty(): _diz("carga", 7.0)
	if n.chefe != null and n.chefe.acao != "surge": _diz("esquiva", 6.5)
	if n.chefe != null and Ataques.cacando(n.chefe) and not _ditas.has("longe"): _dica_t = 0; _diz("longe", 6.5)
	elif n.chefe != null and n.chefe.acao in ["espinho", "bola", "guincho"] and not _ditas.has(n.chefe.acao): _dica_t = 0; _diz(n.chefe.acao, 5.5)
	elif not n.gosmas.is_empty() and not _ditas.has("gosma"): _diz("gosma", 5.5)
	if n.gp.tem.is_empty() and n.gp.pode_algo(n) and n.bichos.is_empty() and n.chefe == null: _diz("golpes", 7.0)
	if n.estilo == "" and n.bichos.is_empty() and n.chefe == null and n.arv.values().max() >= 2: _diz("estilo", 7.0)
	if not n.bichos.is_empty():
		_diz("tiro", 4.0); if n.derrotados > 2: _diz("investir", 6.0)
		if n.derrotados > 14 and h.lume > 55: _diz("nova", 5.0)
		for b in n.bichos: if b.tipo in ["bombardeiro", "bruxa"] and not _ditas.has(b.tipo): _diz(b.tipo, 6.0)
	if n.u.get("acao", "") == "olha": if h.aceso: if not _ditas.has("apagar") and not n is Fase: _dica_t = 0; _diz("apagar", 6.0)
	if n.u.get("acao", "") == "voa" and not h.aceso: _diz("acender", 4.0)
	if n.etapa == Noite.Etapa.FINAL and n.chefe != null and n.chefe.acao == "olha": if not _ditas.has("olhos"): _dica_t = 0; _diz("olhos", 6.0)

# ---------------------------------------------------------------- o que aconteceu neste passo
var gfx: GolpesFx; var afx: AtaquesFx
func _evento_golpe(nome: String, p: Vector3, d: Vector3, v: float, perto: float, mudo: bool) -> void:
	gfx.evento(nome, p, d, v); if not mudo and Som.E.has(nome): Som.tocar(nome, Vector3.INF if nome in ["especial_pronto", "especial_falta"] else p)
	match nome:
		"trovao": clima.clarao(p, Color(0.62, 0.74, 1.0), 1.6 if v >= 1.0 else 0.8); cam.treme((0.34 if v >= 1.0 else 0.22) * perto)
		"especial_raio": cam.soco(-0.35); cam.treme(0.35); clima.clarao(p, Color(1.0, 0.78, 0.42), 1.0)
		"especial_trovao": cam.treme(0.3); cam.soco(0.4)
		"especial_abalo", "especial_abre": gfx.planta(Noite.chao(Vector2(p.x, p.z)), 11.0 if not n.gp.espinhos.is_empty() else (14.5 if nome == "especial_abalo" else 9.0), 5.6 if not n.gp.espinhos.is_empty() else 0.75); cam.treme(0.75); cam.soco(1.0); _parada(0.10)
		"especial_enxame": cam.soco(0.4)
		"especial_sol_fim": clima.clarao(p, Color(1.0, 0.72, 0.36), 1.8); cam.treme(0.7 * perto); _parada(0.06)
		"especial_pronto": if not mudo and not _ditas.has("especial"): _dica_t = 0.0; _diz("especial", 6.5)
func _eventos() -> void:
	var F: Dictionary = dados.falas; var mudo := modo == Modo.TITULO; var toca := func(s: String, p := Vector3.INF, db := 0.0) -> void: if not mudo: Som.tocar(s, p, db)
	for e: Array in n.ev:
		if afx.evento(e, self, mudo): continue
		if n is Fase and _terras.evento(e, mudo): continue
		var p: Vector3 = e[1]; var d: Vector3 = e[2]; var v: float = e[3]; var l := p.distance_to(n.h.pos); var perto := clampf(1.0 - l / 45.0, 0, 1)
		if String(e[0]) == "trovao" or String(e[0]).begins_with("especial_"): _evento_golpe(String(e[0]), p, d, v, perto, mudo); continue
		match String(e[0]):
			"tiro": fx.solta("tiro", p, d); heroi.evento("tiro"); toca.call("tiro", p); if not mudo: cam.soco(-0.16 if n.estilo == "muralha" else -0.09 if n.estilo in ["ariete", "farol"] else -0.04)
			"pedra": fx.solta("brasa_explode", p, d, v / 6.5); toca.call("impacto_casca", p); cam.treme(0.08 * perto)
			"mira_firme": if not mudo: toca.call("ambar_4", p, -8.0)
			"revide": fx.solta("golpe_chao", p, Vector3.UP, 0.6 + 0.8 * v); toca.call("golpe_chao", p); clima.clarao(p, Color(1, 0.6, 0.25), 1.2); cam.treme(0.6 * v)
			"embalado": fx.solta("nova", p, d, 0.5); fx.solta("impacto_casca", p, d, 2.0); toca.call("chifre_solta", p); cam.treme(0.3)
			"impacto": fx.solta("impacto", p, d, v); toca.call("impacto", p)
			"impacto_casca": fx.solta("impacto_casca", p, d, v); toca.call("impacto_casca", p, -4.0 if v < 0.9 else 0.0); if v > 0.9: cam.treme(0.32 * perto); _parada(0.05)
			"investida": fx.solta("investida", p, d); heroi.evento("investida"); toca.call("investida", p); cam.soco(0.5)
			"nova": fx.solta("nova", p, d, v / 15.0); heroi.evento("nova"); toca.call("nova", p); clima.clarao(p, Color(1, 0.72, 0.36), 1.4); cam.treme(0.5); cam.soco(1.0); _parada(0.10)
			"dano":
				fx.solta("dano", p, d); heroi.evento("dano"); toca.call("dano"); if n.gp.casulo > 0.0: gfx.sente()
				cam.treme(clampf(0.35 + v * 0.015, 0, 1)); _parada(0.08)
				if not mudo: var lc := cam.global_basis.inverse() * d; ui.dano(Vector2(lc.x, -lc.y if absf(lc.z) < 0.7 else lc.z).normalized())
			"morte": heroi.evento("morte"); toca.call("morre"); cam.treme(0.8); _alvo_ritmo = 0.35; _ritmo = 0.35; _lento = 1.4
			"renasce": fx.solta("renasce", p); heroi.evento("renasce"); toca.call("renasce")
			"apaga", "acende": heroi.evento(e[0]); toca.call(e[0])
			"apaga_falta":
				if not mudo: toca.call("ambar_falta"); if _dica_t <= 0.0: _dica_t = 2.4; ui.dica(_texto("apaga_falta"), 1.8)
			"veio_seco": if n.n_acesas() < n.nf: _diz("veio_seco", 7.0)
			"recolhe": toca.call("recolhe", p)
			"semente":
				fx.solta("cura", p); heroi.evento("cura"); toca.call("melhoria"); clima.clarao(p, Color(1, 0.66, 0.3), 0.8); _guarda_noite()
				if not mudo: if n.pegas == 3: ui.aviso("Três sementes de lume", "É o bastante para acordar uma flor", 3.2)
			"poeira": fx.solta("poeira", p, d, 0.7); cam.treme(0.2)
			"bicho_dano": var m: BichoModelo = _bichos.get(int(v)); if m != null: m.evento("dano")
			"morte_mutuca", "morte_vespa", "morte_bombardeiro", "morte_bruxa":
				var m: BichoModelo = _bichos.get(int(v)); if m != null: m.evento("morte")
				fx.solta(e[0], p, d); toca.call(e[0], p); if e[0] == "morte_bombardeiro": clima.clarao(p, Color(1, 0.5, 0.2), 0.7); cam.treme(0.35 * perto)
			"prepara_vespa": toca.call("vespa_prepara", p)
			"prepara_bombardeiro": toca.call("bombardeiro_prepara", p)
			"brasa": toca.call("brasa", p)
			"brasa_explode": fx.solta("brasa_explode", p, d, v / 3.4); toca.call("brasa_explode", p); cam.treme(0.3 * perto); clima.clarao(p, Color(1, 0.45, 0.16), 0.4)
			"flor_chama": toca.call("onda_comeca"); ui.aviso(dados.flores[n.flor].acorda, "Defenda-a enquanto ela abre", 3.6); cam.treme(0.2)
			"onda": toca.call("onda_comeca"); if int(v) > 1 or n.sem_fim: ui.aviso("Onda %d" % int(v), "", 2.0)
			"flor_dano": toca.call("flor_dano", p)
			"flor_caiu": toca.call("chefe_cai", p, -6.0); _conta(F.flor_caiu, 4.0)
			"flor_acende": fx.solta("flor_acende", p, Vector3.UP, 1.5); toca.call("flor_acende"); clima.clarao(p, Color(1, 0.7, 0.35), 2.2); cam.treme(0.35); _alvo_ritmo = 0.45; _lento = 1.1; heroi.evento("cura"); if not n.n_acesas() in [2, 4]: ui.aviso(["", "Uma luz acesa", "", "Três luzes acesas", "", "As cinco luzes"][n.n_acesas()], "", 3.0)
			"melhoria":
				fx.solta("melhoria", n.h.pos); heroi.evento("melhoria"); toca.call("melhoria"); if not n.sem_fim: var cf: Array = dados.conta if not n is Fase else _T().conta; _conta_em(1.2 if n.etapa != Noite.Etapa.FINAL else 6.0, cf[clampi(n.n_acesas() - 1, 0, cf.size() - 1)], 7.0)
			"carrega": toca.call("chifre_carrega", p)
			"carga_cheia": fx.solta("cura", p); cam.treme(0.12)
			"investida_forte": fx.solta("investida", p, d, 2.0); fx.solta("impacto_casca", p, d, 1.4); heroi.evento("investida"); toca.call("chifre_solta", p); cam.soco(0.9); cam.treme(0.35)
			"forte_fim": fx.solta("brasa_explode", p, d, 1.7); fx.solta("nova", p, d, 0.55); toca.call("brasa_explode", p); cam.treme(0.55); clima.clarao(p, Color(1, 0.6, 0.25), 0.8); _parada(0.07)
			"esquiva": fx.solta("nova", p, d, 0.42); heroi.evento("cura"); toca.call("chifre_carrega", p); cam.soco(0.6); if not _args.has("acelera"): _ritmo = 0.3; _alvo_ritmo = 0.3; _lento = 0.26
			"brecha": fx.solta("impacto_casca", p, Vector3.UP, 2.4); toca.call("impacto_casca", p); clima.clarao(p, Color(1, 0.72, 0.36), 0.7)
			"espinhos": fx.solta("impacto_casca", p, Vector3.UP, 2.0); fx.solta("nova", p, d, 0.45); toca.call("espinhos", p)
			"lanca": fx.solta("tiro", p, d); fx.solta("investida", p, d, 0.5); heroi.evento("tiro"); toca.call("raio_luz", p); if not mudo: cam.soco(-0.12)
			"corte": fx.solta("poeira", p, d, 0.25)
			"ambar": toca.call("ambar_%d" % (1 + (int(_vis.get("amb", 0)) % 4)), p); _vis["amb"] = int(_vis.get("amb", 0)) + 1
			"pepita": fx.solta("cura", p); toca.call("ambar_4", p); toca.call("ambar_2", p); clima.clarao(p, Color(1, 0.6, 0.2), 0.4)
			"pisco_clarao": fx.solta("nova", p, d, v / 15.0); _pisco.evento("pisca"); toca.call("pisco_clarao", p); clima.clarao(p, Color(0.8, 1.0, 0.45), 0.9)
			"pisco_salva": fx.solta("renasce", p); fx.solta("nova", p, d, 0.8); _pisco.evento("da_luz"); heroi.evento("renasce"); toca.call("pisco_da_luz", p); clima.clarao(p, Color(0.8, 1.0, 0.45), 1.8); _alvo_ritmo = 0.3; _ritmo = 0.3; _lento = 1.0; _conta("O Pisco segurou ele no ar.", 3.0)
			"companheira_tiro": toca.call("pisco_tiro_%d" % _rg.randi_range(1, 3), p); fx.solta("tiro", p, d)
			"chefe":
				var t: String = n.chefe.tipo; if not mudo and _apresenta(t): return
				ui.aviso(_nome_chefe(t)[0], F[t][1], 4.5); if not _vistos.has(t): _narra(F[t][1])
				toca.call("golpe_chao", p); cam.treme(0.5); fx.solta("golpe_chao", p, Vector3.UP, 1.2)
			"chefe_dano":
				fx.solta("impacto", p, (n.h.pos - p).normalized(), 1.0 + v)
				if _t - float(_vis.get("dor", -9.0)) > (0.4 if n is Fase else 0.0): # tiro em rajada não pode deixar o bicho sempre desbotado
					_vis["dor"] = _t; _chefes[n.chefe.tipo].evento("dano"); if n is Fase and "pisca" in _chefes[n.chefe.tipo].bicho: _chefes[n.chefe.tipo].bicho.pisca = 0.25
			"chefe_morre": toca.call("chefe_cai", p); _chefes[n.chefe.tipo].evento("morte"); cam.treme(0.8); clima.clarao(p, Color(1, 0.7, 0.4), 1.6); _alvo_ritmo = 0.3; _ritmo = 0.3; _lento = 1.6; if n.chefe != null and F.chefe_morre.has(n.chefe.tipo): _conta(F.chefe_morre[n.chefe.tipo], 4.0)
			"chefe_acao": if n.chefe != null: _chefes[n.chefe.tipo].evento(n.chefe.acao)
			"louva_golpe", "louva_salto", "louva_asas", "lacraia_cospe": toca.call(e[0], p)
			"louva_some", "louva_surge": fx.solta("poeira", p, Vector3.UP, 2.0); toca.call("louva_asas", p, -6.0)
			"golpe_chao": fx.solta("golpe_chao", p, Vector3.UP, v); toca.call("golpe_chao", p); cam.treme(0.75 * clampf(1.0 - l / 60.0, 0.1, 1))
			"urutau_canto": toca.call("urutau_canto", p); if not mudo: _conta(F.canto[mini(_falou_canto, 2)], 3.4); _falou_canto += 1
			"urutau_abre": _chefes.urutau.evento("olha"); _conta(F.abre, 3.0); cam.treme(0.15)
			"urutau_grito": toca.call("urutau_grito", p); _chefes.urutau.evento("grita"); cam.treme(0.7)
			"urutau_mergulha": toca.call("urutau_mergulha", p)
			"urutau_passou": _conta(F.passou[_rg.randi() % 3], 3.0)
			"final": ui.aviso(F.final[0], F.final[1], 5.0); _narra(F.final[1])
			"fuga": ui.aviso(F.fuga[0], F.fuga[1], 4.0); _narra(F.fuga[1]); toca.call("urutau_grito", p); cam.treme(0.9); _guarda_noite()
			"amanhece": _rato(true); ui.cinema = true; toca.call("flor_acende"); clima.clarao(p, Color(1, 0.8, 0.5), 2.0); cam.corta_cinema(cam.global_position, n.h.pos, cam.fov); _limpa_bichos()
	n.ev.clear()
func _parada(s: float) -> void: if _lento <= 0 and not _args.has("acelera"): _ritmo = 0.06; _alvo_ritmo = 0.06; _lento = s

# ---------------------------------------------------------------- título, foto, teste
func _quadro_titulo(dt: float) -> void:
	_acum += dt; _tit_t += dt; var h: Dictionary = n.h
	while _acum >= Noite.DT:
		_acum -= Noite.DT; _ant = h.pos; var r := Robo.joga(n, 0.9); r.mover = (r.mover as Vector3) * 0.62; r.investir = false; n.passo(r); n.ev.clear()
		if n.pegas >= 3: n.pegas = 0
		if n.semente_perto() < 0: for s: Dictionary in n.sementes: s.tem = true
	var a := clampf(_acum / Noite.DT, 0, 1); _mostra(a, dt); var p := heroi.global_position; var f := (h.vel as Vector3).normalized() if (h.vel as Vector3).length() > 1 else (h.mira as Vector3); var lado := f.cross(Vector3.UP).normalized(); var k := fmod(_tit_t, 26.0)
	# três jeitos de olhar o voo, com o herói sempre à direita das letras
	var q := int(_tit_t / 26.0) % 3; var o := p - f * 4.2 + lado * 0.9 + Vector3.UP * 0.9; var alvo := p + f * 5.0 - lado * 4.4
	if q == 1: o = p + f * 4.4 + lado * 0.6 + Vector3.UP * 0.4; alvo = p + lado * 2.7 - f * 2.0
	elif q == 2: o = p + lado * 4.2 + Vector3.UP * 0.8 + f * 0.8; alvo = p - f * 2.2
	o = Mapa.colide(o, 0.4)[0]
	if k < dt * 1.5: cam.corta_cinema(o, alvo, 46)
	cam.cinema(o, alvo, 46, dt, 3.0)
func _ajuda_foto(v: bool) -> void:
	if _ajuda == null:
		var c := CanvasLayer.new(); c.layer = 20; add_child(c); _ajuda = Label.new(); _ajuda.add_theme_font_override("font", load("res://assets/fontes/Texto.ttf")); _ajuda.add_theme_font_size_override("font_size", 24); _ajuda.add_theme_color_override("font_color", Color(0.95, 0.90, 0.80)); _ajuda.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.7)); _ajuda.add_theme_constant_override("shadow_outline_size", 8); _ajuda.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; _ajuda.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); _ajuda.offset_top = 44; c.add_child(_ajuda)
	_ajuda.visible = v; _ajuda.text = "Analógicos movem e giram a câmera, RB sobe, LB desce" if _controle() else "Segure o botão direito para girar a câmera. WASD, Espaço e Ctrl movem."
func _quadro_foto(dt: float) -> void:
	var x := Input.get_axis("esquerda", "direita"); var z := Input.get_axis("frente", "tras"); var y := Input.get_axis("descer", "subir"); var g := _giro + Vector2(Input.get_axis("olhar_e", "olhar_d"), Input.get_axis("olhar_c", "olhar_b")) * dt * 1.4; _giro = Vector2.ZERO
	cam.livre(Vector3(x, y, z), g, dt); clima.foco(cam.global_position.distance_to(heroi.global_position), 0.6); clima.mostrar({"h": _estado(), "cam": cam.global_transform, "t": n.h.t, "ameaca": n.ameaca, "prog": n.progresso()}, 0.0)
func _foto(largura: int) -> void:
	Som.tocar("foto"); var im: Image = await clima.foto(cam, largura); if im == null: im = get_viewport().get_texture().get_image()
	var pasta := OS.get_system_dir(OS.SYSTEM_DIR_PICTURES); pasta = "user://fotos" if pasta == "" else pasta + "/Lumeeiro"; DirAccess.make_dir_recursive_absolute(pasta); var c := "%s/lumeeiro_%s_%d.png" % [pasta, Time.get_datetime_string_from_system().replace(":", "-"), largura]; im.save_png(c); ui.foto_salva(c)
func _notification(q: int) -> void: if q == NOTIFICATION_WM_CLOSE_REQUEST: _encerra()
## quem joga pediu para sair: grava e encerra o processo na hora. A saída comum do Godot, com o jogo carregado, leva uns 18 s com a janela já fechada e depois trava ou cai dentro do driver de vídeo
## (visto na RX 580, Godot 4.5.1; um cubo sozinho fecha em 0,3 s): o jogo ficava na memória sem ninguém ver. Nada se perde, a gravação já está no disco. Os testes seguem com quit().
func _encerra() -> void:
	_guarda_noite()
	if OS.has_feature("windows") and DisplayServer.get_name() != "headless": OS.kill(OS.get_process_id())
	get_tree().quit()
## teste: a câmera entrou no herói? deu pulo? ficou dentro de alguma coisa?
func _mede_camera() -> void:
	if modo != Modo.JOGO or n.etapa == Noite.Etapa.MORTO or n.etapa == Noite.Etapa.AMANHECE: return
	var m: Dictionary = _vis.get("mc", {"q": 0, "dentro": 0, "perto": 0, "pulo": 0, "parede": 0, "ant": Vector3.INF, "pisca": 0, "era": false, "min": 99.0}); _vis["mc"] = m; var rel := cam.global_position - heroi.global_position; var d := rel.length(); m.q += 1; m["min"] = minf(m["min"], d)
	if d < 1.5: m.dentro += 1
	if d < 2.2: m.perto += 1
	if (m.ant as Vector3).is_finite() and (rel - (m.ant as Vector3)).length() > 0.9: m.pulo += 1
	if (Mapa.colide(cam.global_position, 0.12)[1] as Vector3).length() > 0.01: m.parede += 1
	if (d < 1.5) != bool(m.era): m.pisca += 1; m.era = d < 1.5
	if absf(cam._dist - float(m.get("da", cam._dist))) > 0.6: m["trancos"] = int(m.get("trancos", 0)) + 1
	m["da"] = cam._dist; var tapa := false
	for k in 12: if (Mapa.colide(cam.global_position.lerp(heroi.global_position, (k + 1) / 14.0), 0.02)[1] as Vector3).length() > 0.005: tapa = true; break
	if tapa: m["tapado"] = int(m.get("tapado", 0)) + 1
	if m.q % 3000 == 0: print("  trancos %d | tronco na frente %d" % [m.get("trancos", 0), m.get("tapado", 0)])
	m.ant = rel; if m.q % 3000 == 0: print("CAMERA quadros %d | dentro do herói %d, entradas e saídas %d | colada %d | pulos %d | na parede %d | mínima %.2f" % [m.q, m.dentro, m.pisca, m.perto, m.pulo, m.parede, m["min"]])
## teste: quantos pixels inválidos a cena gerou (a guarda já os apagou)
func _conta_ruins() -> void:
	if not GuardaTela.contar: GuardaTela.contar = true; _vis["ru"] = 0; return
	if GuardaTela.ruins > int(_vis.ru): print("RUIM %d pixels em %s, t=%.1f %s" % [GuardaTela.ruins - int(_vis.ru), GuardaTela.onde, n.tempo, Noite.Etapa.keys()[n.etapa]]); _vis["ru"] = GuardaTela.ruins; if _args.has("fotos"): get_viewport().get_texture().get_image().save_png("%s/ruim_%d.png" % [_args.fotos, GuardaTela.ruins])
func _relata() -> void:
	if n.etapa != _vis.get("et", -1): _vis.et = n.etapa; print("%6.1fs %-9s flores %d vida %.0f mortes %d nós %d objetos %d" % [n.tempo, Noite.Etapa.keys()[n.etapa], n.n_acesas(), n.h.vida, n.mortes, Performance.get_monitor(Performance.OBJECT_NODE_COUNT), Performance.get_monitor(Performance.OBJECT_COUNT)])
	if modo == Modo.FINAL: print("FIM DA JORNADA"); get_tree().quit()
	elif _args.has("fim") and n.tempo > float(_args.fim): get_tree().quit()
## teste: a simulação corre em tempo certo sem desenhar, e só os quadros fotografados passam pela placa (use com --fixed-fps 30)
func _fotografa_saltando() -> void:
	var nome: String = Modo.keys()[modo].to_lower() if modo != Modo.JOGO else Noite.Etapa.keys()[n.etapa].to_lower()
	if modo == Modo.JOGO and not n.gp.vivo.is_empty(): nome = "golpe_%s%s_%.1f" % [n.gp.vivo.id, n.gp.vivo.via, n.gp.vivo.t]
	elif modo == Modo.JOGO and n.chefe != null: nome = "%s_%s_%.2f" % [n.chefe.tipo, n.chefe.acao, n.chefe.k]
	elif modo == Modo.JOGO and not n.u.is_empty(): nome += "_" + String(n.u.get("passo", n.u.acao))
	var so := String(_args.get("so", "")) # --so=lingua,coaxa: só fotografa durante essas ações
	get_viewport().disable_3d = true
	if so != "" and not Array(so.split(",")).any(func(x: String) -> bool: return x in nome): return
	if _t - float(_vis.get("fs", -99.0)) < float(_args.get("cada", "3")): return
	_vis["fs"] = _t; get_viewport().disable_3d = false; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%03d_%s.jpg" % [_args.fotos, _foto_n, nome], 0.92); _foto_n += 1; print("FOTO %d %s t=%.0f Mtri %.1f desenhos %d real %ds" % [_foto_n, nome, _t, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Time.get_ticks_msec() / 1000])
	if _args.has("quantas") and _foto_n >= int(_args.quantas): get_tree().quit()
func _fotografa() -> void:
	if modo == Modo.CHEGADA:
		if _cheg._tt - float(_vis.get("fa", -9.0)) < float(_args.get("cada", "1.5")): return
		_vis["fa"] = _cheg._tt; var nome := "%s/%03d_cheg_%.1f.jpg" % [_args.fotos, _foto_n, _cheg._tt]; _foto_n += 1; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(nome, 0.9); print("CENA ", nome.get_file(), " ", Time.get_ticks_msec() / 1000, "s"); return
	if modo == Modo.ABERTURA:
		if _abre._t < 0.7 or _abre._tt - float(_vis.get("fa", -9.0)) < float(_args.get("cada", "1.5")): return
		_vis["fa"] = _abre._tt; var nome := "%s/%03d_%s_%.1f.jpg" % [_args.fotos, _foto_n, Abertura.PLANOS[_abre._i][0], _abre._t]; _foto_n += 1; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(nome, 0.9); print("CENA ", nome.get_file(), " ", Time.get_ticks_msec() / 1000, "s"); return
	if modo == Modo.CENA:
		if _cena == null: return
		if _cena._t < 0.5 or _cena._tt - float(_vis.get("fa", -9.0)) < float(_args.get("cada", "1.5")): return
		_vis["fa"] = _cena._tt; var nome := "%s/%03d_%s_%.1f.jpg" % [_args.fotos, _foto_n, _cena.planos[_cena._i][0], _cena._t]; _foto_n += 1; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(nome, 0.9); print("CENA ", nome.get_file(), " ", Time.get_ticks_msec() / 1000, "s"); return
	if modo == Modo.TITULO and _t < 3.0: return
	if n.etapa == Noite.Etapa.VENCIDA and (n as Fase).festa - float(_vis.get("fv", -9.0)) > 0.14: _vis["fv"] = (n as Fase).festa; _foto_t = -99.0
	if n.etapa == Noite.Etapa.AMANHECE and _fim_t - float(_vis.get("ff", -9.0)) > 2.5: _vis["ff"] = _fim_t; _foto_t = -99.0
	if n.tempo - _foto_t >= float(_args.get("cada", "10")) or (modo == Modo.TITULO and _t - _foto_t > 5):
		_foto_t = n.tempo if modo != Modo.TITULO else _t; await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%03d_%s.jpg" % [_args.fotos, _foto_n, Noite.Etapa.keys()[n.etapa]], 0.9); _foto_n += 1; print("FOTO %d t=%.0f %s vida %.0f Mtri %.1f desenhos %d real %ds" % [_foto_n, n.tempo, Noite.Etapa.keys()[n.etapa], n.h.vida, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), Time.get_ticks_msec() / 1000])
