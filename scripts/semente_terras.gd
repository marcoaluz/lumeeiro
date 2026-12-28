class_name SementeTerras
extends Node3D
## O desenho das sementes das quatro terras. Quem fala com o jogo é SementeModelo (propriedade `tipo`).
const COR := {"fatuo": [Color(0.10, 0.86, 0.56), Color(0.78, 1.0, 0.86)], "sol": [Color(1.0, 0.52, 0.06), Color(1.0, 0.90, 0.60)], "casulo": [Color(1.0, 0.62, 0.24), Color(1.0, 0.90, 0.70)], "estrela": [Color(0.62, 0.72, 1.0), Color(1.0, 0.99, 0.96)]}
const CEU := Vector3(17, 58, -13); const CAI := 1.35 # de onde a estrela cai e em quanto tempo
var tipo := ""; var _corpo: MeshInstance3D; var _luz: OmniLight3D; var _q: Array[MeshInstance3D] = []; var _m: Array[ShaderMaterial] = []; var _cauda: MeshInstance3D; var _ms: ShaderMaterial; var _fase := 0.0; var _queda := -1.0; var _rastro := PackedVector3Array(); var _bate := 0.0
func montar(t: String) -> void:
	tipo = t; _fase = randf() * TAU; var c: Array = COR[t]
	_luz = OmniLight3D.new(); _luz.light_color = (c[0] as Color).lerp(c[1], 0.35); _luz.omni_range = 15.0; _luz.distance_fade_enabled = true; _luz.distance_fade_begin = 70.0; _luz.distance_fade_length = 30.0; add_child(_luz)
	match t:
		"fatuo": _placa(0, 6.0); _placa(1, 3.4); for i in 4: _placa(1, 0.75)
		"sol":
			_placa(2, 6.4); var s := SphereMesh.new(); s.radius = 0.5; s.height = 1.0; s.radial_segments = 40; s.rings = 22; _ms = ShaderMaterial.new(); _ms.shader = preload("res://shaders/semente_sol.gdshader"); _ms.set_shader_parameter("ruido", HeroiOficina.tex("ruido")); _ms.set_shader_parameter("fase", _fase); _corpo = _malha(s, _ms); for i in 7: _placa(0, 0.42)
		"casulo": _corpo = _malha(BichoTerras.malhas()["casulo"], null); _corpo.scale = Vector3.ONE * 1.35; _placa(0, 5.6)
		"estrela": _corpo = _malha(BichoTerras.malhas()["estrela"], null); _corpo.scale = Vector3.ONE * 1.1; _placa(3, 5.4); var p := PlaneMesh.new(); p.size = Vector2.ONE; p.subdivide_depth = 10; var mc := ShaderMaterial.new(); mc.shader = preload("res://shaders/semente_cauda.gdshader"); mc.set_shader_parameter("ruido", HeroiOficina.tex("ruido")); mc.set_shader_parameter("cor", c[0]); _cauda = _malha(p, mc); _cauda.custom_aabb = AABB(Vector3.ONE * -90, Vector3.ONE * 180)
func _malha(m: Mesh, mat: Material) -> MeshInstance3D:
	var n := MeshInstance3D.new(); n.mesh = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visibility_range_end = 0.0; if mat != null: n.material_override = mat
	add_child(n); return n
func _placa(forma: int, tam: float) -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var m := ShaderMaterial.new(); m.shader = preload("res://shaders/semente_terras.gdshader"); m.set_shader_parameter("ruido", HeroiOficina.tex("ruido")); m.set_shader_parameter("forma", forma); m.set_shader_parameter("cor", COR[tipo][0]); m.set_shader_parameter("miolo", COR[tipo][1]); m.set_shader_parameter("fase", fposmod(_fase + _q.size() * 1.7, 10.0)); m.set_shader_parameter("longe", 0.012 if tam > 2.0 else 0.0); var n := _malha(q, m); n.scale = Vector3.ONE * tam; n.extra_cull_margin = 3.0; _q.append(n); _m.append(m)
## k: 1 inteira, 0 já virou luz do herói
var _antes := Vector3.INF
func mostrar(tem: bool, heroi: Vector3, k: float, t: float, dt: float) -> void:
	var ts := t + _fase; var some := 1.0 if tem else k; var pul := 0.88 + 0.12 * sin(ts * 2.2); var enc := 0.45 + 0.55 * some; _luz.light_energy = (2.6 * pul) if tem else 4.4 * k; for m in _m: m.set_shader_parameter("forca", some * pul)
	match tipo:
		"fatuo": # dança: vagueia e de repente dispara para o lado
			var pulo := sin(ts * 0.9) * smoothstep(0.55, 0.95, sin(ts * 0.63 + 1.0)); var o := Vector3(sin(ts * 0.8) * 0.45 + pulo * 0.9, sin(ts * 1.3) * 0.30, cos(ts * 0.67) * 0.45) * some; _q[1].position = o + Vector3.UP * 0.45; _q[0].position = o; _luz.position = o; _q[1].scale = Vector3(3.4, 3.4 * (1.0 + 0.12 * sin(ts * 5.0)), 3.4) * enc; _q[0].scale = Vector3.ONE * 6.0 * enc
			for i in 4: var a := ts * (1.1 + 0.22 * i) + i * 1.6; _q[i + 2].position = o * 0.6 + Vector3(cos(a) * (1.0 + 0.25 * i), 0.4 + sin(a * 1.7) * 0.55, sin(a) * (1.0 + 0.25 * i)) * enc
		"sol":
			var o := Vector3(0, sin(ts * 1.1) * 0.22, 0); _corpo.position = o; _corpo.rotation = Vector3(sin(ts * 0.7) * 0.18, ts * 0.5, cos(ts * 0.6) * 0.18); _corpo.scale = Vector3.ONE * enc * 1.15; _ms.set_shader_parameter("vida", 0.5 + 0.5 * some); _q[0].position = o + Vector3.UP * 0.08; _q[0].scale = Vector3.ONE * 5.6 * enc * (1.0 + 0.04 * sin(ts * 3.0)); _luz.position = o
			for i in 7: var u := ts * 1.9 - i * 0.17; _q[i + 1].position = o + Vector3(cos(u) * 1.15, sin(u * 0.7) * 0.5, sin(u) * 1.15) * enc; _q[i + 1].scale = Vector3.ONE * 0.62 * (1.0 - i / 7.5) * enc # rastro que gira em volta
		"casulo":
			var o := Vector3(sin(ts * 0.8) * 0.10, sin(ts * 1.2) * 0.08, 0); var bate := pow(maxf(0.0, sin(ts * 1.9)), 6.0) + 0.5 * pow(maxf(0.0, sin(ts * 1.9 - 0.55)), 6.0); _corpo.position = o; _corpo.rotation = Vector3(sin(ts * 0.9) * 0.10, sin(ts * 0.35) * 0.6, cos(ts * 0.7) * 0.10); _corpo.scale = Vector3.ONE * 1.35 * enc * (1.0 + 0.03 * bate); _corpo.set_instance_shader_parameter(&"luz", Vector4(0.35 + 0.65 * bate + (1.0 - some), 0, 0, 0)); _q[0].position = o; _q[0].scale = Vector3.ONE * (4.9 + 1.1 * bate) * enc; _luz.light_energy *= 0.75 + 0.6 * bate
		"estrela": # quem move a estrela é a regra; aqui a cauda cresce com a velocidade da queda e a chegada dá um clarão
			var cai := (_antes.y - global_position.y) / maxf(dt, 0.001) if _antes.is_finite() and dt > 0.0 else 0.0; _antes = global_position; var risco := clampf((cai - 6.0) / 30.0, 0.0, 1.0) if cai < 400.0 else 0.0
			if risco > 0.05: _queda = CAI * 0.5; _bate = 1.0
			else: _queda = CAI; _bate = maxf(0.0, _bate - dt * 1.3)
			_poe_estrela(Vector3(0, sin(ts * 0.9) * 0.18, 0), maxf(risco, _bate if risco <= 0.05 else 0.0), ts, some)
func _poe_estrela(o: Vector3, risco: float, ts: float, some: float) -> void:
	var alto := _queda < 0.0; _corpo.visible = not alto; _corpo.position = o; _corpo.rotation = Vector3(ts * 0.4, ts * 0.7, 0); _corpo.scale = Vector3.ONE * 1.1 * (0.45 + 0.55 * some) * (1.0 + 0.5 * _bate); _corpo.set_instance_shader_parameter(&"luz", Vector4(0.25 + 0.75 * _bate, 0, 0, 0)); _q[0].position = o; _q[0].scale = Vector3.ONE * (3.4 if alto else 6.0 + 6.0 * _bate) * (0.5 + 0.5 * some); _luz.position = o; _luz.light_energy += 9.0 * _bate
	var g := global_position; var dir := CEU.normalized(); var comp := 26.0 * risco if _queda < CAI else 1.0 + 22.0 * risco; _cauda.visible = not alto; _cauda.set_instance_shader_parameter("cabeca", Vector4(g.x + o.x, g.y + o.y, g.z + o.z, 0.55 if _queda < CAI else 0.30)); var p := g + o + dir * (comp + 1.6); _cauda.set_instance_shader_parameter("ponta", Vector4(p.x, p.y, p.z, (0.30 + 0.70 * risco) * some))
