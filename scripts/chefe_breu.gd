extends Node3D
## O Breu, o Escorpião-Rei. Oito patas plantadas por cinemática inversa, cauda de seis peças com mola e atraso (e um arco exato quando o ferrão desce em c.ponta),
## braços com cotovelo resolvido, coroa de catorze chifres com osso próprio (caem e ficam no chão quando ele morre).
## A luz: c.luz (0 some no escuro, 1 fluoresce inteiro) e c.foco (de onde ela vem). Pose = vetor de números; a troca de ação guarda a pose anterior e mistura.
const RES := "res://assets/malhas/chefe_breu.res"; const TEX := "res://assets/texturas/"
const ALTO_SURGE := 44.0   # de que altura ele desce em `surge` (o modelo faz o deslocamento; c.pos é onde ele pousa)
const ALCANCE := 26.0      # até onde o ferrão chega sem esticar feio, a partir de c.pos
const RAIO_ANEL := 48.0    # raio final do anel de breu de `apaga`, se a regra não mandar c.anel
enum { ALT, REC, LAD, PIT, ROL, GUI, ARQ, LAT, TRE, QUE, OLH, RIG, VIV, ERG, TC, TY = TC + 6, TB, BD, BE = BD + 8, NP = BE + 8 }
const MIST := {"surge": 0.01, "espera": 0.55, "anda": 0.5, "garra": 0.16, "ferrao": 0.22, "preso": 0.12, "varre": 0.25, "corre": 0.30, "cospe": 0.35, "laser": 0.35, "apaga": 0.40, "some": 0.35, "cai": 0.10, "devora": 0.60, "atordoado": 0.45, "preso_luz": 0.30, "morre": 0.45}
# pontas das patas em repouso, lado direito (y = superfície), e para onde cada quadril aponta
const CASA := [Vector3(9.5, 0, -16.0), Vector3(13.0, 0, -9.4), Vector3(14.4, 0, -1.0), Vector3(12.4, 0, 8.6)]
const RUMO := [Vector3(0.66, 0.12, -0.74), Vector3(0.93, 0.12, -0.34), Vector3(0.98, 0.12, 0.16), Vector3(0.78, 0.12, 0.62)]
# mão direita: punho (x para fora, y, z, no espaço do corpo em repouso), guinada (+ fora), arfagem (+ cima), giro, abertura do dedo, cotovelo
const M_GUARDA := [9.2, 5.6, -13.4, -0.40, 0.08, 0.30, 0.34, 0.0]; const M_FRENTE := [6.4, 5.0, -16.2, -0.20, 0.02, 0.35, 0.80, 0.0]; const M_ABERTA := [11.6, 8.2, -12.0, 0.30, 0.38, 0.55, 1.0, 0.4]; const M_ALTA := [9.6, 14.0, -11.4, 0.16, 0.95, 0.30, 1.0, 0.6]; const M_CHAO := [10.2, 4.6, -13.2, 0.10, -0.10, 0.10, 0.55, -0.4]; const M_ROSTO := [6.2, 9.0, -12.6, -1.05, 0.42, 0.9, 0.12, 0.8]; const M_ABRACO := [8.4, 4.8, -14.0, -0.78, -0.12, 0.2, 0.55, 0.1]
# cauda: direção de cada peça em graus no plano dela (0 para trás, 90 para cima, 180 para a frente, 270 para baixo)
const C_REI := [32.0, 60.0, 86.0, 109.0, 138.0, 232.0]; const C_MIRA := [58.0, 84.0, 104.0, 118.0, 136.0, 205.0]; const C_GOLPE := [70.0, 104.0, 140.0, 176.0, 214.0, 262.0]; const C_BAIXA := [-6.0, -16.0, -10.0, -2.0, 6.0, 16.0]; const C_ALTA := [62.0, 78.0, 90.0, 96.0, 92.0, 78.0]; const C_CHAO := [6.0, -14.0, -22.0, -12.0, -2.0, -8.0]; const C_ENROLA := [44.0, 86.0, 128.0, 172.0, 218.0, 296.0]
static var _cache := {}
var esq := Skeleton3D.new(); var ix := {}; var lo := PackedInt32Array(); var bra := PackedInt32Array(); var mes := PackedInt32Array(); var cau := PackedInt32Array(); var chi := PackedInt32Array(); var chi_pai := PackedInt32Array()
var m_casca: ShaderMaterial; var m_olho: ShaderMaterial; var m_coroa: ShaderMaterial; var m_pelo: ShaderMaterial; var m_nevoa: ShaderMaterial; var m_po: ShaderMaterial; var m_suga: ShaderMaterial; var m_anel: ShaderMaterial; var mats: Array[ShaderMaterial] = []
var nevoa := MultiMeshInstance3D.new(); var po := MultiMeshInstance3D.new(); var suga := MultiMeshInstance3D.new(); var anel := MeshInstance3D.new(); var luz := OmniLight3D.new(); var luz_v := OmniLight3D.new(); var fi := [0, 0]
var TRO := Vector3.ZERO; var OMB := Vector3.ZERO; var PON := Vector3.ZERO; var seg := PackedFloat32Array(); var tam := PackedFloat32Array(); var qua: Array[Vector3] = []; var off: Array[Vector3] = []; var cseg := PackedFloat32Array(); var lbra := PackedFloat32Array(); var cbase := Vector3.ZERO; var cinza: Array = []; var ci := 0
var pose := PackedFloat32Array(); var de := PackedFloat32Array(); var alvo := PackedFloat32Array(); var mist := 1.0; var acao := ""; var pri := true; var t := 0.0; var t_acao := 0.0; var pisca := 0.0; var tranco := 0.0; var rg := RandomNumberGenerator.new(); var k_ant := 0.0
var pes: Array[Vector3] = []; var pde: Array[Vector3] = []; var pk := PackedFloat32Array(); var war := PackedFloat32Array(); var tar: Array[Vector3] = []; var sup: Array[Vector3] = []; var vel := Vector3.ZERO; var pos_ant := Vector3.ZERO; var acel := Vector3.ZERO; var passada := 0.0
var th := PackedFloat32Array(); var tv := PackedFloat32Array(); var yh := PackedFloat32Array(); var yv := PackedFloat32Array(); var P: Array[Vector3] = []; var Q: Array[Vector3] = []; var est := 1.0; var crava := 0.0; var ponta := Vector3.ZERO; var tip := Vector3.ZERO; var bocal := Vector3.ZERO
var brilho := 0.0; var foco := Vector3.ZERO; var chaga := 0.0; var some := 0.0; var morte := -1.0; var veneno := 0.0; var ouro := 0.0; var mira := Vector2.ZERO; var giro := 0.0; var desce := 0.0; var chao := 0.0; var caindo: Array = []; var gotas := 0.0; var fuma := 0.0; var respira := 0.0; var m_alt := 0.0; var v_alt := 0.0
static func preparar() -> void:
	if not _cache.is_empty(): return
	var r: Resource = load(RES); _cache = {"m": r.get_meta("malhas"), "d": r.get_meta("dados"), "rel": load(TEX + "chefe_breu_rel.webp"), "velho": load(TEX + "chefe_breu_velho.webp"), "reflexo": load(TEX + "heroi_reflexo.png"), "pelicula": load(TEX + "heroi_pelicula.png")}
	for s: String in ["casca", "olho", "coroa", "pelo", "po", "suga", "anel"]: _cache["s_" + s] = load("res://shaders/chefe_breu_%s.gdshader" % s)
static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
## Quanto o corpo já girou em `varre` (radianos, contra o relógio visto de cima, vezes o lado): a cauda sai de trás dele, então varre o ângulo PI + isto
static func giro_varre(k: float) -> float: return TAU * smoothstep(0.35, 0.75, k)
func _peca(n: String, mat: ShaderMaterial, sombra := true) -> MeshInstance3D:
	var g := MeshInstance3D.new(); g.mesh = _cache.m[n]; g.material_override = mat; g.name = n; g.skin = esq.get_meta("pele"); g.skeleton = NodePath(".."); g.custom_aabb = AABB(Vector3(-34, -14, -40), Vector3(68, 74, 80)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; esq.add_child(g); mats.append(mat); return g
func montar() -> void:
	preparar(); rg.seed = 13; var d: Dictionary = _cache.d; TRO = _v(d.tro); OMB = _v(d.ombro); PON = _v(d.ponta); cseg = PackedFloat32Array(d.cseg); lbra = PackedFloat32Array(d.braco); tam = PackedFloat32Array(d.ptam)
	for s: Array in d.pseg: seg.append(float(s[1]))
	for o: Array in d.ossos:
		var i := esq.add_bone(o[0]); ix[o[0]] = i; var p := _v(o[2])
		if o[1] >= 0: esq.set_bone_parent(i, int(o[1])); p -= _v(d.ossos[int(o[1])][2])
		esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, p))
	esq.reset_bone_poses(); add_child(esq); esq.set_meta("pele", esq.create_skin_from_rest_transforms())
	for i in 7: mes.append(ix["mes%d" % i]); off.append(esq.get_bone_rest(ix["mes%d" % i]).origin)
	for i in 5: cau.append(ix["cauda%d" % i])
	cau.append(ix.ferrao); cbase = esq.get_bone_rest(ix.cauda0).origin
	for l: String in ["D", "E"]: for n: String in ["bra0", "bra1", "bra2", "mao", "dedo", "quel", "qded", "pente"]: bra.append(ix[n + l])
	for i in 4: for l: String in ["D", "E"]: qua.append(esq.get_bone_rest(ix["quad%d%s" % [i, l]]).origin); for s: Array in d.pseg: lo.append(ix["%s%d%s" % [s[0], i, l]])
	for i in d.chifres.size(): var b: int = ix["chifre%02d" % i]; chi.append(b); chi_pai.append(esq.get_bone_parent(b))
	cinza = (d.cinza as Array).duplicate(); cinza.sort_custom(func(x: Array, y: Array) -> bool: return float(x[4]) < float(y[4]))
	m_casca = ChefeModelo.material("chefe_breu_casca", {"rel": _cache.rel, "velho": _cache.velho, "reflexo": _cache.reflexo}); m_olho = ChefeModelo.material("chefe_breu_olho"); m_coroa = ChefeModelo.material("chefe_breu_coroa", {"pelicula": _cache.pelicula, "velho": _cache.velho, "reflexo": _cache.reflexo}); m_pelo = ChefeModelo.material("chefe_breu_pelo")
	_peca("casca", m_casca); _peca("olho", m_olho, false); _peca("coroa", m_coroa); var pl := _peca("pelo", m_pelo, false); var al: float = [26.0, 48.0, 75.0][clampi(int(ChefeModelo.opcao("qualidade", 1)), 0, 2)]; pl.visibility_range_end = al + 6.0; pl.set_instance_shader_parameter("longe", Vector2(al * 0.7, al))
	m_nevoa = ChefeModelo.material("chefe_breu_po", {"velho": _cache.velho}); m_po = ChefeModelo.material("chefe_breu_po", {"velho": _cache.velho}); m_po.render_priority = 1; m_suga = ChefeModelo.material("chefe_breu_suga"); m_anel = ChefeModelo.material("chefe_breu_anel", {"velho": _cache.velho})
	_monte(nevoa, m_nevoa, 110, true); _monte(po, m_po, 1100, true); _monte(suga, m_suga, 190, false); suga.visible = false
	for i in 190: suga.multimesh.set_instance_transform(i, Transform3D.IDENTITY); suga.multimesh.set_instance_custom_data(i, Color(rg.randf(), rg.randf(), rg.randf(), rg.randf()))
	anel.mesh = _fita(120, 6); anel.material_override = m_anel; anel.visible = false; anel.top_level = true; anel.custom_aabb = AABB(Vector3(-70, -4, -70), Vector3(140, 20, 140)); anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(anel)
	luz.light_color = Color(0.10, 0.72, 0.95); luz.omni_range = 34.0; luz.omni_attenuation = 1.3; luz.light_specular = 0.15; luz.light_volumetric_fog_energy = 0.7; esq.add_child(luz); luz_v.light_color = Color(0.25, 1.0, 0.70); luz_v.omni_range = 16.0; luz_v.light_specular = 0.5; luz_v.visible = false; esq.add_child(luz_v)
	for x: PackedFloat32Array in [pose, de, alvo]: x.resize(NP)
	pose.resize(NP); de.resize(NP); alvo.resize(NP); pk.resize(8); war.resize(8); th.resize(6); tv.resize(6); yh.resize(6); yv.resize(6)
	for i in 8: pes.append(Vector3.ZERO); pde.append(Vector3.ZERO); tar.append(Vector3.ZERO); sup.append(Vector3.ZERO); pk[i] = 1.0
	for i in 6: P.append(Vector3.ZERO); Q.append(Vector3.ZERO); th[i] = deg_to_rad(C_REI[i])
func _monte(g: MultiMeshInstance3D, m: ShaderMaterial, n: int, cor: bool) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = cor; mm.mesh = QuadMesh.new(); mm.instance_count = n; g.multimesh = mm; g.material_override = m; g.top_level = true; g.custom_aabb = AABB(Vector3(-2000, -2000, -2000), Vector3(4000, 4000, 4000)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g)
	if cor: for i in n: mm.set_instance_transform(i, Transform3D.IDENTITY); mm.set_instance_custom_data(i, Color(-100, 1, 0, 0)); mm.set_instance_color(i, Color(0, 0, 0))
static func _fita(n: int, m: int) -> ArrayMesh:
	var v := PackedVector3Array(); var u := PackedVector2Array(); var ii := PackedInt32Array()
	for i in n + 1: for l in m + 1: v.append(Vector3(i, l, 0)); u.append(Vector2(float(i) / n, float(l) / m))
	for i in n: for l in m: var q := i * (m + 1) + l; ii.append_array([q, q + 1, q + m + 1, q + 1, q + m + 2, q + m + 1])
	var a := []; a.resize(Mesh.ARRAY_MAX); a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TEX_UV] = u; a[Mesh.ARRAY_INDEX] = ii; var r := ArrayMesh.new(); r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); return r
## tipo: 0 breu, 1 cinza, 2 faísca, 3 veneno, 4 poeira, 5 fagulha de ouro
func _solta(tipo: int, p: Vector3, v: Vector3, vida: float, tm: float) -> void:
	var g := nevoa if tipo == 0 or tipo == 4 else po; var j := 0 if g == nevoa else 1; var i: int = fi[j]; fi[j] = (i + 1) % g.multimesh.instance_count
	g.multimesh.set_instance_transform(i, Transform3D(Basis(v, Vector3.UP, Vector3.BACK), p)); g.multimesh.set_instance_custom_data(i, Color(t, vida, tm, rg.randf())); g.multimesh.set_instance_color(i, Color(tipo / 8.0, 0, 0))
func evento(n: String) -> void:
	if n == "dano": pisca = 1.0; tranco = 1.0
	elif n == "morte": pisca = 1.0
## Pontos úteis para a regra e os efeitos, no mundo
func ferrao() -> Vector3: return global_transform * tip
func boca() -> Vector3: return global_transform * bocal
# ---------- poses
func _c(p: Array, dy := 0.0, db := 0.0) -> void:
	for i in 6: alvo[TC + i] = deg_to_rad(p[i])
	alvo[TY] = dy; alvo[TB] = db
func _m(l: int, a: Array, b: Array = [], f := 0.0) -> void:
	var o := BD + l * 8
	for i in 8: alvo[o + i] = a[i] if f <= 0.0 else lerpf(a[i], b[i], f)
func _ms(a: Array, b: Array = [], f := 0.0) -> void: _m(0, a, b, f); _m(1, a, b, f)
func _p(d: Dictionary) -> void:
	for k: int in d: alvo[k] = d[k]
static func _pulso(k: float, a: float, b: float, c: float, d: float) -> float: return smoothstep(a, b, k) * (1.0 - smoothstep(c, d, k))
func _alvos(a: String, k: float, c: Dictionary) -> void:
	alvo.fill(0.0); var r := sin(t * 1.25); _p({ALT: 0.16 * r, ARQ: -0.06 - 0.02 * r, QUE: 0.15 + 0.2 * smoothstep(0.3, 0.9, sin(t * 0.6)), OLH: 0.15, VIV: 1.0}); _c(C_REI); _ms(M_GUARDA)
	for l in 2: alvo[BD + l * 8 + 1] += 0.18 * sin(t * 1.25 + l * 1.3 - 0.5); alvo[BD + l * 8 + 6] += 0.14 * sin(t * 0.8 + l * 2.2)
	match a:
		"anda":
			var v := clampf(vel.length() / 11.0, 0.0, 1.0); _p({ALT: 0.10 * r - 0.35 * v + 0.16 * sin(passada * 2.0) * v, ROL: 0.030 * sin(passada) * v, GUI: 0.035 * sin(passada + 0.6) * v, LAT: 0.05 * sin(passada - 0.8) * v, PIT: -0.03 * v})
			for l in 2: alvo[BD + l * 8 + 2] += 0.5 * sin(passada + l * PI) * v
		"garra":
			var s := 0 if float(c.get("garra", 1.0)) > 0.0 else 1; var g := 1.0 if s == 0 else -1.0; var arma := _pulso(k, 0.0, 0.30, 0.42, 0.46); var vai := smoothstep(0.42, 0.53, k); var volta := smoothstep(0.62, 0.95, k); var bat := vai * (1.0 - volta)
			_p({GUI: g * (-0.42 * arma + 0.52 * bat), ROL: g * (0.10 * arma - 0.09 * bat), ALT: -0.9 * arma - 1.1 * bat, REC: 1.6 * arma - 4.2 * bat, PIT: 0.10 * arma - 0.07 * bat, TRE: 0.35 * smoothstep(0.25, 0.40, k) * arma, OLH: maxf(arma, bat), QUE: 0.6 * bat, LAT: -g * 0.10 * arma, RIG: 0.3}); _c(C_MIRA, -g * 0.35 * arma + g * 0.25 * bat)
			var ar := [13.6, 10.2, -7.6, 1.02, 0.30, 0.75, 1.15, 0.7]; var me := [8.6, 4.6, -17.6, 0.15, -0.06, 0.20, 1.05, 0.0]; var fm := [1.6, 4.2, -17.8, -1.18, -0.04, 0.05, 0.0, 0.0]; var o := BD + s * 8
			for i in 8:
				var x := lerpf(M_GUARDA[i], ar[i], smoothstep(0.0, 0.34, k)); var q := smoothstep(0.41, 0.48, k); x = lerpf(x, me[i], q); x = lerpf(x, fm[i], smoothstep(0.465, 0.55, k)); alvo[o + i] = lerpf(x, M_GUARDA[i], volta)
			_m(1 - s, M_GUARDA, M_CHAO, bat * 0.6 + arma * 0.3)
		"ferrao":
			var arma := _pulso(k, 0.0, 0.34, 0.485, 0.52); var bate := _pulso(k, 0.495, 0.56, 0.64, 0.88); var tensa := _pulso(k, 0.22, 0.46, 0.49, 0.51); var lp := global_transform.affine_inverse() * ponta; var gy := clampf(atan2(-lp.x, -lp.z), -0.7, 0.7); var falta := clampf(Vector2(lp.x, lp.z).length() - 14.0, 0.0, 9.0)
			_p({REC: 2.2 * arma - (1.0 + falta * 0.95) * bate, ALT: -0.9 * arma + 0.9 * bate, PIT: 0.13 * arma - 0.30 * bate, ARQ: 0.10 * arma - 0.22 * bate, GUI: gy * maxf(arma, bate) * 0.85, TRE: 0.6 * tensa + 0.4 * _pulso(k, 0.55, 0.57, 0.60, 0.66), OLH: maxf(arma, bate), QUE: 0.5, RIG: maxf(tensa, bate), VIV: 1.0 - maxf(arma, bate)})
			_ms(M_GUARDA, M_ABERTA, arma); if bate > 0.0: _ms(M_GUARDA, M_CHAO, bate)
			for i in 6: alvo[TC + i] = deg_to_rad(lerpf(lerpf(C_REI[i], C_MIRA[i] - 6.0 * arma, arma), C_GOLPE[i], bate))
		"preso":
			var pu := pow(maxf(0.0, sin(k * PI * 9.0)), 2.0) * (1.0 - smoothstep(0.86, 0.94, k)); var sai := smoothstep(0.88, 0.96, k); _p({REC: lerpf(-6.0 + 4.6 * pu, 1.5, sai), ALT: -0.6 - 0.9 * pu, PIT: -0.24 + 0.26 * pu, ARQ: -0.18, ROL: 0.09 * sin(t * 7.0) * pu, GUI: 0.12 * sin(t * 2.6), TRE: 0.9 * pu, OLH: 0.4, QUE: 1.0, RIG: 1.0, VIV: 0.0}); _c(C_GOLPE)
			_ms(M_CHAO, M_ABERTA, 0.25 + 0.4 * pu); for l in 2: alvo[BD + l * 8 + 6] = 0.5 + 0.5 * sin(t * 9.0 + l * 2.0)
		"varre":
			var arma := _pulso(k, 0.0, 0.24, 0.33, 0.40); var roda := _pulso(k, 0.33, 0.42, 0.72, 0.84); var ld := _lado(c); _p({ALT: -1.7 * arma - 1.5 * roda, GUI: -0.45 * ld * arma, ROL: -0.10 * ld * roda + 0.05 * ld * arma, PIT: 0.07 * roda, TRE: 0.4 * arma, OLH: 0.8 * maxf(arma, roda), RIG: 0.55 * roda, VIV: 1.0 - roda, LAT: 0.18 * ld * roda})
			var b := maxf(smoothstep(0.10, 0.33, k) * (1.0 - smoothstep(0.74, 0.95, k)), 0.0)
			for i in 6: alvo[TC + i] = deg_to_rad(lerpf(C_REI[i], C_BAIXA[i], b))
			alvo[TY] = ld * (0.75 * arma - 0.80 * roda); alvo[TB] = ld * (0.25 * arma - 0.25 * roda); _ms(M_GUARDA, M_ABERTA, 0.7 * roda)
		"corre": _p({ALT: -1.0 + 0.30 * sin(passada * 2.0), PIT: -0.09, ROL: 0.045 * sin(passada), LAT: 0.06 * sin(passada - 0.8), OLH: 1.0, QUE: 0.8, RIG: 0.25, TRE: 0.15}); _c(C_ENROLA); _ms(M_FRENTE); for l in 2: alvo[BD + l * 8 + 2] += 0.7 * sin(passada + l * PI); alvo[BD + l * 8 + 6] = 0.85 + 0.25 * sin(t * 6.0 + l)
		"cospe":
			var e := smoothstep(0.0, 0.28, k) * (1.0 - smoothstep(0.90, 1.0, k)); var gol := 0.0
			for q: float in [0.36, 0.50, 0.64, 0.78]: gol = maxf(gol, smoothstep(q - 0.03, q, k) * exp(-maxf(k - q, 0.0) * 26.0))
			_p({ALT: -1.5 * e - 0.6 * gol, PIT: 0.16 * e, ARQ: 0.12 * e, TRE: 0.35 * _pulso(k, 0.16, 0.30, 0.34, 0.36) + 0.5 * gol, OLH: 0.7 * e, QUE: 0.4, RIG: 0.4 * e, VIV: 1.0 - 0.8 * e}); _ms(M_GUARDA, M_ABERTA, 0.65 * e)
			for i in 6: alvo[TC + i] = deg_to_rad(lerpf(C_REI[i], C_ALTA[i] + (6.0 if i > 3 else -5.0) * gol, e))
		"laser": # a cauda se ergue inteira e fica dura; cada tiro dá um coice
			var e := smoothstep(0.0, 0.10, k) * (1.0 - smoothstep(0.95, 1.0, k)); var fx: Variant = c.get("feixe"); var coice := 0.0; if fx != null: coice = float(fx.forca) if fx.tipo == "laser" else 0.0
			_p({ALT: -1.3 * e - 0.7 * coice, PIT: 0.10 * e + 0.05 * coice, REC: 1.3 * coice, ARQ: 0.10 * e, TRE: 0.25 * e + 0.8 * coice, OLH: e, QUE: 0.6, RIG: 0.7 * e, VIV: 1.0 - 0.9 * e}); _ms(M_GUARDA, M_CHAO, 0.55 * e)
			for i in 6: alvo[TC + i] = deg_to_rad(lerpf(C_REI[i], C_ALTA[i] + (9.0 if i > 3 else -4.0) * coice, e))
		"apaga":
			var e := smoothstep(0.0, 0.30, k) * (1.0 - smoothstep(0.575, 0.63, k)); var b := _pulso(k, 0.58, 0.62, 0.74, 0.96); var sg := smoothstep(0.15, 0.57, k) * e; _p({ALT: 1.7 * e - 2.2 * b, PIT: 0.34 * e - 0.10 * b, REC: 0.9 * e, ARQ: 0.12 * e, ERG: e, TRE: 0.8 * sg, OLH: maxf(e, b), QUE: 0.8 * e, RIG: 0.5 * maxf(e, b), VIV: 1.0 - 0.8 * e})
			_ms(M_GUARDA, M_ALTA, e); if b > 0.0: _ms(M_GUARDA, M_CHAO, b)
			for i in 6: alvo[TC + i] = deg_to_rad(lerpf(C_REI[i], C_ALTA[i], e)); 
			for l in 2: alvo[BD + l * 8 + 3] += 0.14 * sin(t * 3.0 + l * PI) * e
		"some": var e := smoothstep(0.0, 0.5, k); _p({ALT: -1.8 * e, PIT: -0.05 * e, OLH: 0.5 + 0.5 * e, VIV: 1.0 - 0.6 * e, ARQ: 0.08 * e}); _ms(M_GUARDA, M_ABRACO, 0.6 * e); for i in 6: alvo[TC + i] = deg_to_rad(lerpf(C_REI[i], C_ENROLA[i], 0.6 * e))
		"cai":
			var no_ar := 1.0 - smoothstep(0.80, 0.87, k); var ba := _pulso(k, 0.855, 0.885, 0.91, 1.0); _p({ALT: -2.6 * ba, PIT: lerpf(0.30, -0.16, smoothstep(0.0, 0.80, k)) * no_ar - 0.05 * ba, OLH: 1.0, TRE: 0.7 * ba, QUE: 0.8, RIG: 0.3}); _ms(M_GUARDA, M_ALTA, 0.8 * no_ar); if ba > 0.0: _ms(M_GUARDA, M_CHAO, ba)
			for i in 6: alvo[TC + i] = deg_to_rad(lerpf(C_REI[i] - 8.0 * ba, C_ENROLA[i], no_ar))
		"surge": _surge(k)
		"devora":
			var e := smoothstep(0.0, 0.12, k if k > 0.0 else 1.0); var g := 0.5 + 0.5 * sin(t * 5.2); _p({ALT: (-2.3 + 0.35 * g) * e, REC: -1.2 * e, PIT: (-0.17 - 0.03 * g) * e, ARQ: -0.16 * e, QUE: 1.0, OLH: 0.3, VIV: 1.2, TRE: 0.12}); _ms(M_GUARDA, M_ABRACO, e); for i in 6: alvo[TC + i] = deg_to_rad(lerpf(C_REI[i], C_ENROLA[i], 0.35 * e))
		"atordoado":
			var x := maxf(0.0, sin(t * 3.1)) * maxf(0.0, sin(t * 0.9 + 1.0)); _p({ALT: -2.75 + 0.12 * sin(t * 2.0) + 0.5 * x, ROL: 0.10 + 0.03 * sin(t * 1.3), PIT: -0.05 + 0.03 * x, ARQ: 0.10, TRE: 0.25 * x, QUE: 0.3, OLH: -0.6, VIV: 0.35, GUI: 0.05 * sin(t * 0.8)}); _c(C_CHAO, 1.15, 0.30); _ms(M_CHAO); alvo[BD] += 1.6; alvo[BD + 1] = 1.5 + 2.75; alvo[BD + 9] = 1.3 + 2.75; alvo[BD + 3] = 0.55; alvo[BD + 11] = -0.25; alvo[BD + 6] = 0.55 + 0.25 * x; alvo[BD + 14] = 0.35 + 0.4 * maxf(0.0, sin(t * 4.0))
		"preso_luz":
			var tr := sin(t * 11.0) * 0.5 + sin(t * 17.3) * 0.5; _p({ALT: -1.2 + 0.25 * tr, REC: 2.6 + 0.5 * sin(t * 2.2), PIT: 0.17 + 0.03 * tr, GUI: 0.22 * sin(t * 1.9), ROL: 0.07 * sin(t * 2.7), ARQ: 0.12, TRE: 0.7, QUE: 1.0, OLH: -0.5, VIV: 2.2}); _ms(M_ROSTO); alvo[BD + 8] -= 1.1; alvo[BD + 9] -= 1.4; alvo[BD + 1] += 0.6; _c(C_ENROLA, 0.35 * sin(t * 3.1)); for l in 2: alvo[BD + l * 8 + 6] = 0.2 + 0.3 * maxf(0.0, sin(t * 7.0 + l * 2.4))
		"morre": _morre(k)
func _surge(k: float) -> void:
	# desce de cabeça para baixo pelo escuro, larga, vira no ar, cai de pé, e só então se abre
	var pend := 1.0 - smoothstep(0.50, 0.63, k); var ba := _pulso(k, 0.635, 0.665, 0.69, 0.78); var ab := _pulso(k, 0.76, 0.86, 0.93, 1.0); _p({PIT: -1.42 * pend + 0.20 * ab - 0.08 * ba, ALT: -2.9 * ba + 0.8 * ab, ERG: 0.55 * ab, TRE: 0.8 * ba + 0.5 * _pulso(k, 0.82, 0.86, 0.92, 0.97), OLH: 0.3 + 0.7 * ab + 0.3 * pend, QUE: 0.3 + 0.7 * ab, RIG: 0.35 * ab, GUI: 0.10 * sin(t * 1.1) * pend, VIV: 1.0})
	_ms(M_GUARDA, M_ABRACO, pend * 0.8); if ba > 0.0: _ms(M_GUARDA, M_CHAO, ba)
	if ab > 0.0: _ms(M_GUARDA, M_ABERTA, ab)
	for i in 6: alvo[TC + i] = deg_to_rad(lerpf(lerpf(lerpf(C_REI[i], C_BAIXA[i] + 10.0, pend), C_ENROLA[i], ba), C_MIRA[i], ab))
func _morre(k: float) -> void:
	var dor := _pulso(k, 0.0, 0.05, 0.16, 0.30); var luta := _pulso(k, 0.22, 0.34, 0.44, 0.56); var cai_ := smoothstep(0.50, 0.64, k); _p({ALT: 1.2 * dor - 1.2 * luta - 2.75 * cai_, PIT: 0.30 * dor + 0.10 * luta - 0.06 * cai_, GUI: 0.30 * dor * sin(t * 3.0) - 0.35 * luta, ROL: 0.10 * dor * sin(t * 4.1) + 0.06 * cai_, ERG: 0.7 * dor, ARQ: 0.2 * cai_, TRE: (0.9 * dor + 0.6 * luta) * (1.0 - cai_), OLH: 1.0 - 1.6 * cai_, QUE: (1.0 - cai_), VIV: 1.0 - cai_, REC: -1.5 * luta})
	_ms(M_GUARDA, M_ALTA, dor); if luta > 0.0: _m(0, M_GUARDA, [7.4, 9.6, -15.8, -0.22, 0.55, 0.3, 1.1, 0.4], luta); _m(1, M_GUARDA, M_CHAO, luta)
	if cai_ > 0.0: _ms(M_GUARDA, M_CHAO, cai_); for l in 2: alvo[BD + l * 8 + 1] = lerpf(alvo[BD + l * 8 + 1], 4.1, cai_); alvo[BD + l * 8 + 6] = lerpf(0.9, 0.25, cai_)
	for i in 6: alvo[TC + i] = deg_to_rad(lerpf(lerpf(C_REI[i], C_ALTA[i], dor), C_CHAO[i], smoothstep(0.24, 0.42, k)))
	alvo[TY] = 0.5 * dor * sin(t * 5.0)
func _lado(c: Dictionary) -> float: return -1.0 if float(c.get("garra", 1.0)) < 0.0 else 1.0
# ---------- quadro
func mostrar(c: Dictionary, dt: float) -> void:
	t = c.get("t", t + dt); dt = clampf(dt, 0.0001, 0.1); var a: String = c.acao; var k: float = clampf(c.k, 0.0, 1.0); chao = Mapa.altura(global_position.x, global_position.z)
	if a != acao:
		if acao == "morre": _refaz()
		de = pose.duplicate(); mist = 1.0 if pri else 0.0; acao = a; t_acao = 0.0; k_ant = 0.0
	t_acao += dt; mist = minf(1.0, mist + dt / float(MIST.get(a, 0.4)))
	if pri: pos_ant = global_position; foco = c.get("foco", c.get("alvo", global_position))
	var v0 := vel; var bruto := (global_position - pos_ant) / dt; if bruto.length() > 110.0: bruto = Vector3.ZERO
	vel = vel.lerp(bruto, 1.0 - exp(-dt * 10.0)); acel = acel.lerp((vel - v0) / dt, 1.0 - exp(-dt * 12.0)); pos_ant = global_position; pisca = maxf(0.0, pisca - dt * 5.5); tranco = maxf(0.0, tranco - dt * 4.0); passada += clampf(vel.length() * 0.42, 0.0, 15.0) * dt
	if a in ["ferrao", "preso"]: ponta = c.get("ponta", global_position - global_basis.z * 18.0)
	_alvos(a, k, c); var m := mist * mist * (3.0 - 2.0 * mist)
	for i in NP: pose[i] = lerpf(de[i], alvo[i], m)
	_corpo(c, dt, a, k); _luzes(c, dt, a, k); _solturas(c, dt, a, k); k_ant = k; pri = false
func _corpo(c: Dictionary, dt: float, a: String, k: float) -> void:
	var p := pose; var tr := p[TRE] * 0.055 + tranco * 0.07; var trv := Vector3(sin(t * 47.0), sin(t * 53.0), sin(t * 41.0)) * tr; var viva := 1.0 - smoothstep(0.0, 0.5, float(a in ["morre", "atordoado"])); var solto := 0.0
	# o olhar puxa a frente do corpo, devagar e pesado
	var d := global_basis.orthonormalized().inverse() * ((c.get("alvo", global_position - global_basis.z * 20.0) as Vector3) - global_transform * TRO); mira = mira.lerp(Vector2(clampf(atan2(-d.x, -d.z), -0.38, 0.38), clampf(atan2(d.y, Vector2(d.x, d.z).length()), -0.12, 0.22)) * viva, 1.0 if pri else 1.0 - exp(-dt * 3.2))
	giro = giro_varre(k) * _lado(c) if a == "varre" else 0.0
	# mola do peso: pousos e trancos descem e voltam
	var h := dt / 2.0
	for i in 2: v_alt += (-clampf(acel.y, -60.0, 60.0) * 0.55 - tranco * 22.0 - m_alt * 90.0 - v_alt * 10.0) * h; m_alt = clampf(m_alt + v_alt * h, -1.8, 1.2)
	desce = 0.0
	if a == "surge": var alto := minf(ALTO_SURGE, maxf(10.0, Mapa.teto(global_position.x, global_position.z) - chao - 9.0)); desce = maxf(0.0, alto * (1.0 - 0.62 * smoothstep(0.0, 0.52, k) - 0.38 * pow(smoothstep(0.40, 0.645, k) if k < 0.645 else 1.0, 2.0)) - maxf(0.0, global_position.y - chao)); if k >= 0.645: desce = 0.0
	if a in ["surge"]: solto = 1.0 - smoothstep(0.62, 0.65, k)
	if a == "cai": solto = 1.0 - smoothstep(0.84, 0.87, k)
	var ol := (1.0 - solto) * (0.35 if a in ["varre", "ferrao", "preso", "garra"] else 1.0); var media := 0.0
	if solto < 0.5: var inv0 := global_transform.affine_inverse(); for i in 8: media += (inv0 * pes[i]).y * (1.0 - war[i]) / 8.0
	var qt := Quaternion(Vector3.UP, giro + p[GUI] + mira.x * ol * 0.55) * Quaternion(Vector3.RIGHT, p[PIT] + mira.y * ol * 0.35 + trv.y * 0.25) * Quaternion(Vector3.BACK, p[ROL] + trv.x * 0.4)
	var org := Vector3(p[LAD] + trv.x * 1.6, TRO.y + p[ALT] + m_alt + clampf(media, -2.5, 2.5) * 0.7 + trv.y + desce, 0.0) + Quaternion(Vector3.UP, giro) * Vector3(0, 0, TRO.z + p[REC] + trv.z); var pt := Transform3D(Basis(qt), org); esq.set_bone_pose_position(1, org); esq.set_bone_pose_rotation(1, qt)
	# mesossoma: sete placas que respiram e dobram
	respira += dt * (1.25 + 1.6 * clampf(p[OLH], 0.0, 1.0)); var g := pt; var qg := qt; var li := global_basis.orthonormalized().inverse() * acel
	for i in 7:
		var q := Quaternion(Vector3.RIGHT, p[ARQ] / 7.0 + 0.007 * sin(respira - i * 0.5) + clampf(m_alt, -1.0, 1.0) * 0.012 * i) * Quaternion(Vector3.UP, (p[LAT] - mira.x * ol * 0.35 + clampf(li.x * 0.004, -0.12, 0.12)) / 7.0 + 0.004 * sin(t * 0.9 - i * 0.6)); var o := off[i]; o.z += 0.035 * sin(respira - i * 0.45) * (1.0 if i > 0 else 0.0); esq.set_bone_pose_position(mes[i], o); esq.set_bone_pose_rotation(mes[i], q); g = g * Transform3D(Basis(q), o); qg = qg * q
	_cauda(dt, a, k, Transform3D(Basis(qg), g * cbase), qg); _bracos(pt, qt, a, k); _patas(pt, qt, dt, a, k)
	# quelíceras e pentes
	bocal = pt * (Vector3(0, 4.7, -11.6) - TRO)
	for l in 2:
		var s := 1.0 if l == 0 else -1.0; var f := sin(t * (4.0 + 5.0 * p[QUE]) + l * PI); var qv := clampf(p[QUE], 0.0, 1.0); esq.set_bone_pose_rotation(bra[l * 8 + 5], Quaternion(Vector3.RIGHT, -0.10 + 0.14 * f * qv) * Quaternion(Vector3.UP, s * (0.10 - 0.16 * f * qv))); esq.set_bone_pose_rotation(bra[l * 8 + 6], Quaternion(Vector3.UP, -s * (0.10 + 0.45 * qv * (0.5 + 0.5 * sin(t * (4.0 + 5.0 * qv) + l * PI + 1.2))))); esq.set_bone_pose_rotation(bra[l * 8 + 7], Quaternion(Vector3.UP, s * (0.10 * sin(t * 1.7 + l * 2.0))) * Quaternion(Vector3.BACK, s * (-0.08 + 0.08 * sin(t * 2.1 + l))))
	luz.position = pt * Vector3(0, 3.6, -2.5)
## y local para -Y = direção do osso, -Z = dorso
static func aponta(d: Vector3, frente: Vector3) -> Quaternion:
	var y := -d.normalized(); var z := -(frente - y * frente.dot(y)); z = z.normalized() if z.length_squared() > 1e-5 else (Vector3.RIGHT.cross(y)).normalized(); return Basis(y.cross(z), y, z).orthonormalized().get_rotation_quaternion()
func _cauda(dt: float, a: String, k: float, b: Transform3D, qb: Quaternion) -> void:
	var p := pose; var n := ceili(dt / 0.017); var h := dt / n; var viv := p[VIV]; var rig := clampf(p[RIG], 0.0, 1.0); var li := b.basis.inverse() * (global_basis.orthonormalized().inverse() * acel); var alv := PackedFloat32Array(); var aly := PackedFloat32Array(); alv.resize(6); aly.resize(6)
	for i in 6:
		var f := i / 5.0; alv[i] = p[TC + i] + viv * (0.050 * sin(t * 1.05 - i * 0.62) + 0.022 * sin(t * 2.3 - i * 0.9)) * (0.6 + f) + p[TRE] * 0.035 * sin(t * 38.0 - i); aly[i] = p[TB] + p[TY] * (i + 1) / 6.0 * 2.0 + viv * 0.11 * sin(t * 0.72 - i * 0.58) * (0.4 + 1.3 * f)
		if i == 5: alv[5] += viv * 0.16 * maxf(0.0, sin(t * 0.9 + 2.0)) * sin(t * 6.0)
	var imp := Vector2(clampf(li.z * 0.10 - li.y * 0.16, -26.0, 26.0), clampf(-li.x * 0.22, -26.0, 26.0))
	if pri: for i in 6: th[i] = alv[i]; yh[i] = aly[i]
	for j in n:
		for i in 6: # cada peça persegue a sua com menos força que a de trás: o movimento viaja até o ferrão
			var w := lerpf(15.5 - 1.75 * i, 40.0 - 2.0 * i, rig); var z := lerpf(0.62, 0.85, rig) * 2.0 * w; tv[i] += ((alv[i] - th[i]) * w * w - tv[i] * z + imp.x * (0.3 + 0.2 * i) - tranco * 9.0 * (i - 2)) * h; th[i] += tv[i] * h; yv[i] += ((aly[i] - yh[i]) * w * w * 0.8 - yv[i] * z + imp.y * (0.3 + 0.2 * i)) * h; yh[i] += yv[i] * h
	# cadeia direta
	var bx := b.basis.x; var by := b.basis.y; var bz := b.basis.z; var o := b.origin; var dt5 := Vector3.ZERO; var lados: Array[Vector3] = []
	for i in 6:
		P[i] = o; var hz := bz * cos(yh[i]) + bx * sin(yh[i]); var d := hz * cos(th[i]) + by * sin(th[i]); lados.append(bx * cos(yh[i]) - bz * sin(yh[i]))
		if i < 5: o += d * cseg[i]
		else: dt5 = d
	# o arco exato até c.ponta
	var w_ := 0.0
	if a == "ferrao": w_ = smoothstep(0.49, 0.565, k) * (1.0 - smoothstep(0.66, 0.84, k))
	elif a == "preso": w_ = 1.0 - smoothstep(0.90, 0.955, k)
	crava = w_ if w_ > crava or a in ["ferrao", "preso"] else maxf(0.0, crava - dt * 5.0); est = 1.0
	if crava > 0.001: dt5 = _arco(dt5, by, bz, crava)
	elif a in ["varre", "atordoado", "morre"]: # rente ao chão, sem afundar
		var mu := false; var piso := global_transform.affine_inverse(); var gz := global_transform
		for i in range(1, 6):
			var wp := gz * P[i]; var y := (piso * Vector3(wp.x, Mapa.altura(wp.x, wp.z), wp.z)).y + 1.75
			if P[i].y < y: P[i].y = y; mu = true
		if mu: for i in range(1, 6): P[i] = P[i - 1] + (P[i] - P[i - 1]).normalized() * cseg[i - 1]
		if P[5].y < 3.2: dt5 = (dt5 + Vector3.UP * (3.2 - P[5].y) * 0.35).normalized()
	var qa := qb
	for i in 6:
		var d := ((P[i + 1] - P[i]) if i < 5 else dt5); var q := aponta(d, d.cross(lados[i])); esq.set_bone_pose_rotation(cau[i], qa.inverse() * q); qa = q
		if i > 0: esq.set_bone_pose_position(cau[i], Vector3(0, -cseg[i - 1] * est, 0))
	tip = P[5] + qa * PON; luz_v.position = P[5] + qa * (PON * 0.45)
## Curva de Bézier que sai da base para cima e chega na vertical em `ponta`, com o comprimento da cauda; devolve a direção do ferrão
func _arco(dt5: Vector3, by: Vector3, bz: Vector3, w: float) -> Vector3:
	var alv := global_transform.affine_inverse() * ponta; var ida := alv - P[0]; ida.y = 0.0; ida = ida.normalized() if ida.length() > 0.1 else -bz; var dd := (Vector3.DOWN * 0.90 + ida * 0.42).normalized(); var ldo := Vector3.UP.cross(-ida); var qf := aponta(dd, dd.cross(ldo)); var fim := alv - qf * PON; fim += Vector3.UP * 0.25; var ini := P[0]; var tot := 0.0
	for x: float in cseg: tot += x
	var cor := ini.distance_to(fim); est = lerpf(1.0, clampf(cor * 1.20 / tot, 1.0, 1.45), w); var L := tot * est; var s0 := (by * 0.93 + bz * 0.36).normalized(); var h0 := 0.5; var h1 := 34.0; var ts := PackedFloat32Array(); ts.resize(13)
	for j in 7:
		var hm := (h0 + h1) * 0.5; var ant := ini; var cp := 0.0
		for i in range(1, 13): var u := i / 12.0; var q := ini.bezier_interpolate(ini + s0 * hm, fim - dd * hm, fim, u); cp += q.distance_to(ant); ts[i] = cp; ant = q
		if cp > L: h1 = hm
		else: h0 = hm
	var hh := (h0 + h1) * 0.5; var fim2 := P[5].lerp(fim, w); var ac := 0.0; Q[0] = ini
	for i in range(1, 5):
		ac += cseg[i - 1] * est; var j := 1
		while j < 12 and ts[j] < ac: j += 1
		var u := (j - 1 + clampf((ac - ts[j - 1]) / maxf(ts[j] - ts[j - 1], 0.001), 0.0, 1.0)) / 12.0; Q[i] = P[i].lerp(ini.bezier_interpolate(ini + s0 * hh, fim - dd * hh, fim, u), w)
	Q[5] = fim2
	for j in 4: # acerta os comprimentos sem soltar as pontas
		for i in range(4, 0, -1): Q[i] = Q[i + 1] + (Q[i] - Q[i + 1]).normalized() * cseg[i] * est
		for i in range(1, 5): Q[i] = Q[i - 1] + (Q[i] - Q[i - 1]).normalized() * cseg[i - 1] * est
	for i in 6: P[i] = Q[i]
	return dt5.slerp(dd, w).normalized() if dt5.dot(dd) > -0.98 else dd
func _bracos(pt: Transform3D, qt: Quaternion, a: String, k: float) -> void:
	for l in 2:
		var o := BD + l * 8; var s := 1.0 if l == 0 else -1.0; var f3 := Vector3(s, 1, 1); var p := pose; var on := 0.06 * sin(t * 1.7 + l * 2.0); var om := (OMB - TRO) * f3; var pu := Vector3(p[o], p[o + 1] + on, p[o + 2]) * f3 - TRO
		var d0 := (Vector3(0.80 * s, 0.10, -0.60) + (pu - om).normalized() * 0.6).normalized(); var e := om + d0 * lbra[0]; var v := pu - e; var la := lbra[1]; var lb := lbra[2]; var dd := clampf(v.length(), absf(la - lb) + 1.2, (la + lb) * 0.995); var u := v.normalized(); var c1 := clampf((la * la + dd * dd - lb * lb) / (2.0 * la * dd), -1.0, 1.0); var pol := Vector3(1.0 * s, 0.55 + p[o + 7], 0.75); pol = (pol - u * pol.dot(u)).normalized(); var co := e + u * la * c1 + pol * la * sqrt(maxf(0.0, 1.0 - c1 * c1)); var pn := e + u * dd
		var yw := p[o + 3]; var pi_ := p[o + 4]; var dm := Vector3(sin(yw) * cos(pi_) * s, sin(pi_), -cos(yw) * cos(pi_)); var cima := Vector3.UP.rotated(dm, -s * p[o + 5]) if absf(dm.y) < 0.98 else Vector3.BACK; var up := Vector3(0.25 * s, 1.0, 0.15); var q0 := aponta(d0, up); var q1 := aponta(co - e, up); var q2 := aponta(pn - co, up); var q3 := aponta(dm, cima); var b := l * 8
		esq.set_bone_pose_rotation(bra[b], q0); esq.set_bone_pose_rotation(bra[b + 1], q0.inverse() * q1); esq.set_bone_pose_rotation(bra[b + 2], q1.inverse() * q2); esq.set_bone_pose_rotation(bra[b + 3], q2.inverse() * q3); esq.set_bone_pose_rotation(bra[b + 4], Quaternion(Vector3.BACK, s * lerpf(-0.17, 0.62, p[o + 6])))
# ---------- patas
func _dentro(p: Vector3) -> bool:
	if p.y < Mapa.altura(p.x, p.z) or p.y > Mapa.teto(p.x, p.z): return true
	for o: Dictionary in Mapa.perto(p):
		if o.oco > 0.0: continue
		for i in o.pts.size() - 1:
			var a: Vector3 = o.pts[i]; var ab: Vector3 = o.pts[i + 1] - a; var f := clampf((p - a).dot(ab) / maxf(ab.length_squared(), 0.001), 0, 1); if p.distance_to(a + ab * f) < lerpf(o.r[i], o.r[i + 1], f): return true
	return false
## Assenta um ponto na superfície: chão, teto, ou o que houver ao longo da normal (parede, fibra)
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
## Onde a pata está quando não pisa: [peso, ponto no espaço do corpo (lado direito)]
func _no_ar(i: int, l: int, a: String, k: float) -> Array:
	var on := Vector3(sin(t * 1.3 + i * 1.9 + l), sin(t * 1.7 + i * 2.3 + l * 2.0), cos(t * 1.1 + i + l)) * 0.5; var f := t * 3.0 + i * PI * 0.5 + l * PI
	match a:
		"surge":
			var w := 1.0 - smoothstep(0.60, 0.65, k); var sol := smoothstep(0.42, 0.58, k); return [w, ([Vector3(6.5, -3.2, -12.0), Vector3(10.5, -3.0, -7.0), Vector3(11.0, -3.0, 1.0), Vector3(8.5, -2.6, 9.0)][i] as Vector3).lerp([Vector3(8.0, -4.6, -10.5), Vector3(13.0, -4.4, -6.0), Vector3(14.0, -4.4, 2.0), Vector3(12.0, -4.6, 11.0)][i], sol) + Vector3(0, maxf(0.0, sin(f)) * 1.4, cos(f) * 1.6) * (1.0 - sol)]
		"cai": var w := 1.0 - smoothstep(0.82, 0.88, k); return [w, ([Vector3(9.0, 1.0, -9.5), Vector3(13.0, 0.5, -5.0), Vector3(14.0, 0.5, 3.0), Vector3(11.0, 0.5, 12.0)][i] as Vector3).lerp([Vector3(8.0, -6.0, -10.0), Vector3(12.5, -6.4, -5.5), Vector3(13.6, -6.4, 2.6), Vector3(11.6, -6.0, 11.8)][i], smoothstep(0.45, 0.82, k)) + on]
		"apaga", "morre":
			if i == 0: return [pose[ERG], Vector3(9.5 + 0.6 * sin(f), 5.2 + 1.2 * sin(f * 1.3), -11.5) + on]
		"atordoado": var ch := maxf(0.0, sin(t * 4.0 + i * 2.1 + l * 1.3)); return [0.55 * ch * ch * ch, Vector3(CASA[i].x * 0.9, -1.2, CASA[i].z + 3.0)]
	return [0.0, Vector3.ZERO]
static func _gr(i: int) -> int: return (i / 2 + i % 2) % 2
func _patas(pt: Transform3D, qt: Quaternion, dt: float, a: String, k: float) -> void:
	var inv := global_transform.affine_inverse(); var cima := global_basis.y.normalized(); var vl := vel - cima * vel.dot(cima); var veloz := vl.length(); var a1 := 0.72; var a2 := 0.34; var a3 := -0.10; var qp := Quaternion(Vector3.RIGHT, a1); var ql := [Quaternion(Vector3.RIGHT, -a1), Quaternion(Vector3.RIGHT, -a2), Quaternion(Vector3.RIGHT, a2 - a3)]
	var cx := seg[2] * cos(a1) + seg[3] + seg[4] * cos(a2) + seg[5] * cos(a3); var cy := seg[2] * sin(a1) - seg[4] * sin(a2) - seg[5] * sin(a3); var cor := sqrt(cx * cx + cy * cy); var gam := atan2(-cy, cx); var sg := sin(gam); var cg := cos(gam); var passo := 3.0; var dura := clampf(0.36 - veloz * 0.0105, 0.12, 0.36); var andando := [false, false]
	for i in 8: if pk[i] < 1.0: andando[_gr(i)] = true
	var q_ := 1.0 if pri else 1.0 - exp(-dt * (22.0 if a == "cai" else 12.0)); var olhos_y := pt.basis.y; var cen := Vector3(0, 0, -2.0); var roda := absf(giro) > 0.001 and absf(giro) < TAU - 0.001; var espalha := 1.0 + 0.10 * clampf(-pose[ALT] / 2.6, 0.0, 1.0)
	for i in 8:
		var par := i / 2; var l := i % 2; var s := 1.0 if l == 0 else -1.0; var f3 := Vector3(s, 1, 1); var tm := tam[par]; var ca: Vector3 = CASA[par] * f3 * Vector3(espalha, 1, 1); var na := _no_ar(par, l, a, k); war[i] = lerpf(war[i], na[0], q_); if na[0] > 0.001: tar[i] = (na[1] as Vector3) * f3 if war[i] < 0.02 or pri else tar[i].lerp((na[1] as Vector3) * f3, q_)
		if roda: # o giro da varrida em passos de sessenta graus: metade das patas pisa enquanto a outra metade cruza
			var x := absf(giro) / (PI / 3.0); var fr := x - floorf(x); var e := smoothstep(0.0, 1.0, clampf(fr * 2.0 - _gr(i), 0.0, 1.0)); var ang := (floorf(x) + e) * (PI / 3.0) * signf(giro); var w := global_transform * (Quaternion(Vector3.UP, ang) * ca); pes[i] = _assenta(w, cima) + cima * sin(e * PI) * 1.5; pk[i] = 1.0
		else:
			var alv := global_transform * ca + vl * 0.15
			if pri or pes[i].distance_to(alv) > 19.0: pes[i] = _assenta(alv, cima); pk[i] = 1.0
			elif war[i] > 0.6: pes[i] = _assenta(global_transform * Vector3(ca.x, 0, ca.z), cima) if (Engine.get_process_frames() + i) % 6 == 0 or a == "cai" else pes[i]; pk[i] = 1.0
			elif pk[i] >= 1.0:
				var falta := pes[i] - alv; falta -= cima * falta.dot(cima); var g := _gr(i)
				var alc := pes[i].distance_to(global_transform * (pt * (qua[i] + (RUMO[par] as Vector3) * f3 * seg[0] * tm))); var longe := alc > (seg[1] + cor) * tm * 0.98 or alc < (cor - seg[1] + 0.35) * tm  # esticou ou dobrou demais: solta e dá o passo
				if longe or (falta.length() > passo and (not andando[1 - g] or falta.length() > passo * 2.3)): pde[i] = pes[i]; pk[i] = 0.0; andando[g] = true; sup[i] = _assenta(global_transform * ca + vl * (0.15 + dura * 0.9), cima)
			if pk[i] < 1.0:
				pk[i] = minf(1.0, pk[i] + dt / dura); var x := pk[i]; pes[i] = pde[i].lerp(sup[i], x * x * (3.0 - 2.0 * x)) + cima * sin(x * PI) * (1.7 + 0.05 * veloz)
				if x >= 1.0 and veloz > 13.0 and rg.randf() < 0.45: _solta(4, pes[i], Vector3(rg.randfn(), 1.5, rg.randfn()) * 1.2 - vl * 0.1, 0.9, 1.1)
		var pe := inv * pes[i]; if war[i] > 0.001: pe = pe.lerp(pt * tar[i], smoothstep(0.0, 1.0, war[i]))
		var hip := pt * qua[i]; var ru: Vector3 = pt.basis * (RUMO[par] * f3); var df := pe - hip; var fl := df - olhos_y * df.dot(olhos_y); if fl.length_squared() > 0.04: ru = (ru * 0.6 + fl.normalized() * 0.4 + olhos_y * 0.08).normalized()
		var h2 := hip + ru * seg[0] * tm; var v := pe - h2; var LA := seg[1] * tm; var LB := cor * tm; var dd := clampf(v.length(), LB - LA + 0.3, (LA + LB) * 0.996); var u := v.normalized(); var c1 := clampf((LA * LA + dd * dd - LB * LB) / (2.0 * LA * dd), -1.0, 1.0); var pol := olhos_y + ru * 0.40; pol = pol - u * pol.dot(u); pol = pol.normalized() if pol.length_squared() > 1e-5 else ru
		var jo := h2 + u * LA * c1 + pol * LA * sqrt(1.0 - c1 * c1); var e := (h2 + u * dd - jo).normalized(); var nd := pol - e * pol.dot(e); nd = nd.normalized() if nd.length_squared() > 1e-5 else ru; var tib := e * cg + nd * sg; var dt_ := nd * cg - e * sg
		var qc := aponta(ru, olhos_y); var qf := aponta(jo - h2, pol + ru * 0.2); var qb := aponta(tib, dt_); var j := i * 6
		esq.set_bone_pose_rotation(lo[j], qt.inverse() * qc); esq.set_bone_pose_rotation(lo[j + 1], qc.inverse() * qf); esq.set_bone_pose_rotation(lo[j + 2], qf.inverse() * (qb * qp)); esq.set_bone_pose_rotation(lo[j + 3], ql[0]); esq.set_bone_pose_rotation(lo[j + 4], ql[1]); esq.set_bone_pose_rotation(lo[j + 5], ql[2])
# ---------- luz e matéria
func _luzes(c: Dictionary, dt: float, a: String, k: float) -> void:
	var p := pose; var lz := clampf(float(c.get("luz", 0.0)), 0.0, 1.0); var fome := 0.0; var gole := -1.0; var onda := -1.0; var al_some := 0.0; var forca := 1.0; morte = -1.0; var ve := 0.12
	foco = foco.lerp(c.get("foco", c.get("alvo", global_position)), 1.0 if pri else 1.0 - exp(-dt * 9.0))
	match a:
		"surge": lz *= smoothstep(0.62, 0.90, k); onda = 1.25 - 1.6 * smoothstep(0.72, 0.96, k); al_some = 0.52 * (1.0 - smoothstep(0.30, 0.66, k))
		"some": al_some = smoothstep(0.10, 0.92, k); lz *= 1.0 - smoothstep(0.0, 0.45, k)
		"cai": al_some = 1.0 - smoothstep(0.10, 0.55, k)
		"apaga": fome = smoothstep(0.12, 0.56, k) * (1.0 - smoothstep(0.62, 0.95, k)); lz *= 1.0 - fome
		"ferrao": ve = 0.15 + 0.85 * _pulso(k, 0.08, 0.42, 0.60, 0.80)
		"preso": ve = 0.45 + 0.25 * sin(t * 9.0)
		"cospe": ve = 0.2 + 1.1 * _pulso(k, 0.05, 0.33, 0.85, 1.0)
		"varre": ve = 0.35
		"laser": ve = 0.3 + 1.2 * float(c.get("veneno", 1.0)) * (1.0 - smoothstep(0.93, 1.0, k))
		"devora": gole = 0.95 - fmod(t * 0.55, 1.0) * 1.1
		"atordoado": lz = maxf(lz, 0.25)
		"preso_luz": lz = 1.0; forca = 1.22 + 0.12 * sin(t * 13.0)
		"morre": lz = maxf(lz, smoothstep(0.0, 0.08, k)) * (1.0 - smoothstep(0.60, 0.75, k)); morte = lerpf(-0.12, 0.80, smoothstep(0.09, 0.54, k)) + 0.75 * smoothstep(0.62, 0.95, k); forca = 1.0 + 0.5 * _pulso(k, 0.0, 0.06, 0.12, 0.4)
	brilho = lerpf(brilho, lz, 1.0 if pri else 1.0 - exp(-dt * (5.5 if lz > brilho else 3.5))); some = al_some if a in ["some", "surge", "cai"] and mist >= 1.0 else lerpf(some, al_some, 1.0 if pri else 1.0 - exp(-dt * 5.0)); veneno = lerpf(veneno, ve, 1.0 - exp(-dt * 12.0)); chaga = lerpf(chaga, clampf((1.0 - float(c.get("vida", 1.0))) * 1.05 - 0.08, 0.0, 0.92), 1.0 if pri else 1.0 - exp(-dt * 3.0)); ouro = lerpf(ouro, 1.0 if a == "devora" else 0.0, 1.0 - exp(-dt * 2.5))
	for m in mats: m.set_shader_parameter("tempo", t); m.set_shader_parameter("luz", brilho); m.set_shader_parameter("foco", foco); m.set_shader_parameter("pisca", pisca); m.set_shader_parameter("some", some); m.set_shader_parameter("morte", morte); m.set_shader_parameter("forca_luz", forca)
	var rv := clampf(p[OLH], -1.0, 1.0); m_casca.set_shader_parameter("racha", chaga); m_casca.set_shader_parameter("veneno", veneno); m_casca.set_shader_parameter("gole", gole); m_casca.set_shader_parameter("fome", fome); m_casca.set_shader_parameter("onda", onda); m_casca.set_shader_parameter("raiva", maxf(rv, 0.0))
	var ab := 1.0 if a != "atordoado" else 0.35 + 0.35 * float(sin(t * 7.0) + sin(t * 11.3) > 0.4); if a == "morre": ab = 1.0 - smoothstep(0.55, 0.72, k)
	m_olho.set_shader_parameter("aceso", ab * (1.0 + maxf(rv, 0.0) * 0.4)); m_olho.set_shader_parameter("raiva", maxf(rv, 0.0)); m_olho.set_shader_parameter("ouro", ouro * 0.85); m_olho.set_shader_parameter("some", 0.0)
	m_coroa.set_shader_parameter("solta", smoothstep(0.36, 0.60, k) if a == "morre" else 0.0); m_coroa.set_shader_parameter("brasa", 1.0 + 0.8 * (smoothstep(0.55, 0.75, k) if a == "morre" else 0.0)); var ac := global_basis.orthonormalized().inverse() * acel; m_pelo.set_shader_parameter("sopro", (-ac * 0.006).limit_length(0.4)); m_pelo.set_shader_parameter("eletrico", 0.5 * fome + pisca * 0.3)
	luz.light_energy = (brilho * brilho * 3.4 * forca * (1.0 - some) + pisca * 1.2) * (1.0 - 0.8 * smoothstep(0.7, 1.0, k) if a == "morre" else 1.0); luz.visible = luz.light_energy > 0.03; luz_v.light_energy = maxf(0.0, veneno - 0.3) * 3.2 * (1.0 - some); luz_v.visible = luz_v.light_energy > 0.05 and a != "morre"
func _passou(k: float, x: float) -> bool: return k >= x and k_ant < x
func _solturas(c: Dictionary, dt: float, a: String, k: float) -> void:
	var gt := global_transform; var cen := gt * Vector3(0, 5.5 + desce, -1.0); m_nevoa.set_shader_parameter("relogio", t); m_po.set_shader_parameter("relogio", t); m_nevoa.set_shader_parameter("chao", chao); m_po.set_shader_parameter("chao", chao); m_po.set_shader_parameter("boca", boca()); suga.visible = false; anel.visible = false
	var ritmo := 0.0; var esp := Vector3(7, 3, 11)
	match a:
		"surge":
			ritmo = 34.0 * (1.0 - smoothstep(0.55, 0.64, k)); if desce > 0.0: esp = Vector3(6, 11, 6)
			if _passou(k, 0.645): _baque(26, 1.0)
		"some": ritmo = 46.0 * _pulso(k, 0.05, 0.3, 0.75, 1.0)
		"cai":
			ritmo = 30.0 * (1.0 - smoothstep(0.3, 0.6, k)); if _passou(k, 0.86): _baque(22, 0.9)
		"apaga":
			if k > 0.10 and k < 0.60: suga.visible = true; m_suga.set_shader_parameter("puxa", smoothstep(0.10, 0.60, k)); m_suga.set_shader_parameter("fim", boca()); m_suga.set_shader_parameter("tempo", t); m_suga.set_shader_parameter("forca", 1.0)
			ritmo = 26.0 * _pulso(k, 0.3, 0.5, 0.6, 0.7)
			if k >= 0.60: var x := (k - 0.60) / 0.32; anel.visible = x < 1.0; anel.global_transform = Transform3D(Basis.IDENTITY, Vector3(gt.origin.x, chao, gt.origin.z)); m_anel.set_shader_parameter("raio", float(c.get("anel", lerpf(5.0, RAIO_ANEL, 1.0 - (1.0 - minf(x, 1.0)) * (1.0 - minf(x, 1.0)))))); m_anel.set_shader_parameter("forca", 1.0 - smoothstep(0.55, 1.0, x)); m_anel.set_shader_parameter("tempo", t)
			if _passou(k, 0.62): _baque(16, 0.7)
		"ferrao":
			if _passou(k, 0.565): for i in 9: _solta(4, ponta + Vector3(rg.randfn(), 0.2, rg.randfn()) * 0.8, Vector3(rg.randfn() * 3.0, rg.randf_range(1, 5), rg.randfn() * 3.0), 1.2, rg.randf_range(1.0, 1.9))
			if _passou(k, 0.565): for i in 16: _solta(3, ponta + Vector3.UP * 0.3, Vector3(rg.randfn() * 5.0, rg.randf_range(4, 12), rg.randfn() * 5.0), 0.9, rg.randf_range(0.07, 0.16))
		"varre":
			if k > 0.36 and k < 0.76: for i in 2: if rg.randf() < dt * 60.0: var q := gt * P[rg.randi_range(3, 5)]; q.y = chao + 0.4; _solta(4, q, Vector3(rg.randfn(), 1.6, rg.randfn()) * 1.6, 1.1, rg.randf_range(1.2, 2.2))
		"corre": if rg.randf() < dt * 14.0: var q := gt * Vector3(rg.randf_range(-9, 9), 0, rg.randf_range(0, 9)); q.y = chao + 0.4; _solta(4, q, -vel * 0.12 + Vector3.UP * 1.5, 1.2, rg.randf_range(1.2, 2.0))
		"cospe":
			gotas += dt * (55.0 * _pulso(k, 0.35, 0.38, 0.84, 0.92)); var up := (global_basis * (tip - luz_v.position)).normalized()
			while gotas > 1.0: gotas -= 1.0; _solta(3, ferrao(), up * rg.randf_range(4, 15) + Vector3(rg.randfn(), rg.randfn(), rg.randfn()) * 1.8 if rg.randf() < 0.7 else Vector3.ZERO, 1.9, rg.randf_range(0.08, 0.22))
		"devora":
			gotas += dt * 34.0; var fo: Vector3 = c.get("alvo", boca())
			while gotas > 1.0: gotas -= 1.0; _solta(5, fo + Vector3(rg.randfn(), rg.randfn() * 1.6, rg.randfn()) * 1.3, Vector3(rg.randfn(), rg.randf() * 2.0, rg.randfn()) * 2.0, rg.randf_range(0.6, 1.1), rg.randf_range(0.08, 0.17))
		"preso_luz": if rg.randf() < dt * 30.0: _solta(2, gt * Vector3(rg.randf_range(-5, 5), rg.randf_range(4, 9), rg.randf_range(-11, 9)), Vector3(rg.randfn(), 2.0, rg.randfn()), 1.3, 0.12)
		"morre": _cinzas(k, dt)
	if veneno > 0.7 and a in ["ferrao", "preso"] and rg.randf() < dt * 7.0: _solta(3, ferrao(), Vector3.ZERO, 1.2, 0.11)
	fuma += ritmo * dt
	while fuma > 1.0: fuma -= 1.0; var q := Vector3(rg.randf_range(-1, 1), rg.randf_range(-1, 1), rg.randf_range(-1, 1)) * esp; _solta(0, cen + global_basis * q, Vector3(q.x * 0.12, rg.randf_range(-0.5, 0.8), q.z * 0.12), rg.randf_range(1.3, 2.4), rg.randf_range(2.6, 4.8))
	_chifres(dt)
## Pouso pesado: poeira em roda
func _baque(n: int, f: float) -> void:
	for i in n: var an := i * TAU / n + rg.randf() * 0.2; var d := Vector3(cos(an), 0, sin(an)); var q := global_position + d * rg.randf_range(6.0, 10.0) * f; q.y = chao + 0.5; _solta(4, q, d * rg.randf_range(9, 20) * f + Vector3.UP * rg.randf_range(1, 4), rg.randf_range(1.1, 1.9), rg.randf_range(1.8, 3.4))
	tranco = maxf(tranco, 0.5)
## A morte: cinza e faísca saem dos pontos da casca quando a linha passa por eles; os chifres largam e caem
func _cinzas(k: float, dt: float) -> void:
	var d: Dictionary = _cache.d; var lim := morte - 0.17; var n := 0
	while ci < cinza.size() and float(cinza[ci][4]) < lim and n < 60:
		var x: Array = cinza[ci]; ci += 1; n += 1; var w := global_transform * (esq.get_bone_global_pose(int(x[3])) * Vector3(x[0], x[1], x[2])); var fora := (w - global_transform * Vector3(0, 4, -1)) * 0.10; _solta(1, w, fora + Vector3(rg.randfn() * 0.8, rg.randf_range(0.2, 2.2), rg.randfn() * 0.8), rg.randf_range(2.0, 4.2), rg.randf_range(0.08, 0.26))
		if ci % 2 == 0: _solta(2, w, fora * 1.4 + Vector3(rg.randfn(), rg.randf_range(1.5, 5.0), rg.randfn()), rg.randf_range(1.6, 3.6), rg.randf_range(0.07, 0.15))
	if caindo.is_empty():
		if k > 0.40: for i in chi.size(): var ch: Array = d.chifres[i]; caindo.append({"h": 0.46 + 0.012 * i + rg.randf() * 0.10 if i != 6 else 0.70, "e": 0, "v": Vector3.ZERO, "g": Vector3.ZERO, "p": Vector3.ZERO, "q": Quaternion.IDENTITY, "eixo": _v(ch[3]), "alto": float(ch[1])})
	for i in caindo.size():
		var x: Dictionary = caindo[i]
		if x.e == 0 and k >= x.h:
			var g := esq.get_bone_global_pose(chi[i]); x.e = 1; esq.set_bone_parent(chi[i], 0); x.p = g.origin; x.q = g.basis.get_rotation_quaternion(); var s := signf(g.origin.x); x.v = Vector3(s * rg.randf_range(1.5, 5.0), rg.randf_range(1.0, 4.5), rg.randf_range(-2.5, 2.5)); x.g = Vector3(rg.randfn() * 2.0, rg.randfn() * 1.5, -s * rg.randf_range(1.5, 4.0)); esq.set_bone_pose_position(chi[i], x.p); esq.set_bone_pose_rotation(chi[i], x.q)
func _chifres(dt: float) -> void:
	if caindo.is_empty(): return
	var inv := global_transform.affine_inverse()
	for i in caindo.size():
		var x: Dictionary = caindo[i]
		if x.e != 1: continue
		var v: Vector3 = x.v; var p: Vector3 = x.p; var q: Quaternion = x.q; var g: Vector3 = x.g; var eixo: Vector3 = x.eixo; var al: float = x.alto; v.y -= 24.0 * dt; p += v * dt; if g.length() > 0.01: q = (Quaternion(g.normalized(), g.length() * dt) * q).normalized()
		var wp := global_transform * p; var y := (inv * Vector3(wp.x, Mapa.altura(wp.x, wp.z), wp.z)).y + 0.12 * al * 0.5; var e := q * eixo; var ponta_y := p.y + e.y * al
		if p.y < y or ponta_y < y - 0.1: # bate, perde força, deita
			if v.y < 0.0 and p.y < y: v = Vector3(v.x * 0.55, -v.y * 0.30, v.z * 0.55); g *= 0.45
			else: g *= exp(-dt * 6.0)
			p.y = maxf(p.y, y); var dei := Vector3(e.x, (y - p.y) / al + 0.02, e.z).normalized(); q = (Quaternion(e, dei) * q if e.dot(dei) > -0.99 else q).slerp(q, exp(-dt * 7.0)).normalized()
			if v.length() < 0.8 and absf(e.y) < 0.06: x.e = 2
		x.v = v; x.p = p; x.q = q; x.g = g; esq.set_bone_pose_position(chi[i], p); esq.set_bone_pose_rotation(chi[i], q)
## Volta a ser inteiro (para lutar de novo depois de `morre`)
func _refaz() -> void:
	for i in chi.size():
		if esq.get_bone_parent(chi[i]) != chi_pai[i]: esq.set_bone_parent(chi[i], chi_pai[i])
		esq.set_bone_pose_position(chi[i], esq.get_bone_rest(chi[i]).origin); esq.set_bone_pose_rotation(chi[i], Quaternion.IDENTITY)
	caindo.clear(); ci = 0
## onde a pinça segura (lado 0 = direita dele, 1 = esquerda), no mundo
func pinca(l := 0) -> Vector3: return esq.global_transform * (esq.get_bone_global_pose(bra[l * 8 + 3]) * Vector3(0.5, -8.0, 0))
