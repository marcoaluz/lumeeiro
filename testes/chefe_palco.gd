extends Node3D
## Palco de fotos dos chefes. Args: --saida=/pasta --luz=noite|estudio --cenas=nome:tipo:acao:k:az:el:dist:alvo_y[:opções];... opções (separadas por +): ab=abertura, seq (passa da ação anterior), t<seg> tempo simulado, alt<metros>, f<fov>, ar<graus> vira olhar, cab câmera na cabeça
var a := {}
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1)
	var est: bool = a.get("--luz", "noite") == "estudio"; var real: bool = a.get("--luz", "") == "clima"; var clima: Clima; var cam := Camera3D.new(); cam.far = 700; add_child(cam); cam.make_current(); var am := Environment.new(); var w := WorldEnvironment.new(); w.environment = am; if not real: add_child(w)
	if real: clima = Clima.new(); add_child(clima); clima.montar(cam); clima.qualidade(int(a.get("--qualidade", "1"))); clima.progresso(0.2); clima.ameaca(float(a.get("--ameaca", "0")))
	am.background_mode = Environment.BG_COLOR; am.background_color = Color(0.16, 0.18, 0.19) if est else Color(0.016, 0.036, 0.042); am.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; am.ambient_light_color = Color(0.7, 0.75, 0.8) if est else Color(0.25, 0.45, 0.5); am.ambient_light_energy = 0.5 if est else 0.35; am.tonemap_mode = Environment.TONE_MAPPER_AGX; am.tonemap_exposure = 1.1; am.glow_enabled = true; am.fog_enabled = not est; am.fog_light_color = Color(0.04, 0.09, 0.10); am.fog_density = 0.007; am.ssao_enabled = true
	var lua := DirectionalLight3D.new(); lua.rotation = Vector3(-0.75, 0.9, 0); lua.light_color = Color(1, 0.96, 0.9) if est else Color(0.58, 0.78, 1.0); lua.light_energy = 2.2 if est else 1.1; lua.shadow_enabled = true; lua.visible = not real; lua.directional_shadow_max_distance = 140; add_child(lua); var contra := DirectionalLight3D.new(); contra.rotation = Vector3(-0.35, 3.6, 0); contra.light_color = Color(0.45, 0.8, 0.85); contra.light_energy = 0.5; contra.visible = not real; add_child(contra)
	var heroi := OmniLight3D.new(); heroi.light_color = Color(1.0, 0.66, 0.30); heroi.omni_range = 26; heroi.light_energy = 0.0 if est else 5.0; heroi.omni_attenuation = 1.1; add_child(heroi); if not a.has("--alta"): RenderingServer.directional_shadow_atlas_set_size(1536, true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW); RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW); lua.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; lua.directional_shadow_max_distance = 90; am.ssao_enabled = false; get_viewport().positional_shadow_atlas_size = 1024
	var b2 := Mapa.FLORES[1]; var base := Vector3(b2.x, Mapa.altura(b2.x, b2.y), b2.y); _chao(b2, est); var d2 := Vector3(-0.5, 0, 1).normalized(); var ant := {}; var m: ChefeModelo; var ms := Time.get_ticks_msec(); ChefeModelo.preparar(); print("preparar ", Time.get_ticks_msec() - ms, " ms")
	for c: String in String(a["--cenas"]).split(";"):
		var f := c.split(":"); var op := f[8].split("+") if f.size() > 8 else PackedStringArray(); var seq := "seq" in op; var tp := f[1]; var seg := 1.6; var alt := 0.0; cam.fov = 45; var gira := 0.0; var aber := "ab" in op
		for o in op:
			if o.begins_with("alt"): alt = float(o.substr(3))
			elif o.begins_with("ar"): gira = float(o.substr(2))
			elif o.begins_with("t"): seg = float(o.substr(1))
			elif o.begins_with("f"): cam.fov = float(o.substr(1))
		if "manso" in op: get_node("/root/Dados").opcoes.aracno = true
		if not seq or m == null:
			if m: m.queue_free()
			ms = Time.get_ticks_msec(); m = ChefeModelo.criar(tp); add_child(m); print("criar ", tp, " ", Time.get_ticks_msec() - ms, " ms"); ant = {"t": 10.0}
		var p := base + Vector3.UP * alt; m.look_at_from_position(p, p + d2); var az := deg_to_rad(float(f[4])); var el := deg_to_rad(float(f[5])); var o := base + Vector3.UP * (float(f[7]) + alt); var cp := o + (d2.rotated(Vector3.UP, az) * cos(el) + Vector3.UP * sin(el)) * float(f[6]); cam.look_at_from_position(cp, o); heroi.position = base + d2.rotated(Vector3.UP, 0.45) * 11 + Vector3.UP * (5.0 + alt * 0.6); var est_ := {"tipo": tp, "pos": p, "dir": d2, "vida": 0.7, "fase": 1, "acao": f[2], "k": float(f[3]), "alvo": heroi.position, "olhar": ((heroi.position if gira == 0.0 else cp) - (p + Vector3.UP * (18.0 if alt == 0.0 else 0.0))).normalized().rotated(Vector3.UP, deg_to_rad(gira)), "abertura": aber, "pts": [], "vel": d2 * (18.0 if alt > 0 or f[2] in ["anda", "corre"] else 0.0), "t": 0.0}; var us := 0; var pas := int(seg * 60)
		for i in pas:
			ant.t += 1 / 60.0; est_.t = ant.t
			if tp == "lacraia": est_.pts = _pts(base, est_.t, f[2], est_.k)
			if f[2] == "anda" and tp == "louva": p = base + d2 * 5.0 * (float(i) / pas - 1.0) * 2.0; p.y = Mapa.altura(p.x, p.z); est_.pos = p; m.look_at_from_position(p, p + d2)
			if real: clima.mostrar({"h": {"pos": heroi.position, "vel": Vector3.ZERO, "vel_local": Vector3.ZERO, "mira": -d2, "lume": 0.8, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.0, "veloz": 0.0, "morto": 0.0, "t": est_.t}, "cam": cam.global_transform, "t": est_.t, "ameaca": 0.0, "prog": 0.2}, 1 / 60.0)
			var u := Time.get_ticks_usec(); m.mostrar(est_, 1 / 60.0); us += Time.get_ticks_usec() - u
		if "cab" in op: var pc: Vector3 = est_.pts[0] if tp == "lacraia" else p + Vector3.UP * 7.6; var dc: Vector3 = ((est_.pts[0] - est_.pts[3]) * Vector3(1, 0, 1)).normalized() if tp == "lacraia" else d2; o = pc + Vector3.UP * float(f[7]); cam.look_at_from_position(o + (dc.rotated(Vector3.UP, az) * cos(el) + Vector3.UP * sin(el)) * float(f[6]), o) # cab: a câmera gira em volta da cabeça
		var tq := Time.get_ticks_msec(); await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a["--saida"], f[0]]); print("%.1f s " % ((Time.get_ticks_msec() - tq) / 1000.0), "foto %s  cpu %.0f us/quadro  objetos %d  prim %d" % [f[0], float(us) / pas, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
	get_tree().quit()
func _pts(base: Vector3, t: float, ac: String, _k: float) -> Array:
	var v := []
	for i in 26:
		var s := t * 9.0 - i * 1.55; var p: Vector3
		if ac == "enrola": var an := i * 0.42 + t; var r := 9.0 - i * 0.27; p = base + Vector3(cos(an) * r, 0, sin(an) * r)
		else: var an := s / 15.0; p = base + Vector3(cos(an) * 13.0 + cos(an * 3.0) * 2.2, 0, sin(an) * 11.0 + sin(an * 3.0) * 1.8) * (1.0 if ac != "cospe" else 0.9)
		p.y = Mapa.altura(p.x, p.z) + 1.5 + (maxf(0, 5 - i) * 0.9 if ac == "cospe" else 0.0); v.append(p)
	return v
func _chao(c: Vector2, est: bool) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 80; var e := 2.0
	for i in n + 1: for j in n + 1: var x := c.x + (i - n / 2) * e; var z := c.y + (j - n / 2) * e; st.set_normal(Mapa.normal(x, z)); st.set_uv(Vector2(x, z) * 0.06); st.add_vertex(Vector3(x, Mapa.altura(x, z), z))
	for i in n: for j in n: var q := i * (n + 1) + j; for k: int in [q, q + n + 1, q + 1, q + 1, q + n + 1, q + n + 2]: st.add_index(k)
	st.generate_tangents(); var m := MeshInstance3D.new(); m.mesh = st.commit(); var k := StandardMaterial3D.new(); k.albedo_color = Color(0.10, 0.11, 0.07) if not est else Color(0.2, 0.2, 0.19); k.albedo_texture = load("res://assets/texturas/chefe_casca.png"); k.normal_enabled = true; k.normal_texture = load("res://assets/texturas/chefe_casca_n.png"); k.roughness = 0.95; k.uv1_scale = Vector3(4, 4, 4); k.albedo_color *= 3.0; m.material_override = k; add_child(m)
