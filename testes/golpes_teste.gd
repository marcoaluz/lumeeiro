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
