class_name HeroiModelo
extends Node3D
## LUMEEIRO, o besouro-cavaleiro. Estado h: ver docs/CONTRATO.md. O nó já chega posicionado e orientado (frente = -Z).
## Evolução: forma({chifre, casca, asa, lanterna, ouro}) de 0 a 1; tudo em 0 é o besouro de sempre. Estados novos em h: muda (troca de casca), queima (sacrifício), deitado (caído de lado; ponha o nó a DEITA do chão).
const CAB := Vector3(0, 0, -0.29); const ABD := Vector3(0, 0, 0.03); const ELI := Vector3(0.055, 0.125, 0.0); const OLHO := Vector3(0.112, 0.004, -0.162); const CAMADA := 2 # camada própria: a lanterna dele não faz sombra com o corpo dele
var corpo: Node3D; var cabeca: Node3D; var abdome: Node3D; var asas: MeshInstance3D; var lanterna: OmniLight3D; var farol: SpotLight3D; var propria: OmniLight3D; var po: GPUParticles3D
var _lados: Array[Node3D] = []; var _elitro: Array[Node3D] = []; var _palp: Array[Node3D] = []; var _ant: Array[Node3D] = []; var _membro: Array = []; var _mao: Array[MeshInstance3D] = []
var _mc: ShaderMaterial; var _me: ShaderMaterial; var _ml: ShaderMaterial; var _mo: ShaderMaterial; var _mp: ShaderMaterial; var _mpa: ShaderMaterial; var _mg: ShaderMaterial; var _pano: Array = []; var _fita: Array = []; var _halo: MeshInstance3D
var _p := {"apag": 0.0, "tiro": 0.0, "veloz": 0.0, "inv": 0.0, "morto": 0.0, "nova": 0.0, "ras": 0.0, "luz": 1.0}; var _dano := 0.0; var _coice := 0.0; var _cura := 0.0; var _tranco := Vector3.ZERO; var _tv := Vector3.ZERO; var _rola := 0.0; var _incl := 0.4; var _guina := 0.0; var _pisca := 0.0; var _prox := 2.0; var _pulso := 0.0; var _fase := 0.0; var _mao_i := 0; var _av := Vector2.ZERO; var _a := Vector2.ZERO; var _vl := Vector3.ZERO; var _ultima := Vector3.INF
# poses do lado direito: [ombro/quadril, cotovelo/joelho, pulso/tornozelo] para braço, perna do meio e perna de trás
const DEITA := 0.33 # altura do nó sobre o chão quando h.deitado = 1
const POSES := {
	"paira": [[Vector3(0.30, 0.1, 0.72), Vector3(1.25, 0, -0.45), Vector3(0.35, 0, 0)], [Vector3(0.10, 0.1, 1.18), Vector3(-0.35, 0, -0.95), Vector3(0.45, 0, -0.15)], [Vector3(-0.80, -0.2, 0.95), Vector3(0.10, 0, -0.75), Vector3(0.55, 0, 0)]],
	"veloz": [[Vector3(-0.35, 0, 0.42), Vector3(1.95, 0, -0.30), Vector3(0.2, 0, 0)], [Vector3(-1.28, 0, 0.40), Vector3(-0.22, 0, -0.26), Vector3(0.1, 0, 0)], [Vector3(-1.48, 0, 0.20), Vector3(-0.06, 0, -0.08), Vector3(0.1, 0, 0)]],
	"tiro": [[Vector3(1.42, 0, 0.16), Vector3(0.22, 0, -0.06), Vector3(-0.15, 0, 0)], [Vector3(-0.55, 0, 0.85), Vector3(-0.30, 0, -0.65), Vector3(0.2, 0, 0)], [Vector3(-1.15, 0, 0.45), Vector3(0.0, 0, -0.3), Vector3(0.2, 0, 0)]],
	"investe": [[Vector3(-1.15, 0, 0.22), Vector3(0.45, 0, 0.0), Vector3(-0.2, 0, 0)], [Vector3(-1.40, 0, 0.28), Vector3(-0.10, 0, -0.14), Vector3(-0.1, 0, 0)], [Vector3(-1.52, 0, 0.16), Vector3(-0.02, 0, -0.04), Vector3(-0.1, 0, 0)]],
	"nova": [[Vector3(0.10, 0, 1.75), Vector3(0.25, 0, 0.35), Vector3(-0.3, 0, 0.2)], [Vector3(-0.35, 0, 1.45), Vector3(-0.2, 0, -0.25), Vector3(0, 0, 0)], [Vector3(-1.05, 0, 0.95), Vector3(0.0, 0, -0.15), Vector3(0, 0, 0)]],
	"apaga": [[Vector3(0.95, 0, 0.02), Vector3(2.15, 0, -0.35), Vector3(0.7, 0, 0)], [Vector3(-0.35, 0, 0.75), Vector3(0.9, 0, -1.25), Vector3(0.6, 0, 0)], [Vector3(-0.95, 0, 0.60), Vector3(0.95, 0, -0.85), Vector3(0.6, 0, 0)]],
	"deita": [[Vector3(0.75, 0, 0.30), Vector3(1.35, 0, -0.45), Vector3(0.55, 0, 0)], [Vector3(0.20, 0, 0.50), Vector3(0.45, 0, -1.25), Vector3(0.45, 0, 0)], [Vector3(-0.75, 0, 0.45), Vector3(0.40, 0, -0.95), Vector3(0.50, 0, 0)]],
	"morre": [[Vector3(1.25, 0, -0.10), Vector3(1.75, 0, -0.5), Vector3(0.8, 0, 0)], [Vector3(0.35, 0, 0.55), Vector3(0.35, 0, -1.75), Vector3(0.5, 0, 0)], [Vector3(-0.45, 0, 0.60), Vector3(0.6, 0, -1.65), Vector3(0.5, 0, 0)]]}
# ---------- evolução ----------
var _fm := {"chifre": 0.0, "casca": 0.0, "asa": 0.0, "lanterna": 0.0, "ouro": 0.0, "rei": 0.0}; var _alvo := _fm.duplicate(); var _estilo := ""; var _mestre := 0.0; var _es := {"ariete": 0.0, "muralha": 0.0, "vendaval": 0.0, "farol": 0.0}; var _mt: ShaderMaterial; var _mk: ShaderMaterial; var _ma: ShaderMaterial; var _ma2: ShaderMaterial; var _mfch: ShaderMaterial; var _mfca: ShaderMaterial; var _mfcm: ShaderMaterial; var _mffi: ShaderMaterial; var _mfso: ShaderMaterial
var _pf := {"chifre": [], "casca": [], "asa": [], "lanterna": [], "ouro": [], "rei": []}; var _cascas: Array[ShaderMaterial] = []; var _todos: Array[ShaderMaterial] = []; var _posto := {}; var _casco: Array = []; var _voo := 9.0; var _mudou := 0.0; var _clarao: MeshInstance3D; var _mcoroa: ShaderMaterial; var _sol: MeshInstance3D; var _deita := 0.0; var _queima := 0.0
## rei 0..1: o Besouro Rei, só no fim do jogo. O corpo inteiro vira ouro, a coroa nasce, o manto e o pelo douram.
## muda a aparência aos poucos; o que não vier fica como está. "ja": true troca na hora (ao carregar um jogo salvo)
func forma(f: Dictionary) -> void:
	if f.has("estilo"): _estilo = String(f.estilo); _mestre = float(f.get("mestre", 0.0))
	if f.has("golpe"): golpes.golpe = String(f.golpe); golpes.via = String(f.get("via", ""))
	_gja = _gja or f.get("ja", false)
	for k: String in _alvo:
		if f.has(k): _alvo[k] = clampf(float(f[k]), 0.0, 1.0)
	if f.get("ja", false) or _ultima == Vector3.INF:
		for k: String in _alvo: _fm[k] = _alvo[k]
var golpes := HeroiGolpes.new(); var couraca := HeroiCouraca.new(); var _gja := false; var _garra := 0.0; var _cobre := 0.0
func _forma_peca(pai: Node, nome: String, m: Material, grupo: String) -> void: var i := HeroiOficina.peca(pai, "forma_" + nome, m); i.visible = false; _pf[grupo].append(i)
func _poe(chave: String, ms: Array[ShaderMaterial], nome: StringName, v: float) -> void: # só fala com a placa quando o valor muda
	if float(_posto.get(chave, -99.0)) == v: return
	_posto[chave] = v
	for m: ShaderMaterial in ms: m.set_shader_parameter(nome, v)
func _evolui(dt: float, muda: float) -> void:
	if muda <= 0.0 or muda >= 0.5: # na troca, a forma nova só aparece quando a casca velha estoura
		var vel := 9.0 if muda >= 0.5 else 2.2
		for k: String in _fm: _fm[k] = _alvo[k] if absf(_alvo[k] - _fm[k]) < 0.002 else HeroiOficina.soma(_fm[k], _alvo[k], dt, vel)
		for k: String in _es: _es[k] = HeroiOficina.soma(_es[k], (0.72 + 0.28 * _mestre) if k == _estilo else 0.0, dt, vel)
	var f := _fm.duplicate(); var a: float = _es.ariete; var u: float = _es.muralha; var v: float = _es.vendaval; var l: float = _es.farol
	# a carapaça do besouro escolhido toma o lugar do chifre, do élitro e das placas de cima; as peças velhas se recolhem enquanto ela cresce
	var vestidos := couraca.pele.size(); _cobre = couraca.mostrar(_es, _mestre, _garra)
	if couraca.pele.size() != vestidos: # material novo: entra nas listas e recebe tudo de novo
		for m: ShaderMaterial in couraca.materiais():
			if not m in _cascas: _cascas.append(m); _todos.append(m)
		_posto.clear()
	for i in 2: (_elitro[i].get_child(0) as Node3D).visible = _cobre < 0.98
	f.chifre *= 1.0 - _cobre; f.asa = maxf(f.asa, minf(1.0, v * 1.2)); f.lanterna = maxf(f.lanterna, minf(1.0, l * 1.2))
	var gp := golpes.peso; f.chifre = maxf(f.chifre, 0.5 * float(gp.raio) * (1.0 - _cobre)); golpes.poe_ponta(couraca.ponta(_es)); f.lanterna = maxf(f.lanterna, 0.45 * float(gp.enxame)); f.asa = maxf(f.asa, 0.45 * float(gp.trovao)); _poe("raio", [_ma, _ma2], &"raio", gp.trovao)
	var soma := a + u + v + l; var cor := Vector3(1.0, 0.13, 0.05) * a + Vector3(0.42, 0.50, 0.20) * u + Vector3(0.16, 0.42, 1.0) * v + Vector3(1.0, 0.50, 0.10) * l
	if absf(float(_posto.get("es", -1.0)) - (a + u * 10.0 + v * 100.0 + l * 1000.0)) > 0.002:
		_posto["es"] = a + u * 10.0 + v * 100.0 + l * 1000.0
		for m: ShaderMaterial in _cascas: m.set_shader_parameter("tinta", cor / maxf(soma, 0.01)); m.set_shader_parameter("tinta_k", minf(1.0, soma))
		corpo.scale = Vector3(1.0 + 0.13 * u - 0.08 * v, 1.0 + 0.10 * u - 0.05 * v, 1.0 + 0.03 * u + 0.05 * v) * 1.3
		for i: MeshInstance3D in _pf.asa: i.scale = Vector3.ONE * (1.0 + 0.30 * v)
		if _fm.rei <= 0.0: # as asas também têm a cor do besouro
			var veia := Color(0.16, 0.085, 0.04).lerp(Color(0.42, 0.03, 0.01), a).lerp(Color(0.10, 0.13, 0.05), u).lerp(Color(0.02, 0.20, 0.42), v).lerp(Color(0.48, 0.24, 0.03), l); var tom := Color(0.70, 0.86, 0.85).lerp(Color(1.0, 0.52, 0.44), a).lerp(Color(0.72, 0.84, 0.60), u).lerp(Color(0.40, 0.80, 1.0), v).lerp(Color(1.0, 0.86, 0.52), l)
			for m: ShaderMaterial in [_ma, _ma2]: m.set_shader_parameter("tom", tom); m.set_shader_parameter("veia", veia)
	for k: String in _pf:
		for i: MeshInstance3D in _pf[k]: i.visible = f[k] > (0.36 if k == "rei" else 0.004) and (_cobre < 0.98 or not i.material_override in [_mfca, _mfch])
	_poe("ch", [_mfch], &"cresce", f.chifre); _poe("ca", [_mfca], &"cresce", f.casca * (1.0 - _cobre)); _poe("cm", [_mfcm], &"cresce", maxf(f.casca, minf(1.0, u * 1.2))); _poe("fi", [_mffi], &"cresce", f.lanterna); _poe("so", [_mfso], &"cresce", f.ouro); _poe("corta", [_mk], &"corta_chifre", 1.0 if f.chifre > 0.004 or _cobre > 0.3 else 0.0); _poe("fio", [_mfch], &"fio", f.chifre)
	_poe("ouro", _cascas, &"sol", maxf(f.ouro, f.rei)); _doura(f.rei); _poe("lant", [_ml], &"forma", f.lanterna); _poe("asa", [_ma, _ma2], &"forma", f.asa); abdome.scale = Vector3(1.0 + 0.17 * f.lanterna, 1.0 + 0.17 * f.lanterna, 1.0 + 0.20 * f.lanterna)
func _doura(v: float) -> void:
	if float(_posto.get("rei", 0.0)) == v: return
	_poe("rei", _cascas, &"rei", v); _poe("coroa", [_mcoroa], &"cresce", smoothstep(0.35, 1.0, v)); 
	var panos: Array[ShaderMaterial] = [_mg]; for q: Dictionary in _pano: panos.append((q.m as MeshInstance3D).material_override)
	for m: ShaderMaterial in panos: m.set_shader_parameter("cor_a", Color(0.80, 0.75, 0.62).lerp(Color(0.72, 0.47, 0.16), v)); m.set_shader_parameter("cor_b", Color(0.36, 0.085, 0.036).lerp(Color(0.86, 0.46, 0.08), v))
	for m: ShaderMaterial in [_mp, _mpa]: m.set_shader_parameter("raiz", Color(0.06, 0.035, 0.02).lerp(Color(0.32, 0.15, 0.03), v)); m.set_shader_parameter("ponta", Color(0.50, 0.37, 0.20).lerp(Color(0.62, 0.38, 0.11), v))
	for m: ShaderMaterial in [_ma, _ma2]: m.set_shader_parameter("tom", Color(0.70, 0.86, 0.85).lerp(Color(1.0, 0.80, 0.42), v)); m.set_shader_parameter("veia", Color(0.16, 0.085, 0.04).lerp(Color(0.80, 0.42, 0.08), v))
func _troca_casca(dt: float, muda: float) -> void:
	if muda > 0.0 and _casco.is_empty():
		var O := HeroiOficina
		for q: Array in [[corpo, "torax", Vector3(0, 0, -0.10)], [cabeca, "cabeca", Vector3(0, 0, 0.16)], [_elitro[0], "elitro", Vector3(-0.05, -0.14, 0.2)], [_elitro[1], "elitro", Vector3(-0.05, -0.14, 0.2)], [_membro[0][0][1], "manopla", Vector3(-0.05, 0, 0)], [_membro[1][0][1], "manopla", Vector3(-0.05, 0, 0)]]:
			var c := O.peca(q[0], q[1], O.mat("casco", {"origem": q[2]}), Vector3.ZERO, false); c.layers = CAMADA; c.lod_bias = 8.0; c.extra_cull_margin = 3.0; c.visible = false; _casco.append(c)
		_clarao = _brilho(corpo, Vector3(0, 0, -0.05), 2.6, 0.0); _clarao.visible = false; _clarao.layers = CAMADA
	if muda >= 0.5 and _mudou < 0.5 and _mudou > 0.0: _voo = 0.0; _tv += Vector3(5.0, 1.5, 0); _av.x -= 8.0
	_mudou = muda
	if _casco.is_empty(): return
	_voo += dt; var ve := _voo < 2.0
	for c: MeshInstance3D in _casco:
		c.visible = ve
		if ve: (c.material_override as ShaderMaterial).set_shader_parameter("voo", _voo)
	var cl := maxf(exp(-_voo * 5.0) * 3.0, 0.7 * smoothstep(0.30, 0.5, muda) * float(muda < 0.5)); _clarao.visible = cl > 0.02; _clarao.set_instance_shader_parameter("cor", Vector4(1.0, 0.62, 0.26, cl))
func montar() -> void:
	var O := HeroiOficina; var gr := {"gravura": O.tex("gravura")}; _mc = O.mat("carapaca", gr.merged({"risco": 4})); _me = O.mat("carapaca", gr.merged({"elitro": true, "risco": 1})); _mt = O.mat("carapaca", gr.merged({"risco": 2})); _mk = O.mat("carapaca", gr.merged({"risco": 3})); _mfch = O.mat("forma", gr.merged({"risco": 3})); _mfca = O.mat("forma", gr.merged({"risco": 3})); _mfcm = O.mat("forma", gr.merged({"risco": 3})); _mffi = O.mat("forma", {"base_ouro": 1.0, "banho": 1.0}); _mfso = O.mat("forma", {"base_ouro": 1.0, "banho": 0.35}); _cascas = [_mc, _me, _mt, _mk, _mfch, _mfca, _mfcm, _mffi, _mfso]
	_ml = O.mat("lanterna", {"ruido": O.tex("ruido")}); _mo = O.mat("olho"); _mp = O.mat("pelo", {}, false); _mg = O.mat("echarpe", {"trama": O.tex("trama")}, false)
	corpo = Node3D.new(); corpo.scale = Vector3.ONE * 1.3; add_child(corpo); O.peca(corpo, "torax", _mt); O.peca(corpo, "pelo_torax", _mp, Vector3.ZERO, false); O.peca(corpo, "gola", _mg); cabeca = Node3D.new(); cabeca.position = CAB; corpo.add_child(cabeca); O.peca(cabeca, "cabeca", _mk); O.peca(cabeca, "pelo_cabeca", _mp, Vector3.ZERO, false)
	abdome = Node3D.new(); abdome.position = ABD; corpo.add_child(abdome); O.peca(abdome, "abdome", _ml); _mpa = O.mat("pelo", {"banho": 0.9}, false); O.peca(abdome, "pelo_abdome", _mpa, Vector3.ZERO, false)
	for s: float in [1.0, -1.0]:
		var l := Node3D.new(); l.scale = Vector3(s, 1, 1); corpo.add_child(l); _lados.append(l); var lc := Node3D.new(); lc.scale = Vector3(s, 1, 1); cabeca.add_child(lc)
		var e := Node3D.new(); e.position = ELI; l.add_child(e); O.peca(e, "elitro", _me); _elitro.append(e); _forma_peca(e, "quilha", _mfca, "casca"); _forma_peca(l, "ombro", _mfca, "casca")
		var ol := Node3D.new(); ol.transform = Transform3D(Basis.looking_at(Vector3(0.70, 0.06, -0.72).normalized()).scaled_local(Vector3.ONE * 0.0665), OLHO); lc.add_child(ol); O.peca(ol, "olho", _mo, Vector3.ZERO, false); _palp.append(O.peca(ol, "palpebra", _mc, Vector3.ZERO, false))
		_ant.append(O.peca(lc, "antena", _mc, Vector3(0.062, 0.040, -0.200)))
		var ms: Array = []
		for d: Array in [[Vector3(0.135, -0.085, -0.245), 1.0, ["braco", "manopla", "mao"], [0.172, 0.170]], [Vector3(0.140, -0.110, -0.10), 0.92, ["femur", "tibia", "tarso"], [0.203, 0.222]], [Vector3(0.125, -0.105, 0.055), 1.08, ["femur", "tibia", "tarso"], [0.203, 0.222]]]:
			var a := Node3D.new(); a.position = d[0]; a.scale = Vector3.ONE * float(d[1]); l.add_child(a); var b := Node3D.new(); b.position.y = -d[3][0]; a.add_child(b); var c := Node3D.new(); c.position.y = -d[3][1]; b.add_child(c); O.peca(a, d[2][0], _mc); O.peca(b, d[2][1], _mc); O.peca(c, d[2][2], _mc); ms.append([a, b, c])
			if d[2][0] == "braco": O.peca(a, "pelo_braco", _mp, Vector3.ZERO, false); O.peca(b, "pelo_manopla", _mp, Vector3.ZERO, false); _mao.append(_brilho(c, Vector3(0.005, -0.075, -0.02), 0.16, 1.0)); _forma_peca(b, "manopla", _mfcm, "casca")
			else: O.peca(a, "pelo_femur", _mp, Vector3.ZERO, false); O.peca(b, "pelo_tibia", _mp, Vector3.ZERO, false); _forma_peca(b, "joelho", _mfcm, "casca")
		_membro.append(ms)
	_forma_peca(cabeca, "chifre", _mfch, "chifre"); _forma_peca(cabeca, "elmo", _mfca, "casca"); _forma_peca(corpo, "crista", _mfca, "casca"); _forma_peca(abdome, "filigrana", _mffi, "lanterna"); _forma_peca(corpo, "sol", _mfso, "ouro")
	_mcoroa = O.mat("coroa", {"pele": load("res://assets/texturas/coroa_rei.jpg")}); var co := MeshInstance3D.new(); co.mesh = load("res://assets/malhas/coroa_rei.res"); co.material_override = _mcoroa; co.name = "coroa"; co.transform = Transform3D(Basis.from_euler(Vector3(-0.16, PI, 0)).scaled(Vector3.ONE * 0.185), Vector3(0, 0.205, -0.02)); co.visible = false; cabeca.add_child(co); _pf.rei.append(co)
	_sol = _brilho(corpo, Vector3(0, 0.08, -0.12), 3.4, 1.0); _sol.visible = false
	_ma = O.mat("asa", {"nervura": O.tex("asa"), "espessura": 1.5}); _ma2 = O.mat("asa", {"nervura": O.tex("asa"), "espessura": 1.35, "copias": 12.0}); _forma_peca(corpo, "asas", _ma2, "asa"); _pf.asa[0].custom_aabb = AABB(Vector3(-1.4, -1.4, -1.4), Vector3(2.8, 2.8, 2.8)); _pf.asa[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	asas = O.peca(corpo, "asas", _ma, Vector3.ZERO, false); asas.custom_aabb = AABB(Vector3(-1.4, -1.4, -1.4), Vector3(2.8, 2.8, 2.8)); _halo = _brilho(abdome, Vector3(0, -0.07, 0.40), 0.95, 0.0)
	for i in 2: # duas pontas da echarpe, simuladas por cordas
		var g := PlaneMesh.new(); g.size = Vector2.ONE; g.subdivide_width = 9; g.subdivide_depth = 59; var m := MeshInstance3D.new(); m.mesh = g; m.material_override = O.mat("pano", {"trama": O.tex("trama"), "semente": i * 2.3}, false); m.top_level = true; m.custom_aabb = AABB(Vector3.ONE * -2, Vector3.ONE * 4); add_child(m); var pts := PackedVector3Array(); pts.resize(20); _pano.append({"m": m, "p": pts, "v": pts.duplicate(), "seg": 0.105 if i == 0 else 0.080, "a": [Vector3(-0.035, 0.150, -0.300), Vector3(0.060, 0.147, -0.292)] if i == 0 else [Vector3(0.030, 0.150, -0.292), Vector3(0.105, 0.120, -0.288)], "novo": true})
	for i in 2: var q := PlaneMesh.new(); q.size = Vector2.ONE; q.subdivide_depth = 60; var m := MeshInstance3D.new(); m.mesh = q; m.material_override = O.mat("fx_fita", {}, false); m.top_level = true; m.custom_aabb = AABB(Vector3.ONE * -14, Vector3.ONE * 28); m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; add_child(m); var pts := PackedVector3Array(); pts.resize(24); _fita.append({"m": m, "p": pts, "f": 0.0})
	lanterna = OmniLight3D.new(); lanterna.position = Vector3(0, -0.20, 0.34); lanterna.light_color = Color(1, 0.60, 0.24); lanterna.omni_attenuation = 1.15; lanterna.shadow_enabled = true; lanterna.shadow_bias = 0.04; lanterna.shadow_blur = 1.4; lanterna.light_size = 0.12; lanterna.light_cull_mask = 0xFFFFF & ~CAMADA; lanterna.shadow_caster_mask = 0xFFFFFFFF & ~CAMADA; lanterna.light_volumetric_fog_energy = 1.6; corpo.add_child(lanterna)
	propria = OmniLight3D.new(); propria.position = Vector3(0, -0.45, 0.85); propria.light_color = Color(1, 0.50, 0.16); propria.omni_range = 2.6; propria.light_cull_mask = CAMADA; propria.light_volumetric_fog_energy = 0.0; corpo.add_child(propria)
	farol = SpotLight3D.new(); farol.position = Vector3(0, 0.1, -0.7); farol.light_color = Color(1, 0.76, 0.46); farol.spot_range = 46; farol.spot_angle = 34; farol.spot_angle_attenuation = 0.7; farol.spot_attenuation = 0.9; farol.light_cull_mask = 0xFFFFF & ~CAMADA; farol.light_volumetric_fog_energy = 0.7; add_child(farol)
	po = GPUParticles3D.new(); po.amount = 46; po.lifetime = 1.5; po.local_coords = false; var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = 0.14; pm.gravity = Vector3(0, -0.25, 0); pm.initial_velocity_min = 0.05; pm.initial_velocity_max = 0.35; pm.spread = 180; pm.scale_min = 0.35; pm.scale_max = 1.1; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 0.35; pm.turbulence_noise_scale = 2.0; var cv := Curve.new(); cv.add_point(Vector2(0, 0)); cv.add_point(Vector2(0.12, 1)); cv.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cv; pm.scale_curve = ct; pm.color = Color(1, 0.44, 0.09, 1.6); po.process_material = pm; var qm := QuadMesh.new(); qm.size = Vector2.ONE * 0.030; qm.material = O.mat("fx_part", {"risco": false}, false); po.draw_pass_1 = qm; po.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD; po.position = Vector3(0, -0.07, 0.42); po.visibility_aabb = AABB(Vector3.ONE * -12, Vector3.ONE * 24); po.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; corpo.add_child(po)
	golpes.montar(corpo, cabeca, abdome, _elitro); couraca.montar(corpo, cabeca, _elitro)
	for n in find_children("*", "VisualInstance3D", true, false): if not n is Light3D: (n as VisualInstance3D).layers = CAMADA
	for n in find_children("pelo*", "MeshInstance3D", true, false): (n as MeshInstance3D).visibility_range_end = 14.0
	_todos = _cascas.duplicate(); _todos.append_array([_mcoroa, _ml, _mo, _mp, _mpa, _mg, _ma, _ma2])
	for q: Dictionary in _pano: _todos.append((q.m as MeshInstance3D).material_override)
	for m: ShaderMaterial in golpes.materiais(): _todos.append(m)
	_aplica(0.0, 1.0)
func _brilho(pai: Node, pos: Vector3, tam: float, forma: float) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var m := MeshInstance3D.new(); m.mesh = q; m.material_override = HeroiOficina.mat_de("brilho", "fx_brilho", {"ruido": HeroiOficina.tex("ruido")}, false); m.position = pos; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 1.0; pai.add_child(m); m.set_instance_shader_parameter("par", Vector4(tam, forma, randf(), 1.0)); m.set_instance_shader_parameter("cor", Vector4(1, 0.6, 0.2, 0)); return m
func mostrar(h: Dictionary, dt: float) -> void:
	var S := HeroiOficina; var t: float = h.get("t", 0.0); var vl: Vector3 = h.get("vel_local", Vector3(0, 0, -10)); var brilho: float = h.get("brilho", 1.0); var lume: float = h.get("lume", 1.0); var vida: float = h.get("vida", 1.0); var inv: float = h.get("investida", 0.0); var nova: float = h.get("nova", 0.0)
	var primeiro := _ultima == Vector3.INF; var salto := not primeiro and _ultima.distance_to(global_position) > 6.0; _ultima = global_position; if primeiro: _p.apag = 0.0 if h.get("aceso", true) else 1.0; _p.luz = brilho
	_p.apag = S.soma(_p.apag, 0.0 if h.get("aceso", true) else 1.0, dt, 7.0); _p.tiro = S.soma(_p.tiro, 1.0 if h.get("atirando", false) else 0.0, dt, 14.0); _p.veloz = S.soma(_p.veloz, smoothstep(0.25, 0.85, float(h.get("veloz", 0.0))), dt, 6.0); _p.inv = S.soma(_p.inv, smoothstep(0.0, 0.35, inv), dt, 22.0); _p.morto = h.get("morto", 0.0) if float(h.get("morto", 0.0)) > 0.0 else S.soma(_p.morto, 0.0, dt, 6.0); _p.nova = S.soma(_p.nova, smoothstep(0.15, 0.7, nova), dt, 18.0); _p.ras = S.soma(_p.ras, float(h.get("rasante", 0.0)) * smoothstep(0.35, 0.8, float(h.get("veloz", 0.0))), dt, 5.0); _p.luz = brilho
	_dano = maxf(0, _dano - dt * 3.2); _coice = maxf(0, _coice - dt * 9.0); _cura = maxf(0, _cura - dt * 1.4); _tv += (-_tranco * 260.0 - _tv * 17.0) * dt; _tranco += _tv * dt
	var muda: float = h.get("muda", 0.0); _queima = h.get("queima", 0.0); _garra = S.soma(_garra, h.get("garra", 0.0), dt, 9.0); var dq: float = h.get("deitado", 0.0); _deita = dq if primeiro else S.soma(_deita, dq, dt, 5.0)
	if _deita < 0.001: _deita = 0.0
	golpes.mostrar(dt, h.get("especial", 0.0), h.get("solta", 0.0), _fm.rei, _p.apag, primeiro or _gja); _gja = false; _evolui(dt, muda); _troca_casca(dt, muda); var treme := smoothstep(0.1, 0.5, muda) * float(muda < 0.5) + _queima * (1.0 - _queima) * 2.0; brilho *= 1.0 + 0.7 * _queima
	var viva: float = 1.0 - _p.morto; var ac := (vl - _vl) / maxf(dt, 0.001); _vl = vl; var parado: float = (1.0 - smoothstep(2.0, 9.0, vl.length())) * viva
	# corpo: inclina com o avanço, rola na curva, respira parado
	var alvo_i: float = lerpf(lerpf(0.46, 0.13, smoothstep(2.0, 16.0, -vl.z)), -0.04, _p.veloz) + clampf(vl.y * 0.022, -0.4, 0.4); alvo_i = lerpf(alvo_i, 0.0, _p.inv); alvo_i = lerpf(alvo_i, 0.16, _p.apag * (1.0 - _p.inv)); alvo_i += 0.22 * _p.nova; alvo_i = lerpf(alvo_i, -0.9, _p.morto)
	_incl = S.soma(_incl, alvo_i, dt, 9.0); _rola = S.soma(_rola, clampf(-vl.x * 0.055 - ac.x * 0.0035, -1.05, 1.05) * viva, dt, 7.0); _guina = S.soma(_guina, clampf(-vl.x * 0.016, -0.3, 0.3), dt, 6.0)
	corpo.basis = Basis.from_euler(Vector3(_incl + _tranco.x + sin(t * 1.7) * 0.035 * parado, _guina + _tranco.y, _rola + _tranco.z + sin(t * 1.15) * 0.05 * parado + _p.morto * 2.4 + sin(t * 26.0) * 0.012 * _p.inv)).scaled_local(Vector3.ONE * 1.3); corpo.position = Vector3(sin(t * 0.9) * 0.05, sin(t * 2.1) * 0.065 + sin(t * 3.7) * 0.018, _coice * 0.05) * Vector3(parado, maxf(parado, 0.25 * viva), 1.0)
	var sopro := sin(t * 1.25) * 0.6 + 0.4 * sin(t * 1.25 + 0.7 * sin(t * 0.37)) # respiração fraca e irregular de quem está caído
	if treme > 0.0: corpo.rotate_object_local(Vector3(0, 0, 1), sin(t * 47.0) * 0.022 * treme); corpo.rotate_object_local(Vector3(1, 0, 0), sin(t * 39.0) * 0.016 * treme)
	if _deita > 0.0: corpo.basis = Basis(corpo.basis.get_rotation_quaternion().slerp(Quaternion.from_euler(Vector3(0.10, 0.18, 1.36 + 0.012 * sopro)), smoothstep(0.0, 1.0, _deita))).scaled_local(Vector3.ONE * 1.3); corpo.position = corpo.position.lerp(Vector3(0, 0.02 + 0.006 * sopro, 0), _deita)
	# cabeça olha para a mira; na investida abaixa o chifre em riste
	var mira: Vector3 = h.get("mira", -global_basis.z); var ml := global_basis.inverse() * mira; var ry := clampf(-atan2(ml.x, -ml.z), -0.8, 0.8); var rx := clampf(asin(clampf(ml.y, -1, 1)), -0.6, 0.6)
	cabeca.rotation = Vector3(lerpf(rx - _incl * 0.75 - 0.08 + sin(t * 1.3) * 0.03 * parado, -1.12, _p.inv) - 0.22 * _p.apag * (1.0 - _p.inv) + 0.25 * _p.nova - 0.5 * _p.morto, ry * 0.8 * (1.0 - _p.inv), sin(t * 0.8) * 0.05 * parado); abdome.rotation = Vector3(-0.10 * parado * sin(t * 2.1 + 0.8) - 0.10 + 0.12 * _p.veloz + 0.10 * _p.inv + 0.32 * _p.apag * (1.0 - _p.inv) - 0.20 * _p.nova + 0.5 * _p.morto + clampf(ac.z * 0.0015, -0.2, 0.2), -_guina * 0.8, 0)
	if _deita > 0.0: cabeca.rotation = cabeca.rotation.lerp(Vector3(-0.30 + 0.02 * sopro, 0.10, 0.22), _deita); abdome.rotation = abdome.rotation.lerp(Vector3(0.10 + 0.035 * sopro, 0.12, 0), _deita)
	# élitros, asas
	var abre: float = lerpf(1.0, 0.62, _p.veloz); abre = lerpf(abre, 0.10, _p.inv); abre = lerpf(abre, 0.34, _p.apag * (1.0 - _p.inv)); abre = lerpf(abre, 1.22, _p.nova); abre = lerpf(abre, 0.16, _p.morto); abre = lerpf(abre, 0.34 + 0.02 * sopro, _deita); abre = lerpf(abre, 1.30, _queima)
	for i in 2: var lado := 1.0 - 2.0 * i; var a := abre * (1.0 + 0.16 * _rola * lado) + 0.012 * sin(t * 61.0 + i) * viva * (1.0 - _deita); _elitro[i].basis = Basis(Vector3.UP, 1.02 * a) * Basis(Vector3.RIGHT, -0.30 * a - 0.10 * _p.nova) * Basis(Vector3.BACK, 0.46 * a)
	_fase = fposmod(_fase + dt * 3.0, TAU); var amp: float = lerpf(0.92, 0.62, _p.veloz) * lerpf(1.0, 0.55, _p.apag); var a1 := Vector4(amp * viva * (1.0 - _deita), lerpf(0.20 - 0.1 * _p.veloz, 1.75, _deita), _fase, lerpf(1.0, 0.62, _p.apag)); var a2 := Vector4(clampf(0.22 * _p.veloz + 0.80 * _p.inv + 0.30 * _p.apag * (1.0 - _p.inv), 0, 0.96) if viva > 0.7 else 0.96, 0.42, brilho + nova * 2.0, 0.0); a2.x = lerpf(a2.x, 0.42, _deita)
	for w: MeshInstance3D in [asas, _pf.asa[0]]: w.set_instance_shader_parameter("asa", a1); w.set_instance_shader_parameter("asa2", a2)
	# pernas e braços
	for i in 2:
		var lado := 1.0 - 2.0 * i
		for m in 3: for j in 3:
			var v: Vector3 = POSES.paira[m][j]; v = v.lerp(POSES.veloz[m][j], _p.veloz * 0.95 + (1.0 - _p.veloz) * 0.35 * smoothstep(4.0, 16.0, vl.length())); v = v.lerp(POSES.apaga[m][j], _p.apag); v = v.lerp(POSES.tiro[m][j], _p.tiro * (1.0 if m == 0 else 0.4)); v = v.lerp(POSES.nova[m][j], _p.nova); v = v.lerp(POSES.investe[m][j], _p.inv); v = v.lerp(POSES.morre[m][j], _p.morto)
			if _deita > 0.0: v = v.lerp(POSES.deita[m][j] + (Vector3(0, 0, (-0.30 if i == 0 else 0.42) + 0.02 * sopro) if j == 0 else Vector3.ZERO), _deita)
			v += Vector3(sin(t * (1.9 + m * 0.3) + i * 1.3 + j * 0.9), 0, cos(t * (1.6 + m * 0.2) + i * 2.1 + j)) * 0.055 * (0.35 + parado) * viva * (1.0 - _p.inv) * (1.0 - 0.9 * _deita); if m == 0 and j < 2 and i == _mao_i: v.x += _coice * (0.30 if j == 1 else -0.25)
			if m > 0: v.z -= _rola * 0.22 * lado * (1.0 if j == 0 else 0.3)
			(_membro[i][m][j] as Node3D).rotation = v
		var am: float = (_coice * 2.6 if i == _mao_i else 0.0) + 0.5 * _p.tiro * brilho; _mao[i].set_instance_shader_parameter("cor", Vector4(1, 0.45, 0.10, am)); _mao[i].visible = am > 0.02
	# antenas com mola
	_av += (Vector2(clampf(-vl.z * 0.028 + ac.z * -0.002, -0.4, 1.0), clampf(vl.x * 0.03, -0.5, 0.5)) * viva - _a) * dt * 130.0 - _av * dt * 9.0; _a += _av * dt; _a = _a.clamp(Vector2(-0.8, -0.8), Vector2(1.3, 0.8))
	for i in 2: _ant[i].rotation = Vector3(-_a.x * 0.35 - 0.45 * _p.inv + sin(t * 2.3 + i * 1.7) * 0.09, -_a.x * 0.55 - 0.5 * _p.inv - 0.3 * _p.apag + _a.y * (1 - 2 * i) * 0.4, sin(t * 1.7 + i) * 0.08 - 0.25 * _p.apag)
	# olhos: piscam, cerram no escuro e na investida
	_prox -= dt; if _prox < 0: _prox = randf_range(1.8, 5.0); _pisca = 1.0
	_pisca = maxf(0, _pisca - dt * 6.5); var fecha: float = maxf(sin(_pisca * PI), maxf(0.80 * _p.apag, maxf(0.42 * _p.inv, maxf(1.0 * _p.morto, 0.55 * minf(_dano * 1.6, 1.0))))) + 0.14 * _p.tiro - 0.2 * _p.nova; fecha = lerpf(fecha, 0.84 + 0.08 * sopro, _deita)
	for q in _palp: q.rotation.x = lerpf(1.02, -0.62, clampf(fecha, 0, 1)); q.rotation.z = 0.16 * (_p.inv + _p.tiro)
	_pulso += dt * lerpf(2.2, 5.5, maxf(_p.veloz, _p.tiro)); _aplica(vida, brilho * viva); _ml.set_shader_parameter("lume", lume); _ml.set_shader_parameter("nova", nova * viva + _cura * 0.25); _poe("nova", _cascas, &"nova", nova)
	# troca de casca e sacrifício: luz pelas frestas
	_poe("fresta", _cascas, &"fresta", maxf(smoothstep(0.02, 0.5, muda) * 0.62 * float(muda < 0.5), _queima)); _poe("fresta_l", [_ml], &"fresta", _queima); _poe("branco", _todos, &"branco", _queima * _queima * _queima); _poe("fresca", _cascas, &"fresca", (1.0 - smoothstep(0.55, 1.0, muda)) * float(muda >= 0.5))
	po.amount_ratio = clampf(brilho * (0.35 + 0.65 * _p.veloz) * viva, 0.0, 1.0); po.emitting = brilho > 0.15 and viva > 0.3
	_panos(dt, h.get("vel", Vector3.ZERO), t, primeiro or salto); _fitas(dt, h.get("vel", Vector3.ZERO), primeiro or salto)
func _aplica(vida: float, brilho: float) -> void:
	var r := smoothstep(0.80, 0.08, vida); var pul := 0.93 + 0.07 * sin(_pulso)
	for q: Array in [["racha", r], ["dano", _dano], ["luz", brilho]]: _poe(q[0], _cascas, q[0], q[1]); _ml.set_shader_parameter(q[0], q[1])
	_ml.set_shader_parameter("pulso", _pulso); _mo.set_shader_parameter("luz", 0.10 + 0.55 * brilho + 0.6 * _p.nova + 0.3 * _p.inv); _mp.set_shader_parameter("luz", brilho); _mpa.set_shader_parameter("luz", brilho); _mg.set_shader_parameter("luz", brilho); for p: Dictionary in _pano: ((p.m as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("luz", brilho)
	var e: float = brilho * pul + _p.nova * 1.6 + _cura * 0.4; var g: float = _fm.lanterna; lanterna.light_energy = 6.5 * e * (1.0 + 0.45 * g + 1.4 * _queima); lanterna.omni_range = 7.0 + 19.0 * clampf(brilho + _p.nova * 0.6, 0, 1.6) + 6.0 * g * clampf(brilho, 0.0, 1.0); lanterna.light_color = Color(1, 0.60, 0.24).lerp(Color(1, 0.66, 0.32), g).lerp(Color(1, 0.88, 0.70), _queima); lanterna.visible = e > 0.015; farol.light_energy = 4.0 * brilho; farol.visible = brilho > 0.02; propria.light_energy = 1.25 * e; propria.visible = e > 0.015
	var rei: float = _fm.rei; _sol.visible = rei > 0.01; if rei > 0.01: _sol.set_instance_shader_parameter("cor", Vector4(1.0, 0.56, 0.16, rei * (0.055 + 0.012 * sin(_pulso * 0.7)) * (0.3 + 0.7 * brilho))); lanterna.light_energy *= 1.0 + 0.7 * rei; propria.light_energy *= 1.0 + 0.6 * rei
	_halo.set_instance_shader_parameter("cor", Vector4(1.0, 0.36 + 0.10 * g + 0.30 * _queima, 0.05 + 0.03 * g + 0.40 * _queima, 0.30 * e * (1.0 + 0.35 * g + 0.9 * _queima))); _halo.visible = e > 0.02
func _panos(dt: float, vel: Vector3, t: float, zera: bool) -> void:
	dt = minf(dt, 0.033); var o := global_position; var vento := -vel * 0.95 + Vector3(sin(t * 0.7), 0.25 * sin(t * 1.1), cos(t * 0.6)) * 0.7; var tb := corpo.global_transform; var baixo := Vector3.DOWN * 2.6; var agito := clampf(vel.length() / 14.0, 0.25, 2.2); var costas := tb.basis.y.normalized(); var tras := tb.basis.z.normalized()
	for q: Dictionary in _pano:
		var p: PackedVector3Array = q.p; var v: PackedVector3Array = q.v; var seg: float = q.seg; var m: MeshInstance3D = q.m; m.global_transform = Transform3D(Basis.IDENTITY, o); var a0: Vector3 = tb * (q.a[0] as Vector3) - o; var a1: Vector3 = tb * (q.a[1] as Vector3) - o; var larg := a0.distance_to(a1)
		if zera or q.novo: q.novo = false; for i in 10: p[i] = a0 + (tras + costas * 0.2) * seg * i; p[i + 10] = a1 + (tras + costas * 0.2) * seg * i; v[i] = Vector3.ZERO; v[i + 10] = Vector3.ZERO
		var ant := p.duplicate()
		for c in 2: for i in range(1, 10): var k := c * 10 + i; var tur := Vector3(sin(t * 6.1 * agito + i * 1.1 + c * 0.5), cos(t * 7.3 * agito + i * 0.9 + c * 0.7), sin(t * 5.3 * agito + i * 0.7)) * (0.6 + 1.6 * agito) * (i / 9.0); v[k] = v[k].lerp(vento + tur, clampf(dt * 5.5, 0, 1)) + baixo * dt; p[k] += v[k] * dt
		p[0] = a0; p[10] = a1
		for it in 3:
			p[1] = p[1].lerp(a0 + (tras * 0.75 + costas * 0.65).normalized() * seg, 0.5); p[11] = p[11].lerp(a1 + (tras * 0.75 + costas * 0.65).normalized() * seg, 0.5)
			for i in range(1, 10):
				for c in 2: var k := c * 10 + i; var d := p[k] - p[k - 1]; p[k] = p[k - 1] + d * (seg / maxf(d.length(), 0.0001))
				var w := p[i + 10] - p[i]; var lw := larg * (1.0 + 0.055 * i); var cor := w * (0.5 * (1.0 - lw / maxf(w.length(), 0.0001))); p[i] += cor; p[i + 10] -= cor
				var mid := tb.affine_inverse() * ((p[i] + p[i + 10]) * 0.5 + o); if mid.z < 0.6 and absf(mid.x) < 0.25 and mid.y < 0.215 and mid.y > -0.1: var e := costas * (0.215 - mid.y) * 0.6; p[i] += e; p[i + 10] += e
		if _deita > 0.3:
			for k in 20: p[k].y = maxf(p[k].y, 0.02 - DEITA + 0.012 * sin(k * 2.1))
		if dt > 0.0: for k in 20: v[k] = (p[k] - ant[k]) / dt
		q.p = p; q.v = v; (m.material_override as ShaderMaterial).set_shader_parameter("pts", p); (m.material_override as ShaderMaterial).set_shader_parameter("agito", agito)
func _fitas(dt: float, vel: Vector3, zera: bool) -> void:
	for i in 2:
		var f: Dictionary = _fita[i]; var p: PackedVector3Array = f.p; var m: MeshInstance3D = f.m; m.visible = _p.ras > 0.03 or _p.inv > 0.05; m.global_transform = Transform3D(Basis.IDENTITY, global_position); var ponta: Vector3 = corpo.global_transform * Vector3((0.66 - 0.35 * _p.inv) * (1 - 2 * i), 0.20 + 0.14 * sin(_fase * 9.0 + i), 0.18 + 0.3 * _p.inv) - global_position
		if zera: p.fill(ponta)
		for k in 24: p[k] -= vel * dt
		p[0] = ponta; f.f += dt
		if f.f > 0.012: f.f = 0.0; for k in range(23, 0, -1): p[k] = p[k - 1]
		f.p = p; if m.visible: var mt := m.material_override as ShaderMaterial; mt.set_shader_parameter("pts", p); mt.set_shader_parameter("forca", (_p.ras * 0.9 + _p.inv) * (0.35 + 0.65 * _p.luz)); mt.set_shader_parameter("largura", 0.022 + 0.03 * _p.inv)
func evento(n: String) -> void:
	match n:
		"tiro": _coice = 1.0; _mao_i = 1 - _mao_i
		"dano": _dano = 1.0; _tv += Vector3(randf_range(5, 8), randf_range(-5, 5), randf_range(-9, 9))
		"investida": _tv += Vector3(-2.5, 0, 0); _av.x += 9.0
		"nova": _tv += Vector3(3.0, 0, 0); _av.x -= 7.0
		"cura", "melhoria": _cura = 1.0
		"morte": _dano = 1.0; _tv += Vector3(4, 3, 9)
		"renasce": _cura = 1.4; _dano = 0.0; _tranco = Vector3.ZERO; _tv = Vector3.ZERO; _p.morto = 0.0; _ultima = Vector3.INF
		"apaga": _av.x -= 5.0
		"acende": _cura = 0.35; _tv += Vector3(1.5, 0, 0)
