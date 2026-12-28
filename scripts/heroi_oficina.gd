class_name HeroiOficina
## Malhas, texturas e materiais das criaturas, carregados uma vez e divididos por todos.
const DIR := "res://assets/texturas/heroi_"
static var _m := {}; static var _t := {}; static var _k := {}
static func malha(nome: String) -> Mesh:
	if _m.is_empty():
		for arq in ["heroi", "heroi_bichos"]:
			var c: Node = (load("res://assets/malhas/%s.glb" % arq) as PackedScene).instantiate()
			for n in c.find_children("*", "MeshInstance3D", true, false): _m[String(n.name)] = (n as MeshInstance3D).mesh
			c.free()
	if not _m.has(nome): # peças da evolução (forma_*): só entram quando alguém pede
		var novas: Dictionary = load("res://assets/malhas/heroi_forma.res").get_meta("malhas")
		for k: String in novas: _m[k] = novas[k]
	return _m[nome]
static func tex(nome: String) -> Texture2D:
	if not _t.has(nome): _t[nome] = load(DIR + nome + ".png")
	return _t[nome]
## material novo a partir de shaders/heroi_<nome>.gdshader, com as texturas comuns já ligadas
static func mat(nome: String, par := {}, comum := true) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/heroi_%s.gdshader" % nome)
	if comum: for p in [["pelicula", "pelicula"], ["reflexo", "reflexo"], ["poros", "poros_n"], ["racha_tex", "racha"]]: m.set_shader_parameter(p[0], tex(p[1]))
	for k: String in par: m.set_shader_parameter(k, par[k])
	return m
## material dividido (um por chave)
static func mat_de(chave: String, nome: String, par := {}, comum := true) -> ShaderMaterial:
	if not _k.has(chave): _k[chave] = mat(nome, par, comum)
	return _k[chave]
static func peca(pai: Node, nome: String, m: Material, pos := Vector3.ZERO, sombra := true) -> MeshInstance3D:
	var i := MeshInstance3D.new(); i.mesh = malha(nome); i.material_override = m; i.position = pos; i.name = nome; i.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sombra else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; pai.add_child(i); return i
static func soma(a: float, b: float, dt: float, vel: float) -> float: return lerpf(a, b, 1.0 - exp(-dt * vel))
static func limpa() -> void: _m.clear(); _t.clear(); _k.clear()
