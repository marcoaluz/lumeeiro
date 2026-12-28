extends SceneTree
## Assa os .bin de ferramentas/chefes/sapo.py e teiu.py em ArrayMesh .res, com CUSTOM0 e CUSTOM1 e níveis de detalhe. Uso: godot --headless -s res://ferramentas/chefe_forja1.gd -- arq.bin saida.res [...]
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for i in range(0, a.size() - 1, 2): _forja(a[i], a[i + 1])
	quit()
func _forja(ent: String, sai: String) -> void:
	var f := FileAccess.open(ent, FileAccess.READ); var tam := f.get_32(); var cab: Dictionary = JSON.parse_string(f.get_buffer(tam).get_string_from_utf8()); var ini := 4 + tam; var im := ImporterMesh.new(); var nomes: Array[String] = []; var pecas := {}
	var fmt := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	for s: Dictionary in cab.sup:
		var n := int(s.n); f.seek(ini + int(s.of)); var fl := func(q: int) -> PackedFloat32Array: return f.get_buffer(n * q * 4).to_float32_array()
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = _v3(fl.call(3)); ar[Mesh.ARRAY_NORMAL] = _v3(fl.call(3)); ar[Mesh.ARRAY_TANGENT] = fl.call(4); var c: PackedFloat32Array = fl.call(4); var co := PackedColorArray(); co.resize(n)
		for i in n: co[i] = Color(c[i * 4], c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3])
		ar[Mesh.ARRAY_COLOR] = co; ar[Mesh.ARRAY_TEX_UV] = _v2(fl.call(2)); ar[Mesh.ARRAY_TEX_UV2] = _v2(fl.call(2)); ar[Mesh.ARRAY_CUSTOM0] = fl.call(4); ar[Mesh.ARRAY_CUSTOM1] = fl.call(4); var ossos := f.get_buffer(n * 16).to_int32_array(); var pesos: PackedFloat32Array = fl.call(4); ar[Mesh.ARRAY_INDEX] = f.get_buffer(int(s.m) * 4).to_int32_array()
		if String(s.nome).begins_with("_"): # nome com "_" = peça solta, sem ossos: malha própria no meta "pecas"
			var so := ImporterMesh.new(); so.add_surface(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, null, s.nome, fmt); pecas[String(s.nome).substr(1)] = _assa(so, [String(s.nome)]); continue
		ar[Mesh.ARRAY_BONES] = ossos; ar[Mesh.ARRAY_WEIGHTS] = pesos
		if String(s.nome).begins_with("+"): # "+" = peça à parte, mas com ossos (a cauda que se solta)
			var so := ImporterMesh.new(); so.add_surface(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, null, s.nome, fmt); pecas[String(s.nome).substr(1)] = _assa(so, [String(s.nome)]); continue
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, null, s.nome, fmt); nomes.append(s.nome)
	var m := _assa(im, nomes); m.set_meta("dados", cab.meta); m.set_meta("pecas", pecas); print(sai, " ", error_string(ResourceSaver.save(m, sai, ResourceSaver.FLAG_COMPRESS)))
static func _assa(im: ImporterMesh, nomes: Array[String]) -> ArrayMesh:
	im.generate_lods(25.0, 60.0, []); var m := im.get_mesh()
	for i in m.get_surface_count(): m.surface_set_name(i, nomes[i]); print("  ", nomes[i], " níveis: ", range(im.get_surface_lod_count(i)).map(func(l: int) -> int: return im.get_surface_lod_indices(i, l).size() / 3))
	return m
static func _v3(p: PackedFloat32Array) -> PackedVector3Array:
	var o := PackedVector3Array(); o.resize(p.size() / 3)
	for i in o.size(): o[i] = Vector3(p[i * 3], p[i * 3 + 1], p[i * 3 + 2])
	return o
static func _v2(p: PackedFloat32Array) -> PackedVector2Array:
	var o := PackedVector2Array(); o.resize(p.size() / 2)
	for i in o.size(): o[i] = Vector2(p[i * 2], p[i * 2 + 1])
	return o
