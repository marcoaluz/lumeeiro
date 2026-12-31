extends SceneTree
## O santuário e o âmbar: um lugar por terra, chão firme, com caminho até lá; o teto por terra; o veio que seca; o Q com fôlego. godot --headless -s testes/santuario_teste.gd
var ruins := 0
func diz(q: String, ok: bool, x: Variant = "") -> void: print(("ok      " if ok else "FALHOU  ") + q + ("" if ok else "  " + str(x))); if not ok: ruins += 1
func _init() -> void:
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json"))
	for m in 6:
		Mapa.troca(m); var s := Mapa.santuario(); var ini := Vector3(Mapa.INICIO.x, Mapa.altura(Mapa.INICIO.x, Mapa.INICIO.y) + 4.0, Mapa.INICIO.y); var porta := s + Vector3(Mapa.INICIO.x - s.x, 0, Mapa.INICIO.y - s.z).normalized() * 2.4 + Vector3.UP * 2.6; var r: Array = Mapa.colide(porta, 0.8); var pior := 0.0
		for k in 8: var q := Vector2(s.x, s.z) + Vector2.from_angle(k * TAU / 8.0) * 4.2; pior = maxf(pior, absf(Mapa.altura(q.x, q.y) - s.y))
		var rota := Mapa.caminho(ini, porta); diz("%s: santuário em (%.0f, %.1f, %.0f), a %.0f da chegada, desnível %.1f" % [Mapa.NOMES[m], s.x, s.y, s.z, Vector2(s.x, s.z).distance_to(Mapa.INICIO), pior], (r[1] as Vector3).length() < 0.01 and pior < 2.2 and not rota.is_empty() and rota[-1].distance_to(s) < 6.0, [r, pior, rota.size()])
	Mapa.troca(0); var n := Noite.new(dados, 1, 3); n.ambar = 9999
	for i in 9: for x: String in n.arv: n.compra(x)
	diz("na Mata cada ramo para no primeiro nível", n.arv.values().all(func(v: int) -> bool: return v == 1), n.arv); diz("a árvore diz em que terra abre o próximo", n.travado("chifre") and n.abre_em("chifre") == 1)
	n.gp.pega(n, "raio"); diz("um golpe especial na Mata", n.gp.pega(n, "abalo") == "" and n.gp.tem == ["raio"], n.gp.tem); n.mudas = 1; diz("o segundo vem na terra seguinte", n.gp.pega(n, "abalo") == "compra")
	for q: Array in [[2, 3], [4, 4]]:
		n.mudas = q[0]; for i in 9: for x: String in n.arv: n.compra(x)
		diz("terra %d chega ao nível %d" % [q[0] + 1, q[1]], n.arv.values().all(func(v: int) -> bool: return v == q[1]), n.arv)
	n = Noite.new(dados, 1, 4); var soma := func() -> int: return n.gotas.reduce(func(a: int, g: Dictionary) -> int: return a + int(g.ambar), 0)
	for i in 200: n._do_veio(n.h.pos, 3)
	diz("sem acender flor, os bichos param de dar âmbar em %d" % (Noite.VEIO / 6), soma.call() == Noite.VEIO / 6 and n.veio() == 0, soma.call())
	for k in 5: n.acesas[k] = true; for i in 200: n._do_veio(n.h.pos, 3)
	diz("a terra inteira dá %d" % Noite.VEIO, soma.call() == Noite.VEIO and n.veio() == 0, soma.call()); var o := Noite.new(dados, 1, 4); o.evolui_de(JSON.parse_string(JSON.stringify(n.guardar()))); diz("a gravação lembra que o veio secou", o.tirado == Noite.VEIO)
	diz("longe do santuário não se gasta", not n.no_santuario()); n.h.pos = Mapa.santuario() + Vector3.UP * 2.5; diz("no santuário, sim", n.no_santuario()); n.nasce("vespa", n.h.pos + Vector3.UP * 20); diz("com bicho por perto, não", not n.no_santuario())
	# apagar a luz
	n = Noite.new(dados, 1, 5); var nada := {"mover": Vector3.ZERO, "mira": Vector3.FORWARD}; var q := nada.duplicate(); q["apagar"] = true; n.passo(q); diz("Q apaga", not n.h.aceso); var t := 0
	while not n.h.aceso and t < 1200: n.passo(nada); t += 1
	diz("a luz volta sozinha em %.1f s" % (t / 60.0), absf(t / 60.0 - Noite.ESCURO) < 0.1); n.passo(q); diz("logo depois não apaga de novo", n.h.aceso); t = 0
	while not n.pode_apagar() and t < 1200: n.passo(nada); t += 1
	diz("descansa %.1f s e volta a valer" % (t / 60.0), absf(t / 60.0 - 8.0) < 0.2); n.passo(q); n.passo(nada); n.passo(q); t = 0
	while not n.pode_apagar() and t < 1200: n.passo(nada); t += 1
	diz("um toque curto descansa só %.1f s" % (t / 60.0), t / 60.0 > 2.8 and t / 60.0 < 3.4); print("RESULTADO: ", "OK" if ruins == 0 else "FALHOU"); quit(mini(1, ruins))
