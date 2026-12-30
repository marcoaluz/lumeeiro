extends Node3D
## Teiú, rei do campo de sol: corpo que veste a cadeia c.pts (16 pontos do mundo), patas que pisam e ficam plantadas, faixas de ouro que viram brasa, cauda que se solta.
## Tudo vive no espaço do mundo. ABR boca, BRA brasa, BAI barriga no chão, ERG pescoço erguido, AVA cabeça para a frente, PAP papada, ROL corpo tombado, PAL pálpebra, CAU cauda erguida, TRE tremor, LAR costelas abertas, SOM desfaz-se, LIN língua, CBR brasa só na cauda, MIR olha o alvo.
enum { ABR, BRA, BAI, ERG, AVA, PAP, ROL, PAL, CAU, TRE, LAR, SOM, LIN, CBR, MIR, PUP, GAR, COR, CIN, NP }
const MALHA := "res://assets/malhas/chefe_teiu.res"; const N := 16; const SOLO := 2.62
const RAPIDEZ := {"corre": 7.0, "bote": 26.0, "rabada": 14.0, "sopro": 13.0, "cava": 10.0, "irrompe": 16.0, "sol": 4.5, "atordoado": 7.0, "morre": 12.0}
const NOMES := ["cabeca", "queixo", "c3", "c4", "c5", "c6", "c7", "c8", "c9"]
static var _cache := {}
var esq := Skeleton3D.new(); var corpo := MeshInstance3D.new(); var cauda := MeshInstance3D.new(); var lingua: MeshInstance3D; var terra: MeshInstance3D; var po := MultiMeshInstance3D.new(); var luz := OmniLight3D.new(); var olhos: Array[MeshInstance3D] = []; var palp: Array[MeshInstance3D] = []
var m: ShaderMaterial; var m_c: ShaderMaterial; var m_p: ShaderMaterial; var m_o: ShaderMaterial; var m_ol: ShaderMaterial; var m_li: ShaderMaterial; var m_t: ShaderMaterial; var m_po: ShaderMaterial; var mats: Array[ShaderMaterial] = []
var ix := {}; var rep: Array[Vector3] = []; var ventre := PackedFloat32Array(); var passo := 2.5333; var pose := PackedFloat32Array(); var alvo := PackedFloat32Array(); var acao := ""; var t := 0.0; var pri := true; var pisca := 0.0; var tranco := 0.0; var visivel := true
var P := PackedVector3Array(); var fr: Array[Vector3] = []; var bs: Array[Basis] = []; var patas: Array = []; var ant := Vector3.INF; var vel := Vector3.ZERO; var fase := 0.0; var fir := 1.0; var olha := Vector2.ZERO; var olha_a := Vector2.ZERO; var t_sac := 0.0; var t_lin := 1.0; var pal := 0.0; var t_pis := 2.0; var sorte := RandomNumberGenerator.new(); var lombo := 0.0; var boca_terra := Vector3.ZERO; var gr := 0; var t_po := 0.0; var cab := Transform3D.IDENTITY; var quei := Transform3D.IDENTITY
var olho_p := Vector3.ZERO; var olho_d := Vector3.ZERO; var boca := Vector3.ZERO; var fecha := 0.4
static func preparar() -> void:
	if _cache.is_empty(): _cache = {"m": load(MALHA), "c": load("res://assets/texturas/chefe_teiu_cor.webp"), "r": load("res://assets/texturas/chefe_teiu_rel.webp"), "p": load("res://assets/texturas/chefe_teiu_couro.webp"), "s": load("res://assets/texturas/chefe_sapo_rel.webp"), "so": load("res://assets/texturas/mata_solo_cor.jpg"), "sn": load("res://assets/texturas/mata_solo_rel.jpg")}
func _peca(n: String, mat: Material) -> MeshInstance3D: var p := MeshInstance3D.new(); p.mesh = (_cache.m as ArrayMesh).get_meta("pecas")[n]; p.material_override = mat; p.top_level = true; add_child(p); return p
static func _v(a: Array) -> Vector3: return Vector3(a[0], a[1], a[2])
func montar() -> void:
	preparar(); sorte.seed = 5; var malha: ArrayMesh = _cache.m; var d: Dictionary = malha.get_meta("dados"); ventre = PackedFloat32Array(d.ventre); passo = d.passo; boca = _v(d.boca); fecha = d.fecha; olho_p = _v(d.olho.p); olho_d = _v(d.olho.d)
	for o: Array in d.ossos: var i := esq.add_bone(o[0]); ix[o[0]] = i; rep.append(_v(o[2])); esq.set_bone_rest(i, Transform3D(Basis.IDENTITY, rep[i]))
	esq.reset_bone_poses(); esq.top_level = true; add_child(esq); var par := {"cor": _cache.c, "rel": _cache.r, "couro": _cache.p}; m = ChefeModelo.material("chefe_teiu", par); m_c = ChefeModelo.material("chefe_teiu", par); m_p = ChefeModelo.material("chefe_teiu", par); m_p.set_shader_parameter("pata", 1.0); m_o = ChefeModelo.material("chefe_teiu_osso"); m_ol = ChefeModelo.material("chefe_sapo_olho", {"teiu": 1.0}); m_li = ChefeModelo.material("chefe_sapo_lingua", {"rel": _cache.s, "tinta": Color(0.85, 0.45, 0.62)}); m_t = ChefeModelo.material("chefe_teiu_terra", {"solo": _cache.so, "solo_n": _cache.sn}); m_po = ChefeModelo.material("chefe_teiu_po"); mats = [m, m_c, m_p, m_o, m_ol, m_li, m_t, m_po]
	var pele := esq.create_skin_from_rest_transforms(); corpo.mesh = malha; cauda.mesh = malha.get_meta("pecas")["cauda"]; cauda.material_override = m_c
	for x: MeshInstance3D in [corpo, cauda]: x.skin = pele; esq.add_child(x); x.skeleton = NodePath("..")
	for s in malha.get_surface_count(): corpo.set_surface_override_material(s, {"pele": m, "couro": m_p, "osso": m_o}[malha.surface_get_name(s)])
	for s in 2: olhos.append(_peca("olho", m_ol)); palp.append(_peca("palp", m_p)); palp.append(_peca("palp", m_p))
	lingua = _peca("lingua", m_li); lingua.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 300, 800)); lingua.visible = false; terra = _peca("terra", m_t); terra.visible = false; terra.extra_cull_margin = 3.0
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; var q := QuadMesh.new(); q.size = Vector2(2, 2); mm.mesh = q; mm.instance_count = 56; po.multimesh = mm; po.material_override = m_po; po.top_level = true; po.custom_aabb = AABB(Vector3(-400, -100, -400), Vector3(800, 300, 800)); po.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(po); for i in 56: mm.set_instance_custom_data(i, Color(-99, 0, 0, 0.1))
	luz.light_color = Color(1.0, 0.50, 0.14); luz.omni_range = 18.0; luz.light_energy = 0.0; luz.top_level = true; luz.light_volumetric_fog_energy = 0.3; add_child(luz); pose.resize(NP); alvo.resize(NP); P.resize(N); fr.resize(N); bs.resize(N)
	for i in 4: # 0 frente direita, 1 frente esquerda, 2 trás direita, 3 trás esquerda
		var n := ("F" if i < 2 else "T") + ("D" if i % 2 == 0 else "E"); var a := rep[ix["a" + n]]; var b := rep[ix["b" + n]]; var p := rep[ix["p" + n]]; var e := rep[ix["d" + n]]; var h := (b - a).cross(p - b); var f := Vector3(e.x - p.x, 0, e.z - p.z).normalized()
		patas.append({"n": n, "ia": ix["a" + n], "ib": ix["b" + n], "ip": ix["p" + n], "id": ix["d" + n], "L1": a.distance_to(b), "L2": b.distance_to(p), "fa": _q(b - a, h).inverse(), "fb": _q(p - b, h).inverse(), "ff": _q(f, Vector3.UP).inverse(), "osso": 3 if i < 2 else 8, "s": 1.0 if i % 2 == 0 else -1.0, "alt": p.y + 2.6, "p": Vector3.ZERO, "de": Vector3.ZERO, "k": 1.0, "ok": false, "yaw": 0.0, "yde": 0.0, "f": f})
func evento(n: String) -> void:
	if n == "dano": pisca = 1.0; tranco = 1.0
	elif n == "morte": pisca = 1.0; tranco = 1.0
	elif n == "cauda" or n == "solta": pisca = 1.0; tranco = 1.0
static func _q(d: Vector3, n: Vector3) -> Basis: var x := d.normalized(); var y := n - x * n.dot(x); y = y.normalized() if y.length_squared() > 1e-8 else x.cross(Vector3(0.3, 0.5, 0.8)).normalized(); return Basis(x, y, x.cross(y))
func _p(d: Dictionary) -> void:
	for k: int in d: alvo[k] = d[k]
func _poeira(p: Vector3, forca: float, vida := 1.1) -> void: gr = (gr + 1) % 56; po.multimesh.set_instance_transform(gr, Transform3D(Basis.IDENTITY, p)); po.multimesh.set_instance_custom_data(gr, Color(t, forca, sorte.randf(), vida))
func _alvos(a: String, k: float, f: int, arranca: bool, brasa_s: float) -> void:
	var quente: float = maxf([0.0, 0.0, 0.42, 0.75][clampi(f, 0, 3)], 1.05 * smoothstep(0.0, 1.5, brasa_s)) * (0.85 + 0.15 * sin(t * 2.2)); alvo.fill(0.0); _p({BRA: quente, MIR: 0.7, PUP: 0.30, LIN: 1.0, PAP: 0.05 + 0.04 * sin(t * 2.0), PAL: 0.36})
	match a:
		"corre":
			if not arranca: _p({ABR: 0.10 + 0.05 * sin(t * 7.0), MIR: 0.45, ERG: 0.04})
			else: # abaixa a cabeça, sopra, raspa a pata; depois dispara de boca aberta
				var pr := 1.0 - smoothstep(0.26, 0.31, k); var ar := smoothstep(0.0, 0.10, k) * pr; _p({BAI: 0.42 * ar, ERG: -0.24 * ar - 0.05 * (1.0 - pr), PAP: 0.60 * ar, GAR: 1.1 * ar, BRA: maxf(quente, 0.95 * ar + 0.35 * (1.0 - pr)), ABR: 0.24 * ar + 0.42 * (1.0 - pr), TRE: 0.5 * ar, PUP: 0.05, PAL: 0.45, MIR: 0.8 * pr, LIN: 0.0, CAU: 0.35 * ar})
		"bote": # recua em S, incha, acende; estala
			var ar := smoothstep(0.0, 0.26, k); var vai := smoothstep(0.34, 0.40, k); var fe := smoothstep(0.60, 0.68, k); var vol := smoothstep(0.74, 1.0, k); _p({AVA: lerpf(-1.3 * ar, 0.35, vai) * (1.0 - vol), ERG: lerpf(0.06 * ar, 0.10, vai) * (1.0 - vol), ABR: lerpf(0.26 * ar, 1.0, vai) * (1.0 - fe), PAP: 0.62 * ar * (1.0 - vai), BRA: maxf(quente, 1.05 * ar * (1.0 - vol)), GAR: 1.3 * ar * (1.0 - fe), BAI: 0.45 * ar * (1.0 - vai), TRE: 0.8 * ar * (1.0 - vai), MIR: 1.0 - 0.4 * vai, PUP: lerpf(0.3, 0.04, ar) * (1.0 - vol) + 0.3 * vol, PAL: 0.36 - 0.12 * vai, LIN: 0.0})
		"rabada": # a cauda sobe, treme e queima antes de varrer
			var ar := smoothstep(0.0, 0.24, k); var vol := smoothstep(0.80, 1.0, k); var solta_ := smoothstep(0.40, 0.46, k); _p({CAU: ar * (1.0 - 0.55 * solta_) * (1.0 - vol), CBR: 1.5 * ar * (1.0 - vol), BRA: maxf(quente, 0.35 * ar), BAI: 0.55 * ar * (1.0 - vol), ABR: 0.32 * ar * (1.0 - vol), PAP: 0.35 * ar * (1.0 - vol), TRE: 0.7 * ar * (1.0 - solta_), LIN: 0.0, ERG: 0.10 * ar})
		"sopro": # ergue o pescoço e puxa o ar; depois escancara a boca e solta tudo para cima
			var en := smoothstep(0.0, 0.30, k); var so := smoothstep(0.35, 0.40, k); var fi := smoothstep(0.80, 1.0, k); _p({ERG: (0.40 * en + 0.10 * so) * (1.0 - fi), AVA: lerpf(-0.9 * en, 0.45, so) * (1.0 - fi), PAP: 0.95 * en * (1.0 - smoothstep(0.36, 0.75, k)), ABR: lerpf(0.10 * en, 1.0, so) * (1.0 - fi), GAR: 1.2 * maxf(en * 0.5, so) * (1.0 - fi), BRA: maxf(quente, 0.9 * en * (1.0 - fi)), TRE: (0.4 * en + 0.7 * so) * (1.0 - fi), LAR: 0.12 * en * (1.0 - so), MIR: 1.0, PUP: 0.05, PAL: 0.30, LIN: 0.0})
		"cava": _p({ERG: -0.42 * smoothstep(0.0, 0.2, k) * (1.0 - smoothstep(0.6, 0.9, k)), BRA: maxf(quente, 0.4 * smoothstep(0.0, 0.3, k)), PAL: 0.5, LIN: 0.0, MIR: 0.0, TRE: 0.6})
		"sob": _p({LIN: 0.0, MIR: 0.0})
		"irrompe": _p({ABR: 1.0 - smoothstep(0.55, 0.8, k), GAR: 1.2 * (1.0 - smoothstep(0.6, 0.9, k)), BRA: maxf(quente, 1.2 * (1.0 - smoothstep(0.5, 1.0, k))), ERG: 0.22 * (1.0 - smoothstep(0.3, 0.7, k)), LIN: 0.0, PUP: 0.05, PAL: 0.05, TRE: 0.4 * (1.0 - k)})
		"sol": # abertura: achatado no chão quente, boca aberta, a brasa sobe pelas faixas
			var s := smoothstep(0.0, 0.14, k) if k > 0.0 else 1.0; s *= 1.0 - smoothstep(0.93, 1.0, k); var r := sin(t * 1.7); _p({BAI: 1.0 * s, LAR: (0.20 + 0.035 * r) * s, ERG: (0.20 + 0.03 * r) * s, ABR: (0.62 + 0.06 * r) * s, BRA: maxf(quente, (1.15 + 0.22 * r) * s), GAR: 1.1 * s, PAP: (0.30 + 0.20 * r) * s, PAL: lerpf(0.36, 0.68, s), MIR: 0.0, PUP: 0.18, LIN: 0.0})
		"atordoado": var r := sin(t * 1.9); _p({BAI: 1.05, ROL: 0.42 + 0.10 * r, ABR: 0.52 + 0.08 * sin(t * 3.1), BRA: 0.85 + 0.30 * sin(t * 6.0), GAR: 1.0, PAP: 0.45 + 0.15 * r, PAL: 0.45 + 0.15 * sin(t * 2.3), ERG: 0.14 + 0.06 * sin(t * 2.6), MIR: 0.0, PUP: 0.85, TRE: 0.35, LIN: 0.0, LAR: 0.08})
		"morre": var g := smoothstep(0.0, 0.08, k) * (1.0 - smoothstep(0.22, 0.36, k)); var ca := smoothstep(0.22, 0.42, k); _p({ERG: 0.45 * g, ABR: 0.95 * g + 0.30 * ca, BAI: 1.12 * ca, ROL: 0.72 * ca, BRA: 1.6 * g + (0.9 * ca * (0.5 + 0.5 * sin(k * 60.0)) * (1.0 - smoothstep(0.42, 0.58, k))), GAR: 1.4 * g, PAP: 0.4 * g, PAL: 0.2 + 0.8 * smoothstep(0.42, 0.56, k), PUP: 0.3 + 0.6 * ca, TRE: 1.3 * g, CIN: 0.45 * smoothstep(0.40, 0.9, k), MIR: 0.0, LIN: 0.0})
static func step(a: float, b: float) -> float: return 1.0 if b >= a else 0.0
func mostrar(c: Dictionary, dt: float) -> void:
	var pts: Array = c.pts; t = c.get("t", t + dt); dt = clampf(dt, 0.0005, 0.1); var a: String = c.acao; var k: float = clampf(c.k, 0, 1); a = "irrompe" if a == "surge" else a; m_t.set_shader_parameter("tempo", t); m_po.set_shader_parameter("tempo", t); _lombo(c, a, k, dt)
	if a == "sob": _some(true); acao = a; ant = Vector3.INF; pri = true; return
	if pts.size() < N: return
	if a != acao: acao = a
	_some(false); var arranca: bool = a == "corre" and int(c.get("modo", 0)) == 1; _alvos(a, k, int(c.get("fase", 1)), arranca, float(c.get("brasa", 0.0))); if bool(c.get("abertura", false)) and a not in ["sol", "atordoado", "morre"]: alvo[BRA] = maxf(alvo[BRA], 0.9 + 0.3 * sin(t * 6.0)); alvo[GAR] = 1.0
	var q := 1.0 if pri else 1.0 - exp(-dt * float(RAPIDEZ.get(a, 8.0)))
	for i in NP: pose[i] = lerpf(pose[i], alvo[i], q if i not in [SOM, COR] else 1.0)
	pisca = maxf(0.0, pisca - dt * 6.0); tranco = maxf(0.0, tranco - dt * 3.5); _cadeia(c, pts, a, k, dt); _cabeca(c, dt, a); _coluna(c); _patas(a, k, dt, arranca); _rosto(a, dt); _aparencia(a, k); pri = false
func _some(e: bool) -> void:
	if visivel == not e: return
	visivel = not e; for x: Node3D in [corpo, cauda, olhos[0], olhos[1], palp[0], palp[1], palp[2], palp[3]]: x.visible = visivel
	if e: lingua.visible = false; luz.visible = false
## Veste a cadeia: altura do corpo por ação, ondulação no passo, cauda que deita no chão.
func _cadeia(c: Dictionary, pts: Array, a: String, k: float, dt: float) -> void:
	var o: Vector3 = pts[4]; if ant == Vector3.INF or o.distance_to(ant) > 9.0: ant = o; vel = Vector3.ZERO
	vel = vel.lerp((o - ant) / dt, 1.0 - exp(-dt * 12.0)); ant = o; var v := Vector2(vel.x, vel.z).length(); fase += v * dt / 8.4; var anda := clampf(v / 9.0, 0.0, 1.0); var p := pose; var baixa := p[BAI] * 1.0; var cabe := smoothstep(0.55, 1.0, baixa); fir = move_toward(fir, 0.0 if a in ["cava", "irrompe"] else 1.0, dt * (9.0 if a in ["cava", "irrompe"] else 2.6)) if not pri else (0.0 if a in ["cava", "irrompe"] else 1.0); var cob := smoothstep(0.0, 1.0, p[CAU])
	for i in N:
		var x: Vector3 = pts[i]; var g := Mapa.altura(x.x, x.z); var rel := x.y - g; var no := fir * (1.0 - smoothstep(2.2, 3.6, absf(rel - 2.0))) * (0.0 if a == "rabada" and i >= 9 else lerpf(cabe, 1.0, smoothstep(1.0, 4.0, float(i)))); var u := smoothstep(8.0, 13.0, float(i)); var alto := lerpf(SOLO + 0.10 * anda * sin(fase * TAU * 2.0 + i * 0.4) + 0.03 * sin(t * 1.7), ventre[i] + 0.05, u); alto = lerpf(alto, minf(alto, ventre[i] * lerpf(0.97, 0.90, p[LAR] * 4.0) + (0.55 if i < 3 else 0.0)), baixa)
		if i >= 9: var s := (i - 8) / 7.0; alto += cob * (sin(s * 2.0) * 3.2 + 0.35 * sin(t * 31.0 + i) * s * p[TRE])
		x.y = lerpf(x.y, g + alto, no)
		if p[TRE] > 0.01: x += Vector3(sin(t * 47.0 + i * 1.7), sin(t * 53.0 + i * 2.3) * 0.5, sin(t * 43.0 + i)) * 0.045 * p[TRE]
		P[i] = x
	for i in range(1, N): # nenhum elo estica: a pele não vira borracha quando a cabeça dispara
		var v2 := P[i] - P[i - 1]; var l2 := v2.length(); if l2 > passo * 1.05: P[i] = P[i - 1] + v2 * (passo * 1.05 / l2)
	if tranco > 0.0: for i in range(1, N): P[i] += Vector3(sin(t * 60.0 + i), 0.0, cos(t * 57.0 + i)) * 0.07 * tranco
	for i in N: fr[i] = (P[maxi(i - 1, 0)] - P[mini(i + 1, N - 1)]).normalized() if P[maxi(i - 1, 0)].distance_squared_to(P[mini(i + 1, N - 1)]) > 1e-5 else (fr[i - 1] if i > 0 else Vector3.FORWARD)
	for i in N: # ondulação lateral casada com o passo
		var am := (0.42 * smoothstep(2.0, 6.0, i) + 0.30 * smoothstep(8.0, 15.0, i)) * anda; var l := fr[i].cross(Vector3.UP); if l.length_squared() > 0.01: P[i] += l.normalized() * am * sin(fase * TAU - i * 0.62)
	for i in N: var d := P[maxi(i - 1, 0)] - P[mini(i + 1, N - 1)]; if d.length_squared() > 1e-5: fr[i] = d.normalized()
	var r0 := Vector3.ZERO
	for i in N:
		var f := fr[i]; var r := f.cross(Vector3.UP); if r.length_squared() < 0.02: r = r0 if i > 0 else Vector3.RIGHT
		r = r.normalized(); if i > 0: r = r0.slerp(r, 0.7).normalized() if r0.dot(r) > -0.9 else r
		r = (r - f * r.dot(f)).normalized(); r0 = r; var ro := p[ROL] * (smoothstep(1.0, 5.0, i) * (1.0 - 0.7 * smoothstep(9.0, 15.0, i)) + 0.35 * float(i < 5)); var b := Basis(r, r.cross(f), -f); bs[i] = Basis(f, ro) * b if absf(ro) > 0.001 else b
func _cabeca(c: Dictionary, dt: float, a: String) -> void:
	var n := P[2]; var f := (P[0] - P[2]).normalized(); var tronco := (P[3] - P[5]).normalized(); var dob := tronco.angle_to(f); if dob > 0.95 and dob < 3.1: f = tronco.slerp(f, 0.95 / dob).normalized() # o pescoço não quebra quando o alvo passa por cima
	var r := f.cross(Vector3.UP); r = r.normalized() if r.length_squared() > 0.01 else bs[2].x; var b := Basis(r, r.cross(f), -f); var d := b.inverse() * ((c.get("alvo", n + f * 20.0) as Vector3) - n); var al := Vector2(clampf(atan2(-d.x, -d.z), -0.62, 0.62), clampf(atan2(d.y, Vector2(d.x, d.z).length()), -0.75, 0.55)) * smoothstep(0.15, -0.35, d.z / maxf(d.length(), 0.1)); t_sac -= dt
	if pri or al.distance_to(olha_a) > 0.16 or t_sac < 0.0: olha_a = al; t_sac = sorte.randf_range(0.3, 1.1)
	olha = olha.lerp(olha_a, 1.0 if pri else 1.0 - exp(-dt * 10.0)); var q := Basis(Vector3.UP, olha.x * pose[MIR] - sin(fase * TAU) * 0.05 + (0.12 * sin(t * 1.9) if a == "atordoado" else 0.0)) * Basis(Vector3.RIGHT, olha.y * pose[MIR] * 0.9 + pose[ERG] + tranco * 0.15) * Basis(Vector3.BACK, pose[ROL] * 0.75 + 0.02 * sin(t * 1.3)); b = b * q; n += b * Vector3(0, 0, -pose[AVA]) + Vector3.UP * pose[ERG] * 1.6
	cab = Transform3D(b, n - b * Vector3(0, 0, 2.0 * passo)); quei = cab * Transform3D(Basis(Vector3.RIGHT, fecha - pose[ABR] * 0.92), boca - Basis(Vector3.RIGHT, fecha - pose[ABR] * 0.92) * boca)
	# o pescoço acompanha a cabeça
	if absf(pose[AVA]) > 0.01 or absf(pose[ERG]) > 0.01: P[3] += b * Vector3(0, 0, -pose[AVA] * 0.40) + Vector3.UP * pose[ERG] * 0.8
	bs[3] = bs[3].orthonormalized().slerp(b.orthonormalized(), 0.38); bs[4] = bs[4].orthonormalized().slerp(b.orthonormalized(), 0.13)
func _osso(n: String, b: Basis, p: Vector3) -> void: esq.set_bone_pose(ix[n], Transform3D(b, p))
func _coluna(c: Dictionary) -> void:
	esq.set_bone_pose(ix.cabeca, Transform3D(cab.basis, cab * rep[ix.cabeca])); esq.set_bone_pose(ix.queixo, Transform3D(quei.basis, quei * boca)); var rs := 0.018 * sin(t * 1.7)
	for i in range(3, 10): var e := smoothstep(2.5, 5.0, i) * (1.0 - smoothstep(7.0, 9.0, i)); var l := pose[LAR] * e; _osso("c%d" % i, bs[i] * Basis.from_scale(Vector3(1.0 + l + rs * e, 1.0 - l * 0.75 + rs * e, 1.0)), P[i])
	var presa: bool = c.get("cauda", true); var so: Array = c.get("solta", [])
	if presa: cauda.visible = visivel; for i in range(8, N): _osso("t%d" % i, bs[i], P[i])
	else:
		cauda.visible = visivel and so.size() >= 7
		if cauda.visible:
			var v := PackedVector3Array(); v.append((so[0] as Vector3) * 2.0 - (so[1] as Vector3)); for i in 7: v.append(so[i])
			var r0 := Vector3.ZERO
			for i in 8: var f := v[maxi(i - 1, 0)] - v[mini(i + 1, 7)]; f = f.normalized() if f.length_squared() > 1e-5 else Vector3.FORWARD; var r := f.cross(Vector3.UP); r = r.normalized() if r.length_squared() > 0.02 else (r0 if i > 0 else Vector3.RIGHT); r0 = r; r = (r - f * r.dot(f)).normalized(); _osso("t%d" % (i + 8), Basis(r, r.cross(f), -f).rotated(f, 0.5 * sin(t * 9.0)), v[i])
			cauda.custom_aabb = AABB(v[3] - Vector3(14, 9, 14), Vector3(28, 18, 28))
	corpo.custom_aabb = AABB(P[6] - Vector3(26, 16, 26), Vector3(52, 34, 52)); if presa: cauda.custom_aabb = corpo.custom_aabb.grow(8.0)
func _patas(a: String, k: float, dt: float, arranca: bool) -> void:
	var v := Vector2(vel.x, vel.z).length(); var chao := Vector3(vel.x, 0, vel.z); var p := pose
	for i in 4:
		var q: Dictionary = patas[i]; var j: int = q.osso; var s: float = q.s; var b := bs[j]; var o := P[j] + b * (rep[q.ia] - Vector3(0, 0, j * passo)); var re: Vector3 = rep[q.ip] - Vector3(0, 0, j * passo); re.x += s * (0.55 * p[BAI] + 0.5 * p[LAR]); var casa := P[j] + b * re; var frente := b * (q.f as Vector3); var yaw := atan2(-frente.x, -frente.z); var g := Mapa.altura(casa.x, casa.z); var ar := clampf((P[j].y - g - 4.2) / 1.6, 0.0, 1.0) if a in ["irrompe", "cava"] else 0.0; var fundo := P[j].y < g - 0.5
		var w := casa + chao * 0.10; w.y = g; var pe: Vector3 = q.p
		if not q.ok or pe.distance_to(w) > 8.0 or fundo: q.p = w; q.yaw = yaw; q.k = 1.0; q.ok = true
		elif q.k >= 1.0:
			var viz: Dictionary = patas[i ^ 1]; var mesmo: Dictionary = patas[(i + 2) % 4]; var diag: Dictionary = patas[(i + 2) % 4 ^ 1]; var lim := lerpf(0.75, 1.45, clampf(v / 10.0, 0, 1)); var er := Vector2(pe.x - w.x, pe.z - w.z).length()
			if (er > lim or absf(angle_difference(q.yaw, yaw)) > 0.7) and viz.k >= 1.0 and mesmo.k >= 1.0 and (diag.k >= 1.0 or diag.k < 0.45) or er > 4.4: q.de = pe; q.yde = q.yaw; q.k = 0.0
		var dobra := 0.0
		if q.k < 1.0:
			var dur := clampf(0.26 - v * 0.0062, 0.12, 0.26); q.k = minf(1.0, q.k + dt / dur); var al := casa + chao * (dur * (1.0 - float(q.k)) + 0.115); al.y = Mapa.altura(al.x, al.z); var e := smoothstep(0.0, 1.0, q.k); q.p = (q.de as Vector3).lerp(al, e) + Vector3.UP * sin(e * PI) * (0.75 + v * 0.028); q.yaw = lerp_angle(q.yde, yaw, e); dobra = sin(e * PI)
			if q.k >= 1.0 and v > 6.0: _poeira(q.p + Vector3.UP * 0.2, 0.42 + v * 0.018, 0.8)
		pe = q.p; var alt: float = q.alt; var pu := pe + Vector3.UP * alt; var ff := Vector3(-sin(q.yaw), 0, -cos(q.yaw))
		if arranca and k < 0.27 and i == 0: # raspa a pata no chão: aviso da arrancada
			var ci := t * 15.0; pu += b * Vector3(-0.2 * s, 0.0, 1.5 * cos(ci) - 0.3) + Vector3.UP * maxf(0.0, sin(ci)) * 1.3; dobra = maxf(0.0, sin(ci)); if fmod(ci, TAU) < dt * 15.0: _poeira(pe + Vector3.UP * 0.3, 0.85, 0.9)
		if a == "cava" and i < 2 and not fundo: var ci := sin(t * 21.0 + i * PI); pu += Basis(Vector3.UP, 0.0) * (bs[j] * Vector3(-s * 0.5, 0.6 + 0.7 * ci, -1.0 + 1.3 * cos(t * 21.0 + i * PI))); dobra = 0.6; if fmod(t * 21.0 + i * PI, TAU) < dt * 21.0: _poeira(pe + Vector3.UP * 0.4, 0.9, 1.0)
		if ar > 0.0: pu = pu.lerp(P[j] + b * Vector3(s * 4.0, -1.0 + 0.5 * sin(t * 9.0 + i), re.z - 0.8), ar); ff = ff.slerp((b * Vector3(s * 0.8, -0.1, -0.6)).normalized(), ar * 0.99)
		if a in ["atordoado", "morre"] and i % 2 == 0: var er2 := clampf(p[ROL] * 2.0, 0, 1) * (1.0 - p[SOM]); pu = pu.lerp(o + b * Vector3(s * 3.4, 0.6 + 0.35 * sin(t * 5.0 + i * 2.0), (-1.2 if i < 2 else 1.4) + 0.4 * sin(t * 4.0 + i)), er2 * 0.85); dobra = maxf(dobra, er2 * 0.7)
		var L1: float = q.L1; var L2: float = q.L2; var vv := pu - o; var dd := clampf(vv.length(), 0.7, (L1 + L2) * 0.992); var u := vv.normalized(); pu = o + u * dd; var pol := b * (Vector3(s * 0.75, 0.75, 0.75) if i < 2 else Vector3(s * 0.70, 0.85, -0.85)); pol = pol - u * pol.dot(u); pol = pol.normalized() if pol.length_squared() > 1e-5 else Vector3.UP; var x := (L1 * L1 - L2 * L2 + dd * dd) / (2.0 * dd); var y := sqrt(maxf(L1 * L1 - x * x, 0.0)); var co := o + u * x + pol * y; var h := pol.cross(u)
		esq.set_bone_pose(q.ia, Transform3D(_q(co - o, h) * (q.fa as Basis), o)); esq.set_bone_pose(q.ib, Transform3D(_q(pu - co, h) * (q.fb as Basis), co)); var up := Vector3.UP.lerp(-ff, 0.0); var bp: Basis = _q(ff.rotated(ff.cross(Vector3.UP).normalized(), -0.55 * dobra), up) * (q.ff as Basis); esq.set_bone_pose(q.ip, Transform3D(bp, pu)); var ei := ff.cross(Vector3.UP).normalized(); esq.set_bone_pose(q.id, Transform3D(Basis(ei, -0.5 * dobra) * bp, pu + bp * (rep[q.id] - rep[q.ip])))
func _rosto(a: String, dt: float) -> void:
	t_pis -= dt; if t_pis < 0.0: t_pis = sorte.randf_range(2.5, 6.0); pal = 1.2
	pal = maxf(0.0, pal - dt * 6.0); var fe := clampf(maxf(sin(minf(pal, 1.0) * PI), maxf(pose[PAL], smoothstep(0.3, 0.9, pisca))), 0.0, 1.0)
	for i in 2:
		var s := 1.0 if i == 0 else -1.0; var e := olho_d * Vector3(s, 1, 1); var bo := cab.basis * Basis.looking_at(e, Vector3.UP); var o := cab * (olho_p * Vector3(s, 1, 1)); olhos[i].transform = Transform3D(bo * Basis(Vector3.UP, clampf(olha.x * 0.4 + s * 0.28, -0.4, 0.4)) * Basis(Vector3.RIGHT, olha.y * 0.3), o); palp[i].transform = Transform3D(bo * Basis(Vector3.BACK, -s * 0.26 * (1.0 - fe)) * Basis(Vector3.RIGHT, lerpf(1.16, 0.02, fe)), o); palp[i + 2].transform = Transform3D(bo * Basis(Vector3.BACK, PI + s * 0.12) * Basis(Vector3.RIGHT, lerpf(0.86, 0.02, smoothstep(0.55, 1.0, fe))), o)
		olhos[i].visible = pose[SOM] < 0.45 and visivel; palp[i].visible = olhos[i].visible; palp[i + 2].visible = olhos[i].visible
	# língua bífida que prova o ar; mole e pendurada quando tonto
	t_lin -= dt * pose[LIN]; if t_lin < -0.5: t_lin = sorte.randf_range(0.9, 2.6)
	var l := sin(clampf(-t_lin / 0.5, 0.0, 1.0) * PI) * float(t_lin < 0.0); var mole := a == "atordoado" or (a == "morre" and pose[SOM] < 0.2 and pose[BAI] > 0.6); lingua.visible = visivel and (l > 0.03 or mole or pose[ABR] > 0.35)
	if lingua.visible:
		var b := quei.basis; var o := quei * Vector3(0, -0.62, 2.9); var f := -b.z; var up := b.y; var c := 2.4 + 3.0 * l; var on := sin(t * 22.0) * 0.9 * l; var p1 := o + f * c * 0.35 + up * 0.18; var p2 := o + f * c * 0.72 + up * (0.12 + on * 0.5); var p3 := o + f * c + up * (0.05 - on)
		if mole: p1 = o + f * 1.8 + up * 0.25; p2 = quei * Vector3(0.75, -0.55, 0.3); p3 = p2 + Vector3.DOWN * (1.7 + 0.12 * sin(t * 2.0)) + f * 0.5
		for x: Array in [["a", o], ["b", p1], ["c", p2], ["d", p3], ["cima", up], ["grossa", 1.25], ["tempo", t]]: m_li.set_shader_parameter(x[0], x[1])
func _aparencia(a: String, k: float) -> void:
	var p := pose; var pul := 0.0
	for x in mats: x.set_shader_parameter("tempo", t)
	for x: ShaderMaterial in [m, m_c, m_p, m_o]: x.set_shader_parameter("brasa", p[BRA]); x.set_shader_parameter("pisca", pisca); x.set_shader_parameter("some", p[SOM])
	for x: ShaderMaterial in [m, m_c]: x.set_shader_parameter("cauda_brasa", p[CBR]); x.set_shader_parameter("corre_brasa", p[COR]); x.set_shader_parameter("cinza", p[CIN]); x.set_shader_parameter("garganta", p[GAR])
	m_p.set_shader_parameter("cinza", p[CIN]); m.set_shader_parameter("papada", p[PAP] + 0.02 * sin(t * 9.0)); m_ol.set_shader_parameter("pupila", clampf(p[PUP], 0, 1)); m_ol.set_shader_parameter("brasa", 0.55 + 0.3 * p[BRA]); m_ol.set_shader_parameter("pisca", pisca); m_ol.set_shader_parameter("aceso", 1.0 - p[CIN]); pul = p[BRA] * 1.6 + p[GAR] * 0.8 + p[CBR]; luz.visible = visivel and pul > 0.25 and p[SOM] < 0.9; luz.light_energy = pul * 1.1 * (1.0 - p[SOM]); luz.global_position = P[12] + Vector3.UP * 2.0 if p[CBR] > 0.4 else P[3] + Vector3.UP * 3.2
	if a == "rabada" and k > 0.35 and k < 0.85: t_po -= 1.0; if t_po < 0.0: t_po = 1.0; _poeira(P[14] * Vector3(1, 0, 1) + Vector3.UP * (Mapa.altura(P[14].x, P[14].z) + 0.4), 1.2, 1.0)
## O lombo de terra: cresce em cava, corre em sob, estoura em irrompe.
func _lombo(c: Dictionary, a: String, k: float, dt: float) -> void:
	var quer := 1.0 if a == "sob" else (smoothstep(0.15, 0.75, k) if a == "cava" else (1.25 * (1.0 - smoothstep(0.10, 0.5, k)) if a == "irrompe" else 0.0)); lombo = move_toward(lombo, quer, dt * 5.0) if not pri or a != "sob" else quer; terra.visible = lombo > 0.02
	if not terra.visible: return
	var p: Vector3 = c.pos; if a == "cava" and (c.pts as Array).size() > 3: p = c.pts[2]
	if a == "irrompe": if k < 0.06 or pri: boca_terra = p
	if a == "irrompe": p = boca_terra
	p.y = Mapa.altura(p.x, p.z); var d: Vector3 = c.get("dir", Vector3.FORWARD); d.y = 0.0; d = d.normalized() if d.length_squared() > 0.01 else Vector3.FORWARD; var u := Mapa.normal(p.x, p.z); var r := d.cross(u).normalized(); terra.global_transform = Transform3D(Basis(r, u, r.cross(u) * -1.0 if false else -(u.cross(r))) * Basis.from_scale(Vector3(1.0 + 0.3 * float(a == "irrompe"), 1.0, 1.0)), p); m_t.set_shader_parameter("sobe", clampf(lombo, 0.0, 1.3)); t_po -= dt
	if t_po < 0.0: t_po = 0.06 if a != "irrompe" else 0.03; _poeira(p + Vector3(sorte.randf_range(-2.4, 2.4), 0.5 + 1.2 * lombo, sorte.randf_range(-2.4, 2.4)), (1.0 if a != "irrompe" else 1.9) * minf(lombo, 1.0), 1.3)
