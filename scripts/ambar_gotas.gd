class_name AmbarGotas
extends Node3D
## As gotas de âmbar: as que os bichos soltam e as escondidas pela terra. Uma malha facetada e um halo, em dois desenhos só.
var _mm: MultiMesh; var _hm: MultiMesh; const MAX := 160
func _ready() -> void:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var L := 7; var perfil: Array[Vector2] = [Vector2(0.0, -0.42), Vector2(0.24, -0.30), Vector2(0.33, -0.08), Vector2(0.22, 0.20), Vector2(0.07, 0.46), Vector2(0.0, 0.62)]
	for i in perfil.size() - 1:
		for j in L:
			var a := j * TAU / L + i * 0.22; var b := (j + 1) * TAU / L + i * 0.22; var a2 := a + 0.22; var b2 := b + 0.22; var p := perfil[i]; var q := perfil[i + 1]; var v := [Vector3(cos(a) * p.x, p.y, sin(a) * p.x), Vector3(cos(b) * p.x, p.y, sin(b) * p.x), Vector3(cos(b2) * q.x, q.y, sin(b2) * q.x), Vector3(cos(a2) * q.x, q.y, sin(a2) * q.x)]
			for t: Array in [[0, 2, 1], [0, 3, 2]]:
				var n: Vector3 = ((v[t[1]] as Vector3) - v[t[0]]).cross((v[t[2]] as Vector3) - v[t[0]]); if n.length() < 0.00001: continue
				for k: int in t: s.set_normal(-n.normalized()); s.add_vertex(v[k])
	var m := StandardMaterial3D.new(); m.albedo_color = Color(0.95, 0.47, 0.08); m.roughness = 0.12; m.metallic_specular = 0.9; m.emission_enabled = true; m.emission = Color(1.0, 0.42, 0.07); m.emission_energy_multiplier = 0.65; m.rim_enabled = true; m.rim = 0.8; m.rim_tint = 0.6; m.cull_mode = BaseMaterial3D.CULL_DISABLED
	var malha := s.commit(); malha.surface_set_material(0, m); _mm = _novo(malha, null); var q := QuadMesh.new(); q.size = Vector2(2.6, 2.6); var h := ShaderMaterial.new(); h.shader = preload("res://shaders/bicho_halo.gdshader"); _hm = _novo(q, h)
func _novo(malha: Mesh, mat: Material) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = mat != null; mm.mesh = malha; mm.instance_count = MAX; mm.visible_instance_count = 0; var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; if mat != null: i.material_override = mat
	add_child(i); return mm
## escondidas: [Vector3]; soltas: [{pos, ambar}]; perto: posição do herói
func mostrar(escondidas: Array, soltas: Array, perto: Vector3, t: float) -> void:
	var n := 0
	for e: Vector3 in escondidas:
		if n >= MAX: break
		var d := e.distance_to(perto); if d > 120.0: continue
		var f := e.x * 0.7 + e.z; _poe(n, e + Vector3.UP * sin(t * 1.3 + f) * 0.22, 1.15, t * 0.8 + f, 0.42 + 0.14 * sin(t * 2.1 + f)); n += 1
	for g: Dictionary in soltas: if n < MAX: _poe(n, g.pos, 0.42 + 0.05 * float(g.ambar), t * 5.0 + float(g.id), 0.30); n += 1
	_mm.visible_instance_count = n; _hm.visible_instance_count = n
func _poe(i: int, p: Vector3, s: float, a: float, brilho: float) -> void: _mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * s), p)); _hm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), p)); _hm.set_instance_color(i, Color(1.0, 0.52, 0.13, brilho))
