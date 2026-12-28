extends SceneTree
## Prova sem vídeo do Sapo-Boi e do Teiú: todas as ações com trocas bruscas, tempo de CPU, ossos finitos. godot --headless -s res://testes/chefes_confere1.gd
const AC := {"sapo": ["some", "surge", "espera", "lingua", "salto", "coaxa", "cospe", "mergulha", "nada", "surge", "atordoado", "espera", "morre"], "teiu": ["surge", "corre", "arranca", "bote", "rabada", "cava", "sob", "irrompe", "sol", "corre", "atordoado", "corre", "morre"]}
func _process(_d: float) -> bool: _roda(); return true
func _roda() -> void:
	ChefeModelo.preparar(); var ruim := 0
	for tp: String in AC:
		Mapa.troca(Mapa.BREJO if tp == "sapo" else Mapa.CAMPO); Mapa.altura(0, 0)
		var t0 := Time.get_ticks_usec(); var m := ChefeModelo.criar(tp); root.add_child(m); var cria := Time.get_ticks_usec() - t0; var t := 0.0; var us := 0; var pior := 0; var n := 0; var linha := ""; var pos := Vector3(Mapa.ARENA.x, 0, Mapa.ARENA.y)
		for a: String in AC[tp]:
			var ua := 0; var ultimo := a == "morre"
			for i in 120:
				t += 1 / 60.0; var k := i / 119.0; var dir := Vector3(sin(t * 0.6), 0, -cos(t * 0.6)); var p := Vector3(pos.x, Mapa.altura(pos.x, pos.z), pos.z); var pts: Array = []; var solta: Array = []
				if a == "salto": p.y += 12.0 * sin(k * PI)
				if tp == "teiu":
					for j in 16: var an := (t * 14.0 - j * 2.533) / 16.0; var q := Vector3(pos.x + cos(an) * 16, 0, pos.z + sin(an) * 16); q.y = Mapa.altura(q.x, q.z) + 2.6; pts.append(q)
					if ultimo: for j in 7: solta.append(p + Vector3(j * 2.0, 1, sin(t * 9 + j)))
				else: m.look_at_from_position(p, p + dir)
				var c := {"tipo": tp, "pos": p, "dir": dir, "vida": 0.5, "fase": 1 + (n / 200) % 3, "acao": "corre" if a == "arranca" else a, "modo": int(a == "arranca"), "dur": 1.5 + (n % 3), "brasa": float(n % 400 > 300), "k": k, "alvo": p + Vector3(sin(t) * 14, 3, cos(t * 0.7) * 14), "ponta": p + Vector3(sin(t) * 24, 3, cos(t * 0.7) * 24), "abertura": a in ["atordoado", "sol", "coaxa"], "pts": pts, "vel": dir * 12, "t": t, "cauda": not ultimo, "solta": solta}
				var u := Time.get_ticks_usec(); m.mostrar(c, 1 / 60.0); u = Time.get_ticks_usec() - u; us += u; ua += u; pior = maxi(pior, u); n += 1
				if i == 40: m.evento("dano")
				var e: Skeleton3D = m.bicho.esq; if i % 7 == 0: for b in e.get_bone_count(): if not e.get_bone_global_pose(b).is_finite(): ruim += 1; if ruim < 20: print("inválido em ", tp, " ", a, " ", k, " ", e.get_bone_name(b))
			linha += "%s %d  " % [a, ua / 120]
		m.evento("morte"); print("%s: criar %.1f ms, média %d us, pior %d us | %s" % [tp, cria / 1000.0, us / n, pior, linha]); m.free()
	print("ruins: ", ruim)
