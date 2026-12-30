class_name Efeitos
extends Node3D
## Efeitos de combate: tudo criado, aquecido e reaproveitado. Nada é instanciado durante o jogo.
const AMBAR := Color(1.0, 0.46, 0.10); const BRASA := Color(1.0, 0.20, 0.025); const JOIA := Color(0.30, 0.95, 0.55)
var _part := {}; var _brilho: Array = []; var _onda: Array = []; var _luz: Array = []; var _mm := {}; var _luz_t: Array[OmniLight3D] = []; var _rastro: GPUParticles3D; var _vel := {}; var _ultimo := {}; var _aquece := 0; var _q := 2; var _i := {}; var _pai_aq: Node3D; var terras: EfeitosTerras # os das quatro terras ficam em efeitos_terras.gd
static func rampa(cores: Array, onde: Array) -> GradientTexture1D: var g := Gradient.new(); g.colors = PackedColorArray(cores); g.offsets = PackedFloat32Array(onde); var t := GradientTexture1D.new(); t.gradient = g; t.width = 64; t.use_hdr = true; return t
static func _curva(p: Array) -> CurveTexture:
	var c := Curve.new(); c.max_value = 4.0
	for v: Vector2 in p: c.add_point(v)
	var t := CurveTexture.new(); t.curve = c; t.width = 64; return t
func montar() -> void:
	_pai_aq = Node3D.new(); add_child(_pai_aq)
	var some := rampa([Color(1, 1, 1, 1), Color(1, 0.85, 0.7, 0.9), Color(1, 0.4, 0.2, 0)], [0.0, 0.35, 1.0]); var pu := rampa([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)], [0.0, 0.12, 1.0])
	_sistema("faisca", 6, 40, 0.55, func(m: ParticleProcessMaterial) -> void: m.spread = 60; m.initial_velocity_min = 4; m.initial_velocity_max = 15; m.gravity = Vector3(0, -9, 0); m.damping_min = 6; m.damping_max = 16; m.scale_min = 0.35; m.scale_max = 1.2; m.color_ramp = some, _quad(Vector2(0.035, 0.42), HeroiOficina.mat_de("risco", "fx_part", {"risco": true}, false)), GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD_Y_TO_VELOCITY)
	_sistema("mote", 5, 36, 1.5, func(m: ParticleProcessMaterial) -> void: m.spread = 180; m.initial_velocity_min = 0.6; m.initial_velocity_max = 5; m.gravity = Vector3(0, 0.6, 0); m.damping_min = 2.5; m.damping_max = 5; m.scale_min = 0.3; m.scale_max = 1.3; m.color_ramp = some; m.turbulence_enabled = true; m.turbulence_noise_strength = 1.2; m.turbulence_noise_scale = 1.6; m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.4, _quad(Vector2.ONE * 0.060, HeroiOficina.mat_de("mote", "fx_part", {"risco": false}, false)), GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD)
	_sistema("lasca", 4, 16, 1.3, func(m: ParticleProcessMaterial) -> void: m.spread = 75; m.initial_velocity_min = 2.5; m.initial_velocity_max = 9; m.gravity = Vector3(0, -12, 0); m.damping_min = 0.5; m.damping_max = 2; m.scale_min = 0.4; m.scale_max = 1.5; m.particle_flag_rotate_y = false; m.angle_min = -180; m.angle_max = 180; m.angular_velocity_min = -720; m.angular_velocity_max = 720; m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.25; m.scale_curve = _curva([Vector2(0, 1), Vector2(0.7, 1), Vector2(1, 0)]), _caco(), GPUParticles3D.TRANSFORM_ALIGN_Y_TO_VELOCITY)
	_sistema("fumo", 6, 12, 1.6, func(m: ParticleProcessMaterial) -> void: m.spread = 90; m.initial_velocity_min = 0.4; m.initial_velocity_max = 2.6; m.gravity = Vector3(0, 0.25, 0); m.damping_min = 1.5; m.damping_max = 3; m.scale_min = 0.6; m.scale_max = 1.4; m.color_ramp = pu; m.scale_curve = _curva([Vector2(0, 0.35), Vector2(0.3, 1), Vector2(1, 1.8)]); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.3, _quad(Vector2.ONE * 1.3, HeroiOficina.mat_de("fumaca", "fx_fumaca", {"puf": HeroiOficina.tex("fumaca")}, false)), GPUParticles3D.TRANSFORM_ALIGN_DISABLED)
	for i in 12: var m := _nova_malha(_quad(Vector2.ONE, HeroiOficina.mat_de("brilho", "fx_brilho", {"ruido": HeroiOficina.tex("ruido")}, false))); _brilho.append({"n": m, "t": 1.0, "d": 0.1})
	for i in 2: var s := SphereMesh.new(); s.radius = 1.0; s.height = 2.0; s.radial_segments = 48; s.rings = 24; s.material = HeroiOficina.mat_de("onda", "fx_onda", {"ruido": HeroiOficina.tex("ruido")}, false); var m := _nova_malha(s); _onda.append({"n": m, "t": 1.0, "d": 0.9, "r": 15.0})
	for i in 7: var l := _nova_luz(); _luz.append({"n": l, "t": 1.0, "d": 0.1, "e": 0.0})
	for i in 4: _luz_t.append(_nova_luz())
	var bola := SphereMesh.new(); bola.radius = 1; bola.height = 2; bola.radial_segments = 28; bola.rings = 16; bola.material = HeroiOficina.mat_de("bola", "fx_bola", {"ruido": HeroiOficina.tex("ruido")}, false); var risco := _quad(Vector2.ONE, HeroiOficina.mat_de("traco", "fx_traco", {}, false))
	for d: Array in [["risco", risco, 260], ["bola", bola, 120], ["gota", risco, 160]]:
		var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_colors = true; mm.use_custom_data = true; mm.mesh = d[1]; mm.instance_count = d[2]; mm.visible_instance_count = 0; var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3.ONE * -600, Vector3.ONE * 1200); add_child(n); _mm[d[0]] = mm
	_rastro = GPUParticles3D.new(); _rastro.amount = 220; _rastro.lifetime = 0.8; _rastro.emitting = false; _rastro.local_coords = false; var pm := ParticleProcessMaterial.new(); pm.gravity = Vector3(0, -1.5, 0); pm.damping_min = 1; pm.damping_max = 3; pm.scale_min = 0.5; pm.scale_max = 1.3; pm.color_ramp = some; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 0.8; _rastro.process_material = pm; _rastro.draw_pass_1 = _quad(Vector2.ONE * 0.085, HeroiOficina.mat_de("mote", "fx_part", {"risco": false}, false)); _rastro.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD; _rastro.visibility_aabb = AABB(Vector3.ONE * -600, Vector3.ONE * 1200); _rastro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_rastro)
	terras = EfeitosTerras.new(); add_child(terras); terras.montar(self)
func _quad(t: Vector2, m: Material) -> QuadMesh: var q := QuadMesh.new(); q.size = t; q.material = m; return q
func _caco() -> ArrayMesh: # lasca de carapaça: um caco curvo
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var p := [Vector3(-0.05, -0.08, 0), Vector3(0.06, -0.05, 0.012), Vector3(0.035, 0.07, 0.0), Vector3(-0.03, 0.05, 0.016), Vector3(0.0, 0.0, 0.03)]
	for t: Array in [[0, 1, 4], [1, 2, 4], [2, 3, 4], [3, 0, 4]]: for i: int in t: st.set_uv(Vector2(p[i].x, p[i].y) * 8.0); st.add_vertex(p[i])
	st.generate_normals(); st.set_material(HeroiOficina.mat_de("lasca", "lasca")); return st.commit()
func _nova_malha(m: Mesh) -> MeshInstance3D: var n := MeshInstance3D.new(); n.mesh = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.extra_cull_margin = 4.0; n.visible = false; add_child(n); return n
func _nova_luz() -> OmniLight3D: var l := OmniLight3D.new(); l.shadow_enabled = false; l.omni_attenuation = 1.3; l.visible = false; add_child(l); return l
func _sistema(nome: String, quantos: int, n: int, vida: float, ajusta: Callable, malha: Mesh, alinha: int) -> void:
	_part[nome] = []; _i[nome] = 0
	for i in quantos: var g := GPUParticles3D.new(); g.amount = n; g.lifetime = vida; g.one_shot = true; g.explosiveness = 0.94; g.emitting = false; g.local_coords = true; g.randomness = 0.6; var m := ParticleProcessMaterial.new(); ajusta.call(m); g.process_material = m; g.draw_pass_1 = malha; g.transform_align = alinha as GPUParticles3D.TransformAlign; g.visibility_aabb = AABB(Vector3.ONE * -9, Vector3.ONE * 18); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); _part[nome].append(g)
## solta uma rajada do sistema reaproveitado mais antigo
func _rajada(nome: String, pos: Vector3, dir: Vector3, cor: Color, qtd := 1.0, vel := 1.0, tam := 1.0, abre := -1.0) -> void:
	if _q == 0: qtd *= 0.6
	var l: Array = _part[nome]; var g: GPUParticles3D = l[_i[nome]]; _i[nome] = (_i[nome] + 1) % l.size(); var m: ParticleProcessMaterial = g.process_material; if not m.has_meta("v"): m.set_meta("v", [m.initial_velocity_min, m.initial_velocity_max, m.scale_min, m.scale_max, m.spread])
	var b: Array = m.get_meta("v"); m.initial_velocity_min = b[0] * vel; m.initial_velocity_max = b[1] * vel; m.scale_min = b[2] * tam; m.scale_max = b[3] * tam; m.spread = b[4] if abre < 0 else abre; m.direction = dir if dir.length_squared() > 0.01 else Vector3.UP; m.color = cor; g.scale = Vector3.ONE; g.global_position = pos; g.amount_ratio = clampf(qtd, 0.05, 1.0); g.restart(); g.emitting = true
func _clarao(pos: Vector3, cor: Color, tam: float, dur: float, forma := 1.0, cresce := 0.4, dir := Vector3.ZERO) -> void:
	var b: Dictionary = _brilho[0]; for x: Dictionary in _brilho: if x.t >= 1.0: b = x; break
	b.t = 0.0; b.d = dur; b["cor"] = cor; b["tam"] = tam; b["forma"] = forma; b["cresce"] = cresce; b["plano"] = 1.0; b["s"] = randf(); var n: MeshInstance3D = b.n; n.global_transform = Transform3D(Basis.IDENTITY, pos)
	if dir != Vector3.ZERO: b.plano = 0.0; n.global_transform = Transform3D(Basis.looking_at(dir, Vector3.RIGHT if absf(dir.normalized().y) > 0.9 else Vector3.UP), pos)
	_pinta_clarao(b); n.visible = true
func _pinta_clarao(b: Dictionary) -> void: var k: float = b.t; var n: MeshInstance3D = b.n; var c: Color = b.cor; n.set_instance_shader_parameter("cor", Vector4(c.r, c.g, c.b, c.a * pow(1.0 - k, 1.6))); n.set_instance_shader_parameter("par", Vector4(b.tam * lerpf(1.0 - b.cresce, 1.0, 1.0 - pow(1.0 - k, 3.0)), b.forma, b.s, b.plano))
func _acende(pos: Vector3, cor: Color, energia: float, alcance: float, dur: float) -> void:
	var b: Dictionary = _luz[0]; for x: Dictionary in _luz: if x.t > b.t: b = x
	b.t = 0.0; b.d = dur; b.e = energia; var l: OmniLight3D = b.n; l.global_position = pos; l.light_color = cor; l.omni_range = alcance; l.light_energy = energia; l.visible = true
func solta(nome: String, pos: Vector3, dir := Vector3.UP, forca := 1.0) -> void:
	var d := dir.normalized() if dir.length_squared() > 0.0001 else Vector3.UP; var f := clampf(forca, 0.3, 2.5)
	match nome:
		"tiro": _clarao(pos + d * 0.3, AMBAR * 1.0, 0.75, 0.09); _acende(pos + d, AMBAR, 1.8, 7, 0.10); _rajada("faisca", pos + d * 0.3, d, Color(1, 0.52, 0.135), 0.18, 0.7, 0.55, 28)
		"impacto": _clarao(pos, AMBAR, 1.5 * f, 0.13); _acende(pos + d * 0.4, AMBAR, 3.5, 8, 0.16); _rajada("faisca", pos, d, Color(1.4, 0.63, 0.18), 0.6, 0.85, 0.9, 65); _rajada("mote", pos, d, Color(1, 0.44, 0.09), 0.25, 0.7, 0.7)
		"impacto_casca": _clarao(pos, Color(1, 0.63, 0.248), 1.8 * f, 0.12); _acende(pos + d * 0.4, Color(1, 0.59, 0.225), 4.0, 8, 0.14); _rajada("faisca", pos, d, Color(1.7, 1.15, 0.65), 0.9, 1.1, 1.0, 55); _rajada("lasca", pos, d, Color(0.55, 1, 0.4), 0.45, 0.8, 0.7)
		"investida": _clarao(pos + d * 0.6, AMBAR, 3.4, 0.30, 2.0, 0.75, d); _clarao(pos, AMBAR, 2.2, 0.16, 0.0); _acende(pos, AMBAR, 4.5, 14, 0.28); _rajada("faisca", pos, -d, Color(1.3, 0.55, 0.135), 1.0, 1.0, 1.1, 38); _rajada("fumo", pos - d * 0.4, -d, Color(0.32, 0.3, 0.26, 0.22), 0.5, 1.1, 0.7, 50)
		"nova": var r := forca if forca > 4.0 else 15.0 * forca; _nova(pos, r)
		"dano": _clarao(pos, Color(1, 0.22, 0.045), 2.0, 0.16); _acende(pos, Color(1, 0.26, 0.054), 3.0, 8, 0.2); _rajada("faisca", pos, d, Color(1.4, 0.48, 0.135), 0.8, 0.9, 0.9, 80); _rajada("lasca", pos, d, Color(0.55, 1, 0.4), 0.7, 0.8, 0.9)
		"cura": _clarao(pos, Color(1, 0.58, 0.189), 2.6, 0.55, 0.0, 0.7); _acende(pos, AMBAR, 2.5, 9, 0.6); _rajada("mote", pos, Vector3.UP, Color(1.2, 0.63, 0.18), 0.9, 0.5, 0.9)
		"poeira": _rajada("fumo", pos, d, Color(0.4, 0.36, 0.29, 0.32) , 0.8 * f, 0.9 * f, f); _rajada("mote", pos, d, Color(0.1, 0.1, 0.07), 0.3, 0.6, 0.5)
		"brasa_explode": _clarao(pos, BRASA, 5.5 * f, 0.30); _clarao(pos, Color(1, 0.37, 0.068), 4.2 * f, 0.38, 2.0, 0.8); _acende(pos + d * 0.6, BRASA, 9, 16, 0.45); _rajada("faisca", pos, d, Color(1.7, 0.48, 0.081), 1.0, 1.25, 1.5, 120); _rajada("fumo", pos, Vector3.UP, Color(0.09, 0.065, 0.055, 0.75), 1.0, 1.3, 1.5); _rajada("mote", pos, Vector3.UP, Color(1.4, 0.3, 0.036), 1.0, 1.2, 1.2)
		"morte_mutuca": _clarao(pos, Color(0.55, 0.95, 0.55), 1.7, 0.18); _acende(pos, Color(0.7, 1, 0.6), 2.5, 7, 0.2); _rajada("lasca", pos, d, Color(0.35, 1, 0.4), 0.8, 0.9, 0.8, 180); _rajada("fumo", pos, d, Color(0.12, 0.12, 0.11, 0.45), 0.5, 0.8, 0.6); _rajada("mote", pos, Vector3.UP, Color(1, 0.46, 0.099), 0.35, 0.8, 0.8)
		"morte_vespa": _clarao(pos, Color(1, 0.41, 0.099), 2.8, 0.22); _acende(pos, Color(1, 0.41, 0.09), 4, 10, 0.28); _rajada("lasca", pos, d, Color(0.75, 0.66, 0.46), 1.0, 1.0, 1.2, 180); _rajada("faisca", pos, d, Color(1.4, 0.44, 0.09), 0.7, 0.9, 1.0, 180); _rajada("fumo", pos, d, Color(0.14, 0.12, 0.1, 0.5), 0.7, 0.9, 0.9); _rajada("mote", pos, Vector3.UP, Color(1, 0.44, 0.09), 0.6, 1.0, 1.0)
		"morte_bombardeiro": _clarao(pos, Color(1, 0.41, 0.09), 8.5, 0.34); _clarao(pos, BRASA, 7.0, 0.55, 2.0, 0.85); _acende(pos, BRASA, 14, 24, 0.7); _rajada("lasca", pos, d, Color(0.62, 0.54, 0.45), 1.0, 1.5, 2.6, 180); _rajada("faisca", pos, d, Color(1.9, 0.52, 0.09), 1.0, 1.6, 1.9, 180); _rajada("fumo", pos, Vector3.UP, Color(0.08, 0.06, 0.05, 0.8), 1.0, 1.6, 2.1, 180); _rajada("mote", pos, Vector3.UP, Color(1.5, 0.33, 0.045), 1.0, 1.6, 1.5)
		"morte_bruxa": _clarao(pos, Color(0.65, 0.95, 0.55), 4.5, 0.40, 0.0); _acende(pos, Color(0.7, 1, 0.6), 5, 14, 0.6); _rajada("fumo", pos, Vector3.UP, Color(0.045, 0.03, 0.05, 0.9), 1.0, 1.4, 2.0, 180); _rajada("fumo", pos, d, Color(0.1, 0.07, 0.06, 0.7), 1.0, 2.0, 1.4, 180); _rajada("mote", pos, Vector3.UP, Color(0.8, 1.1, 0.55), 1.0, 1.3, 1.1)
		"flor_acende": _clarao(pos, AMBAR, 16, 1.6, 0.0, 0.8); _nova(pos, 26.0, 1.9, 0.75); _acende(pos + Vector3.UP * 2, AMBAR, 10, 40, 2.2); _rajada("mote", pos, Vector3.UP, Color(1.5, 0.67, 0.158), 1.0, 2.6, 2.2); _rajada("mote", pos, Vector3.UP, Color(1.4, 0.52, 0.135), 1.0, 1.4, 1.6)
		"golpe_chao": _clarao(pos + Vector3.UP * 0.15, Color(0.75, 0.62, 0.42, 0.55), 11 * f, 0.5, 2.0, 0.85, Vector3.UP); _rajada("fumo", pos, Vector3.UP, Color(0.38, 0.33, 0.25, 0.6), 1.0, 2.6 * f, 2.6 * f); _rajada("fumo", pos + Vector3.UP * 0.5, Vector3.UP, Color(0.3, 0.27, 0.21, 0.45), 1.0, 1.4 * f, 3.0 * f); _rajada("lasca", pos, Vector3.UP, Color(0.1, 0.075, 0.05), 1.0, 1.5 * f, 2.2, 60)
		"melhoria": _clarao(pos, Color(1, 0.59, 0.203), 4.5, 0.9, 1.0, 0.6); _clarao(pos, JOIA, 5.0, 1.0, 2.0, 0.85); _acende(pos, Color(1, 0.59, 0.203), 5, 16, 1.1); _rajada("mote", pos, Vector3.UP, Color(1.3, 0.7, 0.203), 1.0, 1.1, 1.3); _rajada("mote", pos, Vector3.UP, Color(0.35, 1.2, 0.7), 1.0, 1.4, 1.1)
		"renasce": _clarao(pos, AMBAR, 6.0, 1.1, 1.0, 0.8); _nova(pos, 9.0, 1.1, 0.6); _acende(pos, AMBAR, 6, 18, 1.2); _rajada("mote", pos, Vector3.UP, Color(1.3, 0.59, 0.158), 1.0, 1.2, 1.3)
		"morte": _clarao(pos, Color(1, 0.37, 0.081), 3.6, 0.5, 0.0, 0.3); _acende(pos, AMBAR, 4, 12, 0.9); _rajada("mote", pos, Vector3.UP, Color(1.2, 0.44, 0.09), 1.0, 0.9, 1.2); _rajada("lasca", pos, Vector3.UP, Color(0.55, 1, 0.4), 1.0, 0.8, 1.0, 180)
		"apaga": _rajada("mote", pos, Vector3.UP, Color(0.9, 0.3, 0.054), 0.5, 0.5, 0.7); _rajada("fumo", pos, Vector3.UP, Color(0.1, 0.09, 0.08, 0.35), 0.4, 0.5, 0.5)
		"acende": _clarao(pos, AMBAR, 2.6, 0.35, 0.0, 0.5); _acende(pos, AMBAR, 3, 12, 0.35)
		"brasa": _clarao(pos + d, BRASA, 2.6, 0.18); _acende(pos + d, BRASA, 4, 10, 0.2); _rajada("faisca", pos + d, d, Color(1.5, 0.41, 0.068), 0.6, 0.9, 1.0, 35)
		_: terras.solta(nome, pos, d, forca)
func _nova(pos: Vector3, r: float, dur := 0.85, forca := 1.0) -> void:
	var o: Dictionary = _onda[0] if _onda[0].t >= _onda[1].t else _onda[1]; o.t = 0.0; o.d = dur; o.r = r; o["f"] = forca; o["s"] = randf(); var n: MeshInstance3D = o.n; n.global_position = pos; n.visible = true; _pinta_onda(o)
	_clarao(pos, Color(1, 0.59, 0.216), r * 0.42, 0.30); _clarao(pos, AMBAR, r * 0.75, 0.50, 0.0, 0.5); _rajada("faisca", pos, Vector3.UP, Color(1.8, 1.1, 0.5), 1.0, 1.6, 1.7, 180); _rajada("mote", pos, Vector3.UP, Color(1.5, 0.63, 0.158), 1.0, 2.2, 1.7)
	var l: Dictionary = _luz[0]; for x: Dictionary in _luz: if x.t > l.t: l = x
	l.t = 0.0; l.d = dur * 1.15; l.e = 15.0 * forca; l["cresce"] = r * 2.0; var ln: OmniLight3D = l.n; ln.global_position = pos; ln.light_color = Color(1, 0.53, 0.162); ln.omni_range = r * 0.8; ln.light_energy = l.e; ln.visible = true
func _pinta_onda(o: Dictionary) -> void: var k: float = o.t; var r: float = maxf(0.3, o.r * (1.0 - pow(1.0 - k, 2.6)) * 1.12); var n: MeshInstance3D = o.n; n.scale = Vector3.ONE * r * 1.25; n.set_instance_shader_parameter("par", Vector4(r, o.f * pow(1.0 - k, 1.1) * 1.5, o.s, 0))
## o tiro de cada besouro: cor, largura e comprimento por metro de velocidade
const JEITO := {"": [Color(1, 0.43, 0.081, 1.35), 0.11, 0.030], "ariete": [Color(1, 0.17, 0.035, 1.6), 0.10, 0.013], "muralha": [Color(1, 0.55, 0.16, 1.9), 0.36, 0.024], "vendaval": [Color(0.20, 0.72, 1.0, 1.5), 0.13, 0.036], "farol": [Color(1, 0.74, 0.26, 1.7), 0.09, 0.034]}
func projeteis(lista: Array, dt: float) -> void:
	var a: MultiMesh = _mm.risco; var b: MultiMesh = _mm.bola; var na := 0; var nb := 0; var nl := 0; var cam := get_viewport().get_camera_3d(); var cp := cam.global_position if cam else Vector3.ZERO; var perto: Array = []
	for p: Dictionary in lista:
		if String(p.tipo) in EfeitosTerras.NOVOS: continue
		var v: Vector3 = p.vel; var l := maxf(v.length(), 0.01); var z := v / l; var x := z.cross(Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT).normalized(); var bs := Basis(x, x.cross(z), -z); var s := fposmod(float(p.id) * 0.618, 1.0); var pos: Vector3 = p.pos
		match String(p.tipo):
			"fagulha":
				if p.get("lanca", false): # a lança de sol: um risco branco e comprido, com um halo quente por fora
					if na < 198: a.set_instance_transform(na, Transform3D(bs, pos)); a.set_instance_color(na, Color(1.0, 0.86, 0.52, 2.4)); a.set_instance_custom_data(na, Color(0.17, 5.4, 0, s)); na += 1; a.set_instance_transform(na, Transform3D(bs, pos - z * 0.6)); a.set_instance_color(na, Color(1, 0.50, 0.10, 0.9)); a.set_instance_custom_data(na, Color(0.52, 6.6, 0, s)); na += 1
				elif na < 200: a.set_instance_transform(na, Transform3D(bs, pos)); a.set_instance_color(na, Color(0.62, 1.0, 0.16, 1.2) if p.get("pisco", false) else JEITO[p.get("jeito", "")][0]); var jt: Array = JEITO[p.get("jeito", "") if not p.get("pisco", false) else ""]; a.set_instance_custom_data(na, Color(jt[1], clampf(l * float(jt[2]), 0.5, 4.4), 0, s)); na += 1
			"brasa":
				if nb < 120: b.set_instance_transform(nb, Transform3D(bs.scaled_local(Vector3.ONE * 0.42), pos)); b.set_instance_custom_data(nb, Color(0, s, 0, 0)); b.set_instance_color(nb, Color.WHITE); nb += 1
				if na < 230: a.set_instance_transform(na, Transform3D(bs, pos)); a.set_instance_color(na, Color(1, 0.18, 0.018, 0.55)); a.set_instance_custom_data(na, Color(0.62, 1.9, 0, s)); na += 1
				if _q > 0 and randf() < dt * 60.0 * 0.7: _rastro.emit_particle(Transform3D(Basis.IDENTITY, pos + Vector3(randf() - 0.5, randf() - 0.5, randf() - 0.5) * 0.5), v * 0.15, Color(1.3, 0.33, 0.045, 1), Color.WHITE, GPUParticles3D.EMIT_FLAG_POSITION | GPUParticles3D.EMIT_FLAG_VELOCITY | GPUParticles3D.EMIT_FLAG_COLOR)
				perto.append([pos.distance_squared_to(cp) * 0.5, pos, Color(1, 0.27, 0.041), 4.5, 9.0])
			"espinho": # comprido e fino, com um risco verde atrás
				if nb < 120: b.set_instance_transform(nb, Transform3D(bs.scaled_local(Vector3(0.34, 0.34, 1.7)), pos)); b.set_instance_custom_data(nb, Color(2, s, 0, 0)); b.set_instance_color(nb, Color.WHITE); nb += 1
				if na < 230: a.set_instance_transform(na, Transform3D(bs, pos - z * 0.8)); a.set_instance_color(na, Color(0.62, 1.0, 0.25, 0.9)); a.set_instance_custom_data(na, Color(0.16, 3.6, 0, s)); na += 1
			"farpa":
				if nb < 120: b.set_instance_transform(nb, Transform3D(bs.scaled_local(Vector3.ONE * 0.36), pos)); b.set_instance_custom_data(nb, Color(2, s, 0, 0)); b.set_instance_color(nb, Color.WHITE); nb += 1
				if na < 230: a.set_instance_transform(na, Transform3D(bs, pos)); a.set_instance_color(na, Color(1, 0.31, 0.054, 0.35)); a.set_instance_custom_data(na, Color(0.07, 1.4, 0, s)); na += 1
			_:
				if nb < 120: b.set_instance_transform(nb, Transform3D(bs.scaled_local(Vector3.ONE * 0.30), pos)); b.set_instance_custom_data(nb, Color(1, s, 0, 0)); b.set_instance_color(nb, Color.WHITE); nb += 1
				if _q > 0 and randf() < dt * 60.0 * 0.35: _rastro.emit_particle(Transform3D(Basis.IDENTITY, pos), v * 0.1, Color(0.35, 0.6, 0.08, 1), Color.WHITE, GPUParticles3D.EMIT_FLAG_POSITION | GPUParticles3D.EMIT_FLAG_VELOCITY | GPUParticles3D.EMIT_FLAG_COLOR)
				perto.append([pos.distance_squared_to(cp), pos, Color(0.55, 0.85, 0.15), 1.8, 6.0])
		if String(p.tipo) == "fagulha": perto.append([pos.distance_squared_to(cp), pos, AMBAR, 1.6, 7.0])
	a.visible_instance_count = na; b.visible_instance_count = nb; terras.projeteis(lista, dt); if perto.size() > 1: perto.sort_custom(func(x: Array, y: Array) -> bool: return x[0] < y[0])
	for x: Array in perto:
		if nl >= _luz_t.size() or _q == 0: break
		var l := _luz_t[nl]; l.global_position = x[1]; l.light_color = x[2]; l.light_energy = x[3]; l.omni_range = x[4]; l.visible = true; nl += 1
	for i in range(nl, _luz_t.size()): _luz_t[i].visible = false
## gotas de luz que voam até o herói; perto dele, esticam
func fagulhas(lista: Array, dt: float) -> void:
	var g: MultiMesh = _mm.gota; var n := 0; var novo := {}
	for p: Dictionary in lista:
		if n >= 158: break
		var pos: Vector3 = p.pos; var ant: Vector3 = _ultimo.get(p.id, pos); novo[p.id] = pos; var v := (pos - ant) / maxf(dt, 0.001); var l := v.length(); var s := fposmod(float(p.id) * 0.618, 1.0); g.set_instance_color(n, Color(1, 0.49, 0.108, 0.9)); g.set_instance_custom_data(n, Color(0.30, 0, 1, s)); g.set_instance_transform(n, Transform3D(Basis.IDENTITY, pos)); n += 1
		if l > 5.0 and l < 200.0: var z := v / l; var x := z.cross(Vector3.UP if absf(z.y) < 0.95 else Vector3.RIGHT).normalized(); g.set_instance_transform(n, Transform3D(Basis(x, x.cross(z), -z), pos)); g.set_instance_color(n, Color(1, 0.41, 0.072, 0.8)); g.set_instance_custom_data(n, Color(0.07, clampf(l * 0.035, 0.2, 1.6), 0, s)); n += 1
	g.visible_instance_count = n; _ultimo = novo
## avisos na superfície: [{pos, r, k, tipo: "sombra"|"raio"|"bolha"|"queda"}]; k de 0 (apareceu) a 1 (cai agora). Chame todo quadro; lista vazia apaga.
func marcas(lista: Array, dt: float) -> void: terras.marcas(lista, dt)
func qualidade(n: int) -> void: _q = n
func _process(dt: float) -> void:
	if _aquece < 5: _aquecer()
	for b: Dictionary in _brilho: if b.t < 1.0: b.t = minf(1.0, b.t + dt / b.d); _pinta_clarao(b); (b.n as Node3D).visible = b.t < 1.0
	for o: Dictionary in _onda: if o.t < 1.0: o.t = minf(1.0, o.t + dt / o.d); _pinta_onda(o); (o.n as Node3D).visible = o.t < 1.0
	for l: Dictionary in _luz: if l.t < 1.0: l.t = minf(1.0, l.t + dt / l.d); var n: OmniLight3D = l.n; n.light_energy = l.e * pow(1.0 - l.t, 1.5); n.visible = l.t < 1.0; if l.has("cresce"): n.omni_range = l.cresce * (0.4 + 0.6 * sqrt(l.t)); if l.t >= 1.0: l.erase("cresce")
## nos primeiros quadros desenha tudo, minúsculo, na frente da câmera: o driver compila antes do primeiro tiro
func _aquecer() -> void:
	var cam := get_viewport().get_camera_3d(); if cam == null: return
	_aquece += 1; var p := cam.global_transform * Vector3(0, 0, -4.0)
	if _aquece == 1:
		for k: String in _part: for g: GPUParticles3D in _part[k]: if not g.emitting: g.global_position = p; g.scale = Vector3.ONE * 0.0005; g.restart(); g.emitting = true
		for b: Dictionary in _brilho.slice(0, 2): _clarao(p, Color(1, 1, 1, 0.001), 0.001, 0.05)
		_clarao(p, Color(1, 1, 1, 0.001), 0.001, 0.05, 2.0, 0.5, Vector3.UP); var o: Dictionary = _onda[1]; if o.t >= 1.0: o.t = 0.0; o.d = 0.05; o.r = 0.01; o["f"] = 0.001; o["s"] = 0.0; (o.n as Node3D).global_position = p; (o.n as Node3D).visible = true
		_rastro.emit_particle(Transform3D(Basis.from_scale(Vector3.ONE * 0.001), p), Vector3.ZERO, Color(0, 0, 0, 0), Color.WHITE, 15); terras.aquecer(p, true)
	elif _aquece == 5: terras.aquecer(p, false)
	if _aquece == 5: for k: String in _part: for g: GPUParticles3D in _part[k]: if g.scale.x < 0.5: g.emitting = false
