extends SceneTree
## construido/<nome>.bin (Python) -> assets/malhas/<nome>.res: um Resource com meta "malhas" {peça: ArrayMesh}, com níveis de detalhe.
## Uso: cabeca.sh <projeto> -s ferramentas/povo/assar.gd -- heroi_forma vagalume_pisco ...
func _init() -> void:
	for nome: String in OS.get_cmdline_user_args():
		var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://construido/%s.json" % nome)); var f := FileAccess.open("res://construido/%s.bin" % nome, FileAccess.READ); var r := Resource.new(); var ms := {}; var tri := 0
		for k: String in d: ms[k] = _malha(d[k], f); for s: int in ms[k].get_surface_count(): tri += ms[k].surface_get_array_index_len(s) / 3
		var arq := "res://assets/malhas/%s.res" % nome; r.set_meta("malhas", ms); var e := ResourceSaver.save(r, arq, 0); print("%s: %d peças, %d triângulos, %.2f MB %s" % [arq, ms.size(), tri, FileAccess.open(arq, FileAccess.READ).get_length() / 1e6, error_string(e)])
	quit()
func _le(f: FileAccess, a: Array) -> PackedByteArray: f.seek(int(a[0])); return f.get_buffer(int(a[1]))
func _malha(sup: Array, f: FileAccess) -> ArrayMesh:
	var o := ArrayMesh.new()
	for s: Dictionary in sup:
		var fl := Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES; var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = _v3(_le(f, s.V)); a[Mesh.ARRAY_NORMAL] = _v3(_le(f, s.N)); if s.uv: a[Mesh.ARRAY_TEX_UV] = _v2(_le(f, s.UV))
		if s.uv2: a[Mesh.ARRAY_TEX_UV2] = _v2(_le(f, s.UV2))
		a[Mesh.ARRAY_INDEX] = _le(f, s.I).to_int32_array(); var c := _le(f, s.C).to_float32_array(); var cs := PackedColorArray(); cs.resize(c.size() / 4)
		for i in cs.size(): cs[i] = Color(c[i * 4], c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = cs
		if s.morfa: a[Mesh.ARRAY_CUSTOM0] = _le(f, s.K0); a[Mesh.ARRAY_CUSTOM1] = _le(f, s.K1); fl |= (Mesh.ARRAY_CUSTOM_RGBA_HALF << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA8_SNORM << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
		var lods := {}; var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", fl); im.generate_lods(60, 25, [])
		for i in im.get_surface_lod_count(0): lods[im.get_surface_lod_size(0, i)] = im.get_surface_lod_indices(0, i)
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
