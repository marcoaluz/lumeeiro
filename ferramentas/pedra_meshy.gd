extends SceneTree
## Veste uma pedra do Campo com um modelo pronto (GLB do Meshy), no mesmo lugar e tamanho: cada ponto é puxado para rente à forma de colisão de Mapa.
## Uso: godot --headless --path . -s res://ferramentas/pedra_meshy.gd -- --glb=CAMINHO --pedra=7 [--giro=graus] [--maior] (--maior joga fora pedaços soltos, como o pedestal que às vezes vem embaixo)
## Grava assets/terras/campo/pedra_meshy_<id>.res. Só a forma é aproveitada: a pele é o material de pedra do jogo (COLOR: r = sombra rente ao chão, g = musgo, b = líquen).
func _malha(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D: return n
	for f: Node in n.get_children():
		var m := _malha(f); if m: return m
	return null
## distância do centro até a casca da colisão (duas bolas e o cone entre elas) nesta direção
func _casca(c: Vector3, d: Vector3, o: Dictionary) -> float:
	var a := 0.0; var b := 40.0
	for i in 28:
		var m := (a + b) * 0.5; var p := c + d * m; var ab: Vector3 = o.pts[1] - o.pts[0]; var t := clampf((p - (o.pts[0] as Vector3)).dot(ab) / ab.length_squared(), 0, 1)
		if p.distance_to((o.pts[0] as Vector3) + ab * t) < lerpf(o.r[0], o.r[1], t): a = m
		else: b = m
	return a
func _pele(p: Vector3, n: Vector3, fenda: float, ru: FastNoiseLite) -> Color:
	var r := ru.get_noise_3dv(p); return Color((0.4 + 0.6 * smoothstep(-0.4, 2.2, p.y - Mapa.altura(p.x, p.z))) * (1.0 - 0.55 * fenda), clampf(smoothstep(0.55, 0.95, n.y) * (0.45 + r * 0.8) + fenda * 0.3, 0, 1), clampf(0.40 + r * 0.9, 0, 1), 1)
## só o maior pedaço ligado da malha (pontos na mesma posição contam como um)
func _maior(v: PackedVector3Array, ind: PackedInt32Array) -> Array:
	var no := {}; var de := PackedInt32Array(); var pai := PackedInt32Array()
	for p in v:
		var ch := (p * 1e5).round(); if not no.has(ch): no[ch] = pai.size(); pai.append(pai.size())
		de.append(no[ch])
	var raiz := func(i: int) -> int:
		while pai[i] != i: pai[i] = pai[pai[i]]; i = pai[i]
		return i
	for t in range(0, ind.size(), 3):
		for j in [1, 2]: pai[raiz.call(de[ind[t + j]])] = raiz.call(de[ind[t]])
	var conta := {}; var melhor := -1
	for t in range(0, ind.size(), 3): var r: int = raiz.call(de[ind[t]]); conta[r] = conta.get(r, 0) + 1; melhor = r if melhor < 0 or conta[r] > conta[melhor] else melhor
	var novo := {}; var nv := PackedVector3Array(); var ni := PackedInt32Array()
	for t in range(0, ind.size(), 3):
		if raiz.call(de[ind[t]]) != melhor: continue
		for j in 3:
			var k := ind[t + j]; if not novo.has(k): novo[k] = nv.size(); nv.append(v[k])
			ni.append(novo[k])
	print("pedaços ", conta.size(), " tris de cada ", conta.values()); return [nv, ni]
func _init() -> void:
	var a := {}; for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	var id := int(a.get("--pedra", "7")); Mapa.troca(Mapa.CAMPO); var o := {}
	for x: Dictionary in Mapa.obstaculos(): if x.t == Mapa.PEDRA and x.id == id: o = x
	var doc := GLTFDocument.new(); var st := GLTFState.new(); var e := doc.append_from_file(a["--glb"], st)
	if o.is_empty() or e != OK: print("ERRO: pedra ou arquivo não encontrado"); quit(1); return
	var raiz := doc.generate_scene(st); var mi := _malha(raiz); var arr := mi.mesh.surface_get_arrays(0)
	var v: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]; var ind: PackedInt32Array = arr[Mesh.ARRAY_INDEX]; var uv: Variant = arr[Mesh.ARRAY_TEX_UV]
	if a.has("--maior"): var so := _maior(v, ind); v = so[0]; ind = so[1]; uv = null
	var cx := AABB(v[0], Vector3.ZERO); for p in v: cx = cx.expand(p)
	var c0 := cx.get_center(); var c: Vector3 = (o.pts[0] + o.pts[1]) * 0.5; var R: float = o.r[0]
	var giro := Basis(Vector3.UP, deg_to_rad(float(a.get("--giro", "0")))); var esc := Vector3.ONE * 2.0 / cx.size; var ds := PackedVector3Array(); var rs := PackedFloat32Array(); var ord: Array[float] = []
	for p in v: var q := giro * ((p - c0) * esc); rs.append(q.length()); ds.append(q.normalized()); ord.append(q.length())
	ord.sort(); var alto: float = ord[int(ord.size() * 0.97)]; var fundo: float = ord[int(ord.size() * 0.02)]; var pior_f := 0.0; var pior_d := 0.0; var nv := PackedVector3Array()
	var qz := PackedFloat32Array(); qz.resize(v.size()) # a forma geral (média em volta) fica rente à colisão; quinas e rachaduras (o resto) entram inteiras
	for i in v.size():
		var s := 0.0; var w := 0.0
		for j in range(i % 3, v.size(), 3):
			var x := ds[i].dot(ds[j]); if x > 0.90: var y := (x - 0.90) * (x - 0.90); s += rs[j] * y; w += y
		qz[i] = s / w if w > 0.0 else rs[i]
	for i in v.size():
		var geral := -clampf((alto - qz[i]) / (alto - fundo), 0.0, 1.0) * R * 0.05; var fino := (rs[i] - qz[i]) * R * 1.5
		var d := clampf(geral + fino + R * 0.02, -R * 0.13, R * 0.045); pior_f = maxf(pior_f, d); pior_d = maxf(pior_d, -d); nv.append(c + ds[i] * (_casca(c, ds[i], o) + d))
	var som := {} # normais lisas, somadas por posição (as costuras da textura repetem pontos)
	for t in range(0, ind.size(), 3):
		var g := (nv[ind[t + 2]] - nv[ind[t]]).cross(nv[ind[t + 1]] - nv[ind[t]])
		for j in 3: var ch := (nv[ind[t + j]] * 200.0).round(); som[ch] = (som.get(ch, Vector3.ZERO) as Vector3) + g
	var ru := FastNoiseLite.new(); ru.seed = id; ru.frequency = 0.16; var nn := PackedVector3Array(); var cor := PackedColorArray()
	for i in nv.size(): nn.append((som.get((nv[i] * 200.0).round(), ds[i]) as Vector3).normalized()); cor.append(_pele(nv[i], nn[i], clampf((qz[i] - rs[i]) * 14.0, 0.0, 1.0), ru))
	var fora := 0; for i in nn.size(): if nn[i].dot(ds[i]) < 0.0: fora += 1
	var na := []; na.resize(Mesh.ARRAY_MAX); na[Mesh.ARRAY_VERTEX] = nv; na[Mesh.ARRAY_NORMAL] = nn; na[Mesh.ARRAY_COLOR] = cor; na[Mesh.ARRAY_TEX_UV] = uv; na[Mesh.ARRAY_INDEX] = ind
	var im := ImporterMesh.new(); im.add_surface(Mesh.PRIMITIVE_TRIANGLES, na); im.generate_lods(25.0, 60.0, []); var malha := im.get_mesh(); var alvo := "res://assets/terras/campo/pedra_meshy_%d.res" % id
	# altura do topo em grade, para o capim que sobe na pedra pousar nela (TerraCampo._pousa); -999 = fora da pedra
	var lado := 64; var pas := R * 2.1 / (lado - 1); var de := Vector2(c.x - R * 1.05, c.z - R * 1.05); var topo := PackedFloat32Array(); topo.resize(lado * lado); topo.fill(-999.0)
	for f in range(0, ind.size(), 3):
		var p0 := nv[ind[f]]; var p1 := nv[ind[f + 1]]; var p2 := nv[ind[f + 2]]; var q0 := (Vector2(p0.x, p0.z) - de) / pas; var q1 := (Vector2(p1.x, p1.z) - de) / pas; var q2 := (Vector2(p2.x, p2.z) - de) / pas
		var det := (q1 - q0).cross(q2 - q0); if absf(det) < 1e-9: continue
		for y in range(maxi(0, ceili(minf(q0.y, minf(q1.y, q2.y)))), mini(lado - 1, floori(maxf(q0.y, maxf(q1.y, q2.y)))) + 1):
			for x in range(maxi(0, ceili(minf(q0.x, minf(q1.x, q2.x)))), mini(lado - 1, floori(maxf(q0.x, maxf(q1.x, q2.x)))) + 1):
				var g := Vector2(x, y) - q0; var u := g.cross(q2 - q0) / det; var w := (q1 - q0).cross(g) / det
				if u >= -0.001 and w >= -0.001 and u + w <= 1.001: topo[y * lado + x] = maxf(topo[y * lado + x], p0.y + (p1.y - p0.y) * u + (p2.y - p0.y) * w)
	malha.set_meta("topo", topo); malha.set_meta("grade", [de, pas, lado])
	print("malha ", error_string(ResourceSaver.save(malha, alvo, 0)), " pontos ", nv.size(), " tris ", ind.size() / 3, " niveis ", im.get_surface_lod_count(0), " normais viradas ", fora, " passa da colisao ate ", pior_f, " entra ate ", pior_d, " caixa ", malha.get_aabb())
	raiz.free(); quit()
