extends Node3D
## Palco dos chefes da expansão, em luz parecida com a da fase. Simula quadros antes de cada foto, para as molas assentarem.
## --chefe=aranha|mariposa --acao=danca,bote --k=0.3,0.6 --cams=frente,lado,tras,costas,baixo,perto,cima,longe --saida=/pasta
## ou --cenas=acao:k:cam,acao:k:cam... Extras: --manso --estudio (luz neutra) --vida=0.7 --luz=0.6 --roubo=0.5 --heroi (põe o herói na cena) --contar (pixels inválidos) --passeio=N (N quadros com a câmera solta, só para contar) --cima=chao|teto|parede --seg=1.2 --sem=pelo,vidro
const CAMS := { # azimute (0 = de frente), elevação, distância, altura do ponto olhado, campo de visão
	"aranha": {"frente": [0, 4, 27, 6.5, 50], "tres": [38, 10, 30, 6.5, 50], "lado": [90, 5, 31, 6.5, 50], "tras": [168, 14, 31, 7, 50], "baixo": [24, -9, 17, 8, 72], "perto": [16, 2, 13, 6.6, 50], "cara": [8, 0, 8.6, 7.0, 45], "vidro": [128, 14, 17, 8, 50], "cima": [40, 58, 34, 5, 50], "longe": [30, 8, 62, 9, 50], "alto": [30, 2, 44, 16, 62]},
	"mariposa": {"frente": [0, 2, 46, 0, 55], "tres": [40, 6, 46, 0, 55], "lado": [90, 4, 42, 0, 55], "tras": [172, 12, 46, 0, 55], "baixo": [14, -30, 30, 0, 72], "perto": [14, 3, 17, 2, 55], "cara": [16, 4, 8.5, 5.0, 45], "cima": [30, 62, 46, 0, 55], "longe": [10, -4, 88, 2, 55], "asa": [30, 4, 16, 0, 60], "costas": [150, 20, 26, 2, 60]}}
const DUR := {"anda": 1.9, "bote": 1.2, "teia": 1.7, "ovos": 1.8, "fio": 5.2, "surge": 3.8, "danca": 4.6, "atordoado": 2.7, "morre": 8.0, "paira": 1.3, "rasante": 2.3, "po": 2.4, "bebe": 6.5, "olhos": 4.4, "raio": 3.4}
var a := {}; var cam := Camera3D.new(); var m: ChefeModelo; var base := Vector3.ZERO; var luz_h := OmniLight3D.new(); var heroi: HeroiModelo; var t := 10.0; var us := 0; var nus := 0; var pior := 0
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1) if "=" in s else "1"
	var tp: String = a.get("--chefe", "aranha"); var est := a.has("--estudio"); Mapa.troca(Mapa.GRUTA if tp == "aranha" else Mapa.COPA); base = Vector3(Mapa.ARENA.x, 0, Mapa.ARENA.y); base.y = Mapa.altura(base.x, base.z)
	cam.far = 900; cam.near = 0.08; add_child(cam); cam.make_current(); get_viewport().msaa_3d = Viewport.MSAA_4X
	if est: _estudio()
	elif tp == "aranha": _gruta()
	else: _copa()
	luz_h.light_color = Color(1.0, 0.66, 0.30); luz_h.omni_range = 26; luz_h.light_energy = 0.0 if est else 5.0; luz_h.omni_attenuation = 1.1; add_child(luz_h)
	if a.has("--manso"): get_node("/root/Dados").opcoes.aracno = true
	if a.has("--heroi"): heroi = HeroiModelo.new(); add_child(heroi); heroi.montar()
	var ms := Time.get_ticks_msec(); ChefeModelo.BICHOS[tp].preparar(); print("preparar ", Time.get_ticks_msec() - ms, " ms"); ms = Time.get_ticks_msec(); m = ChefeModelo.criar(tp); add_child(m); print("criar ", Time.get_ticks_msec() - ms, " ms")
	if a.has("--contar"): GuardaTela.contar = true
	if a.has("--so"): for g in m.find_children("*", "GeometryInstance3D", true, false): if not String(g.name).rstrip("0123456789@") in String(a["--so"]).split(","): g.set("mesh", null); g.set("multimesh", null); g.material_override = null  # só estas peças (nem compila o resto)
	if a.has("--sem"): for g in m.find_children("*", "GeometryInstance3D", true, false): if String(g.name) in String(a["--sem"]).split(","): g.layers = 0  # esconde peças pelo nome
	if a.has("--passeio"): await _passeio(tp); get_tree().quit(); return
	var cenas: Array = []
	if a.has("--cenas"): for x in String(a["--cenas"]).split(","): cenas.append(x.split(":"))
	else: for ac in String(a.get("--acao", "anda")).split(","): for k in String(a.get("--k", "0.5")).split(","): for c in String(a.get("--cams", "frente")).split(","): cenas.append([ac, k, c])
	var n := 0
	for x: Array in cenas: await _cena(tp, x[0], float(x[1]), x[2], n); n += 1
	get_tree().quit()
## Estado que a regra entregaria em cada ação
func _estado(tp: String, ac: String, k: float, d: Vector3, andou: float) -> Dictionary:
	var p := base; var cima := Vector3.UP; var c := {"tipo": tp, "dir": d, "vida": float(a.get("--vida", "0.75")), "fase": 1, "acao": ac, "k": k, "olhar": d, "abertura": ac in ["danca", "atordoado", "bebe", "coaxa"], "pts": [], "vel": Vector3.ZERO, "t": t, "luz": float(a.get("--luz", "0.6")), "roubo": float(a.get("--roubo", "0.5")), "dur": DUR.get(ac, 2.0)}
	if tp == "aranha":
		if ac == "anda": p += d * (andou - 6.0); p.y = Mapa.altura(p.x, p.z); c.vel = d * 9.0
		if ac == "bote": var x := clampf((k - 0.28) / 0.62, 0, 1); p += d * (x * 18.0 - 9.0); p.y = Mapa.altura(p.x, p.z) + sin(x * PI) * 9.0
		if ac == "fio": p.y += 17.0 if k < 0.93 else lerpf(17.0, 7.0, smoothstep(0.93, 1.0, k))
		if ac == "surge": p.y = lerpf(Mapa.teto(p.x, p.z) - 5.0, p.y + 7.0, smoothstep(0.0, 1.0, k))
		if ac in ["fio", "surge"]: c.ancora = Vector3(p.x, Mapa.teto(p.x, p.z), p.z)
		match a.get("--cima", "chao"):
			"teto": p.y = Mapa.teto(p.x, p.z); cima = Vector3.DOWN
		c.cima = cima
	else:
		p.y += 24.0
		if ac == "rasante": p += d * (k * 60.0 - 30.0); p.y = base.y + 24.0 - sin(k * PI) * 15.0; c.vel = d * 30.0
		if ac == "atordoado": p.y = base.y + 4.2
		if ac == "surge": p = (base + Vector3(0, -30, -50)).lerp(base + Vector3(0, 24, 0), smoothstep(0.0, 0.8, k))
	c.pos = p; c.alvo = p + d * 15.0 + Vector3(2.5, -1.5, 0) if tp == "mariposa" else p + d * 15.0 + Vector3(2.5, 4.0, 0) * (1.0 if ac != "fio" else -0.5); return c
func _passo(c: Dictionary, dt: float) -> void:
	var cima: Vector3 = c.get("cima", Vector3.UP); var z: Vector3 = -(c.dir as Vector3); var x := cima.cross(z).normalized(); m.global_transform = Transform3D(Basis(x, cima, x.cross(cima)), c.pos); luz_h.position = c.alvo; var u := Time.get_ticks_usec(); m.mostrar(c, dt); u = Time.get_ticks_usec() - u; us += u; nus += 1; pior = maxi(pior, u)
	if heroi: heroi.look_at_from_position(c.alvo, c.pos + Vector3.UP * 6.0); heroi.mostrar({"pos": c.alvo, "vel": Vector3.ZERO, "vel_local": Vector3.ZERO, "mira": -(c.dir as Vector3), "lume": 0.8, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.0, "veloz": 0.0, "morto": 0.0, "t": t, "prog": 0.4}, dt)
func _cena(tp: String, ac: String, k: float, nc: String, n: int) -> void:
	var d := Vector3(0.0, 0, 1.0); var dur: float = DUR.get(ac, 2.0); var parada := "anda" if tp == "aranha" else "paira"; var dt := 1 / 60.0; us = 0; nus = 0; pior = 0
	if ac != "surge": for i in 40: t += dt; var c0 := _estado(tp, parada, 0.0, d, 6.0); c0.vel = Vector3.ZERO; _passo(c0, dt)
	var q := maxi(1, int(maxf(k * dur, float(a.get("--seg", "0.6"))) * 60.0)); var c := {}
	for i in q: t += dt; c = _estado(tp, ac, k * float(i + 1) / q, d, 9.0 * dt * i); _passo(c, dt)
	var v: Array = CAMS[tp].get(nc, CAMS[tp].tres); var az := deg_to_rad(v[0]); var el := deg_to_rad(v[1]); var o: Vector3 = c.pos; if tp == "aranha": o.y += (float(v[3]) if not ac in ["fio", "surge"] else 0.0); if a.get("--cima", "") == "teto": o.y -= 14.0
	else: o.y += v[3]
	if ac == "morre" and nc == "alto": o.y += 6.0
	if nc == "perto": o += d * (5.0 if tp == "aranha" else 2.0)
	if nc == "cara": var esq: Skeleton3D = m.bicho.esq; o = esq.global_transform * (esq.get_bone_global_pose(m.bicho.ix.cabeca).origin if tp == "mariposa" else esq.get_bone_global_pose(m.bicho.ix.torax) * Vector3(0, 0.2, -2.6))
	var cp := o + (d.rotated(Vector3.UP, az) * cos(el) + Vector3.UP * sin(el)) * float(v[2])
	if nc == "jogador": cp = (c.alvo as Vector3) + d * 5.0 + Vector3(0.6, 1.6, 0); o = c.pos + Vector3.UP * (5.0 if tp == "aranha" else 0.0); cam.fov = 66
	else: cam.fov = v[4]
	cp.y = maxf(cp.y, Mapa.altura(cp.x, cp.z) + 0.6) if a.get("--cima", "") != "teto" else cp.y; cam.look_at_from_position(cp, o)
	if a.has("--diz"): print("cam ", cp, " alvo ", o, " chefe ", c.pos, " cabeça ", (m.bicho.esq as Skeleton3D).global_transform * (m.bicho.esq as Skeleton3D).get_bone_global_pose(m.bicho.ix.torax).origin)
	var tq := Time.get_ticks_msec()
	await get_tree().process_frame; await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("%s/%02d_%s_%s_%s.png" % [a["--saida"], n, ac, str(k), nc]); print("%.1f s  %s %.2f %s  cpu %.0f us, pior %d  desenhos %d  tri %d%s" % [(Time.get_ticks_msec() - tq) / 1000.0, ac, k, nc, float(us) / nus, pior, RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME), RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME), "  ruins %d negativos %d estouros %d" % [GuardaTela.ruins, GuardaTela.negativos, GuardaTela.estouros] if a.has("--contar") else ""])
## Câmera solta em volta do chefe em todas as ações, só para contar pixels inválidos
func _passeio(tp: String) -> void:
	var l: Array = ["anda", "bote", "teia", "ovos", "fio", "surge", "danca", "atordoado", "morre"] if tp == "aranha" else ["surge", "paira", "rasante", "po", "bebe", "olhos", "raio", "atordoado", "morre"]; var rg := RandomNumberGenerator.new(); rg.seed = 4; var antes := [0, 0, 0]; var tot := {}
	for i in int(a["--passeio"]):
		var ac: String = l[(i / 9) % l.size()]; var c := {}
		for j in 6: t += 1 / 30.0; c = _estado(tp, ac, (i % 9 * 6 + j) / 53.0, Vector3(sin(t * 0.3), 0, cos(t * 0.3)), 0.0); c.roubo = rg.randf(); c.vida = rg.randf(); _passo(c, 1 / 30.0)
		if i % 4 == 0: m.evento("dano")
		var o: Vector3 = c.pos + Vector3(rg.randf_range(-6, 6), rg.randf_range(0, 9), rg.randf_range(-6, 6)); var cp := o + Vector3(rg.randfn(), rg.randfn() * 0.6, rg.randfn()).normalized() * rg.randf_range(0.6, 24.0); cam.look_at_from_position(cp, o); await RenderingServer.frame_post_draw
		var ag := [GuardaTela.ruins, GuardaTela.negativos, GuardaTela.estouros]
		if ag != antes:
			var x: Array = tot.get(ac, [0, 0, 0])
			for z in 3: x[z] += ag[z] - antes[z]
			tot[ac] = x; print("RUIM ", ac, " quadro ", i, " ", ag, " em ", GuardaTela.onde)
		antes = ag
	print("PASSEIO fim: [inválidos, negativos, estourados] ", tot, " ", antes)
func _mundo(cor: Color, amb: Color, forca: float) -> Environment:
	var e := Environment.new(); var w := WorldEnvironment.new(); w.environment = e; var c := Compositor.new(); c.compositor_effects = [GuardaTela.new()]; w.compositor = c; add_child(w); e.background_mode = Environment.BG_COLOR; e.background_color = cor; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.ambient_light_color = amb; e.ambient_light_energy = forca; e.tonemap_mode = Environment.TONE_MAPPER_AGX; e.tonemap_exposure = 1.1; e.glow_enabled = true; e.glow_intensity = 0.7; return e
func _omni(p: Vector3, cor: Color, en: float, r: float) -> void:
	var o := OmniLight3D.new(); o.position = p; o.light_color = cor; o.light_energy = en; o.omni_range = r; o.omni_attenuation = 1.2; add_child(o)
func _estudio() -> void:
	_mundo(Color(0.20, 0.22, 0.24), Color(0.7, 0.75, 0.8), 0.55); var s := DirectionalLight3D.new(); s.rotation = Vector3(-0.8, 0.7, 0); s.light_energy = 2.0; s.shadow_enabled = true; add_child(s); var s2 := DirectionalLight3D.new(); s2.rotation = Vector3(-0.3, 3.7, 0); s2.light_energy = 0.8; s2.light_color = Color(0.7, 0.85, 1.0); add_child(s2); _malha(false, Color(0.3, 0.3, 0.3))
func _gruta() -> void:
	var e := _mundo(Color(0.006, 0.007, 0.014), Color(0.30, 0.30, 0.60), 0.16); e.fog_enabled = true; e.fog_light_color = Color(0.030, 0.026, 0.075); e.fog_density = 0.008; RenderingServer.directional_shadow_atlas_set_size(1024, true); get_viewport().positional_shadow_atlas_size = 1024
	_malha(false, Color(0.20, 0.20, 0.26)); _malha(true, Color(0.16, 0.16, 0.22)); var rg := RandomNumberGenerator.new(); rg.seed = 5; var vi := Color(0.50, 0.25, 1.0); var ci := Color(0.15, 0.75, 1.0); var i := 0
	for x: Array in [[-24, -15, vi], [23, -20, ci], [-15, -34, ci], [31, 10, vi], [-30, 16, ci], [10, -44, vi], [16, 30, vi], [-40, -22, vi], [44, -30, ci]]:
		var p := base + Vector3(x[0], 0, x[1]); p.y = Mapa.altura(p.x, p.z); _omni(p + Vector3.UP * 5.0, x[2], 16.0, 46.0); i += 1; var ma := StandardMaterial3D.new(); ma.albedo_color = (x[2] as Color) * 0.25; ma.emission_enabled = true; ma.emission = x[2]; ma.emission_energy_multiplier = 0.9; ma.roughness = 0.15
		for j in 7: var pr := CylinderMesh.new(); pr.radial_segments = 6; pr.rings = 1; pr.top_radius = 0.0; pr.bottom_radius = rg.randf_range(0.4, 1.0); pr.height = rg.randf_range(3.0, 8.5); var g := MeshInstance3D.new(); g.mesh = pr; g.material_override = ma; g.position = p + Vector3(rg.randf_range(-2.4, 2.4), pr.height * 0.35, rg.randf_range(-2.4, 2.4)); g.rotation = Vector3(rg.randf_range(-0.6, 0.6), rg.randf() * 3.0, rg.randf_range(-0.6, 0.6)); add_child(g)
func _copa() -> void:
	var e := _mundo(Color(0.01, 0.015, 0.05), Color(0.35, 0.45, 0.85), 0.30); var sky := Sky.new(); var sm := ShaderMaterial.new(); var sh := Shader.new(); sh.code = """shader_type sky;
float h(vec2 p) { return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453); }
float rd(vec2 p) { vec2 i = floor(p), f = fract(p); f = f * f * (3.0 - 2.0 * f); return mix(mix(h(i), h(i + vec2(1, 0)), f.x), mix(h(i + vec2(0, 1)), h(i + vec2(1, 1)), f.x), f.y); }
void sky() { vec3 L = normalize(vec3(-0.10, 0.20, -1.0)); float a = acos(clamp(dot(EYEDIR, L), -1.0, 1.0)); vec3 c = mix(vec3(0.016, 0.024, 0.075), vec3(0.003, 0.004, 0.018), smoothstep(-0.05, 0.7, EYEDIR.y)); vec3 x = normalize(cross(L, vec3(0, 1, 0))), y = cross(x, L); vec2 q = vec2(dot(EYEDIR, x), dot(EYEDIR, y)) / 0.27; float cr = rd(q * 2.2 + 3.0) * 0.6 + rd(q * 6.0) * 0.4; vec3 lua = vec3(0.80, 0.86, 1.0) * (0.62 + 0.5 * smoothstep(0.3, 0.7, cr)) * 1.25; float d = smoothstep(0.272, 0.266, a); c += vec3(0.25, 0.33, 0.62) * exp(-max(a - 0.26, 0.0) * 5.5) * 0.22 * (1.0 - d); vec2 s = vec2(atan(EYEDIR.x, EYEDIR.z), EYEDIR.y) * 90.0; float st = step(0.985, h(floor(s))) * smoothstep(0.35, 0.0, length(fract(s) - 0.5)); c += vec3(0.8, 0.85, 1.0) * st * (1.0 - d) * 0.8; COLOR = mix(c, lua, d); }"""; sm.shader = sh; sky.sky_material = sm; e.sky = sky; e.background_mode = Environment.BG_SKY; e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; e.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; sky.radiance_size = Sky.RADIANCE_SIZE_64; e.fog_enabled = true; e.fog_light_color = Color(0.05, 0.07, 0.17); e.fog_density = 0.0022; e.fog_sky_affect = 0.0
	var l := DirectionalLight3D.new(); l.look_at_from_position(Vector3(-0.10, 0.28, -1.0), Vector3.ZERO); l.light_color = Color(0.66, 0.78, 1.0); l.light_energy = 1.7; l.shadow_enabled = true; l.directional_shadow_max_distance = 110; l.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL; add_child(l); var f := DirectionalLight3D.new(); f.rotation = Vector3(-0.9, 0.5, 0); f.light_color = Color(0.42, 0.52, 1.0); f.light_energy = 0.38; add_child(f); RenderingServer.directional_shadow_atlas_set_size(1536, true); _malha(false, Color(0.16, 0.24, 0.26))
	var nu := MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(1400, 1400); nu.mesh = pl; nu.position = Vector3(0, 0.4, 0); var mn := StandardMaterial3D.new(); mn.albedo_color = Color(0.10, 0.12, 0.20); mn.roughness = 1.0; nu.material_override = mn; add_child(nu)
func _malha(teto: bool, cor: Color) -> void:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var n := 90; var e := 1.8
	for i in n + 1: for j in n + 1: var x := base.x + (i - n / 2) * e; var z := base.z + (j - n / 2) * e; st.set_uv(Vector2(x, z) * 0.08); st.add_vertex(Vector3(x, Mapa.teto(x, z) if teto else Mapa.altura(x, z) - 0.02, z))
	for i in n: for j in n: var q := i * (n + 1) + j; for k: int in ([q, q + 1, q + n + 1, q + 1, q + n + 2, q + n + 1] if teto else [q, q + n + 1, q + 1, q + 1, q + n + 1, q + n + 2]): st.add_index(k)
	st.generate_normals(); st.generate_tangents(); var g := MeshInstance3D.new(); g.mesh = st.commit(); var k := StandardMaterial3D.new(); k.albedo_color = cor * 2.2; k.albedo_texture = load("res://assets/texturas/mata_pedra_cor.jpg"); k.normal_enabled = true; k.normal_texture = load("res://assets/texturas/mata_pedra_rel.jpg"); k.roughness = 0.75; k.cull_mode = BaseMaterial3D.CULL_DISABLED; g.material_override = k; add_child(g)
