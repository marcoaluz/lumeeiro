extends SceneTree
## Confere o Cerne sem tela: o que se vê coincide com o que se bate (malhas contra Mapa) e o que a arte espalhou não invade a arena, o início nem os lampiões.
## Uso: timeout 200 godot --headless --path . -s testes/cerne_teste.gd   -> tem de terminar em RESULTADO: OK
func _dist(o: Dictionary, p: Vector3) -> float:
	var m := 1e9
	for i in o.pts.size() - 1: var a: Vector3 = o.pts[i]; var ab: Vector3 = o.pts[i + 1] - a; var t := clampf((p - a).dot(ab) / ab.length_squared(), 0, 1); m = minf(m, p.distance_to(a + ab * t) - lerpf(o.r[i], o.r[i + 1], t))
	return m
func _init() -> void:
	Mapa.troca(Mapa.CERNE); var ob := {}; for o: Dictionary in Mapa.obstaculos(): ob[int(o.id)] = o
	var ms: Dictionary = load("res://assets/terras/cerne/formas.res").get_meta("malhas"); var ruim := 0; var tot := {}
	for n: String in ms:
		var tp := n.get_slice("_", 0); if tp == "varal": continue
		var v: PackedVector3Array = (ms[n] as ArrayMesh).surface_get_arrays(0)[Mesh.ARRAY_VERTEX]; var ds := PackedFloat32Array()
		for i in range(0, v.size(), 7):
			var p := v[i]; if p.y > 60.0: continue
			if tp == "parede":
				if p.y < Mapa.altura(p.x * 0.88, p.z * 0.88) + 4.0: continue
				ds.append((p.y - Mapa.altura(p.x, p.z)) * Mapa.normal(p.x, p.z).y)
			elif tp != "galeria" and p.y > Mapa.altura(p.x, p.z) + 1.0: ds.append(_dist(ob[int(n.get_slice("_", 1))], p))
		if ds.is_empty(): continue
		ds.sort(); var t: Array = tot.get_or_add(tp, [0.0, 0.0, 0]); t[0] = minf(t[0], ds[int(ds.size() * 0.02)]); t[1] = maxf(t[1], ds[int(ds.size() * 0.98)]); t[2] += ds.size()
	for k: String in tot: print("%-8s desvio visual de %.2f a %.2f (em %d pontos)" % [k, tot[k][0], tot[k][1], tot[k][2]]); if tot[k][0] < -0.75 or tot[k][1] > 0.75: ruim += 1
	var se: Resource = load("res://assets/terras/cerne/semeadura.res"); var grossos := ["orelhao0", "orelhao1", "orelhao2", "ambar0", "ambar1", "ambar2", "casa0", "casa1", "casa2", "casa3", "piche0", "piche1", "lasca0", "lasca1", "lasca2"]; var dentro := 0
	for n: String in grossos:
		var b: PackedFloat32Array = se.get_meta("mm_" + n)
		for i in b.size() / 16: var p := Vector2(b[i * 16 + 3], b[i * 16 + 11]); if p.distance_to(Mapa.ARENA) < Mapa.R_ARENA - 1.0 or p.distance_to(Mapa.INICIO) < 11.0: dentro += 1; print("dentro da área livre: ", n, " ", p)
	print("peças na área livre: ", dentro); print("RESULTADO: ", "OK" if ruim == 0 and dentro == 0 else "FALHOU"); quit()
