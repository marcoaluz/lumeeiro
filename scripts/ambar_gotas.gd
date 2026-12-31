class_name AmbarGotas
extends Node3D
## As gotas de âmbar: as que os bichos soltam e as escondidas pela terra. Uma malha lisa com shader de resina e um halo, em dois desenhos só.
var _mm: MultiMesh; var _hm: MultiMesh; const MAX := 160
var _ma: ShaderMaterial; static var _malhas := {}
## a gota: redonda e lisa, com a ponta fina de quem pingou. A luz de dentro é conta do shader
static func malha(L := 18) -> ArrayMesh:
	if _malhas.has(L): return _malhas[L]
	var chaves: Array[Vector2] = [Vector2(0.0, -0.42), Vector2(0.16, -0.385), Vector2(0.27, -0.29), Vector2(0.325, -0.14), Vector2(0.31, 0.02), Vector2(0.23, 0.19), Vector2(0.13, 0.34), Vector2(0.055, 0.48), Vector2(0.0, 0.60)]; var pf: Array[Vector2] = []; var cada := 2 if L < 24 else 5
	for i in chaves.size() - 1: for k in cada: pf.append(chaves[i].cubic_interpolate(chaves[i + 1], chaves[maxi(0, i - 1)], chaves[mini(chaves.size() - 1, i + 2)], k / float(cada)))
	pf.append(chaves[-1]); var v := PackedVector3Array(); var n := PackedVector3Array(); var x := PackedInt32Array()
	for i in pf.size():
		var t := (pf[mini(i + 1, pf.size() - 1)] - pf[maxi(0, i - 1)]).normalized(); var no := Vector2(t.y, -t.x); if i == 0: no = Vector2(0, -1)
		elif i == pf.size() - 1: no = Vector2(0, 1)
		for j in L: var a := j * TAU / L; v.append(Vector3(cos(a) * maxf(pf[i].x, 0.0), pf[i].y, sin(a) * maxf(pf[i].x, 0.0))); n.append(Vector3(cos(a) * no.x, no.y, sin(a) * no.x).normalized())
	for i in pf.size() - 1: for j in L: var a := i * L + j; var b := i * L + (j + 1) % L; x.append_array([a, b, a + L, b, b + L, a + L])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_INDEX] = x; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); _malhas[L] = m; return m
func _ready() -> void:
	_ma = ShaderMaterial.new(); _ma.shader = preload("res://shaders/ambar.gdshader"); _mm = _novo(malha(), _ma, false); var q := QuadMesh.new(); q.size = Vector2(2.6, 2.6); var h := ShaderMaterial.new(); h.shader = preload("res://shaders/bicho_halo.gdshader"); _hm = _novo(q, h, true)
func _novo(malha_: Mesh, mat: Material, cor: bool) -> MultiMesh:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = cor; mm.mesh = malha_; mm.instance_count = MAX; mm.visible_instance_count = 0; var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.material_override = mat
	add_child(i); return mm
## escondidas: [Vector3]; soltas: [{pos, ambar}]; perto: posição do herói
func mostrar(escondidas: Array, soltas: Array, perto: Vector3, t: float) -> void:
	var n := 0; _ma.set_shader_parameter("tempo", t)
	for e: Vector3 in escondidas:
		if n >= MAX: break
		var d := e.distance_to(perto); if d > 120.0: continue
		var f := e.x * 0.7 + e.z; _poe(n, e + Vector3.UP * sin(t * 1.3 + f) * 0.22, 1.15, t * 0.8 + f, 0.42 + 0.14 * sin(t * 2.1 + f)); n += 1
	for g: Dictionary in soltas: if n < MAX: _poe(n, g.pos, 0.42 + 0.05 * float(g.ambar), t * 5.0 + float(g.id), 0.30); n += 1
	_mm.visible_instance_count = n; _hm.visible_instance_count = n
func _poe(i: int, p: Vector3, s: float, a: float, brilho: float) -> void: _mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a).scaled(Vector3.ONE * s), p)); _hm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * s), p)); _hm.set_instance_color(i, Color(1.0, 0.52, 0.13, brilho))
