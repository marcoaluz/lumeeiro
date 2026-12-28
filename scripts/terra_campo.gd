class_name TerraCampo
extends Node3D
## O Campo de Sol visto por um besouro: flores do tamanho de prédios, capim gigante, cupinzeiros. As formas vêm prontas de assets/terras/campo/*.res
## (oficina em ferramentas/terras/campo_*, em cima de Mapa); aqui se monta, se liga o material e se move a luz dos girassóis-lampião, a brisa e a onda de cor.
const TEX := "res://assets/texturas/mata_"; const TEC := "res://assets/texturas/campo_"; const PASTA := "res://assets/terras/campo/"; const ALTO_FLOR := 7.0; const ONDA := 78.0; const TEMPO_ONDA := 8.0
# planta: alcance na qualidade 2, shader, faz sombra (0 nunca, 1 só ultra, 2 alta e ultra)
const PLANTAS := {"capim0": [66, "capim", 0], "capim1": [84, "capim", 1], "capim2": [58, "capim", 0], "capim_longe": [215, "capim", 0], "capim_alto0": [0, "capim", 2], "capim_alto1": [0, "capim", 2], "espiga": [150, "miudo", 1], "florzinha": [88, "miudo", 1], "florzinha2": [88, "miudo", 1], "trevo_flor": [80, "miudo", 1], "trevos": [66, "trevo", 0], "roseta": [90, "folha", 1], "seca": [80, "seca", 1], "ciscos": [40, "cisco", 0], "graveto0": [70, "cisco", 1], "graveto1": [70, "cisco", 1], "longe_flor": [0, "miudo", 0], "folha_0": [150, "folha", 2], "folha_1": [230, "folha", 2], "folha_3": [150, "folha", 2], "folha_4": [150, "folha", 2], "pelos": [38, "miudo", 0], "borboleta": [0, "borboleta", 0]}
const DENSIDADE := [0.45, 0.78, 1.0]; const ALCANCE := [0.60, 0.82, 1.0]
# pétalas por família: ladrilho, base, meio, ponta, nervura, luz que passa, outra cor, quanto, mancha, rugas, nervura forte
const PETALAS := [
	[Vector2(0, 0), Color(0.80, 0.72, 0.40), Color(0.90, 0.88, 0.82), Color(0.94, 0.92, 0.88), Color(0.70, 0.66, 0.50), Color(1.0, 0.95, 0.82), Color(0.90, 0.56, 0.68), 0.75, 0.0, 0.9, 0.22],
	[Vector2(0, 0), Color(0.88, 0.36, 0.02), Color(0.96, 0.60, 0.02), Color(0.98, 0.76, 0.08), Color(0.82, 0.36, 0.02), Color(1.0, 0.86, 0.40), Color(0.80, 0.24, 0.03), 0.35, 0.0, 1.0, 0.35],
	[Vector2(0, 0), Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE, 0.0, 0.0, 0.0, 0.0],
	[Vector2(1, 0), Color(0.52, 0.02, 0.02), Color(0.84, 0.055, 0.020), Color(0.92, 0.10, 0.025), Color(0.42, 0.010, 0.02), Color(1.0, 0.50, 0.34), Color(0.92, 0.26, 0.03), 0.5, 1.0, 1.25, 0.42],
	[Vector2(0, 1), Color(0.72, 0.64, 0.90), Color(0.36, 0.22, 0.78), Color(0.27, 0.13, 0.66), Color(0.17, 0.06, 0.46), Color(0.86, 0.72, 1.0), Color(0.50, 0.16, 0.62), 0.5, 0.0, 0.9, 0.55]]
var mats := {}; var todos: Array[ShaderMaterial] = []; var chaos: Array = []; var setores: Array = []; var grandes: Array = []; var flores: Array = []; var _q := 2; var _t := 0.0; var _rodou := false; var _relevo: Texture2D
static func _t2(n: String) -> Texture2D: return load(TEX + n)
static func _tc(n: String) -> Texture2D: return load(TEC + n)
func _mat(nome: String, arq: String, extra := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % arq); m.set_shader_parameter("ruido_t", _t2("ruido.png")); m.set_shader_parameter("altura_t", _relevo)
	for k: String in extra: m.set_shader_parameter(k, extra[k])
	mats[nome] = m; todos.append(m); return m
func montar(q: int) -> void:
	_q = q; var nomes := ["cabecas", "formas", "plantas", "semeadura", "relevo"]; for n: String in nomes: ResourceLoader.load_threaded_request(PASTA + n + ".res")
	_relevo = ImageTexture.create_from_image(ResourceLoader.load_threaded_get(PASTA + "relevo.res").get_meta("relevo")); _materiais(); _chao(); var R := {}; for n: String in nomes.slice(0, 4): R[n] = ResourceLoader.load_threaded_get(PASTA + n + ".res")
	var formas: Dictionary = R.formas.get_meta("malhas"); var cab: Dictionary = R.cabecas.get_meta("malhas"); var pl: Dictionary = (R.plantas.get_meta("malhas") as Dictionary).duplicate(); pl.merge(ResourceLoader.load("res://assets/mata/plantas.res").get_meta("malhas"))
	var novas: Array[Mesh] = []
	for n: String in formas: # pedra com modelo próprio (ferramentas/pedra_meshy.gd) toma o lugar da de sempre; a colisão é a mesma
		var tp := n.get_slice("_", 0); var nova := PASTA + n.replace("pedra_", "pedra_meshy_") + ".res"; var tem := tp == "pedra" and ResourceLoader.exists(nova); var g := _peca(load(nova) if tem else formas[n], mats[tp]); g.name = n; grandes.append([g, tp])
		if tem: novas.append(g.mesh)
	for o: Dictionary in Mapa.obstaculos(): if o.t == Mapa.TALO and o.has("chapeu"): _cabeca(o, cab)
	for n: String in PLANTAS: _semeia(n, pl[n], _pousa(R.semeadura.get_meta("mm_" + n), novas) if n == "capim2" else R.semeadura.get_meta("mm_" + n), R.semeadura.get_meta("se_" + n))
	for i in 3: _flor(i, pl["lampiao%d" % i])
	qualidade(q); _uniformes()
func _materiais() -> void:
	var cm := {"musgo_c": _t2("musgo_cor.jpg"), "musgo_r": _t2("musgo_rel.jpg"), "solo_c": _t2("solo_cor.jpg"), "solo_r": _t2("solo_rel.jpg"), "liquen_c": _t2("liquen_cor.webp"), "casca_c": _t2("casca_cor.jpg"), "casca_r": _t2("casca_rel.jpg"), "podre_c": _t2("podre_cor.jpg"), "podre_r": _t2("podre_rel.jpg"), "pedra_c": _t2("pedra_cor.jpg"), "pedra_r": _t2("pedra_rel.jpg"), "areia_c": _t2("areia_cor.jpg"), "areia_r": _t2("areia_rel.jpg")}; var pt := {"petala_t": _tc("petalas.jpg")}
	_mat("chao", "campo_chao", cm.merged({"splat_t": _tc("splat.png"), "relva_c": _tc("relva_cor.jpg"), "relva_r": _tc("relva_rel.jpg")})); _mat("talo", "campo_talo", pt); _mat("cupim", "campo_barro", cm); _mat("pedra", "mata_pedra", cm); _mat("tora", "campo_tora", cm); _mat("miolo", "campo_miudo"); _mat("fiapo", "campo_fiapo")
	for i in 5:
		if i == 2: continue
		var c: Array = PETALAS[i]; _mat("petala%d" % i, "campo_petala", pt.merged({"ladrilho": c[0], "cor_base": c[1], "cor_meio": c[2], "cor_ponta": c[3], "cor_veia": c[4], "passa": c[5], "outra": c[6], "quanto_outra": c[7], "mancha": c[8], "rugas": c[9], "veia_f": c[10], "treme": [0.05, 0.05, 0.0, 0.10, 0.02][i]}))
func _mat_planta(n: String, tipo: String, alc: float) -> ShaderMaterial:
	var s := alc if alc > 0.0 else 5000.0
	match tipo:
		"capim": return _mat(n, "campo_capim", {"some": s, "mole": 0.72 if n.begins_with("capim_alto") else 1.0, "de": 0.0})
		"trevo": return _mat(n, "mata_folhagem", {"atlas_c": _t2("plantas_cor.webp"), "atlas_r": _t2("plantas_rel.jpg"), "some": s, "tinta": Color(1.3, 1.25, 0.75)})
		"folha": return _mat(n, "campo_folha", {"petala_t": _tc("petalas.jpg"), "some": s, "preso": 0.0 if n == "roseta" else 1.0, "tinta": {"folha_0": Color(1.0, 1.0, 0.9), "folha_1": Color(1.05, 1.0, 0.85), "folha_3": Color(1.05, 1.1, 1.2)}.get(n, Color.WHITE)})
		"seca": return _mat(n, "mata_seca", {"secas_c": _t2("secas_cor.webp"), "secas_r": _t2("secas_rel.jpg"), "some": s})
		"cisco": return _mat(n, "mata_miudo", {"casca_r": _t2("casca_rel.jpg"), "some": s})
		"borboleta": return _mat(n, "campo_borboleta")
	return _mat(n, "campo_miudo", {"some": s, "brota": 1.0 if n in ["florzinha", "florzinha2", "trevo_flor"] else 0.0, "preso": 1.0 if n == "pelos" else 0.0, "mole": 0.55 if n == "longe_flor" else 1.0})
func _peca(m: Mesh, mat: Material) -> MeshInstance3D: var g := MeshInstance3D.new(); g.mesh = m; g.material_override = mat; add_child(g); return g
## Cabeça de flor: molde unitário na posição e no tamanho do chapéu de Mapa, com a mesma fase e o mesmo peso de balanço do talo.
func _cabeca(o: Dictionary, cab: Dictionary) -> void:
	var f: int = o.familia; var id: int = o.id; var h := fposmod(id * 0.7548777, 1.0); var m: ArrayMesh = cab["cab_%d_%d" % [f, id % 2]]; var g := MeshInstance3D.new(); g.mesh = m; var tb := Basis(Vector3(-ClimaCampo.SOL.z, 0, ClimaCampo.SOL.x).normalized().rotated(Vector3.UP, (h - 0.5) * 2.4), -[0.10, 0.14, 0.05, 0.09, 0.16][f] * (0.6 + 0.8 * h)); g.transform = Transform3D(tb * Basis(Vector3.UP, h * TAU).scaled(Vector3.ONE * float(o.chapeu.rx)), o.chapeu.c); g.name = "Cabeca%d" % id; add_child(g)
	g.set_surface_override_material(0, mats.fiapo if f == 2 else mats["petala%d" % f]); g.set_surface_override_material(1, mats.miolo); g.set_instance_shader_parameter("balanca", Vector2(fposmod(id * 0.6180339, 1.0), minf(0.38, float(o.alto) * 0.012))); g.set_instance_shader_parameter("sorte", h); g.extra_cull_margin = 1.0; grandes.append([g, "cabeca"])
## Chão em setores de 40 com três malhas planas compartilhadas; o relevo entra no shader pela textura de altura.
func _chao() -> void:
	var ms := [_placa(160), _placa(80), _placa(20)]
	for i in 14: for j in 14:
		var c := Vector3((i - 7) * 40.0 + 20.0, 0, (j - 7) * 40.0 + 20.0); if Vector2(c.x, c.z).length() > 290.0: continue
		var lo := 1e9; var hi := -1e9; for a in 5: for b in 5: var h := Mapa.altura(c.x + (a - 2) * 10.0, c.z + (b - 2) * 10.0); lo = minf(lo, h); hi = maxf(hi, h)
		for k in 3: var g := _peca(ms[k], mats.chao); g.position = c; g.custom_aabb = AABB(Vector3(-20, lo - 5, -20), Vector3(40, hi - lo + 9, 40)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; chaos.append([g, k])
func _placa(n: int) -> ArrayMesh:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var m := n + 3
	for j in m: for i in m: var s := i == 0 or j == 0 or i == m - 1 or j == m - 1; v.append(Vector3(clampf((i - 1.0) / n, 0, 1) * 40.0 - 20.0, -2.5 if s else 0.0, clampf((j - 1.0) / n, 0, 1) * 40.0 - 20.0))
	for j in m - 1: for i in m - 1: var a := j * m + i; ix.append_array([a, a + 1, a + m, a + 1, a + m + 1, a + m])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return me
## o capim que sobe nas pedras foi semeado sobre a forma antiga: nas de modelo novo, cada tufo desce (ou sobe) até o topo de agora
func _pousa(buf: PackedFloat32Array, novas: Array[Mesh]) -> PackedFloat32Array:
	for m: Mesh in novas:
		var gr: Array = m.get_meta("grade"); var de: Vector2 = gr[0]; var pas: float = gr[1]; var lado: int = gr[2]; var topo: PackedFloat32Array = m.get_meta("topo"); var ate := pas * (lado - 1)
		for i in range(0, buf.size(), 16):
			var x := buf[i + 3] - de.x; var z := buf[i + 11] - de.y; if x < 0.0 or z < 0.0 or x > ate or z > ate: continue
			var h := topo[roundi(z / pas) * lado + roundi(x / pas)]; if h > -900.0 and buf[i + 7] > Mapa.altura(buf[i + 3], buf[i + 11]) + 0.25: buf[i + 7] = h - 0.08
	return buf
func _semeia(n: String, malha: Mesh, buf: PackedFloat32Array, st: PackedFloat32Array) -> void:
	var alc: float = PLANTAS[n][0]; var mat := _mat_planta(n, PLANTAS[n][1], alc)
	for s in st.size() / 10:
		var a := int(st[s * 10]); var b := int(st[s * 10 + 1]); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malha; mm.instance_count = b - a; mm.buffer = buf.slice(a * 16, b * 16); var e := maxf(st[s * 10 + 8], st[s * 10 + 9]) * 1.2 + (12.0 if n == "borboleta" else 0.9); var lo := Vector3(st[s * 10 + 2], st[s * 10 + 3], st[s * 10 + 4]); var hi := Vector3(st[s * 10 + 5], st[s * 10 + 6], st[s * 10 + 7]); mm.custom_aabb = AABB(lo, hi - lo).grow(e)
		var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = mat; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); setores.append([g, n, (hi - lo).length() * 0.5 + e])
func _flor(i: int, malha: Mesh) -> void:
	var f := Mapa.FLORES[i]; var n := Node3D.new(); n.position = Vector3(f.x, Mapa.altura(f.x, f.y), f.y); n.rotation.y = i * 1.3; n.name = "Flor%d" % i; add_child(n); var g := MeshInstance3D.new(); g.mesh = malha; g.custom_aabb = AABB(Vector3(-13, -2, -13), Vector3(26, 24, 26)); n.add_child(g); var cores := [[Color(0.88, 0.32, 0.02), Color(1.0, 0.72, 0.08)], [Color(0.78, 0.20, 0.02), Color(1.0, 0.56, 0.05)], [Color(0.92, 0.42, 0.03), Color(1.0, 0.82, 0.22)]]
	var ml := [_mat("lampiao%d" % i, "campo_lampiao", {"petala_t": _tc("petalas.jpg"), "fase": i * 2.1, "cor_base": cores[i][0], "cor_ponta": cores[i][1]}), _mat("brasa%d" % i, "campo_brasa"), _mat("corpo%d" % i, "campo_miudo"), _mat("pe%d" % i, "campo_folha", {"petala_t": _tc("petalas.jpg"), "some": 9999.0, "preso": 0.0})]
	for k in 4: g.set_surface_override_material(k, ml[k])
	var l := OmniLight3D.new(); l.position = Vector3(0, ALTO_FLOR + 3.4, 0); l.light_color = Color(1.0, 0.60, 0.20); l.omni_range = 44.0; l.omni_attenuation = 1.15; l.light_size = 0.6; l.light_energy = 0.0; l.light_volumetric_fog_energy = 1.0; l.distance_fade_enabled = true; l.distance_fade_begin = 190.0; l.distance_fade_length = 60.0; l.distance_fade_shadow = 80.0; l.visible = false; l.shadow_bias = 0.06; l.shadow_normal_bias = 2.0; n.add_child(l)
	var cm := CylinderMesh.new(); cm.top_radius = 6.4; cm.bottom_radius = 3.2; cm.height = 46.0; cm.radial_segments = 40; cm.rings = 6; cm.cap_top = false; cm.cap_bottom = false; var co := MeshInstance3D.new(); co.mesh = cm; co.position.y = ALTO_FLOR + 23.0; co.material_override = _mat("clarao%d" % i, "campo_clarao"); co.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; co.visible = false; n.add_child(co)
	flores.append({"mats": ml, "luz": l, "ab": 0.0, "vida": 1.0, "onda": -1.0, "forca": 0.0, "pos": n.position + Vector3.UP * ALTO_FLOR, "no": n, "clarao": co})
func _uniformes() -> void:
	var v := PackedVector4Array(); var fo := PackedFloat32Array()
	for f: Dictionary in flores: v.append(Vector4(f.pos.x, f.pos.y, f.pos.z, 0.0 if f.onda < 0 else ONDA * (1.0 - pow(1.0 - f.onda, 1.8)))); fo.append(f.forca)
	while v.size() < 5: v.append(Vector4.ZERO); fo.append(0.0)
	for m in todos: m.set_shader_parameter("flores", v); m.set_shader_parameter("forca", fo)
func mostrar(j: Dictionary, dt: float) -> void:
	_rodou = true; _t += dt; var ol: Vector3 = (j.cam as Transform3D).origin; var hp: Vector3 = j.h.pos if j.has("h") and j.h.has("pos") else Vector3(0, -99, 0); var mexeu := false
	for f: Dictionary in flores:
		var alvo := 1.0 if f.ab > 0.75 else 0.0; var fo: float = move_toward(f.forca, alvo * lerpf(0.55, 1.0, f.vida), dt * (1.2 if alvo > 0 else 0.5)); if fo != f.forca: f.forca = fo; mexeu = true
		if alvo > 0 and f.onda < 1.0: f.onda = minf(1.0, maxf(0.0, f.onda) + dt / TEMPO_ONDA); mexeu = true
		if alvo == 0 and f.forca == 0.0 and f.onda >= 0.0: f.onda = -1.0; mexeu = true
		if f.ab > 0.02:
			var falha := 1.0 if f.vida > 0.55 else lerpf(0.45 + 0.55 * float(fmod(sin(floorf(_t * 10.0)) * 91.7, 1.0) > 0.0), 1.0, f.vida / 0.55); var k: float = smoothstep(0.1, 1.0, f.ab) * lerpf(0.35, 1.0, f.vida) * falha
			(f.luz as OmniLight3D).light_energy = 17.0 * k * (1.0 + 0.05 * sin(_t * 1.7 + f.pos.x)); ((f.clarao as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("acesa", k)
	if mexeu: _uniformes()
	for m in todos: m.set_shader_parameter("relogio", _t); m.set_shader_parameter("heroi", hp); m.set_shader_parameter("olho", ol)
## abertura 0 botão seco .. 1 aberto e aceso; vida 0..1 durante a defesa. Chamada já aberta antes do primeiro quadro (partida salva), a terra nasce acordada.
func flor(i: int, abertura: float, vida: float) -> void:
	if i >= flores.size(): return
	var f: Dictionary = flores[i]; if f.ab == abertura and f.vida == vida: return
	f.ab = abertura; f.vida = vida; (f.luz as OmniLight3D).visible = abertura > 0.02; (f.clarao as Node3D).visible = abertura > 0.02
	for m: ShaderMaterial in [f.mats[0], f.mats[1]]: m.set_shader_parameter("abertura", abertura); m.set_shader_parameter("vida", vida)
	if not _rodou and abertura > 0.75: f.onda = 1.0; f.forca = 1.0; _uniformes()
## muda o estado da terra de uma vez, sem a onda de luz
func ja(acordada: bool) -> void:
	for i in 3: flor(i, 1.0 if acordada else 0.0, 1.0); var f: Dictionary = flores[i]; f.onda = 1.0 if acordada else -1.0; f.forca = 1.0 if acordada else 0.0
	_uniformes()
func alto(_v: bool) -> void: pass  # o campo não tem horizonte postiço para esconder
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
		if s[1] == "capim_longe": var de: float = PLANTAS.capim0[0] * ALCANCE[_q]; g.visibility_range_begin = maxf(0.0, de * 0.70 - s[2]); (g.material_override as ShaderMaterial).set_shader_parameter("de", de)
	for g: Array in grandes: (g[0] as MeshInstance3D).lod_bias = [0.45, 0.8, 1.2][_q]
	for f: Dictionary in flores: (f.luz as OmniLight3D).shadow_enabled = _q == 2
