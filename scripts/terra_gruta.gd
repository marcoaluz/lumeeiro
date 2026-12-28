class_name TerraGruta
extends Node3D
## A Gruta das Teias: caverna fechada de pedra molhada, drusas de cristal que tingem a rocha, raízes da Árvore-Mãe furando o teto, teias com orvalho.
## Formas prontas em assets/terras/gruta/*.res (oficina em ferramentas/terras/gruta_*, em cima de Mapa). Teias: `rompe_teia(i)` e `inteiras(lista)`, na ordem de MapaTerras.teias().
const TEX := "res://assets/texturas/mata_"; const TEG := "res://assets/texturas/gruta_"; const PASTA := "res://assets/terras/gruta/"; const ALTO_FLOR := 7.0; const ONDA := 78.0; const TEMPO_ONDA := 8.0; const RASGO := 0.6
# planta: alcance na qualidade 2, shader, faz sombra (0 nunca, 1 só ultra, 2 alta e ultra)
const PLANTAS := {"ponta0": [0, "rocha", 2], "ponta1": [0, "rocha", 2], "ponta2": [0, "rocha", 2], "ponta3": [0, "rocha", 2], "cristal0": [0, "cristal", 0], "cristal1": [0, "cristal", 0], "cristal2": [0, "cristal", 0], "drusinha0": [130, "cristal", 0], "drusinha1": [130, "cristal", 0], "canudos": [95, "fina", 0], "cortina": [130, "fina", 1], "veu": [130, "veu", 0], "radicela": [100, "casca", 0], "cascalho": [55, "rocha", 0], "cogumelinhos": [95, "fungo", 0]}
const DENSIDADE := [0.50, 0.80, 1.0]; const ALCANCE := [0.62, 0.84, 1.0]; const FAM_FLOR := [0.1, 0.43, 0.77]
const CORES := [Color(0.50, 0.20, 1.0), Color(0.10, 0.74, 1.0), Color(1.0, 0.50, 0.12)]
var mats := {}; var todos: Array[ShaderMaterial] = []; var chaos: Array = []; var setores: Array = []; var grandes: Array = []; var flores: Array = []; var luzes: Array = []; var teias: Array = []; var _q := 2; var _t := 0.0; var _rodou := false; var _seiva := 0.0; var _medo := 0.0; var _relevo: Texture2D; var _teto: Texture2D
static func _t2(n: String) -> Texture2D: return load(TEX + n)
static func _tg(n: String) -> Texture2D: return load(TEG + n)
func _mat(nome: String, arq: String, extra := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % arq); m.set_shader_parameter("ruido_t", _t2("ruido.png")); m.set_shader_parameter("altura_t", _relevo); m.set_shader_parameter("teto_t", _teto)
	for k: String in extra: m.set_shader_parameter(k, extra[k])
	mats[nome] = m; todos.append(m); return m
func montar(q: int) -> void:
	_q = q; var nomes := ["formas", "plantas", "semeadura", "relevo"]; for n: String in nomes: ResourceLoader.load_threaded_request(PASTA + n + ".res")
	var R := {}; for n: String in nomes: R[n] = ResourceLoader.load_threaded_get(PASTA + n + ".res")
	_relevo = ImageTexture.create_from_image(R.relevo.get_meta("relevo")); _teto = ImageTexture.create_from_image(R.relevo.get_meta("teto")); _materiais(); _placas(); var formas: Dictionary = R.formas.get_meta("malhas"); var pl: Dictionary = R.plantas.get_meta("malhas")
	for n: String in formas: var tp := n.get_slice("_", 0); var g := _peca(formas[n], mats.raiz if tp == "raiz" else mats.rocha); g.name = n; grandes.append([g, tp])
	for n: String in PLANTAS: _semeia(n, pl[n], R.semeadura.get_meta("mm_" + n), R.semeadura.get_meta("se_" + n))
	for i in 3: _flor(i, pl["flor%d" % i])
	_drusas(); _teias(); qualidade(q); _uniformes()
func _materiais() -> void:
	var ro := {"rocha_c": _tg("rocha_cor.jpg"), "rocha_r": _tg("rocha_rel.jpg"), "escor_c": _tg("escorrido_cor.jpg"), "escor_r": _tg("escorrido_rel.jpg")}; var pr := ro.merged({"splat_t": _tg("splat.png"), "areia_c": _t2("areia_cor.jpg"), "areia_r": _t2("areia_rel.jpg")})
	_mat("chao", "gruta_placa", pr); _mat("teto", "gruta_placa", pr.merged({"teto": 1.0})); _mat("rocha", "gruta_rocha", ro)
	_mat("raiz", "mata_casca", {"musgo_c": _t2("musgo_cor.jpg"), "musgo_r": _t2("musgo_rel.jpg"), "solo_c": _t2("solo_cor.jpg"), "liquen_c": _t2("liquen_cor.webp"), "casca_c": _t2("casca_cor.jpg"), "casca_r": _t2("casca_rel.jpg")})
func _mat_planta(n: String, tipo: String, alc: float) -> ShaderMaterial:
	var ro := {"rocha_c": _tg("rocha_cor.jpg"), "rocha_r": _tg("rocha_rel.jpg"), "escor_c": _tg("escorrido_cor.jpg"), "escor_r": _tg("escorrido_rel.jpg"), "some": alc if alc > 0.0 else 5000.0}
	match tipo:
		"rocha": return _mat(n, "gruta_rocha", ro)
		"fina": return _mat(n, "gruta_fina", ro.merged({"fino": 1.0}))
		"cristal": return _mat(n, "gruta_cristal", {"some": alc, "forca_c": 1.0 if n.begins_with("cristal") else 1.25})
		"veu": return _mat(n, "gruta_veu", {"some": alc, "teia_t": _t2("teia.png")})
		"casca": return mats.raiz
	return _mat(n, "gruta_fungo", {"some": alc})
func _peca(m: Mesh, mat: Material) -> MeshInstance3D: var g := MeshInstance3D.new(); g.mesh = m; g.material_override = mat; add_child(g); return g
## Chão e teto em setores de 40, com as mesmas três placas; no teto a placa é a mesma, virada.
func _placas() -> void:
	for lado in 2:
		var ms := [_placa(80, lado == 1), _placa(40, lado == 1), _placa(16, lado == 1)]
		for i in 10: for j in 10:
			var c := Vector3((i - 5) * 40.0 + 20.0, 0, (j - 5) * 40.0 + 20.0); if Vector2(c.x, c.z).length() > Mapa.RAIO + 34.0: continue
			var lo := 1e9; var hi := -1e9; for a in 5: for b in 5: var x := c.x + (a - 2) * 10.0; var z := c.z + (b - 2) * 10.0; var h := Mapa.teto(x, z) if lado == 1 else Mapa.altura(x, z); lo = minf(lo, h); hi = maxf(hi, h)
			for k in 3: var g := _peca(ms[k], mats.teto if lado == 1 else mats.chao); g.position = c; g.custom_aabb = AABB(Vector3(-20, lo - 5, -20), Vector3(40, hi - lo + 10, 40)); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; chaos.append([g, k])
func _placa(n: int, vira: bool) -> ArrayMesh:
	var v := PackedVector3Array(); var ix := PackedInt32Array(); var nn := PackedVector3Array(); var m := n + 3
	for j in m: for i in m: var s := i == 0 or j == 0 or i == m - 1 or j == m - 1; v.append(Vector3(clampf((i - 1.0) / n, 0, 1) * 40.0 - 20.0, -1.5 if s else 0.0, clampf((j - 1.0) / n, 0, 1) * 40.0 - 20.0)); nn.append(Vector3.DOWN if vira else Vector3.UP)
	for j in m - 1: for i in m - 1: var a := j * m + i; ix.append_array([a, a + m, a + 1, a + 1, a + m, a + m + 1] if vira else [a, a + 1, a + m, a + 1, a + m + 1, a + m])
	var ar := []; ar.resize(Mesh.ARRAY_MAX); ar[Mesh.ARRAY_VERTEX] = v; ar[Mesh.ARRAY_NORMAL] = nn; ar[Mesh.ARRAY_INDEX] = ix; var me := ArrayMesh.new(); me.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, ar); return me
func _semeia(n: String, malha: Mesh, buf: PackedFloat32Array, st: PackedFloat32Array) -> void:
	var alc: float = PLANTAS[n][0]; var mat := _mat_planta(n, PLANTAS[n][1], alc)
	for s in st.size() / 10:
		var a := int(st[s * 10]); var b := int(st[s * 10 + 1]); var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = malha; mm.instance_count = b - a; mm.buffer = buf.slice(a * 16, b * 16); var e := maxf(st[s * 10 + 8], st[s * 10 + 9]) * 1.2 + 0.6; var lo := Vector3(st[s * 10 + 2], st[s * 10 + 3], st[s * 10 + 4]); var hi := Vector3(st[s * 10 + 5], st[s * 10 + 6], st[s * 10 + 7]); mm.custom_aabb = AABB(lo, hi - lo).grow(e)
		var g := MultiMeshInstance3D.new(); g.multimesh = mm; g.material_override = mat; g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(g); setores.append([g, n, (hi - lo).length() * 0.5 + e])
func _flor(i: int, malha: Mesh) -> void:
	var f := Mapa.FLORES[i]; var n := Node3D.new(); n.position = Vector3(f.x, Mapa.altura(f.x, f.y), f.y); n.rotation.y = i * 1.3; n.name = "Flor%d" % i; add_child(n); var g := MeshInstance3D.new(); g.mesh = malha; g.custom_aabb = AABB(Vector3(-13, -2, -13), Vector3(26, 24, 26)); n.add_child(g); var fam: float = FAM_FLOR[i]
	var ml := [_mat("flor%d" % i, "gruta_flor", {"familia": fam, "fase": i * 2.1}), _mat("coracao%d" % i, "gruta_cristal", {"unico": 1.0, "familia": 0.77, "acesa": 0.05, "forca_c": 2.0}), _mat("pe%d" % i, "gruta_cristal", {"unico": 1.0, "familia": fam, "acesa": 0.10})]
	for k in 3: g.set_surface_override_material(k, ml[k])
	var l := OmniLight3D.new(); l.position = Vector3(0, ALTO_FLOR + 3.0, 0); l.light_color = (CORES[i] as Color).lerp(Color(1.0, 0.74, 0.42), 0.55); l.omni_range = 50.0; l.omni_attenuation = 1.2; l.light_size = 0.5; l.light_energy = 0.0; l.light_volumetric_fog_energy = 1.4; l.distance_fade_enabled = true; l.distance_fade_begin = 170.0; l.distance_fade_length = 50.0; l.distance_fade_shadow = 90.0; l.visible = false; l.shadow_bias = 0.06; l.shadow_normal_bias = 2.0; n.add_child(l)
	flores.append({"mats": ml, "luz": l, "ab": 0.0, "vida": 1.0, "onda": -1.0, "forca": 0.0, "pos": n.position + Vector3.UP * ALTO_FLOR, "no": n})
## Uma luz por moita de cristal: é ela que pinta a pedra em volta.
static func drusas() -> Array:
	var o := []; var ant := Vector3(1e6, 0, 0)
	for c: Dictionary in Mapa.obstaculos():
		if c.t != Mapa.CRISTAL: continue
		var b: Vector3 = c.pts[0]; if Vector2(b.x - ant.x, b.z - ant.z).length() < 5.5: continue
		ant = b; o.append({"pos": b, "topo": c.pts[2], "fam": int(c.familia), "alto": (c.pts[2] as Vector3).distance_to(b)})
	return o
func _drusas() -> void:
	for d: Dictionary in drusas():
		var l := OmniLight3D.new(); l.position = (d.pos as Vector3).lerp(d.topo, 0.62) + Vector3.UP * 1.2; l.light_color = CORES[d.fam]; l.omni_range = 20.0 + float(d.alto) * 1.5; l.omni_attenuation = 1.05; l.light_size = 0.8; l.light_specular = 0.7; l.light_volumetric_fog_energy = 0.8; l.distance_fade_enabled = true; l.distance_fade_begin = 130.0; l.distance_fade_length = 40.0; l.distance_fade_shadow = 55.0; l.shadow_bias = 0.08; l.shadow_normal_bias = 2.0; add_child(l); luzes.append([l, 8.0 + float(d.alto) * 0.34, d.pos])
func _teias() -> void:
	var m := _mat("teia", "gruta_teia"); var p := PlaneMesh.new(); p.size = Vector2(2, 2); p.subdivide_width = 22; p.subdivide_depth = 22; var lista := MapaTerras.teias()
	for i in lista.size(): var w: Dictionary = lista[i]; var g := _cartao(p, m, w.c, w.n, w.r, fposmod(i * 0.6180339, 1.0)); g.name = "Teia%d" % i; g.visibility_range_end = 120.0; teias.append({"no": g, "rasgo": 0.0, "inteira": true})
	var gm := _mat("teiona", "gruta_teia", {"raios": 31.0, "voltas": 26.0, "fio": 0.075, "gota": 3.2, "borda": 1.30, "brilho": 2.6}); var pg := p.duplicate() as PlaneMesh; pg.subdivide_width = 40; pg.subdivide_depth = 40; var a := Mapa.ARENA; var y := Mapa.teto(a.x, a.y) - 11.0; _cartao(pg, gm, Vector3(a.x, y, a.y), Vector3(0.10, -1.0, 0.06).normalized(), 36.0, 0.37).name = "TeiaDaChefe"
func _cartao(p: Mesh, m: Material, c: Vector3, n: Vector3, r: float, s: float) -> MeshInstance3D:
	var x := n.cross(Vector3.UP); if x.length() < 0.2: x = Vector3.RIGHT - n * n.x
	x = x.normalized().rotated(n, s * 0.8 - 0.4); var g := _peca(p, m); g.transform = Transform3D(Basis(x * r, n * r, x.cross(n) * r), c); g.custom_aabb = AABB(Vector3.ONE * -2.4, Vector3.ONE * 4.8); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; g.set_instance_shader_parameter("semente", s); g.set_instance_shader_parameter("rasgo", 0.0); return g
## Rasga a teia i: some em 0,6 s.
func rompe_teia(i: int) -> void:
	if i < 0 or i >= teias.size(): return
	var w: Dictionary = teias[i]; if not w.inteira: return
	w.inteira = false; w.rasgo = 0.001
## Diz de uma vez quais teias estão inteiras (ao começar, carregar ou recomeçar).
func inteiras(lista: Array[bool]) -> void:
	for i in mini(lista.size(), teias.size()): var w: Dictionary = teias[i]; w.inteira = lista[i]; w.rasgo = 0.0; (w.no as MeshInstance3D).visible = lista[i]; (w.no as MeshInstance3D).set_instance_shader_parameter("rasgo", 0.0)
func _uniformes() -> void:
	var v := PackedVector4Array(); var fo := PackedFloat32Array()
	for f: Dictionary in flores: v.append(Vector4(f.pos.x, f.pos.y, f.pos.z, 0.0 if f.onda < 0 else ONDA * (1.0 - pow(1.0 - f.onda, 1.8)))); fo.append(f.forca)
	while v.size() < 5: v.append(Vector4.ZERO); fo.append(0.0)
	for m in todos: m.set_shader_parameter("flores", v); m.set_shader_parameter("forca", fo)
	mats.raiz.set_shader_parameter("seiva", _seiva)
	for l: Array in luzes:
		var a := 0.0; for f: Dictionary in flores: if f.onda >= 0.0: a = maxf(a, smoothstep(0.0, 1.0, (ONDA * (1.0 - pow(1.0 - f.onda, 1.8)) - Vector2(l[2].x - f.pos.x, l[2].z - f.pos.z).length()) / 14.0) * f.forca)
		(l[0] as OmniLight3D).set_meta("viva", lerpf(0.62, 1.15, a))
func mostrar(j: Dictionary, dt: float) -> void:
	_rodou = true; _t += dt; var ol: Vector3 = (j.cam as Transform3D).origin; var hp: Vector3 = j.h.pos if j.has("h") and j.h.has("pos") else Vector3(0, -99, 0); var mexeu := false
	for f: Dictionary in flores:
		var alvo := 1.0 if f.ab > 0.75 else 0.0; var fo: float = move_toward(f.forca, alvo * lerpf(0.55, 1.0, f.vida), dt * (1.2 if alvo > 0 else 0.5)); if fo != f.forca: f.forca = fo; mexeu = true
		if alvo > 0 and f.onda < 1.0: f.onda = minf(1.0, maxf(0.0, f.onda) + dt / TEMPO_ONDA); mexeu = true
		if alvo == 0 and f.forca == 0.0 and f.onda >= 0.0: f.onda = -1.0; mexeu = true
		if f.ab > 0.02:
			var falha := 1.0 if f.vida > 0.55 else lerpf(0.45 + 0.55 * float(fmod(sin(floorf(_t * 10.0)) * 91.7, 1.0) > 0.0), 1.0, f.vida / 0.55); var k: float = smoothstep(0.1, 1.0, f.ab) * lerpf(0.35, 1.0, f.vida) * falha
			(f.luz as OmniLight3D).light_energy = 7.0 * k * (1.0 + 0.05 * sin(_t * 1.7 + f.pos.x)); (f.mats[1] as ShaderMaterial).set_shader_parameter("acesa", 0.05 + 1.0 * k); (f.mats[2] as ShaderMaterial).set_shader_parameter("acesa", 0.10 + 1.1 * k)
	var s := lerpf(_seiva, float(j.get("prog", 0.0)), 1.0 - exp(-dt * 0.6)); if absf(s - _seiva) > 0.0004: _seiva = s; mexeu = true
	_medo = lerpf(_medo, clampf(float(j.get("ameaca", 0.0)), 0.0, 1.0), 1.0 - exp(-dt * 2.0)); if mexeu: _uniformes()
	for i in luzes.size(): var l: OmniLight3D = luzes[i][0]; l.light_energy = float(luzes[i][1]) * float(l.get_meta("viva", 0.62)) * (0.92 + 0.08 * sin(_t * (0.5 + fposmod(i * 0.37, 1.0)) + i * 2.0)) * lerpf(1.0, 0.30 + 0.25 * float(sin(floorf(_t * 7.0 + i * 3.0) * 12.9) > 0.0), _medo)
	for w: Dictionary in teias:
		if w.inteira or not (w.no as MeshInstance3D).visible: continue
		w.rasgo = minf(1.0, float(w.rasgo) + dt / RASGO); (w.no as MeshInstance3D).set_instance_shader_parameter("rasgo", w.rasgo); if w.rasgo >= 1.0: (w.no as MeshInstance3D).visible = false
	for m in todos: m.set_shader_parameter("relogio", _t); m.set_shader_parameter("heroi", hp); m.set_shader_parameter("olho", ol); m.set_shader_parameter("medo", _medo)
## abertura 0 botão de pedra .. 1 aberta e acesa; vida 0..1 durante a defesa. Chamada já aberta antes do primeiro quadro (partida salva), a gruta nasce acordada.
func flor(i: int, abertura: float, vida: float) -> void:
	if i >= flores.size(): return
	var f: Dictionary = flores[i]; if f.ab == abertura and f.vida == vida: return
	f.ab = abertura; f.vida = vida; (f.luz as OmniLight3D).visible = abertura > 0.02; (f.mats[0] as ShaderMaterial).set_shader_parameter("abertura", abertura); (f.mats[0] as ShaderMaterial).set_shader_parameter("vida", vida)
	if abertura <= 0.02: (f.mats[1] as ShaderMaterial).set_shader_parameter("acesa", 0.05); (f.mats[2] as ShaderMaterial).set_shader_parameter("acesa", 0.10)
	if not _rodou and abertura > 0.75: f.onda = 1.0; f.forca = 1.0; _seiva = maxf(_seiva, (i + 1) / 3.0); _uniformes()
func ja(acordada: bool) -> void:
	for i in 3: flor(i, 1.0 if acordada else 0.0, 1.0); var f: Dictionary = flores[i]; f.onda = 1.0 if acordada else -1.0; f.forca = 1.0 if acordada else 0.0
	_seiva = 1.0 if acordada else 0.0; _uniformes()
func alto(_v: bool) -> void: pass  # caverna fechada: não há por cima
func qualidade(n: int) -> void:
	_q = clampi(n, 0, 2); var on := GeometryInstance3D.SHADOW_CASTING_SETTING_ON; var off := GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var lim: Array = [[0.0, 46.0], [40.0, 84.0], [58.0, 128.0]][_q]
	for c: Array in chaos:
		var g: MeshInstance3D = c[0]; g.visible = not (c[1] == 0 and _q == 0)
		match c[1]:
			0: g.visibility_range_end = lim[0]
			1: g.visibility_range_begin = lim[0]; g.visibility_range_end = lim[1]
			2: g.visibility_range_begin = lim[1]
	for s: Array in setores:
		var g: MultiMeshInstance3D = s[0]; var p: Array = PLANTAS[s[1]]; var alc: float = p[0] * ALCANCE[_q]; g.multimesh.visible_instance_count = -1 if _q == 2 or p[0] == 0 else maxi(1, int(g.multimesh.instance_count * DENSIDADE[_q])); g.cast_shadow = on if p[2] > 0 and _q >= 3 - p[2] else off
		if p[0] > 0: g.visibility_range_end = alc + s[2]; if p[1] != "casca": (g.material_override as ShaderMaterial).set_shader_parameter("some", alc)
	for g: Array in grandes: (g[0] as MeshInstance3D).lod_bias = [0.5, 0.9, 1.3][_q]
	for f: Dictionary in flores: (f.luz as OmniLight3D).shadow_enabled = _q == 2
	for l: Array in luzes: (l[0] as OmniLight3D).shadow_enabled = _q == 2
