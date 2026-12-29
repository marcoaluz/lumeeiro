class_name CenaMeio
extends Cena
## As cenas do meio da jornada. `qual`: "resgate" (na gruta, o Pisco), "rapto" (na copa, o Breu leva o Pisco) ou "muda" (a troca de casca depois de cada chefe).
## Textos: data/noite.json, terras.gruta.cena, terras.copa.cena e mudas[].fala.
var qual := "resgate"; var _o := Vector3.ZERO; var _pi: VagalumeModelo; var _br: ChefeModelo; var _luz: OmniLight3D; var _pp := Vector3.ZERO; var _estouro := false; var _forma_nova := {}
func _prepara() -> void:
	_o = p.n.arena(0.0) if p.n is Fase else p.n.h.pos; _h.ver = true; _h.dir = p.n.h.mira
	match qual:
		"resgate":
			planos = [["chao", 6.2], ["segue", 7.0], ["encosta", 7.6], ["nome", 5.6], ["voam", 7.4]]; textos = _parte(p.dados.terras.gruta.cena, planos); _novo_pisco(); _ab.fill(1.0); _prog = 0.55; p._musica("resgate")
			_luz = OmniLight3D.new(); _luz.light_color = Color(0.72, 1.0, 0.42); _luz.omni_range = 14.0; _luz.light_energy = 0.0; _luz.light_volumetric_fog_energy = 0.3; _ator(_luz)
		"rapto":
			planos = [["abre", 5.4], ["treme", 5.4], ["sobe", 6.4], ["pega", 7.8], ["desce", 8.4]]; textos = _parte(p.dados.terras.copa.cena, planos); _novo_pisco(); _br = ChefeModelo.criar("breu"); _ator(_br); _br.visible = false; _prog = 1.0; p._musica("resgate")
			_luz = OmniLight3D.new(); _luz.light_color = Color(0.62, 0.86, 1.0); _luz.omni_range = 60.0; _luz.light_energy = 0.0; _luz.omni_attenuation = 0.7; _ator(_luz)
		"muda":
			planos = [["muda", 8.6]]; textos = [[[0.7, p.dados.mudas[p.n.mudas - 1].fala]]]; _prog = p.n.progresso(); _am = 0.0; _h.pos = p.n.h.pos; _h.dir = Vector3(_h.dir.x, 0.0, _h.dir.z).normalized() if Vector2(_h.dir.x, _h.dir.z).length() > 0.05 else Vector3.FORWARD
			for i in _ab.size(): _ab[i] = p.n.abert[i]
func _novo_pisco() -> void: _pi = VagalumeModelo.new(); _ator(_pi); _pi.montar()
## reparte uma lista de frases em tempo corrido pelos planos
static func _parte(l: Array, pl: Array) -> Array:
	var r: Array = []; var de := 0.0
	for x: Array in pl: var ate: float = de + float(x[1]); r.append(l.filter(func(f: Array) -> bool: return float(f[0]) >= de and float(f[0]) < ate).map(func(f: Array) -> Array: return [float(f[0]) - de, f[1]])); de = ate
	return r
func _aplica_mais(_dt: float) -> void:
	if qual == "rapto" and p.mata.has_method("flor_mae"): p.mata.flor_mae(_mae); p.clima.amanhecer(_dia)
var _mae := 0.3; var _dia := 0.0

# ---------------------------------------------------------------- resgate, na gruta
func _r_luz(pos: Vector3, e: float) -> void: _luz.global_position = pos + Vector3.UP * 0.5; _luz.light_energy = e
func _p_chao(s: float, k: float, dt: float) -> void: # as luzes soltas sobem; uma ficou no chão
	_pp = _o + Vector3(0, VagalumeModelo.PES, 0); if _uma("v"): p.fx.solta("vagalumes", _o + Vector3.UP * 4.0, Vector3.UP, 3.0)
	var br := 0.16 + 0.20 * maxf(0.0, sin(s * 2.6)) * maxf(0.0, sin(s * 0.9 + 0.4)); _mostra_pisco(_pi, _pp, Vector3(0.6, 0, 1), Vector3.ZERO, br, "cansado", dt); _r_luz(_pp, br * 2.0)
	_h.pos = (_o + Vector3(-1.5, 6.5, -13.0)).lerp(_o + Vector3(-0.8, 1.1, -5.6), _suave(clampf((s - 1.4) / 4.4, 0, 1))); _h.dir = Vector3(0.12, -0.08, 1).normalized(); _h.vel = Vector3(0, -1.0, 1.6) * (1.0 - k)
	if s > 2.0 and _uma("t"): Som.tocar("pisco_triste", _pp)
	_cam(_pp + Vector3(lerpf(2.1, 1.5, k), lerpf(0.35, 0.55, k), lerpf(3.4, 2.7, _suave(k))), _pp + Vector3(-0.25, lerpf(-0.30, 0.02, k), -1.0), 42.0)
func _p_segue(s: float, k: float, dt: float) -> void: # ele vira para ir embora, e para
	_pp = _o + Vector3(0, VagalumeModelo.PES, 0); _mostra_pisco(_pi, _pp, Vector3(-0.2, 0.15, -1), Vector3.ZERO, 0.22 + 0.12 * maxf(0.0, sin(s * 3.0)), "olha", dt); _r_luz(_pp, 0.5)
	var vai := _suave(clampf((s - 0.4) / 2.6, 0, 1)); _h.pos = (_o + Vector3(-0.8, 1.1, -5.6)).lerp(_o + Vector3(-2.4, 1.6, -10.5), vai); var de := Vector3(0.12, -0.08, 1).normalized(); var fora := Vector3(-0.35, 0.1, -1).normalized(); _h.dir = de.slerp(fora, _entre(0.2, 1.6, s)).normalized(); if s > 4.8: _h.dir = fora.slerp(Vector3(0.24, -0.12, 1).normalized(), _entre(4.8, 6.4, s)).normalized()
	_h.vel = Vector3(-0.6, 0.2, -1.9) * (1.0 - vai) if s > 0.4 else Vector3.ZERO; _cam(_pp + Vector3(lerpf(1.5, 1.1, k), 0.95, lerpf(2.7, 2.3, k)), _pp.lerp(_h.pos, 0.36) + Vector3.UP * -0.55, 46.0)
func _p_encosta(s: float, k: float, dt: float) -> void: # a lanterna dele encosta na do vaga-lume, e as duas crescem
	_pp = _o + Vector3(0, VagalumeModelo.PES, 0); var u := _suave(clampf((s - 0.2) / 3.0, 0, 1)); _h.pos = (_o + Vector3(-2.2, 1.5, -6.4)).lerp(_o + Vector3(-0.25, 0.72, -1.75), u); _h.dir = Vector3(0.10, lerpf(-0.08, -0.34, _entre(2.4, 4.2, s)), 1).normalized(); _h.vel = Vector3(0.4, -0.2, 1.4) * (1.0 - u)
	var ac := _entre(3.4, 5.6, s); if s > 3.4 and _uma("a"): Som.tocar("acende", _pp); _pi.evento("alegre"); p.clima.clarao(_pp, Color(0.8, 1.0, 0.45), 0.7)
	_h.brilho = lerpf(0.9, 0.55, _entre(3.2, 4.4, s)) + 0.45 * ac; _mostra_pisco(_pi, _pp + Vector3.UP * 0.25 * ac, Vector3(0.05, 0.1, -1), Vector3.ZERO, lerpf(0.22, 0.85, ac), "olha", dt); _r_luz(_pp + Vector3.UP * 0.9, 0.5 + 0.7 * ac)
	var a := lerpf(1.35, 1.95, _suave(k)); _cam(_pp + Vector3(sin(a) * 3.3, lerpf(0.75, 0.95, k), cos(a) * 3.3 - 0.9), _pp + Vector3(0, 0.14, -0.85), 40.0)
func _p_nome(s: float, k: float, dt: float) -> void: # o Pisco voa pela primeira vez em muito tempo
	if s > 0.3 and _uma("v"): Som.tocar("pisco_voz_1", _pp)
	if s > 2.2 and _uma("w"): Som.tocar("pisco_voz_3", _pp); _pi.evento("alegre")
	_h.pos = _o + Vector3(-0.25, 0.72 + 0.9 * _entre(1.0, 4.0, s), -1.75); var a := s * 2.1 - 0.4; var r := lerpf(0.4, 2.3, _entre(0.2, 2.4, s)); var q: Vector3 = _h.pos + Vector3(sin(a) * r, lerpf(-0.2, 1.0, _entre(0.2, 3.0, s)) + sin(s * 3.0) * 0.25, cos(a) * r); var v := (q - _pp) / maxf(dt, 0.001); _pp = q; _mostra_pisco(_pi, q, v.normalized() if v.length() > 0.5 else Vector3.FORWARD, v.limit_length(9.0), 1.0, "voa", dt); _r_luz(q, 1.6)
	var d := (q - (_h.pos as Vector3)); d.y *= 0.5; _h.dir = (_h.dir as Vector3).slerp(Vector3(d.x * 0.35, 0.05, 1.0).normalized(), 1.0 - exp(-dt * 2.0)).normalized(); _h.brilho = 1.0; _cam(_o + Vector3(lerpf(2.5, 1.5, k), 1.7, lerpf(2.0, 3.0, k)), _h.pos + Vector3(0, 0.12, 0), 46.0)
func _p_voam(s: float, k: float, dt: float) -> void: # os dois sobem pela gruta acesa
	_prog = lerpf(0.6, 1.0, _entre(0.0, 3.0, s)); var u := k * k * (2.0 - k); var a := 0.5 + s * 0.55; var c := _o + Vector3(0, 3.0 + u * 27.0, 0); _h.pos = c + Vector3(cos(a) * 3.0, 0, sin(a) * 3.0); _h.dir = Vector3(-sin(a) * 0.7, 0.9, cos(a) * 0.7).normalized(); _h.vel = _h.dir * 6.0
	var q := c + Vector3(cos(a + 0.7) * 2.6, 1.3 + sin(s * 2.4) * 0.4, sin(a + 0.7) * 2.6); _mostra_pisco(_pi, q, _h.dir, _h.vel, 1.0, "voa", dt); _r_luz(q, 3.0); if _uma("v"): p.fx.solta("vagalumes", _o + Vector3.UP * 6.0, Vector3.UP, 3.0); Som.tocar("pisco_voz_2", q)
	if s > 3.0 and _uma("v2"): p.fx.solta("vagalumes", _o + Vector3.UP * 14.0, Vector3.UP, 3.0)
	_cam(c + Vector3(cos(a * 0.35 + 0.9) * lerpf(6.5, 11.0, k), lerpf(-1.5, -5.5, k), sin(a * 0.35 + 0.9) * lerpf(6.5, 11.0, k)), c + Vector3.UP * lerpf(0.2, 1.6, k), 54.0)

# ---------------------------------------------------------------- rapto, na copa
## o Breu sai por trás da Flor-Mãe, do lado oposto à câmera
func _lado() -> Vector3: var d := Mapa.INICIO - Mapa.ARENA; return Vector3(d.x, 0, d.y).normalized()
func _rapaz(s: float, dt: float, br := 1.0) -> void: # herói e Pisco parados diante da Flor
	var L := _lado(); _h.pos = _o + L * 15.0 + Vector3(0, 8.0, 0); _h.dir = -L; var q: Vector3 = _h.pos + L.cross(Vector3.UP) * 1.8 + Vector3(0, 0.6 + sin(s * 2.0) * 0.15, 0) - L * 0.6; _pp = q; _mostra_pisco(_pi, q, -L, Vector3.ZERO, br, "voa", dt)
func _p_abre(s: float, k: float, dt: float) -> void:
	_mae = lerpf(0.26, 0.46, _suave(k)); _dia = 0.03 * k; _expo = lerpf(0.72, 0.46, _suave(k)); _rapaz(s, dt); if s > 0.4 and _uma("f"): Som.tocar("flor_mae_abre")
	var L := _lado(); _cam(_h.pos + L * lerpf(8.0, 6.4, k) + L.cross(Vector3.UP) * -2.2 + Vector3.UP * 1.2, _o + Vector3.UP * lerpf(6.6, 7.6, k), 56.0)
func _p_treme(s: float, k: float, dt: float) -> void:
	_mae = lerpf(0.46, 0.03, _entre(0.8, 4.6, s)); _dia = 0.03 * (1.0 - _entre(0.6, 3.0, s)); _expo = lerpf(0.55, 1.0, _entre(0.6, 2.6, s)); _am = 0.6 * _entre(0.6, 3.0, s); _prog = lerpf(1.0, 0.25, _entre(0.8, 4.6, s)); _rapaz(s, dt, lerpf(1.0, 0.55, _entre(1.0, 3.0, s)))
	if _uma("m"): p._musica("")
	for i in 4: if s > 0.3 + i * 1.15 and _uma("g%d" % i): Som.tocar("golpe_chao", _o); _treme_v = 0.55 + 0.12 * i; p.fx.solta("poeira", _o + Vector3.UP * 1.5 - _lado() * 8.0, Vector3.UP, 2.4)
	if s > 1.0 and _uma("s"): _pi.evento("susto"); Som.tocar("pisco_susto", _pp)
	var L := _lado(); var c := L.cross(Vector3.UP); _cam(_h.pos - L * 4.6 + c * lerpf(3.4, 2.2, k) + Vector3.UP * 0.9, _h.pos + c * 0.7 + Vector3.UP * 0.35, 46.0)
func _p_sobe(s: float, k: float, dt: float) -> void: # preto contra o céu; o relâmpago mostra o que ele é
	_mae = 0.05; _am = 0.65; _prog = 0.25; _expo = 1.1; _rapaz(s, dt, 0.55); var L := _lado(); var u := _entre(0.2, 3.2, s); var pos := _o - L * 9.0 + L.cross(Vector3.UP) * 21.0; pos.y = lerpf(Mapa.altura(pos.x, pos.z) - 26.0, Mapa.altura(pos.x, pos.z) + 1.0, u); if _uma("i"): p._musica("espreita"); Som.tocar("breu_surge", _o); Som.tocar("golpe_chao", _o); _treme_v = 1.0
	for i in 5: if s > 0.3 + i * 0.55 and _uma("p%d" % i): p.fx.solta("golpe_chao", Vector3(pos.x, Mapa.altura(pos.x, pos.z), pos.z) + L.cross(Vector3.UP) * (i - 2) * 5.0, Vector3.UP, 2.0)
	var raio := maxf(exp(-pow((s - 3.5) / 0.22, 2.0)), exp(-pow((s - 3.95) / 0.5, 2.0)) * 0.9); if s > 3.4 and _uma("r"): Som.tocar("raio_cai", _o); Som.tocar("breu_brilha", pos); if p.clima.has_method("relampago"): p.clima.relampago(_o - L * 60.0 + Vector3.UP * 40.0, 1.0)
	_luz.global_position = _o + Vector3.UP * 34.0 + L * 6.0; _luz.light_energy = raio * 16.0; var acao := "espera" if s < 2.6 else "apaga"; _mostra_breu(_br, _breu(acao, 0.5 if s < 2.6 else clampf((s - 2.6) / 5.6, 0, 0.56), pos, (L - L.cross(Vector3.UP) * 0.35).normalized(), maxf(raio, 0.05), _luz.global_position), dt)
	_cam(_o + L * lerpf(36.0, 31.0, k) + L.cross(Vector3.UP) * lerpf(15.0, 13.0, k) + Vector3.UP * lerpf(3.4, 4.6, k), _o + L.cross(Vector3.UP) * lerpf(11.0, 13.0, k) + Vector3.UP * lerpf(8.0, 9.5, k), 58.0)
func _p_pega(s: float, k: float, dt: float) -> void: # a pinça fecha no Pisco; a cauda joga o besouro longe
	_am = 0.65; _prog = 0.2; _expo = 1.1; _mae = 0.0; var L := _lado(); var C := L.cross(Vector3.UP); var u := _suave(clampf(s / 1.7, 0, 1)); var pos := _o + L * lerpf(-9.0, 1.0, u) + C * 21.0; pos.y = Mapa.altura(pos.x, pos.z) + 0.5; var frente := (L - C * 0.45).normalized(); var ini := _o + L * 15.0 + Vector3(0, 8.0, 0); var pegou := 2.1
	_luz.global_position = _o + Vector3.UP * 30.0 + L * 14.0; _luz.light_energy = 3.0 + 9.0 * exp(-pow((s - pegou) / 0.4, 2.0))
	if s < pegou: _pp = _pp.lerp(ini + C * 1.8 + Vector3(0, 0.8, 0) + L * s * 0.9, 1.0 - exp(-dt * 4.0)); if s > pegou - 0.7: _pp = _pp.lerp(_br._bicho_pinca(1), 1.0 - exp(-dt * 9.0))
	_mostra_breu(_br, _breu("garra" if s < 3.0 else ("varre" if s < 5.0 else "espera"), (s / pegou * 0.5) if s < pegou else (0.5 if s < 3.0 else (s - 3.0) / 2.0), pos, frente, 0.45 + 0.4 * exp(-pow((s - pegou) / 0.6, 2.0)), _pp, {"garra": -1}), dt); var garra := _br._bicho_pinca(1); if s >= pegou: _pp = garra
	_mostra_pisco(_pi, _pp, L, Vector3.ZERO, 0.8 + 0.2 * sin(s * 20.0) if s > pegou else 0.6, "preso" if s > pegou else "voa", dt)
	if s > pegou and _uma("g"): Som.tocar("breu_garra", garra); Som.tocar("pisco_susto", _pp); _pi.evento("susto"); _treme_v = 0.8
	# o herói investe e a cauda o apanha no ar
	var h := ini
	if s > 2.6: var a := _entre(2.6, 3.7, s); h = ini.lerp(pos + L * 8.0 + Vector3.UP * 9.0, a * 0.8); _h.dir = (-L + Vector3.UP * 0.1).normalized(); if _uma("inv"): Som.tocar("investida", h); p.heroi.evento("investida")
	if s > 3.75:
		var b := clampf((s - 3.75) / 1.5, 0, 1); var de := ini.lerp(pos + L * 8.0 + Vector3.UP * 9.0, 0.8); var fim := _o + L * 17.0 + C * 6.0; fim.y = Mapa.altura(fim.x, fim.z) + HeroiModelo.DEITA; h = de.lerp(fim, 1.0 - pow(1.0 - b, 2.0)) + Vector3.UP * sin(b * PI) * 5.0; _h.dir = (-L).rotated(Vector3.UP, b * 7.0 * (1.0 - b * 0.3)).normalized(); _h.mais = {"deitado": _entre(0.5, 1.0, b)}; if _uma("tapa"): Som.tocar("breu_varre", h); Som.tocar("dano"); p.heroi.evento("dano"); p.fx.solta("dano", h, L); _treme_v = 1.0
		if b > 0.95 and _uma("cai"): Som.tocar("golpe_chao", h); p.fx.solta("poeira", h, Vector3.UP, 1.2)
		_h.brilho = lerpf(1.0, 0.3, b)
	_h.pos = h; if s < 3.5: var pk := _suave(clampf((s - pegou + 0.9) / 1.2, 0, 1)); _cam((_o + L * 27.0 + C * 2.0 + Vector3.UP * 7.0).lerp(_pp + L * 7.5 - C * 4.0 + Vector3.UP * 1.0, pk), (ini + C * 6.0 - L * 6.0).lerp(_pp + Vector3.UP * -0.4, pk), lerpf(56.0, 46.0, pk)) # chega na pinça e vê o Pisco lá dentro
	else: _cam(_o + L * lerpf(33.0, 35.0, k) - C * lerpf(3.0, 6.0, k) + Vector3.UP * lerpf(6.0, 5.0, k), pos.lerp(h, 0.45) + Vector3.UP * lerpf(4.0, 0.5, k), 54.0)
func _p_desce(s: float, k: float, dt: float) -> void: # a luzinha verde some no oco; ele levanta e vai atrás
	_am = 0.5; _prog = 0.15; _expo = 1.15; _mae = 0.0; _luz.light_energy = 1.6; var L := _lado(); var C := L.cross(Vector3.UP); var u := _suave(clampf((s - 0.3) / 3.8, 0, 1)); var pos := _o + L * lerpf(1.0, -9.0, clampf(u * 1.6, 0, 1)) + C * 21.0; pos.y = Mapa.altura(pos.x, pos.z) + 1.0 - 34.0 * _entre(0.45, 1.0, u); if u < 1.0: _mostra_breu(_br, _breu("espera", 0.0, pos, (L - C * 0.45).normalized(), 0.35 * (1.0 - u), _pp), dt); _pp = _br._bicho_pinca(1); _mostra_pisco(_pi, _pp, L, Vector3.ZERO, 0.9, "preso", dt)
	else: _br.visible = false; _pi.visible = false
	if s > 0.8 and _uma("t"): Som.tocar("pisco_triste", _pp); Som.tocar("breu_passos", pos)
	var ch := _o + L * 17.0 + C * 6.0; ch.y = Mapa.altura(ch.x, ch.z) + HeroiModelo.DEITA; var le := _entre(3.0, 4.8, s); _h.mais = {"deitado": 1.0 - le}; _h.brilho = lerpf(0.3, 1.0, _entre(3.8, 5.4, s)); _h.dir = Vector3(-L.x, 0.0, -L.z).rotated(Vector3.UP, 0.35 * (1.0 - le)).normalized(); _h.pos = ch + Vector3.UP * 1.0 * le
	if s > 4.0 and _uma("ac"): Som.tocar("acende"); p.heroi.evento("acende")
	if s > 5.8: var v := clampf((s - 5.8) / 2.2, 0, 1); var alvo := _o - L * 6.0 + C * 20.0 + Vector3.UP * lerpf(7.0, -8.0, v); _h.pos = (_h.pos as Vector3).lerp(alvo, v * v); _h.dir = (alvo - (ch + Vector3.UP)).normalized(); _h.vel = _h.dir * 30.0 * v; if _uma("vai"): Som.tocar("investida"); p.heroi.evento("investida"); p._musica("chefe")
	_cam(ch + L * lerpf(4.8, 6.2, k) - C * lerpf(2.4, 1.6, k) + Vector3.UP * lerpf(2.0, 3.2, k), ch.lerp(_o + C * 18.0, 0.12) + Vector3.UP * lerpf(-1.1, 0.0, k), 50.0)

# ---------------------------------------------------------------- troca de casca, em qualquer lugar
func _p_muda(s: float, k: float, _dt: float) -> void:
	if s > 1.4 and _uma("f"): p.heroi.forma(_forma_nova) # antes disso ela cresceria com a casca velha inteira; daqui em diante, espera o estouro da casca
	var m := clampf((s - 1.4) / 4.4, 0, 1); _h.mais = {"muda": m if s < 6.4 else 0.0}; _h.brilho = 1.0 - 0.5 * sin(clampf(m, 0, 1) * PI); _h.vel = Vector3.ZERO
	if s > 1.4 and _uma("r"): Som.tocar("muda_racha", _h.pos)
	if m >= 0.5 and not _estouro: _estouro = true; Som.tocar("muda_estoura", _h.pos); p.fx.solta("impacto_casca", _h.pos, Vector3.UP, 2.2); p.fx.solta("melhoria", _h.pos); p.clima.clarao(_h.pos, Color(1, 0.75, 0.4), 1.6); _treme_v = 0.5
	if s > 5.6 and _uma("p"): Som.tocar("muda_pronta", _h.pos); p.heroi.evento("melhoria")
	var a := lerpf(-0.7, 1.15, _suave(k)); var r := lerpf(5.0, 3.6, _suave(clampf(s / 4.0, 0, 1))) + 0.9 * _entre(5.8, 8.0, s); var f: Vector3 = _h.dir; var o: Vector3 = _h.pos + f.rotated(Vector3.UP, a) * r + Vector3.UP * lerpf(0.4, 1.0, k); _cam(o, _h.pos + Vector3.UP * 0.12, 42.0)
