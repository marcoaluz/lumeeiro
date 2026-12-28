extends SceneTree
## Prova de fogo sem vídeo: cria os três chefes, passa por todas as ações com trocas bruscas, mede CPU e confere que nada vira NaN. godot --headless -s res://testes/chefe_confere.gd
const AC := {"urutau": ["tronco", "olha", "grita", "voa", "mergulha", "persegue", "pousa", "atordoado", "olha", "voa", "morre"], "louva": ["anda", "golpe", "gira", "salto", "asas", "some", "surge", "atordoado", "anda", "morre"], "lacraia": ["corre", "enrola", "cospe", "bote", "atordoado", "corre", "morre"]}
func _process(_d: float) -> bool: _roda(); return true
func _roda() -> void:
	ChefeModelo.preparar(); var ruim := 0
	for tp: String in AC:
		var t0 := Time.get_ticks_usec(); var m := ChefeModelo.criar(tp); root.add_child(m); var cria := Time.get_ticks_usec() - t0; var t := 0.0; var pos := Vector3(146, Mapa.altura(146, -14), -14); var us := 0; var pior := 0; var n := 0; var linha := ""
		for a: String in AC[tp]:
			var ua := 0
			for i in 90:
				t += 1 / 60.0; var k := i / 89.0; var ar := tp == "urutau" and a in ["voa", "mergulha", "persegue"]; var dir := Vector3(sin(t * 0.6), 0, -cos(t * 0.6)); if a in ["voa", "persegue", "anda", "mergulha"]: pos += dir * 12.0 / 60.0
				var p := Vector3(pos.x, Mapa.altura(pos.x, pos.z) + (22.0 if ar else 0.0) + (4.0 * sin(k * PI) if a == "salto" else 0.0), pos.z); m.look_at_from_position(p, p + dir); var pts := []
				if tp == "lacraia": for j in 26: var an := (t * 9.0 - j * 1.55) / 14.0; var q := Vector3(146 + cos(an) * 14, 0, -14 + sin(an) * 14); q.y = Mapa.altura(q.x, q.z) + 1.5; pts.append(q)
				var c := {"tipo": tp, "pos": p, "dir": dir, "vida": 0.5, "fase": 1, "acao": a, "k": k, "alvo": p + Vector3(sin(t) * 14, 3, cos(t * 0.7) * 14), "olhar": Vector3(sin(t * 2.0), -0.4, cos(t * 1.3)).normalized(), "abertura": a == "atordoado", "pts": pts, "vel": dir * 12, "t": t}; var u := Time.get_ticks_usec(); m.mostrar(c, 1 / 60.0); u = Time.get_ticks_usec() - u; us += u; ua += u; pior = maxi(pior, u); n += 1
				if i == 40: m.evento("dano")
			linha += "%s %d  " % [a, ua / 90]
		var e: Skeleton3D = m.bicho.get("esq") if "esq" in m.bicho else null
		if e: for b in e.get_bone_count(): if not e.get_bone_global_pose(b).is_finite(): ruim += 1; print("NaN em ", e.get_bone_name(b))
		print("%s: criar %.1f ms, média %d us, pior %d us | %s" % [tp, cria / 1000.0, us / n, pior, linha]); m.free()
	print("ruins: ", ruim)
