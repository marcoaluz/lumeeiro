class_name MarDeCopas
extends Node3D
## O que existe acima da mata: o mar de copas, a coroa da Árvore-Mãe e as luzes que sobem no fim. Só aparece na fuga e no amanhecer.
const ALTURA := 176.0; var _luzes: ShaderMaterial; var _k := 0.0
func montar() -> void:
	var pl := PlaneMesh.new(); pl.size = Vector2(1900, 1900); pl.subdivide_width = 620; pl.subdivide_depth = 620; var m := ShaderMaterial.new(); m.shader = preload("res://shaders/copas.gdshader"); m.set_shader_parameter("ruido_t", load("res://assets/texturas/mata_ruido.png"))
	var g := MeshInstance3D.new(); g.mesh = pl; g.material_override = m; g.position.y = ALTURA; g.custom_aabb = AABB(Vector3(-950, -40, -950), Vector3(1900, 130, 1900)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g)
	var rg := RandomNumberGenerator.new(); rg.seed = 5; var q := QuadMesh.new(); q.size = Vector2(1.6, 1.6); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = 420
	for i in 420: var r := 25.0 + 230.0 * sqrt(rg.randf()); var a := rg.randf() * TAU; mm.set_instance_transform(i, Transform3D(Basis.IDENTITY, Vector3(cos(a) * r, ALTURA + 8.0 + rg.randf() * 8.0, sin(a) * r))); mm.set_instance_custom_data(i, Color(rg.randf(), rg.randf(), rg.randf(), rg.randf()))
	_luzes = ShaderMaterial.new(); _luzes.shader = preload("res://shaders/luzes_final.gdshader"); var l := MultiMeshInstance3D.new(); l.multimesh = mm; l.material_override = _luzes; l.custom_aabb = AABB(Vector3(-400, 100, -400), Vector3(800, 300, 800)); l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(l); visible = false
## coroa da Árvore-Mãe, feita com as mesmas moitas do dossel
func coroa(malha: Mesh, mat: Material) -> void:
	var rg := RandomNumberGenerator.new(); rg.seed = 21; var n := 150; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malha; mm.instance_count = n
	for i in n:
		var a := i * 2.39996; var u := (i + 0.5) / n; var r := 62.0 * sqrt(1.0 - pow(1.0 - u, 2.0)); var y := 206.0 + 46.0 * (1.0 - u) + rg.randf_range(-4, 4); var e := rg.randf_range(26, 40)
		mm.set_instance_transform(i, Transform3D(Basis.from_euler(Vector3(rg.randf_range(-0.5, 0.5), rg.randf() * TAU, rg.randf_range(-0.5, 0.5))).scaled(Vector3(e, e * 0.8, e)), Vector3(cos(a) * r, y, sin(a) * r))); mm.set_instance_custom_data(i, Color(rg.randf(), rg.randf(), rg.randf(), rg.randf()))
	var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = mat; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g)
func mostrar(fuga: bool, dia: bool, dt: float) -> void: visible = fuga or dia; _k = _k + dt if dia else 0.0; _luzes.set_shader_parameter("k", _k)
