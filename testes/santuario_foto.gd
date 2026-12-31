extends Node
## Fotos do santuário, do âmbar e do mapa no jogo de verdade. godot res://testes/santuario_foto.tscn -- --robo --terra=0 --saida=PASTA [--so=perto,mapa,tela]
## Com --so=compra não fotografa: confere no jogo que F abre o santuário, que ali se compra e que longe não. Serve sem tela (--headless).
func _ready() -> void:
	var a := {}; for x in OS.get_cmdline_user_args(): a[x.trim_prefix("--").get_slice("=", 0)] = x.get_slice("=", 1)
	var so: PackedStringArray = String(a.get("so", "perto,longe,gota,mapa,tela,ramo")).split(","); var pr: Node = load("res://principal.tscn").instantiate(); add_child(pr)
	while not pr._pronto or pr.n == null or pr.modo != pr.Modo.JOGO: await get_tree().process_frame
	var n: Noite = pr.n; n.ambar = 260; n.u_espera = 1e9; var s := Mapa.santuario(); var f := Vector3(Mapa.INICIO.x - s.x, 0, Mapa.INICIO.y - s.z).normalized(); n.h.pos = s + f * 7.5 + Vector3.UP * 3.0; n.h.mira = -f; n.h.vel = Vector3.ZERO
	if "compra" in so: await _compra(pr, n, s, f); return
	for i in 50: await get_tree().process_frame
	pr.process_mode = Node.PROCESS_MODE_DISABLED; var cam := Camera3D.new(); add_child(cam); cam.fov = 50; cam.near = 0.05; cam.far = 900; var P: String = a.saida + "/" + Mapa.NOMES[Mapa.mundo] + "_"
	if "mapa" in so: await _foto(P + "mapa")
	cam.make_current(); pr.ui.visible = false; pr._sant.mostrar(n.h.pos, true, 4.0, 3.0)
	if "perto" in so: cam.look_at_from_position(s + f.rotated(Vector3.UP, 0.5) * 9.5 + Vector3.UP * 4.0, s + Vector3.UP * 2.0); await _foto(P + "perto")
	if "longe" in so: cam.look_at_from_position(s + f.rotated(Vector3.UP, -0.3) * 26.0 + Vector3.UP * 9.0, s + Vector3.UP * 2.0); await _foto(P + "longe")
	if "gota" in so: cam.look_at_from_position(s + f * 3.0 + Vector3.UP * 3.4, s + Vector3.UP * 3.1); await _foto(P + "gota")
	pr.ui.visible = true
	if "tela" in so:
		pr.ui.evolucao(pr._dados_evolucao(false)); for i in 40: await get_tree().process_frame
		await _foto(P + "tela"); n.h.pos = s + Vector3.UP * 60; pr.ui.evolucao(pr._dados_evolucao(false)); for i in 40: await get_tree().process_frame
		await _foto(P + "tela_longe")
	if "trava" in so: # tudo o que a terra deixa já comprado: o que falta diz onde abre
		n.ambar = 900; n.compra_auto(); n.gp.pega(n, "raio"); n.h.pos = s + Vector3.UP * 3.0 + f * 3.0; pr.ui.evolucao(pr._dados_evolucao(false)); for i in 40: await get_tree().process_frame
		await _foto(P + "trava"); pr.ui.golpes(pr._dados_evolucao(false)); pr.ui._foco = 1; for i in 40: await get_tree().process_frame
		await _foto(P + "golpes"); pr._muda_nova = pr.dados.mudas[0]; pr.ui.evolucao(pr._dados_evolucao(true)); for i in 40: await get_tree().process_frame
		await _foto(P + "viagem"); pr.ui.opcoes("pausa"); for i in 40: await get_tree().process_frame
		await _foto(P + "opcoes")
	OS.kill(OS.get_process_id())
func _foto(c: String) -> void:
	for i in 4: await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg(c + ".jpg", 0.9); print("FOTO ", c.get_file())
func _compra(pr: Node, n: Noite, s: Vector3, f: Vector3) -> void:
	var ruim := [0]; var ve := func(q: String, ok: bool) -> void: print(("ok      " if ok else "FALHOU  ") + q); ruim[0] += int(not ok)
	pr.set_process(false); pr._args.erase("robo"); n.bichos.clear(); n.u.clear(); n.arv.chifre = 0; n.ambar = 260 # sem o robô, que compra sozinho
	var tecla := func() -> void: var e := InputEventAction.new(); e.action = "interagir"; e.pressed = true; pr._unhandled_input(e)
	n.h.pos = s + Vector3.UP * 40; tecla.call(); ve.call("longe, F não abre nada", pr.modo == pr.Modo.JOGO)
	pr._abre_evolucao(pr._comeca_de_novo); pr._comprou("chifre"); ve.call("longe, a árvore abre mas não vende", n.ramo("chifre") == 0 and n.ambar == 260); pr._fecha_evolucao(); await get_tree().process_frame
	n.h.pos = s + f * 4.0 + Vector3.UP * 3.0; ve.call("de perto o lugar é reconhecido", n.no_santuario()); pr.modo = pr.Modo.JOGO; tecla.call(); ve.call("F abre a evolução", pr.modo == pr.Modo.EVOLUI)
	pr._comprou("chifre"); ve.call("ali se compra", n.ramo("chifre") == 1 and n.ambar == 210); pr._comprou("chifre"); ve.call("o segundo nível espera o Brejo", n.ramo("chifre") == 1 and n.ambar == 210); pr._comprou("golpe:raio"); ve.call("o golpe também", n.gp.ativo == "raio" and n.ambar == 120)
	n.h.pos = s + Vector3.UP * 40; pr._comprou("golpe:raio"); ve.call("trocar o que já é dele vale longe", n.ambar == 120); print("RESULTADO: ", "OK" if ruim[0] == 0 else "FALHOU"); OS.kill(OS.get_process_id())
