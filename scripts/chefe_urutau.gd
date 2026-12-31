extends Node3D
## Urutau: a ave-fantasma. Esqueleto de ~90 ossos com cada rêmige solta, penas em cartões, olhos que abrem, pupila que contrai.
## Toda pose é um vetor de números (enum abaixo); a troca de ação guarda a pose anterior e mistura.
enum { ALT, RE, PIT, ROL, HX, HY, HZ, HRO, BOC, PAL, PUP, FOL, ELE, VAR, FLC, TOR, LEQ, RAB, RPI, PER, GAR, ERI, PAP, TOC, TRE, FEI, ESC, ASS, FLX, GAN, NP }
const MALHA := "res://assets/malhas/chefe_urutau.res"; const TOCO := "res://assets/malhas/chefe_toco.res"; const LUZ := Color(1.0, 0.74, 0.28); const CAMADA := 2
const MIST := {"tronco": 1.6, "olha": 1.5, "voa": 0.9, "mergulha": 0.35, "pousa": 0.7, "grita": 0.4, "guincho": 0.35, "persegue": 0.7, "atordoado": 0.55, "morre": 1.0}
var esq := Skeleton3D.new(); var corpo := MeshInstance3D.new(); var toco := MeshInstance3D.new(); var feixe := MeshInstance3D.new(); var foco := SpotLight3D.new(); var luz_papo := OmniLight3D.new(); var sombra := Decal.new()
var ix := {}; var pose := PackedFloat32Array(); var de := PackedFloat32Array(); var alvo := PackedFloat32Array(); var mist := 1.0; var acao := ""; var noar := false; var primeiro := true
var m_pena: ShaderMaterial; var m_base: ShaderMaterial; var m_pele: ShaderMaterial; var m_olho: ShaderMaterial; var m_feixe: ShaderMaterial; var m_toco: ShaderMaterial
var asa := {}; var rem: Array = []; var lados: Array = []; var olho_eixo: Array[Vector3] = []; var t := 0.0; var t_acao := 0.0
var olhar := Vector3(0, 0, -1); var olhar_alvo := Vector3(0, 0, -1); var t_sac := 0.0; var gira := 0.0; var inclina := 0.0; var inclina_alvo := 0.0; var dir_ant := Vector3.ZERO; var desvio := Vector3.ZERO; var centro_ant := Vector3.ZERO; var tranco := 0.0; var piscada := 0.0; var t_pisca := 2.0; var toco_pos := Vector3.INF; var toco_v := 0.0; var fase_asa := 0.0; var semeia := RandomNumberGenerator.new()
static func preparar() -> void:
	for r: String in [MALHA, TOCO, "res://assets/texturas/chefe_pena.png", "res://assets/texturas/chefe_pena_n.png", "res://assets/texturas/chefe_casca.png", "res://assets/texturas/chefe_casca_n.png", "res://assets/texturas/chefe_sombra.png"]: _cache[r] = load(r)
static var _cache := {}
func montar() -> void:
	preparar(); var malha: ArrayMesh = _cache[MALHA]; var d: Dictionary = malha.get_meta("dados"); semeia.seed = 9
	for o: Array in d.ossos:
		var i := esq.add_bone(o[0]); ix[o[0]] = i; var p := Vector3(o[2][0], o[2][1], o[2][2]); if o[1] >= 0: esq.set_bone_parent(i, int(o[1])); var q: Array = d.ossos[int(o[1])][2]; p -= Vector3(q[0], q[1], q[2])
		esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, p))
	esq.reset_bone_poses(); add_child(esq); corpo.mesh = malha; corpo.skin = esq.create_skin_from_rest_transforms(); esq.add_child(corpo); corpo.skeleton = NodePath(".."); corpo.extra_cull_margin = 12.0; corpo.layers = CAMADA
	m_pena = ChefeModelo.material("chefe_pena", {"cor": _cache["res://assets/texturas/chefe_pena.png"], "relevo": _cache["res://assets/texturas/chefe_pena_n.png"]}); m_base = ChefeModelo.material("chefe_base"); m_pele = ChefeModelo.material("chefe_pele"); m_olho = ChefeModelo.material("chefe_olho")
	for s in malha.get_surface_count(): corpo.set_surface_override_material(s, {"pena": m_pena, "base": m_base, "pele": m_pele, "olho": m_olho}[malha.surface_get_name(s)])
	asa = d.asa; for r: Array in asa.rem: rem.append([String(r[0]), float(r[1])])
	for l: String in ["D", "E"]:
		var v := {"s": 1.0 if l == "D" else -1.0, "u": ix["umero" + l], "f": ix["ante" + l], "m": ix["mao" + l], "p0": esq.get_bone_rest(ix["umero" + l]).origin, "r": [], "olho": ix["olho" + l], "ps": ix["palpS" + l], "pi": ix["palpI" + l], "coxa": ix["coxa" + l], "tarso": ix["tarso" + l], "dedos": [ix["dedo0" + l], ix["dedo1" + l], ix["dedo2" + l], ix["dedo3" + l]]}
		for r: Array in rem: v.r.append(ix[r[0] + l])
		lados.append(v); var dz := -Vector3(d.olho.dir[0] * v.s, d.olho.dir[1], d.olho.dir[2]).normalized(); olho_eixo.append(Vector3(0, cos(PI / 4), sin(PI / 4)).cross(dz).normalized())
	m_toco = ChefeModelo.material("chefe_toco", {"casca": _cache["res://assets/texturas/chefe_casca.png"], "casca_n": _cache["res://assets/texturas/chefe_casca_n.png"]}); toco.mesh = _cache[TOCO]; toco.material_override = m_toco; toco.top_level = true; toco.visible = false; add_child(toco)
	var cone := CylinderMesh.new(); cone.top_radius = 0.0; cone.bottom_radius = 1.0; cone.height = 1.0; cone.radial_segments = 40; cone.rings = 1; m_feixe = ChefeModelo.material("chefe_feixe"); var st := SurfaceTool.new(); st.create_from(cone, 0); var am := ArrayMesh.new(); st.commit(am); feixe.mesh = _cone(); feixe.material_override = m_feixe; feixe.top_level = true; feixe.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; feixe.visible = false; add_child(feixe)
	foco.top_level = true; foco.light_color = LUZ; foco.spot_range = 75.0; foco.spot_angle = 13.0; foco.spot_angle_attenuation = 0.8; foco.spot_attenuation = 0.7; foco.light_energy = 0.0; foco.shadow_enabled = int(ChefeModelo.opcao("qualidade", 2)) >= 1; foco.light_cull_mask = 0xFFFFFFFF & ~CAMADA; foco.shadow_caster_mask = 0xFFFFFFFF & ~CAMADA; foco.light_volumetric_fog_energy = 0.05; add_child(foco)
	luz_papo.light_color = Color(1.0, 0.5, 0.14); luz_papo.omni_range = 16.0; luz_papo.light_energy = 0.0; luz_papo.light_volumetric_fog_energy = 0.3; luz_papo.omni_attenuation = 1.3; luz_papo.light_cull_mask = 0xFFFFFFFF; add_child(luz_papo)
	sombra.top_level = true; sombra.texture_albedo = _cache["res://assets/texturas/chefe_sombra.png"]; sombra.size = Vector3(56, 40, 56); sombra.cull_mask = 0xFFFFFFFF & ~CAMADA; sombra.upper_fade = 0.02; sombra.lower_fade = 0.02; sombra.normal_fade = 0.0; sombra.visible = false; add_child(sombra)
	pose.resize(NP); de.resize(NP); alvo.resize(NP); pose[ESC] = 1.0
static func _cone() -> ArrayMesh:
	var v := PackedVector3Array(); var n := 40
	for i in n: var a := i * TAU / n; var b := (i + 1) * TAU / n; v.append_array([Vector3.ZERO, Vector3(cos(a) * 1.02, sin(a) * 1.02, -1), Vector3(cos(b) * 1.02, sin(b) * 1.02, -1), Vector3(0, 0, -1), Vector3(cos(b) * 1.02, sin(b) * 1.02, -1), Vector3(cos(a) * 1.02, sin(a) * 1.02, -1)])
	var m := ArrayMesh.new(); var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return m
func evento(n: String) -> void:
	if n == "dano": tranco = 1.0; piscada = 1.0
func _p(d: Dictionary) -> void:
	for k: int in d: alvo[k] = d[k]
func _alvos(c: Dictionary, dt: float) -> void:
	var a: String = c.acao; var k: float = clampf(c.k, 0, 1); var resp := sin(t * 1.15); alvo.fill(0.0); alvo[ESC] = 1.0
	# respiração, rumo da cabeça padrão no eixo do corpo
	if noar: _p({ALT: 0.0, RE: 5.2, PIT: 1.46, HY: 0.86, HZ: -0.5, PAL: 0.8, PUP: 0.35, LEQ: 1.0, RAB: 0.45, ELE: 0.10, TOR: -0.05, FLX: 0.05, PER: 0.0, ERI: 0.0})
	else: _p({ALT: 8.9, PIT: 0.05, HY: 0.2, HZ: -1.0, PAL: 0.9, PUP: 0.35, FOL: 1.0, TOC: 1.0, PER: 0.35, GAR: 0.75, ERI: 0.08 + resp * 0.05})
	match a:
		"tronco": _p({PIT: -0.05 + resp * 0.006, HX: 0.06, HY: 0.97, HZ: -0.24, HRO: 0.06, PAL: 0.0 + 0.035 * smoothstep(0.93, 1.0, sin(t * 0.5)), PUP: 0.8, ERI: -0.09 + resp * 0.055})
		"olha": _p({PIT: 0.10 + resp * 0.01, PAL: 0.92 * smoothstep(0.25, 1.0, t_acao / 1.5), PUP: lerpf(0.98, 0.40, smoothstep(1.0, 1.9, t_acao)) + 0.05 * sin(t * 1.7), ERI: 0.10 + resp * 0.04, FEI: smoothstep(0.7, 1.7, t_acao)}); _cabeca(olhar, 0.10)
		"voa": var f := sin(fase_asa); _p({ELE: 0.13 + f * 0.42 * tranco_asa(), FLC: -0.10 * f * tranco_asa(), FLX: 0.055 - cos(fase_asa) * 0.05 * tranco_asa(), PUP: 0.4, FEI: 0.75, ALT: -f * 0.7 * tranco_asa()}); _cabeca(olhar.lerp(-global_basis.z, 0.35).normalized(), 1.46)
		"persegue": var f := sin(fase_asa); _p({ELE: 0.16 + f * 0.62, VAR: 6.0, FLC: -0.22 * f, FLX: 0.06 - cos(fase_asa) * 0.09, TOR: -0.08 - 0.14 * cos(fase_asa), PUP: 0.18, PAL: 0.66, BOC: 0.78 + 0.12 * sin(t * 6.0), GAN: 0.5, FEI: 1.0, ALT: -f * 1.1, ERI: 0.12, RAB: 0.6}); _cabeca(olhar, 1.46); alvo[HRO] *= 0.3
		"mergulha":
			var rec := smoothstep(0.0, 0.3, k) * (1.0 - smoothstep(0.80, 0.97, k)); var ab := smoothstep(0.28, 0.62, k); var gar := smoothstep(0.55, 0.85, k)
			_p({ELE: 0.10 + 0.55 * smoothstep(0.0, 0.18, k) * (1.0 - smoothstep(0.2, 0.4, k)) + 0.55 * smoothstep(0.8, 1.0, k), VAR: -34.0 * rec, FLC: 0.62 * rec, LEQ: 1.0 - 0.72 * rec, RAB: 0.15 + 0.85 * smoothstep(0.8, 1.0, k), PIT: 1.52 - 0.75 * smoothstep(0.75, 1.0, k), BOC: ab, GAN: ab, PAL: 0.62, PUP: 0.14, PER: gar, GAR: -0.5 * gar, ERI: 0.10 + 0.25 * ab, FEI: 1.0 - ab, TRE: ab * 0.35, FLX: 0.05 + 0.09 * smoothstep(0.75, 1.0, k)}); _cabeca((-global_basis.z).lerp(olhar, 0.4).normalized(), alvo[PIT])
		"pousa":
			var q := smoothstep(0.45, 1.0, k); var bate := sin(t * 11.0) * (1.0 - q); _p({ALT: 8.9 + 2.5 * (1.0 - k), PIT: lerpf(0.75, 0.10, q), FOL: q, ELE: 0.75 + bate * 0.5, VAR: 8.0 * (1.0 - q), LEQ: 1.0, RAB: 1.0 - q, RPI: -0.5 * (1.0 - q), PER: 1.0 - 0.65 * smoothstep(0.55, 0.9, k), GAR: lerpf(-0.4, 0.75, q), ERI: 0.25 * (1.0 - q) + 0.05, TOC: smoothstep(0.35, 0.8, k), FLX: 0.10 * (1.0 - q), PUP: 0.3}); _cabeca(olhar, alvo[PIT])
		"guincho": # para no ar, puxa o fôlego de asas altas, o papo incha; e então tudo se abre no grito
			var pu := smoothstep(0.0, 0.60, k); var g := smoothstep(0.66, 0.71, k) * (1.0 - smoothstep(0.90, 1.0, k)); var bate := sin(t * 9.0) * (1.0 - g)
			_p({ELE: 0.42 + 0.30 * bate * (1.0 - 0.6 * pu) + 0.20 * pu - 0.12 * g, FLC: 0.18 * pu * (1.0 - g), FLX: 0.10 + 0.06 * g, VAR: 8.0 * pu, LEQ: 1.0, RAB: 0.5 + 0.5 * pu, PIT: lerpf(1.25, 0.72, pu) + 0.25 * g, PAP: 0.95 * pu * (1.0 - 0.8 * g), ERI: 0.15 + 0.45 * pu + 0.5 * g, BOC: 0.10 * pu + 0.95 * g, GAN: maxf(g, 0.4 * pu), TRE: 0.25 * pu + g, PAL: 0.62, PUP: lerpf(0.4, 0.10, pu), FEI: 0.7 * (1.0 - g), ALT: -bate * 0.8, PER: 0.4}); _cabeca(olhar.lerp(-global_basis.z, 0.4).normalized(), alvo[PIT])
		"grita":
			var g := smoothstep(0.0, 0.18, k if k > 0.0 else 1.0) * (1.0 - smoothstep(0.88, 1.0, k)); 
			if noar: _p({ELE: 0.45, FLX: 0.12, PIT: 1.0})
			else: _p({PIT: 0.22 * g, FOL: 1.0 - g, ELE: 0.42 * g, VAR: 9.0 * g, FLC: -0.05 * g, LEQ: g, RAB: 0.6 * g, TRE: g}) # asa toda aberta: meio dobrada, ela quebrava num degrau
			alvo[BOC] = g; alvo[GAN] = g; alvo[ERI] = 0.1 + 0.95 * g; alvo[TRE] = g; alvo[PAL] = 0.62; alvo[PUP] = 0.16; alvo[PAP] = 0.25 * g; _cabeca(olhar.lerp(-global_basis.z, 0.5).normalized(), alvo[PIT])
		"atordoado": _p({ALT: 3.1 + sin(t * 2.2) * 0.12, RE: 3.4, PIT: 1.30, ROL: 0.10 + 0.05 * sin(t * 1.9), FOL: 0.16, ELE: -0.10 + 0.04 * sin(t * 5.0), VAR: -14.0, FLC: 0.12, LEQ: 0.8, RAB: 0.7, HX: 0.32 * sin(t * 1.7), HY: 0.85, HZ: -0.10 + 0.16 * sin(t * 2.6), HRO: 0.55 * sin(t * 1.3), BOC: 0.22, GAN: 0.9, PAL: 0.52 + 0.16 * sin(t * 3.1), PUP: 0.55 + 0.35 * sin(t * 4.3), ERI: 0.42 + 0.08 * sin(t * 9.0), PAP: 0.55, TOC: 0.0, PER: 0.2, GAR: 0.2, ASS: 1.0})
		"morre": # as asas ficam para cima enquanto o corpo cai; no chão ela deita de asas abertas, cabeça tombada e olho fechado
			var ch := smoothstep(0.45, 0.80, k); var ar := 1.0 - ch; _p({ALT: lerpf(6.0, 2.75, ch), RE: 3.4, PIT: lerpf(1.0, 1.44, ch), ROL: 0.35 * ar * sin(t * 3.0) + 0.14 * ch, FOL: 0.10, ELE: lerpf(0.95 + 0.12 * sin(t * 13.0), -0.13, ch), VAR: lerpf(10.0, -16.0, ch), FLC: lerpf(0.25, 0.10, ch), LEQ: 0.85, RAB: 0.7, HX: lerpf(0.25 * sin(t * 2.0), 0.75, ch), HY: lerpf(0.4, 0.55, ch), HZ: lerpf(-0.8, -0.35, ch), HRO: 0.7 * ch, BOC: lerpf(0.55, 0.16, ch), GAN: 0.8 * ar, PAL: 0.55 * ar, PUP: 0.8, ERI: 0.45 * ar, PAP: 0.7 * ar, TOC: 0.0, PER: 0.25, GAR: 0.75, ASS: 1.0, FLX: 0.14 * ar})
	if bool(c.get("abertura", false)): alvo[PAP] = maxf(alvo[PAP], 0.85 + 0.15 * sin(t * 6.0)); alvo[ERI] += 0.12
func tranco_asa() -> float: return smoothstep(0.35, 0.75, 0.5 + 0.5 * sin(t * 0.55))
## vira a cabeça para uma direção do mundo (corpo inclinado de pit)
func _cabeca(d: Vector3, pit: float) -> void:
	var l := global_basis.orthonormalized().inverse() * d; l = l.rotated(Vector3.RIGHT, pit); var cos_ := l.dot(Vector3(0, 0.25, -0.97)); if not noar and cos_ < -0.55: l = l.slerp(Vector3(signf(l.x + 0.001), 0, 0), 0.6)
	l = l.normalized(); alvo[HX] = l.x; alvo[HY] = l.y; alvo[HZ] = l.z; alvo[HRO] = inclina
func mostrar(c: Dictionary, dt: float) -> void:
	t = c.get("t", t + dt); var a: String = c.acao; dt = minf(dt, 0.1)
	if a != acao:
		if a in ["voa", "persegue", "mergulha", "guincho"]: noar = true
		elif a in ["tronco", "olha", "pousa", "atordoado", "morre"]: noar = false
		de = pose.duplicate(); mist = 1.0 if primeiro else 0.0; acao = a; t_acao = 9.0 if primeiro else 0.0
		if a == "morre": toco_pos = Vector3.INF
	t_acao += dt; mist = minf(1.0, mist + dt / float(MIST.get(a, 0.7))); fase_asa += dt * (5.4 if a == "persegue" else 3.1)
	# olhar em trancos de ave: parado, pulo rápido, parado
	var ol: Vector3 = c.get("olhar", Vector3.ZERO); if ol.length_squared() < 0.01: ol = -global_basis.z
	ol = ol.normalized(); t_sac -= dt
	if primeiro: olhar = ol; olhar_alvo = ol
	if ol.angle_to(olhar_alvo) > 0.11 or t_sac <= 0.0: olhar_alvo = ol; t_sac = semeia.randf_range(0.35, 0.9); inclina_alvo = semeia.randf_range(-0.20, 0.20) if semeia.randf() < 0.55 else inclina_alvo
	olhar = olhar.lerp(olhar_alvo, 1.0 - exp(-dt * 16.0)).normalized(); inclina = lerpf(inclina, inclina_alvo, 1.0 - exp(-dt * 11.0))
	_alvos(c, dt); var m := mist * mist * (3.0 - 2.0 * mist)
	for i in NP: pose[i] = lerpf(de[i], alvo[i], m)
	# inclinação lateral na curva
	var dd := -global_basis.z; if primeiro: dir_ant = dd
	var g := dir_ant.signed_angle_to(dd, Vector3.UP) / maxf(dt, 0.001); dir_ant = dd; gira = lerpf(gira, clampf(g * 0.55, -0.9, 0.9) if noar else 0.0, 1.0 - exp(-dt * 3.0))
	# o corpo não pula quando a origem do nó muda de sentido (chão <-> centro)
	var ho := Vector3(0, pose[ALT] * pose[ESC], pose[RE]); var mundo := global_transform * ho
	if mist < 0.05 and not primeiro and centro_ant.distance_to(mundo) > 2.5 and centro_ant.distance_to(mundo) < 40.0 and desvio.length() < 0.5: desvio = centro_ant - mundo
	desvio *= exp(-dt * 3.2); mundo += desvio; centro_ant = mundo; tranco = maxf(0.0, tranco - dt * 3.5); _pisca(dt); _ossos(global_basis.inverse() * (mundo - global_position)); _luzes(c, dt); primeiro = false
func _pisca(dt: float) -> void:
	t_pisca -= dt; piscada = maxf(0.0, piscada - dt * 7.0)
	if t_pisca < 0.0: t_pisca = semeia.randf_range(2.5, 6.0); piscada = 1.0
static func qz(a: float) -> Quaternion: return Quaternion(Vector3.BACK, a)
func _ossos(ho: Vector3) -> void:
	var p := pose; var tre := p[TRE]; var tr := func(f: float) -> float: return sin(t * f) * 0.022 * tre
	esq.scale = Vector3.ONE * p[ESC]; esq.position = ho; var Q := Quaternion.IDENTITY
	esq.set_bone_pose_rotation(ix.quadril, Quaternion(Vector3.BACK, -p[ROL] - gira) * Quaternion(Vector3.RIGHT, -p[PIT] + tranco * 0.12 + tr.call(47.0)))
	esq.set_bone_pose_rotation(ix.espinha, Quaternion(Vector3.RIGHT, tr.call(39.0) + (0.10 if noar else 0.02))); var ch := 1.0 + 0.014 * sin(t * 1.15) + 0.02 * p[ERI]; esq.set_bone_pose_scale(ix.peito, Vector3(ch, 1.0, ch + 0.012 * sin(t * 1.15)))
	# cabeça: direção no espaço do corpo, dividida em três vértebras
	var d := Vector3(p[HX], p[HY], p[HZ]).normalized(); var hz := Vector2(d.x, d.z).length(); var yaw := atan2(-d.x, -d.z) * smoothstep(0.05, 0.45, hz); var pi := atan2(d.y, hz * (1.0 if d.z < 0.0 or hz > 0.3 else -1.0)); Q = Quaternion(Vector3.UP, yaw) * Quaternion(Vector3.RIGHT, pi - PI / 4) * Quaternion(Vector3(0, 0.7071, -0.7071), p[HRO] + tr.call(61.0) * 2.0); Q = Q * Quaternion(Vector3.RIGHT, 0.58 * p[BOC] + tr.call(53.0))
	esq.set_bone_pose_rotation(ix.pesc1, Quaternion.IDENTITY.slerp(Q, 0.28)); esq.set_bone_pose_rotation(ix.pesc2, Quaternion.IDENTITY.slerp(Q, 0.34)); esq.set_bone_pose_rotation(ix.cabeca, Quaternion.IDENTITY.slerp(Q, 0.38)); esq.set_bone_pose_position(ix.pesc2, esq.get_bone_rest(ix.pesc2).origin + Vector3(0, 0.25, -1.0) * p[BOC] * (0.4 if noar else 1.0)); esq.set_bone_pose_position(ix.cabeca, esq.get_bone_rest(ix.cabeca).origin + Vector3(0, 0.2, -0.7) * p[BOC] * (0.4 if noar else 1.0)); esq.set_bone_pose_rotation(ix.queixo, Quaternion(Vector3.RIGHT, -1.34 * p[BOC] + tr.call(71.0) * 2.0))
	var pal := clampf(p[PAL] * (1.0 - smoothstep(0.2, 0.8, piscada) * float(p[PAL] > 0.3)), 0.0, 1.0); var fol := p[FOL]; var fe := smoothstep(0.0, 1.0, fol)
	for li in 2:
		var v: Dictionary = lados[li]; var s: float = v.s; var ex := olho_eixo[li]; esq.set_bone_pose_rotation(v.ps, Quaternion(ex.cross(Vector3.UP).normalized(), s * (0.32 * pal + 0.26 * p[BOC])) * Quaternion(ex, pal * 1.02 - 0.02 - 0.34 * p[BOC])) # de boca aberta a cabeça sobe: sem descer a pálpebra junto, a cara de caçadora vira susto
		esq.set_bone_pose_rotation(v.pi, Quaternion(ex, -pal * 0.80)); esq.set_bone_pose_rotation(v.olho, Quaternion(Vector3(0, 0.7071, 0.7071), s * 0.40 * p[PAL]) * Quaternion(ex, -0.08 * p[PAL] - 0.42 * p[BOC]))
		var f := clampf(fe + p[ASS] * s * 0.10, 0, 1); var ele := p[ELE] + p[ASS] * s * 0.10 + gira * s * 0.12
		var au := lerpf(-16.0 + p[VAR] * 0.7 - 46.0 * p[FLC], -112.0, f); var af := lerpf(10.0 + p[VAR] + 34.0 * p[FLC], 50.0, f); var am := lerpf(-10.0 + p[VAR] * 1.3 - 42.0 * p[FLC], -98.0, f); var r := deg_to_rad(1.0) * s; var du := (au + 16.0); var df := (af - 10.0); var dm := (am + 10.0)
		esq.set_bone_pose_position(v.u, v.p0 + Vector3(s * 0.95, -0.65, -0.70) * f); esq.set_bone_pose_rotation(v.u, Quaternion(Vector3.BACK, -s * 0.13 * f) * Quaternion(Vector3.UP, s * lerpf(-ele, 1.72, f)) * Quaternion(Vector3.RIGHT, p[TOR] * (1.0 - f)) * qz(du * r)); esq.set_bone_pose_rotation(v.f, qz((df - du) * r) * Quaternion(Vector3.UP, s * (ele * 0.42 - p[FLC] * 0.1) * (1.0 - f))); esq.set_bone_pose_rotation(v.m, qz((dm - df) * r) * Quaternion(Vector3.UP, s * (0.10 - ele * 0.2) * (1.0 - f)))
		for i in rem.size():
			var b: float = rem[i][1]; var alv: float; var pai: float
			if i < 10: alv = lerpf(am + (b + 10.0) * p[LEQ], -97.0 - (9 - i) * 0.9, f); pai = dm
			elif i < 22: var j := (i - 10) / 11.0; alv = lerpf(b + p[VAR] * 0.6 - 6.0 * p[FLC] * (1.0 - j), lerpf(-107.0, -128.0, j), f); pai = df
			else: alv = lerpf(b, -116.0 + (i - 22) * 6.0, f); pai = du
			esq.set_bone_pose_rotation(v.r[i], qz(((alv - b) - pai) * r))
		var pe := p[PER]; esq.set_bone_pose_rotation(v.coxa, Quaternion(Vector3.RIGHT, lerpf(0.0, 1.35, pe) if noar else lerpf(-0.25, 1.1, clampf((pe - 0.35) / 0.65, 0, 1))) * Quaternion(Vector3.BACK, s * 0.10)); esq.set_bone_pose_rotation(v.tarso, Quaternion(Vector3.RIGHT, lerpf(-0.05, 0.25, pe) if noar else 0.0))
		for j in 4: esq.set_bone_pose_rotation(v.dedos[j], Quaternion(Vector3.RIGHT, (-1.0 if j < 3 else 1.0) * p[GAR] * 1.3))
	esq.set_bone_pose_rotation(ix.rabo, Quaternion(Vector3.RIGHT, p[RPI] + (0.03 if noar else 0.02)) * Quaternion(Vector3.UP, gira * 0.6))
	for i in 10: esq.set_bone_pose_rotation(ix["R%d" % i], qz(deg_to_rad((i - 4.5) * (1.2 + 8.0 * p[RAB]))) * Quaternion(Vector3.RIGHT, absf(i - 4.5) * 0.012))
func _luzes(c: Dictionary, dt: float) -> void:
	var p := pose; m_pena.set_shader_parameter("tempo", t); m_pena.set_shader_parameter("erica", p[ERI]); m_pena.set_shader_parameter("flexao", p[FLX] * (1.0 - p[FOL])); m_pena.set_shader_parameter("vento", (1.0 if noar else 0.25)); m_pena.set_shader_parameter("papo", p[PAP]); m_base.set_shader_parameter("papo", p[PAP]); m_base.set_shader_parameter("tempo", t); m_pele.set_shader_parameter("papo", p[PAP]); m_pele.set_shader_parameter("garganta", p[GAN]); m_pele.set_shader_parameter("tempo", t); m_olho.set_shader_parameter("pupila", clampf(p[PUP], 0, 1)); m_olho.set_shader_parameter("tempo", t); m_olho.set_shader_parameter("aceso", (0.35 + 0.65 * smoothstep(0.1, 0.7, p[PAL])) * (0.25 if acao == "tronco" else 1.0))
	# toco onde pousa: fica para trás quando o bicho voa
	var quer := p[TOC] if not noar else 0.0
	if quer > 0.02 and (toco_pos == Vector3.INF or (toco_v < 0.05 and toco_pos.distance_to(global_position) > 1.0) or acao == "morre"): toco_pos = global_position; toco.global_transform = Transform3D(Basis(Vector3.UP, global_rotation.y), toco_pos)
	toco_v = move_toward(toco_v, quer, dt * (0.35 if noar else 1.8)); if primeiro: toco_v = quer
	toco.visible = toco_v > 0.02; if toco.visible: toco.scale = Vector3.ONE * p[ESC]; m_toco.set_shader_parameter("sobe", toco_v)
	var cab := esq.global_transform * esq.get_bone_global_pose(ix.cabeca); var fr := p[FEI]; feixe.visible = fr > 0.02
	if feixe.visible:
		var o := cab * Vector3(0, 1.6, -2.1); var b := Basis.looking_at(olhar, Vector3.UP if absf(olhar.y) < 0.98 else Vector3.RIGHT); feixe.global_transform = Transform3D(b * Basis.from_scale(Vector3(15.0, 15.0, 66.0)), o); foco.global_transform = Transform3D(b, o); m_feixe.set_shader_parameter("forca", fr * 0.24); m_feixe.set_shader_parameter("tempo", t)
	foco.visible = fr > 0.02; foco.light_energy = fr * 8.0; var br := maxf(p[PAP], p[GAN] * p[BOC] * 0.22); luz_papo.visible = br > 0.02
	if luz_papo.visible: luz_papo.global_position = cab * Vector3(0, -0.4, -4.4); luz_papo.light_energy = br * 3.2
	var alto := global_position.y - Mapa.altura(global_position.x, global_position.z); sombra.visible = noar
	if noar: sombra.global_transform = Transform3D(Basis(Vector3.UP, global_rotation.y), Vector3(global_position.x, global_position.y - alto + 4.0, global_position.z)); sombra.modulate = Color(1, 1, 1, clampf(1.15 - alto / 90.0, 0.25, 1.0)); sombra.size = Vector3.ONE * (50.0 + alto * 0.25) * Vector3(1, 0, 1) + Vector3(0, 34, 0)
