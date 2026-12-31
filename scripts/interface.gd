class_name Interface
extends CanvasLayer
## Todas as telas de Lumeeiro. A luz de um vaga-lume pousa no item escolhido e ilumina as letras em volta: ela é o foco.
## Arquivos irmãos: interface_arte (fontes, teclas, ícones), interface_hud (o voo), interface_vagalume, interface_polen, shaders/tela_*.
signal nova_noite
signal continuar_noite
signal noite_sem_fim
signal voltar
signal ir(tela: String)
signal escolheu(indice: int)
signal avancar
signal mudou_opcoes
signal tirar_foto(largura: int)
signal escolheu_fase(indice: int)
## tela de evolução: o ramo comprado (chifre, casca, asas, lanterna) e a saída
signal comprou(ramo: String)
signal fechou_evolucao
## Extra, opcional: "foco", "aceita", "volta", "muda". Ligue a um som se quiser.
signal toque(nome: String)

const A = preload("res://scripts/interface_arte.gd")
const FRASE_TITULO := "A mata inteira se apagou. Sobrou você."
## Créditos: [título, linhas]. O diretor pode trocar antes de chamar creditos().
var texto_creditos: Array = [
	["Um jogo de", "GDM Game Development Studio"],
	["Letras", "Young Serif, do projeto Young Serif (Noir Blanc Rouge)\nFigtree, de Erik Kennedy\nLicença SIL Open Font 1.1"],
	["Motor", "Godot Engine 4.5"],
	["O urutau existe", "De dia ele dorme em pé, fingindo ser um galho. De noite, caça insetos.\nE vaga-lume precisa de escuro: se vir um, apague a luz da varanda."]]

var _raiz: Control; var _lente: ColorRect; var _pen: ColorRect; var _hud: InterfaceHud; var _cartas_no: Control; var _folha: Control; var _polen: InterfacePolen; var _luz: InterfaceVagalume; var _pingo: InterfaceVagalume
var _mt: ShaderMaterial; var _m_pen: ShaderMaterial; var _m_lente: ShaderMaterial
var _tela := ""; var _args := {}; var _itens: Array = []; var _foco := 0; var _t := 0.0; var _confirma := ""; var _ver := 0.0; var _travado := false; var _fila: Array = []
var _lente_v := 0.0; var _lente_quer := 0.0; var _pen_v := 0.0; var _ultimo := 0; var _segura := -1.0; var _vara := Vector2.ZERO; var _vara_t := 0.0; var _arrasta := -1
var _aba := 0; var _volta_op := "titulo"; var _sujo := -1.0; var _sem_fim := false; var _cartas: Array = []; var _escolhida := -1; var _salva := ""; var _salva_t := 0.0; var _controle := 0; var _revela := 0.0; var _rato_dentro := false

func _init() -> void:
	layer = 5; process_mode = Node.PROCESS_MODE_ALWAYS
func _ready() -> void:
	_raiz = Control.new(); _raiz.set_anchors_preset(Control.PRESET_FULL_RECT); _raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE; add_child(_raiz)
	_hud = InterfaceHud.new(); _raiz.add_child(_hud); _m_lente = _mat("lente"); _lente = _ret(_m_lente); _m_pen = _mat("penumbra"); _pen = _ret(_m_pen)
	_cartas_no = _vazio(); _mt = _mat("texto"); _folha = _vazio(); _folha.material = _mt; _folha.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS; _folha.draw.connect(_desenha)
	_polen = InterfacePolen.new(); _raiz.add_child(_polen); _pingo = InterfaceVagalume.new(); _raiz.add_child(_pingo); _luz = InterfaceVagalume.new(); _raiz.add_child(_luz); _luz.forca_alvo = 0; _pingo.forca_alvo = 0; _polen.visible = false
	_ultimo = Time.get_ticks_usec(); get_viewport().size_changed.connect(ajustar); ajustar()
func _mat(n: String) -> ShaderMaterial: var m := ShaderMaterial.new(); m.shader = load("res://shaders/tela_%s.gdshader" % n); return m
func _ret(m: ShaderMaterial) -> ColorRect: var r := ColorRect.new(); r.material = m; r.set_anchors_preset(Control.PRESET_FULL_RECT); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; r.visible = false; _raiz.add_child(r); return r
func _vazio() -> Control: var c := Control.new(); c.set_anchors_preset(Control.PRESET_FULL_RECT); c.mouse_filter = Control.MOUSE_FILTER_IGNORE; _raiz.add_child(c); return c

# ---------------------------------------------------------------- telas
## onde: nome da terra guardada. fases: [[nome, liberada]...] para o menu de fases (vazio esconde o item)
func titulo(tem_noite: bool, venceu: bool, recorde: int, onde := "", fases: Array = []) -> void:
	_abre_tela("titulo", {"tem": tem_noite, "venceu": venceu, "recorde": recorde, "onde": onde, "fases": fases}); _hud.ligado = false; _hud.esquece()
func historia(texto: String) -> void: _abre_tela("historia", {"texto": texto}); _revela = 0.0
## só legendas e avisos, sem mira nem barras (cenas)
var cinema := false
func hud() -> void: cinema = false; _fecha_tela(); _hud.ligado = true
func quadro(d: Dictionary, _dt: float) -> void: _hud.recebe(d)
func aviso(texto: String, sub := "", s := 3.0) -> void: _hud.aviso(texto, sub, s)
## tira da tela avisos, dica e fila (começo de cena)
func limpa_recados() -> void: _hud.limpa_recados()
func legenda(texto: String, s := 4.0) -> void: _hud.legenda(texto, s)
func dica(texto: String, s := 6.0) -> void: _hud.dica(texto, s)
func dano(dir_tela: Vector2) -> void: _hud.dano(dir_tela)
func melhorias(opcoes_dadas: Array) -> void:
	_abre_tela("melhorias", {"op": opcoes_dadas}); _escolhida = -1; _faz_cartas(opcoes_dadas); _foca(mini(1, opcoes_dadas.size() - 1), true)
## d: {ambar, viagem, muda: {nome, desc, tecla} ou {}, ramos: [{id, nome, icone, nivel, paga, prox: {nome, desc, custo} ou {}}]}
func evolucao(d: Dictionary) -> void:
	_abre_tela("evolucao", d); _hud.legenda("", 0.0); _escolhida = -1; _faz_cartas(d.ramos); _guarda_foco = 0; var f := 4
	for i in 4: if d.ramos[i].paga and f == 4: f = i
	_foca(f, true)
func evolucao_nova(d: Dictionary) -> void: _args = d; _pulso = 1.0
## a árvore dos golpes especiais: a outra página da evolução. d.golpes: [{id, nome, desc, corpo, custo, tem, livre, paga, ativo, nivel, vias: [{...}, {...}]}]
func golpes(d: Dictionary) -> void:
	_abre_tela("golpes", d); _hud.legenda("", 0.0); var f := 0
	for i in 4: if d.golpes[i].ativo: f = i; break
	_foca(f, true)
func evolucao_viagem() -> bool: return _args.get("viagem", false)
var _pulso := 0.0
func legenda_atual() -> String: return _hud._leg.get("texto", "")
func morte(frase: String, pode_continuar: bool) -> void: _abre_tela("morte", {"frase": frase, "pode": pode_continuar})
func final(dados: Dictionary) -> void: _abre_tela("final", dados); _hud.ligado = false; _hud.esquece()
func creditos() -> void: _abre_tela("creditos", {}); _hud.ligado = false
func opcoes(volta: String) -> void: _volta_op = volta; _abre_tela("opcoes", {}); _foca(1, true)
func pausa() -> void: _abre_tela("pausa", {})
func foto_modo(ligado: bool) -> void:
	if ligado: _abre_tela("foto", {}); _foca(1, true)
	elif _tela == "foto": _fecha_tela()
func foto_salva(caminho: String) -> void: _salva = ProjectSettings.globalize_path(caminho); _salva_t = 6.0
func limpar() -> void: _fecha_tela(); _hud.ligado = false; _hud.esquece(); _salva_t = 0.0
func ocupada() -> bool: return _tela != ""
## 0 teclado e mouse, 1 controle, 2 controle de PlayStation.
func aparelho() -> int: return _controle

func ajustar() -> void:
	var w := get_window()
	if w != null and w == get_viewport(): # em janela pequena as letras crescem um pouco para continuar legíveis
		var e := minf(w.size.x / 1920.0, w.size.y / 1080.0); var f := snappedf(clampf(0.625 / maxf(e, 0.05), 1.0, 1.35), 0.01)
		if absf(w.content_scale_factor - f) > 0.005: w.content_scale_factor = f
	if _tela != "": _dispoe(); if _foco < _itens.size() and _tela != "titulo": _luz.pousa(_itens[_foco].luz, true)

func _abre_tela(n: String, args: Dictionary) -> void:
	_tela = n; _args = args; _t = 0.0; _confirma = ""; _captura = ""; _foco = 0; _travado = false; _fila.clear(); _segura = -1.0; _arrasta = -1; _ver = 0.0; _limpa_cartas(); _salva_t = 0.0 if n != "foto" else _salva_t
	_lente_quer = 1.0 if n in ["pausa", "opcoes", "melhorias", "evolucao", "golpes"] else 0.0; var escuro := {"golpes": 0.66, "pausa": 0.42, "opcoes": 0.55, "melhorias": 0.50, "evolucao": 0.60}; _m_lente.set_shader_parameter("escuro", escuro.get(n, 0.4)); _m_lente.set_shader_parameter("lados", Vector4(0.55, 0, 0, 0) if n in ["pausa", "opcoes"] else Vector4.ZERO)
	var p := {"titulo": [Vector4(0.86, 0, 0, 0.30), 0.10, 0.0, 0.80, 0.70], "historia": [Vector4.ZERO, 0.18, 0.55, 0.62, 0.6], "morte": [Vector4.ZERO, 0.62, 0.30, 0.62, 0.7], "final": [Vector4(0.96, 0, 0, 0), 0.12, 0.0, 0.80, 0.0], "creditos": [Vector4.ZERO, 0.74, 0.0, 0.62, 0.4], "foto": [Vector4(0, 0, 0, 0.0), 0.0, 0.0, 0.5, 0.0]}.get(n, []) as Array
	_pen.set_meta("quer", not p.is_empty())
	if not p.is_empty():
		_m_pen.set_shader_parameter("lados", p[0]); _m_pen.set_shader_parameter("tudo", p[1]); _m_pen.set_shader_parameter("centro", p[2]); _m_pen.set_shader_parameter("alcance", p[3]); _m_pen.set_shader_parameter("vinheta", p[4])
		_m_pen.set_shader_parameter("cor", Vector3(0.985, 0.895, 0.735) if n == "final" else (Vector3(0.020, 0.012, 0.010) if n == "morte" else Vector3(0.010, 0.033, 0.030))); _pen_v = 0.0
	_luz.forca_alvo = 0.0 if n in ["historia", "final", "creditos"] else 1.0; _luz.tamanho = 300.0 if n in ["foto", "opcoes"] else 420.0; _pingo.forca_alvo = 1.0 if n == "titulo" else 0.0; _pingo.tamanho = 700.0
	_mt.set_shader_parameter("abre", Vector4.ZERO); _mt.set_shader_parameter("ambiente", 1.0 if n in ["final", "historia", "creditos", "foto"] else 0.84); _dispoe()
	if n == "titulo": _luz.pousa(_ponto_i(), true); _pingo.pousa(_ponto_i(), true)
	elif not _itens.is_empty(): _luz.pousa(_itens[0].luz, true)
func _fecha_tela() -> void:
	if _sujo >= 0: _aplica()
	_tela = ""; _itens.clear(); _travado = false; _fila.clear(); _lente_quer = 0.0; _pen.set_meta("quer", false); _luz.forca_alvo = 0; _pingo.forca_alvo = 0; _limpa_cartas()

# ---------------------------------------------------------------- medidas
func _tam() -> Vector2: return _raiz.size if _raiz.size.x > 10 else get_viewport().get_visible_rect().size
func _x0() -> float: var s := _tam(); return maxf(96.0, (s.x - s.y * 2.2) / 2 + 150) if s.x > 1500 else 84.0
func _esc() -> float: var s := _tam(); return clampf(minf(s.x / 1600.0, s.y / 1040.0), 0.70, 1.0)
func _corpo_titulo() -> int: return int(250 * _esc())
func _base_titulo() -> Vector2: return Vector2(_x0() - 10 * _esc(), _tam().y * 0.42)
func _ponto_i() -> Vector2: var c := _corpo_titulo(); return _base_titulo() + Vector2(c * PINGO.x, -c * PINGO.y)
const PINGO := Vector2(3.584, 0.672) # centro do pingo do i, em corpos da fonte
func _item(r: Rect2, ok: Callable, luz: Vector2, extra := {}) -> void:
	var d := {"rect": r, "ok": ok, "luz": luz, "f": 0.0}; d.merge(extra, true)
	if _itens.size() < _antes.size(): d.f = _antes[_itens.size()]
	_itens.append(d)
var _antes: Array = []

func _dispoe() -> void:
	_antes = _itens.map(func(i: Dictionary) -> float: return i.f); _itens = []; var s := _tam(); var x := _x0(); var e := _esc()
	match _tela:
		"titulo":
			var l: Array = []
			if _confirma == "fases":
				for i in _args.fases.size(): if _args.fases[i][1]: l.append([_args.fases[i][0], _acao.bind("fase", i)])
				l.append(["Voltar", _acao.bind("desiste")])
			elif _confirma == "nova": l = [["Começar do zero", _acao.bind("nova")], ["Deixar como está", _acao.bind("desiste")]]
			else:
				if _args.tem: l.append(["Continuar", _acao.bind("continuar")])
				l.append(["Nova jornada", _acao.bind("pede_nova" if _args.tem else "nova")])
				if _args.fases.filter(func(x: Array) -> bool: return x[1]).size() > 1: l.append(["Escolher a terra", _acao.bind("pede_fases")])
				if _args.venceu: l.append(["Noite sem fim", _acao.bind("sem_fim")])
				l.append(["A história", _acao.bind("historia")]); l.append(["Opções", _acao.bind("opcoes")]); l.append(["Sair", _acao.bind("sair_jogo")])
			_lista(l, x, _base_titulo().y + (210 if _confirma == "" else 250) * e, (70 if l.size() < 7 else 51) * e, int((46 if l.size() < 7 else 38) * maxf(e, 0.85)))
		"pausa":
			var l: Array = [["Continuar", _acao.bind("voltar")], ["Evoluir", _acao.bind("evoluir")], ["Opções", _acao.bind("opcoes")], ["Modo foto", _acao.bind("foto")], ["Sair para o título", _acao.bind("pede_sair")]]
			if _confirma == "sair": l = [["Sair para o título", _acao.bind("sair_partida")], ["Ficar", _acao.bind("desiste")]]
			_lista(l, x, s.y * 0.5 - 60 * e, 74 * e, int(46 * maxf(e, 0.85)))
		"morte":
			var l: Array = [["Voltar à última flor", _acao.bind("continuar")]] if _args.pode else [["Tentar de novo", _acao.bind("sem_fim" if _sem_fim else "nova")]]
			l.append(["Sair para o título", _acao.bind("titulo")]); _lista(l, s.x / 2, s.y * 0.60, 78 * e, 44, true)
		"melhorias":
			var n: int = _args.op.size(); var passo := minf(470 * e, (s.x - 120) / maxf(n, 1)); var cy := s.y * 0.43; var h := 460 * e
			for i in n: var cx := s.x / 2 + (i - (n - 1) / 2.0) * passo; _item(Rect2(cx - passo / 2 + 8, cy - h / 2 - 20, passo - 16, h + 330 * e), _acao.bind("carta", i), Vector2(cx + 118 * e, cy - h * 0.50), {"c": Vector2(cx, cy), "h": h, "p": passo})
		"evolucao":
			var passo := minf(420 * e, (s.x - 100) / 4.0); var cy := s.y * 0.338; var h := 290 * e
			for i in 4: var cx := s.x / 2 + (i - 1.5) * passo; _item(Rect2(cx - passo / 2 + 6, cy - h / 2 - 30, passo - 12, h + 296 * e), _acao.bind("compra", i), Vector2(cx + 88 * e, cy - h * 0.50), {"c": Vector2(cx, cy), "h": h, "p": passo})
			var tx := "Seguir viagem" if _args.get("viagem", false) else "Voltar ao voo"; var w := A.TITULO.get_string_size(tx, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x; var tg := "Golpes especiais"; var wg := A.TITULO.get_string_size(tg, HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x; var dois: bool = _args.has("golpes"); var xs := s.x / 2 - (w + wg + 150) / 2 if dois else s.x / 2 - w / 2; _item(Rect2(xs - 60, s.y - 108, w + 120, 84), _acao.bind("fecha_evolucao"), Vector2(xs - 34, s.y - 66), {"t": tx, "x": xs, "y": s.y - 66.0, "corpo": 46})
			if _args.ramos[0].has("estilo"): for i in 4: var cx := s.x / 2 + (i - 1.5) * passo; var ye := s.y - 270 * e; _item(Rect2(cx - passo / 2 + 10, ye, passo - 20, 168 * e), _acao.bind("estilo", i), Vector2(cx, ye + 6), {"y": ye, "cx": cx, "p": passo})
			if dois and _itens.size() > 8: var xg := xs + w + 150; _item(Rect2(xg - 60, s.y - 108, wg + 120, 84), _acao.bind("golpes"), Vector2(xg - 34, s.y - 66), {"t": tg, "x": xg, "y": s.y - 66.0, "corpo": 46})
		"golpes": # 0 a 3 os golpes, 4 a 11 os caminhos, 12 voltar
			var passo := minf(430 * e, (s.x - 100) / 4.0)
			for i in 4: var c := Vector2(s.x / 2 + (i - 1.5) * passo, s.y * 0.535); var r := 58.0 * e; _item(Rect2(c - Vector2.ONE * (r + 16), Vector2.ONE * (r + 16) * 2), _acao.bind("golpe", i), c, {"c": c, "r": r})
			for i in 8: var c := Vector2(s.x / 2 + (floori(i / 2.0) - 1.5) * passo + (-0.235 if i % 2 == 0 else 0.235) * passo, s.y * 0.285); var r := 46.0 * e; _item(Rect2(c - Vector2.ONE * (r + 18), Vector2.ONE * (r + 18) * 2), _acao.bind("golpe", 4 + i), c, {"c": c, "r": r})
			var w := A.TITULO.get_string_size("Voltar", HORIZONTAL_ALIGNMENT_LEFT, -1, 46).x; _item(Rect2(s.x / 2 - w / 2 - 60, s.y - 100, w + 120, 80), _acao.bind("volta_golpes"), Vector2(s.x / 2 - w / 2 - 34, s.y - 60), {"t": "Voltar", "x": s.x / 2 - w / 2, "y": s.y - 60.0, "corpo": 46})
		"foto":
			var l: Array = [["Full HD", 1920], ["4K", 3840], ["8K", 7680], ["Fechar", 0]]; var w := 0.0; var ls: Array = []
			for i: Array in l: var u := A.TITULO.get_string_size(i[0], HORIZONTAL_ALIGNMENT_LEFT, -1, 40).x; ls.append(u); w += u
			var px := s.x / 2 - (w + 90 * 3) / 2
			for i in 4: _item(Rect2(px - 30, s.y - 172, ls[i] + 60, 66), _acao.bind("foto_%d" % l[i][1]), Vector2(px + ls[i] / 2, s.y - 98), {"t": l[i][0], "x": px, "y": s.y - 140}); px += ls[i] + 90
		"opcoes":
			var y := 250 * e; _item(Rect2(x, y - 34, 900, 66), Callable(), Vector2(x, y + 34), {"abas": true, "y": y}); var l := _linhas_op(); var py := y + 116 * e; var cc := 430.0 if s.x > 1500 else 400.0
			var pl := (90.0 if l.size() < 6 else 74.0) * e # lista comprida aperta um pouco, para a explicação caber embaixo
			if _aba == 3: for i in 15: var g := _lugar_tecla(i); var p: Vector2 = g[0]; _item(Rect2(p.x - 16, p.y - g[2] * 0.5, g[1] - 24, g[2]), Callable(), p - Vector2(32, 0), {"y": p.y})
			for i in l.size(): _item(Rect2(x - 20, py + i * pl - pl * 0.47, 1120, pl * 0.93), Callable(), Vector2(x - 32, py + i * pl), {"op": l[i], "y": py + i * pl, "cx": x + cc})
	_foco = clampi(_foco, 0, maxi(_itens.size() - 1, 0))
func _lista(l: Array, x: float, y: float, passo: float, corpo: int, centro := false) -> void:
	for i in l.size():
		var w := A.TITULO.get_string_size(l[i][0], HORIZONTAL_ALIGNMENT_LEFT, -1, corpo).x; var xx := x - w / 2 if centro else x; var yy := y + i * passo
		_item(Rect2(xx - 60, yy - passo / 2, w + 160, passo), l[i][1], Vector2(xx - 30, yy), {"t": l[i][0], "x": xx, "y": yy, "corpo": corpo})

func _linhas_op() -> Array:
	match _aba:
		0: return [
			{"n": "Dificuldade", "k": "dificuldade", "v": [0, 1, 2], "p": ["Vaga-lume", "Cavaleiro", "Lenda"], "x": ["Para passear pelas terras e ver a história.", "A jornada do jeito que foi pensada.", "Os inimigos batem forte e perdoam pouco."]},
			{"n": "Menos aflição", "k": "aracno", "v": [false, true], "p": ["Não", "Sim"], "x": ["A lacraia e as aranhas aparecem como elas são, com todas as pernas.", "Troca a lacraia por um embuá de musgo e as aranhas por lanternas de seda, mais mansas de ver. Vale a partir do próximo Continuar."]},
			{"n": "Mapa no canto", "k": "minimapa", "v": [false, true], "p": ["Não", "Sim"], "x": ["A tela fica limpa: você se guia pelas luzes.", "Um mapa pequeno mostra as flores, o santuário e quem está por perto."]},
			{"n": "Sensibilidade", "k": "sensibilidade", "de": 0.2, "ate": 3.0, "passo": 0.1, "f": "x", "x": ["O quanto a câmera gira com o mouse e com o analógico."]},
			{"n": "Inverter olhar", "k": "inverter_y", "v": [false, true], "p": ["Não", "Sim"], "x": ["Empurrar para a frente olha para cima.", "Empurrar para a frente olha para baixo, como num avião."]},
			{"n": "Vibração", "k": "vibracao", "v": [false, true], "p": ["Não", "Sim"], "x": ["O controle fica quieto.", "O controle vibra nas pancadas, no clarão e na investida."]}]
		1: return [
			{"n": "Qualidade", "k": "qualidade", "v": [0, 1, 2], "p": ["Leve", "Alta", "Ultra"], "x": ["Menos folhas e sombras. Para placas mais antigas.", "O equilíbrio entre beleza e fluidez. Boa para jogar em 1080p.", "A mata inteira, com tudo ligado. Para placas fortes e telas 4K."]},
			{"n": "Brilho", "k": "brilho", "de": 0.7, "ate": 1.6, "passo": 0.05, "f": "%", "x": ["O herói deve se destacar do escuro, e o fundo da mata deve quase sumir."]},
			{"n": "Resolução", "k": "escala", "de": 0.5, "ate": 1.0, "passo": 0.05, "f": "%", "x": ["Abaixo de 100% o jogo roda mais solto e a imagem perde nitidez. As letras não mudam."]},
			{"n": "Tela cheia", "k": "tela_cheia", "v": [false, true], "p": ["Não", "Sim"], "x": ["O jogo fica numa janela.", "O jogo ocupa a tela toda."]},
			{"n": "Sincronia vertical", "k": "sincronia", "v": [false, true], "p": ["Não", "Sim"], "x": ["Resposta mais rápida. A imagem pode rasgar em movimento.", "A imagem não rasga."]},
			{"n": "Limite de quadros", "k": "limite", "v": [0, 30, 60, 120], "p": ["Livre", "30", "60", "120"], "x": ["Quantos a placa der.", "Firme em 30: bom para placa que não segura 60.", "Firme em 60: menos calor e menos barulho.", "Para monitores rápidos."]},
			{"n": "Tremor de câmera", "k": "tremor", "v": [false, true], "p": ["Não", "Sim"], "x": ["A câmera fica firme, mesmo nas pancadas.", "A câmera treme nas pancadas e quando o Urutau grita."]}]
		2: return [
			{"n": "Música", "k": "musica", "de": 0.0, "ate": 1.0, "passo": 0.05, "f": "%", "x": ["O volume da trilha."]},
			{"n": "Efeitos", "k": "efeitos", "de": 0.0, "ate": 1.0, "passo": 0.05, "f": "%", "x": ["O volume da mata, das asas e do combate."]},
			{"n": "Narração", "k": "narracao", "de": 0.0, "ate": 1.0, "passo": 0.05, "f": "%", "x": ["O volume de quem conta a história. As legendas aparecem sempre."]}]
	return []

# ---------------------------------------------------------------- ações
func _acao(q: String, i := -1) -> void:
	match q:
		"nova": _solta(func() -> void: _sem_fim = false; nova_noite.emit())
		"continuar": _solta(func() -> void: _sem_fim = false; continuar_noite.emit())
		"sem_fim": _solta(func() -> void: _sem_fim = true; noite_sem_fim.emit())
		"pede_nova": _confirma = "nova"; _foco = 1; _dispoe(); _pousa(); toque.emit("aceita")
		"pede_fases": _confirma = "fases"; _foco = 0; _dispoe(); _pousa(); toque.emit("aceita")
		"fase": _solta(escolheu_fase.emit.bind(i))
		"pede_sair": _confirma = "sair"; _foco = 1; _dispoe(); _pousa(); toque.emit("aceita")
		"desiste": var f := (1 if _tela == "titulo" else 4); _confirma = ""; _dispoe(); _foco = f; _pousa(); toque.emit("volta")
		"voltar": _solta(voltar.emit, "volta")
		"carta": _escolhida = i; _solta(escolheu.emit.bind(i), "aceita", 0.42)
		"compra": _solta(comprou.emit.bind(_args.ramos[i].id), "muda", 0.03)
		"estilo": _solta(comprou.emit.bind("estilo:" + String(_args.ramos[i].id)), "muda", 0.03)
		"golpe": _solta(comprou.emit.bind("golpe:" + String(_no_golpe(i).id)), "muda", 0.03)
		"golpes": _solta(golpes.bind(_args), "muda", 0.03)
		"volta_golpes": _solta(evolucao.bind(_args), "volta", 0.03)
		"fecha_evolucao": _solta(fechou_evolucao.emit, "volta")
		"foto_0": _solta(voltar.emit, "volta")
		"foto_1920", "foto_3840", "foto_7680": _salva_t = 0.0; _solta(tirar_foto.emit.bind(int(q.substr(5))))
		_: _solta(ir.emit.bind(q))
## Emite daqui a pouco: assim o mesmo aperto de tecla não vira também um tiro ou uma nova pausa.
func _solta(c: Callable, som := "aceita", espera := 0.09) -> void: _travado = true; _fila = [[espera, Engine.get_process_frames() + 3, c]]; toque.emit(som)
## a tela aberta não aceita nada por `s` segundos: quem vinha apertando botão na marca não escolhe sem ver o menu
func aguarda(s: float) -> void: _travado = true; _fila = [[s, 0, func() -> void: pass]]
func _pousa() -> void: if _foco < _itens.size(): _luz.pousa(_itens[_foco].luz)
func _foca(i: int, ja := false) -> void:
	if _itens.is_empty(): return
	i = clampi(i, 0, _itens.size() - 1)
	if i != _foco and not ja: toque.emit("foco")
	_foco = i; _luz.pousa(_itens[i].luz, ja)
func _recua() -> void:
	match _tela:
		"titulo": if _confirma != "": _acao("desiste")
		"pausa": _acao("desiste" if _confirma != "" else "voltar")
		"foto": _acao("foto_0")
		"evolucao": _acao("fecha_evolucao")
		"golpes": _acao("volta_golpes")
		"opcoes":
			if _sujo >= 0: _aplica()
			if _volta_op == "pausa": toque.emit("volta"); pausa(); _foca(1, true)
			else: _solta(ir.emit.bind(_volta_op), "volta")
func _aceita() -> void:
	if _tela in ["final", "creditos"]:
		if _t > 1.2: _solta(avancar.emit)
	elif _tela == "opcoes": _lado(1, true)
	elif _foco < _itens.size() and _itens[_foco].ok.is_valid(): _itens[_foco].ok.call()
var _guarda_foco := 1
func _no_golpe(i: int) -> Dictionary: return _args.golpes[i] if i < 4 else _args.golpes[floori((i - 4) / 2.0)].vias[(i - 4) % 2]
func _direcao(d: Vector2i) -> void:
	if _itens.is_empty() or _tela == "historia": return
	if _tela == "evolucao":
		var tem := _itens.size() > 8; var lin := 0 if _foco < 4 else (2 if _foco == 4 else 1) # cartas, estilos, sair
		if _foco == 9 or _foco == 4 and d.x != 0 and _itens.size() > 9: _foca((4 if _foco == 9 else 9) if d.x != 0 else (5 + _guarda_foco if d.y < 0 else _foco)); return
		if d.y != 0:
			lin = clampi(lin + d.y, 0, 2); if lin == 1 and not tem: lin = clampi(lin + d.y, 0, 2)
		elif lin != 2: _guarda_foco = wrapi(_guarda_foco + d.x, 0, 4)
		if d.y != 0 and _foco != 4: _guarda_foco = _foco % 5
		_foca([_guarda_foco, 5 + _guarda_foco, 4][lin])
		return
	if _tela == "golpes":
		var era := _foco
		if d.x != 0 and era < 12:
			_foca(wrapi(era + d.x, 0, 4) if era < 4 else 4 + wrapi(era - 4 + d.x, 0, 8))
		elif d.y < 0 and era == 12:
			_foca(_guarda_foco)
		elif d.y < 0 and era < 4:
			_foca(4 + era * 2)
		elif d.y > 0 and era < 4:
			_guarda_foco = era; _foca(12)
		elif d.y > 0 and era < 12:
			_foca(floori((era - 4) / 2.0))
		return
	var deitado := _tela in ["melhorias", "foto"]
	if deitado:
		if d.x != 0: _foca(wrapi(_foco + d.x, 0, _itens.size()))
	elif d.y != 0: _foca(wrapi(_foco + d.y, 0, _itens.size()))
	elif _tela == "opcoes": _lado(d.x)
func _muda_aba(a: int) -> void: _captura = ""; _aba = wrapi(a, 0, 4); var f := mini(_foco, 1); _itens.clear(); _dispoe(); _foca(f); _posa_aba(); toque.emit("muda")
func _posa_aba() -> void: if _tela == "opcoes" and _foco == 0 and not _itens.is_empty(): var r := _rets_abas(); _itens[0].luz = Vector2(r[_aba].get_center().x, _itens[0].y + 38); _luz.pousa(_itens[0].luz)
func _lado(d: int, gira := false) -> void:
	if _foco == 0: if not gira: _muda_aba(_aba + d)
	if _foco == 0: return
	if _aba == 3:
		if gira: _troca_ou_padrao()
		else: _pula_coluna(d)
		return
	var o: Dictionary = _itens[_foco].op
	if o.has("v"):
		var i := _indice(o); var n := wrapi(i + d, 0, o.v.size()) if gira else clampi(i + d, 0, o.v.size() - 1)
		if n != i: _poe(o.k, o.v[n], 0.0)
	elif not gira: _poe(o.k, clampf(snappedf(float(Dados.opcoes.get(o.k, o.ate)) + d * o.passo, o.passo), o.de, o.ate), 0.18)
func _indice(o: Dictionary) -> int:
	var v: Variant = Dados.opcoes.get(o.k, o.v[0])
	for i in o.v.size(): if float(int(o.v[i])) == float(int(v)): return i
	return 0
func _poe(k: String, v: Variant, espera: float) -> void:
	if Dados.opcoes.get(k) == v and typeof(Dados.opcoes.get(k)) == typeof(v): return
	Dados.opcoes[k] = v; toque.emit("muda"); Som.volumes(); _sujo = espera
	if espera <= 0: _aplica()
func _aplica() -> void: _sujo = -1.0; Dados.gravar(Dados.caminho_opcoes, Dados.opcoes); Som.volumes(); mudou_opcoes.emit()

# ---------------------------------------------------------------- entrada
func _input(ev: InputEvent) -> void:
	var c := _controle
	if ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.5): var nj := Input.get_joy_name(ev.device).to_lower(); c = 2 if nj.contains("ps") or nj.contains("dual") or nj.contains("sony") or nj.contains("playstation") else 1
	elif ev is InputEventKey or ev is InputEventMouseButton or (ev is InputEventMouseMotion and ev.relative.length() > 3.0): c = 0
	if c != _controle: _controle = c; _hud.controle = c
	if c == 0: Dados.pad = -1
	elif ev is InputEventJoypadButton or (ev is InputEventJoypadMotion and absf(ev.axis_value) > 0.5): Dados.pad = ev.device
	if _tela == "" : return
	if _captura != "": _escuta(ev); return
	if ev is InputEventJoypadMotion:
		if ev.axis == JOY_AXIS_LEFT_X: _vara.x = ev.axis_value
		elif ev.axis == JOY_AXIS_LEFT_Y: _vara.y = ev.axis_value
		return
	if _tela == "historia": _entra_historia(ev); return
	if _travado or _t < 0.16: return
	if ev is InputEventMouse: _entra_rato(ev); return
	var foto := _tela == "foto"; var usou := true
	if ev is InputEventKey and ev.pressed:
		var k: int = ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode
		if k in [KEY_LEFT, KEY_A] and not foto: _direcao(Vector2i(-1, 0))
		elif k in [KEY_RIGHT, KEY_D] and not foto: _direcao(Vector2i(1, 0))
		elif k in [KEY_UP, KEY_W] and not foto: _direcao(Vector2i(0, -1))
		elif k in [KEY_DOWN, KEY_S] and not foto: _direcao(Vector2i(0, 1))
		elif ev.echo: pass
		elif k in [KEY_ENTER, KEY_KP_ENTER] or (k == KEY_SPACE and not foto): _aceita()
		elif k in [KEY_ESCAPE, KEY_BACKSPACE] or (k in [KEY_TAB, KEY_T] or ev.is_action("evoluir")) and _tela in ["evolucao", "golpes"]: _recua()
		elif k in [KEY_Q, KEY_E] and (foto or _tela in ["opcoes", "evolucao", "golpes"]): _ombro(-1 if k == KEY_Q else 1)
		elif k >= KEY_1 and k <= KEY_4 and _tela in ["melhorias", "foto", "evolucao"]: _numero(k - KEY_1)
		elif k >= KEY_KP_1 and k <= KEY_KP_4 and _tela in ["melhorias", "foto"]: _numero(k - KEY_KP_1)
		else: usou = false
	elif ev is InputEventJoypadButton and ev.pressed:
		match ev.button_index:
			JOY_BUTTON_DPAD_LEFT: _direcao(Vector2i(-1, 0))
			JOY_BUTTON_DPAD_RIGHT: _direcao(Vector2i(1, 0))
			JOY_BUTTON_DPAD_UP: _direcao(Vector2i(0, -1))
			JOY_BUTTON_DPAD_DOWN: _direcao(Vector2i(0, 1))
			JOY_BUTTON_A: _aceita()
			JOY_BUTTON_B: _recua()
			JOY_BUTTON_START: _recua() if _tela == "pausa" else _aceita()
			JOY_BUTTON_LEFT_SHOULDER: _ombro(-1)
			JOY_BUTTON_RIGHT_SHOULDER: _ombro(1)
			_: usou = false
	else: usou = false
	if usou: get_viewport().set_input_as_handled()
func _ombro(d: int) -> void:
	if _tela == "opcoes": _muda_aba(_aba + d)
	elif _tela == "foto": _foca(wrapi(_foco + d, 0, _itens.size()))
	elif _tela == "evolucao" and _args.has("golpes"): _acao("golpes")
	elif _tela == "golpes": _acao("volta_golpes")
func _numero(i: int) -> void: if i < _itens.size(): _foca(i); _itens[i].ok.call()
func _entra_historia(ev: InputEvent) -> void:
	var sim: bool = (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventKey and ev.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER, KEY_ESCAPE]) or (ev is InputEventJoypadButton and ev.button_index in [JOY_BUTTON_A, JOY_BUTTON_START])
	if not sim or ev.is_echo(): return
	get_viewport().set_input_as_handled()
	if not ev.is_pressed(): _segura = -1.0; return
	if _travado or _t < 0.25: return
	_segura = 0.0
	if _revela < 1.0: _revela = 1.0
	else: _solta(avancar.emit)
func _entra_rato(ev: InputEventMouse) -> void:
	var p: Vector2 = ev.position; var em := -1
	for i in _itens.size(): if _itens[i].rect.has_point(p): em = i
	if ev is InputEventMouseMotion:
		if _arrasta >= 0: _puxa(p)
		elif em >= 0 and em != _foco and ev.relative.length() > 0.0: _foca(em); _posa_aba()
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if not ev.pressed: _arrasta = -1; return
		if _tela in ["final", "creditos"]: _aceita(); get_viewport().set_input_as_handled(); return
		if em < 0: if _tela == "opcoes" and _ret_voltar().has_point(p): _recua()
		if em < 0: return
		get_viewport().set_input_as_handled(); _foca(em)
		if _tela != "opcoes": _aceita(); return
		if em == 0:
			var r := _rets_abas()
			for i in 4: if r[i].has_point(p) and i != _aba: _muda_aba(i); return
			return
		if _aba == 3: _aceita(); return
		var o: Dictionary = _itens[em].op
		if o.has("v"):
			var r := _rets_palavras(_itens[em])
			for i in r.size():
				if r[i].has_point(p): _poe(o.k, o.v[i], 0.0); return
		else: _arrasta = em; _puxa(p)
	elif ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_RIGHT: _recua()
func _puxa(p: Vector2) -> void: var it: Dictionary = _itens[_arrasta]; var o: Dictionary = it.op; _poe(o.k, clampf(snappedf(lerpf(o.de, o.ate, clampf((p.x - it.cx) / FIO, 0, 1)), o.passo), o.de, o.ate), 0.18)

# ---------------------------------------------------------------- a cada quadro
func _process(_dt: float) -> void:
	var agora := Time.get_ticks_usec(); var dt := clampf((agora - _ultimo) / 1e6, 0.0, 0.1); _ultimo = agora; passo(dt)
## Separado do _process para os testes poderem andar no tempo.
func passo(dt: float) -> void:
	_pulso = maxf(0.0, _pulso - dt * 1.6); _t += dt; _ver = move_toward(_ver, 1.0 if _tela != "" else 0.0, dt * (3.4 if _tela != "" else 7.0)); _salva_t = maxf(_salva_t - dt, 0)
	for f: Array in _fila.duplicate(): f[0] -= dt; if f[0] <= 0 and Engine.get_process_frames() >= f[1]: _fila.erase(f); _travado = false; f[2].call()
	if _sujo >= 0: _sujo -= dt; if _sujo < 0: _aplica()
	_lente_v = move_toward(_lente_v, _lente_quer, dt * 4.0); _lente.visible = _lente_v > 0.005; _m_lente.set_shader_parameter("foco", smoothstep(0, 1, _lente_v))
	_pen_v = move_toward(_pen_v, 1.0 if _pen.get_meta("quer", false) else 0.0, dt * (1.6 if _tela in ["final", "morte"] else 3.5)); _pen.visible = _pen_v > 0.005; _m_pen.set_shader_parameter("ver", smoothstep(0, 1, _pen_v))
	_hud.controle = _controle; _hud.passo(dt, _tela == "" and not cinema, _tela in ["", "historia"])
	# analógico com repetição
	var v := Vector2i(int(signf(_vara.x)) if absf(_vara.x) > 0.55 else 0, int(signf(_vara.y)) if absf(_vara.y) > 0.55 else 0); if v.y != 0: v.x = 0
	if v == Vector2i.ZERO: _vara_t = 0.0
	elif _tela not in ["", "foto", "historia"] and not _travado and _t > 0.16:
		if _vara_t <= 0: _direcao(v); _vara_t = 0.40 if _vara_t == 0.0 else 0.13
		_vara_t -= dt; if _vara_t == 0.0: _vara_t = -0.001
	if _tela == "historia":
		_revela = minf(_revela + dt / 1.9, 1.0)
		if _segura >= 0 and not _travado: _segura += dt; if _segura > 0.75: _segura = -1.0; _solta(avancar.emit)
	if _tela == "titulo" and _t > 0.8 and _t - dt <= 0.8: _pousa()
	for i in _itens.size(): _itens[i].f = move_toward(_itens[i].f, 1.0 if i == _foco and (_tela != "titulo" or _t > 0.8) else 0.0, dt * 6.0)
	if _tela == "titulo": _pingo.pousa(_ponto_i(), true)
	_luz.passo(dt); _pingo.passo(dt); _polen.visible = _luz.forca > 0.03; _polen.luz = _luz.pos; _polen.forca = _luz.forca; if _polen.visible: _polen.passo(dt)
	var l := _luz.ponto(); var q := _pingo.ponto(); var rl: float = {"opcoes": 460.0, "melhorias": 1.0, "evolucao": 1.0, "golpes": 1.0, "morte": 420.0, "foto": 190.0}.get(_tela, 330.0); _mt.set_shader_parameter("luz_a", Vector4(l.x, l.y, rl, _luz.forca)); _mt.set_shader_parameter("luz_b", Vector4(q.x, q.y, 560 * _esc(), _pingo.forca * 0.95))
	if _tela == "historia": var s := _tam(); _mt.set_shader_parameter("abre", Vector4(s.x / 2, s.y * 0.46, 420 + smoothstep(0, 1, _revela) * (s.x * 0.62 + 100) - 380 * (1.0 - _revela), 1))
	_passo_cartas(dt); _folha.modulate.a = smoothstep(0, 1, _ver) if _tela != "" else _ver; _folha.queue_redraw()

# ---------------------------------------------------------------- cartas
func _limpa_cartas() -> void:
	for c: Dictionary in _cartas: for n: Node in [c.e, c.a1, c.a2]: n.queue_free()
	_cartas.clear()
func _faz_cartas(op: Array) -> void:
	var n := op.size()
	for i in n:
		var c := {"f": 0.0, "v": 0.0}
		for k: String in ["a1", "a2"]: var r := ColorRect.new(); r.material = _mat("asa"); r.mouse_filter = Control.MOUSE_FILTER_IGNORE; _cartas_no.add_child(r); c[k] = r
		var e := ColorRect.new(); var m := _mat("elitro"); e.material = m; e.mouse_filter = Control.MOUSE_FILTER_IGNORE; _cartas_no.add_child(e); c.e = e; var ic := maxi(A.GRAVADOS.find(String(op[i].get("icone", "lanterna"))), 0)
		m.set_shader_parameter("icones", A.ICONES_SDF); m.set_shader_parameter("celula", Vector2(ic % 6, floori(ic / 6.0))); m.set_shader_parameter("lado", 0.0 if n == 1 else signf(i - (n - 1) / 2.0)); m.set_shader_parameter("matiz", [0.0, 0.10, -0.12][i % 3]); m.set_shader_parameter("semente", i * 13.7); _cartas.append(c)
	for c: Dictionary in _cartas: _cartas_no.move_child(c.e, -1)
func _passo_cartas(dt: float) -> void:
	for i in _cartas.size():
		if i >= _itens.size() or not _itens[i].has("h"): return
		var c: Dictionary = _cartas[i]; var it: Dictionary = _itens[i]; c.v = move_toward(c.v, (1.0 if _escolhida < 0 or _escolhida == i else 0.25) if _t > i * 0.09 else 0.0, dt * 3.6); c.f = lerpf(c.f, 1.0 if i == _foco else 0.0, 1.0 - exp(-dt * 9.0))
		var h: float = it.h; var t := Vector2(h * 0.72, h); var f: float = c.f; var cen: Vector2 = it.c + Vector2(0, -14 * f + (1.0 - c.v) * 40); var e: ColorRect = c.e; var m: ShaderMaterial = e.material; var g := (i - (_cartas.size() - 1) / 2.0) * 0.045 * (1.0 - f)
		e.size = t; e.pivot_offset = t / 2; e.position = cen - t / 2; e.scale = Vector2.ONE * (1.0 + 0.055 * f + (0.05 if _escolhida == i else 0.0)); e.rotation = g; var l := (_luz.ponto() - cen).rotated(-g) / (h / 2)
		for u: Array in [["tam", t], ["foco", f], ["luz", l], ["ver", c.v]]: m.set_shader_parameter(u[0], u[1])
		for k in 2: # as asas finas se abrem quando a luz pousa
			var a: ColorRect = c.a1 if k == 0 else c.a2; var ta := Vector2(h * 0.80, h * 0.31); var ld := 1.0 if k == 0 else -1.0; a.size = ta; a.pivot_offset = Vector2(4, ta.y / 2); a.position = cen + Vector2(ld * h * 0.06, -h * 0.27) - a.pivot_offset; var ab := lerpf(1.45, -0.42 + 0.025 * sin(_t * 2.1), smoothstep(0, 1, f)); a.rotation = ab if ld > 0 else PI - ab; a.scale = Vector2(1, ld)
			var ma: ShaderMaterial = a.material; ma.set_shader_parameter("tam", ta); ma.set_shader_parameter("acende", f); ma.set_shader_parameter("ver", c.v * f)

# ---------------------------------------------------------------- desenho
const FIO := 440.0
func _w(t: String, f: Font, s: int) -> float: return f.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
func _esc_txt(t: String, f: Font, s: int, p: Vector2, al: float, c: Color) -> void: _folha.draw_string(f, p - Vector2(_w(t, f, s) * al, 0), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
func _bloco(t: String, f: Font, s: int, p: Vector2, al: float, c: Color, larg: float) -> float: var b := A.compor(t, f, s, larg, _controle); A.pintar(_folha, b, p, al, c, _controle, false, _tela == "foto"); return b.alt
func _rodape(t: String) -> void: var s := _tam(); _bloco(t, A.TEXTO, 26, Vector2(_x0(), s.y - 92), 0, Color(A.MARFIM, 0.8), s.x - 200)
func _ret_voltar() -> Rect2: return Rect2(_x0() - 20, _tam().y - 104, 260, 70)
func _desenha() -> void:
	var s := _tam(); var x := _x0(); var e := _esc(); var M := A.MARFIM
	if _salva_t > 0: _desenha_salva(s)
	match _tela:
		"titulo":
			var c := _corpo_titulo(); var b := _base_titulo(); _folha.draw_string(A.TITULO, b, "Lumeeıro", HORIZONTAL_ALIGNMENT_LEFT, -1, c, M)
			_bloco("Isto apaga a jornada que está guardada. Começar mesmo assim?" if _confirma == "nova" else ("Por onde você quer voar? As melhorias vão junto." if _confirma == "fases" else FRASE_TITULO), A.TEXTO, int(36 * maxf(e, 0.85)), Vector2(x, b.y + 58 * e), 0, Color(M, 0.94), 1100); _desenha_lista()
			if _confirma == "" and _args.tem and _args.onde != "":
				for it: Dictionary in _itens: if it.t == "Continuar": _folha.draw_string(A.TEXTO, Vector2(it.x + _w(it.t, A.TITULO, it.corpo) + 40, it.y + 14), _args.onde, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(M, 0.72))
			if _confirma == "" and _args.venceu and int(_args.recorde) > 0: for it: Dictionary in _itens: if it.t == "Noite sem fim": _folha.draw_string(A.TEXTO, Vector2(it.x + _w(it.t, A.TITULO, it.corpo) + 40, it.y + 14), "recorde: onda %d" % _args.recorde, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(M, 0.72))
		"pausa":
			_folha.draw_string(A.TITULO, Vector2(x - 4, s.y * 0.5 - 170 * e), "Pausa", HORIZONTAL_ALIGNMENT_LEFT, -1, int(104 * e), M)
			if _confirma == "sair": _bloco("Sair agora e voltar ao título?", A.TEXTO, 32, Vector2(x, s.y * 0.5 - 154 * e), 0, Color(M, 0.94), 900)
			_desenha_lista()
		"morte": var b := A.compor(_args.frase, A.TITULO, int(76 * maxf(e, 0.8)), minf(s.x - 180, 1300), _controle); A.pintar(_folha, b, Vector2(s.x / 2, s.y * 0.40 - b.alt / 2), 0.5, M, _controle); _desenha_lista()
		"historia":
			var b := A.compor(_args.texto, A.TITULO, int(58 * maxf(e, 0.8)), minf(s.x - 200, 1240), _controle); A.pintar(_folha, b, Vector2(s.x / 2, s.y * 0.46 - b.alt / 2), 0.5, M, _controle); var h := smoothstep(0.9, 1.0, _revela)
			if h > 0: _bloco("[aceitar] Continuar", A.TEXTO, 28, Vector2(s.x / 2, s.y - 118), 0.5, Color(M, 0.85 * h), 600)
			if _segura > 0.12: var k := clampf((_segura - 0.12) / 0.63, 0, 1); _folha.draw_line(Vector2(s.x / 2 - 110 * k, s.y - 58), Vector2(s.x / 2 + 110 * k, s.y - 58), A.AMBAR, 3.5, true)
		"melhorias": _desenha_cartas(s, e)
		"evolucao": _desenha_evolucao(s, e)
		"golpes": _desenha_golpes(s, e)
		"final": _desenha_final(s, x, e)
		"creditos": _desenha_creditos(s, e)
		"opcoes": _desenha_opcoes(s, x, e)
		"foto":
			A.sombra(_folha, Rect2(_itens[0].rect.position.x, s.y - 226, _itens[3].rect.end.x - _itens[0].rect.position.x, 190), 0.85); _bloco("Foto em qual tamanho?", A.TEXTO, 28, Vector2(s.x / 2, s.y - 228), 0.5, Color(M, 0.9), 900)
			for it: Dictionary in _itens: A.apoia(_folha, A.TITULO, Vector2(it.x, it.y + 14), it.t, 40, 1.0); _folha.draw_string(A.TITULO, Vector2(it.x, it.y + 14), it.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 40, M.lerp(A.AMBAR, it.f * 0.6) if it.f > 0 else Color(M, 0.85))
			_bloco("[aba_e] [aba_d] escolher   [aceitar] fotografar   [fechar] fechar", A.TEXTO, 24, Vector2(s.x / 2, s.y - 76), 0.5, Color(M, 0.8), s.x - 80)
func _desenha_lista() -> void:
	for it: Dictionary in _itens: _folha.draw_string(A.TITULO, Vector2(it.x + 12 * smoothstep(0, 1, it.f), it.y + it.corpo * 0.34), it.t, HORIZONTAL_ALIGNMENT_LEFT, -1, it.corpo, Color(A.MARFIM, lerpf(0.86, 1.0, it.f)))
func _desenha_salva(s: Vector2) -> void:
	var a := clampf(_salva_t / 0.5, 0, 1); var c := _salva; var larg := minf(s.x - 260, 1300)
	while _w(c, A.TEXTO, 26) > larg and c.length() > 24: c = c.substr(0, c.length() / 2 - 3) + "…" + c.substr(c.length() / 2 + 3)
	var y := s.y - 330 if _tela == "foto" else s.y - 150; var w := _w(c, A.TEXTO, 26); A.sombra(_folha, Rect2(s.x / 2 - w / 2, y, w, 76), 0.8 * a); A.apoia(_folha, A.TEXTO, Vector2(s.x / 2 - w / 2, y + 76), c, 26, a); A.icone(_folha, "certo", Vector2(s.x / 2 - _w("Foto salva", A.TITULO, 38) / 2 - 34, y + 22), 26, Color(A.AMBAR, a)); _esc_txt("Foto salva", A.TITULO, 38, Vector2(s.x / 2, y + 34), 0.5, Color(A.MARFIM, a)); _esc_txt(c, A.TEXTO, 26, Vector2(s.x / 2, y + 76), 0.5, Color(A.MARFIM, a))
func _desenha_cartas(s: Vector2, e: float) -> void:
	var maior := 74.0; for i in _itens.size(): maior = maxf(maior, A.compor(_args.op[i].get("desc", ""), A.TEXTO, 27, _itens[i].p - 70, _controle).alt)
	_esc_txt("A flor te oferece uma dádiva", A.TITULO, int(56 * maxf(e, 0.8)), Vector2(s.x / 2, s.y * 0.43 - 230 * e - 124 * e), 0.5, A.MARFIM)
	for i in _itens.size():
		if i >= _cartas.size(): return
		var it: Dictionary = _itens[i]; var o: Dictionary = _args.op[i]; var f: float = _cartas[i].f; var v: float = _cartas[i].v; var y: float = it.c.y + it.h / 2 + 62 * e; var c := A.MARFIM.lerp(A.AMBAR.lerp(A.MARFIM, 0.35), f); c.a = v * lerpf(0.9, 1.0, f)
		_esc_txt(o.get("nome", ""), A.TITULO, int(42 * maxf(e, 0.85)), Vector2(it.c.x, y), 0.5, c); _bloco(o.get("desc", ""), A.TEXTO, 27, Vector2(it.c.x, y + 14 * e), 0.5, Color(A.MARFIM, v * lerpf(0.86, 1.0, f)), it.p - 70)
		var tc := str(i + 1) if _controle == 0 else "aceitar"
		if _controle == 0 or f > 0.5: A.tecla(_folha, tc, Vector2(it.c.x - A.largura_tecla(tc, 26, _controle) / 2, y + 14 * e + maior + 40), 26, _controle, Color(A.MARFIM, v * lerpf(0.7, 1.0, f)), f > 0.5)
func _desenha_evolucao(s: Vector2, e: float) -> void:
	var M := A.MARFIM; var topo: float = s.y * 0.338 - 145 * e; var mu: Dictionary = _args.get("muda", {}); var gr := int(58 * maxf(e, 0.8))
	if mu.is_empty(): _esc_txt("Âmbar vira casca", A.TITULO, gr, Vector2(s.x / 2, topo - 74 * e), 0.5, M)
	else: _esc_txt(mu.nome, A.TITULO, gr, Vector2(s.x / 2, topo - 150 * e), 0.5, M); _bloco(mu.desc, A.TEXTO, 30, Vector2(s.x / 2, topo - 138 * e), 0.5, Color(A.AMBAR.lerp(M, 0.45), 0.98), s.x - 260)
	# o bolso
	var am := str(int(_args.ambar)); var wa := _w(am, A.TITULO, 60); var pa := Vector2(s.x - 92 - wa, 96); A.gota(_folha, pa + Vector2(-34, -20), 46 * (1.0 + 0.18 * _pulso), 1.0); _folha.draw_string(A.TITULO, pa, am, HORIZONTAL_ALIGNMENT_LEFT, -1, 60, M)
	for i in 4:
		if i >= _cartas.size() or i >= _itens.size() or not _itens[i].has("c"): return
		var it: Dictionary = _itens[i]; var r: Dictionary = _args.ramos[i]; var f: float = _cartas[i].f; var v: float = _cartas[i].v; var y: float = it.c.y + it.h / 2 + 52 * e; var cheio: bool = r.prox.is_empty(); var c := M.lerp(A.AMBAR.lerp(M, 0.35), f); c.a = v * lerpf(0.88, 1.0, f)
		_esc_txt(r.nome, A.TITULO, int(42 * maxf(e, 0.85)), Vector2(it.c.x, y), 0.5, c); y += 34 * e
		for k in 4: A.gota(_folha, Vector2(it.c.x + (k - 1.5) * 34 * e, y), 26 * e + (8.0 * _pulso if k == int(r.nivel) - 1 and i == _foco else 0.0), v if k < int(r.nivel) else v * 0.20)
		y += 26 * e
		if cheio: _bloco("Este já chegou ao fim.", A.TEXTO, 26, Vector2(it.c.x, y), 0.5, Color(M, v * 0.75), it.p - 50); continue
		_bloco(r.prox.nome, A.FORTE, 28, Vector2(it.c.x, y), 0.5, Color(M, v), it.p - 40); y += 38; y += _bloco(r.prox.desc, A.TEXTO, 26, Vector2(it.c.x, y), 0.5, Color(M, v * lerpf(0.84, 1.0, f)), it.p - 50) + 26
		if r.get("abre", "") != "": _esc_txt(r.abre, A.FORTE, 25, Vector2(it.c.x, y + 12), 0.5, Color(M, v * 0.62)); continue
		var cu := str(int(r.prox.custo)); var w := _w(cu, A.TITULO, 38); var cc := (A.AMBAR.lerp(M, 0.25) if r.paga else Color(A.BRASA.lightened(0.18), 1.0)); cc.a = v * (1.0 if r.paga else 0.75); A.gota(_folha, Vector2(it.c.x - w / 2 - 14, y + 2), 28, v * (1.0 if r.paga else 0.4)); _folha.draw_string(A.TITULO, Vector2(it.c.x - w / 2 + 10, y + 15), cu, HORIZONTAL_ALIGNMENT_LEFT, -1, 38, cc)
	if _args.get("recado", "") != "": _bloco(_args.recado, A.TEXTO, 28, Vector2(s.x / 2, topo - (66 if mu.is_empty() else 70) * e), 0.5, Color(A.AMBAR.lerp(M, 0.35), 0.98), s.x - 420)
	if _itens.size() > 8: _desenha_estilos(e)
	for k: int in [4, 9]: if _itens.size() > k: var it: Dictionary = _itens[k]; _folha.draw_string(A.TITULO, Vector2(it.x, it.y + 16), it.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color(M.lerp(A.AMBAR, it.f * 0.5), lerpf(0.8, 1.0, it.f)))
## a escolha do estilo, embaixo de cada ramo: fechada até o segundo nível, livre depois, uma acesa de cada vez
func _desenha_estilos(e: float) -> void:
	var M := A.MARFIM
	for i in range(5, mini(9, _itens.size())):
		var it: Dictionary = _itens[i]; var r: Dictionary = _args.ramos[i - 5]; var es: Dictionary = r.estilo; var meu: bool = r.meu; var y: float = it.y; var f: float = it.f; var a := 1.0 if meu else (lerpf(0.72, 1.0, f) if r.livre else 0.40); var c := A.AMBAR.lerp(M, 0.15) if meu else M.lerp(A.AMBAR, 0.35 * f)
		_folha.draw_line(Vector2(it.cx - it.p * 0.36, y), Vector2(it.cx + it.p * 0.36, y), Color(c, 0.75 * a if meu else 0.28 * a), 3.0 if meu else 1.5, true); y += 38 * e
		_esc_txt(es.nome, A.TITULO, int(36 * maxf(e, 0.85)), Vector2(it.cx, y), 0.5, Color(c, a)); y += 16 * e
		var t: String = es.desc if r.livre else "Abre no segundo nível deste ramo."
		if meu and int(r.nivel) >= 4: t = es.mestre
		_bloco(t, A.TEXTO, 23, Vector2(it.cx, y), 0.5, Color(M, 0.92 * a), it.p - 44)
## a árvore: o tronco no meio, um galho por golpe, dois caminhos em cada galho; embaixo, o que o escolhido faz
func _desenha_golpes(s: Vector2, e: float) -> void:
	var M := A.MARFIM; var G := InterfaceGolpes; var a := smoothstep(0.0, 0.35, _t); if _itens.size() < 13: return
	_esc_txt("Golpes especiais", A.TITULO, int(58 * maxf(e, 0.8)), Vector2(s.x / 2, 92 * e), 0.5, M)
	var am := str(int(_args.ambar)); var wa := _w(am, A.TITULO, 60); var pa := Vector2(s.x - 92 - wa, 96); A.gota(_folha, pa + Vector2(-34, -20), 46 * (1.0 + 0.18 * _pulso), 1.0); _folha.draw_string(A.TITULO, pa, am, HORIZONTAL_ALIGNMENT_LEFT, -1, 60, M)
	var pe := Vector2(s.x / 2, s.y * 0.735)
	for k in 7: # as raízes, que se perdem na terra
		var u := (k - 3) / 3.0; var pr := PackedVector2Array(); var cr := PackedColorArray()
		for j in 11: var q := j / 10.0; pr.append(pe + Vector2((u * 26 + u * 190 * q * q + 5 * sin(q * 7 + k)) * e, (-4 + 46 * q * (1.0 - 0.45 * absf(u))) * e)); cr.append(Color(0.24, 0.17, 0.10, 0.9 * (1.0 - q) * a))
		_folha.draw_polyline_colors(pr, cr, (9.0 - 3.5 * absf(u)) * e, true)
	for i: int in [0, 3, 1, 2]:
		var g: Dictionary = _args.golpes[i]; var cor: Color = G.COR[g.id]; var c: Vector2 = _itens[i].c; var base := pe + Vector2((i - 1.5) * 15 * e, 0); G.galho(_folha, base, c, 24 * e, 10 * e, (0.95 if g.ativo else 0.35) if g.tem else 0.0, cor, _t)
		for j in 2: var v: Dictionary = g.vias[j]; G.galho(_folha, c - Vector2(0, _itens[i].r * 0.7), _itens[4 + i * 2 + j].c, 10 * e, 6 * e, (0.95 if v.ativo and g.ativo else 0.30) if v.tem else 0.0, cor, _t + 0.7)
	for i in 12:
		var d := _no_golpe(i); var pai: Dictionary = _args.golpes[i if i < 4 else floori((i - 4) / 2.0)]; var it: Dictionary = _itens[i]; var c: Vector2 = it.c; var r: float = it.r; var vis := d.duplicate(); vis.ativo = d.ativo and pai.ativo; G.no(_folha, vis, pai.id, c, r, it.f, _t, a)
		var claro: float = 1.0 if d.tem else (0.92 if d.livre else 0.50); var yn := c.y + r + 40 * e if i < 4 else c.y - r - 22 * e; var tn := int((34 if i < 4 else 27) * maxf(e, 0.85))
		if i < 4: A.sombra(_folha, Rect2(c.x - 90 * e, yn - 26 * e, 180 * e, 30 * e), 0.55)
		_esc_txt(d.nome, A.TITULO, tn, Vector2(c.x, yn), 0.5, Color(G.COR[pai.id].lerp(M, 0.45) if vis.ativo else M, claro))
		if not d.tem and d.livre: var cu := str(int(d.custo)); var w := _w(cu, A.TITULO, 26); var pc := c + Vector2(r * 0.78, r * 0.72); A.gota(_folha, pc + Vector2(-2, 0), 24, 1.0 if d.paga else 0.45); _folha.draw_string(A.TITULO, pc + Vector2(14, 9), cu, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, A.AMBAR.lerp(M, 0.25) if d.paga else A.BRASA.lightened(0.18))
	if _foco < 12:
		var d := _no_golpe(_foco); var gi := _foco if _foco < 4 else floori((_foco - 4) / 2.0); var pai: Dictionary = _args.golpes[gi]; var ramo: String = _args.ramos.filter(func(x: Dictionary) -> bool: return x.id == Especial.RAMO[pai.id])[0].nome.to_lower(); var ac: bool = d.ativo and pai.ativo; var y := s.y * 0.778; A.sombra(_folha, Rect2(s.x / 2 - 420 * e, y, 840 * e, 130 * e), 0.80)
		y += _bloco(d.desc, A.TEXTO, 30, Vector2(s.x / 2, y), 0.5, M, minf(s.x - 200, 1500)) + 6 * e; if _foco < 4: y += _bloco(d.corpo, A.TEXTO, 26, Vector2(s.x / 2, y), 0.5, Color(G.COR[pai.id].lerp(M, 0.40), 0.95), 900) + 6 * e
		var q: String = "Aceso. Solte com [r] quando a força encher." if ac else String(d.espera) if d.has("espera") else String(_args.recado) if not d.tem and d.paga and not _args.get("aqui", true) else ("[aceitar] Usar este" if d.tem else ("[aceitar] Aprender por %d de âmbar" % int(d.custo) if d.paga else ("Faltam %d de âmbar." % (int(d.custo) - int(_args.ambar)) if d.livre else ("Primeiro aprenda %s." % pai.nome if _foco >= 4 and not pai.tem else "Abre no %s nível do ramo %s." % ["primeiro" if _foco < 4 else "terceiro", ramo]))))
		_bloco(q, A.TEXTO, 28, Vector2(s.x / 2, y + 4 * e), 0.5, Color(A.AMBAR.lerp(M, 0.35), 0.98), 900)
	var it: Dictionary = _itens[12]; _folha.draw_string(A.TITULO, Vector2(it.x, it.y + 16), it.t, HORIZONTAL_ALIGNMENT_LEFT, -1, 46, Color(M.lerp(A.AMBAR, it.f * 0.5), lerpf(0.8, 1.0, it.f)))
func _desenha_final(s: Vector2, x: float, e: float) -> void:
	var T := Color(0.045, 0.105, 0.090); var y := s.y * 0.36; _folha.draw_string(A.TITULO, Vector2(x - 6, y), "Amanheceu", HORIZONTAL_ALIGNMENT_LEFT, -1, int(168 * e), T); y += 64 * e
	y += _bloco("Ele carregou a luz até o fim. A mata inteira está acesa.", A.TEXTO, 36, Vector2(x, y), 0, T, 900) + 34 * e; var m := int(_args.get("mortes", 0)); var d := int(_args.get("derrotados", 0)); var q := int(_args.get("melhor_sequencia", 0)); var ls: Array = [["lanterna", "A jornada durou %s." % _tempo(float(_args.get("tempo", 0.0)))], ["asa", "Você não caiu nenhuma vez." if m == 0 else ("Você caiu uma vez e levantou." if m == 1 else "Você caiu %d vezes e levantou em todas." % m)], ["chifre", "Derrotou %d inimigos." % d if d != 1 else "Derrotou um inimigo."], ["faisca", "Sua melhor sequência foi de %d." % q]]
	for i in ls.size(): var a := clampf((_t - 0.7 - i * 0.28) / 0.5, 0, 1); A.icone(_folha, ls[i][0], Vector2(x + 20, y + 28), 40, Color(T, a)); _folha.draw_string(A.TITULO, Vector2(x + 64, y + 41), ls[i][1], HORIZONTAL_ALIGNMENT_LEFT, -1, 38, Color(T, a)); y += 68 * maxf(e, 0.85)
	if _t > 1.2: _bloco("[aceitar] Continuar", A.TEXTO, 28, Vector2(x, s.y - 110), 0, Color(T, clampf((_t - 1.2) * 2, 0, 1)), 600)
func _tempo(s: float) -> String:
	var t := int(s); var h := floori(t / 3600.0); var m := floori(t / 60.0) % 60
	return "%d h %d min" % [h, m] if h > 0 else ("%d min e %d s" % [m, t % 60] if m > 0 else "%d s" % t)
func _desenha_creditos(s: Vector2, e: float) -> void:
	var y := s.y * 0.19; _esc_txt("Lumeeiro", A.TITULO, int(120 * e), Vector2(s.x / 2, y), 0.5, A.MARFIM); y += 74 * e
	for c: Array in texto_creditos: _esc_txt(c[0], A.TITULO, 36, Vector2(s.x / 2, y + 30), 0.5, A.AMBAR.lerp(A.MARFIM, 0.25)); y += 44; y += _bloco(c[1], A.TEXTO, 30, Vector2(s.x / 2, y), 0.5, Color(A.MARFIM, 0.92), minf(s.x - 200, 1200)) + 36 * e
	_esc_txt("Obrigado por jogar.", A.TITULO, 44, Vector2(s.x / 2, y + 50), 0.5, A.MARFIM)
	if _t > 1.2: _bloco("[aceitar] Continuar", A.TEXTO, 28, Vector2(s.x / 2, s.y - 100), 0.5, Color(A.MARFIM, 0.8), 600)

const ABAS: Array[String] = ["Jogo", "Imagem", "Som", "Controles"]
func _rets_abas() -> Array[Rect2]:
	var r: Array[Rect2] = []; var x := _x0() + A.largura_tecla("aba_e", 24, _controle) + 34; var y: float = _itens[0].y
	for n in ABAS: var w := _w(n, A.TITULO, 38); r.append(Rect2(x - 20, y - 34, w + 40, 68)); x += w + 56
	return r
func _rets_palavras(it: Dictionary) -> Array[Rect2]:
	var r: Array[Rect2] = []; var x: float = it.cx
	for p: String in it.op.p: var w := _w(p, A.TEXTO, 34); r.append(Rect2(x - 22, it.y - 34, w + 44, 68)); x += w + 52
	return r
func _desenha_opcoes(s: Vector2, x: float, e: float) -> void:
	var M := A.MARFIM; _folha.draw_string(A.TITULO, Vector2(x - 4, 168 * e), "Opções", HORIZONTAL_ALIGNMENT_LEFT, -1, int(96 * e), M); var y: float = _itens[0].y; var r := _rets_abas()
	A.tecla(_folha, "aba_e", Vector2(x, y), 24, _controle, Color(M, 0.7)); A.tecla(_folha, "aba_d", Vector2(r[3].end.x + 14, y), 24, _controle, Color(M, 0.7))
	for i in 4: var on := i == _aba; _folha.draw_string(A.TITULO, Vector2(r[i].position.x + 20, y + 13), ABAS[i], HORIZONTAL_ALIGNMENT_LEFT, -1, 38, A.AMBAR if on else Color(M, 0.62))
	_rodape("[fechar] Voltar" if _aba < 3 or _foco == 0 else ("[fechar] Desistir" if _captura != "" else "[fechar] Voltar     [aceitar] Trocar a tecla"))
	if _aba == 3: _desenha_controles(); return
	for i in range(1, _itens.size()):
		var it: Dictionary = _itens[i]; var o: Dictionary = it.op; var f: float = it.f; _folha.draw_string(A.TEXTO, Vector2(x + 6 * f, it.y + 12), o.n, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(M, lerpf(0.86, 1.0, f)))
		if o.has("v"):
			var q := _indice(o); var rp := _rets_palavras(it)
			for k in rp.size(): _folha.draw_string(A.TEXTO, Vector2(rp[k].position.x + 22, it.y + 12), o.p[k], HORIZONTAL_ALIGNMENT_LEFT, -1, 34, A.AMBAR if k == q else Color(M, 0.55)); if k == q: _ponto_luz(Vector2(rp[k].get_center().x, it.y + 32), f)
		else:
			var v: float = Dados.opcoes.get(o.k, o.ate); var k := clampf((v - o.de) / (o.ate - o.de), 0, 1); var p0 := Vector2(it.cx, it.y); var p1 := p0 + Vector2(FIO * k, 0); _folha.draw_line(p0, p0 + Vector2(FIO, 0), Color(M, 0.28), 2, true); _folha.draw_line(p0, p1, A.AMBAR, 4, true); _folha.draw_texture_rect(A.HALO, Rect2(p1 - Vector2(34, 34), Vector2(68, 68)), false, Color(1, 0.72, 0.3, 0.45 + 0.35 * f)); _folha.draw_circle(p1, 8 + 2 * f, Color(1, 0.93, 0.76), true, -1, true)
			_folha.draw_string(A.TEXTO, p0 + Vector2(FIO + 36, 12), "%d%%" % int(round(v * 100)) if o.f == "%" else ("%.1f" % v).replace(".", ","), HORIZONTAL_ALIGNMENT_LEFT, -1, 34, M)
	var ex := ""
	if _foco > 0: var o: Dictionary = _itens[_foco].op; ex = o.x[_indice(o)] if o.has("v") else o.x[0]
	if ex != "": _bloco(ex, A.TEXTO, 30, Vector2(x, _itens[-1].y + 74 * e), 0, Color(M, 0.92), 980)
func _ponto_luz(p: Vector2, f: float) -> void: _folha.draw_texture_rect(A.HALO, Rect2(p - Vector2(22, 22), Vector2(44, 44)), false, Color(1, 0.72, 0.3, 0.4 + 0.3 * f)); _folha.draw_circle(p, 3.6, Color(1, 0.9, 0.7), true, -1, true)
## o que se troca no teclado: [nome, ação em Dados.PADRAO, botão do controle]. Nove linhas por coluna; as FIXAS e o padrão fecham a segunda
const TROCAVEIS: Array = [["Para a frente", "frente", "analógico"], ["Para trás", "tras", "analógico"], ["Esquerda", "esquerda", "analógico"], ["Direita", "direita", "analógico"], ["Subir", "subir", "rb"], ["Descer", "descer", "lb"], ["Atirar luz", "atirar", "rt"], ["Investida de chifre", "investir", "a"], ["Explosão de luz", "nova", "x"], ["Golpe especial", "especial", "rs"], ["Apagar ou acender", "apagar", "b"], ["Interagir", "interagir", "y"], ["Evoluir", "evoluir", "direcional"], ["Modo foto", "foto", "back"]]
const FIXAS: Array = [["Olhar", "mouse", "analógico"], ["Mirar com calma", "", "lt"], ["Pausa", "esc", "start"]]
var _captura := "" # a ação que espera a tecla nova
## onde fica a linha i: 0 a 13 as trocáveis, 14 "Voltar ao padrão", 15 a 17 as fixas. Devolve [ponto, largura, altura]
func _lugar_tecla(i: int) -> Array:
	var s := _tam(); var x := _x0(); var y := (250 + 62) * _esc() + 40; var alt := minf((s.y - 116 - y - 20) / 9.0, 62.0); var w := minf((s.x - x - 70) / 2, 850.0); var c := 0 if i < 9 else 1; var l := i if i < 9 else (i - 9 if i < 14 else (8 if i == 14 else i - 10))
	return [Vector2(x + c * w, y + (l + 0.5) * alt), w, alt]
func _troca_ou_padrao() -> void:
	if _foco == TROCAVEIS.size() + 1: Dados.teclas_padrao(); toque.emit("aceita"); _aplica()
	elif _foco > 0: _captura = TROCAVEIS[_foco - 1][1]; toque.emit("foco")
func _pula_coluna(d: int) -> void:
	var i := _foco - 1
	if d > 0 and i < 9: _foca(1 + (9 + i if i < 5 else (13 if i < 7 else 14)))
	elif d < 0 and i >= 9: _foca(1 + (i - 9 if i < 14 else 8))
## a próxima tecla ou botão do mouse vira a da ação; Esc e o controle desistem
func _escuta(ev: InputEvent) -> void:
	var c := 0
	if ev is InputEventKey and ev.pressed and not ev.echo: c = ev.physical_keycode if ev.physical_keycode != 0 else ev.keycode
	elif ev is InputEventMouseButton and ev.pressed and not ev.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN, MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]: c = -ev.button_index
	elif ev is InputEventJoypadButton and ev.pressed: c = KEY_ESCAPE
	if c == 0: return
	get_viewport().set_input_as_handled(); var a := _captura; _captura = ""
	if c == KEY_ESCAPE: toque.emit("volta"); return
	Dados.troca_tecla(a, c); toque.emit("aceita"); _aplica()
func _desenha_controles() -> void:
	var M := A.MARFIM; var cc := maxi(_controle, 1)
	for i in 18:
		var g := _lugar_tecla(i); var p: Vector2 = g[0]; var w: float = g[1]; var tk := clampf(g[2] * 0.50, 19, 27); var c1 := p.x + w * 0.38; var c2 := p.x + w * 0.80; var f: float = _itens[i + 1].f if i < 15 else 0.0; var cor := Color(M, lerpf(0.86, 1.0, f)) if i < 15 else Color(M, 0.6)
		if i in [0, 9]: for q: Array in [[c1, "Teclado e mouse"], [c2, "Controle"]]: _folha.draw_string(A.TEXTO, Vector2(q[0], p.y - g[2] * 0.5 - 8), q[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(M, 0.6))
		if i == 14: _folha.draw_string(A.TEXTO, Vector2(p.x + 6 * f, p.y + 11), "Voltar ao padrão", HORIZONTAL_ALIGNMENT_LEFT, -1, 30, cor.lerp(A.AMBAR, f)); continue
		var l: Array = TROCAVEIS[i] if i < 14 else FIXAS[i - 15]; _folha.draw_string(A.TEXTO, Vector2(p.x + 6 * f, p.y + 11), l[0], HORIZONTAL_ALIGNMENT_LEFT, int(w * 0.37), 30, cor); var px := c1
		if i < 14 and _captura == l[1]: _folha.draw_string(A.TEXTO, Vector2(px, p.y + 10), "aperte a tecla nova", HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color(A.AMBAR, 0.7 + 0.3 * sin(_t * 6.0)))
		elif l[1] == "": _folha.draw_string(A.TEXTO, Vector2(px, p.y + 10), "só no controle", HORIZONTAL_ALIGNMENT_LEFT, -1, 26, cor)
		else: for n: String in (Dados.teclas(l[1]).map(func(c: int) -> String: return "=" + A.rotulo(c)) if i < 14 else [l[1]]): A.tecla(_folha, n, Vector2(px, p.y), tk, 0, cor, f > 0.5); px += A.largura_tecla(n, tk, 0) + 12
		A.tecla(_folha, l[2], Vector2(c2, p.y), tk, cc, Color(M, 0.86 if i < 15 else 0.6))
