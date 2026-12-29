extends Node3D
## Procura pixels inválidos: mostra herói, bichos, chefes e efeitos em todas as ações, com a câmera passeando perto, e conta.
## Args: --quadros=600 --veneno (coloca um material que gera NaN de propósito, para provar que a guarda pega) --saida=/pasta
var a := {}
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	var cam := Camera3D.new(); add_child(cam); cam.near = 0.08; cam.far = 900; cam.make_current(); get_viewport().msaa_3d = Viewport.MSAA_4X; var w := WorldEnvironment.new(); var e := Environment.new(); e.background_mode = Environment.BG_COLOR; e.background_color = Color(0.05, 0.09, 0.1); e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = Color(0.5, 0.6, 0.7); e.ambient_light_energy = 0.5; e.glow_enabled = true; e.tonemap_mode = Environment.TONE_MAPPER_AGX; w.environment = e; var c := Compositor.new(); c.compositor_effects = [GuardaTela.new()]; if not a.has("--semguarda"): w.compositor = c
	add_child(w)
	var sol := DirectionalLight3D.new(); sol.rotation = Vector3(-0.7, 0.6, 0); sol.shadow_enabled = true; add_child(sol); GuardaTela.contar = true; var rg := RandomNumberGenerator.new(); rg.seed = 3
	if a.has("--veneno"):
		var m := MeshInstance3D.new(); var q := QuadMesh.new(); q.size = Vector2(0.02, 0.02); m.mesh = q; var sm := ShaderMaterial.new(); var sh := Shader.new(); sh.code = "shader_type spatial; render_mode unshaded, cull_disabled; uniform float z = 0.0; void fragment() { ALBEDO = vec3(z / z); }"; sm.shader = sh; m.material_override = sm; m.position = Vector3(0, 0, -2); add_child(m); var bo := MeshInstance3D.new(); bo.mesh = SphereMesh.new(); bo.position = Vector3(0.8, 0, -3); add_child(bo)
		for i in 5: await RenderingServer.frame_post_draw
		print("VENENO ruins ", GuardaTela.ruins); if a.has("--saida"): get_viewport().get_texture().get_image().save_png(a["--saida"] + "/veneno%s.png" % ("_sem" if a.has("--semguarda") else ""))
		get_tree().quit(); return
	var fx := Efeitos.new(); add_child(fx); fx.montar(); var h := HeroiModelo.new(); add_child(h); h.montar(); var bs := {}; for t: String in ["mutuca", "vespa", "bombardeiro", "bruxa"]: var b := BichoModelo.criar(t); add_child(b); bs[t] = b
	var cs := {}; for t: String in ["louva", "lacraia", "urutau"]: var k := ChefeModelo.criar(t); add_child(k); k.visible = false; cs[t] = k
	if a.has("--pecas"): # cada malha sozinha, para achar o material culpado
		var l: Array = []; var bi := [h] + bs.values(); for x: Node in bi: for g in x.find_children("*", "GeometryInstance3D", true, false): l.append([x, g])
		var t2 := 0.0
		for par: Array in l:
			if a["--pecas"] != "" and not a["--pecas"] in String(par[1].name) and not par[0] is HeroiModelo: continue
			for x in l: (x[1] as Node3D).transparency = 0.0; (x[1] as GeometryInstance3D).layers = 1 if x[1] == par[1] else 2
			cam.cull_mask = 1; var r0 := GuardaTela.ruins; var e0 := GuardaTela.estouros; var n0 := GuardaTela.negativos
			for i in 50:
				t2 += 1 / 30.0; for x: Node3D in bi: x.visible = x == par[0]
				if par[0] == h: h.mostrar({"pos": Vector3.ZERO, "vel": Vector3(sin(t2) * 20, 0, -20), "vel_local": Vector3(sin(t2) * 20, 0, -20), "mira": Vector3(sin(t2 * 3), 0.2, -1).normalized(), "lume": 0.7, "vida": 0.8, "aceso": true, "brilho": 1.0, "investida": maxf(0, sin(t2 * 4)), "atirando": i % 20 < 10, "nova": maxf(0, sin(t2 * 2.3)), "rasante": 0.5, "veloz": 0.5, "morto": 0.0, "t": t2, "prog": 0.4}, 1 / 30.0)
				else: var nome: String = bs.find_key(par[0]); par[0].mostrar({"id": 5, "tipo": nome, "pos": Vector3.ZERO, "vel": Vector3(0, 0, -9), "dir": Vector3.FORWARD, "vida": 0.6, "acao": "prepara" if i % 30 > 15 else "voa", "k": 0.5, "elite": false, "escala": 1.0, "alvo": Vector3(0, 0, -5), "t": t2}, 1 / 30.0)
				var o2 := Vector3(rg.randfn(), rg.randfn() * 0.6, rg.randfn()).normalized() * rg.randf_range(0.5, 4.0); cam.look_at_from_position(o2, Vector3(rg.randf_range(-0.4, 0.4), rg.randf_range(-0.2, 0.4), rg.randf_range(-0.6, 0.8))); await RenderingServer.frame_post_draw
			var sm: Material = (par[1] as GeometryInstance3D).material_override; if sm == null and par[1] is MeshInstance3D: sm = (par[1] as MeshInstance3D).get_active_material(0)
			if GuardaTela.ruins + GuardaTela.negativos + GuardaTela.estouros > r0 + n0 + e0: print("PECA ", par[0].name, "/", par[1].name, " ", (sm as ShaderMaterial).shader.resource_path.get_file() if sm is ShaderMaterial else str(sm), " invalidos ", GuardaTela.ruins - r0, " negativos ", GuardaTela.negativos - n0, " estouros ", GuardaTela.estouros - e0)
		get_tree().quit(); return
	var acoes := {"louva": ["anda", "golpe", "gira", "salto", "asas", "some", "surge", "atordoado", "morre"], "lacraia": ["corre", "enrola", "cospe", "bote", "atordoado", "morre"], "urutau": ["tronco", "olha", "grita", "mergulha", "voa", "pousa", "persegue", "atordoado", "morre"]}
	var ant := 0; var ant_e := 0; var tot := {}; var N := int(a.get("--quadros", "600")); var t := 0.0; var efs := ["investida", "tiro", "nova", "impacto", "impacto_casca", "dano", "cura", "morte_mutuca", "morte_vespa", "morte_bombardeiro", "morte_bruxa", "brasa_explode", "golpe_chao", "poeira", "flor_acende", "melhoria", "renasce"]
	for i in N:
		var dt := 1 / 30.0; t += dt; var cena := i / 40 % 8; var alvo := Vector3.ZERO; var quem := "heroi"; var dist := rg.randf_range(0.35, 6.0)
		var est := {"pos": Vector3.ZERO, "vel": Vector3(sin(t) * 20, cos(t * 2) * 8, -20), "vel_local": Vector3(sin(t) * 20, cos(t * 2) * 8, -20), "mira": Vector3(sin(t * 3), 0.2, -1).normalized(), "lume": fposmod(t * 0.3, 1.0), "vida": fposmod(t * 0.2, 1.0), "aceso": i % 50 < 35, "brilho": 1.0 if i % 50 < 35 else 0.0, "investida": maxf(0, sin(t * 4)), "atirando": i % 20 < 10, "nova": maxf(0, sin(t * 2.3)), "rasante": 0.5, "veloz": 0.5 + 0.5 * sin(t), "morto": 1.0 if i % 160 > 150 else 0.0, "t": t, "prog": 0.4}
		if i % 40 == 0 and cena < 2: h.forma({"chifre": 0.6, "casca": 0.6, "asa": 0.6, "lanterna": 0.6, "ja": i % 80 == 0, "mestre": 1.0, "estilo": (["", "ariete", "muralha", "vendaval", "farol"] if not a.has("--estilo") else [a["--estilo"]])[(i / 40 / 8 * 2 + cena) % (5 if not a.has("--estilo") else 1)]}) # de um besouro para o outro, com a carapaça crescendo
		est["garra"] = 0.5 + 0.5 * sin(t * 2.0); h.mostrar(est, dt); h.visible = cena in [0, 1]; for k: String in bs: bs[k].visible = false
		for k: String in cs: cs[k].visible = false
		if cena == 1: quem = "efeitos"; if i % 3 == 0: fx.solta(efs[i / 3 % efs.size()], Vector3(rg.randf_range(-1, 1), rg.randf_range(-1, 1), rg.randf_range(-1, 1)), Vector3(0, 1, 0.2).normalized())
		if cena == 1: fx.projeteis([{"pos": Vector3(sin(t * 9), 0, cos(t * 9)), "vel": Vector3(40, 0, 3), "tipo": "fagulha", "id": 1}, {"pos": Vector3(0, sin(t * 5), 1), "vel": Vector3(4, 9, 3), "tipo": "brasa", "id": 2}, {"pos": Vector3(1, 0, sin(t * 7)), "vel": Vector3(4, 0, 13), "tipo": "gosma", "id": 3}, {"pos": Vector3(1, sin(t * 7), 0), "vel": Vector3(0, -15, 0), "tipo": "farpa", "id": 4}], dt); fx.fagulhas([{"pos": Vector3(sin(t), 0.4, 0), "id": 9}], dt)
		if cena >= 2 and cena <= 4:
			var k: String = bs.keys()[(i / 13) % 4]; quem = k; var ac: String = ["voa", "prepara", "ataca", "atordoado", "suga", "morre"][(i / 7) % 6]; bs[k].visible = true; bs[k].mostrar({"id": 5, "tipo": k, "pos": Vector3.ZERO, "vel": Vector3(sin(t) * 12, 0, -9), "dir": Vector3.FORWARD, "vida": 0.6, "acao": ac, "k": fposmod(i / 7.0, 1.0), "elite": i % 2 == 0, "escala": 1.0, "alvo": Vector3(0, 0, -5), "t": t}, dt); if i % 9 == 0: bs[k].evento("dano")
		if cena >= 5:
			var k: String = ["louva", "lacraia", "urutau"][cena - 5]; var l: Array = acoes[k]; var ac: String = l[(i / 5) % l.size()]; quem = k + ":" + ac; dist = rg.randf_range(1.0, 26.0); alvo = Vector3(0, rg.randf_range(0, 18.0 if k == "urutau" else 8.0), 0); var pts: Array = []; for j in 26: pts.append(Vector3(sin(j * 0.25 + t) * 8, 1.5, j * 1.4 - 18))
			cs[k].visible = true; cs[k].mostrar({"tipo": k, "acao": ac, "k": fposmod(i / 5.0, 1.0), "t": t, "dur": 1.0, "pos": Vector3.ZERO, "dir": Vector3.FORWARD, "vida": 0.5, "vida_max": 1.0, "fase": 1 + i % 3, "vel": Vector3(sin(t) * 6, 0, -6), "alvo": Vector3(4, 5, -12), "pts": pts if k == "lacraia" else [], "olhar": Vector3(sin(t), -0.3, -1).normalized(), "abertura": i % 10 < 5}, dt)
		var o := alvo + Vector3(rg.randfn(), rg.randfn() * 0.6, rg.randfn()).normalized() * dist; if o.distance_to(alvo) > 0.05: cam.look_at_from_position(o, alvo + Vector3(rg.randf_range(-0.3, 0.3), rg.randf_range(-0.3, 0.3), 0) * dist * 0.4)
		await RenderingServer.frame_post_draw; var d := GuardaTela.ruins - ant; ant = GuardaTela.ruins; var de := GuardaTela.estouros - ant_e; ant_e = GuardaTela.estouros
		if d > 0 or de > 0: var x: Array = tot.get(quem, [0, 0, 0]); x[0] += d; x[1] += 1; x[2] += de; tot[quem] = x; if d > 0 and x[1] == 1 and a.has("--saida"): get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a["--saida"], quem.replace(":", "_")]); print("RUIM ", quem, " quadro ", i, " pixels ", d, " em ", GuardaTela.onde)
	print("PATRULHA fim: [pixels inválidos, quadros com problema, pixels estourados ou negativos] ", tot); get_tree().quit()
