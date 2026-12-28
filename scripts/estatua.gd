class_name Estatua
extends Node3D
## A última imagem do jogo: o Lumeeiro em âmbar, 9 unidades de altura sobre 4 de raiz viva. A origem é o chão, no meio do pedestal; ela olha para +Z, de onde vem o caminho de flores (60 unidades).
## montar(); acende(v 0..1): a luz nasce no peito, atravessa o âmbar, chega à lanterna da mão e desce pela seiva até o nome; floresce(v 0..1): o caminho floresce de longe para perto e a trepadeira sobe.
## Em terreno inclinado, antes de montar: chao = func(x, z) -> altura no mundo (por exemplo Mapa.altura). Sem isso o chão é plano, na altura do nó.
const PEITO := Vector3(0, 7.12, 0.52); const LANTERNA := Vector3(-1.433, 10.32, 1.266); const CAMINHO := 60.0; const CAMADA := 4
static var _malhas := {}
var chao := Callable(); var corpo: MeshInstance3D; var pedestal: MeshInstance3D; var luz_peito: OmniLight3D; var luz_mao: OmniLight3D; var luz_pe: OmniLight3D
var _mats: Array[ShaderMaterial] = []; var _chama: MeshInstance3D; var _mch: StandardMaterial3D; var _halos: Array[MeshInstance3D] = []; var _po: GPUParticles3D; var _a := 0.0; var _f := 0.0; var _t := 0.0; var _mudas: Array[MultiMeshInstance3D] = []
static func malha(n: String) -> Mesh:
	if _malhas.is_empty(): _malhas = load("res://assets/malhas/estatua_ambar.res").get_meta("malhas")
	return _malhas[n]
func _tex(n: String) -> Texture2D: return load("res://assets/texturas/" + n)
func _mat(sh: String, par: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); m.set_shader_parameter("ruido", HeroiOficina.tex("ruido"))
	for k: String in par: m.set_shader_parameter(k, par[k])
	_mats.append(m); return m
func _peca(n: String, m: Material) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = malha(n); i.material_override = m; i.name = n; add_child(i); return i
func montar() -> void:
	var O := HeroiOficina; var mu := {"musgo_c": _tex("mata_musgo_cor.jpg"), "musgo_r": _tex("mata_musgo_rel.jpg")}
	corpo = _peca("estatua", _mat("estatua_ambar", {"pelicula": O.tex("pelicula"), "reflexo": O.tex("reflexo"), "poros": O.tex("poros_n"), "racha_tex": O.tex("racha"), "musgo_c": mu.musgo_c}))
	pedestal = _peca("pedestal", _mat("estatua_raiz", mu.merged({"casca_c": _tex("mata_casca_cor.jpg"), "casca_r": _tex("mata_casca_rel.jpg"), "sinais": _tex("estatua_sinais.png")}))); _peca("trepadeira", _mat("estatua_planta", {"cipo": 1.0}))
	corpo.layers = CAMADA # as luzes dela não a pintam por fora: o que se vê é o que atravessa o âmbar
	_mch = StandardMaterial3D.new(); _mch.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; _mch.albedo_color = Color(0.20, 0.07, 0.01); _chama = _peca("chama", _mch); _chama.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for q: Array in [[LANTERNA, 3.6], [PEITO + Vector3(0, 0, 1.0), 6.5]]:
		var g := QuadMesh.new(); g.size = Vector2.ONE; var h := MeshInstance3D.new(); h.mesh = g; h.material_override = O.mat_de("brilho", "fx_brilho", {"ruido": O.tex("ruido")}, false); h.position = q[0]; h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; h.extra_cull_margin = 4.0; add_child(h); h.set_instance_shader_parameter("par", Vector4(q[1], 0.0, 0.3, 1.0)); _halos.append(h)
	luz_peito = _luz(PEITO + Vector3(0, -0.3, 2.3), 13.0); luz_mao = _luz(LANTERNA, 20.0); luz_mao.shadow_enabled = true; luz_mao.shadow_blur = 1.6; luz_mao.light_size = 0.25; luz_pe = _luz(Vector3(0, 2.4, 4.2), 9.0)
	_po = GPUParticles3D.new(); _po.amount = 60; _po.lifetime = 5.0; var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; pm.emission_box_extents = Vector3(3.6, 4.0, 2.6); pm.gravity = Vector3(0, 0.12, 0); pm.initial_velocity_min = 0.05; pm.initial_velocity_max = 0.4; pm.spread = 180; pm.scale_min = 0.4; pm.scale_max = 1.2; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 0.5; pm.turbulence_noise_scale = 3.0; var cv := Curve.new(); cv.add_point(Vector2(0, 0)); cv.add_point(Vector2(0.2, 1)); cv.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cv; pm.scale_curve = ct; pm.color = Color(1, 0.55, 0.14, 1.4); _po.process_material = pm; var qm := QuadMesh.new(); qm.size = Vector2.ONE * 0.09; qm.material = O.mat("fx_part", {"risco": false}, false); _po.draw_pass_1 = qm; _po.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD; _po.position = Vector3(0, 7.5, 0); _po.visibility_aabb = AABB(Vector3.ONE * -12, Vector3.ONE * 24); _po.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _po.emitting = false; add_child(_po)
	_planta(); acende(0.0); floresce(0.0)
func _luz(p: Vector3, alcance: float) -> OmniLight3D: var l := OmniLight3D.new(); l.position = p; l.omni_range = alcance; l.light_color = Color(1, 0.60, 0.22); l.omni_attenuation = 1.2; l.light_cull_mask = 0xFFFFF & ~CAMADA; l.light_volumetric_fog_energy = 1.4; add_child(l); return l
## mudas: uma beirada dos dois lados do caminho, mais densa perto da estátua, e um canteiro em roda do pedestal. INSTANCE_CUSTOM = (hora, cor, tamanho, acaso)
func _planta() -> void:
	var rg := RandomNumberGenerator.new(); rg.seed = 21; var li := {"flor0": [], "flor1": [], "tufo": []}; var mat := _mat("estatua_planta", {})
	for i in 1500:
		var p: Vector2; var hora: float
		if i < 900: # caminho
			var u := pow(rg.randf(), 0.80); var z := 4.6 + (1.0 - u) * (CAMINHO - 4.6) if i % 3 > 0 else rg.randf_range(4.6, CAMINHO); var meio := sin(z * 0.13) * 1.9 * smoothstep(6.0, 16.0, z); var lado := -1.0 if rg.randf() < 0.5 else 1.0; var larg := lerpf(1.7, 2.3, z / CAMINHO); p = Vector2(meio + lado * (larg + absf(rg.randfn(0.0, 1.15))), z); hora = 1.0 - (z / CAMINHO)
		else: var a := rg.randf() * TAU; var r := 4.3 + absf(rg.randfn(0.0, 2.6)); p = Vector2(cos(a), sin(a)) * r; hora = 0.80 + 0.20 * clampf((r - 4.3) / 5.0, 0.0, 1.0); if absf(p.x) < 1.6 and p.y > 0.0: continue
		var tipo: String = ["tufo", "flor1", "flor0", "tufo", "flor1", "tufo", "flor0", "flor1"][rg.randi() % 8]; var y := 0.0; if chao.is_valid(): var g := global_transform * Vector3(p.x, 0, p.y); y = float(chao.call(g.x, g.z)) - global_position.y
		li[tipo].append([Transform3D(Basis(Vector3.UP, rg.randf() * TAU) * Basis(Vector3.RIGHT, rg.randf_range(-0.16, 0.16)), Vector3(p.x, y - 0.02, p.y)), Color(clampf(hora + rg.randf_range(-0.08, 0.08), 0.0, 1.0), rg.randf(), rg.randf_range(0.75, 1.5) * (1.25 if tipo == "tufo" else 1.0), rg.randf())])
	for k: String in li:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malha(k); mm.instance_count = li[k].size()
		for i in mm.instance_count: mm.set_instance_transform(i, li[k][i][0]); mm.set_instance_custom_data(i, li[k][i][1])
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = mat; n.custom_aabb = AABB(Vector3(-14, -8, -12), Vector3(28, 18, CAMINHO + 16)); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if k != "tufo" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(n); _mudas.append(n)
func _poe(n: StringName, v: float) -> void: for m: ShaderMaterial in _mats: m.set_shader_parameter(n, v)
func acende(v: float) -> void: _a = clampf(v, 0.0, 1.0); _poe(&"acende", _a); _luzes()
func floresce(v: float) -> void:
	_f = clampf(v, 0.0, 1.0); _poe(&"floresce", _f)
	for n in _mudas: n.visible = _f > 0.002
func _luzes() -> void:
	var p := smoothstep(0.05, 0.6, _a) * (0.95 + 0.05 * sin(_t * 1.5)); var m := smoothstep(0.55, 0.95, _a) * (0.95 + 0.05 * sin(_t * 5.1)); luz_peito.light_energy = 0.7 * p; luz_peito.visible = p > 0.01; luz_mao.light_energy = 1.8 * m; luz_mao.visible = m > 0.01; luz_pe.light_energy = 0.8 * smoothstep(0.5, 1.0, _a); luz_pe.visible = _a > 0.5
	_mch.albedo_color = Color(0.20, 0.07, 0.01).lerp(Color(3.4, 2.1, 0.80), m); _halos[0].visible = m > 0.01; _halos[0].set_instance_shader_parameter("cor", Vector4(1.0, 0.50, 0.12, 0.30 * m)); _halos[1].visible = p > 0.01; _halos[1].set_instance_shader_parameter("cor", Vector4(1.0, 0.36, 0.05, 0.15 * p)); _po.emitting = _a > 0.3
func _process(dt: float) -> void: _t += dt; _poe(&"relogio", _t); _luzes()
