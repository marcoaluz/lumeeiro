extends SceneTree
## Os golpes novos do louva-a-deus (gira) e da lacraia (bote): acertam quem fica parado, erram quem sai do lugar certo, e abrem a guarda depois. godot --headless -s testes/golpes_teste.gd
var ruins := 0
func _init() -> void:
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json"))
	for dif in 3:
		confere("gira, parado atrás, dif %d" % dif, luta(dados, dif, "louva", "gira", Vector3(0, 3, 8), Vector3.ZERO), true)
		confere("gira, por cima, dif %d" % dif, luta(dados, dif, "louva", "gira", Vector3(0, 12, 8), Vector3.ZERO), false)
		confere("gira, longe, dif %d" % dif, luta(dados, dif, "louva", "gira", Vector3(0, 3, 16), Vector3.ZERO), false)
		confere("bote, parado, dif %d" % dif, luta(dados, dif, "lacraia", "bote", Vector3(0, 4, 18), Vector3.ZERO), true)
		confere("bote, de lado, dif %d" % dif, luta(dados, dif, "lacraia", "bote", Vector3(0, 4, 18), Vector3(14, 0, 0)), false)
	for x: Array in [["", "chifre"], ["ariete", "chifre"], ["muralha", "casca"], ["vendaval", "asas"], ["farol", "lanterna"]]: _estilo(dados, x[0], x[1])
	for quem in 2: _rei(dados, quem == 1)
	print("RESULTADO: ", "OK" if ruins == 0 else "FALHOU"); quit(mini(1, ruins))
func confere(nome: String, r: Array, quer: bool) -> void:
	var ok: bool = r[0] == quer and r[1] and r[2]; ruins += int(not ok); print("%-32s %s | acertou %s, abriu a guarda %s, voltou a lutar %s" % [nome, "ok" if ok else "RUIM", r[0], r[1], r[2]])
## o herói fica preso em `onde` (a partir do chefe) e só foge, com `vel`, depois que o golpe travou a mira
func luta(dados: Dictionary, dif: int, tipo: String, golpe: String, onde: Vector3, vel: Vector3) -> Array:
	var n := Noite.new(dados, dif, 1); n.acesas[0] = true; n.flor = 0; n._comeca_chefe(tipo); var c: Dictionary = n.chefe; var base := n.chao(Mapa.FLORES[0]); c.pos = base; c.vida = c.vida_max * 0.5; c.fase = 2; c.dir = Vector3.FORWARD
	if tipo == "lacraia": for i in 26: c.pts[i] = base + Vector3(0, 1.3, -i * 1.5)
	var p := base + onde; n.h.pos = p; c.acao = golpe; c.t = 0.0; c.k = 0.0; c.dur = 1.7 if golpe == "gira" else 2.0; c["fez"] = false; c["gira0"] = c.dir; c["de"] = c.pts[0] if tipo == "lacraia" else c.pos; var acertou := false; var abriu := false
	for i in 400:
		if c.acao == golpe and c.k > 0.38: p += vel / 60.0
		n.h.pos = p; n.h.vel = Vector3.ZERO; n.h.imune = 0.0; n.ev.clear(); n._chefe()
		if c.acao == golpe: for e: Array in n.ev: if e[0] == "dano": acertou = true
		if c.abertura: abriu = true
		if abriu and not c.abertura: return [acertou, true, c.acao in ["anda", "corre"]]
	return [acertou, abriu, false]
## desviar com a investida na hora: o chefe abre a guarda, e cada estilo faz o que promete
func _estilo(dados: Dictionary, e: String, ramo: String) -> void:
	var n := Noite.new(dados, 1, 1); n.ambar = 9999; n.mudas = 5; var r := []; # o quarto nível só abre da Copa em diante
	r.append(not n.escolhe_estilo(ramo)); for i in 4: n.compra(ramo)
	n.mudas = 0; n._recalcula(); n.h.vida = n.h.vida_max
	if e != "": r.append(n.escolhe_estilo(ramo) and n.estilo == e and n.mestre(e))
	var g := n.guardar(); var o := Noite.new(dados, 1, 1); o.evolui_de(g); r.append(o.estilo == e and is_equal_approx(o.h.vida_max, n.h.vida_max)); n.acesas[0] = true; n.flor = 0; n._comeca_chefe("lacraia"); var c: Dictionary = n.chefe; c.acao = "corre"; n.h.vida = n.h.vida_max * 0.5; n.h.pos = (c.pos as Vector3) + Vector3(0, 6, 9)
	var fechada := n._sente(); n.h.imune = 0.3; n.h.esq = 0.3; var v: float = n.h.vida; n.machuca(30, c.pos); r.append(n._guarda_aberta() and n._sente() > fechada * 3.0 and n.h.foco > 0.0 and n.h.vida >= v)
	n.h.esq = 0.0; n.h.imune = 0.3; c["brecha"] = 0.0; n.h.esq_cd = 0.0; n.machuca(30, c.pos); r.append(not n._guarda_aberta()) # imune por ter apanhado não é esquiva
	match e:
		"ariete": _proprio(n, e, r); n.h.inv_cd = 0.8; var a := n._chifre(); n._embala(); r.append(n._chifre() > a and n.h.inv_cd < 0.3)
		"muralha": r.append(n.h.vida > v); _proprio(n, e, r)
		"vendaval": r.append(n.freio > 1.0); _proprio(n, e, r)
		"farol": c["brecha"] = 0.0; n._brecha(1.5); r.append(n._guarda_aberta()); _proprio(n, e, r)
	var ok := not false in r; ruins += int(not ok); print("estilo %-10s %s %s" % [e if e != "" else "nenhum", "ok" if ok else "RUIM", r])

## o que só aquele besouro faz: o tiro dele e o que ele acumula (h.garra)
func _proprio(n: Noite, e: String, r: Array) -> void:
	n.chefe = null; n.tiros.clear(); n.bichos.clear(); n.h.garra = 0.0; n.h.embalo = 0; n.h.imune = 0.0; n.h.esq = 0.0; n.h.vida = n.h.vida_max; n.nasce("mutuca", (n.h.pos as Vector3) + Vector3(3, 0, 0)); var b: Dictionary = n.bichos[0]; b.vida = 9999.0
	match e:
		"ariete": Besouro.atira(n, n.h.pos, Vector3.FORWARD, null); r.append(n.tiros.size() == 5); n._embala(); n._embala(); r.append(b.acao != "atordoado"); n._embala(); r.append(b.acao == "atordoado"); n.h.embalo = 0
		"muralha":
			n.machuca(5.0, n.h.pos + Vector3.BACK); r.append(is_equal_approx(n.h.garra, 0.5)); r.append(is_equal_approx(Besouro.clarao(n), 2.0) and n.h.garra == 0.0)
			# a brasa pega também quem está ao lado de quem ela acertou
			n.nasce("mutuca", (b.pos as Vector3) + Vector3(2.5, 0, 0)); n.bichos[1].vida = 9999.0; Besouro.atira(n, n.h.pos, Vector3.RIGHT, null); n.tiros[0].pos = b.pos; Besouro.bateu(n, n.tiros[0], 30.0); r.append(n.bichos[1].vida < 9999.0)
		"vendaval":
			n.h.vel = Vector3(0, 0, -30); for i in 60: Besouro.passo(n)
			var rapido := Besouro.peso(n, {}); n.h.vel = Vector3.ZERO; for i in 60: Besouro.passo(n)
			r.append(rapido > 1.3 and Besouro.peso(n, {}) < 0.85)
		"farol":
			n.h.vel = Vector3.ZERO; n.h.aceso = true; for i in 70: Besouro.passo(n)
			r.append(n.h.garra >= 1.0); Besouro.atira(n, n.h.pos, Vector3.FORWARD, null); r.append(n.tiros[0].get("lanca", false) and n.h.garra == 0.0)
## o último golpe: depois que o Rei se levanta, uma investida que chega perto encerra a luta; sem ninguém no controle, ela se encerra sozinha. E o herói nunca entra no corpo do Breu
func _rei(dados: Dictionary, joga: bool) -> void:
	Mapa.troca(Mapa.CERNE); var n := Fase.new(dados, 1, 1); n._comeca_chefe("breu"); n.etapa = Noite.Etapa.REI; n.levanta_rei(); var t := 0.0; var perto := 99.0; var parado := {"mover": Vector3.ZERO, "mira": n.h.mira, "investir": false, "atirar": false, "nova": false, "apagar": false, "interagir": false}
	while n.etapa == Noite.Etapa.REI and t < 30.0: n.passo(Robo.joga(n, 0.8) if joga else parado); t += 1.0 / 60.0; perto = minf(perto, (n.h.pos as Vector3).distance_to((n.chefe.pos as Vector3) + Vector3.UP * 5.0))
	var ok: bool = n.etapa == Noite.Etapa.VENCIDA and (t < 6.0 if joga else t > 15.0 and t < 20.0) and perto > 7.0 and n.h.vida > 0.0; ruins += int(not ok); print("o golpe do rei, %s: %s em %.1f s, mais perto %.1f" % ["jogando" if joga else "parado", "ok" if ok else "RUIM", t, perto])
