extends Node3D
## Palco do Sapo-Boi e do Teiú. Simula os quadros da ação antes de fotografar, para as molas assentarem.
## --chefe=sapo|teiu --acao=coaxa,lingua --k=0.2,0.5 (todas as combinações) ou --cenas=coaxa:0.2;lingua:0.5:frente+heroi:2 (ação:k:câmeras:fase) --cams=frente,lado,tras,tres,heroi,rosto,topo,longe --luz=noite|dia --saida=/pasta [--fase=2 --heroi --contar --cauda=0 --alta]
var a := {}; var cam := Camera3D.new(); var m: ChefeModelo; var tp := "sapo"; var t := 10.0; var base := Vector3.ZERO; var alvo := Vector3.ZERO; var frente := Vector3(0, 0, -1); var us := 0; var pas := 0; var pior := 0; var heroi: Node3D; var solta: Array = []
const DUR := {"surge": 3.2, "espera": 2.0, "lingua": 1.7, "salto": 1.7, "coaxa": 4.2, "mergulha": 2.0, "nada": 2.0, "cospe": 2.6, "atordoado": 3.0, "morre": 5.0, "corre": 2.5, "bote": 1.5, "rabada": 1.6, "cava": 1.6, "sob": 2.0, "irrompe": 1.3, "sol": 3.5}
const CAMS := {"frente": [0, 4, 30, 5.5, 42], "lado": [90, 6, 32, 5.5, 42], "tras": [165, 16, 32, 5.5, 42], "tres": [36, 9, 31, 5.5, 42], "heroi": [14, 0, 16, 2.2, 74], "rosto": [22, 3, 17, 8.6, 40], "topo": [35, 58, 34, 4, 42], "longe": [28, 5, 70, 6, 50], "ar": [-30, 24, 20, 8, 66], "olho": [38, 2, 8.5, 10.6, 40], "costas": [180, 30, 24, 7, 50]}
const CAMS_T := {"frente": [0, 5, 19, 3.0, 45], "lado": [90, 7, 36, 2.5, 48], "tras": [155, 14, 40, 3, 48], "tres": [38, 12, 26, 2.5, 52], "heroi": [16, 0, 13, 2.0, 74], "rosto": [34, 4, 11, 3.2, 42], "topo": [60, 55, 40, 1, 50], "longe": [30, 5, 75, 4, 50], "ar": [-40, 26, 24, 3, 66], "olho": [62, 6, 5.0, 3.9, 40], "costas": [140, 26, 26, 3, 55]}
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1) if "=" in s else "1"
	tp = a.get("--chefe", "sapo"); var dia: bool = a.get("--luz", "noite" if tp == "sapo" else "dia") == "dia"; Mapa.troca(Mapa.CAMPO if tp == "teiu" else Mapa.BREJO); add_child(cam); cam.near = 0.1; cam.far = 700; cam.make_current(); _luz(dia); base = Vector3(Mapa.ARENA.x, Mapa.altura(Mapa.ARENA.x, Mapa.ARENA.y), Mapa.ARENA.y); _chao(dia)
	ChefeModelo.preparar(); var l: Array = []
	if a.has("--cenas"): l = Array(String(a["--cenas"]).split(";"))
	else:
		for ac in String(a.get("--acao", "espera" if tp == "sapo" else "corre")).split(","): for k in String(a.get("--k", "0.5")).split(","): l.append("%s:%s" % [ac, k])
	if a.has("--heroi"): heroi = HeroiModelo.new(); add_child(heroi); heroi.montar()
	for c: String in l:
		var f := c.split(":"); var cams := f[2].split("+") if f.size() > 2 and f[2] != "" else String(a.get("--cams", "tres")).split(","); var fase := int(f[3]) if f.size() > 3 else int(a.get("--fase", "1")); await _cena(f[0], float(f[1]), cams, fase)
	if a.has("--pecas"): # esconde uma peça por vez e conta: acha o material que gera valor negativo ou inválido
		var l2: Array = find_children("*", "GeometryInstance3D", true, false) + find_children("*", "Light3D", true, false)
		for q: int in range(-1, l2.size()):
			var x: Node3D = null if q < 0 else l2[q]; if x and not x.visible: continue
			if x: x.visible = false
			for i in 3: await RenderingServer.frame_post_draw
			var r0 := [GuardaTela.ruins, GuardaTela.estouros, GuardaTela.negativos]; for i in 2: await RenderingServer.frame_post_draw
			print("PECA sem ", "nada" if x == null else "%s (%s)" % [x.name, x.get_class()], " -> por 2 quadros: ", GuardaTela.ruins - int(r0[0]), " ", GuardaTela.estouros - int(r0[1]), " ", GuardaTela.negativos - int(r0[2]))
			if x: x.visible = true
	print("CPU média %.0f us por quadro, pior %d us" % [float(us) / maxi(pas, 1), pior]); get_tree().quit()
func _cena(ac: String, k: float, cams: PackedStringArray, fase: int) -> void:
	if m: m.queue_free()
	m = ChefeModelo.criar(tp); add_child(m); var pr := "espera" if tp == "sapo" else "corre"; alvo = base + Vector3(5, 5, -17); solta = []; cad = []
	if ac not in ["surge", "nada", "irrompe", "sob", "corre"]: for i in 50: _passo(pr, fposmod(i / 60.0, 1.0), fase)
	var d: float = DUR.get(ac, 2.0); var n := int(maxf(k, 0.02) * d * 60.0) if ac not in ["espera", "atordoado", "nada", "corre", "sob"] else 100
	if tp == "teiu" and not cad.is_empty(): alvo = (cad[0] as Vector3) + rumo * 14.0 + Vector3(1.5, 1.0, 0)
	for i in n: _passo(ac, k * (i + 1.0) / n, fase)
	var foco := base
	if tp == "sapo" and ac == "salto": foco = m.position
	if tp == "teiu": var x: Vector3 = cad[1 if "rosto" in cams or "olho" in cams else 4]; foco = Vector3(x.x, Mapa.altura(x.x, x.z), x.z)
	for c in cams:
		var v: Array = (CAMS_T if tp == "teiu" else CAMS)[c]; var o := foco + Vector3.UP * float(v[3]); var az := deg_to_rad(float(v[0])); var el := deg_to_rad(float(v[1])); var cp := o + (frente.rotated(Vector3.UP, az) * cos(el) + Vector3.UP * sin(el)) * float(v[2]); if c == "heroi": cp.y = Mapa.altura(cp.x, cp.z) + 1.3; o.y = base.y + (6.0 if tp == "sapo" else 3.0)
		cam.look_at_from_position(cp, o); cam.fov = v[4]
		if heroi: var hp := cp.lerp(o, 5.0 / cp.distance_to(o)) + Vector3.DOWN * 1.0; heroi.look_at_from_position(hp, hp + (o - cp)); heroi.mostrar({"pos": hp, "vel": Vector3.ZERO, "vel_local": Vector3.ZERO, "mira": (o - cp).normalized(), "lume": 0.8, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.0, "veloz": 0.0, "morto": 0.0, "t": t, "prog": 0.4}, 1 / 60.0)
		var ms := Time.get_ticks_msec(); await get_tree().process_frame
		await RenderingServer.frame_post_draw; if a.has("--contar"): await get_tree().process_frame; await RenderingServer.frame_post_draw; print("  inválidos ", GuardaTela.ruins, " estouros ", GuardaTela.estouros, " negativos ", GuardaTela.negativos)
		var nome := "%s_%s_%03d_%s%s" % [tp, ac, int(k * 100), c, "" if fase == 1 else "_f%d" % fase]; get_viewport().get_texture().get_image().save_png("%s/%s.png" % [a.get("--saida", "/tmp"), nome]); print("%s  %.1f s  objetos %d  tri %d" % [nome, (Time.get_ticks_msec() - ms) / 1000.0, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)])
func _ponta(ac: String, k: float) -> Vector3: var b := base + frente * 7.0 + Vector3.UP * 6.0; return b.lerp(alvo, smoothstep(0.45, 0.55, k) * (1.0 - smoothstep(0.60, 0.72, k))) if ac == "lingua" else alvo
func _passo(ac: String, k: float, fase: int) -> void:
	t += 1 / 60.0; var p := base; var pts: Array = []; var vel := Vector3.ZERO
	if tp == "sapo":
		if ac == "salto": var x := clampf((k - 0.18) / 0.68, 0, 1); p += frente * 16.0 * (x - 0.5) + Vector3.UP * 4.0 * 11.0 * x * (1.0 - x)
		elif ac == "nada": p += frente * (t - 12.0) * 6.0 * 0.0
		m.look_at_from_position(p, p + frente)
	else: _regra(ac, k); pts = cad.duplicate(); p = Vector3(cad[0].x, Mapa.altura(cad[0].x, cad[0].z), cad[0].z) if ac != "irrompe" else base + Vector3(0, 0, 6); p.y = Mapa.altura(p.x, p.z); vel = frente * (16.0 if ac == "corre" else 0.0)
	var cauda: bool = a.get("--cauda", "1") != "0"
	if tp == "teiu" and not cauda: solta = []; for i in 7: solta.append(base + Vector3(9 + i * 2.1, 0.9, 6) + Vector3(0, absf(sin(t * 9.0 + i * 1.1)) * 0.25 * i, sin(t * 11.0 - i * 0.9) * 0.45 * i))
	var c := {"tipo": tp, "pos": p, "dir": rumo if tp == "teiu" else frente, "vida": 0.6, "fase": fase, "acao": ac, "k": k, "alvo": alvo, "ponta": _ponta(ac, k), "dur": DUR.get(ac, 2.0) if not a.has("--ligeiro") else 1.6, "modo": int(a.get("--modo", "0")), "brasa": float(a.get("--brasa", "0")), "abertura": ac in ["coaxa", "atordoado", "sol"], "pts": pts, "vel": vel, "t": t, "cauda": cauda, "solta": solta}
	var u := Time.get_ticks_usec(); m.mostrar(c, 1 / 60.0); u = Time.get_ticks_usec() - u; us += u; pas += 1; pior = maxi(pior, u)
## A cadeia do teiú anda como em fase.gd (resumo da regra).
const ALTO: Array[float] = [3.6, 3.7, 3.6, 3.3, 3.2, 3.1, 3.0, 3.0, 2.9, 2.4, 1.9, 1.5, 1.2, 1.0, 0.8, 0.7]; const ELO := 2.53
var cad: Array = []; var de := Vector3.ZERO; var rumo := Vector3.FORWARD
func _regra(ac: String, k: float) -> void:
	if cad.is_empty(): rumo = frente; for i in 16: cad.append(base + Vector3(sin(i * 0.35) * 0.8, 0, i * ELO - 10.0) + (Vector3.DOWN * (7.0 + i * 0.3) if ac in ["surge", "irrompe"] else Vector3.UP * ALTO[i])); de = base + Vector3.DOWN * 5.0 + Vector3(0, 0, 6)
	var cab: Vector3 = cad[0]; var alto := ALTO[0]; var livre := false; var fundo := ac == "cava"; var ve := 0.0; var DT := 1 / 60.0
	if ac in ["surge", "irrompe"]: livre = true; cab = de + rumo * k * 17.0 + Vector3.UP * (sin(minf(1.0, k * 1.15) * PI) * 17.0 + 5.0 * k); cab.y = maxf(cab.y, Mapa.altura(cab.x, cab.z) + (alto if k > 0.5 else -9.0))
	elif ac == "corre": ve = 17.0 if a.get("--modo", "0") == "0" else (3.0 if k < 0.28 else 39.0); rumo = rumo.rotated(Vector3.UP, sin(t * 1.7) * 1.1 * DT * (1.0 if ve == 17.0 else 0.0))
	elif ac == "bote":
		if k < 0.36: alto = 5.6; de = cab
		elif k < 0.72: livre = true; cab = de.lerp(de + (alvo - de).limit_length(14.0), smoothstep(0.36, 0.54, k))
	elif ac == "cava": alto = lerpf(3.0, -7.0, smoothstep(0.1, 0.6, k)); ve = 9.0
	elif ac == "sol": alto = 2.2
	elif ac in ["atordoado", "morre"]: alto = 1.6
	if not livre: cab += rumo * ve * DT; cab.y = lerpf(cab.y, Mapa.altura(cab.x, cab.z) + alto, 0.12)
	cad[0] = cab
	for i in range(1, 16):
		var p: Vector3 = cad[i]; var o: Vector3 = cad[i - 1]; var v := p - o; var l := v.length(); p = o + v / maxf(l, 0.01) * minf(l, ELO) if l > ELO * 0.9 else p; var ch := Mapa.altura(p.x, p.z) + ALTO[i] * (0.62 if ac in ["sol", "atordoado"] else 1.0); if fundo: ch = minf(ch, o.y) if o.y < Mapa.altura(o.x, o.z) else ch
		p.y = maxf(ch, p.y - 22.0 * DT) if p.y > ch else lerpf(p.y, ch, 0.05 if ac in ["irrompe", "surge"] else 0.2); cad[i] = p
	if ac == "rabada":
		var q: Vector3 = cad[8]; var b := q - (cad[4] as Vector3); b.y = 0; b = b.normalized(); var an := -1.0 * smoothstep(0.0, 0.38, k) + 6.0 * smoothstep(0.42, 0.78, k); var gi := 6.0 * (smoothstep(0.42, 0.78, k) - smoothstep(0.42, 0.78, k - 0.05)); var vo := smoothstep(0.82, 1.0, k)
		for i in range(9, 16): var j := i - 8.0; var p := q + b.rotated(Vector3.UP, an - gi * j * 0.22) * j * ELO; p.y = Mapa.altura(p.x, p.z) + ALTO[i] + j * 0.45 * smoothstep(0.1, 0.4, k) * (1.0 - vo); cad[i] = (cad[i] as Vector3).lerp(p, 1.0 - vo * 0.7)
func _luz(dia: bool) -> void:
	var w := WorldEnvironment.new(); var e := Environment.new(); w.environment = e; add_child(w); e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.glow_enabled = true; e.glow_intensity = 0.7; e.glow_hdr_threshold = 1.2; e.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; var sk := Sky.new(); var pm := ProceduralSkyMaterial.new(); sk.sky_material = pm; sk.radiance_size = Sky.RADIANCE_SIZE_128; e.sky = sk; e.background_mode = Environment.BG_SKY; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; e.fog_enabled = true; e.ssao_enabled = a.has("--alta"); pm.sun_angle_max = 6.0
	var s := DirectionalLight3D.new(); s.shadow_enabled = true; s.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; s.directional_shadow_max_distance = 95.0; add_child(s); var f := DirectionalLight3D.new(); add_child(f); f.light_specular = 0.6; RenderingServer.directional_shadow_atlas_set_size(3072 if a.has("--alta") else 2048, true); RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW); get_viewport().msaa_3d = Viewport.MSAA_2X if a.has("--alta") else Viewport.MSAA_DISABLED
	if dia: e.fog_sky_affect = 0.15; pm.sky_top_color = Color(0.10, 0.27, 0.62); pm.sky_horizon_color = Color(0.62, 0.70, 0.70); pm.ground_horizon_color = Color(0.62, 0.55, 0.33); pm.ground_bottom_color = Color(0.20, 0.20, 0.07); e.ambient_light_energy = 0.75; e.tonemap_exposure = 1.0; e.fog_light_color = Color(0.80, 0.70, 0.45); e.fog_density = 0.0012; s.rotation = Vector3(-0.62, 2.45, 0); s.light_color = Color(1.0, 0.80, 0.50); s.light_energy = 3.0; f.visible = false
	else:
		pm.sky_top_color = Color(0.010, 0.030, 0.034); pm.sky_horizon_color = Color(0.060, 0.150, 0.135); pm.ground_horizon_color = Color(0.03, 0.08, 0.07); pm.ground_bottom_color = Color(0.004, 0.012, 0.012); e.ambient_light_energy = 1.0; e.tonemap_exposure = 1.25; e.fog_light_color = Color(0.045, 0.125, 0.115); e.fog_density = 0.0085; s.rotation = Vector3(-0.80, 0.85, 0); s.light_color = Color(0.62, 0.92, 0.95); s.light_energy = 1.25; f.rotation = Vector3(-0.30, 3.75, 0); f.light_color = Color(0.50, 0.90, 0.80); f.light_energy = 0.5
		var h := OmniLight3D.new(); h.light_color = Color(1.0, 0.66, 0.30); h.omni_range = 24; h.light_energy = 3.0; h.position = Vector3(5, 4.5, -17); add_child(h)
	if a.has("--contar"): var c := Compositor.new(); c.compositor_effects = [GuardaTela.new()]; w.compositor = c; GuardaTela.contar = true
func _chao(dia: bool) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 90; var e := 2.0
	for i in n + 1: for j in n + 1: var x := base.x + (i - n / 2) * e; var z := base.z + (j - n / 2) * e; st.set_normal(Mapa.normal(x, z)); st.set_uv(Vector2(x, z) * 0.05); st.add_vertex(Vector3(x, Mapa.altura(x, z) if dia else MapaTerras.terreno(x, z) - 0.4, z))
	for i in n: for j in n: var q := i * (n + 1) + j; for k: int in [q, q + n + 1, q + 1, q + 1, q + n + 1, q + n + 2]: st.add_index(k)
	st.generate_tangents(); var g := MeshInstance3D.new(); g.mesh = st.commit(); add_child(g)
	if dia: var k := StandardMaterial3D.new(); k.albedo_texture = load("res://assets/texturas/mata_solo_cor.jpg"); k.normal_enabled = true; k.normal_texture = load("res://assets/texturas/mata_solo_rel.jpg"); k.albedo_color = Color(0.85, 1.05, 0.55); k.roughness = 0.95; k.uv1_scale = Vector3(4, 4, 4); g.material_override = k
	else:
		var te := StandardMaterial3D.new(); te.albedo_texture = load("res://assets/texturas/mata_musgo_cor.jpg"); te.albedo_color = Color(0.5, 0.6, 0.5); te.uv1_scale = Vector3(4, 4, 4); te.roughness = 1.0; g.material_override = te; var ag := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(500, 500); ag.mesh = pl; add_child(ag); ag.position = Vector3(base.x, 0, base.z)
		var k := StandardMaterial3D.new(); k.albedo_color = Color(0.004, 0.012, 0.010); k.roughness = 0.07; k.metallic_specular = 0.6; var ru := NoiseTexture2D.new(); ru.seamless = true; ru.as_normal_map = true; ru.bump_strength = 1.4; ru.width = 256; ru.height = 256; ru.noise = FastNoiseLite.new(); (ru.noise as FastNoiseLite).frequency = 0.012; k.normal_enabled = true; k.normal_texture = ru; k.normal_scale = 0.07; k.uv1_scale = Vector3(26, 26, 26); ag.material_override = k
