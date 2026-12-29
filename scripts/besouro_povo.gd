class_name BesouroPovo
extends Node3D
## O povo da colônia dos lumeeiros, leve: cada um é uma malha só (~9,5 mil triângulos), um material dividido por todos e a pose no shader.
## criar(tipo): pai, mae, irma, irmao, filhote. Quem chama posiciona e vira o nó: a origem é o CHÃO, entre as patas; frente = -Z.
## mostrar({vel, brilho 0..1, caido 0..1, t, [humor], [olhar: Vector3 no mundo]}, dt); pos e dir são aceitos e ignorados.
## humor (feito para o filhote, serve a todos): anda (padrão; a velocidade manda), olha (para cima, encantado), voa (mal), acende (a lanterna liga pela primeira vez: susto e gosto, uns 3,5 s).
## com_luz = true acende uma luz de verdade (OmniLight3D, sem sombra); o padrão é só o brilho.
## BesouroPovo.ovo() devolve o ovo no ninho, com mostrar(k 0..1, brilho 0..1, dt).
const TAM := {"pai": 1.42, "mae": 1.30, "irmao": 1.14, "irma": 1.0, "filhote": 0.62}; const CAMADA := 4
static var _malhas := {}; static var _mats := {}
var tipo := "pai"; var com_luz := false: set = _muda_luz
var _corpo: Node3D; var _m: MeshInstance3D; var _asas: MeshInstance3D; var _halo: MeshInstance3D; var _luz: OmniLight3D
var _fase := 0.0; var _acaso := 0.0; var _tom := 0.0; var _ar := 0.0; var _olha := 0.0; var _cai := 0.0; var _pisca := 0.0; var _prox := 1.0; var _ac := -1.0; var _trop := 0.0; var _passos := 0.0; var _cab := Vector3.ZERO; var _vira := 0.0
static func malha(n: String) -> Mesh:
	if _malhas.is_empty(): _malhas = load("res://assets/malhas/povo_colonia.res").get_meta("malhas")
	return _malhas[n]
static func _mat(sh: String, par := {}, comum := true) -> ShaderMaterial:
	if not _mats.has(sh):
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); var O := HeroiOficina
		if comum: for p: Array in [["pelicula", "pelicula"], ["reflexo", "reflexo"], ["poros", "poros_n"], ["racha_tex", "racha"], ["ruido", "ruido"], ["trama", "trama"]]: m.set_shader_parameter(p[0], O.tex(p[1]))
		for k: String in par: m.set_shader_parameter(k, par[k])
		_mats[sh] = m
	return _mats[sh]
static func criar(t: String) -> BesouroPovo: var b := BesouroPovo.new(); b.tipo = t if TAM.has(t) else "pai"; b._monta(); return b
func _monta() -> void:
	_acaso = randf(); _tom = randf_range(-0.09, 0.09); _corpo = Node3D.new(); add_child(_corpo); var e: float = TAM[tipo] * randf_range(0.96, 1.04); _corpo.scale = Vector3.ONE * e
	_m = MeshInstance3D.new(); _m.mesh = malha(tipo); _m.material_override = _mat("povo_corpo"); _m.layers = CAMADA; _m.extra_cull_margin = 0.4; _corpo.add_child(_m)
	_asas = MeshInstance3D.new(); _asas.mesh = malha("asas"); _asas.material_override = _mat("heroi_asa", {"cena": true, "nervura": HeroiOficina.tex("asa"), "copias": 6.0, "espessura": 1.3, "raiz": Vector3(0.07, 0.40, -0.03)}); _asas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _asas.layers = CAMADA; _asas.custom_aabb = AABB(Vector3(-1, -0.5, -0.8), Vector3(2, 1.9, 1.8)); _asas.visible = false; _corpo.add_child(_asas)
	if tipo == "filhote": _asas.scale = Vector3.ONE * 0.78
	var q := QuadMesh.new(); q.size = Vector2.ONE; _halo = MeshInstance3D.new(); _halo.mesh = q; _halo.material_override = HeroiOficina.mat_de("brilho", "fx_brilho", {"ruido": HeroiOficina.tex("ruido")}, false); _halo.position = Vector3(0, 0.24, 0.36); _halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _halo.extra_cull_margin = 1.0; _halo.layers = CAMADA; _halo.visibility_range_end = 60.0; _corpo.add_child(_halo); _halo.set_instance_shader_parameter("par", Vector4(0.95 * e, 0.0, _acaso, 1.0)); _muda_luz(com_luz)
func _muda_luz(v: bool) -> void:
	com_luz = v
	if v and _luz == null and _corpo != null: _luz = OmniLight3D.new(); _luz.position = Vector3(0, 0.20, 0.52); _luz.light_color = Color(1, 0.60, 0.24); _luz.omni_attenuation = 1.2; _luz.omni_range = 5.5; _luz.light_cull_mask = 0xFFFFF & ~CAMADA; _luz.distance_fade_enabled = true; _luz.distance_fade_begin = 40.0; _luz.distance_fade_length = 12.0; _corpo.add_child(_luz)
	if _luz != null: _luz.visible = v
func mostrar(e: Dictionary, dt: float) -> void:
	var S := HeroiOficina; var t: float = float(e.get("t", 0.0)) + _acaso * 17.0; var vel: Vector3 = e.get("vel", Vector3.ZERO); var humor: String = e.get("humor", "anda"); var bebe := tipo == "filhote"; var v := vel.length()
	_cai = S.soma(_cai, e.get("caido", 0.0), dt, 7.0); var vivo := 1.0 - _cai; _ar = S.soma(_ar, 1.0 if humor == "voa" else 0.0, dt, 5.0); _olha = S.soma(_olha, 1.0 if humor == "olha" else 0.0, dt, 4.0)
	if humor == "acende": _ac = maxf(_ac, 0.0) + dt
	else: _ac = -1.0
	# passo: o filhote tem perna curta, anda torto e tropeça a cada poucos passos
	var passo := clampf(v / (1.1 * float(TAM[tipo])), 0.0, 1.0) * (1.0 - _ar) * vivo; _fase = fposmod(_fase + dt * (6.0 + v * (6.5 if bebe else 3.4)) * passo, TAU * 8.0); _passos += dt * passo
	if bebe and _passos > 1.9: _passos = randf_range(-0.7, 0.3); _trop = 1.0
	_trop = maxf(0.0, _trop - dt * 1.5); var tr := sin(_trop * PI) * _trop; var torto := passo if bebe else 0.25 * passo
	# lanterna que acende pela primeira vez: engasga, estala, ele pula de susto, vira para ver, e gosta
	var b: float = e.get("brilho", 1.0); var susto := 0.0; var gosto := 0.0; var ver := 0.0; var clarao := 0.0
	if _ac >= 0.0: b *= smoothstep(0.55, 0.62, _ac) + (0.35 if _ac < 0.55 and sin(_ac * 60.0) > 0.4 and _ac > 0.15 else 0.0); clarao = exp(-maxf(_ac - 0.60, 0.0) * 5.0) * float(_ac > 0.60) * 1.2; susto = smoothstep(0.58, 0.66, _ac) * smoothstep(1.35, 0.95, _ac); ver = smoothstep(1.0, 1.4, _ac) * smoothstep(2.5, 2.1, _ac); gosto = smoothstep(2.0, 2.5, _ac)
	b *= vivo * (0.90 + 0.10 * sin(t * 2.1)); var pul := absf(sin(t * 7.0)) * gosto; var alto := sin(clampf((_ac - 0.60) / 0.45, 0.0, 1.0) * PI) * 0.34 if _ac > 0.6 else 0.0
	# corpo
	var ruim := 1.0 if bebe else 0.25; var voa := Vector3(sin(t * 2.3) * 0.12, 0.16 * sin(t * 3.1) + 0.10 * sin(t * 7.3) - 0.10 * maxf(sin(t * 1.7), 0.0), sin(t * 1.9) * 0.08) * _ar * ruim
	_corpo.position = voa + Vector3(0, absf(sin(_fase)) * 0.018 * passo * float(TAM[tipo]) + alto + 0.10 * pul - 0.035 * tr + 0.004 * sin(t * 1.9) * vivo, 0) + Vector3(0, 0.40 * float(TAM[tipo]) * _cai, 0)
	_corpo.rotation = Vector3(0.10 * _olha - 0.30 * tr + (0.30 + 0.16 * sin(t * 2.7)) * _ar * ruim + 0.25 * susto, sin(_fase * 0.5) * 0.20 * torto + ver * 0.75 + 0.22 * sin(t * 5.0) * gosto + sin(t * 1.3) * 0.25 * _ar * ruim, sin(_fase) * 0.10 * torto + 0.16 * tr + sin(t * 2.1) * 0.30 * _ar * ruim + PI * 0.96 * _cai)
	# cabeça
	var alvo := Vector3(0.06 * sin(t * 0.9), 0.22 * sin(t * 0.5 + _acaso * 6.0), 0.06 * sin(t * 0.7)) * vivo
	if e.has("olhar"): var o: Vector3 = e.olhar; var d := global_basis.orthonormalized().inverse() * (o - global_position - Vector3(0, 0.4, 0)); d = d.normalized(); alvo = Vector3(clampf(asin(clampf(d.y, -1, 1)), -0.5, 0.75), clampf(-atan2(d.x, -d.z), -0.9, 0.9), 0.0)
	alvo = alvo.lerp(Vector3(0.62, 0.10 * sin(t * 0.8), 0.16 * sin(t * 0.6)), _olha) + Vector3(0.35 * tr + 0.30 * susto, 0.85 * ver, 0.22 * ver + 0.15 * sin(t * 5.0) * gosto); _cab = _cab.lerp(alvo, 1.0 - exp(-dt * 9.0))
	_prox -= dt; if _prox < 0.0: _prox = randf_range(1.6, 4.5); _pisca = 1.0
	_pisca = maxf(0.0, _pisca - dt * 6.0); var fecha := lerpf(clampf(maxf(sin(_pisca * PI), 0.45 * tr) - 0.12 * _olha, 0.0, 1.0), 0.93, _cai) * (1.0 - susto); var abre := clampf(0.95 * _ar + 0.30 * tr + 0.55 * susto + 0.18 * gosto + 0.05 * _cai, 0.0, 1.1)
	_m.set_instance_shader_parameter("pose", Vector4(_fase, passo * (1.15 if bebe else 0.85) + 0.8 * tr * float(bebe), _ar, _cai)); _m.set_instance_shader_parameter("cabeca", Vector4(_cab.x, _cab.y, _cab.z, abre)); _m.set_instance_shader_parameter("cara", Vector4(b, _tom, fecha, clampf(0.25 * _olha + 0.75 * gosto, 0.0, 1.0) * vivo)); _m.set_instance_shader_parameter("jeito", Vector4(clampf(0.75 + 0.35 * _olha + 0.4 * susto + 0.25 * gosto - 0.5 * tr, 0.0, 1.2) * vivo, 0.10 * sin(t * 1.9) * vivo - 0.10 * gosto + 0.18 * _ar, clarao, _acaso))
	_asas.visible = _ar > 0.05; if _asas.visible: _asas.set_instance_shader_parameter("asa", Vector4(0.90 * _ar, 0.35, _acaso * 6.0, _ar)); _asas.set_instance_shader_parameter("asa2", Vector4(0.0, 0.42, b, 0.0))
	var br := b + clarao; _halo.visible = br > 0.03; _halo.set_instance_shader_parameter("cor", Vector4(1.0, 0.40, 0.07, 0.24 * br)); if _luz != null and com_luz: _luz.light_energy = 2.2 * br * float(TAM[tipo]); _luz.visible = br > 0.02
## vira alma: só luz dourada. v 0..1 é o quanto ela está presente (junta-se e desfaz-se em grãos de luz)
var _mal: ShaderMaterial
func alma(v: float) -> void:
	if _mal == null: _mal = _mat("povo_corpo").duplicate(); _mal.set_shader_parameter("alma", 1.0); _m.material_override = _mal; _m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mal.set_shader_parameter("presenca", v); visible = v > 0.01; _halo.scale = Vector3.ONE * maxf(v, 0.01)
static func ovo() -> Node3D: var o := Ovo.new(); o.monta(); return o
## ovo de 1,2 de altura sobre o ninho; origem no chão. k 0..0,5 racha, 0,5..1 abre em pétalas e perde o alto; em 1 fica a tigela aberta
class Ovo extends Node3D:
	var _casca: MeshInstance3D; var _mc: ShaderMaterial; var _luz: OmniLight3D; var _halo: MeshInstance3D; var _t := 0.0; var _ant := 0.0; var _clarao := 0.0
	func monta() -> void:
		var O := HeroiOficina; _mc = ShaderMaterial.new(); _mc.shader = load("res://shaders/povo_ovo.gdshader")
		for p: Array in [["reflexo", "reflexo"], ["poros", "poros_n"], ["racha_tex", "racha"], ["ruido", "ruido"], ["pelicula", "pelicula"]]: _mc.set_shader_parameter(p[0], O.tex(p[1]))
		_casca = MeshInstance3D.new(); _casca.mesh = BesouroPovo.malha("ovo"); _casca.material_override = _mc; _casca.extra_cull_margin = 0.8; _casca.lod_bias = 4.0; _casca.layers = CAMADA; add_child(_casca)
		var mn := ShaderMaterial.new(); mn.shader = load("res://shaders/estatua_raiz.gdshader"); for p: Array in [["casca_c", "mata_casca_cor.jpg"], ["casca_r", "mata_casca_rel.jpg"], ["musgo_c", "mata_musgo_cor.jpg"], ["musgo_r", "mata_musgo_rel.jpg"]]: mn.set_shader_parameter(p[0], load("res://assets/texturas/" + p[1]))
		mn.set_shader_parameter("ruido", O.tex("ruido")); mn.set_shader_parameter("floresce", 1.0); var n := MeshInstance3D.new(); n.mesh = BesouroPovo.malha("ninho"); n.material_override = mn; add_child(n)
		_luz = OmniLight3D.new(); _luz.position = Vector3(0, 0.72, 0); _luz.light_color = Color(1, 0.62, 0.26); _luz.omni_range = 5.0; _luz.omni_attenuation = 1.0; _luz.light_cull_mask = 0xFFFFF & ~CAMADA; add_child(_luz)
		var q := QuadMesh.new(); q.size = Vector2.ONE; _halo = MeshInstance3D.new(); _halo.mesh = q; _halo.material_override = O.mat_de("brilho", "fx_brilho", {"ruido": O.tex("ruido")}, false); _halo.position = Vector3(0, 0.75, 0); _halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _halo.extra_cull_margin = 2.0; add_child(_halo); _halo.set_instance_shader_parameter("par", Vector4(2.6, 0.0, 0.2, 1.0))
	func mostrar(k: float, brilho: float, dt: float) -> void:
		_t += dt; if k >= 0.5 and _ant < 0.5 and _ant > 0.0: _clarao = 1.0
		_ant = k; _clarao = maxf(0.0, _clarao - dt * 1.2); _mc.set_shader_parameter("k", k); _mc.set_shader_parameter("luz", brilho + _clarao * 0.6); _mc.set_shader_parameter("relogio", _t)
		var b := brilho * (0.45 + 0.9 * smoothstep(0.1, 0.5, k)) + _clarao * 1.6; _luz.light_energy = 0.55 * b; _luz.visible = b > 0.01; _halo.set_instance_shader_parameter("cor", Vector4(1.0, 0.45, 0.09, 0.16 * b)); _halo.visible = b > 0.02
