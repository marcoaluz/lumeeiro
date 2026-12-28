extends Node
## Quanto um chefe custa na placa: a mesma luta com o modelo visível e escondido, em trocas de meio segundo.
## godot res://testes/medir_chefe.tscn -- --robo --luta=louva --etapa=2 [--quais=2,1]
var p: Node; var a := {}; var gpu := [[], []]; var tq := [[], []]; var grava := false; var vis := true; var ant := 0; var salta := 0
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0).trim_prefix("--")] = s.get_slice("=", 1) if "=" in s else "1"
	process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = 1000; Dados.opcoes.tela_cheia = true; Dados.opcoes["sincronia"] = false; p = load("res://principal.tscn").instantiate(); add_child(p)
	while not (p._pronto and p.modo == p.Modo.JOGO): await get_tree().process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true); print(a.luta, " | ", get_viewport().get_visible_rect().size, " | ", RenderingServer.get_video_adapter_name())
	for q: String in String(a.get("quais", "2,1")).split(","):
		Dados.opcoes.qualidade = int(q); p._aplica_opcoes(); await _espera(2.0); gpu = [[], []]; tq = [[], []]; grava = true
		for i in 16: vis = i % 2 == 0; salta = 4; await _espera(0.5)
		grava = false; vis = true; print("q%s  com chefe: gpu %.2f ms, %.0f fps | sem: gpu %.2f ms, %.0f fps" % [q, _meio(gpu[0]), 1000.0 / _meio(tq[0]), _meio(gpu[1]), 1000.0 / _meio(tq[1])])
	print("MEDIDO"); get_tree().quit()
func _espera(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func _meio(v: Array) -> float: v.sort(); return maxf(0.001, v[v.size() / 2]) if not v.is_empty() else 0.001
func _process(_dt: float) -> void:
	if p == null or p.n == null: return
	p.n.h.vida = p.n.h.vida_max; var c: Variant = p.n.chefe
	if c != null: c.vida = maxf(c.vida, c.vida_max * 0.5); if p._chefes.has(c.tipo): p._chefes[c.tipo].visible = vis
	var g := Time.get_ticks_usec(); if salta > 0: salta -= 1 # os quadros da troca não contam: a medida da placa chega atrasada
	elif grava and c != null: var i := 0 if vis else 1; tq[i].append((g - ant) / 1000.0); gpu[i].append(RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()))
	ant = g
