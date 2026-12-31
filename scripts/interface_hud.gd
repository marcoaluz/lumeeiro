class_name InterfaceHud
extends Control
## O que aparece durante o voo. Cada peça surge quando muda e some quando não serve para nada.
const A = preload("res://scripts/interface_arte.gd")
const CM := 2.0 ## 1 unidade do mundo em centímetros: as distâncias saem na escala do besouro
var ligado := false; var controle := 0
var _k := 0.0 # presença do conjunto
var _t := 0.0; var _d := {}
var _beira: ColorRect; var _olho: ColorRect; var _arco: ColorRect; var _pinta: Control; var _aviso_no: Control
var _m_beira: ShaderMaterial; var _m_olho: ShaderMaterial; var _m_arco: ShaderMaterial; var _m_aviso: ShaderMaterial
var _vida := 1.0; var _vida_alvo := 1.0; var _rastro := 1.0; var _t_vida := 0.0; var _v_vida := 0.0; var _ferida := 0.0; var _cura := 0.0
var _lume := 1.0; var _lume_ref := 1.0; var _t_lume := 0.0; var _v_lume := 0.0; var _aceso := 1.0; var _placas := 5.0
var _hab := {"apagar": [1.0, 0.0, 0.0], "investida": [1.0, 0.0, 0.0], "nova": [1.0, 0.0, 0.0], "especial": [0.0, 0.0, 0.0]}; var _golpe := "" # pronta, presença, clarão
var _seq := 0; var _seq_v := 0.0; var _seq_pulo := 0.0
var _abre := 0.0; var _olho_v := 0.0; var _olhar := Vector2.ZERO; var _frio := 0.0; var _lembretes := 0; var _lembrando := false; var _lemb_v := 0.0
var _onda_ref := Vector2i(-1, -1); var _t_onda := 0.0; var _onda_v := 0.0; var _flor_v := 0.0; var _flor := 1.0; var _flor_ref := 1.0; var _flor_dor := 0.0; var _onda_txt := ""; var _resta_txt := ""
var _obj := ""; var _t_obj := 0.0; var _obj_v := 0.0
var _guarda := 0.0; var _chefe_v := 0.0; var _chefe_nome := ""; var _chefe_vida := 1.0; var _chefe_rastro := 1.0
var _golpes: Array = [] # [dir, idade, semente]
var _int := ""; var _int_v := 0.0; var _int_k := 0.0
var _av := {}; var _fila: Array = []; var _leg := {}; var _dica := {}
var _mira_q := 0.0
var _amb := -1; var _amb_v := 0.0; var _t_amb := 0.0; var _amb_pulo := 0.0; var _amb_mostra := 0.0 # âmbar no bolso: aparece quando muda, ou quando já dá para comprar

func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; set_anchors_preset(PRESET_FULL_RECT)
	_m_beira = _mat("beira"); _beira = _ret(_m_beira); _m_olho = _mat("olho"); _olho = _ret(_m_olho); _m_arco = _mat("arco"); _arco = _ret(_m_arco); _m_aviso = _mat("texto")
	_pinta = Control.new(); _pinta.mouse_filter = MOUSE_FILTER_IGNORE; _pinta.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _pinta.draw.connect(_desenha); add_child(_pinta)
	_aviso_no = Control.new(); _aviso_no.mouse_filter = MOUSE_FILTER_IGNORE; _aviso_no.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _aviso_no.material = _m_aviso; _aviso_no.draw.connect(_desenha_aviso); add_child(_aviso_no)
func _mat(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/tela_%s.gdshader" % n); return m
func _ret(m: ShaderMaterial) -> ColorRect: var r := ColorRect.new(); r.material = m; r.mouse_filter = MOUSE_FILTER_IGNORE; r.visible = false; add_child(r); return r

func area() -> Rect2:
	var l := minf(size.x, size.y * 2.2); return Rect2((size.x - l) / 2 + 64, 54, l - 128, size.y - 108)
func esquece() -> void:
	_golpes.clear(); _av = {}; _fila.clear(); _leg = {}; _dica = {}; _seq = 0; _seq_v = 0; _amb = -1; _amb_v = 0; _t_amb = 0; _abre = 0; _olho_v = 0; _chefe_v = 0; _int = ""; _int_v = 0; _obj_v = 0; _obj = ""; _t_obj = 0; _onda_v = 0; _t_onda = 0; _onda_ref = Vector2i(-1, -1); _flor_v = 0; _d = {}; _lemb_v = 0; _ferida = 0
var _cala := 0.0 # 1: some tudo menos avisos, legenda e a ação (momento da decisão)
func limpa_recados() -> void: _av = {}; _fila.clear(); _dica = {}
func aviso(texto: String, sub: String, s: float) -> void:
	var n := {"texto": texto, "sub": sub, "s": maxf(s, 1.2), "t": 0.0}
	if _av.is_empty(): _av = n
	else: _av.s = minf(_av.s, _av.t + 0.45); _fila = [n]
func legenda(texto: String, s: float) -> void: _leg = {"texto": texto, "s": s, "t": 0.0} if texto != "" else {}
func dica(texto: String, s: float) -> void: _dica = {"texto": texto, "s": s, "t": 0.0} if texto != "" else {}
func dano(dir: Vector2) -> void:
	_golpes.append([dir.normalized() if dir.length() > 0.01 else Vector2(0, 1), 0.0, randf()]); _ferida = 1.0; _t_vida = 3.0
	if _golpes.size() > 4: _golpes.remove_at(0)

func recebe(d: Dictionary) -> void:
	_d = d; var v := clampf(d.get("vida", 1.0), 0, 1)
	if absf(v - _vida_alvo) > 0.004:
		if v > _vida_alvo + 0.01: _cura = 1.0
		_t_vida = 3.2; _vida_alvo = v
	var vm: float = d.get("vida_max", 5.0); _placas = clampf(roundf(vm * 5.0 if vm < 2.5 else (vm if vm <= 12.0 else vm / 20.0)), 3, 12)
	var l := clampf(d.get("lume", 1.0), 0, 1)
	if absf(l - _lume_ref) > 0.05: _lume_ref = l; _t_lume = 2.4
	for n: String in _hab:
		var p := clampf(d.get(n + "_pronta", 1.0), 0, 1)
		if p < 0.999: _t_lume = maxf(_t_lume, 0.8)
		if p >= 0.999 and _hab[n][0] < 0.999: _hab[n][2] = 1.0; _t_lume = maxf(_t_lume, 1.6)
		_hab[n][0] = p
	_golpe = d.get("especial_id", "")
	var s: int = d.get("sequencia", 0)
	if s > _seq or (s != _seq and s >= 3): _seq_pulo = 1.0
	if s >= 3: _seq = s
	elif s == 0 and _seq_v < 0.02: _seq = 0
	var o := Vector2i(d.get("onda", 0), d.get("restam", 0))
	if o != _onda_ref: _t_onda = 5.0; _onda_ref = o
	if o.x > 0: _onda_txt = "Onda %d de %d" % [o.x, maxi(d.get("ondas", 1), o.x)] if int(d.get("ondas", 0)) > 0 else "Onda %d" % o.x; _resta_txt = "Resta 1" if o.y == 1 else ("Restam %d" % o.y if o.y > 0 else "")
	var fl: float = d.get("flor", -1.0)
	if fl >= 0:
		if fl < _flor_ref - 0.004: _flor_dor = 1.0
		_flor_ref = fl; _flor = lerpf(_flor, fl, 0.2)
	var ob: String = d.get("objetivo", "")
	if ob != _obj and ob != "" and _obj_v < 0.05: _obj = ob; _t_obj = 7.0
	elif ob != _obj: _t_obj = 0.0; if ob == "": _obj = _obj
	var ch: Variant = d.get("chefe", null)
	if ch is Dictionary: _chefe_nome = ch.get("nome", ""); if _chefe_v < 0.02: _chefe_rastro = ch.get("vida", 1.0); _chefe_vida = _chefe_rastro
	var am: int = d.get("ambar", 0)
	if am != _amb:
		if _amb >= 0: _t_amb = 4.0; _amb_pulo = 1.0
		else: _amb_mostra = am
		_amb = am
	var it: String = d.get("interagir", "")
	if it != "": _int = it
	_int_k = clampf(d.get("interagir_k", 0.0), 0, 1)

func passo(dt: float, ver_tudo: bool, ver_avisos: bool) -> void:
	_t += dt; var on := ligado and ver_tudo; _k = move_toward(_k, 1.0 if on else 0.0, dt * 5.0); size = get_parent_area_size(); var W := size.x; var H := size.y
	# vida e lume
	_vida = lerpf(_vida, _vida_alvo, 1.0 - exp(-dt * 14)); _rastro = maxf(_vida, move_toward(_rastro, _vida, dt * (0.12 if _t_vida > 2.5 else 0.55))); _lume = lerpf(_lume, clampf(_d.get("lume", 1.0), 0, 1), 1.0 - exp(-dt * 12)); _aceso = lerpf(_aceso, 1.0 if _d.get("aceso", true) else 0.0, 1.0 - exp(-dt * 9))
	_t_vida -= dt; _t_lume -= dt; _ferida = move_toward(_ferida, 0, dt * 2.6); _cura = move_toward(_cura, 0, dt * 1.6); var pouca := _vida_alvo < 0.36
	_v_vida = move_toward(_v_vida, 1.0 if _t_vida > 0 or pouca else 0.0, dt * (6.0 if _t_vida > 0 else 1.4)); _v_lume = move_toward(_v_lume, 1.0 if _t_lume > 0 or _lume < 0.3 or _aceso < 0.5 or _t_vida > 0 else 0.0, dt * (6.0 if _t_lume > 0 else 1.4))
	for n: String in _hab: var h: Array = _hab[n]; h[1] = move_toward(h[1], 1.0 if h[0] < 0.999 or h[2] > 0 else 0.0, dt * 4.0); h[2] = move_toward(h[2], 0, dt * 0.9)
	_cala = move_toward(_cala, 1.0 if _d.get("calado", false) else 0.0, dt * 4.0); _arco.visible = _k * (1.0 - _cala) * maxf(_v_vida, _v_lume) > 0.01
	if _arco.visible:
		var ta := Vector2(900, 190); _arco.size = ta; _arco.position = Vector2(W / 2 - 450, H - 192 + (1 - _k) * 10); _arco.modulate.a = _k * (1.0 - _cala)
		for u: Array in [["tam", ta], ["vida", _vida], ["rastro", _rastro], ["placas", _placas], ["lume", _lume], ["aceso", _aceso], ["ver_vida", _v_vida], ["ver_lume", _v_lume], ["rasante", _d.get("rasante", 0.0)], ["ferida", _ferida], ["cura", _cura], ["tempo", _t]]: _m_arco.set_shader_parameter(u[0], u[1])
	# olho do Urutau
	var ex := clampf(_d.get("exposto", 0.0), 0, 1); var am := clampf(_d.get("ameaca", 0.0), 0, 1); var esc: bool = _d.get("escondido", false)
	var al := pow(ex, 0.75) if not esc else ex * 0.35; _abre = lerpf(_abre, al, 1.0 - exp(-dt * (9.0 if al > _abre else 3.0))); _frio = move_toward(_frio, 1.0 if esc else 0.0, dt * 2.5)
	_olho_v = move_toward(_olho_v, 1.0 if ex > 0.02 or am > 0.35 else 0.0, dt * (4.0 if ex > 0.02 else 0.8)); var pisca := smoothstep(0.985, 1.0, sin(_t * 0.9)) * (1.0 - smoothstep(0.4, 0.7, _abre))
	_olho.visible = _k * _olho_v > 0.01
	if _olho.visible:
		var g := (0.62 + 0.38 * smoothstep(0.1, 0.9, _abre)) * (1.0 + 0.012 * sin(_t * 9.0) * smoothstep(0.8, 1.0, _abre)); var to := Vector2(720, 400) * g
		_olho.size = to; _olho.position = Vector2(W / 2 - to.x / 2, 128 - to.y / 2 + 18 * g); _olho.modulate.a = _k
		var vaga := Vector2(sin(_t * 0.7) * 0.9 + sin(_t * 1.9) * 0.3, 0.2 * cos(_t * 1.1)); _olhar = _olhar.lerp(vaga.lerp(Vector2(0.0, 0.55), smoothstep(0.45, 0.8, _abre)), 1.0 - exp(-dt * 10.0))
		for u: Array in [["tam", Vector2(720, 400)], ["abre", _abre * (1.0 - 0.9 * pisca)], ["ver", _olho_v * (1.0 if ex > 0.02 else 0.45 + 0.4 * am)], ["olhar", _olhar], ["pupila", smoothstep(0.3, 1.0, _abre)], ["tempo", _t], ["frio", _frio]]: _m_olho.set_shader_parameter(u[0], u[1])
	var quer: bool = ex > 0.5 and not esc and _d.get("aceso", true) and _lembretes < 5
	if quer and not _lembrando: _lembrando = true
	if _lembrando and not quer: _lembrando = false; _lembretes += 1
	_lemb_v = move_toward(_lemb_v, 1.0 if _lembrando and not _d.get("sem_aviso", false) else 0.0, dt * 5.0)
	# bordas
	for i in range(_golpes.size() - 1, -1, -1): _golpes[i][1] += dt; if _golpes[i][1] > 1.1: _golpes.remove_at(i)
	var gs: Array[Vector4] = []
	for i in 4: gs.append(Vector4(_golpes[i][0].x, _golpes[i][0].y, pow(1.0 - _golpes[i][1] / 1.1, 1.4), _golpes[i][2]) if i < _golpes.size() else Vector4.ZERO)
	var cerco := smoothstep(0.35, 1.0, _abre) * (1.0 - _frio) * _olho_v; var fim := smoothstep(0.36, 0.08, _vida_alvo) if _vida_alvo > 0 else 0.0; _beira.visible = _k > 0.01 and (not _golpes.is_empty() or cerco > 0.01 or fim > 0.01)
	if _beira.visible:
		_beira.size = size; _beira.modulate.a = _k
		for u: Array in [["golpes", gs], ["ultimo", fim], ["cerco", cerco], ["tempo", _t], ["aspecto", W / maxf(H, 1)]]: _m_beira.set_shader_parameter(u[0], u[1])
	# textos
	var s: int = _d.get("sequencia", 0); _seq_v = move_toward(_seq_v, 1.0 if s >= 3 else 0.0, dt * (8.0 if s >= 3 else 1.6)); _seq_pulo = move_toward(_seq_pulo, 0, dt * 5.0)
	var fl: float = _d.get("flor", -1.0); _t_onda -= dt; _flor_v = move_toward(_flor_v, 1.0 if fl >= 0 else 0.0, dt * 3.0); _onda_v = move_toward(_onda_v, 1.0 if _t_onda > 0 and int(_d.get("onda", 0)) > 0 else 0.0, dt * 3.0); _flor_dor = move_toward(_flor_dor, 0, dt * 1.8)
	_t_obj -= dt; _obj_v = move_toward(_obj_v, 1.0 if _t_obj > 0 else 0.0, dt * 2.6)
	var ch: Variant = _d.get("chefe", null); _chefe_v = move_toward(_chefe_v, 1.0 if ch is Dictionary else 0.0, dt * 1.8)
	_guarda = move_toward(_guarda, 1.0 if ch is Dictionary and ch.get("aberta", false) else 0.0, dt * 7.0)
	if ch is Dictionary: _chefe_vida = lerpf(_chefe_vida, clampf(ch.get("vida", 1.0), 0, 1), 1.0 - exp(-dt * 14)); _chefe_rastro = maxf(_chefe_vida, move_toward(_chefe_rastro, _chefe_vida, dt * 0.14))
	_int_v = move_toward(_int_v, 1.0 if String(_d.get("interagir", "")) != "" else 0.0, dt * 6.0); _mira_q = move_toward(_mira_q, 1.0 if _d.get("mira_quente", false) else 0.0, dt * 9.0)
	_t_amb -= dt; _amb_v = move_toward(_amb_v, 1.0 if _t_amb > 0.0 else (0.55 if _d.get("pode_evoluir", false) else 0.0), dt * 3.0); _amb_pulo = move_toward(_amb_pulo, 0.0, dt * 4.0); _amb_mostra = move_toward(_amb_mostra, float(maxi(_amb, 0)), dt * maxf(20.0, absf(_amb - _amb_mostra) * 4.0))
	for x: Dictionary in [_av, _leg, _dica]: if not x.is_empty() and ver_avisos: x.t += dt
	if not _av.is_empty() and _av.t > _av.s + 0.5: _av = _fila.pop_front() if not _fila.is_empty() else {}
	if not _leg.is_empty() and _leg.t > _leg.s + 0.4: _leg = {}
	if not _dica.is_empty() and _dica.t > _dica.s + 0.4: _dica = {}
	_pinta.size = size; _aviso_no.size = size; _pinta.visible = ver_avisos; _aviso_no.visible = ver_avisos; _pinta.queue_redraw(); _aviso_no.queue_redraw()

func _pres(x: Dictionary) -> float: return 0.0 if x.is_empty() else clampf(x.t / 0.22, 0, 1) * clampf((x.s + 0.4 - x.t) / 0.4, 0, 1)
func _txt(t: String, f: Font, s: int, p: Vector2, al: float, c: Color) -> float:
	var w := f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; var o := p - Vector2(w * al, 0); A.apoia(_pinta, f, o, t, s, c.a); _pinta.draw_string(f, o, t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c); return w

func _desenha() -> void:
	var W := size.x; var H := size.y; var a := area()
	var k0 := _k; _k *= 1.0 - _cala
	if _k > 0.01: _mapa(a); _marcas(); _mira(); _habilidades(); _cantos(a); _chefe_linha()
	_k = k0
	# pilha de baixo: legenda, dica e ação, de baixo para cima
	var y := H - lerpf(204.0, 84.0, _cala); var larg := minf(W - 200, 1180)
	var pl := _pres(_leg)
	if pl > 0: var c := A.compor(_leg.texto, A.TEXTO, 34, larg, controle); y -= c.alt; A.sombra(_pinta, Rect2(W / 2 - c.larg / 2, y, c.larg, c.alt), 0.62 * pl); A.pintar(_pinta, c, Vector2(W / 2, y), 0.5, Color(A.MARFIM, pl), controle); y -= 18
	var pd := _pres(_dica)
	if pd > 0: var c := A.compor(_dica.texto, A.TEXTO, 30, larg, controle); y -= c.alt; A.sombra(_pinta, Rect2(W / 2 - c.larg / 2, y, c.larg, c.alt), 0.62 * pd); A.pintar(_pinta, c, Vector2(W / 2, y), 0.5, Color(A.MARFIM, pd), controle); y -= 18
	if _int_v * _k > 0.01:
		var q := _int_v * _k; var tx := _int.trim_prefix("[ ]") if _int.contains("[") else "[F] " + _int; var c := A.compor(tx, A.FORTE, 32, larg, controle); y -= c.alt + 8; var x0: float = W / 2 - c.larg / 2
		A.sombra(_pinta, Rect2(x0, y, c.larg, c.alt), 0.6 * q); A.pintar(_pinta, c, Vector2(W / 2, y), 0.5, Color(A.MARFIM, q), controle, true)
		if _int_k > 0.005: # segurar: um fio de luz corre embaixo da frase
			var yl: float = y + c.alt + 6; _pinta.draw_line(Vector2(x0, yl), Vector2(x0 + c.larg, yl), Color(A.MARFIM, 0.22 * q), 2, true); _pinta.draw_line(Vector2(x0, yl), Vector2(x0 + c.larg * _int_k, yl), Color(A.AMBAR, q), 4, true); _brilho(Vector2(x0 + c.larg * _int_k, yl), 26, q)
func _brilho(p: Vector2, r: float, f: float, cor := Color(1.0, 0.72, 0.3)) -> void: _pinta.draw_texture_rect(A.HALO, Rect2(p.x - r, p.y - r, r * 2, r * 2), false, Color(cor, 0.55 * f)); _pinta.draw_circle(p, 3.4, Color(1, 0.95, 0.82, f), true, -1, true)

func _habilidades() -> void:
	# chifre à esquerda, clarão à direita, nas pontas do arco
	var i := 0
	for n: String in ["apagar", "investida", "nova", "especial"]:
		if n == "especial" and _golpe == "": continue
		var h: Array = _hab[n]; var v: float = maxf(h[1], _v_lume * 0.85) * _k; var p := Vector2(size.x / 2 + [-402, -312, 312, 402][i], size.y - 56); i += 1
		if v < 0.01: continue
		var pronta: bool = h[0] >= 0.999; A.sombra(_pinta, Rect2(p - Vector2(10, 10), Vector2(20, 20)), 0.5 * v); var c := A.MARFIM.lerp(A.AMBAR, h[2]); c.a = v * (0.95 if pronta else 0.42)
		if h[2] > 0: _pinta.draw_texture_rect(A.HALO, Rect2(p - Vector2(70, 70), Vector2(140, 140)), false, Color(1, 0.7, 0.3, 0.5 * h[2] * v))
		if n == "especial":
			var cg: Color = InterfaceGolpes.COR[Especial.golpe_de(_golpe)]; if pronta: _pinta.draw_texture_rect(A.HALO, Rect2(p - Vector2(62, 62), Vector2(124, 124)), false, Color(cg, (0.34 + 0.12 * sin(Time.get_ticks_msec() * 0.005)) * v)); c = Color(cg.lerp(A.MARFIM, 0.3), v)
			InterfaceGolpes.glifo(_pinta, _golpe, p, 42 + 9 * h[2], c)
		else: A.icone(_pinta, {"investida": "chifre", "nova": "nova", "apagar": "sombra"}[n], p, 38 + 8 * h[2], c)
		if n == "investida" and float(_d.get("carga", 0.0)) > 0.05: var g: float = clampf(_d.carga, 0, 1); _pinta.draw_arc(p, 40, -PI / 2, -PI / 2 + TAU * g, 48, Color(A.AMBAR if g < 1.0 else Color(1, 0.95, 0.8), v), 4 + 2 * g, true)
		if not pronta: _pinta.draw_arc(p, 31, 0, TAU, 48, Color(A.MARFIM, 0.16 * v), 2, true); _pinta.draw_arc(p, 31, -PI / 2, -PI / 2 + TAU * h[0], 48, Color(A.AMBAR, 0.95 * v), 3, true)

func _mira() -> void:
	if not _d.has("mira"): return
	var p: Vector2 = _d.mira
	if not p.is_finite() or p == Vector2.ZERO: return
	var q := _mira_q; var r := 19.0 - 5.5 * q; var c := A.MARFIM.lerp(A.AMBAR, q); c.a = (0.82 + 0.18 * q) * _k; var ab := 0.62 + 0.16 * q
	for l: float in [0.0, PI]: # duas mandíbulas que se fecham quando há alvo
		_pinta.draw_arc(p, r, l - ab, l + ab, 20, Color(0, 0.02, 0.02, 0.42 * _k), 6, true); _pinta.draw_arc(p, r, l - ab, l + ab, 20, c, 2.6 + q, true)
	_pinta.draw_circle(p, 4.6, Color(0, 0.02, 0.02, 0.4 * _k), true, -1, true); _pinta.draw_circle(p, 2.6, c, true, -1, true)

func _marcas() -> void:
	var W := size.x; var H := size.y; var m := Vector2(W, H) / 2; var ra := Vector2(minf(W / 2 - 84, H * 1.02), H / 2 - 104)
	for x: Dictionary in _d.get("marcadores", []):
		var p: Vector2 = x.get("pos", m); var tipo: String = x.get("tipo", "objetivo"); var fora: bool = x.get("fora", false); var k := clampf(x.get("k", 0.0), 0, 1); var dist: float = x.get("dist", 0.0); var dir := (p - m).normalized() if p.distance_to(m) > 1 else Vector2(0, 1)
		if fora:
			p = m + dir * (1.0 / maxf(pow(pow(absf(dir.x) / ra.x, 4) + pow(absf(dir.y) / (ra.y - (110.0 if dir.y > 0 and absf(p.x - m.x) < absf(p.y - m.y) else 0.0)), 4), 0.25), 0.0001))
			if p.y > H * 0.60 - 200.0 and p.y < H * 0.60 + 70.0: p.x = minf(p.x, area().end.x - 215.0 * maxf(_amb_v, _seq_v)) # não cai em cima do âmbar e da sequência
		var ang := dir.angle() + PI / 2
		match tipo:
			"inimigo":
				if fora: var f := clampf(1.25 - dist / 90.0, 0.4, 1.0) * _k; A.icone(_pinta, "ferrao", p + Vector2(0, 2), 50 * (0.75 + f * 0.35), Color(0.05, 0.01, 0.0, 0.5 * f), ang); A.icone(_pinta, "ferrao", p, 44 * (0.75 + f * 0.35), Color(A.BRASA.lightened(0.08), f), ang)
				elif k > 0.0 and k < 0.999: _pinta.draw_arc(p, 25, PI * 0.25, PI * 0.75, 20, Color(0, 0.02, 0.02, 0.5 * _k), 6, true); _pinta.draw_arc(p, 25, PI * 0.75 - PI * 0.5 * k, PI * 0.75, 20, Color(A.BRASA.lightened(0.15), _k), 3, true)
			"perigo":
				var c := A.BRASA.lerp(Color(1.0, 0.5, 0.25), 0.5 + 0.5 * sin(_t * 14.0) if k > 0.6 else 0.0)
				if fora: A.sombra(_pinta, Rect2(p - Vector2(16, 16), Vector2(32, 32)), 0.5 * _k); A.icone(_pinta, "ferrao", p + dir * 30, 34, Color(c, _k), ang); A.icone(_pinta, "perigo", p - dir * 8, 46, Color(c, _k))
				else: var r := lerpf(92, 30, k); _pinta.draw_arc(p, r, 0, TAU, 72, Color(0.05, 0, 0, 0.35 * _k), 7, true); _pinta.draw_arc(p, r, 0, TAU, 72, Color(c, (0.45 + 0.55 * k) * _k), 2.2 + 3.0 * k, true); for i in 4: var e := Vector2.from_angle(i * PI / 2 + PI / 4); _pinta.draw_line(p + e * r, p + e * (r - 12), Color(c, (0.45 + 0.55 * k) * _k), 3.5, true)
			"santuario":
				var f := (0.95 if dist > 14 or fora else 0.6) * _k; A.sombra(_pinta, Rect2(p - Vector2(14, 10), Vector2(28, 36)), 0.5 * f); A.gota(_pinta, p, 38.0, f)
				if fora: A.icone(_pinta, "seta", p + dir * 46, 20, Color(A.AMBAR, f), ang)
				if dist > 12: _txt(A.distancia(dist, CM), A.FORTE, 24, p + Vector2(0, 52 if not (fora and dir.y > 0.7) else -42), 0.5, Color(A.MARFIM, f))
			_:
				var fl := tipo == "flor"; var f := (0.95 if dist > 14 or fora else 0.55) * _k; var cor := A.AMBAR if fl else A.MARFIM; var t := 38.0 if fl else 28.0
				A.sombra(_pinta, Rect2(p - Vector2(14, 10), Vector2(28, 36 if dist > 12 else 20)), 0.5 * f); _pinta.draw_texture_rect(A.HALO, Rect2(p - Vector2(56, 56), Vector2(112, 112)), false, Color(1.0, 0.68, 0.28, (0.34 + 0.06 * sin(_t * 2.4)) * f * (1.0 if fl else 0.5)))
				A.icone(_pinta, "flor" if fl else "objetivo", p, t, Color(cor, f), 0.0 if fl else sin(_t * 0.8) * 0.12)
				if k > 0.005 and k < 0.999: _pinta.draw_arc(p, 31, 0, TAU, 48, Color(A.MARFIM, 0.18 * f), 2, true); _pinta.draw_arc(p, 31, -PI / 2, -PI / 2 + TAU * k, 48, Color(cor, f), 3.4, true)
				if fora: A.icone(_pinta, "seta", p + dir * 46, 20, Color(cor, f), ang)
				if dist > 12: _txt(A.distancia(dist, CM), A.FORTE, 24, p + Vector2(0, 58 if not (fora and dir.y > 0.7) else -42), 0.5, Color(A.MARFIM, f))

## o mapa do canto: o que está na frente de quem joga fica para cima
const RAIO_MAPA := 104.0
var _mapa_v := 0.0
func _mapa(a: Rect2) -> void:
	var mp: Dictionary = _d.get("mapa", {}); _mapa_v = move_toward(_mapa_v, 0.0 if mp.is_empty() else 1.0, 0.06); if mp.is_empty() or _mapa_v < 0.01: return
	var v := _mapa_v * _k; var R := RAIO_MAPA; var c := Vector2(a.position.x + R + 4, a.end.y - R - 4); var eu: Vector2 = mp.pos; var g: float = mp.giro; var esc := R / MiniMapa.ALCANCE; var meio: float = mp.meio
	A.sombra(_pinta, Rect2(c - Vector2(R, R) * 0.8, Vector2(R, R) * 1.6), 0.55 * v); _pinta.draw_circle(c, R + 5, Color(0.012, 0.04, 0.035, 0.80 * v), true, -1, true)
	var pts := PackedVector2Array(); var uv := PackedVector2Array(); for i in 48: var d := Vector2.from_angle(i * TAU / 48.0) * R; pts.append(c + d); uv.append(((eu + d.rotated(g) / esc) / meio + Vector2.ONE) * 0.5)
	_pinta.draw_colored_polygon(pts, Color(1, 1, 1, 0.92 * v), uv, mp.imagem); _pinta.draw_arc(c, R + 2, 0, TAU, 96, Color(A.MARFIM, 0.55 * v), 2.5, true)
	for t: String in ["flor_acesa", "flor", "santuario", "inimigo", "chefe", "objetivo"]:
		for m: Array in mp.marcas:
			if m[0] != t: continue
			var p: Vector2 = ((m[1] as Vector2) - eu).rotated(-g) * esc; var longe := p.length() > R - 13.0
			if longe and not (m[2] or t == "chefe"): continue
			if longe: p = p.normalized() * (R - 13.0)
			p += c
			match t:
				"flor_acesa": _pinta.draw_texture_rect(A.HALO, Rect2(p - Vector2(22, 22), Vector2(44, 44)), false, Color(1.0, 0.7, 0.3, 0.6 * v)); A.icone(_pinta, "flor", p, 22, Color(A.AMBAR, v))
				"flor": A.icone(_pinta, "flor", p, 25, Color(0, 0.02, 0.02, 0.6 * v)); A.icone(_pinta, "flor", p, 21, Color(A.MARFIM, 0.9 * v))
				"santuario": A.gota(_pinta, p, 23.0 + (3.0 * sin(_t * 3.0) if m[2] else 0.0), v)
				"inimigo": _pinta.draw_circle(p, 4.6, Color(0.05, 0.0, 0.0, 0.7 * v), true, -1, true); _pinta.draw_circle(p, 3.2, Color(A.BRASA.lightened(0.15), v), true, -1, true)
				"chefe": _pinta.draw_circle(p, 10.0 + sin(_t * 4.0), Color(A.BRASA, 0.35 * v), true, -1, true); A.icone(_pinta, "ferrao", p, 22, Color(A.BRASA.lightened(0.2), v))
				"objetivo": var q := 5.0 + 1.2 * sin(_t * 3.2); _pinta.draw_circle(p, q + 2.0, Color(0, 0.02, 0.02, 0.6 * v), true, -1, true); _pinta.draw_circle(p, q, Color(1.0, 0.86, 0.45, v), true, -1, true); _pinta.draw_arc(p, q + 5.0, 0, TAU, 28, Color(1.0, 0.86, 0.45, 0.6 * v), 1.8, true)
	var fr := Vector2.UP.rotated(float(mp.mira) - g); var la := fr.orthogonal(); var se := PackedVector2Array([c + fr * 11, c - fr * 7 + la * 7, c - fr * 3, c - fr * 7 - la * 7]); _pinta.draw_colored_polygon(se, Color(A.MARFIM, v)); se.append(se[0]); _pinta.draw_polyline(se, Color(0, 0.02, 0.02, 0.8 * v), 1.6, true)
	var no := c + Vector2.UP.rotated(-g) * (R + 2); _pinta.draw_circle(no, 9.0, Color(0.012, 0.04, 0.035, 0.9 * v), true, -1, true); _pinta.draw_string(A.FORTE, no + Vector2(-5.5, 6), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color(A.MARFIM, 0.9 * v))

func _cantos(a: Rect2) -> void:
	# em cima à esquerda, o que fazer; à direita, a flor e a onda
	var o := _obj_v * _k
	if o > 0.01: var c := A.compor(_obj, A.TEXTO, 30, minf(560, a.size.x * 0.34) if _chefe_v < 0.1 else maxf(240, size.x / 2 - minf(430, size.x * 0.3) - a.position.x - 72), controle); A.sombra(_pinta, Rect2(a.position, Vector2(c.larg + 44, c.alt)), 0.55 * o); A.icone(_pinta, "objetivo", a.position + Vector2(13, c.pl * 0.5), 25, Color(A.AMBAR, o)); A.pintar(_pinta, c, a.position + Vector2(42, 0), 0, Color(A.MARFIM, o), controle)
	var x := a.end.x; var y := a.position.y; var f := _flor_v * _k
	if f > 0.01:
		var trem := Vector2(sin(_t * 61), cos(_t * 53)) * 3.0 * _flor_dor; var p := Vector2(x - 44, y + 44) + trem; var c := A.BRASA.lerp(A.AMBAR, smoothstep(0.15, 0.45, _flor)).lerp(Color(1, 0.45, 0.3), _flor_dor * 0.7)
		A.sombra(_pinta, Rect2(p - Vector2(30, 30), Vector2(60, 60)), 0.5 * f); _pinta.draw_texture_rect(A.HALO, Rect2(p - Vector2(90, 90), Vector2(180, 180)), false, Color(c, 0.38 * f * (0.4 + 0.6 * _flor))); A.icone(_pinta, "flor", p, 48, Color(c, f))
		_pinta.draw_arc(p, 41, 0, TAU, 64, Color(A.MARFIM, 0.17 * f), 2.5, true); _pinta.draw_arc(p, 41, -PI / 2, -PI / 2 + TAU * _flor, 64, Color(c, f), 5, true); x -= 112
	var w := _onda_v * _k if _onda_txt != "" else 0.0
	if w > 0.01: A.sombra(_pinta, Rect2(x - 190, y + 6, 190, 74), 0.5 * w); _txt(_onda_txt, A.TITULO, 36, Vector2(x, y + 40), 1.0, Color(A.MARFIM, w)); _txt(_resta_txt, A.TEXTO, 26, Vector2(x, y + 76), 1.0, Color(A.MARFIM, 0.78 * w))
	if _amb_v * _k > 0.01:
		var ss := _amb_v * _k; var tx := str(int(round(_amb_mostra))); var pp := Vector2(a.end.x, size.y * 0.60 - 146.0); var la := A.TITULO.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x; A.sombra(_pinta, Rect2(pp.x - la - 46, pp.y - 34, w + 46, 44), 0.45 * ss); A.gota(_pinta, Vector2(pp.x - la - 24, pp.y - 13), 34.0 * (1.0 + 0.35 * _amb_pulo), ss); _txt(tx, A.TITULO, 40, pp, 1.0, Color(A.MARFIM, ss)); if _d.get("pode_evoluir", false): var c := A.compor(_d.get("evoluir_txt", "[Tab] Evoluir"), A.TEXTO, 24, 300, controle); A.pintar(_pinta, c, pp + Vector2(0, 14), 1.0, Color(A.MARFIM, ss), controle)
	if _seq_v * _k > 0.01 and _seq >= 3:
		var s := _seq_v * _k; var p := Vector2(a.end.x, size.y * 0.60); var c := A.MARFIM.lerp(A.AMBAR, clampf((_seq - 5) / 20.0 + _seq_pulo * 0.6, 0, 1))
		A.sombra(_pinta, Rect2(p.x - 170, p.y - 70, 170, 110), 0.45 * s); _pinta.draw_set_transform(p, 0, Vector2.ONE * (1.0 + 0.26 * _seq_pulo)); _txt(str(_seq), A.TITULO, 84, Vector2.ZERO, 1.0, Color(c, s)); _pinta.draw_set_transform(Vector2.ZERO); _txt("em sequência", A.TEXTO, 26, p + Vector2(0, 36), 1.0, Color(A.MARFIM, 0.8 * s))

func _chefe_linha() -> void:
	var v := _chefe_v * _k
	if v < 0.01: return
	var y := lerpf(70, 300 if _abre > 0.3 else 246, _olho_v) ; var m := size.x / 2; var L := minf(430, size.x * 0.3) * (0.6 + 0.4 * smoothstep(0.0, 1.0, v)); A.sombra(_pinta, Rect2(m - L * 0.7, y - 30, L * 1.4, 66), 0.55 * v); _txt(_chefe_nome, A.TITULO, 42, Vector2(m, y + 6), 0.5, Color(A.MARFIM, v))
	# a vida é uma antena: afina nas pontas e recua para o meio
	var yl := y + 34; _antena(m, yl, L, 1.0, Color(0.02, 0.05, 0.045, 0.72 * v), 3.4); _antena(m, yl, L, _chefe_rastro, Color(A.MARFIM, 0.55 * v), 0.0); _antena(m, yl, L, _chefe_vida, Color(A.BRASA.lightened(0.06).lerp(A.AMBAR.lightened(0.25), _guarda), v), 0.0)
	if _guarda > 0.02: _txt("Guarda aberta", A.TITULO, 30, Vector2(m, yl + 44), 0.5, Color(A.AMBAR.lerp(A.MARFIM, 0.3), v * _guarda))
	for i in range(-5, 6): var x := m + L * i / 6.0; _pinta.draw_line(Vector2(x, yl - 8), Vector2(x, yl + 8), Color(0.02, 0.05, 0.045, 0.8 * v), 2, true)
func _antena(m: float, y: float, L: float, k: float, c: Color, folga: float) -> void:
	if k <= 0.003: return
	var pc: PackedVector2Array = []; var pb: PackedVector2Array = []; var n := 28; var l := L * k + folga * 2
	for i in n + 1: var x := -l + 2.0 * l * i / n; var h := 5.6 * pow(maxf(1.0 - pow(absf(x) / (L + folga * 2), 2.2), 0.0), 0.8) + folga * 0.6 + 0.35; pc.append(Vector2(m + x, y - h)); pb.append(Vector2(m + x, y + h))
	pb.reverse(); pc.append_array(pb); _pinta.draw_colored_polygon(pc, c); pc.append(pc[0]); _pinta.draw_polyline(pc, c, 1.0, true)

func _desenha_aviso() -> void:
	var W := size.x; var H := size.y
	if _lemb_v * _k > 0.01: var c := A.compor("[Q] Apagar a luz", A.FORTE, 32, 700, controle); var y0 := 318.0 if _chefe_v < 0.1 else 372.0; _m_aviso.set_shader_parameter("ambiente", 1.0); A.sombra(_aviso_no, Rect2(W / 2 - c.larg / 2, y0, c.larg, c.alt), 0.6 * _lemb_v * _k); A.pintar(_aviso_no, c, Vector2(W / 2, y0), 0.5, Color(A.MARFIM, _lemb_v * _k), controle, true)
	if _av.is_empty(): _m_aviso.set_shader_parameter("frente", Vector3.ZERO); return
	var s := clampf((_av.s + 0.5 - _av.t) / 0.5, 0, 1); var ct := A.compor(_av.texto, A.TITULO, 86, minf(W - 200, 1500), controle); var cs := A.compor(_av.sub, A.TEXTO, 34, minf(W - 200, 1100), controle) if _av.sub != "" else {"alt": 0.0, "larg": 0.0}
	var y: float = H * 0.30 - ct.alt / 2 + (70.0 if _olho_v > 0.5 else 0.0) + (40.0 if _chefe_v > 0.5 else 0.0); var mx := maxf(ct.larg, cs.larg); var fr := smoothstep(0.0, 1.0, clampf(_av.t / 0.85, 0, 1)); _m_aviso.set_shader_parameter("ambiente", 1.0); _m_aviso.set_shader_parameter("frente", Vector3(W / 2 - mx / 2 - 60 + (mx + 460) * fr, 280, 1))
	A.sombra(_aviso_no, Rect2(W / 2 - mx / 2, y, mx, ct.alt + cs.alt), 0.6 * s); A.pintar(_aviso_no, ct, Vector2(W / 2, y), 0.5, Color(A.MARFIM, s), controle)
	if _av.sub != "": A.pintar(_aviso_no, cs, Vector2(W / 2, y + ct.alt + 4), 0.5, Color(A.MARFIM, 0.9 * s), controle)
