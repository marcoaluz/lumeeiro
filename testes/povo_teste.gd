extends SceneTree
## Herói evoluído, Pisco, estátua, povo e ovo: passa por todos os estados do contrato, com e sem os campos novos, e confere se nada fica inválido. Mede a CPU.
## cabeca.sh <projeto> -s testes/povo_teste.gd
func _init() -> void: _roda.call_deferred()
func _roda() -> void:
	var w := Node3D.new(); root.add_child(w); var cam := Camera3D.new(); w.add_child(cam); cam.position = Vector3(0, 1, 5); cam.make_current(); var ruim := 0; var dt := 1 / 60.0
	var hm := HeroiModelo.new(); w.add_child(hm); hm.montar(); hm.mostrar({}, dt); hm.forma({"chifre": 1.0, "casca": 1, "asa": 0.5, "lanterna": 1.0, "ouro": 1.0}); var h := {"vel_local": Vector3(0, 0, -5), "t": 0.0}
	for c: Array in [["muda", 0.0, 1.0], ["queima", 0.0, 1.0], ["deitado", 0.0, 1.0], ["morto", 0.0, 1.0]]: for i in 60: var g := h.duplicate(); g[c[0]] = lerpf(c[1], c[2], i / 59.0); g.t = i * dt; hm.mostrar(g, dt)
	hm.forma({}); hm.forma({"chifre": 0.0, "ja": true})
	var pi := VagalumeModelo.new(); w.add_child(pi); pi.velho(false); pi.montar(); pi.mostrar({}, dt)
	for v in [false, true]:
		pi.velho(v)
		for hu: String in ["voa", "cansado", "preso", "olha", "triste", "da_luz", "inventado"]: for i in 40: pi.mostrar({"humor": hu, "t": i * dt, "vel": Vector3(1, 0, -4), "brilho": 0.8, "alvo": Vector3(1, 2, -3)}, dt); if i == 10: pi.evento(["pisca", "susto", "alegre", "da_luz"][i % 4])
	var es := Estatua.new(); es.chao = func(x: float, z: float) -> float: return sin(x * 0.1) + z * 0.01
	w.add_child(es); es.montar(); for i in 11: es.acende(i / 10.0); es.floresce(i / 10.0)
	var bs: Array = []; var tipos := ["pai", "mae", "irma", "irmao", "filhote"]
	for i in 40: var b := BesouroPovo.criar(tipos[i % 5]); w.add_child(b); b.com_luz = i % 8 == 0; bs.append(b)
	for hu: String in ["anda", "olha", "voa", "acende"]: for i in 60: for b: BesouroPovo in bs: b.mostrar({"vel": Vector3(0, 0, -1), "t": i * dt, "humor": hu, "brilho": 1.0, "caido": 0.0 if hu != "voa" else i / 60.0}, dt)
	var o := BesouroPovo.ovo(); w.add_child(o); for i in 60: o.call("mostrar", i / 59.0, 1.0, dt)
	for n in w.find_children("*", "Node3D", true, false): if not (n as Node3D).global_transform.is_finite(): ruim += 1; print("ERRO transform inválida: ", n.name)
	var me: Array = [[], [], []]
	for f in 200:
		var a := Time.get_ticks_usec(); for b: BesouroPovo in bs: b.mostrar({"vel": Vector3(0, 0, -1), "t": f * dt}, dt)
		var c := Time.get_ticks_usec(); pi.mostrar({"humor": "voa", "t": f * dt}, dt); var d := Time.get_ticks_usec(); hm.mostrar({"t": f * dt, "vel_local": Vector3(0, 0, -9)}, dt); var e := Time.get_ticks_usec(); me[0].append(c - a); me[1].append(d - c); me[2].append(e - d); if f % 20 == 0: await process_frame
	for l: Array in me: l.sort()
	print("CPU por quadro, mediana: 40 besouros %.2f ms | Pisco %.2f ms | herói %.2f ms" % [me[0][100] / 1000.0, me[1][100] / 1000.0, me[2][100] / 1000.0]); print("RESULTADO: ", "OK" if ruim == 0 else "RUIM"); w.free(); HeroiOficina.limpa(); quit()
