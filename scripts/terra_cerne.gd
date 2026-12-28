class_name TerraCerne
extends Node3D
## O Cerne: o oco da Árvore-Mãe, onde a colônia dos lumeeiros morava. Chão em anéis de crescimento, parede de lenho que some no escuro, fibras do chão ao alto, casinhas vazias, resina do Breu.
## Formas prontas em assets/terras/cerne/*.res (oficina em ferramentas/terras/cerne_*, em cima de Mapa). Interface de sempre (montar, mostrar, flor, ja, alto, qualidade) e mais:
## `seiva(v)`: veias de luz sobem pela madeira até sumir no alto. `gaiola(k, brilho)`: onde o Pisco está preso, 30 acima do centro da arena; k = quanto já rachou, some em 1.
const TEX := "res://assets/texturas/mata_"; const TEC := "res://assets/texturas/cerne_"; const PASTA := "res://assets/terras/cerne/"; const ALTO_FLOR := 7.0; const ONDA := 78.0; const TEMPO_ONDA := 8.0; const ALTO_GAIOLA := 30.0
# planta: alcance na qualidade 2 (0 = sempre), shader, faz sombra (0 nunca, 1 só ultra, 2 alta e ultra)
const PLANTAS := {"lasca0": [0, "lasca", 2], "lasca1": [0, "lasca", 2], "lasca2": [0, "lasca", 2], "orelhao0": [0, "orelhao", 1], "orelhao1": [0, "orelhao", 1], "orelhao2": [0, "orelhao", 1], "ambar0": [0, "ambar", 1], "ambar1": [0, "ambar", 1], "ambar2": [0, "ambar", 1], "casa0": [0, "obra", 1], "casa1": [0, "obra", 1], "casa2": [0, "obra", 1], "casa3": [0, "obra", 1], "degrau0": [120, "obra", 0], "degrau1": [120, "obra", 0], "pendente0": [170, "balanca", 0], "pendente1": [170, "balanca", 0], "pendente2": [190, "balanca", 0], "casca0": [90, "obra", 2], "casca1": [90, "obra", 2], "piche0": [180, "piche", 1], "piche1": [180, "piche", 1], "pingos0": [90, "piche", 0], "pingos1": [110, "piche", 0], "radicela": [120, "casca", 0], "ciscos": [42, "miudo", 0], "cogumelinhos": [95, "fungo", 0], "orelha0": [140, "miudo", 0], "orelha1": [140, "miudo", 0], "orelha2": [140, "miudo", 0], "capsulas": [48, "miudo", 0], "tufo0": [46, "tufo", 0], "tufo1": [46, "tufo", 0], "samambaia1": [120, "folha", 1], "trevos": [75, "folha", 0]}
const DENSIDADE := [0.50, 0.80, 1.0]; const ALCANCE := [0.62, 0.84, 1.0]; const QUENTE := Color(1.0, 0.69, 0.38); const LUAR := Color(0.62, 0.82, 1.0)
const LUA_DIR := Vector3(0.2, 0.62, -0.76)  # do chão para a lua: todos os fios de luar são paralelos
## quanto a seiva está acesa: ClimaCerne lê daqui para esquentar o ar junto
static var seiva_v := 0.0
var mats := {}; var todos: Array[ShaderMaterial] = []; var chaos: Array = []; var setores: Array = []; var grandes: Array = []; var flores: Array = []; var luares: Array = []; var vilas: Array = []; var cordiais: Array = []; var _q := 2; var _t := 0.0; var _rodou := false; var _medo := 0.0; var _breu := -1.0; var _relevo: Texture2D; var _faiscas: MultiMeshInstance3D; var _gaiola: MeshInstance3D; var _gaiola_luz: OmniLight3D; var _gk := 0.0; var _gb := 0.35; var _tremor := 0.0
static func _t2(n: String) -> Texture2D: return load(TEX + n)
static func _tc(n: String) -> Texture2D: return load(TEC + n)
func _mat(nome: String, arq: String, extra := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % arq); m.set_shader_parameter("ruido_t", _t2("ruido.png")); m.set_shader_parameter("altura_t", _relevo)
	for k: String in extra: m.set_shader_parameter(k, extra[k])
	mats[nome] = m; todos.append(m); return m
func montar(q: int) -> void:
	_q = q; seiva_v = 0.0; var arqs := {"formas": PASTA + "formas.res", "plantas": PASTA + "plantas.res", "semeadura": PASTA + "semeadura.res", "relevo": PASTA + "relevo.res", "mata": "res://assets/mata/plantas.res", "gruta": "res://assets/terras/gruta/plantas.res"}
	for n: String in arqs: ResourceLoader.load_threaded_request(arqs[n])
	var R := {}; for n: String in arqs: R[n] = ResourceLoader.load_threaded_get(arqs[n])
	_relevo = ImageTexture.create_from_image(R.relevo.get_meta("relevo")); _materiais(); _placas(); var formas: Dictionary = R.formas.get_meta("malhas"); var pl: Dictionary = (R.mata.get_meta("malhas") as Dictionary).duplicate(); pl["radicela"] = R.gruta.get_meta("malhas")["radicela"]; pl["cogumelinhos"] = R.gruta.get_meta("malhas")["cogumelinhos"]; pl.merge(R.plantas.get_meta("malhas"), true)
	for n: String in formas:
		var tp := n.get_slice("_", 0); var g := _peca(formas[n], mats[{"galeria": "galeria", "varal": "varal"}.get(tp, "lenho")]); g.name = n; grandes.append([g, tp]); if tp == "parede" or tp == "varal": g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for n: String in PLANTAS:
		if (R.semeadura as Resource).has_meta("mm_" + n): _semeia(n, pl[n], R.semeadura.get_meta("mm_" + n), R.semeadura.get_meta("se_" + n))
	for i in 3: _lampiao(i, pl["lampiao"])
	_luar(R.semeadura.get_meta("feixes")); _monta_seiva(); _monta_gaiola(pl["gaiola"]); qualidade(q); _uniformes(); gaiola(_gk, _gb)
func _materiais() -> void:
	var le := {"lenho_c": _tc("lenho_cor.jpg"), "lenho_r": _tc("lenho_rel.webp"), "podre_c": _t2("podre_cor.jpg"), "podre_r": _t2("podre_rel.jpg"), "liquen_c": _t2("liquen_cor.webp")}; _mat("lenho", "cerne_lenho", le); _mat("galeria", "cerne_galeria", le); _mat("lasca", "cerne_lasca", le.merged({"some": 5000.0}))
	_mat("chao", "cerne_chao", le.merged({"splat_t": _tc("splat.png"), "arena_t": _tc("arena.webp"), "areia_c": _t2("areia_cor.jpg"), "areia_r": _t2("areia_rel.jpg"), "centro": Mapa.ARENA})); _mat("varal", "cerne_obra", le)
	_mat("casca", "mata_casca", {"musgo_c": _t2("musgo_cor.jpg"), "musgo_r": _t2("musgo_rel.jpg"), "solo_c": _t2("solo_cor.jpg"), "liquen_c": _t2("liquen_cor.webp"), "casca_c": _t2("casca_cor.jpg"), "casca_r": _t2("casca_rel.jpg")})
func _mat_planta(n: String, tipo: String, alc: float) -> ShaderMaterial:
	var le := {"lenho_c": _tc("lenho_cor.jpg"), "lenho_r": _tc("lenho_rel.webp"), "podre_c": _t2("podre_cor.jpg"), "some": alc if alc > 0.0 else 5000.0}; var at := {"atlas_c": _t2("plantas_cor.webp"), "atlas_r": _t2("plantas_rel.jpg"), "some": alc}
	match tipo:
		"lasca", "casca": return mats[tipo]
		"obra": return _mat(n, "cerne_obra", le)
		"balanca": return _mat(n, "cerne_obra", le.merged({"balanca": 1.0}))
		"ambar": return _mat(n, "cerne_ambar", {"lenho_c": _tc("lenho_cor.jpg")})
		"orelhao": return _mat(n, "cerne_orelha")
		"piche": return _mat(n, "cerne_piche", {"some": alc})
		"fungo": return _mat(n, "cerne_fungo", {"some": alc})
		"miudo": return _mat(n, "mata_miudo", {"casca_r": _t2("casca_rel.jpg"), "some": alc, "lumes": 1.0 if n == "capsulas" else 0.0})
		"tufo": return _mat(n, "mata_folhagem", at.merged({"lumes": 1.0, "solta_n": 0.7, "mole": 0.6, "tinta": Color(0.70, 0.92, 0.84)}))
	return _mat(n, "mata_folhagem", at)
func _peca(m: Mesh, mat: Material) -> MeshInstance3D: var g := MeshInstance3D.new(); g.mesh = m; g.material_override = mat; add_child(g); return g
## Chão em setores de 40 com três placas compartilhadas; a parede é malha própria e nasce em r 130.
func _placas() -> void:
	var ms := [_placa(100), _placa(40), _placa(16)]
	for i in 8: for j in 8:
		var c := Vector3((i - 4) * 40.0 + 20.0, 0, (j - 4) * 40.0 + 20.0); if Vector2(maxf(absf(c.x) - 20.0, 0.0), maxf(absf(c.z) - 20.0, 0.0)).length() > 141.0: continue
		var lo := 1e9; var hi := -1e9; for a in 5: for b in 5: var h := Mapa.altura(c.x + (a - 2) * 10.0, c.z + (b - 2) * 10.0); lo = minf(lo, h); hi = maxf(hi, h)
		for k in 3: var g := _peca(ms[k], mats.chao); g.position = c; g.custom_aabb = AABB(Vector3(-20, lo - 5, -20), Vector3(40, hi - lo + 10, 40)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; chaos.append([g, k])
func _placa(n: int) -> ArrayMesh:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var m := n + 3
	for j in m: for i in m: var s := i == 0 or j == 0 or i == m - 1 or j == m - 1; v.append(Vector3(clampf((i - 1.0) / n, 0, 1) * 40.0 - 20.0, -1.5 if s else 0.0, clampf((j - 1.0) / n, 0, 1) * 40.0 - 20.0))
	for j in m - 1: for i in m - 1: var a := j * m + i; ix.append_array([a, a + 1, a + m, a + 1, a + m + 1, a + m])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return me
func _semeia(n: String, malha: Mesh, buf: PackedFloat32Array, st: PackedFloat32Array) -> void:
	var alc: float = PLANTAS[n][0]; var mat := _mat_planta(n, PLANTAS[n][1], alc)
	for s in st.size() / 10:
		var a := int(st[s * 10]); var b := int(st[s * 10 + 1]); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malha; mm.instance_count = b - a; mm.buffer = buf.slice(a * 16, b * 16); var e := maxf(st[s * 10 + 8], st[s * 10 + 9]) * 2.2 + 0.6; var lo := Vector3(st[s * 10 + 2], st[s * 10 + 3], st[s * 10 + 4]); var hi := Vector3(st[s * 10 + 5], st[s * 10 + 6], st[s * 10 + 7]); mm.custom_aabb = AABB(lo, hi - lo).grow(e)
		var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = mat; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); setores.append([g, n, (hi - lo).length() * 0.5 + e])
static func _omni(cor: Color, alc: float, aten := 1.2, nevoa := 1.0) -> OmniLight3D: var l := OmniLight3D.new(); l.light_color = cor; l.omni_range = alc; l.omni_attenuation = aten; l.light_energy = 0.0; l.light_volumetric_fog_energy = nevoa; l.shadow_bias = 0.06; l.shadow_normal_bias = 2.0; l.visible = false; return l
## Lampião da colônia: pé de raízes, âmbar com a chama, seis élitros que se abrem. O coração da luz fica a 7 do chão.
func _lampiao(i: int, malha: Mesh) -> void:
	var f := Mapa.FLORES[i]; var n := Node3D.new(); n.position = Vector3(f.x, Mapa.altura(f.x, f.y), f.y); n.rotation.y = i * 1.3; n.name = "Flor%d" % i; add_child(n); var g := MeshInstance3D.new(); g.mesh = malha; g.custom_aabb = AABB(Vector3(-8, -2, -8), Vector3(16, 15, 16)); n.add_child(g)
	var ml := [_mat("elitro%d" % i, "cerne_elitro", {"fase": i * 2.1}), _mat("vidro%d" % i, "cerne_vidro", {"fase": i * 0.37}), _mat("pe%d" % i, "cerne_obra", {"lenho_c": _tc("lenho_cor.jpg"), "lenho_r": _tc("lenho_rel.webp"), "podre_c": _t2("podre_cor.jpg")})]
	for k in 3: g.set_surface_override_material(k, ml[k])
	g.layers = 2; var l := _omni(QUENTE, 66.0, 1.15, 1.5); l.position = Vector3(0, ALTO_FLOR + 1.2, 0); l.light_size = 0.6; l.light_cull_mask = 0xFFFFD; l.distance_fade_enabled = true; l.distance_fade_begin = 190.0; l.distance_fade_length = 60.0; l.distance_fade_shadow = 90.0; n.add_child(l)
	var lb := _omni(QUENTE, 14.0, 1.0, 0.0); lb.position = Vector3(0, 13.5, 0); lb.light_cull_mask = 2; n.add_child(lb)  # luz só da própria peça: dá volume ao chapéu e às costas dos élitros
	flores.append({"mats": ml, "luz": l, "luz_b": lb, "ab": 0.0, "vida": 1.0, "onda": -1.0, "forca": 0.0, "pos": n.position + Vector3.UP * ALTO_FLOR, "no": n})
	var vl := _omni(Color(1.0, 0.70, 0.42), 46.0, 1.1, 0.7); var d := f.normalized() * 131.0; vl.position = Vector3(d.x, Mapa.altura(f.x, f.y) + 17.0, d.y); add_child(vl); vilas.append(vl)  # as janelas acesas da vila
func _luar(fx: PackedFloat32Array) -> void:
	var bq := QuadMesh.new(); bq.size = Vector2.ONE; var n := fx.size() / 8; var dir := LUA_DIR.normalized(); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = bq; mm.instance_count = n; mm.custom_aabb = AABB(Vector3(-170, -10, -170), Vector3(340, 260, 340)); var rt: Texture2D = load("res://assets/texturas/clima_ruido.png")
	var mf := ShaderMaterial.new(); mf.shader = load("res://shaders/cerne_feixe.gdshader"); mf.set_shader_parameter("ruido_tex", rt); mf.set_shader_parameter("luz_dir", dir); mats["feixe"] = mf; var mr := ShaderMaterial.new(); mr.shader = load("res://shaders/cerne_fresta.gdshader"); mr.set_shader_parameter("ruido_tex", rt); mats["fresta"] = mr
	for i in n:
		var pe := Vector3(fx[i * 8], fx[i * 8 + 1], fx[i * 8 + 2]); var r := fx[i * 8 + 3]; var boca := Vector3(fx[i * 8 + 4], fx[i * 8 + 5], fx[i * 8 + 6]); var comp := pe.distance_to(boca); mm.set_instance_transform(i, Transform3D(Basis(), pe)); mm.set_instance_custom_data(i, Color(r, comp + 3.0, fposmod(i * 0.381, 1.0), 1.0 if i == 0 else 0.72))
		var l := SpotLight3D.new(); l.position = boca + dir * 4.0; l.basis = Basis.looking_at(-dir); l.light_color = LUAR; l.spot_range = comp + 40.0; l.spot_attenuation = 0.35; l.spot_angle = rad_to_deg(atan(r * 1.5 / comp)); l.spot_angle_attenuation = 0.7; l.light_specular = 0.25; l.light_volumetric_fog_energy = 1.4; l.shadow_bias = 0.08; l.shadow_normal_bias = 2.0; add_child(l)
		var pa := Vector3(boca.x, 0, boca.z).normalized(); var q := MeshInstance3D.new(); q.mesh = bq; q.material_override = mr; q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; q.transform = Transform3D(Basis.looking_at(pa) * Basis.from_scale(Vector3(r * 2.2, r * 7.0, 1.0)), boca - pa * 4.2); add_child(q)
		var o := _omni(LUAR, 26.0, 1.0, 0.5); o.position = boca - pa * 8.0; o.visible = true; add_child(o); luares.append([l, 11.0 if i == 0 else 7.5, o])
	var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = mf; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.name = "Luar"; add_child(g)
func _monta_seiva() -> void:
	for i in 8:
		var l := _omni(Color(1.0, 0.80, 0.58) if i else Color(1.0, 0.86, 0.66), 120.0 if i == 0 else 78.0, 0.9, 0.55); var a := i * TAU / 7.0; var r := 0.0 if i == 0 else 100.0; l.position = Vector3(cos(a) * r, 62.0 if i == 0 else 26.0 + 16.0 * float(i % 2), sin(a) * r); l.light_specular = 0.35; add_child(l); cordiais.append([l, 2.4 if i == 0 else 2.0, 0.30 if i == 0 else 0.34 + 0.05 * float(i % 3)])
	var rg := RandomNumberGenerator.new(); rg.seed = 21; var qm := QuadMesh.new(); qm.size = Vector2.ONE; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.use_colors = true; mm.mesh = qm; mm.instance_count = 5200
	for i in 5200: mm.set_instance_transform(i, Transform3D()); mm.set_instance_color(i, Color(rg.randf(), rg.randf(), rg.randf())); mm.set_instance_custom_data(i, Color(rg.randf(), rg.randf(), rg.randf(), rg.randf()))
	mm.custom_aabb = AABB(Vector3(-160, -10, -160), Vector3(320, 180, 320)); _faiscas = MultiMeshInstance3D.new(); _faiscas.multimesh = mm; _faiscas.material_override = _mat("faisca", "cerne_faisca"); _faiscas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _faiscas.visible = false; _faiscas.name = "Faiscas"; add_child(_faiscas)
func _monta_gaiola(malha: Mesh) -> void:
	var a := Mapa.ARENA; _gaiola = _peca(malha, _mat("gaiola", "cerne_gaiola")); _gaiola.name = "Gaiola"; _gaiola.position = Vector3(a.x, Mapa.altura(a.x, a.y) + ALTO_GAIOLA, a.y); _gaiola.custom_aabb = AABB(Vector3(-24, -30, -24), Vector3(48, 160, 48)); _gaiola_luz = _omni(Color(0.86, 1.0, 0.42), 58.0, 1.1, 1.3); _gaiola_luz.light_size = 0.15; _gaiola.add_child(_gaiola_luz)
	var gt := GradientTexture2D.new(); gt.fill = GradientTexture2D.FILL_RADIAL; gt.fill_from = Vector2(0.5, 0.5); gt.fill_to = Vector2(0.5, 0.0); gt.gradient = Gradient.new(); gt.gradient.offsets = PackedFloat32Array([0.0, 0.05, 0.16, 0.42, 1.0]); gt.gradient.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 0.9, 0.75), Color(0.9, 1, 0.6, 0.22), Color(0.8, 1, 0.5, 0.05), Color(1, 1, 1, 0)])
	var hm := StandardMaterial3D.new(); hm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED; hm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA; hm.blend_mode = BaseMaterial3D.BLEND_MODE_ADD; hm.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED; hm.albedo_texture = gt; hm.disable_fog = true; mats["pisco"] = hm; var q := QuadMesh.new(); q.size = Vector2.ONE * 7.0; q.material = hm; var g := MeshInstance3D.new(); g.mesh = q; g.name = "Pisco"; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _gaiola.add_child(g)
## Onde a gaiola está pendurada (o meio dela), para quem anima a queda do Pisco.
func ponto_gaiola() -> Vector3: return _gaiola.position if _gaiola else Vector3(0, ALTO_GAIOLA, 0)
## k 0 inteira .. 1 estourou e sumiu; brilho 0..1 = a luz do vaga-lume lá dentro.
func gaiola(k: float, brilho: float) -> void:
	_gk = clampf(k, 0.0, 1.0); _gb = clampf(brilho, 0.0, 1.0); if not _gaiola: return
	_gaiola.visible = _gk < 1.0; _gaiola_luz.visible = _gb > 0.01 and _gk < 1.0; (mats.gaiola as ShaderMaterial).set_shader_parameter("k", _gk)
## v 0..1: as veias de luz nascem no centro da arena, correm pelo chão, sobem pelas fibras, costelas e parede e somem no alto.
func seiva(v: float) -> void:
	v = clampf(v, 0.0, 1.0); if is_equal_approx(v, seiva_v) and _rodou: return
	seiva_v = v; for m in todos: m.set_shader_parameter("seiva", v)
	if _faiscas: _faiscas.visible = v > 0.02
func _uniformes() -> void:
	var v := PackedVector4Array(); var fo := PackedFloat32Array(); v.resize(5); fo.resize(5)
	for i in flores.size(): var f: Dictionary = flores[i]; v[i] = Vector4(f.pos.x, f.pos.y, f.pos.z, 0.0 if f.onda < 0 else ONDA * (1.0 - pow(1.0 - f.onda, 1.8))); fo[i] = f.forca
	for m in todos: m.set_shader_parameter("flores", v); m.set_shader_parameter("forca", fo); m.set_shader_parameter("seiva", seiva_v)
func mostrar(j: Dictionary, dt: float) -> void:
	_rodou = true; _t += dt; var ol: Vector3 = (j.cam as Transform3D).origin; var h: Dictionary = j.get("h", {}); var hp: Vector3 = h.get("pos", Vector3(0, -99, 0)); var he := float(h.get("brilho", 0.0)); var mexeu := false; var b := ClimaCerne.breu_v; var claro := 1.0 - 0.88 * b
	for f: Dictionary in flores:
		var alvo := 1.0 if f.ab > 0.75 else 0.0; var fo: float = move_toward(f.forca, alvo * lerpf(0.55, 1.0, f.vida), dt * (1.2 if alvo > 0 else 0.5)); if fo != f.forca: f.forca = fo; mexeu = true
		if alvo > 0 and f.onda < 1.0: f.onda = minf(1.0, maxf(0.0, f.onda) + dt / TEMPO_ONDA); mexeu = true
		if alvo == 0 and f.forca == 0.0 and f.onda >= 0.0: f.onda = -1.0; mexeu = true
		if f.ab > 0.02:
			var falha := 1.0 if f.vida > 0.55 else lerpf(0.45 + 0.55 * float(fmod(sin(floorf(_t * 10.0)) * 91.7, 1.0) > 0.0), 1.0, f.vida / 0.55); var k: float = smoothstep(0.1, 1.0, f.ab) * lerpf(0.35, 1.0, f.vida) * falha; var pisca := 1.0 + 0.045 * sin(_t * 7.3 + f.pos.x) + 0.03 * sin(_t * 12.7 + f.pos.z)
			(f.luz as OmniLight3D).light_energy = 9.0 * k * pisca * claro; (f.luz_b as OmniLight3D).light_energy = 1.3 * k * pisca * claro; (f.mats[1] as ShaderMaterial).set_shader_parameter("acesa", k * pisca); (f.mats[2] as ShaderMaterial).set_shader_parameter("acesa", k)
	_medo = lerpf(_medo, clampf(float(j.get("ameaca", 0.0)), 0.0, 1.0), 1.0 - exp(-dt * 2.0)); if mexeu: _uniformes()
	for i in vilas.size(): var f: Dictionary = flores[i]; var vl: OmniLight3D = vilas[i]; var on := smoothstep(0.42, 0.75, float(f.onda)) * float(f.forca); vl.visible = on > 0.01; vl.light_energy = 2.6 * on * claro * (1.0 + 0.05 * sin(_t * 3.1 + i * 2.0))
	for i in luares.size(): var on := (1.0 - 0.80 * smoothstep(0.35, 1.0, seiva_v)) * (1.0 - b) * (0.92 + 0.08 * sin(_t * 0.23 + i * 1.7)); (luares[i][0] as SpotLight3D).light_energy = float(luares[i][1]) * on; (luares[i][2] as OmniLight3D).light_energy = 2.2 * on
	var lu := (1.0 - 0.75 * smoothstep(0.35, 1.0, seiva_v)) * (1.0 - b); (mats.feixe as ShaderMaterial).set_shader_parameter("forca", 0.16 * lu); (mats.feixe as ShaderMaterial).set_shader_parameter("t", _t); (mats.fresta as ShaderMaterial).set_shader_parameter("forca", lu)
	for c: Array in cordiais: var on := smoothstep(float(c[2]), float(c[2]) + 0.45, seiva_v); var l: OmniLight3D = c[0]; l.visible = on > 0.01; l.light_energy = float(c[1]) * on * claro * (1.0 + 0.04 * sin(_t * 1.1 + l.position.x))
	if _gaiola.visible:
		_tremor = _gk * _gk * (1.0 - smoothstep(0.82, 1.0, _gk)); _gaiola.rotation = Vector3(0.030 * sin(_t * 0.7) + _tremor * 0.05 * sin(_t * 33.0), _t * 0.05, 0.024 * sin(_t * 0.53 + 1.0) + _tremor * 0.05 * sin(_t * 29.0)); var pis := (0.80 + 0.20 * sin(_t * 2.1)) * _gb; var es := smoothstep(0.80, 0.90, _gk) * (1.0 - smoothstep(0.93, 1.0, _gk)); _gaiola_luz.light_energy = (4.6 * pis + 16.0 * es * _gb) * (1.0 - 0.45 * b); _gaiola_luz.position = Vector3(sin(_t * 1.3) * 0.5, sin(_t * 1.7) * 0.4 - 0.3, cos(_t * 1.1) * 0.5) * (1.0 - _gk * 0.5); var no := _gaiola.get_node("Pisco") as Node3D; no.position = _gaiola_luz.position; no.scale = Vector3.ONE * (0.7 + 0.5 * pis + 2.2 * es); no.visible = _gb > 0.01; (mats.pisco as StandardMaterial3D).albedo_color = Color(0.95, 1.0, 0.62) * (1.7 * pis + 5.0 * es) * (1.0 - smoothstep(0.94, 1.0, _gk)); (mats.gaiola as ShaderMaterial).set_shader_parameter("brilho", pis + es)
	for m in todos: m.set_shader_parameter("relogio", _t); m.set_shader_parameter("heroi", hp); m.set_shader_parameter("heroi_e", he); m.set_shader_parameter("olho", ol); m.set_shader_parameter("medo", _medo)
	if b != _breu: _breu = b; for m in todos: m.set_shader_parameter("breu", b)
## abertura 0 lampião fechado e apagado .. 1 aberto e aceso; vida 0..1 durante a defesa. Chamada já aberta antes do primeiro quadro (partida salva), a terra nasce acordada.
func flor(i: int, abertura: float, vida: float) -> void:
	if i >= flores.size(): return
	var f: Dictionary = flores[i]; if f.ab == abertura and f.vida == vida: return
	f.ab = abertura; f.vida = vida; (f.luz as OmniLight3D).visible = abertura > 0.02; (f.luz_b as OmniLight3D).visible = abertura > 0.02; (f.mats[0] as ShaderMaterial).set_shader_parameter("abertura", abertura); (f.mats[0] as ShaderMaterial).set_shader_parameter("vida", vida); (f.mats[1] as ShaderMaterial).set_shader_parameter("vida", vida)
	if abertura <= 0.02: (f.mats[1] as ShaderMaterial).set_shader_parameter("acesa", 0.0); (f.mats[2] as ShaderMaterial).set_shader_parameter("acesa", 0.0)
	if not _rodou and abertura > 0.75: f.onda = 1.0; f.forca = 1.0; _uniformes()
func ja(acordada: bool) -> void:
	for i in 3: flor(i, 1.0 if acordada else 0.0, 1.0); var f: Dictionary = flores[i]; f.onda = 1.0 if acordada else -1.0; f.forca = 1.0 if acordada else 0.0
	_uniformes()
func alto(_v: bool) -> void: pass  # lugar fechado: não há por cima
func qualidade(n: int) -> void:
	_q = clampi(n, 0, 2); var on := GeometryInstance3D.SHADOW_CASTING_SETTING_ON; var off := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var lim: Array = [[0.0, 46.0], [34.0, 84.0], [50.0, 128.0]][_q]
	for c: Array in chaos:
		var g: MeshInstance3D = c[0]; g.visible = not (c[1] == 0 and _q == 0)
		match c[1]:
			0: g.visibility_range_end = lim[0]
			1: g.visibility_range_begin = lim[0]; g.visibility_range_end = lim[1]
			2: g.visibility_range_begin = lim[1]
	for s: Array in setores:
		var g: MultiMeshInstance3D = s[0]; var p: Array = PLANTAS[s[1]]; var alc: float = p[0] * ALCANCE[_q]; var fixo: bool = p[0] == 0 or p[1] in ["obra", "balanca", "piche"]; g.multimesh.visible_instance_count = -1 if _q == 2 or fixo else maxi(1, int(g.multimesh.instance_count * DENSIDADE[_q])); g.cast_shadow = on if p[2] > 0 and _q >= 3 - p[2] else off; g.lod_bias = [0.6, 1.0, 1.4][_q]
		if p[0] > 0: g.visibility_range_end = alc + s[2]; if p[1] != "casca": (g.material_override as ShaderMaterial).set_shader_parameter("some", alc)
	for g: Array in grandes: (g[0] as MeshInstance3D).lod_bias = [0.5, 0.9, 1.3][_q]
	for f: Dictionary in flores: (f.luz as OmniLight3D).shadow_enabled = _q == 2
	for i in luares.size(): (luares[i][0] as SpotLight3D).shadow_enabled = _q == 2 or (_q == 1 and i == 0); (luares[i][2] as OmniLight3D).visible = _q > 0
	if _gaiola_luz: _gaiola_luz.shadow_enabled = _q > 0
	if _faiscas: _faiscas.multimesh.visible_instance_count = [1400, 3000, 5200][_q]
func _exit_tree() -> void: seiva_v = 0.0
