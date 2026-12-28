extends Node3D
## Prova de luz: --estados=p0,p4,p10,a10,s10 --cams=inicio,mata,flor,longe,heroi --qualidade=2 --foto=0 --quadros=10 --vel=0
var a := {}
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	var q := int(a.get("--qualidade", "2")); var cam := Camera3D.new(); cam.fov = 64; cam.far = 700; add_child(cam); cam.make_current(); var mata := Mata.new(); add_child(mata); mata.montar(q); var sup: Shader = load("res://testes/prova_sup.gdshader"); var ru: Texture2D = load("res://assets/texturas/clima_ruido.png"); var i := 0
	for m in mata.get_children():
		var sm := m.material_override as StandardMaterial3D; var c := sm.albedo_color; if sm.emission_enabled: continue
		var k := ShaderMaterial.new(); k.shader = sup; k.set_shader_parameter("n", ru); var cog := c.g > 0.5; k.set_shader_parameter("cor", c * (0.55 if cog else 0.8)); k.set_shader_parameter("musgo", 0.0 if cog else (0.75 if i == 0 else 0.45)); k.set_shader_parameter("asp", 0.45 if cog else 0.85); k.set_shader_parameter("bojo", 0.25 if cog else 1.0); k.set_shader_parameter("fino", 0.0 if i == 0 or cog else 1.0); m.material_override = k; i += 1
	var pl := PlaneMesh.new(); pl.orientation = PlaneMesh.FACE_Z; pl.size = Vector2(0.9, 3.6); pl.center_offset = Vector3(0, 1.8, 0); pl.subdivide_depth = 6; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = pl; mm.instance_count = 15000; var g := RandomNumberGenerator.new(); g.seed = 3
	for j in 2500: var p := Vector2(g.randf_range(-60, 170), g.randf_range(-10, 235)); var e := g.randf_range(0.25, 0.95) * (0.01 if p.distance_to(Vector2(1, 191)) < 11.0 else 1.0); for z in 6: mm.set_instance_transform(j * 6 + z, Transform3D(Basis(Vector3.UP, z * 1.05 + g.randf()).rotated(Vector3(g.randf() - 0.5, 0, g.randf() - 0.5).normalized(), 0.35) * Basis(Vector3.RIGHT, 0.5).scaled(Vector3.ONE * e), Vector3(p.x, Mapa.altura(p.x, p.y) - 0.1, p.y))); mm.set_instance_custom_data(j * 6 + z, Color(g.randf(), 0, 0))
	var mi := MultiMeshInstance3D.new(); mi.multimesh = mm; var fm := ShaderMaterial.new(); fm.shader = load("res://testes/prova_folha.gdshader"); mi.material_override = fm; add_child(mi)
	for c: String in String(a.get("--cams", "inicio")).split(","):
		var ch := func(v: Vector2, alt: float) -> Vector3: return Vector3(v.x, Mapa.altura(v.x, v.y) + alt, v.y)
		var hp: Vector3 = ch.call(Mapa.INICIO, 3.0); var dir := Vector3(0.4, 0, -1).normalized(); var o := hp + dir * 8 + Vector3.UP * 1.6; var pc := hp - dir * 5.2 + Vector3.UP * 1.7
		match c:
			"mata": hp = ch.call(Vector2(36, 150), 6.0); dir = Vector3(-0.25, 0, -1).normalized(); o = hp + dir * 8 + Vector3.UP * 1.2; pc = hp - dir * 5 + Vector3.UP * 1.6
			"flor": hp = ch.call(Mapa.FLORES[0] + Vector2(-14, 18), 5.0); o = ch.call(Mapa.FLORES[0], 8.0); dir = (o - hp).normalized(); pc = hp - dir * 6 + Vector3(1.2, 1.8, 0)
			"tras": dir = Vector3(-0.3, 0, 1).normalized(); hp = ch.call(Vector2(40, 60), 7.0); o = hp + dir * 8 + Vector3.UP; pc = hp - dir * 5 + Vector3.UP * 1.7
			"heroi": o = hp; pc = hp + Vector3(1.6, 0.5, 1.9); cam.fov = 40
		var hm := HeroiModelo.new(); add_child(hm); hm.montar(); hm.look_at_from_position(hp, hp + dir); cam.look_at_from_position(pc, o); var h := {"pos": hp, "brilho": float(a.get("--brilho", "1")), "vel": dir * 14.0, "nova": 0.0, "investida": 0.0}; hm.mostrar(h, 0.0)
		var alvos: Array = []; for d: float in [20.0, 40.0]: var s := CapsuleMesh.new(); s.radius = 0.8; s.height = 3.0; var b := MeshInstance3D.new(); b.mesh = s; var k := StandardMaterial3D.new(); k.albedo_color = Color(0.03, 0.025, 0.02); k.metallic = 0.4; k.roughness = 0.35; b.material_override = k; b.rotation = Vector3(PI / 2, 0.6, 0); add_child(b); b.position = pc + dir * d + dir.cross(Vector3.UP) * (d * 0.22 if d > 30 else -d * 0.25) + Vector3.UP * (1.0 if d < 30 else 3.0); b.position.y = maxf(b.position.y, Mapa.altura(b.position.x, b.position.z) + 2.0); alvos.append(b)
		for e: String in String(a.get("--estados", "p0")).split(","):
			var cl: Clima = Clima.new(); add_child(cl); cl._q = q; cl.montar(cam); cl.qualidade(q); RenderingServer.directional_shadow_atlas_set_size(mini(4096, 2048 * (q + 1)), true); get_viewport().positional_shadow_atlas_size = 2048; var v := float(e.substr(1)) / 10.0; cl.progresso(v if e[0] == "p" else (0.5 if e[0] == "a" else 1.0)); cl.ameaca(v if e[0] == "a" else 0.0); cl.amanhecer(v if e[0] == "s" else 0.0); var vel := float(a.get("--vel", "0")); var t0 := Time.get_ticks_msec(); var n := int(a.get("--quadros", "10"))
			for x in n: cl.amb.volumetric_fog_temporal_reprojection_enabled = x > 0; cam.position = pc + dir * vel * (x - n + 1) / 60.0; hm.position = hp + dir * vel * (x - n + 1) / 60.0; h.pos = hm.position; cl.mostrar({"h": h, "cam": cam.global_transform}, 1 / 60.0); cl.amb.volumetric_fog_temporal_reprojection_amount = 0.5 if x < n - 3 else 0.8; await get_tree().process_frame
			await RenderingServer.frame_post_draw; var nome := "%s/%s_%s%s_q%d.png" % [a.get("--saida", "/tmp"), a.get("--nome", ""), c, e, q]
			if int(a.get("--foto", "0")) > 0: var im: Image = cl.foto(cam, int(a["--foto"])); im.save_png(nome.replace(".png", "_foto.png")); print("foto gd: ", im.get_size())
			else: get_viewport().get_texture().get_image().save_png(nome)
			print("gd: ", c, " ", e, " ", Time.get_ticks_msec() - t0, " ms"); cl.queue_free(); await get_tree().process_frame
		hm.queue_free(); for b: Node in alvos: b.queue_free()
	get_tree().quit()
