extends SceneTree
## Acha tronco e cogumelo da Mata com a base no ar. Divide a base em 24 fatias e mede, em cada uma, a distância do ponto mais baixo da malha até o chão.
## Acusa quem tem 3 fatias ou mais (45 graus) a mais de FOLGA do chão. Raiz em arco e cipó ficam de fora: neles o vão é de propósito.
## godot --headless -s testes/base_teste.gd [-- quantos=12]     A foto continua obrigatória: o número só diz onde olhar.
const FATIAS := 24; const FOLGA := 0.3
func _init() -> void:
	var quantos := 12; for x in OS.get_cmdline_user_args(): if x.begins_with("quantos="): quantos = int(x.get_slice("=", 1))
	Mapa.troca(Mapa.MATA); var malhas: Dictionary = load("res://assets/mata/formas.res").get_meta("malhas"); var por_id := {}; var total := {}; var ruins: Array = []; var conta := {}
	for o: Dictionary in Mapa.obstaculos(): por_id[int(o.id)] = o
	for nome: String in malhas:
		var tipo := nome.get_slice("_", 0); if not tipo in ["tronco", "cogumelo"]: continue
		total[tipo] = int(total.get(tipo, 0)) + 1; var o: Dictionary = por_id[int(nome.get_slice("_", 1))]; var c := Vector2(o.pts[0].x, o.pts[0].z)
		var vao := PackedFloat32Array(); vao.resize(FATIAS); vao.fill(1e9); var malha: Mesh = malhas[nome]; var onde := {}
		for s in malha.get_surface_count():
			for v: Vector3 in malha.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var k := int(fposmod(Vector2(v.x - c.x, v.z - c.y).angle(), TAU) / TAU * FATIAS) % FATIAS; var d := v.y - Mapa.altura(v.x, v.z)
				if d < vao[k]: vao[k] = d; onde[k] = v
		var no_ar := 0; var pior := 0.0; var p := Vector3.ZERO
		for k in FATIAS:
			if vao[k] > FOLGA and vao[k] < 1e8:
				no_ar += 1
				if vao[k] > pior: pior = vao[k]; p = onde[k]
		if no_ar >= 3: ruins.append([pior, nome, no_ar, c, p]); conta[tipo] = int(conta.get(tipo, 0)) + 1
	ruins.sort_custom(func(a: Array, b: Array) -> bool: return a[0] > b[0])
	for t: String in total: print("BASE %-9s %d de %d com a base no ar" % [t, int(conta.get(t, 0)), total[t]])
	for r: Array in ruins.slice(0, quantos): print("  %-14s vão de %.1f, %d de %d fatias | centro (%.1f, %.1f) | olhe de (%.1f, %.1f, %.1f)" % [r[1], r[0], r[2], FATIAS, r[3].x, r[3].y, r[4].x, r[4].y, r[4].z])
	print("RESULTADO: ", "OK" if ruins.is_empty() else "%d SEM APOIO" % ruins.size()); quit(0 if ruins.is_empty() else 1)
