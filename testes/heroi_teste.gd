extends SceneTree
## Herói, bichos e efeitos: passa por todas as ações e eventos do contrato e mede o custo de CPU com 24 inimigos.
func _init() -> void: _roda.call_deferred()
func _roda() -> void:
	var w := Node3D.new(); root.add_child(w); var cam := Camera3D.new(); w.add_child(cam); cam.position = Vector3(0, 1, 5); cam.make_current(); var t0 := Time.get_ticks_msec()
	var fx := Efeitos.new(); w.add_child(fx); fx.montar(); var hm := HeroiModelo.new(); w.add_child(hm); hm.montar(); print("montar efeitos + herói: ", Time.get_ticks_msec() - t0, " ms")
	var h := {"pos": Vector3.ZERO, "vel": Vector3(3, 1, -20), "vel_local": Vector3(3, 1, -20), "mira": Vector3(0, 0, -1), "lume": 0.8, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.5, "veloz": 0.7, "morto": 0.0, "t": 0.0}
	for q in 3: fx.qualidade(q); for n in ["tiro", "impacto", "impacto_casca", "investida", "nova", "morte_mutuca", "morte_vespa", "morte_bombardeiro", "morte_bruxa", "dano", "cura", "poeira", "brasa_explode", "flor_acende", "golpe_chao", "melhoria", "renasce", "morte", "apaga", "acende", "desconhecido"]: fx.solta(n, Vector3(1, 2, 3), Vector3.UP if q else Vector3.ZERO, 15.0 if n == "nova" else 1.0)
	for n in ["tiro", "investida", "nova", "dano", "cura", "morte", "renasce", "apaga", "acende", "melhoria"]: hm.evento(n); hm.mostrar(h, 1 / 60.0)
	for c in [["investida", 1.0], ["nova", 1.0], ["morto", 1.0], ["vida", 0.0], ["aceso", false], ["brilho", 0.0]]: var g := h.duplicate(); g[c[0]] = c[1]; for i in 20: g.t += 1 / 60.0; hm.mostrar(g, 1 / 60.0)
	for tr in hm.find_children("*", "Node3D", true, false): if not (tr as Node3D).global_transform.is_finite(): print("ERRO transform inválida: ", tr.name)
	var bs: Array = []; var tipos := ["mutuca", "vespa", "bombardeiro", "bruxa"]; t0 = Time.get_ticks_usec()
	for i in 24: var b := BichoModelo.criar(tipos[i % 4]); w.add_child(b); b.position = Vector3(i % 6, i / 6, -8); bs.append([b, {"id": i, "tipo": tipos[i % 4], "pos": b.position, "vel": Vector3(1, 0, -6), "dir": Vector3.FORWARD, "vida": 1.0, "acao": "voa", "k": 0.0, "elite": i % 7 == 0, "escala": 1.0, "alvo": Vector3.ZERO, "t": i * 0.3}])
	print("criar 24 bichos: ", (Time.get_ticks_usec() - t0) / 1000.0, " ms")
	for a in ["voa", "prepara", "ataca", "atordoado", "morre"]: for i in 12: for b in bs: b[1].acao = a; b[1].k = i / 11.0; b[1].t += 1 / 60.0; b[0].mostrar(b[1], 1 / 60.0); if i == 3: b[0].evento("dano"); if i == 6: b[0].evento("morte")
	for b in bs: b[1].acao = "voa"; b[1].k = 0.0
	var tiros: Array = []; for i in 60: tiros.append({"id": i, "tipo": ["fagulha", "fagulha", "fagulha", "brasa", "farpa", "gosma"][i % 6], "pos": Vector3(i * 0.1, 1, -i * 0.2), "vel": Vector3(0, 2, -60)})
	var gotas: Array = []; for i in 60: gotas.append({"id": i, "pos": Vector3(i * 0.1, 1, -4)})
	var mb := []; var mh := []; var mf := []
	for f in 240:
		var a := Time.get_ticks_usec(); for b in bs: b[1].t += 1 / 60.0; b[0].mostrar(b[1], 1 / 60.0)
		var b2 := Time.get_ticks_usec(); h.t += 1 / 60.0; hm.mostrar(h, 1 / 60.0); var c := Time.get_ticks_usec(); for g in gotas: g.pos += Vector3(0.1, 0, 0.1)
		var c2 := Time.get_ticks_usec(); fx.projeteis(tiros, 1 / 60.0); fx.fagulhas(gotas, 1 / 60.0); fx._process(1 / 60.0); var d := Time.get_ticks_usec(); mb.append(b2 - a); mh.append(c - b2); mf.append(d - c2)
		if f % 20 == 0: fx.solta(["morte_vespa", "impacto", "nova"][(f / 20) % 3], Vector3.ZERO); await process_frame
	for m: Array in [mb, mh, mf]: m.sort()
	print("CPU por quadro (mediana / melhor), ms: 24 bichos %.2f / %.2f | herói %.2f / %.2f | efeitos com 60 tiros e 60 gotas %.2f / %.2f" % [mb[120] / 1000.0, mb[5] / 1000.0, mh[120] / 1000.0, mh[5] / 1000.0, mf[120] / 1000.0, mf[5] / 1000.0])
	for n in ["mutuca", "vespa", "bombardeiro", "bruxa", "cabeca", "torax", "elitro", "abdome"]: var me: ArrayMesh = HeroiOficina.malha(n); print(n, " vértices ", me.surface_get_array_len(0), " triângulos ", me.surface_get_array_index_len(0) / 3)
	fx.projeteis([], 0.016); print("teste ok"); w.free(); HeroiOficina.limpa(); quit()
