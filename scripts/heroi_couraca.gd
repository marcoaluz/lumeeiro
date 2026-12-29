class_name HeroiCouraca
extends RefCounted
## A carapaça de cada besouro: peito, dois élitros e chifre feitos no Meshy (ferramentas/couracas_*). HeroiModelo monta e chama a cada quadro.
## Cresce da cabeça para a cauda e se recolhe pelo mesmo caminho. Malhas e texturas de um estilo só entram na memória quando ele é escolhido.
## brasa: cor e força do que acende; furta: a cor muda com o ângulo; ponta: quanto o cristal do Raio de Sol sai do lugar para caber neste chifre
const PELE := {
	"ariete": {"brasa_cor": Vector3(1.0, 0.16, 0.03), "brasa_k": 0.55, "brilho": 1.0, "ganho": 1.2, "furta": 0.0, "ponta": Vector3(0, 0.02, -0.22)},
	"muralha": {"brasa_cor": Vector3(1.0, 0.55, 0.16), "brasa_k": 0.35, "brilho": 1.0, "furta": 0.0, "ganho": 1.75, "ponta": Vector3(0, -0.16, 0.02)},
	"vendaval": {"brasa_cor": Vector3(0.22, 0.75, 1.0), "brasa_k": 0.9, "brilho": 1.2, "furta": 0.6, "ponta": Vector3(0, 0.0, 0.05)},
	"farol": {"brasa_cor": Vector3(1.0, 0.52, 0.08), "brasa_k": 2.2, "brilho": 1.0, "furta": 0.0, "ponta": Vector3(0, 0.12, -0.12)}}
var pele := {}; var _pai := {}; var _posto := {}
func montar(corpo: Node3D, cabeca: Node3D, elitros: Array[Node3D]) -> void: _pai = {"peito": corpo, "chifre": cabeca, "elitro": elitros}
func _veste(e: String) -> void:
	var ms: Dictionary = load("res://assets/malhas/couracas.res").get_meta("malhas"); var q := {"ms": [], "nos": []}
	for peca: String in ["casco", "chifre"]:
		var p := {}; for k: String in PELE[e]: if k != "ponta": p[k] = PELE[e][k]
		for k: String in ["cor", "rel", "sup"]: p[k] = load("res://assets/texturas/couraca_%s_%s_%s.jpg" % [e, peca, k])
		q.ms.append(HeroiOficina.mat("couraca", p))
	for x: Array in [["peito", _pai.peito, q.ms[0], Vector3.ZERO], ["chifre", _pai.chifre, q.ms[1], Vector3.ZERO], ["elitro", _pai.elitro[0], q.ms[0], -HeroiModelo.ELI], ["elitro", _pai.elitro[1], q.ms[0], -HeroiModelo.ELI]]:
		var i := MeshInstance3D.new(); i.mesh = ms["%s_%s" % [e, x[0]]]; i.material_override = x[2]; i.position = x[3]; i.name = "couraca_%s_%s" % [e, x[0]]; i.layers = HeroiModelo.CAMADA; i.lod_bias = 2.0; (x[1] as Node3D).add_child(i); q.nos.append(i)
	pele[e] = q
## peso de cada estilo de 0 a 1; devolve quanto do corpo já está coberto (para esconder a casca de baixo)
func mostrar(es: Dictionary, mestre: float, forca: float) -> float:
	var cobre := 0.0
	for e: String in PELE:
		var k := clampf(float(es[e]) / 0.72, 0.0, 1.0)
		if k < 0.004 and not pele.has(e): continue
		if not pele.has(e): _veste(e); _posto.clear()
		cobre = maxf(cobre, k); if absf(float(_posto.get(e, -1.0)) - k) > 0.0005: _posto[e] = k; for m: ShaderMaterial in pele[e].ms: m.set_shader_parameter("cresce", k)
		if k > 0.004 and absf(float(_posto.get(e + "f", -1.0)) - forca - mestre * 8.0) > 0.01: _posto[e + "f"] = forca + mestre * 8.0; for m: ShaderMaterial in pele[e].ms: m.set_shader_parameter("forca", forca); m.set_shader_parameter("mestre", mestre)
		for i: MeshInstance3D in pele[e].nos: i.visible = k > 0.004
	return cobre
func materiais() -> Array[ShaderMaterial]:
	var l: Array[ShaderMaterial] = []; for e: String in pele: for m: ShaderMaterial in pele[e].ms: l.append(m)
	return l
func ponta(es: Dictionary) -> Vector3:
	var p := Vector3.ZERO; for e: String in PELE: p += (PELE[e].ponta as Vector3) * clampf(float(es[e]) / 0.72, 0.0, 1.0)
	return p
