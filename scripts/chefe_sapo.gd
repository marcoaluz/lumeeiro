extends Node3D
## Sapo-Boi, rei do brejo: corpo mole sobre membros plantados por cinemática inversa, papo que incha e acende, língua que dispara até c.ponta, aguapé no lombo.
## Toda pose é um vetor de números (enum abaixo); a troca de ação guarda a pose anterior e mistura. Por cima, uma mola dá o peso. Ângulos: positivo = focinho para cima.
enum { ALT, REC, PIT, ROL, CUR, HPI, HYA, HRO, BOC, PAP, LUZ, PUP, PAL, PAI, PER, BRA, ALC, ESM, PEC, GAR, TRE, MIR, REM, NP }
const MALHA := "res://assets/malhas/chefe_sapo.res"; const REL := "res://assets/texturas/chefe_sapo_rel.webp"
const MIST := {"surge": 0.12, "espera": 0.5, "lingua": 0.22, "salto": 0.16, "coaxa": 0.35, "mergulha": 0.25, "nada": 0.5, "cospe": 0.25, "jorro": 0.22, "atordoado": 0.35, "morre": 0.4}
const AMBAR := Color(1.0, 0.56, 0.17); const ACIDO := Color(0.45, 1.0, 0.30)
static var _cache := {}
var esq := Skeleton3D.new(); var corpo := MeshInstance3D.new(); var lingua: MeshInstance3D; var olhos: Array[MeshInstance3D] = []; var lids: Array[MeshInstance3D] = []; var luz := OmniLight3D.new()
var m: ShaderMaterial; var m_pl: ShaderMaterial; var m_ol: ShaderMaterial; var m_li: ShaderMaterial; var mats: Array[ShaderMaterial] = []
var ix := {}; var rep: Array[Vector3] = []; var L := PackedFloat32Array(); var fr := {}; var pose := PackedFloat32Array(); var de := PackedFloat32Array(); var alvo := PackedFloat32Array(); var mist := 1.0; var acao := ""; var t := 0.0; var pri := true; var pisca := 0.0; var tranco := 0.0
var olho_p := Vector3.ZERO; var olho_d := Vector3.ZERO; var boca := Vector3.ZERO; var fecha := 0.44; var papo_a := Vector3.ZERO; var papo_e := Vector3.ZERO; var raio := 1.8
var ant := Vector3.ZERO; var vel := Vector3.ZERO; var mola := Vector3.ZERO; var mola_v := Vector3.ZERO; var olha := Vector2.ZERO; var olha_a := Vector2.ZERO; var vira := Vector2.ZERO; var t_sac := 0.0; var t_pisca := 1.5; var pal := 0.0; var pal_a := 0.0; var sorte := RandomNumberGenerator.new()
var cab_t := Transform3D.IDENTITY; var quei_t := Transform3D.IDENTITY; var pei_t := Transform3D.IDENTITY; var papo_c := Vector3.ZERO
static func preparar() -> void:
	if _cache.is_empty(): _cache = {"m": load(MALHA), "r": load(REL)}
func _peca(n: String, mat: Material) -> MeshInstance3D: var p := MeshInstance3D.new(); p.mesh = (_cache.m as ArrayMesh).get_meta("pecas")[n]; p.material_override = mat; add_child(p); return p
static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func montar() -> void:
	preparar(); sorte.seed = 7; var malha: ArrayMesh = _cache.m; var d: Dictionary = malha.get_meta("dados"); L = PackedFloat32Array(d.L); boca = _v(d.boca); fecha = d.fecha; papo_a = _v(d.papo.c); papo_e = _v(d.papo.e); olho_p = _v(d.olho.p); olho_d = _v(d.olho.d); raio = d.olho.r
	for o: Array in d.ossos: var i := esq.add_bone(o[0]); ix[o[0]] = i; rep.append(_v(o[2])); esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, rep[i]))
	esq.reset_bone_poses(); add_child(esq); corpo.mesh = malha; corpo.skin = esq.create_skin_from_rest_transforms(); esq.add_child(corpo); corpo.skeleton = NodePath(".."); corpo.custom_aabb = AABB(Vector3(-16, -22, -20), Vector3(32, 44, 46))
	m = ChefeModelo.material("chefe_sapo", {"rel": _cache.r, "papo_e": papo_e, "papo_l": _v(d.papo.l), "papo_u": _v(d.papo.u)}); m_pl = ChefeModelo.material("chefe_sapo_planta"); m_ol = ChefeModelo.material("chefe_sapo_olho"); m_li = ChefeModelo.material("chefe_sapo_lingua", {"rel": _cache.r}); var m_lid := ChefeModelo.material("chefe_sapo", {"rel": _cache.r}); mats = [m, m_pl, m_ol, m_li, m_lid]
	for s in malha.get_surface_count(): corpo.set_surface_override_material(s, m if malha.surface_get_name(s) == "pele" else m_pl)
	for s in 2: olhos.append(_peca("olho", m_ol)); lids.append(_peca("palpS", m_lid)); lids.append(_peca("palpI", m_lid))
	lingua = _peca("lingua", m_li); lingua.top_level = true; lingua.visible = false; lingua.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 300, 800))
	luz.light_color = AMBAR; luz.omni_range = 30.0; luz.omni_attenuation = 1.2; luz.light_energy = 0.0; luz.light_volumetric_fog_energy = 0.4; add_child(luz); pose.resize(NP); de.resize(NP); alvo.resize(NP)
	for l: String in ["D", "E"]: # quadros de repouso dos membros: direção do osso e dobradiça da junta
		var u: Array[Vector3] = []; for n: String in ["umero", "ante", "mao", "dedos", "coxa", "canela", "tarso", "pe", "artelho"]: u.append(rep[ix[n + l]])
		var hb := (u[1] - u[0]).cross(u[2] - u[1]); var hp := (u[5] - u[4]).cross(u[6] - u[5]); fr["umero" + l] = _q(u[1] - u[0], hb).inverse(); fr["ante" + l] = _q(u[2] - u[1], hb).inverse(); fr["coxa" + l] = _q(u[5] - u[4], hp).inverse(); fr["canela" + l] = _q(u[6] - u[5], hp).inverse(); fr["tarso" + l] = _q(u[7] - u[6], Vector3.UP).inverse(); fr["pe" + l] = _q(Vector3(u[8].x - u[7].x, 0, u[8].z - u[7].z), Vector3.UP).inverse()
func evento(n: String) -> void:
	if n == "dano": pisca = 1.0; tranco = 1.0; mola_v += Vector3(0, -2.5, 0)
	elif n == "morte": pisca = 1.0; tranco = 1.0
static func _q(d: Vector3, n: Vector3) -> Basis: var x := d.normalized(); var y := n - x * n.dot(x); y = y.normalized() if y.length_squared() > 1e-8 else x.cross(Vector3(0.3, 0.5, 0.8)).normalized(); return Basis(x, y, x.cross(y))
static func gira(p: Vector3, b: Basis) -> Transform3D: return Transform3D(b, p - b * p)
func _p(d: Dictionary) -> void:
	for k: int in d: alvo[k] = d[k]
func _alvos(a: String, k: float, fase: int, ligeiro: bool) -> void:
	var resp := sin(t * 1.35); alvo.fill(0.0); _p({ALT: resp * 0.10, ESM: resp * 0.018, PUP: 0.27 + 0.05 * sin(t * 0.7), PAL: 0.42, PAI: 0.14, MIR: 0.5, PEC: [0.0, 0.0, 0.22, 0.45][clampi(fase, 0, 3)], HPI: 0.02 * sin(t * 1.35 - 0.6)})
	if a == "surge" and ligeiro: a = "abocanha"
	match a:
		"some": _p({ALT: -16.0, PEC: 0.0})
		"abocanha": # surge curto: sai da água já mordendo, a ferida é entre 0,14 e 0,5
			var s := smoothstep(0.0, 0.20, k); var cai := smoothstep(0.30, 0.52, k); var q := sin(clampf((k - 0.50) / 0.5, 0, 1) * TAU) * exp(-maxf(k - 0.5, 0.0) * 8.0); _p({ALT: lerpf(-13.5, 3.4, s) * (1.0 - cai) - 1.6 * q, PIT: 0.42 * s * (1.0 - cai), HPI: 0.30 * s * (1.0 - cai) + 0.10 * q, BOC: 1.0 * smoothstep(0.02, 0.14, k) * (1.0 - smoothstep(0.30, 0.38, k)), GAR: s * (1.0 - cai), PER: 0.45 * s * (1.0 - cai), BRA: s * (1.0 - cai), ALC: 1.0, PUP: 0.08 + 0.35 * cai, PAL: 0.10 + 0.30 * cai, ESM: -0.08 * s * (1.0 - cai) + 0.12 * absf(q)})
		"surge": # só os olhos; silêncio; e então sobe a montanha, jogando água
			var o := smoothstep(0.0, 0.16, k); var s := smoothstep(0.42, 0.72, k); var q := sin(clampf((k - 0.62) / 0.38, 0, 1) * TAU * 1.25) * exp(-maxf(k - 0.62, 0.0) * 9.0); _p({ALT: lerpf(lerpf(-15.5, -10.6, o), 0.0, s) + 1.5 * q, PIT: 0.30 * s * (1.0 - smoothstep(0.7, 0.95, k)), HPI: -0.16 * (1.0 - s) + 0.16 * q, PAL: lerpf(0.55 * (1.0 - o) + 0.05, 0.12, s), PUP: lerpf(0.10, 0.62, smoothstep(0.55, 0.8, k)), BOC: 0.22 * smoothstep(0.62, 0.74, k) * (1.0 - smoothstep(0.86, 1.0, k)), PAP: 0.30 * smoothstep(0.66, 0.8, k) * (1.0 - smoothstep(0.88, 1.0, k)), ESM: -0.06 * s * (1.0 - smoothstep(0.7, 0.9, k)) + 0.06 * absf(q), BRA: 0.0, TRE: 0.5 * smoothstep(0.7, 0.8, k) * (1.0 - smoothstep(0.85, 1.0, k)), PEC: 0.6 * o * (1.0 - s) + alvo[PEC]})
		"lingua":
			var mi := smoothstep(0.0, 0.30, k); var ar := smoothstep(0.18, 0.42, k); var vai := smoothstep(0.44, 0.49, k); var vol := smoothstep(0.76, 0.98, k); var fim := 1.0 - vol
			_p({REC: lerpf(1.5 * ar, -1.9, vai) * fim, ALT: lerpf(-0.9 * ar, -0.3, vai) * fim, PIT: lerpf(0.04 * ar, -0.06, vai) * fim, HPI: lerpf(-0.10 * ar, 0.20, vai) * fim, BOC: lerpf(0.11 * ar, 0.95, vai) * (1.0 - smoothstep(0.76, 0.86, k)), PUP: lerpf(lerpf(0.42, 0.02, mi), 0.9, vai) * fim + 0.42 * vol, PAL: lerpf(0.30 * mi, 0.0, vai), PAI: lerpf(0.42 * mi, 0.0, vai), MIR: 1.0, GAR: 0.9 * ar * (1.0 - smoothstep(0.5, 0.7, k)), PAP: 0.16 * ar * (1.0 - vai), TRE: 0.7 * ar * (1.0 - vai), ESM: 0.05 * ar * (1.0 - vai) - 0.04 * vai * fim})
		"salto":
			var ag := smoothstep(0.0, 0.15, k) * (1.0 - smoothstep(0.17, 0.22, k)); var ar := smoothstep(0.17, 0.26, k) * (1.0 - smoothstep(0.62, 0.84, k)); var des := smoothstep(0.50, 0.80, k) * (1.0 - smoothstep(0.86, 0.90, k)); var po := smoothstep(0.85, 0.89, k) * (1.0 - smoothstep(0.92, 1.0, k))
			_p({ALT: -2.3 * ag - 2.0 * po, REC: 1.0 * ag, PIT: 0.13 * ag + 0.42 * ar - 0.30 * des, CUR: -0.10 * ar, HPI: 0.10 * ag - 0.12 * ar + 0.20 * des, PER: ar, BRA: maxf(ar, des), ALC: smoothstep(0.42, 0.70, k), PUP: 0.42 + 0.55 * ag, PAL: 0.05 + 0.5 * po, PAI: 0.6 * po + 0.1, ESM: 0.12 * ag - 0.07 * ar + 0.17 * po, BOC: 0.10 * po, TRE: 0.5 * ag, MIR: 0.8, LUZ: 0.0})
		"coaxa": # enche, três coaxos que tremem o brejo, murcha
			var en := smoothstep(0.0, 0.28, k); var mu := smoothstep(0.88, 1.0, k); var c := clampf((k - 0.33) / 0.18, 0.0, 2.999); var f := c - floorf(c); var on := 1.0 if k > 0.33 and k < 0.87 else 0.0; var ba := on * smoothstep(0.0, 0.10, f) * (1.0 - smoothstep(0.42, 0.66, f)); var pr := on * smoothstep(0.62, 0.95, f)
			_p({PAP: (en - 0.20 * on + 0.28 * ba + 0.10 * pr) * (1.0 - mu), LUZ: (0.55 * en + 0.75 * ba) * (1.0 - mu), PIT: 0.13 * en * (1.0 - mu) + 0.05 * ba, HPI: 0.14 * en * (1.0 - mu) + 0.06 * ba, ALT: (0.7 * en - 0.45 * ba) * (1.0 - mu), ESM: 0.05 * sin(minf(k / 0.28, 1.0) * PI) - 0.05 * ba, PAL: 0.18 + 0.42 * ba + 0.10 * en, PAI: 0.10 + 0.40 * ba, PUP: 0.65, TRE: 1.3 * ba, MIR: 0.15, PEC: 0.0})
		"mergulha":
			var ins := smoothstep(0.0, 0.16, k) * (1.0 - smoothstep(0.18, 0.40, k)); var de_ := smoothstep(0.20, 0.72, k); var ol := smoothstep(0.80, 1.0, k); _p({ALT: 0.8 * ins - 10.5 * de_ - 5.0 * ol, PIT: 0.10 * ins + 0.10 * de_ * (1.0 - ol) - 0.25 * ol, HPI: -0.18 * de_, PAP: 0.28 * ins, PAL: 0.16 + 0.25 * de_ + 0.6 * ol, PAI: 0.1 + 0.5 * ol, PUP: lerpf(0.4, 0.05, de_), PER: 0.35 * de_, BRA: 0.6 * de_, PEC: alvo[PEC] + 0.5 * de_ * (1.0 - ol)})
		"nada": # jacaré: olhos e narinas riscam a água
			_p({ALT: -10.05 + 0.16 * sin(t * 2.0), PIT: -0.02, CUR: 0.10, HPI: -0.17 + 0.02 * sin(t * 2.0 + 1.0), PER: 0.5 + 0.5 * sin(t * 3.6), BRA: 1.0, ALC: 0.0, PAL: 0.22, PUP: 0.12, MIR: 0.35, PEC: 0.75, HRO: 0.03 * sin(t * 1.1)})
		"cospe": # bochechas cheias de água acesa, boca para o alto, jatos
			var en := smoothstep(0.0, 0.26, k); var ab := smoothstep(0.32, 0.38, k); var fi := smoothstep(0.88, 1.0, k); var ja := maxf(0.0, sin((k - 0.35) * 46.0)) * ab * (1.0 - smoothstep(0.80, 0.9, k))
			_p({PIT: (0.10 * en + 0.20 * ab) * (1.0 - fi), CUR: 0.12 * ab * (1.0 - fi), HPI: (-0.12 * en * (1.0 - ab) + 0.50 * ab) * (1.0 - fi) - 0.05 * ja, BOC: (0.72 * ab + 0.16 * ja) * (1.0 - fi), PAP: (0.34 * en - 0.24 * ab + 0.12 * ja) * (1.0 - fi), GAR: (0.5 * en + 1.0 * ab) * (1.0 - fi), PEC: maxf(alvo[PEC], 1.25 * en * (1.0 - fi)), ALT: (-0.7 * en * (1.0 - ab) + 0.4 * ab - 0.5 * ja) * (1.0 - fi), ESM: 0.07 * en * (1.0 - ab), PAL: 0.3 * en, PUP: 0.2, TRE: 0.8 * en * (1.0 - ab) + 0.7 * ja, MIR: 0.25})
		"jorro": # estufa, trava as patas, e a água sai de uma vez só; o corpo recua com a força
			var en := smoothstep(0.0, 0.24, k); var ja := smoothstep(0.29, 0.33, k) * (1.0 - smoothstep(0.82, 0.88, k)); var fi := smoothstep(0.88, 1.0, k); var tr := sin(t * 47.0) * ja
			_p({REC: (0.8 * en + 1.1 * ja) * (1.0 - fi), ALT: (-0.8 * en * (1.0 - ja) - 1.2 * ja) * (1.0 - fi), HPI: (-0.10 * en * (1.0 - ja) + 0.16 * ja) * (1.0 - fi), BOC: (0.05 * en + 0.62 * ja + 0.03 * tr) * (1.0 - fi), PAP: (0.80 * en * (1.0 - smoothstep(0.30, 0.86, k)) + 0.04 * tr), GAR: 0.7 * en * (1.0 - fi), PEC: maxf(alvo[PEC], 0.8 * en * (1.0 - fi)), ESM: 0.08 * en * (1.0 - ja) + 0.05 * ja, PAL: 0.30 * en, PUP: 0.08, TRE: 0.6 * en * (1.0 - ja) + 0.9 * ja, MIR: 0.9})
		"atordoado": # abertura: barriga no chão, papo aceso e mole, língua de fora
			var r := sin(t * 1.5); _p({ALT: -1.75 + 0.10 * resp, REC: 0.5, PIT: -0.05, ROL: 0.09 + 0.03 * r, HPI: -0.10 + 0.05 * sin(t * 2.1), HYA: 0.22 * r, HRO: 0.24 + 0.09 * sin(t * 1.5 + 0.8), BOC: 0.30 + 0.05 * sin(t * 2.7), PAP: 0.62 + 0.07 * sin(t * 2.7), LUZ: 1.05 + 0.25 * sin(t * 5.0), PUP: 0.85 + 0.12 * sin(t * 3.1), PAL: 0.46 + 0.10 * sin(t * 1.9), PAI: 0.18, ESM: 0.13 + 0.02 * resp, TRE: 0.15, MIR: 0.0, PEC: 0.0})
		"morre":
			var g := smoothstep(0.0, 0.10, k) * (1.0 - smoothstep(0.26, 0.40, k)); var ca := smoothstep(0.30, 0.52, k); var af := smoothstep(0.50, 0.86, k); var fl := 0.5 + 0.5 * sin(k * 90.0) * sin(k * 37.0)
			_p({PAP: 0.95 * g + 0.22 * ca * (1.0 - af), LUZ: (1.5 * g * (0.4 + 0.6 * fl) + 0.5 * ca * fl) * (1.0 - smoothstep(0.5, 0.72, k)), PIT: 0.22 * g - 0.04 * ca, ALT: 0.8 * g - 1.9 * ca - 0.5 * af, ROL: 0.16 * ca + 0.22 * af, HPI: 0.25 * g - 0.15 * ca - 0.10 * af, HRO: 0.22 * ca + 0.14 * af, HYA: 0.12 * sin(t * 2.0) * (1.0 - af), BOC: 0.30 * g + 0.22 * ca, PUP: 0.3 + 0.65 * ca, PAL: 0.1 + 0.35 * ca + 0.55 * smoothstep(0.66, 0.84, k), PAI: 0.1 + 0.6 * smoothstep(0.66, 0.84, k), ESM: 0.14 * ca, TRE: 1.4 * g, MIR: 0.0, PEC: 0.0, BRA: 0.35 * af})
func mostrar(c: Dictionary, dt: float) -> void:
	t = c.get("t", t + dt); dt = clampf(dt, 0.0005, 0.1); var a: String = c.acao; var k: float = clampf(c.k, 0, 1)
	if a != acao: de = pose.duplicate(); mist = 1.0 if pri else 0.0; acao = a
	mist = minf(1.0, mist + dt / float(MIST.get(a, 0.4))); _alvos(a, k, int(c.get("fase", 1)), float(c.get("dur", 2.6)) < 2.0); var ab: bool = c.get("abertura", false)
	if ab and a not in ["atordoado", "coaxa", "morre"]: alvo[LUZ] = maxf(alvo[LUZ], 0.8 + 0.2 * sin(t * 6.0)); alvo[PAP] = maxf(alvo[PAP], 0.28)
	var mi := mist * mist * (3.0 - 2.0 * mist)
	for i in NP: pose[i] = lerpf(de[i], alvo[i], mi)
	pisca = maxf(0.0, pisca - dt * 6.0); tranco = maxf(0.0, tranco - dt * 3.5); _molas(dt); _olhar(c, dt, a); _ossos(dt); _rosto(c, dt, a, k); _aparencia(a, k); pri = false
## O corpo atrasa quando o nó acelera: daí vêm o balanço do papo, da planta e o amasso do pouso.
func _molas(dt: float) -> void:
	var p := global_transform * Vector3(0, 5.0 + pose[ALT], pose[REC]); if pri or p.distance_to(ant) > 14.0: ant = p; vel = Vector3.ZERO
	var v := (p - ant) / dt; ant = p; var ac := (v - vel).limit_length(9.0); vel = vel.lerp(v, 1.0 - exp(-dt * 30.0)); var loc := global_basis.orthonormalized().inverse() * ac
	var n := ceili(dt / 0.017); var h := dt / n; mola_v -= loc * 0.16
	for i in n: mola_v += (-mola * 95.0 - mola_v * 6.5) * h; mola += mola_v * h
	mola = mola.limit_length(1.1)
func _olhar(c: Dictionary, dt: float, a: String) -> void:
	var o := global_transform * Vector3(0, 10.0 + pose[ALT], -3.0); var d := global_basis.orthonormalized().inverse() * ((c.get("alvo", o - global_basis.z * 20.0) as Vector3) - o); if a == "lingua" and c.has("ponta") and c.k > 0.44: d = global_basis.orthonormalized().inverse() * ((c.ponta as Vector3) - o)
	var al := Vector2(clampf(atan2(-d.x, -d.z), -1.3, 1.3), clampf(atan2(d.y, Vector2(d.x, d.z).length()), -0.8, 0.9)); t_sac -= dt
	if pri or al.distance_to(olha_a) > 0.10 or t_sac < 0.0: olha_a = al; t_sac = sorte.randf_range(0.5, 1.4)
	olha = olha.lerp(olha_a, 1.0 if pri else 1.0 - exp(-dt * 16.0)); vira = vira.lerp(olha_a, 1.0 if pri else 1.0 - exp(-dt * (9.0 if a == "lingua" else 3.2)))
	t_pisca -= dt; if t_pisca < 0.0: t_pisca = sorte.randf_range(2.2, 5.5); pal_a = 1.35
	pal_a = maxf(0.0, pal_a - dt * 4.2); pal = clampf(maxf(sin(minf(pal_a, 1.0) * PI), smoothstep(0.3, 0.9, pisca)), 0, 1)
func _poe(n: String, p: Vector3, b: Basis) -> void: esq.set_bone_pose(ix[n], Transform3D(b, p))
func _corpo_osso(n: String, tr: Transform3D) -> void: var i: int = ix[n]; esq.set_bone_pose(i, Transform3D(tr.basis, tr * rep[i]))
func _ossos(_dt: float) -> void:
	var p := pose; var tre := p[TRE] * 0.045 + tranco * 0.05; var tr := Vector3(sin(t * 61.0), sin(t * 73.0 + 1.0), sin(t * 67.0 + 2.0)) * tre; var es := p[ESM] - mola.y * 0.10; var esc := Basis.from_scale(Vector3(1.0 + es, 1.0 - es * 0.95, 1.0 + es * 0.6)); var piv := Vector3(0, -0.6, 2.8)
	var bt := Transform3D(Basis(Vector3.UP, 0.0) * Basis(Vector3.BACK, p[ROL] + tr.x * 0.12 + mola.x * 0.05) * Basis(Vector3.RIGHT, p[PIT] + tr.y * 0.08 - mola.z * 0.05), Vector3.ZERO); bt.origin = piv + Vector3(0, p[ALT], p[REC]) + tr - bt.basis * (esc * piv); bt.basis = bt.basis * esc
	var tro := bt * gira(rep[ix.tronco], Basis(Vector3.RIGHT, p[CUR] * 0.6)); pei_t = tro * gira(rep[ix.peito], Basis(Vector3.RIGHT, p[CUR] * 0.6) * Basis(Vector3.UP, vira.x * 0.14 * p[MIR]))
	var q := Basis(Vector3.UP, clampf(vira.x, -0.75, 0.75) * 0.62 * p[MIR] + p[HYA]) * Basis(Vector3.RIGHT, p[HPI] + clampf(vira.y, -0.35, 0.5) * 0.5 * p[MIR] - mola.y * 0.10 + tranco * 0.12) * Basis(Vector3.BACK, p[HRO] + tr.z * 0.5); cab_t = pei_t * gira(rep[ix.cabeca], q); quei_t = cab_t * gira(boca, Basis(Vector3.RIGHT, fecha - p[BOC] + tr.y * 0.5 * p[BOC]))
	_corpo_osso("quadril", bt); _corpo_osso("tronco", tro); _corpo_osso("peito", pei_t); _corpo_osso("cabeca", cab_t); _corpo_osso("queixo", quei_t)
	var bn := bt.basis.orthonormalized()
	for l in 2:
		var s := 1.0 if l == 0 else -1.0; var n := "D" if l == 0 else "E"; var f := Vector3(s, 1, 1)
		# braço: a mão fica plantada; solta no ar, encolhe para trás e depois se estende para o pouso
		var o := pei_t * rep[ix["umero" + n]]; var solta := pei_t * (Vector3(6.6, 1.6, 2.2).lerp(Vector3(4.6, 0.4, -8.6), p[ALC]) * f + Vector3(0, 0.25 * sin(t * 3.6 + l), 0) * p[BRA]); var mao := (rep[ix["mao" + n]] as Vector3).lerp(solta, p[BRA]); var pol := (Vector3(s * 0.9, 0.25, 0.75)).lerp(bn * Vector3(s * 1.0, 0.5, 0.2), p[BRA])
		var v := mao - o; var dd := clampf(v.length(), 0.8, (L[0] + L[1]) * 0.995); var u := v.normalized(); mao = o + u * dd; pol = (pol - u * pol.dot(u)).normalized(); var x := (L[0] * L[0] - L[1] * L[1] + dd * dd) / (2.0 * dd); var y := sqrt(maxf(L[0] * L[0] - x * x, 0.0)); var co := o + u * x + pol * y; var h := pol.cross(u); _poe("umero" + n, o, _q(co - o, h) * fr["umero" + n]); _poe("ante" + n, co, _q(mao - co, h) * fr["ante" + n])
		var bm := Basis.IDENTITY.slerp(_solta_mao(s, p[ALC], bn), clampf(p[BRA], 0, 1)); _poe("mao" + n, mao, bm); var cu := Basis(bm.x.normalized(), -0.55 * p[BRA] * (1.0 - p[ALC]) + 0.25 * p[ALC] * p[BRA]); _poe("dedos" + n, mao + bm * (rep[ix["dedos" + n]] - rep[ix["mao" + n]]), cu * bm)
		# perna em Z: coxa, canela, tarso; no salto estica toda para trás
		var q0 := bt * rep[ix["coxa" + n]]; var per := clampf(p[PER], 0, 1); var pe0 := Vector3(7.1, -0.38, 2.7) * f; var ta0 := Vector3(-0.30 * s, 0.17, 0.92).normalized(); var pe1 := q0 + bn * Vector3(s * 2.6, -2.2, 14.6); var ta1 := bn * Vector3(-0.10 * s, 0.22, -0.95).normalized(); var arco := sin(per * PI); var pe := pe0.lerp(pe1, per) + bn * Vector3(s * 2.6, -0.5, 0) * arco; var ta := ta0.slerp(ta1, smoothstep(0.1, 0.9, per)) if per > 0.001 else ta0; var ca := pe + ta * L[4]
		var pk := Vector3(s * 0.85, 0.62, -0.75).lerp(bn * Vector3(s * 1.0, 0.45, -0.3), per); v = ca - q0; dd = clampf(v.length(), 1.6, (L[2] + L[3]) * 0.995); u = v.normalized(); ca = q0 + u * dd; pe = ca - ta * L[4]; pk = (pk - u * pk.dot(u)).normalized(); x = (L[2] * L[2] - L[3] * L[3] + dd * dd) / (2.0 * dd); y = sqrt(maxf(L[2] * L[2] - x * x, 0.0)); var jo := q0 + u * x + pk * y; h = pk.cross(u); _poe("coxa" + n, q0, _q(jo - q0, h) * fr["coxa" + n]); _poe("canela" + n, jo, _q(ca - jo, h) * fr["canela" + n])
		var ff := Vector3(s * 0.45, 0, -0.9).normalized().slerp(bn * Vector3(s * 0.15, -0.30, 0.95).normalized(), smoothstep(0.15, 0.9, per) * 0.999); var fu := Vector3.UP.slerp(bn * Vector3(0, 0.95, 0.30).normalized(), per) if per > 0.001 else Vector3.UP; if per > 0.02: fu = fu.lerp(bn * Vector3(s, 0.3, 0), arco * 0.8)
		_poe("tarso" + n, ca, _q(-ta, fu) * fr["tarso" + n]); var bp: Basis = _q(ff, fu) * fr["pe" + n]; _poe("pe" + n, pe, bp); var ar := pe + bp * (rep[ix["artelho" + n]] - rep[ix["pe" + n]]); _poe("artelho" + n, ar, Basis((ff.cross(fu)).normalized(), -0.35 * arco) * bp)
static func _solta_mao(s: float, alc: float, bn: Basis) -> Basis: return bn * (Basis(Vector3.UP, -s * 2.5) * Basis(Vector3.RIGHT, -0.3)).slerp(Basis(Vector3.RIGHT, 0.45) * Basis(Vector3.UP, -s * 0.25), alc)
func _rosto(c: Dictionary, _dt: float, a: String, k: float) -> void:
	var p := pose; var cb := cab_t.basis.orthonormalized(); var ol := global_basis.orthonormalized().inverse() * Vector3.ZERO; var no_corpo := Vector2(olha.x, olha.y); ol = Vector3(-sin(no_corpo.x) * cos(no_corpo.y), sin(no_corpo.y), -cos(no_corpo.x) * cos(no_corpo.y))
	for i in 2:
		var s := 1.0 if i == 0 else -1.0; var f := Vector3(s, 1, 1); var ei := (olho_d * f); var bo := Basis.looking_at(ei, Vector3.UP); var fe := maxf(pal, p[PAL]); var fi := maxf(pal, p[PAI]); var o := cab_t * (olho_p * f - ei * 0.32 * smoothstep(0.35, 1.0, fe)); var dl := (cb * bo).inverse() * ol; var gx := clampf(atan2(-dl.x, -dl.z), -0.42, 0.42); var gy := clampf(atan2(dl.y, Vector2(dl.x, dl.z).length()), -0.30, 0.30)
		if a in ["atordoado", "morre"]: gx = 0.35 * sin(t * 2.6 + i * 1.7); gy = 0.25 * cos(t * 2.1 + i)
		olhos[i].transform = Transform3D(cb * bo * Basis(Vector3.UP, gx) * Basis(Vector3.RIGHT, gy), o); var oz := Basis(Vector3.BACK, -s * 0.20 * (1.0 - fe)); lids[i * 2].transform = Transform3D(cb * bo * oz * Basis(Vector3.RIGHT, lerpf(1.12, 0.04, fe)), o); lids[i * 2 + 1].transform = Transform3D(cb * bo * Basis(Vector3.RIGHT, lerpf(-1.05, -0.02, fi)), o)
	# papo
	var pa := p[PAP]; var an := (quei_t * papo_a).lerp(pei_t * papo_a, 0.5); papo_c = an + (pei_t.basis.orthonormalized() * papo_e) * (0.6 + 2.7 * pa) + Vector3(0, -0.35 * pa, 0) + mola * Vector3(1.6, 1.5, 1.8) * pa
	# língua: nasce na frente da mandíbula, como nos sapos de verdade
	var e := 0.0; if a == "lingua": e = smoothstep(0.44, 0.47, k) * (1.0 - smoothstep(0.72, 0.84, k))
	var mole := a == "atordoado" or (a == "morre" and k > 0.3); lingua.visible = e > 0.01 or (mole and mist > 0.4)
	if lingua.visible:
		var g := global_transform; var b0 := g * (quei_t * Vector3(0, 6.05, -5.6)); var fz := (g.basis * (quei_t.basis * Vector3(0, 0.25, -1))).normalized(); var ce := (g.basis * (quei_t.basis * Vector3.UP)).normalized()
		if e > 0.01: var po: Vector3 = c.get("ponta", c.get("alvo", b0 + fz * 14.0)); var pt := b0.lerp(po, e); var d := b0.distance_to(pt); _ling(b0, b0 + fz * d * 0.30 + Vector3.UP * d * 0.05, b0.lerp(pt, 0.70) + Vector3.UP * d * (0.10 * (1.0 - e) - 0.02), pt, ce, lerpf(0.85, 1.0, e) + 0.004 * d, smoothstep(5.0, 40.0, d), 0.30 * (1.0 - smoothstep(0.55, 0.68, k)) * smoothstep(3.0, 14.0, d))
		else: var pe := g * (quei_t * Vector3(1.9, 6.2, -8.3)); var ch := pe + Vector3(0, -3.1 + 0.2 * sin(t * 2.7), 0) + g.basis * Vector3(0.3 + mola.x * 0.8, 0, -0.5); _ling(b0, b0.lerp(pe, 0.7) + Vector3.UP * 0.6, pe + fz * 0.9, ch, ce, 0.85, 0.0, 0.0)
func _ling(a: Vector3, b: Vector3, c: Vector3, d: Vector3, ce: Vector3, gr: float, es: float, on: float) -> void:
	for x: Array in [["a", a], ["b", b], ["c", c], ["d", d], ["cima", ce], ["grossa", gr], ["estica", es], ["onda", on]]: m_li.set_shader_parameter(x[0], x[1])
func _aparencia(a: String, k: float) -> void:
	var p := pose; var pa := clampf(p[PAP], 0.0, 1.25); var lz := p[LUZ]
	for x in mats: x.set_shader_parameter("tempo", t); x.set_shader_parameter("pisca", pisca)
	m.set_shader_parameter("papo", smoothstep(0.0, 0.62, pa)); m.set_shader_parameter("papo_c", papo_c); m.set_shader_parameter("papo_raio", Vector3(1.0, 0.93, 1.0) * (2.3 + 2.55 * pa)); m.set_shader_parameter("papo_r", pei_t.basis.orthonormalized()); m.set_shader_parameter("luz", lz); m.set_shader_parameter("peconha", p[PEC]); m.set_shader_parameter("garganta", p[GAR]); m.set_shader_parameter("pulso", (0.10 + 0.09 * sin(t * 13.0)) * smoothstep(0.35, 0.0, pa) * (1.0 - p[TRE] * 0.5)); m.set_shader_parameter("agua", global_position.y if global_position.y < 0.6 else -99.0)
	m.set_shader_parameter("molhado", 1.0 if a in ["surge", "nada", "mergulha"] else 0.72); m_pl.set_shader_parameter("mola", -mola); m_ol.set_shader_parameter("pupila", clampf(p[PUP], 0, 1)); m_ol.set_shader_parameter("aceso", (1.0 - smoothstep(0.55, 0.8, k)) if a == "morre" else 1.0)
	m.set_shader_parameter("cor_garganta", Vector3(0.9, 0.20, 0.10) if a == "lingua" else Vector3(0.05, 0.75, 0.16)); var gl := p[PEC] * 0.35 + (p[GAR] if a == "cospe" else 0.0); luz.visible = lz > 0.03 or gl > 0.2
	if luz.visible: var am := lz > gl * 0.8; luz.light_color = AMBAR if am else ACIDO; luz.light_energy = lz * 4.2 if am else gl * 1.6; luz.position = papo_c + pei_t.basis * Vector3(0, -0.5, -1.5) if am else cab_t * Vector3(0, 9.0, -7.0)
