extends Node3D
## Palco do povo: herói evoluído, Pisco, estátua, besouros da colônia e ovo. Uma foto por cena.
## foto.sh <projeto> 1280x720 "--fixed-fps 60 res://testes/povo_palco.tscn" -- --saida=PASTA --cenas="nome:peça:pose:câmera[:extra];..."
## peça: heroi | pisco | velho | estatua | pai mae irma irmao filhote | familia | trio | ovo | escada (o herói em cinco estágios)
## pose do herói: paira veloz tiro investe nova apagado deitado muda=0.4 queima=0.6; extra = forma, em ordem chifre/casca/asa/lanterna/ouro (1/1/1/1/1) ou um número só
## pose dos outros: ver _outro(). --luz=noite|manha|breu (padrão noite, o clima do jogo) --quadros=60 --qualidade=2
var a := {}; var cam := Camera3D.new(); var clima: Clima; var chao: MeshInstance3D
const CAMS := { # posição, alvo, abertura, em unidades do herói
	"tras": [Vector3(0.0, 1.45, 4.7), Vector3(0, 0.15, -0.6), 40.0], "jogo": [Vector3(0, 1.6, 4.9), Vector3(0, 0.7, -4), 66.0], "tras3": [Vector3(1.6, 1.25, 2.7), Vector3(0, 0.12, -0.10), 44.0], "costas": [Vector3(0.5, 1.5, 2.4), Vector3(0, 0.1, 0.05), 44.0],
	"frente": [Vector3(1.75, 0.62, -2.35), Vector3(0, 0.16, -0.20), 40.0], "gfrente": [Vector3(2.15, 0.95, -2.95), Vector3(0, 0.42, -0.15), 44.0], "gtras": [Vector3(1.35, 1.35, 2.55), Vector3(0, 0.26, -0.10), 44.0], "rosto": [Vector3(1.05, 0.36, -2.15), Vector3(0.0, 0.16, -0.55), 26.0], "lado": [Vector3(2.9, 0.45, -0.1), Vector3(0, 0.18, -0.05), 44.0], "cima": [Vector3(0.9, 2.5, 1.1), Vector3(0, 0, 0), 42.0], "frontal": [Vector3(0.0, 0.35, -2.8), Vector3(0, 0.22, 0), 40.0], "lant": [Vector3(0.75, 0.10, 1.55), Vector3(0, -0.04, 0.42), 26.0], "est": [Vector3(3.4, 1.2, 17.5), Vector3(0, 4.9, 0), 48.0], "est2": [Vector3(5.6, 4.4, 9.6), Vector3(-0.1, 6.2, 0), 46.0], "estrosto": [Vector3(1.9, 5.4, 9.2), Vector3(-0.35, 8.1, 0), 42.0], "estcam": [Vector3(-2.0, 1.2, 34.0), Vector3(0, 3.6, 0), 44.0], "esttras": [Vector3(-7.0, 5.0, -9.0), Vector3(0, 6.0, 0), 48.0], "estpe": [Vector3(1.6, 0.6, 8.2), Vector3(0, 1.4, 0), 44.0], "dorso": [Vector3(0.35, 2.3, 0.55), Vector3(0, 0.05, 0.05), 30.0], "chao": [Vector3(1.5, 1.35, -1.9), Vector3(0.05, 0.02, -0.05), 42.0], "fundo": [Vector3(-1.7, 0.3, 2.3), Vector3(0, 0.0, 0.15), 38.0]}
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.substr(s.find("=") + 1) if "=" in s else "1"
	cam.far = 700; cam.near = 0.05; add_child(cam); cam.make_current(); clima = Clima.new(); add_child(clima); clima.montar(cam); clima.qualidade(int(a.get("--qualidade", "2"))); GuardaTela.contar = true
	chao = MeshInstance3D.new(); var pl := PlaneMesh.new(); pl.size = Vector2(120, 120); pl.subdivide_depth = 60; pl.subdivide_width = 60; chao.mesh = pl; var k := StandardMaterial3D.new(); k.albedo_color = Color(0.07, 0.10, 0.045); k.roughness = 0.9; var nt := NoiseTexture2D.new(); nt.as_normal_map = true; nt.bump_strength = 12; nt.seamless = true; nt.noise = FastNoiseLite.new(); nt.generate_mipmaps = true; k.normal_enabled = true; k.normal_texture = nt; k.uv1_scale = Vector3(18, 18, 18); chao.material_override = k; add_child(chao)
	for i in 14:
		var t := MeshInstance3D.new(); var cy := CylinderMesh.new(); cy.top_radius = 0.5; cy.bottom_radius = 0.9; cy.height = 26; t.mesh = cy; t.material_override = k; var an := i * 2.4; t.position = Vector3(cos(an) * (9 + i * 1.6), 8, sin(an) * (9 + i * 1.6))
		if absf(t.position.x) > 3.5: add_child(t)
	var luz: String = a.get("--luz", "noite")
	if luz == "manha": clima.amanhecer(1.0); clima.progresso(1.0)
	if luz == "breu": clima.ameaca(1.0)
	for i in 40: if nt.get_image() == null: await get_tree().process_frame
	for c: String in String(a.get("--cenas", "h:heroi:paira:frente")).split(";", false): await _cena(c.split(":"))
	print("pixels inválidos ", GuardaTela.ruins, " estouros ", GuardaTela.estouros, " negativos ", GuardaTela.negativos); get_tree().quit()
func _forma(x: String) -> Dictionary:
	var v := x.split("/"); var f := {"ja": true}; var n := ["chifre", "casca", "asa", "lanterna", "ouro"]
	if x.begins_with("rei"): return {"estilo": x.get_slice("/", 1) if "/" in x else "", "mestre": 1.0, "ja": true, "chifre": 1.0, "casca": 1.0, "asa": 1.0, "lanterna": 1.0, "ouro": 1.0, "rei": float(a.get("--rei", "1"))}
	for i in 5: f[n[i]] = float(v[mini(i, mini(4, v.size() - 1))])
	if v.size() > 5: f["estilo"] = v[5] if v[5] != "-" else ""; f["mestre"] = 1.0 # 1/1/1/1/0/ariete
	if v.size() > 6: f["golpe"] = v[6]; f["via"] = v[7] if v.size() > 7 else "" # 1/1/1/1/0/-/raio/prisma; rei/ariete é o Rei vestido de um dos besouros
	return f
func _heroi(pose: String, extra: String) -> Array:
	var h := {"pos": Vector3.ZERO, "vel": Vector3(0, 0, -14), "vel_local": Vector3(0, 0, -14), "mira": Vector3(0, 0, -1), "lume": 0.85, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.0, "veloz": 0.3, "morto": 0.0, "t": 1.0, "especial": float(a.get("--carga", "0.6"))}; var p := pose.get_slice("=", 0); var v := float(pose.get_slice("=", 1)) if "=" in pose else 1.0
	match p:
		"paira": h.vel = Vector3.ZERO; h.vel_local = Vector3.ZERO; h.veloz = 0.0
		"veloz": h.vel = Vector3(-10, 0, -42); h.vel_local = Vector3(-10, 0, -42); h.veloz = 1.0; h.rasante = 1.0
		"investe": h.vel = Vector3(0, 0, -50); h.vel_local = h.vel; h.investida = 0.8; h.veloz = 1.0
		"tiro": h.atirando = true
		"apagado": h.aceso = false; h.brilho = 0.0; h.lume = 0.2; h.vel = Vector3(0, 0, -5); h.vel_local = h.vel; h.veloz = 0.0
		"nova": h.nova = 0.8; h.vel = Vector3.ZERO; h.vel_local = Vector3.ZERO
		"ferido": h.vida = 0.15; h.brilho = 0.6
		"muda", "queima", "deitado": h.vel = Vector3.ZERO; h.vel_local = Vector3.ZERO; h.veloz = 0.0; h[{"muda": "muda", "queima": "queima", "deitado": "deitado"}[p]] = v; if p == "deitado": h.brilho = 0.12
	var m := HeroiModelo.new(); add_child(m); m.montar(); if extra != "": m.forma(_forma(extra))
	return [m, h]
func _pisco(peca: String, pose: String) -> Array:
	var m := VagalumeModelo.new(); add_child(m); m.montar(); m.velho(peca == "velho"); var q := pose.split("=")
	return [m, {"pos": Vector3.ZERO, "vel": Vector3(0, 0, -3) if pose == "voa" else Vector3.ZERO, "dir": Vector3.FORWARD, "brilho": 1.0, "humor": q[0], "t": 3.0, "ev": q[1] if q.size() > 1 else ""}]
func _povo(peca: String, pose: String, pos: Vector3) -> Array: # pose: anda (ou anda=velocidade), olha, voa, acende=segundos, caido
	var m := BesouroPovo.criar(peca); add_child(m); m.position = pos; m.com_luz = true; var h := pose.get_slice("=", 0); var v := float(pose.get_slice("=", 1)) if "=" in pose else 0.9
	return [m, {"vel": Vector3(0, 0, -v) if h == "anda" else Vector3.ZERO, "brilho": 1.0, "caido": 1.0 if h == "caido" else 0.0, "humor": h if h != "caido" else "anda", "t": 2.0, "ate": v if h == "acende" else -1.0}]
func _cena(c: PackedStringArray) -> void:
	var peca := c[1]; var pose := c[2]; var cn := c[3]; var extra := c[4] if c.size() > 4 else ""; var N := int(a.get("--quadros", "60")); var Q := 5; var vivos: Array = []; var esc := 1.0; var foco := Vector3.ZERO; var piso := -2.2
	match peca:
		"heroi": vivos.append(_heroi(pose, extra)); if pose.begins_with("deitado"): piso = -HeroiModelo.DEITA
		"escada":
			for i in 5: var e := _heroi(pose, ["0", "0.45/0.2/0/0.3/0", "0.7/0.55/0.5/0.6/0", "1/1/1/1/0", "1"][i]); e[0].position = Vector3(-4.4 + i * 2.2, 0, 0); vivos.append(e)
			esc = 1.7
		"pisco", "velho": var pi := _pisco(peca, pose); vivos.append(pi); esc = 0.55; piso = -VagalumeModelo.PES if pose != "voa" and pose != "da_luz" and pose != "olha" or peca == "velho" else -1.4
		"trio": vivos.append(_heroi("paira", extra)); var pi := _pisco("pisco", pose); pi[0].position = Vector3(1.35, 0.25, -0.35); vivos.append(pi); foco = Vector3(0.5, 0, 0); esc = 1.15
		"estatua": # pose = acende/floresce, por exemplo 1/1
			var s := Estatua.new(); add_child(s); s.montar(); s.acende(float(pose.get_slice("/", 0))); s.floresce(float(pose.get_slice("/", 1))); s.position.y = -2.2; vivos.append([s, {"t": 0.0}])
		"pai", "mae", "irma", "irmao", "filhote": vivos.append(_povo(peca, pose, Vector3.ZERO)); esc = 0.95 * float(BesouroPovo.TAM[peca]); foco = Vector3(0, 0.32, 0) * esc + (Vector3(0, 0.5, 0) if pose == "voa" else Vector3.ZERO); piso = 0.0
		"familia": # o herói, os cinco da colônia e o Pisco, para comparar tamanho e acabamento
			piso = 0.0; foco = Vector3(0, 0.75, 0); esc = 2.0; var i := 0
			for q: Array in [["pai", Vector3(-2.3, 0, 0.5)], ["mae", Vector3(-0.75, 0, 0.7)], ["irmao", Vector3(2.0, 0, 0.6)], ["irma", Vector3(0.75, 0, 0.0)], ["filhote", Vector3(-0.35, 0, -1.0)]]: var b := _povo(q[0], pose if q[0] == "filhote" else "anda=0", q[1]); b[0].rotation.y = [0.35, 0.15, -0.35, -0.15, 0.1][i]; i += 1; vivos.append(b)
			var hh := _heroi("paira", extra if extra != "" else "0"); hh[0].position = Vector3(0.9, 1.75, 1.5); vivos.append(hh); var pi := _pisco("pisco", "olha"); pi[0].position = Vector3(-1.1, 1.75, -0.2); vivos.append(pi)
		"ovo": var o := BesouroPovo.ovo(); add_child(o); vivos.append([o, {"t": 0.0, "k": float(pose), "ovo": true}]); piso = 0.0; foco = Vector3(0, 0.6, 0); esc = 0.9; if float(pose) > 0.7: var fi := _povo("filhote", "olha", Vector3(0, 0.32, 0)); vivos.append(fi)
	chao.position.y = piso
	var K: Array = CAMS[cn]; cam.fov = K[2]; cam.look_at_from_position(foco + K[0] * esc, foco + K[1] * esc); var mu := "muda" in pose
	RenderingServer.render_loop_enabled = false
	for i in N + Q:
		if i == N: RenderingServer.render_loop_enabled = true
		for v: Array in vivos:
			v[1].t += 1 / 60.0
			if mu and v[0] is HeroiModelo and float(pose.get_slice("=", 1)) > 0.5: v[1].muda = 0.45 if i < N - int((float(pose.get_slice("=", 1)) - 0.5) * 180.0) else float(pose.get_slice("=", 1))
			if v[0] is HeroiModelo and pose == "tiro" and i == N - 2: v[0].evento("tiro")
			if v[1].get("ev", "") != "" and i == N - 14: v[0].evento(v[1].ev)
			if v[1].has("ovo"): v[0].mostrar(v[1].k, 1.0, 1 / 60.0); continue
			if v[1].get("ate", -1.0) > 0.0: v[1].humor = "acende" if (N + Q - i) / 60.0 <= v[1].ate else "anda"
			if v[0].has_method("mostrar"): v[0].mostrar(v[1], 1 / 60.0)
		clima.mostrar({"h": {"pos": foco, "vel": Vector3.ZERO, "brilho": 1.0, "t": i / 60.0}, "cam": cam.global_transform, "t": i / 60.0, "ameaca": 0.0, "prog": 0.2}, 1 / 60.0)
		await get_tree().process_frame
	await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_jpg("%s/%s.jpg" % [a.get("--saida", "/tmp"), c[0]], 0.93); print("foto ", c[0])
	for v: Array in vivos: v[0].queue_free()
	await get_tree().process_frame
