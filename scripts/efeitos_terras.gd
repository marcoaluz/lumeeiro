class_name EfeitosTerras
extends Node3D
## Efeitos das quatro terras: água, som, terra, pétalas, teia, raio, pó, pólen, enxame, mortes novas, projéteis novos e marcas de aviso.
## Quem usa é Efeitos (solta, projeteis, marcas); aqui também nada nasce durante o jogo: tudo é criado em montar() e reaproveitado.
const NOVOS := ["jato", "teia", "po", "ferrao"]; const TIPOS_MARCA := {"sombra": 0, "raio": 1, "bolha": 2, "queda": 3}
const AGUA := Color(0.62, 0.88, 0.88); const SEDA := Color(0.86, 0.92, 1.0); const OURO := Color(1.0, 0.72, 0.16); const LILAS := Color(0.70, 0.66, 0.86); const ELETRICO := Color(0.62, 0.68, 1.0)
var fx: Efeitos; var _coroas: Array = []; var _raios: Array = []; var _teias: Array = []; var _sons: Array = []; var _enxames: Array = []; var _aneis: Array = []; var _tufos: Array = []; var _mm := {}; var _rastro: GPUParticles3D; var _pingo := 0.0; var _tq := 0.0
static func _mat(nome: String, par := {}) -> ShaderMaterial:
	var O := HeroiOficina; var ch := "fx_terras_" + nome + str(par.get("forma", ""))
	if not O._k.has(ch):
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/terras_%s.gdshader" % nome); O._k[ch] = m; m.set_shader_parameter("ruido", O.tex("ruido")); for k: String in par: m.set_shader_parameter(k, par[k])
	return O._k[ch]
func montar(dono: Efeitos) -> void:
	fx = dono; var P := ParticleProcessMaterial; var cur := Efeitos._curva; var some := Efeitos.rampa([Color(1, 1, 1, 1), Color(1, 1, 1, 1), Color(1, 1, 1, 0)], [0.0, 0.65, 1.0])
	var asa_t: Texture2D = load("res://assets/texturas/bicho_asa_libelula.png")
	fx._sistema("gota", 7, 46, 1.5, func(m: ParticleProcessMaterial) -> void: m.spread = 32; m.initial_velocity_min = 4; m.initial_velocity_max = 13; m.gravity = Vector3(0, -15, 0); m.scale_min = 0.35; m.scale_max = 1.6; m.scale_curve = cur.call([Vector2(0, 0.7), Vector2(0.2, 1), Vector2(1, 0.25)]); m.emission_shape = P.EMISSION_SHAPE_RING; m.emission_ring_axis = Vector3.UP; m.emission_ring_radius = 0.9; m.emission_ring_inner_radius = 0.2; m.emission_ring_height = 0.1, _bolinha(Vector3(0.055, 0.10, 0.055), "part", {"forma": 0}), GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY)
	fx._sistema("torrao", 4, 32, 1.7, func(m: ParticleProcessMaterial) -> void: m.spread = 38; m.initial_velocity_min = 4; m.initial_velocity_max = 15; m.gravity = Vector3(0, -17, 0); m.scale_min = 0.25; m.scale_max = 1.7; m.scale_curve = cur.call([Vector2(0, 1), Vector2(0.8, 1), Vector2(1, 0)]); m.emission_shape = P.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.7, _torrao(), GPUParticles3D.TRANSFORM_ALIGN_DISABLED)
	fx._sistema("petala", 5, 54, 3.2, func(m: ParticleProcessMaterial) -> void: m.spread = 75; m.initial_velocity_min = 3; m.initial_velocity_max = 13; m.gravity = Vector3(0, -1.7, 0); m.damping_min = 3.5; m.damping_max = 7; m.scale_min = 0.5; m.scale_max = 1.3; m.color_ramp = some; m.turbulence_enabled = true; m.turbulence_noise_strength = 1.4; m.turbulence_noise_scale = 2.2; m.emission_shape = P.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.6; m.color_initial_ramp = Efeitos.rampa([Color(1.0, 0.16, 0.30), Color(1.0, 0.92, 0.84), Color(1.0, 0.62, 0.05), Color(0.95, 0.22, 0.06), Color(0.58, 0.30, 1.0)], [0.0, 0.25, 0.5, 0.75, 1.0]), _petala(0.46, 0.66), GPUParticles3D.TRANSFORM_ALIGN_DISABLED)
	fx._sistema("caco", 10, 9, 1.8, func(m: ParticleProcessMaterial) -> void: m.spread = 180; m.initial_velocity_min = 1.2; m.initial_velocity_max = 5.5; m.gravity = Vector3(0, -2.2, 0); m.damping_min = 2; m.damping_max = 4; m.scale_min = 0.5; m.scale_max = 1.4; m.color_ramp = some; m.turbulence_enabled = true; m.turbulence_noise_strength = 1.0; m.turbulence_noise_scale = 2.0; m.emission_shape = P.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.35, _quadro(Vector2(0.34, 0.62), _mat("part", {"forma": 3, "nervura": asa_t})), GPUParticles3D.TRANSFORM_ALIGN_DISABLED)
	fx._sistema("fiapo", 8, 24, 1.7, func(m: ParticleProcessMaterial) -> void: m.spread = 180; m.initial_velocity_min = 1; m.initial_velocity_max = 6.5; m.gravity = Vector3(0, -1.2, 0); m.damping_min = 3; m.damping_max = 6; m.scale_min = 0.4; m.scale_max = 1.5; m.color_ramp = some; m.turbulence_enabled = true; m.turbulence_noise_strength = 1.6; m.turbulence_noise_scale = 1.8; m.emission_shape = P.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.3, _fita(), GPUParticles3D.TRANSFORM_ALIGN_DISABLED)
	fx._sistema("grao", 9, 42, 2.0, func(m: ParticleProcessMaterial) -> void: m.spread = 180; m.initial_velocity_min = 0.4; m.initial_velocity_max = 5; m.gravity = Vector3(0, 0.25, 0); m.damping_min = 2.5; m.damping_max = 5; m.scale_min = 0.25; m.scale_max = 1.2; m.color_ramp = some; m.turbulence_enabled = true; m.turbulence_noise_strength = 1.1; m.turbulence_noise_scale = 1.6; m.emission_shape = P.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.4; m.scale_curve = cur.call([Vector2(0, 0.3), Vector2(0.1, 1), Vector2(1, 0.2)]), _quadro(Vector2.ONE * 0.12, _mat("part", {"forma": 5})), GPUParticles3D.TRANSFORM_ALIGN_DISABLED)
	for nome: String in ["gota", "torrao", "petala", "grao"]: for g: GPUParticles3D in fx._part[nome]: g.visibility_aabb = AABB(Vector3.ONE * -30, Vector3.ONE * 60)
	var cm := _lencol(); for i in 8: _coroas.append({"n": _no(cm, _mat("coroa"), 24.0), "t": 1.0, "d": 1.0, "r": 1.0, "h": 1.0, "m": 0.0, "s": 0.0})
	var qr := QuadMesh.new(); qr.size = Vector2.ONE; qr.subdivide_depth = 1; for i in 4: var n := _no(qr, _mat("raio"), 80.0); n.custom_aabb = AABB(Vector3(-20, -2, -20), Vector3(40, 90, 40)); _raios.append({"n": n, "t": 1.0, "d": 0.6, "h": 60.0, "l": 14.0, "s": 0.0})
	var qt := PlaneMesh.new(); qt.size = Vector2(2, 2); qt.orientation = PlaneMesh.FACE_Z; qt.subdivide_width = 14; qt.subdivide_depth = 14; for i in 8: _teias.append({"n": _no(qt, _mat("teia"), 6.0), "t": 9.0, "d": 1.8, "r": 2.0, "s": 0.0})
	var es := SphereMesh.new(); es.radius = 1.0; es.height = 2.0; es.radial_segments = 48; es.rings = 24; for i in 4: _sons.append({"n": _no(es, _mat("som"), 60.0), "t": 1.0, "d": 1.0, "r": 20.0, "f": 1.0, "s": 0.0})
	var rg := RandomNumberGenerator.new(); rg.seed = 5; var vq := QuadMesh.new(); vq.size = Vector2.ONE
	for i in 2:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = vq; mm.instance_count = 150
		for k in 150: mm.set_instance_transform(k, Transform3D.IDENTITY); mm.set_instance_custom_data(k, Color(rg.randf(), rg.randf(), rg.randf(), rg.randf()))
		var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = _mat("vagalumes"); n.custom_aabb = AABB(Vector3.ONE * -60, Vector3.ONE * 130); n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = false; add_child(n); _enxames.append({"n": n, "t": 99.0, "d": 7.0, "a": 6.0, "h": 30.0, "l": _luz()})
	var pq := PlaneMesh.new(); pq.size = Vector2(2, 2); _lote("anel", pq, _mat("anel"), 30); var bo := SphereMesh.new(); bo.radius = 1; bo.height = 2; bo.radial_segments = 28; bo.rings = 16; _lote("proj", bo, _mat("projetil"), 90); var nm := _mat("nuvem", {"puf": HeroiOficina.tex("fumaca")}); _lote("po", vq, nm, 160); _lote("tufo", vq, nm, 120)
	var cx := BoxMesh.new(); cx.size = Vector3.ONE * 2.0; _lote("marca", cx, _mat("marca"), 24); var cl := CylinderMesh.new(); cl.top_radius = 1; cl.bottom_radius = 1; cl.height = 1; cl.cap_top = false; cl.cap_bottom = false; cl.radial_segments = 56; cl.rings = 3; _lote("cortina", cl, _mat("cortina"), 24)
	_rastro = GPUParticles3D.new(); _rastro.amount = 260; _rastro.lifetime = 0.9; _rastro.emitting = false; _rastro.local_coords = false; var pm := ParticleProcessMaterial.new(); pm.gravity = Vector3(0, -5, 0); pm.damping_min = 1; pm.damping_max = 2; pm.scale_min = 0.6; pm.scale_max = 1.8; pm.color_ramp = some; _rastro.process_material = pm; _rastro.draw_pass_1 = _quadro(Vector2.ONE * 0.13, _mat("part", {"forma": 5})); _rastro.visibility_aabb = AABB(Vector3.ONE * -600, Vector3.ONE * 1200); _rastro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_rastro)
func _no(m: Mesh, mat: Material, folga: float) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m; n.material_override = mat; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = folga; n.visible = false; add_child(n); return n
func _luz() -> OmniLight3D: var l := OmniLight3D.new(); l.shadow_enabled = false; l.visible = false; l.light_color = Color(0.85, 1.0, 0.42); l.omni_range = 26; add_child(l); return l
func _lote(nome: String, m: Mesh, mat: Material, n: int) -> void: var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = m; mm.instance_count = n; mm.visible_instance_count = 0; var i := MultiMeshInstance3D.new(); i.multimesh = mm; i.material_override = mat; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; i.custom_aabb = AABB(Vector3.ONE * -600, Vector3.ONE * 1200); add_child(i); _mm[nome] = mm
func _quadro(t: Vector2, m: Material) -> QuadMesh: var q := QuadMesh.new(); q.size = t; q.material = m; return q
func _bolinha(r: Vector3, sh: String, par: Dictionary) -> ArrayMesh:
	var s := SphereMesh.new(); s.radius = 1; s.height = 2; s.radial_segments = 8; s.rings = 5; var st := SurfaceTool.new(); st.append_from(s, 0, Transform3D(Basis.from_scale(r), Vector3.ZERO)); st.set_material(_mat(sh, par)); return st.commit()
func _torrao() -> ArrayMesh:
	var s := SphereMesh.new(); s.radius = 0.16; s.height = 0.32; s.radial_segments = 9; s.rings = 5; var a := s.surface_get_arrays(0); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; for i in v.size(): var p := v[i] * 14.0; v[i] *= 0.72 + 0.42 * absf(sin(p.x * 1.7 + 0.4) * cos(p.y * 1.3) + 0.5 * sin(p.z * 2.1))
	a[Mesh.ARRAY_VERTEX] = v; var m := ArrayMesh.new(); m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a); var st := SurfaceTool.new(); st.create_from(m, 0); st.generate_normals(); st.set_material(_mat("part", {"forma": 1})); return st.commit()
func _petala(l: float, c: float) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for i in 5: for j in 7: var u := i / 4.0; var v := j / 6.0; st.set_uv(Vector2(u, v)); st.add_vertex(Vector3((u - 0.5) * l, (v - 0.5) * c, 0.10 * l * (4.0 * (u - 0.5) * (u - 0.5) + 2.0 * (v - 0.5) * (v - 0.5))))
	for i in 4: for j in 6: var q := i * 7 + j; for k: int in [q, q + 7, q + 1, q + 1, q + 7, q + 8]: st.add_index(k)
	st.generate_normals(); st.set_material(_mat("part", {"forma": 2})); return st.commit()
func _fita() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); for j in 9: for i in 2: st.set_uv(Vector2(i, j / 8.0)); st.set_normal(Vector3.BACK); st.add_vertex(Vector3((i - 0.5) * 0.018, (j / 8.0 - 0.5) * 0.9, 0))
	for j in 8: var q := j * 2; for k: int in [q, q + 1, q + 2, q + 2, q + 1, q + 3]: st.add_index(k)
	st.set_material(_mat("part", {"forma": 4})); return st.commit()
func _lencol() -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var nu := 132; var nv := 14
	for i in nu + 1: for j in nv + 1: var a := TAU * i / nu; st.set_uv(Vector2(float(i) / nu, float(j) / nv)); st.set_normal(Vector3.UP); st.add_vertex(Vector3(cos(a), float(j) / nv, sin(a)))
	for i in nu: for j in nv: var q := i * (nv + 1) + j; for k: int in [q, q + nv + 1, q + 1, q + 1, q + nv + 1, q + nv + 2]: st.add_index(k)
	return st.commit()
# ---------- quem estiver mais adiantado é reaproveitado
func _vaga(l: Array) -> Dictionary:
	var b: Dictionary = l[0]; for x: Dictionary in l: if float(x.t) / float(x.d) > float(b.t) / float(b.d): b = x
	return b
func _coroa(pos: Vector3, r: float, h: float, dur: float, modo := 0.0) -> void: var b := _vaga(_coroas); b.t = 0.0; b.d = dur; b.r = r; b.h = h; b.m = modo; b.s = randf(); var n: MeshInstance3D = b.n; n.global_transform = Transform3D(Basis.IDENTITY, pos); n.set_instance_shader_parameter("modo", modo); n.visible = true; _pinta_coroa(b)
func _pinta_coroa(b: Dictionary) -> void: (b.n as MeshInstance3D).set_instance_shader_parameter("par", Vector4(clampf(b.t / b.d, 0, 1), b.r, b.h, b.s))
func _anel(pos: Vector3, r: float, dur: float, forma := 0.0, forca := 1.0) -> void:
	if _aneis.size() >= 30: _aneis.pop_front()
	_aneis.append({"p": pos, "r": r, "t": 0.0, "d": dur, "m": forma, "f": forca, "s": randf()})
func _tufo(pos: Vector3, vel: Vector3, cor: Color, de: float, ate: float, dur: float) -> void:
	if _tufos.size() >= 120: _tufos.pop_front()
	_tufos.append({"p": pos, "v": vel, "c": cor, "a": de, "b": ate, "t": 0.0, "d": dur, "s": randf(), "i": randi() % 4})
func _bafo(pos: Vector3, cor: Color, n: int, r: float, dur: float, sobe := 0.0) -> void:
	for i in n: var d := Vector3(randfn(0, 1), randfn(0, 0.6), randfn(0, 1)).normalized(); _tufo(pos + d * r * 0.25, d * r * randf_range(0.5, 1.3) / dur * 2.0 + Vector3.UP * sobe, cor, r * 0.55, r * randf_range(1.1, 1.7), dur * randf_range(0.7, 1.15))
func _teia(pos: Vector3, d: Vector3, r: float, dur: float) -> void: var b := _vaga(_teias); b.t = 0.0; b.d = dur; b.r = r; b.s = randf(); var n: MeshInstance3D = b.n; n.global_transform = Transform3D(Basis.looking_at(-d, Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT), pos + d * 0.06); n.visible = true; n.set_instance_shader_parameter("par", Vector4(0, r, b.s, 0))
func _raio(pos: Vector3, h: float, l: float, dur: float) -> void: var b := _vaga(_raios); b.t = 0.0; b.d = dur; b.h = h; b.l = l; b.s = randf(); var n: MeshInstance3D = b.n; n.global_position = pos; n.visible = true; n.set_instance_shader_parameter("par", Vector4(0, h, l, b.s))
## devolve true se o efeito é daqui
func solta(nome: String, pos: Vector3, d: Vector3, forca: float) -> bool:
	var f := clampf(forca, 0.25, 6.0); var q := sqrt(f); var U := Vector3.UP
	match nome:
		"respingo": # raio da coroa perto de 3 x força
			_coroa(pos, 1.85 * f, 2.5 * f, 1.0 * q); _coroa(pos, 1.0 * f, 1.5 * f, 0.7 * q); _coroa(pos, 1.35 * f, 4.3 * f, 1.45 * q, 1.0); _anel(pos + U * 0.05, 6.5 * f, 2.1 * q); _anel(pos + U * 0.07, 3.6 * f, 1.3 * q, 0.0, 0.8); fx._rajada("gota", pos, U, AGUA, 1.0, 0.95 * q, 1.15 * q, 30); fx._rajada("gota", pos, U, Color(0.9, 1, 1), 1.0, 0.7 * q, 0.75 * q, 55); fx._rajada("gota", pos, U, Color(0.9, 1, 1), 1.0, 1.15 * q, 0.55 * q, 24); _bafo(pos + U * 0.7 * f, Color(0.66, 0.80, 0.80, 0.20), 6, 1.6 * f, 1.3 * q, 1.4); fx._rajada("fumo", pos + U * 0.6 * f, U, Color(0.55, 0.70, 0.70, 0.30), 0.8, 1.3 * q, 1.5 * f, 70)
			if f > 1.6: fx._rajada("gota", pos, U, AGUA, 1.0, 1.25 * q, 1.7 * q, 18)
		"gotejo": _anel(pos + U * 0.04, 1.5 * f, 0.85, 0.0, 0.75); if _pingo <= 0.0: _pingo = 0.10; fx._rajada("gota", pos, (U + d * 0.5).normalized() if d.y < 0.9 else U, AGUA, 0.32, 0.42, 0.55, 34)
		"coaxo": var b := _vaga(_sons); b.t = 0.0; b.r = maxf(forca, 2.0); b.d = 0.55 + b.r * 0.018; b.s = randf(); (b.n as Node3D).global_position = pos; (b.n as Node3D).visible = true; _pinta_som(b); fx._clarao(pos + U * 1.5, Color(0.55, 1.0, 0.25), minf(b.r * 0.35, 9.0), 0.28, 0.0)
		"terra": _coroa(pos - U * 0.1, 1.5 * f, 2.0 * f, 0.9 * q, 2.0); _anel(pos + U * 0.08, 5.5 * f, 1.1 * q, 2.0); fx._rajada("torrao", pos, U, Color(0.20, 0.125, 0.07), 1.0, 0.95 * q, 1.1 * q, 36); fx._rajada("torrao", pos, U, Color(0.13, 0.085, 0.05), 1.0, 0.65 * q, 1.7 * q, 55); _bafo(pos + U * 0.8 * f, Color(0.40, 0.30, 0.20, 0.42), 9, 1.9 * f, 1.6 * q, 1.2)
		"petalas": fx._rajada("petala", pos, d, Color(1, 1, 1), 1.0, f, 0.9 * q); fx._rajada("petala", pos, d, Color(1, 1, 1), 0.7, 0.6 * f, 0.6 * q, 120); fx._rajada("grao", pos, U, Color(1.0, 0.80, 0.25), 0.6, 0.8 * q, 0.8)
		"teia_rompe": fx._rajada("fiapo", pos, d, SEDA, 1.0, 1.1 * q, 1.5 * q); fx._rajada("fiapo", pos, d, SEDA, 0.8, 0.6 * q, 1.0 * q); fx._rajada("grao", pos, d, Color(0.85, 0.93, 1.0), 0.5, 0.8 * q, 0.45); fx._clarao(pos, Color(0.6, 0.75, 1.0, 0.6), 1.8 * f, 0.18, 2.0, 0.7)
		"teia_gruda": _teia(pos, d, 1.5 * f, 2.4); fx._rajada("fiapo", pos + d * 0.2, d, SEDA, 0.55, 0.7 * q, 0.9 * q, 70); fx._clarao(pos + d * 0.2, Color(0.7, 0.85, 1.0, 0.7), 1.7 * f, 0.14, 0.0)
		"raio_cai": _raio(pos, 66.0, 18.0, 0.62); fx._clarao(pos + U * 1.2, Color(0.62, 0.68, 1.0, 1.6), 12.0 * f, 0.26); fx._clarao(pos + U * 0.2, Color(0.75, 0.80, 1.0), 9.0 * f, 0.40, 2.0, 0.85, U); fx._acende(pos + U * 4.0, Color(0.66, 0.72, 1.0), 30.0, 15.0, 0.45); _anel(pos + U * 0.10, 6.5 * f, 1.0, 1.0, 1.0); fx._rajada("faisca", pos + U * 0.3, U, Color(0.9, 1.0, 2.0), 1.0, 1.5 * q, 1.7 * q, 80); fx._rajada("faisca", pos + U * 0.3, U, Color(1.6, 1.7, 2.2), 1.0, 0.9, 1.1, 100); fx._rajada("mote", pos + U * 0.5, U, Color(0.7, 0.8, 1.8), 1.0, 1.6, 1.6); fx._rajada("fumo", pos + U * 0.4, U, Color(0.20, 0.21, 0.27, 0.5), 0.8, 1.5, 1.7 * f)
		"po_nuvem": _bafo(pos, Color(LILAS.r, LILAS.g, LILAS.b, 0.34), 15, 2.4 * f, 2.6, 0.15); fx._rajada("grao", pos, U, Color(0.90, 0.86, 1.0), 1.0, 1.2 * f, 0.55); fx._rajada("mote", pos, U, Color(0.55, 0.5, 0.9), 0.7, 1.3 * f, 0.9)
		"polen": _bafo(pos, Color(1.0, 0.74, 0.22, 0.28), 6, 0.9 * f, 1.3, 0.4); fx._rajada("grao", pos, U, Color(1.0, 0.76, 0.16), 1.0, 0.9 * q, 0.9 * q); fx._rajada("mote", pos, U, Color(1.2, 0.70, 0.16), 0.7, 0.9 * q, 1.0)
		"vagalumes": var b := _vaga(_enxames); b.t = 0.0; b.a = 5.5 * f; b.h = 26.0 * minf(f, 1.8); b.d = 7.5; (b.n as Node3D).global_position = pos; (b.n as Node3D).visible = true; (b.n as MultiMeshInstance3D).set_instance_shader_parameter("par", Vector4(0, b.a, b.h, b.d)); (b.n as MultiMeshInstance3D).multimesh.visible_instance_count = int(clampf(130.0 * f, 30, 150)) if fx._q > 0 else 50; fx._clarao(pos, Color(0.85, 1.0, 0.35), 5.0 * f, 0.7, 0.0, 0.7)
		"morte_libelula": fx._clarao(pos, Color(0.35, 0.95, 1.0), 3.4, 0.24); fx._acende(pos, Color(0.4, 0.95, 1.0), 4, 11, 0.3); fx._rajada("caco", pos, d, Color(0.72, 0.95, 1.0), 1.0, 1.2, 1.7); fx._rajada("caco", pos, U, Color(0.60, 0.92, 0.95), 1.0, 0.8, 1.2); fx._rajada("lasca", pos, d, Color(0.35, 1, 0.4), 1.0, 1.0, 1.2, 180); fx._rajada("mote", pos, U, Color(0.25, 1.0, 1.2), 0.9, 1.1, 1.1); fx._rajada("grao", pos, U, Color(0.35, 0.90, 0.95), 0.5, 0.9, 0.7)
		"morte_barata": fx._clarao(pos, Color(1.0, 0.55, 0.20), 3.2, 0.22); fx._acende(pos, Color(1.0, 0.6, 0.3), 4, 10, 0.28); fx._rajada("lasca", pos, d, Color(0.42, 0.24, 0.10), 1.0, 1.1, 2.2, 180); fx._rajada("caco", pos, d, Color(0.55, 0.34, 0.16), 0.9, 1.0, 1.4); fx._rajada("gota", pos, U, AGUA, 1.0, 0.55, 0.9, 120); fx._rajada("fumo", pos, d, Color(0.20, 0.15, 0.11, 0.55), 0.9, 1.1, 1.3); fx._rajada("mote", pos, U, Color(1, 0.46, 0.1), 0.5, 1.0, 1.0)
		"morte_gafanhoto": fx._clarao(pos, Color(1.0, 0.30, 0.12), 3.2, 0.22); fx._acende(pos, Color(1.0, 0.45, 0.2), 4, 10, 0.28); fx._rajada("caco", pos, d, Color(1.0, 0.16, 0.08), 1.0, 1.2, 1.6); fx._rajada("caco", pos, U, Color(0.45, 0.62, 0.14), 1.0, 0.9, 1.1); fx._rajada("lasca", pos, d, Color(0.30, 0.52, 0.10), 1.0, 1.1, 1.4, 180); fx._rajada("grao", pos, U, Color(0.75, 0.90, 0.30), 0.6, 1.0, 0.8); fx._rajada("fumo", pos, d, Color(0.16, 0.18, 0.10, 0.45), 0.6, 0.9, 0.9)
		"morte_abelha": fx._clarao(pos, Color(1.0, 0.70, 0.18), 2.6, 0.22); fx._acende(pos, Color(1.0, 0.72, 0.25), 3.5, 9, 0.28); _bafo(pos, Color(1.0, 0.70, 0.20, 0.30), 5, 0.75, 1.0, 0.3); fx._rajada("grao", pos, U, Color(1.0, 0.74, 0.14), 1.0, 1.1, 1.0); fx._rajada("fiapo", pos, d, Color(1.0, 0.56, 0.10), 1.0, 0.9, 0.35); fx._rajada("lasca", pos, d, Color(0.09, 0.07, 0.05), 0.6, 0.9, 0.9, 180); fx._rajada("caco", pos, U, Color(0.90, 0.78, 0.55), 0.5, 0.8, 0.7)
		"morte_aranhinha":
			if BichoTerras.manso(): fx._clarao(pos, Color(1.0, 0.72, 0.36), 3.0, 0.4, 0.0); fx._acende(pos, Color(1.0, 0.72, 0.4), 4, 10, 0.5); fx._rajada("fiapo", pos, U, Color(1.0, 0.74, 0.42), 1.0, 1.1, 2.0); fx._rajada("fiapo", pos, d, Color(1.0, 0.52, 0.40), 1.0, 0.8, 2.4); fx._rajada("grao", pos, U, Color(1.0, 0.82, 0.50), 1.0, 1.0, 0.9)
			else: fx._clarao(pos, Color(0.85, 0.45, 1.0), 2.8, 0.22); fx._acende(pos, Color(0.9, 0.55, 1.0), 3.5, 9, 0.28); fx._rajada("fiapo", pos, d, Color(0.34, 0.26, 0.33), 1.0, 1.0, 0.45); fx._rajada("fiapo", pos, U, SEDA, 1.0, 1.0, 1.3); fx._rajada("lasca", pos, d, Color(0.20, 0.14, 0.19), 0.9, 1.0, 1.2, 180); fx._rajada("fumo", pos, d, Color(0.13, 0.09, 0.13, 0.55), 0.8, 1.0, 1.0); fx._rajada("mote", pos, U, Color(1.0, 0.40, 0.25), 0.5, 0.9, 0.9)
		"morte_aleluia": fx._clarao(pos, Color(1.0, 0.80, 0.42), 1.3, 0.16, 0.0); fx._rajada("caco", pos, d, Color(1.0, 0.86, 0.58), 0.45, 0.6, 0.75); fx._rajada("grao", pos, U, Color(1.0, 0.80, 0.42), 0.3, 0.6, 0.55)
		_: return false
	return true
func _pinta_som(b: Dictionary) -> void: var k: float = clampf(b.t / b.d, 0, 1); var r: float = maxf(0.3, b.r * (1.0 - pow(1.0 - k, 1.7))); var n: MeshInstance3D = b.n; n.scale = Vector3.ONE * r * 1.12; n.set_instance_shader_parameter("par", Vector4(r, pow(1.0 - k, 0.8), b.s, 0))
func _process(dt: float) -> void:
	_pingo -= dt; _tq += dt
	for b: Dictionary in _coroas: if b.t < b.d: b.t += dt; _pinta_coroa(b); (b.n as Node3D).visible = b.t < b.d
	for b: Dictionary in _raios: if b.t < b.d: b.t += dt; (b.n as MeshInstance3D).set_instance_shader_parameter("par", Vector4(clampf(b.t / b.d, 0, 1), b.h, b.l, b.s)); (b.n as Node3D).visible = b.t < b.d
	for b: Dictionary in _teias: if b.t < b.d: b.t += dt; (b.n as MeshInstance3D).set_instance_shader_parameter("par", Vector4(clampf(b.t / b.d, 0, 1), b.r, b.s, 0)); (b.n as Node3D).visible = b.t < b.d
	for b: Dictionary in _sons: if b.t < b.d: b.t += dt; _pinta_som(b); (b.n as Node3D).visible = b.t < b.d
	for b: Dictionary in _enxames:
		var l: OmniLight3D = b.l
		if b.t < b.d: b.t += dt; (b.n as MultiMeshInstance3D).set_instance_shader_parameter("par", Vector4(b.t, b.a, b.h, b.d)); var k := clampf(b.t / b.d, 0, 1); (b.n as Node3D).visible = k < 1.0; l.visible = k < 1.0; l.global_position = (b.n as Node3D).global_position + Vector3.UP * (1.5 + b.h * 0.6 * k * k); l.omni_range = 12.0 + b.a * 2.5; l.light_energy = 3.2 * smoothstep(0.0, 0.08, k) * (1.0 - smoothstep(0.55, 1.0, k))
	if not _aneis.is_empty() or (_mm.anel as MultiMesh).visible_instance_count > 0:
		var a: MultiMesh = _mm.anel; var i := 0; var vivos: Array = []
		for b: Dictionary in _aneis: b.t += dt; if b.t < b.d: vivos.append(b); a.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(b.r, 1, b.r)), b.p)); a.set_instance_custom_data(i, Color(b.t / b.d, b.m, b.s, b.f)); a.set_instance_color(i, Color.WHITE); i += 1
		_aneis = vivos; a.visible_instance_count = i
	if not _tufos.is_empty() or (_mm.tufo as MultiMesh).visible_instance_count > 0:
		var a: MultiMesh = _mm.tufo; var i := 0; var vivos: Array = []; var fr := exp(-dt * 2.2)
		for b: Dictionary in _tufos: b.t += dt; if b.t < b.d: vivos.append(b); var k: float = b.t / b.d; b.v *= fr; b.p += b.v * dt; a.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ONE * lerpf(b.a, b.b, 1.0 - (1.0 - k) * (1.0 - k)) * 2.0), b.p)); a.set_instance_color(i, b.c); a.set_instance_custom_data(i, Color(b.i, b.s, smoothstep(0.0, 0.10, k) * (1.0 - smoothstep(0.35, 1.0, k)), b.s * TAU)); i += 1
		_tufos = vivos; a.visible_instance_count = i
## tiros novos: jato (água), teia (novelo que gruda), po (nuvem de raio 3), ferrao
func projeteis(lista: Array, dt: float) -> void:
	var a: MultiMesh = _mm.proj; var b: MultiMesh = _mm.po; var r: MultiMesh = fx._mm.risco; var na := 0; var nb := 0; var nr := r.visible_instance_count; var solta_ := fx._q > 0; var F := GPUParticles3D.EMIT_FLAG_POSITION | GPUParticles3D.EMIT_FLAG_VELOCITY | GPUParticles3D.EMIT_FLAG_COLOR
	for p: Dictionary in lista:
		var tp: String = p.tipo; if tp not in NOVOS: continue
		var v: Vector3 = p.vel; var l := maxf(v.length(), 0.01); var z := v / l; var x := z.cross(Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT).normalized(); var bs := Basis(x, x.cross(z), -z); var s := fposmod(float(p.id) * 0.618, 1.0); var pos: Vector3 = p.pos
		if tp == "po":
			for i in 11:
				if nb >= 160: break
				var h := i * 2.399 + s * 9.0; var y := 1.0 - 2.0 * (i + 0.5) / 11.0; var ra := sqrt(1.0 - y * y); var o := Vector3(cos(h + _tq * 0.35) * ra, y * 0.8, sin(h + _tq * 0.35) * ra) * (1.55 + 0.15 * sin(_tq * 2.0 + i)); b.set_instance_transform(nb, Transform3D(Basis.from_scale(Vector3.ONE * (3.0 + 0.7 * sin(h * 3.0))), pos + o)); b.set_instance_color(nb, Color(LILAS.r, LILAS.g, LILAS.b, 0.40)); b.set_instance_custom_data(nb, Color(i % 4, fposmod(s + i * 0.31, 1.0), 1.0, h)); nb += 1
			if solta_ and randf() < dt * 14.0: _rastro.emit_particle(Transform3D(Basis.IDENTITY, pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 4.0), Vector3.UP * 0.5, Color(0.86, 0.82, 1.0, 0.9), Color.WHITE, F)
			continue
		if na >= 90: continue
		var e := Vector3.ONE * 0.55; var fm := 0.0; var cr := Color(0.25, 0.85, 0.85, 0.40); var cc := Color(0.42, 1.8, 0, s)
		if tp == "teia": e = Vector3.ONE * 0.52; fm = 1.0; cr = Color(0.62, 0.78, 1.0, 0.45); cc = Color(0.30, 2.4, 0, s)
		elif tp == "ferrao": e = Vector3.ONE * 0.48; fm = 2.0; cr = Color(1.0, 0.55, 0.08, 0.75); cc = Color(0.09, 1.9, 0, s)
		a.set_instance_transform(na, Transform3D(bs.scaled_local(e), pos)); a.set_instance_custom_data(na, Color(fm, s, 0, 0)); a.set_instance_color(na, Color.WHITE); na += 1
		if nr < 256: r.set_instance_transform(nr, Transform3D(bs, pos)); r.set_instance_color(nr, cr); r.set_instance_custom_data(nr, cc); nr += 1
		if solta_ and tp != "ferrao" and randf() < dt * (34.0 if tp == "jato" else 16.0): _rastro.emit_particle(Transform3D(Basis.IDENTITY, pos - z * 0.5 + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.5), v * 0.22, Color(0.72, 0.95, 0.95, 0.85) if tp == "jato" else Color(0.88, 0.93, 1.0, 0.7), Color.WHITE, F)
	a.visible_instance_count = na; b.visible_instance_count = nb; r.visible_instance_count = nr
## avisos na superfície: [{pos, r, k, tipo: "sombra"|"raio"|"bolha"|"queda"}]; k vai de 0 (apareceu) a 1 (caiu)
func marcas(lista: Array, _dt: float) -> void:
	var a: MultiMesh = _mm.marca; var b: MultiMesh = _mm.cortina; var n := 0
	for m: Dictionary in lista:
		if n >= 24: break
		var p: Vector3 = m.pos; var r: float = maxf(float(m.get("r", 3.0)), 0.001); var c := Color(clampf(float(m.get("k", 0.0)), 0.0, 1.0), TIPOS_MARCA.get(m.get("tipo", "sombra"), 0), r, fposmod(p.x * 0.137 + p.z * 0.219, 1.0)); a.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(r * 2.6, 1.0 + r * 0.2, r * 2.6)), p)); a.set_instance_custom_data(n, c); a.set_instance_color(n, Color.WHITE); b.set_instance_transform(n, Transform3D(Basis.IDENTITY, p)); b.set_instance_custom_data(n, c); b.set_instance_color(n, Color.WHITE); n += 1
	a.visible_instance_count = n; b.visible_instance_count = n
## desenha tudo minúsculo na frente da câmera (o driver compila antes do primeiro uso); no fim, apaga
func aquecer(p: Vector3, comeca: bool) -> void:
	if comeca:
		_coroa(p, 0.001, 0.001, 0.05); _coroa(p, 0.001, 0.001, 0.05, 1.0); _raio(p, 0.01, 0.01, 0.05); _teia(p, Vector3.BACK, 0.001, 0.05); _anel(p, 0.001, 0.05); _tufo(p, Vector3.ZERO, Color(1, 1, 1, 0.01), 0.001, 0.001, 0.05)
		var s: Dictionary = _sons[0]; s.t = 0.0; s.d = 0.05; s.r = 0.01; (s.n as Node3D).global_position = p; (s.n as Node3D).visible = true; var e: Dictionary = _enxames[0]; e.t = 7.4; e.d = 7.5; e.a = 0.001; e.h = 0.001; (e.n as Node3D).global_position = p; (e.n as Node3D).visible = true
		projeteis([{"id": 0, "tipo": "jato", "pos": p, "vel": Vector3.BACK}], 0.0); for k: String in ["proj"]: (_mm[k] as MultiMesh).set_instance_transform(0, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), p))
		marcas([{"pos": p, "r": 0.001, "k": 0.5, "tipo": "sombra"}], 0.0); _rastro.emit_particle(Transform3D(Basis.from_scale(Vector3.ONE * 0.001), p), Vector3.ZERO, Color(0, 0, 0, 0), Color.WHITE, 15)
	else: marcas([], 0.0); (_mm.proj as MultiMesh).visible_instance_count = 0; (fx._mm.risco as MultiMesh).visible_instance_count = 0
