extends Node3D
## Palco das terras do Campo, da Gruta e do Cerne, do ponto de vista do jogo (câmera 5 atrás do herói). Args depois de "--":
## --terra=campo|gruta|cerne --cams=a,b,c (ou tudo) --saida=/pasta --nome=prefixo --prog=0..1 --ameaca=0..1 --sol=0..1 --qualidade=0..2 --quadros=5 --passar=40 --fov=0 --semheroi --remonta (monta, solta e monta de novo) --mede   --cams=pe12 mostra o pé do obstáculo 12   No Campo, pedra0 a pedra21 olha cada pedra
## Só no Cerne: --seiva=0..1 --apagao=0..1 --gk=0..1 (gaiola rachada) --gb=0..1 (brilho do Pisco) --acesas (os três lampiões) --livre=px,py,pz,ox,oy,oz (câmera solta). Estado por câmera: --cams=arena,arena@acesas+seiva:1,voo@apagao:1
var a := {}; var t := 0.0; var q := 1; var cam: Camera3D; var terra: Node3D; var clima: Clima; var nome_t := "campo"
func _alt(v: Vector2, h: float) -> Vector3: return Vector3(v.x, Mapa.altura(v.x, v.y) + h, v.y)
func _acha(f: Callable, n := 0) -> Dictionary:
	for o: Dictionary in Mapa.obstaculos():
		if f.call(o):
			if n == 0: return o
			n -= 1
	return {}
func _monta() -> void:
	clima = ClimaCampo.new() if nome_t == "campo" else (ClimaGruta.new() if nome_t == "gruta" else ClimaCerne.new()); add_child(clima); clima.montar(cam); clima.qualidade(q); var ms := Time.get_ticks_msec(); terra = TerraCampo.new() if nome_t == "campo" else (TerraGruta.new() if nome_t == "gruta" else TerraCerne.new()); add_child(terra); terra.montar(q); print("montar ", Time.get_ticks_msec() - ms, " ms, ", terra.get_child_count(), " nós")
func _ready() -> void:
	for s in OS.get_cmdline_user_args(): if s.begins_with("--"): a[s.get_slice("=", 0)] = s.get_slice("=", 1)
	nome_t = a.get("--terra", "campo"); q = int(a.get("--qualidade", "1")); Mapa.troca({"gruta": Mapa.GRUTA, "cerne": Mapa.CERNE}.get(nome_t, Mapa.CAMPO)); Mapa.obstaculos(); var prog := float(a.get("--prog", "0")); cam = Camera3D.new(); cam.fov = 66; cam.near = 0.08; cam.far = 900; add_child(cam); cam.make_current(); _monta(); GuardaTela.contar = true
	if a.has("--remonta"):
		for i in 2: await get_tree().process_frame
		var antes := Performance.get_monitor(Performance.OBJECT_COUNT); var re := Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT)
		for i in 2: terra.queue_free(); clima.queue_free(); await get_tree().process_frame; await get_tree().process_frame; _monta(); await get_tree().process_frame; await get_tree().process_frame
		print("REMONTA objetos ", antes, " -> ", Performance.get_monitor(Performance.OBJECT_COUNT), "  recursos ", re, " -> ", Performance.get_monitor(Performance.OBJECT_RESOURCE_COUNT), "  órfãos ", Performance.get_monitor(Performance.OBJECT_ORPHAN_NODE_COUNT))
	clima.progresso(prog); clima.ameaca(float(a.get("--ameaca", "0"))); clima.amanhecer(float(a.get("--sol", "0"))); for i in 3: terra.flor(i, clampf(prog * 3.0 - i, 0, 1), 1.0)
	if nome_t == "cerne":
		_estado("")
	if a.has("--tom"): clima.amb.tonemap_mode = int(a["--tom"]) as Environment.ToneMapper
	var ruins0 := 0
	for c: String in (_todas() if a.get("--cams", "") == "tudo" else String(a.get("--cams", "inicio")).split(",")):
		var rotulo := c.replace("@", "_").replace("+", "_").replace(":", ""); if nome_t == "cerne": _estado(c.get_slice("@", 1) if c.contains("@") else ""); c = c.get_slice("@", 0)
		var k := _camera(c); var hp: Vector3 = k[0]; var dir: Vector3 = (k[1] as Vector3).normalized(); var hm := HeroiModelo.new(); add_child(hm); hm.montar(); hm.visible = not a.has("--semheroi") and not k[4]; hm.look_at_from_position(hp, hp + dir); cam.fov = float(a.get("--fov", "0")) if float(a.get("--fov", "0")) > 0 else k[5]; cam.look_at_from_position(k[2], k[3]); var h := {"pos": hp, "vel": dir * 14.0, "vel_local": Vector3(0, 0, -14), "mira": dir, "lume": 0.8, "vida": 1.0, "aceso": true, "brilho": 1.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.3, "veloz": 0.4, "morto": 0.0, "t": 0.0}
		var ab := -1.0; var iflor := 0; if c.begins_with("aberta"): ab = 1.0; iflor = int(c.trim_prefix("aberta"))
		if c.begins_with("meia"): ab = 0.55; iflor = int(c.trim_prefix("meia"))
		if c.begins_with("onda"): ab = 1.0; iflor = int(c.trim_prefix("onda"))
		if ab >= 0.0: var fs := [0.0, 0.0, 0.0]; fs[iflor] = ab; clima.flores(fs); clima.progresso(maxf(prog, 0.34)); clima.ja(); terra.flor(iflor, ab, 1.0)
		var passar := int(a.get("--passar", "40")); var n := passar + int(a.get("--quadros", "5"))
		if ab == 1.0: for i in (90 if c.begins_with("onda") else 500): terra.mostrar({"h": h, "cam": cam.global_transform, "t": t, "ameaca": 0.0, "prog": prog}, 1 / 60.0)
		for i in n:
			t += 1 / 60.0; h.pos = hp; h.t = t; var j := {"h": h, "cam": cam.global_transform, "t": t, "ameaca": float(a.get("--ameaca", "0")), "prog": prog}; hm.mostrar(h, 1 / 60.0); terra.mostrar(j, 1 / 60.0); clima.mostrar(j, 1 / 60.0); clima.amb.volumetric_fog_temporal_reprojection_amount = 0.6
			if c.begins_with("gaviao"): var g := Vector2(hp.x, hp.z) + Vector2(dir.x, dir.z) * 34.0 + Vector2(-0.8, -0.35) * (n - i) * 0.4; clima.call("gaviao", g, 24.0, 1.0)
			if c.begins_with("rasga") and i == n - 14: terra.call("rompe_teia", int(k[6]))
			if i >= passar: await get_tree().process_frame
		var ms := Time.get_ticks_msec(); await RenderingServer.frame_post_draw; var R := RenderingServer; var v := get_viewport().get_viewport_rid(); var vis := R.VIEWPORT_RENDER_INFO_TYPE_VISIBLE; var som := R.VIEWPORT_RENDER_INFO_TYPE_SHADOW
		print("%-22s tri %.2f M desenhos %d objetos %d | sombra %.2f M %d | VRAM %d MB | inválidos %d %s estouros %d negativos %d | %d ms" % [rotulo, R.viewport_get_render_info(v, vis, R.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6, R.viewport_get_render_info(v, vis, R.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), R.viewport_get_render_info(v, vis, R.VIEWPORT_RENDER_INFO_OBJECTS_IN_FRAME), R.viewport_get_render_info(v, som, R.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME) / 1e6, R.viewport_get_render_info(v, som, R.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME), R.get_rendering_info(R.RENDERING_INFO_VIDEO_MEM_USED) / 1048576, GuardaTela.ruins - ruins0, GuardaTela.onde if GuardaTela.ruins > ruins0 else "", GuardaTela.estouros, GuardaTela.negativos, Time.get_ticks_msec() - ms]); ruins0 = GuardaTela.ruins
		if a.has("--saida"): DirAccess.make_dir_recursive_absolute(a["--saida"]); get_viewport().get_texture().get_image().save_jpg("%s/%s%s.jpg" % [a["--saida"], a.get("--nome", ""), rotulo], 0.93)
		hm.queue_free()
		if ab >= 0.0: terra.ja(false); for i in 3: terra.flor(i, clampf(prog * 3.0 - i, 0, 1), 1.0)
		if ab >= 0.0: clima.flores([]); clima.progresso(prog); clima.ja()
		if c.begins_with("gaviao"): clima.call("gaviao", Vector2.ZERO, 1.0, 0.0)
	get_tree().quit()
func _todas() -> Array: return ["inicio", "voo", "alto", "rasante", "costas", "papoula", "margarida", "girassol", "dente", "campanula", "cupim", "pedra", "tora", "arena", "borda", "flor0", "aberta0", "aberta1", "aberta2", "gaviao"] if nome_t == "campo" else ["inicio", "voo", "alto", "rasante", "coluna", "druza0", "druza1", "druza2", "raiz", "teia", "perto_teia", "rasga", "arena", "cupula", "borda", "flor0", "aberta0", "aberta1", "aberta2"] if nome_t == "gruta" else ["inicio", "voo", "olhos", "fibra", "vila0", "arena", "gaiola", "flor2", "aberta0", "ambar", "galeria", "dentro", "costela", "casa", "cascas", "subida", "mapa"]
## [herói, direção, câmera, olha para, esconde o herói, fov, extra]
func _atras(hp: Vector3, dir: Vector3, fov := 68.0, cima := 1.55) -> Array: dir = dir.normalized(); return [hp, dir, hp - dir * 5.1 + Vector3.UP * cima, hp + dir * 9.0 + Vector3.UP * 0.5, false, fov, 0]
## pe12: o pé do obstáculo de id 12, visto do lado em que o chão é mais baixo
func _pe(id: int) -> Array:
	for x: Dictionary in Mapa.obstaculos():
		if int(x.id) != id: continue
		var pe := Vector2(x.pts[0].x, x.pts[0].z); var rr: float = x.r[0]; var lado := Vector2.RIGHT; var fundo := 1e9
		for i in 48:
			var v := Vector2.from_angle(TAU * i / 48.0); var y := Mapa.altura(pe.x + v.x * rr * 1.1, pe.y + v.y * rr * 1.1); if y < fundo: fundo = y; lado = v
		var b := pe + lado * rr; var l := pe + lado * (rr + maxf(4.0, rr * 1.4)) + lado.orthogonal() * rr * 0.5; var o := Vector3(b.x, fundo + rr * 0.3, b.y); var p := Vector3(l.x, maxf(Mapa.altura(l.x, l.y) + 1.6, fundo + rr * 0.3), l.y); return [p, (o - p).normalized(), p, o, true, 64.0, 0]
	return []
func _camera(c: String) -> Array:
	var ini := Mapa.INICIO; var are := Mapa.ARENA; var rumo := (are - ini).normalized(); var r3 := Vector3(rumo.x, 0, rumo.y); var campo := nome_t == "campo"
	if nome_t == "cerne": var k := _camera_cerne(c); if not k.is_empty(): return k
	match c.rstrip("0123456789"):
		"inicio": return _atras(_alt(ini, 3.4), r3 + Vector3(0, 0.05, 0))
		"voo": return _atras(_alt(ini + rumo * 44.0, 11.0), r3 + Vector3(0.10, 0.03, 0))
		"alto": return _atras(_alt(ini + rumo * 30.0, 47.0 if campo else 26.0), r3 + Vector3(0, -0.30 if campo else -0.05, 0), 74.0)
		"rasante": return _atras(_alt(ini + rumo * 70.0 + rumo.orthogonal() * 8.0, 1.9), r3, 78.0, 1.1)
		"costas": return _atras(_alt(are + Vector2(30, 40), 8.0), Vector3(-0.35, 0.06, 0.94))
		"arena": return _atras(_alt(are - rumo * 40.0, 6.0), r3 + Vector3(0, 0.02, 0), 72.0)
		"cupula": return _atras(_alt(are - rumo * 30.0, 12.0), r3 + Vector3(0, 0.75, 0), 76.0)
		"borda": return _atras(_alt(-rumo.rotated(0.9) * (Mapa.RAIO - 40.0), 16.0), Vector3(-rumo.rotated(0.9).x, 0.02, -rumo.rotated(0.9).y), 70.0)
		"flor", "aberta", "meia": var i := int(c.right(1)); var f := Mapa.FLORES[i]; var d := (are - f).normalized().rotated(0.5); var hp := _alt(f + d * 19.0, 7.5); var o := _alt(f, 7.8); return [hp, (o - hp).normalized(), hp + Vector3(d.x, 0, d.y) * 5.0 + Vector3(-d.y, 0, d.x) * 1.6 + Vector3.UP * 2.0, o, false, 62.0, 0]
		"onda": var i := int(c.right(1)); var f := Mapa.FLORES[i]; var d := (are - f).normalized().rotated(-0.4); var hp := _alt(f + d * 44.0, 13.0); var o := _alt(f, 5.0); return [hp, (o - hp).normalized(), hp + Vector3(d.x, 0, d.y) * 5.0 + Vector3.UP * 2.0, o, false, 68.0, 0]
		"gaviao": return _atras(_alt(are + rumo.orthogonal() * 10.0 - rumo * 38.0, 22.0), r3 + Vector3(0, -0.45, 0), 76.0)
		"margarida", "girassol", "papoula", "campanula", "dente": var fam: int = {"margarida": 0, "girassol": 1, "dente": 2, "papoula": 3, "campanula": 4}[c.rstrip("0123456789")]; return _flor_de(fam, int("0" + c.lstrip("abcdefghijklmnopqrstuvwxyz")))
		"cupim": return _perto(_acha(func(o: Dictionary) -> bool: return o.t == Mapa.TRONCO), 24.0, 9.0)
		"coluna": return _perto(_acha(func(o: Dictionary) -> bool: return o.t == Mapa.TRONCO and o.r[1] > 4.0), 20.0, 10.0)
		"pe": return _pe(int(c.trim_prefix("pe")))
		"pedra" when c != "pedra": return _pedra(int(c.trim_prefix("pedra")))
		"pedra": return _perto(_acha(func(o: Dictionary) -> bool: return o.t == Mapa.PEDRA and o.r[0] > 5.0), 15.0, 4.5)
		"druza": var fm := int(c.right(1)); return _perto(_acha(func(o: Dictionary) -> bool: return o.t == Mapa.CRISTAL and o.familia == fm and o.r[0] > 1.6), 15.0, 5.5)
		"raiz": var o := _acha(func(x: Dictionary) -> bool: return x.t == Mapa.RAIZ, 2); var m: Vector3 = o.pts[5]; return _mira(m, 17.0, -3.0)
		"tora":
			var o := _acha(func(x: Dictionary) -> bool: return x.t == Mapa.TORA); var e: Vector3 = (o.pts[4] - o.pts[0]).normalized(); if e.dot(Vector3(0.36, 0, -0.82)) < 0: e = -e
			return _atras((o.pts[2] as Vector3) - e * 32.0 + Vector3.UP * 2.0, e)
		"teia", "perto_teia", "rasga":
			var i := 1; var w: Dictionary = MapaTerras.teias()[i]; var nn: Vector3 = w.n; if Mapa.colide(w.c + nn * 13.0, 1.2)[1].length() > 0.01: nn = -nn
			var dist := 13.0 if c == "teia" else 7.0; var hp: Vector3 = w.c + nn * dist - Vector3.UP * 1.0; var k := _atras(hp, (w.c - hp).normalized(), 64.0); k[6] = i; return k
	return _atras(_alt(ini, 3.4), r3)
func _mira(m: Vector3, dist: float, dy: float) -> Array:
	var melhor := 0.0; var bd := 0; for i in 16: var d := Vector3(cos(i * TAU / 16), 0, sin(i * TAU / 16)); var p := m + d * dist + Vector3.UP * dy; var l: float = Mapa.colide(p, 0.6)[2] + (3.0 if Mapa.ve(p, m + d * 3.0) else 0.0) + d.dot(-ClimaCampo.SOL) * 3.0; if l > melhor: melhor = l; bd = i
	var d := Vector3(cos(bd * TAU / 16), 0, sin(bd * TAU / 16)); var hp := m + d * dist + Vector3.UP * dy; hp.y = maxf(hp.y, Mapa.altura(hp.x, hp.z) + 2.0); return _atras(hp, m - hp, 66.0)
## a pedra n do Campo vista do lado do sol, no primeiro ângulo com vista livre
func _pedra(n: int) -> Array:
	var o := _acha(func(x: Dictionary) -> bool: return x.t == Mapa.PEDRA, n); var r: float = o.r[0]; var m: Vector3 = o.pts[1]; var s := Vector3(ClimaCampo.SOL.x, 0, ClimaCampo.SOL.z).normalized(); var p := m
	for g: float in [0.5, -0.5, 0.0, 0.9, -0.9, 1.3, -1.3]:
		var d := s.rotated(Vector3.UP, g); p = m + d * (r * 2.0 + 3.0) + Vector3.UP * r * 0.7
		if Mapa.ve(p, m + d * r * 1.3): break
	return [p, m - p, p, m, true, 62.0, 0]
func _perto(o: Dictionary, dist: float, alto: float) -> Array: var b: Vector3 = o.pts[0]; return _mira(Vector3(b.x, Mapa.altura(b.x, b.z) + alto, b.z), dist, 0.0)
## de baixo para cima, com o sol do outro lado da pétala
func _flor_de(fam: int, n: int) -> Array:
	var o := _acha(func(x: Dictionary) -> bool: return x.t == Mapa.TALO and x.familia == fam and x.alto > 17.0 and x.alto < 34.0, n); var c: Vector3 = o.chapeu.c; var rx: float = o.chapeu.rx; var s := Vector3(ClimaCampo.SOL.x, 0, ClimaCampo.SOL.z).normalized(); var hp := c - s * (rx * 1.7 + 3.0) - Vector3.UP * rx * 0.55; var k := _atras(hp, c - hp + s * 2.0, 62.0, 0.9); k[3] = c - Vector3.UP * rx * 0.05; return k
## O Cerne: as câmeras que só ele tem. "olhos" = altura dos olhos do herói, sem ele na frente.
func _camera_cerne(c: String) -> Array:
	var i := int(c.right(1)) if c.right(1).is_valid_int() else 0; var fl := Mapa.FLORES[mini(i, 2)]; var fo := fl.normalized()
	match c.rstrip("0123456789"):
		"voo": return _atras(_alt(Vector2(12, 86), 9.0), Vector3(-0.16, 0.05, -1.0), 72.0)
		"olhos": var p := _alt([Vector2(16, 104), Vector2(-60, 40), Vector2(40, -70)][mini(i, 2)], 1.0); var o := _alt([Vector2(-20, 40), Vector2(-120, 34), Vector2(-10, -120)][mini(i, 2)], [9.0, 14.0, 16.0][mini(i, 2)]); return [p + Vector3(0, 0, -3), o - p, p, o, true, 72.0, 0]
		"fibra": return _perto(_acha(func(o: Dictionary) -> bool: return o.t == Mapa.TRONCO and o.r[1] > 4.0, i), 19.0, 9.0)
		"vila": var p := _alt(fl + fo * 14.0 + fo.orthogonal() * 9.0, 9.0); var o := _alt(fl, 13.0) + Vector3(fo.x, 0, fo.y) * 50.0; return _atras(p, o - p, 70.0)
		"casa": var p := _alt(fl + fo * 33.0, 11.0); var o := _alt(fl, 9.0) + Vector3(fo.x, 0, fo.y) * 48.0; return _atras(p, o - p, 58.0)
		"arena": return _atras(_alt(Vector2(6, 45), 7.0), Vector3(-0.10, -0.10, -1.0), 74.0)
		"gaiola": return _atras(_alt(Vector2(10, 26), 13.0), Vector3(-0.32, 0.62, -0.85), 70.0)
		"ambar": return _perto(_acha(func(o: Dictionary) -> bool: return o.t == Mapa.PEDRA and o.r[0] > 2.6, i), 10.5, 2.6)
		"pedra": var k := _perto(_acha(func(o: Dictionary) -> bool: return o.t == Mapa.PEDRA and o.r[0] > 2.6, i), 9.0, 3.0); k[4] = true; return k
		"galeria": var o := _acha(func(x: Dictionary) -> bool: return x.t == Mapa.TORA, i); var m: Vector3 = o.pts[2]; return _mira(m, 21.0, 6.0)
		"dentro": var o := _acha(func(x: Dictionary) -> bool: return x.t == Mapa.TORA, i); var e: Vector3 = (o.pts[4] - o.pts[0]).normalized(); return _atras((o.pts[1] as Vector3), e, 74.0, 1.0)
		"costela": var o := _acha(func(x: Dictionary) -> bool: return x.t == Mapa.RAIZ, i); return _mira(o.pts[6], 19.0, -4.0)
		"cascas": var p := _alt(fl - fo * 15.0, 2.2); var o := _alt(fl, 3.5); return _atras(p, o - p, 60.0, 0.9)
		"subida": return _atras(_alt(Vector2(0, 34), 6.0), Vector3(-0.05, 1.05, -1.0), 82.0)
		"mapa": return [Vector3(0, 0, 0), Vector3.FORWARD, Vector3(0, 165, 60), Vector3(0, 0, -4), true, 88.0, 0]
		"livre": var v := String(a["--livre"]).split_floats(","); var p := Vector3(v[0], v[1], v[2]); var o := Vector3(v[3], v[4], v[5]); return [p + (o - p).normalized() * 3.0, o - p, p, o, true, 68.0, 0]
	return []
## estado da cena no Cerne: o dos argumentos, com o que vier em "acesas+seiva:1+gk:0.6" por cima
func _estado(ex: String) -> void:
	var e := {"acesas": 1.0 if a.has("--acesas") else 0.0, "seiva": float(a.get("--seiva", "0")), "apagao": float(a.get("--apagao", "0")), "gk": float(a.get("--gk", "0")), "gb": float(a.get("--gb", "0.35")), "ameaca": float(a.get("--ameaca", "0"))}
	for p: String in ex.split("+", false): e[p.get_slice(":", 0)] = float(p.get_slice(":", 1)) if p.contains(":") else 1.0
	terra.call("ja", e.acesas > 0.5); clima.progresso(e.acesas); clima.ameaca(e.ameaca); clima.call("apagao", e.apagao); terra.call("seiva", e.seiva); terra.call("gaiola", e.gk, e.gb); clima.ja()
