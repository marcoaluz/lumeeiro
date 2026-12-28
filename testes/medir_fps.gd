extends Node
## Mede quadros por segundo numa placa de verdade: carrega uma terra, o robô joga, e cada qualidade é medida em voo e no meio de uma onda.
## godot res://testes/medir_fps.tscn -- --robo --terra=3 [--dific=0] [--mede=5] [--quais=0,1,2] [--saida=PASTA]  (uma terra leva perto de 1 minuto)
## Sem vsync e em tela cheia. "gpu" e "cpu" são os milissegundos que o Godot mede no viewport; "pior1" é a média do 1% de quadros mais lentos.
var p: Node; var a := {}; var tempos: PackedFloat32Array = []; var gpu := 0.0; var cpu := 0.0; var grava := false; var ant := 0
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0).trim_prefix("--")] = s.get_slice("=", 1) if "=" in s else "1"
	process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = 1000; Dados.opcoes.tela_cheia = true; Dados.opcoes["sincronia"] = false; Dados.opcoes.escala = float(a.get("escala", "1.0"))
	var t0 := Time.get_ticks_msec(); p = load("res://principal.tscn").instantiate(); add_child(p)
	while not (p._pronto and p.modo == p.Modo.JOGO): await get_tree().process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); Engine.max_fps = 0; var vp := get_viewport().get_viewport_rid(); RenderingServer.viewport_set_measure_render_time(vp, true)
	var nome: String = Mapa.NOMES[Mapa.mundo]; print("TERRA %s | carga %.1f s | tela %s | %s" % [nome, (Time.get_ticks_msec() - t0) / 1000.0, get_viewport().get_visible_rect().size, RenderingServer.get_video_adapter_name()])
	for cena: String in ["voo", "onda"]:
		if cena == "onda": _onda(); await _espera(3.0)
		for q: String in String(a.get("quais", "2,1,0")).split(","):
			Dados.opcoes.qualidade = int(q); p._aplica_opcoes(); await _espera(2.0); tempos.clear(); gpu = 0.0; cpu = 0.0; grava = true; await _espera(float(a.get("mede", "5"))); grava = false; _conta(nome, cena, int(q))
			if a.has("saida"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%s_%s_q%s.jpg" % [a.saida, nome, cena, q], 0.92)
	print("MEDIDO"); get_tree().quit()
func _espera(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
## põe o robô no meio de uma onda cheia, com vida de sobra, para as três qualidades verem a mesma luta
func _onda() -> void:
	var n: Noite = p.n; n.u.clear(); n.flor = 0; n.flor_vida = 100.0; n.onda = 0; n.pegas = 0; n.etapa = Noite.Etapa.ONDAS; n.espera = 0.3; n._volta = n.chao(Mapa.FLORES[0] + Vector2(10, 10), 5.0); n.h.pos = n._volta; n._e("flor_chama", n.centro_flor())
func _process(_dt: float) -> void:
	if p != null and p.n != null: p.n.h.vida = p.n.h.vida_max; if p.n.etapa == Noite.Etapa.ONDAS: p.n.flor_vida = 100.0 # nunca acima de 100: o brilho da flor segue a vida e estouraria a tela
	var g := Time.get_ticks_usec(); var vp := get_viewport().get_viewport_rid()
	if grava: tempos.append((g - ant) / 1000.0); gpu += RenderingServer.viewport_get_measured_render_time_gpu(vp); cpu += RenderingServer.viewport_get_measured_render_time_cpu(vp)
	ant = g
func _conta(nome: String, cena: String, q: int) -> void:
	var t := tempos.duplicate(); t.sort(); var k := t.size(); if k < 5: print("poucos quadros"); return
	var soma := 0.0; for x in t: soma += x
	var pior := 0.0; var m := maxi(1, k / 100); for i in m: pior += t[k - 1 - i]
	print("FPS %-6s %-4s q%d | media %5.1f | mediana %5.1f | pior1%% %5.1f | gpu %5.1f ms | cpu desenho %4.1f ms | maior %5.1f ms | Mtri %.1f desenhos %d | bichos %d | video %d MB" % [nome, cena, q, 1000.0 * k / soma, 1000.0 / t[k / 2], 1000.0 * m / pior, gpu / k, cpu / k, t[k - 1], Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), p.n.bichos.size(), Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED) / 1048576.0])
