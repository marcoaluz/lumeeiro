extends SceneTree
## O quanto cada chefe é difícil: o robô luta com três mãos (iniciante 0.35, médio 0.6, bom 0.85) nas três dificuldades, com a evolução que se teria ali.
## godot --headless -s testes/dureza_teste.gd -- chefe=louva [dif=0,1,2] [n=2] [estilo=farol] [golpe=nenhum|raio|abalo|trovao|enxame] [de=12: começa da 13ª luta, para dividir em processos]
const MUNDO := {"louva": 0, "lacraia": 0, "urutau": 0, "sapo": 1, "teiu": 2, "aranha": 3, "mariposa": 4, "breu": 5}
const PAC := ["faisca", "chifre", "lanterna", "asa", "carapaca", "nova", "leque", "escudo", "companheira", "faisca", "vento", "folego", "chifre", "perfura", "eco", "carapaca", "lanterna"]
func _init() -> void:
	var a := {"chefe": "louva", "dif": "0,1,2", "n": "2", "estilo": "", "per": "0.35,0.6,0.85", "de": "0"}; for x in OS.get_cmdline_user_args(): a[x.get_slice("=", 0)] = x.get_slice("=", 1)
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); var tp: String = a.chefe; if tp.begins_with("ondas"): _so_ondas(dados, a, int(tp.right(1))); quit(); return
	var m: int = MUNDO[tp]; Mapa.troca(m)
	for d: String in String(a.dif).split(","): for p: String in String(a.per).split(","):
		var caiu := 0; var tempo := 0.0; var perdeu := 0.0; var esq := 0; var golpes := 0; var resta := 0.0; var N := int(a.n)
		for j in N:
			var j2 := j + int(a.de); var n: Noite = Fase.new(dados, int(d), j2 + 1) if m > 0 else Noite.new(dados, int(d), j2 + 1); n.robo["estilo"] = a.estilo; if a.has("golpe"): n.robo["golpe"] = a.golpe
			if m > 0: (n as Fase).herda(_pac(m, 3), {"ambar": 420 * m + 330, "mudas": m}) # chega ao chefe com as três cartas e o âmbar da própria terra
			else: for q in (1 if tp == "louva" else 3): n._aplica(PAC[q])
			if m == 0: n.ambar = 70 if tp == "louva" else 190
			n.compra_auto(); var k0 := {"louva": 2, "lacraia": 4}.get(tp, n.nf) as int; if tp == "urutau": n._aplica(PAC[3])
			for k in k0: n.acesas[k] = true; n.abert[k] = 1.0
			n.flor = 0; n.h.pos = n.chao(Mapa.FLORES[0] + Vector2(12, 12), 6.0) if m == 0 else (n as Fase).arena(9.0) + Vector3(0, 0, 26); n._recalcula(); n.h.vida = n.h.vida_max; n.h.lume = n.h.lume_max; var t := 0
			if tp != "urutau": n._comeca_chefe(tp)
			else: n.etapa = Noite.Etapa.FINAL; n.flor = -1; n.h.pos = n.chao(Vector2(0, 86), 8.0); n._nasce_urutau() # até ele fugir para o alto
			while t < 60 * 420 and n.chefe != null and n.chefe.acao != "morre" and n.etapa in [Noite.Etapa.CHEFE, Noite.Etapa.FINAL]:
				t += 1; var v: float = n.h.vida; n.passo(Robo.joga(n, float(p))); perdeu += maxf(0.0, v - float(n.h.vida)) / n.h.vida_max
				for e: Array in n.ev: esq += int(e[0] == "esquiva"); golpes += int(e[0] == "dano")
			tempo += t / 60.0; if n.etapa == Noite.Etapa.MORTO: caiu += 1; resta += n.chefe.vida / n.chefe.vida_max
			elif t >= 60 * 420: print("  passou de sete minutos: ", tp)
		print("DUREZA %-8s dif %s mão %s | %3.0f s | golpes %.1f | vida perdida %3.0f%% | esquivas %.1f | caiu %d de %d%s" % [tp, d, p, tempo / N, float(golpes) / N, 100.0 * perdeu / N, float(esq) / N, caiu, N, " (faltava %.0f%% do chefe)" % (100.0 * resta / caiu) if caiu > 0 else ""])
	quit()
## as cartas que vieram das terras de trás, mais `propria` cartas ganhas nesta (uma por flor acesa)
func _pac(m: int, propria := 0) -> Dictionary:
	var r := {}; for q in 4 + (m - 1) * 4 + propria: if q < PAC.size(): r[PAC[q]] = int(r.get(PAC[q], 0)) + 1
	return r
## só a defesa das flores, uma atrás da outra: o quanto a terra aperta sem contar o chefe
func _so_ondas(dados: Dictionary, a: Dictionary, m: int) -> void:
	Mapa.troca(m)
	for d: String in String(a.dif).split(","): for p: String in String(a.per).split(","):
		var tempo := 0.0; var perdeu := 0.0; var caiu := 0; var flor := 0; var N := int(a.n); var defesas := 0; var golpes := 0; var frio := 0.0
		for j in N:
			var n: Noite = Fase.new(dados, int(d), j + 1) if m > 0 else Noite.new(dados, int(d), j + 1); n.robo["estilo"] = a.estilo; if a.has("golpe"): n.robo["golpe"] = a.golpe
			if m > 0: (n as Fase).herda(_pac(m), {"ambar": 420 * m, "mudas": m})
			for f in n.nf:
				n.ambar += 40; n.compra_auto(); if f > 0: var q := f - 1 + 4 * m; if q < PAC.size(): n._aplica(PAC[q]) # cada flor acesa dá uma carta
				n._recalcula(); n.h.vida = n.h.vida_max; n.h.lume = n.h.lume_max; n.bichos.clear(); n.tiros.clear(); n.flor = f; n.flor_vida = 100; n.onda = 0; n.espera = 1.0; n.etapa = Noite.Etapa.ONDAS; n.h.pos = n.chao(Mapa.FLORES[f] + Vector2(10, 10), 5.0); n._volta = n.h.pos; defesas += 1; var t := 0
				while t < 60 * 240 and n.etapa == Noite.Etapa.ONDAS:
					t += 1; var v: float = n.h.vida; n.passo(Robo.joga(n, float(p))); var pg: float = maxf(0.0, v - float(n.h.vida)) / n.h.vida_max; perdeu += pg; var levou := false
					for e: Array in n.ev:
						flor += int(e[0] == "flor_caiu"); if e[0] == "dano": golpes += 1; levou = true
					if not levou: frio += pg
				tempo += t / 60.0; if n.etapa == Noite.Etapa.MORTO: caiu += 1; n.etapa = Noite.Etapa.VOO; n.h.morto = 0.0
				n.chefe = null; n.acesas[f] = true; n.abert[f] = 1.0
		print("DUREZA ondas da terra %d dif %s mão %s | por flor: %3.0f s, vida perdida %3.0f%% (%.0f%% sem golpe), golpes %.1f | caiu %d e a flor %d em %d defesas" % [m, d, p, tempo / defesas, 100.0 * perdeu / defesas, 100.0 * frio / defesas, float(golpes) / defesas, caiu, flor, defesas])
