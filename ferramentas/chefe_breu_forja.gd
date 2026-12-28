extends SceneTree
## Assa o .bin de ferramentas/chefes/breu.py em assets/malhas/chefe_breu.res (metas "malhas" e "dados"). Uso: godot --headless -s res://ferramentas/chefe_breu_forja.gd -- arq.bin saida.res
## A escultura sai fina e uniforme; aqui o simplificador do Godot junta os triângulos das partes lisas até o teto de cada superfície (meta "teto") e gera os níveis de longe.
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	_forja(a[0], a[1])
	quit()
func _forja(ent: String, sai: String) -> void:
	var f := FileAccess.open(ent, FileAccess.READ); var tam := f.get_32(); var cab: Dictionary = JSON.parse_string(f.get_buffer(tam).get_string_from_utf8()); var ini := 4 + tam; var ms := {}; var teto: Dictionary = cab.meta.teto
	var fmt := (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT) | (Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM1_SHIFT)
	for s: Dictionary in cab.sup:
		var n := int(s.n); f.seek(ini + int(s.of)); var fl := func(q: int) -> PackedByteArray: return f.get_buffer(n * q * 4)
		var nome: String = s.nome; var cru := nome.begins_with("~"); nome = nome.trim_prefix("~")
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = fl.call(3).to_vector3_array(); ar[Mesh.ARRAY_NORMAL] = fl.call(3).to_vector3_array(); ar[Mesh.ARRAY_TANGENT] = fl.call(4).to_float32_array(); ar[Mesh.ARRAY_COLOR] = fl.call(4).to_color_array(); ar[Mesh.ARRAY_TEX_UV] = fl.call(2).to_vector2_array(); ar[Mesh.ARRAY_TEX_UV2] = fl.call(2).to_vector2_array(); ar[Mesh.ARRAY_CUSTOM0] = fl.call(4).to_float32_array(); ar[Mesh.ARRAY_CUSTOM1] = fl.call(4).to_float32_array(); ar[Mesh.ARRAY_BONES] = f.get_buffer(n * 16).to_int32_array(); ar[Mesh.ARRAY_WEIGHTS] = fl.call(4).to_float32_array(); ar[Mesh.ARRAY_INDEX] = f.get_buffer(int(s.m) * 4).to_int32_array()
		var m := ArrayMesh.new()
		if cru: ar[Mesh.ARRAY_CUSTOM0] = null; ar[Mesh.ARRAY_CUSTOM1] = null; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar)
		else:
			var alvo := int(teto.get(nome, 1 << 30)) * 3; var im := _im(ar, fmt); im.generate_lods(25.0, 60.0, []); var idx: PackedInt32Array = ar[Mesh.ARRAY_INDEX]
			for i in im.get_surface_lod_count(0):
				if idx.size() <= alvo: break
				idx = im.get_surface_lod_indices(0, i)
			ar = _enxuga(ar, idx); im = _im(ar, fmt); im.generate_lods(25.0, 60.0, []); m = im.get_mesh(); print("  ", nome, " ", int(s.m) / 3, " -> ", idx.size() / 3, " triângulos, ", (ar[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), " vértices; níveis ", range(im.get_surface_lod_count(0)).map(func(l: int) -> int: return im.get_surface_lod_indices(0, l).size() / 3))
		ms[nome] = m
	var r := Resource.new(); cab.meta.erase("teto"); r.set_meta("malhas", ms); r.set_meta("dados", cab.meta); print(sai, " ", error_string(ResourceSaver.save(r, sai, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.open(sai, FileAccess.READ).get_length() / 1000, " kB")
static func _im(ar: Array, fmt: int) -> ImporterMesh: var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, null, "s", fmt); return im
## Fica só com os vértices que os triângulos escolhidos usam
static func _enxuga(ar: Array, idx: PackedInt32Array) -> Array:
	var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var novo := PackedInt32Array(); novo.resize(v.size()); novo.fill(-1); var usa := PackedInt32Array(); var ni := PackedInt32Array(); ni.resize(idx.size())
	for i in idx.size():
		var q := idx[i]
		if novo[q] < 0: novo[q] = usa.size(); usa.append(q)
		ni[i] = novo[q]
	var o := []; o.resize(Mesh.ARRAY_MAX); o[Mesh.ARRAY_INDEX] = ni
	for c: int in [Mesh.ARRAY_VERTEX, Mesh.ARRAY_NORMAL, Mesh.ARRAY_TANGENT, Mesh.ARRAY_COLOR, Mesh.ARRAY_TEX_UV, Mesh.ARRAY_TEX_UV2, Mesh.ARRAY_CUSTOM0, Mesh.ARRAY_CUSTOM1, Mesh.ARRAY_BONES, Mesh.ARRAY_WEIGHTS]:
		var e: Variant = ar[c]; var p: int = e.size() / v.size(); var s: Variant = e.duplicate(); s.resize(usa.size() * p)
		for i in usa.size(): for j in p: s[i * p + j] = e[usa[i] * p + j]
		o[c] = s
	return o
