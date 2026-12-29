class_name CenaVigia
extends Cena
## Cada vigilante se apresenta antes da luta, em menos de quinze segundos: o lugar, o bicho de perto, e o tamanho dele diante do herói.
## Textos: data/noite.json, chave `vigias` (uma lista por plano). Ensaiar: --cena=vigia (na mata, --vigia=louva|lacraia|urutau; nas terras, o dono dela).
const LONGE := {"louva": 19.0, "lacraia": 21.0, "breu": 34.0}
var tipo := "louva"; var _p0 := Vector3.ZERO; var _c0 := {}; var _o := Vector3.ZERO; var I := Vector3.BACK; var L := Vector3.RIGHT; var _m: ChefeModelo; var _luz: OmniLight3D; var _gi := 0.0; var _pj: Array = []
func _prepara() -> void:
	planos = [["ronda", 4.4], ["perto", 4.6], ["frente", 3.4]]; textos = (p.dados.vigias[tipo] as Array).duplicate(true); var n: Noite = p.n; _p0 = n.h.pos; _c0 = n.chefe; _m = p._chefes[tipo]; _o = n.arena(0.0) if n is Fase else (_c0.pos as Vector3); _o.y = Mapa.altura(_o.x, _o.z)
	I = Vector3(_p0.x - _o.x, 0, _p0.z - _o.z); I = I.normalized() if I.length() > 1.0 else Vector3.BACK; I = _linha_livre(I); L = I.cross(Vector3.UP).normalized(); _am = 0.45; _prog = n.progresso(); for i in _ab.size(): _ab[i] = n.abert[i]
	_h.pos = _p0; _h.dir = -I; _h.ver = true; _gi = _lado_livre(); p._musica("vigia"); if tipo == "breu": p.clima.apagao(0.55)
	_luz = OmniLight3D.new(); _luz.light_color = {"teiu": Color(1.0, 0.70, 0.36), "sapo": Color(0.66, 1.0, 0.62), "aranha": Color(0.62, 0.70, 1.0), "mariposa": Color(0.66, 0.78, 1.0)}.get(tipo, Color(0.62, 0.82, 1.0)); _luz.omni_range = 34.0; _luz.omni_attenuation = 0.9; _luz.light_volumetric_fog_energy = 0.3; _luz.light_energy = 0.0; _ator(_luz)
## nenhuma passa de quinze segundos: as falas mandam nos dois primeiros planos, e o último cede o que sobrar
func _cabe_a_voz() -> void:
	super(); for i in 2: planos[i][1] = maxf([4.4, 4.6][i], float(planos[i][1]) - 0.5)
	planos[2][1] = clampf(14.8 - float(planos[0][1]) - float(planos[1][1]), 2.4, 3.4)
## de onde o herói olha: o mais perto de onde ele está, sem tronco, cogumelo nem flor entre os dois
func _linha_livre(d: Vector3) -> Vector3:
	var r: float = 31.0 if tipo == "urutau" else LONGE.get(tipo, 26.0); var alto := 16.0 if tipo == "urutau" else 5.5; var melhor := d; var nota := 1e9; var flor := Vector3(9999, 0, 0)
	if not p.n is Fase and p.n.flor >= 0: flor = Vector3(Mapa.FLORES[p.n.flor].x, 0, Mapa.FLORES[p.n.flor].y)
	for i in 21:
		var a := (i + 1) / 2 * 0.26 * (1.0 if i % 2 else -1.0); var v := d.rotated(Vector3.UP, a); var c := absf(a) * 1.4
		var de := _o + v * (r + 5.0) + Vector3.UP * (10.5 if tipo == "urutau" else 7.0); var ate := _o + v * 7.0 + Vector3.UP * alto
		for k in 15: c += minf((Mapa.colide(de.lerp(ate, k / 14.0), 2.4)[1] as Vector3).length(), 1.0) * 2.0
		var perto := Geometry3D.get_closest_point_to_segment(flor, Vector3(_o.x, 0, _o.z), Vector3(_o.x, 0, _o.z) + v * (r + 6.0)); if perto.distance_to(flor) < 8.0: c += 6.0
		c += (Mapa.colide(_o + v * r + Vector3.UP * 6.0, 2.5)[1] as Vector3).length() * 3.0
		if c < nota: nota = c; melhor = v
	return melhor
## para que lado a câmera anda sem entrar em nada
func _lado_livre() -> float:
	var nota := [0.0, 0.0]
	for i in 2: for a in 6: for r: float in [9.0, 14.0, 20.0]: var q := _o + I.rotated(Vector3.UP, (0.15 + a * 0.2) * (1.0 if i == 0 else -1.0)) * r + Vector3.UP * 4.0; nota[i] += (Mapa.colide(q, 1.2)[1] as Vector3).length() + (0.0 if Mapa.ve(q, _o + Vector3.UP * 6.0) else 1.0)
	return 1.0 if nota[0] <= nota[1] else -1.0
func _volta(a: float) -> Vector3: return I.rotated(Vector3.UP, a * _gi)
func _estado(acao: String, k: float, mais := {}) -> Dictionary:
	var c := {"tipo": tipo, "acao": acao, "k": clampf(k, 0, 1), "t": _tt, "dur": 4.0, "pos": _o, "dir": I, "olhar": I, "vida": 1.0, "vida_max": 1.0, "fase": 1, "vel": Vector3.ZERO, "alvo": p.cam.global_position, "abertura": false, "pts": [], "cima": Vector3.UP, "ponta": _o, "solta": [], "cauda": true, "ancora": _o, "luz": 0.6, "roubo": 0.3, "dano_t": 0.0, "passo": "", "garra": 1, "foco": _o + I * 10.0 + Vector3.UP * 8.0, "modo": 0, "brasa": 0.0}
	c.merge(mais, true); return c
func _mostra(c: Dictionary, dt: float) -> void:
	_m.visible = true
	if p.n is Fase: _m.visible = p._terras.posa(_m, c, c.pos)
	elif tipo == "lacraia": _m.global_transform = Transform3D.IDENTITY
	else: _m.global_transform = Transform3D(Basis.looking_at(c.dir), c.pos)
	_anima(_m, c, dt)
	if _m.get_meta("acao", "") != c.acao: _m.set_meta("acao", c.acao); _m.evento(c.acao)
## a cadeia da lacraia: um S que passa rente ao chão
func _cadeia(f: float) -> Array:
	var r: Array = []
	for i in 26: var u := f - i * 1.05; var q := _o + L * _gi * (u - 6.0) + I * (4.0 + sin(u * 0.33) * 4.2); q.y = Mapa.altura(q.x, q.z) + 1.35 + 0.25 * sin(u * 1.1); r.append(q)
	return r
func _teiu(u: float, ergue := 0.0) -> Array:
	var r: Array = []
	for i in 16: var q := _o + L * _gi * (u - i * Fase.ELO) + I * sin(u * 0.22 - i * 0.55) * 0.9; q.y = Mapa.altura(q.x, q.z) + Fase.ALTO_TEIU[i] + (ergue * (1.6 - i * 0.6) if i < 3 else 0.0); r.append(q)
	return r
func _estala(q: String, som: String, onde: Vector3, treme := 0.0) -> void: if _uma(q): Som.tocar(som, onde); _treme_v = maxf(_treme_v, treme)

# ---------------------------------------------------------------- os três planos
func _p_ronda(s: float, k: float, dt: float) -> void: # a câmera chega baixa, pelo lugar dele
	var e := _suave(k); _h.ver = false; _luz.global_position = _o - I * 9.0 + Vector3.UP * 12.0; _luz.light_energy = 3.5
	match tipo:
		"louva": _mostra(_estado("anda", 0.5, {"dir": (I * 0.5 + L * _gi).normalized(), "vel": L * _gi * 1.4, "pos": _no_chao(_o + L * _gi * lerpf(-5.0, -1.0, k))}), dt); _estala("a", "louva_asas", _o); _cam(_o + _volta(lerpf(0.9, 0.55, e)) * lerpf(19.0, 14.5, e) + Vector3.UP * lerpf(1.3, 2.4, e), _o + L * _gi * lerpf(-5.0, -1.0, k) + Vector3.UP * lerpf(4.4, 6.2, e), 48.0)
		"lacraia": Som.tocar("lacraia_corre", _o); _mostra(_estado("corre", 0.5, {"pts": _cadeia(lerpf(2.0, 24.0, k)), "pos": _o}), dt); _cam(_no_chao(_o + I * 19.0 + L * _gi * lerpf(2.0, 7.0, e), 2.6), _o + I * 4.0 + L * _gi * lerpf(-3.0, 11.0, k) + Vector3.UP * 1.6, 48.0)
		"urutau":
			_luz.global_position = _o + _volta(-0.7) * 22.0 + Vector3.UP * 24.0; _luz.omni_range = 60.0; _luz.light_energy = 9.0; _mostra(_estado("tronco", 0.5), dt); _estala("c", "urutau_canto", _o + Vector3.UP * 20.0); _cam(_o + _volta(lerpf(0.75, 0.40, e)) * lerpf(40.0, 30.0, e) + Vector3.UP * lerpf(4.0, 13.0, e), _o + Vector3.UP * lerpf(7.0, 17.0, e), 46.0)
		"sapo": _mostra(_estado("nada", k, {"pos": _o + L * _gi * lerpf(11.0, -4.0, e), "dir": (-L * _gi * 0.75 + I * 0.65).normalized(), "vel": -L * _gi * 3.6}), dt); if s > 1.6: _estala("b", "bolhas", _o)
		"teiu": Som.tocar("teiu_corre", _o); _mostra(_estado("corre", k, {"pts": _teiu(lerpf(2.0, 26.0, k)), "pos": _o + L * _gi * lerpf(2.0, 26.0, k), "dir": L * _gi, "vel": L * _gi * 5.5}), dt); _cam(_no_chao(_o + I * 16.0 + L * _gi * 12.0, lerpf(1.6, 2.4, e)), _o + L * _gi * lerpf(-2.0, 21.0, k) + Vector3.UP * 3.6, 50.0)
		"aranha": var y := Mapa.teto(_o.x, _o.z); _mostra(_estado("fio", k, {"pos": Vector3(_o.x, lerpf(y - 8.0, _o.y + 21.0, e), _o.z), "dir": _volta(0.4), "ancora": Vector3(_o.x, y, _o.z), "luz": lerpf(0.25, 0.9, e)}), dt); _estala("f", "aranha_fio", _o + Vector3.UP * 20.0); _luz.global_position = _o + _volta(-0.9) * 15.0 + Vector3.UP * 26.0; _luz.light_energy = 6.0; _cam(_o + _volta(0.35) * 17.0 + Vector3.UP * lerpf(4.0, 7.5, e), Vector3(_o.x, lerpf(y - 12.0, _o.y + 19.5, e), _o.z), 56.0)
		"mariposa": var az := _lua(); var tr := az.cross(Vector3.UP).normalized(); var q := _o + Vector3(az.x, 0, az.z).normalized() * 52.0 + tr * lerpf(-30.0, 4.0, e) + Vector3.UP * lerpf(10.0, 24.0, e); _estala("m", "mariposa_canto", q); _mostra(_estado("paira", k, {"pos": q, "dir": (tr * 0.8 - az * 0.6).normalized(), "vel": tr * 8.0}), dt); _cam(_o + Vector3(az.x, 0, az.z).normalized() * 6.0 + Vector3.UP * 5.0, q.lerp(_o + az * 60.0, 0.3), 50.0)
		"breu": var luz := 0.05 + 0.8 * exp(-pow((s - 2.5) / 0.55, 2.0)); Som.tocar("breu_passos", _o); _mostra(_estado("anda", 0.5, {"pos": _no_chao(_o + L * _gi * lerpf(12.0, -2.0, k)), "dir": (-L * _gi * 0.8 + I * 0.6).normalized(), "vel": -L * _gi * 3.4, "luz": luz, "foco": _o + I * 14.0 + L * _gi * lerpf(12.0, -12.0, k) + Vector3.UP * 9.0}), dt); _luz.light_energy = 0.0; _cam(_o + I * 40.0 - L * _gi * 3.0 + Vector3.UP * lerpf(2.2, 4.4, e), _o + L * _gi * lerpf(8.0, -2.0, k) + Vector3.UP * 7.0, 48.0)
	if tipo == "sapo": _cam(_o + I * 21.0 + L * _gi * lerpf(5.0, 1.0, e) + Vector3.UP * lerpf(1.1, 2.0, e), _o + L * _gi * lerpf(11.0, -4.0, e) + Vector3.UP * 2.0, 42.0)
func _p_perto(s: float, k: float, dt: float) -> void: # o rosto, e o gesto que ele tem de pior
	if tipo == "mariposa" and _uma("sai"): _o += L * _gi * 26.0 # a flor da lua fica no meio da arena
	_estala("golpe1", "vigia_golpe", Vector3.INF, 0.15)
	var e := _suave(k); _h.ver = false; _luz.global_position = _o + _volta(-0.7) * 12.0 + Vector3.UP * 11.0; _luz.light_energy = 4.5; var cab := _o + Vector3.UP * 7.0
	match tipo:
		"louva": _mostra(_estado("asas" if s > 1.7 else "anda", clampf((s - 1.7) / 5.0, 0.0, 0.6), {"dir": _volta(0.12)}), dt); if s > 1.8: _estala("a", "louva_asas", cab, 0.25)
		"urutau":
			_mostra(_estado("tronco" if s < 1.3 else "olha", clampf((s - 1.3) / 5.0, 0, 1), {"olhar": (p.cam.global_position - _o - Vector3.UP * 18.5).normalized()}), dt); if s > 1.3: _estala("o", "urutau_abre", _o + Vector3.UP * 18.0, 0.2)
			_luz.global_position = _o + _volta(-0.6) * 17.0 + Vector3.UP * 23.0; _cam(_o + _volta(lerpf(0.34, 0.10, e)) * lerpf(21.0, 16.5, e) + Vector3.UP * lerpf(17.0, 19.6, e), _o + Vector3.UP * 20.4 + I * 3.0, 46.0)
		"sapo": _mostra(_estado("coaxa" if s > 1.2 else "espera", clampf((s - 1.2) / 5.2, 0, 0.52), {"dir": _volta(0.25)}), dt); if s > 1.3: _estala("e", "sapo_enche", cab, 0.15)
		"teiu": var u := lerpf(9.0, 10.5, e); var pts := _teiu(u, _entre(0.8, 2.2, s)); _mostra(_estado("bote", 0.30 + 0.20 * _entre(1.8, 2.6, s) if s > 1.0 else 0.05, {"pts": pts, "pos": pts[0], "dir": L * _gi}), dt); if s > 1.8: _estala("r", "teiu_sopro", cab, 0.35)
		"aranha": var y := Mapa.teto(_o.x, _o.z); var ce := Vector3(_o.x, _o.y + lerpf(17.0, 15.0, e), _o.z); _mostra(_estado("fio", 0.5, {"pos": ce, "dir": _volta(lerpf(2.7, 0.35, _suave(clampf((s - 0.4) / 3.4, 0, 1)))), "ancora": Vector3(_o.x, y, _o.z), "luz": 0.75 + 0.25 * sin(s * 2.4)}), dt); if s > 2.6: _estala("e", "aranha_espia", ce, 0.15)
		"mariposa": var az := _lua(); var pl := Vector3(az.x, 0, az.z).normalized(); var q := _o + pl * lerpf(24.0, 19.0, e) + Vector3.UP * 15.0; _mostra(_estado("olhos" if s > 1.4 else "paira", clampf((s - 1.4) / 5.0, 0, 0.6), {"pos": q, "dir": -pl}), dt); if s > 1.5: _estala("o", "mariposa_olhos", q, 0.1)
		"breu": var luz := maxf(0.06, _entre(1.3, 1.7, s) * (1.0 - _entre(3.4, 4.5, s))); _mostra(_estado("apaga", clampf(s / 9.0, 0, 0.45), {"dir": _volta(0.2), "luz": luz}), dt); if s > 1.3: _estala("b", "breu_brilha", cab, 0.3)
	if tipo == "louva": _cam(_o + _volta(lerpf(0.55, 0.15, e)) * lerpf(10.5, 8.2, e) + Vector3.UP * lerpf(5.6, 7.2, e), _o + Vector3.UP * lerpf(7.4, 7.9, e) + I * 1.6, 44.0)
	elif tipo == "lacraia":
		var pts := _cadeia(24.0); for i in 6: pts[i] += (Vector3.UP * 0.95 + I * 0.35) * (6 - i) * _entre(0.6, 2.4, s)
		_mostra(_estado("bote", 0.38 * _entre(0.6, 2.6, s), {"pts": pts, "pos": pts[0], "dir": I}), dt); if s > 1.4: _estala("c", "lacraia_cospe", pts[0], 0.25)
		var a: Vector3 = pts[0]; _luz.global_position = a + I * 5.0 - L * _gi * 5.0 + Vector3.UP * 5.0; _luz.light_energy = 3.2; _cam(_no_chao(a + (I * lerpf(9.5, 7.6, e) + L * _gi * lerpf(4.5, 2.0, e)), lerpf(2.0, 3.4, e)), a + Vector3.DOWN * 0.9, 44.0)
	elif tipo == "sapo": _cam(_o + _volta(lerpf(0.65, 0.30, e)) * lerpf(20.0, 27.0, e) + Vector3.UP * lerpf(5.0, 8.5, e), _o + Vector3.UP * lerpf(7.0, 7.4, e), 46.0)
	elif tipo == "teiu": var a: Vector3 = _teiu(lerpf(9.0, 10.5, e))[0]; _luz.global_position = a + I * 7.0 + Vector3.UP * 5.0; _cam(_no_chao(a + L * _gi * lerpf(10.5, 8.6, e) + I * lerpf(6.5, 4.2, e), lerpf(2.2, 3.6, e)), a + Vector3.UP * 0.8 - L * _gi * 1.5, 44.0)
	elif tipo == "aranha": _luz.global_position = _o + _volta(-0.8) * 13.0 + Vector3.UP * 20.0; _luz.light_energy = 6.5; _cam(_o + _volta(0.3) * lerpf(25.0, 20.0, e) + Vector3.UP * lerpf(11.0, 9.0, e), _o + Vector3.UP * lerpf(18.5, 14.0, e), 50.0)
	elif tipo == "mariposa": var az := _lua(); var pl := Vector3(az.x, 0, az.z).normalized(); _luz.global_position = _o + Vector3.UP * 20.0 + pl * 4.0; _luz.light_energy = 5.0; _cam(_o + pl * lerpf(-4.0, 1.0, e) + pl.cross(Vector3.UP) * lerpf(6.0, 1.0, e) + Vector3.UP * lerpf(9.0, 12.0, e), _o + pl * 21.0 + Vector3.UP * 15.0, 58.0)
	elif tipo == "breu": _luz.light_energy = 0.0; _cam(_o + _volta(lerpf(0.50, 0.18, e)) * lerpf(31.0, 24.0, e) + Vector3.UP * lerpf(3.4, 6.4, e), _o + Vector3.UP * lerpf(7.5, 9.0, e) + I * 6.0, 46.0)
func _p_frente(s: float, k: float, dt: float) -> void: # o herói, pequeno, diante dele; a câmera acaba nas costas de quem joga
	_estala("golpe2", "vigia_golpe", Vector3.INF, 0.25)
	var e := _suave(k); _h.ver = true; var hp := _o + I * float(31.0 if tipo == "urutau" else LONGE.get(tipo, 26.0)) + Vector3.UP * (9.0 if tipo == "urutau" else 5.5); hp.y = maxf(hp.y, Mapa.altura(hp.x, hp.z) + 3.5); hp = Mapa.colide(hp, 1.2)[0]; _h.pos = hp + I * lerpf(3.0, 0.0, e); _h.dir = -I; _h.vel = -I * 3.0 * (1.0 - e); _luz.global_position = _o + Vector3.UP * 14.0 + _volta(0.8) * 10.0; _luz.light_energy = 4.0; var alto := 6.0
	match tipo:
		"louva": _mostra(_estado("golpe", clampf(s / 9.0, 0, 0.42)), dt)
		"lacraia": var pts := _cadeia(24.0); _mostra(_estado("corre", 0.5, {"pts": pts, "pos": pts[0], "dir": L * _gi}), dt); alto = 3.0
		"urutau": _mostra(_estado("grita", clampf(s / 3.4, 0, 1), {"olhar": I}), dt); _estala("g", "urutau_grito", _o + Vector3.UP * 18.0, 0.8); alto = 17.0
		"sapo": _mostra(_estado("espera", 0.5), dt); alto = 6.5; _estala("g", "sapo_coaxa", _o, 0.4)
		"teiu": _mostra(_estado("corre", 0.5, {"pts": _teiu(12.0, 1.0), "pos": _o, "dir": L * _gi}), dt); alto = 3.5
		"aranha": _mostra(_estado("danca" if s > 0.8 else "anda", 0.10, {"dir": I, "luz": 0.9}), dt); alto = 7.0; _estala("g", "golpe_chao", _o, 0.6)
		"mariposa": _mostra(_estado("paira", 0.5, {"pos": _o + Vector3.UP * 17.0 - I * 6.0, "dir": I}), dt); alto = 14.0; _estala("g", "mariposa_canto", _o, 0.2)
		"breu": _mostra(_estado("espera", 0.5, {"luz": lerpf(0.8, 0.25, e), "foco": _h.pos}), dt); alto = 7.0; _luz.light_energy = 0.0; _estala("g", "breu_risada", _o, 0.4)
	_cam((_h.pos as Vector3) + I * lerpf(3.4, 5.4, e) + L * _gi * lerpf(2.6, 0.5, e) + Vector3.UP * lerpf(0.3, 1.3, e), (_h.pos as Vector3).lerp(_o + Vector3.UP * alto, 0.55), lerpf(50.0, 62.0, e))
func _no_chao(v: Vector3, alt := 0.0) -> Vector3: v.y = Mapa.altura(v.x, v.z) + alt; return v
func _lua() -> Vector3: return p.clima.lua_dir() if p.clima.has_method("lua_dir") else Vector3(0.3, 0.3, -1).normalized()
func desmonta() -> void:
	super(); if p.n != null: p.n.h.pos = _p0
	_m.visible = false; _m.set_meta("acao", ""); p._limpa_bichos()
