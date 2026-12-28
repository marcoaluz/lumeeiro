class_name ClimaCopa
extends ClimaBrejoCopa
## Luz da Copa: luar aberto sobre as nuvens, relâmpagos longe e, no fim, o sol nascendo sobre elas (amanhecer).
## `relampago(pos, forca)`: clarão no céu e dentro das nuvens em `pos` (só x e z contam); forca 1 = perto e forte. Os de longe acontecem sozinhos.
const TAB_C := {
	"lua_e": [2.0, 2.0, 1.9, 1.0, 0.4], "lua_luz": [1.10, 1.10, 1.05, 0.95, 1.0], "lua_cor": [Color(0.72, 0.82, 1.0), Color(0.75, 0.84, 1.0), Color(0.82, 0.87, 1.0), Color(0.70, 0.70, 0.95), Color(0.85, 0.85, 1.0)],
	"sol_e": [0.0, 0.0, 0.0, 0.0, 3.6], "sol_cor": [Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1, 0.5, 0.25), Color(1.0, 0.66, 0.34)],
	"horizonte": [Color(0.17, 0.23, 0.40), Color(0.19, 0.24, 0.41), Color(0.27, 0.29, 0.43), Color(0.20, 0.18, 0.34), Color(0.90, 0.60, 0.46)],
	"meio": [Color(0.07, 0.11, 0.27), Color(0.075, 0.115, 0.275), Color(0.10, 0.135, 0.285), Color(0.09, 0.085, 0.21), Color(0.46, 0.43, 0.66)],
	"zenite": [Color(0.02, 0.035, 0.13), Color(0.022, 0.038, 0.135), Color(0.028, 0.045, 0.14), Color(0.03, 0.028, 0.095), Color(0.13, 0.22, 0.52)],
	"chao": [Color(0.17, 0.23, 0.38), Color(0.18, 0.24, 0.39), Color(0.25, 0.27, 0.39), Color(0.15, 0.14, 0.27), Color(0.38, 0.33, 0.53)],
	"halo": [1.0, 1.0, 0.9, 0.7, 0.2], "estrelas": [1.0, 1.0, 1.0, 0.55, 0.0], "nuvens": [0.35, 0.35, 0.30, 0.8, 0.55], "quente": [0.0, 0.01, 0.03, 0.0, 0.02], "ceu_e": [1.0, 1.0, 1.0, 0.85, 1.0],
	"amb_e": [1.35, 1.38, 1.42, 1.35, 1.05], "corte": [0.34, 0.32, 0.30, 0.44, 0.22],
	"nev_d": [0.0026, 0.0025, 0.0024, 0.0060, 0.0030], "nev_cor": [Color(0.82, 0.88, 1.0), Color(0.84, 0.89, 1.0), Color(0.92, 0.92, 0.96), Color(0.78, 0.76, 0.95), Color(1.0, 0.88, 0.78)], "nev_amb": [0.40, 0.40, 0.40, 0.70, 0.30], "nev_lua": [0.85, 0.85, 0.80, 0.5, 0.0], "nev_sol": [0.0, 0.0, 0.0, 0.0, 0.8],
	"baixa": [0.022, 0.020, 0.018, 0.040, 0.022], "longe_d": [0.0024, 0.0023, 0.0022, 0.0045, 0.0026], "leve_f": [1.5, 1.5, 1.5, 1.5, 1.5],
	"rec_e": [0.42, 0.44, 0.58, 0.36, 0.20], "rec_cor": [Color(0.62, 0.76, 1.0), Color(0.72, 0.80, 0.98), Color(1.0, 0.84, 0.62), Color(0.62, 0.62, 0.95), Color(1.0, 0.72, 0.60)],
	"flor_e": [1.2, 1.7, 2.8, 0.4, 0.8], "polen": [0.03, 0.35, 0.9, 0.0, 0.9], "ar": [0.8, 0.85, 1.0, 0.4, 1.0], "brilho": [0.55, 0.55, 0.55, 0.60, 0.55], "brilho_sol": [0.20, 0.20, 0.20, 0.20, 0.20],
	"expo": [1.22, 1.22, 1.22, 1.38, 0.96], "contr": [1.14, 1.14, 1.13, 1.18, 1.16], "sat": [1.12, 1.16, 1.22, 0.80, 1.22],
	"vinheta": [0.30, 0.29, 0.26, 0.55, 0.22], "fecha": [0.0, 0.0, 0.0, 0.8, 0.0], "grao": [0.012, 0.011, 0.009, 0.026, 0.007], "tom_sombra": [Color(0.0, 0.004, 0.014), Color(0.001, 0.004, 0.013), Color(0.003, 0.005, 0.011), Color(0.004, 0.002, 0.014), Color(0.012, 0.006, 0.016)], "tom_luz": [Color(0.98, 0.99, 1.02), Color(0.99, 1.0, 1.01), Color(1.03, 1.0, 0.96), Color(0.99, 0.98, 1.03), Color(1.05, 1.0, 0.95)],
}
var _raios: Array = []; var _prox_raio := 2.5; var _luz_raio := DirectionalLight3D.new(); var _sd := Vector3(0.76, 0.1, -0.64); var raios_sozinhos := true
func _init() -> void: ceu_arq = "copa_ceu"; dossel = false; lua_luz = Vector3(-0.26, 0.50, -0.82); lua_vista = Vector3(-0.28, 0.36, -0.89); sol_alto = Vector2(-3.0, 7.5)
func tabela() -> Dictionary: return TAB_C
func _mais(_c: Camera3D) -> void:
	_p(["ceu"], "lua_t", load("res://assets/texturas/copa_lua.jpg")); _p(["ceu"], "lactea_t", load("res://assets/texturas/copa_lactea.jpg")); _p(["ceu"], "nuvem_t", load("res://assets/texturas/copa_nuvem.png")); _p(["nevoa"], "espessura", 3.0); _p(["nevoa"], "bancos", 0.004); amb.volumetric_fog_anisotropy = 0.38
	for i in 4: _raios.append([Vector2.ZERO, 9.0, 0.0, 0.0])
	for l: OmniLight3D in _luzes: l.light_cull_mask = 0xFFFFD  # as flores brancas (camada 2) já brilham sozinhas
	add_child(_luz_raio); _luz_raio.shadow_enabled = false; _luz_raio.light_color = Color(0.68, 0.78, 1.0); _luz_raio.light_energy = 0.0; _luz_raio.visible = false; _luz_raio.sky_mode = DirectionalLight3D.SKY_MODE_LIGHT_ONLY; _luz_raio.light_volumetric_fog_energy = 0.6
## onde a lua está no céu (vetor unitário, do mundo para ela): para enquadrar a Mariposa na frente do disco
func lua_dir() -> Vector3: return lua_vista.normalized()
func relampago(pos: Vector3, forca: float) -> void:
	var v: Array = _raios[0]; for r: Array in _raios: if float(r[1]) > float(v[1]): v = r
	v[0] = Vector2(pos.x, pos.z); v[1] = 0.0; v[2] = forca; v[3] = _rnd.randf()
## o clarão pisca: estala, some, repica
static func _pulso(k: float, s: float) -> float: return exp(-k * 11.0) + 0.8 * exp(-pow((k - 0.13 - s * 0.05) / 0.030, 2.0)) + 0.6 * exp(-pow((k - 0.29 - s * 0.10) / 0.055, 2.0)) + 0.22 * exp(-k * 3.2) if k < 1.6 else 0.0
func _mistura_mais(_pr: float, _a: float, s: float, sd: Vector3) -> void:
	_sd = sd; _luz_raio.visible = false; amb.fog_sky_affect = lerpf(0.10, 0.18, s); amb.volumetric_fog_sky_affect = 0.25
func _espelha(m: ShaderMaterial) -> void:
	super(m); m.set_shader_parameter("sol_dir", _sd); m.set_shader_parameter("sol", smoothstep(0.0, 1.0, _agora.z)); m.set_shader_parameter("lua_luz", lua_luz.normalized())
func mostrar(j: Dictionary, dt: float) -> void:
	super(j, dt); _prox_raio -= dt
	if _prox_raio <= 0.0 and raios_sozinhos: # temporal distante, mais vivo na ameaça, calado na manhã
		_prox_raio = _rnd.randf_range(3.0, 8.5) * lerpf(1.0, 0.45, _agora.y); if _agora.z < 0.25: var a := _rnd.randf() * TAU; relampago(Vector3(cos(a), 0, sin(a)) * _rnd.randf_range(290.0, 620.0), _rnd.randf_range(0.5, 1.0))
	var u := PackedVector4Array(); var soma := Vector3.ZERO; var tot := 0.0; var cam_p: Vector3 = (j.cam as Transform3D).origin if j.has("cam") else Vector3.ZERO
	for r: Array in _raios: r[1] = float(r[1]) + dt; var p: Vector2 = r[0]; var f: float = float(r[2]) * _pulso(r[1], r[3]); u.append(Vector4(p.x, p.y, f, r[3])); var d := Vector3(p.x, 60.0, p.y) - cam_p; var perto := f * clampf(150.0 / maxf(d.length(), 60.0), 0.0, 1.6); soma += d.normalized() * perto; tot += perto
	_p(["ceu"], "raios", u); _luz_raio.visible = tot > 0.02
	if tot > 0.02 and soma.length() > 0.001: _luz_raio.basis = Basis.looking_at(-soma.normalized()) if absf(soma.normalized().y) < 0.99 else _luz_raio.basis; _luz_raio.light_energy = minf(tot * 1.5, 4.0)
	if is_inside_tree(): for g: Node in get_tree().get_nodes_in_group("espelha_ceu"): ((g as GeometryInstance3D).material_override as ShaderMaterial).set_shader_parameter("raios", u)
