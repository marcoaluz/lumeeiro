class_name Abertura
extends Cena
## A história antes do voo, encenada na própria mata: a colônia, a noite do Breu, as flores que se apagam, e o último besouro. Dez planos; dois toques pulam.
## Textos em data/noite.json, chave `abertura`.
var _hp := Vector3.ZERO; var _asa := 0.0; var _bu := Vector3.ZERO; var _brilho := 0.0; var _aceso := false; var _povo: Array[Dictionary] = []; var _breu_m: ChefeModelo; var _lamp: Array[OmniLight3D] = []; var _c := Vector3.ZERO; var _hd := Vector3.FORWARD
const PLANOS := [["mata", 8.0], ["colonia", 12.0], ["flor", 6.0], ["vulto", 12.0], ["breu", 8.0], ["queda", 13.0], ["apagao", 9.0], ["vigia", 8.6], ["ultimo", 10.5], ["missao", 11.0]]
## onde a colônia mora: a clareira diante da Árvore-Mãe. A estátua do final fica no mesmo lugar
const COLONIA := Vector2(-95, 61)
## base da clareira: -Z local aponta para a Árvore-Mãe, +Z é por onde se chega
static func base() -> Basis: return Basis.looking_at(Vector3(-COLONIA.x, 0, -COLONIA.y).normalized(), Vector3.UP)
var _b := base(); var _lamp_g := {}
func _fecha() -> bool: return false
func _prepara() -> void:
	planos = PLANOS; textos = p.dados.abertura; _monta_luzes(); p.mata.ja(true); p.clima.progresso(1.0); p.clima.flores(_ab); p.clima.ameaca(0.0); p.clima.amanhecer(0.0); p.clima.ja()
	_hp = p.n.h.pos + Vector3(0, 3.5, 0); _bu = p.n.chao(Mapa.FLORES[1] + Vector2(3, -19), 0.0); _h.pos = _hp; _c = _chao(COLONIA, 0.0); _monta_colonia()
	_breu_m = ChefeModelo.criar("breu"); _ator(_breu_m); _breu_m.visible = false
static func monta_povo(cena: Cena, centro: Vector2) -> Array[Dictionary]:
	var r: Array[Dictionary] = []; var g := RandomNumberGenerator.new(); g.seed = 8; var tipos := ["pai", "mae", "filhote", "irma", "irmao", "filhote", "irma", "irmao", "mae", "irmao", "irma", "pai", "irmao", "irma", "filhote", "irmao"]
	for i in tipos.size():
		var a := i * 2.39996; var raio := 0.0 if i == 0 else 2.2 + 1.55 * sqrt(float(i)) * 1.3; var v := centro + Vector2.from_angle(a) * raio; if i == 1: v = centro + Vector2(2.6, 0.7)
		if i == 2: v = centro + Vector2(0.3, 2.3)
		var b := BesouroPovo.criar(tipos[i]); cena._ator(b); b.visible = false; var olha := (centro + Vector2(g.randf_range(-3, 3), g.randf_range(-3, 3)) - v); r.append({"b": b, "tipo": tipos[i], "v": v, "dir": Vector3(olha.x, 0, olha.y).normalized() if olha.length() > 0.2 else Vector3.BACK, "fase": g.randf() * TAU, "ordem": raio})
	return r
func _monta_colonia() -> void:
	_povo = monta_povo(self, COLONIA); _clareira(COLONIA, 17.0, 1.0); var lp := _c + _b * Vector3(-4.6, 0, -6.4); lp.y = Mapa.altura(lp.x, lp.z); _lamp_g = _lampiao(lp, 1.1)
	for i in 4: var l := OmniLight3D.new(); l.light_color = Color(1.0, 0.66, 0.30); l.omni_range = 17.0; l.light_energy = 0.0; l.light_volumetric_fog_energy = 0.4; _ator(l); var v := COLONIA + Vector2.from_angle(i * TAU / 4.0 + 0.6) * 7.5; l.global_position = _chao(v, 3.0); _lamp.append(l)
## a colônia em cena: `viva` 0..1 (as luzes se apagam de fora para dentro) e `cai` 0..1
func _colonia(viva: float, cai: float, dt: float, anda := 1.0) -> void:
	for i in _povo.size():
		var q: Dictionary = _povo[i]; var o: float = clampf(q.ordem / 9.0, 0, 1); var br := smoothstep(0.0, 0.18, viva * 1.18 - o); var cd := smoothstep(0.0, 0.25, cai * 1.25 - (1.0 - o) * 0.9) if cai > 0.0 else 0.0; var passo := sin(_tt * 0.5 + q.fase) * 0.7 * anda * (1.0 - cd); var v: Vector2 = q.v + Vector2(q.dir.x, q.dir.z) * passo
		var b: BesouroPovo = q.b; b.visible = true; var pos := _chao(v, 0.0); var dir: Vector3 = (q.dir as Vector3).rotated(Vector3.UP, sin(_tt * 0.37 + q.fase * 2.0) * 0.5 * (1.0 - cd)); _poe(b, pos, dir); _anima(b, {"pos": pos, "dir": dir, "vel": dir * cos(_tt * 0.5 + q.fase) * 0.35 * anda * (1.0 - cd), "brilho": br * (0.85 + 0.15 * sin(_tt * 2.0 + q.fase)), "caido": cd, "t": _tt + q.fase, "humor": "anda"}, dt)
	_acende_lampiao(_lamp_g, smoothstep(0.0, 0.5, viva)); _lamp_g.no.visible = true
	for i in 4: _lamp[i].light_energy = 1.4 * smoothstep(0.0, 0.3, viva * 1.3 - (0.35 + 0.2 * i) * 0.9) * (0.9 + 0.1 * sin(_tt * 7.0 + i))
func _some_colonia() -> void:
	for q in _povo: q.b.visible = false
	_lamp_g.no.visible = false; _clareira(COLONIA, 17.0, 0.0)
	for l in _lamp: l.light_energy = 0.0

# ---------------------------------------------------------------- os planos
func _p_mata(_s: float, k: float, _dt: float) -> void: # a mata acesa, vista de quem voa
	if _uma("m"): p._musica("titulo")
	var f := Mapa.FLORES[0]; var d := (Mapa.INICIO - f).normalized(); var o := _chao(f + d * lerpf(74.0, 46.0, _suave(k)) + d.orthogonal() * lerpf(-9.0, 4.0, k), 0.0); o.y = lerpf(27.0, 15.0, _suave(k)) + Mapa.altura(f.x, f.y); _cam(o, _chao(f, lerpf(16.0, 9.0, k)), 54.0)
func _p_colonia(_s: float, k: float, dt: float) -> void: # rente ao chão, no meio dos besouros, até o pai e o filhote
	if _uma("m"): p._musica("queda")
	_expo = 0.95; _colonia(1.0, 0.0, dt); var e := _suave(k); _cam(_c + _b * Vector3(lerpf(8.0, 2.3, e), lerpf(3.8, 1.25, e), lerpf(12.0, 5.0, e)), _c + _b * Vector3(lerpf(-1.6, 0.8, e), lerpf(2.6, 0.25, e), lerpf(-2.0, 0.6, e)), lerpf(52.0, 40.0, e))
func _p_flor(_s: float, k: float, _dt: float) -> void: # a flor-lampião de perto, com os vaga-lumes em volta
	if _uma("c"): _some_colonia()
	_expo = 0.50; var a := 2.2 + k * 0.75; var r := lerpf(26.0, 20.0, _suave(k)); _cam(_chao(Mapa.FLORES[1], 0) + Vector3(cos(a) * r, lerpf(14.0, 11.0, k), sin(a) * r), _chao(Mapa.FLORES[1], 8.5), 48.0)
func _p_vulto(s: float, k: float, dt: float) -> void: # alguma coisa passa atrás das lanternas, e só a luz mostra
	if _uma("cl"): _clareira(COLONIA, 17.0, 1.0)
	_expo = 1.0; _viva[5] = 1.0 - _entre(1.0, 8.0, s); _prog = lerpf(1.0, 0.25, _entre(0.5, 9.0, s)); _am = 0.35 * _entre(5.0, 10.0, s); var viva := lerpf(1.0, 0.62, _entre(6.4, 11.4, s)); _colonia(viva, 0.0, dt, 0.4)
	var x := lerpf(24.0, -13.0, _suave(clampf((s - 1.2) / 8.0, 0, 1))); var pos := _c + _b * Vector3(x, 0, -17.0); pos.y = Mapa.altura(pos.x, pos.z); var luz := maxf(exp(-pow((s - 4.6) / 0.75, 2.0)) * 0.95, exp(-pow((s - 6.6) / 0.35, 2.0)) * 0.5)
	_mostra_breu(_breu_m, _breu("anda", 0.5, pos, _b * Vector3(-1, 0, 0.12), luz, _c + _b * Vector3(0, 3, -6), {"vel": _b * Vector3(-4.6, 0, 0)}), dt)
	if s > 4.2 and _uma("canto"): Som.tocar("breu_brilha", pos)
	if s > 1.4: Som.tocar("breu_passos", pos)
	for i in 3: if s > 6.6 + i * 1.5 and _uma("ap%d" % i): Som.tocar("apaga", _c)
	_cam(_c + _b * Vector3(lerpf(1.5, -1.0, k), 2.9, lerpf(12.5, 10.6, _suave(k))), _c + _b * Vector3(lerpf(3.0, -3.0, _suave(k)), 3.4, -12.0), 48.0)
func _p_breu(s: float, k: float, dt: float) -> void: # ele se levanta diante das lanternas, e por um instante dá para ver
	_expo = 1.05; _viva[5] = 0.0; _prog = 0.2; _am = 0.5; _colonia(0.62, 0.0, dt, 0.0); var pos := _c + _b * Vector3(4.0, 0, -16.0); pos.y = Mapa.altura(pos.x, pos.z); var luz := maxf(maxf(_entre(2.2, 2.7, s) * (1.0 - _entre(3.4, 4.6, s)), _entre(4.7, 5.1, s) * (1.0 - _entre(6.8, 7.8, s)) * 0.9), 0.06)
	_mostra_breu(_breu_m, _breu("surge", clampf(0.68 + s * 0.055, 0, 0.99), pos, _b * Vector3(0.10, 0, 1), luz, _c + _b * Vector3(0, 4, -2)), dt)
	if s > 2.2 and _uma("b"): Som.tocar("breu_brilha", pos); Som.tocar("breu_risada", pos); _treme_v = 0.7
	_cam(_c + _b * Vector3(lerpf(9.5, 7.0, k), lerpf(1.6, 2.2, k), lerpf(12.0, 8.0, _suave(k))), pos + _b * Vector3(-1.5, lerpf(5.5, 7.0, k), 4.0), lerpf(58.0, 52.0, k), 0.03)
func _p_queda(s: float, k: float, dt: float) -> void: # o pai voa; depois, as lanternas uma a uma
	_viva[5] = 0.0; _prog = lerpf(0.2, 0.04, k); _am = 0.5; var pos := _c + _b * Vector3(4.0, 0, -16.0); pos.y = Mapa.altura(pos.x, pos.z); var golpe := 3.5
	if s < golpe:
		_colonia(0.62, 0.0, dt, 0.0); var u := _entre(0.5, golpe, s); var pai: Dictionary = _povo[0]; var a := _c + _b * Vector3(0, 0.8, 0); var b := pos + _b * Vector3(0.0, 8.0, 11.0); var q := a.lerp(b, u) + Vector3.UP * sin(u * PI) * 3.0; var d := (b - a).normalized(); _poe(pai.b, q, d); _anima(pai.b, {"pos": q, "dir": d, "vel": d * 9.0 * u, "brilho": 1.0, "caido": 0.0, "t": _tt, "humor": "voa"}, dt); _lamp[0].global_position = q + Vector3(0, 0.5, 0); _lamp[0].light_energy = 5.0
		_mostra_breu(_breu_m, _breu("ferrao", s / golpe * 0.53, pos, _b * Vector3(0, 0, 1), 0.12 + 0.85 * u, q, {"ponta": _c + _b * Vector3(0, 0, -1.0)}), dt); if s > 0.6 and _uma("v"): Som.tocar("investida", q)
		_cam(_c + _b * Vector3(lerpf(9.0, 13.5, u), lerpf(1.8, 4.6, u), lerpf(8.5, 4.5, u)), q.lerp(pos + _b * Vector3(0, 7, 3), 0.45), 54.0); _expo = 1.05
	else:
		var w := s - golpe; if _uma("g"): Som.tocar("breu_crava", _c); Som.tocar("golpe_chao", _c); _lamp[0].global_position = _chao(COLONIA + Vector2.from_angle(0.6) * 7.5, 3.0); _treme_v = 0.6
		var viva := lerpf(0.60, -0.05, _entre(0.8, 7.4, w)); _colonia(viva, _entre(0.4, 7.8, w), dt, 0.0); for i in 6: if w > 1.0 + i * 1.05 and _uma("ap%d" % i): Som.tocar("apaga", _c)
		var bp := pos + _b * Vector3(lerpf(0.0, -9.0, _entre(1.0, 9.0, w)), 0, lerpf(0.0, -10.0, _entre(1.0, 9.0, w))); bp.y = Mapa.altura(bp.x, bp.z); _mostra_breu(_breu_m, _breu("anda", 0.4, bp, _b * Vector3(-0.7, 0, -0.8), 0.35 * (1.0 - _entre(0.6, 4.0, w)), _c + _b * Vector3(0, 3, 0), {"vel": _b * Vector3(-1.0, 0, -1.2)}), dt)
		_veu.color = Color(Color.BLACK, 1.0 - _entre(0.15, 0.9, w)); _sem_corte = w < 6.0; _expo = 1.15; var e := _suave(w / 9.5); _cam(_c + _b * Vector3(lerpf(5.0, 3.0, e), lerpf(4.0, 11.0, e), lerpf(9.0, 13.5, e)), _c + _b * Vector3(0, 0.6, -1.5), 46.0)
func _p_apagao(s: float, _k: float, dt: float) -> void: # as flores morrem uma por uma, e os vaga-lumes com elas
	if _uma("u"): _some_colonia(); _breu_m.visible = false; _ab = [0.0, 0.0, 1.0, 1.0, 1.0]; _viva = PackedFloat32Array([0, 0, 1, 1, 1, 0]); _prog = 0.8
	var q := mini(2, int(s / 3.0)); var u := s - q * 3.0; var f: int = [2, 3, 4][q]; _am = lerpf(_am, 0.45, 1.0 - exp(-dt * 2.0)); var v := 1.0 - smoothstep(0.6, 2.4, u); _ab[f] = v; _viva[f] = 1.0 - smoothstep(0.8, 2.6, u); _prog = 0.8 - 0.25 * (q + 1.0 - v)
	_expo = lerpf(0.62, 1.0, 1.0 - v)
	if u > 0.6 and _uma("a%d" % q): Som.tocar("flor_dano", _chao(Mapa.FLORES[f], 7)); Som.tocar("apaga")
	var a: float = [0.6, 3.9, 5.2][q] + u * 0.10; var r := 19.0 - u * 0.7; _cam(_chao(Mapa.FLORES[f], 0) + Vector3(cos(a) * r, 11.0 - u * 0.5, sin(a) * r), _chao(Mapa.FLORES[f], 7.0), 47.0)
func _p_vigia(s: float, _k: float, dt: float) -> void: # o Urutau chega sem barulho, vira toco, abre os olhos
	if _uma("s"): p._musica("espreita"); _ab = [0.0, 0.0, 0.0, 0.0, 0.0]; _viva = PackedFloat32Array([0, 0, 0, 0, 0, 0.3])
	_am = lerpf(_am, smoothstep(0.5, 5.0, s) * 0.55, 1.0 - exp(-dt * 3.0)); _expo = 0.95; _prog = 0.12; var m: ChefeModelo = p._chefes.urutau; m.visible = true; var dir := Vector3(0.28, 0, 1).normalized(); var c := {"tipo": "urutau", "acao": "voa", "k": 0.0, "t": s, "dur": 3.0, "pos": _bu, "dir": dir, "vida": 1.0, "vida_max": 1.0, "fase": 1, "vel": Vector3.ZERO, "alvo": p.cam.global_position, "olhar": (p.cam.global_position - _bu - Vector3.UP * 18.5).normalized(), "pts": [], "abertura": false}; var pos := _bu
	if s < 2.8:
		var q := s / 2.8; pos += (Vector3.UP * 62.0 - dir * 88.0) * pow(1.0 - q, 1.6); c.vel = (dir * 88.0 + Vector3.DOWN * 62.0) * 0.45; _asa -= dt
		if _asa <= 0: _asa = 0.9; Som.tocar("urutau_asas", pos)
	elif s < 3.7: c.acao = "pousa"; c.k = (s - 2.8) / 0.9
	elif s < 5.4:
		c.acao = "tronco"; c.k = 0.5
		if s > 3.9 and _uma("c"): Som.tocar("urutau_canto", _bu + Vector3.UP * 18)
	else:
		c.acao = "olha"; c.k = clampf((s - 5.4) / 6.0, 0, 1)
		if _uma("o"): m.evento("olha")
	c.pos = pos; m.global_transform = Transform3D(Basis.looking_at(dir), pos); _anima(m, c, dt); var perto := _suave(clampf((s - 3.4) / 4.8, 0, 1)); var f := _chao(Mapa.FLORES[1], 0.0); var o := (f + Vector3(15, 6.5, 21)).lerp(f + Vector3(9.5, 18.0, -5.5), perto)
	_cam(o, _bu.lerp(pos, 0.6 if s < 2.8 else 0.0) + Vector3.UP * lerpf(13.0, 19.3, perto), lerpf(54.0, 44.0, perto))
func _p_ultimo(s: float, k: float, dt: float) -> void: # sobrou um
	if _uma("q"): p._musica(""); _ab = [0.0, 0.0, 0.0, 0.0, 0.0]; _prog = 0.0; _h.ver = true
	_viva[5] = 0.0; _am = 0.0; _expo = 0.80; if s > 2.6 and _uma("z"): _aceso = true; Som.tocar("acende"); p.heroi.evento("acende"); p.clima.clarao(_hp, Color(1, 0.7, 0.34), 0.7)
	if s > 3.2 and _uma("mu"): p._musica("voo")
	_brilho = move_toward(_brilho, 1.0 if _aceso else 0.0, dt * 1.1); var a := lerpf(0.55, -1.45, _suave(clampf((s - 2.0) / 8.0, 0, 1))); var r := lerpf(3.3, 4.3, _suave(k)); _cam(_hp + Vector3(sin(a) * r, 0.55 + 0.35 * k, -cos(a) * r), _hp + Vector3(0, -0.30, 0), 40.0)
func _p_missao(s: float, _k: float, dt: float) -> void: # a Árvore-Mãe, e daí direto para as costas do herói
	_h.ver = true; _brilho = 1.0; _aceso = true; _sem_corte = true; _veu.color = Color(Color.BLACK, maxf(1.0 - smoothstep(0.0, 0.45, _t), smoothstep(4.8, 5.2, _t) * (1.0 - smoothstep(5.2, 5.8, _t))))
	if s < 5.2: var u := _suave(s / 5.2); _seiva = 1.0; _cam(_chao(Vector2(-24, 92), lerpf(15.0, 24.0, u)), Vector3(0, lerpf(18.0, 88.0, u), 0), 64.0)
	else:
		_seiva = 0.0
		if _uma("j"): p.mata.ja(false); p.cam.aponta(Vector3(0.25, -0.02, -1).normalized()); p.cam.corta(_hp + Vector3(0, 2, 6)); p.cam.fov = 50.0
		_hd = _hd.slerp(p.cam.frente(), 1.0 - exp(-dt * 4.0)); p.cam.segue(_hp, Vector3.ZERO, 0.0, 0.0, 0.0, dt)
func _aplica(dt: float) -> void:
	_h.pos = _hp; _h.dir = _hd; _h.aceso = _aceso; _h.brilho = _brilho; super(dt); if String(planos[_i][0]) == "missao": for x: SementeModelo in p._sem: x.mostrar(true, _hp, minf(dt, 0.05))
func _aplica_mais(_dt: float) -> void: _luzes()
