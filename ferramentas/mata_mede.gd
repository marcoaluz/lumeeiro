extends SceneTree
## Mede montagem, triângulos, objetos e memória. Uso: godot --path . -s ferramentas/mata_mede.gd -- [qualidade] [--vazio]
func rss() -> String:
	var o := []; OS.execute("ps", ["-o", "rss=", "-p", str(OS.get_process_id())], o); return str(int(String(o[0]).strip_edges()) / 1024) + " MB"

func _init() -> void: roda()
func roda() -> void:
	await process_frame; var q := 2; for s in OS.get_cmdline_user_args(): if s.is_valid_int(): q = int(s)
	print("antes ", rss()); var cam := Camera3D.new(); cam.far = 700; cam.fov = 62; root.add_child(cam); cam.make_current(); var l := DirectionalLight3D.new(); l.rotation = Vector3(-0.9, 0.5, 0); l.shadow_enabled = not ("--semsombra" in OS.get_cmdline_user_args()); l.directional_shadow_max_distance = 150; root.add_child(l)
	var t := Time.get_ticks_msec(); var m := Mata.new(); root.add_child(m); m.montar(q); print("montar ", Time.get_ticks_msec() - t, " ms  nós ", m.get_child_count(), "  ", rss())
	for c: Array in [["inicio", Vector2(0, 197), 5.0, Vector2(4, 182)], ["mata", Vector2(37, 95), 12.0, Vector2(70, 40)], ["arvore", Vector2(28, 126), 12.0, Vector2(0, 30)], ["borda", Vector2(-200, -120), 20.0, Vector2(0, 0)]]:
		cam.look_at_from_position(Vector3(c[1].x, Mapa.altura(c[1].x, c[1].y) + c[2], c[1].y), Vector3(c[3].x, Mapa.altura(c[3].x, c[3].y) + 6, c[3].y)); m.mostrar({"h": {"pos": cam.position}, "cam": cam.global_transform, "prog": 0.2}, 1 / 60.0)
		for i in 2: t = Time.get_ticks_msec(); await process_frame; await RenderingServer.frame_post_draw
		var R := RenderingServer; var v := root.get_viewport_rid(); print("%-8s tri visíveis %d  desenhos %d | sombra tri %d desenhos %d | VRAM %d MB | %d ms | %s" % [c[0], R.viewport_get_render_info(v, R.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, R.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME), R.viewport_get_render_info(v, R.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, R.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), R.viewport_get_render_info(v, R.VIEWPORT_RENDER_INFO_TYPE_SHADOW, R.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME), R.viewport_get_render_info(v, R.VIEWPORT_RENDER_INFO_TYPE_SHADOW, R.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), R.get_rendering_info(R.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, Time.get_ticks_msec() - t, rss()])
	quit()
