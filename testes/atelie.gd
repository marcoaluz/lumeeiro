extends Node3D
## Ateliê de fotos com estados falsos. Args após "--": --saida=/pasta --cams=inicio,mata,flor,tora,arvore,cogumelo,heroi,heroi_costas,mutuca,vespa,bombardeiro,bruxa,louva,lacraia,urutau_tronco,urutau_voo,combate,aberta,base_ID (o pé de um tronco)
## --so=mata|clima|criaturas (monta só o necessário) --prog=0..1 (flores acesas) --ameaca=0..1 --sol=0..1 --qualidade=2 --quadros=6 --acao=golpe --k=0.5 --nome=x --passar=60 (quadros simulados antes)
var a := {}; var t := 0.0
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	var so: String = a.get("--so", ""); var q := int(a.get("--qualidade", "2")); var prog := float(a.get("--prog", "0.2")); var cam := Camera3D.new(); cam.fov = 62; cam.far = 700; add_child(cam); cam.make_current(); var clima := Clima.new(); add_child(clima); clima.montar(cam); clima.qualidade(q); clima.progresso(prog); clima.ameaca(float(a.get("--ameaca", "0"))); clima.amanhecer(float(a.get("--sol", "0")))
	var mata := Mata.new(); add_child(mata); var ms := Time.get_ticks_msec()
	if so != "criaturas": mata.montar(q); print("mata.montar: ", Time.get_ticks_msec() - ms, " ms"); for i in 5: mata.flor(i, clampf(prog * 5.0 - i, 0, 1), 1.0)
	var fx := Efeitos.new(); add_child(fx); fx.montar()
	for c: String in String(a.get("--cams", "inicio")).split(","):
		var vivos: Array = []; var h := heroi_falso(); var o := Vector3.ZERO; var p := Vector3.ZERO; var ch := func(v: Vector2, alt: float) -> Vector3: return Vector3(v.x, Mapa.altura(v.x, v.y) + alt, v.y)
		var hp: Vector3 = ch.call(Mapa.INICIO, 3.0); var dir := Vector3(0.4, 0, -1).normalized(); cam.fov = 62
		var solta := c in ["mutuca", "vespa", "bombardeiro", "bruxa"]; var chefe := c.get_slice("_", 0) in ["louva", "lacraia", "urutau"]
		match c:
			"inicio": o = hp + dir * 8 + Vector3.UP; p = hp - dir * 5.2 + Vector3.UP * 1.9
			"mata": hp = ch.call(Vector2(40, 90), 9.0); o = ch.call(Vector2(70, 40), 14.0); p = hp + Vector3(-3, 3, 5)
			"flor", "aberta": hp = ch.call(Mapa.FLORES[0] + Vector2(-12, 14), 6.0); o = ch.call(Mapa.FLORES[0], 8.0); dir = (o - hp).normalized(); p = hp - dir * 7 + Vector3(1.5, 2.2, 0)
			"arvore": hp = ch.call(Vector2(28, 118), 10.0); o = ch.call(Vector2(0, 30), 30.0); dir = (o - hp).normalized(); p = hp - dir * 8 + Vector3.UP * 2
			"tora", "cogumelo":
				for x: Dictionary in Mapa.obstaculos():
					if c == "tora" and x.t == Mapa.TORA: dir = (x.pts[4] - x.pts[0]).normalized(); hp = x.pts[1]; p = x.pts[0] - dir * 3 + Vector3.UP; o = x.pts[3]; break
					if c == "cogumelo" and x.t == Mapa.COGUMELO and x.chapeu.rx > 7: o = x.chapeu.c - Vector3.UP * 2; hp = o + Vector3(9, -3, 7); dir = (o - hp).normalized(); p = o + Vector3(17, -1, 15); break
			"heroi": o = hp; p = hp + Vector3(1.6, 0.5, -1.9); cam.fov = 40
			"heroi_costas": o = hp + Vector3.UP * 0.2; p = hp - dir * 2.6 + Vector3(0.7, 0.9, 0); cam.fov = 45
			_:
				o = hp; p = hp + Vector3(2.2, 0.7, -2.6) * (1.3 if solta else 1.0); cam.fov = 45
		if solta or c == "combate":
			for i in (1 if solta else 7): var tp: String = c if solta else ["mutuca", "vespa", "mutuca", "bombardeiro", "bruxa", "mutuca", "vespa"][i]; var m := BichoModelo.criar(tp); add_child(m); vivos.append([m, bicho_falso(tp), hp if solta else hp + dir * (9 + i * 1.7) + Vector3(sin(i * 2.0) * 5, cos(i * 1.7) * 2.5 + 1, 0), dir if solta else -dir])
			if c == "combate": o = hp + dir * 8; p = hp - dir * 4.6 + Vector3.UP * 1.6
		if c.begins_with("base_"): # o pé de um tronco ou cogumelo, visto do lado em que o chão é mais baixo: base_165 é o obstáculo de id 165
			for x: Dictionary in Mapa.obstaculos():
				if int(x.id) != int(c.get_slice("_", 1)) or not x.t in [Mapa.TRONCO, Mapa.COGUMELO]: continue
				var pe := Vector2(x.pts[0].x, x.pts[0].z); var rr: float = x.r[0]; var lado := Vector2.RIGHT; var fundo := 1e9
				for i in 48:
					var v := Vector2.from_angle(TAU * i / 48.0); var y := Mapa.altura(pe.x + v.x * rr * 1.1, pe.y + v.y * rr * 1.1); if y < fundo: fundo = y; lado = v
				var b := pe + lado * rr; var l := b
				for f: float in [1.7, 1.2, 0.8, 0.5]: # não fotografa de dentro do tronco vizinho
					l = pe + lado * (rr + maxf(3.0, rr * f)) + lado.orthogonal() * rr * 0.5; var livre := true
					for w: Dictionary in Mapa.obstaculos(): livre = livre and (w.id == x.id or w.t != Mapa.TRONCO or l.distance_to(Vector2(w.pts[0].x, w.pts[0].z)) > float(w.r[0]) + 1.0)
					if livre: break
				o = Vector3(b.x, fundo + rr * 0.35, b.y); p = Vector3(l.x, maxf(Mapa.altura(l.x, l.y) + 1.6, fundo + rr * 0.25), l.y); hp = p + (p - o) * 3.0; cam.fov = 62
		if chefe:
			var tp := c.get_slice("_", 0); var m := ChefeModelo.criar(tp); add_child(m); var cf := chefe_falso(tp, c); var base: Vector3 = ch.call(Mapa.FLORES[1], 0.0); var d2 := Vector3(-0.5, 0, 1).normalized(); vivos.append([m, cf, base + (Vector3.UP * (18.0 if c == "urutau_voo" else 0.0)), d2]); hp = base + d2 * (30 if tp == "urutau" else 15) + Vector3.UP * 4; dir = -d2; o = base + Vector3.UP * {"louva": 4.5, "lacraia": 2.0, "urutau": 13.0}[tp]; p = hp + d2 * 5 + Vector3(2, 1.5, 0); cam.fov = 58
			if tp == "lacraia": for i in 26: var an := i * 0.24; cf.pts.append(base + Vector3(cos(an) * (4 + i * 0.28), 0, sin(an) * (4 + i * 0.28))); cf.pts[i].y = Mapa.altura(cf.pts[i].x, cf.pts[i].z) + 1.5 + maxf(0, 3 - i) * 1.3
		var hm := HeroiModelo.new(); add_child(hm); hm.montar(); hm.visible = not solta; hm.look_at_from_position(hp, hp + dir); cam.look_at_from_position(p, o)
		for i in int(a.get("--passar", "20")) + int(a.get("--quadros", "6")):
			t += 1 / 60.0; h.pos = hp; h.t = t; var j := {"h": h, "cam": cam.global_transform, "t": t, "ameaca": float(a.get("--ameaca", "0")), "prog": prog}; hm.mostrar(h, 1 / 60.0); mata.mostrar(j, 1 / 60.0); clima.mostrar(j, 1 / 60.0)
			for v: Array in vivos: (v[0] as Node3D).look_at_from_position(v[2], v[2] + v[3]); v[1].pos = v[2]; v[1].dir = v[3]; v[1].t = t; v[0].mostrar(v[1], 1 / 60.0)
			if i >= int(a.get("--passar", "20")): await get_tree().process_frame
		await RenderingServer.frame_post_draw; get_viewport().get_texture().get_image().save_png("%s/%s%s.png" % [a.get("--saida", "/tmp"), a.get("--nome", ""), c]); print("foto ", c); hm.queue_free()
		for v: Array in vivos: v[0].queue_free()
	get_tree().quit()
static func heroi_falso() -> Dictionary: return {"pos": Vector3.ZERO, "vel": Vector3(0, 0, -14), "vel_local": Vector3(0, 0, -14), "mira": Vector3(0, 0, -1), "lume": 0.8, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.3, "veloz": 0.4, "morto": 0.0, "t": 0.0}
func bicho_falso(tp: String) -> Dictionary: return {"id": 1, "tipo": tp, "vel": Vector3(0, 0, -6), "vida": 1.0, "acao": a.get("--acao", "voa"), "k": float(a.get("--k", "0")), "elite": false, "escala": 1.0, "alvo": Vector3.ZERO, "t": 0.0}
func chefe_falso(tp: String, c: String) -> Dictionary: return {"tipo": tp, "vida": 0.8, "fase": 1, "acao": a.get("--acao", {"louva": "anda", "lacraia": "corre", "urutau": "voa" if c == "urutau_voo" else "tronco"}[tp]), "k": float(a.get("--k", "0")), "alvo": Vector3.ZERO, "olhar": Vector3(0, -0.3, -1).normalized(), "abertura": false, "pts": [], "vel": Vector3.ZERO, "t": 0.0}
