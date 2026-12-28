extends SceneTree
## Prova sem vídeo do Breu: todas as ações com trocas bruscas, tempo de CPU, ossos finitos e sem escala, patas que não escorregam, ferrão que chega em c.ponta, coroa no chão depois de morrer.
## godot --headless -s res://testes/chefe_breu_confere.gd
const AC := [["surge", 6.0], ["espera", 2.0], ["anda", 3.0], ["garra", 1.5], ["ferrao", 1.7], ["preso", 3.0], ["espera", 1.0], ["varre", 2.1], ["corre", 1.6], ["cospe", 2.6], ["apaga", 3.4], ["some", 1.8], ["cai", 1.5], ["devora", 3.0], ["ferrao", 1.7], ["atordoado", 3.0], ["anda", 2.0], ["preso_luz", 3.0], ["morre", 7.0], ["espera", 1.0]]
func _process(_d: float) -> bool: _roda(); return true
func _roda() -> void:
	Mapa.troca(Mapa.GRUTA); var ruim := 0; ChefeModelo.BICHOS.breu.preparar(); var t0 := Time.get_ticks_usec(); var m := ChefeModelo.criar("breu"); root.add_child(m); print("criar %.1f ms" % ((Time.get_ticks_usec() - t0) / 1000.0)); var b: Node3D = m.bicho; var e: Skeleton3D = b.esq; var t := 0.0; var pos := Vector3(Mapa.ARENA.x, 0, Mapa.ARENA.y); var us := 0; var pior := 0; var n := 0; var linha := ""; var escorrega := 0.0; var erro := 0.0; var fundo := 0.0; var longe := [0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0, 0.0]
	for x: Array in AC:
		var a: String = x[0]; var q := int(float(x[1]) * 60.0); var ua := 0; var ponta := pos - Vector3(sin(t * 0.3), 0, cos(t * 0.3)) * -20.0
		for i in q:
			t += 1 / 60.0; var k := float(i) / (q - 1); var dir := Vector3(sin(t * 0.3), 0, cos(t * 0.3))
			if a in ["anda", "corre"]: pos += dir * (26.0 if a == "corre" else 9.0) / 60.0
			if a in ["ferrao", "preso"]: dir = (ponta - pos).normalized()
			var p := Vector3(pos.x, Mapa.altura(pos.x, pos.z), pos.z); ponta.y = Mapa.altura(ponta.x, ponta.z)
			if a == "cai": p.y += 26.0 * (1.0 - clampf(k / 0.86, 0, 1))
			var pes: Array = b.pes.duplicate(); var pk0: PackedFloat32Array = b.pk.duplicate(); m.look_at_from_position(p, p + dir); var c := {"tipo": "breu", "pos": p, "dir": dir, "cima": Vector3.UP, "vida": 1.0 - n / 3200.0, "acao": a, "k": k, "alvo": p + dir * 20.0 + Vector3(sin(t) * 9, 5, 0), "foco": p + dir * 20.0 + Vector3(sin(t) * 9, 5, 0), "ponta": ponta, "garra": 1.0 if n % 400 < 200 else -1.0, "vel": dir * 9.0, "t": t, "luz": 0.5 + 0.5 * sin(t)}
			var u := Time.get_ticks_usec(); m.mostrar(c, 1 / 60.0); u = Time.get_ticks_usec() - u; us += u; ua += u; pior = maxi(pior, u); n += 1
			if i == 40: m.evento("dano")
			if a in ["espera", "anda"] and i > 30: # pata que pisa não anda
				for j in 8: if pk0[j] >= 1.0 and b.pk[j] >= 1.0 and b.war[j] < 0.01 and (b.pes[j] as Vector3).distance_to(pes[j]) < 1.0: escorrega = maxf(escorrega, (b.pes[j] as Vector3).distance_to(pes[j]))
				if a == "anda": for j in 8: var pe := e.global_transform * (e.get_bone_global_pose(b.ix["tarso%d%s" % [j / 2, "DE"[j % 2]]]) * Vector3(0, -2.2 * float(b.tam[j / 2]), 0)); longe[j] = maxf(longe[j], pe.distance_to(b.pes[j])); fundo = maxf(fundo, longe[j])
			if (a == "ferrao" and k > 0.57 and k < 0.65) or (a == "preso" and k < 0.88 and k > 0.05): erro = maxf(erro, (b.ferrao() as Vector3).distance_to(ponta))
			if i % 7 == 0: for o in e.get_bone_count(): if not e.get_bone_global_pose(o).is_finite() or absf(e.get_bone_global_pose(o).basis.determinant() - 1.0) > 0.02: ruim += 1; if ruim < 12: print("RUIM ", a, " k ", k, " ", e.get_bone_name(o))
		linha += "%s %d  " % [a, ua / q]
		if a == "morre":
			var alto := 0.0
			for o: int in b.chi: alto = maxf(alto, e.get_bone_global_pose(o).origin.y)
			print("coroa no chão: base mais alta a %.2f do chão, %d de %d caídos" % [alto, b.caindo.filter(func(y: Dictionary) -> bool: return y.e > 0).size(), b.chi.size()])
	print("média %d us, pior %d us | %s" % [us / n, pior, linha]); print("pata que pisa escorrega até %.3f; ponta da pata a até %.2f do pé; ferrão a até %.2f de c.ponta; ossos ruins %d" % [escorrega, fundo, erro, ruim]); print("por pata: ", longe); m.free()
