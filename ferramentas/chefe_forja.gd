extends SceneTree
## Transforma os .bin das malhas dos chefes (ferramentas/chefes/*.py) em ArrayMesh .res. Uso: godot --headless -s res://ferramentas/chefe_forja.gd -- arq.bin saida.res [arq2.bin saida2.res ...]
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for i in range(0, a.size() - 1, 2): _forja(a[i], a[i + 1])
	quit()
func _forja(ent: String, sai: String) -> void:
	var f := FileAccess.open(ent, FileAccess.READ); var tam := f.get_32(); var cab: Dictionary = JSON.parse_string(f.get_buffer(tam).get_string_from_utf8()); var ini := 4 + tam; var m := ArrayMesh.new(); var leves := {}
	for s: Dictionary in cab.sup:
		var n := int(s.n); f.seek(ini + int(s.of)); var fl := func(q: int) -> PackedFloat32Array: return f.get_buffer(n * q * 4).to_float32_array()
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = _v3(fl.call(3)); ar[Mesh.ARRAY_NORMAL] = _v3(fl.call(3)); ar[Mesh.ARRAY_TANGENT] = fl.call(4); var c: PackedFloat32Array = fl.call(4); var co := PackedColorArray(); co.resize(n)
		for i in n: co[i] = Color(c[i * 4], c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3])
		ar[Mesh.ARRAY_COLOR] = co; ar[Mesh.ARRAY_TEX_UV] = _v2(fl.call(2)); ar[Mesh.ARRAY_TEX_UV2] = _v2(fl.call(2)); ar[Mesh.ARRAY_CUSTOM0] = fl.call(4); var ossos := f.get_buffer(n * 16).to_int32_array(); var pesos: PackedFloat32Array = fl.call(4); ar[Mesh.ARRAY_INDEX] = f.get_buffer(int(s.m) * 4).to_int32_array(); var fmt := Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if cab.meta.has("ossos"): ar[Mesh.ARRAY_BONES] = ossos; ar[Mesh.ARRAY_WEIGHTS] = pesos
		if s.nome in cab.meta.get("repouso", []): # posição e normal de repouso: o relevo do shader gruda na casca mesmo com os ossos dobrados
			var c1 := PackedFloat32Array(); var c2 := PackedFloat32Array(); var vs: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var ns: PackedVector3Array = ar[Mesh.ARRAY_NORMAL]
			for i in n: c1.append_array([vs[i].x, vs[i].y, vs[i].z, 0.0]); c2.append_array([ns[i].x, ns[i].y, ns[i].z, 0.0])
			ar[Mesh.ARRAY_CUSTOM1] = c1; ar[Mesh.ARRAY_CUSTOM2] = c2; fmt |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT | Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM2_SHIFT
		if cab.meta.has("lods"): # uma malha por peça, com versões mais leves para longe (o pelo fica de fora: lâmina de área nula não se simplifica)
			var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, null, s.nome, fmt); if s.nome != "pelo": im.generate_lods(25.0, 60.0, [])
			leves[s.nome] = im.get_mesh(); print("  ", s.nome, " ", int(s.m) / 3, " triângulos, níveis ", im.get_surface_lod_count(0)); continue
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, fmt | (0 if cab.meta.has("ossos") else Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)); m.surface_set_name(m.get_surface_count() - 1, s.nome)
	if not leves.is_empty(): m.set_meta("malhas", leves)
	m.set_meta("dados", cab.meta); print(sai, " ", error_string(ResourceSaver.save(m, sai, ResourceSaver.FLAG_COMPRESS)))
static func _v3(p: PackedFloat32Array) -> PackedVector3Array:
	var o := PackedVector3Array(); o.resize(p.size() / 3)
	for i in o.size(): o[i] = Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2])
	return o
static func _v2(p: PackedFloat32Array) -> PackedVector2Array:
	var o := PackedVector2Array(); o.resize(p.size() / 2)
	for i in o.size(): o[i] = Vector2(p[i * 2], p[i * 2 + 1])
	return o
