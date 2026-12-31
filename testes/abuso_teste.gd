extends SceneTree
## Procura ponto seguro nos chefes: um jogador preguiçoso voa em círculo, de longe e do alto, e só atira. Não desvia, não investe, não usa clarão nem golpe especial.
## Se ele vence perdendo menos de 60% da vida, ou se passa sete minutos sem perder uma barra inteira, o chefe tem um lugar onde não alcança ninguém.
## godot --headless -s testes/abuso_teste.gd -- chefe=louva [modo=circula,ponto] [alto=12,25,40] [longe=30,50] [n=4] [dif=1]
## modo: circula (dá voltas) ou ponto (sobe e fica parado). "da arena" é a distância média até o centro da luta: mostra se dá para bater de fora.
const MUNDO := {"louva": 0, "lacraia": 0, "urutau": 0, "sapo": 1, "teiu": 2, "aranha": 3, "mariposa": 4, "breu": 5}
const PAC := ["faisca", "chifre", "lanterna", "asa", "carapaca", "nova", "leque", "escudo", "companheira", "faisca", "vento", "folego", "chifre", "perfura", "eco", "carapaca", "lanterna"]
const LIMITE := 60 * 420 # sete minutos de luta
const BARATO := 60.0 # vencer perdendo menos que isto (em % da vida) é ponto seguro
var _achou := 0
func _init() -> void:
	if not (get_script() as Script).resource_path.ends_with("abuso_teste.gd"): return # pes_teste.gd usa só o preparo da luta
	var a := {"chefe": "louva", "modo": "circula", "alto": "12,25,40", "longe": "30,50", "n": "4", "dif": "1"}
	for x in OS.get_cmdline_user_args(): a[x.get_slice("=", 0)] = x.get_slice("=", 1)
	if not MUNDO.has(a.chefe): print("chefe desconhecido: ", a.chefe); quit(1); return
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); Mapa.troca(MUNDO[a.chefe])
	for modo: String in String(a.modo).split(","):
		for alto: String in String(a.alto).split(","):
			for longe: String in String(a.longe).split(","):
				_roda(dados, a.chefe, modo, float(alto), float(longe), int(a.n), int(a.dif))
	print("RESULTADO: ", "OK" if _achou == 0 else "PONTO SEGURO em %d jeitos" % _achou); quit(0 if _achou == 0 else 1)
## a força com que se chega de verdade: além do que veio de trás, as três cartas e o âmbar da própria terra (dureza_teste.gd esquece os dois)
func _prepara(dados: Dictionary, tp: String, dif: int, semente: int) -> Noite:
	var m: int = MUNDO[tp]; var n: Noite = Fase.new(dados, dif, semente) if m > 0 else Noite.new(dados, dif, semente)
	if m > 0: (n as Fase).herda(_pac(m), {"ambar": 420 * m + 330, "mudas": m})
	else:
		for q in (1 if tp == "louva" else 3): n._aplica(PAC[q])
		n.ambar = 70 if tp == "louva" else 190
	n.compra_auto()
	if tp == "urutau": n._aplica(PAC[3])
	for k in int({"louva": 2, "lacraia": 4}.get(tp, n.nf)):
		n.acesas[k] = true; n.abert[k] = 1.0
	n.flor = 0; n.h.pos = n.chao(Mapa.FLORES[0] + Vector2(12, 12), 6.0) if m == 0 else (n as Fase).arena(9.0) + Vector3(0, 0, 26)
	n._recalcula(); n.h.vida = n.h.vida_max; n.h.lume = n.h.lume_max
	if tp != "urutau": n._comeca_chefe(tp)
	else:
		n.etapa = Noite.Etapa.FINAL; n.flor = -1; n.h.pos = n.chao(Vector2(0, 86), 8.0); n._nasce_urutau()
	return n
func _roda(dados: Dictionary, tp: String, modo: String, alto: float, longe: float, N: int, dif: int) -> void:
	var venceu := 0; var empate := 0; var tempo := 0.0; var perdeu := 0.0; var golpes := 0; var fora := 0.0; var passos := 0
	for j in N:
		var n := _prepara(dados, tp, dif, j + 1); var t := 0
		var meio: Vector2 = Mapa.FLORES[0] if tp in ["louva", "lacraia"] else Mapa.ARENA
		while t < LIMITE and n.chefe != null and n.chefe.acao != "morre" and n.etapa in [Noite.Etapa.CHEFE, Noite.Etapa.FINAL]:
			t += 1; var v: float = n.h.vida; n.passo(_preguica(n, modo, alto, longe)); perdeu += maxf(0.0, v - float(n.h.vida)) / n.h.vida_max
			fora += Vector2(n.h.pos.x, n.h.pos.z).distance_to(meio); passos += 1
			for e: Array in n.ev: golpes += int(e[0] == "dano")
		tempo += t / 60.0
		if t >= LIMITE: empate += 1
		elif n.etapa != Noite.Etapa.MORTO: venceu += 1
	var p := 100.0 * perdeu / N; var seguro := venceu * 2 >= N and p < BARATO or empate * 2 >= N and p < 100.0; _achou += int(seguro)
	print("ABUSO %-8s %-7s alto %2.0f longe %2.0f | venceu %d, empatou %d de %d | %3.0f s | vida perdida %3.0f%% | golpes %.1f | %3.0f da arena%s" % [tp, modo, alto, longe, venceu, empate, N, tempo / N, p, float(golpes) / N, fora / maxi(1, passos), "  <- PONTO SEGURO" if seguro else ""])
func _pac(m: int) -> Dictionary:
	var r := {}
	for q in 4 + (m - 1) * 4 + 3:
		if q < PAC.size(): r[PAC[q]] = int(r.get(PAC[q], 0)) + 1
	return r
func _preguica(n: Noite, modo: String, alto: float, longe: float) -> Dictionary:
	var h: Dictionary = n.h; var p: Vector3 = n._perto_chefe(h.pos); var centro := Vector2(p.x, p.z); var aqui := Vector2(h.pos.x, h.pos.z)
	var saida := (aqui - centro).normalized() if aqui.distance_to(centro) > 0.5 else Vector2(0, 1); var vai := centro + saida.rotated(0.35) * longe
	if modo == "ponto":
		if not n.robo.has("ponto"): n.robo["ponto"] = aqui
		vai = n.robo.ponto
	var quer := Vector3(vai.x, Mapa.altura(vai.x, vai.y) + alto, vai.y) - (h.pos as Vector3)
	return {"mover": quer.limit_length(6.0) / 6.0, "mira": (p - (h.pos as Vector3)).normalized(), "investir": false, "atirar": h.lume > 3.0, "nova": false, "apagar": not h.aceso and h.cego <= 0.0, "interagir": false, "especial": false}
