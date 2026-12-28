class_name SementeModelo
extends Node3D
## Semente de lume: um caroço de paineira com a paina acesa. Quando recolhida, os fios correm para o herói.
static var _malha: ArrayMesh; var _fios: MeshInstance3D; var _halo: MeshInstance3D; var _luz: OmniLight3D; var _k := 1.0; var _some := false; var _mf: ShaderMaterial; var _mh: ShaderMaterial; var _t := 0.0
static func _faz() -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var rg := RandomNumberGenerator.new(); rg.seed = 11; var n := 190
	for i in n:
		var y := 1.0 - 2.0 * (i + 0.5) / n; var a := i * 2.39996; var r := sqrt(1.0 - y * y); var d := Vector3(cos(a) * r, y, sin(a) * r).normalized(); var c := rg.randf_range(0.72, 1.0); var l := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized().rotated(d, rg.randf() * TAU)
		_tira(s, d * 0.16, d * c, l * 0.005, l * 0.004)
		for j in 7: var e := (d + (l.rotated(d, j * TAU / 7.0)) * 0.42).normalized(); _tira(s, d * c, d * c + e * 0.15, l.rotated(d, j * 0.9) * 0.0035, l.rotated(d, j * 0.9) * 0.001)
	return s.commit()
static func _tira(s: SurfaceTool, a: Vector3, b: Vector3, la: Vector3, lb: Vector3) -> void:
	for v: Array in [[a - la, Vector2(0, 0)], [a + la, Vector2(1, 0)], [b + lb, Vector2(1, 1)], [a - la, Vector2(0, 0)], [b + lb, Vector2(1, 1)], [b - lb, Vector2(0, 1)]]: s.set_uv(v[1]); s.set_normal(Vector3.UP); s.add_vertex(v[0])
## lume (paina acesa), fatuo (fogo-fátuo), sol (gota de sol), casulo (luz enrolada em teia), estrela (cai do céu). Escolha antes de pôr na árvore.
var tipo := "lume"; var _outra: SementeTerras
func _ready() -> void:
	if tipo != "lume": _outra = SementeTerras.new(); add_child(_outra); _outra.montar(tipo); return
	if _malha == null: _malha = _faz()
	_mf = ShaderMaterial.new(); _mf.shader = preload("res://shaders/semente.gdshader"); _mh = ShaderMaterial.new(); _mh.shader = preload("res://shaders/semente_halo.gdshader")
	_fios = MeshInstance3D.new(); _fios.mesh = _malha; _fios.material_override = _mf; _fios.scale = Vector3.ONE * 1.1; _fios.visibility_range_end = 90.0; _fios.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_fios); _fios.set_instance_shader_parameter("fase", randf() * TAU)
	var c := SphereMesh.new(); c.radius = 0.17; c.height = 0.42; c.radial_segments = 24; c.rings = 12; var mc := StandardMaterial3D.new(); mc.albedo_color = Color(0.16, 0.07, 0.03); mc.roughness = 0.35; mc.emission_enabled = true; mc.emission = Color(1, 0.45, 0.12); mc.emission_energy_multiplier = 0.55; mc.rim_enabled = true; mc.rim = 1.0; mc.rim_tint = 0.4; var m := MeshInstance3D.new(); m.mesh = c; m.material_override = mc; m.visibility_range_end = 60.0; _fios.add_child(m)
	var q := QuadMesh.new(); q.size = Vector2.ONE * 7.0; _halo = MeshInstance3D.new(); _halo.mesh = q; _halo.material_override = _mh; _halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_halo)
	_luz = OmniLight3D.new(); _luz.light_color = Color(1, 0.62, 0.28); _luz.omni_range = 15.0; _luz.light_energy = 2.4; _luz.distance_fade_enabled = true; _luz.distance_fade_begin = 70.0; _luz.distance_fade_length = 30.0; add_child(_luz)
func mostrar(tem: bool, heroi: Vector3, dt: float) -> void:
	_t += dt; if tem: _k = move_toward(_k, 1.0, dt); visible = true
	else: _k = move_toward(_k, 0.0, dt * 1.8)
	if not visible: return
	if _k <= 0.0: visible = false; return
	if _outra != null: _outra.mostrar(tem, heroi, _k, _t, dt); if not tem: global_position = global_position.lerp(heroi, 1.0 - exp(-dt * 9.0))
	if _outra != null: return
	_fios.rotation = Vector3(sin(_t * 0.4) * 0.3, _t * 0.25, cos(_t * 0.33) * 0.3); _fios.position = Vector3.UP * sin(_t * 0.9) * 0.18; if not tem: global_position = global_position.lerp(heroi, 1.0 - exp(-dt * 9.0)); _fios.scale = Vector3.ONE * 1.1 * (1.0 - (1.0 - _k) * 0.55)
	_mf.set_shader_parameter("vida", _k); _mh.set_shader_parameter("forca", (0.34 if tem else 0.6 * _k)); _luz.light_energy = (2.4 if tem else 4.0 * _k)
