extends Node3D
## Lacraia: 26 gomos em lote sobre c.pts (espaço do mundo), 52 pernas em onda resolvidas no shader, brasa nas juntas. Com Dados.opcoes.aracno vira uma centopeia de madeira e musgo.
const MALHA := "res://assets/malhas/chefe_lacraia.res"; const GRAO := "res://assets/texturas/chefe_casca_n.png"; const N := 26; const PASSO := 1.55
static var _cache := {}
var manso := false; var gomos := MultiMeshInstance3D.new(); var pernas := MultiMeshInstance3D.new(); var cabeca := MeshInstance3D.new(); var cauda := MeshInstance3D.new(); var forc: Array[MeshInstance3D] = []; var ant: Array[MeshInstance3D] = []; var luz := OmniLight3D.new(); var m_g: ShaderMaterial; var m_c: ShaderMaterial; var m_f: ShaderMaterial; var m_p: ShaderMaterial; var carne := MultiMeshInstance3D.new(); var m_ca: ShaderMaterial; var m_a: Array[ShaderMaterial] = []
var t := 0.0; var acao := ""; var ergue := 0.0; var abre := 0.0; var veneno := 0.0; var brasa := 0.4; var treme := 0.0; var murcha := 0.0; var tranco := 0.0; var andou := 0.0; var meio := Vector3.INF; var chao := PackedFloat32Array(); var quadro := 0; var bola := 0.0; var ps := PackedVector3Array(); var vel := 0.0
static func preparar() -> void:
	if _cache.is_empty(): _cache = {"m": load(MALHA), "g": load(GRAO), "couraca": {"pelicula": load("res://assets/texturas/heroi_pelicula.png"), "reflexo": load("res://assets/texturas/heroi_reflexo.png"), "poros": load("res://assets/texturas/heroi_poros_n.png")}}
static func _sup(n: String) -> ArrayMesh:
	var k := "s_" + n; if _cache.has(k): return _cache[k]
	var m: ArrayMesh = _cache.m; var r := ArrayMesh.new(); var ms: Dictionary = m.get_meta("malhas", {}); if ms.has(n): _cache[k] = ms[n]; return ms[n]
	for s in m.get_surface_count(): if m.surface_get_name(s) == n: r.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, m.surface_get_arrays(s), [], {}, Mesh.ARRAY_CUSTOM_RGBA_FLOAT << Mesh.ARRAY_FORMAT_CUSTOM0_SHIFT)
	_cache[k] = r; return r
func _lote(no: MultiMeshInstance3D, malha: ArrayMesh, n: int, mat: Material) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malha; mm.instance_count = n; no.multimesh = mm; no.material_override = mat; no.top_level = true; no.custom_aabb = AABB(Vector3(-60, -30, -60), Vector3(120, 80, 120)); add_child(no)
func montar() -> void:
	preparar(); manso = bool(ChefeModelo.opcao("aracno", false)); var s := "_m" if manso else ""; m_g = ChefeModelo.material("chefe_quitina", {"grao_n": _cache.g, "em_lote": 1.0}); m_c = ChefeModelo.material("chefe_quitina", {"grao_n": _cache.g}); m_f = ChefeModelo.material("chefe_quitina", {"grao_n": _cache.g}); m_p = ChefeModelo.material("chefe_perna", {"madeira": 1.0 if manso else 0.0, "osso": Vector3(0.75, 0.8, 0.55) if manso else Vector3(1.5, 1.6, 0.95)})
	for mc: ShaderMaterial in [m_g, m_c, m_f, m_p]: for x: String in _cache.couraca: mc.set_shader_parameter(x, _cache.couraca[x])
	_lote(gomos, _sup("gomo" + s), N - 2, m_g); _lote(pernas, _sup("perna" + s), (N - 2) * 2, m_p)
	var es := SphereMesh.new(); es.radius = 1.0; es.height = 2.0; es.radial_segments = 20; es.rings = 11; es.is_hemisphere = false; m_ca = ChefeModelo.material("chefe_carne", {"cor": Vector3(0.055, 0.030, 0.015) if manso else Vector3(0.10, 0.022, 0.016)}); var ma_ := ArrayMesh.new(); ma_.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, _deita_z(es)); _lote(carne, ma_, N - 1, m_ca)
	for x: Array in [[cabeca, "cabeca"], [cauda, "cauda"]]: x[0].mesh = _sup(x[1] + s); x[0].material_override = m_c; x[0].top_level = true; add_child(x[0])
	for i in 2:
		var sg := 1.0 if i == 0 else -1.0; var a := MeshInstance3D.new(); a.mesh = _sup("antena" + s); var ma := ChefeModelo.material("chefe_antena", {"lado": sg, "comp": 3.0 if manso else 9.0, "ergue": 0.8 if manso else 0.4, "abre": 0.3 if manso else 0.55}); a.material_override = ma; m_a.append(ma); a.position = Vector3(sg * (0.5 if manso else 0.55), 0.55 if manso else 0.10, -1.3); a.custom_aabb = AABB(Vector3(-9, -6, -10), Vector3(18, 14, 12)); cabeca.add_child(a); ant.append(a)
		if not manso: var f := MeshInstance3D.new(); f.mesh = _sup("forcipula"); f.material_override = m_f; cabeca.add_child(f); forc.append(f)
	luz.light_color = Color(1.0, 0.42, 0.10); luz.omni_range = 12.0; luz.light_energy = 0.0; luz.light_volumetric_fog_energy = 0.3; add_child(luz); luz.top_level = true; chao.resize(N * 2); ps.resize(N)
## a esfera com os polos na direção do corpo (Z): as pregas correm em volta dele
static func _deita_z(e: SphereMesh) -> Array:
	var ar := e.get_mesh_arrays(); var b := Basis(Vector3.RIGHT, PI * 0.5); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var n: PackedVector3Array = ar[Mesh.ARRAY_NORMAL]
	for i in v.size(): v[i] = b * v[i]; n[i] = b * n[i]
	ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = n; ar[Mesh.ARRAY_TANGENT] = null; return ar
func evento(n: String) -> void:
	if n == "dano": tranco = 1.0
func mostrar(c: Dictionary, dt: float) -> void:
	if (c.pts as Array).size() < N: return
	t = c.get("t", t + dt); var a: String = c.acao; var k: float = clampf(c.k, 0, 1); var pri := acao == ""; if a != acao: acao = a
	var ab: bool = c.get("abertura", false); var al := [0.0, 0.25, 0.15, 0.45, 0.0]  # erguer, abrir, veneno, brasa, tremor
	match a:
		"corre": al = [0.0, 0.28 + 0.12 * sin(t * 7.0), 0.15, 0.45, 0.0]
		"bola": al = [0.0, 0.5, 0.45, 1.15 + 0.25 * sin(t * 12.0), 0.15]
		"enrola": al = [0.35, 0.6, 0.3, 0.75 + 0.25 * sin(t * 10.0), 0.15]
		"cospe": var s := smoothstep(0.0, 0.38, k) * (1.0 - smoothstep(0.72, 1.0, k)); var j := smoothstep(0.42, 0.47, k) * (1.0 - smoothstep(0.60, 0.75, k)); al = [s, lerpf(0.35, 1.0, j) * s, smoothstep(0.05, 0.42, k) * (1.0 - smoothstep(0.55, 0.7, k)), 0.6, 0.35 * smoothstep(0.2, 0.42, k) * (1.0 - j)]
		"bote": var s := smoothstep(0.0, 0.30, k) * (1.0 - smoothstep(0.43, 0.50, k)); var f := 1.0 - smoothstep(0.57, 0.62, k); al = [s, smoothstep(0.05, 0.35, k) * f * 1.25, smoothstep(0.05, 0.40, k) * f, 0.7 + 0.8 * s, 0.3 * s]
		"atordoado": al = [0.10, 0.75, 0.0, 1.1, 1.0]
		"morre": al = [0.25 * (1.0 - k), 0.5, 0.0, 1.0, 1.0 - k]
	if ab: al[3] = maxf(al[3], 2.0 + 0.6 * sin(t * 8.0))
	var q := 1.0 if pri else 1.0 - exp(-dt * (24.0 if a == "bote" else 16.0 if a == "cospe" else 7.0)); ergue = lerpf(ergue, al[0], q); abre = lerpf(abre, al[1], q); veneno = lerpf(veneno, al[2], q); brasa = lerpf(brasa, al[3], q); treme = lerpf(treme, al[4], q); murcha = lerpf(murcha, k if a == "morre" else (0.25 if a == "atordoado" else 0.0), q); tranco = maxf(0.0, tranco - dt * 4.0); quadro += 1; bola = move_toward(bola, 1.0 if a == "bola" else 0.0, dt * 2.6); var eixo_o: Vector3 = c.get("centro", Vector3.ZERO)
	# pontos: frente erguida em pescoço de cisne se o jogo ainda não ergueu
	var h0 := Mapa.altura(c.pts[0].x, c.pts[0].z)
	for i in N: ps[i] = c.pts[i]
	var falta := maxf(0.0, 6.4 - (ps[0].y - h0)) * ergue; var fr := (ps[0] - ps[4]).normalized()
	for i in 8:
		var e := i / 7.0; var s := 1.0 - e; ps[i].y += falta * s * s * (3.0 - 2.0 * s); ps[i] -= fr * falta * 0.55 * sin(s * PI * 0.8) * s
		if i > 0: var d := ps[i] - ps[i - 1]; var mx := PASSO * 1.18; if d.length() > mx: ps[i] = ps[i - 1] + d.normalized() * lerpf(d.length(), mx, 0.7)
	if treme > 0.01: for i in N: ps[i] += Vector3(sin(t * 38.0 + i * 1.9), sin(t * 44.0 + i * 2.7) * 0.6, sin(t * 41.0 + i * 1.1)) * 0.05 * treme
	var md := ps[N / 2]; if meio != Vector3.INF: var dl := md.distance_to(meio); if dl < 6.0: andou += dl; vel = lerpf(vel, dl / maxf(dt, 0.001), 0.2)
	meio = md; var ax := pernas.multimesh; var gm := gomos.multimesh; var alc := 1.55 if manso else 3.9; var passo := 1.5 if manso else 2.4; var ant_r := Vector3.ZERO; var bs: Array[Basis] = []; bs.resize(N)
	for i in N:
		var f := ps[maxi(i - 1, 0)] - ps[mini(i + 1, N - 1)]; f = f.normalized() if f.length_squared() > 1e-6 else -global_basis.z; var up := Vector3.UP if absf(f.y) < 0.9 else (Vector3.UP + global_basis.z * 0.8).normalized(); if bola > 0.0 and a == "bola": up = up.lerp((ps[i] - eixo_o).normalized(), bola).normalized() # enrolada, o casco fica para fora
		var r := f.cross(up).normalized(); if i > 0 and r.dot(ant_r) < 0.0: r = -r
		if i > 0: r = ant_r.slerp(r, 0.65).normalized() if ant_r.dot(r) > -0.9 else r; r = (r - f * r.dot(f)).normalized()
		ant_r = r; bs[i] = Basis(r, r.cross(f), -f)
	var vira := murcha * (1.0 if a == "morre" else 0.0); var tomba := smoothstep(0.25, 0.95, murcha) * PI if a == "morre" else 0.0 # morta, vai virando de barriga para cima, da cabeça para a cauda
	if tomba > 0.0: for i in N: bs[i] = Basis(bs[i].z, tomba * smoothstep(0.0, 0.35, murcha * 1.35 - i / float(N) * 0.35)) * bs[i]
	for i in range(1, N - 1):
		var b := bs[i]; var o := ps[i]; var esp := (ps[i - 1] - ps[i + 1]).length() / (2.0 * PASSO); var cv := (-bs[i - 1].z).signed_angle_to(-bs[i + 1].z, b.y) * -0.5 / PASSO; var ar := (bs[i - 1].z.dot(b.y) - bs[i + 1].z.dot(b.y)) * 0.5 / PASSO; var ond := 1.0 + 0.03 * sin(t * 5.0 - i * 0.55); var tam := lerpf(1.0, 0.80, smoothstep(17.0, 25.0, i)) * lerpf(0.90, 1.0, smoothstep(0.0, 3.0, i)); var fogo := brasa * (0.75 + 0.25 * sin(t * 6.0 - i * 0.7)) + tranco * 1.5
		if a == "morre": fogo *= 1.0 - smoothstep(i / 26.0 * 0.85, i / 26.0 * 0.85 + 0.10, k); fogo += 2.5 * exp(-pow((k - i / 26.0 * 0.85 - 0.02) / 0.025, 2.0)); o.y -= 0.35 * vira
		gm.set_instance_transform(i - 1, Transform3D(b * Basis.from_scale(Vector3(tam, tam * ond, clampf(esp, 0.75, 1.5))), o)); gm.set_instance_custom_data(i - 1, Color(cv, ar, fogo, fposmod(i * 0.618, 1.0)))
		for l in 2:
			var s := 1.0 if l == 0 else -1.0; var q2 := o + b.x * s * (1.32 if manso else 1.45) * tam - b.y * 0.40; var fa := andou / (passo * 2.0) * TAU - i * 0.62 + (PI if l == 1 else 0.0); var fre := -b.z; var pl := fre; pl.y = 0.0; pl = pl.normalized() if pl.length_squared() > 0.01 else fre; var lat := b.x * s; lat.y = 0.0; lat = lat.normalized() if lat.length_squared() > 0.01 else b.x * s
			var mv := clampf(vel / 3.0, 0.0, 1.0); var c1 := cos(fa); var tri := asin(c1) * 2.0 / PI; var pe := o + lat * alc * tam * (1.0 - 0.45 * vira) + pl * (tri * passo * 0.5 * mv + 0.25 * sin(i * 2.1)); var ii := i * 2 + l
			if pri or (quadro + ii) % 3 == 0: chao[ii] = Mapa.altura(pe.x, pe.z)
			var lev := maxf(0.0, sin(fa)) * 0.75 * mv + 0.12; pe.y = chao[ii] + lev; var alto := q2.y - chao[ii]
			if alto > 2.4: var ar2 := smoothstep(2.4, 3.6, alto); pe = pe.lerp(q2 + b.x * s * alc * 0.85 - b.y * (0.9 + 0.5 * sin(t * 13.0 + i)) - b.z * 0.4 * sin(t * 9.0 + i * 1.3 + l), ar2)
			if bola > 0.0: pe = pe.lerp(q2 + b.x * s * 0.35 - b.y * 0.95 + b.z * 0.5, bola) # pernas recolhidas por dentro da roda
			if vira > 0.0: pe = pe.lerp(q2 + b.x * s * (0.5 + 0.3 * sin(i * 1.7 + l)) - b.y * 1.7 + b.z * 0.4 * sin(i * 2.3 + l * 1.9), smoothstep(0.25, 0.95, vira))
			if treme > 0.01: pe += b.z * sin(t * 30.0 + ii * 2.3) * 0.25 * treme
			var tl := Transform3D(b, q2); var loc := tl.affine_inverse() * pe; ax.set_instance_transform((i - 1) * 2 + l, tl); ax.set_instance_custom_data((i - 1) * 2 + l, Color(loc.x, loc.y, loc.z, fogo))
	var cm := carne.multimesh # a carne que liga um gomo ao outro, da nuca à cauda
	for i in N - 1:
		var d := ps[i] - ps[i + 1]; var l := d.length(); var z := -d / l if l > 0.01 else bs[i].z; var x := bs[i].x.lerp(bs[i + 1].x, 0.5); x = (x - z * x.dot(z)).normalized(); var tam := lerpf(1.0, 0.80, smoothstep(17.0, 25.0, i)) * lerpf(0.86, 1.0, smoothstep(0.0, 3.0, i)); var mi := (ps[i] + ps[i + 1]) * 0.5; var y := z.cross(x)
		cm.set_instance_transform(i, Transform3D(Basis(x * (1.05 if manso else 1.42) * tam, y * (0.95 if manso else 0.62) * tam * (1.0 if manso else lerpf(1.35, 1.0, smoothstep(0.0, 2.0, i))), z * (l * 0.5 + 0.75)), mi - y * (0.0 if manso else 0.06) - Vector3.UP * 0.35 * vira))
	var alvo: Vector3 = c.get("alvo", ps[0]); var bc := bs[0]; var da := (alvo - ps[0]).normalized()
	if (a == "cospe" or a == "bote" and k < 0.6) and da.dot(-bc.z) > -0.3: bc = bc.slerp(Basis.looking_at(da, Vector3.UP), 0.8 * ergue)
	elif ergue > 0.2: bc = bc.rotated(bc.x, -0.5 * ergue)
	cabeca.global_transform = Transform3D(bc.orthonormalized(), ps[0]); cauda.global_transform = Transform3D(bs[N - 1].rotated(bs[N - 1].y, 0.12 * sin(t * 2.7)), ps[N - 1])
	for i in forc.size(): var sg := 1.0 if i == 0 else -1.0; forc[i].transform = Transform3D(Basis.from_scale(Vector3(sg, 1, 1)) * Basis(Vector3.UP, -0.75 * abre + 0.10) * Basis(Vector3.RIGHT, -0.12 * abre), Vector3(sg * 0.98, -0.46, -0.55))
	var fc := brasa * (0.0 if a == "morre" and k > 0.06 else 1.0); m_c.set_shader_parameter("brasa", fc); m_f.set_shader_parameter("brasa", fc); m_f.set_shader_parameter("veneno", veneno)
	for m: ShaderMaterial in [m_g, m_c, m_f, m_p, m_ca, m_a[0], m_a[1]]: m.set_shader_parameter("tempo", t)
	for m in m_a: m.set_shader_parameter("nervo", 0.4 if a in ["atordoado", "morre"] else 1.0)
	var o2 := gomos.global_position; gomos.global_transform = Transform3D.IDENTITY; pernas.global_transform = Transform3D.IDENTITY; var cx := ps[N / 2]; carne.global_transform = Transform3D.IDENTITY; m_ca.set_shader_parameter("brasa", fc); for no: MultiMeshInstance3D in [gomos, pernas, carne]: no.custom_aabb = AABB(cx - Vector3(45, 25, 45), Vector3(90, 60, 90))
	var br := veneno * 2.6 + (1.6 if ab else 0.0); luz.visible = br > 0.05; luz.light_energy = br; luz.global_position = (cabeca.global_transform * Vector3(0, -0.4, -2.4)) if veneno > 0.3 else ps[6] + Vector3.UP * 2.0
