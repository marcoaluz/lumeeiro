class_name Epilogo
extends Cena
## O final: o último golpe no Cerne, a despedida da família, a luz subindo pela Árvore, a manhã na Copa, o reino dos vaga-lumes, a estátua e o Besouro Rei em casa.
## Atravessa três terras; a troca acontece atrás do véu. Textos: data/noite.json, chave `epilogo`.
const PLANOS := [["clarao", 12.0], ["adeus", 25.0], ["seiva", 9.0], ["leva_copa", 0.6], ["manha", 11.5], ["leva_mata", 0.6], ["mata", 13.0], ["estatua", 18.0], ["ovo", 20.0], ["nome", 9.0]]
const CLARO := Color(1.0, 0.93, 0.76)
var _pi: VagalumeModelo; var _br: ChefeModelo; var _luz: OmniLight3D; var _q := Vector3.ZERO; var _h0 := Vector3.ZERO; var _bp := Vector3.ZERO; var _bd := Vector3.FORWARD; var _mae := 0.0; var _dia := 0.0; var _sv := 0.0; var _povo: Array[Dictionary] = []; var _est: Estatua; var _ovo: Node3D; var _filho: BesouroPovo; var _titulo: Label; var _c := Vector3.ZERO; var _b := Abertura.base(); var _onde := "cerne"; var _apg := 0.0; var _va := 0.0; var _fam := {}
func _fecha() -> bool: return false
func _prepara() -> void:
	planos = PLANOS; pula_ok = true; textos = []; for x: Array in PLANOS: textos.append(p.dados.epilogo.get(x[0], []))
	p.heroi.forma({"rei": 1.0, "ja": true}); _br = p._chefes.get("breu"); if _br == null: _br = ChefeModelo.criar("breu"); _ator(_br)
	_pi = VagalumeModelo.new(); _ator(_pi); _pi.montar(); _luz = OmniLight3D.new(); _luz.light_color = Color(1.0, 0.86, 0.55); _luz.omni_range = 70.0; _luz.omni_attenuation = 0.8; _luz.light_energy = 0.0; _ator(_luz)
	var n: Noite = p.n; _h0 = n.h.pos; _h.pos = _h0; _h.ver = true; _h.dir = Vector3(n.h.mira.x, 0, n.h.mira.z).normalized(); _bp = n.chefe.pos if n.chefe != null else n.arena(0.0); _bd = n.chefe.dir if n.chefe != null else -_h.dir; _q = Mapa.colide(_chao(Vector2(_h0.x, _h0.z).limit_length(30.0), 0.55), 0.5)[0]; _q.y = Mapa.altura(_q.x, _q.z) + HeroiModelo.DEITA; _ab.fill(1.0); _prog = 1.0; _cor_veu = CLARO; _veu.color = CLARO
func _aplica_mais(_dt: float) -> void:
	p.heroi.forma({"rei": 1.0, "ja": true}) # trocar de terra devolve a casca comum
	match _onde:
		"cerne": p.mata.seiva(_sv); p.mata.gaiola(1.0, 0.0); p.clima.apagao(_apg)
		"copa": p.mata.flor_mae(_mae); p.clima.amanhecer(_dia)
		"mata": _luzes()

# ---------------------------------------------------------------- no Cerne
func _p_clarao(s: float, k: float, dt: float) -> void: # branco; depois, devagar, ele se desfaz
	_sem_corte = true; _veu.color = Color(CLARO, maxf(1.0 - _entre(0.6, 4.2, s), _entre(12.4, 13.0, s))); _expo = lerpf(1.5, 1.0, _entre(1.0, 6.0, s)); _am = 0.0; _luz.global_position = _h0 + Vector3.UP * 1.5; _luz.light_energy = lerpf(22.0, 2.0, _entre(0.5, 9.0, s)); _sv = 0.06
	_h.mais = {"queima": 0.5 * (1.0 - _entre(1.0, 5.0, s))}; _h.pos = _h0 + Vector3.UP * 0.6 * sin(s * 0.8); _h.dir = (Vector3(_bp.x - _h0.x, 0, _bp.z - _h0.z)).normalized() if Vector2(_bp.x - _h0.x, _bp.z - _h0.z).length() > 1.0 else _h.dir
	_mostra_breu(_br, _breu("morre", clampf((s - 1.2) / 10.6, 0, 1), _bp, _bd, 1.0, _h0), dt); if s > 1.6 and _uma("m"): Som.tocar("breu_morre", _bp)
	_pi.visible = false; var d: Vector3 = _h.dir; var c := d.cross(Vector3.UP); _apg = 0.55 * _entre(5.0, 12.0, s); _prog = 1.0 - 0.8 * _entre(5.0, 12.0, s); _ab.fill(1.0 - _entre(5.0, 11.0, s)); _cam(_h0 - d * lerpf(6.0, 9.0, k) - c * lerpf(3.0, 4.6, k) + Vector3.UP * lerpf(2.4, 5.0, k), _h0.lerp(_bp + Vector3.UP * 4.0, 0.45), 56.0)
func _p_adeus(s: float, k: float, dt: float) -> void: # ele pousa, vivo; a família se despede, e a mãe apaga a lanterna
	_cor_veu = Color(0.02, 0.018, 0.012); _mostra_breu(_br, _breu("morre", 1.0, _bp, _bd, 0.0, _h0), dt); _am = 0.0; _expo = 1.0; _apg = lerpf(0.55, 0.42, _entre(0.0, 6.0, s)); _prog = 0.35; _ab.fill(0.0); _sv = 0.10; var u := _suave(clampf(s / 5.0, 0, 1)); var fr := Vector3(_h.dir.x, 0, _h.dir.z).normalized(); var chao := _q + Vector3.UP * 0.55; _h.pos = (_q + Vector3.UP * 8.0).lerp(chao, u); _h.vel = Vector3.DOWN * 1.6 * (1.0 - u); _h.mais = {"vida": 1.0}; _h.brilho = lerpf(0.8, 0.40, _entre(1.0, 6.0, s)); _h.aceso = true; var lado := fr.cross(Vector3.UP)
	if _fam.is_empty():
		for x: Array in [["pai", 0.50, 3.0], ["mae", -0.05, 2.7], ["irma", -0.62, 3.0], ["filhote", -0.36, 2.2], ["irmao", 0.92, 3.3]]: var b := BesouroPovo.criar(x[0]); _ator(b); var v: Vector3 = _q + fr.rotated(Vector3.UP, x[1]) * float(x[2]); _fam[x[0]] = {"b": b, "pos": _chao(Vector2(v.x, v.z), 0.0)}
	var ap: float = textos[_i][4][0] + 0.8; var ma: float = textos[_i][2][0]; var vai := {"irmao": ap - 7.4, "irma": ap - 6.2, "filhote": ap - 5.2, "pai": ap - 3.6, "mae": ap + 0.8} # `ap`: a mãe apaga a lanterna quando a voz conta; `ma`: chega perto quando fala dela
	for nome: String in _fam:
		var x: Dictionary = _fam[nome]; var b: BesouroPovo = x.b; var some := _entre(float(vai[nome]), float(vai[nome]) + 2.6, s); var pos: Vector3 = (x.pos as Vector3) + Vector3.UP * 3.0 * some * some; if nome == "mae": pos = (x.pos as Vector3).lerp(Vector3(_q.x, x.pos.y, _q.z), 0.40 * _suave(clampf((s - ma) / 3.0, 0, 1))) + Vector3.UP * 2.0 * some * some
		b.alma(_entre(2.0, 4.6, s) * (1.0 - some)); if not b.visible: continue
		var br := 1.0 if nome != "mae" else 1.0 - _entre(ap - 0.1, ap + 0.8, s); var olha: Vector3 = _h.pos; if nome == "pai" and s > 6.0 and s < 9.4: olha += Vector3.DOWN * 3.0 * sin((s - 6.0) / 3.4 * PI) # o pai só abaixa a cabeça
		_poe(b, pos, Vector3(_q.x - pos.x, 0, _q.z - pos.z)); _anima(b, {"vel": Vector3.ZERO, "brilho": br, "caido": 0.0, "t": _tt, "humor": "voa" if some > 0.02 else "anda", "olhar": olha}, dt); if some > 0.05 and _uma("s" + nome): Som.tocar("lanterna_colonia_%d" % (1 + absi(nome.hash()) % 3), pos, -4.0)
	if s > ap and _uma("ap"): Som.tocar("apaga", _q)
	var pq: Vector3 = (_h.pos as Vector3) + lado * 1.7 + Vector3.UP * (1.15 + sin(s * 1.7) * 0.10) - fr * 0.1; _mostra_pisco(_pi, pq, fr - lado * 0.3, Vector3.ZERO, 0.7, "olha" if s > 4.0 else "voa", dt)
	_luz.global_position = _q + fr * 1.6 + Vector3.UP * 2.6; _luz.omni_range = 14.0; _luz.light_energy = 1.7 - 0.9 * _entre(ap - 6.5, ap + 2.5, s); var a := lerpf(2.45, 1.55, _suave(k)); var perto := _suave(clampf((s - ma + 1.1) / 4.5, 0, 1)) * (1.0 - _suave(clampf((s - ap + 0.5) / 4.5, 0, 1)))
	_cam(_q + fr.rotated(Vector3.UP, a) * lerpf(5.8, 3.9, perto) + Vector3.UP * lerpf(2.0, 1.15, perto), _q + fr * lerpf(1.2, 1.0, perto) + Vector3.UP * lerpf(0.75, 0.55, perto), lerpf(48.0, 42.0, perto))
func _p_seiva(s: float, k: float, dt: float) -> void: # a luz sai dele, corre pela madeira e sobe
	if _uma("m"): p._musica("epilogo"); Som.tocar("floresce", _q)
	_cor_veu = CLARO; _sem_corte = true; _veu.color = Color(CLARO if s > 1.0 else Color(0.02, 0.018, 0.012), maxf(1.0 - _entre(0.0, 0.5, s), _entre(7.4, 8.9, s))); _sv = _suave(clampf(s / 6.6, 0, 1)); _expo = 1.0 + 0.15 * k; _apg = 0.80 * (1.0 - _entre(0.3, 3.0, s)); _prog = _entre(0.5, 4.0, s); _ab.fill(_entre(2.0, 4.5, s)); _h.mais = {"queima": 0.35 * _entre(0.0, 1.6, s) * (1.0 - _entre(2.0, 6.0, s)), "nova": maxf(0.0, 1.0 - absf(s - 1.2) / 0.8)}; _h.brilho = 1.0; _h.pos = _q + Vector3.UP * lerpf(0.55, 1.5, _suave(clampf(s / 3.0, 0, 1))); _h.vel = Vector3.ZERO
	_luz.omni_range = 60.0; _luz.global_position = _q + Vector3.UP * (3.0 + 50.0 * _sv); _luz.light_energy = 6.0 * _sv; var fr := Vector3(_h.dir.x, 0, _h.dir.z).normalized(); _mostra_pisco(_pi, _q + fr.cross(Vector3.UP) * 0.95 + fr * 0.4 + Vector3.UP * 1.3, Vector3(0.1, 0.5, -0.5), Vector3.ZERO, 0.6, "olha", dt)
	var o := _q - fr * lerpf(9.0, 15.0, k) + Vector3.UP * lerpf(5.0, 9.0, _suave(k)); _cam(o, _q + Vector3.UP * lerpf(-1.0, 40.0, _suave(clampf((s - 3.4) / 5.0, 0, 1))) + fr * 7.0, lerpf(56.0, 72.0, _suave(k)))

# ---------------------------------------------------------------- trocas de terra, atrás do véu
func _p_leva_copa(_s: float, _k: float, _dt: float) -> void: _leva(Mapa.COPA, "copa")
func _p_leva_mata(_s: float, _k: float, _dt: float) -> void: _leva(Mapa.MATA, "mata")
func _leva(m: int, nome: String) -> void:
	_sem_corte = true; _veu.color = CLARO
	if _br != null: _br.visible = false # o corpo dele fica no Cerne
	if _uma("l"): _pi.visible = false; _h.ver = false; _luz.light_energy = 0.0; if _br != null and not _br in _atores: _br = null
	if _onde != nome: _onde = nome; _troca(m)
func _troca(m: int) -> void:
	await p._monta_terra(m); _ab.resize(Mapa.FLORES.size()); _ab.fill(1.0); _prog = 1.0; _am = 0.0; _t = 99.0
	if m == Mapa.COPA: p.clima.amanhecer(0.0)
	else: _monta_reino()

# ---------------------------------------------------------------- a manhã, na Copa
func _p_manha(s: float, k: float, _dt: float) -> void:
	_cor_veu = CLARO; _mae = lerpf(0.28, 1.0, _entre(0.0, 5.5, s)); _dia = _entre(0.4, 10.5, s) * 0.96; if s > 0.6 and _uma("f"): Som.tocar("flor_mae_abre")
	var o := _chao(Mapa.ARENA, 0.0); var e := _suave(k); var sd := Clima.SOL_AZ.rotated(Vector3.UP, lerpf(-0.75, 0.10, e)); _cam(o - sd * lerpf(22.0, 40.0, e) + Vector3.UP * lerpf(8.0, 13.0, e), o + Vector3.UP * lerpf(8.0, 12.0, e) + sd * 40.0 * e, lerpf(58.0, 60.0, e))

# ---------------------------------------------------------------- o reino dos vaga-lumes, na mata
func _monta_reino() -> void:
	_monta_luzes(Abertura.COLONIA); _c = _chao(Abertura.COLONIA, 0.0); p.mata.ja(true); p.clima.progresso(1.0); p.clima.flores(_ab); p.clima.ja(); if p.mar != null: p.mar.mostrar(false, false, 0.016)
	_est = Estatua.new(); _ator(_est); _est.global_transform = Transform3D(_b, _c); _clareira(Abertura.COLONIA, 16.0, 2.0); _va = _vista(_c + Vector3.UP * 9.0); _est.chao = func(x: float, z: float) -> float: return Mapa.altura(x, z)
	_est.montar(); _est.acende(0.0); _est.floresce(1.0)
	_ovo = BesouroPovo.ovo(); _ator(_ovo); var ov: Vector3 = _b * Vector3(0.9, 0, 9.8); _ovo.global_transform = Transform3D(_b, _chao(Abertura.COLONIA + Vector2(ov.x, ov.z), 0.0)); _filho = BesouroPovo.criar("filhote"); _ator(_filho); _filho.com_luz = true; _filho.visible = false
## de que lado a estátua aparece sem nada na frente: o ângulo mais perto do caminho
func _vista(alvo: Vector3) -> float:
	var melhor := 0.0; var nota := -1
	for i in 25:
		var a := (i + 1) / 2 * 0.07 * (1.0 if i % 2 == 0 else -1.0); var n := 0
		for r: float in [16.0, 22.0, 29.0, 36.0, 44.0]: for y: float in [6.0, 12.0]:
			var o := _c + (_b * Vector3.BACK).rotated(Vector3.UP, a) * r + Vector3.UP * y; if Mapa.ve(o, alvo) and Mapa.ve(o, _c + Vector3.UP * 5.0) and (Mapa.colide(o, 2.0)[1] as Vector3).length() < 0.01: n += 1
		if n > nota: nota = n; melhor = a
	print("VISTA ", melhor, " nota ", nota); return melhor
func _p_mata(s: float, k: float, _dt: float) -> void: # a mata inteira acesa, e o caminho até a clareira
	_cor_veu = Color.BLACK; _sem_corte = true; _veu.color = Color(CLARO, 1.0 - _entre(0.0, 1.6, s)) if s < 6.0 else Color(Color.BLACK, _entre(12.5, 13.0, s)); _est.acende(0.0); _expo = 0.95
	if s < 6.2: var u := _suave(s / 6.4); var f := Mapa.FLORES[4]; var d := (Mapa.INICIO - f).normalized(); _cam(_chao(f + d * lerpf(60.0, 38.0, u) + d.orthogonal() * lerpf(12.0, -4.0, u), 0.0) + Vector3.UP * lerpf(26.0, 13.0, u), _chao(f, lerpf(14.0, 9.0, u)), 54.0)
	else:
		if _uma("cl"): _clareira(Abertura.COLONIA, 46.0, 1.0)
		var u := _suave((s - 6.2) / 6.8); var r := lerpf(44.0, 29.0, u); _cam(_c + (_b * Vector3.BACK).rotated(Vector3.UP, _va + lerpf(0.10, 0.0, u)) * r + Vector3.UP * lerpf(13.0, 7.5, u), _c + Vector3.UP * lerpf(9.0, 6.6, u), 48.0)
func _p_estatua(s: float, k: float, dt: float) -> void: # o rei em pessoa acende a lanterna da estátua; o Pisco olha
	if _uma("cl"): _clareira(Abertura.COLONIA, 26.0, 2.0)
	_expo = 0.95; var ac := _entre(11.4, 14.6, s); _est.acende(ac); _est.floresce(1.0); var lant := _c + _b * Vector3(0, 8.6, 1.6); var u := _suave(clampf((s - 3.6) / 7.0, 0, 1)); var de := _c + _b * Vector3(7.5, 0.4, 13.0); var q := de.lerp(lant + _b * Vector3(1.7, 0.2, 1.2), u) + Vector3(sin(s * 1.3) * 0.5, sin(s * 2.1) * 0.25 + sin(u * PI) * 1.5, 0) * (1.0 if u < 0.98 else 0.3); var olha := lant - q
	_h.ver = true; _h.aceso = true; _h.pos = q; _h.dir = Vector3(olha.x, clampf(olha.y, -1.5, 1.5), olha.z).normalized(); _h.vel = olha.normalized() * 3.0 * (1.0 - u); _h.brilho = lerpf(0.8, 1.0, _entre(10.8, 11.6, s)); _h.mais = {"vida": 1.0, "nova": maxf(0.0, 1.0 - absf(s - 11.5) / 0.7)}; if s > 11.4 and _uma("a"): Som.tocar("estatua_acende", lant); _pi.evento("alegre"); p.clima.clarao(lant, Color(1, 0.78, 0.4), 1.4); p.fx.solta("melhoria", lant)
	var pq := q + _b * Vector3(1.7, -0.5 + sin(s * 1.6) * 0.2, 0.9); _mostra_pisco(_pi, pq, lant - pq, _h.vel, 0.9, "voa" if u < 0.98 else "olha", dt)
	if s > 5.4 and _uma("v"): Som.tocar("pisco_voz_2", q)
	var e := _suave(k); _cam(_c + _b * Vector3(lerpf(-6.5, 4.6, e), lerpf(1.8, 6.2, e), lerpf(20.0, 15.5, e)), _c + _b * Vector3(0, lerpf(6.4, 7.8, e), 0), lerpf(50.0, 48.0, e))
func _p_ovo(s: float, k: float, dt: float) -> void: # o ovo racha; o filhote sai, olha para cima, e a lanterna dele pega
	_est.acende(1.0); _expo = 0.95; var o := _ovo.global_position; var kk := 0.5 * _entre(1.2, 4.6, s) + 0.5 * _entre(4.6, 6.6, s); _ovo.mostrar(kk, 0.4 + 0.6 * _entre(0.4, 3.0, s), dt); for i in 3: if s > 1.4 + i * 1.1 and _uma("r%d" % i): Som.tocar("muda_racha", o, -8.0, 1.5 + 0.1 * i)
	var ac := _entre(13.4, 14.8, s); var pos := o + Vector3.UP * 0.32; var ca: Vector3 = _b * Vector3(0.42, 0, 1.0).normalized(); var casa := Vector3(_c.x - o.x, 0, _c.z - o.z).normalized(); var dir := ca; var hum := "olha"; var alto := _c + Vector3.UP * 9.0
	if s > 6.2: var a := _suave(clampf((s - 6.6) / 3.2, 0, 1)); pos = (o + Vector3.UP * 0.32).lerp(_chao(Vector2(o.x, o.z) + Vector2(ca.x, ca.z) * 1.9, 0.0), a); hum = "anda" if a > 0.02 and a < 0.98 else "olha" # sai do ovo na direção de quem vê
	dir = ca.slerp(casa, _entre(9.8, 11.0, s) * (1.0 - _entre(12.6, 13.4, s) * 0.62)).normalized() # vira para a estátua, e volta de lado
	if s > 13.2: hum = "acende"
	if s > 15.8: var v := _suave(clampf((s - 15.8) / 4.2, 0, 1)); pos += Vector3(casa.x * 2.5, lerpf(0.0, 4.6, v), casa.z * 2.5) * v + Vector3(sin(s * 3.1), sin(s * 4.3), cos(s * 2.7)) * 0.35 * v; hum = "voa"
	if s > 5.4: _filho.visible = true; _poe(_filho, pos, Vector3(dir.x, 0, dir.z)); _anima(_filho, {"pos": pos, "dir": dir, "vel": dir * (0.8 if hum == "anda" else 0.0), "brilho": ac, "caido": 0.0, "t": _tt, "humor": hum, "olhar": alto if s > 9.8 and s < 13.0 else p.cam.global_position}, dt)
	if s > 6.4 and _uma("p1"): Som.tocar("filhote_1", pos)
	if s > 10.4 and _uma("p2"): Som.tocar("filhote_2", pos)
	if s > 13.5 and _uma("ac"): Som.tocar("acende", pos, 0.0, 1.35); Som.tocar("filhote_3", pos); p.clima.clarao(pos, Color(1, 0.78, 0.4), 0.5)
	var pq := o + _b * Vector3(1.9, 1.1 + sin(s * 1.9) * 0.12, -0.3); if s > 15.8: pq = pq.lerp(pos + Vector3(1.2, 0.5, -0.4), _entre(15.8, 19.0, s))
	_mostra_pisco(_pi, pq, pos - pq, Vector3.ZERO, 0.8, "olha", dt); var hp := o + _b * Vector3(-2.3, 1.15 + sin(s * 1.4) * 0.10, -1.3); if s > 15.8: hp = hp.lerp(pos + Vector3(-1.9, 0.9, -0.6), _entre(15.8, 19.4, s))
	_h.ver = true; _h.pos = hp; _h.vel = Vector3.ZERO; _h.dir = Vector3(pos.x - hp.x, clampf(pos.y - hp.y, -0.8, 0.8), pos.z - hp.z).normalized(); _h.brilho = 0.85; _h.mais = {"vida": 1.0}; var e := _suave(k); var sobe := _entre(15.4, 20.0, s); var perto := _entre(4.6, 8.6, s); _cam(o.lerp(pos, 0.8 * perto) + _b * Vector3(lerpf(1.5, 1.15, perto) + 1.4 * sobe, lerpf(0.75, 0.62, perto) + 1.6 * sobe, lerpf(4.4, 2.7, perto) + 8.0 * sobe), o.lerp(pos, 0.85) + _b * Vector3(-0.15, lerpf(0.10, 0.16, perto) + 3.4 * sobe, -0.2), lerpf(40.0, 46.0, sobe))
func _p_nome(s: float, k: float, dt: float) -> void: # sobe pelo reino; o nome do jogo; o percurso continua
	if _uma("cl"): _clareira(Abertura.COLONIA, 50.0, 1.0)
	_est.acende(1.0); _expo = 0.95; if _titulo == null: _titulo = _rotulo("Titulo", 150, Color(0.98, 0.92, 0.80, 0.0)); _titulo.text = "Lumeeiro"; _titulo.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE); _titulo.offset_top = 170; _titulo.offset_bottom = 380; _titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _titulo.modulate.a = 1.0
	_titulo.add_theme_color_override("font_color", Color(0.98, 0.92, 0.80, _entre(1.6, 3.6, s) * (1.0 - _entre(7.6, 8.8, s)))); _voam(s, minf(s, 9.0) * 0.7, dt); _sem_corte = true; _veu.color = Color(Color.BLACK, maxf(1.0 - _entre(0.0, 0.5, s), _entre(7.8, 9.0, s))); var e := _suave(k); _cam(_c + (_b * Vector3.BACK).rotated(Vector3.UP, _va) * lerpf(17.0, 26.5, e) + Vector3.UP * lerpf(7.0, 12.0, e), _c + Vector3.UP * lerpf(9.0, 10.5, e), 54.0)
## o rei, o besourinho e o Pisco dando voltas no alto da estátua
func _voam(s: float, alto: float, dt: float) -> void:
	var a := s * 0.9; var f := _c + Vector3(cos(a) * 5.0, 8.0 + alto, sin(a) * 5.0); _filho.visible = true; _poe(_filho, f, Vector3(-sin(a), 0.2, cos(a))); _anima(_filho, {"pos": f, "dir": Vector3(-sin(a), 0.2, cos(a)), "vel": Vector3(-sin(a), 0.2, cos(a)) * 4.0, "brilho": 1.0, "caido": 0.0, "t": _tt, "humor": "voa"}, dt)
	var g := _c + Vector3(cos(a + 0.5) * 6.2, 8.8 + alto, sin(a + 0.5) * 6.2); _h.ver = true; _h.aceso = true; _h.brilho = 1.0; _h.mais = {"vida": 1.0}; _h.pos = _c + Vector3(cos(a - 0.7) * 6.0, 9.6 + alto, sin(a - 0.7) * 6.0); _h.dir = Vector3(-sin(a - 0.7), 0.15, cos(a - 0.7)).normalized(); _h.vel = _h.dir * 5.0; _mostra_pisco(_pi, g, Vector3(-sin(a + 0.5), 0.2, cos(a + 0.5)), Vector3(-sin(a + 0.5), 0.2, cos(a + 0.5)) * 4.0, 1.0, "voa", dt)

# ---------------------------------------------------------------- depois da cena
## a estátua fica de fundo nas telas finais (placar e créditos), se a cena chegou até o reino
var _tf := 0.0
func pode_fundo() -> bool: return _onde == "mata" and _est != null and is_instance_valid(_est) and p._pronto
func vira_fundo() -> void:
	for b in _barras: b.visible = false
	_texto.visible = false; _dica.visible = false; _tela.layer = 0; p.ui.cinema = false; _tf = 0.0; _tt = 0.0; _clareira(Abertura.COLONIA, 50.0, 1.0)
	if _titulo != null: _titulo.visible = false
	if _filho != null: _filho.visible = true
func fundo(dt: float) -> void:
	_tf += dt; _tt += dt; _est.acende(1.0); _expo = 0.95; _veu.color = Color(Color.BLACK, 1.0 - smoothstep(0.2, 2.6, _tf)); if _filho != null: _voam(_tf + 9.0, 1.5 + 1.0 * sin(_tf * 0.21), dt)
	var a := _va + 0.10 * sin(_tf * 0.07); var fr := (_b * Vector3.BACK).rotated(Vector3.UP, a); var la := fr.cross(Vector3.UP); _cam(_c + fr * 25.0 + Vector3.UP * (8.0 + 0.8 * sin(_tf * 0.11)), _c + la * 7.0 + Vector3.UP * 7.6, 48.0); _aplica(dt)
