extends SceneTree
## Afina a ponta de baixo dos cipós pendurados, direto em assets/mata/cipos.res (a oficina inteira não precisa rodar; mata_semeia.py já faz igual nas próximas).
## Cada cipó pendurado tem 110 anéis de 8 vértices, de baixo para cima, e cor de vértice com r = 0,8 (os que abraçam o tronco têm 0,75).
## Uso: godot --headless --path . -s res://ferramentas/cipos_ponta.gd
const ARQ := "res://assets/mata/cipos.res"; const ANEIS := 110; const LADOS := 8; const LONGE := 3.2
func _init() -> void:
	var r: Resource = load(ARQ); if r.has_meta("ponta"): print("JA FEITO"); quit(); return
	var ms: Dictionary = r.get_meta("malhas"); var n := 0; var novas := {}
	for nome: String in ms:
		var m: ArrayMesh = ms[nome]; var im := ImporterMesh.new()
		for s in m.get_surface_count():
			var a := m.surface_get_arrays(s); var v: PackedVector3Array = a[Mesh.ARRAY_VERTEX]; var c: PackedColorArray = a[Mesh.ARRAY_COLOR]; var i := 0
			while i < v.size() and c[i].r < 0.775: i += 1
			if (v.size() - i) % (ANEIS * LADOS) != 0: print("FORMA INESPERADA ", nome, " ", v.size() - i); quit(1); return
			while i < v.size():
				var ant := Vector3.INF; var anda := 0.0
				for q in ANEIS:
					var o := i + q * LADOS; var meio := Vector3.ZERO; for k in LADOS - 1: meio += v[o + k] / float(LADOS - 1)
					if ant != Vector3.INF: anda += ant.distance_to(meio)
					ant = meio; if anda > LONGE: break
					var f := lerpf(0.05, 1.0, smoothstep(0.0, 1.0, sqrt(anda / LONGE))); for k in LADOS: v[o + k] = meio + (v[o + k] - meio) * f
				i += ANEIS * LADOS; n += 1
			a[Mesh.ARRAY_VERTEX] = v; a[Mesh.ARRAY_TANGENT] = null; im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a, [], {}, null, "", Mesh.ARRAY_FLAG_COMPRESS_ATTRIBUTES)
		im.generate_lods(60, 25, []); novas[nome] = im.get_mesh()
	r.set_meta("malhas", novas); r.set_meta("ponta", true); print(n, " cipós afinados ", error_string(ResourceSaver.save(r, ARQ, 0))); quit()
