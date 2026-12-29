extends Node
## Fotografa as telas sobre fundos falsos. Uso: ... res://testes/telas.tscn -- --saida=/pasta --telas=titulo,hud --fundos=0,1,2
var ui: Interface; var _m: ShaderMaterial
const TODAS := "titulo,titulo_terras,titulo_fases,titulo_novo,titulo_nova,historia,historia_meio,hud,combate,aviso,aviso_meio,olho_fecha,olho_meio,olho_aberto,olho_escondido,chefe,melhorias,melhorias2,melhorias3,evolucao,evolucao_viagem,golpes,golpes_novo,golpes_via,evolucao_fim,escolha,morte,final,creditos,pausa,opcoes_jogo,opcoes_imagem,opcoes_som,opcoes_controles,opcoes_ps,foto"
const CARTAS := [{"nome": "Chifre em brasa", "desc": "A investida incendeia quem estiver na frente por 3 segundos.", "icone": "chifre"}, {"nome": "Asa de vidro", "desc": "Voar colado nos galhos enche o lume duas vezes mais rápido.", "icone": "asa"}, {"nome": "Carapaça de jequitibá", "desc": "Mais uma placa de vida.", "icone": "carapaca"},
	{"nome": "Lanterna funda", "desc": "Cabe mais luz dentro de você.", "icone": "lanterna"}, {"nome": "Clarão largo", "desc": "A explosão de luz alcança o dobro da distância.", "icone": "nova"}, {"nome": "Fagulha dupla", "desc": "Cada tiro sai com um irmão ao lado.", "icone": "faisca"}, {"nome": "Antena de ímã", "desc": "As gotas de luz vêm de mais longe até você.", "icone": "ima"}, {"nome": "Vento a favor", "desc": "Você voa mais rápido depois de cada investida.", "icone": "vento"}, {"nome": "Sombra de folha", "desc": "Apagado, o Urutau demora mais para te achar.", "icone": "sombra"}, {"nome": "Brasa viva", "desc": "Com pouca vida, seus tiros ficam mais fortes.", "icone": "brasa"}]
func base() -> Dictionary:
	return {"vida": 1.0, "vida_max": 5, "lume": 0.8, "aceso": true, "investida_pronta": 1.0, "nova_pronta": 1.0, "rasante": 0.0, "sequencia": 0, "ameaca": 0.0, "exposto": 0.0, "escondido": false, "onda": 0, "ondas": 3, "restam": 0, "flor": -1.0, "chefe": null, "marcadores": [], "mira": m(0.5, 0.44), "mira_quente": false, "objetivo": "", "interagir": "", "interagir_k": 0.0}
func m(x: float, y: float) -> Vector2: var s := get_viewport().get_visible_rect().size; return Vector2(s.x * x, s.y * y)
func anda(n: int) -> void: for i in n: ui.passo(0.05)
func voa(d: Dictionary, n: int) -> void: ui.hud(); for i in n: ui.quadro(d, 0.05); ui.passo(0.05)
func _ready() -> void:
	var a := {}; for x in OS.get_cmdline_user_args(): var p := x.trim_prefix("--").split("="); a[p[0]] = p[1] if p.size() > 1 else ""
	var f := CanvasLayer.new(); f.layer = -5; add_child(f); var r := ColorRect.new(); r.set_anchors_preset(Control.PRESET_FULL_RECT); f.add_child(r); _m = ShaderMaterial.new(); _m.shader = load("res://testes/telas_fundo.gdshader"); r.material = _m; var g := get_window().size; _m.set_shader_parameter("asp", float(g.x) / g.y)
	ui = Interface.new(); add_child(ui); ui.set_process(false); Dados.caminho_opcoes = "user://teste_opcoes.json"
	await get_tree().process_frame; var saida: String = a.get("saida", "user://"); DirAccess.make_dir_recursive_absolute(saida)
	for n: String in String(a.get("telas", "todas")).replace("todas", TODAS).split(","):
		for b: String in String(a.get("fundos", "0,1,2")).split(","):
			ui.limpar(); anda(30); ui._controle = 0; _m.set_shader_parameter("tipo", int(b)); monta(n); await get_tree().process_frame; await get_tree().process_frame; await RenderingServer.frame_post_draw
			var im := get_viewport().get_texture().get_image(); im.save_png("%s/%s_%s_%dx%d.png" % [saida, n, b, g.x, g.y]); print("FOTO ", n, " ", b)
	get_tree().quit()
func monta(n: String) -> void:
	var d := base()
	match n:
		"titulo": ui.titulo(true, true, 14); anda(40)
		"titulo_terras": ui.titulo(true, true, 14, "Campo de Sol", [["Mata", true], ["Brejo", true], ["Campo de Sol", true], ["Gruta das Teias", false], ["Copa", false]]); anda(40)
		"titulo_fases": ui.titulo(true, true, 14, "Campo de Sol", [["Mata", true], ["Brejo", true], ["Campo de Sol", true], ["Gruta das Teias", true], ["A Copa", true], ["O Cerne", true]]); anda(20); ui._acao("pede_fases"); anda(20)
		"titulo_novo": ui.titulo(false, false, 0); anda(10)
		"titulo_nova": ui.titulo(true, false, 0); anda(20); ui._acao("pede_nova"); anda(20)
		"historia": ui.historia("Quando a Noite Comprida chegou, as cinco flores-lampião murcharam. E a mata esqueceu como era a luz."); anda(50)
		"historia_meio": ui.historia("Quando a Noite Comprida chegou, as cinco flores-lampião murcharam. E a mata esqueceu como era a luz."); anda(15)
		"hud": # voo tranquilo: quase nada
			d.objetivo = "Encontre a Flor da Bromélia"; d.marcadores = [{"pos": m(0.63, 0.30), "tipo": "flor", "dist": 142.0, "fora": false, "k": 0.0}]; d.investida_pronta = 0.6; d.rasante = 0.9; voa(d, 2); ui.dica("Segure [Shift] para dar uma investida. [Botão direito] também serve.", 6.0); d.lume = 0.55; voa(d, 26)
		"combate":
			d.onda = 2; d.restam = 7; d.flor = 0.62; d.sequencia = 12; d.vida = 0.8; d.ambar = 41; voa(d, 12); d.ambar = 56; d.pode_evoluir = true; d.carga = 0.7; d.vida = 0.55; d.lume = 0.42; d.nova_pronta = 0.35; d.mira_quente = true; d.mira = m(0.56, 0.38)
			d.marcadores = [{"pos": m(0.33, 0.40), "tipo": "inimigo", "dist": 20.0, "fora": false, "k": 0.5}, {"pos": m(1.4, 0.3), "tipo": "inimigo", "dist": 30.0, "fora": true, "k": 1.0}, {"pos": m(-0.5, 0.8), "tipo": "inimigo", "dist": 60.0, "fora": true, "k": 1.0}, {"pos": m(0.70, 0.50), "tipo": "perigo", "dist": 14.0, "fora": false, "k": 0.4}, {"pos": m(0.2, 1.6), "tipo": "perigo", "dist": 14.0, "fora": true, "k": 0.8}, {"pos": m(0.42, 0.72), "tipo": "flor", "dist": 9.0, "fora": false, "k": 0.62}]; voa(d, 8); ui.dano(Vector2(1, -0.2)); d.vida = 0.45; voa(d, 4)
		"aviso": d.onda = 1; d.restam = 9; d.flor = 1.0; voa(d, 6); ui.aviso("A Flor da Bromélia acordou", "Fique por perto enquanto ela acende", 4.0); d.lume = 0.6; voa(d, 26)
		"aviso_meio": voa(d, 6); ui.aviso("Onda 2 de 3", "Eles vêm pelo alto", 4.0); voa(d, 9)
		"golpes", "golpes_novo", "golpes_via":
			var n2 := Noite.new(JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")), 1, 1); n2.ambar = 9999; n2.arv = {"chifre": 3, "casca": 1, "asas": 4, "lanterna": 0}
			if n != "golpes_novo": for q: String in ["raio", "trovao", "corrente", "tempestade"]: n2.gp.pega(n2, q)
			n2.ambar = 176; var ps: Node = load("res://scripts/principal.gd").new(); ps.n = n2; ui.golpes({"ambar": 176, "golpes": Especial.RAMO.keys().map(ps._dado_golpe), "ramos": [{"id": "chifre", "nome": "Chifre"}, {"id": "casca", "nome": "Casca"}, {"id": "asas", "nome": "Asas"}, {"id": "lanterna", "nome": "Lanterna"}]}); ps.free()
			if n == "golpes_via": ui._foca(5, true)
			anda(50)
		"evolucao", "evolucao_viagem", "evolucao_fim":
			var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); var nv: Array = {"evolucao": [1, 0, 2, 0], "evolucao_viagem": [2, 1, 1, 0], "evolucao_fim": [4, 4, 3, 4]}[n]; var l: Array = []; var k := 0; var bolso := 128
			for r: String in J.evolucao: var e: Dictionary = J.evolucao[r]; var x: Dictionary = e.niveis[nv[k]] if nv[k] < 4 else {}; l.append({"id": r, "nome": e.nome, "icone": e.icone, "nivel": nv[k], "prox": x, "paga": not x.is_empty() and int(x.custo) <= bolso, "estilo": J.estilos[r], "livre": nv[k] >= 2, "meu": k == {"evolucao": 2, "evolucao_viagem": -1, "evolucao_fim": 0}[n]}); k += 1
			ui.evolucao({"ambar": bolso, "viagem": n == "evolucao_viagem", "muda": J.mudas[0] if n == "evolucao_viagem" else {}, "ramos": l, "golpes": []}); anda(50)
		"escolha":
			var J: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); var E: Dictionary = J.terras.cerne.escolha; d.interagir = "[F] %s     [Q] %s" % [E.aceita, E.recusa]; d.interagir_k = 0.4; d.erase("mira"); voa(d, 6); ui.aviso(E.titulo, E.sub, 6.0); voa(d, 24); ui.legenda(E.fala[1], 6.0); voa(d, 10)
		"olho_fecha": d.ameaca = 0.6; d.exposto = 0.12; voa(d, 40)
		"olho_meio": d.ameaca = 0.8; d.exposto = 0.5; voa(d, 40); ui.legenda("Ele ainda não sabe onde você está.", 5); voa(d, 10)
		"olho_aberto": d.ameaca = 1.0; d.exposto = 1.0; d.vida = 0.25; d.lume = 0.9; voa(d, 40)
		"olho_escondido": d.ameaca = 0.8; d.exposto = 0.6; d.escondido = true; d.aceso = false; d.lume = 0.6; voa(d, 40)
		"chefe": d.chefe = {"nome": "Louva-a-deus da Clareira", "vida": 1.0}; voa(d, 20); d.chefe = {"nome": "Louva-a-deus da Clareira", "vida": 0.62}; d.interagir = "Reacender a flor"; d.interagir_k = 0.55; d.vida = 0.8; voa(d, 12); ui.legenda("Quando ele ergue os braços, saia da frente.", 5); voa(d, 8)
		"melhorias": ui.melhorias(CARTAS.slice(0, 3)); anda(40)
		"melhorias2": ui.melhorias(CARTAS.slice(3, 6)); ui._foca(0, true); anda(40)
		"melhorias3": ui._controle = 1; ui.melhorias(CARTAS.slice(6, 9)); ui._foca(2, true); anda(40)
		"morte": ui.morte("O breu chegou primeiro.", true); anda(40)
		"final": ui.final({"tempo": 2892.0, "mortes": 3, "derrotados": 214, "melhor_sequencia": 37}); anda(70)
		"creditos": ui.creditos(); anda(40)
		"pausa": voa(d, 10); ui.pausa(); anda(30)
		"opcoes_jogo": ui.opcoes("pausa"); ui._muda_aba(0); ui._foca(1, true); anda(30)
		"opcoes_imagem": ui.opcoes("pausa"); ui._muda_aba(1); ui._foca(2, true); anda(30)
		"opcoes_som": ui.opcoes("pausa"); ui._muda_aba(2); ui._foca(1, true); anda(30)
		"opcoes_controles": ui.opcoes("pausa"); ui._muda_aba(3); anda(30)
		"opcoes_trocadas": Dados.troca_tecla("frente", KEY_I); Dados.troca_tecla("tras", KEY_DOWN); Dados.troca_tecla("investir", KEY_K); ui.opcoes("pausa"); ui._muda_aba(3); ui._foca(3, true); ui._captura = "esquerda"; anda(30)
		"opcoes_ps": ui._controle = 2; ui.opcoes("pausa"); ui._muda_aba(3); anda(30)
		"foto": ui.foto_modo(true); anda(20); ui.foto_salva("user://fotos/lumeeiro_2026-12-23_4k.png"); anda(10)
