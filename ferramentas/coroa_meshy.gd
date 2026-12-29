extends SceneTree
## A coroa do Besouro Rei: a forma vem do Meshy (D:/DEV/lumeeiro/pedras-meshy/coroa-do-rei.glb), a pele é shaders/heroi_coroa.gdshader com assets/texturas/coroa_rei.jpg
## (R claro e escuro da gravura, G onde é âmbar, B aspereza). Uso: godot --headless --path . -s res://ferramentas/coroa_meshy.gd -- CAMINHO.glb
## Grava assets/malhas/coroa_rei.res: raio 1 na faixa, y 0 na beira de baixo.
func _init() -> void:
	var d := GLTFDocument.new(); var s := GLTFState.new(); if d.append_from_file(OS.get_cmdline_user_args()[0], s) != OK: quit(1); return
	var no := d.generate_scene(s); var mi: MeshInstance3D = no.find_children("*", "MeshInstance3D", true, false)[0]; var a := mi.mesh.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var y0 := 1e9; var y1 := -1e9
	for p in v: y0 = minf(y0, p.y); y1 = maxf(y1, p.y)
	var r := 0.0; for p in v: if p.y < lerpf(y0, y1, 0.08): r = maxf(r, Vector2(p.x, p.z).length())
	for i in v.size(): v[i] = (v[i] - Vector3(0, y0, 0)) / r
	var b := []; b.resize(Mesh.ARRAY_MAX); b[Mesh.ARRAY_VERTEX] = v; b[Mesh.ARRAY_NORMAL] = a[Mesh.ARRAY_NORMAL]; b[Mesh.ARRAY_TEX_UV] = a[Mesh.ARRAY_TEX_UV]; b[Mesh.ARRAY_INDEX] = a[Mesh.ARRAY_INDEX]; var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, b); im.generate_lods(40.0, 0.0, [])
	var m := im.get_mesh(); print("coroa ", v.size(), " pontos, altura ", (y1 - y0) / r, " ", ResourceSaver.save(m, "res://assets/malhas/coroa_rei.res")); no.free(); quit()
