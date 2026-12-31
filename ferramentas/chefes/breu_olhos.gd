extends SceneTree
## Afunda os três olhos laterais do Breu na casca (eram bolas coladas pela borda). Muda só a malha `olho` de chefe_breu.res; `breu.py` já nasce assim.
## Uso, uma vez só: godot --headless --path . -s res://ferramentas/chefes/breu_olhos.gd
const RES := "res://assets/malhas/chefe_breu.res"; const DIR := [Vector3.ZERO, Vector3(0.62, 0.22, -0.75), Vector3(0.86, 0.22, -0.42), Vector3(0.95, 0.20, -0.10)]
func _init() -> void:
	var r: Resource = load(RES); if r.has_meta("olhos_fundos"): print("já estava feito"); quit(); return
	var ms: Dictionary = r.get_meta("malhas"); var m: ArrayMesh = ms.olho; var ds: Array = (r.get_meta("dados") as Dictionary).olhos; var fmt := m.surface_get_format(0); var ar := m.surface_get_arrays(0); var v: PackedVector3Array = ar[Mesh.ARRAY_VERTEX]; var u: PackedVector2Array = ar[Mesh.ARRAY_TEX_UV2]; var n := 0
	for i in v.size():
		var q := roundi(u[i].x); if q < 1: continue
		var s := signf(u[i].y); var o: Array = ds[q]; var c := Vector3(o[0][0] * s, o[0][1], o[0][2]); var d: Vector3 = ((DIR[q] as Vector3) * Vector3(s, 1, 1)).normalized(); v[i] = c - d * float(o[1]) * 0.5 + (v[i] - c) * 1.12; n += 1
	ar[Mesh.ARRAY_VERTEX] = v; var nova := ArrayMesh.new(); nova.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar, [], {}, fmt); nova.custom_aabb = m.custom_aabb; ms.olho = nova; r.set_meta("malhas", ms); r.set_meta("olhos_fundos", true)
	print("vértices movidos ", n, " | formato ", fmt == nova.surface_get_format(0), " | ", error_string(ResourceSaver.save(r, RES, ResourceSaver.FLAG_COMPRESS))); quit()
