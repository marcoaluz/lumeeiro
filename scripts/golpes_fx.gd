class_name GolpesFx
extends Node3D
## O que se vê dos golpes especiais: o raio de sol, os trovões, os espinhos do chão, o casulo, o enxame e o pequeno sol. A regra é de Especial; aqui só se desenha.
const N_ESP := 54; const AZUL := Color(0.45, 0.62, 1.0); const AMBAR := Color(1.0, 0.55, 0.16)
var fx: Efeitos; var _feixe: Array[MeshInstance3D] = []; var _fk := [0.0, 0.0, 0.0]; var _fq: Array = [[], [], []]; var _trov: Array[Dictionary] = []; var _it := 0; var _esp: MultiMesh; var _lugar: Array = []; var _et := 99.0; var _efim := 1.2; var _vagas: MultiMesh; var _sol: MeshInstance3D; var _casulo: MeshInstance3D; var _luzes: Array[OmniLight3D] = []; var _sk := 0.0; var _ck := 0.0; var _bate := 0.0; var _aquece := 0; var _sp := Vector3.ZERO
func montar(f: Efeitos) -> void:
	fx = f; var ru := HeroiOficina.tex("ruido"); var mf := _mat("feixe", ru); var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = mf
	for i in 3: _feixe.append(_no(q))
	for i in 16: _trov.append({"n": _no(q), "t": 9.0, "d": 0.3})
	var em := MultiMesh.new(); em.transform_format = MultiMesh.TRANSFORM_3D; em.use_custom_data = true; em.mesh = _espinho(); em.mesh.surface_set_material(0, _mat("espinho", ru)); em.instance_count = N_ESP; em.visible_instance_count = 0; _esp = em; var en := MultiMeshInstance3D.new(); en.multimesh = em; en.custom_aabb = AABB(Vector3.ONE * -400, Vector3.ONE * 800); add_child(en)
	var vm := MultiMesh.new(); vm.transform_format = MultiMesh.TRANSFORM_3D; vm.use_colors = true; vm.use_custom_data = true; var vq := QuadMesh.new(); vq.size = Vector2.ONE; vq.material = HeroiOficina.mat_de("traco", "fx_traco", {}, false); vm.mesh = vq; vm.instance_count = 24; vm.visible_instance_count = 0; _vagas = vm; var vn := MultiMeshInstance3D.new(); vn.multimesh = vm; vn.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; vn.custom_aabb = en.custom_aabb; add_child(vn)
	var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 40; s.rings = 20; s.material = _mat("esfera", ru); _sol = _no(s); _casulo = _no(s); _casulo.set_instance_shader_parameter("par", Vector4(1, 0, 0, 0))
	for i in 3: var l := OmniLight3D.new(); l.shadow_enabled = false; l.omni_attenuation = 1.2; l.visible = false; add_child(l); _luzes.append(l)
func _mat(nome: String, ru: Texture2D) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/golpe_%s.gdshader" % nome); m.set_shader_parameter("ruido", ru); return m
func _no(m: Mesh) -> MeshInstance3D: var i := MeshInstance3D.new(); i.mesh = m; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(Vector3.ONE * -200, Vector3.ONE * 400); i.visible = false; add_child(i); return i
## um espinho curvo de seis lados, de um metro, com a base no chão
func _espinho() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var an := 9; var la := 7; var pt := func(i: int, k: int) -> Vector3: var y := i / float(an); var r := 0.17 * pow(1.0 - y, 0.85) * (1.0 + 0.10 * sin(y * 17.0)) + 0.002; var a := k * TAU / la + y * 0.6; return Vector3(cos(a) * r + 0.20 * y * y, y, sin(a) * r)
	for i in an: for k in la: for q: Array in [[i, k], [i + 1, k], [i + 1, k + 1], [i, k], [i + 1, k + 1], [i, k + 1]]: st.set_smooth_group(0 if i % 3 != 2 else 1); st.add_vertex(pt.call(q[0], q[1]))
	st.generate_normals(); return st.commit()
func _raio(de: Vector3, ate: Vector3, larg: float, dur: float, forca := 1.0) -> void:
	var b := _trov[_it]; _it = (_it + 1) % _trov.size(); b.t = 0.0; b.d = dur; b["l"] = larg; b["f"] = forca; var n: MeshInstance3D = b.n; n.set_instance_shader_parameter("de", Vector4(de.x, de.y, de.z, randf())); n.set_instance_shader_parameter("ate", Vector4(ate.x, ate.y, ate.z, 0)); n.set_instance_shader_parameter("par", Vector4(larg, forca, 0, 1)); n.visible = true
## o que aconteceu na regra
func evento(nome: String, p: Vector3, d: Vector3, v: float) -> void:
	match nome:
		"trovao":
			var ceu := v >= 1.0; _raio(p + d, p, 7.0 if ceu else 4.4, 0.42 if ceu else 0.34, 1.25); _raio(p + d, p, 4.5 if ceu else 3.0, 0.24, 0.8); fx._clarao(p, Color(0.62, 0.74, 1.0), 6.0 if ceu else 3.6, 0.24); fx._clarao(p, AZUL, 4.4, 0.34, 1.0, 0.6); fx._acende(p, AZUL, 11.0 if ceu else 7.0, 18.0, 0.30); fx._rajada("faisca", p, Vector3.UP, Color(0.75, 1.0, 1.9), 0.7, 1.1, 1.0, 120)
			for i in 2: _raio(p, p + Vector3(randf_range(-1, 1), randf_range(-0.6, 1), randf_range(-1, 1)).normalized() * randf_range(1.6, 3.2), 1.6, 0.26, 0.7)
		"especial_raio": fx._clarao(p + d * 0.9, Color(1.0, 0.80, 0.42), 2.6, 0.30, 1.0, 0.7)
		"especial_trovao": fx._clarao(p, AZUL, 3.6, 0.30, 1.0, 0.6); fx._acende(p, AZUL, 6.0, 14.0, 0.35); for i in 3: _raio(p, p + Vector3(randf_range(-1, 1), randf_range(-0.4, 1), randf_range(-1, 1)).normalized() * 2.2, 1.5, 0.28, 0.8)
		"especial_abalo", "especial_abre":
			var c := Noite.chao(Vector2(p.x, p.z)); fx._nova(p, 17.0 if nome == "especial_abalo" else 11.0, 0.62, 0.55); if p.y - c.y < 16.0: fx.solta("golpe_chao", c, Vector3.UP, 1.7)
		"especial_enxame": fx._clarao(p, Color(0.85, 1.0, 0.40), 3.6, 0.40, 1.0, 0.7); fx._rajada("mote", p, Vector3.UP, Color(1.2, 1.1, 0.30), 0.8, 1.1, 1.0)
		"especial_vaga": fx._clarao(p, Color(0.90, 1.0, 0.45), 1.9, 0.18); fx._rajada("mote", p, Vector3.UP, Color(1.2, 1.1, 0.30), 0.25, 0.9, 0.8); fx._acende(p, Color(0.9, 1.0, 0.45), 3.0, 8.0, 0.16)
		"especial_vaga_some": fx._rajada("mote", p, Vector3.UP, Color(1.0, 0.9, 0.30), 0.18, 0.5, 0.6)
		"especial_sol_fim": fx.solta("brasa_explode", p, Vector3.UP, 1.6); fx._nova(p, 12.0, 0.7, 0.8)
		"especial_pronto": fx._clarao(p, Color(1.0, 0.86, 0.55), 2.4, 0.5, 2.0, 0.8); fx._rajada("mote", p, Vector3.UP, Color(1.3, 0.9, 0.4), 0.3, 0.7, 0.8)
## planta os espinhos em volta: do centro para fora, cada um no chão que existe ali
func planta(c: Vector3, r: float, dura: float) -> void:
	_lugar.clear(); _et = 0.0; _efim = dura
	for i in N_ESP:
		var k := sqrt((i + 0.7) / N_ESP); var a := i * 2.39996; var p := Noite.chao(Vector2(c.x + cos(a) * r * k, c.z + sin(a) * r * k)); if absf(p.y - c.y) > 7.0: continue
		var fora := Vector3(cos(a), 0, sin(a)); var s := randf(); var y := (Vector3.UP + fora * (0.25 + 0.55 * k)).normalized(); var x := y.cross(Vector3.FORWARD if absf(y.z) < 0.9 else Vector3.RIGHT).normalized(); var b := Basis(x, y, x.cross(y)).rotated(y, s * TAU); var al := lerpf(1.7, 4.2, randf()) * (1.15 - 0.45 * k)
		_lugar.append([Transform3D(b.scaled_local(Vector3(al * 0.75, al, al * 0.75)), p - y * 0.15), k * 0.34 + s * 0.05, s])
func apaga() -> void:
	_lugar.clear(); _esp.visible_instance_count = 0; _vagas.visible_instance_count = 0; _sk = 0.0; _ck = 0.0; _sol.visible = false; _casulo.visible = false; _fk = [0.0, 0.0, 0.0]
	for m in _feixe: m.visible = false
	for b in _trov: b.t = 9.0; (b.n as Node3D).visible = false
	for l in _luzes: l.visible = false; l.light_energy = 0.0
## ponta: a ponta do chifre, no mundo. p: onde o herói está desenhado
func mostrar(g: Especial, p: Vector3, ponta: Vector3, dt: float) -> void:
	if _aquece < 5: _aquecer()
	for b in _trov: if b.t < 1.0: b.t += dt / float(b.d); var n: MeshInstance3D = b.n; n.visible = b.t < 1.0; n.set_instance_shader_parameter("par", Vector4(b.l, b.f, clampf(b.t, 0, 1), 1))
	# o raio de sol: some afinando, nunca de um quadro para o outro
	_bate -= dt; var luz := 0
	for i in 3:
		var vivo := i < g.feixes.size(); _fk[i] = move_toward(_fk[i], 1.0 if vivo else 0.0, dt * (14.0 if vivo else 6.0)); var m := _feixe[i]; m.visible = _fk[i] > 0.01
		if vivo: _fq[i] = [ponta, g.feixes[i][1]]
		if not m.visible: continue
		var k: float = _fk[i]; var a: Vector3 = ponta; var z: Vector3 = _fq[i][1]; var agulha: bool = g.vivo.get("via", "") == "agulha"; m.set_instance_shader_parameter("de", Vector4(a.x, a.y, a.z, i * 0.37)); m.set_instance_shader_parameter("ate", Vector4(z.x, z.y, z.z, 0)); m.set_instance_shader_parameter("par", Vector4((1.9 if agulha else (2.4 if g.feixes.size() == 3 else 3.6)) * (0.3 + 0.7 * k), (1.35 if agulha else 1.0) * k, 0, 0))
		if vivo and _bate <= 0.0: var d := (a - z).normalized(); fx._clarao(z + d * 0.4, Color(1.0, 0.72, 0.34), 3.2, 0.16); fx._rajada("faisca", z + d * 0.3, d, Color(1.7, 0.95, 0.4), 0.35, 1.0, 1.0, 70); fx._clarao(a, Color(1.0, 0.85, 0.5), 1.5, 0.12, 1.0)
		if i == 0 or g.feixes.size() == 3 and i == 1: _acende(0, z.lerp(a, 0.06), AMBAR, 9.0 * k, 16.0); _acende(1, a, AMBAR, 5.0 * k, 11.0); luz = 2
	if _bate <= 0.0: _bate = 0.07
	# espinhos: brotam na passagem da onda e voltam para a terra
	if _et < _efim + 1.2:
		_et += dt; var q := 0
		for e: Array in _lugar:
			var s := clampf((_et - e[1]) / 0.16, 0.0, 1.0); s = 1.0 - pow(1.0 - s, 3.0); s *= 1.0 + 0.10 * sin(clampf((_et - e[1]) / 0.4, 0, 1) * PI); s *= 1.0 - smoothstep(0.0, 0.7, _et - _efim - e[1] * 0.6)
			if s < 0.02: continue
			var t: Transform3D = e[0]; _esp.set_instance_transform(q, Transform3D(t.basis.scaled_local(Vector3(0.4 + 0.6 * s, s, 0.4 + 0.6 * s)), t.origin)); _esp.set_instance_custom_data(q, Color(exp(-maxf(0.0, _et - e[1]) * 1.6) * 1.4 + 0.35, e[2], 0, 0)); q += 1
		_esp.visible_instance_count = q
	# vaga-lumes
	var nv := 0; var meio := Vector3.ZERO
	for v in g.vagas:
		if nv > 22: break
		var pos: Vector3 = v.pos; var vel: Vector3 = v.vel; var l := maxf(vel.length(), 0.01); var z := vel / l; var x := z.cross(Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT).normalized(); var bs := Basis(x, x.cross(z), -z); var s := fposmod(float(v.id) * 0.618, 1.0); var cr := smoothstep(0.0, 0.25, float(v.t))
		_vagas.set_instance_transform(nv, Transform3D(bs, pos)); _vagas.set_instance_color(nv, Color(0.90, 1.0, 0.34, 1.0 * cr)); _vagas.set_instance_custom_data(nv, Color(0.42 * cr, 0, 1, s)); nv += 1; _vagas.set_instance_transform(nv, Transform3D(bs, pos)); _vagas.set_instance_color(nv, Color(1.0, 0.85, 0.25, 0.9 * cr)); _vagas.set_instance_custom_data(nv, Color(0.09, clampf(l * 0.07, 0.1, 2.4), 0, s)); nv += 1; meio += pos
	_vagas.visible_instance_count = nv; if nv > 0: _acende(0, meio / (nv / 2.0), Color(0.9, 1.0, 0.45), 3.2, 12.0); luz = maxi(luz, 1)
	# o pequeno sol
	_sk = move_toward(_sk, 0.0 if g.sol.is_empty() else 1.0, dt * (3.4 if g.sol.is_empty() else 2.6)); _sol.visible = _sk > 0.01; if not g.sol.is_empty(): _sp = _sp.lerp(g.sol.pos, 1.0 if _sk < 0.1 else 0.5)
	if _sol.visible: var k := smoothstep(0.0, 1.0, _sk); _sol.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * (0.2 + 2.9 * k)), _sp); _sol.set_instance_shader_parameter("par", Vector4(0, k, [1.3, 1.3, 3.2, 1.0, 2.4, 1.2][clampi(Mapa.mundo, 0, 5)], 0)); if randf() < dt * 9.0: fx._clarao(_sp, Color(0.60, 0.30, 0.08), 7.0, 0.35, 0.0, 0.2); fx._rajada("mote", _sp, Vector3.UP, Color(1.3, 0.7, 0.2), 0.3, 1.6, 1.2)
	if _sol.visible: _acende(2, _sp, AMBAR, 5.0 * _sk, 24.0)
	# o casulo
	_ck = move_toward(_ck, 1.0 if g.casulo > 0.0 else 0.0, dt * 4.0); _casulo.visible = _ck > 0.01
	if _casulo.visible: _casulo.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * lerpf(2.6, 1.55, smoothstep(0, 1, _ck))), p); _casulo.set_instance_shader_parameter("par", Vector4(1, 0.8 * _ck, _golpe_c, 0)); _golpe_c = maxf(0.0, _golpe_c - dt * 4.0)
	for i in 3: var l := _luzes[i]; l.light_energy = lerpf(l.light_energy, _lq[i], 1.0 - exp(-dt * 16.0)); l.visible = l.light_energy > 0.03; _lq[i] = 0.0 # a luz sobe e desce, nunca liga de estalo
var _golpe_c := 0.0; var _lq := [0.0, 0.0, 0.0]
## o casulo levou um golpe: acende
func sente() -> void: _golpe_c = 1.0
func _acende(i: int, p: Vector3, c: Color, e: float, r: float) -> void: var l := _luzes[i]; l.global_position = p; l.light_color = c; l.omni_range = r; _lq[i] = e
## os primeiros quadros desenham tudo, minúsculo, na frente da câmera: a placa compila antes do primeiro golpe
func _aquecer() -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	_aquece += 1; var p := cam.global_transform * Vector3(0, 0, -4.0); var on := _aquece < 5
	if on: _esp.set_instance_transform(0, Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.0005), p)); _esp.visible_instance_count = 1; _sol.visible = true; _sol.global_transform = Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.0005), p); _raio(p, p + Vector3(0.001, 0, 0), 0.001, 0.05, 0.01)
	else: _esp.visible_instance_count = 0
