class_name BichoModelo
extends Node3D
## Inimigos comuns: mutuca, vespa, bombardeiro, bruxa. Nó posicionado e orientado pelo jogo (frente = -Z). Um corpo + um par de asas por bicho: a pose sai do shader.
var _t := ""; var _corpo: MeshInstance3D; var _asas: MeshInstance3D; var _coroa: MeshInstance3D; var _aviso: MeshInstance3D; var _pe: GPUParticles3D; var _raiz: Node3D; var _dano := 0.0; var _tranco := Vector3.ZERO; var _tv := Vector3.ZERO; var _fase := randf() * TAU; var _calor := 0.0; var _enc := 0.4; var _abre := 0.0; var _bat := 0.0; var _ant := Vector3.ZERO; var _rola := 0.0; var _pinta := false
const COROA := {"mutuca": [Vector3(0, 0.13, -0.24), 0.20, -0.25], "vespa": [Vector3(0, 0.16, -0.66), 0.24, -0.35], "bombardeiro": [Vector3(0, 0.34, -0.62), 0.62, -0.18], "bruxa": [Vector3(0, 0.15, -0.60), 0.32, -0.3]}
const TERRAS := ["libelula", "barata", "gafanhoto", "abelha", "aranhinha", "aleluia"] # quem desenha estes é scripts/bicho_terras.gd
static func _mat(tipo: String) -> ShaderMaterial:
	var O := HeroiOficina
	match tipo:
		"mutuca": return O.mat_de("mutuca", "bicho", {"cor_a": Color(0.035, 0.032, 0.036), "cor_b": Color(0.42, 0.35, 0.27), "cor_olho": Color(0.10, 0.95, 0.50), "cor_olho2": Color(0.55, 0.03, 0.22), "listras": 1.0, "olho_luz": 0.26, "cor_pelo": Color(0.36, 0.29, 0.20), "rug_base": 0.36, "metal": 0.45, "filme": 0.30, "filme_t": 0.78, "escala_poros": 2.6, "facetas": 17.0})
		"vespa": return O.mat_de("vespa", "bicho", {"cor_a": Color(0.022, 0.021, 0.026), "cor_b": Color(0.80, 0.70, 0.50), "cor_olho": Color(1.0, 0.24, 0.01), "cor_olho2": Color(0.6, 0.08, 0.02), "olho_luz": 0.75, "cor_calor": Color(1.0, 0.13, 0.008), "cor_pelo": Color(0.34, 0.27, 0.18), "rug_base": 0.24, "escala_poros": 1.8, "inchaco": 0.02, "ferro": 1.0})
		"bombardeiro": return O.mat_de("bombardeiro", "bicho", {"cor_a": Color(0.085, 0.072, 0.066), "cor_b": Color(0.50, 0.43, 0.36), "cor_olho": Color(1.0, 0.09, 0.008), "olho_luz": 0.9, "cor_calor": Color(1.0, 0.14, 0.008), "rachado": 1.0, "rug_base": 0.46, "escala_poros": 1.5, "inchaco": 0.20, "facetas": 10.0})
	return O.mat_de("bruxa", "bicho", {"cor_a": Color(0.05, 0.035, 0.035), "cor_b": Color(0.34, 0.25, 0.19), "cor_olho": Color(0.62, 1.0, 0.50), "olho_luz": 0.6, "cor_pelo": Color(0.42, 0.30, 0.22), "rug_base": 0.6})
static func _mat_asa(tipo: String) -> ShaderMaterial:
	var O := HeroiOficina; var n := {"nervura": O.tex("asa"), "copias": 6.0}
	match tipo:
		"mutuca": n.merge({"raiz": Vector3(0.12, 0.09, -0.04), "tom": Color(0.52, 0.55, 0.56), "freq": 47.0})
		"vespa": n.merge({"raiz": Vector3(0.10, 0.17, -0.02), "raiz2": Vector3(0.10, 0.15, 0.0), "tom": Color(0.90, 0.52, 0.20), "veia": Color(0.20, 0.07, 0.02), "freq": 39.0, "espessura": 0.95})
		"bombardeiro": n.merge({"raiz": Vector3(0.36, 0.22, -0.22), "tom": Color(0.60, 0.42, 0.28), "freq": 29.0, "espessura": 1.2})
	return O.mat_de("asa_" + tipo, "asa", n)
static func criar(tipo: String) -> BichoModelo:
	if tipo in TERRAS: return BichoTerras.novo(tipo)
	var O := HeroiOficina; var b := BichoModelo.new(); b._t = tipo; b._raiz = Node3D.new(); b.add_child(b._raiz); b._corpo = O.peca(b._raiz, tipo, _mat(tipo)); b._corpo.extra_cull_margin = 0.6
	if tipo == "bruxa": b._asas = O.peca(b._raiz, "bruxa_asas", O.mat_de("veludo", "veludo", {"asa_tex": O.tex("mariposa"), "ruido": O.tex("ruido")}, false)); b._asas.extra_cull_margin = 1.5; b._pe = _poeira(); b._raiz.add_child(b._pe)
	else: b._asas = O.peca(b._raiz, tipo + "_asas", _mat_asa(tipo), Vector3.ZERO, false); b._asas.extra_cull_margin = 0.8
	return b
static func _poeira() -> GPUParticles3D:
	var O := HeroiOficina; var g := GPUParticles3D.new(); g.amount = 26; g.lifetime = 2.6; g.local_coords = false; var m := ParticleProcessMaterial.new(); m.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX; m.emission_box_extents = Vector3(1.5, 0.05, 0.6); m.gravity = Vector3(0, -0.5, 0); m.direction = Vector3.DOWN; m.initial_velocity_min = 0.1; m.initial_velocity_max = 0.5; m.scale_min = 0.4; m.scale_max = 1.2; m.color = Color(0.05, 0.035, 0.05, 0.42); m.color_ramp = Efeitos.rampa([Color(1, 1, 1, 0), Color(1, 1, 1, 1), Color(1, 1, 1, 0)], [0.0, 0.25, 1.0]); g.process_material = m; var q := QuadMesh.new(); q.size = Vector2.ONE * 0.75; q.material = O.mat_de("fumaca", "fx_fumaca", {"puf": O.tex("fumaca")}, false); g.draw_pass_1 = q; g.visibility_aabb = AABB(Vector3.ONE * -5, Vector3.ONE * 10); g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; return g
func mostrar(e: Dictionary, dt: float) -> void:
	var S := HeroiOficina; var acao: String = e.get("acao", "voa"); var k: float = e.get("k", 0.0); var t: float = e.get("t", 0.0) + _fase; var elite: bool = e.get("elite", false); _raiz.scale = Vector3.ONE * float(e.get("escala", 1.0)); var ela := 1.0 if elite else 0.0
	if elite and _coroa == null: var c: Array = COROA[_t]; _coroa = S.peca(_raiz, "coroa", S.mat_de("coroa", "bicho", {"cor_a": Color(0.05, 0.02, 0.02), "cor_b": Color(0.18, 0.05, 0.04), "cor_calor": Color(1.0, 0.06, 0.03), "ferro": 1.0, "metal": 0.6, "rug_base": 0.3}), c[0]); _coroa.scale = Vector3.ONE * float(c[1]); _coroa.rotation.x = c[2]
	_dano = maxf(0, _dano - dt * 7.0); _tv += (-_tranco * 300.0 - _tv * 16.0) * dt; _tranco += _tv * dt
	var vel: Vector3 = e.get("vel", Vector3.ZERO); var vl := global_basis.inverse() * vel; var ac := (vl - _ant) / maxf(dt, 0.001); _ant = vl; _rola = S.soma(_rola, clampf(-vl.x * 0.05 - ac.x * 0.002, -0.9, 0.9), dt, 6.0)
	var calor := 0.0; var enc := 0.45; var dobra := 0.0; var vib := 0.0; var rx := 0.10 - clampf(-vl.z * 0.012, -0.2, 0.3); var pos := Vector3(0, sin(t * 2.3) * 0.05, 0); var est := Vector3.ONE; var mor := 0.0; var amp := 0.62; var rec := 0.0; var abre := 0.46 + 0.14 * sin(t * 0.7); var rz := 0.0; var bat := 5.2
	match _t:
		"mutuca": enc = 0.55; amp = 0.75; pos += Vector3(sin(t * 7.0), cos(t * 9.0), 0) * 0.03
		"vespa": enc = 0.15; dobra = 0.18 + 0.10 * sin(t * 2.0); rx = 0.22 - clampf(-vl.z * 0.012, -0.2, 0.3)
		"bombardeiro": enc = 0.2; amp = 0.5; pos.y = sin(t * 1.6) * 0.09; calor = 0.08; rx = 0.20
		"bruxa": enc = 0.8; rx = 0.10; pos.y = -sin(_bat) * 0.13
	match acao:
		"prepara":
			var s := smoothstep(0.0, 0.7, k); calor = maxf(calor, s); vib = s * s
			match _t:
				"mutuca": enc = 1.1; rx = 0.45 * s; pos.z += 0.22 * s; amp = 0.95
				"vespa": enc = lerpf(0.15, 1.15, s); dobra = lerpf(0.18, 1.85, s); rx = lerpf(0.22, 0.75, s); pos.z += 0.45 * s; est = Vector3.ONE.lerp(Vector3(1.06, 1.06, 0.88), s); amp = 0.8
				"bombardeiro": rx = 0.5 * s; enc = 0.55 * s; dobra = 0.35 * s; vib = s * 0.8; est = Vector3.ONE * (1.0 + 0.05 * s)
				"bruxa": abre = s; amp = 0.25
		"ataca":
			match _t:
				"mutuca": enc = 1.3; rx = -0.15; rec = 0.35; amp = 0.5; calor = 0.6 * (1.0 - k); est = Vector3(0.94, 0.94, 1.12)
				"vespa": var s := smoothstep(0.0, 0.14, k); enc = 1.5; dobra = lerpf(1.85, 0.0, s); rx = lerpf(0.75, -0.02, s); rec = 0.62 * s; amp = 0.35; calor = 1.0 - 0.5 * k; est = Vector3(0.90, 0.90, 1.20); rz = k * 5.0
				"bombardeiro": var s := smoothstep(0.0, 0.25, k); calor = 1.0 - s * 0.85; rx = lerpf(0.5, -0.30, s) * (1.0 - smoothstep(0.5, 1.0, k)); pos.z += 0.35 * sin(minf(k * 3.0, 1.0) * PI); est = Vector3.ONE * (1.05 - 0.05 * s)
				"bruxa": abre = 1.0; calor = 1.0
		"atordoado": enc = 0.9 + 0.4 * sin(t * 13.0); rz = sin(t * 9.0) * 0.35; rx = 0.5 * sin(t * 6.0); amp = 0.28; vib = 0.4; dobra = 0.5; abre = 0.9; bat = 11.0
		"morre": mor = clampf(k, 0, 1); enc = 1.6; dobra = 1.3; rz = k * k * 5.0 * (1.0 if fmod(_fase, 2.0) < 1.0 else -1.0); rx = -1.3 * k; amp = 0.5 * (1.0 - k); rec = 0.5 * k; pos.y -= k * k * 0.7; abre = 1.0; est = Vector3.ONE * (1.0 + 0.12 * sin(minf(k * 4.0, 1.0) * PI)); calor = 0.0
	var suga: float = e.get("suga", 0.0); if _t == "bruxa" and suga > 0.0: abre = 1.0; calor = 1.0; e["suga"] = maxf(0.0, suga - dt * 4.0)
	_calor = S.soma(_calor, calor, dt, 14.0) if _pinta else calor; _enc = S.soma(_enc, enc, dt, 12.0) if _pinta else enc; _abre = S.soma(_abre, abre, dt, 5.0) if _pinta else abre; _pinta = true; _bat += dt * bat * (1.0 + 0.4 * clampf(vl.y * 0.1, -0.5, 1.0))
	_raiz.position = pos * _raiz.scale.x + Vector3(0, 0, _tranco.length() * 0.18); _raiz.basis = Basis.from_euler(Vector3(rx + _tranco.x, _tranco.y, _rola * (0.6 if _t == "bruxa" else 1.0) + rz + _tranco.z)) * Basis.from_scale(est * _raiz.scale.x)
	var luz := Vector4(_calor, _dano, mor, ela); _corpo.set_instance_shader_parameter("pose", Vector4(_enc, dobra, vib, _fase)); _corpo.set_instance_shader_parameter("luz", luz)
	if _t == "bruxa": _asas.set_instance_shader_parameter("asa", Vector4(0.62 if amp > 0.5 else amp, 0.12 + (0.25 if acao == "prepara" else 0.0), _bat, _abre)); _asas.set_instance_shader_parameter("luz", luz); _pe.emitting = mor < 0.5
	else: _asas.set_instance_shader_parameter("asa", Vector4(amp, 0.28 if _t != "bombardeiro" else 0.42, _fase * 7.0, 1.0 - mor)); _asas.set_instance_shader_parameter("asa2", Vector4(rec, 0.35, 0.05 + 0.16 * _calor, 0.0))
	if _coroa: _coroa.set_instance_shader_parameter("luz", Vector4(0.5 + 0.5 * sin(t * 3.0), _dano, mor, 1.0)); _coroa.visible = mor < 0.6
	var av := smoothstep(0.35, 1.0, _calor) if acao == "prepara" and _t != "bruxa" else 0.0
	if av > 0.01:
		if _aviso == null: var q := QuadMesh.new(); q.size = Vector2.ONE; _aviso = MeshInstance3D.new(); _aviso.mesh = q; _aviso.material_override = S.mat_de("brilho", "fx_brilho", {"ruido": S.tex("ruido")}, false); _aviso.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; _aviso.extra_cull_margin = 1.0; _raiz.add_child(_aviso); _aviso.position = {"mutuca": Vector3(0, -0.24, -0.42), "vespa": Vector3(0, -1.17, -0.48), "bombardeiro": Vector3(0, -0.1, 1.25)}[_t]
		_aviso.visible = true; _aviso.set_instance_shader_parameter("par", Vector4({"mutuca": 0.55, "vespa": 1.15, "bombardeiro": 2.4}[_t] * (0.6 + 0.5 * av), 1.0 if _t != "bombardeiro" else 0.0, floorf(t * 14.0) * 0.13, 1.0)); _aviso.set_instance_shader_parameter("cor", Vector4(1.0, 0.17, 0.015, av * (0.85 + 0.15 * sin(t * 40.0))))
	elif _aviso: _aviso.visible = false
func evento(n: String) -> void:
	match n:
		"dano": _dano = 1.0; _tv += Vector3(randf_range(3, 7), randf_range(-5, 5), randf_range(-7, 7))
		"morte": _dano = 1.0; _tv += Vector3(5, 0, randf_range(-8, 8))
