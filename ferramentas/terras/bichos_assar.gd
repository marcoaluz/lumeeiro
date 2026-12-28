extends SceneTree
## construido/bichos_terras.bin (Python) -> assets/malhas/bichos_terras.res: um ArrayMesh por bicho, com superfícies "corpo", "pelo" e "asa".
## O corpo ganha níveis de detalhe automáticos; no pelo, cada nível desenha só uma parte dos fios (a ordem já vem sorteada).
## Uso: cabeca.sh <projeto> -s ferramentas/terras/bichos_assar.gd
func _init() -> void:
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://construido/bichos_terras.json")); var f := FileAccess.open("res://construido/bichos_terras.bin", FileAccess.READ); var r := Resource.new(); var ms := {}
	for k: String in d: ms[k] = _malha(d[k], f); print(k, " ", ms[k].get_surface_count(), " superfícies")
	r.set_meta("malhas", ms); ResourceSaver.save(r, "res://assets/malhas/bichos_terras.res", ResourceSaver.FLAG_COMPRESS); print(FileAccess.open("res://assets/malhas/bichos_terras.res", FileAccess.READ).get_length() / 1e6, " MB"); quit()
func _le(f: FileAccess, a: Array) -> PackedByteArray: f.seek(int(a[0])); return f.get_buffer(int(a[1]))
func _malha(sup: Array, f: FileAccess) -> ArrayMesh:
	var o := ArrayMesh.new(); var fl := 0
	for k in 3: fl |= Mesh.ARRAY_CUSTOM_RGBA_HALF << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + Mesh.ARRAY_FORMAT_CUSTOM_BITS * k)
	for s: Dictionary in sup:
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = _v3(_le(f, s.V)); a[Mesh.ARRAY_NORMAL] = _v3(_le(f, s.N)); a[Mesh.ARRAY_TEX_UV] = _v2(_le(f, s.UV)); a[Mesh.ARRAY_TEX_UV2] = _v2(_le(f, s.UV2)); var idx := _le(f, s.I).to_int32_array(); a[Mesh.ARRAY_INDEX] = idx; var c := _le(f, s.C).to_float32_array(); var cs := PackedColorArray(); cs.resize(c.size() / 4)
		for i in cs.size(): cs[i] = Color(c[i * 4], c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = cs; for k in 3: a[Mesh.ARRAY_CUSTOM0 + k] = _le(f, s["K%d" % k])
		var lods := {}
		if s.n == "corpo":
			var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", fl); im.generate_lods(60, 25, [])
			for i in im.get_surface_lod_count(0): lods[im.get_surface_lod_size(0, i)] = im.get_surface_lod_indices(0, i)
		elif s.n == "pelo": # perto, só os fios finos; longe, poucos finos e todos os grossos
			var fino := idx.slice(0, int(s.fino)); var grosso := idx.slice(int(s.fino)); a[Mesh.ARRAY_INDEX] = fino
			for q: Array in [[0.0045, 0.60], [0.009, 0.25], [0.018, 0.0]]: var l := fino.slice(0, int(fino.size() / 9 * float(q[1])) * 9); l.append_array(grosso); if l.size() > 0: lods[q[0]] = l
		o.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a, [], lods, fl); o.surface_set_name(o.get_surface_count() - 1, s.n)
	return o
func _v3(b: PackedByteArray) -> PackedVector3Array:
	var f := b.to_float32_array(); var o := PackedVector3Array(); o.resize(f.size() / 3)
	for i in o.size(): o[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
	return o
func _v2(b: PackedByteArray) -> PackedVector2Array:
	var f := b.to_float32_array(); var o := PackedVector2Array(); o.resize(f.size() / 2)
	for i in o.size(): o[i] = Vector2(f[i * 2], f[i * 2 + 1])
	return o
