extends Node3D
## Louva-a-deus: quatro pernas plantadas no relevo por cinemática inversa, bote armado/relâmpago/recolhe, leque de asas com olhos falsos, camuflagem.
const MALHA := "res://assets/malhas/chefe_louva.res"; static var _cache := {}
enum { FRE, ALT, PIT, PRO, ABD, ABR, SOM, FRA, FIO, TRE, VIB, CAI, NP }
# poses das patas no espaço do pronoto (lado direito): [coxa, fêmur, tíbia]
const GUARDA := [Vector3(0.20, -0.62, -0.76), Vector3(0.10, 0.93, -0.34), Vector3(-0.05, -0.90, -0.42)]
const ARMADO := [Vector3(0.52, -0.10, -0.40), Vector3(0.40, 0.92, 0.05), Vector3(-0.10, -0.55, -0.83)]
const BOTE := [Vector3(0.12, -0.42, -0.90), Vector3(-0.06, -0.10, -1.0), Vector3(-0.05, 0.12, -1.0)]
const FECHA := [Vector3(0.12, -0.42, -0.90), Vector3(-0.10, -0.04, -1.0), Vector3(-0.12, -0.75, 0.35)]
const EXIBE := [Vector3(0.92, 0.05, -0.36), Vector3(0.62, 0.78, -0.10), Vector3(0.45, 0.35, -0.82)]
const VARRE := [Vector3(0.80, -0.20, -0.56), Vector3(0.86, 0.02, -0.50), Vector3(0.90, -0.10, -0.42)]
const CAIDA := [Vector3(0.10, -0.06, -1.0), Vector3(0.04, 0.04, -1.0), Vector3(0.30, -0.02, -0.95)] # morto: estendidas no chão, para a frente
const MOLE := [Vector3(0.35, -0.92, -0.20), Vector3(0.30, -0.30, -0.90), Vector3(0.10, -0.80, -0.55)]
var esq := Skeleton3D.new(); var corpo := MeshInstance3D.new(); var pelo := MeshInstance3D.new(); var m_pelo: ShaderMaterial; var asas: Array[MeshInstance3D] = []; var m_asa: Array[ShaderMaterial] = []; var m: ShaderMaterial; var ant: Array[MeshInstance3D] = []; var m_ant: Array[ShaderMaterial] = []; var luz := OmniLight3D.new()
var ix := {}; var L := PackedFloat32Array(); var pose := PackedFloat32Array(); var de := PackedFloat32Array(); var alvo := PackedFloat32Array(); var garras: Array = []; var gde: Array = []; var mist := 1.0; var acao := ""; var t := 0.0; var pri := true; var tranco := 0.0
var pes: Array = []; var cab_yaw := 0.0; var cab_pit := 0.0; var cab_rol := 0.0; var a_yaw := 0.0; var a_pit := 0.0; var a_rol := 0.0; var t_sac := 0.0; var pos_ant := Vector3.ZERO; var vel := Vector3.ZERO; var sorte := RandomNumberGenerator.new()
static func preparar() -> void:
	if _cache.is_empty(): _cache = {"m": load(MALHA), "g": load("res://assets/texturas/chefe_casca_n.png"), "c": load("res://assets/texturas/chefe_casca.png"), "l": load("res://assets/malhas/chefe_lacraia.res"), "pelicula": load("res://assets/texturas/heroi_pelicula.png"), "reflexo": load("res://assets/texturas/heroi_reflexo.png"), "poros": load("res://assets/texturas/heroi_poros_n.png")}
static func _so(n: String, fonte: String, osso: bool) -> ArrayMesh:
	var k := "s_" + n; if _cache.has(k): return _cache[k]
	var o: ArrayMesh = _cache[fonte]; var r := ArrayMesh.new(); var ms: Dictionary = o.get_meta("malhas", {}); if ms.has(n): _cache[k] = ms[n]; return ms[n]
	for s in o.get_surface_count():
		if o.surface_get_name(s) != n: continue
		var ar := o.surface_get_arrays(s)
		if not osso: ar[Mesh.ARRAY_BONES] = null; ar[Mesh.ARRAY_WEIGHTS] = null
		r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, o.surface_get_format(s) & (0xFFF << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)) # mantém o formato de CUSTOM0 a 2
	_cache[k] = r; return r
func montar() -> void:
	preparar(); var malha: ArrayMesh = _cache.m; var d: Dictionary = malha.get_meta("dados"); L = PackedFloat32Array(d.comp); sorte.seed = 3
	for o: Array in d.ossos:
		var i := esq.add_bone(o[0]); ix[o[0]] = i; var p := Vector3(o[2][0], o[2][1], o[2][2]); if o[1] >= 0: esq.set_bone_parent(i, int(o[1])); var q: Array = d.ossos[int(o[1])][2]; p -= Vector3(q[0], q[1], q[2])
		esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, p))
	esq.reset_bone_poses(); add_child(esq); corpo.mesh = _so("casca", "m", true); corpo.skin = esq.create_skin_from_rest_transforms(); esq.add_child(corpo); corpo.skeleton = NodePath(".."); corpo.extra_cull_margin = 8.0; m = ChefeModelo.material("chefe_louva", {"casca": _cache.c, "pelicula": _cache.pelicula, "reflexo": _cache.reflexo, "poros": _cache.poros}); corpo.material_override = m
	pelo.mesh = _so("pelo", "m", true); pelo.skin = corpo.skin; esq.add_child(pelo); pelo.skeleton = NodePath(".."); pelo.extra_cull_margin = 8.0; pelo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m_pelo = ChefeModelo.material("chefe_aranha_pelo", {"raiz": Vector3(0.10, 0.055, 0.03), "contorno": Vector3(0.10, 0.12, 0.12), "contra": 0.7, "mole": 0.6}); pelo.material_override = m_pelo; pelo.set_instance_shader_parameter("longe", Vector2(45.0, 70.0)); pelo.visibility_range_end = 78.0
	for i in 4: var w := MeshInstance3D.new(); w.mesh = _so("asa%d" % (i / 2), "m", false); var k := ChefeModelo.material("chefe_asa", {"lado": 1.0 if i % 2 == 0 else -1.0, "casca": _cache.c}); w.material_override = k; w.custom_aabb = AABB(Vector3(-9, -9, -9), Vector3(18, 18, 18)); esq.add_child(w); asas.append(w); m_asa.append(k)
	for i in 2: var a := MeshInstance3D.new(); a.mesh = _so("antena", "l", false); var k := ChefeModelo.material("chefe_antena", {"lado": 1.0 if i == 0 else -1.0, "comp": 5.2, "abre": 0.75, "ergue": 0.75, "cor": Color(0.45, 0.55, 0.6)}); a.material_override = k; a.custom_aabb = AABB(Vector3(-7, -4, -7), Vector3(14, 12, 9)); a.scale = Vector3(0.5, 0.5, 1); esq.add_child(a); ant.append(a); m_ant.append(k)
	luz.light_color = Color(1.0, 0.5, 0.16); luz.omni_range = 10.0; luz.light_energy = 0.0; luz.light_volumetric_fog_energy = 0.3; add_child(luz); pose.resize(NP); de.resize(NP); alvo.resize(NP); garras = GUARDA.duplicate(); gde = GUARDA.duplicate()
	for i in 4: pes.append({"p": Vector3.ZERO, "de": Vector3.ZERO, "para": Vector3.ZERO, "k": 1.0, "ok": false})
func evento(n: String) -> void:
	if n == "dano": tranco = 1.0
func mostrar(c: Dictionary, dt: float) -> void:
	t = c.get("t", t + dt); dt = minf(dt, 0.1); var a: String = c.acao; var k: float = clampf(c.k, 0, 1)
	if a != acao: de = pose.duplicate(); gde = garras.duplicate(); mist = 1.0 if pri else 0.0; acao = a
	mist = minf(1.0, mist + dt / float({"golpe": 0.16, "gira": 0.2, "espinho": 0.3, "salto": 0.18, "asas": 0.35, "atordoado": 0.35}.get(a, 0.45))); if pri: pos_ant = global_position
	vel = vel.lerp((global_position - pos_ant) / maxf(dt, 0.001), 1.0 - exp(-dt * 10.0)); pos_ant = global_position; tranco = maxf(0.0, tranco - dt * 4.0)
	var resp := sin(t * 1.6); alvo.fill(0.0); alvo[ALT] = resp * 0.08; alvo[PRO] = 0.05 * sin(t * 1.1); alvo[ABD] = 0.05 * resp; var g: Array = GUARDA; var gk := 0.0; var g2: Array = GUARDA; var balanco := sin(t * 2.4) * 0.09
	match a:
		"anda": alvo[FRE] = balanco; alvo[PRO] = -0.05
		"golpe":
			var arma := smoothstep(0.0, 0.34, k); var vai := smoothstep(0.45, 0.52, k); var fecha := smoothstep(0.525, 0.58, k); var volta := smoothstep(0.64, 0.98, k)
			alvo[FRE] = lerpf(-1.5 * arma, 3.9, vai) * (1.0 - volta); alvo[PIT] = lerpf(-0.12 * arma, 0.30, vai) * (1.0 - volta); alvo[PRO] = lerpf(-0.42 * arma, 0.62, vai) * (1.0 - volta); alvo[ALT] = lerpf(-0.35 * arma, -0.5, vai) * (1.0 - volta); alvo[FIO] = arma * (1.0 - smoothstep(0.55, 0.75, k)) * (0.8 + 0.2 * sin(t * 30.0)); alvo[ABD] = 0.25 * arma * (1.0 - volta); alvo[TRE] = 0.5 * arma * (1.0 - vai); alvo[ABR] = 0.10 * arma * (1.0 - volta)
			if k < 0.45: g = GUARDA; g2 = ARMADO; gk = arma
			elif k < 0.525: g = ARMADO; g2 = BOTE; gk = vai
			elif k < 0.64: g = BOTE; g2 = FECHA; gk = fecha
			else: g = FECHA; g2 = GUARDA; gk = volta
		"salto": var ag := smoothstep(0.0, 0.18, k) * (1.0 - smoothstep(0.18, 0.28, k)); var ar := smoothstep(0.2, 0.32, k) * (1.0 - smoothstep(0.80, 0.95, k)); alvo[ALT] = -1.7 * ag - 1.0 * smoothstep(0.86, 0.94, k) * (1.0 - smoothstep(0.94, 1.0, k)); alvo[PIT] = -0.28 * ar; alvo[ABR] = 0.80 * ar; alvo[VIB] = ar; alvo[PRO] = 0.2 * ar; g2 = EXIBE; gk = 0.45 * ar
		"gira": var arma := smoothstep(0.0, 0.36, k); var vai := smoothstep(0.42, 0.50, k); var volta := smoothstep(0.76, 1.0, k); alvo[ALT] = lerpf(-1.3 * arma, -0.7, vai) * (1.0 - volta); alvo[PRO] = lerpf(-0.30 * arma, 0.50, vai) * (1.0 - volta); alvo[ABD] = 0.5 * arma * (1.0 - volta); alvo[ABR] = lerpf(0.12 * arma, 0.45, vai) * (1.0 - volta); alvo[VIB] = vai * (1.0 - volta); alvo[FIO] = arma * (1.0 - volta) * (0.8 + 0.2 * sin(t * 30.0)); alvo[TRE] = 0.5 * arma * (1.0 - vai); g = GUARDA if k < 0.42 else (EXIBE if k < 0.76 else VARRE); g2 = EXIBE if k < 0.42 else (VARRE if k < 0.76 else GUARDA); gk = arma if k < 0.42 else (vai if k < 0.76 else volta)
		"asas": var s := smoothstep(0.0, 0.25, k) if k > 0.0 else 1.0; s *= 1.0 - smoothstep(0.90, 1.0, k); alvo[ABR] = s; alvo[VIB] = s; alvo[PRO] = -0.38 * s + 0.05 * sin(t * 2.1); alvo[ALT] = 0.55 * s; alvo[ABD] = 0.55 * s; alvo[FIO] = 0.35 * s; g2 = EXIBE; gk = s; alvo[FRE] = sin(t * 1.9) * 0.25 * s
		"espinho": # ergue as garras abertas, o fio acende, e cada leva é um arremesso
			var arma := smoothstep(0.0, 0.26, k); var volta := smoothstep(0.90, 1.0, k); var levas := 2.0 + float(c.get("fase", 1)); var x := (k - 0.34) / 0.54 * levas; var f := x - floorf(x); var on := 1.0 if x > 0.0 and x < levas else 0.0; var joga := on * (smoothstep(0.0, 0.10, f) * (1.0 - smoothstep(0.22, 0.75, f)))
			alvo[PRO] = (-0.46 * arma + 0.62 * joga) * (1.0 - volta); alvo[ALT] = (0.55 * arma - 0.5 * joga) * (1.0 - volta); alvo[ABR] = 0.28 * arma * (1.0 - volta); alvo[FIO] = arma * (1.0 - volta) * (0.7 + 0.3 * sin(t * 26.0)); alvo[ABD] = 0.4 * arma * (1.0 - volta); alvo[TRE] = 0.35 * arma * (1.0 - joga); alvo[FRE] = (-0.9 * arma + 1.6 * joga) * (1.0 - volta); g = EXIBE if k > 0.26 else GUARDA; g2 = BOTE if k > 0.26 else EXIBE; gk = joga if k > 0.26 else arma
		"some": alvo[SOM] = 0.80 * smoothstep(0.0, 0.35, k); alvo[ALT] = -1.1 * smoothstep(0.0, 0.4, k); alvo[FRE] = balanco * 2.0; alvo[ABD] = 0.2 * k
		"surge": alvo[SOM] = 0.80 * (1.0 - k); alvo[ALT] = -1.1 * (1.0 - k); alvo[FRE] = balanco * 2.0; g2 = ARMADO; gk = 0.5 * k
		"atordoado": alvo[ALT] = -1.9 + 0.06 * sin(t * 7.0); alvo[PRO] = 0.55 + 0.05 * sin(t * 2.3); alvo[PIT] = 0.10; alvo[TRE] = 1.0; alvo[ABR] = 0.16 + 0.04 * sin(t * 6.0); alvo[ABD] = -0.35; g2 = MOLE; gk = 1.0; alvo[FRA] = 0.8
		"morre": alvo[CAI] = smoothstep(0.1, 0.62, k); alvo[ALT] = -3.7 * alvo[CAI]; alvo[PRO] = 0.9 * alvo[CAI]; alvo[TRE] = 1.0 - smoothstep(0.4, 0.8, k); alvo[ABR] = 0.22; g2 = CAIDA; gk = alvo[CAI]; alvo[FRA] = 1.0 - k
	if bool(c.get("abertura", false)): alvo[FRA] = 1.0
	var mi := mist * mist * (3.0 - 2.0 * mist)
	for i in NP: pose[i] = lerpf(de[i], alvo[i], mi)
	for i in 3: garras[i] = (gde[i] as Vector3).lerp((g[i] as Vector3).normalized().slerp((g2[i] as Vector3).normalized(), gk), mi).normalized()
	_cabeca(c, dt, a); _ossos(a, dt); _aparencia(a); pri = false
func _cabeca(c: Dictionary, dt: float, a: String) -> void:
	# gira aos trancos, quase 180 graus, e inclina quando estuda o alvo
	t_sac -= dt; var o := global_transform * Vector3(0, 8.0 + pose[ALT], -2.0 - pose[FRE]); var d := global_basis.orthonormalized().inverse() * ((c.get("alvo", o) as Vector3) - o); var y := clampf(atan2(-d.x, -d.z), -3.0, 3.0); var p := clampf(atan2(d.y, Vector2(d.x, d.z).length()), -1.0, 0.7)
	if a in ["atordoado", "morre"]: y = 0.5 * sin(t * 1.9); p = -0.5 + 0.2 * sin(t * 3.0)
	if absf(y - a_yaw) > 0.14 or absf(p - a_pit) > 0.16 or t_sac < 0.0: a_yaw = y; a_pit = p; t_sac = sorte.randf_range(0.4, 1.3); a_rol = sorte.randf_range(-0.5, 0.5) if sorte.randf() < 0.6 else 0.0
	var q := 1.0 if pri else 1.0 - exp(-dt * 15.0); cab_yaw = lerpf(cab_yaw, a_yaw, q); cab_pit = lerpf(cab_pit, a_pit, q); cab_rol = lerpf(cab_rol, a_rol, q)
static func aponta(d: Vector3, frente: Vector3) -> Quaternion:
	# osso modelado em -Y com o fio para -Z: -Y vai para d, -Z o mais perto possível de frente
	var y := -d.normalized(); var z := -(frente - y * frente.dot(y)); z = z.normalized() if z.length_squared() > 1e-5 else (Vector3.RIGHT.cross(y)).normalized(); return Basis(y.cross(z), y, z).get_rotation_quaternion()
func _ossos(a: String, dt: float) -> void:
	var p := pose; var tr := p[TRE] * 0.03 + tranco * 0.05; var trv := Vector3(sin(t * 43.0), sin(t * 51.0), sin(t * 37.0)) * tr; var chao := Mapa.altura(global_position.x, global_position.z) - global_position.y if a != "salto" else 0.0; var qt := Quaternion(Vector3.RIGHT, -p[PIT]) * Quaternion(Vector3.BACK, trv.x * 0.6 + p[CAI] * (0.5 if a != "morre" else 1.22)); var tor := esq.get_bone_rest(ix.torax).origin + Vector3(sin(t * 2.1) * 0.05, p[ALT] + chao * 0.0, -p[FRE]) + trv
	esq.set_bone_pose_position(ix.torax, tor); esq.set_bone_pose_rotation(ix.torax, qt); var qp := Quaternion(Vector3.RIGHT, -p[PRO] + trv.y * 0.5) * Quaternion(Vector3.UP, clampf(cab_yaw, -0.6, 0.6) * 0.35); esq.set_bone_pose_rotation(ix.pro, qp); var gp := qt * qp
	var gc := Quaternion(Vector3.UP, cab_yaw) * Quaternion(Vector3.RIGHT, cab_pit) * Quaternion(Vector3.BACK, cab_rol + trv.z * 3.0); esq.set_bone_pose_rotation(ix.cabeca, gp.inverse() * gc)
	for i in 4: esq.set_bone_pose_rotation(ix["abd%d" % i], Quaternion(Vector3.RIGHT, p[ABD] * 0.5 + 0.03 * sin(t * 1.6 - i * 0.6)) * Quaternion(Vector3.UP, 0.03 * sin(t * 1.1 - i * 0.7)))
	for l in 2:
		var s := 1.0 if l == 0 else -1.0; var n := "D" if l == 0 else "E"; var at := 1.0 + 0.04 * sin(t * 1.9 + l * 2.0); var f := Vector3(s, 1, 1); var d0: Vector3 = garras[0] * f; var d1: Vector3 = (garras[1] as Vector3) * f * Vector3(at, 1, 1); var d2: Vector3 = garras[2] * f; var q0 := aponta(d0, Vector3(0, 0.3, -1)); var q1 := aponta(d1, d2 - d1 * 0.2); var q2 := aponta(d2, -d1 if d2.dot(d1) < 0.9 else Vector3.DOWN); esq.set_bone_pose_rotation(ix["coxa" + n], gp.inverse() * q0); esq.set_bone_pose_rotation(ix["femur" + n], q0.inverse() * q1); esq.set_bone_pose_rotation(ix["tibia" + n], q1.inverse() * q2)
	# pernas
	var noar := a == "salto" and global_position.y - Mapa.altura(global_position.x, global_position.z) > 0.8; var inv := global_transform.affine_inverse(); var pt := Transform3D(Basis(qt), tor); var casas := [Vector3(3.5, 0, -1.7), Vector3(-3.5, 0, -1.7), Vector3(3.9, 0, 3.7), Vector3(-3.9, 0, 3.7)]
	for i in 4:
		var nm := ("A" if i < 2 else "B") + ("D" if i % 2 == 0 else "E"); var q: Dictionary = pes[i]; var ca: Vector3 = casas[i]; ca.x *= 1.0 + p[CAI] * 0.5; ca.z -= p[FRE] * 0.25; var w := global_transform * ca + vel * 0.10; w.y = q.p.y
		if not q.ok or q.p.distance_to(w) > 9.0: w.y = Mapa.altura(w.x, w.z); q.p = w; q.ok = true; q.k = 1.0
		elif q.k >= 1.0 and not noar:
			q.p.y = lerpf(q.p.y, Mapa.altura(q.p.x, q.p.z), 1.0 - exp(-dt * 20.0)); w.y = q.p.y # pousou: o pé desce até o chão na hora, sem esperar o próximo passo
			var par: Dictionary = pes[[3, 2, 1, 0][i]]; var viz: Dictionary = pes[[1, 0, 3, 2][i]]
			if Vector2(q.p.x - w.x, q.p.z - w.z).length() > 1.15 and viz.k >= 1.0 and pes[[2, 3, 0, 1][i]].k >= 1.0 and (par.k >= 1.0 or par.k < 0.4): q.de = q.p; q.k = 0.0
		if q.k < 1.0: var alv := global_transform * ca + vel * 0.16; alv.y = Mapa.altura(alv.x, alv.z); q.k = minf(1.0, q.k + dt / clampf(0.30 - vel.length() * 0.012, 0.13, 0.30)); q.p = (q.de as Vector3).lerp(alv, smoothstep(0.0, 1.0, q.k)) + Vector3.UP * sin(q.k * PI) * 1.1
		var pe: Vector3 = inv * (q.p as Vector3)
		if noar: pe = pe.lerp(Vector3(ca.x * 0.75, 1.0 + p[ALT], ca.z * 1.25 + 1.2), smoothstep(0.2, 0.7, p[ABR])); q.p = global_transform * pe; q.p.y = maxf(q.p.y, Mapa.altura(q.p.x, q.p.z))
		var morta := smoothstep(0.35, 1.0, p[CAI]) if a == "morre" else 0.0 # deitada de lado, com as pernas encolhidas
		if morta > 0.0: pe = pe.lerp(Vector3(3.9 if ca.x > 0.0 else 2.9, 0.2, ca.z * 0.8 + 0.3), morta); pe.y = lerpf(pe.y, (inv * _no_chao(global_transform * pe)).y + 0.12, morta)
		var h: Vector3 = pt * esq.get_bone_rest(ix["pf" + nm]).origin; var lat := Vector3(ca.x, 0, ca.z * 0.45).normalized(); var tz := pe + (lat * -0.75 + Vector3.UP * 0.62).normalized() * L[5]; var v := tz - h; var dd := clampf(v.length(), 0.6, (L[3] + L[4]) * 0.995); var u := v.normalized(); var ca1 := clampf((L[3] * L[3] + dd * dd - L[4] * L[4]) / (2.0 * L[3] * dd), -1.0, 1.0); var pol := (Vector3.UP + lat * 0.35).lerp(pt.basis.y + pt.basis.x * signf(ca.x) * 0.8, morta); pol = (pol - u * pol.dot(u)).normalized(); var jo := h + u * L[3] * ca1 + pol * L[3] * sqrt(1.0 - ca1 * ca1); var tn := h + u * dd
		var qf := aponta(jo - h, Vector3.UP); var qt2 := aponta(tn - jo, lat); var qs := aponta(pe - tn + lat * 0.05, Vector3.UP); esq.set_bone_pose_rotation(ix["pf" + nm], qt.inverse() * qf); esq.set_bone_pose_rotation(ix["pt" + nm], qf.inverse() * qt2); esq.set_bone_pose_rotation(ix["ps" + nm], qt2.inverse() * qs)
static func _no_chao(w: Vector3) -> Vector3: return Vector3(w.x, Mapa.altura(w.x, w.z), w.z)
func _aparencia(a: String) -> void:
	var p := pose; var tz := esq.get_bone_global_pose(ix.torax); var hd := esq.get_bone_global_pose(ix.cabeca)
	for i in 4: asas[i].transform = tz * Transform3D(Basis(Vector3.RIGHT, (-0.10 if i < 2 else -0.04) - p[ABD] * 0.1), Vector3((0.28 if i % 2 == 0 else -0.28), 0.62 if i < 2 else 0.50, 0.05 if i < 2 else 0.45)); m_asa[i].set_shader_parameter("abre", p[ABR]); m_asa[i].set_shader_parameter("vibra", 0.25 + p[VIB]); m_asa[i].set_shader_parameter("tempo", t); m_asa[i].set_shader_parameter("some", p[SOM])
	for i in 2: ant[i].transform = hd * Transform3D(Basis.from_scale(Vector3(0.5, 0.5, 1.0) * maxf(0.02, 1.0 - smoothstep(0.55, 0.95, p[SOM]))), Vector3(0.20 if i == 0 else -0.20, 0.55, -0.30)); m_ant[i].set_shader_parameter("tempo", t); m_ant[i].set_shader_parameter("nervo", 1.6 if a in ["golpe", "gira", "asas", "espinho"] else 0.7); ant[i].visible = p[SOM] < 0.95
	m_pelo.set_shader_parameter("tempo", t); m_pelo.set_shader_parameter("some", p[SOM]); pelo.visible = p[SOM] < 0.95
	m.set_shader_parameter("tempo", t); m.set_shader_parameter("some", p[SOM]); m.set_shader_parameter("fraco", p[FRA]); m.set_shader_parameter("fio", p[FIO]); m.set_shader_parameter("olho", 1.0 - 0.95 * p[CAI]); var br := p[FRA] * 1.8 + p[FIO] * 0.9; luz.visible = br > 0.03; luz.light_energy = br; luz.position = esq.get_bone_global_pose(ix.pro).origin + Vector3(0, 0.4, -1.4)
