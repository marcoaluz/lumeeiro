class_name ClimaCerne
extends Clima
## Fotografia do Cerne: sem céu. Fios de luar que entram pelas seteiras, micélio, a luz âmbar da colônia e, no alto, o escuro. Mesma interface de Clima e mais `apagao(v)`.
## colunas: morta, meio do caminho (0,4), lampiões acesos, ameaça, seiva inteira (ou `amanhecer`)
const MESA := {
	"fundo": [Color(0.165, 0.245, 0.290), Color(0.185, 0.240, 0.265), Color(0.262, 0.222, 0.195), Color(0.070, 0.092, 0.110), Color(0.262, 0.212, 0.165)], "amb_cor": [Color(0.42, 0.56, 0.68), Color(0.50, 0.56, 0.62), Color(0.70, 0.62, 0.55), Color(0.36, 0.45, 0.54), Color(0.62, 0.58, 0.58)], "amb_e": [1.05, 1.08, 1.15, 0.62, 0.80], "alto_e": [0.75, 0.75, 0.70, 0.34, 0.36],
	"nev_d": [0.0150, 0.0145, 0.0125, 0.0230, 0.0105], "nev_cor": [Color(0.62, 0.74, 0.84), Color(0.66, 0.73, 0.80), Color(0.82, 0.74, 0.64), Color(0.55, 0.62, 0.68), Color(1.0, 0.82, 0.58)], "nev_amb": [0.35, 0.35, 0.40, 0.30, 0.55], "baixa": [0.040, 0.036, 0.030, 0.075, 0.026], "longe_d": [0.0092, 0.0088, 0.0078, 0.0165, 0.0058], "poca_e": [1.0, 1.0, 0.9, 0.35, 0.3], "veu": [Color(0.22, 0.33, 0.40), Color(0.25, 0.32, 0.37), Color(0.40, 0.32, 0.25), Color(0.13, 0.17, 0.20), Color(0.62, 0.42, 0.22)], "veu_e": [3.0, 2.8, 2.0, 1.4, 0.9], "luar_e": [0.42, 0.38, 0.30, 0.16, 0.06],
	"rec_e": [0.75, 0.78, 0.85, 0.42, 0.90], "rec_cor": [Color(0.55, 0.78, 1.0), Color(0.62, 0.78, 0.95), Color(1.0, 0.80, 0.55), Color(0.52, 0.66, 0.82), Color(1.0, 0.82, 0.60)], "flor_e": [1.2, 1.8, 2.8, 0.4, 2.0], "polen": [0.04, 0.45, 1.0, 0.0, 1.0], "ar": [0.9, 0.9, 1.0, 0.4, 1.0],
	"expo": [1.30, 1.30, 1.26, 1.44, 1.08], "contr": [1.15, 1.15, 1.15, 1.18, 1.17], "sat": [1.04, 1.08, 1.12, 0.62, 1.14], "vinheta": [0.36, 0.33, 0.29, 0.62, 0.20], "fecha": [0.0, 0.0, 0.0, 1.0, 0.0], "grao": [0.013, 0.012, 0.010, 0.030, 0.007], "tom_sombra": [Color(0.001, 0.004, 0.008), Color(0.002, 0.004, 0.007), Color(0.006, 0.004, 0.004), Color(0.001, 0.004, 0.008), Color(0.012, 0.006, 0.002)], "tom_luz": [Color(0.98, 1.0, 1.02), Color(1.0, 1.0, 1.0), Color(1.04, 1.0, 0.94), Color(0.97, 1.0, 1.02), Color(1.05, 1.0, 0.92)],
}
## quanto o breu tomou o lugar (TerraCerne lê para baixar as próprias luzes)
static var breu_v := 0.0
var _pocas: Array = []; var _poca_t := 9.0; var _breu := 0.0; var _seiva := 0.0; var _cinza: OmniLight3D

func montar(cam: Camera3D) -> void:
	breu_v = 0.0; _cam = cam; _rnd.seed = 9; var ruido: Texture2D = load("res://assets/texturas/clima_ruido.png"); for n in ["ar", "lente"]: _sh(n)
	var mn := ShaderMaterial.new(); mn.shader = load("res://shaders/cerne_nevoa.gdshader"); _m["nevoa"] = mn; _m["longe"] = _m.ar.duplicate(); _p(["nevoa"], "ruido_tex", ruido); _p(["nevoa"], "relevo_tex", _relevo()); _p(["nevoa"], "meio_lado", MEIO); _p(["ar", "longe"], "copa_vale", 0.0)
	for f in Mapa.FLORES: _flor_pos.append(Vector3(f.x, Mapa.altura(f.x, f.y) + 8.0, f.y))
	var fx: PackedFloat32Array = load("res://assets/terras/cerne/semeadura.res").get_meta("feixes"); var vf := PackedVector4Array(); for i in fx.size() / 8: vf.append(Vector4(fx[i * 8], fx[i * 8 + 1], fx[i * 8 + 2], fx[i * 8 + 3]))
	_p(["nevoa"], "n_feixes", vf.size()); while vf.size() < 8: vf.append(Vector4.ZERO)
	_p(["nevoa"], "feixes", vf); _p(["nevoa"], "luar_dir", TerraCerne.LUA_DIR)
	# o verde do fogo-fátuo ao pé das fibras e das galerias, e um fio de mel em volta do âmbar
	for o: Dictionary in Mapa.obstaculos():
		var b: Vector3 = o.pts[0]; if o.t == Mapa.TRONCO: _pocas.append([Vector3(b.x, Mapa.altura(b.x, b.z) + 2.0, b.z), 13.0, Color(0.12, 0.60, 0.46, 0.13)])
		elif o.t == Mapa.TORA: b = o.pts[2]; _pocas.append([b, 17.0, Color(0.12, 0.58, 0.44, 0.15)])
		elif o.t == Mapa.PEDRA and o.r[0] > 3.0: _pocas.append([b, float(o.r[0]) * 2.6, Color(0.95, 0.46, 0.10, 0.10)])
	amb.background_mode = Environment.BG_COLOR; amb.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR; amb.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED; amb.tonemap_mode = Environment.TONE_MAPPER_AGX; amb.tonemap_white = 6.0
	amb.fog_enabled = true; amb.fog_mode = Environment.FOG_MODE_EXPONENTIAL; amb.fog_aerial_perspective = 0.0; amb.fog_sky_affect = 1.0; amb.fog_sun_scatter = 0.0; amb.fog_light_energy = 1.0
	amb.volumetric_fog_length = 140.0; amb.volumetric_fog_detail_spread = 1.7; amb.volumetric_fog_anisotropy = 0.35; amb.volumetric_fog_sky_affect = 1.0; amb.volumetric_fog_temporal_reprojection_enabled = true; amb.volumetric_fog_temporal_reprojection_amount = 0.88
	amb.glow_enabled = true; amb.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE; amb.glow_hdr_threshold = 0.95; amb.glow_hdr_scale = 2.0; amb.glow_hdr_luminance_cap = 9.0; amb.glow_bloom = 0.0; amb.glow_intensity = 0.55; amb.glow_strength = 1.0; amb.glow_normalized = true
	var niveis := [0.0, 0.6, 1.0, 0.9, 0.8, 0.6, 0.35]; for i in 7: amb.set_glow_level(i, niveis[i])
	amb.ssao_radius = 2.6; amb.ssao_intensity = 2.4; amb.ssao_power = 1.6; amb.ssao_detail = 0.6; amb.ssao_light_affect = 0.15; amb.ssil_radius = 7.0; amb.ssil_intensity = 1.3; amb.ssil_sharpness = 0.95; amb.adjustment_enabled = true
	var guarda := Compositor.new(); guarda.compositor_effects = [GuardaTela.new()]; var w := WorldEnvironment.new(); w.compositor = guarda; w.environment = amb; w.camera_attributes = lente; add_child(w); cam.attributes = lente
	for l: DirectionalLight3D in [lua, sol, recorte]: add_child(l); l.shadow_enabled = false; l.visible = l != lua; l.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	sol.basis = Basis.looking_at(-TerraCerne.LUA_DIR.normalized()); sol.light_volumetric_fog_energy = 0.0; sol.light_specular = 0.15; recorte.light_volumetric_fog_energy = 0.0; recorte.light_specular = 0.5
	for i in 3: var l := OmniLight3D.new(); l.position = _flor_pos[i] + Vector3.UP * 5.0; l.omni_range = 82.0; l.omni_attenuation = 1.25; l.light_color = Color(1.0, 0.78, 0.54); l.light_specular = 0.3; l.light_volumetric_fog_energy = 0.40; l.visible = false; add_child(l); _luzes.append(l)
	_cinza = OmniLight3D.new(); _cinza.light_color = Color(0.55, 0.72, 0.90); _cinza.omni_range = 44.0; _cinza.omni_attenuation = 0.7; _cinza.light_specular = 0.5; _cinza.light_volumetric_fog_energy = 0.0; _cinza.visible = false; add_child(_cinza)  # no apagão, o pouco que ainda se vê em volta do herói
	for i in 4: var l := OmniLight3D.new(); l.visible = false; l.light_volumetric_fog_energy = 2.2; l.omni_attenuation = 1.1; add_child(l); _claroes.append([l, 0.0, 1.0])
	_nevoa = FogVolume.new(); _nevoa.shape = RenderingServer.FOG_VOLUME_SHAPE_WORLD; _nevoa.material = _m.nevoa; add_child(_nevoa)
	var qm := QuadMesh.new(); qm.size = Vector2.ONE; _ar = _enxame(qm, _m.ar, 4200, func(i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 1.0 if i % 9 < 2 else 0.0)); _p(["ar"], "caixa", 30.0); _p(["longe"], "caixa", 120.0); _p(["longe"], "grande", 7.0); _p(["longe"], "lente", 0.0035); _brilhos = _enxame(qm, _m.longe, 900, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 1.0)); _p(["ar", "longe"], "luz_dir", TerraCerne.LUA_DIR.normalized())
	# halos: na qualidade 0 fazem o papel da névoa
	var gt := GradientTexture2D.new(); gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(0.5, 0.0); gt.gradient = Gradient.new(); gt.gradient.offsets = PackedFloat32Array([0.0, 0.12, 0.35, 0.65, 1.0]); gt.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.55), Color(1, 1, 1, 0.2), Color(1, 1, 1, 0.05), Color(1, 1, 1, 0)])
	for i in 3:
		var hm := StandardMaterial3D.new(); hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; hm.albedo_texture = gt; hm.disable_fog = true; hm.proximity_fade_enabled = true; hm.proximity_fade_distance = 9.0; hm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; hm.distance_fade_min_distance = 5.0; hm.distance_fade_max_distance = 30.0
		var hq := QuadMesh.new(); hq.size = Vector2.ONE * 70.0; hq.material = hm; var hi := MeshInstance3D.new(); hi.mesh = hq; hi.position = _flor_pos[i]; hi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(hi); _halos.append(hi)
	var cl := CanvasLayer.new(); cl.layer = -100; add_child(cl); _tela = ColorRect.new(); _tela.material = _m.lente; _tela.set_anchors_preset(Control.PRESET_FULL_RECT); _tela.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(_tela)
	qualidade(_q); _mistura()

## v 0..1: o breu toma o lugar. Sobram o herói e uns 25 passos em volta dele. Quem suaviza a passagem é quem chama.
func apagao(v: float) -> void: _breu = clampf(v, 0.0, 1.0); breu_v = _breu; _sujo = true

func _mistura() -> void:
	_seiva = TerraCerne.seiva_v; var p := _agora.x; var a := smoothstep(0.0, 1.0, _agora.y); var s := maxf(smoothstep(0.0, 1.0, _agora.z), smoothstep(0.10, 1.0, _seiva)); var b := _breu; var c1 := 1.0 - b
	for k: String in MESA: var c: Array = MESA[k]; var v: Variant = lerp(c[0], c[1], p / 0.4) if p < 0.4 else lerp(c[1], c[2], (p - 0.4) / 0.6); V[k] = lerp(lerp(v, c[3], a), c[4], s)
	var cc := Color(V.nev_cor); var preto := Color(0.030, 0.040, 0.055); var fd := (V.fundo as Color).lerp(preto, b); amb.background_color = fd; amb.ambient_light_color = (V.amb_cor as Color).lerp(Color(0.40, 0.56, 0.72), b); amb.ambient_light_energy = V.amb_e * (1.35 if _q == 0 else 1.0) * lerpf(1.0, 0.40, b); sol.light_energy = V.alto_e * lerpf(1.0, 0.05, b); sol.light_color = Color(V.amb_cor).lerp(Color(0.60, 0.80, 1.0), 0.45 * (1.0 - s)); recorte.light_energy = V.rec_e * lerpf(1.0, 0.45, b); recorte.light_color = (V.rec_cor as Color).lerp(Color(0.50, 0.72, 1.0), b)
	amb.fog_light_color = fd * (1.5 if _q == 0 else 1.0); amb.fog_density = lerpf(V.longe_d * (2.0 if _q == 0 else 1.0), 0.020 if _q > 0 else 0.042, b); amb.volumetric_fog_density = V.nev_d * 0.35 * c1; amb.volumetric_fog_albedo = cc; amb.volumetric_fog_ambient_inject = V.nev_amb * c1; _p(["nevoa"], "geral", V.nev_d * 0.65); _p(["nevoa"], "baixa", V.baixa); _p(["nevoa"], "cor", cc); _p(["nevoa"], "veu", V.veu); _p(["nevoa"], "veu_e", V.veu_e); _p(["nevoa"], "luar_e", V.luar_e); _p(["nevoa"], "flor_e", V.flor_e); _p(["nevoa"], "poca_e", V.poca_e); _p(["nevoa"], "seiva", _seiva); _p(["nevoa"], "breu", b)
	var fl := PackedVector4Array()
	for i in 3: var ac := clampf(float(_flores[i]) if _flores.size() > i else p * 3.0 - i, 0, 1); fl.append(Vector4(_flor_pos[i].x, _flor_pos[i].y, _flor_pos[i].z, ac)); _luzes[i].light_energy = 1.3 * ac * V.flor_e * lerpf(1.0, 0.08, b); _luzes[i].visible = ac > 0.01; _halos[i].visible = _q == 0 and ac > 0.01; (_halos[i].mesh.material as StandardMaterial3D).albedo_color = Color(1.0, 0.66, 0.34) * minf(0.24 * ac * V.flor_e, 0.8) * c1
	fl.append(Vector4.ZERO); fl.append(Vector4.ZERO); _p(["nevoa"], "flores", fl); _p(["ar", "longe"], "polen", V.polen * c1); _brilhos.visible = V.polen * c1 > 0.02; _p(["ar", "longe"], "vida", V.ar * lerpf(1.0, 0.35, b)); _p(["ar", "longe"], "apaga", V.nev_d * 1.1 + V.longe_d * 0.6 + 0.05 * b); _p(["ar", "longe"], "luz_cor", Color(0.66, 0.84, 1.0).lerp(Color(1.0, 0.72, 0.38), s)); _p(["ar", "longe"], "luz_e", 0.20); _p(["ar", "longe"], "fundo_cor", Color(0.14, 0.20, 0.25).lerp(Color(0.40, 0.24, 0.12), s)); _p(["ar", "longe"], "quente_cor", Color(1.0, 0.70, 0.36))
	amb.adjustment_contrast = V.contr; amb.adjustment_saturation = V.sat * lerpf(1.0, 0.80, b); V.vinheta = lerpf(V.vinheta, 0.62, b); V.fecha = maxf(V.fecha, 0.8 * b); for k: String in ["vinheta", "fecha", "grao"]: _p(["lente"], k, V[k])
	for k: String in ["tom_sombra", "tom_luz"]: var c: Color = V[k]; _p(["lente"], k, Vector3(c.r, c.g, c.b))
	_poca_t = 9.0; _sujo = false

func mostrar(j: Dictionary, dt: float) -> void:
	_novo = false; t += dt; _h = j.get("h", {}); var ct: Transform3D = j.get("cam", _cam.global_transform); var antes := _agora
	_agora.x = lerpf(_agora.x, _alvo.x, 1.0 - exp(-dt / 0.9)); _agora.y = lerpf(_agora.y, _alvo.y, 1.0 - exp(-dt / 0.55)); _agora.z = lerpf(_agora.z, _alvo.z, 1.0 - exp(-dt / 0.6)); if _sujo or antes.distance_to(_agora) > 0.0004 or absf(_seiva - TerraCerne.seiva_v) > 0.0004: _mistura()
	if _cam_ant != Vector3.INF and dt > 0.0: var v := (ct.origin - _cam_ant) / dt; _vel = _vel.lerp(v if v.length() < 130.0 else Vector3.ZERO, 1.0 - exp(-dt * 14.0))
	_cam_ant = ct.origin; _deriva += Vector3(0.10, -0.09 + 0.9 * _seiva, 0.05) * dt; var brilho := float(_h.get("brilho", 0.0)); var hp: Vector3 = _h.get("pos", ct.origin); var veloz := clampf((_vel.length() - 19.0) / 26.0, 0.0, 1.0); _vz = lerpf(_vz, maxf(veloz, float(_h.get("investida", 0.0)) * 0.8), 1.0 - exp(-dt * 7.0))
	_p(["ar", "longe"], "t", t); _p(["ar", "longe"], "deriva", _deriva); _p(["ar", "longe"], "cam_vel", _vel); _p(["ar", "longe"], "obturador", lerpf(0.012, 0.03, _vz)); _p(["ar", "longe"], "heroi", hp); _p(["ar", "longe"], "heroi_e", brilho); _p(["ar", "longe"], "foco", _foco if _foco > 0.0 else maxf(4.0, ct.origin.distance_to(hp) + 1.5)); _p(["nevoa"], "vento", t); _p(["nevoa"], "cam", ct.origin); _p(["nevoa"], "heroi", hp)
	_cinza.visible = _breu > 0.01; _cinza.position = hp + Vector3(0, 9.0, 0) - ct.basis.z * 5.0; _cinza.light_energy = 7.0 * _breu
	var f := -ct.basis.z; f.y = 0.0; f = f.normalized() if f.length() > 0.05 else Vector3.FORWARD; var quer := Basis.looking_at((-f * 0.80 + Vector3.DOWN * 0.50).normalized()); recorte.basis = quer if t <= dt * 1.5 else recorte.basis.orthonormalized().slerp(quer, 1.0 - exp(-dt * 1.6))
	_poca_t += dt
	if _poca_t > 0.3 and _q > 0:
		_poca_t = 0.0; var l := _pocas.duplicate(); var o := ct.origin + f * 26.0; l.sort_custom(func(x: Array, y: Array) -> bool: return (x[0] as Vector3).distance_squared_to(o) < (y[0] as Vector3).distance_squared_to(o)); var v := PackedVector4Array(); var c := PackedVector4Array()
		for i in 16:
			if i >= l.size(): v.append(Vector4.ZERO); c.append(Vector4.ZERO); continue
			var pp: Vector3 = l[i][0]; var k: Color = (l[i][2] as Color); var some := smoothstep(1.0, 0.75, pp.distance_to(o) / maxf(1.0, (l[mini(16, l.size() - 1)][0] as Vector3).distance_to(o))); v.append(Vector4(pp.x, pp.y, pp.z, l[i][1])); c.append(Vector4(k.r, k.g, k.b, k.a * some))
		_p(["nevoa"], "pocas", v); _p(["nevoa"], "pocas_cor", c)
	var ev := lerpf(0.45, 0.0, smoothstep(0.0, 0.5, brilho)) * (1.0 - 0.5 * _agora.y) * (1.0 - 0.6 * _breu) - 0.45 * float(_h.get("nova", 0.0)); _pupila = clampf(lerpf(_pupila, ev, 1.0 - exp(-dt * (6.0 if ev < _pupila else 0.7))), -0.5, 0.45); amb.tonemap_exposure = V.expo * pow(2.0, _pupila) * brilho_tela
	for c: Array in _claroes: if c[1] > 0.0: c[1] = maxf(0.0, c[1] - dt * 3.2); (c[0] as OmniLight3D).light_energy = 9.0 * float(c[2]) * pow(c[1], 2.4); (c[0] as OmniLight3D).visible = c[1] > 0.0
	_p(["lente"], "veloz", _vz if _q > 0 else 0.0); _p(["lente"], "semente", fmod(t * 61.0, 97.0)); amb.volumetric_fog_temporal_reprojection_amount = lerpf(0.90, 0.80, _vz)
	var vp := _cam.get_viewport(); if vp: _p(["lente"], "grao_px", maxf(1.0, round(vp.get_visible_rect().size.y * vp.get_final_transform().get_scale().y / 1300.0)))

func qualidade(n: int) -> void: _folhas = _brilhos; _bancos = _ar; _feixes = _ar; var guarda := _brilhos; super.qualidade(n); if guarda != null: _ar.visible = true; _brilhos.multimesh.visible_instance_count = [200, 420, 800][_q]
func _exit_tree() -> void: breu_v = 0.0
