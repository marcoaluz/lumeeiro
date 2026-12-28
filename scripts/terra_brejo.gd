class_name TerraBrejo
extends TerraBrejoCopa
## O Brejo: água preta que espelha, mangues de raiz-escora, vitórias-régias, taboas e ninfeias.
## `onda(pos, forca)`: anéis na água. forca 0,2 = asa rasante; 1 = mergulho do herói; 4 a 6 = salto do Sapo. O que boia (vitórias-régias, folhas, aguapés) balança junto.
const N_ONDAS := 12; const VEL_ONDA := 5.2
const CORES_B := [[Color("f2c0c8"), Color("c8486c"), Color("ffc070"), Color("ffb040"), 0.0, 0.0], [Color("f4e4c0"), Color("f0ead8"), Color("ffcf7a"), Color("ffb845"), 0.0, 0.0], [Color("d8a0d8"), Color("6a3aa0"), Color("ffb86a"), Color("ffae4a"), 0.15, 0.0]]
var agua: MeshInstance3D; var _ondas: Array = []; var _fatuos: MultiMeshInstance3D
func montar(q: int) -> void:
	terra = "brejo"; _q = q; var r := _carrega(["formas", "plantas", "semeadura", "relevo"]); var se: Resource = r.semeadura; var pl: Dictionary = (load(PASTA + "plantas.res").get_meta("malhas") as Dictionary).duplicate(); pl.merge(r.plantas.get_meta("malhas"), true)
	plantas = {"seca": [105, "seca", 1], "ciscos": [40, "miudo", 0], "graveto0": [80, "miudo", 1], "graveto1": [80, "miudo", 1], "tufo0": [44, "tufo", 0], "tufo1": [44, "tufo", 0], "capsulas": [46, "miudo", 0], "samambaia0": [170, "folha", 2], "samambaia1": [140, "folha", 2], "baculo": [85, "miudo", 1], "trevos": [70, "folha", 1], "erva": [95, "folha", 2], "cogumelinhos": [80, "cogumelo", 0], "barba": [95, "barba", 0], "bromelia0": [140, "miudo", 1], "bromelia1": [140, "miudo", 1], "orquidea0": [90, "miudo", 0], "orquidea1": [90, "miudo", 0], "orelha0": [110, "miudo", 1], "orelha1": [110, "miudo", 1], "orelha2": [110, "miudo", 1],
		"vitoria0": [210, "vitoria", 2, 1], "vitoria1": [210, "vitoria", 2, 1], "vitoria2": [210, "vitoria", 2, 1], "folhinhas0": [120, "folhinhas", 0], "folhinhas1": [120, "folhinhas", 0], "ninfeia": [115, "ninfeia", 1], "boia": [60, "boiando", 0], "aguape0": [115, "boiando", 1], "aguape1": [115, "boiando", 1], "taboinha0": [190, "lamina", 2], "taboinha1": [190, "lamina", 2], "capim0": [85, "lamina", 1], "capim1": [85, "lamina", 1], "pneuma": [80, "miudo", 1], "muda": [130, "folha", 2], "veu0": [240, "veu", 1], "veu1": [240, "veu", 1], "tronco_longe": [0, "casca", 0], "copa": [0, "copa", 0]}
	_ondas.resize(N_ONDAS); for i in N_ONDAS: _ondas[i] = [Vector2.ZERO, 99.0, 0.0]
	var cm := _base_casca().merged({"agua_t": _tx("brejo_agua.png")}); _mt("casca", "brejo_casca", cm); _mt("tora", "brejo_tora", cm); _mt("pedra", "mata_pedra", cm.merged({"pedra_c": _t2("pedra_cor.jpg"), "pedra_r": _t2("pedra_rel.jpg")}))
	var lodo := {"splat_t": _tx("brejo_splat.png"), "lodo_c": _tx("brejo_lodo_cor.jpg"), "lodo_r": _tx("brejo_lodo_rel.jpg")}; _mt("chao", "brejo_chao", cm.merged(lodo)); _mt("agua", "brejo_agua", lodo.merged({"agua_t": _tx("brejo_agua.png"), "lentilha_c": _tx("brejo_lentilha_cor.webp"), "lentilha_r": _tx("brejo_lentilha_rel.jpg"), "nuvem_t": _tx("clima_ruido.png")})); _mt("lamina_fixa", "brejo_planta", {"some": 0.0}); _chao_acima(-1.0)
	var formas: Dictionary = r.formas.get_meta("malhas")
	for n: String in formas:
		var tp := n.get_slice("_", 0); var g := _peca(formas[n], mats[{"mangue": "casca", "cipo": "casca", "tora": "tora", "pedra": "pedra", "taboa": "lamina_fixa"}[tp]]); g.name = n; grandes.append([g, tp]); if tp == "cipo": g.visibility_range_end = 150.0
	_semeia_tudo(pl, se); _agua(); _luzinhas(se.get_meta("fatuos"))
	for i in 3:
		var c: Array = CORES_B[i]; _flor_no(i, pl["flor%d" % i], [_mt("petala%d" % i, "mata_petala", {"petala_t": _t2("petala.jpg"), "cor_base": c[0], "cor_ponta": c[1], "cor_veia": c[2], "cor_dentro": c[3], "rede": c[4], "pintas": c[5], "fase": i * 2.1}), _mt("miolo%d" % i, "mata_miolo", {"cor_veia": c[2]}), _mt("corpo%d" % i, "mata_miudo", {"casca_r": _t2("casca_rel.jpg"), "some": 9999.0, "murcha": 1.0})], Color(1.0, 0.66, 0.30).lerp(c[2], 0.35), 0.0)
	_tuneis(PackedFloat32Array()); qualidade(q); _uniformes()
func _mat_de(n: String, tipo: String, alc: float) -> ShaderMaterial:
	match tipo:
		"vitoria", "folhinhas": return _mt(tipo, "brejo_vitoria", {"vitoria_c": _tx("brejo_vitoria_cor.jpg"), "vitoria_r": _tx("brejo_vitoria_rel.jpg"), "some": alc})
		"ninfeia": return _mt(n, "brejo_ninfeia", {"petala_t": _t2("petala.jpg"), "some": alc})
		"lamina", "boiando": return _mt(n, "brejo_planta", {"some": alc, "boia": 1.0 if tipo == "boiando" else 0.0})
		"veu": return _mt(n, "mata_folhagem", {"atlas_c": _tx("brejo_barba_cor.webp"), "atlas_r": _tx("brejo_barba_rel.jpg"), "some": alc, "mole": 1.1, "tomba": 1.0, "solta_n": 0.6, "tinta": Color(0.80, 0.90, 0.78), "translucida": 1.1})
	return _mat_planta(n, tipo, alc)
## a água é uma folha só; tudo acontece no shader (reflexo marchado na tela, céu, anéis, lentilha e lodo raso)
func _agua() -> void:
	var p := PlaneMesh.new(); p.size = Vector2(470, 470); p.subdivide_width = 24; p.subdivide_depth = 24; agua = _peca(p, mats.agua); agua.name = "Agua"; agua.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; agua.sorting_offset = -1000.0; (mats.agua as ShaderMaterial).render_priority = -20; agua.add_to_group("espelha_ceu")
func _luzinhas(d: PackedFloat32Array) -> void:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var mm := MultiMesh.new(); mm.transform_format = MultiMesh.TRANSFORM_3D; mm.use_custom_data = true; mm.mesh = q; mm.instance_count = d.size() / 4; var u := PackedVector4Array()
	for i in d.size() / 4: mm.set_instance_transform(i, Transform3D(Basis(), Vector3(d[i * 4], d[i * 4 + 1], d[i * 4 + 2]))); mm.set_instance_custom_data(i, Color(fmod(i * 0.618, 1.0), d[i * 4 + 3], 0, 0)); u.append(Vector4(d[i * 4], d[i * 4 + 1], d[i * 4 + 2], d[i * 4 + 3]))
	u.resize(14); mats.agua.set_shader_parameter("fatuos", u); mm.custom_aabb = AABB(Vector3(-230, -10, -230), Vector3(460, 60, 460)); _fatuos = MultiMeshInstance3D.new(); _fatuos.multimesh = mm; _fatuos.material_override = _mt("fatuo", "brejo_fatuo"); _fatuos.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(_fatuos)
	for i in mini(7, d.size() / 4): var l := OmniLight3D.new(); l.position = Vector3(d[i * 4], d[i * 4 + 1] + 0.6, d[i * 4 + 2]); l.light_color = Color(0.45, 1.0, 0.42); l.light_energy = 1.5; l.omni_range = 19.0; l.omni_attenuation = 1.2; l.light_specular = 0.0; l.light_volumetric_fog_energy = 2.4; l.distance_fade_enabled = true; l.distance_fade_begin = 130.0; l.distance_fade_length = 40.0; add_child(l); luzes.append(l)
## anéis que nascem em `pos` (só x e z contam)
func onda(pos: Vector3, forca: float) -> void:
	var p := Vector2(pos.x, pos.z); var pior := 0; var menor := 1e9
	for i in N_ONDAS:
		var o: Array = _ondas[i]; if o[1] < 0.10 and (o[0] as Vector2).distance_to(p) < 0.8 and forca <= o[2]: return
		var vale: float = float(o[2]) * exp(-float(o[1]) * 0.9) if o[1] < 9.0 else -1.0
		if vale < menor: menor = vale; pior = i
	_ondas[pior] = [p, 0.0, forca]
func mostrar(j: Dictionary, dt: float) -> void:
	super(j, dt); var u := PackedVector4Array(); for o: Array in _ondas: o[1] += dt; u.append(Vector4(o[0].x, o[0].y, o[1], o[2] if o[1] < 9.0 else 0.0))
	var hv := Vector3.ZERO; if j.has("h"): var h: Dictionary = j.h; hv = h.get("vel", Vector3.ZERO)
	for k: String in ["agua", "vitoria", "folhinhas", "ninfeia", "boia", "aguape0", "aguape1"]: (mats[k] as ShaderMaterial).set_shader_parameter("ondas", u)
	(mats.agua as ShaderMaterial).set_shader_parameter("heroi_vel", hv)
func qualidade(n: int) -> void: super(n); (mats.agua as ShaderMaterial).set_shader_parameter("passos", [10, 28, 44][_q])
