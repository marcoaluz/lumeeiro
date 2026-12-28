extends SceneTree
## O robô joga as terras novas. cabeca.sh <projeto> -s testes/fase_teste.gd -- terra=1,2,3,4 dif=1 n=1 per=0.8 chefe
func _init() -> void:
	var a := {"terra": "1,2,3,4,5", "dif": "1", "n": "1", "per": "0.8", "min": "30", "recusa": "1"}; for x in OS.get_cmdline_user_args(): a[x.get_slice("=", 0)] = x.get_slice("=", 1) if "=" in x else "1"
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); var ruins := 0
	for tt: String in String(a.terra).split(","):
		var m := int(tt); Mapa.troca(m)
		for j in int(a.n):
			var n := Fase.new(dados, int(a.dif), j + 1); var pac := ["faisca", "chifre", "lanterna", "asa", "carapaca", "nova", "leque", "escudo", "companheira", "faisca", "vento", "folego", "chifre", "perfura", "eco", "carapaca", "lanterna"]; var tem_ := {}
			for q in 4 + (m - 1) * 4: if q < pac.size(): tem_[pac[q]] = int(tem_.get(pac[q], 0)) + 1
			n.herda(tem_, {"ambar": 420 * m, "mudas": m}); n.compra_auto(); n.robo["recusa"] = int(a.recusa); if a.has("chefe"): for k in n.nf: n.acesas[k] = true; n.abert[k] = 1.0
			if a.has("chefe"): n._comeca_final(); n.h.pos = n._volta
			var t := 0; var et := -1; var ini := 0; var cont := {}; var dano := {}; var us0 := Time.get_ticks_usec(); var maxb := 0; var acoes := {}
			while t < 3600 * int(a.min) and not (n.etapa == Noite.Etapa.VENCIDA and n.festa >= 1.0):
				if t % 600 == 0: n.compra_auto()
				t += 1; n.passo(Robo.joga(n, float(a.per))); maxb = maxi(maxb, n.bichos.size())
				if n.chefe != null: acoes[n.chefe.acao] = int(acoes.get(n.chefe.acao, 0)) + 1
				for e: Array in n.ev:
					cont[e[0]] = cont.get(e[0], 0) + 1
					if e[0] == "dano": var k: String = n.chefe.tipo + ":" + n.chefe.acao if n.chefe != null else ("espreita" if not n.u.is_empty() else "ondas"); dano[k] = int(dano.get(k, 0) + e[3])
				if a.has("trilha") and t % 1800 == 0 and n.etapa == Noite.Etapa.VOO: print("    t=%d pos %s alvo %s pegas %d flor %d u %s bichos %s lume %.0f aceso %s vel %.1f" % [t / 60, (n.h.pos as Vector3).snapped(Vector3.ONE * 0.1), n.objetivo().snapped(Vector3.ONE * 0.1), n.pegas, n.flor, n.u.get("passo", ""), n.bichos.map(func(b: Dictionary) -> String: return b.tipo + ":" + b.acao + str((b.pos as Vector3).distance_to(n.h.pos)).left(4)), n.h.lume, n.h.aceso, (n.h.vel as Vector3).length()])
				if n.etapa != et: print("  %6.1fs %-9s flores %d vida %3.0f lume %3.0f  (%.0fs na anterior)" % [t / 60.0, Noite.Etapa.keys()[n.etapa], n.n_acesas(), n.h.vida, n.h.lume, (t - ini) / 60.0]); et = n.etapa; ini = t
				if n.etapa == Noite.Etapa.MELHORIA and t - ini > 30: n.escolhe(t % n.opcoes.size())
				if n.etapa == Noite.Etapa.MORTO and n.h.morto >= 1: if n.mortes > 25: break
				if n.etapa == Noite.Etapa.MORTO and n.h.morto >= 1: n.renascer()
				if not (n.h.pos as Vector3).is_finite() or n.h.pos.length() > 500: print("POSIÇÃO RUIM ", n.h.pos); ruins += 1; break
			var ok: bool = n.etapa == Noite.Etapa.VENCIDA; ruins += int(not ok); for k: String in acoes: acoes[k] = int(acoes[k] / 60)
			print("%s dif %s: %s em %.1f min | mortes %d derrotados %d seq %d | máx bichos %d | %.0f us por passo | dano %s | âmbar %d arv %s\n    chefe %s\n    %s" % [Mapa.NOMES[m].to_upper(), a.dif, "VENCIDA" if ok else "NÃO TERMINOU em " + Noite.Etapa.keys()[n.etapa], t / 3600.0, n.mortes, n.derrotados, n.melhor_seq, maxb, (Time.get_ticks_usec() - us0) / float(t), dano, n.ambar, n.arv, acoes, cont])
	print("RESULTADO: ", "OK" if ruins == 0 else "FALHOU"); quit(mini(1, ruins))
