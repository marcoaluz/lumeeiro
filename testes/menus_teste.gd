extends Node
# aperta botões de verdade pelo jogo todo: título, nova noite, história, jogo, pausa, foto, opções, título
func _ready() -> void:
	Dados.caminho = "user://teste_menus.json"; Dados.caminho_opcoes = "user://teste_menus_opcoes.json"; Dados.jogo = {"noite": {}, "venceu": false, "recorde_onda": 0, "mortes": 0, "terra_max": 0, "passaportes": {}, "completou": false} # nunca o progresso de quem joga
	var p: Node = load("res://principal.tscn").instantiate(); add_child(p)
	while not p._pronto: await get_tree().process_frame
	var M: Dictionary = p.get_script().get_script_constant_map()["Modo"]; var esp := func(n: int) -> void: for i in n: await get_tree().process_frame
	var ate := func(m: int) -> void:
		var t9 := Time.get_ticks_msec()
		while p.modo != m and Time.get_ticks_msec() - t9 < 60000: await get_tree().process_frame
		await get_tree().process_frame
	await esp.call(60); print("titulo ", p.modo == M.TITULO, " tela ", p.ui._tela)
	p.ui._acao("historia"); await ate.call(M.ABERTURA); await esp.call(90); print("historia do titulo ", p.modo == M.ABERTURA); p._abre.toque(); await esp.call(3); print("um toque nao pula ", p.modo == M.ABERTURA); p._abre.toque(); await ate.call(M.TITULO); print("volta ao titulo ", p.modo == M.TITULO)
	await esp.call(30); p.ui._acao("nova"); await ate.call(M.ABERTURA); await esp.call(90); print("abertura ", p.modo == M.ABERTURA); for i in 2: var ke := InputEventKey.new(); ke.physical_keycode = KEY_SPACE; ke.keycode = KEY_SPACE; ke.pressed = true; Input.parse_input_event(ke); await esp.call(4); ke = ke.duplicate(); ke.pressed = false; Input.parse_input_event(ke); await esp.call(4)
	await ate.call(M.JOGO); await esp.call(20)
	print("jogo ", p.modo == M.JOGO, " demo ", p._demo); await esp.call(120)
	var y0: float = p.cam.yaw; var e := InputEventMouseMotion.new(); e.relative = Vector2(200, 0); e.screen_relative = Vector2(200, 0); Input.parse_input_event(e); await esp.call(5); print("mouse gira ", snappedf(p.cam.yaw - y0, 0.01))
	var z: Vector3 = p.n.h.pos; Input.action_press("frente"); await esp.call(90); Input.action_release("frente"); print("anda ", snappedf(z.distance_to(p.n.h.pos), 0.1))
	p.n.h.pos += Vector3.UP * 14; Input.action_press("atirar"); var mt := 0; for i in 60: await esp.call(1); mt = maxi(mt, p.n.tiros.size())
	print("tiros ", mt, " atirando ", p.n.h.atirando, " lume ", p.n.h.lume, " mira ", p.n.h.mira); Input.action_release("atirar")
	for a in ["investir", "nova", "apagar"]:
		var k := InputEventAction.new(); k.action = a; k.pressed = true; Input.parse_input_event(k); await esp.call(4); print(a, " inv ", snappedf(p.n.h.inv, 0.01), " nova ", snappedf(p.n.h.nova, 0.01), " aceso ", p.n.h.aceso); await esp.call(40)
	var q := InputEventAction.new(); q.action = "pausa"; q.pressed = true; Input.parse_input_event(q); await esp.call(10); print("pausa ", p.modo == M.PAUSA, " ", p.ui._tela); var t0: float = p.n.tempo; await esp.call(30); print("parado ", t0 == p.n.tempo)
	p.ui.ir.emit("opcoes"); await esp.call(10); print("opcoes ", p.ui._tela); p.ui.pausa(); await esp.call(5); p.ui.ir.emit("foto"); await esp.call(10); print("foto ", p.modo == M.FOTO, " ", p.ui._tela); p.ui.voltar.emit(); await esp.call(10); print("volta ", p.modo == M.JOGO, " ", p.ui._tela, "|")
	p.n.pegas = 2; p._guarda_noite(); print("guardou ", not Dados.jogo.noite.is_empty()); p._ir("titulo"); await esp.call(20); p._ir("opcoes"); await esp.call(5); p._ir("titulo"); await esp.call(20); print("save intacto ", Dados.jogo.noite.get("pegas", -1))
	p.ui.continuar_noite.emit(); await ate.call(M.JOGO); await esp.call(30); print("continuou ", p.modo == M.JOGO, " pegas ", p.n.pegas)
	p.n.machuca(999, p.n.h.pos + Vector3.UP); p.n.h.inv_t = 0.0; await esp.call(5); p.n.h.vida = 0.0; await esp.call(400); print("morte ", p.modo == M.MORTE, " ", p.ui._tela, " etapa ", p.n.etapa); p.ui.continuar_noite.emit(); await esp.call(30); print("renasceu ", p.modo == M.JOGO, " vida ", p.n.h.vida)
	p.ui.noite_sem_fim.emit(); await esp.call(30); await ate.call(M.JOGO); await esp.call(200); print("sem fim ", p.n.sem_fim, " bichos ", p.n.bichos.size()); p._pausa(); await esp.call(5); p.ui._acao("sair_partida"); await ate.call(M.TITULO); await esp.call(60); print("sair para o titulo ", p.modo == M.TITULO); p.ui._acao("sair_jogo"); await get_tree().create_timer(3.0, true, false, true).timeout; await esp.call(400); print("NAO SAIU"); get_tree().quit()
