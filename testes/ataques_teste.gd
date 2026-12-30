extends SceneTree
## Os golpes contra quem voa alto (Ataques) e os corpos que ficam. godot --headless -s testes/ataques_teste.gd
var ruins := 0; var dados: Dictionary
func _diz(ok: bool, t: String) -> void: print(("  ok    " if ok else "  FALHA ") + t); ruins += int(not ok)
func _nada(mira := Vector3(0, 0, -1)) -> Dictionary: return {"mover": Vector3.ZERO, "mira": mira, "investir": false, "nova": false, "apagar": false, "especial": false, "atirar": false, "interagir": false, "segura": false}
func _luta(tipo: String, m: int) -> Noite:
	Mapa.troca(m); var n: Noite = Fase.new(dados, 1, 3) if m > 0 else Noite.new(dados, 1, 3); n._recalcula()
	if tipo == "urutau": n.etapa = Noite.Etapa.FINAL; n.flor = -1; n.h.pos = n.chao(Vector2(0, 86), 12.0); n._nasce_urutau()
	else:
		if m == 0: n.flor = 0; n.acesas[0] = true; n.h.pos = n.chao(Mapa.FLORES[0] + Vector2(14, 14), 12.0)
		else: n.h.pos = (n as Fase).arena(12.0) + Vector3(0, 0, 24)
		n._comeca_chefe(tipo)
	n.h.vida = 1e5; n.h.vida_max = 1e5; n.h.lume = n.h.lume_max; n.ev.clear(); return n
## roda a ação até acabar, com o besouro parado no lugar; devolve o que aconteceu
func _roda(n: Noite, acao: String, seg: float, parado := true) -> Dictionary:
	var r := {}; var p: Vector3 = n.h.pos; var v: float = n.h.vida; var t := 0
	while t < seg * 60 and n.chefe != null:
		t += 1; if parado and n.h.tonto <= 0.0 and n.h.prensa <= 0.0: n.h.pos = p; n.h.vel = Vector3.ZERO
		n.passo(_nada()); for e: Array in n.ev: r[e[0]] = int(r.get(e[0], 0)) + 1
		n.ev.clear(); r["tonto_max"] = maxf(r.get("tonto_max", 0.0), n.h.tonto); r["prensa_max"] = maxf(r.get("prensa_max", 0.0), n.h.prensa); r["espinhos"] = maxi(r.get("espinhos", 0), n.tiros.filter(func(q: Dictionary) -> bool: return q.tipo == "espinho").size())
		if n.chefe != null and n.chefe.acao != acao and t > 10 and acao != "": break
	r["doeu"] = v - n.h.vida; return r
## voa em volta do chefe a `raio`, sempre na mesma curva, por `seg` segundos
func _foge(n: Noite, seg: float, raio: float) -> Dictionary:
	var r := {"caca": false, "longe": 0.0, "doeu": 0.0}; var casa := Vector2(n.chefe.pos.x, n.chefe.pos.z); var v: float = n.h.vida; var a := 0.0
	for t in int(seg * 60):
		if n.chefe == null: break
		a += 17.0 / raio * Noite.DT; var alvo := n.chao(casa + Vector2.from_angle(a) * raio, 16.0); n.h.vel = (alvo - (n.h.pos as Vector3)).limit_length(17.0) if t > 0 else Vector3.ZERO; n.h.pos = (n.h.pos as Vector3) + (n.h.vel as Vector3) * Noite.DT; n.h.lume = n.h.lume_max
		n.passo(_nada()); n.ev.clear(); r.caca = r.caca or Ataques.cacando(n.chefe); r.longe = maxf(r.longe, Vector2(n.chefe.pos.x, n.chefe.pos.z).distance_to(casa))
	r.doeu = v - n.h.vida; return r
func _init() -> void:
	dados = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json"))
	var n := _luta("louva", 0); n._c_acao("espinho", 2.3); var r := _roda(n, "espinho", 4.0); _diz(int(r.get("louva_espinho", r.espinhos)) >= 3 and r.doeu > 0.0, "louva: tres levas de espinhos, e acertam quem fica parado (%.0f)" % r.doeu); _diz(n.chefe.abertura, "louva: fica aberta depois")
	n = _luta("lacraia", 0); Ataques.comeca_bola(n, n.chefe); r = _roda(n, "bola", 9.0); _diz(r.doeu > 0.0 and n.chefe.abertura, "lacraia: a bola alcanca no ar (%.0f) e no fim fica aberta" % r.doeu)
	n = _luta("lacraia", 0); n.chefe.acao = "atordoado"; n.chefe.dur = 99.0; n.chefe.t = 0.0; var g := n.chao(Vector2(n.h.pos.x, n.h.pos.z - 14.0), 0.5); n.h.pos = g + Vector3(0, 0.6, 9.0); n.bichos.clear(); Ataques.gosma_cai(n, g); var r0: float = n.gosmas[0].r
	for i in 180: Ataques.gosmas(n)
	_diz(n.gosmas[0].r > r0 + 0.6, "gosma: cresce sozinha (%.2f -> %.2f)" % [r0, n.gosmas[0].r]); var p: Vector3 = n.h.pos; var tiros := 0
	while tiros < 400 and not n.gosmas.is_empty(): tiros += 1; n.h.pos = p; n.h.vel = Vector3.ZERO; n.h.lume = n.h.lume_max; var i := _nada((g - p).normalized()); i.atirar = true; n.passo(i); n.ev.clear()
	_diz(n.gosmas.is_empty(), "gosma: fagulha estoura (%.1f s de tiro)" % (tiros / 60.0)); Ataques.gosma_cai(n, n.h.pos); var v: float = n.h.vida; n.h.imune = 0.0; n.passo(_nada()); _diz(n.h.vida < v and n.h.lento > 0.0, "gosma: encostou, estoura e deixa lento (%.0f)" % (v - n.h.vida))
	n = _luta("lacraia", 0); n.chefe.acao = "corre"; n._c_acao("cospe", 3.4); n.h.pos = n.chao(Mapa.FLORES[0] + Vector2(20, 20), 9.0); r = _roda(n, "", 6.0); _diz(int(r.get("gosma_cai", 0)) > 0, "gosma: o que ela cospe vira poca no chao (%d)" % int(r.get("gosma_cai", 0)))
	n = _luta("urutau", 0); n.chefe.pos = n.h.pos + Vector3(0, 8, 14); n._c_acao("guincho", 2.1); r = _roda(n, "guincho", 3.0); _diz(r.tonto_max > 1.0 and n.chefe.acao == "mergulha", "urutau: o grito deixa tonto (%.1f s) e ele mergulha na hora" % r.tonto_max); r = _roda(n, "mergulha", 3.0, false); _diz(r.doeu > 0.0, "urutau: e acerta quem ficou tonto (%.0f)" % r.doeu)
	n = _luta("urutau", 0); n.chefe.pos = n.h.pos + Vector3(0, 20, 60); n._c_acao("guincho", 2.1); n.chefe.k = 0.5; n.chefe.t = 1.05; r = _roda(n, "guincho", 3.0); _diz(r.tonto_max <= 0.0, "urutau: fora do circulo, nada")
	n = _luta("sapo", 1); n._c_acao("jorro", 2.5); r = _roda(n, "jorro", 4.0); _diz(r.doeu > 0.0 and n.chefe.abertura, "sapo: o jato acerta quem fica parado (%.0f) e ele abre a guarda" % r.doeu)
	n = _luta("teiu", 2); n.h.pos = (n.chefe.pts[0] as Vector3) + (n.chefe.dir as Vector3) * 20.0 + Vector3.UP * 12.0; n._c_acao("sopro", 1.75); r = _roda(n, "sopro", 3.0); _diz(r.doeu > 0.0 and r.prensa_max > 1.0, "teiu: o sopro derruba e prende (%.1f s)" % r.prensa_max)
	# quem foge para longe: o chefe vai buscar, e volta
	for q: Array in [["louva", 0], ["lacraia", 0], ["urutau", 0], ["teiu", 2], ["aranha", 3]]:
		n = _luta(q[0], q[1]); r = _foge(n, 14.0, 50.0); _diz(r.caca and r.longe > 45.0, "%s: persegue quem fica longe (foi a %.0f da arena)" % [q[0], r.longe]); _diz(r.doeu > 0.0, "%s: e alcanca quem voa sempre na mesma curva (%.0f)" % [q[0], r.doeu])
	n = _luta("louva", 0); n.h.pos = n.chao(Mapa.FLORES[0] + Vector2(24, 0), 12.0); n.chefe.pos = n.chao(Mapa.FLORES[0]); n.chefe.caca = 6.0; var pulou := Ataques.comeca_voo(n, n.chefe, 1.0); r = _roda(n, "salto", 4.0); _diz(pulou and r.doeu > 0.0 and n.chefe.acao == "atordoado" and n.chefe.abertura, "louva: o salto longo pega quem fica parado (%.0f) e deixa ele aberto" % r.doeu)
	n = _luta("louva", 0); n.h.pos = n.chao(Mapa.FLORES[0] + Vector2(24, 0), 12.0); n.chefe.pos = n.chao(Mapa.FLORES[0]); n.chefe.caca = 6.0; Ataques.comeca_voo(n, n.chefe, 1.0); var antes: float = n.h.vida
	for i in 200:
		if n.chefe.acao != "salto": break
		if n.chefe.k > Ataques.VOO_TRAVA: n.h.pos += Vector3(0, 0, 17.0 * Noite.DT) # virou depois que ele travou o ponto
		n.passo(_nada()); n.ev.clear()
	_diz(n.h.vida >= antes, "louva: e erra quem muda de direcao na hora")
	n = _luta("louva", 0); var tf := {"pos": n.h.pos + Vector3(40, 0, 0)}; var tl := {"pos": n.h.pos + Vector3(75, 0, 0)}; _diz(is_equal_approx(n._chega(tf), 1.0) and n._chega(tl) < 0.35, "fagulha: inteira ate 45, fraca de muito longe (%.2f)" % n._chega(tl)); n.estilo = "farol"; _diz(is_equal_approx(n._chega(tl), 1.0), "fagulha: o Farol continua acertando de longe")
	var ab := []
	for lado: float in [12.0, 60.0]: # a mata ensina, mas a sobra da abertura e de quem fica perto
		n = _luta("urutau", 0); n.h.pos = (n.chefe.pos as Vector3) + Vector3(12, 6, 0); n._c_acao("atordoado", n._folga(3.6)); n.chefe.abertura = true; var tt := 0
		while n.chefe.acao == "atordoado" and tt < 900: tt += 1; n.h.pos = (n.chefe.pos as Vector3) + Vector3(lado, 6, 0); n.h.vel = Vector3.ZERO; n.passo(_nada()); n.ev.clear()
		ab.append(tt / 60.0)
	_diz(ab[0] > 6.0 and ab[1] < 3.8, "urutau: aberto %.1f s para quem fica perto, %.1f s para quem se afasta" % ab)
	var viu := {}
	for k in 12: n = _luta("breu", 5); n._rg.seed = k * 77 + 1; n.chefe.pos = (n as Fase).arena(); Ataques.comeca_laser(n as Fase, n.chefe, 1.0); var quer: int = n.chefe.rajada; if k < 3: r = _roda(n, "laser", 7.0); _diz(int(r.get("breu_laser", 0)) == quer and r.doeu > 0.0, "breu: carrega e atira %d vezes (%.0f)" % [quer, r.doeu])
	else: viu[quer] = true
	_diz(viu.has(3) and viu.has(5), "breu: as vezes tres, as vezes cinco")
	for q: Array in [["louva", 0], ["lacraia", 0], ["sapo", 1], ["teiu", 2], ["aranha", 3], ["mariposa", 4]]:
		n = _luta(q[0], q[1]); n.chefe.acao = "atordoado"; n.chefe.dur = 9.0; n.chefe.vida = 1.0; n._fere_chefe(500.0, n.chefe.pos); var t := 0
		while t < 900 and n.chefe != null: t += 1; n.passo(_nada()); n.ev.clear()
		_diz(n.corpos.size() == 1, "%s: o corpo fica" % q[0]); if n.corpos.is_empty(): continue
		var s: Dictionary = JSON.parse_string(JSON.stringify(n.guardar())); var m: Noite = Fase.new(dados, 1, 9) if q[1] > 0 else Noite.new(dados, 1, 9); m.retomar(s); _diz(m.corpos.size() == 1 and m.corpos[0].tipo == q[0] and (m.corpos[0].pos as Vector3).distance_to(n.corpos[0].pos) < 0.1, "%s: e continua la depois de salvar e voltar" % q[0])
	print("RESULTADO: ", "OK" if ruins == 0 else "%d FALHAS" % ruins); quit(int(ruins > 0))
