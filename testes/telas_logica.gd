extends Node
## Aperta teclas, botões e mouse de mentira e confere os sinais. Uso: --headless res://testes/telas_logica.tscn
var ui: Interface; var sinais: Array = []; var falhas := 0; var feitos := 0
func _ready() -> void:
	Dados.caminho_opcoes = "user://teste_logica.json"; ui = Interface.new(); add_child(ui)
	ui.nova_noite.connect(func() -> void: sinais.append("nova_noite")); ui.continuar_noite.connect(func() -> void: sinais.append("continuar_noite")); ui.noite_sem_fim.connect(func() -> void: sinais.append("noite_sem_fim")); ui.voltar.connect(func() -> void: sinais.append("voltar")); ui.avancar.connect(func() -> void: sinais.append("avancar")); ui.mudou_opcoes.connect(func() -> void: sinais.append("mudou"))
	ui.comprou.connect(func(r: String) -> void: sinais.append("comprou:" + r)); ui.ir.connect(func(t: String) -> void: sinais.append("ir:" + t)); ui.escolheu.connect(func(i: int) -> void: sinais.append("escolheu:%d" % i)); ui.tirar_foto.connect(func(l: int) -> void: sinais.append("foto:%d" % l))
	await corre(); print("LOGICA %d conferidos, %d falhas" % [feitos, falhas]); get_tree().quit(1 if falhas else 0)
func espera(s: float) -> void: await get_tree().create_timer(s).timeout
func tecla(k: Key) -> void:
	for p: bool in [true, false]: var e := InputEventKey.new(); e.physical_keycode = k; e.keycode = k; e.pressed = p; Input.parse_input_event(e); await get_tree().process_frame
func botao(b: JoyButton) -> void:
	for p: bool in [true, false]: var e := InputEventJoypadButton.new(); e.button_index = b; e.pressed = p; Input.parse_input_event(e); await get_tree().process_frame
func rato(p: Vector2, clica := true) -> void:
	var t := get_viewport().get_final_transform(); var mv := InputEventMouseMotion.new(); mv.position = t * p; mv.global_position = mv.position; mv.relative = Vector2(9, 9); Input.parse_input_event(mv); await get_tree().process_frame
	if clica: for x: bool in [true, false]: var e := InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.position = t * p; e.global_position = e.position; e.pressed = x; Input.parse_input_event(e); await get_tree().process_frame
func ve(nome: String, quer: Array, s := 0.3) -> void:
	await espera(s); feitos += 1
	if sinais != quer: falhas += 1; print("FALHOU ", nome, " quer ", quer, " veio ", sinais)
	sinais.clear()
func diz(nome: String, ok: bool) -> void: feitos += 1; if not ok: falhas += 1; print("FALHOU ", nome)
func corre() -> void:
	ui.titulo(true, true, 9); diz("ocupada no titulo", ui.ocupada()); await espera(1.2); await tecla(KEY_ENTER); await ve("continuar", ["continuar_noite"])
	ui.titulo(true, true, 9); await espera(0.3); await tecla(KEY_DOWN); await tecla(KEY_ENTER); await ve("nova pede confirmação", []); await tecla(KEY_UP); await tecla(KEY_ENTER); await ve("nova confirmada", ["nova_noite"])
	ui.titulo(true, true, 9); await espera(0.3); await tecla(KEY_S); await tecla(KEY_S); await tecla(KEY_SPACE); await ve("sem fim", ["noite_sem_fim"])
	ui.morte("x", false); await espera(0.3); await botao(JOY_BUTTON_A); await ve("tentar de novo na sem fim", ["noite_sem_fim"]); diz("aparelho controle", ui.aparelho() == 1)
	ui.titulo(false, false, 0); await espera(0.3); await botao(JOY_BUTTON_DPAD_DOWN); await botao(JOY_BUTTON_DPAD_DOWN); await botao(JOY_BUTTON_A); await ve("opções", ["ir:opcoes"]); ui.titulo(false, false, 0); await espera(0.3); await tecla(KEY_UP); await tecla(KEY_ENTER); await ve("sair do jogo", ["ir:sair_jogo"])
	var gs: Array = []
	for id: String in Especial.RAMO: gs.append({"id": id, "nome": id, "desc": "d", "corpo": "c", "custo": 90, "tem": id == "raio", "livre": true, "paga": true, "ativo": id == "raio", "vias": Especial.VIAS[id].map(func(v: String) -> Dictionary: return {"id": v, "nome": v, "desc": "d", "custo": 160, "tem": false, "livre": id == "raio", "paga": false, "ativo": false})})
	var ev := {"ambar": 100, "viagem": false, "muda": {}, "golpes": gs, "ramos": Especial.RAMO.values().map(func(r: String) -> Dictionary: return {"id": r, "nome": r, "icone": "chifre", "nivel": 1, "prox": {}, "paga": false})}
	ui.evolucao(ev); await espera(0.3); await tecla(KEY_E); await espera(0.3); diz("E abre a árvore de golpes", ui._tela == "golpes"); await tecla(KEY_RIGHT); await tecla(KEY_ENTER); await ve("aprende o segundo golpe", ["comprou:golpe:abalo"]); ui.evolucao_nova(ev); await espera(0.3); diz("a árvore fica aberta depois de comprar", ui._tela == "golpes" and ui._foco == 1)
	await tecla(KEY_UP); await tecla(KEY_RIGHT); await tecla(KEY_ENTER); await ve("sobe para o caminho", ["comprou:golpe:casulo"]); ui.evolucao_nova(ev); await espera(0.3); await tecla(KEY_DOWN); await tecla(KEY_DOWN); diz("desce até voltar", ui._foco == 12); await tecla(KEY_ESCAPE); await espera(0.3); diz("esc volta à evolução", ui._tela == "evolucao"); await botao(JOY_BUTTON_RIGHT_SHOULDER); await espera(0.3); diz("RB abre a árvore", ui._tela == "golpes"); await rato(ui._itens[2].c); await ve("clique no trovão", ["comprou:golpe:trovao"]); ui.evolucao_nova(ev); await espera(0.3); await botao(JOY_BUTTON_B); await espera(0.3); await tecla(KEY_ESCAPE); await espera(0.3); sinais.clear()
	ui.historia("Uma frase."); await espera(0.4); await tecla(KEY_SPACE); await ve("primeiro aperto só revela", []); await tecla(KEY_SPACE); await ve("segundo aperto segue", ["avancar"])
	ui.historia("Uma frase."); await espera(0.4); var e := InputEventKey.new(); e.physical_keycode = KEY_SPACE; e.pressed = true; Input.parse_input_event(e); await ve("segurar segue", ["avancar"], 1.4); var e2 := InputEventKey.new(); e2.physical_keycode = KEY_SPACE; e2.pressed = false; Input.parse_input_event(e2)
	var c := [{"nome": "a", "desc": "b", "icone": "asa"}, {"nome": "c", "desc": "d", "icone": "ima"}, {"nome": "e", "desc": "f", "icone": "nova"}]
	ui.melhorias(c); await espera(0.3); await tecla(KEY_3); await ve("carta 3", ["escolheu:2"], 0.7); ui.melhorias(c); await espera(0.3); await tecla(KEY_LEFT); await tecla(KEY_ENTER); await ve("carta esquerda", ["escolheu:0"], 0.7); ui.melhorias(c); await espera(0.3); await rato(ui._itens[2].rect.get_center()); await ve("carta no mouse", ["escolheu:2"], 0.7)
	ui.hud(); diz("hud não ocupa", not ui.ocupada()); await tecla(KEY_ENTER); await ve("hud não escuta", []); ui.pausa(); await espera(0.3); await tecla(KEY_ESCAPE); await ve("esc fecha pausa", ["voltar"])
	ui.pausa(); await espera(0.3); await tecla(KEY_DOWN); await tecla(KEY_DOWN); await tecla(KEY_DOWN); await tecla(KEY_ENTER); await ve("modo foto", ["ir:foto"]); ui.foto_modo(true); await espera(0.3); await tecla(KEY_3); await ve("foto 8K", ["foto:7680"]); await tecla(KEY_E); await tecla(KEY_ENTER); await ve("ombro anda", ["voltar"]); ui.foto_modo(true); await espera(0.3); await tecla(KEY_ENTER); await ve("foto 4K", ["foto:3840"])
	ui.foto_modo(false); diz("foto fecha", not ui.ocupada()); ui.pausa(); await espera(0.3); await tecla(KEY_UP); await tecla(KEY_ENTER); await tecla(KEY_UP); await tecla(KEY_ENTER); await ve("sair da partida", ["ir:sair_partida"])
	ui.opcoes("titulo"); await espera(0.3); var q0: int = Dados.opcoes.dificuldade; await tecla(KEY_RIGHT); diz("dificuldade sobe", int(Dados.opcoes.dificuldade) == q0 + 1); await ve("dificuldade avisa", ["mudou"]); await tecla(KEY_RIGHT); await tecla(KEY_RIGHT); await tecla(KEY_LEFT); diz("lista para no fim", int(Dados.opcoes.dificuldade) == 1); await tecla(KEY_RIGHT); await espera(0.1); sinais.clear(); q0 = int(Dados.opcoes.dificuldade) - 1; ui._muda_aba(2); await tecla(KEY_DOWN); await rato(Vector2(ui._itens[1].cx + 110, ui._itens[1].y)); diz("música em 25%", absf(Dados.opcoes.musica - 0.25) < 0.001); await ve("música avisa", ["mudou"], 0.5)
	var g: Variant = JSON.parse_string(FileAccess.get_file_as_string(Dados.caminho_opcoes)); diz("gravou", g is Dictionary and absf(g.musica - 0.25) < 0.001 and int(g.dificuldade) == q0 + 1); await tecla(KEY_ESCAPE); await ve("volta ao título", ["ir:titulo"]); ui.opcoes("pausa"); await espera(0.3); await botao(JOY_BUTTON_B); await ve("volta à pausa", []); diz("está na pausa", ui._tela == "pausa")
	ui.final({"tempo": 61.0}); await espera(1.5); await tecla(KEY_ENTER); await ve("final segue", ["avancar"]); ui.creditos(); await espera(1.5); await botao(JOY_BUTTON_A); await ve("créditos seguem", ["avancar"])
	ui.hud(); ui.quadro({}, 0.016); ui.aviso("oi"); ui.legenda("oi"); ui.dica("oi [E]"); ui.dano(Vector2.ZERO); await espera(0.3); ui.quadro({"chefe": {"nome": "x", "vida": 0.4}, "marcadores": [{"pos": Vector2(9, 9)}], "vida_max": 100, "mira": Vector2(NAN, 0)}, 0.016); await espera(0.3); ui.limpar(); await espera(0.3); diz("limpar", not ui.ocupada()); sinais.clear()
