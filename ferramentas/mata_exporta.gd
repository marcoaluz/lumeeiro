extends SceneTree
## Passo 1 da oficina da mata: grava o relevo e os obstáculos de Mapa em construido/ para o Python modelar em cima deles.
func _init() -> void:
	var n := 1088; var a := PackedFloat32Array(); a.resize(n * n)
	for j in n: for i in n: a[j * n + i] = Mapa.altura((i - n / 2) * 0.5, (j - n / 2) * 0.5)
	DirAccess.make_dir_recursive_absolute("res://construido"); var f := FileAccess.open("res://construido/altura.f32", FileAccess.WRITE); f.store_buffer(a.to_byte_array()); f.close(); var l := []
	for o: Dictionary in Mapa.obstaculos():
		var p := []; for q: Vector3 in o.pts: p.append([q.x, q.y, q.z])
		var d := {"t": o.t, "id": o.id, "pts": p, "r": o.r, "oco": o.oco}
		if o.has("chapeu"): d.c = [o.chapeu.c.x, o.chapeu.c.y, o.chapeu.c.z]; d.rx = o.chapeu.rx; d.ry = o.chapeu.ry; d.fam = o.familia
		l.append(d)
	f = FileAccess.open("res://construido/obs.json", FileAccess.WRITE); f.store_string(JSON.stringify(l, "", false, true)); f.close(); quit()
