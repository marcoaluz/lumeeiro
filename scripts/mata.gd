class_name Mata
extends Node3D
## A Mata Atlântica vista por um besouro. As formas vêm prontas de assets/mata/*.res (feitas pela oficina em ferramentas/, em cima de Mapa);
## aqui só se monta, se liga o material e se move a luz das flores, o vento e a onda que acorda a mata.
const TEX := "res://assets/texturas/mata_"; const PASTA := "res://assets/mata/"; const ALTO_FLOR := 7.0; const ONDA := 78.0; const TEMPO_ONDA := 8.0
# sorte: alcance em unidades na qualidade 2, shader, faz sombra (0 nunca, 1 só ultra, 2 alta e ultra)
const PLANTAS := {"seca": [115, "seca", 2], "ciscos": [42, "miudo", 0], "graveto0": [80, "miudo", 1], "graveto1": [80, "miudo", 1], "pixidio": [85, "miudo", 1], "tufo0": [46, "tufo", 0], "tufo1": [46, "tufo", 0], "capsulas": [48, "miudo", 0], "samambaia0": [170, "folha", 2], "samambaia1": [150, "folha", 2], "baculo": [85, "miudo", 1], "trevos": [75, "folha", 1], "avenca": [65, "folha", 1], "erva": [95, "folha", 2], "cogumelinhos": [85, "cogumelo", 0], "barba": [110, "barba", 0], "bromelia0": [150, "miudo", 1], "bromelia1": [150, "miudo", 1], "orquidea0": [90, "miudo", 0], "orquidea1": [90, "miudo", 0], "orelha0": [120, "miudo", 1], "orelha1": [120, "miudo", 1], "orelha2": [120, "miudo", 1], "tronco_longe": [0, "casca", 0], "copa": [0, "copa", 0]}
const DENSIDADE := [0.42, 0.75, 1.0]; const ALCANCE := [0.55, 0.80, 1.0]
# cores de cada flor: base, ponta, veia, dentro, rede de nervuras, pintas
const CORES := [[Color("d98a2b"), Color("7a2347"), Color("ffc163"), Color("ffb347"), 0.0, 0.0], [Color("e0952c"), Color("a3241a"), Color("ffcf6e"), Color("ffd98a"), 0.15, 0.0], [Color("f0b32e"), Color("e08a1c"), Color("ffd070"), Color("b8481c"), 1.0, 0.25], [Color("e8a070"), Color("b23a4c"), Color("ffb45a"), Color("e87a2a"), 0.6, 1.0], [Color("f2cf8a"), Color("efe6cf"), Color("ffc878"), Color("f0a63c"), 0.0, 0.0]]
var mats := {}; var todos: Array[ShaderMaterial] = []; var chaos: Array = []; var setores: Array = []; var grandes: Array = []; var flores: Array = []; var luzes: Array = []; var _q := 2; var _t := 0.0; var _rodou := false; var _seiva := 0.0; var _tex := {}; var _relevo: Texture2D
static func _t2(n: String) -> Texture2D: return load(TEX + n)
func _mat(nome: String, arq: String, extra := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/mata_%s.gdshader" % arq); m.set_shader_parameter("ruido_t", _t2("ruido.png")); m.set_shader_parameter("altura_t", _relevo)
	for k: String in extra: m.set_shader_parameter(k, extra[k])
	mats[nome] = m; todos.append(m); return m
func montar(q: int) -> void:
	_q = q; for n: String in ["formas", "plantas", "cipos", "semeadura", "relevo"]: ResourceLoader.load_threaded_request(PASTA + n + ".res")
	_relevo = ImageTexture.create_from_image(ResourceLoader.load_threaded_get(PASTA + "relevo.res").get_meta("altura")); _materiais(); _chao()
	var formas: Dictionary = ResourceLoader.load_threaded_get(PASTA + "formas.res").get_meta("malhas"); var cip: Dictionary = ResourceLoader.load_threaded_get(PASTA + "cipos.res").get_meta("malhas"); var pl: Dictionary = ResourceLoader.load_threaded_get(PASTA + "plantas.res").get_meta("malhas"); var se: Resource = ResourceLoader.load_threaded_get(PASTA + "semeadura.res")
	for n: String in formas:
		var tp := n.get_slice("_", 0); var g := _peca(formas[n], mats[{"mae": "mae", "raiz": "mae", "tronco": "casca", "tora": "tora", "cogumelo": "cogumelo", "pedra": "pedra"}[tp]]); g.name = n; grandes.append([g, tp])
	for n: String in cip: var g := _peca(cip[n], mats.casca); g.visibility_range_end = 190.0; grandes.append([g, "cipo"])
	for n: String in PLANTAS: _semeia(n, pl[n], se.get_meta("mm_" + n), se.get_meta("se_" + n))
	for i in 5: _flor(i, pl["flor%d" % i])
	_teias(se.get_meta("teias")); _tuneis(se.get_meta("furos")); qualidade(q); _uniformes()
func _materiais() -> void:
	var cm := {"musgo_c": _t2("musgo_cor.jpg"), "musgo_r": _t2("musgo_rel.jpg"), "solo_c": _t2("solo_cor.jpg"), "solo_r": _t2("solo_rel.jpg"), "liquen_c": _t2("liquen_cor.webp"), "casca_c": _t2("casca_cor.jpg"), "casca_r": _t2("casca_rel.jpg"), "podre_c": _t2("podre_cor.jpg"), "podre_r": _t2("podre_rel.jpg")}
	_mat("chao", "chao", cm.merged({"splat_t": _t2("splat.png"), "areia_c": _t2("areia_cor.jpg"), "areia_r": _t2("areia_rel.jpg")})); _mat("casca", "casca", cm); _mat("mae", "casca", cm.merged({"ladrilho": 13.0})); _mat("tora", "tora", cm); _mat("pedra", "pedra", cm.merged({"pedra_c": _t2("pedra_cor.jpg"), "pedra_r": _t2("pedra_rel.jpg")})); _mat("cogumelo", "cogumelo", {"pele_t": _t2("pele.jpg")})
func _mat_planta(n: String, tipo: String, alc: float) -> ShaderMaterial:
	var at := {"atlas_c": _t2("plantas_cor.webp"), "atlas_r": _t2("plantas_rel.jpg"), "some": alc}
	match tipo:
		"casca": return mats.casca
		"seca": return _mat(n, "seca", {"secas_c": _t2("secas_cor.webp"), "secas_r": _t2("secas_rel.jpg"), "some": alc})
		"miudo": return _mat(n, "miudo", {"casca_r": _t2("casca_rel.jpg"), "some": alc, "lumes": 1.0 if n in ["capsulas", "orquidea0", "orquidea1", "baculo"] else 0.0})
		"cogumelo": return _mat(n, "cogumelo", {"pele_t": _t2("pele.jpg"), "some": alc})
		"tufo": return _mat(n, "folhagem", at.merged({"lumes": 1.0, "solta_n": 0.7, "mole": 0.6, "tinta": Color(0.92, 0.95, 0.78)}))
		"barba": return _mat(n, "folhagem", at.merged({"tinta": Color(0.70, 0.78, 0.62), "lumes": 0.6, "mole": 1.4, "solta_n": 0.4}))
		"copa": return _mat(n, "folhagem", at.merged({"some": 9999.0, "mole": 0.12, "tomba": 0.0, "tinta": Color(0.6, 0.7, 0.6)}, true))
	return _mat(n, "folhagem", at)
func _peca(m: Mesh, mat: Material) -> MeshInstance3D: var g := MeshInstance3D.new(); g.mesh = m; g.material_override = mat; add_child(g); return g
## Chão em setores de 40 com três malhas planas compartilhadas; o relevo é aplicado no shader pela textura de altura (a mesma de Mapa).
func _chao() -> void:
	var ms := [_placa(160), _placa(80), _placa(20)]
	for i in 14: for j in 14:
		var c := Vector3((i - 7) * 40.0 + 20.0, 0, (j - 7) * 40.0 + 20.0); if Vector2(c.x, c.z).length() > 300.0: continue
		var lo := 1e9; var hi := -1e9; for a in 5: for b in 5: var h := Mapa.altura(c.x + (a - 2) * 10.0, c.z + (b - 2) * 10.0); lo = minf(lo, h); hi = maxf(hi, h)
		for k in 3: var g := _peca(ms[k], mats.chao); g.position = c; g.custom_aabb = AABB(Vector3(-20, lo - 5, -20), Vector3(40, hi - lo + 9, 40)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if k < 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; chaos.append([g, k])
func _placa(n: int) -> ArrayMesh:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var m := n + 3
	for j in m: for i in m: var s := i == 0 or j == 0 or i == m - 1 or j == m - 1; v.append(Vector3(clampf((i - 1.0) / n, 0, 1) * 40.0 - 20.0, -2.5 if s else 0.0, clampf((j - 1.0) / n, 0, 1) * 40.0 - 20.0))
	for j in m - 1: for i in m - 1: var a := j * m + i; ix.append_array([a, a + 1, a + m, a + 1, a + m + 1, a + m])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return me
func _semeia(n: String, malha: Mesh, buf: PackedFloat32Array, st: PackedFloat32Array) -> void:
	var alc: float = PLANTAS[n][0]; var mat := _mat_planta(n, PLANTAS[n][1], alc)
	for s in st.size() / 10:
		var a := int(st[s * 10]); var b := int(st[s * 10 + 1]); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malha; mm.instance_count = b - a; mm.buffer = buf.slice(a * 16, b * 16); var e := maxf(st[s * 10 + 8], st[s * 10 + 9]) * 1.2 + 0.5; var lo := Vector3(st[s * 10 + 2], st[s * 10 + 3], st[s * 10 + 4]); var hi := Vector3(st[s * 10 + 5], st[s * 10 + 6], st[s * 10 + 7]); mm.custom_aabb = AABB(lo, hi - lo).grow(e)
		var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = mat; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); setores.append([g, n, (hi - lo).length() * 0.5 + e])
func _flor(i: int, malha: Mesh) -> void:
	var c: Array = CORES[i]; var f := Mapa.FLORES[i]; var n := Node3D.new(); n.position = Vector3(f.x, Mapa.altura(f.x, f.y), f.y); n.rotation.y = i * 1.3; n.name = "Flor%d" % i; add_child(n); var g := MeshInstance3D.new(); g.mesh = malha; g.custom_aabb = AABB(Vector3(-13, -2, -13), Vector3(26, 24, 26)); n.add_child(g)
	var ml := [_mat("petala%d" % i, "petala", {"petala_t": _t2("petala.jpg"), "cor_base": c[0], "cor_ponta": c[1], "cor_veia": c[2], "cor_dentro": c[3], "rede": c[4], "pintas": c[5], "fase": i * 2.1}), _mat("miolo%d" % i, "miolo", {"cor_veia": c[2]}), _mat("corpo%d" % i, "miudo", {"casca_r": _t2("casca_rel.jpg"), "some": 9999.0, "murcha": 1.0}), _mat("pe%d" % i, "folhagem", {"atlas_c": _t2("plantas_cor.webp"), "atlas_r": _t2("plantas_rel.jpg"), "some": 9999.0, "mole": 0.10, "tomba": 0.25})]
	for k in 4: g.set_surface_override_material(k, ml[k])
	var l := OmniLight3D.new(); l.position = Vector3(0, ALTO_FLOR + 2.6, 0); l.light_color = Color(1.0, 0.66, 0.30).lerp(c[2], 0.35); l.omni_range = 46.0; l.omni_attenuation = 1.25; l.light_size = 0.6; l.light_energy = 0.0; l.light_volumetric_fog_energy = 1.6; l.distance_fade_enabled = true; l.distance_fade_begin = 190.0; l.distance_fade_length = 60.0; l.distance_fade_shadow = 90.0; l.visible = false; l.shadow_bias = 0.06; l.shadow_normal_bias = 2.0; n.add_child(l)
	flores.append({"mats": ml, "luz": l, "ab": 0.0, "vida": 1.0, "onda": -1.0, "forca": 0.0, "pos": n.position + Vector3.UP * ALTO_FLOR, "no": n})
func _teias(d: PackedFloat32Array) -> void:
	var m := _mat("teia", "teia", {"teia_t": _t2("teia.png")}); var p := PlaneMesh.new(); p.size = Vector2(2, 2); p.subdivide_width = 12; p.subdivide_depth = 12
	for i in d.size() / 10: var x := Vector3(d[i * 10 + 3], d[i * 10 + 4], d[i * 10 + 5]); var z := Vector3(d[i * 10 + 6], d[i * 10 + 7], d[i * 10 + 8]); z = (z - x * z.dot(x)).normalized(); var e := d[i * 10 + 9]; var g := _peca(p, m); g.transform = Transform3D(Basis(x * e, z.cross(x) * e, z * e), Vector3(d[i * 10], d[i * 10 + 1], d[i * 10 + 2])); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.visibility_range_end = 115.0
## Luz verde fraca dos fungos dentro das toras, e o luar que entra pelos buracos do teto.
func _tuneis(furos: PackedFloat32Array) -> void:
	for o: Dictionary in Mapa.obstaculos():
		if o.t != Mapa.TORA: continue
		for k: Array in [[0.7, 0.35], [2.0, -0.4], [3.3, 0.3]]:
			var i := int(k[0]); var p: Vector3 = (o.pts[i] as Vector3).lerp(o.pts[i + 1], k[0] - i); var l := OmniLight3D.new(); l.position = p + Vector3(0, o.oco * 0.25, 0) + ((o.pts[4] - o.pts[0]) as Vector3).normalized().cross(Vector3.UP) * float(o.oco) * float(k[1]) * 1.4; l.light_color = Color(0.30, 1.0, 0.62); l.light_energy = 0.55; l.omni_range = 11.0; l.omni_attenuation = 1.1; l.light_specular = 0.2; l.light_volumetric_fog_energy = 0.6; l.distance_fade_enabled = true; l.distance_fade_begin = 70.0; l.distance_fade_length = 20.0; add_child(l); luzes.append(l)
	for i in furos.size() / 9:
		var f := furos.slice(i * 9, i * 9 + 9); var ei := Vector3(f[5], f[6], f[7]); var up := (Vector3.UP - ei * ei.y).normalized(); var la := up.cross(ei); var d := (la * cos(f[3]) + up * sin(f[3])).normalized(); var c := Vector3(f[0], f[1], f[2]); var R := f[8]; var s := SpotLight3D.new(); add_child(s); s.look_at_from_position(c + d * (R + 0.5), c - d * 0.4 * R, ei); s.light_color = Color(0.62, 0.78, 1.0); s.light_energy = 5.0; s.spot_range = R * 2.4; s.spot_angle = clampf(rad_to_deg(atan(f[4] * 0.32)) * 1.1, 14, 34); s.spot_attenuation = 0.5; s.light_volumetric_fog_energy = 5.0; s.light_specular = 0.3; s.distance_fade_enabled = true; s.distance_fade_begin = 80.0; s.distance_fade_length = 20.0; luzes.append(s)
func _uniformes() -> void:
	var v := PackedVector4Array(); var fo := PackedFloat32Array()
	for f: Dictionary in flores: v.append(Vector4(f.pos.x, f.pos.y, f.pos.z, 0.0 if f.onda < 0 else ONDA * (1.0 - pow(1.0 - f.onda, 1.8)))); fo.append(f.forca)
	for m in todos: m.set_shader_parameter("flores", v); m.set_shader_parameter("forca", fo)
	mats.mae.set_shader_parameter("seiva", _seiva)
func mostrar(j: Dictionary, dt: float) -> void:
	_rodou = true; _t += dt; var ol: Vector3 = (j.cam as Transform3D).origin; var hp: Vector3 = j.h.pos if j.has("h") and j.h.has("pos") else Vector3(0, -99, 0); var mexeu := false
	for f: Dictionary in flores:
		var alvo := 1.0 if f.ab > 0.75 else 0.0; var fo: float = move_toward(f.forca, alvo * lerpf(0.55, 1.0, f.vida), dt * (1.2 if alvo > 0 else 0.5)); if fo != f.forca: f.forca = fo; mexeu = true
		if alvo > 0 and f.onda < 1.0: f.onda = minf(1.0, maxf(0.0, f.onda) + dt / TEMPO_ONDA); mexeu = true
		if alvo == 0 and f.forca == 0.0 and f.onda >= 0.0: f.onda = -1.0; mexeu = true
		if f.ab > 0.02: var falha := 1.0 if f.vida > 0.55 else lerpf(0.45 + 0.55 * float(fmod(sin(floorf(_t * 10.0)) * 91.7, 1.0) > 0.0), 1.0, f.vida / 0.55); (f.luz as OmniLight3D).light_energy = 7.0 * smoothstep(0.1, 1.0, f.ab) * lerpf(0.35, 1.0, f.vida) * falha * (1.0 + 0.05 * sin(_t * 1.7 + f.pos.x))
	var s := lerpf(_seiva, float(j.get("prog", 0.0)), 1.0 - exp(-dt * 0.6)); if absf(s - _seiva) > 0.0004: _seiva = s; mexeu = true
	if mexeu: _uniformes()
	for m in todos: m.set_shader_parameter("relogio", _t); m.set_shader_parameter("heroi", hp); m.set_shader_parameter("olho", ol)
## abertura 0 botão murcho .. 1 aberta e acesa; vida 0..1 durante a defesa. Chamada já aberta antes do primeiro quadro (partida salva), a mata nasce acordada.
func flor(i: int, abertura: float, vida: float) -> void:
	var f: Dictionary = flores[i]; if f.ab == abertura and f.vida == vida: return
	f.ab = abertura; f.vida = vida; (f.luz as OmniLight3D).visible = abertura > 0.02
	for m: ShaderMaterial in [f.mats[0], f.mats[1]]: m.set_shader_parameter("abertura", abertura); m.set_shader_parameter("vida", vida)
	(f.mats[2] as ShaderMaterial).set_shader_parameter("murcha", 1.0 - abertura)
	if not _rodou and abertura > 0.75: f.onda = 1.0; f.forca = 1.0; _seiva = maxf(_seiva, (i + 1) / 5.0); _uniformes()
## muda o estado da mata de uma vez, sem a onda de luz (abertura e recomeços)
func ja(acordada: bool) -> void:
	for i in 5: flor(i, 1.0 if acordada else 0.0, 1.0); var f: Dictionary = flores[i]; f.onda = 1.0 if acordada else -1.0; f.forca = 1.0 if acordada else 0.0
	_seiva = 1.0 if acordada else 0.0; _uniformes()
## acima da copa não se veem os troncos do horizonte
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
		var g: MultiMeshInstance3D = s[0]; var p: Array = PLANTAS[s[1]]; var alc: float = p[0] * ALCANCE[_q]; g.multimesh.visible_instance_count = -1 if _q == 2 or p[0] == 0 else maxi(1, int(g.multimesh.instance_count * DENSIDADE[_q])); g.cast_shadow = on if p[2] > 0 and _q >= 3 - p[2] else off
		if p[0] > 0: g.visibility_range_end = alc + s[2]; (g.material_override as ShaderMaterial).set_shader_parameter("some", alc)
	for g: Array in grandes: (g[0] as MeshInstance3D).lod_bias = [0.5, 0.9, 1.3][_q] * (4.0 if g[1] == "cipo" else 1.0); if g[1] == "cipo": (g[0] as MeshInstance3D).cast_shadow = on if _q == 2 else off
	for f: Dictionary in flores: (f.luz as OmniLight3D).shadow_enabled = _q == 2
	for l: Light3D in luzes: l.visible = _q > 0 or l is OmniLight3D
