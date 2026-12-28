extends SceneTree
## Prova sem vídeo dos chefes da expansão: todas as ações com trocas bruscas, tempo de CPU e nada inválido nos ossos. godot --headless -s res://testes/chefes_confere2.gd [-- manso]
const AC := {"aranha": ["surge", "anda", "bote", "anda", "teia", "fio", "anda", "ovos", "danca", "atordoado", "anda", "bote", "morre"], "mariposa": ["surge", "paira", "rasante", "paira", "po", "bebe", "olhos", "raio", "atordoado", "paira", "morre"]}
func _process(_d: float) -> bool: _roda(); return true
func _roda() -> void:
	var ruim := 0
	for tp: String in AC:
		Mapa.troca(Mapa.GRUTA if tp == "aranha" else Mapa.COPA); ChefeModelo.BICHOS[tp].preparar(); var t0 := Time.get_ticks_usec(); var m := ChefeModelo.criar(tp); root.add_child(m); var cria := Time.get_ticks_usec() - t0; var t := 0.0; var pos := Vector3(Mapa.ARENA.x, 0, Mapa.ARENA.y); var us := 0; var pior := 0; var n := 0; var linha := ""
		if "teto" in OS.get_cmdline_user_args() and tp == "aranha": print("no teto")
		for a: String in AC[tp]:
			var ua := 0
			for i in 90:
				t += 1 / 60.0; var k := i / 89.0; var dir := Vector3(sin(t * 0.6), 0, -cos(t * 0.6)); if a in ["anda", "bote", "paira", "rasante"]: pos += dir * (30.0 if a in ["rasante", "bote"] else 9.0) / 60.0
				var teto := "teto" in OS.get_cmdline_user_args() and tp == "aranha" and a in ["anda", "teia", "ovos"]; var cima := Vector3.DOWN if teto else Vector3.UP; var p := Vector3(pos.x, Mapa.teto(pos.x, pos.z) if teto else Mapa.altura(pos.x, pos.z), pos.z)
				if tp == "mariposa": p.y += 2.5 if a == "atordoado" else 24.0
				elif a == "bote": p.y += sin(k * PI) * 9.0
				elif a in ["fio", "surge"]: p.y += 20.0
				var z := -dir; var x := cima.cross(z).normalized(); m.global_transform = Transform3D(Basis(x, cima, x.cross(cima)), p); var c := {"tipo": tp, "pos": p, "dir": dir, "cima": cima, "vida": 1.0 - n / 1100.0, "acao": a, "k": k, "alvo": p + Vector3(sin(t) * 14, 3, cos(t * 0.7) * 14), "olhar": dir, "abertura": false, "vel": dir * 12, "t": t, "luz": 0.5 + 0.5 * sin(t), "roubo": 0.5 + 0.5 * sin(t * 0.7), "ancora": p + Vector3.UP * 30.0}; var u := Time.get_ticks_usec(); m.mostrar(c, 1 / 60.0); u = Time.get_ticks_usec() - u; us += u; ua += u; pior = maxi(pior, u); n += 1
				if i == 40: m.evento("dano")
				if i % 10 == 0: var e: Skeleton3D = m.bicho.esq; for b in e.get_bone_count(): if not e.get_bone_global_pose(b).is_finite() or absf(e.get_bone_global_pose(b).basis.determinant() - 1.0) > 0.02: ruim += 1; print("RUIM ", a, " k ", k, " ", e.get_bone_name(b))
			linha += "%s %d  " % [a, ua / 90]
		print("%s: criar %.1f ms, média %d us, pior %d us | %s" % [tp, cria / 1000.0, us / n, pior, linha]); m.free()
	print("ruins: ", ruim)
