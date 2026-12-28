extends SceneTree
func _init() -> void:
	var t := Time.get_ticks_msec(); var o := Mapa.obstaculos(); print("obstáculos ", o.size(), " em ", Time.get_ticks_msec() - t, " ms"); var c := {}
	for x: Dictionary in o: c[x.t] = c.get(x.t, 0) + 1
	print(c); t = Time.get_ticks_usec(); for i in 2000: Mapa.colide(Vector3(randf_range(-200, 200), randf_range(0, 30), randf_range(-200, 200)), 0.6)
	print("colide ", (Time.get_ticks_usec() - t) / 2000.0, " us"); var f := FileAccess.open("res://construido/mapa.json", FileAccess.WRITE); var hs: Array = []
	for z in range(-260, 261, 4): hs.append(range(-260, 261, 4).map(func(x: int) -> float: return snappedf(Mapa.altura(x, z), 0.1)))
	f.store_string(JSON.stringify({"h": hs, "o": o.map(func(x: Dictionary) -> Array: return [x.t, x.pts.map(func(p: Vector3) -> Array: return [p.x, p.y, p.z]), x.r, x.oco, x.chapeu.rx if x.has("chapeu") else 0])})); quit()
