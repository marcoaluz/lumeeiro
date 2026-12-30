extends SceneTree
## O robô joga a noite inteira. timeout 300 godot --headless -s testes/noite_teste.gd -- [dificuldade] [n] [perícia] [semfim] [so=3: joga só a terceira das n noites, para dividir em processos]
func _init() -> void:
	var a := OS.get_cmdline_user_args(); var dif := int(a[0]) if a.size() > 0 else 1; var nn := int(a[1]) if a.size() > 1 else 2; var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); var ruins := 0; var per := float(a[2]) if a.size() > 2 else 0.8
	var so := 0; for x in a: if x.begins_with("so="): so = int(x.get_slice("=", 1))
	for j in nn:
		if so > 0 and j + 1 != so: continue
		var n := Noite.new(dados, dif, j + 1); if "semfim" in a: n.comeca_sem_fim()
		var t := 0; var et := -1; var ini := 0; var cont := {}; var us0 := Time.get_ticks_usec(); var maxb := 0; var dano := {}; var ondas := []
		while t < 60 * 60 * 40 and n.etapa != Noite.Etapa.AMANHECE:
			t += 1; n.passo(Robo.joga(n, per)); maxb = maxi(maxb, n.bichos.size())
			for e: Array in n.ev:
				cont[e[0]] = cont.get(e[0], 0) + 1
				if e[0] == "dano": var k: String = n.chefe.tipo + ":" + n.chefe.acao if n.chefe != null else ("urutau" if not n.u.is_empty() else "ondas"); dano[k] = int(dano.get(k, 0) + e[3])
			if n.etapa != et: print("  %6.1fs %-9s flores %d vida %3.0f lume %3.0f  (%.0fs na anterior)" % [t / 60.0, Noite.Etapa.keys()[n.etapa], n.n_acesas(), n.h.vida, n.h.lume, (t - ini) / 60.0]); et = n.etapa; ini = t
			if n.etapa == Noite.Etapa.MELHORIA and t - ini > 30: n.escolhe(t % n.opcoes.size())
			if n.etapa == Noite.Etapa.MORTO and n.h.morto >= 1:
				if n.sem_fim or n.mortes > 40: break
				n.renascer()
			if not (n.h.pos as Vector3).is_finite() or n.h.pos.length() > 400: print("POSIÇÃO RUIM ", n.h.pos); ruins += 1; break
		var ok: bool = n.etapa == Noite.Etapa.AMANHECE or n.sem_fim; ruins += int(not ok); print("noite %d dif %d: %s em %.1f min | mortes %d derrotados %d melhor sequência %d onda %d | máx bichos %d | %.0f us por passo | dano %s" % [j, dif, "AMANHECEU" if ok else "NÃO TERMINOU em " + Noite.Etapa.keys()[n.etapa], t / 3600.0, n.mortes, n.derrotados, n.melhor_seq, n.onda_max, maxb, (Time.get_ticks_usec() - us0) / float(t), dano]); print("   ", cont)
	print("RESULTADO: ", "OK" if ruins == 0 else "FALHOU"); quit(mini(1, ruins))
