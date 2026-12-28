class_name ChefeModelo
extends Node3D
## Os chefes. Mata: louva (altura 9), lacraia (26 pontos em c.pts, raio 1.6), urutau (envergadura 46, pousado 24 de altura).
## Cada bicho mora no seu script (chefe_urutau.gd, chefe_louva.gd, chefe_lacraia.gd); aqui só a porta de entrada do contrato.
const BICHOS := {"urutau": preload("res://scripts/chefe_urutau.gd"), "louva": preload("res://scripts/chefe_louva.gd"), "lacraia": preload("res://scripts/chefe_lacraia.gd"),
	"sapo": preload("res://scripts/chefe_sapo.gd"), "teiu": preload("res://scripts/chefe_teiu.gd"), "aranha": preload("res://scripts/chefe_aranha.gd"), "mariposa": preload("res://scripts/chefe_mariposa.gd"), "breu": preload("res://scripts/chefe_breu.gd")}
var bicho: Node3D
static func criar(tipo: String) -> ChefeModelo:
	var b := ChefeModelo.new(); b.bicho = BICHOS[tipo].new(); b.add_child(b.bicho); b.bicho.montar(); return b
func mostrar(c: Dictionary, dt: float) -> void: bicho.mostrar(c, dt)
func evento(n: String) -> void: bicho.evento(n)
## Aquece a cache de malhas, texturas e shaders (chame na tela de carregar para não engasgar quando o chefe aparece).
static func preparar() -> void:
	for t: String in BICHOS: BICHOS[t].preparar()
static func opcao(n: String, padrao: Variant) -> Variant:
	var l := Engine.get_main_loop() as SceneTree; var d := l.root.get_node_or_null("Dados") if l else null; return d.opcoes.get(n, padrao) if d else padrao
## ponto da pinça do Breu, no mundo
func _bicho_pinca(l: int) -> Vector3: return bicho.pinca(l) if bicho.has_method("pinca") else global_position + Vector3.UP * 6.0
static func material(sh: String, par := {}) -> ShaderMaterial:
	var m := ShaderMaterial.new(); m.shader = load("res://shaders/%s.gdshader" % sh)
	for k: String in par: m.set_shader_parameter(k, par[k])
	return m
## pelo cheio de perto e ralo de longe, sem corte: um afina enquanto o outro engrossa na mesma faixa
static func dois_pelos(cheio: MeshInstance3D, ralo: MeshInstance3D, al: float, fim: float) -> void:
	cheio.set_instance_shader_parameter("longe", Vector2(al * 0.72, al)); cheio.visibility_range_end = al + 6.0
	ralo.set_instance_shader_parameter("perto", Vector2(al * 0.60, al * 0.85)); ralo.set_instance_shader_parameter("longe", Vector2(fim * 0.75, fim)); ralo.visibility_range_begin = maxf(0.0, al * 0.60 - 6.0); ralo.visibility_range_end = fim + 6.0
