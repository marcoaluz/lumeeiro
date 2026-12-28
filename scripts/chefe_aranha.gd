extends Node3D
## A Tecelã: oito patas plantadas por cinemática inversa em qualquer superfície (c.cima), corpo de veludo, abdômen de vidro com os vaga-lumes sumidos lá dentro.
## Com Dados.opcoes.aracno ela vira uma lanterna viva: o mesmo vidro, um botão de luz no lugar da cabeça, e oito fitas de seda no lugar das patas (mesmos pés, mesmas ações).
## Pose = vetor de números (enum); a troca de ação guarda a pose anterior e mistura. Patas: ou estão num ponto do mundo, ou num ponto preso ao corpo (levantada, dobrada, pendurada).
const RES := "res://assets/malhas/chefe_aranha.res"; const MAPA := "res://assets/texturas/chefe_aranha_vidro.png"; const RUIDO := "res://assets/texturas/heroi_ruido.png"; const NL := 36; const NE := 420; const ESTOURA := 0.42; const RACHA := 0.28
enum { ALT, REC, PIT, ROL, GUI, ABP, ABY, QUE, PRE, PAL, CUR, TRE, ACE, AGI, PEN, ALE, SIN, NP }
const MIST := {"anda": 0.45, "bote": 0.16, "teia": 0.35, "ovos": 0.5, "fio": 0.7, "surge": 0.01, "danca": 0.45, "atordoado": 0.40, "morre": 0.6}
# pontas das patas em repouso, lado direito, no espaço do nó (y = superfície)
const CASA := [Vector3(8.2, 0, -14.2), Vector3(13.4, 0, -7.2), Vector3(13.2, 0, 2.8), Vector3(9.2, 0, 13.0)]
const RUMO := [Vector3(0.58, 0.1, -0.81), Vector3(0.95, 0.1, -0.30), Vector3(0.97, 0.1, 0.22), Vector3(0.66, 0.1, 0.75)]
static var _cache := {}
var manso := false; var esq := Skeleton3D.new(); var ix := {}; var lo := PackedInt32Array(); var quel := PackedInt32Array(); var palpo := PackedInt32Array()
var vidro := MeshInstance3D.new(); var gaiola := MeshInstance3D.new(); var fio := MeshInstance3D.new(); var enxame := MultiMeshInstance3D.new(); var luz := OmniLight3D.new(); var pelos: Array[MeshInstance3D] = []; var fitas: Array[MeshInstance3D] = []; var m_fita: Array[ShaderMaterial] = []; var botao: Array[MeshInstance3D] = []; var m_botao: Array[ShaderMaterial] = []; var nos: Array[Vector3] = []
var m_pele: ShaderMaterial; var m_pelo: ShaderMaterial; var m_olho: ShaderMaterial; var m_vidro: ShaderMaterial; var m_gaiola: ShaderMaterial; var m_fio: ShaderMaterial; var m_enxame: ShaderMaterial
var TOR := Vector3(0, 7, -2.5); var PED := Vector3.ZERO; var VID := Vector3.ZERO; var EIX := Vector3.ONE; var seg := PackedFloat32Array(); var tam := PackedFloat32Array(); var qua: Array[Vector3] = []; var sup: Array = []
var pose := PackedFloat32Array(); var de := PackedFloat32Array(); var alvo := PackedFloat32Array(); var mist := 1.0; var acao := ""; var pri := true; var t := 0.0; var t_acao := 0.0; var pisca := 0.0; var tranco := 0.0; var agito := 0.0; var brilho := 0.5; var chaga := 0.0; var golpe := Vector3(1.5, 2.8, 1.0)
var pes: Array[Vector3] = []; var pde: Array[Vector3] = []; var pk := PackedFloat32Array(); var war := PackedFloat32Array(); var tar: Array[Vector3] = []; var vel := Vector3.ZERO; var pos_ant := Vector3.ZERO; var acel := Vector3.ZERO; var grupo := 0
var m_ab := Vector2.ZERO; var v_ab := Vector2.ZERO; var m_al := 0.0; var v_al := 0.0; var cab := Vector2.ZERO; var cab_a := Vector2.ZERO; var t_sac := 0.0; var desvio := Vector3.ZERO; var torax_ant := Vector3.INF; var estourou := false
var lp: Array[Vector3] = []; var lv: Array[Vector3] = []; var lt := PackedFloat32Array(); var lb := PackedFloat32Array(); var lf := PackedFloat32Array(); var lu := PackedVector4Array(); var rg := RandomNumberGenerator.new()
static func preparar() -> void:
	if not _cache.is_empty(): return
	var r: Resource = load(RES); _cache = {"m": r.get_meta("malhas"), "d": r.get_meta("dados"), "v": load(MAPA), "r": load(RUIDO), "g": load("res://assets/texturas/heroi_poros_n.png")}
	for s: String in ["pele", "pelo", "olho", "vidro", "gaiola", "fio", "enxame", "fita"]: _cache["s_" + s] = load("res://shaders/chefe_aranha_%s.gdshader" % s)
static func fita(n: int, m := 1) -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var ii := PackedInt32Array()
	for i in n + 1: for l in m + 1: v.append(Vector3(l, i, 0)); u.append(Vector2(float(l) / m, float(i) / n))
	for i in n: for l in m: var q := i * (m + 1) + l; ii.append_array([q, q + 1, q + m + 1, q + 1, q + m + 2, q + m + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ii; var r := ArrayMesh.new(); r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return r
func _peca(n: String, mat: Material, osso: bool) -> MeshInstance3D:
	var g := MeshInstance3D.new(); g.mesh = _cache.m[n]; g.material_override = mat; g.name = n; esq.add_child(g)
	if osso: g.skin = esq.get_meta("pele"); g.skeleton = NodePath(".."); g.custom_aabb = AABB(Vector3(-24, -24, -26), Vector3(48, 52, 54))
	return g
func montar() -> void:
	preparar(); rg.seed = 21; manso = bool(ChefeModelo.opcao("aracno", false)); var d: Dictionary = _cache.d; PED = _v(d.ped); VID = _v(d.vidro); EIX = _v(d.eixos); tam = PackedFloat32Array(d.tam)
	for s: Array in d.seg: seg.append(float(s[1]))
	for o: Array in d.ossos:
		var i := esq.add_bone(o[0]); ix[o[0]] = i; var p := _v(o[2])
		if o[1] >= 0: esq.set_bone_parent(i, int(o[1])); p -= _v(d.ossos[int(o[1])][2])
		esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, p))
	esq.reset_bone_poses(); add_child(esq); esq.set_meta("pele", esq.create_skin_from_rest_transforms())
	for i in 4:
		for l: String in ["D", "E"]:
			qua.append(esq.get_bone_rest(ix["coxa%d%s" % [i, l]]).origin)
			for s: Array in d.seg: lo.append(ix["%s%d%s" % [s[0], i, l]])
	for l: String in ["D", "E"]:
		quel.append(ix["quel" + l]); quel.append(ix["presa" + l])
		for k in 3: palpo.append(ix["palpo%d%s" % [k, l]])
	m_pele = ChefeModelo.material("chefe_aranha_pele"); m_pelo = ChefeModelo.material("chefe_aranha_pelo", {"contorno": Vector3(0.75, 1.0, 2.6)}); m_olho = ChefeModelo.material("chefe_aranha_olho"); m_vidro = ChefeModelo.material("chefe_aranha_vidro", {"mapa": _cache.v, "ruido": _cache.r, "eixos": EIX, "quantos": NL if int(ChefeModelo.opcao("qualidade", 1)) > 0 else 20}); m_gaiola = ChefeModelo.material("chefe_aranha_gaiola", {"eixos": EIX}); m_fio = ChefeModelo.material("chefe_aranha_fio"); m_enxame = ChefeModelo.material("chefe_aranha_enxame")
	if manso: _monta_manso()
	else:
		_peca("pele", m_pele, true); var ol := _peca("olho", m_olho, true); ol.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for n: String in ["pelo", "pelo_l"]: var g := _peca(n, m_pelo, true); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pelos.append(g)
		var al: float = [30.0, 55.0, 80.0][clampi(int(ChefeModelo.opcao("qualidade", 1)), 0, 2)]; pelos[0].visibility_range_end = al; pelos[1].visibility_range_begin = al; pelos[1].visibility_range_end = 190.0
	for x: Array in [[vidro, "vidro", m_vidro], [gaiola, "gaiola", m_gaiola]]: x[0].mesh = _cache.m[x[1]]; x[0].material_override = x[2]; x[0].name = x[1]; x[0].custom_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18)); esq.add_child(x[0])
	fio.mesh = fita(28); fio.material_override = m_fio; fio.top_level = true; fio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; fio.visible = false; add_child(fio)
	var q := QuadMesh.new(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = NE
	for i in NE: mm.set_instance_transform(i, Transform3D.IDENTITY); mm.set_instance_custom_data(i, Color(rg.randf(), rg.randf(), rg.randf(), rg.randf()))
	enxame.multimesh = mm; enxame.material_override = m_enxame; enxame.top_level = true; enxame.visible = false; enxame.custom_aabb = AABB(Vector3(-60, -30, -60), Vector3(120, 160, 120)); enxame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(enxame)
	luz.light_color = Color(1.0, 0.60, 0.22); luz.omni_range = 30.0; luz.omni_attenuation = 1.25; luz.light_volumetric_fog_energy = 0.5; luz.light_specular = 0.6; esq.add_child(luz)
	pose.resize(NP); de.resize(NP); alvo.resize(NP); pk.resize(8); war.resize(8); lt.resize(NL); lb.resize(NL); lf.resize(NL); lu.resize(NL); sup.resize(8)
	for i in 8: pes.append(Vector3.ZERO); pde.append(Vector3.ZERO); tar.append(Vector3.ZERO); pk[i] = 1.0
	for i in NL: var r := Vector3(rg.randfn(), rg.randfn(), rg.randfn()).normalized() * pow(rg.randf(), 0.4) * 0.8; lp.append(r * EIX); lv.append(Vector3.ZERO); lf[i] = rg.randf() * TAU; lt[i] = rg.randf()
func _monta_manso() -> void:
	var f := fita(56, 4)
	for i in 14: var mt := ChefeModelo.material("chefe_aranha_fita", {"fase": i * 1.37, "largo": 1.15 if i < 8 else (0.55 if i < 11 else 0.8)}); var g := MeshInstance3D.new(); g.mesh = f; g.material_override = mt; g.top_level = true; g.name = "fita%d" % i; g.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); add_child(g); fitas.append(g); m_fita.append(mt)
	m_botao = [ChefeModelo.material("chefe_aranha_vidro", {"mapa": _cache.v, "ruido": _cache.r, "eixos": EIX, "quantos": 7}), ChefeModelo.material("chefe_aranha_gaiola", {"eixos": EIX})]
	for i in 2: var g := MeshInstance3D.new(); g.mesh = _cache.m[["vidro", "gaiola"][i]]; g.material_override = m_botao[i]; g.name = "botao%d" % i; esq.add_child(g); botao.append(g)
	var lb_ := PackedVector4Array(); lb_.resize(NL); m_botao[0].set_shader_parameter("lumes", lb_); nos.resize(24)
## Fitas e botão de luz da versão mansa: seguem os mesmos quadris, joelhos e pés que as patas usariam
func _mostra_manso(some: float, mur: float) -> void:
	var g := global_transform; var tr := esq.get_bone_global_pose(ix.torax); var bo := tr * Transform3D(Basis(Vector3.UP, sin(t * 0.8) * 0.12) * Basis(Vector3.RIGHT, 0.25 + 0.10 * sin(t * 1.3)) * Basis.from_scale(Vector3.ONE * (0.40 + 0.03 * pose[ALE])), Vector3(0, 0.1, -2.2)); var br := brilho * 0.55 + pose[ALE] * 0.9
	for i in 2: botao[i].transform = bo; m_botao[i].set_shader_parameter("tempo", t); m_botao[i].set_shader_parameter("luz", br * (1.0 - mur)); m_botao[i].set_shader_parameter("pisca", pisca * 0.7); m_botao[i].set_shader_parameter("some", some); botao[i].visible = some < 0.98
	var lm := PackedVector4Array(); lm.resize(NL)
	for i in 7: var a := t * (0.9 + 0.13 * i) + i * 2.1; lm[i] = Vector4(cos(a) * 1.7, sin(a * 1.3) * 1.5, sin(a) * 2.2, (0.35 + 0.65 * absf(sin(t * 1.6 + i))) * br * (1.0 - mur))
	m_botao[0].set_shader_parameter("lumes", lm); m_botao[0].set_shader_parameter("racha", 0.0); var up := g.basis.y; var gb := g * esq.transform; var vd := gb * esq.get_bone_global_pose(ix.abdome) * Transform3D(Basis.IDENTITY, VID); var bg := g * bo
	for i in 14:
		var a: Vector3; var b: Vector3; var e: Vector3; var f: Vector3
		if i < 8: a = g * nos[i * 3]; f = g * nos[i * 3 + 2]; var j := g * nos[i * 3 + 1]; b = a.lerp(j, 0.95); e = f + (j - f) * 0.42 + up * 0.8; f += (f - a).slide(up).limit_length(1.0) * 1.2
		elif i < 11: var w := (i - 8) * TAU / 3.0 + t * 0.4; a = vd * Vector3(cos(w) * 1.3, sin(w) * 1.2, -EIX.z * 0.93); f = bg * Vector3(cos(w + 2.0) * 1.0, sin(w + 2.0) * 1.0, EIX.z * 0.95); b = a.lerp(f, 0.35) + vd.basis * Vector3(cos(w), sin(w), 0) * 1.1; e = a.lerp(f, 0.7) - vd.basis * Vector3(cos(w), sin(w), 0) * 0.9
		else: var w := (i - 11) * TAU / 3.0 + 0.5; a = vd * Vector3(cos(w) * 0.4, sin(w) * 0.4, EIX.z + 0.4); var fo := vd.basis.z; b = a + fo * 2.2; e = b + fo * 1.4 - up * 1.6 - vel * 0.05; f = e - up * 2.6 + vd.basis.x * sin(t * 1.2 + i) * 1.4 - vel * 0.10
		var m := m_fita[i]; m.set_shader_parameter("p0", a); m.set_shader_parameter("p1", b); m.set_shader_parameter("p2", e); m.set_shader_parameter("p3", f); m.set_shader_parameter("tempo", t); m.set_shader_parameter("onda", (0.55 if i < 8 else 0.25) * (1.0 - 0.5 * mur) + pose[TRE] * 0.25); m.set_shader_parameter("luz", brilho * (1.0 - mur)); m.set_shader_parameter("some", some); m.set_shader_parameter("pisca", pisca); fitas[i].visible = some < 0.98
static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func evento(n: String) -> void:
	if n == "dano": pisca = 1.0; tranco = 1.0; agito = 1.0; golpe = Vector3(rg.randf_range(-3, 3), rg.randf_range(0, 3.4), rg.randf_range(-3, 3))
	elif n == "morte": pisca = 1.0; agito = 1.0
func _p(d: Dictionary) -> void:
	for k: int in d: alvo[k] = d[k]
func _alvos(a: String, k: float) -> void:
	alvo.fill(0.0); var resp := sin(t * 1.5); _p({ALT: resp * 0.12, ABP: 0.24 + 0.03 * sin(t * 1.5 - 0.7), QUE: 0.05, PRE: 0.1, PAL: 0.12 + 0.12 * sin(t * 5.0) * smoothstep(0.2, 0.9, sin(t * 0.7)), SIN: 0.2, AGI: 0.12})
	match a:
		"anda": var v := clampf(vel.length() / 10.0, 0.0, 1.0); _p({PIT: -0.03 * v, ALT: resp * 0.12 - 0.4 * v, QUE: 0.10 + 0.15 * v})
		"bote":
			var ar := smoothstep(0.0, 0.16, k) * (1.0 - smoothstep(0.25, 0.32, k)); var vo := smoothstep(0.27, 0.36, k) * (1.0 - smoothstep(0.82, 0.90, k)); var po := smoothstep(0.86, 0.91, k) * (1.0 - smoothstep(0.93, 1.0, k))
			_p({ALT: -2.6 * ar - 2.4 * po + 0.6 * vo, REC: -1.8 * ar, PIT: 0.34 * ar + lerpf(0.42, -0.35, smoothstep(0.38, 0.86, k)) * vo, ABP: -0.15 * ar + 0.25 * vo, QUE: maxf(ar, vo) + 0.3 * po, PRE: maxf(ar, vo), PAL: ar + vo, TRE: 0.6 * ar, ALE: ar + 0.5 * vo, AGI: 0.6, ACE: 0.25 * ar})
		"teia":
			var ar := smoothstep(0.0, 0.30, k) * (1.0 - smoothstep(0.82, 1.0, k)); var tiro := 0.0
			for q: float in [0.40, 0.55, 0.70]: tiro = maxf(tiro, smoothstep(q - 0.01, q + 0.015, k) * exp(-maxf(k - q - 0.015, 0.0) * 22.0))
			_p({ALT: 3.4 * ar + 0.8 * tiro, REC: -1.2 * ar - 1.2 * tiro, PIT: 0.34 * ar + 0.16 * tiro, ABP: -2.02 * ar + 0.22 * tiro, QUE: 0.3 * ar, PAL: 0.6 * ar, TRE: 0.5 * ar * (1.0 - smoothstep(0.38, 0.42, k)), ACE: 0.45 * ar + 0.7 * tiro, AGI: 0.4 + 0.6 * tiro, SIN: 0.6})
		"ovos": var ar := smoothstep(0.0, 0.25, k) * (1.0 - smoothstep(0.88, 1.0, k)); var e := 0.5 + 0.5 * sin(t * 6.5); _p({ALT: -1.7 * ar + 0.25 * e * ar, PIT: 0.24 * ar, ABP: -0.30 * ar - 0.06 * e * ar, ACE: 0.35 * ar * e, SIN: 0.9, AGI: 0.35, PAL: 0.2, TRE: 0.15 * ar})
		"fio":
			var av := smoothstep(0.76, 0.84, k); var ca := smoothstep(0.90, 0.95, k); _p({PEN: 1.0, ALE: av, TRE: 0.5 * av * (1.0 - ca), ACE: 0.5 * av, PIT: -1.12 + 0.75 * ca + 0.05 * sin(t * 0.9), ROL: 0.05 * sin(t * 0.7), GUI: 0.10 * sin(t * 0.6), ABP: 0.10 + 0.04 * sin(t * 1.3), QUE: 0.35 + 0.6 * av, PRE: 0.4 + 0.6 * av, PAL: 0.4, AGI: 0.3 + 0.5 * av})
		"surge": var q := smoothstep(0.74, 0.90, k); _p({PEN: 1.0 - q, PIT: lerpf(-1.12, 0.0, q), ABP: 0.12, QUE: 0.4 * (1.0 - q) + 0.7 * smoothstep(0.86, 0.95, k), PRE: 0.6 * smoothstep(0.86, 0.95, k), PAL: 0.5, ALT: -1.8 * smoothstep(0.84, 0.90, k) * (1.0 - smoothstep(0.90, 1.0, k)), AGI: 0.3, ALE: smoothstep(0.86, 0.96, k) * 0.6})
		"danca":
			var gp := 0.0
			for q: float in [0.36, 0.60, 0.82]: gp = maxf(gp, smoothstep(q - 0.035, q, k) * exp(-maxf(k - q, 0.0) * 30.0))
			var s := smoothstep(0.0, 0.12, k if k > 0.0 else 1.0) * (1.0 - smoothstep(0.93, 1.0, k)); _p({ALE: gp, ALT: 0.5 * s - 1.3 * gp + 0.4 * sin(t * 4.2) * s, REC: 1.2 * s, PIT: 0.20 * s, GUI: 0.16 * sin(t * 2.1) * s, ROL: 0.07 * sin(t * 2.1 + 0.6) * s, ABP: 1.28 * s + 0.08 * sin(t * 4.2), ABY: 0.42 * sin(t * 2.1) * s, ACE: (0.82 + 0.18 * sin(t * 4.2)) * s + 0.5 * gp, SIN: 1.0, AGI: 0.5, PAL: 0.8 * s, QUE: 0.2})
		"atordoado": _p({ALT: -3.0 + 0.12 * sin(t * 2.7), ROL: PI, PIT: -0.06 + 0.03 * sin(t * 1.9), ABP: -0.30 + 0.05 * sin(t * 2.7), CUR: 0.55, QUE: 0.5 + 0.2 * sin(t * 5.0), PRE: 0.6, PAL: 0.6, TRE: 0.45, ACE: 0.35 + 0.25 * sin(t * 6.0), AGI: 1.0, SIN: 0.4})
		"morre":
			var cai := smoothstep(0.05, 0.27, k); var ab := smoothstep(0.18, 0.40, k); _p({ALT: -4.55 * cai, PIT: 0.10 * cai, ROL: 0.05 * sin(t * 2.0) * (1.0 - cai), ABP: 0.62 * ab, CUR: smoothstep(0.30, 0.75, k), QUE: 0.5 * (1.0 - cai), PRE: 0.4 * (1.0 - cai), PAL: -0.3 * cai, TRE: 0.9 * smoothstep(0.0, 0.05, k) * (1.0 - smoothstep(0.32, 0.46, k)), SIN: 1.0, AGI: 1.0, ACE: ab})
## Onde a pata está quando não pisa: [peso, ponto no espaço do tórax (lado direito)]
func _no_ar(i: int, l: int, a: String, k: float) -> Array:
	var s := 1.0 if l == 0 else -1.0; var f := t * 4.2 + l * PI; var on := Vector3(sin(t * 1.3 + i * 1.9 + l), sin(t * 1.7 + i * 2.3 + l * 2.0), cos(t * 1.1 + i + l)) * 0.5
	match a:
		"bote":
			if k < 0.28: return [smoothstep(0.0, 0.14, k), Vector3(9.6, 11.4 + sin(t * 22.0 + l * 2.0) * 0.25, -14.0)] if i == 0 else ([0.75 * smoothstep(0.02, 0.14, k), Vector3(11.0, 3.2, -9.5)] if i == 1 else [0.0, Vector3.ZERO])
			if k < 0.89: var e := smoothstep(0.60, 0.87, k); return [1.0, ([Vector3(6.0, 3.5, -14.5), Vector3(11.0, 2.0, -9.0), Vector3(10.0, -5.0, 6.0), Vector3(5.5, -5.5, 14.0)][i] as Vector3).lerp([Vector3(7.5, -5.0, -12.5), Vector3(12.5, -6.0, -6.0), Vector3(12.0, -6.0, 5.0), Vector3(8.5, -5.5, 12.5)][i], e) + on * 0.6]
		"teia": if i == 3: var w := smoothstep(0.05, 0.25, k) * (1.0 - smoothstep(0.85, 1.0, k)); return [w * 0.0, Vector3(3.0, -5.0, 3.0)]
		"danca":
			var w := smoothstep(0.0, 0.10, k if k > 0.0 else 1.0) * (1.0 - smoothstep(0.93, 1.0, k))
			if i == 0: return [w, Vector3(13.4 + 1.5 * sin(f), 13.2 + 1.3 * cos(f), -7.8)]
			if i == 1: return [w, Vector3(18.0 + 0.8 * sin(f - 0.8), 6.8 + 1.8 * cos(f - 0.8), -4.4)]
		"fio":
			if k > 0.90: return [1.0, [Vector3(7.0, -4.5, -13.0), Vector3(12.5, -5.0, -6.5), Vector3(12.5, -4.0, 5.0), Vector3(8.0, -2.0, 13.0)][i] + on]
			var jt := 1.0 - 0.45 * smoothstep(0.76, 0.84, k); return [1.0, [Vector3(4.6, -1.5, -14.0), Vector3(12.0, 0.5, -6.0), Vector3(12.5, 2.0, 3.0), Vector3(0.8, 5.6 + l * 1.3, 14.6 + l * 1.6)][i] * (jt if i < 3 else 1.0) + on * (1.6 if i < 3 else 0.2)]
		"surge": var w := 1.0 - smoothstep(0.76, 0.86, k); return [w, [Vector3(4.6, -1.5, -14.0), Vector3(12.0, 0.5, -6.0), Vector3(12.5, 2.0, 3.0), Vector3(0.8, 5.6 + l * 1.3, 14.6 + l * 1.6)][i] + on * (1.6 if i < 3 else 0.2)]
		"atordoado": var ch := maxf(0.0, sin(t * 5.0 + i * 2.1 + l * 1.3)); return [1.0, [Vector3(2.6, -8.0, -7.5), Vector3(5.6, -9.0, -3.6), Vector3(5.6, -9.0, 1.2), Vector3(3.4, -8.0, 5.4)][i] + on * 0.8 + Vector3(1.8, -1.6, 0) * ch * ch * ch]
		"morre": var w := smoothstep(0.34 + 0.02 * i, 0.62 + 0.03 * i, k); return [w, [Vector3(1.9, -2.6, -4.4), Vector3(2.6, -2.8, -2.2), Vector3(2.6, -2.8, 0.2), Vector3(2.0, -2.6, 2.0)][i]]
	return [0.0, Vector3.ZERO]
func _dentro(p: Vector3) -> bool:
	if p.y < Mapa.altura(p.x, p.z) or p.y > Mapa.teto(p.x, p.z): return true
	for o: Dictionary in Mapa.perto(p):
		if o.oco > 0.0: continue
		for i in o.pts.size() - 1:
			var a: Vector3 = o.pts[i]; var ab: Vector3 = o.pts[i + 1] - a; var f := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0, 1); if p.distance_to(a + ab * f) < lerpf(o.r[i], o.r[i + 1], f): return true
	return false
## Assenta um ponto na superfície: chão, teto, ou o que houver ao longo da normal (parede, coluna)
func _assenta(w: Vector3, n: Vector3) -> Vector3:
	if n.y > 0.75: return Vector3(w.x, Mapa.altura(w.x, w.z), w.z)
	if n.y < -0.75: return Vector3(w.x, minf(Mapa.teto(w.x, w.z), w.y + 12.0), w.z)
	var s := 7.0
	while s > -8.0:
		if _dentro(w + n * s):
			if s > 6.9: return w
			var a := s; var b := s + 1.5
			for j in 4:
				var m := (a + b) * 0.5
				if _dentro(w + n * m): a = m
				else: b = m
			return w + n * b
		s -= 1.5
	return w
static func aponta(d: Vector3, frente: Vector3) -> Quaternion:
	var y := -d.normalized(); var z := -(frente - y * frente.dot(y)); z = z.normalized() if z.length_squared() > 1e-5 else (Vector3.RIGHT.cross(y)).normalized(); return Basis(y.cross(z), y, z).orthonormalized().get_rotation_quaternion()
func mostrar(c: Dictionary, dt: float) -> void:
	t = c.get("t", t + dt); dt = clampf(dt, 0.0001, 0.1); var a: String = c.acao; var k: float = clampf(c.k, 0.0, 1.0); var cima: Vector3 = global_basis.y.normalized()
	if a != acao:
		de = pose.duplicate(); mist = 1.0 if pri else 0.0
		if acao == "atordoado" and a != "morre": de[ROL] = wrapf(de[ROL], -PI, PI)
		acao = a; t_acao = 0.0
		if a != "morre": estourou = false
	t_acao += dt; mist = minf(1.0, mist + dt / float(MIST.get(a, 0.4)))
	if pri: pos_ant = global_position
	var v0 := vel; var bruto := (global_position - pos_ant) / dt; if bruto.length() > 90.0: bruto = Vector3.ZERO
	vel = vel.lerp(bruto, 1.0 - exp(-dt * 10.0)); acel = acel.lerp((vel - v0) / dt, 1.0 - exp(-dt * 12.0)); pos_ant = global_position; pisca = maxf(0.0, pisca - dt * 6.0); tranco = maxf(0.0, tranco - dt * 4.0); agito = maxf(0.0, agito - dt * 0.8)
	_alvos(a, k); var m := mist * mist * (3.0 - 2.0 * mist)
	for i in NP: pose[i] = lerpf(de[i], alvo[i], m)
	_molas(dt); _olhar(c, dt, a); _corpo(c, dt, a, k); _luzes(c, dt, a, k); pri = false
func _molas(dt: float) -> void:
	var al := global_basis.orthonormalized().inverse() * acel; var n := ceili(dt / 0.02); var h := dt / n
	for i in n:
		v_ab += (Vector2(al.y * 0.35 - al.z * 0.15, -al.x * 0.35).limit_length(22.0) - m_ab * 70.0 - v_ab * 7.0) * h; m_ab = (m_ab + v_ab * h).limit_length(0.6); v_al += (-al.y * 0.5 - m_al * 60.0 - v_al * 9.0 - tranco * 30.0) * h; m_al = clampf(m_al + v_al * h, -1.6, 1.6)
func _olhar(c: Dictionary, dt: float, a: String) -> void:
	# a frente do corpo mira o alvo em trancos curtos, como aranha saltadora
	t_sac -= dt; var d := global_basis.orthonormalized().inverse() * ((c.get("alvo", global_position) as Vector3) - global_transform * TOR); var y := clampf(atan2(-d.x, -d.z), -0.42, 0.42); var p := clampf(atan2(d.y, Vector2(d.x, d.z).length()), -0.25, 0.30)
	if a in ["atordoado", "morre"]: y = 0.0; p = 0.0
	if absf(y - cab_a.x) > 0.07 or absf(p - cab_a.y) > 0.07 or t_sac < 0.0: cab_a = Vector2(y, p); t_sac = rg.randf_range(0.25, 0.9)
	cab = cab.lerp(cab_a, 1.0 if pri else 1.0 - exp(-dt * 13.0))
func _corpo(c: Dictionary, dt: float, a: String, k: float) -> void:
	var p := pose; var tr := p[TRE] * 0.05 + tranco * 0.06; var trv := Vector3(sin(t * 47.0), sin(t * 53.0), sin(t * 41.0)) * tr; var solta_ := 1.0 - p[PEN]; var olha := solta_ * (1.0 - clampf(absf(p[ROL]), 0.0, 1.0))
	# corpo
	var qt := Quaternion(Vector3.UP, p[GUI] + cab.x * olha * 0.8) * Quaternion(Vector3.RIGHT, p[PIT] + cab.y * olha * 0.6 + trv.y * 0.3) * Quaternion(Vector3.BACK, p[ROL] + trv.x * 0.5)
	var media := 0.0
	if p[PEN] < 0.5 and war[4] + war[5] + war[6] + war[7] < 2.0:
		var inv0 := global_transform.affine_inverse(); for i in 8: media += (inv0 * pes[i]).y / 8.0
	var em := Vector3(trv.x * 2.0, TOR.y + p[ALT] + m_al + clampf(media, -2.5, 2.5) * 0.7 + trv.y, TOR.z - p[REC] + trv.z); var pend := qt * (TOR - Vector3(0, 7.4, 0.5)); if a in ["surge", "fio"]: em.y -= 7.0  # nestas duas a pos é o centro do corpo; nas outras, o ponto na superfície
	if a == "morre": var alto := (global_position - _assenta(global_position, global_basis.y.normalized())).dot(global_basis.y.normalized()); if alto > 1.0: em.y -= alto * smoothstep(0.0, 0.14, k)
	var org := em.lerp(pend, p[PEN]); var mw := global_transform * org  # se a origem mudar de sentido entre ações, o corpo não pula
	if t_acao <= dt * 1.5 and torax_ant.is_finite() and not pri and mw.distance_to(torax_ant) > 1.5 and mw.distance_to(torax_ant) < 24.0: desvio = torax_ant - mw
	desvio *= exp(-dt * 6.0); torax_ant = mw + desvio; org += global_basis.inverse() * desvio; var pt := Transform3D(Basis(qt), org); var ti: int = ix.torax; esq.set_bone_pose_position(ti, org); esq.set_bone_pose_rotation(ti, qt); var abi: int = ix.abdome
	esq.set_bone_pose_rotation(abi, Quaternion(Vector3.UP, p[ABY] + m_ab.y) * Quaternion(Vector3.RIGHT, -(p[ABP] + m_ab.x)))
	for l in 2:
		var s := 1.0 if l == 0 else -1.0; var masc := 0.10 * sin(t * 9.0 + l * PI) * p[QUE]; esq.set_bone_pose_rotation(quel[l * 2], Quaternion(Vector3.UP, 0.0) * Quaternion(Vector3.RIGHT, 0.55 * p[QUE] + masc) * Quaternion(Vector3.BACK, s * 0.30 * p[QUE])); esq.set_bone_pose_rotation(quel[l * 2 + 1], Quaternion(Vector3.BACK, s * 0.55 * p[PRE]) * Quaternion(Vector3.RIGHT, 0.85 * p[PRE])); var f := sin(t * 6.0 + l * PI) * 0.10
		esq.set_bone_pose_rotation(palpo[l * 3], Quaternion(Vector3.RIGHT, 0.55 * p[PAL] + f) * Quaternion(Vector3.UP, -s * 0.15 * p[PAL])); esq.set_bone_pose_rotation(palpo[l * 3 + 1], Quaternion(Vector3.RIGHT, 0.45 * p[PAL] - f)); esq.set_bone_pose_rotation(palpo[l * 3 + 2], Quaternion(Vector3.RIGHT, 0.25 * p[PAL] + f * 1.5))
	_patas(pt, qt, dt, a, k)
	var ab := esq.get_bone_global_pose(abi) * Transform3D(Basis.IDENTITY, VID); vidro.transform = ab; gaiola.transform = ab; luz.transform = ab
func _patas(pt: Transform3D, qt: Quaternion, dt: float, a: String, k: float) -> void:
	var inv := global_transform.affine_inverse(); var cima := global_basis.y.normalized(); var vl := vel - cima * vel.dot(cima); var veloz := vl.length(); var cu := pose[CUR]; var a1 := lerpf(0.87, 1.25, cu); var a2 := lerpf(0.45, 1.05, cu); var a3 := lerpf(0.60, 2.0, cu); var qp := Quaternion(Vector3.RIGHT, a1); var ql := [Quaternion(Vector3.RIGHT, -a1), Quaternion(Vector3.RIGHT, -a2), Quaternion(Vector3.RIGHT, a2 - a3)]
	var cx := seg[2] * cos(a1) + seg[3] + seg[4] * cos(a2) + seg[5] * cos(a3); var cy := seg[2] * sin(a1) - seg[4] * sin(a2) - seg[5] * sin(a3); var cor := sqrt(cx * cx + cy * cy); var gam := atan2(-cy, cx); var sg := sin(gam); var cg := cos(gam); var passo := 2.6; var dura := clampf(0.34 - veloz * 0.011, 0.11, 0.34); var andando := [false, false]
	for i in 8: if pk[i] < 1.0: andando[_gr(i)] = true
	var q_ := 1.0 if pri else 1.0 - exp(-dt * (22.0 if a == "bote" else 11.0)); var olhos_y := pt.basis.y
	for i in 8:
		var par := i / 2; var l := i % 2; var s := 1.0 if l == 0 else -1.0; var f3 := Vector3(s, 1, 1); var tm := tam[par]; var ca: Vector3 = CASA[par] * f3; var na := _no_ar(par, l, a, k); war[i] = lerpf(war[i], na[0], q_); if na[0] > 0.001: tar[i] = (na[1] as Vector3) * f3 if war[i] < 0.02 or pri else tar[i].lerp((na[1] as Vector3) * f3, q_)
		# pisada
		var alv := global_transform * ca + vl * 0.14
		if pri or pes[i].distance_to(alv) > 17.0: pes[i] = _assenta(alv, cima); pk[i] = 1.0
		elif war[i] > 0.6: pes[i] = _assenta(global_transform * Vector3(ca.x, 0, ca.z), cima) if (Engine.get_process_frames() + i) % 6 == 0 or a == "bote" else pes[i]; pk[i] = 1.0
		elif pk[i] >= 1.0:
			var falta := pes[i] - alv; falta -= cima * falta.dot(cima); var g := _gr(i)
			if falta.length() > passo and (not andando[1 - g] or falta.length() > passo * 2.4): pde[i] = pes[i]; pk[i] = 0.0; andando[g] = true; sup[i] = _assenta(global_transform * ca + vl * (0.14 + dura * 0.9), cima)
		if pk[i] < 1.0: pk[i] = minf(1.0, pk[i] + dt / dura); var x := pk[i]; var fim: Vector3 = sup[i]; pes[i] = pde[i].lerp(fim, x * x * (3.0 - 2.0 * x)) + cima * sin(x * PI) * (1.5 + 0.06 * veloz)
		var pe := inv * pes[i]; if war[i] > 0.001: pe = pe.lerp(pt * tar[i], smoothstep(0.0, 1.0, war[i]))
		# cinemática no plano da pata
		var hip := pt * qua[i]; var ru: Vector3 = pt.basis * (RUMO[par] * f3); var df := pe - hip; var fl := df - olhos_y * df.dot(olhos_y); if fl.length_squared() > 0.04: ru = (ru * 0.65 + fl.normalized() * 0.35).normalized()
		var h2 := hip + ru * seg[0] * tm; var v := pe - h2; var LA := seg[1] * tm; var LB := cor * tm; var dd := clampf(v.length(), LB - LA + 0.3, (LA + LB) * 0.996); var u := v.normalized(); var c1 := clampf((LA * LA + dd * dd - LB * LB) / (2.0 * LA * dd), -1.0, 1.0); var pol := olhos_y + ru * lerpf(0.35, 1.1, cu); pol = pol - u * pol.dot(u); pol = pol.normalized() if pol.length_squared() > 1e-5 else ru
		var jo := h2 + u * LA * c1 + pol * LA * sqrt(1.0 - c1 * c1); var e := (h2 + u * dd - jo).normalized(); var nd := pol - e * pol.dot(e); nd = nd.normalized() if nd.length_squared() > 1e-5 else ru; var tib := e * cg + nd * sg; var dt_ := nd * cg - e * sg
		if manso: nos[i * 3] = hip.lerp(pt * Vector3(0, 0.6, 3.6), 0.75); nos[i * 3 + 1] = jo - olhos_y * 2.2; nos[i * 3 + 2] = pe; continue
		var qc := aponta(ru, olhos_y); var qf := aponta(jo - h2, pol + ru * 0.2); var qb := aponta(tib, dt_); var j := i * 6
		esq.set_bone_pose_rotation(lo[j], qt.inverse() * qc); esq.set_bone_pose_rotation(lo[j + 1], qc.inverse() * qf); esq.set_bone_pose_rotation(lo[j + 2], qf.inverse() * (qb * qp)); esq.set_bone_pose_rotation(lo[j + 3], ql[0]); esq.set_bone_pose_rotation(lo[j + 4], ql[1]); esq.set_bone_pose_rotation(lo[j + 5], ql[2])
static func _gr(i: int) -> int: return (i / 2 + i % 2) % 2
func _vagalumes(dt: float, forca: float) -> void:
	var agi := clampf(pose[AGI] + agito, 0.0, 1.0); var sp := lerpf(1.6, 8.0, agi); var E := EIX * 0.84; var am := exp(-dt * 0.9); var ap := exp(-dt * 7.0); var sc := pose[SIN]; var bat := 0.5 + 0.5 * sin(t * 4.2)
	for i in NL:
		var p := lp[i]; var v := lv[i]; lt[i] -= dt
		if lt[i] <= 0.0: lt[i] = rg.randf_range(0.35, 1.6) / (1.0 + agi * 2.0); var d := Vector3(rg.randfn(), rg.randfn(), rg.randfn()).normalized(); v = d * sp * (1.7 if rg.randf() < 0.25 + 0.5 * agi else 0.5)
		p += v * dt; v *= am; var q := p / E; var l2 := q.length_squared()
		if l2 > 1.0: q /= sqrt(l2); p = q * E; var n := (q / E).normalized(); var ba := v.dot(n); if ba > 0.0: lb[i] = minf(1.6, lb[i] + ba * 0.22); v = v.bounce(n) * 0.55
		lb[i] *= ap; lp[i] = p; lv[i] = v; var so := 0.5 + 0.5 * sin(t * (1.6 + 0.05 * i) + lf[i]); var pu := lerpf(so * so, bat * bat, sc); lu[i] = Vector4(p.x, p.y, p.z, (0.22 + 0.95 * pu) * forca + lb[i] * (0.3 + 0.7 * forca))
	m_vidro.set_shader_parameter("lumes", lu)
func _luzes(c: Dictionary, dt: float, a: String, k: float) -> void:
	var p := pose; var lz := clampf(float(c.get("luz", 0.5)), 0.0, 1.0); var solto := 0.0; var some := 0.0; var mur := 0.0
	if a == "morre": solto = maxf(0.0, k - ESTOURA) / (1.0 - ESTOURA) * 5.2; some = smoothstep(0.90, 1.0, k); mur = smoothstep(0.30, 0.62, k); lz = maxf(lz * (1.0 - smoothstep(0.0, 0.10, k)), smoothstep(0.10, ESTOURA, k) * (0.8 + 0.35 * sin(k * 80.0) * (1.0 - smoothstep(0.32, 0.42, k))))
	brilho = lerpf(brilho, clampf(lz + p[ACE] * 0.70, 0.0, 1.6), 1.0 if pri else 1.0 - exp(-dt * 9.0)); chaga = lerpf(chaga, clampf((1.0 - float(c.get("vida", 1.0))) * 0.42 - 0.06, 0.0, 0.36), 1.0 if pri else 1.0 - exp(-dt * 4.0)); var rac := chaga
	if a == "morre": rac = maxf(chaga, smoothstep(RACHA - 0.04, ESTOURA - 0.01, k))
	if solto <= 0.0: _vagalumes(dt, brilho)
	var ab := vidro.global_transform; var inv := ab.basis.inverse(); var up := (inv * global_basis.y.normalized()).normalized(); var chao := _assenta(ab.origin, global_basis.y.normalized()) if solto > 0.0 else Vector3.ZERO; var pl := Vector4(up.x, up.y, up.z, maxf(1.0, (ab.origin - chao).dot(global_basis.y.normalized())) if solto > 0.0 else 8.0)
	m_vidro.set_shader_parameter("luz", brilho); m_vidro.set_shader_parameter("tempo", t); m_vidro.set_shader_parameter("pisca", pisca * 0.8); m_vidro.set_shader_parameter("racha", rac); m_vidro.set_shader_parameter("golpe", golpe); m_vidro.set_shader_parameter("solto", solto); m_vidro.set_shader_parameter("piso", pl); m_vidro.set_shader_parameter("some", some)
	m_gaiola.set_shader_parameter("luz", brilho * (1.0 - smoothstep(0.0, 1.6, solto))); m_gaiola.set_shader_parameter("abre", smoothstep(0.05, 1.9, solto) * 0.95); m_gaiola.set_shader_parameter("solto", solto); m_gaiola.set_shader_parameter("piso", pl); m_gaiola.set_shader_parameter("pisca", pisca * 0.5); m_gaiola.set_shader_parameter("some", some); var gr := 24.0 if solto > 0.0 else 9.0; vidro.custom_aabb = AABB(Vector3(-gr, -gr, -gr), Vector3(gr, gr, gr) * 2.0); gaiola.custom_aabb = vidro.custom_aabb
	m_pele.set_shader_parameter("tempo", t); m_pele.set_shader_parameter("luz", brilho); m_pele.set_shader_parameter("pisca", pisca * 0.6); m_pele.set_shader_parameter("some", some); m_pele.set_shader_parameter("murcha", mur); m_pele.set_shader_parameter("veneno", p[PRE]); var ac := global_basis.orthonormalized().inverse() * acel
	m_pelo.set_shader_parameter("tempo", t); m_pelo.set_shader_parameter("pisca", pisca * 0.7); m_pelo.set_shader_parameter("some", some); m_pelo.set_shader_parameter("murcha", mur); m_pelo.set_shader_parameter("sopro", (-ac * 0.010).limit_length(0.6)); m_pelo.set_shader_parameter("eletrico", 0.35 * p[ALE] + pisca * 0.3)
	m_olho.set_shader_parameter("tempo", t); m_olho.set_shader_parameter("alvo", c.get("alvo", global_position)); m_olho.set_shader_parameter("aceso", 1.0 - mur * 0.97); m_olho.set_shader_parameter("alerta", p[ALE]); m_olho.set_shader_parameter("pisca", pisca); m_olho.set_shader_parameter("some", some)
	var est := exp(-solto * 1.6) * 3.0 if solto > 0.0 else 0.0; luz.light_energy = brilho * (2.4 + 4.0 * brilho) * (1.0 if solto <= 0.0 else exp(-solto * 1.2)) + est * 3.0; luz.visible = luz.light_energy > 0.03
	if manso: _mostra_manso(some, mur)
	# fio de seda
	var pen := p[PEN]; var ti := -1.0
	if a == "teia":
		for q: float in [0.40, 0.55, 0.70]: if k >= q: ti = k - q
	var fi := ab * Vector3(0, -0.12, EIX.z + 1.2); fio.visible = pen > 0.03 or (ti > 0.0 and ti < 0.12)
	if fio.visible:
		m_fio.set_shader_parameter("de", fi); m_fio.set_shader_parameter("tempo", t)
		if pen > 0.03:
			var an: Vector3 = c.get("ancora", Vector3.INF)
			if not an.is_finite() or an.distance_to(fi) < 0.5: an = Vector3(fi.x, minf(Mapa.teto(fi.x, fi.z), fi.y + 70.0), fi.z)
			m_fio.set_shader_parameter("para", an); m_fio.set_shader_parameter("ate", 1.0); m_fio.set_shader_parameter("largo", 0.075); m_fio.set_shader_parameter("treme", 0.10); m_fio.set_shader_parameter("forca", pen)
		else: m_fio.set_shader_parameter("para", c.get("alvo", fi)); m_fio.set_shader_parameter("ate", clampf(ti / 0.05, 0.0, 1.0)); m_fio.set_shader_parameter("largo", 0.16); m_fio.set_shader_parameter("treme", 0.5); m_fio.set_shader_parameter("forca", 1.0 - smoothstep(0.05, 0.12, ti))
	# o enxame
	enxame.visible = solto > 0.0
	if solto > 0.0:
		if not estourou: estourou = true; enxame.global_transform = Transform3D(Basis.IDENTITY, ab.origin); tranco = 1.0
		m_enxame.set_shader_parameter("solto", solto); m_enxame.set_shader_parameter("alvo", (c.get("alvo", global_position) as Vector3) - enxame.global_position)
