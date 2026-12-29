class_name HeroiGolpes
extends RefCounted
## O corpo muda com o golpe especial escolhido: cristal no chifre (raio), espinhos na casca (abalo), hastes nas costas e nervura acesa nas asas (trovão), pétalas em volta da lanterna (enxame).
## Cada caminho tem peças só dele. Tudo cresce da raiz e se recolhe devagar; nada aparece de um quadro para o outro. HeroiModelo monta e chama a cada quadro.
const COR := {"raio": Color(1.0, 0.62, 0.20), "abalo": Color(1.0, 0.45, 0.10), "trovao": Color(0.36, 0.56, 1.0), "enxame": Color(1.0, 0.62, 0.20)}
var _g: Array[Dictionary] = []; var _m := {}; var _arcos: Array[MeshInstance3D] = []; var _hastes: Array[Vector3] = []; var _corpo: Node3D; var _cabeca: Node3D; var _sol: MeshInstance3D; var _solta := 0.0; var _carga := 0.0; var peso := {"raio": 0.0, "abalo": 0.0, "trovao": 0.0, "enxame": 0.0}
var golpe := ""; var via := ""

func montar(corpo: Node3D, cabeca: Node3D, abdome: Node3D, elitro: Array[Node3D]) -> void:
	_corpo = corpo; _cabeca = cabeca; var tipo := {"raio": 0, "abalo": 1, "enxame": 2, "trovao": 3}
	for k: String in tipo: _m[k] = HeroiOficina.mat("golpe", {"tipo": tipo[k], "cor": COR[k]})
	# ---- cristal, na forquilha do chifre
	var cr := _cristal(); var eixo := Vector3(0, 0.90, -0.42).normalized(); var o := Vector3(0, 0.50, -0.385)
	_grupo("raio", "", cabeca, cr, [_t(o, eixo, 0.36, 0.062), _t(o + Vector3(0.030, -0.01, 0.0), Vector3(0.45, 0.9, -0.2), 0.17, 0.032), _t(o + Vector3(-0.030, -0.01, 0.0), Vector3(-0.45, 0.9, -0.2), 0.15, 0.030), _t(o + Vector3(0, -0.03, -0.03), Vector3(0, 0.55, -0.85), 0.16, 0.030)])
	_grupo("raio", "prisma", cabeca, cr, [_t(o + Vector3(0.035, -0.02, 0), Vector3(0.62, 0.80, -0.35), 0.36, 0.050), _t(o + Vector3(-0.035, -0.02, 0), Vector3(-0.62, 0.80, -0.35), 0.36, 0.050), _t(o + Vector3(0.02, -0.12, -0.02), Vector3(0.5, 0.4, -0.75), 0.15, 0.028), _t(o + Vector3(-0.02, -0.12, -0.02), Vector3(-0.5, 0.4, -0.75), 0.15, 0.028)])
	_grupo("raio", "agulha", cabeca, cr, [_t(o + eixo * 0.12, eixo, 0.62, 0.044), _t(o + eixo * 0.10 + Vector3(0, 0, 0.03), Vector3(0, 0.95, 0.10), 0.26, 0.026), _t(o + Vector3(0, -0.16, -0.02), Vector3(0, 0.30, -0.95), 0.20, 0.026)])
	# ---- espinhos e placas, pela casca
	var es := _cone(0.55); var pl := _placa(); var me: Mesh = HeroiOficina.malha("elitro"); var mt: Mesh = HeroiOficina.malha("torax")
	for e: Node3D in elitro:
		var a: Array = []; var b: Array = []; var c: Array = []
		for i in 6: var z := 0.075 + i * 0.075; var p := _sobre(me, 0.035, z); a.append(_t(p - Vector3(0, 0.012, 0), Vector3(0.16, 0.90, 0.52), 0.215 - 0.018 * absf(i - 2.0), 0.030))
		for i in 5: var z := 0.10 + i * 0.078; var p := _sobre(me, 0.115, z); b.append(_t(p - Vector3(0.004, 0.012, 0), Vector3(0.72, 0.62, 0.50), 0.27 - 0.022 * absf(i - 1.5), 0.026)); b.append(_t(_sobre(me, 0.150, z + 0.03) - Vector3(0.006, 0.006, 0), Vector3(0.95, 0.12, 0.40), 0.13, 0.020))
		for i in 6: var z := 0.035 + i * 0.076; for x: float in [0.030, 0.108]: c.append(_t(_sobre(me, x, z) - Vector3(0, 0.016, 0), Vector3(0.10 + x * 3.2, 0.42, 0.95), 0.150, 0.070))
		_grupo("abalo", "", e, es, a); _grupo("abalo", "espinheiro", e, es, b); _grupo("abalo", "casulo", e, pl, c)
	var dorso: Array = []; for i in 4: var z := -0.27 + i * 0.085; for s: float in [1.0, -1.0]: dorso.append(_t(_sobre(mt, 0.065 * s, z) - Vector3(0, 0.014, 0), Vector3(0.34 * s, 0.90, 0.36), 0.19 + 0.016 * i, 0.030))
	_grupo("abalo", "", corpo, es, dorso)
	var om: Array = []; for s: float in [1.0, -1.0]: for i in 3: om.append(_t(_sobre(mt, (0.17 + 0.03 * i) * s, -0.20 + i * 0.07) - Vector3(0.01 * s, 0.014, 0), Vector3(0.95 * s, 0.50, 0.25 * i), 0.24 - 0.03 * i, 0.030))
	_grupo("abalo", "espinheiro", corpo, es, om)
	var pt: Array = []; for i in 4: var z := -0.30 + i * 0.080; for x: float in [-0.12, 0.0, 0.12]: pt.append(_t(_sobre(mt, x, z) - Vector3(0, 0.018, 0), Vector3(x * 3.0, 0.42, 0.95), 0.155, 0.078))
	_grupo("abalo", "casulo", corpo, pl, pt)
	# ---- hastes de raio, do dorso para trás e para cima
	for s: float in [1.0, -1.0]:
		var raiz := Vector3(0.115 * s, 0.215, -0.10); _grupo("trovao", "", corpo, _haste([Vector3.ZERO, Vector3(0.10 * s, 0.17, 0.02), Vector3(0.13 * s, 0.34, 0.12), Vector3(0.09 * s, 0.50, 0.27)], [[1, Vector3(0.13 * s, 0.10, -0.05)], [2, Vector3(0.14 * s, 0.07, 0.03)]]), [Transform3D(Basis.IDENTITY, raiz)]); _hastes.append(raiz + Vector3(0.09 * s, 0.50, 0.27))
		var r2 := Vector3(0.165 * s, 0.120, 0.0); _grupo("trovao", "corrente", corpo, _haste([Vector3.ZERO, Vector3(0.17 * s, 0.07, 0.05), Vector3(0.30 * s, 0.05, 0.19), Vector3(0.36 * s, 0.13, 0.36)], [[1, Vector3(0.10 * s, 0.12, 0.0)], [2, Vector3(0.13 * s, -0.05, 0.02)]]), [Transform3D(Basis.IDENTITY, r2)]); _hastes.append(r2 + Vector3(0.36 * s, 0.13, 0.36))
		var r3 := Vector3(0.050 * s, 0.245, -0.20); _grupo("trovao", "tempestade", corpo, _haste([Vector3.ZERO, Vector3(0.05 * s, 0.22, 0.04), Vector3(0.15 * s, 0.42, 0.06), Vector3(0.13 * s, 0.66, 0.16)], [[1, Vector3(0.10 * s, 0.12, -0.06)], [2, Vector3(0.12 * s, 0.13, -0.02)], [2, Vector3(-0.07 * s, 0.15, 0.03)]]), [Transform3D(Basis.IDENTITY, r3)]); _hastes.append(r3 + Vector3(0.13 * s, 0.66, 0.16))
	_pontos.clear(); var fm := ShaderMaterial.new(); fm.shader = load("res://shaders/golpe_feixe.gdshader"); fm.set_shader_parameter("ruido", HeroiOficina.tex("ruido"))
	for i in 3: var q := QuadMesh.new(); q.size = Vector2.ONE; q.material = fm; var n := MeshInstance3D.new(); n.mesh = q; n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; n.custom_aabb = AABB(Vector3.ONE * -3, Vector3.ONE * 6); n.visible = false; corpo.add_child(n); _arcos.append(n)
	# ---- pétalas, em volta da lanterna
	var pe := _petala(); var cen := Vector3(0, -0.045, 0.235); var roda := func(q: int, r: float, comp: float, larg: float, abre: float, z: float, gira: float) -> Array:
		var l: Array = []
		for i in q: var a := (i + gira) * TAU / q; var f := Vector3(sin(a), cos(a), 0); var curto := 1.0 - 0.30 * maxf(0.0, f.y); l.append(_t(cen + f * Vector3(r, r * 0.82, 0) + Vector3(0, 0, z), (f * abre + Vector3(0, 0, 1)).normalized(), comp * curto, larg, f))
		return l
	_grupo("enxame", "", abdome, pe, roda.call(6, 0.150, 0.30, 0.105, 0.85, 0.0, 0.5))
	_grupo("enxame", "colmeia", abdome, pe, roda.call(7, 0.165, 0.21, 0.090, 1.9, -0.05, 0.0)); var bolas: Array = []; for i in 7: var a := i * TAU / 7.0; bolas.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE * 0.030), cen + Vector3(sin(a) * 0.155, cos(a) * 0.125, 0.085)))
	_grupo("enxame", "colmeia", abdome, _bola(), bolas)
	_grupo("enxame", "sol", abdome, pe, roda.call(11, 0.155, 0.42, 0.045, 1.25, -0.02, 0.25))
	var sm := SphereMesh.new(); sm.radius = 1.0; sm.height = 2.0; sm.radial_segments = 24; sm.rings = 12; var em := ShaderMaterial.new(); em.shader = load("res://shaders/golpe_esfera.gdshader"); em.set_shader_parameter("ruido", HeroiOficina.tex("ruido")); sm.material = em; _sol = MeshInstance3D.new(); _sol.mesh = sm; _sol.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _sol.position = Vector3(0, -0.085, 0.63); _sol.visible = false; _sol.scale = Vector3.ONE * 0.0005; abdome.add_child(_sol)
func materiais() -> Array: return _m.values()
func _t(p: Vector3, d: Vector3, comp: float, larg: float, cima := Vector3.ZERO) -> Transform3D: # Y ao longo de d; Z da peça olha para `cima`
	var y := d.normalized(); var z := cima if cima != Vector3.ZERO else (Vector3.FORWARD if absf(y.z) < 0.92 else Vector3.UP); var x := y.cross(z).normalized(); return Transform3D(Basis(x * larg, y * comp, x.cross(y).normalized() * larg), p)
func _grupo(g: String, v: String, pai: Node3D, malha: Mesh, ts: Array) -> void:
	var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.mesh = malha; mm.instance_count = ts.size(); var n := MultiMeshInstance3D.new(); n.multimesh = mm; n.material_override = _m[g]; n.visible = false; n.name = "golpe_%s_%s_%d" % [g, v if v != "" else "base", _g.size()]; n.custom_aabb = AABB(Vector3.ONE * -1.2, Vector3.ONE * 2.4); pai.add_child(n); _g.append({"g": g, "v": v, "n": n, "mm": mm, "t": ts, "k": 0.0, "posto": -1.0})
var _pontos := {}
func _de(m: Mesh) -> PackedVector3Array: # os vértices de uma peça, um a cada três: basta para achar a altura da casca
	if not _pontos.has(m):
		var l := PackedVector3Array(); for s in m.get_surface_count(): var v: PackedVector3Array = m.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]; for i in range(0, v.size(), 3): l.append(v[i])
		_pontos[m] = l
	return _pontos[m]
func _sobre(m: Mesh, x: float, z: float) -> Vector3: # o ponto mais alto da casca perto de (x, z)
	var r := Vector3(x, -9, z); var melhor := 9.0
	for v in _de(m): if absf(v.x - x) < 0.022 and absf(v.z - z) < 0.022 and v.y > r.y: r = v; melhor = 0.0
	if melhor > 1.0: for v in _de(m): var d := Vector2(v.x - x, v.z - z).length() - v.y * 0.15; if d < melhor: melhor = d; r = v
	return r
# ---- malhas, todas com a raiz em 0 e a ponta em 1 no eixo Y
func _torno(perfil: Array, lados: int, liso: bool, curva := 0.0) -> ArrayMesh: # perfil: [y, raio]
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in perfil.size() - 1: for k in lados: for q: Array in [[i, k], [i + 1, k], [i + 1, k + 1], [i, k], [i + 1, k + 1], [i, k + 1]]:
		var y: float = perfil[q[0]][0]; var r: float = perfil[q[0]][1]; var a: float = q[1] * TAU / lados; st.set_smooth_group(0 if liso else 4294967295); st.set_uv(Vector2(q[1] / float(lados), y)); st.add_vertex(Vector3(cos(a) * r, y, sin(a) * r - curva * y * y))
	st.generate_normals(); return st.commit()
func _cristal() -> ArrayMesh: return _torno([[0.0, 0.35], [0.12, 0.95], [0.66, 1.0], [0.86, 0.62], [1.0, 0.0]], 6, false)
func _cone(curva: float) -> ArrayMesh:
	var p: Array = []; for i in 9: var y := i / 8.0; p.append([y, pow(1.0 - y, 0.75) * (1.0 + 0.35 * exp(-y * 9.0))])
	return _torno(p, 9, true, -curva * 1.6)
func _bola() -> ArrayMesh:
	var p: Array = []; for i in 9: var a := i * PI / 8.0; p.append([0.5 - 0.5 * cos(a), sin(a) * 0.5])
	return _torno(p, 12, true)
func _folha(larg: Callable, prof: Callable, ny: int, nx: int) -> ArrayMesh: # superfície fina, dos dois lados
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); var p := func(i: int, k: int, l: float) -> Vector3: var y := i / float(ny); var x := (k / float(nx) - 0.5) * 2.0; return Vector3(x * float(larg.call(y)), y, float(prof.call(x, y)) + l)
	for l: float in [0.02, -0.02]: for i in ny: for k in nx:
		var o: Array = [[i, k], [i + 1, k], [i + 1, k + 1], [i, k], [i + 1, k + 1], [i, k + 1]]; if l < 0.0: o.reverse()
		for q: Array in o: st.set_smooth_group(1 if l > 0.0 else 2); st.set_uv(Vector2(q[1] / float(nx), q[0] / float(ny))); st.add_vertex(p.call(q[0], q[1], l))
	st.generate_normals(); return st.commit()
func _petala() -> ArrayMesh: return _folha(func(y: float) -> float: return sin(PI * pow(clampf(y * 0.97 + 0.03, 0, 1), 0.72)) * 0.98 + 0.02, func(x: float, y: float) -> float: return 0.55 * y * y * y + 0.30 * x * x * (1.0 - y * 0.6) - 0.5 * sin(PI * y) * 0.5, 12, 8)
func _placa() -> ArrayMesh: return _folha(func(y: float) -> float: return sqrt(maxf(0.0, 1.0 - pow(y, 3.2))) * (0.72 + 0.28 * sin(PI * minf(1.0, y + 0.25))), func(x: float, y: float) -> float: return 0.42 * (1.0 - x * x) * (0.35 + 0.65 * sin(PI * clampf(y * 0.9 + 0.1, 0, 1))), 9, 8)
func _haste(eixo: Array, galhos: Array) -> ArrayMesh:
	var st := SurfaceTool.new(); st.begin(Mesh.PRIMITIVE_TRIANGLES); _tubo(st, eixo, 0.026, 0.0, 1.0)
	for g: Array in galhos: var a: Vector3 = eixo[g[0]]; var d: Vector3 = g[1]; _tubo(st, [a, a + d * 0.45 + Vector3(0, 0.012, 0), a + d], 0.015, 0.25 * g[0], 1.0)
	st.generate_normals(); return st.commit()
func _tubo(st: SurfaceTool, eixo: Array, raio: float, y0: float, y1: float) -> void:
	var c := Curve3D.new(); for i in eixo.size(): var ant: Vector3 = eixo[maxi(0, i - 1)]; var seg: Vector3 = eixo[mini(eixo.size() - 1, i + 1)]; var t := (seg - ant) / 6.0; c.add_point(eixo[i], -t, t)
	var L := c.get_baked_length(); var n := 14; var la := 7; var an: Array = []
	for i in n + 1:
		var k := i / float(n); var p := c.sample_baked(L * k); var d := (c.sample_baked(minf(L, L * k + 0.01)) - c.sample_baked(maxf(0.0, L * k - 0.01))).normalized(); var x := d.cross(Vector3(0.31, 0.2, 0.93)).normalized(); var z := d.cross(x); var r := raio * (1.0 - 0.80 * k) * (1.0 + 0.16 * absf(sin(k * 19.0))); if i == n: r = 0.0
		var l: Array = []; for j in la: var a := j * TAU / la; l.append(p + (x * cos(a) + z * sin(a)) * r)
		an.append([l, lerpf(y0, y1, k)])
	for i in n: for j in la: for q: Array in [[i, j], [i + 1, j + 1], [i + 1, j], [i, j], [i, j + 1], [i + 1, j + 1]]: st.set_smooth_group(0); st.set_uv(Vector2(float(q[1]) / la, an[q[0]][1])); st.add_vertex(an[q[0]][0][q[1] % la])

## carga e solta: 0 a 1. ja: troca na hora (ao carregar um jogo)
func mostrar(dt: float, carga: float, solta: float, rei: float, apagado: float, ja := false) -> void:
	_solta = lerpf(_solta, solta, 1.0 - exp(-dt * 14.0)); _carga = lerpf(_carga, carga * carga, 1.0 - exp(-dt * 6.0))
	for k: String in peso: peso[k] = (1.0 if golpe == k else 0.0) if ja else move_toward(peso[k], 1.0 if golpe == k else 0.0, dt * 1.5)
	for q: Dictionary in _g:
		var quer: float = 1.0 if golpe == q.g and (q.v == "" or q.v == via) else 0.0
		if q.g == "raio" and q.v == "" and golpe == "raio" and via == "agulha": quer = 0.55
		if q.g == "enxame" and q.v == "" and golpe == "enxame" and via == "sol": quer = 0.75
		q.k = quer if ja else move_toward(q.k, quer, dt * 1.5); (q.n as Node3D).visible = q.k > 0.01
		if absf(q.k - q.posto) < 0.0005: continue
		q.posto = q.k; var mm: MultiMesh = q.mm; var ts: Array = q.t
		for i in ts.size(): var atraso := 0.35 * i / maxf(1.0, ts.size()); var s := clampf((q.k * 1.35 - atraso), 0.0, 1.0); s = smoothstep(0.0, 1.0, s) * (1.0 + 0.16 * sin(s * PI)); var t: Transform3D = ts[i]; mm.set_instance_transform(i, Transform3D(t.basis.scaled_local(Vector3(0.3 + 0.7 * s, maxf(s, 0.001), 0.3 + 0.7 * s) if s > 0.001 else Vector3.ONE * 0.0001), t.origin))
	for k: String in _m: if peso[k] > 0.01 or golpe == k: var m: ShaderMaterial = _m[k]; m.set_shader_parameter("carga", _carga * (1.0 - 0.8 * apagado)); m.set_shader_parameter("solta", _solta); m.set_shader_parameter("rei", rei); m.set_shader_parameter("luz", 1.0 - 0.85 * apagado)
	# faíscas entre as hastes
	var f: float = peso.trovao * (0.10 + 0.55 * _carga + 0.8 * _solta) * (1.0 - apagado)
	for i in 3:
		var n := _arcos[i]; var ativa := i == 0 or i == 1 and via == "corrente" or i == 2 and via == "tempestade"; n.visible = ativa and f > 0.03 and fposmod(Time.get_ticks_msec() * 0.001 * (1.3 + i * 0.4) + i * 0.37, 1.0) < 0.35 + 0.65 * maxf(_carga, _solta)
		if n.visible: var par: Array = [[0, 3], [0, 1], [2, 5]][i]; var a := _corpo.global_transform * _hastes[par[0]]; var b := _corpo.global_transform * _hastes[par[1]]; n.set_instance_shader_parameter("de", Vector4(a.x, a.y, a.z, i * 0.3)); n.set_instance_shader_parameter("ate", Vector4(b.x, b.y, b.z, 0)); n.set_instance_shader_parameter("par", Vector4(0.7, f, 0.0, 1))
	var ks: float = peso.enxame if via == "sol" and golpe == "enxame" else 0.0; var es := _sol.scale.x; es = move_toward(es, 0.070 * ks * (0.75 + 0.45 * _carga), dt * 0.09); _sol.visible = es > 0.002; _sol.scale = Vector3.ONE * maxf(es, 0.0005); _sol.set_instance_shader_parameter("par", Vector4(0, (0.6 + 0.6 * _carga) * (1.0 - 0.85 * apagado), 0, 0))
## a ponta do chifre no mundo: é dali que o raio sai
func ponta() -> Vector3: return _cabeca.global_transform * (_desvio + Vector3(0, 0.50, -0.385) + Vector3(0, 0.90, -0.42).normalized() * (0.74 if via == "agulha" else 0.36))
## o cristal do Raio de Sol nasce na ponta do chifre, e cada besouro tem o seu
var _desvio := Vector3.ZERO
func poe_ponta(d: Vector3) -> void:
	if d.is_equal_approx(_desvio): return
	_desvio = d
	for q: Dictionary in _g: if q.g == "raio": (q.n as Node3D).position = d
