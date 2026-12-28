extends Node3D
## Palco de fotos do Brejo e da Copa. Args depois de "--": --terra=brejo|copa --cams=inicio,voo,flor0,aberta1,... --saida=pasta --nome=x --prog=0..1 --ameaca= --sol= --qualidade=0..2 --passar=40 --quadros=5 --contar --remonta --mae=0..1 --semheroi --livre=px,py,pz,ox,oy,oz
## Sem --prog, as flores ficam apagadas; "abertaN" acende a flor N só naquela foto. Imprime triângulos, desenhos e pixels inválidos por foto.
var a := {}; var t := 0.0; var terra: Node3D; var clima: Clima; var cam: Camera3D
func f(k: String, d: float) -> float: return float(a.get(k, d))
func ch(v: Vector2, alt: float) -> Vector3: return Vector3(v.x, Mapa.altura(v.x, v.y) + alt, v.y)
func monta(q: int) -> void:
	var ms := Time.get_ticks_msec(); clima = ClimaBrejo.new() if a["--terra"] == "brejo" else ClimaCopa.new(); add_child(clima); clima.montar(cam); clima.qualidade(q); var m1 := Time.get_ticks_msec(); terra = TerraBrejo.new() if a["--terra"] == "brejo" else TerraCopa.new(); add_child(terra); terra.montar(q); print("clima ", m1 - ms, " ms, terra ", Time.get_ticks_msec() - m1, " ms, nós ", terra.get_child_count())
func _ready() -> void:
	a["--terra"] = "brejo"; for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	Mapa.troca(Mapa.BREJO if a["--terra"] == "brejo" else Mapa.COPA); Mapa.obstaculos(); cam = Camera3D.new(); cam.near = 0.08; cam.far = 900; cam.fov = 68; add_child(cam); cam.make_current(); var q := int(f("--qualidade", 1)); monta(q)
	if a.has("--remonta"):
		var n0 := Performance.get_monitor(Performance.OBJECT_COUNT); for i in 3: terra.queue_free(); clima.queue_free(); await get_tree().process_frame; await get_tree().process_frame; monta(q); await get_tree().process_frame; print("volta ", i, " objetos ", Performance.get_monitor(Performance.OBJECT_COUNT) - n0, " órfãos ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	GuardaTela.contar = a.has("--contar"); var prog := f("--prog", 0.0); clima.progresso(prog); clima.ameaca(f("--ameaca", 0.0)); clima.amanhecer(f("--sol", 0.0)); if a.has("--mae"): terra.call("flor_mae", f("--mae", 0.0))
	if a.has("--msaa"): get_viewport().msaa_3d = int(a["--msaa"]) as Viewport.MSAA
	for i in 3: terra.call("flor", i, clampf(prog * 3.0 - i, 0, 1), 1.0)
	var fd := DirAccess.open("/"); fd.make_dir_recursive(a.get("--saida", "/tmp"))
	for c: String in String(a.get("--cams", "inicio")).split(","):
		var hp := ch(Mapa.INICIO, 3.0); var dir := Vector3(0.12, 0.0, -1).normalized(); var fov := 68.0; var acesa := -1; var i := int(c.right(1)) if c.right(1).is_valid_int() else 0; var fl := Mapa.FLORES[mini(i, 2)]; var brilho := 1.0; var perto := false; var onda := []
		match c.rstrip("0123456789"):
			"inicio": pass
			"voo": hp = [Vector3(30, 9, 120), Vector3(-60, 7, 60), Vector3(70, 14, -20), Vector3(-30, 24, 110), Vector3(-90, 9, -60), Vector3(90, 5, 100), Vector3(60, 34, 60), Vector3(-10, 6, 60), Vector3(20, 4, 60), Vector3(-60, 9, -90)][i]; hp.y += Mapa.altura(hp.x, hp.z); dir = [Vector3(0.4, -0.05, -1), Vector3(0.7, 0, -0.7), Vector3(-0.4, -0.1, -1), Vector3(0.5, -0.35, -1), Vector3(0.3, 0, -1), Vector3(-1, 0, 0.1), Vector3(-0.8, -0.3, -1), Vector3(0, -0.08, -1), Vector3(0.2, 0.0, -1), Vector3(-0.4, 0.1, 0.9)][i].normalized(); fov = 74.0
			"rasante": hp = Vector3([12.0, -118.0, 104.0][mini(i, 2)], 0.9, [36.0, 40.0, 70.0][mini(i, 2)]); hp.y += Mapa.altura(hp.x, hp.z); dir = Vector3([-0.1, 0.1, -0.2][mini(i, 2)], 0.02, -1).normalized(); fov = 82.0; onda = [Vector3(hp.x + 5, 0, hp.z - 12), 1.0]
			"arena": hp = Vector3(0, 6, 44) if i == 0 else Vector3(-36, 16, 30); hp.y += Mapa.altura(hp.x, hp.z); dir = (Vector3(0, hp.y * 0.9, 0) - hp).normalized(); onda = [Vector3(0, 0, 0), 5.0]
			"flor", "aberta": hp = ch(fl, 6.0) + Vector3(-9, 0, 17); dir = (ch(fl, 7.5) - hp).normalized(); if c.begins_with("aberta"): acesa = i
			"perto": hp = ch(fl, 8.5) + Vector3(-5, 0, 9); dir = (ch(fl, 7.5) - hp).normalized(); acesa = i
			"lado": hp = ch(fl, 8.5) + Vector3(-5, 0, 9); dir = (ch(fl, 7.5) - hp).normalized()
			"raiz", "tora", "pedra", "taboa":
				var tp: int = {"raiz": Mapa.TRONCO, "tora": Mapa.TORA, "pedra": Mapa.PEDRA, "taboa": Mapa.TALO}[c.rstrip("0123456789")]; var n := 0
				for o: Dictionary in Mapa.obstaculos():
					if o.t != tp: continue
					if n == i * (5 if tp == Mapa.TALO else 2):
						var b: Vector3 = o.pts[0]; if tp == Mapa.TORA: dir = (o.pts[4] - o.pts[0]).normalized(); hp = o.pts[1]
						else: var r := 20.0 if tp == Mapa.TRONCO else 11.0; hp = Mapa.colide(Vector3(b.x + r * 0.5, maxf(Mapa.altura(b.x + r * 0.5, b.z + r), 0.0) + 3.2, b.z + r), 1.0)[0]; dir = (Vector3(b.x, 5.0, b.z) - hp).normalized()
						break
					n += 1
			"alto": hp = Vector3([0.0, 90.0, -70.0][mini(i, 2)], 40, [150.0, 90.0, -40.0][mini(i, 2)]); dir = Vector3([0.0, -0.6, 0.5][mini(i, 2)], -0.28, [-1.0, -0.7, 1.0][mini(i, 2)]).normalized(); fov = 72.0
			"lua": hp = ch(Mapa.INICIO, 12.0); dir = Vector3(0.27, 0.12, -0.93).normalized(); fov = 60.0
			"mapa": hp = Vector3(0, 270, 10); dir = Vector3(0, -1, -0.02).normalized(); fov = 76.0
			"mae": hp = ch(Mapa.ARENA, [6.0, 12.0, 30.0][mini(i, 2)]) + [Vector3(8, 0, 26), Vector3(-22, 0, 22), Vector3(30, 0, 40)][mini(i, 2)]; dir = (ch(Mapa.ARENA, 9.0) - hp).normalized()
			"fim": hp = ch(Mapa.ARENA, [11.0, 30.0, 7.0][mini(i, 2)]) + clima.get("sol_az") * -[36.0, 74.0, 24.0][mini(i, 2)]; dir = ((clima.get("sol_az") as Vector3) + Vector3.DOWN * [0.05, 0.16, 0.0][mini(i, 2)]).normalized(); fov = 62.0
			"livre": var v := String(a["--livre"]).split_floats(","); hp = Vector3(v[0], v[1], v[2]); dir = (Vector3(v[3], v[4], v[5]) - hp).normalized(); perto = true
		if acesa >= 0: clima.progresso(maxf(prog, (acesa + 1) / 3.0)); var lf := []; for k in 3: lf.append(1.0 if k == acesa else clampf(prog * 3.0 - k, 0, 1)); clima.flores(lf); clima.ja(); terra.call("flor", acesa, 1.0, 1.0)
		if onda.size() and terra.has_method("onda"): terra.call("onda", onda[0], onda[1])
		var hm := HeroiModelo.new(); add_child(hm); hm.montar(); hm.visible = not a.has("--semheroi") and not perto and c != "mapa"; hm.look_at_from_position(hp, hp + dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.FORWARD); cam.fov = fov; var lado := dir.cross(Vector3.UP).normalized(); var o := hp if perto or c == "mapa" else hp - dir * 5.2 + lado.cross(dir) * 1.25; if not perto and c != "mapa": o = Mapa.colide(o, 0.3)[0]
		cam.look_at_from_position(o, o + dir, Vector3.UP if absf(dir.y) < 0.98 else Vector3.FORWARD); var h := {"pos": hp, "vel": dir * 14.0, "vel_local": Vector3(0, 0, -14), "mira": dir, "lume": 0.8, "vida": 1.0, "aceso": true, "brilho": brilho, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.3, "veloz": 0.4, "morto": 0.0, "t": 0.0}; var ps := int(f("--passar", 40)); var ms := Time.get_ticks_msec(); var r0 := GuardaTela.ruins; var ng := GuardaTela.negativos; var ne := GuardaTela.estouros
		for k in ps + int(f("--quadros", 5)):
			t += 1 / 60.0; h.t = t; var j := {"h": h, "cam": cam.global_transform, "t": t, "ameaca": f("--ameaca", 0.0), "prog": prog}; hm.mostrar(h, 1 / 60.0); terra.call("mostrar", j, 1 / 60.0); clima.mostrar(j, 1 / 60.0)
			if k >= ps: clima.amb.volumetric_fog_temporal_reprojection_enabled = k > ps; await RenderingServer.frame_post_draw
		var im := get_viewport().get_texture().get_image(); im.save_png("%s/%s%s.png" % [a.get("--saida", "/tmp"), a.get("--nome", ""), c]); var rs := RenderingServer; var vp := get_viewport().get_viewport_rid(); var inf := func(tp: int, k: int) -> int: return rs.viewport_get_render_info(vp, tp, k)
		print("FOTO %-9s tri %.2f M desenhos %d | sombra %.2f M %d | VRAM %d MB | %.1f s%s" % [c, inf.call(0, 1) / 1e6, inf.call(0, 2), inf.call(1, 1) / 1e6, inf.call(1, 2), rs.get_rendering_info(rs.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, (Time.get_ticks_msec() - ms) / 1000.0, (" | inválidos %d negativos %d estouros %d" % [GuardaTela.ruins - r0, GuardaTela.negativos - ng, GuardaTela.estouros - ne]) if GuardaTela.contar else ""])
		if acesa >= 0: clima.progresso(prog); clima.flores([]); clima.ja(); terra.call("flor", acesa, clampf(prog * 3.0 - acesa, 0, 1), 1.0); for k in 300: terra.call("mostrar", {"h": h, "cam": cam.global_transform, "prog": prog}, 1 / 30.0)
		hm.queue_free()
	get_tree().quit()
