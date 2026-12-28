class_name ClimaCampo
extends Clima
## Fotografia do Campo de Sol: contraluz dourada de fim de tarde, céu azul com cúmulos, serra ao longe, bruma fina com feixes, pólen e sementes no vento.
## Mesma interface de Clima. A ameaça desta terra é a sombra de um gavião: `gaviao(pos, raio, forca)`.
const SOL := Vector3(0.36, 0.44, -0.823)          # de onde vem a luz (o disco está no mesmo lugar)
## colunas: apagado, meio do caminho (0,4), aceso, ameaça, `amanhecer` (fim da terra: ouro)
const MESA := {
	"sol_e": [5.0, 5.4, 6.0, 3.2, 6.6], "sol_cor": [Color(1.0, 0.86, 0.66), Color(1.0, 0.83, 0.60), Color(1.0, 0.80, 0.54), Color(0.92, 0.90, 0.88), Color(1.0, 0.74, 0.44)], "sol_v": [0.42, 0.45, 0.50, 0.25, 0.55],
	"horizonte": [Color(0.56, 0.66, 0.74), Color(0.60, 0.68, 0.73), Color(0.70, 0.70, 0.66), Color(0.52, 0.60, 0.68), Color(0.94, 0.74, 0.54)], "meio": [Color(0.24, 0.46, 0.76), Color(0.22, 0.46, 0.80), Color(0.20, 0.47, 0.85), Color(0.27, 0.38, 0.52), Color(0.36, 0.50, 0.78)], "zenite": [Color(0.07, 0.21, 0.54), Color(0.06, 0.21, 0.58), Color(0.05, 0.21, 0.62), Color(0.12, 0.20, 0.33), Color(0.13, 0.26, 0.58)], "chao": [Color(0.23, 0.21, 0.10), Color(0.25, 0.22, 0.10), Color(0.30, 0.25, 0.10), Color(0.15, 0.16, 0.12), Color(0.33, 0.23, 0.10)], "serra_cor": [Color(0.24, 0.36, 0.56), Color(0.23, 0.36, 0.60), Color(0.24, 0.36, 0.62), Color(0.19, 0.27, 0.40), Color(0.34, 0.34, 0.56)],
	"halo": [0.7, 0.9, 1.1, 0.35, 1.3], "nuvens": [0.95, 0.95, 0.95, 1.0, 0.95], "ceu_e": [1.0, 1.0, 1.05, 0.72, 1.05], "amb_e": [1.25, 1.30, 1.35, 1.05, 1.3],
	"nev_d": [0.0042, 0.0040, 0.0040, 0.0060, 0.0048], "nev_cor": [Color(0.94, 0.95, 0.96), Color(0.97, 0.94, 0.90), Color(1.0, 0.92, 0.80), Color(0.80, 0.88, 0.96), Color(1.0, 0.88, 0.70)], "nev_amb": [0.30, 0.28, 0.26, 0.45, 0.24], "baixa": [0.016, 0.015, 0.015, 0.022, 0.020], "longe_d": [0.0019, 0.0017, 0.0015, 0.0034, 0.0018],
	"rec_e": [0.30, 0.34, 0.40, 0.16, 0.45], "rec_cor": [Color(1.0, 0.90, 0.74), Color(1.0, 0.86, 0.66), Color(1.0, 0.82, 0.56), Color(0.70, 0.82, 0.96), Color(1.0, 0.76, 0.48)], "flor_e": [1.1, 1.3, 1.7, 0.5, 1.0], "polen": [0.25, 0.7, 1.0, 0.05, 1.0], "ar": [0.8, 0.95, 1.0, 0.45, 1.0],
	"expo": [0.80, 0.82, 0.84, 0.86, 0.82], "contr": [1.16, 1.18, 1.20, 1.16, 1.20], "sat": [1.26, 1.36, 1.46, 0.78, 1.42], "vinheta": [0.20, 0.18, 0.16, 0.46, 0.18], "fecha": [0.0, 0.0, 0.0, 0.6, 0.0], "grao": [0.007, 0.006, 0.006, 0.018, 0.006], "tom_sombra": [Color(0.004, 0.008, 0.016), Color(0.004, 0.008, 0.016), Color(0.004, 0.007, 0.016), Color(0.002, 0.009, 0.020), Color(0.008, 0.006, 0.014)], "tom_luz": [Color(1.0, 1.0, 0.99), Color(1.02, 1.0, 0.96), Color(1.04, 1.0, 0.93), Color(0.94, 0.99, 1.04), Color(1.06, 1.0, 0.90)],
}
var _ave: MeshInstance3D; var _ave_f := 0.0; var _ave_ang := 0.0; var _ave_p := Vector2.INF; var _sementes: MultiMeshInstance3D
static func _tex(n: String) -> Texture2D: return load("res://assets/texturas/" + n)

func montar(cam: Camera3D) -> void:
	_cam = cam; _rnd.seed = 9; var ruido := _tex("clima_ruido.png"); for n in ["ar", "lente"]: _sh(n)
	for n: String in ["ceu", "nevoa", "gaviao", "semente"]: var m := ShaderMaterial.new(); m.shader = load("res://shaders/campo_%s.gdshader" % n); _m[n] = m
	_m["longe"] = _m.ar.duplicate(); var relevo := _relevo(); _p(["ceu", "nevoa"], "ruido_tex", ruido); _p(["ceu"], "nuvem_tex", _tex("campo_ceu.jpg")); _p(["nevoa"], "relevo_tex", relevo); _p(["nevoa"], "meio_lado", MEIO); _p(["ar", "longe"], "copa_vale", 0.0); _p(["gaviao"], "ave_tex", _tex("campo_gaviao.png")); for f in Mapa.FLORES: _flor_pos.append(Vector3(f.x, Mapa.altura(f.x, f.y) + 8.0, f.y))
	var ceu := Sky.new(); ceu.sky_material = _m.ceu; ceu.process_mode = Sky.PROCESS_MODE_REALTIME; ceu.radiance_size = Sky.RADIANCE_SIZE_256; var sd := SOL.normalized(); _p(["ceu"], "sol_dir", sd)
	amb.background_mode = Environment.BG_SKY; amb.sky = ceu; amb.ambient_light_source = Environment.AMBIENT_SOURCE_SKY; amb.ambient_light_sky_contribution = 1.0; amb.reflected_light_source = Environment.REFLECTION_SOURCE_SKY; amb.tonemap_mode = Environment.TONE_MAPPER_AGX; amb.tonemap_white = 6.0
	amb.fog_enabled = true; amb.fog_mode = Environment.FOG_MODE_EXPONENTIAL; amb.fog_aerial_perspective = 0.92; amb.fog_sky_affect = 0.0; amb.fog_sun_scatter = 0.06; amb.fog_light_energy = 1.0
	amb.volumetric_fog_length = 170.0; amb.volumetric_fog_detail_spread = 1.7; amb.volumetric_fog_anisotropy = 0.55; amb.volumetric_fog_sky_affect = 0.25; amb.volumetric_fog_temporal_reprojection_enabled = true; amb.volumetric_fog_temporal_reprojection_amount = 0.88
	amb.glow_enabled = true; amb.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE; amb.glow_hdr_threshold = 2.2; amb.glow_hdr_scale = 1.6; amb.glow_hdr_luminance_cap = 6.0; amb.glow_bloom = 0.0; amb.glow_intensity = 0.15; amb.glow_strength = 1.0; amb.glow_normalized = true
	var niveis := [0.0, 0.5, 0.9, 0.9, 0.8, 0.6, 0.4]; for i in 7: amb.set_glow_level(i, niveis[i])
	amb.ssao_radius = 2.4; amb.ssao_intensity = 2.0; amb.ssao_power = 1.5; amb.ssao_detail = 0.6; amb.ssao_light_affect = 0.10; amb.ssil_radius = 7.0; amb.ssil_intensity = 1.0; amb.ssil_sharpness = 0.95; amb.adjustment_enabled = true
	var guarda := Compositor.new(); guarda.compositor_effects = [GuardaTela.new()]; var w := WorldEnvironment.new(); w.compositor = guarda; w.environment = amb; w.camera_attributes = lente; add_child(w); cam.attributes = lente
	for l: DirectionalLight3D in [lua, sol, recorte]: add_child(l); l.shadow_enabled = l == sol; l.directional_shadow_fade_start = 0.86; l.directional_shadow_pancake_size = 60.0; l.shadow_bias = 0.05; l.shadow_normal_bias = 1.2; l.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY
	lua.visible = false; sol.basis = Basis.looking_at(-sd); recorte.light_volumetric_fog_energy = 0.0; recorte.light_specular = 0.8
	for i in 3: var l := OmniLight3D.new(); l.position = _flor_pos[i] + Vector3.UP * 5.0; l.omni_range = 78.0; l.omni_attenuation = 1.3; l.light_color = Color(1.0, 0.64, 0.24); l.light_specular = 0.25; l.light_volumetric_fog_energy = 0.30; l.visible = false; add_child(l); _luzes.append(l)
	for i in 4: var l := OmniLight3D.new(); l.visible = false; l.light_volumetric_fog_energy = 2.0; l.omni_attenuation = 1.1; add_child(l); _claroes.append([l, 0.0, 1.0])
	_nevoa = FogVolume.new(); _nevoa.shape = RenderingServer.FOG_VOLUME_SHAPE_WORLD; _nevoa.material = _m.nevoa; add_child(_nevoa)
	var qm := QuadMesh.new(); qm.size = Vector2.ONE; _ar = _enxame(qm, _m.ar, 4200, func(i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 2.0 if i % 60 == 7 else (1.0 if i % 9 < 5 else 0.0))); _p(["ar"], "caixa", 34.0); _p(["longe"], "caixa", 150.0); _p(["longe"], "grande", 8.0); _p(["longe"], "lente", 0.0035); _brilhos = _enxame(qm, _m.longe, 900, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), 1.0)); _p(["ar", "longe"], "quente_cor", Color(1.0, 0.70, 0.26))
	var qs := QuadMesh.new(); qs.size = Vector2(2, 2); _sementes = _enxame(qs, _m.semente, 90, func(_i: int) -> Color: return Color(_rnd.randf(), _rnd.randf(), _rnd.randf(), _rnd.randf())); _p(["semente", "ar", "longe"], "luz_dir", sd)
	for i in 3: _halo(i)
	var pg := PlaneMesh.new(); pg.size = Vector2(2, 2); pg.subdivide_width = 10; _ave = _so_sombra(pg, _m.gaviao); _ave.visible = false; _ave.extra_cull_margin = 40.0
	var cl := CanvasLayer.new(); cl.layer = -100; add_child(cl); _tela = ColorRect.new(); _tela.material = _m.lente; _tela.set_anchors_preset(Control.PRESET_FULL_RECT); _tela.mouse_filter = Control.MOUSE_FILTER_IGNORE; cl.add_child(_tela)
	qualidade(_q); _mistura()
## Halo barato da flor acesa: na mata só existe na qualidade 0; aqui ajuda em todas, porque a flor precisa aparecer ao sol.
func _halo(i: int) -> void:
	var gt := GradientTexture2D.new(); gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(0.5, 0.0); gt.gradient = Gradient.new(); gt.gradient.offsets = PackedFloat32Array([0.0, 0.10, 0.32, 0.62, 1.0]); gt.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.5), Color(1, 1, 1, 0.17), Color(1, 1, 1, 0.04), Color(1, 1, 1, 0)])
	var hm := StandardMaterial3D.new(); hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; hm.albedo_texture = gt; hm.disable_fog = true; hm.proximity_fade_enabled = true; hm.proximity_fade_distance = 9.0; hm.distance_fade_mode = BaseMaterial3D.DISTANCE_FADE_PIXEL_ALPHA; hm.distance_fade_min_distance = 5.0; hm.distance_fade_max_distance = 34.0
	var hq := QuadMesh.new(); hq.size = Vector2.ONE * 60.0; hq.material = hm; var hi := MeshInstance3D.new(); hi.mesh = hq; hi.position = _flor_pos[i]; hi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(hi); _halos.append(hi)

## Sombra do gavião: pos no chão (x, z), raio = meia envergadura, forca 0..1. Anda para onde pos anda. Projeta em tudo, porque é sombra de verdade; escurece e esfria a imagem.
func gaviao(pos: Vector2, raio: float, forca: float) -> void:
	_ave_f = clampf(forca, 0.0, 1.0); if absf(_ave_f - V.get("ave", 0.0)) > 0.01: _sujo = true
	if _ave == null: return
	_ave.visible = _ave_f > 0.02
	if not _ave.visible: _ave_p = Vector2.INF; return
	if _ave_p != Vector2.INF and _ave_p.distance_to(pos) > 0.01: _ave_ang = (pos - _ave_p).angle()
	_ave_p = pos; var sd := SOL.normalized(); var d := Vector2.from_angle(_ave_ang); var c := Vector3(pos.x, Mapa.altura(pos.x, pos.y), pos.y) + sd * 96.0 / sd.y; var f := Vector3(d.x, 0, d.y); _ave.global_transform = Transform3D(Basis(Vector3.UP.cross(-f) * raio, Vector3.UP * raio, -f * raio), c); _p(["gaviao"], "corte", lerpf(0.98, 0.5, smoothstep(0.0, 0.5, _ave_f)))

func _mistura() -> void:
	var p := _agora.x; var a := maxf(smoothstep(0.0, 1.0, _agora.y), _ave_f * 0.72); var s := _agora.z; V["ave"] = _ave_f
	for k: String in MESA: var c: Array = MESA[k]; var v: Variant = lerp(c[0], c[1], p / 0.4) if p < 0.4 else lerp(c[1], c[2], (p - 0.4) / 0.6); V[k] = lerp(lerp(v, c[3], a), c[4], smoothstep(0.0, 1.0, s))
	var cc := Color(V.nev_cor); sol.light_energy = V.sol_e; sol.light_color = V.sol_cor; sol.light_volumetric_fog_energy = V.sol_v; recorte.light_energy = V.rec_e; recorte.light_color = V.rec_cor
	for k: String in ["horizonte", "meio", "zenite", "chao", "halo", "nuvens", "sol_cor", "serra_cor"]: _p(["ceu"], k, V[k])
	_p(["ceu"], "sol", V.sol_e / 6.0); _p(["ceu"], "energia", V.ceu_e); amb.ambient_light_energy = V.amb_e * (1.12 if _q == 0 else 1.0); amb.fog_light_color = (V.horizonte as Color).lerp(V.sol_cor, 0.15); amb.fog_density = V.longe_d * (1.7 if _q == 0 else 1.0); amb.fog_height = 2.0; amb.fog_height_density = 0.010 if _q == 0 else 0.0
	amb.volumetric_fog_density = V.nev_d * 0.38; _p(["nevoa"], "geral", V.nev_d * 0.62); amb.volumetric_fog_albedo = cc; amb.volumetric_fog_ambient_inject = V.nev_amb; _p(["nevoa"], "baixa", V.baixa); _p(["nevoa"], "cor", cc); _p(["nevoa"], "flor_e", V.flor_e)
	var fl := PackedVector4Array()
	for i in 3: var ac := clampf(float(_flores[i]) if _flores.size() > i else p * 3.0 - i, 0, 1); fl.append(Vector4(_flor_pos[i].x, _flor_pos[i].y, _flor_pos[i].z, ac)); _luzes[i].light_energy = 3.2 * ac * V.flor_e; _luzes[i].visible = ac > 0.01; _halos[i].visible = ac > 0.01; (_halos[i].mesh.material as StandardMaterial3D).albedo_color = Color(1.0, 0.58, 0.16) * minf((0.34 if _q == 0 else 0.20) * ac * V.flor_e, 0.9)
	fl.append(Vector4.ZERO); fl.append(Vector4.ZERO); _p(["nevoa"], "flores", fl); _p(["ar", "longe"], "polen", V.polen); _p(["ar", "longe"], "vida", V.ar); _p(["ar", "longe"], "apaga", V.nev_d * 1.1 + V.longe_d * 0.6); _p(["ar", "longe", "semente"], "luz_cor", V.sol_cor); _p(["ar", "longe"], "luz_e", V.sol_e * 0.34); _p(["semente"], "luz_e", V.sol_e * 0.42); _p(["ar", "longe"], "fundo_cor", Color(V.horizonte) * 0.5); _p(["semente"], "fundo_cor", V.horizonte)
	amb.adjustment_contrast = V.contr; amb.adjustment_saturation = V.sat; for k: String in ["vinheta", "fecha", "grao"]: _p(["lente"], k, V[k])
	for k: String in ["tom_sombra", "tom_luz"]: var c: Color = V[k]; _p(["lente"], k, Vector3(c.r, c.g, c.b))
	_sujo = false

func mostrar(j: Dictionary, dt: float) -> void:
	_novo = false; t += dt; _h = j.get("h", {}); var ct: Transform3D = j.get("cam", _cam.global_transform); var antes := _agora
	_agora.x = lerpf(_agora.x, _alvo.x, 1.0 - exp(-dt / 0.9)); _agora.y = lerpf(_agora.y, _alvo.y, 1.0 - exp(-dt / 0.55)); _agora.z = lerpf(_agora.z, _alvo.z, 1.0 - exp(-dt / 0.6)); if _sujo or antes.distance_to(_agora) > 0.0004: _mistura()
	if _cam_ant != Vector3.INF and dt > 0.0: var v := (ct.origin - _cam_ant) / dt; _vel = _vel.lerp(v if v.length() < 130.0 else Vector3.ZERO, 1.0 - exp(-dt * 14.0))
	_cam_ant = ct.origin; _deriva += Vector3(1.1, 0.02, 0.5) * dt; var brilho := float(_h.get("brilho", 0.0)); var hp: Vector3 = _h.get("pos", ct.origin); var veloz := clampf((_vel.length() - 19.0) / 26.0, 0.0, 1.0); _vz = lerpf(_vz, maxf(veloz, float(_h.get("investida", 0.0)) * 0.8), 1.0 - exp(-dt * 7.0))
	_p(["ar", "longe"], "t", t); _p(["ar", "longe"], "deriva", _deriva); _p(["ar", "longe"], "cam_vel", _vel); _p(["ar", "longe"], "obturador", lerpf(0.012, 0.03, _vz)); _p(["ar", "longe"], "heroi", hp); _p(["ar", "longe"], "heroi_e", brilho * 0.5); _p(["ar", "longe"], "foco", _foco if _foco > 0.0 else maxf(4.0, ct.origin.distance_to(hp) + 1.5)); _p(["semente"], "t", t); _p(["nevoa"], "vento", t); _p(["nevoa"], "cam", ct.origin); _p(["gaviao"], "bate", maxf(0.0, sin(t * 1.3) * sin(t * 0.37)))
	var f := -ct.basis.z; f.y = 0.0; f = f.normalized() if f.length() > 0.05 else Vector3.FORWARD; var quer := Basis.looking_at((-f * 0.75 + Vector3.DOWN * 0.66).normalized()); recorte.basis = quer if t <= dt * 1.5 else recorte.basis.orthonormalized().slerp(quer, 1.0 - exp(-dt * 1.6))
	_ceu_t += dt; if _ceu_t > (0.6 if _q == 0 else 0.25): _ceu_t = 0.0; _p(["ceu"], "t", t)
	# pupila: contra o sol fecha um pouco, de costas abre
	var contra := maxf(0.0, (-ct.basis.z).dot(SOL.normalized())); var ev := lerpf(0.10, -0.16, contra * contra) - 0.40 * float(_h.get("nova", 0.0)); _pupila = clampf(lerpf(_pupila, ev, 1.0 - exp(-dt * (5.0 if ev < _pupila else 1.0))) if t > dt * 1.5 else ev, -0.5, 0.35); amb.tonemap_exposure = V.expo * pow(2.0, _pupila) * brilho_tela
	for c: Array in _claroes: if c[1] > 0.0: c[1] = maxf(0.0, c[1] - dt * 3.2); (c[0] as OmniLight3D).light_energy = 26.0 * float(c[2]) * pow(c[1], 2.4); (c[0] as OmniLight3D).visible = c[1] > 0.0
	_p(["lente"], "veloz", _vz if _q > 0 else 0.0); _p(["lente"], "semente", fmod(t * 61.0, 97.0)); amb.volumetric_fog_temporal_reprojection_amount = lerpf(0.90, 0.80, _vz)
	var vp := _cam.get_viewport(); if vp: _p(["lente"], "grao_px", maxf(1.0, round(vp.get_visible_rect().size.y * vp.get_final_transform().get_scale().y / 1300.0)))

func qualidade(n: int) -> void:
	_folhas = _sementes; _bancos = _sementes; _feixes = _sementes; super.qualidade(n); if _sementes != null: _sementes.visible = true; _sementes.multimesh.visible_instance_count = [30, 60, 90][_q]
	sol.directional_shadow_max_distance = [110.0, 150.0, 200.0][_q]; sol.shadow_blur = 1.0; sol.light_angular_distance = 0.45 if _q == 2 else 0.0
