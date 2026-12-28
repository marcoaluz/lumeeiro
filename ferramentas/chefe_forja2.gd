extends SceneTree
## Como chefe_forja.gd, para os chefes da expansão: cada superfície do .bin vira uma malha própria num só .res (metas "malhas" e "dados").
## Uso: godot --headless -s res://ferramentas/chefe_forja2.gd -- arq.bin saida.res [...]
func _init() -> void:
	var a := OS.get_cmdline_user_args()
	for i in range(0, a.size() - 1, 2): _forja(a[i], a[i + 1])
	quit()
func _forja(ent: String, sai: String) -> void:
	var f := FileAccess.open(ent, FileAccess.READ); var tam := f.get_32(); var cab: Dictionary = JSON.parse_string(f.get_buffer(tam).get_string_from_utf8()); var ini := 4 + tam; var ms := {}; var sem_k: Array = cab.meta.get("sem_k", []); var com_osso: Array = cab.meta.get("com_osso", [])
	for s: Dictionary in cab.sup:
		var n := int(s.n); f.seek(ini + int(s.of)); var fl := func(q: int) -> PackedByteArray: return f.get_buffer(n * q * 4)
		var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = fl.call(3).to_vector3_array(); ar[Mesh.ARRAY_NORMAL] = fl.call(3).to_vector3_array(); ar[Mesh.ARRAY_TANGENT] = fl.call(4).to_float32_array(); ar[Mesh.ARRAY_COLOR] = fl.call(4).to_color_array(); ar[Mesh.ARRAY_TEX_UV] = fl.call(2).to_vector2_array(); ar[Mesh.ARRAY_TEX_UV2] = fl.call(2).to_vector2_array(); var k: PackedFloat32Array = fl.call(4).to_float32_array(); var ossos: PackedInt32Array = f.get_buffer(n * 16).to_int32_array(); var pesos: PackedFloat32Array = fl.call(4).to_float32_array(); ar[Mesh.ARRAY_INDEX] = f.get_buffer(int(s.m) * 4).to_int32_array(); var fmt := 0
		if not s.nome in sem_k: ar[Mesh.ARRAY_CUSTOM0] = k; fmt = Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT
		if s.nome in com_osso: ar[Mesh.ARRAY_BONES] = ossos; ar[Mesh.ARRAY_WEIGHTS] = pesos
		var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, fmt); ms[s.nome] = m
	var r := Resource.new(); r.set_meta("malhas", ms); r.set_meta("dados", cab.meta); print(sai, " ", error_string(ResourceSaver.save(r, sai, ResourceSaver.FLAG_COMPRESS)), " ", FileAccess.open(sai, FileAccess.READ).get_length() / 1000, " kB")
