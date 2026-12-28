extends Node
## Quanto custa cada peça do desenho: congela um quadro do jogo, desliga uma coisa por vez e mede os milissegundos da placa. Perto de 1 minuto.
## godot res://testes/medir_gasto.tscn -- --robo --terra=0 --q=2 [--onda] [--voa=6] [--so=nome;nome] [--saida=PASTA] [--luzes]
var p: Node; var a := {}; var soma := 0.0; var k := 0; var grava := false
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0).trim_prefix("--")] = s.get_slice("=", 1) if "=" in s else "1"
	process_mode = Node.PROCESS_MODE_ALWAYS; Dados.opcoes.tela_cheia = true; Dados.opcoes["sincronia"] = false; Dados.opcoes.qualidade = int(a.get("q", "2")); p = load("res://principal.tscn").instantiate(); add_child(p)
	while not (p._pronto and p.modo == p.Modo.JOGO): await get_tree().process_frame
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED); RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	if a.has("onda"): var n: Noite = p.n; n.flor = 0; n.flor_vida = 100.0; n.onda = 1; n.etapa = Noite.Etapa.ONDAS; n.espera = 0.3; n._volta = n.chao(Mapa.FLORES[0] + Vector2(10, 10), 5.0); n.h.pos = n._volta
	await _espera(float(a.get("voa", "6"))); p.modo = p.Modo.PAUSA # nada mais anda: todo teste vê o mesmo quadro
	var q := int(Dados.opcoes.qualidade); var c: Clima = p.clima; var rs := RenderingServer; var vp := get_viewport()
	var luzes := func(faz: Callable) -> void: for l: Node in p.find_children("*", "Light3D", true, false): faz.call(l)
	var receita := func(mapa: int, filtro: int, penumbra: float) -> void:
		rs.directional_shadow_atlas_set_size(mapa, true); vp.positional_shadow_atlas_size = mini(mapa, 4096); rs.directional_soft_shadow_filter_set_quality(filtro); rs.positional_soft_shadow_filter_set_quality(filtro); rs.environment_set_ssao_quality(rs.ENV_SSAO_QUALITY_HIGH, true, 0.5, 2, 60, 260); rs.environment_set_volumetric_fog_volume_size(128, 96)
		for l: DirectionalLight3D in [c.lua, c.sol]: l.light_angular_distance = penumbra
	var testes := {
		"nada": func() -> void: pass,
		"desfoque de longe": func() -> void: c.lente.dof_blur_far_enabled = false,
		"sombra macia (penumbra)": func() -> void: for l: DirectionalLight3D in [c.lua, c.sol]: l.light_angular_distance = 0.0,
		"filtro de sombra no baixo": func() -> void: rs.directional_soft_shadow_filter_set_quality(rs.SHADOW_QUALITY_SOFT_LOW); rs.positional_soft_shadow_filter_set_quality(rs.SHADOW_QUALITY_SOFT_LOW),
		"penumbra e filtro": func() -> void: rs.directional_soft_shadow_filter_set_quality(rs.SHADOW_QUALITY_SOFT_LOW); rs.positional_soft_shadow_filter_set_quality(rs.SHADOW_QUALITY_SOFT_LOW); for l: DirectionalLight3D in [c.lua, c.sol]: l.light_angular_distance = 0.0,
		"receita A: 4096, filtro médio, sem penumbra": func() -> void: receita.call(4096, rs.SHADOW_QUALITY_SOFT_MEDIUM, 0.0),
		"receita B: 6144, filtro médio, sem penumbra": func() -> void: receita.call(6144, rs.SHADOW_QUALITY_SOFT_MEDIUM, 0.0),
		"receita C: 4096, filtro baixo, penumbra": func() -> void: receita.call(4096, rs.SHADOW_QUALITY_SOFT_LOW, 0.35),
		"mapa de sombra 4096": func() -> void: rs.directional_shadow_atlas_set_size(4096, true); vp.positional_shadow_atlas_size = 4096,
		"sombra do luar": func() -> void: for l: DirectionalLight3D in [c.lua, c.sol]: l.shadow_enabled = false,
		"sombra das outras luzes": func() -> void: luzes.call(func(l: Light3D) -> void: if not l is DirectionalLight3D: l.shadow_enabled = false),
		"oclusão": func() -> void: c.amb.ssao_enabled = false,
		"oclusão média, meia resolução": func() -> void: rs.environment_set_ssao_quality(rs.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 60, 260),
		"névoa": func() -> void: c.amb.volumetric_fog_enabled = false; if c._nevoa: c._nevoa.visible = false,
		"névoa do Alta": func() -> void: rs.environment_set_volumetric_fog_volume_size(96, 72),
		"brilho": func() -> void: c.amb.glow_enabled = false,
		"MSAA 2X": func() -> void: vp.msaa_3d = Viewport.MSAA_2X,
		"MSAA": func() -> void: vp.msaa_3d = Viewport.MSAA_DISABLED,
		"SMAA no lugar do MSAA": func() -> void: vp.msaa_3d = Viewport.MSAA_DISABLED; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_SMAA,
		"plantas do Alta": func() -> void: p.mata.qualidade(1),
		"poeira do ar": func() -> void: for m: String in ["_ar", "_brilhos", "_feixes", "_folhas"]: var x: Variant = c.get(m); if x != null: x.visible = false,
		"3D inteiro a 77%": func() -> void: vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR; vp.scaling_3d_scale = 0.77,
		"interface": func() -> void: p.ui.visible = false}
	await _espera(1.0); await _mede(); var base := await _mede(); print("GASTO %s q%d base %.1f ms | Mtri %.1f desenhos %d" % [Mapa.NOMES[Mapa.mundo], q, base, Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME) / 1e6, Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)]); var antes := {}; luzes.call(func(l: Light3D) -> void: antes[l] = l.shadow_enabled)
	for t: String in testes:
		if a.has("so") and not Array(String(a.so).split(";")).has(t): continue
		(testes[t] as Callable).call(); var v := await _mede(); print("GASTO %-44s %6.1f ms | economiza %5.1f" % [t, v, base - v])
		if a.has("saida"): await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/gasto_%s_%s.png" % [a.saida, Mapa.NOMES[Mapa.mundo], t.get_slice(":", 0).replace(" ", "_")])
		for l: Light3D in antes: l.shadow_enabled = antes[l]
		c.amb.glow_enabled = true; p.ui.visible = true; for m: String in ["_ar", "_brilhos", "_feixes", "_folhas"]: var x: Variant = c.get(m); if x != null: x.visible = true
		c.qualidade(q); p.mata.qualidade(q)
	if a.has("luzes"): # quanto custa a sombra de cada luz que está acesa agora
		for l: Light3D in antes:
			if not antes[l] or not l.is_visible_in_tree() or l is DirectionalLight3D: continue
			l.shadow_enabled = false; var v := await _mede(); print("LUZ %-60s alcance %5.1f a %5.1f da câmera | sombra custa %4.1f ms" % [p.get_path_to(l), l.omni_range if l is OmniLight3D else l.spot_range, l.global_position.distance_to(get_viewport().get_camera_3d().global_position), base - v]); l.shadow_enabled = true
	print("MEDIDO"); get_tree().quit()
func _espera(s: float) -> void: await get_tree().create_timer(s, true, false, true).timeout
func _mede() -> float:
	await _espera(0.5); soma = 0.0; k = 0; grava = true; await _espera(0.9); grava = false; return soma / maxi(1, k)
func _process(_dt: float) -> void: if grava: soma += RenderingServer.viewport_get_measured_render_time_gpu(get_viewport().get_viewport_rid()); k += 1
