class_name CenaRei
extends Cena
## O Besouro Rei. A luz emprestada acabou e os dois caíram. No escuro ele se lembra da família; a voz que o guiou a jornada inteira desce e diz quem é: a mata;
## tudo o que ele acendeu nas cinco terras volta para ele, e ele se levanta de ouro. Depois falta um golpe só (Fase._rei). Textos: terras.cerne.rei.
const TERRAS := [Color(1.0, 0.52, 0.14), Color(0.35, 1.0, 0.62), Color(1.0, 0.84, 0.28), Color(0.70, 0.46, 1.0), Color(0.55, 0.76, 1.0)]
var _q := Vector3.ZERO; var _h0 := Vector3.ZERO; var _br: ChefeModelo; var _bp := Vector3.ZERO; var F := Vector3.FORWARD; var D := Vector3.RIGHT; var _fam := {}; var _mrio: ShaderMaterial; var _luz: OmniLight3D; var _ouro := 0.0; var _g: Guia; var _sv := 0.05; var _apg := 0.3
func _prepara() -> void:
	planos = [["cai", 8.6], ["escuro", 5.4], ["familia", 15.6], ["floresta", 7.6], ["rei", 10.4]]; textos = (p.n.T.rei as Array).duplicate(true); p._musica("rei_memoria"); _br = p._chefes.breu; var n: Fase = p.n; _h0 = n.h.pos; F = Vector3(n.chefe.pos.x - _h0.x, 0, n.chefe.pos.z - _h0.z); F = F.normalized() if F.length() > 1.0 else Vector3.FORWARD; D = F.cross(Vector3.UP)
	var meio := n.arena(0.0); _q = Mapa.colide(_chao(Vector2(meio.x, meio.z) - Vector2(F.x, F.z) * 9.0, 0.6), 0.6)[0]; _q.y = Mapa.altura(_q.x, _q.z) + HeroiModelo.DEITA; _h0 = _q + Vector3.UP * 9.0; _bp = _chao(Vector2(meio.x, meio.z) + Vector2(F.x, F.z) * 20.0, 0.0); _h.pos = _h0; _h.dir = F; _h.ver = true; _ab.fill(1.0); _prog = 1.0
	for x: Array in [["irma", 0.98, 2.7], ["filhote", 0.52, 2.0], ["irmao", -1.05, 3.1], ["pai", -0.55, 2.9], ["mae", 0.0, 2.7]]:
		var b := BesouroPovo.criar(x[0]); _ator(b); b.alma(0.0); var v: Vector3 = _q + F.rotated(Vector3.UP, x[1]) * float(x[2]); _fam[x[0]] = {"b": b, "pos": _chao(Vector2(v.x, v.z), 0.0), "v": 0.0}
	_luz = OmniLight3D.new(); _luz.light_color = Color(1.0, 0.74, 0.40); _luz.omni_range = 16.0; _luz.light_energy = 0.0; _ator(_luz); _g = Guia.new(); _ator(_g); _g.montar(); _monta_rio(); _veu.color = Color(1.0, 0.93, 0.76)
func _monta_rio() -> void:
	var g := RandomNumberGenerator.new(); g.seed = 5; var q := QuadMesh.new(); q.size = Vector2.ONE; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = true; mm.mesh = q; mm.instance_count = 1100; var meio: Vector3 = p.n.arena(0.0)
	for i in mm.instance_count:
		var t := i % 5; var a := t * TAU / 5.0 + 0.4 + g.randfn(0.0, 0.10); var r := g.randf_range(30.0, 40.0); var v := meio + Vector3(cos(a) * r, g.randf_range(1.0, 16.0), sin(a) * r); mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, v)); mm.set_instance_color(i, TERRAS[t]); mm.set_instance_custom_data(i, Color(g.randf(), g.randf(), g.randf(), g.randf()))
	_mrio = ShaderMaterial.new(); _mrio.shader = preload("res://shaders/rei_rio.gdshader"); var no := MultiMeshInstance3D.new(); no.multimesh = mm; no.material_override = _mrio; no.custom_aabb = AABB(Vector3(-80, -20, -80), Vector3(160, 90, 160)); no.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _ator(no)
func _aplica_mais(_dt: float) -> void: p.mata.seiva(_sv); p.mata.gaiola(1.0, 0.0); p.clima.apagao(_apg)
func _rio(forca: float) -> void: _mrio.set_shader_parameter("alvo", (_h.pos as Vector3) + Vector3.UP * 0.1); _mrio.set_shader_parameter("forca", forca); _mrio.set_shader_parameter("relogio", _tt)
func _alma(nome: String, v: float, dt: float, chega := 0.0, ergue := 0.0, brilho := 0.9) -> void:
	var x: Dictionary = _fam[nome]; var b: BesouroPovo = x.b; b.alma(v); if v <= 0.01: return
	var pos: Vector3 = (x.pos as Vector3).lerp(Vector3(_q.x, (x.pos as Vector3).y, _q.z), chega) + Vector3.UP * ergue; var d := _q - pos; d.y = 0.0; _poe(b, pos, d); _anima(b, {"vel": d.normalized() * (0.5 if chega > 0.02 and chega < 0.30 else 0.0), "brilho": brilho, "caido": 0.0, "t": _tt, "humor": "voa" if ergue > 0.05 else "anda", "olhar": _h.pos}, dt)
func _breu_ali(acao: String, k: float, luz: float, dt: float) -> void: _mostra_breu(_br, _breu(acao, k, _bp, -F, luz, _h.pos), dt)

func _p_cai(s: float, k: float, dt: float) -> void: # o clarão gasta; ele desce sem força, e o Breu tomba do outro lado
	_sem_corte = true; _veu.color = Color(Color(1.0, 0.93, 0.76) if s < 4.0 else Color.BLACK, maxf(1.0 - _entre(0.2, 2.6, s), 0.0)); _rio(0.0); var u := _suave(clampf((s - 0.6) / 4.2, 0, 1)); _h.pos = _h0.lerp(_q, u); _h.vel = Vector3.DOWN * 2.2 * (1.0 - u); _h.mais = {"queima": 0.45 * (1.0 - _entre(0.5, 3.4, s)), "deitado": _entre(2.0, 5.0, s), "vida": 0.08}; _h.brilho = lerpf(1.0, 0.22, _entre(1.0, 5.5, s)); _apg = lerpf(0.0, 0.86, _entre(1.5, 6.5, s)); _expo = 1.05
	_breu_ali("atordoado", clampf(s / 8.0, 0, 0.85), lerpf(0.9, 0.10, _entre(1.5, 7.0, s)), dt); if s > 4.5 and _uma("c"): Som.tocar("chefe_cai", _q, -8.0); p.fx.solta("poeira", _q, Vector3.UP, 0.6)
	_luz.global_position = _q + Vector3.UP * 3.0; _luz.light_energy = 1.2 * (1.0 - _entre(3.0, 7.0, s)); _cam(_q - F * lerpf(6.5, 4.6, _suave(k)) + D * lerpf(3.6, 2.3, _suave(k)) + Vector3.UP * lerpf(2.6, 0.75, _suave(clampf(s / 6.0, 0, 1))), ((_h.pos as Vector3) + Vector3.UP * 0.2).lerp(_bp + Vector3.UP * 5.0, 0.12), 48.0)
func _p_escuro(s: float, k: float, dt: float) -> void: # só o rosto dele, e a lanterna falhando
	_rio(0.0); _apg = 0.92; _h.pos = _q; _h.vel = Vector3.ZERO; var pisca := 0.12 + 0.10 * maxf(0.0, sin(s * 3.1)) * maxf(0.0, sin(s * 7.7)); _h.mais = {"deitado": 1.0, "vida": 0.08}; _h.brilho = pisca * (1.0 - _entre(3.6, 4.8, s)); _breu_ali("atordoado", 0.5, 0.05, dt); _luz.global_position = _q + Vector3.UP * 1.6 + F * 1.2; _luz.omni_range = 5.0; _luz.light_energy = 0.30
	if s > 4.0 and _uma("a"): Som.tocar("apaga", _q)
	var a := lerpf(0.75, 0.40, _suave(k)); _cam(_q + F.rotated(Vector3.UP, a) * lerpf(4.4, 3.5, _suave(k)) + Vector3.UP * lerpf(1.0, 0.7, k), _q + F * 0.35 + Vector3.UP * 0.02, 27.0)
func _p_familia(s: float, k: float, dt: float) -> void: # um a um, de luz; a mãe é a última e chega perto. Depois a guia desce sobre ele: a voz é a mata, não é ninguém da família
	_rio(0.0); _apg = lerpf(0.92, 0.62, _entre(1.0, 9.0, s)); _h.pos = _q; _h.mais = {"deitado": 1.0, "vida": lerpf(0.08, 0.3, k)}; _h.brilho = 0.10 * _entre(0.4, 2.0, s) + 0.34 * _entre(10.0, 13.5, s); _breu_ali("atordoado", 0.5, 0.04, dt)
	var va := func(de: float) -> float: return _entre(de, de + 1.8, s)
	var ma: float = textos[_i][2][0]; var gu: float = textos[_i][3][0] # quando a voz fala da mãe, e quando diz quem é
	_alma("irma", va.call(0.5), dt); _alma("filhote", va.call(1.6), dt); _alma("pai", va.call(3.6), dt); _alma("irmao", va.call(4.6), dt); _alma("mae", va.call(ma - 0.6), dt, 0.34 * _suave(clampf((s - ma - 0.8) / 2.8, 0, 1)), 0.0, 1.0 + 0.2 * _entre(ma + 0.8, ma + 2.6, s) - 0.3 * _entre(gu - 1.0, gu + 0.6, s))
	for x: Array in [["1", 0.6], ["2", 3.7]]: if s > float(x[1]) and _uma(x[0]): Som.tocar("lanterna_colonia_" + x[0], _q)
	if s > ma - 0.2 and _uma("m"): Som.tocar("pisco_da_luz", _q)
	if s > gu - 1.4 and _uma("g"): Som.tocar("cristal_acende", _q, -6.0)
	_g.por(_paira(s, _suave(clampf((s - gu + 1.8) / 2.6, 0, 1))), _entre(gu - 1.8, gu - 0.4, s), dt)
	_luz.omni_range = 12.0; _luz.global_position = _q + F * 1.6 + Vector3.UP * 2.4; _luz.light_energy = 0.3 + 1.3 * _entre(0.6, 9.0, s); var perto := _suave(clampf((s - 9.6) / 3.6, 0, 1)); var a := lerpf(2.75, 2.15, _suave(k))
	_cam(_q + F.rotated(Vector3.UP, a) * lerpf(5.4, 3.7, perto) + Vector3.UP * lerpf(2.7, 1.35, perto), (_q + F * lerpf(1.7, 1.15, perto) + Vector3.UP * lerpf(0.35, 0.22, perto)), lerpf(48.0, 42.0, perto))
## a guia desce do alto e fica pairando logo acima dele
func _paira(s: float, desce: float) -> Vector3: return _q + Vector3.UP * lerpf(6.5, 1.05, desce) + F * lerpf(2.4, 0.35, desce) + D * (sin(s * 1.6) * lerpf(1.1, 0.16, desce))
func _p_floresta(s: float, k: float, dt: float) -> void: # as cinco terras devolvem um pouco do que receberam
	if _uma("mu"): p._musica("rei"); Som.tocar("floresce", _q)
	_g.por(_paira(s + 15.6, 1.0) + Vector3.UP * 3.0 * _suave(clampf(s / 4.0, 0, 1)), 1.0 - _entre(1.6, 4.2, s), dt) # ela se desfaz no rio de luz: a mata inteira é ela
	var e := _suave(k); _rio(_entre(0.0, 2.2, s)); _sv = _entre(0.2, 5.0, s); _apg = lerpf(0.62, 0.0, _entre(0.5, 5.0, s)); _h.pos = _q + Vector3.UP * 3.2 * _suave(clampf((s - 2.4) / 5.0, 0, 1)); _h.vel = Vector3.UP * 0.6; _h.mais = {"deitado": 1.0 - _entre(2.4, 5.0, s), "vida": lerpf(0.3, 1.0, k), "queima": 0.12 * _entre(3.0, 7.0, s)}; _h.brilho = lerpf(0.44, 1.0, k); _breu_ali("atordoado", 0.6, 0.25 * e, dt)
	for nome: String in _fam: _alma(nome, 1.0 - _entre(4.2, 7.0, s), dt, 0.34 if nome == "mae" else 0.0, 2.6 * _entre(2.8, 7.0, s), 1.2)
	_luz.omni_range = 26.0; _luz.global_position = (_h.pos as Vector3) + Vector3.UP; _luz.light_energy = 1.6 + 3.0 * e; var a := lerpf(2.6, 1.5, e); _cam(_q + F.rotated(Vector3.UP, a) * lerpf(6.0, 9.5, e) + Vector3.UP * lerpf(1.8, 4.6, e), (_h.pos as Vector3) + Vector3.UP * lerpf(0.4, 1.2, e), lerpf(50.0, 62.0, e))
func _p_rei(s: float, k: float, dt: float) -> void: # o ouro sai do peito e toma o corpo; a coroa nasce; ele abre as asas
	var est := 5.0; _rio(1.0 - _entre(est - 0.3, est + 0.5, s)); _sv = 1.0; _apg = 0.35 * _entre(7.0, 9.6, s); _ouro = _entre(0.7, est + 0.2, s); p.heroi.forma({"rei": _ouro, "ja": true}); _h.pos = _q + Vector3.UP * lerpf(3.2, 4.2, _suave(k)); _h.vel = Vector3.ZERO; _h.dir = F.rotated(Vector3.UP, lerpf(-0.5, 0.0, _suave(clampf(s / 6.0, 0, 1)))); _h.brilho = 0.62; _expo = lerpf(1.0, 0.72, _entre(1.0, 4.0, s)); _am = 0.35; _h.mais = {"queima": 0.12 * (1.0 - _entre(est - 0.6, est + 0.8, s)), "nova": maxf(0.0, 1.0 - absf(s - est) / 0.45), "vida": 1.0}
	if s > 0.8 and _uma("m"): Som.tocar("muda_racha", _h.pos)
	if s > est and _uma("x"): Som.tocar("explosao_luz", _h.pos, -4.0); Som.tocar("flor_mae_abre", _h.pos); p.fx.solta("nova", _h.pos, Vector3.UP, 1.3); p.fx.solta("melhoria", _h.pos); p.clima.clarao(_h.pos, Color(1, 0.84, 0.46), 1.2); _treme_v = 0.7; p.heroi.evento("melhoria")
	_breu_ali("atordoado" if s < 6.8 else "apaga", 0.7 if s < 6.8 else clampf((s - 6.8) / 9.0, 0, 0.42), lerpf(0.25, 0.85, _entre(est, est + 1.0, s)), dt); if s > 7.0 and _uma("b"): Som.tocar("breu_brilha", _bp); Som.tocar("breu_risada", _bp)
	_luz.omni_range = 40.0; _luz.global_position = (_h.pos as Vector3) + Vector3.UP * 1.5 - F; _luz.light_energy = 1.2 + 5.0 * exp(-pow((s - est) / 0.4, 2.0)); var vira := _suave(clampf((s - 6.4) / 3.6, 0, 1)); var a := lerpf(lerpf(0.95, 0.25, _suave(clampf(s / 6.0, 0, 1))), 2.9, vira); var r := lerpf(lerpf(2.7, 3.7, _suave(clampf(s / 6.0, 0, 1))), 5.6, vira)
	_cam((_h.pos as Vector3) + F.rotated(Vector3.UP, a) * r + Vector3.UP * lerpf(-0.55, 1.2, vira), (_h.pos as Vector3).lerp(_bp + Vector3.UP * 7.0, 0.26 * vira) + Vector3.UP * 0.25 * (1.0 - vira), lerpf(44.0, 60.0, vira))
func desmonta() -> void: super(); p.heroi.forma({"rei": 1.0, "ja": true}); _br.visible = false
