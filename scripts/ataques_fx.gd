class_name AtaquesFx
extends Node3D
## O que se vê dos golpes de Ataques: o jorro, a ventania, a luz do ferrão com a mira, as poças de gosma, o alcance do guincho e as estrelas de quem ficou tonto.
## A regra não sabe que isto existe; Principal chama `mostrar` a cada quadro e `evento` para o que aconteceu.
const VERDE := Color(0.50, 1.0, 0.14); const RUBRO := Color(1.0, 0.10, 0.14); const N_EST := 6
var fx: Efeitos; var _tiro: MeshInstance3D; var _mira: MeshInstance3D; var _jato: MeshInstance3D; var _raio: MeshInstance3D; var _gos := {}; var _livres: Array[MeshInstance3D] = []; var _est: MultiMesh; var _luz: OmniLight3D; var _jk := 0.0; var _jq := {}; var _tk := 0.0; var _gk := 0.0; var _go := Vector3.ZERO; var _aquece := 0; var _esf: SphereMesh; var _mg: ShaderMaterial
func montar(f: Efeitos) -> void:
	fx = f; var ru := HeroiOficina.tex("ruido"); var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = _mat("ataque_feixe", ru); _tiro = _no(q); _mira = _no(q)
	var tubo := _tubo(); tubo.surface_set_material(0, _mat("ataque_jato", ru)); _jato = _no(tubo); _jato.top_level = true; _jato.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800)
	_esf = SphereMesh.new(); _esf.radius = 1.0; _esf.height = 2.0; _esf.radial_segments = 36; _esf.rings = 18; _mg = _mat("ataque_gosma", ru); _esf.material = _mg
	for i in Ataques.GOSMAS: _livres.append(_bolha())
	var es := SphereMesh.new(); es.radius = 1.0; es.height = 2.0; es.radial_segments = 48; es.rings = 24; es.material = _mat("terras_som", ru); _raio = _no(es); _raio.set_instance_shader_parameter("cor", Color(1.0, 0.62, 0.22, 1.0))
	var sm := MultiMesh.new(); sm.transform_format = MultiMesh.TRANSFORM_3D; sm.use_colors = true; var sq := QuadMesh.new(); sq.size = Vector2.ONE; sq.material = _mat("ataque_tonto", null); sm.mesh = sq; sm.instance_count = N_EST; sm.visible_instance_count = 0; _est = sm
	var sn := MultiMeshInstance3D.new(); sn.multimesh = sm; sn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; sn.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); add_child(sn); _luz = OmniLight3D.new(); _luz.shadow_enabled = false; _luz.omni_range = 22.0; _luz.visible = false; add_child(_luz)
func _mat(nome: String, ru: Texture2D) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % nome); if ru != null: m.set_shader_parameter("ruido", ru)
	return m
func _no(m: Mesh) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(Vector3.ONE * -200, Vector3.ONE * 400); i.visible = false; add_child(i); return i
func _bolha() -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = _esf; i.extra_cull_margin = 2.0; i.visible = false; add_child(i); return i
## tubo de um metro; UV.x é a volta, UV.y vai da boca à ponta (o shader põe no lugar)
func _tubo() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var na := 18; var nl := 40
	for i in nl: for k in na: for q: Array in [[i, k], [i + 1, k], [i + 1, k + 1], [i, k], [i + 1, k + 1], [i, k + 1]]: var a: float = q[1] * TAU / na; st.set_uv(Vector2(float(q[1]) / na, float(q[0]) / nl)); st.set_normal(Vector3(cos(a), 0, sin(a))); st.add_vertex(Vector3(cos(a), float(q[0]) / nl, sin(a)))
	return st.commit()
func apaga() -> void:
	for x: MeshInstance3D in [_tiro, _mira, _jato, _raio]: x.visible = false
	for id: int in _gos.keys(): _solta(id)
	_est.visible_instance_count = 0; _luz.visible = false; _jk = 0.0; _tk = 0.0; _gk = 0.0; _jq = {}
func _solta(id: int) -> void: var m: MeshInstance3D = _gos[id]; m.visible = false; _livres.append(m); _gos.erase(id)
func _p4(v: Vector3, w := 0.0) -> Vector4: return Vector4(v.x, v.y, v.z, w)
func _liga(m: MeshInstance3D, de: Vector3, ate: Vector3, par: Vector4) -> void: m.set_instance_shader_parameter("de", _p4(de)); m.set_instance_shader_parameter("ate", _p4(ate)); m.set_instance_shader_parameter("par", par); m.visible = true
## ferrao: a ponta do ferrão desenhado (o feixe sai dela, não do centro que a regra usa)
func mostrar(n: Noite, p: Vector3, ferrao: Vector3, dt: float) -> void:
	if _aquece < 4: _aquecer()
	else: _feixes(n, ferrao, dt); _guincho(n, dt)
	var vivos := {}
	for g in n.gosmas:
		vivos[g.id] = true; if not _gos.has(g.id): if not _livres.is_empty(): _gos[g.id] = _livres.pop_back()
		if not _gos.has(g.id): continue
		var m: MeshInstance3D = _gos[g.id]; var r: float = g.r; m.visible = true; m.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * r * lerpf(0.25, 1.0, g.nasceu)), g.pos); m.set_instance_shader_parameter("par", Vector4(clampf(r / Ataques.GOSMA_MAX, 0, 1), clampf(g.k, 0, 1) if g.acao == "morre" else 0.0, fposmod(float(g.id) * 0.618, 1.0), clampf(float(g.dano) / (10.0 + 11.0 * r), 0, 1)))
	for id: int in _gos.keys(): if not vivos.has(id): _solta(id)
	# estrelas rodando na cabeça
	_tk = move_toward(_tk, 1.0 if n.h.tonto > 0.0 else 0.0, dt * 5.0); _est.visible_instance_count = N_EST if _tk > 0.01 else 0
	if _tk > 0.01:
		var cam := get_viewport().get_camera_3d(); var b := cam.global_basis.orthonormalized() if cam else Basis.IDENTITY; var t: float = n.h.t
		for i in N_EST: var a := t * 4.2 + i * TAU / N_EST; var q := p + Vector3(cos(a) * 1.05, 0.95 + 0.14 * sin(a * 2.0 + t), sin(a) * 1.05); _est.set_instance_transform(i, Transform3D(b.rotated(b.z, t * 3.0 + i) * Basis.from_scale(Vector3.ONE * (0.34 + 0.08 * sin(t * 9.0 + i)) * _tk), q)); _est.set_instance_color(i, Color(1.0, 0.78, 0.30, 1.3 * _tk))
func _feixes(n: Noite, ferrao: Vector3, dt: float) -> void:
	var x: Variant = n.chefe.get("feixe") if n.chefe != null and n.chefe.acao != "morre" else null; var tp: String = x.tipo if x != null else ""; _tiro.visible = false; _mira.visible = false; _luz.visible = false
	if tp in ["agua", "ar"]: _jq = x; _jk = move_toward(_jk, clampf(x.forca, 0.0, 1.0), dt * 9.0)
	else: _jk = move_toward(_jk, 0.0, dt * 5.0)
	if _jk > 0.01 and not _jq.is_empty():
		var l: float = (_jq.ate as Vector3).distance_to(_jq.de); if _jq.tipo == "agua": _liga(_jato, _jq.de, _jq.ate, Vector4(0.62, 0.8 + minf(l, 40.0) * 0.022, _jk, 0.0))
		else: _liga(_jato, _jq.de, _jq.ate, Vector4(1.0, 1.0 + l * 0.30, _jk, 1.0))
	else: _jato.visible = false
	if tp == "mira": _liga(_mira, ferrao, x.ate, Vector4(0.55, x.forca, 0.0, 1.0))
	elif tp == "laser":
		_liga(_tiro, ferrao, x.ate, Vector4(4.4 * (0.35 + 0.65 * float(x.forca)), 1.1 * float(x.forca), 0.0, 0.0)); _luz.visible = true; _luz.light_color = RUBRO; _luz.light_energy = 7.0 * float(x.forca); _luz.global_position = (x.ate as Vector3).lerp(ferrao, 0.06)
## a bolha de ar que mostra até onde o grito vai pegar
func _guincho(n: Noite, dt: float) -> void:
	var on: bool = n.chefe != null and n.chefe.acao == "guincho" and n.chefe.k < Ataques.GUINCHO; _gk = move_toward(_gk, 1.0 if on else 0.0, dt * (2.5 if on else 6.0)); _raio.visible = _gk > 0.01
	if not _raio.visible: return
	if on: _go = n.chefe.pos
	_raio.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * Ataques.RAIO_GUINCHO * 1.12), _go); _raio.set_instance_shader_parameter("par", Vector4(Ataques.RAIO_GUINCHO * lerpf(0.55, 1.0, _gk), _gk * 0.8, 0.2, 0))
## compila tudo longe dos olhos antes da primeira luta
func _aquecer() -> void:
	_aquece += 1; var cam := get_viewport().get_camera_3d(); if cam == null: return
	var o := cam.global_position - cam.global_basis.z * 6.0; var on := _aquece < 4
	for m: MeshInstance3D in [_tiro, _mira, _jato]: _liga(m, o, o + Vector3.UP * 0.01, Vector4(0.001, 0.001, 0.02, 0.0)); m.visible = on
	_raio.global_transform = Transform3D(Basis.from_scale(Vector3.ONE * 0.001), o); _raio.set_instance_shader_parameter("par", Vector4(0.0, 0.0, 0.0, 0.0)); _raio.visible = on; var b := _livres[0]; b.global_transform = _raio.global_transform; b.visible = on
	_est.visible_instance_count = 1 if on else 0; _est.set_instance_transform(0, _raio.global_transform); _est.set_instance_color(0, Color(0, 0, 0, 0))
## o que aconteceu: devolve true se o evento era daqui. J é o Principal
func evento(e: Array, J: Node, mudo: bool) -> bool:
	var p: Vector3 = e[1]; var d: Vector3 = e[2]; var v: float = e[3]; var som := ""; var db := 0.0; var treme := 0.0; var perto := clampf(1.0 - p.distance_to(J.n.h.pos) / 60.0, 0.0, 1.0)
	match String(e[0]):
		"louva_ergue": som = "louva_asas"; db = -4.0
		"louva_espinho": som = "louva_espinho"; fx._clarao(p, Color(0.75, 1.0, 0.45), 1.8, 0.16); fx.solta("poeira", p, d, 0.35)
		"espinho_bate": som = "farpa"; db = -5.0; fx.solta("impacto_casca", p, d, 0.7)
		"lacraia_bola": som = "lacraia_bola"; treme = 0.3; fx.solta("poeira", p, Vector3.UP, 2.0)
		"gosma_cai": som = "gosma_bate"; fx._rajada("mote", p, Vector3.UP, Color(0.5, 1.2, 0.15), 0.35, 0.8, 0.8)
		"gosma_estoura": som = "gosma_estoura"; treme = 0.30 * perto; fx._clarao(p, VERDE, 1.6 + v * 0.9, 0.26, 1.0, 0.8); fx._rajada("mote", p, Vector3.UP, Color(0.55, 1.4, 0.15), 0.5 + 0.2 * v, 1.0 + 0.25 * v, 1.1); fx._acende(p, VERDE, 3.0 + v, 6.0 + v * 2.0, 0.25)
		"urutau_puxa": som = "urutau_puxa"
		"urutau_guincho": som = "urutau_guincho"; treme = 0.75 * perto; fx.solta("coaxo", p, Vector3.UP, v); fx._nova(p, v * 0.55, 0.45, 0.6)
		"tonto": som = "tonto"; if not mudo: J.ui.legenda("O grito deixou ele tonto.", 1.6)
		"sapo_jorro": som = "sapo_enche"
		"sapo_jato": som = "sapo_jato"; treme = 0.4 * perto
		"teiu_inspira": som = "teiu_sopro"; db = 5.0
		"teiu_ventania": som = "teiu_ventania"; treme = 0.5 * perto; fx.solta("poeira", p, d, 2.4)
		"derruba": treme = 0.6; fx.solta("poeira", p, Vector3.DOWN, 1.4); fx._nova(p, 5.0, 0.4, 0.5)
		"breu_carrega": som = "breu_carrega"
		"breu_laser": som = "breu_laser"; treme = 0.45 * perto; fx._clarao(p, RUBRO, 5.0, 0.22, 1.0, 0.6)
		"breu_queima": treme = 0.35 * perto; fx._clarao(p, RUBRO, 5.5, 0.30, 1.0, 0.8); fx._rajada("faisca", p, d, Color(1.9, 0.35, 0.30), 0.9, 1.3, 1.1); fx._acende(p, RUBRO, 7.0, 15.0, 0.30); fx.solta("poeira", p, d, 1.0)
		_: return false
	if not mudo and som != "": Som.tocar(som, Vector3.INF if som == "tonto" else p, db)
	if treme > 0.0 and not mudo: J.cam.treme(treme)
	return true
