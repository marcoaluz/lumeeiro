extends SceneTree
## Passo 1 da oficina do Brejo e da Copa: grava relevo (o chão de verdade, MapaTerras.terreno), obstáculos e lugares em construido/ para o Python modelar em cima.
## Uso: godot --headless --path . -s ferramentas/terras/bc_exporta.gd -- brejo copa
func _init() -> void:
	DirAccess.make_dir_recursive_absolute("res://construido"); var q := OS.get_cmdline_user_args(); if q.is_empty(): q = PackedStringArray(["brejo", "copa"])
	for nome in q:
		Mapa.troca({"brejo": Mapa.BREJO, "copa": Mapa.COPA}[nome]); var n := 1088; var a := PackedFloat32Array(); a.resize(n * n)
		for j in n: for i in n: a[j * n + i] = MapaTerras.terreno((i - n / 2) * 0.5, (j - n / 2) * 0.5)
		var f := FileAccess.open("res://construido/%s_altura.f32" % nome, FileAccess.WRITE); f.store_buffer(a.to_byte_array()); f.close(); var l := []
		for o: Dictionary in Mapa.obstaculos():
			var p := []; for v: Vector3 in o.pts: p.append([v.x, v.y, v.z])
			var d := {"t": o.t, "id": o.id, "pts": p, "r": o.r, "oco": o.oco}; for k: String in ["familia", "alto", "espiga"]: if o.has(k): d[k] = o[k]
			l.append(d)
		var fl := []; for v in Mapa.FLORES: fl.append([v.x, v.y])
		var se := []; for v: Vector3 in Mapa.sementes(): se.append([v.x, v.y, v.z])
		var il := []; if nome == "copa": for i: Array in MapaTerras.ilhas(): il.append([i[0].x, i[0].y, i[1], i[2]])
		f = FileAccess.open("res://construido/%s_mapa.json" % nome, FileAccess.WRITE); f.store_string(JSON.stringify({"obs": l, "flores": fl, "sementes": se, "ilhas": il, "inicio": [Mapa.INICIO.x, Mapa.INICIO.y], "arena": [Mapa.ARENA.x, Mapa.ARENA.y], "raio": Mapa.RAIO}, "", false, true)); f.close(); print(nome, " obstáculos ", l.size())
	quit()
