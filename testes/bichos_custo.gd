extends SceneTree
## Passa os seis bichos novos por todas as ações e mede o script: 20 aleluias + 8 outros têm de ficar abaixo de 2 ms por quadro.
func _init() -> void: _roda.call_deferred()
func _roda() -> void:
	var w := Node3D.new(); root.add_child(w); var cam := Camera3D.new(); w.add_child(cam); cam.make_current(); var fx := Efeitos.new(); w.add_child(fx); fx.montar(); var bs: Array = []; var t0 := Time.get_ticks_usec(); var tipos: Array = ["libelula", "barata", "gafanhoto", "abelha", "aranhinha"]
	for i in 28: var t: String = "aleluia" if i < 20 else tipos[i % 5]; var b := BichoModelo.criar(t); w.add_child(b); b.position = Vector3(i % 7, i / 7, -9); bs.append([b, {"id": i, "tipo": t, "pos": b.position, "vel": Vector3(2, 0, -6), "dir": Vector3.FORWARD, "vida": 1.0, "acao": "voa", "k": 0.0, "elite": i % 9 == 0, "escala": 1.0, "alvo": Vector3.ZERO, "t": i * 0.3}])
	print("criar 28 bichos (com a primeira carga): %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0))
	for a: String in ["voa", "chao", "prepara", "ataca", "pula", "atordoado", "morre"]:
		for i in 12:
			for b: Array in bs:
				b[1].acao = a; b[1].k = i / 11.0; b[1].t += 1 / 60.0; b[0].mostrar(b[1], 1 / 60.0); if i == 3: b[0].evento("dano")
				if i == 6: b[0].evento("morte")
				for f: Node in b[0].find_children("*", "Node3D", true, false): if not (f as Node3D).global_transform.is_finite(): print("ERRO transformação inválida ", b[1].tipo, " ", a)
	for a: String in ["voa", "prepara", "ataca"]:
		var ms: Array = []
		for f in 200:
			var u := Time.get_ticks_usec(); for b: Array in bs: b[1].acao = a; b[1].k = fposmod(f / 40.0, 1.0); b[1].t += 1 / 60.0; b[0].mostrar(b[1], 1 / 60.0)
			ms.append(Time.get_ticks_usec() - u); if f % 40 == 0: await process_frame
		ms.sort(); print("20 aleluias + 8 outros, %s: mediana %.2f ms, pior de 95%% %.2f ms" % [a, ms[100] / 1000.0, ms[190] / 1000.0])
	var pj: Array = []; for i in 32: pj.append({"id": i, "tipo": ["jato", "teia", "ferrao", "po"][i % 4], "pos": Vector3(i, 2, 0), "vel": Vector3(0, 1, 20)})
	var mk: Array = []; for i in 12: mk.append({"pos": Vector3(i, 0, 0), "r": 4.0, "k": 0.5, "tipo": ["sombra", "raio", "bolha", "queda"][i % 4]})
	for n: String in ["respingo", "gotejo", "coaxo", "terra", "petalas", "teia_rompe", "teia_gruda", "raio_cai", "po_nuvem", "polen", "vagalumes"]: for q in 3: fx.solta(n, Vector3(q, 1, 0), Vector3.UP if q else Vector3.ZERO, 12.0 if n == "coaxo" else 1.0)
	var mf: Array = []; var tr := PolenTrilha.new(); w.add_child(tr); var pts: Array[Vector3] = []; for i in 30: pts.append(Vector3(i * 2.0, 3, 0))
	var mt: Array = []
	for f in 200: var u := Time.get_ticks_usec(); fx.projeteis(pj, 0.016); fx.marcas(mk, 0.016); fx._process(0.016); fx.terras._process(0.016); mf.append(Time.get_ticks_usec() - u); u = Time.get_ticks_usec(); tr.mostrar(pts, f / 10, 0.016); mt.append(Time.get_ticks_usec() - u)
	mf.sort(); mt.sort(); print("efeitos (32 projéteis novos, 12 marcas, todos os efeitos vivos): mediana %.2f ms, pior de 95%% %.2f | trilha de pólen %.2f ms" % [mf[100] / 1000.0, mf[190] / 1000.0, mt[100] / 1000.0]); fx.projeteis([], 0.016); fx.marcas([], 0.016); tr.mostrar([] as Array[Vector3], 0, 0.016); tr.mostrar([Vector3.ONE] as Array[Vector3], 0, 0.016); tr.mostrar([Vector3.ONE] as Array[Vector3], 1, 0.016)
	for t: String in ["lume", "fatuo", "sol", "casulo", "estrela"]: var s := SementeModelo.new(); s.tipo = t; w.add_child(s); for i in 200: s.mostrar(i < 120, Vector3(0, 2, 5), 0.016)
	print("teste ok"); w.free(); HeroiOficina.limpa(); quit()
