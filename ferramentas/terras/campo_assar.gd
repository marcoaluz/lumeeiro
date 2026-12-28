extends SceneTree
## Último passo da oficina das terras: construido/<terra>/*.bin (Python) -> assets/terras/<terra>/*.res comprimidos, com níveis de detalhe automáticos.
## Uso: godot --headless --path . -s ferramentas/terras/campo_assar.gd -- campo|gruta|cerne [cabecas formas plantas semeadura relevo ...]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var terra := a[0]; var de := "res://construido/%s/" % terra; var para := "res://assets/terras/%s/" % terra; DirAccess.make_dir_recursive_absolute(para); var q := a.slice(1); if q.is_empty(): q = PackedStringArray(["cabecas", "formas", "plantas", "semeadura", "relevo"] if terra == "campo" else ["formas", "plantas", "semeadura", "relevo"])
	for n in q:
		var t := Time.get_ticks_msec(); var r := Resource.new()
		if n == "relevo":
			for k in (["relevo", "teto"] if terra == "gruta" else ["relevo"]):
				var im := Image.create_from_data(544, 544, false, Image.FORMAT_RF, FileAccess.get_file_as_bytes(de + (k if k == "relevo" else "teto_m") + ".f32")); if terra == "cerne": im.convert(Image.FORMAT_RH)  # meio peso
				r.set_meta(k, im)
		else:
			var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(de + n + ".json")); var f := FileAccess.open(de + n + ".bin", FileAccess.READ); var ms := {}
			for k: String in d.malhas: ms[k] = malha(d.malhas[k], f)
			r.set_meta("malhas", ms)
			for k: String in d.extras: r.set_meta(k, le(f, d.extras[k]).to_float32_array())
		ResourceSaver.save(r, para + n + ".res", ResourceSaver.FLAG_COMPRESS); print(terra, "/", n, " ", (Time.get_ticks_msec() - t) / 1000.0, " s ", FileAccess.open(para + n + ".res", FileAccess.READ).get_length() / 1e6, " MB")
	quit()
func le(f: FileAccess, a: Array) -> PackedByteArray: f.seek(int(a[0])); return f.get_buffer(int(a[1]))
func malha(sup: Array, f: FileAccess) -> ArrayMesh:
	var im := ImporterMesh.new(); var lod := true
	for s: Dictionary in sup:
		var a := []; a.resize(Mesh.ARRAY_MAX); var fl := 0; a[Mesh.ARRAY_VERTEX] = v3(le(f, s.V)); a[Mesh.ARRAY_NORMAL] = v3(le(f, s.N)); a[Mesh.ARRAY_TEX_UV] = v2(le(f, s.UV)); a[Mesh.ARRAY_INDEX] = le(f, s.I).to_int32_array(); var c := le(f, s.C).to_float32_array(); var cs := PackedColorArray(); cs.resize(c.size() / 4)
		for i in cs.size(): cs[i] = Color(c[i * 4], c[i * 4 + 1], c[i * 4 + 2], c[i * 4 + 3])
		a[Mesh.ARRAY_COLOR] = cs; if s.has("UV2"): a[Mesh.ARRAY_TEX_UV2] = v2(le(f, s.UV2))
		if s.has("K0"):
			for k in 3:
				if s.has("K%d" % k): a[Mesh.ARRAY_CUSTOM0 + k] = le(f, s["K%d" % k]).to_float32_array(); fl |= Mesh.ARRAY_CUSTOM_RGBA_FLOAT << (Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT + Mesh.ARRAY_FORMAT_CUSTOM_BITS * k)
		else: fl |= Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES
		if not s.lod: lod = false
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", fl)
	if lod: im.generate_lods(60, 25, [])
	return im.get_mesh()
func v3(b: PackedByteArray) -> PackedVector3Array:
	var f := b.to_float32_array(); var o := PackedVector3Array(); o.resize(f.size() / 3)
	for i in o.size(): o[i] = Vector3(f[i * 3], f[i * 3 + 1], f[i * 3 + 2])
	return o
func v2(b: PackedByteArray) -> PackedVector2Array:
	var f := b.to_float32_array(); var o := PackedVector2Array(); o.resize(f.size() / 2)
	for i in o.size(): o[i] = Vector2(f[i * 2], f[i * 2 + 1])
	return o
