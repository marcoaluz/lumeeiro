extends Node
## Alguma coisa some ou aparece de repente? O tempo para, a câmera anda 15 cm por quadro e cada pedaço da tela é comparado com o quadro anterior.
## Movimento liso muda um pouco em todo quadro; um pulo muda muito num só. godot res://testes/pulos.tscn -- --robo --terra=1 [--quadros=700] [--saida=PASTA] [--q=1] [--prova]
const LX := 640; const AX := 360; const BX := 32
var p: Node; var a := {}
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): a[s.get_slice("=", 0).trim_prefix("--")] = s.get_slice("=", 1) if "=" in s else "1"
	process_mode = Node.PROCESS_MODE_ALWAYS; process_priority = 1000; Dados.opcoes["sincronia"] = false; Dados.opcoes.qualidade = int(a.get("q", "1")); p = load("res://principal.tscn").instantiate(); add_child(p)
	while not (p._pronto and p.modo == p.Modo.JOGO): await get_tree().process_frame
	for i in 30: await get_tree().process_frame
	p.set_process(false); p.ui.visible = false; p.heroi.visible = false; var cam: Camera3D = p.cam; cam.set_process(false); cam.attributes = null
	var ini: Vector3 = p.n.h.pos; var rota: PackedVector3Array = Mapa.caminho(ini, p.n.objetivo()); var pts: Array = [ini + Vector3.UP * 2.0]; for q in rota: pts.append(q + Vector3.UP * 2.0)
	if pts.size() < 3: pts.append(ini + Vector3(0, 6, -60))
	var ant := PackedByteArray(); var ant_im: Image; var hist: Array = []; var achados: Array = []; var k := 0; var pos: Vector3 = pts[0]; var olha := ((pts[mini(3, pts.size() - 1)] as Vector3) - pos).normalized(); var nq := int(a.get("quadros", "700"))
	for i in nq + 12:
		if i >= 12:
			while k < pts.size() - 1 and pos.distance_to(pts[k]) < 1.0: k += 1
			var d: Vector3 = (pts[k] as Vector3) - pos; if d.length() < 1.0 and k == pts.size() - 1: break
			pos += d.normalized() * float(a.get("passo", "0.15")); olha = olha.slerp((d.normalized() + Vector3.DOWN * 0.22).normalized(), 0.004).normalized()
		cam.look_at_from_position(pos, pos + olha); _mata(cam)
		if a.has("prova") and i == 200: for g: Array in p.mata.setores: (g[0] as Node3D).visible = false # pulo de propósito: o teste tem de apontar o quadro 200
		await RenderingServer.frame_post_draw; var im := get_viewport().get_texture().get_image(); im.convert(Image.FORMAT_RGB8); im.resize(LX, AX, Image.INTERPOLATE_BILINEAR); var b := im.get_data()
		if i > 12:
			var difs := PackedFloat32Array()
			for by in AX / BX: for bx in LX / BX:
				var s := 0
				for y in range(by * BX, by * BX + BX, 3): for x in range(bx * BX, bx * BX + BX, 3): var o := (y * LX + x) * 3 + 1; s += absi(b[o] - ant[o])
				difs.append(s / 121.0)
			hist.append(difs); if hist.size() > 9: hist.pop_front()
			if hist.size() == 9: # o quadro do meio contra os quatro de antes e os quatro de depois
				for j in difs.size():
					var viz: Array = []; for q in 9: if q != 4: viz.append(hist[q][j])
					viz.sort(); var meio: float = hist[4][j]; if meio > 2.5 and meio > 3.0 * float(viz[6]) + 0.6: achados.append([i - 4, j % (LX / BX), j / (LX / BX), meio, viz[4]])
		if a.has("saida") and str(i) in String(a.get("olhar", "")).split(","): im.save_jpg("%s/%s_%04d.jpg" % [a.saida, Mapa.NOMES[Mapa.mundo], i], 0.92)
		ant = b; ant_im = im
	var quadros := {}; for x: Array in achados: quadros[x[0]] = quadros.get(x[0], []) + [x]
	var l: Array = quadros.keys(); l.sort_custom(func(x: int, y: int) -> bool: return quadros[x].size() > quadros[y].size())
	print("PULOS %s q%d: %d pedaços em %d quadros, de %d" % [Mapa.NOMES[Mapa.mundo], int(Dados.opcoes.qualidade), achados.size(), quadros.size(), nq])
	for x: int in l.slice(0, 8): print("  quadro %d (andou %.0f): %d pedaços, maior %.1f, perto de coluna %d linha %d" % [x, x * float(a.get("passo", "0.15")), quadros[x].size(), quadros[x].map(func(z: Array) -> float: return z[3]).max(), quadros[x][0][1], quadros[x][0][2]])
	get_tree().quit()
## cenário e clima com o tempo parado, acompanhando a câmera
func _mata(cam: Camera3D) -> void:
	var h: Dictionary = p._estado().duplicate(); h.pos = cam.global_position + Vector3.DOWN * 400.0; var j := {"h": h, "cam": cam.global_transform, "t": 5.0, "ameaca": 0.0, "prog": 0.0}; p.mata.mostrar(j, 0.0); p.clima.mostrar(j, 0.0)
	for x: String in ["_ar", "_brilhos", "_folhas"]: if x in p.clima and p.clima.get(x) != null: (p.clima.get(x) as Node3D).visible = false
