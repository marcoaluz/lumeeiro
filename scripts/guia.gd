class_name Guia
extends Node3D
## A luz que acompanha a voz: um ponto claro que aparece perto do herói quando ela fala e vai na frente, na direção do que há para fazer.
## É o espírito da mata, a guia de quem joga: verde e ouro, para não se confundir com o âmbar da família. Só diz quem é em CenaRei. mostrar(falando, de onde, para onde, câmera, dt) por quadro; nunca some nem aparece de uma vez.
const LUZ := Color(0.80, 1.0, 0.50); const HALO := Color(0.52, 1.0, 0.34); const MIOLO := Color(0.93, 1.0, 0.72)
var _k := 0.0; var _t := 0.0; var _pos := Vector3.INF; var _vel := Vector3.ZERO; var _halo: MeshInstance3D; var _miolo: MeshInstance3D; var _luz: OmniLight3D; var _po: GPUParticles3D
func montar() -> void:
	_halo = _brilho(0.0); _miolo = _brilho(1.0); _luz = OmniLight3D.new(); _luz.light_color = LUZ; _luz.omni_range = 9.0; _luz.omni_attenuation = 1.3; _luz.light_volumetric_fog_energy = 0.5; add_child(_luz)
	_po = GPUParticles3D.new(); _po.amount = 40; _po.lifetime = 1.6; _po.local_coords = false; var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; m.emission_sphere_radius = 0.10; m.gravity = Vector3(0, 0.12, 0); m.initial_velocity_min = 0.05; m.initial_velocity_max = 0.30; m.spread = 180; m.scale_min = 0.4; m.scale_max = 1.2; m.turbulence_enabled = true; m.turbulence_noise_strength = 0.4; m.color = Color(0.70, 1.0, 0.42, 1.5)
	var cv := Curve.new(); cv.add_point(Vector2(0, 0)); cv.add_point(Vector2(0.15, 1)); cv.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cv; m.scale_curve = ct; _po.process_material = m
	var q := QuadMesh.new(); q.size = Vector2.ONE * 0.045; q.material = HeroiOficina.mat("fx_part", {"risco": false}, false); _po.draw_pass_1 = q; _po.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD; _po.visibility_aabb = AABB(Vector3.ONE * -14, Vector3.ONE * 28); _po.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _po.emitting = false; add_child(_po); visible = false
func _brilho(forma: float) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var m := MeshInstance3D.new(); m.mesh = q; m.material_override = HeroiOficina.mat_de("brilho", "fx_brilho", {"ruido": HeroiOficina.tex("ruido")}, false); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 3.0; add_child(m); m.set_instance_shader_parameter("par", Vector4(1.0, forma, 0.37, 1.0)); return m
## no jogo: ao lado do herói, puxando para o objetivo
func mostrar(falando: bool, heroi: Vector3, alvo: Vector3, cam: Transform3D, dt: float) -> void:
	if not falando and _k <= 0.0: visible = false; _pos = Vector3.INF; _po.emitting = false; return
	var d := alvo - heroi; var l := d.length(); d = d / l if l > 0.5 else -cam.basis.z; d = (d - cam.basis.z * 1.2).normalized() # sempre à frente da câmera, mesmo quando o alvo está atrás
	var q := heroi + d * minf(4.2, l * 0.5 + 1.5) + Vector3(cos(_t * 1.9) * 0.5, 1.25 + sin(_t * 2.6) * 0.25, sin(_t * 1.9) * 0.5); q.y = maxf(q.y, Mapa.altura(q.x, q.z) + 1.0)
	if _pos == Vector3.INF or _pos.distance_to(heroi) > 40.0: _pos = heroi + Vector3(0, 3.0, 0) - cam.basis.z * 1.0
	_vel = _vel.lerp((q - _pos) * 4.0, 1.0 - exp(-dt * 5.0)); por(_pos + _vel * dt, move_toward(_k, 1.0 if falando else 0.0, dt * (1.6 if falando else 0.9)), dt)
## nas cenas: quem manda no lugar e na força é a cena
func por(pos: Vector3, forca: float, dt: float) -> void:
	_t += dt; _k = forca; _pos = pos; global_position = pos; visible = _k > 0.001; _po.emitting = _k > 0.3; if not visible: return
	var p := _k * _k * (3.0 - 2.0 * _k) * (0.92 + 0.08 * sin(_t * 5.3)); _halo.set_instance_shader_parameter("par", Vector4(2.6 * p, 0.0, 0.37, 1.0)); _halo.set_instance_shader_parameter("cor", Vector4(HALO.r, HALO.g, HALO.b, 0.50 * p)); _miolo.set_instance_shader_parameter("par", Vector4(1.15 * p, 1.0, 0.37, 1.0)); _miolo.set_instance_shader_parameter("cor", Vector4(MIOLO.r, MIOLO.g, MIOLO.b, 0.75 * p)); _luz.light_energy = 1.5 * p
