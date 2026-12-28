class_name PolenTrilha
extends Node3D
## Corrente de grãos de pólen a seguir em voo. mostrar(pontos, pegos, dt): pontos no mundo, pegos = índice do próximo grão (os anteriores já foram). Lista vazia esconde tudo.
const MAX := 48; const PO := 96
var _g := MultiMesh.new(); var _h: Array[MeshInstance3D] = []; var _p := MultiMesh.new(); var _luz := OmniLight3D.new(); var _anel: MeshInstance3D; var _t := 0.0; var _ant := -1; var _pop: Array = []; var _ali := Vector3.ZERO; var _nasce := 0.0
func _ready() -> void:
	top_level = true; global_transform = Transform3D.IDENTITY
	for d: Array in [[_g, BichoTerras.malhas()["polen"], MAX, null], [_p, _quad(0.17), PO, EfeitosTerras._mat("part", {"forma": 5})]]:
		var m: MultiMesh = d[0]; m.transform_format = MultiMesh.TRANSFORM_3D; m.use_colors = d[0] == _p; m.mesh = d[1]; m.instance_count = d[2]; m.visible_instance_count = 0; var n := MultiMeshInstance3D.new(); n.multimesh = m; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3.ONE * -500, Vector3.ONE * 1000); if d[3] != null: n.material_override = d[3]
		add_child(n)
	_anel = _placa(4, 3.0); for i in 4: _h.append(_placa(0, 2.0))
	_luz.light_color = Color(1.0, 0.74, 0.30); _luz.omni_range = 11.0; _luz.light_energy = 2.2; _luz.visible = false; add_child(_luz); visible = false
func _quad(t: float) -> QuadMesh: var q := QuadMesh.new(); q.size = Vector2.ONE * t; return q
func _placa(forma: int, tam: float) -> MeshInstance3D: var m := ShaderMaterial.new(); m.shader = preload("res://shaders/semente_terras.gdshader"); m.set_shader_parameter("ruido", HeroiOficina.tex("ruido")); m.set_shader_parameter("forma", forma); m.set_shader_parameter("cor", Color(1.0, 0.62, 0.10)); m.set_shader_parameter("miolo", Color(1.0, 0.92, 0.62)); var n := MeshInstance3D.new(); n.mesh = _quad(1.0); n.material_override = m; n.scale = Vector3.ONE * tam; n.extra_cull_margin = 4.0; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.visible = false; add_child(n); return n
static func _curva(p: Array[Vector3], x: float) -> Vector3: var i := clampi(int(x), 0, p.size() - 2); return p[i].cubic_interpolate(p[i + 1], p[maxi(i - 1, 0)], p[mini(i + 2, p.size() - 1)], clampf(x - i, 0, 1))
func mostrar(pontos: Array[Vector3], pegos: int, dt: float) -> void:
	_t += dt
	if pontos.is_empty():
		visible = false; _ant = -1; _pop.clear(); _nasce = 0.0; return
	if not visible: visible = true; _ant = pegos
	_nasce = minf(_nasce + dt * 14.0, 60.0); var n := pontos.size(); pegos = clampi(pegos, 0, n)
	while _ant < pegos: _pop.append([pontos[_ant], 0.0]); _ant += 1
	_ant = pegos; var ng := 0
	for i in range(pegos, mini(n, pegos + MAX)): # os da frente maiores e mais firmes: puxam o olho pela fila
		var j := i - pegos; var cresce := clampf(_nasce - j, 0.0, 1.0); var e := (1.55 if j == 0 else lerpf(1.25, 0.85, minf(j / 10.0, 1.0))) * cresce * (1.0 + 0.10 * sin(_t * 3.5 - i * 0.7)); _g.set_instance_transform(ng, Transform3D(Basis.from_euler(Vector3(_t * 0.7 + i, _t * 0.9 + i * 2.0, 0)).scaled(Vector3.ONE * maxf(e, 0.001)), pontos[i] + Vector3.UP * 0.10 * sin(_t * 2.0 + i))); ng += 1
	_g.visible_instance_count = ng; var np := 0; var fim := mini(n - 1, pegos + 9)
	if n > 1 and pegos < n: # poeira que corre no sentido da trilha
		var ini := maxf(0.0, pegos - 0.6); var total := maxf(fim - ini, 0.001)
		for i in PO:
			var h := fposmod(i * 0.61803, 1.0); var x := ini + fposmod(h * total + _t * (0.75 + 0.5 * fposmod(i * 0.317, 1.0)), total); var k := (x - ini) / total; var o := Vector3(sin(i * 12.9 + _t * 1.3), sin(i * 7.3 + _t * 1.7), cos(i * 5.1 + _t * 1.1)) * (0.10 + 0.24 * fposmod(i * 0.733, 1.0)); var a := smoothstep(0.0, 0.05, k) * (1.0 - smoothstep(0.70, 1.0, k)) * clampf(_nasce - (x - pegos), 0, 1); _p.set_instance_transform(np, Transform3D(Basis.from_scale(Vector3.ONE * (0.35 + 0.9 * h) * maxf(a, 0.01)), _curva(pontos, x) + o)); _p.set_instance_color(np, Color(1.0, 0.72 + 0.16 * h, 0.18 + 0.25 * h, 0.95 * a)); np += 1
	_p.visible_instance_count = np
	var tem := pegos < n; _anel.visible = tem; _luz.visible = tem
	if tem: var p := pontos[pegos]; _ali = p if _ali.distance_to(p) > 14.0 else _ali.lerp(p, 1.0 - exp(-dt * 16.0)); _anel.global_position = _ali; _luz.global_position = _ali
	var vivos: Array = []; for q: Array in _pop: q[1] += dt * 3.2; if q[1] < 1.0: vivos.append(q)
	_pop = vivos
	for i in _h.size():
		var f := i < _pop.size(); _h[i].visible = f; if f: _h[i].global_position = _pop[i][0]; _h[i].scale = Vector3.ONE * (1.4 + 4.0 * float(_pop[i][1])); (_h[i].material_override as ShaderMaterial).set_shader_parameter("forca", 1.0 - float(_pop[i][1]))
