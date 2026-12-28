class_name Clima
extends Node3D
## Fotografia de Lumeeiro: luar em contraluz furando a copa, névoa, céu, lente, ar vivo e foto grande.
## Uso: montar(cam) uma vez; mostrar(j, dt) todo quadro; progresso, ameaca e amanhecer recebem o alvo 0..1 (a passagem é suavizada aqui dentro).
const COPA_Y := 88.0; const MEIO := 288.0
const LUA := Vector3(0.2, 0.62, -0.76); const LUA_VISTA := Vector3(0.235, 0.44, -0.87)   # a luz vem um pouco mais alta que o disco: trapaça de cinema
const SOL_AZ := Vector3(0.766, 0.0, -0.643)
## Cada linha é um botão da mesa de luz; colunas: noite fechada, meio do caminho (0,4), mata acesa, ameaça, amanhecer
const TAB := {
	"lua_e": [2.1, 2.0, 1.7, 0.75, 0.0], "lua_cor": [Color(0.70, 0.87, 0.96), Color(0.74, 0.87, 0.95), Color(0.80, 0.88, 0.95), Color(0.76, 0.82, 0.85), Color(0.8, 0.85, 1.0)],
	"sol_e": [0.0, 0.0, 0.0, 0.0, 5.4], "sol_cor": [Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1.0, 0.74, 0.44)],
	"horizonte": [Color(0.20, 0.37, 0.40), Color(0.22, 0.39, 0.40), Color(0.29, 0.41, 0.39), Color(0.32, 0.39, 0.44), Color(0.78, 0.67, 0.58)],
	"meio": [Color(0.12, 0.25, 0.30), Color(0.14, 0.27, 0.31), Color(0.17, 0.29, 0.32), Color(0.19, 0.25, 0.29), Color(0.55, 0.59, 0.71)],
	"zenite": [Color(0.04, 0.09, 0.16), Color(0.05, 0.10, 0.17), Color(0.06, 0.11, 0.18), Color(0.07, 0.09, 0.11), Color(0.36, 0.48, 0.71)],
	"chao": [Color(0.05, 0.09, 0.09), Color(0.08, 0.11, 0.09), Color(0.21, 0.17, 0.09), Color(0.08, 0.11, 0.13), Color(0.18, 0.17, 0.19)],
	"halo": [1.0, 1.0, 0.8, 0.45, 0.0], "estrelas": [1.0, 1.0, 0.9, 0.0, 0.0], "nuvens": [0.45, 0.4, 0.35, 1.0, 0.55], "quente": [0.0, 0.03, 0.06, 0.0, 0.03], "ceu_e": [1.0, 1.0, 1.0, 0.8, 1.0],
	"amb_e": [1.15, 1.20, 1.30, 1.25, 0.95], "corte": [0.34, 0.32, 0.30, 0.44, 0.22],
	"nev_d": [0.0070, 0.0066, 0.0060, 0.0165, 0.0058], "nev_cor": [Color(0.80, 0.95, 0.92), Color(0.82, 0.94, 0.90), Color(0.88, 0.93, 0.86), Color(0.76, 0.85, 0.93), Color(1.0, 0.94, 0.80)], "nev_amb": [0.40, 0.40, 0.40, 0.75, 0.26], "nev_lua": [0.75, 0.75, 0.70, 0.40, 0.0], "nev_sol": [0.0, 0.0, 0.0, 0.0, 1.0],
	"baixa": [0.045, 0.040, 0.036, 0.070, 0.045], "longe_d": [0.0050, 0.0045, 0.0040, 0.0110, 0.0050],
	"rec_e": [0.32, 0.36, 0.60, 0.26, 0.12], "rec_cor": [Color(0.55, 0.80, 0.95), Color(0.70, 0.82, 0.85), Color(1.0, 0.80, 0.50), Color(0.62, 0.74, 0.85), Color(1.0, 0.78, 0.55)],
	"flor_e": [1.2, 1.7, 3.2, 0.3, 0.4], "polen": [0.03, 0.45, 1.0, 0.0, 0.6], "ar": [1.0, 1.0, 1.0, 0.35, 1.0],
	"expo": [1.24, 1.25, 1.27, 1.50, 0.98], "contr": [1.15, 1.16, 1.15, 1.17, 1.22], "sat": [1.10, 1.18, 1.26, 0.55, 1.15],
	"vinheta": [0.34, 0.32, 0.28, 0.62, 0.20], "fecha": [0.0, 0.0, 0.0, 1.0, 0.0], "grao": [0.014, 0.012, 0.010, 0.032, 0.008], "tom_sombra": [Color(0.0, 0.006, 0.010), Color(0.001, 0.006, 0.009), Color(0.003, 0.007, 0.008), Color(0.002, 0.007, 0.012), Color(0.010, 0.007, 0.014)], "tom_luz": [Color(0.97, 1.0, 1.0), Color(1.0, 1.0, 0.98), Color(1.04, 1.0, 0.93), Color(0.97, 1.0, 1.02), Color(1.05, 1.0, 0.94)],
}
var amb := Environment.new(); var lua := DirectionalLight3D.new(); var sol := DirectionalLight3D.new(); var recorte := DirectionalLight3D.new(); var lente := CameraAttributesPractical.new()
var V := {}; var t := 0.0; var _acima := 0.0; var brilho_tela := 1.0  # ajuste do jogador
var _cam: Camera3D; var _q := 1; var _escala := 1.0; var _novo := true; var _sujo := true; var _alvo := Vector3.ZERO; var _agora := Vector3.ZERO  # x progresso, y ameaça, z sol
var _m := {}; var _luzes: Array[OmniLight3D] = []; var _claroes: Array = []; var _halos: Array[MeshInstance3D] = []; var _flores: Array = []; var _flor_pos: Array[Vector3] = []; var _ar: MultiMeshInstance3D; var _brilhos: MultiMeshInstance3D; var _folhas: MultiMeshInstance3D; var _feixes: MultiMeshInstance3D; var _bancos: MultiMeshInstance3D; var _copa: MeshInstance3D; var _cortina: MeshInstance3D; var _nevoa: FogVolume; var _tela: ColorRect
var _cam_ant := Vector3.INF; var _vel := Vector3.ZERO; var _deriva := Vector3.ZERO; var _pupila := 0.0; var _passa := -1.0; var _prox := 0.0; var _ave_dir := Vector2(0.8, 0.6); var _foco := -1.0; var _abre := 0.0; var _ceu_t := 0.0; var _h := {}; var _vz := 0.0; var _rnd := RandomNumberGenerator.new()

func _sh(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/clima_%s.gdshader" % n); _m[n] = m; return m
func _p(nomes: Array, chave: String, v: Variant) -> void: for n: String in nomes: (_m[n] as ShaderMaterial).set_shader_parameter(chave, v)
static func na_copa(p: Vector3) -> Vector2: return Vector2(p.x, p.z) + Vector2(LUA.x, LUA.z) / LUA.y * maxf(COPA_Y - p.y, 0.0)

func montar(cam: Camera3D) -> void:
	_cam = cam; _rnd.seed = 9; var copa: Texture2D = load("res://assets/texturas/clima_copa.png"); var ruido: Texture2D = load("res://assets/texturas/clima_ruido.png"); var ave: Texture2D = load("res://assets/texturas/clima_urutau.png")
	for n in ["ceu", "copa", "cortina", "nevoa", "ar", "folha", "feixe", "banco", "lente"]: _sh(n)
	_m["longe"] = _m.ar.duplicate()
	var relevo := _relevo(); _p(["ceu", "copa", "cortina", "ar", "longe", "feixe"], "copa_tex", copa); _p(["ceu", "copa", "ar", "longe", "feixe"], "urutau_tex", ave); _p(["ceu", "nevoa", "feixe", "banco"], "ruido_tex", ruido); _p(["nevoa", "banco"], "relevo_tex", relevo)
	var ab := PackedVector4Array(); for f in Mapa.FLORES: var a := na_copa(Vector3(f.x, Mapa.altura(f.x, f.y) + 5.0, f.y)); ab.append(Vector4(a.x, a.y, 19.0, 0.95)); _flor_pos.append(Vector3(f.x, Mapa.altura(f.x, f.y) + 8.0, f.y))
	var ini := na_copa(Vector3(Mapa.INICIO.x, 3.0, Mapa.INICIO.y)); ab.append(Vector4(ini.x, ini.y, 17.0, 0.8)); ab.append(Vector4.ZERO); ab.append(Vector4.ZERO); _p(["ceu", "copa", "ar", "longe", "feixe"], "copa_abertas", ab)
	# céu e ambiente
	var ceu := Sky.new(); ceu.sky_material = _m.ceu; ceu.process_mode = Sky.PROCESS_MODE_REALTIME; ceu.radiance_size = Sky.RADIANCE_SIZE_256; _p(["ceu"], "lua_dir", LUA_VISTA.normalized())
	amb.background_mode = Environment.BG_SKY; amb.sky = ceu; amb.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; amb.ambient_light_sky_contribution = 1.0; amb.reflected_light_source = Environment.REFLECTION_SOURCE_SKY
	amb.tonemap_mode = Environment.TONE_MAPPER_AGX; amb.tonemap_white = 6.0
	amb.fog_enabled = true; amb.fog_mode = Environment.FOG_MODE_EXPONENTIAL; amb.fog_aerial_perspective = 0.85; amb.fog_sky_affect = 0.45; amb.fog_sun_scatter = 0.0; amb.fog_light_energy = 1.0
	amb.volumetric_fog_length = 150.0; amb.volumetric_fog_detail_spread = 1.7; amb.volumetric_fog_anisotropy = 0.55; amb.volumetric_fog_sky_affect = 0.8; amb.volumetric_fog_temporal_reprojection_enabled = true; amb.volumetric_fog_temporal_reprojection_amount = 0.88
	amb.glow_enabled = true; amb.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE; amb.glow_hdr_threshold = 1.15; amb.glow_hdr_scale = 2.0; amb.glow_hdr_luminance_cap = 9.0; amb.glow_bloom = 0.0; amb.glow_intensity = 0.55; amb.glow_strength = 1.0; amb.glow_normalized = true
	var niveis := [0.0, 0.6, 1.0, 0.9, 0.7, 0.45, 0.25]; for i in 7: amb.set_glow_level(i, niveis[i])
	amb.ssao_radius = 2.2; amb.ssao_intensity = 2.2; amb.ssao_power = 1.6; amb.ssao_detail = 0.6; amb.ssao_light_affect = 0.12; amb.ssil_radius = 7.0; amb.ssil_intensity = 1.3; amb.ssil_sharpness = 0.95; amb.adjustment_enabled = true
	var guarda := Compositor.new(); guarda.compositor_effects = [GuardaTela.new()]; var w := WorldEnvironment.new(); w.compositor = guarda; w.environment = amb; w.camera_attributes = lente; add_child(w); cam.attributes = lente
	# luzes
	for l: DirectionalLight3D in [lua, sol, recorte]: add_child(l); l.shadow_enabled = l != recorte; l.directional_shadow_fade_start = 0.86; l.directional_shadow_pancake_size = 40.0; l.shadow_bias = 0.06; l.shadow_normal_bias = 1.4; l.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	lua.basis = Basis.looking_at(-LUA.normalized()); recorte.light_volumetric_fog_energy = 0.0; recorte.light_specular = 0.7; sol.visible = false
	for i in 5: var l := OmniLight3D.new(); l.position = _flor_pos[i] + Vector3.UP * 3.0; l.omni_range = 78.0; l.omni_attenuation = 1.25; l.light_color = Color(1.0, 0.72, 0.33); l.light_specular = 0.25; l.light_volumetric_fog_energy = 0.40; l.visible = false; add_child(l); _luzes.append(l)
	for i in 4: var l := OmniLight3D.new(); l.visible = false; l.light_volumetric_fog_energy = 2.2; l.omni_attenuation = 1.1; add_child(l); _claroes.append([l, 0.0, 1.0])
	# copa e cortina só de sombra, névoa
	var pm := PlaneMesh.new(); pm.size = Vector2(1100, 1100); pm.subdivide_width = 54; pm.subdivide_depth = 54; _copa = _so_sombra(pm, _m.copa); _copa.position.y = COPA_Y
	var pc := PlaneMesh.new(); pc.orientation = PlaneMesh.FACE_Z; pc.size = Vector2(760, 260); pc.subdivide_width = 38; pc.subdivide_depth = 13; _cortina = _so_sombra(pc, _m.cortina); _cortina.transform = Transform3D(Basis.looking_at(SOL_AZ), SOL_AZ * 305.0 + Vector3.UP * 60.0); _cortina.visible = false
	_nevoa = FogVolume.new(); _nevoa.shape = RenderingServer.FOG_VOLUME_SHAPE_WORLD; _nevoa.material = _m.nevoa; add_child(_nevoa); _p(["nevoa", "banco"], "meio_lado", MEIO)
	# ar vivo, folhas, feixes e bancos
	var qm := QuadMesh.new(); qm.size = Vector2.ONE; _ar = _enxame(qm, _m.ar, 4200, func(i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 2.0 if i % 40 == 7 else (1.0 if i % 9 < 2 else 0.0)))
	_p(["ar"], "caixa", 32.0); _p(["longe"], "caixa", 150.0); _p(["longe"], "grande", 9.0); _p(["longe"], "lente", 0.0035); _brilhos = _enxame(qm, _m.longe, 900, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 1.0))
	var fm := PlaneMesh.new(); fm.size = Vector2(1.9, 3.4); fm.subdivide_width = 5; fm.subdivide_depth = 7; _folhas = _enxame(fm, _m.folha, 18, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 0))
	var furos := _furos(copa); _feixes = _enxame(qm, _m.feixe, furos.size(), func(i: int) -> Color: return Color(furos[i][1], _rnd.randf(), furos[i][2], 0)); for i in furos.size(): _feixes.multimesh.set_instance_transform(i, Transform3D(Basis(), furos[i][0]))
	var gt := GradientTexture2D.new(); gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(0.5, 0.0); gt.gradient = Gradient.new(); gt.gradient.offsets = PackedFloat32Array([0.0, 0.12, 0.35, 0.65, 1.0]); gt.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.2), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0)])
	for i in 5: var hm := StandardMaterial3D.new(); hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; hm.albedo_texture = gt; hm.disable_fog = true; hm.proximity_fade_enabled = true; hm.proximity_fade_distance = 9.0; hm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; hm.distance_fade_min_distance = 5.0; hm.distance_fade_max_distance = 30.0; var hq := QuadMesh.new(); hq.size = Vector2.ONE * 74.0; hq.material = hm; var hi := MeshInstance3D.new(); hi.mesh = hq; hi.position = _flor_pos[i]; hi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(hi); _halos.append(hi)  # halo âmbar da qualidade 0
	_p(["feixe", "ar", "longe"], "luz_dir", LUA.normalized()); _bancos = _enxame(qm, _m.banco, 90, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), _rnd.randf()))
	# lente e película, por cima do 3D e por baixo de qualquer interface
	var cl := CanvasLayer.new(); cl.layer = -100; add_child(cl); _tela = ColorRect.new(); _tela.material = _m.lente; _tela.set_anchors_preset(Control.PRESET_FULL_RECT); _tela.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(_tela)
	qualidade(_q); _mistura()

func _so_sombra(mesh: Mesh, mat: Material) -> MeshInstance3D: var m := MeshInstance3D.new(); m.mesh = mesh; m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY; add_child(m); return m
func _enxame(mesh: Mesh, mat: Material, n: int, semente: Callable) -> MultiMeshInstance3D:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = true; mm.mesh = mesh; mm.instance_count = n
	for i in n: mm.set_instance_transform(i, Transform3D()); mm.set_instance_custom_data(i, semente.call(i)); mm.set_instance_color(i, Color(_rnd.randf(), _rnd.randf(), _rnd.randf()))
	mm.custom_aabb = AABB(Vector3.ONE * -2000.0, Vector3.ONE * 4000.0); var m := MultiMeshInstance3D.new(); m.multimesh = mm; m.material_override = mat; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.gi_mode = GeometryInstance3D.GI_MODE_DISABLED; add_child(m); return m
func _relevo() -> ImageTexture:  # altura e altura média ao redor: diz à névoa onde é baixada
	var n := 144; var im := Image.create_empty(n, n, false, Image.FORMAT_RGF); var hs := PackedFloat32Array(); hs.resize(n * n)
	for y in n: for x in n: hs[y * n + x] = Mapa.altura((x + 0.5) / n * MEIO * 2.0 - MEIO, (y + 0.5) / n * MEIO * 2.0 - MEIO)
	var viz: Array[Vector2i] = [Vector2i(-6, 0), Vector2i(6, 0), Vector2i(0, -6), Vector2i(0, 6), Vector2i(-4, -4), Vector2i(4, 4), Vector2i(-4, 4), Vector2i(4, -4)]
	for y in n:
		for x in n:
			var s := 0.0
			for d in viz: s += hs[clampi(y + d.y, 0, n - 1) * n + clampi(x + d.x, 0, n - 1)]
			im.set_pixel(x, y, Color(hs[y * n + x], s / 8.0, 0))
	return ImageTexture.create_from_image(im)
func _furos(copa: Texture2D) -> Array:  # onde o luar chega ao chão: feixes nos furos grandes da copa e nas clareiras
	var o: Array = []; for f in Mapa.FLORES: o.append([Vector3(f.x, Mapa.altura(f.x, f.y), f.y), 13.0, 0.8])
	o.append([Vector3(Mapa.INICIO.x, 0, Mapa.INICIO.y), 10.0, 0.8]); var im := copa.get_image(); if im.is_compressed(): im.decompress()
	var n := im.get_width()
	for i in 2600:
		if o.size() >= 64: break
		var p := Vector2.from_angle(_rnd.randf() * TAU) * sqrt(_rnd.randf()) * 235.0; var c := Vector3(p.x, Mapa.altura(p.x, p.y), p.y); var q := na_copa(c); var luz := 0.0
		for d: Vector2 in [Vector2.ZERO, Vector2(4, 0), Vector2(-4, 0), Vector2(0, 4), Vector2(0, -4)]: var u := (q + d) / 190.0; luz += 0.2 if im.get_pixel(int(fposmod(u.x, 1.0) * n), int(fposmod(u.y, 1.0) * n)).r > 0.36 else 0.0
		if luz < 0.75 or o.any(func(a: Array) -> bool: return (a[0] as Vector3).distance_to(c) < 13.0) or p.length() < 34.0: continue
		o.append([c, _rnd.randf_range(4.0, 8.5), _rnd.randf_range(0.45, 0.9)])
	return o

func progresso(v: float) -> void: _alvo.x = clampf(v, 0, 1); _agora.x = _alvo.x if _novo else _agora.x; _sujo = true
func ameaca(v: float) -> void: _alvo.y = clampf(v, 0, 1); _agora.y = _alvo.y if _novo else _agora.y; _sujo = true
func amanhecer(v: float) -> void: _alvo.z = clampf(v, 0, 1); _agora.z = _alvo.z if _novo else _agora.z; _sujo = true
## Quanto cada flor está acesa (5 valores 0..1). Sem isto, supõe a ordem de Mapa.FLORES a partir do progresso.
func flores(lista: Array) -> void: _flores = lista; _sujo = true
## Foco da lente em unidades; abertura 0..1. foco(-1) volta ao automático do jogo (tudo nítido até ~70).
func foco(dist: float, abertura := 0.5) -> void: _foco = dist; _abre = abertura; _aplica_foco(lente, 1.0)
## pula a passagem suave: usado nos cortes de cena
func ja() -> void: _agora = _alvo; _sujo = true
## 0 debaixo da copa .. 1 acima dela: some o dossel do céu e a névoa abre
func acima(v: float) -> void: if absf(v - _acima) > 0.004: _acima = v; _sujo = true; _p(["ceu"], "dossel", 1.0 - v)
## Clarão curto de explosão ou de luz: ilumina o ar e fecha a pupila por um instante.
func clarao(pos: Vector3, cor := Color(1, 0.7, 0.3), forca := 1.0) -> void:
	var melhor: Array = _claroes[0]; for c: Array in _claroes: if c[1] < melhor[1]: melhor = c
	melhor[1] = 1.0; melhor[2] = forca; var l: OmniLight3D = melhor[0]; l.position = pos; l.light_color = cor; l.omni_range = 16.0 + 14.0 * forca; l.visible = true; _pupila = minf(_pupila, -0.16 * forca)

func _mistura() -> void:
	var p := _agora.x; var a := smoothstep(0.0, 1.0, _agora.y); var s := _agora.z
	for k: String in TAB: var c: Array = TAB[k]; var v: Variant = lerp(c[0], c[1], p / 0.4) if p < 0.4 else lerp(c[1], c[2], (p - 0.4) / 0.6); V[k] = lerp(lerp(v, c[3], a), c[4], smoothstep(0.0, 1.0, s))
	var s_luz := smoothstep(0.12, 1.0, s); var cc := Color(V.nev_cor)
	lua.light_energy = V.lua_e * (1.0 - smoothstep(0.0, 0.4, s)); lua.light_color = V.lua_cor; lua.visible = lua.light_energy > 0.01; lua.light_volumetric_fog_energy = V.nev_lua
	var alt := deg_to_rad(lerpf(6.0, 17.0, s)); var sd := (SOL_AZ * cos(alt) + Vector3.UP * sin(alt)).normalized(); sol.basis = Basis.looking_at(-sd); sol.light_energy = V.sol_e * s_luz; sol.light_color = V.sol_cor; sol.visible = s > 0.12; sol.light_volumetric_fog_energy = V.nev_sol; _cortina.visible = sol.visible; _copa.visible = lua.visible
	recorte.light_energy = V.rec_e; recorte.light_color = V.rec_cor
	for k: String in ["horizonte", "meio", "zenite", "chao", "halo", "estrelas", "nuvens", "quente", "lua_e", "lua_cor", "sol_cor"]: _p(["ceu"], k, V[k])
	_p(["ceu"], "sol_dir", sd); _p(["ceu"], "sol", smoothstep(0.0, 1.0, s)); _p(["ceu"], "energia", V.ceu_e * (1.0 - 0.38 * _acima * smoothstep(0.3, 1.0, s))); amb.glow_intensity = lerpf(0.55, 0.20, smoothstep(0.2, 0.9, s)); _p(["ceu", "copa", "ar", "longe", "feixe"], "copa_corte", V.corte)
	amb.ambient_light_energy = V.amb_e * (1.25 if _q == 0 else 1.0); amb.fog_light_color = (V.horizonte as Color).lerp(V.meio, 0.45 if _q == 0 else 0.0); amb.fog_aerial_perspective = 0.45 if _q == 0 else 0.85; _p(["ceu"], "veu", 1.0 if _q == 0 else 0.0); amb.fog_density = V.longe_d * (1.0 - 0.5 * _acima) * (2.2 if _q == 0 else 1.0); amb.fog_height = 1.0; amb.fog_height_density = 0.02 if _q == 0 else 0.0
	amb.volumetric_fog_density = V.nev_d * 0.38; _p(["nevoa"], "geral", V.nev_d * 0.62); amb.volumetric_fog_albedo = cc; amb.volumetric_fog_ambient_inject = V.nev_amb
	_p(["nevoa"], "baixa", V.baixa); _p(["nevoa"], "cor", cc); _p(["nevoa"], "flor_e", V.flor_e); _p(["banco"], "cor", Color(V.horizonte) * 1.15); _p(["banco"], "dens", clampf(V.baixa * 9.0, 0.0, 0.9)); _p(["feixe"], "luz_cor", V.lua_cor); _p(["feixe"], "forca", lua.light_energy * (0.16 if _q == 0 else 0.030))
	var fl := PackedVector4Array(); for i in 5: var ac := clampf(float(_flores[i]) if _flores.size() > i else p * 5.0 - i, 0, 1); fl.append(Vector4(_flor_pos[i].x, _flor_pos[i].y, _flor_pos[i].z, ac)); _luzes[i].light_energy = 1.5 * ac * V.flor_e; _luzes[i].visible = ac > 0.01; _halos[i].visible = _q == 0 and ac > 0.01; (_halos[i].mesh.material as StandardMaterial3D).albedo_color = Color(1.0, 0.62, 0.22) * minf(0.26 * ac * V.flor_e, 0.8)
	_p(["nevoa"], "flores", fl); _p(["ar", "longe"], "polen", V.polen); _brilhos.visible = V.polen > 0.02; _p(["ar", "longe"], "vida", V.ar); _p(["ar", "longe", "feixe"], "apaga", V.nev_d * 1.1 + V.longe_d * 0.6); _p(["ar", "longe"], "luz_cor", (V.lua_cor as Color).lerp(V.sol_cor, s)); _p(["ar", "longe"], "luz_e", lerpf(lua.light_energy * 0.45, 0.8, s)); _p(["ar", "longe"], "luz_dir", LUA.normalized() if s < 0.4 else sd); _p(["ar", "longe"], "copa_vale", 1.0 - smoothstep(0.25, 0.4, s)); _p(["ar", "longe"], "fundo_cor", V.horizonte)
	amb.adjustment_contrast = V.contr; amb.adjustment_saturation = V.sat
	for k: String in ["vinheta", "fecha", "grao"]: _p(["lente"], k, V[k])
	for k: String in ["tom_sombra", "tom_luz"]: var c: Color = V[k]; _p(["lente"], k, Vector3(c.r, c.g, c.b))
	_sujo = false

func mostrar(j: Dictionary, dt: float) -> void:
	_novo = false; t += dt; _h = j.get("h", {}); var ct: Transform3D = j.get("cam", _cam.global_transform); var antes := _agora
	_agora.x = lerpf(_agora.x, _alvo.x, 1.0 - exp(-dt / 0.9)); _agora.y = lerpf(_agora.y, _alvo.y, 1.0 - exp(-dt / 0.55)); _agora.z = lerpf(_agora.z, _alvo.z, 1.0 - exp(-dt / 0.6))
	if _sujo or antes.distance_to(_agora) > 0.0004: _mistura()
	# velocidade da câmera: grãos viram riscos
	if _cam_ant != Vector3.INF and dt > 0.0: var v := (ct.origin - _cam_ant) / dt; _vel = _vel.lerp(v if v.length() < 130.0 else Vector3.ZERO, 1.0 - exp(-dt * 14.0))
	_cam_ant = ct.origin; _deriva += Vector3(0.55, -0.10, 0.22) * dt; var brilho := float(_h.get("brilho", 0.0)); var hp: Vector3 = _h.get("pos", ct.origin); var veloz := clampf((_vel.length() - 19.0) / 26.0, 0.0, 1.0); _vz = lerpf(_vz, maxf(veloz, float(_h.get("investida", 0.0)) * 0.8), 1.0 - exp(-dt * 7.0))
	_p(["ar", "longe"], "t", t); _p(["ar", "longe"], "deriva", _deriva); _p(["ar", "longe"], "cam_vel", _vel); _p(["ar", "longe"], "obturador", lerpf(0.012, 0.03, _vz)); _p(["ar", "longe"], "heroi", hp); _p(["ar", "longe"], "heroi_e", brilho); _p(["ar", "longe"], "foco", _foco if _foco > 0.0 else maxf(4.0, ct.origin.distance_to(hp) + 1.5)); _p(["folha", "feixe", "banco", "cortina"], "t", t); _p(["nevoa"], "vento", t); _p(["nevoa"], "cam", ct.origin); _p(["copa", "ar", "longe", "feixe"], "copa_t", t)
	# recorte de cinema: um fio de luz sempre por trás do assunto
	var f := -ct.basis.z; f.y = 0.0; f = f.normalized() if f.length() > 0.05 else Vector3.FORWARD; var quer := Basis.looking_at((-f * 0.75 + Vector3.DOWN * 0.66).normalized()); recorte.basis = quer if t <= dt * 1.5 else recorte.basis.orthonormalized().slerp(quer, 1.0 - exp(-dt * 1.6))
	# o Urutau passa na frente da lua
	_prox -= dt
	if _passa < 0.0 and _agora.y > 0.45 and _prox <= 0.0 and _agora.z < 0.3: _passa = 0.40 if t < 0.1 else 0.0; _prox = _rnd.randf_range(11.0, 18.0); _ave_dir = Vector2(LUA.z, -LUA.x).normalized().rotated(_rnd.randf_range(-0.5, 0.5)) * (1.0 if _rnd.randf() < 0.5 else -1.0)
	if _passa >= 0.0:
		_passa += dt / 5.2; var k := _passa * 2.0 - 1.0; var forca := smoothstep(0.0, 0.12, _passa) * smoothstep(1.0, 0.88, _passa); var c := na_copa(ct.origin) + _ave_dir * k * 230.0; _p(["ceu", "copa", "ar", "longe", "feixe"], "copa_ave", Vector4(c.x, c.y, 84.0, forca)); _p(["ceu", "copa", "ar", "longe", "feixe"], "copa_ave_dir", _ave_dir); _p(["ceu"], "sombra", forca); _p(["ceu"], "sombra_pos", Vector3(k * 11.0 * signf(_ave_dir.x), 0.4 + k * 1.6, 5.2))
		if _passa >= 1.0: _passa = -1.0; _p(["ceu", "copa", "ar", "longe", "feixe"], "copa_ave", Vector4(0, 0, 1, 0)); _p(["ceu"], "sombra", 0.0)
	_ceu_t += dt
	if _ceu_t > (0.4 if _q == 0 else 0.1): _ceu_t = 0.0; _p(["ceu"], "t", t); _p(["ceu"], "copa_t", t)
	# pupila: abre devagar no breu, fecha depressa no clarão; contida em -0,5 a +0,45 EV
	var ev := lerpf(0.42, 0.0, smoothstep(0.0, 0.5, brilho)) * (1.0 - 0.5 * _agora.y) * (1.0 - _agora.z) - 0.45 * float(_h.get("nova", 0.0)); _pupila = clampf(lerpf(_pupila, ev, 1.0 - exp(-dt * (6.0 if ev < _pupila else 0.7))), -0.5, 0.45); amb.tonemap_exposure = V.expo * pow(2.0, _pupila) * brilho_tela
	for c: Array in _claroes: if c[1] > 0.0: c[1] = maxf(0.0, c[1] - dt * 3.2); (c[0] as OmniLight3D).light_energy = 9.0 * float(c[2]) * pow(c[1], 2.4); (c[0] as OmniLight3D).visible = c[1] > 0.0
	_p(["lente"], "veloz", _vz if _q > 0 else 0.0); _p(["lente"], "semente", fmod(t * 61.0, 97.0)); amb.volumetric_fog_temporal_reprojection_amount = lerpf(0.90, 0.80, _vz)
	var vp := _cam.get_viewport(); if vp: _p(["lente"], "grao_px", maxf(1.0, round(vp.get_visible_rect().size.y * vp.get_final_transform().get_scale().y / 1300.0)))

func _aplica_foco(l: CameraAttributesPractical, k: float) -> void:  # k: altura da imagem / 1080 (o borrão do Godot é em pixels)
	var perto := _foco > 0.0; l.dof_blur_far_enabled = perto or _q == 2; l.dof_blur_near_enabled = perto
	var d := _foco if perto else 62.0; l.dof_blur_far_distance = d * (1.12 if perto else 1.0) + (0.6 if perto else 0.0); l.dof_blur_far_transition = maxf(1.5, d * 1.8) if perto else 95.0; l.dof_blur_near_distance = d * 0.72; l.dof_blur_near_transition = d * 0.5; var a := lerpf(0.04, 0.16, _abre) if perto else 0.045; l.dof_blur_amount = clampf(a * k, 0.0, 1.0)

func qualidade(n: int) -> void:
	_q = clampi(n, 0, 2); var dados := get_node_or_null("/root/Dados"); _escala = clampf(float(dados.opcoes.get("escala", 1.0)) if dados else 1.0, 0.5, 1.0); var ultra := _q == 2; var rs := RenderingServer
	amb.volumetric_fog_enabled = _q > 0; if _nevoa: _nevoa.visible = _q > 0
	rs.environment_set_volumetric_fog_volume_size([64, 96, 128][_q], [48, 72, 96][_q]); rs.environment_set_volumetric_fog_filter_active(true)
	amb.ssao_enabled = _q > 0; amb.ssil_enabled = false; rs.environment_set_ssao_quality(rs.ENV_SSAO_QUALITY_HIGH if ultra else rs.ENV_SSAO_QUALITY_MEDIUM, true, 0.5, 2, 60, 260); rs.environment_set_ssil_quality(rs.ENV_SSIL_QUALITY_MEDIUM, true, 0.5, 4, 60, 260); rs.environment_glow_set_use_bicubic_upscale(_q > 0)
	rs.camera_attributes_set_dof_blur_bokeh_shape(rs.DOF_BOKEH_CIRCLE if ultra else rs.DOF_BOKEH_HEXAGON); rs.camera_attributes_set_dof_blur_quality(rs.DOF_BLUR_QUALITY_MEDIUM if ultra else rs.DOF_BLUR_QUALITY_LOW, true)
	# medido numa RX 580 (testes/medir_gasto): mapa de 8192 com filtro alto custava de 12 a 36 ms por quadro e a imagem é a mesma; o que o Ultra tem de bonito na sombra é a penumbra, e ela fica
	rs.directional_shadow_atlas_set_size([2048, 4096, 4096][_q], true); rs.directional_soft_shadow_filter_set_quality([rs.SHADOW_QUALITY_SOFT_VERY_LOW, rs.SHADOW_QUALITY_SOFT_LOW, rs.SHADOW_QUALITY_SOFT_LOW][_q]); rs.positional_soft_shadow_filter_set_quality([rs.SHADOW_QUALITY_SOFT_VERY_LOW, rs.SHADOW_QUALITY_SOFT_LOW, rs.SHADOW_QUALITY_SOFT_LOW][_q])
	for l: DirectionalLight3D in [lua, sol]: l.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS if _q == 0 else DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS; l.directional_shadow_max_distance = [110.0, 170.0, 210.0][_q]; l.directional_shadow_blend_splits = ultra; l.directional_shadow_split_1 = 0.24 if _q == 0 else 0.09; l.light_angular_distance = 0.35 if ultra else 0.0; l.shadow_blur = 1.1
	if _ar: _ar.multimesh.visible_instance_count = [800, 2200, 4200][_q]; _brilhos.multimesh.visible_instance_count = [260, 520, 900][_q]; _folhas.multimesh.visible_instance_count = [6, 12, 18][_q]; _bancos.visible = _q == 0; _feixes.visible = true
	if _m.has("lente"): _p(["lente"], "aberra", 0.0022 if ultra else 0.0); _p(["lente"], "passos", 9 if ultra else 5)
	var vp := _cam.get_viewport() if _cam else null
	# 4X com a oclusão ligada deixa blocos pretos de 8x8 na tela em placas AMD (visto numa RX 580, no Breu e nas ondas): com oclusão, sempre 2X, que custa o mesmo e fica igual.
	# Na Copa leve não há oclusão, e as nuvens leem a profundidade: 2X nem toda placa tem, e sem ele a nuvem cobre o chão e o herói
	if vp: vp.msaa_3d = Viewport.MSAA_4X if _q == 0 and Mapa.mundo == Mapa.COPA else Viewport.MSAA_2X; vp.use_taa = false; vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if _q == 0 else Viewport.SCREEN_SPACE_AA_DISABLED; vp.use_debanding = true; vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR if _escala < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR; vp.scaling_3d_scale = _escala; vp.fsr_sharpness = 0.35; vp.positional_shadow_atlas_size = [2048, 4096, 4096][_q]
	_aplica_foco(lente, (vp.get_visible_rect().size.y / 1080.0) if vp else 1.0); _sujo = true

const JUNTA := "shader_type canvas_item; render_mode unshaded; uniform sampler2D peca : filter_linear, repeat_disable; uniform sampler2D com : filter_linear, repeat_disable; uniform sampler2D sem : filter_linear, repeat_disable; uniform mat3 gira; uniform vec2 tela; uniform vec2 tan_m; uniform vec2 tan_p; uniform vec4 cel; uniform vec2 pena; uniform vec2 pluma;\nvoid fragment() { vec2 u = FRAGCOORD.xy / tela; vec3 r = gira * vec3((u.x * 2.0 - 1.0) * tan_m.x, (1.0 - u.y * 2.0) * tan_m.y, -1.0); vec2 q = r.xy / -r.z / tan_p; vec3 k = texture(peca, vec2(q.x, -q.y) * 0.5 + 0.5).rgb; k += max(texture(com, u).rgb - texture(sem, u).rgb, vec3(0.0)); vec2 a = mix(vec2(1.0), smoothstep(cel.xy - pena, cel.xy + pena, u), pluma); COLOR = vec4(k, min(a.x, a.y)); }"
## Fotografa a cena congelada. Até 7680 de largura, em ladrilhos: cada ladrilho é uma câmera girada (não deslocada), o que mantém névoa, sombra e oclusão corretas; a emenda é feita por homografia, com pluma.
func foto(cam: Camera3D, largura: int, distancia := -1.0) -> Image:
	largura = clampi(largura, 320, 7680); var vp := cam.get_viewport(); var asp := vp.get_visible_rect().size; var altura_px := int(round(largura * asp.y / asp.x / 2.0)) * 2; var ss := 2.0 if largura <= 3840 else 1.5; var total := Vector2(largura, altura_px) * ss
	var tm := Vector2.ZERO; tm.y = tan(deg_to_rad(cam.fov) * 0.5); tm.x = tm.y * asp.x / asp.y; var nx := ceili(total.x / 2000.0); var ny := ceili(total.y / 1300.0); var margem := Vector2(72.0, 72.0) / total * 2.0
	var env: Environment = amb.duplicate(); env.volumetric_fog_temporal_reprojection_enabled = false; env.glow_enabled = false; var at: CameraAttributesPractical = lente.duplicate(); var guarda := [_foco, _abre]; if distancia > 0.0: _foco = distancia; _abre = 0.55
	elif _foco <= 0.0: _foco = cam.global_position.distance_to(_h.get("pos", cam.global_position - cam.global_basis.z * 6.0)); _abre = 0.45
	_aplica_foco(at, total.y / 1080.0); _p(["ar", "longe"], "foco", _foco); _p(["ar", "longe"], "cam_vel", Vector3.ZERO); var foco_usado := _foco; _foco = guarda[0]; _abre = guarda[1]; var desl := vp.disable_3d; vp.disable_3d = true
	var sv := SubViewport.new(); sv.world_3d = cam.get_world_3d(); sv.positional_shadow_atlas_size = 8192 if _q == 2 else 4096; sv.msaa_3d = Viewport.MSAA_2X; sv.use_debanding = true; sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS; add_child(sv); var c := Camera3D.new(); c.near = cam.near; c.far = cam.far; c.cull_mask = cam.cull_mask; c.environment = env; c.attributes = at; sv.add_child(c); c.current = true
	var tira := func(tam: Vector2i, base: Basis, fov: float, vezes: int) -> ImageTexture:
		sv.size = tam; c.global_transform = Transform3D(base, cam.global_position); c.fov = fov; c.force_update_transform()  # tudo aqui é síncrono: nada de esperar a árvore
		for i in vezes: RenderingServer.force_draw(false, 0.0)
		return ImageTexture.create_from_image(sv.get_texture().get_image())
	var bm := cam.global_basis.orthonormalized()
	# brilho das luzes: medido uma vez no quadro inteiro (com e sem) e somado depois, para não haver degrau entre ladrilhos
	var mini := Vector2i(1280, int(1280.0 * asp.y / asp.x)); _aplica_foco_px(at, foco_usado, mini.y / 1080.0); var sem: ImageTexture = tira.call(mini, bm, cam.fov, 2); env.glow_enabled = true; var com: ImageTexture = tira.call(mini, bm, cam.fov, 1); env.glow_enabled = false
	var final := SubViewport.new(); final.size = Vector2i(largura, altura_px); final.disable_3d = true; final.render_target_update_mode = SubViewport.UPDATE_DISABLED; add_child(final); var sh := Shader.new(); sh.code = JUNTA; var tela2 := final.find_world_2d().canvas; var itens: Array[RID] = []; var guarda_mat: Array = [];
	var poe := func(r: Rect2, m: ShaderMaterial) -> void:
		var ci := RenderingServer.canvas_item_create(); RenderingServer.canvas_item_set_parent(ci, tela2); RenderingServer.canvas_item_set_material(ci, m.get_rid()); RenderingServer.canvas_item_set_draw_index(ci, itens.size()); RenderingServer.canvas_item_add_rect(ci, r, Color.WHITE); itens.append(ci); guarda_mat.append(m)
	_aplica_foco_px(at, foco_usado, total.y / 1080.0)
	for iy in ny: for ix in nx:
		var a := Vector2(float(ix) / nx, float(iy) / ny); var b := Vector2(float(ix + 1) / nx, float(iy + 1) / ny); var m := (a + b) * 0.5; var raio := func(u: Vector2) -> Vector3: return Vector3((u.x * 2.0 - 1.0) * tm.x, (1.0 - u.y * 2.0) * tm.y, -1.0)
		var eixo: Vector3 = (raio.call(m) as Vector3).normalized(); var bl := Basis.looking_at(eixo, Vector3.UP); var tp := Vector2.ZERO
		for u: Vector2 in [a - margem, b + margem, Vector2(a.x - margem.x, b.y + margem.y), Vector2(b.x + margem.x, a.y - margem.y), Vector2(m.x, a.y - margem.y), Vector2(m.x, b.y + margem.y)]: var r: Vector3 = bl.inverse() * (raio.call(u) as Vector3); tp = tp.max(Vector2(absf(r.x / r.z), absf(r.y / r.z)))
		var dens := total.y / (2.0 * tm.y) / absf(eixo.z); var tam := Vector2i((tp * 2.0 * dens).ceil()).clampi(64, 4096); var tex: ImageTexture = tira.call(tam, bm * bl, rad_to_deg(atan(tp.y)) * 2.0, 1); tp.x = tp.y * tam.x / float(tam.y)
		var mat := ShaderMaterial.new(); mat.shader = sh; for par: Array in [["peca", tex], ["com", com], ["sem", sem], ["gira", bl.inverse()], ["tela", Vector2(final.size)], ["tan_m", tm], ["tan_p", tp], ["cel", Vector4(a.x, a.y, b.x, b.y)], ["pena", margem * 0.8], ["pluma", Vector2(float(ix > 0), float(iy > 0))]]: mat.set_shader_parameter(par[0], par[1])
		poe.call(Rect2(((a - margem * 0.8) * Vector2(final.size)).floor(), ((b - a + margem * 1.6) * Vector2(final.size)).ceil()), mat)
	var fm: ShaderMaterial = _m.lente.duplicate(); fm.set_shader_parameter("veloz", 0.0); fm.set_shader_parameter("grao_px", maxf(1.0, round(largura / 2300.0))); poe.call(Rect2(Vector2.ZERO, Vector2(final.size)), fm)
	sv.render_target_update_mode = SubViewport.UPDATE_DISABLED; final.render_target_update_mode = SubViewport.UPDATE_ALWAYS; RenderingServer.force_draw(false, 0.0); var im := final.get_texture().get_image(); im.convert(Image.FORMAT_RGB8); vp.disable_3d = desl
	for ci in itens: RenderingServer.free_rid(ci)
	sv.queue_free(); final.queue_free(); return im
func _aplica_foco_px(l: CameraAttributesPractical, d: float, k: float) -> void: var g := [_foco, _abre]; _foco = d; _abre = g[1] if g[0] > 0.0 else 0.45; _aplica_foco(l, k); _foco = g[0]; _abre = g[1]
