extends Node3D
## Mariposa Imperatriz: asas que batem e curvam no shader (chefe_mariposa_forma.gdshaderinc, com cópia em _asa() para achar pontos), corpo de pelo, ocelos, tromba, pó de luz.
## Pose = vetor de números (enum); a troca de ação guarda a pose anterior e mistura. PIT > 0 ergue a cabeça e mostra o ventre e as asas de frente.
const RES := "res://assets/malhas/chefe_mariposa.res"; const T := "res://assets/texturas/chefe_mariposa_%s.webp"; const NP0 := 260
enum { PIT, ROL, ALT, REC, AMP, MED, CUR, VAF, VAT, TOR, OLH, VEI, TRO, ANT, PER, ELE, TRE, COR, ABD, FRQ, POL, CAB, CAL, NP }
const MIST := {"surge": 0.01, "paira": 0.8, "rasante": 0.5, "po": 0.4, "bebe": 0.7, "olhos": 0.6, "raio": 0.45, "atordoado": 0.5, "morre": 0.7}
static var _cache := {}
var esq := Skeleton3D.new(); var ix := {}; var asas: Array[MeshInstance3D] = []; var m_asa: Array[ShaderMaterial] = []; var ant: Array[MeshInstance3D] = []; var m_ant: Array[ShaderMaterial] = []; var coroa := MeshInstance3D.new(); var tromba := MeshInstance3D.new(); var graos := MultiMeshInstance3D.new(); var solta_po := MultiMeshInstance3D.new(); var arcos: Array[MeshInstance3D] = []; var m_arco: Array[ShaderMaterial] = []; var luz := OmniLight3D.new(); var luz_o := OmniLight3D.new()
var m_pele: ShaderMaterial; var m_pelo: ShaderMaterial; var m_olho: ShaderMaterial; var m_coroa: ShaderMaterial; var m_tromba: ShaderMaterial; var m_grao: ShaderMaterial; var m_po: ShaderMaterial
var CABR := Vector3.ZERO; var TORR := Vector3.ZERO; var RA := Vector2.ZERO; var RT := Vector2.ZERO; var OCE := Vector3.ZERO
var pose := PackedFloat32Array(); var de := PackedFloat32Array(); var alvo := PackedFloat32Array(); var mist := 1.0; var acao := ""; var pri := true; var t := 0.0; var fase := 0.0; var pisca := 0.0; var tranco := 0.0
var vel := Vector3.ZERO; var acel := Vector3.ZERO; var pos_ant := Vector3.ZERO; var dir_ant := Vector3.ZERO; var gira := 0.0; var m_ab := Vector2.ZERO; var v_ab := Vector2.ZERO; var m_an := Vector2.ZERO; var v_an := Vector2.ZERO; var cab := Vector2.ZERO; var mira := [Vector2.ZERO, Vector2.ZERO]; var roubo := 0.0; var po_i := 0; var po_ac := 0.0; var rg := RandomNumberGenerator.new()
static func preparar() -> void:
	if not _cache.is_empty(): return
	var r: Resource = load(RES); _cache = {"m": r.get_meta("malhas"), "d": r.get_meta("dados"), "a": load(T % "a"), "t": load(T % "t"), "ad": load(T % "ad"), "td": load(T % "td"), "r": load("res://assets/texturas/heroi_ruido.png")}
	for s: String in ["mariposa_asa", "mariposa_pele", "mariposa_antena", "mariposa_tromba", "mariposa_po", "mariposa_arco", "aranha_pelo", "aranha_olho"]: _cache["s_" + s] = load("res://shaders/chefe_%s.gdshader" % s)
static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func _peca(g: MeshInstance3D, n: String, mat: Material, sombra: bool) -> MeshInstance3D: g.mesh = _cache.m[n]; g.material_override = mat; g.name = n; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; esq.add_child(g); return g
func montar() -> void:
	preparar(); rg.seed = 8; var d: Dictionary = _cache.d; CABR = _v(d.cab); RA = Vector2(d.raiz_a[0], d.raiz_a[1]); RT = Vector2(d.raiz_t[0], d.raiz_t[1]); OCE = _v(d.ocelo)
	for o: Array in d.ossos:
		var i := esq.add_bone(o[0]); ix[o[0]] = i; var p := _v(o[2])
		if o[0] == "torax": TORR = p
		if o[1] >= 0: esq.set_bone_parent(i, int(o[1])); p -= _v(d.ossos[int(o[1])][2])
		esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, p))
	esq.reset_bone_poses(); add_child(esq); var pl := esq.create_skin_from_rest_transforms()
	m_pele = ChefeModelo.material("chefe_mariposa_pele"); m_pelo = ChefeModelo.material("chefe_aranha_pelo", {"raiz": Vector3(0.085, 0.066, 0.062), "contra": 1.1, "brilho_fio": 0.5, "mole": 1.6}); m_olho = ChefeModelo.material("chefe_aranha_olho"); m_coroa = ChefeModelo.material("chefe_mariposa_pele", {"coroa": 1.0}); m_tromba = ChefeModelo.material("chefe_mariposa_tromba")
	var al: float = [32.0, 60.0, 90.0][clampi(int(ChefeModelo.opcao("qualidade", 1)), 0, 2)]
	var pelo_a: MeshInstance3D
	for n: String in ["pele", "pelo", "pelo_l", "olho"]:
		var g := _peca(MeshInstance3D.new(), n, {"pele": m_pele, "pelo": m_pelo, "pelo_l": m_pelo, "olho": m_olho}[n], n == "pele"); g.skin = pl; g.skeleton = NodePath(".."); g.custom_aabb = AABB(Vector3(-9, -9, -12), Vector3(18, 18, 24))
		if n == "pelo": pelo_a = g
		elif n == "pelo_l": ChefeModelo.dois_pelos(pelo_a, g, al, 260.0)
	for i in 4:
		var tr := i / 2; var k: String = ["a", "t"][tr]; var ret: Array = d["ret_" + k]; var mt := ChefeModelo.material("chefe_mariposa_asa", {"lado": 1.0 if i % 2 == 0 else -1.0, "tras": float(tr), "ret": Vector4(ret[0], ret[1], ret[2], ret[3]), "cor_tex": _cache[k], "dado": _cache[k + "d"], "ruido": _cache.r, "ocelo": OCE, "raiz_a": RA, "raiz_t": RT}); var g := _peca(MeshInstance3D.new(), "asa_" + k, mt, true); g.custom_aabb = AABB(Vector3(-26, -26, -26), Vector3(52, 52, 52)); asas.append(g); m_asa.append(mt)
	for i in 2: var mt := ChefeModelo.material("chefe_mariposa_antena", {"lado": 1.0 if i == 0 else -1.0}); var g := _peca(MeshInstance3D.new(), "antena", mt, false); g.custom_aabb = AABB(Vector3(-11, -11, -11), Vector3(22, 22, 22)); ant.append(g); m_ant.append(mt)
	_peca(coroa, "coroa", m_coroa, true); _peca(tromba, "tromba", m_tromba, false); tromba.custom_aabb = AABB(Vector3(-60, -60, -60), Vector3(120, 120, 120))
	var gr: Array = d.graos; var n := gr.size() / 4; m_grao = ChefeModelo.material("chefe_mariposa_po", {"modo": 1.0, "raiz_a": RA, "raiz_t": RT}); m_po = ChefeModelo.material("chefe_mariposa_po", {"modo": 0.0})
	for x: Array in [[graos, n, m_grao], [solta_po, NP0, m_po]]: var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = QuadMesh.new(); mm.instance_count = x[1]; x[0].multimesh = mm; x[0].material_override = x[2]; x[0].top_level = true; x[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; x[0].custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); add_child(x[0])
	graos.name = "graos"; solta_po.name = "po"; graos.visible = false
	for i in n: graos.multimesh.set_instance_transform(i, Transform3D.IDENTITY); graos.multimesh.set_instance_custom_data(i, Color(gr[i * 4], gr[i * 4 + 1], gr[i * 4 + 2], gr[i * 4 + 3]))
	for i in NP0: solta_po.multimesh.set_instance_transform(i, Transform3D.IDENTITY); solta_po.multimesh.set_instance_custom_data(i, Color(-100, 0.1, 0, 0))
	var fi: ArrayMesh = load("res://scripts/chefe_aranha.gd").fita(40)
	for i in 6: var mt := ChefeModelo.material("chefe_mariposa_arco", {"sorte": float(i)}); var g := MeshInstance3D.new(); g.mesh = fi; g.material_override = mt; g.top_level = true; g.visible = false; g.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); arcos.append(g); m_arco.append(mt)
	luz.light_color = Color(1.0, 0.62, 0.26); luz.omni_range = 26.0; luz.light_energy = 0.0; luz.omni_attenuation = 1.2; esq.add_child(luz); luz_o.light_color = Color(0.25, 0.75, 0.85); luz_o.omni_range = 34.0; luz_o.light_energy = 0.0; add_child(luz_o); pose.resize(NP); de.resize(NP); alvo.resize(NP)
func evento(n: String) -> void:
	if n == "dano": pisca = 1.0; tranco = 1.0
	elif n == "morte": pisca = 1.0
func _p(d: Dictionary) -> void:
	for k: int in d: alvo[k] = d[k]
func _alvos(a: String, k: float) -> void:
	alvo.fill(0.0); _p({PIT: 0.95, AMP: 0.74, MED: 0.10, CUR: 0.10, TOR: 0.55, FRQ: 4.4, ANT: 0.35 + 0.05 * sin(t * 0.9), PER: 0.25, POL: 1.0, COR: 0.35, ABD: 0.12, CAB: 0.72, ALT: 0.0, OLH: 0.0})
	match a:
		"surge":
			var ab := smoothstep(0.34, 0.72, k); var ol := smoothstep(0.66, 0.78, k) * (1.0 - smoothstep(0.90, 1.0, k)); var vo := smoothstep(0.90, 1.0, k); _p({PIT: 1.30 - 0.30 * vo, MED: lerpf(-1.16, 0.14, ab) + 0.03 * sin(t * 1.1), CUR: lerpf(-1.05, 0.12, smoothstep(0.38, 0.78, k)), AMP: 0.05 + 0.6 * vo, FRQ: 2.0 + 2.4 * vo, VAF: lerpf(0.42, -0.10, ab), VAT: lerpf(-0.30, 0.10, ab), OLH: ol, COR: ab, ANT: lerpf(-0.5, 0.6, ab), PER: 0.1 + 0.3 * ab, CAB: lerpf(1.35, 0.95, ab), ALT: -2.5 * (1.0 - ab), POL: 0.3 + 2.0 * ab, ABD: 0.35 * (1.0 - ab)})
		"rasante":
			var ar := smoothstep(0.0, 0.10, k) * (1.0 - smoothstep(0.25, 0.32, k)); var me := smoothstep(0.26, 0.36, k) * (1.0 - smoothstep(0.86, 1.0, k)); _p({PIT: lerpf(0.95, 0.04, me) + 0.35 * ar, MED: lerpf(0.10, 0.02, me) + 0.95 * ar, AMP: lerpf(0.74, 0.16, me) * (1.0 - ar), CUR: lerpf(0.10, -0.26, me), VAF: 0.36 * me, VAT: 0.22 * me, TOR: 0.35, FRQ: 9.0 * me + 3.0, TRE: 0.45 * me, OLH: 0.65 * ar + 0.35 * me, ANT: lerpf(0.35, -0.25, me), PER: 0.25 + 0.75 * me, CAB: lerpf(0.9, 0.10, me), COR: 0.35 + 0.65 * ar, POL: 3.0, ALT: 1.6 * ar})
		"po":
			var s := smoothstep(0.0, 0.16, k) * (1.0 - smoothstep(0.90, 1.0, k)); var ag := smoothstep(0.16, 0.24, k) * (1.0 - smoothstep(0.86, 0.95, k)); _p({PIT: lerpf(0.95, 0.62, s), MED: lerpf(0.10, 0.62, s) - 0.35 * ag, AMP: lerpf(0.74, 0.20, s), FRQ: lerpf(4.4, 26.0, ag), CUR: 0.05, TOR: 0.9, TRE: 1.0 * ag, POL: 1.0 + 11.0 * ag, ANT: 0.7 * s, COR: 0.35 + 0.4 * s, ABD: 0.35 * s * sin(t * 26.0) * 0.4, CAB: 0.6})
		"bebe":
			var s := smoothstep(0.0, 0.14, k if k > 0.0 else 1.0) * (1.0 - smoothstep(0.92, 1.0, k)); _p({PIT: 0.80, AMP: lerpf(0.74, 0.34, s), MED: 0.16, FRQ: 3.2, TRO: smoothstep(0.04, 0.22, k if k > 0.0 else 1.0) * (1.0 - smoothstep(0.90, 0.99, k)), VEI: s, ANT: 0.15 - 0.25 * s, CAB: 0.95, COR: 0.35, PER: 0.7 * s + 0.2, ABD: 0.12 + 0.16 * s * sin(t * 4.0), CAL: s})
		"olhos":
			var s := smoothstep(0.0, 0.16, k if k > 0.0 else 1.0) * (1.0 - smoothstep(0.92, 1.0, k)); _p({PIT: lerpf(0.95, 1.40, s), AMP: lerpf(0.74, 0.045, s), MED: lerpf(0.10, 0.06, s), CUR: lerpf(0.10, 0.10, s), FRQ: lerpf(4.4, 1.7, s), VAF: -0.13 * s, VAT: 0.02 * s, OLH: smoothstep(0.10, 0.32, k if k > 0.0 else 1.0) * (1.0 - smoothstep(0.90, 0.98, k)), ANT: 0.75 * s, COR: s, CAB: lerpf(0.72, 1.25, s), PER: 0.05, POL: 0.6, TRE: 0.05 * s})
		"raio":
			var s := smoothstep(0.0, 0.22, k) * (1.0 - smoothstep(0.88, 1.0, k)); var ex := smoothstep(0.50, 0.55, k) * (1.0 - smoothstep(0.62, 0.80, k)); _p({PIT: lerpf(0.95, 0.78, s), AMP: lerpf(0.74, 0.03, s), MED: lerpf(0.10, 0.74, s) - 0.30 * ex, CUR: lerpf(0.10, 0.16, s), VAF: -0.22 * s, VAT: 0.10 * s, FRQ: 6.0, TRE: s * (0.35 + 0.65 * k), ELE: smoothstep(0.08, 0.45, k) * (1.0 - smoothstep(0.80, 0.92, k)) * (1.0 + 0.8 * ex), ANT: 0.95 * s, COR: 0.3 + 0.7 * s, CAB: 0.85, PER: 0.6 * s, OLH: 0.35 * s, ALT: 1.2 * s})
		"atordoado": _p({PIT: -0.17 + 0.03 * sin(t * 2.0), ROL: 0.07 + 0.05 * sin(t * 1.7), AMP: 0.05 + 0.10 * potz(sin(t * 1.9), 8.0), MED: 0.05, CUR: -0.30, FRQ: 11.0, VAF: 0.10, VAT: 0.02, TOR: 0.2, ANT: -0.45 + 0.08 * sin(t * 3.0), PER: 0.9, OLH: 0.16 + 0.12 * sin(t * 5.0), COR: 0.0, CAB: -0.10 + 0.12 * sin(t * 1.5), VEI: 0.45 + 0.35 * sin(t * 7.0), POL: 1.5, TRO: 0.02, ALT: -1.0, CAL: 0.12})
		"morre":
			var c := smoothstep(0.0, 0.10, k) * (1.0 - smoothstep(0.10, 0.20, k)); var s := smoothstep(0.12, 0.34, k); var ch := smoothstep(0.30, 0.46, k); _p({PIT: lerpf(0.95, 0.35, s) * (1.0 - ch) - 0.10 * ch, ROL: 0.10 * s, AMP: lerpf(0.55, 0.16, s) * (1.0 - ch), MED: lerpf(0.12 + 0.5 * c, 0.62, s) * (1.0 - ch) + 0.03 * ch, CUR: lerpf(0.12, -0.26, ch), VAF: 0.12 * ch, TOR: 0.15 * ch, FRQ: lerpf(9.0, 5.0, s) * (1.0 - ch), TRE: c, OLH: smoothstep(0.02, 0.12, k) * (1.0 - smoothstep(0.30, 0.46, k)), ANT: lerpf(0.5, -0.5, ch), COR: 1.0 - ch, CAB: lerpf(0.8, -0.15, s), PER: lerpf(0.15, 0.55, ch), VEI: 1.0 - smoothstep(0.36, 0.7, k), ALT: -1.4 * ch, POL: 0.0, CAL: 0.5 * (1.0 - smoothstep(0.36, 0.8, k)), ABD: 0.1}) # cai de asas abertas; a luz roubada sai em pó e o corpo fica
static func potz(a: float, b: float) -> float: return pow(maxf(a, 0.0), b)
func mostrar(c: Dictionary, dt: float) -> void:
	t = c.get("t", t + dt); dt = clampf(dt, 0.0001, 0.1); var a: String = c.acao; var k: float = clampf(c.k, 0.0, 1.0)
	if a != acao: de = pose.duplicate(); mist = 1.0 if pri else 0.0; acao = a
	mist = minf(1.0, mist + dt / float(MIST.get(a, 0.6)))
	if pri: pos_ant = global_position; dir_ant = -global_basis.z
	var v0 := vel; var bruto := (global_position - pos_ant) / dt; if bruto.length() > 160.0: bruto = Vector3.ZERO
	vel = vel.lerp(bruto, 1.0 - exp(-dt * 9.0)); acel = acel.lerp((vel - v0) / dt, 1.0 - exp(-dt * 10.0)); pos_ant = global_position; pisca = maxf(0.0, pisca - dt * 5.0); tranco = maxf(0.0, tranco - dt * 4.0)
	_alvos(a, k); var m := mist * mist * (3.0 - 2.0 * mist)
	for i in NP: pose[i] = lerpf(de[i], alvo[i], m)
	fase += pose[FRQ] * dt; var dd := -global_basis.z; var g := dir_ant.signed_angle_to(dd, Vector3.UP) / dt; dir_ant = dd; gira = lerpf(gira, clampf(g * 0.35, -0.8, 0.8) if a != "atordoado" else 0.0, 1.0 - exp(-dt * 3.0))
	roubo = lerpf(roubo, clampf(float(c.get("roubo", 0.0)), 0.0, 1.0), 1.0 if pri else 1.0 - exp(-dt * 3.0)); _corpo(c, dt, a, k); _asas(c, dt, a, k); _brilhos(c, dt, a, k); pri = false
func _corpo(c: Dictionary, dt: float, a: String, k: float) -> void:
	var p := pose; var tr := p[TRE] * 0.02 + tranco * 0.05; var trv := Vector3(sin(t * 47.0), sin(t * 53.0), sin(t * 41.0)) * tr; var al := global_basis.orthonormalized().inverse() * acel; var h := dt / 2.0
	for i in 2: v_ab += (Vector2(al.y * 0.22 - al.z * 0.10, -al.x * 0.22).limit_length(16.0) - m_ab * 34.0 - v_ab * 5.0) * h; m_ab = (m_ab + v_ab * h).limit_length(0.5); v_an += (Vector2(-al.x * 0.25, -al.y * 0.25 + al.z * 0.1).limit_length(16.0) - m_an * 26.0 - v_an * 4.0) * h; m_an = (m_an + v_an * h).limit_length(0.6)
	var sobe := -sin(fase - 0.5) * p[AMP] * 1.7; var qt := Quaternion(Vector3.UP, 0.0) * Quaternion(Vector3.RIGHT, p[PIT] + trv.y + 0.05 * p[AMP] * cos(fase)) * Quaternion(Vector3.BACK, p[ROL] - gira + trv.x); var org := Vector3(0, p[ALT] + sobe * sin(p[PIT] * 0.5 + 0.8), 0) + trv * 2.0; esq.transform = Transform3D(Basis(qt), org)
	# cabeça mira o alvo
	var o := esq.global_transform * CABR; var d := global_basis.orthonormalized().inverse() * ((c.get("alvo", o - global_basis.z) as Vector3) - o); var ya := clampf(atan2(-d.x, maxf(-d.z, 3.0)), -0.45, 0.45); cab = cab.lerp(Vector2(ya, 0.0), 1.0 if pri else 1.0 - exp(-dt * 6.0)); esq.set_bone_pose_rotation(ix.cabeca, Quaternion(Vector3.UP, cab.x * (0.0 if a in ["atordoado", "morre"] else 1.0)) * Quaternion(Vector3.RIGHT, -p[CAB] + trv.z * 2.0)); esq.set_bone_pose_rotation(ix.torax, Quaternion(Vector3.RIGHT, -0.04 * sin(fase) * p[AMP]))
	for i in 5: var w := 0.05 * sin(fase - 0.9 - i * 0.45) * (0.4 + p[AMP]) + 0.02 * sin(t * 1.3 - i * 0.5); esq.set_bone_pose_rotation(ix["abd%d" % i], Quaternion(Vector3.RIGHT, p[ABD] * (0.35 + 0.18 * i) + w + m_ab.x * 0.35) * Quaternion(Vector3.UP, m_ab.y * 0.35 + 0.03 * sin(t * 0.9 - i * 0.6)))
	for i in 3:
		for l in 2:
			var s := 1.0 if l == 0 else -1.0; var n := "D" if l == 0 else "E"; var e := p[PER]; var f := 0.10 * sin(t * (1.6 + i * 0.3) + l * 2.0 + i) + p[TRE] * 0.15 * sin(t * 33.0 + i + l * 2.0); var fr: float = [0.95, 0.15, -0.75][i]; esq.set_bone_pose_rotation(ix["femur%d%s" % [i, n]], Quaternion(Vector3.RIGHT, fr * (0.6 + 0.4 * e) + f) * Quaternion(Vector3.BACK, s * lerpf(0.75, 0.95, e))); esq.set_bone_pose_rotation(ix["tibia%d%s" % [i, n]], Quaternion(Vector3.BACK, -s * lerpf(1.75, 0.75, e)) * Quaternion(Vector3.RIGHT, -fr * 0.5 + f)); esq.set_bone_pose_rotation(ix["tarso%d%s" % [i, n]], Quaternion(Vector3.BACK, s * lerpf(0.5, 0.35, e)) * Quaternion(Vector3.RIGHT, -0.35 + f))
	var hd := esq.get_bone_global_pose(ix.cabeca); coroa.transform = hd * Transform3D(Basis.from_scale(Vector3.ONE * 1.6), Vector3.ZERO)
	for i in 2: var s := 1.0 if i == 0 else -1.0; ant[i].transform = hd * Transform3D(Basis.IDENTITY, Vector3(s * 0.42, 0.62, -0.85)); m_ant[i].set_shader_parameter("tempo", t); m_ant[i].set_shader_parameter("ergue", p[ANT]); m_ant[i].set_shader_parameter("curva", 0.25 + 0.25 * p[COR]); m_ant[i].set_shader_parameter("atraso", Vector2(m_an.x * s, -m_an.y)); m_ant[i].set_shader_parameter("raio", p[ELE])
	tromba.transform = hd * Transform3D(Basis.IDENTITY, Vector3(0, -0.72, -1.05)); var al2 := tromba.global_transform.affine_inverse() * (c.get("alvo", global_position) as Vector3); if al2.length() > 46.0: al2 = al2.normalized() * 46.0
	m_tromba.set_shader_parameter("tempo", t); m_tromba.set_shader_parameter("alvo", al2 * 0.96); m_tromba.set_shader_parameter("ext", clampf(p[TRO], 0.0, 1.0)); m_tromba.set_shader_parameter("bebe", clampf(p[TRO] * 1.5 - 0.5, 0.0, 1.0) * p[VEI])
## Cópia enxuta de asa_em() do shader: ponto do plano da asa -> espaço da asa (já com o lado)
func _asa(x: float, z: float, tras: bool, lado: float) -> Vector3:
	var p := pose; var r := RT if tras else RA; var v := p[VAT] if tras else p[VAF]; var dx := x - r.x; var dz := z - r.y; var c := cos(v); var s := sin(v); var px := r.x + dx * c - dz * s; var pz := r.y + dx * s + dz * c; var L := maxf(px - 0.9, 0.0); var X := 0.9 + minf(px - 0.9, 0.0); var Y := 0.0; var q := 0.28 if tras else 0.0
	for i in 5: var u := (i + 0.5) * 0.2 * L / 22.0; var a := p[MED] + p[AMP] * sin(fase - 1.1 * u - q) + (p[CUR] + 0.22 * p[AMP] * cos(fase - 1.1 * u - 0.4)) * u; X += cos(a) * L * 0.2; Y += sin(a) * L * 0.2
	return Vector3(X * lado, Y, pz)
func _asas(c: Dictionary, dt: float, a: String, k: float) -> void:
	var p := pose; var fr := Transform3D(Basis.IDENTITY, Vector3(0, 0.75, 0)); var bate := Vector4(fase, p[AMP], p[MED], 1.1); var jeito := Vector4(p[VAF], p[VAT], p[CUR], p[TOR]); var cena := 0.0
	if a == "morre": cena = maxf(0.0, k - 0.12) / 0.60
	var vei := maxf(p[VEI] * (0.25 + 0.75 * roubo), roubo * 0.30); var al: Vector3 = c.get("alvo", global_position)
	for i in 4:
		var mt := m_asa[i]; asas[i].transform = fr; mt.set_shader_parameter("bate", bate); mt.set_shader_parameter("jeito", jeito); mt.set_shader_parameter("treme", p[TRE] + tranco * 0.6); mt.set_shader_parameter("relogio", t); mt.set_shader_parameter("veias", vei); mt.set_shader_parameter("corrente", 1.0 if p[VEI] > 0.2 else 0.35); mt.set_shader_parameter("raio", p[ELE]); mt.set_shader_parameter("pisca", pisca * 0.6); mt.set_shader_parameter("desfaz", 0.0)
		if i >= 2: var s := 1.0 if i == 2 else -1.0; var pc := _asa(OCE.x, OCE.y, true, s); var dl := (asas[i].global_transform.affine_inverse() * al - pc); var mm := Vector2(dl.x * s, dl.z) / maxf(absf(dl.y) + 6.0, 1.0); mira[i - 2] = (mira[i - 2] as Vector2).lerp(mm.limit_length(1.0), 1.0 if pri else 1.0 - exp(-dt * 7.0)); mt.set_shader_parameter("mira", mira[i - 2]); mt.set_shader_parameter("olhos", clampf(p[OLH], 0.0, 1.0))
	# pó que cai das asas
	var w := asas[0].global_transform; po_ac += (22.0 * p[POL] * (0.35 + 0.65 * absf(cos(fase)) * minf(p[FRQ] * p[AMP], 3.0) / 3.0) * (1.0 + roubo)) * dt; if a == "morre": po_ac = 0.0
	var nn := mini(int(po_ac), 6); po_ac -= int(po_ac)
	for i in nn:
		var tras := rg.randf() < 0.4; var an := deg_to_rad(rg.randf_range(0, 85) if tras else rg.randf_range(-20, 60)); var r := (rg.randf_range(9.0, 15.5) if tras else rg.randf_range(9.0, lerpf(22.0, 12.0, clampf((an + 0.35) / 1.3, 0, 1)))); var rz := RT if tras else RA; var q := w * _asa(rz.x + cos(an) * r, rz.y + sin(an) * r, tras, 1.0 if rg.randf() < 0.5 else -1.0); var v := vel * 0.35 + w.basis.y * cos(fase) * p[AMP] * minf(p[FRQ], 10.0) * 0.8 + Vector3(rg.randfn(), rg.randfn(), rg.randfn()) * (0.5 + 1.6 * p[TRE])
		solta_po.multimesh.set_instance_transform(po_i, Transform3D(Basis(v, Vector3.UP, Vector3.BACK), q)); solta_po.multimesh.set_instance_custom_data(po_i, Color(t, rg.randf_range(1.6, 3.4), rg.randf_range(0.05, 0.13), rg.randf())); po_i = (po_i + 1) % NP0
	m_po.set_shader_parameter("relogio", t); graos.visible = cena > 0.0 and k < 0.97
	if graos.visible: m_grao.set_shader_parameter("relogio", t); m_grao.set_shader_parameter("cena", cena); m_grao.set_shader_parameter("bate", bate); m_grao.set_shader_parameter("jeito", jeito); m_grao.set_shader_parameter("corpo", w)
	# faíscas
	for i in 6:
		arcos[i].visible = p[ELE] > 0.12 and i < int(1.0 + p[ELE] * 6.0); if not arcos[i].visible: continue
		var pd := w * _asa(22.3, -9.6, false, 1.0); var pe := w * _asa(22.3, -9.6, false, -1.0); var ad := ant[0].global_transform * Vector3(4.5, 4.5, -3.5); var ae := ant[1].global_transform * Vector3(-4.5, 4.5, -3.5); var l: Array = [[pd, pe], [ad, pd], [ae, pe], [w * _asa(14.0, 9.0, true, 1.0), pd], [w * _asa(14.0, 9.0, true, -1.0), pe], [ad, ae]][i]; m_arco[i].set_shader_parameter("de", l[0]); m_arco[i].set_shader_parameter("para", l[1]); m_arco[i].set_shader_parameter("tempo", t); m_arco[i].set_shader_parameter("forca", minf(p[ELE], 1.4))
func _brilhos(c: Dictionary, dt: float, a: String, k: float) -> void:
	var p := pose; var some := 0.0; var fim := smoothstep(0.36, 0.72, k) if a == "morre" else 0.0; var ca := p[CAL] * (0.3 + 0.7 * roubo); var ac := esq.global_basis.orthonormalized().inverse() * (acel * 0.012 + vel * 0.012)
	m_pele.set_shader_parameter("tempo", t); m_pele.set_shader_parameter("pisca", pisca * 0.6); m_pele.set_shader_parameter("some", some)
	m_pelo.set_shader_parameter("tempo", t); m_pelo.set_shader_parameter("pisca", pisca * 0.6); m_pelo.set_shader_parameter("some", some); m_pelo.set_shader_parameter("sopro", (-ac + Vector3(0, 0.10 * cos(fase) * p[AMP], 0.08)).limit_length(0.6)); m_pelo.set_shader_parameter("eletrico", 0.6 * p[ELE] + 0.4 * pisca); m_pelo.set_shader_parameter("calor", Vector3(1.0, 0.5, 0.16) * ca * 0.22 + Vector3(0.35, 0.5, 1.0) * p[ELE] * 0.10)
	m_olho.set_shader_parameter("tempo", t); m_olho.set_shader_parameter("alvo", c.get("alvo", global_position)); m_olho.set_shader_parameter("some", some); m_olho.set_shader_parameter("aceso", 1.0 - fim); m_olho.set_shader_parameter("alerta", 0.5 * p[OLH] + 0.5 * p[ELE]); m_olho.set_shader_parameter("pisca", pisca)
	m_coroa.set_shader_parameter("tempo", t); m_coroa.set_shader_parameter("some", some); m_coroa.set_shader_parameter("ergue", clampf(p[COR], 0.0, 1.0)); m_coroa.set_shader_parameter("veias", clampf(ca + 0.25 * roubo, 0.0, 1.0)); m_coroa.set_shader_parameter("raio", minf(p[ELE], 1.0)); m_coroa.set_shader_parameter("pisca", pisca * 0.5); m_tromba.set_shader_parameter("some", some); m_tromba.set_shader_parameter("pisca", pisca)
	for i in 2: m_ant[i].set_shader_parameter("some", some); m_ant[i].set_shader_parameter("veias", ca); m_ant[i].set_shader_parameter("pisca", pisca)
	var fl := p[ELE] * (0.4 + 0.6 * float(int(t * 24.0) % 3 != 0)); luz.light_color = Color(1.0, 0.62, 0.26).lerp(Color(0.5, 0.65, 1.0), clampf(p[ELE], 0.0, 1.0)); luz.position = Vector3(0, -1.0, -3.5); luz.light_energy = ca * 2.6 + fl * 7.0 + (3.0 * (1.0 - fim) if a == "morre" else 0.0); luz.visible = luz.light_energy > 0.03; var ol := clampf(p[OLH], 0.0, 1.0); luz_o.light_energy = ol * ol * 3.2; luz_o.visible = ol > 0.05
	if luz_o.visible: luz_o.position = esq.position + esq.basis * Vector3(0, -5.0, 5.0)
