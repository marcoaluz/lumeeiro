class_name Chegada
extends Node
## A chegada a uma terra nova: a paisagem, a flor apagada, a sombra do chefe e o voo do herói até o começo do jogo. Dois toques pulam.
var J: Node; var T := {}; var _i := 0; var _t := 0.0; var _tt := 0.0; var _seg := 0; var _pula := 0.0; var _fim := false; var _tela: CanvasLayer; var _veu: ColorRect; var _barras: Array[ColorRect] = []; var _p0 := Vector3.ZERO; var _f0 := Vector3.FORWARD; var _vista := {}
const PLANOS := [["terra", 5.4], ["flor", 6.4], ["chefe", 6.2], ["heroi", 3.2]]
func comeca(principal: Node) -> void:
	J = principal; T = J.n.T; J.ui.limpar(); J.ui.cinema = true; J._musica("chegada"); _p0 = J.n.h.pos; _f0 = J.cam.frente(); _tela = CanvasLayer.new(); _tela.layer = 4; add_child(_tela)
	_veu = ColorRect.new(); _veu.color = Color(0.01, 0.015, 0.014, 0); _veu.set_anchors_preset(Control.PRESET_FULL_RECT); _tela.add_child(_veu); for k in 2: var b := ColorRect.new(); b.color = Color.BLACK; _tela.add_child(b); _barras.append(b)
var _contra: OmniLight3D # recorta as pernas da Tecelã contra o escuro
func desmonta() -> void:
	if _contra != null: _contra.queue_free(); _contra = null
	_tela.queue_free(); J.ui.legenda("", 0.0)
func toque() -> void:
	if _tt < 0.5: return
	if _pula <= 0.0: _pula = 3.0; J.ui.dica("Aperte de novo para pular", 2.6); return
	_fim = true; if J._voz != null: J._voz.stop()
func quadro(dt: float) -> bool:
	if _fim: return true
	_t += dt; _tt += dt; _pula = maxf(0.0, _pula - dt); var d: float = PLANOS[_i][1]; var k := clampf(_t / d, 0, 1); var n: Fase = J.n; n.h.t += dt
	for s: Dictionary in n.sementes: s.t += dt
	J.heroi.visible = PLANOS[_i][0] == "heroi"; J._ant = n.h.pos; J._mostra(0.0, dt); call("_p_" + String(PLANOS[_i][0]), k, k * k * (3.0 - 2.0 * k), dt); J.clima.mostrar({"h": J._estado(), "cam": J.cam.global_transform, "t": n.h.t, "ameaca": 0.0, "prog": 0.0}, 0.0)
	while _seg < T.chegada.size() and _tt >= float(T.chegada[_seg][0]): J._conta(T.chegada[_seg][1], 4.6); _seg += 1
	_veu.color.a = maxf(1.0 - smoothstep(0.0, 0.5, _t), smoothstep(d - 0.45, d, _t) if _i < 3 else 0.0); var tam := get_viewport().get_visible_rect().size; var b := smoothstep(0.0, 1.0, _tt) * (1.0 - (smoothstep(d - 1.2, d, _t) if _i == 3 else 0.0)); var alt := tam.y * 0.105 * b; _barras[0].position = Vector2.ZERO; _barras[0].size = Vector2(tam.x, alt); _barras[1].size = Vector2(tam.x, alt + 2); _barras[1].position = Vector2(0, tam.y - alt)
	if _t >= d and not (_i == 3 and J._voz != null and J._voz.playing):
		_i += 1; _t = 0.0; if _i >= PLANOS.size(): _i = 3; _fim = true
	return _fim
## teto da gruta e obstáculos nunca ficam entre a câmera e o assunto por muito tempo: a câmera só não entra em nada
func _cam(o: Vector3, alvo: Vector3, campo: float) -> void: o = Mapa.colide(o, 0.8)[0]; J.cam.corta_cinema(o, alvo, campo)
func _chao(v: Vector2, alt: float) -> Vector3: return Vector3(v.x, Mapa.altura(v.x, v.y) + alt, v.y)
func _p_terra(_k: float, s: float, _dt: float) -> void:
	if _vista.is_empty(): _vista = _melhor_vista()
	var o: Vector3 = (_vista.de as Vector3).lerp(_vista.ate, s); _cam(o, o + (_vista.dir as Vector3).rotated(Vector3.UP, lerpf(-0.07, 0.07, s)) * 40.0, 60.0)
## procura, em volta do começo e da arena, um passeio de 26 unidades com nada na frente da câmera e bastante coisa ao fundo
func _melhor_vista() -> Dictionary:
	var melhor := {}; var nota := -1e9; var g := RandomNumberGenerator.new(); g.seed = 4; var gruta := Mapa.mundo == Mapa.GRUTA
	for i in 90:
		var c := Mapa.INICIO.lerp(Mapa.ARENA, g.randf_range(0.0, 0.75)) + Vector2.from_angle(g.randf() * TAU) * g.randf_range(0.0, 46.0); if c.length() > Mapa.RAIO - 22.0: continue
		var a := (Mapa.ARENA - c).angle() + g.randf_range(-0.9, 0.9); var d := Vector3(cos(a), g.randf_range(-0.14, -0.02), sin(a)).normalized(); var alt := g.randf_range(5.0, 15.0) if gruta or Mapa.mundo == Mapa.BREJO else g.randf_range(9.0, 24.0); var de := _chao(c, alt); var ate := de + Vector3(d.x, -0.05, d.z).normalized() * 26.0; var n := 0.0
		for k in 5:
			var p := de.lerp(ate, k / 4.0); if p.y < Mapa.altura(p.x, p.z) + 2.5 or (Mapa.colide(p, 3.5)[1] as Vector3).length() > 0.01: n -= 100.0; break
			for r in 7: # sete raios em leque: quanto mais longe enxergam, melhor
				var v := d.rotated(Vector3.UP, (r - 3) * 0.16); var l := 4.0
				while l < 64.0 and (Mapa.colide(p + v * l, 0.8)[1] as Vector3).length() < 0.01: l += 4.0
				n += minf(l, 52.0) * (1.4 if absi(r - 3) < 2 else 1.0)
		if n > nota: nota = n; melhor = {"de": de, "ate": ate, "dir": d}
	return melhor
func _p_flor(k: float, s: float, _dt: float) -> void:
	var f := Mapa.FLORES[0]; var a := (Mapa.INICIO - f).angle() + lerpf(-0.45, 0.35, k); var r := lerpf(23.0, 15.0, s); _cam(_chao(f, 0.0) + Vector3(cos(a) * r, lerpf(3.2, 7.5, s), sin(a) * r), _chao(f, lerpf(7.0, 8.0, s)), 52.0)
func _p_chefe(k: float, s: float, dt: float) -> void:
	var tipo: String = Fase.DONO[Mapa.mundo]; var mo: ChefeModelo = J._chefes[tipo]; var o := _chao(Mapa.ARENA, 0.0); var c := {"tipo": tipo, "acao": "", "k": k, "t": _t, "dur": 6.2, "pos": o, "dir": Vector3.FORWARD, "olhar": Vector3.FORWARD, "vida": 1.0, "vida_max": 1.0, "fase": 1, "vel": Vector3.ZERO, "alvo": J.cam.global_position, "abertura": false, "pts": [], "cima": Vector3.UP, "ponta": o, "solta": [], "cauda": true, "ancora": o, "luz": 0.6, "roubo": 0.3}
	var ini := (Mapa.INICIO - Mapa.ARENA).normalized(); var lado := ini.orthogonal(); var I := Vector3(ini.x, 0, ini.y); var L := Vector3(lado.x, 0, lado.y)
	match tipo:
		"sapo": c.pos = o + L * lerpf(13.0, -7.0, s); c.dir = (-L * 0.7 + I * 0.7).normalized(); c.acao = "nada"; c.vel = -L * 4.0; _cam(o + I * 23.0 + L * 2.0 + Vector3.UP * lerpf(1.5, 2.6, k), c.pos + Vector3.UP * 1.8, 40.0)
		"teiu": # atravessa a clareira devagar, dono do lugar
			c.pos = o + L * lerpf(20.0, -9.0, k) + I * sin(k * 5.0) * 1.5; c.pos.y = Mapa.altura(c.pos.x, c.pos.z); c.dir = -L; c.acao = "corre"; c["modo"] = 0; c.vel = -L * 4.7; c["brasa"] = 0.0
			for i in 16: var q := c.pos as Vector3 + L * (i * Fase.ELO) + I * sin(k * 9.0 - i * 0.55) * 0.9; q.y = Mapa.altura(q.x, q.z) + Fase.ALTO_TEIU[i]; c.pts.append(q)
		"aranha":
			var y := Mapa.teto(o.x, o.z); c.pos = Vector3(o.x, lerpf(y - 9.0, y - 34.0, s), o.z); c.dir = (-I + L * 0.5).normalized(); c.acao = "fio"; c.ancora = Vector3(o.x, y, o.z); c.luz = lerpf(0.25, 1.0, s); _cam(o + I * 15.0 + L * 4.0 + Vector3.UP * lerpf(5.0, 8.0, k), c.pos + Vector3.DOWN * 0.6, 58.0)
			if _contra == null: _contra = OmniLight3D.new(); _contra.light_color = Color(0.55, 0.68, 1.0); _contra.omni_range = 34.0; _contra.omni_attenuation = 0.8; _contra.light_specular = 1.6; _contra.light_volumetric_fog_energy = 0.0; J.add_child(_contra)
			_contra.global_position = (c.pos as Vector3) + I * 9.0 + L * 13.0 + Vector3.UP * 7.0; _contra.light_energy = 7.0
		"breu": # só os olhos, e um fio de luz que passa pelas costas dele
			c.pos = o + L * lerpf(9.0, -3.0, s); c.pos.y = Mapa.altura(c.pos.x, c.pos.z); c.dir = (I * 0.8 - L * 0.6).normalized(); c.acao = "espera"; c.luz = 0.06 + 0.7 * exp(-pow((_t - 3.6) / 0.7, 2.0)); c["foco"] = o + I * 14.0 + L * lerpf(-14.0, 14.0, k) + Vector3.UP * 9.0; c["garra"] = 1; _cam(o + I * 27.0 + L * -4.0 + Vector3.UP * lerpf(2.4, 4.0, k), c.pos + Vector3.UP * 6.5, 50.0)
		"mariposa": var az: Vector3 = J.clima.lua_dir() if J.clima.has_method("lua_dir") else Vector3(0.3, 0.3, -1).normalized(); var plano := Vector3(az.x, 0, az.z).normalized(); var tr := plano.cross(Vector3.UP); c.pos = o + plano * 66.0 + tr * lerpf(-34.0, 12.0, k) + Vector3.UP * lerpf(12.0, 24.0, k); c.dir = (tr * 0.8 - plano * 0.6).normalized(); c.acao = "paira"; c.vel = tr * 7.4; _cam(o + plano * 17.0 + Vector3.UP * 5.0, c.pos.lerp(o + plano * 17.0 + az * 60.0 + Vector3.UP * 5.0, 0.4), 52.0)
	if tipo == "teiu": _cam(o + I * 19.0 + Vector3.UP * lerpf(3.4, 2.4, k), c.pos + L * 4.0 + Vector3.UP * 3.0, 52.0)
	mo.visible = true; J._terras.posa(mo, c, c.pos); c.alvo = J.cam.global_position; mo.mostrar(c, dt)
## de que lado a câmera contorna o herói sem raspar em nada (o arco mais aberto que couber)
var _giro := 0.0
func _melhor_giro() -> float:
	var melhor := 0.3; var nota := -1e9
	for g: float in [1.9, -1.9, 1.4, -1.4, 0.9, -0.9, 0.5, -0.5, 0.2]:
		var n := absf(g) * 1.2
		for i in 13:
			var k := i / 12.0; var s := smoothstep(0.0, 1.0, k); var p := (_p0 - _f0 * 9.0 + Vector3.UP * 5.0).lerp(_p0, s); var d := -_f0.rotated(Vector3.UP, lerpf(g, 0.0, smoothstep(0.0, 0.92, k)))
			for l: float in [2.0, 3.5, 5.2]: var q := p + d * l + Vector3.UP * lerpf(0.5, 1.25, s); if (Mapa.colide(q, 1.5)[1] as Vector3).length() > 0.01 or q.y < Mapa.altura(q.x, q.z) + 0.8: n -= 1.0
		if n > nota: nota = n; melhor = g
	return melhor
func _p_heroi(k: float, s: float, dt: float) -> void:
	if _contra != null: _contra.visible = false
	var n: Fase = J.n; var de := _p0 - _f0 * 9.0 + Vector3.UP * 5.0; n.h.pos = de.lerp(_p0, s); n.h.vel = _f0 * lerpf(9.0, 2.0, k); n.h.mira = _f0; var p: Vector3 = n.h.pos; var lado := _f0.cross(Vector3.UP); if _giro == 0.0: _giro = _melhor_giro()
	var a := lerpf(_giro, 0.0, smoothstep(0.0, 0.92, k)); var o := p - _f0.rotated(Vector3.UP, a) * lerpf(3.4, 5.4, s) + Vector3.UP * lerpf(0.5, 1.25, s) + lado * 0.0
	J.cam.fov = lerpf(46.0, 64.0, s); _cam(o, p + _f0 * lerpf(0.0, 12.0, s) + Vector3.UP * lerpf(0.0, 1.25, s), lerpf(46.0, 64.0, s)); if k >= 1.0: n.h.vel = Vector3.ZERO; J.cam.aponta(_f0); J.cam.corta(p); dt = dt
