extends Node3D
## provisório: uma foto com vários quadros da mesma criatura. --fotos=nome:pose:cam,...
var a := {}
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	var cam := Camera3D.new(); cam.far = 700; add_child(cam); cam.make_current(); var clima := Clima.new(); add_child(clima); clima.montar(cam); clima.qualidade(2)
	var chao := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(80, 80); pl.subdivide_depth = 60; pl.subdivide_width = 60; chao.mesh = pl; var k := StandardMaterial3D.new(); k.albedo_color = Color(0.07, 0.10, 0.045); k.roughness = 0.9; var nt := NoiseTexture2D.new(); nt.as_normal_map = true; nt.bump_strength = 12; nt.seamless = true; nt.noise = FastNoiseLite.new(); nt.generate_mipmaps = true; k.normal_enabled = true; k.normal_texture = nt; k.uv1_scale = Vector3(12, 12, 12); chao.material_override = k; chao.position.y = -2.2; add_child(chao)
	for i in 14: var t := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.5; cy.bottom_radius = 0.9; cy.height = 26; t.mesh = cy; t.material_override = k; var an := i * 2.4; t.position = Vector3(cos(an) * (7 + i * 1.6), 8, sin(an) * (7 + i * 1.6)); if absf(t.position.x) > 2.5: add_child(t)
	var fx := Efeitos.new(); add_child(fx); fx.montar(); await get_tree().process_frame; for i in 40: if nt.get_image() == null: await get_tree().process_frame
	var n := 0; var hm: HeroiModelo; var ult := ""
	for f: String in String(a.get("--fotos", "h:paira:tras")).split(","):
		var p := f.split(":"); var bichos: Array = []; var h := {"pos": Vector3.ZERO, "vel": Vector3(0, 0, -14), "vel_local": Vector3(0, 0, -14), "mira": Vector3(0, 0, -1), "lume": 0.85, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.0, "veloz": 0.3, "morto": 0.0, "t": 1.0}
		var e := {"id": 1, "tipo": p[0], "vel": Vector3(0, 0, -5), "vida": 1.0, "acao": "voa", "k": 0.0, "elite": false, "escala": 1.0, "alvo": Vector3.ZERO, "t": 1.0}; var lista: Array = []; var solta: Array = []
		match p[1]:
			"paira": h.vel = Vector3.ZERO; h.vel_local = Vector3.ZERO; h.veloz = 0.0
			"veloz": h.vel = Vector3(-10, 0, -42); h.vel_local = Vector3(-10, 0, -42); h.veloz = 1.0; h.rasante = 1.0
			"investe": h.vel = Vector3(0, 0, -50); h.vel_local = h.vel; h.investida = 0.8; h.veloz = 1.0
			"tiro": h.atirando = true
			"apagado": h.aceso = false; h.brilho = 0.0; h.lume = 0.2; h.vel = Vector3(0, 0, -5); h.vel_local = h.vel; h.veloz = 0.0
			"nova": h.nova = 0.8; h.vel = Vector3.ZERO; h.vel_local = Vector3.ZERO; solta = ["nova"]
			"ferido": h.vida = 0.15; h.brilho = 0.6
			"morto": h.morto = 0.9; h.brilho = 0.0
			"prepara", "ataca", "atordoado", "morre": e.acao = p[1]; e.k = 0.8 if p[1] == "prepara" else (0.3 if p[1] == "ataca" else 0.62)
			"elite": e.elite = true; e.escala = 1.35
		if p[0] in ["h", "luta"]:
			hm = HeroiModelo.new(); add_child(hm); hm.montar()
		if p[0] == "luta":
			for i in 7: var tp: String = ["mutuca", "vespa", "mutuca", "bombardeiro", "bruxa", "mutuca", "vespa"][i]; var m := BichoModelo.criar(tp); add_child(m); m.position = Vector3([-2.2, 2.6, 0.4, -4.4, 3.8, 4.6, -1.2][i], [0.8, 0.6, 2.3, 0.2, 2.6, 0.0, 1.9][i], [-6.5, -7.5, -9.0, -11.0, -12.0, -6.0, -12.0][i]); m.look_at(Vector3(0, 0, 0)); var d := e.duplicate(); d.tipo = tp; bichos.append([m, d]); if i == 1: d.acao = "prepara"; d.k = 0.85
			for i in 5: lista.append({"id": i, "tipo": "fagulha", "pos": Vector3(sin(i * 2.0) * 0.4, 0.1 + i * 0.12, -1.8 - i * 1.6), "vel": Vector3(0, 0, -70)})
			lista.append({"id": 20, "tipo": "brasa", "pos": Vector3(-2.2, 1.2, -5.5), "vel": Vector3(4, 5, 12)}); lista.append({"id": 21, "tipo": "gosma", "pos": Vector3(1.4, 0.2, -4), "vel": Vector3(-4, 1, 12)}); lista.append({"id": 22, "tipo": "farpa", "pos": Vector3(1.0, 1.4, -4), "vel": Vector3(-4, 1, 22)}); solta = ["impacto_casca"]
		elif p[0] != "h": var m := BichoModelo.criar(p[0]); add_child(m); bichos.append([m, e])
		if p[0] == "fx": pass
		var esc: float = {"mutuca": 0.62, "vespa": 1.25, "bombardeiro": 1.6, "bruxa": 2.0}.get(p[0], 1.0); var o := Vector3.ZERO
		match p[2]:
			"tras": cam.position = Vector3(0.0, 1.45, 4.7); cam.fov = 40; o = Vector3(0, 0.15, -0.6)
			"tras3": cam.position = Vector3(1.0, 0.95, 1.9); cam.fov = 42; o = Vector3(0, 0.05, -0.05)
			"frente": cam.position = Vector3(1.25, 0.42, -1.75) * esc; cam.fov = 38; o = Vector3(0, 0.03, -0.12) * esc
			"rosto": cam.position = Vector3(0.62, 0.16, -1.25); cam.fov = 30; o = Vector3(0.0, 0.06, -0.38)
			"lado": cam.position = Vector3(2.3, 0.35, -0.1) * esc; cam.fov = 40; o = Vector3(0, 0.0, -0.05) * esc
			"jogo": cam.position = Vector3(0, 1.6, 4.9); cam.fov = 66; o = Vector3(0, 0.7, -4)
			"cima": cam.position = Vector3(0.7, 1.7, 0.9) * esc; cam.fov = 40; o = Vector3(0, 0, 0)
		cam.look_at_from_position(cam.position, o)
		var N := int(a.get("--passar", "50")); var Q := 7
		for i in N + Q:
			if hm: h.t += 1 / 60.0; hm.mostrar(h, 1 / 60.0); if i == N - 2 and p[1] == "tiro": hm.evento("tiro")
			for b: Array in bichos: b[1].t += 1 / 60.0; b[0].mostrar(b[1], 1 / 60.0)
			fx.projeteis(lista, 1 / 60.0)
			if i == N: for s: String in solta: fx.solta(s, Vector3.ZERO if s == "nova" else Vector3(2.4, 0.9, -7.2), Vector3(0, 0.3, 1).normalized(), 7.0 if s == "nova" else 1.0)
			if i >= N: await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s%s_%s_%s.png" % [a.get("--saida", "/tmp"), a.get("--nome", ""), p[0], p[1], p[2]]); n += 1
		if hm: hm.queue_free(); hm = null
		for b: Array in bichos: b[0].queue_free()
		fx.projeteis([], 0.016); await get_tree().process_frame
	get_tree().quit()
