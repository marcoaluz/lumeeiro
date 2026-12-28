extends Node3D
## Palco dos bichos, efeitos e sementes das quatro terras. Simula quadros antes de fotografar.
## Simples: --bichos=a,b --acao=voa --k=0.5 --efeito=respingo --forca=1 --semente=lume,sol --projetil=jato,teia --marca=sombra,raio --trilha --saida=/pasta --luz=noite|dia|clima --cam=frente|lado|cima|tras|longe|fila --t=0.1,0.4,0.9 --elite --manso --nome=x
## Em lote: --cenas="nome:o quê:acao:k:cam:luz;..." onde "o quê" é tipo+tipo, efeito=nome@forca, semente=a+b, projetil=a+b, marca=a+b ou trilha. Vários instantes: k vira 0.1/0.4/0.9 nos efeitos.
## Para as partículas andarem no tempo certo, rode com --fixed-fps 30: foto.sh <proj> 640x360 "--fixed-fps 30 res://testes/bichos_palco.tscn" -- ...
const TODOS := ["libelula", "barata", "gafanhoto", "abelha", "aranhinha", "aleluia"]; const ESC := {"libelula": 2.5, "barata": 2.6, "gafanhoto": 1.75, "abelha": 1.25, "aranhinha": 1.65, "aleluia": 0.8, "vespa": 1.25, "mutuca": 0.62, "bruxa": 2.0, "bombardeiro": 1.6}
var a := {}; var cam := Camera3D.new(); var we := WorldEnvironment.new(); var am := Environment.new(); var sol := DirectionalLight3D.new(); var contra := DirectionalLight3D.new(); var lanterna := OmniLight3D.new(); var fx: Efeitos; var clima: Clima; var chao: MeshInstance3D; var _ceu := ProceduralSkyMaterial.new(); var talos := Node3D.new()
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1) if "=" in s else "1"
	cam.far = 900; cam.near = 0.08; add_child(cam); cam.make_current(); get_node("/root/Dados").opcoes.aracno = a.has("--manso"); get_viewport().msaa_3d = Viewport.MSAA_4X
	if String(a.get("--luz", "")) == "clima": clima = Clima.new(); add_child(clima); clima.montar(cam); clima.qualidade(int(a.get("--qualidade", "1")))
	else: var sk := Sky.new(); sk.sky_material = _ceu; sk.radiance_size = Sky.RADIANCE_SIZE_128; am.sky = sk; we.environment = am; var c := Compositor.new(); c.compositor_effects = [GuardaTela.new()]; we.compositor = c; add_child(we); add_child(sol); add_child(contra)
	add_child(lanterna); lanterna.omni_range = 22; lanterna.light_color = Color(1, 0.62, 0.28); lanterna.omni_attenuation = 1.1; _mundo(); fx = Efeitos.new(); add_child(fx); var ms := Time.get_ticks_msec(); fx.montar(); print("efeitos.montar ", Time.get_ticks_msec() - ms, " ms"); GuardaTela.contar = true
	for i in 6: await get_tree().process_frame
	if a.has("--patrulha"): await _patrulha(int(a["--patrulha"])); get_tree().quit(); return
	var l: Array = []
	if a.has("--cenas"): for c: String in String(a["--cenas"]).split(";", false): l.append(c.split(":"))
	else:
		var q := "+".join(String(a.get("--bichos", "")).split(",", false)); for p: Array in [["--efeito", "efeito="], ["--semente", "semente="], ["--projetil", "projetil="], ["--marca", "marca="]]: if a.has(p[0]): q = p[1] + "+".join(String(a[p[0]]).split(",")) + ("@" + String(a.get("--forca", "1")) if p[0] == "--efeito" else "")
		if a.has("--trilha"): q = "trilha"
		l.append(PackedStringArray([a.get("--nome", "foto"), q if q != "" else "+".join(TODOS), a.get("--acao", "voa"), String(a.get("--t", a.get("--k", "0.5"))).replace(",", "/"), a.get("--cam", "frente"), a.get("--luz", "noite")]))
	for c: PackedStringArray in l: await _cena(c)
	if a.has("--lista"): for x in fx.find_children("*", "GeometryInstance3D", true, false): if x.visible and not x is GPUParticles3D and not (x is MultiMeshInstance3D and x.multimesh.visible_instance_count == 0): print(x, x.global_position, x.multimesh.mesh if x is MultiMeshInstance3D else x.mesh)
	print("pixels inválidos ", GuardaTela.ruins, " estouros ", GuardaTela.estouros, " negativos ", GuardaTela.negativos); get_tree().quit()
## câmera passeando rente a tudo, em todas as ações: conta pixels inválidos e diz de quem são. --patrulha=400
func _patrulha(N: int) -> void:
	var rg := RandomNumberGenerator.new(); rg.seed = 2; var bs := {}; for t: String in TODOS: var b := BichoModelo.criar(t); add_child(b); b.visible = false; bs[t] = b
	var sm: Array = []; for t: String in ["fatuo", "sol", "casulo", "estrela"]: var s := SementeModelo.new(); s.tipo = t; add_child(s); s.position = Vector3(0, -400, 0); sm.append(s)
	var tr := PolenTrilha.new(); add_child(tr); var pts: Array[Vector3] = []; for x in 12: pts.append(Vector3(sin(x * 0.6) * 2.0, 3.0, 2.0 - x * 1.2))
	var ef := ["respingo", "gotejo", "coaxo", "terra", "petalas", "teia_rompe", "teia_gruda", "raio_cai", "po_nuvem", "polen", "vagalumes", "morte_libelula", "morte_barata", "morte_gafanhoto", "morte_abelha", "morte_aranhinha", "morte_aleluia"]; var ac := ["voa", "chao", "prepara", "ataca", "pula", "atordoado", "morre"]; var t := 0.0; var tot := {}; var ant := 0; var ne := 0
	for i in N:
		t += 1 / 30.0; if i % 50 == 0: _luz("dia" if i % 100 == 0 else "noite")
		var cena := i / 12 % 9; var alvo := Vector3(0, 3, 0); var quem := ""; var dist := rg.randf_range(0.5, 5.0); for k: String in bs: bs[k].visible = false
		for s: Node3D in sm: s.position.y = -400
		if cena < 5: var tp: String = TODOS[(i / 6) % 6]; var aa: String = ac[(i / 5) % 7]; quem = tp + ":" + aa; var b: BichoModelo = bs[tp]; b.visible = true; b.position = alvo; b.mostrar({"id": i / 40, "tipo": tp, "pos": alvo, "vel": Vector3(sin(t) * 12, 0, -9), "dir": Vector3.FORWARD, "vida": 0.6, "acao": aa, "k": fposmod(i / 5.0, 1.0), "elite": i % 60 > 40, "escala": 1.0, "alvo": Vector3.ZERO, "t": t}, 1 / 30.0); if i % 9 == 0: b.evento("dano")
		elif cena < 7:
			quem = "efeitos"; if i % 3 == 0: var n: String = ef[ne % ef.size()]; ne += 1; fx.solta(n, Vector3(rg.randf_range(-1, 1), 0.1 if ne % 17 < 5 else 2.5, rg.randf_range(-1, 1)), Vector3.UP, 10.0 if n == "coaxo" else 1.0)
			dist = rg.randf_range(0.6, 14.0); alvo.y = 1.8
		elif cena == 7: quem = "sementes"; var s: SementeModelo = sm[(i / 3) % 4]; s.position = alvo; s.mostrar(true, Vector3.ZERO, 1 / 30.0)
		else: quem = "trilha e tiros"
		if cena == 8: tr.mostrar(pts, i % 13, 1 / 30.0); fx.projeteis([{"id": 1, "tipo": "jato", "pos": Vector3(1, 3, sin(t * 7)), "vel": Vector3(4, 0, 13)}, {"id": 2, "tipo": "teia", "pos": Vector3(-1, 3, 0), "vel": Vector3(4, 5, 3)}, {"id": 3, "tipo": "ferrao", "pos": Vector3(0, 3.5, 0), "vel": Vector3(0, -15, 0)}, {"id": 4, "tipo": "po", "pos": Vector3(0, 2, -3), "vel": Vector3(1, 0, 0)}], 1 / 30.0)
		else: tr.mostrar([] as Array[Vector3], 0, 1 / 30.0); fx.projeteis([], 1 / 30.0)
		var mk: Array = []; if cena in [6, 8]: for x in 4: mk.append({"pos": Vector3(x * 3 - 5, 0, 0), "r": 2.5, "k": fposmod(t, 1.0), "tipo": ["sombra", "raio", "bolha", "queda"][x]})
		fx.marcas(mk, 1 / 30.0); var o := alvo + Vector3(rg.randfn(), rg.randfn() * 0.6 + 0.2, rg.randfn()).normalized() * dist; o.y = maxf(o.y, 0.2); if o.distance_to(alvo) > 0.1: cam.look_at_from_position(o, alvo)
		await RenderingServer.frame_post_draw; if GuardaTela.ruins > ant: tot[quem] = int(tot.get(quem, 0)) + GuardaTela.ruins - ant; ant = GuardaTela.ruins; print("RUIM ", quem, " quadro ", i, " em ", GuardaTela.onde)
	print("PATRULHA: ", N, " quadros, inválidos por dono: ", tot, "  estouros ", GuardaTela.estouros)
func _mundo() -> void:
	chao = MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(260, 260); chao.mesh = pl; var k := StandardMaterial3D.new(); k.roughness = 0.95; k.albedo_texture = load("res://assets/texturas/chefe_casca.png"); k.normal_enabled = true; k.normal_texture = load("res://assets/texturas/chefe_casca_n.png"); k.uv1_scale = Vector3(30, 30, 30); chao.material_override = k; add_child(chao); add_child(talos); var rg := RandomNumberGenerator.new(); rg.seed = 4
	for i in 46: var m := MeshInstance3D.new(); var cy := CylinderMesh.new(); var r := rg.randf_range(0.12, 0.5); cy.top_radius = r * 0.4; cy.bottom_radius = r; cy.height = 26; cy.radial_segments = 10; m.mesh = cy; m.material_override = k; var an := rg.randf() * TAU; var d := rg.randf_range(20, 80); m.position = Vector3(cos(an) * d, 11, sin(an) * d); m.rotation = Vector3(rg.randf_range(-0.15, 0.15), 0, rg.randf_range(-0.15, 0.15)); talos.add_child(m)
func _luz(nome: String) -> void:
	var dia := nome == "dia"; var agua := nome == "agua"; talos.visible = nome != "limpo"; am.background_mode = Environment.BG_SKY; am.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; am.tonemap_mode = Environment.TONE_MAPPER_AGX; am.tonemap_exposure = 1.0 if dia else 1.2; am.glow_enabled = true; am.glow_hdr_threshold = 1.15; am.glow_intensity = 0.55; am.fog_enabled = true; am.fog_density = 0.0025 if dia else 0.010; am.fog_light_color = Color(0.70, 0.78, 0.86) if dia else Color(0.05, 0.12, 0.135); am.fog_sky_affect = 0.3; am.ambient_light_energy = 0.6 if dia else 0.55
	_ceu.sky_top_color = Color(0.16, 0.38, 0.75) if dia else Color(0.012, 0.030, 0.050); _ceu.sky_horizon_color = Color(0.80, 0.85, 0.86) if dia else Color(0.075, 0.160, 0.180); _ceu.ground_horizon_color = _ceu.sky_horizon_color; _ceu.ground_bottom_color = Color(0.20, 0.26, 0.10) if dia else Color(0.008, 0.02, 0.022); _ceu.sun_angle_max = 0.0 if not dia else 8.0
	sol.rotation = Vector3(-0.62, 3.75, 0) if dia else Vector3(-0.75, 2.5, 0); sol.light_color = Color(1, 0.86, 0.62) if dia else Color(0.55, 0.80, 1.0); sol.light_energy = 4.2 if dia else 1.0; sol.shadow_enabled = true; sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; sol.directional_shadow_max_distance = 60; contra.rotation = Vector3(-0.3, -1.2, 0); contra.light_color = Color(0.45, 0.8, 0.85); contra.light_energy = 0.0 if dia else 0.35; lanterna.light_energy = 0.0 if dia else 3.5
	var k: StandardMaterial3D = chao.material_override; k.albedo_color = Color(0.45, 0.62, 0.22) if dia else (Color(0.02, 0.05, 0.05) if agua else Color(0.16, 0.21, 0.15)); k.roughness = 0.06 if agua else 0.95; k.normal_enabled = not agua; k.metallic = 0.0
func _cena(c: PackedStringArray) -> void:
	var nome := c[0]; var oq := c[1]; var acao := c[2] if c.size() > 2 else "voa"; var ks := (c[3] if c.size() > 3 else "0.5").split("/"); var onde := c[4] if c.size() > 4 else "frente"; var luz := c[5] if c.size() > 5 else "noite"; if clima == null: _luz(luz)
	var vivos: Array = []; var n := oq.split("+"); var alvo := Vector3(0, 3, 0); var esc := 1.0; var ef := oq.begins_with("efeito="); var outros: Array[Node] = []; var pj: Array = []; var mk: Array = []; var pg := 0.0
	if ef: n = oq.substr(7).split("+"); alvo = Vector3(0, 2.0, 0)
	elif oq.begins_with("semente="): n = oq.substr(8).split("+"); for i in n.size(): var s := SementeModelo.new(); s.tipo = n[i]; add_child(s); s.position = Vector3((i - (n.size() - 1) * 0.5) * 3.4, 3, 0); outros.append(s)
	elif oq.begins_with("projetil="): n = oq.substr(9).split("+")
	elif oq.begins_with("marca="): n = oq.substr(6).split("+")
	elif oq == "trilha": var tr := PolenTrilha.new(); add_child(tr); outros.append(tr)
	else:
		var vagas: Array = []
		for t: String in n: var q := int(t.get_slice("*", 1)) if "*" in t else 1; for i in q: vagas.append(t.get_slice("*", 0))
		esc = 0.0; for t: String in vagas: esc = maxf(esc, ESC.get(t, 1.0))
		for i in vagas.size():
			var t: String = vagas[i]; var b := BichoModelo.criar(t); add_child(b); var p := Vector3.UP * 3.0
			if onde in ["fila", "longe"]: p = Vector3((i - (vagas.size() - 1) * 0.5) * (4.6 if vagas.size() < 8 else 3.3), 3.0 + (i % 2) * 0.8, 0)
			elif vagas.size() > 1: var h := float(i) * 2.399; p += Vector3(cos(h), sin(i * 1.7) * 0.6, sin(h)) * sqrt(float(i)) * 1.25
			if acao in ["chao"] or (acao == "prepara" and t in ["gafanhoto", "aranhinha"]): p.y = float(BichoTerras.PES.get(t, 0.5))
			b.position = p; if onde == "longe" and i % 2 == 1: b.rotation.y = 0.9
			if onde == "fila": b.rotation.y = -0.75
			vivos.append([b, {"id": i, "tipo": t, "pos": p, "vel": -b.basis.z * (0.0 if acao in ["chao", "prepara"] else (16.0 if acao in ["ataca", "pula"] else 6.0)), "dir": -b.basis.z, "vida": 0.8, "acao": "voa" if acao != "chao" else "chao", "k": 0.0, "elite": a.has("--elite"), "escala": 1.0, "alvo": Vector3.ZERO, "t": 1.0 + i * 0.37}])
		alvo = vivos[0][1].pos if vivos.size() == 1 else Vector3(0, 3.0 if acao != "chao" else 0.6, 0); if vagas.size() == 1: alvo += {"libelula": Vector3(0, 0, 0.7), "barata": Vector3(0, 0, -0.2), "gafanhoto": Vector3(0, 0, 0.3)}.get(vagas[0], Vector3.ZERO)
	cam.fov = 40; var o := Vector3(1.55, 0.62, -1.75)
	match onde:
		"lado": o = Vector3(2.35, 0.35, -0.1)
		"cima": o = Vector3(0.7, 2.1, -0.9)
		"tras": o = Vector3(0.9, 0.8, 2.0)
		"rosto": o = Vector3(0.55, 0.22, -1.65); cam.fov = 26
		"baixo": o = Vector3(1.6, -0.35, -1.4)
		"longe": o = Vector3(0, 0.06, 1); esc = 25.0; cam.fov = 66
		"fila": o = Vector3(0, 0.12, -1); esc = 17.0; cam.fov = 60
		"medio": o = Vector3(0.35, 0.28, 1).normalized(); esc = 11.0; cam.fov = 62
		"alto": o = Vector3(0.25, 0.75, 1).normalized(); esc = 16.0; cam.fov = 62
		"jogo": o = Vector3(0, 0.16, 1); esc = 13.0; cam.fov = 70
		"perto": o = Vector3(0.6, 0.25, 1).normalized(); esc = 5.0; cam.fov = 50
	if ef and onde == "frente": o = Vector3(0.15, 0.22, 1).normalized(); esc = 14.0; cam.fov = 62
	if not ef and vivos.is_empty() and onde == "frente": o = Vector3(0, 0.12, 1).normalized(); esc = 13.0; cam.fov = 55
	cam.look_at_from_position(alvo + o * esc, alvo); if cam.position.y < 0.25: cam.position.y = 0.25; cam.look_at(alvo)
	lanterna.position = alvo + Vector3(-0.35, 0.45, -0.3 if onde not in ["longe", "medio", "jogo"] else 0.5) * maxf(minf(esc, 8.0), 1.6) * 1.5; var dt := 1 / 30.0; var j := 0; var t := 0.0
	if ef:
		for e: String in n: fx.solta(e.get_slice("@", 0), Vector3(0, 0.02 if e.get_slice("@", 0) in ["respingo", "gotejo", "coaxo", "terra", "raio_cai", "petalas"] else 2.4, 0), Vector3.UP if "teia" not in e else Vector3(0.2, 0.1, 1).normalized(), float(e.get_slice("@", 1)) if "@" in e else 1.0)
		for i in ks.size():
			while t < float(ks[i]): await get_tree().process_frame; t += dt
			await _foto(nome if ks.size() == 1 else "%s_%d" % [nome, i])
		for i in 230: fx._process(dt); fx.terras._process(dt)
		await get_tree().process_frame; return
	for kk: String in ks:
		var k := float(kk); var passos := 40 if vivos.size() > 0 else 26
		for i in passos:
			t += 1 / 60.0; pg += 1 / 60.0
			for v: Array in vivos:
				var e: Dictionary = v[1]; e.t += 1 / 60.0; if i >= passos - 26 and acao not in ["voa", "chao"]: e.acao = acao; e.k = k * float(i - passos + 27) / 26.0
				if not a.has("--parado") and onde in ["longe", "medio"]: v[0].position = e.pos + Vector3(0, sin(e.t * 2.0) * 0.3, 0)
				if e.acao == "pula" and i == passos - 26: v[0].position = e.pos + v[0].basis.z * 3.0 - Vector3.UP * 1.5
				v[0].mostrar(e, 1 / 60.0); if e.acao == "pula": v[0].position = e.pos
			if clima: clima.mostrar({"h": {"pos": lanterna.position, "vel": Vector3.ZERO, "vel_local": Vector3.ZERO, "mira": Vector3.FORWARD, "lume": 0.8, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.0, "veloz": 0.0, "morto": 0.0, "t": t}, "cam": cam.global_transform, "t": t, "ameaca": 0.0, "prog": 0.2}, 1 / 60.0)
			if oq.begins_with("projetil="):
				pj = []; for x in n.size(): pj.append({"id": x * 7 + 3, "tipo": n[x], "pos": Vector3((x - (n.size() - 1) * 0.5) * 3.6, 3.0, 2.0 - pg * 0.5), "vel": Vector3(6, 1.5, 9) if n[x] != "po" else Vector3(2, 0, 2)})
				fx.projeteis(pj, 1 / 60.0)
			if oq.begins_with("marca="):
				mk = []; for x in n.size(): mk.append({"pos": Vector3((x - (n.size() - 1) * 0.5) * 9.0, 0.0, 0), "r": 4.0, "k": clampf(k - 0.4 + i / 65.0, 0, 1), "tipo": n[x]})
				fx.marcas(mk, 1 / 60.0)
			for s: Node in outros:
				if s is SementeModelo: s.mostrar(acao != "some", Vector3(0, 0, 9), 1 / 60.0)
				if s is PolenTrilha: var pts: Array[Vector3] = []; for x in 22: pts.append(Vector3(sin(x * 0.42) * 7.0, 2.5 + sin(x * 0.7) * 1.6, 6.0 - x * 2.7)); s.mostrar(pts, int(k), 1 / 60.0)
		for i in 3: await get_tree().process_frame
		await _foto(nome if ks.size() == 1 else "%s_%d" % [nome, j]); j += 1
	for v: Array in vivos: v[0].queue_free()
	for s: Node in outros: s.queue_free()
	if not pj.is_empty(): fx.projeteis([], 0.016)
	if not mk.is_empty(): fx.marcas([], 0.016)
	await get_tree().process_frame
func _foto(nome: String) -> void:
	if DisplayServer.get_name() == "headless": await get_tree().process_frame; print("sem tela ", nome); return
	await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.save_jpg("%s/%s.jpg" % [a.get("--saida", "/tmp"), nome], 0.93); print("foto ", nome, "  inválidos ", GuardaTela.ruins, " negativos ", GuardaTela.negativos, " estouros ", GuardaTela.estouros, "  desenhos ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), "  prim ", RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME))
