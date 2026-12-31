extends Node
## Abre o jogo de verdade, com janela, e fotografa a marca, a passagem e o menu. Com --enter aperta Enter sem parar até a marca sumir: tem de parar no título.
## godot --resolution 1920x1080 res://testes/marca_foto.tscn -- --marca --saida=PASTA [--enter]
func _ready() -> void:
	var a := {}; for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0).trim_prefix("--")] = s.get_slice("=", 1) if "=" in s else "1"
	process_mode = Node.PROCESS_MODE_ALWAYS; Dados.caminho = "user://teste_marca.json"; Dados.caminho_opcoes = "user://teste_marca_opcoes.json"; Dados.opcoes.tela_cheia = false
	var t0 := Time.get_ticks_msec(); var p: Node = load("res://principal.tscn").instantiate(); add_child(p); var saida: String = a.get("saida", ""); var tirou := {}; var sumiu := -1; var ultimo := 0; var viu := false
	while true:
		await RenderingServer.frame_post_draw; var t := Time.get_ticks_msec() - t0; var m := p.get_children().filter(func(x: Node) -> bool: return x is Marca); viu = viu or not m.is_empty()
		if viu and m.is_empty() and sumiu < 0: sumiu = t; print("marca sumiu em %.1f s | rato %d" % [t / 1000.0, Input.mouse_mode])
		var nome := ""
		if viu and not m.is_empty() and is_instance_valid(m[0]._c) and m[0]._c.modulate.a > 0.99: nome = "1_logo"
		elif sumiu >= 0 and t - sumiu < 120: nome = "2_passagem"
		elif sumiu >= 0 and t - sumiu > 700 and t - sumiu < 1000: nome = "3_cortina"
		elif sumiu >= 0 and t - sumiu > 3500: nome = "4_menu"
		if nome != "" and not tirou.has(nome): tirou[nome] = true; print("%s aos %.1f s" % [nome, t / 1000.0]); if saida != "": get_viewport().get_texture().get_image().save_png("%s/%s.png" % [saida, nome])
		if a.has("enter") and t - ultimo > 90 and (sumiu < 0 or t - sumiu < int(a.get("sobra", "0"))): # --sobra=600: continua apertando mais um pouco, como quem não percebeu
			ultimo = t
			for solta in [false, true]: var e := InputEventKey.new(); e.keycode = KEY_ENTER; e.physical_keycode = KEY_ENTER; e.pressed = not solta; Input.parse_input_event(e)
		if nome == "4_menu": break
	var ok: bool = p.modo == p.Modo.TITULO and p.ui._tela == "titulo" and Input.mouse_mode == Input.MOUSE_MODE_VISIBLE
	print("RESULTADO: ", "OK" if ok else "FALHOU: %s, tela %s, rato %d" % [p.Modo.keys()[p.modo], p.ui._tela, Input.mouse_mode]); OS.kill(OS.get_process_id())
