class_name Cena
extends Node3D
## Base das cenas narradas (abertura, resgate, rapto, troca de casca, epílogo): planos com tempo, legenda, voz, véu e barras de cinema.
## Quem chama: Principal. `comeca(p)` uma vez, `quadro(dt)` por quadro até devolver true, `desmonta()` no fim. Dois toques pulam.
## A filha preenche `planos` [[nome, segundos]...] e `textos` (uma lista [[segundo, frase]...] por plano) e escreve um método `_p_<nome>(s, k, dt)` por plano.
var p: Node; var planos: Array = []; var textos: Array = []; var pula_ok := true
var _i := -1; var _t := 0.0; var _tt := 0.0; var _seg := 0; var _pula := 0.0; var _fim := false; var _feito := {}; var _espera_voz := 0.0
var _tela: CanvasLayer; var _veu: ColorRect; var _barras: Array[ColorRect] = []; var _texto: Label; var _dica: Label; var _fala := {}; var _cor_veu := Color.BLACK; var _sem_corte := false; var _antes: TextureRect; var _funde := 0.0; var fusao := 0.9; var _mao := 1.0; var _treme_v := 0.0
var _ab: Array = []; var _prog := 1.0; var _am := 0.0; var _expo := 1.0; var _seiva := -1.0; var _atores: Array[Node] = []
## o herói em cena: `mais` entra direto no estado do modelo (muda, queima, deitado...)
var _h := {"pos": Vector3.ZERO, "dir": Vector3.FORWARD, "vel": Vector3.ZERO, "ver": false, "aceso": true, "brilho": 1.0, "mais": {}}
func comeca(principal: Node) -> void:
	p = principal; _monta_tela(); p.ui.limpar(); p.ui.cinema = true; for t: String in p._chefes: p._chefes[t].visible = false
	p.fx.projeteis([], 0.016); p.fx.fagulhas([], 0.016); p.fx.marcas([], 0.016); if p._halos != null: p._halos.visible_instance_count = 0
	_ab.resize(Mapa.FLORES.size()); _ab.fill(1.0); _prepara(); _cabe_a_voz(); _proximo()
## com narração gravada, cada frase espera a anterior e o plano se estica até a última acabar: a câmera vai mais devagar em vez de parar no fim
func _cabe_a_voz() -> void:
	planos = planos.duplicate(true); textos = textos.duplicate(true)
	for i in mini(planos.size(), textos.size()):
		var livre := 0.0
		for f: Array in textos[i]:
			var c: String = p.voz_de(String(f[1]).replace("\n", " ")); if c == "": continue
			f[0] = maxf(float(f[0]), livre); livre = float(f[0]) + (load(c) as AudioStream).get_length() + 0.3
		if livre > 0.0: planos[i][1] = maxf(float(planos[i][1]), livre + 0.6)
func _prepara() -> void: pass
func quadro(dt: float) -> bool:
	if _fim: return true
	_t += dt; _tt += dt; _pula = maxf(0.0, _pula - dt); var d: float = planos[_i][1]; var k := clampf(_t / d, 0, 1); _sem_corte = false; call("_p_" + String(planos[_i][0]), _t, k, dt)
	if _fim: return true
	if not p._pronto: return false # trocando de terra, atrás do véu
	_aplica(dt); var ult := _i == planos.size() - 1; var tam := get_viewport().get_visible_rect().size
	if not _sem_corte: _veu.color = Color(_cor_veu, maxf(1.0 - smoothstep(0.0, 0.8, _t) if _i == 0 else 0.0, smoothstep(d - 0.45, d, _t) if ult and _fecha() else 0.0))
	_funde = move_toward(_funde, 0.0, dt / fusao); _antes.modulate.a = _funde * _funde * (3.0 - 2.0 * _funde); if _funde <= 0.0 and _antes.texture != null: _antes.texture = null
	var b := smoothstep(0.0, 1.2, _tt) * (1.0 - (smoothstep(d - 1.4, d, _t) if ult and not _fecha() else 0.0)); for i in 2: _barras[i].size = Vector2(tam.x, tam.y * 0.105 * b); _barras[i].position = Vector2(0, 0.0 if i == 0 else tam.y - _barras[i].size.y)
	_legenda(dt); _dica.modulate.a = move_toward(_dica.modulate.a, 1.0 if _pula > 0 else 0.0, dt * 4.0)
	if _t >= d and not _falando() and _seg >= (textos[_i] as Array).size(): _proximo()
	return _fim
## true quando a cena termina com a tela fechada (o que vem depois já começa coberto)
func _fecha() -> bool: return true
func _falando() -> bool: return p._voz != null and p._voz.playing and not p._args.has("passo") # no ensaio acelerado a voz corre em tempo real e o plano não
func _proximo() -> void:
	for t: String in p._chefes: p._chefes[t].visible = false
	if _i >= 0: _guarda_imagem()
	_expo = 1.0; _i += 1
	while p._args.has("plano") and _i < planos.size() and not str(_i) in String(p._args.plano).split(","): _i += 1  # teste: só alguns planos
	_t = 0.0; _seg = 0; _fala = {}; _texto.text = ""; _texto.modulate.a = 0.0; _feito.clear(); if _i >= planos.size(): _i = planos.size() - 1; _fim = true
## um plano se desfaz no outro: a última imagem fica por cima e some devagar (nada de tela preta entre eles)
func _guarda_imagem() -> void:
	if fusao <= 0.0 or DisplayServer.get_name() == "headless" or _veu.color.a > 0.5: return
	var im := get_viewport().get_texture().get_image(); if im == null or im.is_empty(): return
	_antes.texture = ImageTexture.create_from_image(im); _funde = 1.0; _antes.modulate.a = 1.0
func toque() -> void: # o primeiro avisa, o segundo pula
	if _tt < 0.4 or not pula_ok: return
	if _pula <= 0.0: _pula = 3.0; return
	_fim = true; if p._voz != null: p._voz.stop()
func desmonta() -> void:
	_tela.queue_free(); for a in _atores: if is_instance_valid(a): a.queue_free()
	_atores.clear(); if p.clima != null: p.clima.foco(-1.0); p.clima.brilho_tela = clampf(float(Dados.opcoes.brilho), 0.5, 2.0)
	p.ui.cinema = false
func _uma(q: String) -> bool:
	if _feito.has(q): return false
	_feito[q] = true; return true

# ---------------------------------------------------------------- ferramentas dos planos
func _chao(v: Vector2, alt: float) -> Vector3: return Vector3(v.x, Mapa.altura(v.x, v.y) + alt, v.y)
func _cam(o: Vector3, alvo: Vector3, campo: float, giro := 0.0) -> void:
	o = Mapa.colide(o, 0.6)[0]; p.cam.fov = campo
	if _treme_v > 0.001: var q := _treme_v * _treme_v; o += Vector3(sin(_tt * 41.0), sin(_tt * 53.0 + 1.0), sin(_tt * 47.0 + 2.0)) * 0.35 * q; giro += sin(_tt * 38.0) * 0.03 * q; _treme_v = maxf(0.0, _treme_v - get_process_delta_time() * 0.9)
	var l := minf(o.distance_to(alvo), 14.0) * 0.0045 * _mao; alvo += Vector3(sin(_tt * 0.83) + 0.5 * sin(_tt * 1.91 + 1.0), sin(_tt * 0.97 + 2.0) + 0.4 * sin(_tt * 2.3), sin(_tt * 0.71 + 4.0)) * l; giro += sin(_tt * 0.61) * 0.004 * _mao # a câmera respira, como na mão de alguém
	var longe := o.distance_to(alvo); p.clima.foco(longe, 0.42 * (1.0 - smoothstep(6.0, 15.0, longe))) if longe < 15.0 else p.clima.foco(-1.0) # de perto, o fundo desfoca
	if o.distance_to(alvo) > 0.1: p.cam.look_at_from_position(o, alvo); p.cam.rotate_object_local(Vector3.BACK, giro)
func _suave(k: float) -> float: k = clampf(k, 0.0, 1.0); return k * k * (3.0 - 2.0 * k)
func _entre(a: float, b: float, s: float) -> float: return smoothstep(a, b, s)
## os modelos têm molas: passo longo vira vários curtos
func _anima(m: Node3D, c: Dictionary, dt: float) -> void:
	var v := maxi(1, ceili(dt / 0.05)); for i in v: m.mostrar(c, dt / v)
## põe um ator no lugar, virado para `dir`
func _poe(m: Node3D, pos: Vector3, dir: Vector3, up := Vector3.UP) -> void:
	if dir.length() < 0.01: dir = Vector3.FORWARD
	dir = dir.normalized(); if absf(dir.dot(up)) > 0.97: up = Vector3.BACK
	m.global_transform = Transform3D(Basis.looking_at(dir, up).scaled_local(m.scale if m.scale.length() > 0.01 else Vector3.ONE), pos)
func _ator(m: Node3D) -> Node3D: p.add_child(m); _atores.append(m); return m
## abre uma clareira na mata (só visual) para a cena
func _clareira(c: Vector2, raio: float, forca: float) -> void: for m: ShaderMaterial in p.mata.todos: m.set_shader_parameter("clareira", Vector4(c.x, c.y, raio, forca))
## um lampião da colônia, igual aos do Cerne, para pôr em outra terra. Devolve {no, mats, luz}
func _lampiao(pos: Vector3, giro: float) -> Dictionary:
	var oficina := TerraCerne.new(); var g := MeshInstance3D.new(); g.mesh = (load("res://assets/terras/cerne/plantas.res").get_meta("malhas") as Dictionary)["lampiao"]; var ml := [oficina._mat("e", "cerne_elitro", {"fase": giro}), oficina._mat("v", "cerne_vidro", {"fase": giro}), oficina._mat("p", "cerne_obra", {"lenho_c": TerraCerne._tc("lenho_cor.jpg"), "lenho_r": TerraCerne._tc("lenho_rel.webp"), "podre_c": TerraCerne._t2("podre_cor.jpg")})]; oficina.free()
	for k in 3: g.set_surface_override_material(k, ml[k])
	var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.69, 0.38); l.omni_range = 30.0; l.omni_attenuation = 1.1; l.light_energy = 0.0; l.position = Vector3(0, 8.2, 0); l.shadow_enabled = true; l.light_volumetric_fog_energy = 0.7; g.add_child(l); g.layers = 2; l.light_cull_mask = 0xFFFFD; var lb := l.duplicate() as OmniLight3D; lb.shadow_enabled = false; lb.omni_range = 14.0; lb.position = Vector3(0, 13.5, 0); lb.light_cull_mask = 2; g.add_child(lb)
	_ator(g); g.global_transform = Transform3D(Basis(Vector3.UP, giro), pos); return {"no": g, "mats": ml, "luz": l, "luz_b": lb}
func _acende_lampiao(q: Dictionary, v: float) -> void:
	v = clampf(v, 0.0, 1.0); (q.mats[0] as ShaderMaterial).set_shader_parameter("abertura", v); (q.mats[0] as ShaderMaterial).set_shader_parameter("vida", 1.0); (q.mats[1] as ShaderMaterial).set_shader_parameter("vida", 1.0); for i in [1, 2]: (q.mats[i] as ShaderMaterial).set_shader_parameter("acesa", v * (1.0 + 0.05 * sin(_tt * 7.3)))
	for m: ShaderMaterial in q.mats: m.set_shader_parameter("relogio", _tt); m.set_shader_parameter("olho", p.cam.global_position); m.set_shader_parameter("heroi", _h.pos)
	q.luz.light_energy = 6.5 * v * (1.0 + 0.045 * sin(_tt * 7.3) + 0.03 * sin(_tt * 12.7)); q.luz_b.light_energy = 1.0 * v
## estado do Breu para as cenas
func _breu(acao: String, k: float, pos: Vector3, dir: Vector3, luz: float, foco: Vector3, mais := {}) -> Dictionary:
	var c := {"tipo": "breu", "acao": acao, "k": clampf(k, 0, 1), "t": _t, "dur": 3.0, "pos": pos, "dir": dir.normalized(), "olhar": dir.normalized(), "vida": 1.0, "vida_max": 1.0, "fase": 1, "vel": Vector3.ZERO, "alvo": foco, "abertura": false, "pts": [], "cima": Vector3.UP, "ponta": pos + dir.normalized() * 14.0, "garra": 1, "luz": clampf(luz, 0, 1), "foco": foco, "dano_t": 0.0, "passo": ""}
	c.merge(mais, true); return c
func _mostra_breu(m: ChefeModelo, c: Dictionary, dt: float) -> void:
	m.visible = true; _poe(m, c.pos, c.dir); _anima(m, c, dt); if m.get_meta("acao", "") != c.acao: m.set_meta("acao", c.acao); m.evento(c.acao)
func _mostra_pisco(v: Node3D, pos: Vector3, dir: Vector3, vel: Vector3, brilho: float, humor: String, dt: float) -> void:
	v.visible = true; _poe(v, pos, dir); _anima(v, {"pos": pos, "vel": vel, "dir": dir, "brilho": brilho, "humor": humor, "t": _tt}, dt)
func _estado_heroi(pos: Vector3) -> Dictionary:
	var ver: bool = _h.ver; var est := {"pos": pos if ver else Vector3(0, -60, 0), "vel": _h.vel, "vel_local": (p.heroi.global_basis as Basis).inverse() * (_h.vel as Vector3), "mira": _h.dir, "lume": 0.7, "vida": 1.0, "aceso": _h.aceso, "brilho": _h.brilho if ver else 0.0, "investida": 0.0, "atirando": false, "nova": 0.0, "rasante": 0.0, "veloz": smoothstep(13.0, 40.0, (_h.vel as Vector3).length()), "morto": 0.0, "t": _tt, "prog": _prog, "carga": 0.0, "muda": 0.0, "queima": 0.0, "deitado": 0.0}
	est.merge(_h.mais, true); return est
## leva a cena para a tela: herói, terra, luz e som
func _aplica(dt: float) -> void:
	var m := minf(dt, 0.05); var pos: Vector3 = (_h.pos as Vector3) + Vector3.UP * sin(_tt * 1.7) * 0.10 * (1.0 - float(_h.mais.get("deitado", 0.0))); p.heroi.visible = _h.ver; _poe(p.heroi, pos, _h.dir); if p.n != null: p.n.h.pos = _h.pos; p._ant = _h.pos
	var est := _estado_heroi(pos); _anima(p.heroi, est, dt); var j := {"h": est, "cam": p.cam.global_transform, "t": _tt, "ameaca": _am, "prog": _prog if _seiva < 0.0 else _seiva}
	for i in _ab.size(): p.mata.flor(i, _ab[i], 1.0 if _ab[i] > 0.98 or _ab[i] <= 0.0 else 0.35 + 0.65 * float(_ab[i]))
	p.clima.brilho_tela = clampf(float(Dados.opcoes.brilho), 0.5, 2.0) * _expo; p.mata.mostrar(j, m); p.clima.progresso(_prog); p.clima.flores(_ab); p.clima.ameaca(_am); _aplica_mais(dt); p.clima.mostrar(j, dt); Som.ouvinte(p.cam.global_transform); Som.estado(est, _am, dt); Som.progresso(_prog)
	for x: SementeModelo in p._sem: x.visible = false
	if p._orbe != null: p._orbe.visible = false
func _aplica_mais(_dt: float) -> void: pass
## a frase seguinte espera a voz da anterior terminar: a narração nunca se atropela
func _legenda(dt: float) -> void:
	var l: Array = textos[_i]
	if _seg < l.size() and _t >= float(l[_seg][0]) and not _falando():
		_fala = {"t": 0.0, "ate": float(l[_seg + 1][0]) - 0.35 if _seg + 1 < l.size() else float(planos[_i][1]) - 0.35}; _texto.text = l[_seg][1]; p._narra(String(l[_seg][1]).replace("\n", " ")); _seg += 1
	if _fala.is_empty(): return
	_fala.t += dt; var some := smoothstep(float(_fala.ate) - 0.5, float(_fala.ate), _t) if not _falando() else 0.0; _texto.modulate.a = smoothstep(0.0, 0.9, _fala.t) * (1.0 - some)
func _monta_tela() -> void:
	_tela = CanvasLayer.new(); _tela.layer = 30; p.add_child(_tela); _antes = TextureRect.new(); _antes.set_anchors_preset(Control.PRESET_FULL_RECT); _antes.stretch_mode = TextureRect.STRETCH_SCALE; _antes.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; _antes.mouse_filter = Control.MOUSE_FILTER_IGNORE; _antes.modulate.a = 0.0; _tela.add_child(_antes); _veu = ColorRect.new(); _veu.color = Color(_cor_veu, 1); _veu.set_anchors_preset(Control.PRESET_FULL_RECT); _veu.mouse_filter = Control.MOUSE_FILTER_IGNORE; _tela.add_child(_veu)
	for i in 2: var b := ColorRect.new(); b.color = Color.BLACK; b.mouse_filter = Control.MOUSE_FILTER_IGNORE; _tela.add_child(b); _barras.append(b)
	_texto = _rotulo("Titulo", 44, Color(0.98, 0.92, 0.80)); _texto.visible = not p._args.has("limpo"); _texto.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _texto.offset_top = -290; _texto.offset_bottom = -140; _texto.offset_left = 200; _texto.offset_right = -200; _texto.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
	_dica = _rotulo("Texto", 24, Color(0.90, 0.86, 0.76)); _dica.text = "Aperte de novo para pular"; _dica.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); _dica.offset_top = -72; _dica.offset_bottom = -28; _dica.modulate.a = 0
func _rotulo(fonte: String, tam: int, cor: Color) -> Label:
	var l := Label.new(); l.add_theme_font_override("font", load("res://assets/fontes/%s.ttf" % fonte)); l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_color", cor); l.add_theme_color_override("font_shadow_color", Color(0, 0.01, 0.01, 0.55)); l.add_theme_constant_override("shadow_outline_size", 16); l.add_theme_constant_override("shadow_offset_y", 2); l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART; l.mouse_filter = Control.MOUSE_FILTER_IGNORE; _tela.add_child(l); return l

# ---------------------------------------------------------------- vaga-lumes em enxame (só na mata: abertura e epílogo)
var _vm: ShaderMaterial; var _mm: MultiMeshInstance3D; var _viva := PackedFloat32Array([1, 1, 1, 1, 1, 1])
func _monta_luzes(centro := Vector2(-4, 140)) -> void:
	var rg := RandomNumberGenerator.new(); rg.seed = 12; var n := 900; var q := QuadMesh.new(); q.size = Vector2.ONE; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = n
	for i in n:
		var g := i % 6; var v: Vector2; var alt := rg.randf_range(1.5, 15.0)
		if g < 5: v = Mapa.FLORES[g] + Vector2.from_angle(rg.randf() * TAU) * (6.0 + 30.0 * rg.randf())
		elif i % 12 == 5: v = centro + Vector2.from_angle(rg.randf() * TAU) * sqrt(rg.randf()) * 62.0
		else: v = Vector2.from_angle(rg.randf() * TAU) * sqrt(rg.randf()) * 225.0; alt = rg.randf_range(1.5, 24.0)
		mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Mapa.colide(_chao(v, alt), 0.8)[0])); mm.set_instance_custom_data(i, Color(rg.randf() * 0.98, (g + 0.5) / 6.0, rg.randf(), rg.randf()))
	_vm = ShaderMaterial.new(); _vm.shader = preload("res://shaders/vagalumes.gdshader"); _mm = MultiMeshInstance3D.new(); _mm.multimesh = mm; _mm.material_override = _vm; _mm.custom_aabb = AABB(Vector3(-300, -30, -300), Vector3(600, 120, 600)); _mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _ator(_mm)
func _luzes() -> void: if _vm != null: _vm.set_shader_parameter("viva", _viva); _vm.set_shader_parameter("relogio", _tt)
