class_name TerraCopa
extends TerraBrejoCopa
## A Copa: ilhas de folhagem e galhos da Árvore-Mãe furando o mar de nuvens; flores-da-lua; e, no meio da coroa, a Flor-Mãe.
## `flor_mae(abertura)`: 0 botão fechado .. 1 aberta. Ao passar de 0,35 uma onda de ouro corre por todas as ilhas e nuvens.
const CORES_L := [[Color("efe2c4"), Color("cfd6ee"), Color("ffe0a0"), Color("ffc25a"), 0.0, 0.0], [Color("ecdfca"), Color("c4cff0"), Color("ffd890"), Color("ffb850"), 0.0, 0.0], [Color("f0e0c0"), Color("dccfe4"), Color("ffdc98"), Color("ffbe58"), 0.0, 0.0]]
const VEL_MAE := 46.0
var nuvens: MeshInstance3D; var _mae := 0.0; var _mae_r := 0.0; var _mae_luz: OmniLight3D; var _mae_mats: Array = []; var _pos_mae := Vector3.ZERO
func montar(q: int) -> void:
	terra = "copa"; _q = q; var r := _carrega(["formas", "plantas", "semeadura", "relevo"]); var se: Resource = r.semeadura; var pl: Dictionary = (load(PASTA + "plantas.res").get_meta("malhas") as Dictionary).duplicate(); pl.merge(r.plantas.get_meta("malhas"), true)
	plantas = {"roseta0": [330, "folhona", 2, 1], "roseta1": [330, "folhona", 2, 1], "roseta2": [330, "folhona", 2, 1], "ramada0": [400, "folhona2", 2, 1], "ramada1": [400, "folhona2", 2, 1], "tufo0": [42, "tufo", 0], "tufo1": [42, "tufo", 0], "capsulas": [44, "miudo", 0], "samambaia0": [140, "folha", 2], "samambaia1": [120, "folha", 1], "trevos": [65, "folha", 0], "lunar": [110, "lunar", 0, 1], "seca": [80, "seca", 0], "graveto0": [70, "miudo", 0], "bromelia0": [150, "miudo", 1], "bromelia1": [150, "miudo", 1], "orquidea0": [95, "miudo", 0], "orquidea1": [95, "miudo", 0], "veu0": [170, "veu", 1], "veu1": [170, "veu", 1], "ninho": [120, "miudo", 2, 1]}
	_mt("casca", "mata_casca", _base_casca()); _mt("chao", "copa_chao", _base_casca().merged({"splat_t": _tx("copa_splat.png")})); _mt("nuvens", "copa_nuvens", {"nuvem_t": _tx("copa_nuvem.png"), "sombra_t": _tx("copa_sombra.png")}); _chao_acima(-6.0)
	var formas: Dictionary = r.formas.get_meta("malhas")
	for n: String in formas: var tp := n.get_slice("_", 0); var g := _peca(formas[n], mats.casca); g.name = n; grandes.append([g, tp]); if tp == "cipo": g.visibility_range_end = 150.0
	_semeia_tudo(pl, se); _nuvens()
	for i in 3:
		var c: Array = CORES_L[i]; var f := Mapa.FLORES[i]; _flor_no(i, pl["flor%d" % i], [_mt("petala%d" % i, "mata_petala", {"petala_t": _t2("petala.jpg"), "cor_base": c[0], "cor_ponta": c[1], "cor_veia": c[2], "cor_dentro": c[3], "rede": c[4], "pintas": c[5], "fase": i * 2.1}), _mt("miolo%d" % i, "mata_miolo", {"cor_veia": c[2]}), _mt("corpo%d" % i, "mata_miudo", {"casca_r": _t2("casca_rel.jpg"), "some": 9999.0, "murcha": 1.0}), _folhona("pe%d" % i, 9999.0, 0.35)], Color(1.0, 0.76, 0.46), Mapa.altura(f.x, f.y), 2)
	_flor_mae_no(pl.mae); qualidade(q); _uniformes(); _mae_uniformes()
func _folhona(n: String, alc: float, mole := 1.0) -> ShaderMaterial: return _mt(n, "copa_folha", {"folhas_c": _tx("copa_folhas_cor.webp"), "folhas_r": _tx("copa_folhas_rel.jpg"), "some": alc, "mole": mole})
func _mat_de(n: String, tipo: String, alc: float) -> ShaderMaterial:
	match tipo:
		"folhona", "folhona2": return _folhona(tipo, alc)
		"lunar": return _mt("lunar", "copa_lunar", {"some": alc})
		"veu": return _mt(n, "mata_folhagem", {"atlas_c": _tx("brejo_barba_cor.webp"), "atlas_r": _tx("brejo_barba_rel.jpg"), "some": alc, "mole": 1.5, "tomba": 1.0, "solta_n": 0.6, "tinta": Color(0.86, 0.92, 0.95), "translucida": 1.1})
		"tufo": return _mt(n, "mata_folhagem", {"atlas_c": _t2("plantas_cor.webp"), "atlas_r": _t2("plantas_rel.jpg"), "some": alc, "lumes": 1.0, "solta_n": 0.7, "mole": 0.6, "tinta": Color(0.66, 0.98, 0.86)})
	return _mat_planta(n, tipo, alc)
## o mar de nuvens é um retângulo de tela inteira que marcha pela camada; desenha antes de tudo que é transparente
func _nuvens() -> void:
	var p := QuadMesh.new(); p.size = Vector2(2, 2); nuvens = _peca(p, mats.nuvens); nuvens.name = "Nuvens"; nuvens.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; nuvens.custom_aabb = AABB(Vector3.ONE * -3000.0, Vector3.ONE * 6000.0); (mats.nuvens as ShaderMaterial).render_priority = -20; nuvens.add_to_group("espelha_ceu")
func _flor_mae_no(malha: Mesh) -> void:
	var a := Mapa.ARENA; var n := Node3D.new(); n.name = "FlorMae"; n.position = Vector3(a.x, Mapa.altura(a.x, a.y) - 0.3, a.y); add_child(n); _pos_mae = n.position + Vector3.UP * 8.0; var g := MeshInstance3D.new(); g.mesh = malha; g.custom_aabb = AABB(Vector3(-19, -4, -19), Vector3(38, 26, 38)); g.lod_bias = 2.0; g.layers = 2; n.add_child(g)  # camada 2: a luz da própria flor não estoura as pétalas
	_mae_mats = [_mt("mae_petala", "copa_mae", {"petala_t": _t2("petala.jpg"), "cor_base": Color("f2a944"), "cor_ponta": Color("f6cf98"), "cor_veia": Color("ffdc90"), "cor_dentro": Color("ffa638")}), _mt("mae_miolo", "mata_miolo", {"cor_veia": Color("ffe0a0"), "centro": Vector3(0, 4.2, 0)}), _mt("mae_corpo", "mata_miudo", {"casca_r": _t2("casca_rel.jpg"), "some": 9999.0, "murcha": 0.0}), _folhona("mae_folhas", 9999.0, 0.2)]
	for k in 4: g.set_surface_override_material(k, _mae_mats[k])
	_mae_luz = OmniLight3D.new(); _mae_luz.position = Vector3(0, 9.5, 0); _mae_luz.light_color = Color(1.0, 0.70, 0.34); _mae_luz.omni_range = 190.0; _mae_luz.omni_attenuation = 1.0; _mae_luz.light_size = 1.6; _mae_luz.light_energy = 0.0; _mae_luz.light_volumetric_fog_energy = 1.4; _mae_luz.shadow_bias = 0.08; _mae_luz.shadow_normal_bias = 2.5; _mae_luz.light_cull_mask = 0xFFFFD; _mae_luz.visible = false; n.add_child(_mae_luz)
func flor_mae(abertura: float) -> void:
	abertura = clampf(abertura, 0.0, 1.0); if absf(abertura - _mae) < 0.0005: return
	_mae = abertura; if not _rodou: _mae_r = 460.0 if abertura > 0.35 else 0.0
	for m: ShaderMaterial in _mae_mats: m.set_shader_parameter("abertura", abertura); m.set_shader_parameter("vida", 1.0)
	_mae_luz.visible = abertura > 0.01; _mae_uniformes()
func _mae_uniformes() -> void:
	var v := smoothstep(0.25, 0.95, _mae)
	for m in todos: m.set_shader_parameter("mae", v); m.set_shader_parameter("mae_r", _mae_r); m.set_shader_parameter("mae_pos", _pos_mae)
func mostrar(j: Dictionary, dt: float) -> void:
	super(j, dt); var r0 := _mae_r; _mae_r = minf(460.0, _mae_r + dt * VEL_MAE) if _mae > 0.35 else maxf(0.0, _mae_r - dt * 160.0); if r0 != _mae_r: _mae_uniformes()
	if _mae > 0.01: _mae_luz.light_energy = 12.0 * smoothstep(0.05, 1.0, _mae) * (1.0 + 0.04 * sin(_t * 1.3))
	if j.has("h"): var h: Dictionary = j.h; (mats.nuvens as ShaderMaterial).set_shader_parameter("heroi_e", float(h.get("brilho", 0.0)))
func ja(acordada: bool) -> void: super(acordada)
func qualidade(n: int) -> void:
	super(n); (mats.nuvens as ShaderMaterial).set_shader_parameter("passos", [24, 40, 60][_q]); if _mae_luz: _mae_luz.shadow_enabled = _q == 2
