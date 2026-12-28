class_name ClimaBrejoCopa
extends Clima
## Base da luz do Brejo e da Copa: a mesma mesa de luz da mata, com tabela, céu, lua, número de flores e dossel próprios de cada terra.
## Quem espelha o céu (água, nuvens) entra no grupo "espelha_ceu": o material dele recebe daqui as mesmas cores, sem um conhecer o outro.
const CORES_CEU := ["horizonte", "meio", "zenite", "chao", "halo", "estrelas", "nuvens", "quente", "lua_e", "lua_cor", "sol_cor"]
var lua_luz := LUA; var lua_vista := LUA_VISTA; var sol_az := SOL_AZ; var sol_alto := Vector2(6.0, 17.0)  # graus do sol em amanhecer 0 e 1
var ceu_arq := ""; var dossel := true; var _espelhos := -1
func tabela() -> Dictionary: return TAB
func _no_dossel(p: Vector3) -> Vector2: return Vector2(p.x, p.z) + Vector2(lua_luz.x, lua_luz.z) / lua_luz.y * maxf(COPA_Y - p.y, 0.0)
func montar(cam: Camera3D) -> void:
	_cam = cam; _rnd.seed = 9; _prox = 1e9; var copa: Texture2D = load("res://assets/texturas/clima_copa.png"); var ruido: Texture2D = load("res://assets/texturas/clima_ruido.png")
	for n in ["copa", "cortina", "nevoa", "ar", "folha", "feixe", "banco", "lente"]: _sh(n)
	var mc := ShaderMaterial.new(); mc.shader = load("res://shaders/%s.gdshader" % ceu_arq); _m["ceu"] = mc; _m["longe"] = _m.ar.duplicate(); var relevo := _relevo(); _p(["copa", "cortina", "ar", "longe", "feixe"], "copa_tex", copa); _p(["ceu", "nevoa", "feixe", "banco"], "ruido_tex", ruido); _p(["nevoa", "banco"], "relevo_tex", relevo)
	var ab := PackedVector4Array()
	for f in Mapa.FLORES: var y := _altura_flor(f); var a := _no_dossel(Vector3(f.x, y + 5.0, f.y)); ab.append(Vector4(a.x, a.y, 19.0, 0.95)); _flor_pos.append(Vector3(f.x, y + 8.0, f.y))
	var ini := _no_dossel(Vector3(Mapa.INICIO.x, 3.0, Mapa.INICIO.y)); ab.append(Vector4(ini.x, ini.y, 17.0, 0.8)); var are := _no_dossel(Vector3(Mapa.ARENA.x, 3.0, Mapa.ARENA.y)); ab.append(Vector4(are.x, are.y, 44.0, 0.9)); while ab.size() < 8: ab.append(Vector4.ZERO)
	_p(["copa", "ar", "longe", "feixe"], "copa_abertas", ab)
	var ceu := Sky.new(); ceu.sky_material = _m.ceu; ceu.process_mode = Sky.PROCESS_MODE_REALTIME; ceu.radiance_size = Sky.RADIANCE_SIZE_256; _p(["ceu"], "lua_dir", lua_vista.normalized())
	amb.background_mode = Environment.BG_SKY; amb.sky = ceu; amb.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; amb.ambient_light_sky_contribution = 1.0; amb.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; amb.tonemap_mode = Environment.TONE_MAPPER_AGX; amb.tonemap_white = 6.0
	amb.fog_enabled = true; amb.fog_mode = Environment.FOG_MODE_EXPONENTIAL; amb.fog_aerial_perspective = 0.85; amb.fog_sky_affect = 0.45; amb.fog_sun_scatter = 0.0; amb.fog_light_energy = 1.0
	amb.volumetric_fog_length = 150.0; amb.volumetric_fog_detail_spread = 1.7; amb.volumetric_fog_anisotropy = 0.55; amb.volumetric_fog_sky_affect = 0.8; amb.volumetric_fog_temporal_reprojection_enabled = true; amb.volumetric_fog_temporal_reprojection_amount = 0.88
	amb.glow_enabled = true; amb.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE; amb.glow_hdr_threshold = 1.15; amb.glow_hdr_scale = 2.0; amb.glow_hdr_luminance_cap = 9.0; amb.glow_bloom = 0.0; amb.glow_intensity = 0.55; amb.glow_strength = 1.0; amb.glow_normalized = true
	var niveis := [0.0, 0.6, 1.0, 0.9, 0.7, 0.45, 0.25]; for i in 7: amb.set_glow_level(i, niveis[i])
	amb.ssao_radius = 2.2; amb.ssao_intensity = 2.2; amb.ssao_power = 1.6; amb.ssao_detail = 0.6; amb.ssao_light_affect = 0.12; amb.adjustment_enabled = true
	var guarda := Compositor.new(); guarda.compositor_effects = [GuardaTela.new()]; var w := WorldEnvironment.new(); w.compositor = guarda; w.environment = amb; w.camera_attributes = lente; add_child(w); cam.attributes = lente
	for l: DirectionalLight3D in [lua, sol, recorte]: add_child(l); l.shadow_enabled = l != recorte; l.directional_shadow_fade_start = 0.86; l.directional_shadow_pancake_size = 40.0; l.shadow_bias = 0.06; l.shadow_normal_bias = 1.4; l.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	lua.basis = Basis.looking_at(-lua_luz.normalized()); recorte.light_volumetric_fog_energy = 0.0; recorte.light_specular = 0.7; sol.visible = false
	for p in _flor_pos: var l := OmniLight3D.new(); l.position = p + Vector3.UP * 3.0; l.omni_range = 78.0; l.omni_attenuation = 1.25; l.light_color = Color(1.0, 0.72, 0.33); l.light_specular = 0.25; l.light_volumetric_fog_energy = 0.40; l.visible = false; add_child(l); _luzes.append(l)
	for i in 4: var l := OmniLight3D.new(); l.visible = false; l.light_volumetric_fog_energy = 2.2; l.omni_attenuation = 1.1; add_child(l); _claroes.append([l, 0.0, 1.0])
	var pm := PlaneMesh.new(); pm.size = Vector2(1100, 1100); pm.subdivide_width = 54; pm.subdivide_depth = 54; _copa = _so_sombra(pm, _m.copa); _copa.position.y = COPA_Y
	var pc := PlaneMesh.new(); pc.orientation = PlaneMesh.FACE_Z; pc.size = Vector2(760, 260); pc.subdivide_width = 38; pc.subdivide_depth = 13; _cortina = _so_sombra(pc, _m.cortina); _cortina.transform = Transform3D(Basis.looking_at(sol_az), sol_az * 305.0 + Vector3.UP * 60.0); _cortina.visible = false
	_nevoa = FogVolume.new(); _nevoa.shape = RenderingServer.FOG_VOLUME_SHAPE_WORLD; _nevoa.material = _m.nevoa; add_child(_nevoa); _p(["nevoa", "banco"], "meio_lado", MEIO)
	var qm := QuadMesh.new(); qm.size = Vector2.ONE; _ar = _enxame(qm, _m.ar, 4200, func(i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 2.0 if i % 40 == 7 else (1.0 if i % 9 < 2 else 0.0)))
	_p(["ar"], "caixa", 32.0); _p(["longe"], "caixa", 150.0); _p(["longe"], "grande", 9.0); _p(["longe"], "lente", 0.0035); _brilhos = _enxame(qm, _m.longe, 900, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 1.0))
	var fm := PlaneMesh.new(); fm.size = Vector2(1.9, 3.4); fm.subdivide_width = 5; fm.subdivide_depth = 7; _folhas = _enxame(fm, _m.folha, 18, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 0))
	var furos := _furos_de(copa) if dossel else []; _feixes = _enxame(qm, _m.feixe, maxi(1, furos.size()), func(i: int) -> Color: return Color(furos[i][1], _rnd.randf(), furos[i][2], 0) if i < furos.size() else Color(0, 0, 0, 0)); for i in furos.size(): _feixes.multimesh.set_instance_transform(i, Transform3D(Basis(), furos[i][0]))
	var gt := GradientTexture2D.new(); gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(0.5, 0.0); gt.gradient = Gradient.new(); gt.gradient.offsets = PackedFloat32Array([0.0, 0.12, 0.35, 0.65, 1.0]); gt.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.2), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0)])
	for p in _flor_pos: var hm := StandardMaterial3D.new(); hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; hm.albedo_texture = gt; hm.disable_fog = true; hm.proximity_fade_enabled = true; hm.proximity_fade_distance = 9.0; hm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; hm.distance_fade_min_distance = 5.0; hm.distance_fade_max_distance = 30.0; var hq := QuadMesh.new(); hq.size = Vector2.ONE * 74.0; hq.material = hm; var hi := MeshInstance3D.new(); hi.mesh = hq; hi.position = p; hi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(hi); _halos.append(hi)  # halo âmbar da qualidade 0
	_p(["feixe", "ar", "longe"], "luz_dir", lua_luz.normalized()); _bancos = _enxame(qm, _m.banco, 90, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), _rnd.randf()))
	var cl := CanvasLayer.new(); cl.layer = -100; add_child(cl); _tela = ColorRect.new(); _tela.material = _m.lente; _tela.set_anchors_preset(Control.PRESET_FULL_RECT); _tela.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(_tela)
	_mais(cam); qualidade(_q); _mistura()
## o que só uma das terras tem (chamado no fim de montar)
func _mais(_cam_: Camera3D) -> void: pass
func _altura_flor(f: Vector2) -> float: return Mapa.altura(f.x, f.y)
func _furos_de(copa: Texture2D) -> Array:  # onde o luar chega ao chão, com a lua desta terra
	var o: Array = []; for f in Mapa.FLORES: o.append([Vector3(f.x, _altura_flor(f), f.y), 13.0, 0.8])
	o.append([Vector3(Mapa.INICIO.x, 0, Mapa.INICIO.y), 10.0, 0.8]); var im := copa.get_image(); if im.is_compressed(): im.decompress()
	var n := im.get_width()
	for i in 2600:
		if o.size() >= 52: break
		var p := Vector2.from_angle(_rnd.randf() * TAU) * sqrt(_rnd.randf()) * (Mapa.RAIO - 12.0); var c := Vector3(p.x, Mapa.altura(p.x, p.y), p.y); var q := _no_dossel(c); var luz := 0.0
		for d: Vector2 in [Vector2.ZERO, Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4)]: var u := (q + d) / 190.0; luz += 0.2 if im.get_pixel(int(fposmod(u.x, 1.0) * n), int(fposmod(u.y, 1.0) * n)).r > 0.36 else 0.0
		if luz < 0.75 or o.any(func(a: Array) -> bool: return (a[0] as Vector3).distance_to(c) < 15.0): continue
		o.append([c, _rnd.randf_range(4.0, 9.0), _rnd.randf_range(0.45, 0.9)])
	return o
func _mistura() -> void:
	var tab := tabela(); var p := _agora.x; var a := smoothstep(0.0, 1.0, _agora.y); var s := _agora.z
	for k: String in tab: var c: Array = tab[k]; var v: Variant = lerp(c[0], c[1], p / 0.4) if p < 0.4 else lerp(c[1], c[2], (p - 0.4) / 0.6); V[k] = lerp(lerp(v, c[3], a), c[4], smoothstep(0.0, 1.0, s))
	var s_luz := smoothstep(0.12, 1.0, s); var cc := Color(V.nev_cor); lua.light_energy = V.lua_e * V.lua_luz * (1.0 - smoothstep(0.0, 0.4, s)); lua.light_color = V.lua_cor; lua.visible = lua.light_energy > 0.01; lua.light_volumetric_fog_energy = V.nev_lua
	var alt := deg_to_rad(lerpf(sol_alto.x, sol_alto.y, s)); var sd := (sol_az * cos(alt) + Vector3.UP * sin(alt)).normalized(); var luz_alt := maxf(alt, deg_to_rad(5.0)); sol.basis = Basis.looking_at(-(sol_az * cos(luz_alt) + Vector3.UP * sin(luz_alt)).normalized()); sol.light_energy = V.sol_e * s_luz; sol.light_color = V.sol_cor; sol.visible = s > 0.12; sol.light_volumetric_fog_energy = V.nev_sol; _cortina.visible = dossel and sol.visible; _copa.visible = dossel and lua.visible
	recorte.light_energy = V.rec_e; recorte.light_color = V.rec_cor
	for k: String in CORES_CEU: _p(["ceu"], k, V[k])
	_p(["ceu"], "sol_dir", sd); _p(["ceu"], "sol", smoothstep(0.0, 1.0, s)); _p(["ceu"], "energia", V.ceu_e); amb.glow_intensity = lerpf(V.get("brilho", 0.55), V.get("brilho_sol", 0.20), smoothstep(0.2, 0.9, s)); _p(["copa", "ar", "longe", "feixe"], "copa_corte", V.corte)
	amb.ambient_light_energy = V.amb_e * (1.25 if _q == 0 else 1.0); amb.fog_light_color = (V.horizonte as Color).lerp(V.meio, 0.45 if _q == 0 else 0.0); amb.fog_aerial_perspective = 0.45 if _q == 0 else 0.85; _p(["ceu"], "veu", 1.0 if _q == 0 else 0.0); amb.fog_density = V.longe_d * (1.0 - 0.5 * _acima) * (V.get("leve_f", 2.2) if _q == 0 else 1.0); amb.fog_height = 1.0; amb.fog_height_density = 0.02 if _q == 0 else 0.0
	amb.volumetric_fog_density = V.nev_d * 0.38; _p(["nevoa"], "geral", V.nev_d * 0.62); amb.volumetric_fog_albedo = cc; amb.volumetric_fog_ambient_inject = V.nev_amb
	_p(["nevoa"], "baixa", V.baixa); _p(["nevoa"], "cor", cc); _p(["nevoa"], "flor_e", V.flor_e); _p(["banco"], "cor", Color(V.horizonte) * 1.15); _p(["banco"], "dens", clampf(V.baixa * 9.0, 0.0, 0.9)); _p(["feixe"], "luz_cor", V.lua_cor); _p(["feixe"], "forca", lua.light_energy * (0.16 if _q == 0 else 0.030) * (1.0 if dossel else 0.0))
	var nf := _flor_pos.size(); var fl := PackedVector4Array(); fl.resize(5)
	for i in nf: var ac := _acesa(i, p); fl[i] = Vector4(_flor_pos[i].x, _flor_pos[i].y, _flor_pos[i].z, ac); _luzes[i].light_energy = 1.5 * ac * V.flor_e; _luzes[i].visible = ac > 0.01; _halos[i].visible = _q == 0 and ac > 0.01; (_halos[i].mesh.material as StandardMaterial3D).albedo_color = Color(1.0, 0.62, 0.22) * minf(0.26 * ac * V.flor_e, 0.8)
	_p(["nevoa"], "flores", fl); _p(["ar", "longe"], "polen", V.polen); _brilhos.visible = V.polen > 0.02; _p(["ar", "longe"], "vida", V.ar); _p(["ar", "longe", "feixe"], "apaga", V.nev_d * 1.1 + V.longe_d * 0.6); _p(["ar", "longe"], "luz_cor", (V.lua_cor as Color).lerp(V.sol_cor, s)); _p(["ar", "longe"], "luz_e", lerpf(lua.light_energy * 0.45, 0.8, s)); _p(["ar", "longe"], "luz_dir", lua_luz.normalized() if s < 0.4 else sd); _p(["ar", "longe"], "copa_vale", (1.0 - smoothstep(0.25, 0.4, s)) if dossel else 0.0); _p(["ar", "longe"], "fundo_cor", V.horizonte)
	amb.adjustment_contrast = V.contr; amb.adjustment_saturation = V.sat
	for k: String in ["vinheta", "fecha", "grao"]: _p(["lente"], k, V[k])
	for k: String in ["tom_sombra", "tom_luz"]: var c: Color = V[k]; _p(["lente"], k, Vector3(c.r, c.g, c.b))
	_mistura_mais(p, a, s, sd); _espelhos = -1; _sujo = false
func _acesa(i: int, p: float) -> float: return clampf(float(_flores[i]) if _flores.size() > i else p * _flor_pos.size() - i, 0, 1)
func _mistura_mais(_p_: float, _a: float, _s: float, _sd: Vector3) -> void: pass
## manda para a água ou para as nuvens as cores do céu de agora
func _espelha(m: ShaderMaterial) -> void:
	for k: String in CORES_CEU: m.set_shader_parameter(k, V[k])
	m.set_shader_parameter("energia", V.ceu_e); m.set_shader_parameter("lua_dir", lua_vista.normalized())
func mostrar(j: Dictionary, dt: float) -> void:
	super(j, dt); if not is_inside_tree(): return
	var e := get_tree().get_nodes_in_group("espelha_ceu"); if e.size() == _espelhos: return
	_espelhos = e.size(); for g: Node in e: if g is GeometryInstance3D and (g as GeometryInstance3D).material_override is ShaderMaterial: _espelha((g as GeometryInstance3D).material_override)
func acima(v: float) -> void: super(v)
