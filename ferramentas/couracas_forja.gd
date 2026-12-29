extends SceneTree
## Grava assets/malhas/couracas.res com as peças de ferramentas/couracas_corta.py (meta "malhas": nome -> ArrayMesh, com níveis de detalhe). UV2.x é a ordem em que a peça cresce.
## Uso: godot --headless -s res://ferramentas/couracas_forja.gd -- SAIDA.bin
func _init() -> void:
	var f := FileAccess.open(OS.get_cmdline_user_args()[0], FileAccess.READ); var tam := f.get_32(); var cab: Array = JSON.parse_string(f.get_buffer(tam).get_string_from_utf8()); var ini := 4 + tam; var r := Resource.new(); var ms := {}
	for q: Dictionary in cab:
		var n := int(q.v); f.seek(ini + int(q.of)); var d := f.get_buffer(n * 36).to_float32_array(); var ix := f.get_buffer(int(q.i) * 4).to_int32_array(); var v := PackedVector3Array(); var no := PackedVector3Array(); var uv := PackedVector2Array(); var u2 := PackedVector2Array()
		for i in n: var o := i * 9; v.append(Vector3(d[o], d[o + 1], d[o + 2])); no.append(Vector3(d[o + 3], d[o + 4], d[o + 5])); uv.append(Vector2(d[o + 6], d[o + 7])); u2.append(Vector2(d[o + 8], 0.0))
		var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_NORMAL] = no; a[Mesh.ARRAY_TEX_UV] = uv; a[Mesh.ARRAY_TEX_UV2] = u2; a[Mesh.ARRAY_INDEX] = ix
		var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a); im.generate_lods(40.0, 0.0, []); ms[String(q.nome)] = im.get_mesh(); print(q.nome, " ", n, " pontos, detalhes ", im.get_surface_lod_count(0))
	r.set_meta("malhas", ms); print("gravou ", ResourceSaver.save(r, "res://assets/malhas/couracas.res")); quit()
