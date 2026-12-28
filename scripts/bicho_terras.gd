class_name BichoTerras
extends BichoModelo
## Inimigos das quatro terras: libélula, barata-d'água, gafanhoto, abelha, aranhinha (ou novelo, no modo manso) e aleluia. Quem cria é BichoModelo.criar(tipo).
## Um nó de malha por bicho (corpo, pelo e asas são superfícies dele); a pose sai do shader (shaders/bicho_rig.gdshaderinc). Pos = centro do corpo; PES diz a que altura dele ficam os pés.
const PES := {"libelula": 1.3, "barata": 0.28, "gafanhoto": 0.93, "abelha": 0.85, "aranhinha": 0.52, "novelo": 0.55, "aleluia": 0.2}
const COROAS := {"libelula": [Vector3(0, 0.40, -0.98), 0.30, -0.2], "barata": [Vector3(0, 0.28, -1.25), 0.42, -0.15], "gafanhoto": [Vector3(0, 0.50, -0.98), 0.26, -0.35], "abelha": [Vector3(0, 0.19, -0.62), 0.24, -0.3], "aranhinha": [Vector3(0, 0.46, -0.42), 0.32, -0.1], "novelo": [Vector3(0, 0.46, 0), 0.32, 0.0], "aleluia": [Vector3(0, 0.08, -0.22), 0.09, 0.0]}
const AVISO := {"libelula": [Vector3(0, 0.06, -1.42), 1.25], "barata": [Vector3(0, -0.02, -2.75), 1.7], "gafanhoto": [Vector3(0, -0.05, -1.35), 1.3], "abelha": [Vector3(0, -0.72, -0.42), 0.9], "aranhinha": [Vector3(0, -0.36, -1.05), 1.1], "novelo": [Vector3(0, 0, -0.55), 1.1]}
const PELUDOS := ["barata", "abelha", "aranhinha"]
static var _ligada := false # opção "Menos aflição", lida quando o bicho entra em cena
var _n: MeshInstance3D; var _tipo := ""; var _id := -1; var _fio: MeshInstance3D; var _ancora := Vector3.ZERO; var _fio_a := 0.0; var _passo := 0.0; var _acao := ""; var _lados := 1.0; var _calado := false
# alvo e valor suave de cada vetor da pose: pernas 1..4, tronco, abre, asa, asa2
var _al: Array[Vector4] = []; var _su: Array[Vector4] = []
const NOMES: Array[StringName] = [&"perna1", &"perna2", &"perna3", &"perna4", &"tronco", &"abre", &"asa", &"asa2"]
static func _mt(chave: String, sombra: String, par := {}, comum := true) -> ShaderMaterial:
	var O := HeroiOficina; chave = "terra_" + chave
	if not O._k.has(chave):
		var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sombra)
		if comum: for p: Array in [["pelicula", "pelicula"], ["reflexo", "reflexo"], ["poros", "poros_n"], ["racha_tex", "racha"], ["ruido", "ruido"]]: m.set_shader_parameter(p[0], O.tex(p[1]))
		for k: String in par: m.set_shader_parameter(k, par[k])
		O._k[chave] = m
	return O._k[chave]
static func malhas() -> Dictionary:
	var O := HeroiOficina
	if not O._k.has("terra_malhas"):
		var ms: Dictionary = load("res://assets/malhas/bichos_terras.res").get_meta("malhas"); O._k["terra_malhas"] = ms
		for t: String in ms: var a: ArrayMesh = ms[t]; for i in a.get_surface_count(): a.surface_set_material(i, _material(t, a.surface_get_name(i)))
	return O._k["terra_malhas"]
static func _material(t: String, s: String) -> ShaderMaterial:
	var c := {}; var a := {}; var O := HeroiOficina; var asa_comum := O.tex("asa")
	match t:
		"libelula": c = {"filme_t": 0.50, "relevo_f": 0.55, "verniz": 0.8, "manchas": 0.25, "facetas": 17.0, "olho_luz": 0.42, "contorno": Color(0.12, 0.46, 0.46), "cor_calor": Color(0.30, 0.95, 1.0), "proprio": 0.07}; a = {"nervura": load("res://assets/texturas/bicho_asa_libelula.png"), "tom": Color(0.72, 0.90, 0.92), "veia": Color(0.05, 0.05, 0.05), "brilho_cor": Color(0.35, 0.92, 1.0), "mancha": Color(0.10, 0.05, 0.03, 1.0), "freq": 27.0, "espalha": 0.55, "defasa": 1.7, "n_copias": 3.0, "recolhe": 0.95}
		"barata": c = {"filme_t": 0.80, "relevo_f": 1.1, "escala_poros": 0.9, "manchas": 0.45, "carne": 0.05, "verniz": 0.6, "molhado": 1.0, "facetas": 11.0, "olho_luz": 0.25, "contorno": Color(0.34, 0.24, 0.13), "cor_calor": Color(1.0, 0.30, 0.03), "proprio": 0.05}; a = {"nervura": asa_comum, "tom": Color(0.60, 0.44, 0.26), "veia": Color(0.14, 0.07, 0.03), "brilho_cor": Color(0.9, 0.62, 0.30), "freq": 33.0, "espalha": 1.5, "n_copias": 4.0, "recolhe": 1.35, "espessura": 1.9}
		"gafanhoto": c = {"filme_t": 0.55, "relevo_f": 1.0, "escala_poros": 1.5, "manchas": 0.42, "carne": 0.22, "verniz": 0.25, "facetas": 13.0, "olho_luz": 0.35, "contorno": Color(0.24, 0.38, 0.13), "cor_calor": Color(1.0, 0.16, 0.03), "proprio": 0.06}; a = {"nervura": load("res://assets/texturas/bicho_asa_leque.png"), "tom": Color(0.80, 0.86, 0.74), "veia": Color(0.10, 0.05, 0.03), "brilho_cor": Color(1.0, 0.42, 0.20), "pintada": 1.0, "leque": 1.0, "faixa1": Color(1.0, 0.27, 0.10), "faixa2": Color(0.82, 0.045, 0.035), "faixa3": Color(0.045, 0.03, 0.05), "freq": 15.0, "espalha": 0.55, "n_copias": 3.0, "recolhe": 1.0, "vidro": 0.6, "proprio": 0.06}
		"abelha": c = {"filme_t": 0.62, "relevo_f": 0.4, "escala_poros": 2.6, "verniz": 0.6, "facetas": 15.0, "olho_luz": 0.35, "contorno": Color(0.44, 0.28, 0.11), "cor_calor": Color(1.0, 0.22, 0.02), "proprio": 0.05}; a = {"nervura": asa_comum, "tom": Color(0.80, 0.70, 0.52), "veia": Color(0.20, 0.10, 0.04), "brilho_cor": Color(1.0, 0.78, 0.36), "freq": 61.0, "espalha": 2.6, "defasa": 0.3, "n_copias": 6.0, "recolhe": 1.1, "espessura": 1.15}
		"aranhinha": c = {"filme_t": 0.42, "relevo_f": 0.4, "verniz": 0.3, "olho_luz": 1.0, "contorno": Color(0.36, 0.25, 0.42), "cor_calor": Color(1.0, 0.20, 0.05), "proprio": 0.05}
		"novelo": c = {"manchas": 0.0, "relevo_f": 0.0, "verniz": 0.0, "contorno": Color(1.0, 0.62, 0.30), "cor_calor": Color(1.0, 0.30, 0.10), "proprio": 0.35}
		"casulo": c = {"manchas": 0.0, "relevo_f": 0.0, "verniz": 0.0, "contorno": Color(1.0, 0.84, 0.62), "cor_calor": Color(1.0, 0.52, 0.14), "proprio": 0.10}
		"estrela": c = {"manchas": 0.0, "relevo_f": 0.0, "verniz": 1.0, "filme_t": 0.25, "contorno": Color(0.62, 0.74, 1.0), "cor_calor": Color(0.62, 0.76, 1.0), "proprio": 0.35}
		"polen": c = {"manchas": 0.0, "relevo_f": 0.0, "verniz": 0.2, "contorno": Color(1.0, 0.72, 0.26), "cor_calor": Color(1.0, 0.62, 0.14), "proprio": 0.30, "carne": 0.3}
		"aleluia": c = {"manchas": 0.0, "filme_t": 0.75, "relevo_f": 0.0, "verniz": 0.6, "contorno": Color(1.0, 0.74, 0.36), "proprio": 0.9}; a = {"nervura": asa_comum, "tom": Color(1.0, 0.70, 0.24), "veia": Color(0.70, 0.34, 0.08), "brilho_cor": Color(1.0, 0.66, 0.20), "freq": 43.0, "espalha": 1.5, "defasa": 0.5, "n_copias": 1.6, "recolhe": 1.2, "espessura": 1.8, "proprio": 1.5}
	if s == "asa": return _mt(t + "_asa", "bicho_asa", a)
	if s == "pelo": return _mt(t + "_pelo", "bicho_pelo", {"racha_tex": O.tex("racha"), "contorno": c.contorno, "proprio": float(c.proprio) + 0.02, "comprimento": 0.11 if t == "abelha" else 0.08}, false)
	return _mt(t, "bicho_corpo", c)
static func manso() -> bool:
	var l := Engine.get_main_loop() as SceneTree; if l == null: return false
	var d := l.root.get_node_or_null(^"Dados"); return d != null and bool(d.opcoes.get("aracno", false))
static func novo(tipo: String) -> BichoTerras:
	var b := BichoTerras.new(); b._t = tipo; b._raiz = Node3D.new(); b.add_child(b._raiz); b._n = MeshInstance3D.new(); b._raiz.add_child(b._n); b._corpo = b._n
	if tipo == "aranhinha": # o fio do salto fica pronto e escondido
		var q := PlaneMesh.new(); q.size = Vector2.ONE; q.subdivide_depth = 14; b._fio = MeshInstance3D.new(); b._fio.mesh = q; b._fio.material_override = _mt("fio", "bicho_fio", {}, false); b._fio.top_level = true; b._fio.custom_aabb = AABB(Vector3.ONE * -60, Vector3.ONE * 120); b._fio.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; b._fio.visible = false; b.add_child(b._fio)
	b._veste(manso()); b._lados = 1.0 if randf() < 0.5 else -1.0; b._al.resize(8); b._su.resize(8)
	return b
func _veste(calmo: bool) -> void:
	_tipo = "novelo" if _t == "aranhinha" and calmo else _t; var m: ArrayMesh = malhas()[_tipo]; if _n.mesh == m: return
	_n.mesh = m; var c := m.get_aabb(); _n.custom_aabb = c.grow({"libelula": 2.4, "aleluia": 0.7}.get(_t, 1.2)); _n.set_instance_shader_parameter(&"vivo", Vector4(0, _fase, 0, 0)); if _coroa: _coroa.queue_free(); _coroa = null
func mostrar(e: Dictionary, dt: float) -> void:
	var acao: String = e.get("acao", "voa"); var k: float = e.get("k", 0.0)
	if _t == "aleluia": _nuvem(e, acao, k, dt); return
	var id: int = e.get("id", 0)
	if id != _id: _id = id; if _t == "aranhinha": _veste(manso())
	var S := HeroiOficina; var t: float = float(e.get("t", 0.0)) + _fase; var elite: bool = e.get("elite", false); var esc: float = e.get("escala", 1.0); var troca := acao != _acao; _acao = acao
	if elite != (_coroa != null and _coroa.visible) and k < 0.5: _coroar(elite)
	_dano = maxf(0, _dano - dt * 7.0); _tv += (-_tranco * 300.0 - _tv * 16.0) * dt; _tranco += _tv * dt
	var vel: Vector3 = e.get("vel", Vector3.ZERO); var vl := global_basis.orthonormalized().inverse() * vel; var ac := (vl - _ant) / maxf(dt, 0.001); if troca: ac = Vector3.ZERO
	_ant = vl; _rola = S.soma(_rola, clampf(-vl.x * 0.05 - ac.x * 0.002, -0.9, 0.9), dt, 6.0); var rap := clampf(vel.length() / 14.0, 0.0, 1.5)
	# pose: valores padrão, depois cada bicho muda os seus
	var calor := 0.0; var vib := 0.0; var rx := 0.0; var rz := 0.0; var ry := 0.0; var pos := Vector3(0, sin(t * 2.3) * 0.05, 0); var est := Vector3.ONE; var mor := 0.0; var ligeiro := 12.0; var rola := 1.0; var anda := 0.0
	for i in 8: _al[i] = Vector4.ZERO
	var s := smoothstep(0.0, 0.7, k)
	match _tipo:
		"libelula":
			_al[4] = Vector4(-0.10 + 0.10 * sin(t * 1.7) - clampf(vl.y * 0.02, -0.3, 0.3), clampf(vl.x * 0.045, -0.7, 0.7), 0.05 * sin(t * 2.9), 0.18 * sin(t * 1.3)); _al[6] = Vector4(0.42, 0.10, 0, 1); _al[7] = Vector4(0.08 * rap, 0.05 * rap, 0.20, 0); rx = 0.04 - clampf(-vl.z * 0.006, -0.1, 0.15); pos += Vector3(sin(t * 3.1), cos(t * 4.3), 0) * 0.04
			match acao:
				"prepara": calor = s; vib = s * s * 1.2; pos.z += 1.15 * s; pos.y += 0.20 * s; rx = -0.30 * s; _al[4] = Vector4(-1.15 * s, 0.10 * sin(t * 23.0) * s, 0.35 * s, 0); _al[6] = Vector4(0.62, 0.40 * s, 0, 1); _al[7] = Vector4(-0.25 * s, -0.10 * s, 0.35, 0); for i in 3: _al[i] = Vector4(-0.25, 0.15, 0.25, 0) * s
				"ataca": calor = 1.0 - 0.45 * k; rx = 0.0; est = Vector3(0.84, 0.84, 1.24); _al[4] = Vector4(0.02, 0, -0.05, 0); _al[6] = Vector4(0.16, 0.05, 0, 1); _al[7] = Vector4(0.78, 0.62, 0.05, 1); _al[0] = Vector4(-0.85, -0.55, 0.55, 0); _al[1] = Vector4(-0.70, -0.45, 0.75, 0); _al[2] = Vector4(-0.20, 0.10, 0.35, 0); ligeiro = 26.0; rz = sin(k * 9.0) * 0.12
				"atordoado", "morre": _al[4] = Vector4(0.75 + 0.35 * sin(t * 9.0), 0.4 * sin(t * 7.0), 0.4, 0.3); _al[6] = Vector4(0.14, 0.55, 0, 1); _al[7] = Vector4(0.30, 0.12, 0.3, 0)
		"barata":
			var no_ar := acao not in ["chao", "atordoado"]; _al[5] = Vector4(1.0 if no_ar else 0.0, 0, 0, 0); _al[6] = Vector4(0.72, 0.30, 0, 1.0 if no_ar else 0.0); _al[7] = Vector4(0.0 if no_ar else 1.0, 0, 0.3, 0)
			_al[0] = Vector4(0.10 + 0.05 * sin(t * 1.9), -0.18 + 0.12 * sin(t * 2.3), 0, 0); _al[1] = Vector4(0.45, 0.35, -0.55, 0); _al[2] = Vector4(0.40, 0.30, -0.45, 0); rx = 0.42 - 0.20 * clampf(rap, 0, 1); rola = 0.8
			match acao:
				"chao": # pousada na flor d'água: rema de leve, o corpo balança com ela
					var re := sin(t * 2.6); pos.y = sin(t * 1.9) * 0.035; rx = 0.03 * sin(t * 1.6); rz = 0.03 * sin(t * 1.3); var f := 0.25 + 0.9 * clampf(rap * 2.0, 0, 1); _al[1] = Vector4(0, 0.10 * re * f, 0.55 * re * f, 0); _al[2] = Vector4(0, -0.10 * re * f, -0.55 * re * f, 0); _al[0] = Vector4(0, 0.10 * sin(t * 1.4), 0.06 * sin(t * 0.9), 0)
				"prepara": calor = s; vib = s * 0.7; _al[0] = Vector4(-0.30 * s, -0.95 * s, 0.10 * s, 0); pos.z += 0.55 * s; rx = lerpf(rx, 0.30, s); _al[4] = Vector4(0, 0, 0, 0)
				"ataca": var g := smoothstep(0.05, 0.22, k); calor = 1.0 - k; _al[0] = Vector4(lerpf(-0.30, 0.12, g), lerpf(-0.95, 0.42, g), 0.12, 0); rx = 0.05; pos.z -= 0.85 * sin(minf(k * 2.4, 1.0) * PI); est = Vector3(0.95, 0.95, 1.08); ligeiro = 28.0
				"pula": var g := smoothstep(0.0, 0.35, k); _al[5].x = g; _al[6].w = g; _al[7].x = 1.0 - g; rx = 0.75 * sin(minf(k * 1.6, 1.0) * PI) ; _al[1] = Vector4(0.2, -0.4, -0.9, 0); _al[2] = Vector4(0.2, -0.5, -0.9, 0); ligeiro = 18.0
				"atordoado", "morre": _al[0] = Vector4(-0.4, 0.5 + 0.3 * sin(t * 11.0), 0, 0); _al[1] = Vector4(-0.7, 0.9 + 0.3 * sin(t * 13.0), 0, 0); _al[2] = Vector4(-0.7, 0.8 + 0.3 * cos(t * 12.0), 0, 0); _al[5].x = 0.35 + 0.15 * sin(t * 15.0); rz = PI * 0.9 * smoothstep(0.0, 0.15, k)
		"gafanhoto":
			var baixo := acao in ["chao", "prepara"]; _al[5] = Vector4(0.0 if baixo else 1.0, 0, 0, 0); _al[6] = Vector4(0.80, 0.12, 0, 0.0 if baixo else 1.0); _al[7] = Vector4(1.0 if baixo else 0.0, 0, 0.18, 0); _al[4] = Vector4(-0.05 + 0.05 * sin(t * 2.6), 0, 0.05 * sin(t * 1.1), 0.10 * sin(t * 0.8))
			if baixo:
				pos.y = 0.0; rx = 0.03
				if acao == "prepara": calor = s; vib = s * 0.6; pos.y -= 0.24 * s; pos.z += 0.28 * s; rx = 0.20 * s; _al[2] = Vector4(-0.16 * s, 0.30 * s, 0, 0); _al[0] = Vector4(-0.10, 0.45, 0.1, 0) * s; _al[1] = Vector4(-0.15, 0.40, 0.1, 0) * s; _al[4] = Vector4(0.10 * s, 0, 0.18 * s, 0)
				else: _al[2].x = 0.02 * sin(t * 1.7)
			else:
				rx = 0.16 - clampf(-vl.z * 0.010, -0.1, 0.25); _al[2] = Vector4(0.95 + 0.06 * sin(t * 3.0), -1.55, 0, 0); _al[0] = Vector4(-0.35, 0.95, 0.35, 0); _al[1] = Vector4(-0.30, 0.90, -0.25, 0); pos.y = -0.16 * sin(TIME_ASA * t) 
				match acao:
					"pula": var g := smoothstep(0.0, 0.10, k); var v := smoothstep(0.16, 0.34, k); calor = 0.6 * (1.0 - k); rx = lerpf(0.75, 0.12, smoothstep(0.1, 0.8, k)); _al[2] = Vector4(0.80 * g, -2.35 * g + 0.8 * v, 0, 0); _al[5].x = v; _al[6].w = v; _al[7].x = 1.0 - v; est = Vector3(0.93, 0.93, 1.10).lerp(Vector3.ONE, v); ligeiro = 34.0
					"ataca": calor = 1.0 - 0.5 * k; rx = 0.02; est = Vector3(0.92, 0.92, 1.12); _al[6] = Vector4(0.45, 0.30, 0, 1); _al[7] = Vector4(0.42, 0, 0.1, 0); _al[2] = Vector4(1.0, -1.9, 0, 0); _al[0] = Vector4(-0.9, -0.2, 0.8, 0); ligeiro = 24.0
					"atordoado", "morre": _al[2] = Vector4(-0.3 + 0.3 * sin(t * 9.0), 0.3 + 0.4 * sin(t * 12.0), 0, 0); _al[0].y = 1.2; _al[1].y = 1.2; _al[6] = Vector4(0.2, 0.5, 0, 1); _al[7] = Vector4(0.35, 0, 0.2, 0); _al[5].x = 0.55
		"abelha":
			pos += Vector3(sin(t * 5.3) * 0.05, cos(t * 7.1) * 0.05, 0); rx = 0.12 - clampf(-vl.z * 0.012, -0.2, 0.3); _al[4] = Vector4(0.30 + 0.06 * sin(t * 3.0), clampf(vl.x * 0.03, -0.4, 0.4), 0.10 * sin(t * 1.9), 0.15 * sin(t * 1.3)); _al[6] = Vector4(0.80, 0.32, 0.75, 1); _al[7] = Vector4(0, 0, 0.35, 0); _al[5].w = 0.1 + 0.1 * sin(t * 2.0)
			for i in 3: _al[i] = Vector4(0.12 * sin(t * 3.0 + i), 0.25 + 0.15 * sin(t * 2.3 + i * 1.7), -0.25, 0)
			match acao:
				"prepara": calor = s; vib = s * s; rx = 0.95 * s; pos.z += 0.45 * s; _al[4] = Vector4(lerpf(0.3, 2.0, s), 0, -0.5 * s, 0); _al[5].w = s; _al[6].z = 1.0; est = Vector3.ONE * (1.0 + 0.08 * s)
				"ataca": var g := smoothstep(0.0, 0.16, k); calor = 1.0 - 0.5 * k; rx = lerpf(0.95, 1.25, g); _al[4] = Vector4(lerpf(2.0, 0.9, g), 0, -0.6, 0); _al[6] = Vector4(0.45, 0.2, 1, 1); _al[7] = Vector4(0.45, 0.45, 0.2, 0); est = Vector3(0.92, 0.92, 1.15); ligeiro = 26.0; pos.z -= 0.2 * g
				"atordoado", "morre": _al[4] = Vector4(1.2 + 0.4 * sin(t * 13.0), 0, 0.5, 0); _al[6] = Vector4(0.25, 0.7, 0.1, 1); for i in 3: _al[i] = Vector4(-0.3, 1.1 + 0.3 * sin(t * 12.0 + i), 0, 0)
		"aranhinha", "novelo":
			anda = clampf(vel.length() / 5.0, 0.0, 1.0) if acao in ["chao", "voa"] else 0.0; pos.y = 0.015 * sin(t * 2.6) + 0.03 * anda * sin(_passo * 2.0); var pp := sin(t * 5.0); _al[5] = Vector4(0, 0, 0.45 * maxf(0, pp) * (1.0 - anda), 0.0); _al[4] = Vector4(0.10 + 0.06 * sin(t * 2.1), 0.06 * sin(t * 1.3), 0, 0); ry = 0.10 * sin(t * 0.9) * (1.0 - anda); for i in 4: _al[i].w = 0.75 * anda
			match acao:
				"prepara": calor = s; vib = 0.4 * s; pos.y -= 0.14 * s; pos.z += 0.30 * s; rx = 0.22 * s; ry = 0.12 * sin(t * 11.0) * s; _al[0] = Vector4(-1.05 * s, -0.55 * s + 0.12 * sin(t * 17.0), 0.35 * s, 0); _al[1] = Vector4(-0.10 * s, 0.25 * s, 0.12 * s, 0); _al[2] = Vector4(-0.12 * s, 0.30 * s, 0, 0); _al[3] = Vector4(-0.20 * s, 0.42 * s, 0, 0); _al[4] = Vector4(-0.40 * s, 0.12 * sin(t * 13.0) * s, 0, 0); _al[5] = Vector4(0, 0, 1.0 * s, 0.7 * s); est = Vector3(1.06, 0.90, 0.95).lerp(Vector3.ONE, 1.0 - s)
				"pula", "ataca": var g := smoothstep(0.0, 0.12, k); var abr := 1.0 if acao == "ataca" else 0.55; calor = (1.0 - 0.5 * k) if acao == "ataca" else 0.25; rx = lerpf(0.40, -0.10, smoothstep(0.1, 0.9, k)); _al[0] = Vector4(-0.75, -0.70, 0.55, 0) * g; _al[1] = Vector4(-0.65, -0.60, 0.60, 0) * g; _al[2] = Vector4(0.10, -0.65, -0.65, 0) * g; _al[3] = Vector4(0.15, -0.85, -0.30, 0) * g; _al[4] = Vector4(0.18, 0, 0, 0); _al[5] = Vector4(0, 0, abr, 0.5); est = Vector3(0.94, 0.94, 1.10); ligeiro = 26.0
				"atordoado", "morre": for i in 4: _al[i] = Vector4(-0.45, 1.15 + 0.18 * sin(t * 9.0 + i * 1.4), 0, 0)
	if acao == "atordoado":
		vib = maxf(vib, 0.35); if _tipo != "barata": rz = sin(t * 9.0) * 0.30; rx = 0.35 * sin(t * 6.0)
	elif acao == "morre": mor = clampf(k, 0, 1); rz += k * k * 4.0 * _lados; rx = -0.9 * k; pos.y -= k * k * 0.7; _al[6].x *= 1.0 - k; est = Vector3.ONE * (1.0 + 0.10 * sin(minf(k * 4.0, 1.0) * PI)); calor = 0.0
	# amortece tudo junto
	var j := 1.0 - exp(-dt * ligeiro) if _pinta else 1.0; _calor = lerpf(_calor, calor, 1.0 - exp(-dt * 14.0)) if _pinta else calor; for i in 8: _su[i] = _su[i].lerp(_al[i], j)
	_pinta = true; _passo = fposmod(_passo + dt * (4.0 + 13.0 * anda) * signf(anda), TAU)
	_raiz.position = _raiz.position.lerp(pos * esc, clampf(j * 1.6, 0, 1)) + Vector3(0, 0, _tranco.length() * 0.18 * j); var g_ := _raiz.quaternion if _raiz.scale.x > 0.0 else Quaternion.IDENTITY
	g_ = g_.slerp(Quaternion.from_euler(Vector3(rx + _tranco.x, ry + _tranco.y, _rola * rola + rz + _tranco.z)), j) if acao != "morre" else Quaternion.from_euler(Vector3(rx, ry, rz)); _raiz.basis = Basis(g_) * Basis.from_scale(est * esc)
	for i in 8: _n.set_instance_shader_parameter(NOMES[i], _su[i])
	_n.set_instance_shader_parameter(&"luz", Vector4(_calor, _dano, mor, 1.0 if elite else 0.0)); _n.set_instance_shader_parameter(&"vivo", Vector4(vib, _fase, _passo, clampf(rap, 0, 1)))
	if _coroa and _coroa.visible: _coroa.set_instance_shader_parameter("luz", Vector4(0.5 + 0.5 * sin(t * 3.0), _dano, mor, 1.0))
	_avisa(smoothstep(0.35, 1.0, _calor) if acao == "prepara" else 0.0, t)
	if _fio: _puxa_fio(e, acao, k, troca, dt)
const TIME_ASA := 15.0 # o corpo do gafanhoto sobe e desce com a batida
func _coroar(elite: bool) -> void:
	var S := HeroiOficina
	if _coroa == null and elite: var c: Array = COROAS[_tipo]; _coroa = S.peca(_raiz, "coroa", S.mat_de("coroa", "bicho", {"cor_a": Color(0.05, 0.02, 0.02), "cor_b": Color(0.18, 0.05, 0.04), "cor_calor": Color(1.0, 0.06, 0.03), "ferro": 1.0, "metal": 0.6, "rug_base": 0.3}), c[0]); _coroa.scale = Vector3.ONE * float(c[1]); _coroa.rotation.x = c[2]
	if _coroa: _coroa.visible = elite
func _avisa(av: float, t: float) -> void:
	if av > 0.01:
		var S := HeroiOficina; var a: Array = AVISO[_tipo]
		if _aviso == null: var q := QuadMesh.new(); q.size = Vector2.ONE; _aviso = MeshInstance3D.new(); _aviso.mesh = q; _aviso.material_override = S.mat_de("brilho", "fx_brilho", {"ruido": S.tex("ruido")}, false); _aviso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _aviso.extra_cull_margin = 1.0; _raiz.add_child(_aviso)
		_aviso.position = a[0]; _aviso.visible = true; var c := Color(0.25, 0.85, 1.0) if _tipo == "libelula" else Color(1.0, 0.17, 0.015); _aviso.set_instance_shader_parameter("par", Vector4(float(a[1]) * (0.6 + 0.5 * av), 1.0, floorf(t * 14.0) * 0.13, 1.0)); _aviso.set_instance_shader_parameter("cor", Vector4(c.r, c.g, c.b, av * (0.85 + 0.15 * sin(t * 40.0))))
	elif _aviso: _aviso.visible = false
## seda: no salto, vai do lugar de onde ela pulou até a fiandeira; com e.ancora (Vector3), ela fica pendurada nesse ponto
func _puxa_fio(e: Dictionary, acao: String, _k: float, troca: bool, dt: float) -> void:
	var f := _raiz.global_transform * Vector3(0, 0.02, 1.36) if _tipo == "aranhinha" else _raiz.global_position; var quer := 0.0; var barriga := 0.12
	if e.has("ancora"): _ancora = e.ancora; quer = 0.9; barriga = 0.0
	elif acao in ["pula", "ataca"]: if troca: _ancora = f
	if acao in ["pula", "ataca"]: quer = 0.95
	_fio_a = move_toward(_fio_a, quer, dt * (12.0 if quer > _fio_a else 2.5)); _fio.visible = _fio_a > 0.01
	if _fio.visible: _fio.global_transform = Transform3D(Basis.IDENTITY, f); _fio.set_instance_shader_parameter("fio_a", Vector4(_ancora.x, _ancora.y, _ancora.z, barriga * _ancora.distance_to(f) * 0.25)); _fio.set_instance_shader_parameter("fio_b", Vector4(f.x, f.y, f.z, _fio_a))
## aleluia: vem às dezenas; quase tudo é do shader, aqui só o que muda
func _nuvem(e: Dictionary, acao: String, k: float, dt: float) -> void:
	var esc: float = e.get("escala", 1.0); var vel: Vector3 = e.get("vel", Vector3.ZERO); var rap := minf(vel.length() * 0.05, 1.0)
	if _dano > 0.0: _dano = maxf(0, _dano - dt * 7.0); _calado = false
	if _acao != acao or acao in ["prepara", "morre", "atordoado"]: _acao = acao; _calado = false
	if not _calado:
		var c := k if acao == "prepara" else (1.0 - k if acao == "ataca" else 0.0); var mor := k if acao == "morre" else 0.0; _calado = acao not in ["prepara", "morre", "ataca"] and _dano <= 0.0
		_n.set_instance_shader_parameter(&"luz", Vector4(c, _dano, mor, 1.0 if e.get("elite", false) else 0.0)); _n.set_instance_shader_parameter(&"asa", Vector4(0.95 * (1.0 - 0.7 * mor), 0.25, 0, 1.0)); _raiz.scale = Vector3.ONE * esc
	if absf(rap - _bat) > 0.08 or not _pinta: _bat = rap; _pinta = true; _n.set_instance_shader_parameter(&"asa2", Vector4(0.10 + 0.25 * rap, 0.10 + 0.2 * rap, 0.4, 0.45 + 0.55 * rap))
	var t: float = float(e.get("t", 0.0)) * 1.7 + _fase; _raiz.position = Vector3(sin(t * 3.7), sin(t * 4.9 + 1.0), 0) * 0.10; _raiz.rotation = Vector3(0.25 - 0.3 * rap + 0.2 * sin(t * 2.1), 0, 0.5 * sin(t * 2.9) + (k * 9.0 if acao == "morre" else 0.0))
