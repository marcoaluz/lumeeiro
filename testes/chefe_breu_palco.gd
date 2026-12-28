extends "res://testes/chefes_palco2.gd"
## Palco do Breu. Usa a gruta simples de chefes_palco2 (rápida) ou, com --gruta, a terra e o clima de verdade (TerraGruta + ClimaGruta).
## --cenas=acao:k:cam[:luz[:lado]],...   --saida=/pasta   [--gruta] [--heroi] [--estudio] [--vida=0.8] [--nome=prefixo] [--contar] [--passeio=N] [--sem=coroa,pelo] [--diz]
## A luz vem de c.foco: por padrão, à frente e ao lado (lado = 1 ou -1); com --heroi é a lanterna dele.
const CB := {"frente": [0, 5, 44, 9, 50], "tres": [36, 11, 42, 8.5, 50], "tres2": [-40, 9, 40, 8.5, 50], "lado": [90, 6, 46, 9, 50], "tras": [160, 16, 42, 9, 50], "baixo": [22, -7, 27, 8, 72], "cara": [10, 3, 17, 6.6, 45], "carabaixo": [-24, -9, 19, 7.5, 60], "olho": [24, 14, 9.0, 0, 45], "cima": [30, 60, 46, 5, 50], "longe": [22, 6, 84, 12, 50], "alto": [18, 0, 60, 24, 58], "coroa": [118, 24, 21, 9.5, 45], "coroa2": [40, 26, 19, 9.0, 45], "cauda": [64, 6, 26, 15, 50], "pinca": [30, 14, 17, 5, 45], "patas": [70, 4, 20, 4, 50], "ventre": [60, -25, 22, 5, 60], "ferrao": [50, 5, 14, 0, 45], "jogo": [0, 0, 0, 0, 66], "chao": [30, 7, 50, 8, 50], "golpe": [62, 8, 48, 9, 50]}
const DB := {"surge": 6.0, "espera": 3.0, "anda": 2.6, "garra": 1.5, "ferrao": 1.7, "preso": 3.2, "varre": 2.1, "corre": 1.6, "cospe": 2.6, "apaga": 3.4, "some": 1.8, "cai": 1.5, "devora": 5.0, "atordoado": 4.0, "preso_luz": 6.0, "morre": 7.0}
var clima: Clima; var terra: Node3D; var lz_foto := 0.6; var lado_foto := 1.0
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1) if "=" in s else "1"
	Mapa.troca(Mapa.GRUTA); Mapa.obstaculos(); base = Vector3(Mapa.ARENA.x, 0, Mapa.ARENA.y); base.y = Mapa.altura(base.x, base.z); cam.far = 900; cam.near = 0.08; add_child(cam); cam.make_current(); get_viewport().msaa_3d = Viewport.MSAA_4X
	if a.has("--estudio"): _estudio()
	elif a.has("--gruta"): clima = ClimaGruta.new(); add_child(clima); clima.montar(cam); clima.qualidade(1); terra = TerraGruta.new(); add_child(terra); terra.montar(1); clima.progresso(float(a.get("--prog", "0.6"))); clima.ameaca(float(a.get("--ameaca", "0.35"))); clima.ja()
	else: _gruta()
	luz_h.light_color = Color(1.0, 0.66, 0.30); luz_h.omni_range = 22; luz_h.omni_attenuation = 1.1; add_child(luz_h); luz_h.visible = not a.has("--heroi") and not a.has("--estudio")
	if a.has("--heroi"): heroi = HeroiModelo.new(); add_child(heroi); heroi.montar()
	var ms := Time.get_ticks_msec(); ChefeModelo.BICHOS.breu.preparar(); print("preparar ", Time.get_ticks_msec() - ms, " ms"); ms = Time.get_ticks_msec(); m = ChefeModelo.criar("breu"); add_child(m); print("criar ", Time.get_ticks_msec() - ms, " ms")
	if a.has("--contar"): GuardaTela.contar = true
	if a.has("--sem"): for g in m.find_children("*", "GeometryInstance3D", true, false): if String(g.name) in String(a["--sem"]).split(","): g.layers = 0
	if a.has("--passeio"): await _passeio("breu"); get_tree().quit(); return
	var n := 0
	for x in String(a.get("--cenas", "espera:0.5:tres")).split(","): await _foto(x.split(":"), n); n += 1
	get_tree().quit()
func _estado_b(ac: String, k: float, d: Vector3, andou: float) -> Dictionary:
	var p := base; var c := {"tipo": "breu", "dir": d, "vida": float(a.get("--vida", "0.8")), "fase": 1, "acao": ac, "k": k, "abertura": ac in ["preso", "atordoado"], "vel": Vector3.ZERO, "t": t, "luz": lz_foto, "dur": DB.get(ac, 2.0), "cima": Vector3.UP, "garra": lado_foto}
	if ac == "anda": p += d * (andou - 9.0); c.vel = d * 9.0
	if ac == "corre": p += d * (k * 40.0 - 20.0); c.vel = d * 26.0
	if ac == "preso_luz": p -= d * k * 6.0
	p.y = Mapa.altura(p.x, p.z)
	if ac == "cai": p.y += 26.0 * pow(1.0 - clampf(k / 0.86, 0.0, 1.0), 1.0) * (1.0 + 0.8 * clampf(k / 0.86, 0.0, 1.0))
	var ld := d.cross(Vector3.UP) * lado_foto; c.pos = p; c.alvo = p + d * 24.0 + ld * 5.0 + Vector3.UP * 7.0; c.foco = c.alvo; c.ponta = p + d * float(a.get("--ponta", "20")) - ld * 3.0; c.ponta.y = Mapa.altura(c.ponta.x, c.ponta.z)
	if ac == "devora": c.alvo = p + d * 15.5 + Vector3.UP * 3.2
	return c
func _passo_b(c: Dictionary, dt: float) -> void:
	var z: Vector3 = -(c.dir as Vector3); var x := Vector3.UP.cross(z).normalized(); m.global_transform = Transform3D(Basis(x, Vector3.UP, x.cross(Vector3.UP)), c.pos); luz_h.position = c.foco; luz_h.light_energy = 3.2 * float(c.luz); var u := Time.get_ticks_usec(); m.mostrar(c, dt); u = Time.get_ticks_usec() - u; us += u; nus += 1; pior = maxi(pior, u)
	if heroi: heroi.look_at_from_position(c.foco, c.pos + Vector3.UP * 7.0); heroi.mostrar({"pos": c.foco, "vel": Vector3.ZERO, "vel_local": Vector3.ZERO, "mira": -(c.dir as Vector3), "lume": 0.8, "vida": 1.0, "aceso": float(c.luz) > 0.15, "brilho": clampf(float(c.luz) * 1.3, 0.05, 1.0), "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.0, "veloz": 0.0, "morto": 0.0, "t": t, "prog": 0.6}, dt)
	if clima and nus % 3 == 0: clima.mostrar({"h": {"pos": c.foco, "brilho": float(c.luz)}, "cam": cam.global_transform, "t": t}, dt * 3.0)
func _foto(x: Array, n: int) -> void:
	var ac: String = x[0]; var k := float(x[1]); var nc: String = x[2]; lz_foto = float(x[3]) if x.size() > 3 else 0.7; lado_foto = float(x[4]) if x.size() > 4 else 1.0; var d := Vector3(0.0, 0, 1.0); var dur: float = DB.get(ac, 2.0); var dt := 1 / 60.0; us = 0; nus = 0; pior = 0
	if not ac in ["surge", "cai"]: for i in 60: t += dt; _passo_b(_estado_b("espera", 0.0, d, 0.0), dt)
	else: m.queue_free(); m = ChefeModelo.criar("breu"); add_child(m)
	var q := maxi(1, int(maxf(k * dur, 0.35) * 60.0)); var c := {}
	for i in q: t += dt; c = _estado_b(ac, k * float(i + 1) / q, d, 9.0 * dt * i); _passo_b(c, dt); if i > q - 4: await get_tree().process_frame
	var v: Array = CB.get(nc, CB.tres); var az := deg_to_rad(v[0]); var el := deg_to_rad(v[1]); var o: Vector3 = c.pos; var bi: Node3D = m.bicho; if ac != "surge" and ac != "cai": o.y += v[3]
	else: o.y = maxf(o.y, Mapa.altura(o.x, o.z)) + float(v[3]) + (bi.desce * 0.75 if ac == "surge" else 0.0)
	if nc in ["cara", "carabaixo", "pinca"]: o += d * (8.0 if nc != "pinca" else 15.0)
	if nc == "pinca": o += d.cross(Vector3.UP) * 6.0
	if nc == "golpe" or nc == "chao": o += d * 7.0
	if nc == "olho": o = bi.global_transform * (bi.esq as Skeleton3D).get_bone_global_pose(1) * Vector3(0, 2.4, -5.5)
	if nc == "ferrao": o = bi.ferrao()
	var cp := o + (d.rotated(Vector3.UP, az) * cos(el) + Vector3.UP * sin(el)) * float(v[2]); cam.fov = v[4]
	if nc == "jogo": cp = (c.foco as Vector3) + d * 5.1 + Vector3(0.7, 1.7, 0); o = (c.pos as Vector3) + Vector3.UP * 8.0
	cp.y = maxf(cp.y, Mapa.altura(cp.x, cp.z) + 0.8); cam.look_at_from_position(cp, o)
	if clima: for i in 24: clima.mostrar({"h": {"pos": c.foco, "brilho": lz_foto}, "cam": cam.global_transform, "t": t}, 1 / 30.0); terra.mostrar({"h": {"pos": c.foco, "brilho": lz_foto}, "cam": cam.global_transform, "t": t, "ameaca": 0.0, "prog": 0.6}, 1 / 30.0)
	if a.has("--diz"): print("  ferrão ", bi.ferrao(), " ponta ", c.ponta, " erro ", (bi.ferrao() as Vector3).distance_to(c.ponta), " estica ", bi.est)
	var tq := Time.get_ticks_msec(); for i in (4 if clima else 1): await get_tree().process_frame
	await RenderingServer.frame_post_draw; var R := RenderingServer; var vr := get_viewport().get_viewport_rid(); DirAccess.make_dir_recursive_absolute(a["--saida"])
	get_viewport().get_texture().get_image().save_jpg("%s/%s%02d_%s_%s_%s.jpg" % [a["--saida"], a.get("--nome", ""), n, ac, x[1], nc], 0.94); print("%.1f s  %s %.2f %s  cpu %.0f us, pior %d  tri %d%s" % [(Time.get_ticks_msec() - tq) / 1000.0, ac, k, nc, float(us) / nus, pior, R.viewport_get_render_info(vr, R.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, R.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME), "  ruins %d negativos %d estouros %d" % [GuardaTela.ruins, GuardaTela.negativos, GuardaTela.estouros] if a.has("--contar") else ""])
## Câmera solta em volta dele em todas as ações, só para contar pixels inválidos
func _passeio(_tp: String) -> void:
	var l := DB.keys(); var r2 := RandomNumberGenerator.new(); r2.seed = 4; var antes := [0, 0, 0]; var tot := {}
	for i in int(a["--passeio"]):
		var ac: String = l[(i / 9) % l.size()]; var c := {}; lado_foto = -1.0 if i % 2 else 1.0
		for j in 6: t += 1 / 30.0; lz_foto = 0.5 + 0.5 * sin(t * 0.9); c = _estado_b(ac, (i % 9 * 6 + j) / 53.0, Vector3(sin(t * 0.1), 0, cos(t * 0.1)), 0.0); c.vida = r2.randf(); _passo_b(c, 1 / 30.0)
		if i % 4 == 0: m.evento("dano")
		var o: Vector3 = c.pos + Vector3(r2.randf_range(-8, 8), r2.randf_range(0, 12), r2.randf_range(-10, 10)); var cp := o + Vector3(r2.randfn(), r2.randfn() * 0.6, r2.randfn()).normalized() * r2.randf_range(0.6, 26.0); cam.look_at_from_position(cp, o); await RenderingServer.frame_post_draw; var ag := [GuardaTela.ruins, GuardaTela.negativos, GuardaTela.estouros]
		if ag != antes:
			var x: Array = tot.get(ac, [0, 0, 0])
			for z in 3: x[z] += ag[z] - antes[z]
			tot[ac] = x; print("RUIM ", ac, " quadro ", i, " ", ag, " em ", GuardaTela.onde)
		antes = ag
	print("PASSEIO fim: [inválidos, negativos, estourados] ", tot, " ", antes)
