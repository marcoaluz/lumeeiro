class_name VagalumeModelo
extends Node3D
## PISCO, o último vaga-lume. Quem chama posiciona e vira o nó (frente = -Z); a origem é o centro do corpo.
## No chão (cansado, triste, velho), ponha o nó a PES do chão. Metade do tamanho do herói.
## mostrar({pos, vel, dir, brilho 0..1, humor, t, [chao: bool], [k 0..1 do da_luz], [alvo: Vector3 para onde olha]}, dt)
## humor: voa, cansado, preso, olha, triste, da_luz. evento: pisca, susto, alegre, da_luz. velho(true): Pisco idoso, com bengala.
const PES := 0.215; const TAM := 0.72; const CAMADA := 4
const CAB := Vector3(0, 0.02, -0.25); const ABD := Vector3(0, -0.01, 0.0); const ELI := Vector3(0.045, 0.100, -0.075); const OLHO := Vector3(0.083, 0.030, -0.372); const ANT := Vector3(0.040, 0.108, -0.388)
const HUMORES := ["voa", "cansado", "preso", "olha", "triste", "da_luz"]
# lado direito: [ombro, cotovelo, pulso] do braço, da perna do meio e da perna de trás (x+ leva para a frente, z+ para fora)
const POSES := {
	"voa": [[Vector3(0.60, 0, 0.50), Vector3(1.25, 0, -0.55), Vector3(0.35, 0, 0)], [Vector3(0.10, 0, 0.80), Vector3(-0.40, 0, -0.65), Vector3(0.55, 0, 0)], [Vector3(-0.75, 0, 0.55), Vector3(-0.15, 0, -0.45), Vector3(0.55, 0, 0)]],
	"cansado": [[Vector3(0.62, 0, 0.42), Vector3(0.35, 0, -0.30), Vector3(0.75, 0, 0)], [Vector3(0.75, 0, 1.22), Vector3(-0.15, 0, -0.85), Vector3(0.6, 0, 0)], [Vector3(0.20, 0, 1.30), Vector3(0.35, 0, -0.70), Vector3(0.4, 0, 0)]],
	"preso": [[Vector3(1.25, 0, -0.22), Vector3(2.0, 0, -0.55), Vector3(0.9, 0, 0)], [Vector3(1.05, 0, 0.35), Vector3(0.9, 0, -1.35), Vector3(0.6, 0, 0)], [Vector3(0.35, 0, 0.45), Vector3(1.25, 0, -1.15), Vector3(0.6, 0, 0)]],
	"olha": [[Vector3(0.95, 0, 0.10), Vector3(1.45, 0, -0.62), Vector3(0.45, 0, 0)], [Vector3(0.20, 0, 0.75), Vector3(-0.45, 0, -0.60), Vector3(0.5, 0, 0)], [Vector3(-0.60, 0, 0.55), Vector3(-0.10, 0, -0.45), Vector3(0.5, 0, 0)]],
	"triste": [[Vector3(0.45, 0, 0.05), Vector3(1.05, 0, -0.45), Vector3(0.65, 0, 0)], [Vector3(0.15, 0, 0.80), Vector3(-0.30, 0, -0.70), Vector3(0.5, 0, 0)], [Vector3(-0.55, 0, 0.55), Vector3(0.05, 0, -0.5), Vector3(0.5, 0, 0)]],
	"da_luz": [[Vector3(1.55, 0, 0.30), Vector3(0.42, 0, -0.30), Vector3(-0.55, 0, 0)], [Vector3(-0.35, 0, 0.75), Vector3(-0.35, 0, -0.45), Vector3(0.2, 0, 0)], [Vector3(-1.05, 0, 0.50), Vector3(-0.15, 0, -0.30), Vector3(0.2, 0, 0)]]}
const DE_PE := [[Vector3(0.40, 0, 0.45), Vector3(0.75, 0, -0.45), Vector3(0.35, 0, 0)], [Vector3(0.18, 0, 1.02), Vector3(-0.10, 0, -0.98), Vector3(0.10, 0, -0.05)], [Vector3(-0.55, 0, 0.86), Vector3(0.35, 0, -0.80), Vector3(0.20, 0, 0)]]
# por humor: inclinação do corpo, cabeça (x, z), antena erguida, élitro aberto, pálpebra fechada, pálpebra de baixo, sobrancelha triste, no ar, altura
const JEITO := {
	"voa": [0.40, -0.26, 0.0, 0.85, 1.0, 0.06, 0.0, 0.0, 1.0], "cansado": [0.34, -0.62, 0.16, 0.12, 0.16, 0.52, 0.10, 0.22, 0.0], "preso": [-0.42, -0.78, 0.0, 0.0, 0.03, 0.62, 0.20, 0.30, 0.0],
	"olha": [0.34, 0.02, 0.20, 1.0, 0.95, -0.16, 0.0, 0.06, 1.0], "triste": [0.02, -0.62, 0.10, 0.10, 0.06, 0.40, 0.06, 0.34, 0.0], "da_luz": [0.62, -0.10, 0.0, 0.70, 1.18, 0.30, 0.42, 0.16, 1.0]}
static var _malhas := {}
var corpo: Node3D; var cabeca: Node3D; var abdome: Node3D; var asas: MeshInstance3D; var luz: OmniLight3D; var propria: OmniLight3D; var po: GPUParticles3D; var bengala: MeshInstance3D
var _elitro: Array[Node3D] = []; var _membro: Array = []; var _ant: Array = []; var _palp: Array[Node3D] = []; var _palpb: Array[Node3D] = []; var _halo: MeshInstance3D; var _idade: Array[MeshInstance3D] = []
var _mc: ShaderMaterial; var _me: ShaderMaterial; var _ml: ShaderMaterial; var _mo: ShaderMaterial; var _mp: ShaderMaterial; var _mf: ShaderMaterial; var _ma: ShaderMaterial
var _w := {}; var _j: Array[float] = []; var _velho := 0.0; var _ar := 1.0; var _pulso := 0.0; var _clarao := 0.0; var _susto := 0.0; var _alegre := 0.0; var _da := 0.0; var _pisca := 0.0; var _prox := 1.5; var _a := Vector2.ZERO; var _av := Vector2.ZERO; var _vl := Vector3.ZERO; var _incl := Vector2.ZERO; var _ritmo := 0.0; var _pede := false
static func malha(n: String) -> Mesh:
	if _malhas.is_empty(): _malhas = load("res://assets/malhas/vagalume_pisco.res").get_meta("malhas")
	return _malhas[n]
func _peca(pai: Node, n: String, m: Material, pos := Vector3.ZERO, sombra := true) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = malha(n); i.material_override = m; i.position = pos; i.name = n; i.layers = CAMADA; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pai.add_child(i); return i
static func _mat(sh: String, par := {}, comum := true) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh); var O := HeroiOficina
	if comum: for p: Array in [["pelicula", "pelicula"], ["reflexo", "reflexo"], ["poros", "poros_n"], ["racha_tex", "racha"]]: m.set_shader_parameter(p[0], O.tex(p[1]))
	for k: String in par: m.set_shader_parameter(k, par[k])
	return m
func montar() -> void:
	var O := HeroiOficina; _mc = _mat("vagalume_casca"); _me = _mat("vagalume_casca", {"elitro": 1.0, "foco": Vector3(0, -0.16, 0.34)}); _ml = _mat("vagalume_lanterna", {"ruido": O.tex("ruido")}); _mo = _mat("vagalume_olho"); _mf = _mat("vagalume_folha", {"ruido": O.tex("ruido"), "racha_tex": O.tex("racha")}, false)
	_mp = _mat("heroi_pelo", {"cena": true, "raiz": Color(0.20, 0.11, 0.05), "ponta": Color(0.86, 0.66, 0.38), "banho": 0.0}, false); var branco := _mat("heroi_pelo", {"cena": true, "raiz": Color(0.55, 0.52, 0.46), "ponta": Color(0.80, 0.77, 0.70), "banho": 0.0}, false)
	_ma = _mat("heroi_asa", {"cena": true, "nervura": O.tex("asa"), "espessura": 1.35, "copias": 16.0, "freq": 47.0, "raiz": Vector3(0.080, 0.080, -0.055), "tom": Color(0.80, 0.88, 0.72), "quente": Color(0.62, 1.0, 0.16)})
	corpo = Node3D.new(); corpo.scale = Vector3.ONE * TAM; add_child(corpo); _peca(corpo, "torax", _mc); _peca(corpo, "pelo_torax", _mp, Vector3.ZERO, false); _peca(corpo, "capuz", _mc); _peca(corpo, "lenco", _mf).extra_cull_margin = 0.3
	cabeca = Node3D.new(); cabeca.position = CAB; corpo.add_child(cabeca); _peca(cabeca, "cabeca", _mc); _peca(cabeca, "pelo_cabeca", _mp, Vector3.ZERO, false); abdome = Node3D.new(); abdome.position = ABD; corpo.add_child(abdome); _peca(abdome, "abdome", _ml)
	for n: String in ["velho_sobr", "velho_barba"]: _idade.append(_peca(cabeca, n, branco, Vector3.ZERO, false))
	for s: float in [1.0, -1.0]:
		var l := Node3D.new(); l.scale = Vector3(s, 1, 1); corpo.add_child(l); var lc := Node3D.new(); lc.scale = Vector3(s, 1, 1); cabeca.add_child(lc)
		var e := Node3D.new(); e.position = ELI; l.add_child(e); _peca(e, "elitro", _me); _elitro.append(e)
		var ol := Node3D.new(); ol.transform = Transform3D(Basis.looking_at(Vector3(0.50, 0.04, -0.86).normalized()).scaled_local(Vector3.ONE * 0.076), OLHO - CAB); lc.add_child(ol); _peca(ol, "olho", _mo, Vector3.ZERO, false); _palp.append(_peca(ol, "palpebra", _mc, Vector3.ZERO, false)); _palpb.append(_peca(ol, "palpebra_baixo", _mc, Vector3.ZERO, false))
		var cad: Array = []; var pai: Node3D = lc
		for i in 3: var q := Node3D.new(); q.position = ANT - CAB if i == 0 else Vector3(0, [0.105, 0.120][i - 1], 0); pai.add_child(q); _peca(q, "antena%d" % i, _mc, Vector3.ZERO, i == 0); cad.append(q); pai = q; if i > 0: _idade.append(_peca(q, "velho_bigode%d" % i, branco, Vector3.ZERO, false))
		_ant.append(cad); var ms: Array = []
		for d: Array in [[Vector3(0.090, -0.085, -0.185), ["braco", "ante", "mao"], [0.115, 0.108]], [Vector3(0.102, -0.097, -0.090), ["femur", "tibia", "pe"], [0.125, 0.130]], [Vector3(0.088, -0.092, 0.010), ["femur", "tibia", "pe"], [0.125, 0.130]]]:
			var a := Node3D.new(); a.position = d[0]; l.add_child(a); var b := Node3D.new(); b.position.y = -d[2][0]; a.add_child(b); var c := Node3D.new(); c.position.y = -d[2][1]; b.add_child(c); _peca(a, d[1][0], _mc); _peca(b, d[1][1], _mc); _peca(c, d[1][2], _mc); ms.append([a, b, c])
		_membro.append(ms)
	asas = _peca(corpo, "asas", _ma, Vector3.ZERO, false); asas.custom_aabb = AABB(Vector3.ONE * -1.0, Vector3.ONE * 2.0); bengala = _peca(self, "bengala", _mc); bengala.visible = false; for m in _idade: m.visible = false
	_halo = _brilho(abdome, Vector3(0, -0.05, 0.31), 1.25, 0.0)
	luz = OmniLight3D.new(); luz.position = Vector3(0, -0.10, 0.36); luz.light_color = Color(0.76, 1.0, 0.36); luz.omni_attenuation = 1.2; luz.light_cull_mask = 0xFFFFF & ~CAMADA; luz.light_volumetric_fog_energy = 1.5; corpo.add_child(luz)
	propria = OmniLight3D.new(); propria.position = Vector3(0, -0.42, 0.62); propria.light_color = Color(0.72, 1.0, 0.28); propria.omni_range = 1.7; propria.light_cull_mask = CAMADA; propria.light_volumetric_fog_energy = 0.0; corpo.add_child(propria)
	po = GPUParticles3D.new(); po.amount = 34; po.lifetime = 2.2; po.local_coords = false; var pm := ParticleProcessMaterial.new(); pm.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE; pm.emission_sphere_radius = 0.13; pm.gravity = Vector3(0, 0.10, 0); pm.initial_velocity_min = 0.03; pm.initial_velocity_max = 0.22; pm.spread = 180; pm.scale_min = 0.35; pm.scale_max = 1.0; pm.turbulence_enabled = true; pm.turbulence_noise_strength = 0.30; pm.turbulence_noise_scale = 2.0; var cv := Curve.new(); cv.add_point(Vector2(0, 0)); cv.add_point(Vector2(0.15, 1)); cv.add_point(Vector2(1, 0)); var ct := CurveTexture.new(); ct.curve = cv; pm.scale_curve = ct; pm.color = Color(0.62, 1.0, 0.12, 1.3); po.process_material = pm; var qm := QuadMesh.new(); qm.size = Vector2.ONE * 0.024; qm.material = _mat("heroi_fx_part", {"risco": false}, false); po.draw_pass_1 = qm; po.transform_align = GPUParticles3D.TRANSFORM_ALIGN_Z_BILLBOARD; po.position = Vector3(0, -0.05, 0.34); po.visibility_aabb = AABB(Vector3.ONE * -6, Vector3.ONE * 12); po.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; po.layers = CAMADA; corpo.add_child(po)
	for h: String in HUMORES: _w[h] = 0.0
	if _pede: velho(true)
func _brilho(pai: Node, pos: Vector3, tam: float, forma: float) -> MeshInstance3D:
	var q := QuadMesh.new(); q.size = Vector2.ONE; var m := MeshInstance3D.new(); m.mesh = q; m.material_override = HeroiOficina.mat_de("brilho", "fx_brilho", {"ruido": HeroiOficina.tex("ruido")}, false); m.position = pos; m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; m.extra_cull_margin = 1.0; m.layers = CAMADA; pai.add_child(m); m.set_instance_shader_parameter("par", Vector4(tam, forma, randf(), 1.0)); m.set_instance_shader_parameter("cor", Vector4(0.6, 1, 0.2, 0)); return m
## o Pisco de muitos anos depois: bigodes brancos nas antenas, casca gasta, folha seca no pescoço e bengalinha de espinho
func velho(sim: bool) -> void:
	_pede = sim; _velho = 1.0 if sim else 0.0
	if corpo == null: return
	for m in _idade: m.visible = sim
	bengala.visible = sim; for m: ShaderMaterial in [_mc, _me, _ml, _mo, _mf]: m.set_shader_parameter("velho", _velho)
	_mp.set_shader_parameter("ponta", Color(0.90, 0.86, 0.78) if sim else Color(0.86, 0.66, 0.38))
func mostrar(e: Dictionary, dt: float) -> void:
	var S := HeroiOficina; var t: float = e.get("t", 0.0); var vel: Vector3 = e.get("vel", Vector3.ZERO); var humor: String = e.get("humor", "voa"); var chao: bool = e.get("chao", humor in ["cansado", "triste"] or (_velho > 0.5 and humor != "voa" and humor != "da_luz")); var primeiro := _j.is_empty()
	if not POSES.has(humor): humor = "voa"
	var passo := 1.0 - exp(-dt * (4.0 - 1.4 * _velho)); if primeiro: passo = 1.0
	for h: String in HUMORES: _w[h] = lerpf(_w[h], 1.0 if h == humor else 0.0, passo)
	var j: Array[float] = []; j.resize(9); j.fill(0.0); var soma := 0.0
	for h: String in HUMORES:
		soma += _w[h]
		for i in 9: j[i] += float(JEITO[h][i]) * float(_w[h])
	for i in 9: j[i] /= maxf(soma, 0.001)
	_j = j; _ar = lerpf(_ar, 0.0 if chao or humor == "preso" else 1.0, passo); var ch: float = 1.0 - _ar; var preso: float = _w.preso
	if chao and humor in ["olha", "voa", "da_luz"]: j[0] = lerpf(j[0], 0.10, ch); j[4] = lerpf(j[4], 0.05, ch)
	if _velho > 0.5: j[0] = lerpf(j[0], 0.02, 0.8 * ch); j[1] -= 0.10; j[3] *= 0.72; j[5] += 0.14
	_clarao = maxf(0.0, _clarao - dt * 1.7); _susto = maxf(0.0, _susto - dt * 1.5); _alegre = maxf(0.0, _alegre - dt * 0.65)
	# luz: respira; cansado pisca fraco; na entrega ela sobe e se apaga
	var b: float = e.get("brilho", 1.0); _pulso += dt * lerpf(2.4, 1.3, maxf(_w.cansado, _velho * 0.7)); var falha := smoothstep(0.45, 0.95, sin(t * 1.9) + 0.35 * sin(t * 5.3)) * (0.55 + 0.45 * sin(t * 23.0 + sin(t * 7.0))); b *= lerpf(1.0, 0.16 + 0.84 * falha, _w.cansado * 0.85) * lerpf(1.0, 0.45 + 0.30 * sin(t * 1.3), preso)
	if humor == "da_luz": _da += dt
	else: _da = 0.0
	if _da > 0.0: var x: float = float(e.k) * 6.5 if e.has("k") else _da; b *= lerpf(1.0, 1.9, smoothstep(0.0, 1.1, x)) * lerpf(1.0, 0.03, smoothstep(1.8, 6.5, x))
	b += _clarao * 1.1
	# corpo
	var vl := global_basis.orthonormalized().inverse() * vel; var ac := (vl - _vl) / maxf(dt, 0.001); if primeiro: ac = Vector3.ZERO
	_vl = vl; var an := clampf(vel.length() / 2.5, 0.0, 1.0) * ch; _ritmo += dt * lerpf(9.0, 5.5, _velho) * an; _incl = _incl.lerp(Vector2(clampf(vl.z * 0.020, -0.42, 0.20), clampf(-vl.x * 0.05, -0.6, 0.6)), 1.0 - exp(-dt * 6.0))
	var gira := smoothstep(0.0, 1.0, 1.0 - _alegre) * TAU if _alegre > 0.0 else 0.0; var pulo := sin(minf(_alegre, 1.0) * PI) * 0.20; var treme := sin(t * 43.0) * 0.012 * (preso * 0.8 + _susto)
	corpo.rotation = Vector3(j[0] + _incl.x * _ar + sin(t * 1.9) * 0.05 * _ar + 0.35 * _susto, gira * _ar + treme, _incl.y * _ar + sin(t * 1.25) * 0.07 * _ar + sin(_ritmo) * 0.05 * an + treme); corpo.scale = Vector3.ONE * TAM * (1.0 - 0.04 * _velho)
	corpo.position = Vector3(sin(t * 1.3) * 0.07 + sin(t * 2.9) * 0.02, sin(t * 2.3) * 0.055 + sin(t * 4.7) * 0.018, sin(t * 1.7) * 0.04) * _ar + Vector3(0, pulo + absf(sin(_ritmo)) * 0.012 * an + sin(t * 1.6) * 0.003 * ch - 0.050 * _w.cansado - 0.045 * preso - 0.012 * _w.triste * ch, 0.10 * _susto)
	# cabeça
	var olhar := Vector2.ZERO; _mo.set_shader_parameter("olha", Vector3.ZERO)
	if e.has("alvo"): var av: Vector3 = e.alvo; var d := (av - cabeca.global_position); if d.length() > 0.05: var q := global_basis.orthonormalized().inverse() * d.normalized(); olhar = Vector2(clampf(asin(clampf(q.y, -1, 1)), -0.7, 0.8), clampf(-atan2(q.x, -q.z), -0.9, 0.9)); _mo.set_shader_parameter("olha", d.normalized())
	cabeca.rotation = Vector3(j[1] - (j[0] * 0.55 if olhar == Vector2.ZERO else j[0]) * _ar + olhar.x + sin(t * 1.1) * 0.04 + 0.25 * _susto, olhar.y + sin(t * 0.6) * 0.10 * (1.0 - preso), j[2] + sin(t * 0.8) * 0.05); abdome.rotation = Vector3(-0.10 - 0.16 * _ar + 0.05 * sin(t * 2.3 + 0.8) + 0.30 * preso + 0.12 * ch - 0.30 * _w.da_luz + clampf(ac.z * 0.001, -0.15, 0.15), sin(t * 1.4) * 0.06 * _ar, 0)
	# élitros e asas
	for i in 2: var a: float = j[4] + 0.10 * sin(t * 51.0 + i) * 0.12 * _ar + 0.25 * _susto; _elitro[i].basis = Basis(Vector3.UP, 1.0 * a) * Basis(Vector3.RIGHT, -0.30 * a) * Basis(Vector3.BACK, 0.50 * a) * Basis(Vector3.RIGHT, abdome.rotation.x * 0.9 * clampf(1.0 - a * 2.0, 0.0, 1.0))
	asas.set_instance_shader_parameter("asa", Vector4(0.95 * _ar * (1.0 - 0.25 * _velho), 0.34, fposmod(t * 3.0, TAU), 1.0)); asas.set_instance_shader_parameter("asa2", Vector4(0.97 * ch, 0.45, 0.55 * minf(b, 1.5), 0.0)); asas.visible = ch < 0.98 or j[4] > 0.10
	# braços e pernas
	for i in 2:
		for m in 3:
			for k in 3:
				var v := Vector3.ZERO
				for h: String in HUMORES: if _w[h] > 0.001: v += (POSES[h][m][k] as Vector3) * float(_w[h])
				v /= maxf(soma, 0.001); if ch > 0.0 and (m > 0 or _velho > 0.5): v = v.lerp(DE_PE[m][k], ch * (1.0 - _w.cansado) * (1.0 - preso))
				v += Vector3(sin(t * (1.8 + m * 0.3) + i * 1.3 + k * 0.9), 0, cos(t * (1.5 + m * 0.2) + i * 2.1 + k)) * 0.06 * (0.25 + 0.75 * _ar)
				if k == 0 and m > 0: v.x += sin(_ritmo + (PI if (i + m) % 2 == 0 else 0.0)) * 0.42 * an
				if m == 0: v += [Vector3(0.9, 0, 0.7), Vector3(-0.5, 0, 0.3), Vector3.ZERO][k] * minf(_susto + sin(minf(_alegre, 1.0) * PI) * 1.1, 1.0)
				(_membro[i][m][k] as Node3D).rotation = v
	# antenas com mola, em três pedaços
	_av += (Vector2(clampf(-vl.z * 0.035 + ac.z * -0.002, -0.3, 1.0) * _ar - 1.0 * _susto, clampf(vl.x * 0.05, -0.5, 0.5)) - _a) * dt * 120.0 - _av * dt * 8.0; _a += _av * dt; _a = _a.clamp(Vector2(-1.2, -0.8), Vector2(1.2, 0.8)); var lev := clampf(j[3] + 0.5 * _susto + 0.3 * _alegre, 0.0, 1.25)
	for i in 2:
		var s := 1.0 - 2.0 * i
		for k in 3: var ba := Vector3(-0.95, 0, -0.80).lerp(Vector3(-0.20, 0, -0.42), lev) if k == 0 else Vector3(-0.50, 0, -0.30).lerp(Vector3(0.30, 0, -0.14), lev); (_ant[i][k] as Node3D).rotation = ba + Vector3(_a.x * 0.35 + sin(t * 2.1 + i * 1.7 - k * 0.7) * 0.07, 0, _a.y * s * 0.25 + sin(t * 1.6 + i - k * 0.6) * 0.06) * (1.0 - 0.5 * _velho)
	# olhos: piscam, sorriem com a pálpebra de baixo, a de cima inclina na tristeza
	_prox -= dt; if _prox < 0.0: _prox = randf_range(1.4, 4.2); _pisca = 1.0
	_pisca = maxf(0.0, _pisca - dt * lerpf(6.0, 3.6, _velho)); var fecha := clampf(maxf(j[5] - 0.35 * _susto, sin(_pisca * PI)), -0.2, 1.0); var ri := clampf(j[6] + minf(_alegre * 1.4, 0.65) + sin(_pisca * PI) * 0.4, 0.0, 1.0)
	for i in 2: _palp[i].rotation = Vector3(lerpf(1.02, -0.50, fecha), 0, 0.42 * j[7]); _palpb[i].rotation = Vector3(lerpf(-1.12, -0.05, ri), 0, 0)
	_mo.set_shader_parameter("pupila", clampf(0.45 + 0.55 * _w.olha + 0.25 * _w.triste + 0.2 * _w.da_luz - 0.35 * _susto, 0.0, 1.0))
	# materiais e luzes
	_ml.set_shader_parameter("luz", b); _ml.set_shader_parameter("pulso", _pulso); _ml.set_shader_parameter("clarao", _clarao + maxf(b - 1.4, 0.0) * 0.6); for m: ShaderMaterial in [_mc, _me, _mo, _mf]: m.set_shader_parameter("luz", b)
	_mp.set_shader_parameter("luz", b); _mf.set_shader_parameter("relogio", t); _mf.set_shader_parameter("vento", corpo.basis.orthonormalized().inverse() * (Vector3(0.10 * sin(t), 0.15, 0.55) * _ar - vl * 0.10).limit_length(1.6))
	luz.light_energy = 3.0 * b; luz.omni_range = 5.0 + 6.0 * clampf(b, 0.0, 1.8); luz.visible = b > 0.015; propria.light_energy = 0.55 * b; propria.visible = b > 0.015; _halo.set_instance_shader_parameter("cor", Vector4(0.42, 0.95, 0.10, 0.20 * b)); _halo.visible = b > 0.02; po.amount_ratio = clampf(b * (0.35 + 0.65 * _w.da_luz), 0.0, 1.0); po.emitting = b > 0.12
	if _velho > 0.5: _apoia(ch)
## bengala em pé no chão e a mão direita em cima dela
func _apoia(ch: float) -> void:
	bengala.visible = ch > 0.5; if ch <= 0.5: return
	var esc := TAM * 0.96; var base := global_basis.orthonormalized(); var pe := global_position - base.y * PES + base.x * 0.150 - base.z * 0.215; var topo := pe + base.y * 0.352 * esc; bengala.global_transform = Transform3D((base * Basis(Vector3.BACK, -0.05) * Basis(Vector3.UP, 0.9)).scaled_local(Vector3(1.35, 0.80, 1.35) * esc), topo)
	var a: Node3D = _membro[0][0][0]; var b: Node3D = _membro[0][0][1]; var c: Node3D = _membro[0][0][2]; var pai := (a.get_parent() as Node3D).global_transform.affine_inverse(); var alvo: Vector3 = pai * (topo + base.y * 0.060 * esc + base.x * 0.010); var l1 := 0.115; var l2 := 0.135; var d := alvo - a.position; var D := clampf(d.length(), 0.03, l1 + l2 - 0.002); d = d.normalized(); var cs := clampf((l1 * l1 + D * D - l2 * l2) / (2.0 * l1 * D), -1.0, 1.0); var polo := Vector3(0.7, -0.6, 0.5); polo = (polo - d * polo.dot(d)).normalized(); var cot := a.position + d * l1 * cs + polo * l1 * sqrt(maxf(0.0, 1.0 - cs * cs))
	a.basis = _aponta(cot - a.position, polo); var fim := a.position + d * D; b.basis = a.basis.inverse() * _aponta(fim - cot, polo); c.basis = Basis(Vector3.RIGHT, 0.35)
static func _aponta(d: Vector3, polo: Vector3) -> Basis: var y := -d.normalized(); var x := y.cross(polo).normalized(); return Basis(x, y, x.cross(y))
func evento(n: String) -> void:
	match n:
		"pisca": _clarao = 1.0
		"susto": _susto = 1.0; _av.x -= 9.0; _pisca = 0.0; _prox = 1.2
		"alegre": _alegre = 1.0; _clarao = maxf(_clarao, 0.6)
		"da_luz": _clarao = 1.4; _da = 0.0; _av.x += 5.0
