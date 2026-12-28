extends SceneTree
## Confere as seis terras: conta obstáculos, sementes livres e se há caminho de voo do início até cada semente, flor e arena. Desenha um mapa por terra.
func _init() -> void:
	var ruim := 0
	for m in 6:
		Mapa.troca(m); var t0 := Time.get_ticks_msec(); var c := {}; for o: Dictionary in Mapa.obstaculos(): c[o.t] = c.get(o.t, 0) + 1
		var s := Mapa.sementes(); var de := Vector3(Mapa.INICIO.x, Mapa.altura(Mapa.INICIO.x, Mapa.INICIO.y) + 3.0, Mapa.INICIO.y); var falta := []
		var alvos := {}; for i in s.size(): alvos["semente%d" % i] = s[i]
		for i in Mapa.FLORES.size(): var f := Mapa.FLORES[i]; alvos["flor%d" % i] = Vector3(f.x, Mapa.altura(f.x, f.y) + 7.0, f.y)
		alvos["arena"] = Vector3(Mapa.ARENA.x, Mapa.altura(Mapa.ARENA.x, Mapa.ARENA.y) + 8.0, Mapa.ARENA.y)
		for k: String in alvos: var r := Mapa.caminho(de, alvos[k], 40000); if r.is_empty() or r[-1].distance_to(alvos[k]) > 3.5: falta.append(k)
		ruim += falta.size(); print("%s: %s sementes %d teias %d sem caminho %s %d ms" % [Mapa.NOMES[m], c, s.size(), MapaTerras.teias().size() if m == 3 else 0, falta, Time.get_ticks_msec() - t0])
		var n := 420; var im := Image.create_empty(n, n, false, Image.FORMAT_RGB8); var e := Mapa.RAIO * 2.2 / n
		for y in n: for x in n: var p := Vector2(x - n / 2, y - n / 2) * e; var h := Mapa.altura(p.x, p.y); var w := Mapa.molhado(p.x, p.y) or m == 4 and h <= 0.0; im.set_pixel(x, y, Color(0.05, 0.12, 0.25) if w else Color(0.15, 0.3, 0.12).lerp(Color(0.9, 0.85, 0.6), clampf(h / 30.0, 0, 1)))
		for o: Dictionary in Mapa.obstaculos():
			for i in o.pts.size() - 1:
				for k in 12: var p: Vector3 = (o.pts[i] as Vector3).lerp(o.pts[i + 1], k / 12.0); var r := maxi(1, int(lerpf(o.r[i], o.r[i + 1], k / 12.0) / e)); var q := Vector2i(int(p.x / e) + n / 2, int(p.z / e) + n / 2); im.fill_rect(Rect2i(q - Vector2i.ONE * r, Vector2i.ONE * r * 2), [Color.SADDLE_BROWN, Color.PERU, Color.TAN, Color.HOT_PINK, Color.GRAY, Color.LIME_GREEN, Color.MEDIUM_PURPLE, Color.CYAN][o.t])
		for f in Mapa.FLORES + [Mapa.INICIO, Mapa.ARENA]: var q := Vector2i(int(f.x / e) + n / 2, int(f.y / e) + n / 2); im.fill_rect(Rect2i(q - Vector2i.ONE * 5, Vector2i.ONE * 10), Color.RED)
		for p: Vector3 in s: var q := Vector2i(int(p.x / e) + n / 2, int(p.z / e) + n / 2); im.fill_rect(Rect2i(q - Vector2i.ONE * 3, Vector2i.ONE * 6), Color.YELLOW)
		im.save_png("user://mapa_%s.png" % Mapa.NOMES[m])
	print("RESULTADO: ", "OK" if ruim == 0 else "FALTAM %d" % ruim); quit()
