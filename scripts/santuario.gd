class_name Santuario
extends Node3D
## O santuário de cada terra: um círculo de pedras com uma gota de âmbar no meio. O lugar vem de `Mapa.santuario()`; aqui é só o desenho.
## Acorda (veios e luz) quando o besouro chega perto, e mais ainda quando o âmbar dele já paga alguma coisa.
const ALTO := 3.1 # altura do meio da gota
const CORES := [[Vector3(0.72, 0.92, 0.95), Vector3(0.80, 1.0, 0.62), 1.0, "mata_pedra"], [Vector3(0.62, 0.66, 0.56), Vector3(0.62, 0.85, 0.50), 1.0, "mata_pedra"], [Vector3(1.05, 0.98, 0.82), Vector3(1.0, 1.05, 0.55), 0.55, "mata_pedra"], [Vector3(0.75, 0.80, 0.95), Vector3(0.40, 0.65, 0.75), 0.25, "gruta_rocha"], [Vector3(0.90, 0.92, 0.98), Vector3(0.70, 1.0, 0.70), 0.8, "mata_pedra"], [Vector3(0.50, 0.44, 0.42), Vector3(0.50, 0.45, 0.30), 0.2, "mata_pedra"]]
var _m: ShaderMaterial; var _ma: ShaderMaterial; var _gota := MeshInstance3D.new(); var _halo := MultiMeshInstance3D.new(); var _roda := MultiMeshInstance3D.new(); var _luz := OmniLight3D.new(); var _vivo := 0.0
func montar() -> void:
	var c: Array = CORES[Mapa.mundo]; global_position = Mapa.santuario(); _m = ShaderMaterial.new(); _m.shader = preload("res://shaders/santuario_pedra.gdshader")
	for u: Array in [["pedra_cor", load("res://assets/texturas/%s_cor.jpg" % c[3])], ["pedra_rel", load("res://assets/texturas/%s_rel.jpg" % c[3])], ["musgo_cor", load("res://assets/texturas/mata_musgo_cor.jpg")], ["ruido", load("res://assets/texturas/mata_ruido.png")], ["tinta", c[0]], ["tinta_musgo", c[1]], ["musgo", c[2]]]: _m.set_shader_parameter(u[0], u[1])
	var p := MeshInstance3D.new(); p.mesh = _pedras(); p.material_override = _m; add_child(p)
	_ma = ShaderMaterial.new(); _ma.shader = preload("res://shaders/ambar.gdshader"); var g := AmbarGotas.malha(); _gota.mesh = AmbarGotas.malha(56); _gota.material_override = _ma; _gota.scale = Vector3.ONE * 2.7; add_child(_gota)
	_roda.multimesh = _lote(g, 9, false); _roda.material_override = _ma; _roda.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_roda)
	var q := QuadMesh.new(); q.size = Vector2(2.6, 2.6); var mh := ShaderMaterial.new(); mh.shader = preload("res://shaders/bicho_halo.gdshader"); _halo.multimesh = _lote(q, 1, true); _halo.material_override = mh; _halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _halo.custom_aabb = AABB(Vector3.ONE * -12, Vector3.ONE * 30); add_child(_halo)
	_luz.light_color = Color(1.0, 0.56, 0.18); _luz.omni_range = 13.0; _luz.omni_attenuation = 1.3; _luz.position = Vector3(0, ALTO + 0.4, 0); _luz.distance_fade_enabled = true; _luz.distance_fade_begin = 60.0; _luz.distance_fade_length = 20.0; add_child(_luz)
static func _lote(m: Mesh, n: int, cor: bool) -> MultiMesh: var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = cor; mm.mesh = m; mm.instance_count = n; return mm
## o laje, o pé no meio e as sete pedras em pé: uma malha só. Tudo desce fundo no chão, para nunca ficar no ar numa ladeira
func _pedras() -> ArrayMesh:
	var s := SurfaceTool.new(); s.begin(Mesh.PRIMITIVE_TRIANGLES); var ru := FastNoiseLite.new(); ru.seed = 9 + Mapa.mundo; ru.frequency = 0.42; ru.fractal_octaves = 3
	_torno(s, ru, Transform3D.IDENTITY, [Vector2(4.5, -2.6), Vector2(4.4, -0.2), Vector2(4.2, 0.26), Vector2(3.6, 0.38), Vector2(2.0, 0.34), Vector2(0.0, 0.34)], 48, 0.10, 0.35, true)
	_torno(s, ru, Transform3D.IDENTITY, [Vector2(1.55, 0.0), Vector2(1.20, 0.35), Vector2(0.80, 0.75), Vector2(0.72, 1.05), Vector2(0.95, 1.32), Vector2(0.92, 1.48), Vector2(0.55, 1.42), Vector2(0.0, 1.30)], 28, 0.07, 1.0)
	for x: Array in Mapa.pedras_santuario():
		var h: float = x[1]; var l: float = x[2]
		_torno(s, ru, x[0], [Vector2(l * 1.15, -2.4), Vector2(l * 1.10, 0.1), Vector2(l * 0.98, h * 0.35), Vector2(l * 0.88, h * 0.68), Vector2(l * 0.62, h * 0.92), Vector2(l * 0.25, h * 1.02), Vector2(0.0, h * 1.03)], 20, 0.10, 1.0)
	s.generate_normals(); s.generate_tangents(); return s.commit()
func _torno(s: SurfaceTool, ru: FastNoiseLite, t: Transform3D, perfil: Array, L: int, rugas: float, veio: float, segue := false) -> void:
	var fino: Array[Vector2] = []; for i in perfil.size() - 1: for k in 4: fino.append((perfil[i] as Vector2).lerp(perfil[i + 1], k / 4.0))
	fino.append(perfil[-1]); var ps: Array = []
	for i in fino.size():
		var linha: Array = []
		for j in L:
			var a := j * TAU / L; var f := fino[i]; var q := t * Vector3(cos(a) * f.x, f.y, sin(a) * f.x); var n := ru.get_noise_3dv(q * 2.2); q += (t.basis * Vector3(cos(a), 0.25, sin(a))) * n * rugas * 2.0 * minf(1.0, f.x * 2.0)
			if segue: q.y += Mapa.altura(global_position.x + q.x, global_position.z + q.z) - global_position.y # o piso acompanha o chão
			linha.append([q, clampf(0.72 + f.y * 0.30 + n * 0.4, 0.25, 1.0), veio])
		ps.append(linha)
	for i in fino.size() - 1: for j in L: var k := (j + 1) % L; for x: Array in [ps[i][j], ps[i][k], ps[i + 1][j], ps[i][k], ps[i + 1][k], ps[i + 1][j]]: s.set_color(Color(x[1], x[2], 0)); s.set_uv(Vector2(j / float(L), i / float(fino.size()))); s.add_vertex(x[0])
## tira as plantas que nasceram em cima do piso: a semeadura de cada terra não sabe do santuário
static func limpa(terra: Node3D) -> int:
	var s := Mapa.santuario(); var tirou := 0; const R := 6.4
	for no: MultiMeshInstance3D in terra.find_children("*", "MultiMeshInstance3D", true, false):
		var mm := no.multimesh; if mm == null or mm.transform_format != MultiMesh.TRANSFORM_3D or mm.instance_count == 0: continue
		var b := mm.buffer; var passo := b.size() / mm.instance_count; var inv := no.global_transform.affine_inverse(); var c := inv * s; var e := inv.basis.get_scale().x; var mudou := false; if passo < 12: continue
		for i in mm.instance_count:
			var o := i * passo; var dx := b[o + 3] - c.x; var dz := b[o + 11] - c.z
			if dx * dx + dz * dz > R * R * e * e or absf(b[o + 7] - c.y) > 7.0 * e: continue
			for k: int in [0, 1, 2, 4, 5, 6, 8, 9, 10]: b[o + k] = 0.0
			mudou = true; tirou += 1
		if mudou: mm.buffer = b
	return tirou
## perto: posição do herói; paga: o âmbar dele já compra alguma coisa
func mostrar(perto: Vector3, paga: bool, t: float, dt: float) -> void:
	var d := perto.distance_to(global_position + Vector3.UP * ALTO); visible = d < 230.0; if not visible: return
	var quer := (0.35 if paga else 0.10) + 0.65 * smoothstep(26.0, 8.0, d); _vivo = lerpf(_vivo, quer, 1.0 - exp(-dt * 2.2)); _m.set_shader_parameter("vivo", _vivo); _m.set_shader_parameter("tempo", t); _ma.set_shader_parameter("tempo", t); _ma.set_shader_parameter("brilho", 0.70 + 0.50 * _vivo)
	_gota.transform = Transform3D(Basis(Vector3.UP, t * 0.35).scaled(Vector3.ONE * 2.7), Vector3(0, ALTO + sin(t * 1.1) * 0.12, 0)); _luz.light_energy = (1.1 + 2.4 * _vivo) * (0.94 + 0.06 * sin(t * 2.3))
	_halo.multimesh.set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ONE * (3.0 + 1.2 * _vivo)), Vector3(0, ALTO, 0))); _halo.multimesh.set_instance_color(0, Color(1.0, 0.52, 0.13, 0.10 + 0.12 * _vivo))
	for i in 9: var a := t * (0.30 + 0.02 * (i % 3)) + i * TAU / 9.0; var y := 2.0 + 1.7 * (0.5 + 0.5 * sin(t * 0.7 + i * 2.1)); _roda.multimesh.set_instance_transform(i, Transform3D(Basis(Vector3.UP, a * 3.0).scaled(Vector3.ONE * (0.20 + 0.05 * (i % 3))), Vector3(cos(a), 0, sin(a)) * (1.7 + 0.5 * sin(i * 1.7)) + Vector3.UP * y))
