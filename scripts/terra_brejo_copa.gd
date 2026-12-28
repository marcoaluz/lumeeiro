class_name TerraBrejoCopa
extends Mata
## O que o Brejo e a Copa têm em comum com a mata: chão em setores, semeadura em MultiMesh, flores-lampião, a onda que acorda e as três qualidades.
## As malhas saem da oficina em ferramentas/terras/ (Python) e moram em assets/terras/<terra>/*.res; as plantas da mata são aproveitadas de assets/mata/plantas.res.
const TT := "res://assets/texturas/"
var terra := ""; var plantas := {}  # nome: [alcance, material, sombra, distância em que some a cópia leve]; ver PLANTAS da mata
var _inteiras: Array[String] = ["tronco_longe", "copa"]
func _tx(n: String) -> Texture2D: return load(TT + n)
## material com qualquer shader do projeto, já ligado ao relevo, ao ruído, ao relógio e à onda das flores
func _mt(nome: String, arq: String, extra := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % arq); m.set_shader_parameter("ruido_t", _t2("ruido.png")); m.set_shader_parameter("altura_t", _relevo)
	for k: String in extra: m.set_shader_parameter(k, extra[k])
	mats[nome] = m; todos.append(m); return m
func _carrega(partes: Array) -> Dictionary:
	var p := "res://assets/terras/%s/" % terra; var r := {}; for n: String in partes: ResourceLoader.load_threaded_request(p + n + ".res")
	for n: String in partes: r[n] = ResourceLoader.load_threaded_get(p + n + ".res")
	_relevo = ImageTexture.create_from_image((r.relevo as Resource).get_meta("altura")); return r
func _base_casca() -> Dictionary: return {"musgo_c": _t2("musgo_cor.jpg"), "musgo_r": _t2("musgo_rel.jpg"), "solo_c": _t2("solo_cor.jpg"), "solo_r": _t2("solo_rel.jpg"), "liquen_c": _t2("liquen_cor.webp"), "casca_c": _t2("casca_cor.jpg"), "casca_r": _t2("casca_rel.jpg"), "podre_c": _t2("podre_cor.jpg"), "podre_r": _t2("podre_rel.jpg")}
## chão em setores de 40, só onde o terreno passa de `minimo`
func _chao_acima(minimo: float, raio := 300.0) -> void:
	var ms := [_placa(160), _placa(80), _placa(20)]
	for i in 14: for j in 14:
		var c := Vector3((i - 7) * 40.0 + 20.0, 0, (j - 7) * 40.0 + 20.0); if Vector2(c.x, c.z).length() > raio: continue
		var lo := 1e9; var hi := -1e9; for a in 9: for b in 9: var h := MapaTerras.terreno(c.x + (a - 4) * 5.0, c.z + (b - 4) * 5.0); lo = minf(lo, h); hi = maxf(hi, h)
		if hi < minimo: continue
		for k in 3: var g := _peca(ms[k], mats.chao); g.position = c; g.custom_aabb = AABB(Vector3(-20, lo - 5, -20), Vector3(40, hi - lo + 9, 40)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if k < 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; chaos.append([g, k])
func _semeia_tudo(malhas: Dictionary, se: Resource) -> void:
	for n: String in plantas:
		if not se.has_meta("mm_" + n): continue
		var p: Array = plantas[n]; var buf: PackedFloat32Array = se.get_meta("mm_" + n); var st: PackedFloat32Array = se.get_meta("se_" + n); var mat: ShaderMaterial = mats[p[1]] if mats.has(p[1]) else _mat_de(n, p[1], p[0])
		for s in st.size() / 10:
			var a := int(st[s * 10]); var b := int(st[s * 10 + 1]); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malhas[n]; mm.instance_count = b - a; mm.buffer = buf.slice(a * 16, b * 16); var e := maxf(st[s * 10 + 8], st[s * 10 + 9]) * 1.2 + 0.5; var lo := Vector3(st[s * 10 + 2], st[s * 10 + 3], st[s * 10 + 4]); var hi := Vector3(st[s * 10 + 5], st[s * 10 + 6], st[s * 10 + 7]); mm.custom_aabb = AABB(lo, hi - lo).grow(e)
			var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = mat; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); setores.append([g, n, (hi - lo).length() * 0.5 + e])
## material de cada planta pelo tipo; as terras acrescentam os seus tipos antes de chamar este
func _mat_de(n: String, tipo: String, alc: float) -> ShaderMaterial: return _mat_planta(n, tipo, alc)
## nó da flor-lampião com a sua luz; `ml` = um material por superfície (os dois primeiros recebem abertura e vida)
func _flor_no(i: int, malha: Mesh, ml: Array, cor_luz: Color, y0: float, camada := 1) -> void:
	var f := Mapa.FLORES[i]; var n := Node3D.new(); n.position = Vector3(f.x, y0, f.y); n.rotation.y = i * 1.3; n.name = "Flor%d" % i; add_child(n); var g := MeshInstance3D.new(); g.mesh = malha; g.custom_aabb = AABB(Vector3(-14, -3, -14), Vector3(28, 27, 28)); g.layers = camada; n.add_child(g)
	for k in ml.size(): g.set_surface_override_material(k, ml[k])
	var l := OmniLight3D.new(); l.position = Vector3(0, ALTO_FLOR + 2.6, 0); l.light_color = cor_luz; l.omni_range = 46.0; l.omni_attenuation = 1.25; l.light_size = 0.6; l.light_energy = 0.0; l.light_volumetric_fog_energy = 1.6; l.distance_fade_enabled = true; l.distance_fade_begin = 190.0; l.distance_fade_length = 60.0; l.distance_fade_shadow = 90.0; l.visible = false; l.light_cull_mask = 0xFFFFF if camada == 1 else 0xFFFFF & ~camada; l.shadow_bias = 0.06; l.shadow_normal_bias = 2.0; n.add_child(l)
	flores.append({"mats": ml, "luz": l, "ab": 0.0, "vida": 1.0, "onda": -1.0, "forca": 0.0, "pos": n.position + Vector3.UP * ALTO_FLOR, "no": n})
func _uniformes() -> void:
	var v := PackedVector4Array(); var fo := PackedFloat32Array(); v.resize(5); fo.resize(5)
	for i in flores.size(): var f: Dictionary = flores[i]; v[i] = Vector4(f.pos.x, f.pos.y, f.pos.z, 0.0 if f.onda < 0 else ONDA * (1.0 - pow(1.0 - f.onda, 1.8))); fo[i] = f.forca
	for m in todos: m.set_shader_parameter("flores", v); m.set_shader_parameter("forca", fo); m.set_shader_parameter("seiva", _seiva)
func flor(i: int, abertura: float, vida: float) -> void:
	var f: Dictionary = flores[i]; if f.ab == abertura and f.vida == vida: return
	f.ab = abertura; f.vida = vida; (f.luz as OmniLight3D).visible = abertura > 0.02
	for m: ShaderMaterial in f.mats: m.set_shader_parameter("abertura", abertura); m.set_shader_parameter("vida", vida); m.set_shader_parameter("murcha", 1.0 - abertura)
	if not _rodou and abertura > 0.75: f.onda = 1.0; f.forca = 1.0; _seiva = maxf(_seiva, (i + 1) / float(flores.size())); _uniformes()
func ja(acordada: bool) -> void:
	for i in flores.size(): flor(i, 1.0 if acordada else 0.0, 1.0); var f: Dictionary = flores[i]; f.onda = 1.0 if acordada else -1.0; f.forca = 1.0 if acordada else 0.0
	_seiva = 1.0 if acordada else 0.0; _uniformes()
func alto(v: bool) -> void:
	for s: Array in setores: if s[1] == "tronco_longe": (s[0] as Node3D).visible = not v
func qualidade(n: int) -> void:
	_q = clampi(n, 0, 2); var on := GeometryInstance3D.SHADOW_CASTING_SETTING_ON; var off := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var lim: Array = [[0.0, 0.0], [34.0, 78.0], [46.0, 128.0]][_q]
	for c: Array in chaos:
		var g: MeshInstance3D = c[0]; g.visible = not (c[1] == 0 and _q == 0)
		match c[1]:
			0: g.visibility_range_end = lim[0]
			1: g.visibility_range_begin = lim[0]; g.visibility_range_end = maxf(lim[1], 60.0)
			2: g.visibility_range_begin = maxf(lim[1], 60.0)
	for s: Array in setores:
		var g: MultiMeshInstance3D = s[0]; var p: Array = plantas[s[1]]; var alc: float = p[0] * ALCANCE[_q]; g.multimesh.visible_instance_count = -1 if _q == 2 or p[0] == 0 or p.size() > 3 else maxi(1, int(g.multimesh.instance_count * DENSIDADE[_q])); g.cast_shadow = on if p[2] > 0 and _q >= 3 - p[2] else off; g.lod_bias = [0.6, 1.0, 1.4][_q]
		if p[0] > 0: g.visibility_range_end = alc + s[2]; (g.material_override as ShaderMaterial).set_shader_parameter("some", alc)
	for g: Array in grandes: _qualidade_grande(g[0], g[1])
	for f: Dictionary in flores: (f.luz as OmniLight3D).shadow_enabled = _q == 2
	for l: Light3D in luzes: l.visible = _q > 0 or l is OmniLight3D
func _qualidade_grande(g: GeometryInstance3D, tipo: String) -> void:
	g.lod_bias = [0.5, 0.9, 1.3][_q] * (4.0 if tipo == "cipo" else 1.0); if tipo == "cipo": g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if _q == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
