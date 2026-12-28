extends SceneTree
## Passo 1 da oficina das terras (campo, gruta e cerne): grava o relevo, o teto e os obstáculos em construido/<terra>/ para o Python modelar em cima.
## Uso: godot --headless --path . -s ferramentas/terras/campo_exporta.gd -- campo|gruta|cerne
func _init() -> void:
	var q := OS.get_cmdline_user_args(); var nome := q[0] if not q.is_empty() else "campo"; Mapa.troca({"gruta": Mapa.GRUTA, "cerne": Mapa.CERNE}.get(nome, Mapa.CAMPO)); var pasta := "res://construido/%s/" % nome; DirAccess.make_dir_recursive_absolute(pasta)
	_mapa(pasta + "altura.f32", func(x: float, z: float) -> float: return Mapa.altura(x, z))
	if nome == "gruta": _mapa(pasta + "teto.f32", func(x: float, z: float) -> float: return Mapa.teto(x, z))
	var l := []
	for o: Dictionary in Mapa.obstaculos():
		var p := []; for v: Vector3 in o.pts: p.append([v.x, v.y, v.z])
		var d := {"t": o.t, "id": o.id, "pts": p, "r": o.r, "oco": o.oco, "fam": o.get("familia", 0), "cima": o.get("cima", 1.0), "alto": o.get("alto", 0.0)}
		if o.has("chapeu"): d.c = [o.chapeu.c.x, o.chapeu.c.y, o.chapeu.c.z]; d.rx = o.chapeu.rx; d.ry = o.chapeu.ry
		l.append(d)
	_texto(pasta + "obs.json", l); var te := []
	for t: Dictionary in MapaTerras.teias(): te.append({"c": [t.c.x, t.c.y, t.c.z], "n": [t.n.x, t.n.y, t.n.z], "r": t.r})
	var fl := []; for f in Mapa.FLORES: fl.append([f.x, f.y])
	_texto(pasta + "lugar.json", {"teias": te, "flores": fl, "inicio": [Mapa.INICIO.x, Mapa.INICIO.y], "arena": [Mapa.ARENA.x, Mapa.ARENA.y], "raio": Mapa.RAIO}); print(nome, " ", l.size(), " obstáculos"); quit()
func _texto(arq: String, v: Variant) -> void: var f := FileAccess.open(arq, FileAccess.WRITE); f.store_string(JSON.stringify(v, "", false, true)); f.close()
func _mapa(arq: String, f: Callable) -> void:
	var n := 1088; var a := PackedFloat32Array(); a.resize(n * n)
	for j in n: for i in n: a[j * n + i] = f.call((i - n / 2) * 0.5, (j - n / 2) * 0.5)
	var h := FileAccess.open(arq, FileAccess.WRITE); h.store_buffer(a.to_byte_array()); h.close()
