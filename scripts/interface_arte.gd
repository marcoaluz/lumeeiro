class_name InterfaceArte
extends RefCounted
## O que todas as telas dividem: cores, fontes, ícones, teclas desenhadas no meio do texto.
const MARFIM := Color(0.949, 0.910, 0.816)
const AMBAR := Color(1.0, 0.702, 0.278)
const VERDE := Color(0.184, 0.647, 0.486)
const BRASA := Color(0.878, 0.271, 0.184)
const NOITE := Color(0.027, 0.067, 0.059)
const TITULO: Font = preload("res://assets/fontes/Titulo.ttf")
const TEXTO: Font = preload("res://assets/fontes/Texto.ttf")
const FORTE: Font = preload("res://assets/fontes/Forte.ttf")
const ICONES: Texture2D = preload("res://assets/interface/icones.png")
const ICONES_SDF: Texture2D = preload("res://assets/interface/icones_sdf.png")
const NOMES: Array[String] = ["chifre", "asa", "lanterna", "carapaca", "nova", "faisca", "ima", "vento", "sombra", "brasa", "flor", "ferrao",
	"objetivo", "perigo", "seta", "rato", "rato_e", "rato_d", "analogico", "direcional", "ps_x", "ps_o", "ps_q", "ps_t", "voltar", "certo", "camera", "leque", "escudo", "companheira", "perfura", "folego", "eco"]
## ordem dos desenhos gravados no élitro das cartas (folha icones_sdf)
const GRAVADOS: Array[String] = ["chifre", "asa", "lanterna", "carapaca", "nova", "faisca", "ima", "vento", "sombra", "brasa", "flor", "ferrao", "leque", "escudo", "companheira", "perfura", "folego", "eco"]
const CEL := 384.0; const MARGEM := 32.0
## Nome escrito entre colchetes -> [teclado, controle]. Quem começa com "@" é desenho, o resto é letra na tecla.
const TECLAS := {
	"e": ["E", "@X"], "q": ["Q", "@B"], "f": ["F", "@Y"], "r": ["R", "RS"], "p": ["P", "@vista"], "tab": ["Tab", "@direcional"], "c": ["C", "LB"], "shift": ["Shift", "@A"], "espaço": ["Espaço", "RB"], "espaco": ["Espaço", "RB"], "ctrl": ["Ctrl", "LB"],
	"esc": ["Esc", "@menu"], "enter": ["Enter", "@A"], "wasd": ["@wasd", "@analogico"], "mouse": ["@rato", "@analogico"], "botão esquerdo": ["@rato_e", "RT"], "botao esquerdo": ["@rato_e", "RT"], "botão direito": ["@rato_d", "@A"], "botao direito": ["@rato_d", "@A"],
	"aceitar": ["Enter", "@A"], "fechar": ["Esc", "@B"], "aba_e": ["Q", "LB"], "aba_d": ["E", "RB"], "mirar": ["@rato_d", "LT"],
	"1": ["1", "1"], "2": ["2", "2"], "3": ["3", "3"], "rt": ["RT", "RT"], "lt": ["LT", "LT"], "rb": ["RB", "RB"], "lb": ["LB", "LB"], "rs": ["RS", "RS"],
	"x": ["@X", "@X"], "a": ["@A", "@A"], "b": ["@B", "@B"], "y": ["@Y", "@Y"], "start": ["@menu", "@menu"], "back": ["@vista", "@vista"], "analógico": ["@analogico", "@analogico"], "analogico": ["@analogico", "@analogico"], "direcional": ["@direcional", "@direcional"]}
const PS := {"@A": "ps_x", "@B": "ps_o", "@X": "ps_q", "@Y": "ps_t", "RT": "R2", "LT": "L2", "RB": "R1", "LB": "L1", "RS": "R3"}

const HALO: GradientTexture2D = preload("res://assets/interface/sombra.tres")

static func icone(ci: CanvasItem, nome: String, centro: Vector2, lado: float, cor: Color, giro := 0.0) -> void:
	var i := NOMES.find(nome)
	if i < 0: return
	var r := Rect2(Vector2(i % 6, floori(i / 6.0)) * CEL, Vector2(CEL, CEL)); var t := lado * CEL / (CEL - MARGEM * 2)
	ci.draw_set_transform(centro, giro); ci.draw_texture_rect_region(ICONES, Rect2(-t / 2, -t / 2, t, t), r, cor); ci.draw_set_transform(Vector2.ZERO)

## uma gota de âmbar, desenhada: corpo, luz por dentro e um brilho
static func gota(ci: CanvasItem, c: Vector2, lado: float, a: float) -> void:
	if a < 0.01: return
	var p := PackedVector2Array(); var q := PackedVector2Array(); var r := lado * 0.34
	for i in 26: var k := i / 25.0; var g := lerpf(-0.5 * PI + 0.62, 1.5 * PI - 0.62, k); p.append(c + Vector2(cos(g) * r, sin(g) * r + lado * 0.12)); q.append(c + Vector2(cos(g) * r * 0.55, sin(g) * r * 0.6 + lado * 0.20))
	p.append(c + Vector2(0, -lado * 0.52)); ci.draw_texture_rect(HALO, Rect2(c - Vector2.ONE * lado * 1.1, Vector2.ONE * lado * 2.2), false, Color(1.0, 0.55, 0.15, 0.30 * a)); ci.draw_colored_polygon(p, Color(0.80, 0.36, 0.05, a)); ci.draw_colored_polygon(q, Color(1.0, 0.68, 0.20, 0.85 * a)); p.append(p[0]); ci.draw_polyline(p, Color(1.0, 0.80, 0.42, 0.9 * a), maxf(1.2, lado * 0.045), true); ci.draw_circle(c + Vector2(-r * 0.36, -lado * 0.03), lado * 0.065, Color(1, 0.97, 0.86, 0.95 * a), true, -1, true)

## Mancha escura e macia atrás das letras. Não é painel: não tem borda.
static func sombra(ci: CanvasItem, r: Rect2, forca := 0.5) -> void:
	ci.draw_texture_rect(HALO, r.grow_individual(r.size.x * 0.16 + 60, r.size.y * 0.55 + 26, r.size.x * 0.16 + 60, r.size.y * 0.55 + 26), false, Color(0.008, 0.03, 0.027, forca))

static func _caixa(cor: Color, fundo: Color, raio: float) -> StyleBoxFlat:
	var s := StyleBoxFlat.new(); s.bg_color = fundo; s.border_color = cor; s.set_border_width_all(2); s.border_width_bottom = 4; s.set_corner_radius_all(int(raio)); s.corner_detail = 10; s.anti_aliasing_size = 1.0
	return s

static func resolve(nome: String, controle: int) -> String:
	var par: Variant = TECLAS.get(nome.to_lower(), null)
	if par == null: return nome
	var t: String = par[0] if controle == 0 else par[1]
	return PS[t] if controle == 2 and PS.has(t) and not String(PS[t]).begins_with("ps_") else t

static func largura_tecla(nome: String, tam: float, controle: int) -> float:
	var t := resolve(nome, controle); var h := tam * 1.36
	if t == "@wasd": return h * 0.92 * 4 + 12
	if t.begins_with("@"): return h * (1.0 if not t.begins_with("@rato") else 0.86)
	return maxf(h, FORTE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, int(tam * 0.78)).x + tam * 0.74)

## Desenha a tecla com o canto esquerdo em `p.x` e o meio em `p.y`.
static func tecla(ci: CanvasItem, nome: String, p: Vector2, tam: float, controle: int, cor := MARFIM, viva := false) -> void:
	var t := resolve(nome, controle); var h := tam * 1.36; var w := largura_tecla(nome, tam, controle); var a := cor.a; var c := AMBAR if viva else cor; c.a = a
	var fundo := Color(NOITE, 0.78 * a) if cor.get_luminance() > 0.4 else Color(1.0, 0.95, 0.84, 0.45 * a)
	if t == "@wasd":
		for i in 4: _cap(ci, "WASD"[i], Rect2(p.x + i * (h * 0.92 + 4), p.y - h * 0.46, h * 0.92, h * 0.92), tam * 0.9, c, fundo)
		return
	if t.begins_with("@"):
		var m := p + Vector2(w / 2, 0); var n := t.substr(1)
		if n in ["A", "B", "X", "Y", "menu", "vista"]:
			ci.draw_circle(m, h * 0.5, fundo, true, -1, true); ci.draw_arc(m, h * 0.5 - 1, 0, TAU, 40, c, 2.0, true)
			if controle == 2 and PS.has(t): icone(ci, PS[t], m, h * 0.84, c)
			elif n == "menu": for i in 3: ci.draw_line(m + Vector2(-h * 0.19, (i - 1) * h * 0.15), m + Vector2(h * 0.19, (i - 1) * h * 0.15), c, 2.4, true)
			elif n == "vista": ci.draw_rect(Rect2(m + Vector2(-h * 0.2, -h * 0.17), Vector2(h, h) * 0.25), c, false, 2.0, true); ci.draw_rect(Rect2(m + Vector2(-h * 0.05, -h * 0.05), Vector2(h, h) * 0.25), c, false, 2.0, true)
			else: _letra(ci, n, m, tam * 0.82, c)
		else: icone(ci, n, m, h * 1.02, c)
		return
	_cap(ci, t, Rect2(p.x, p.y - h / 2, w, h), tam, c, fundo)
static func _cap(ci: CanvasItem, t: String, r: Rect2, tam: float, c: Color, fundo: Color) -> void:
	ci.draw_style_box(_caixa(Color(c, c.a * 0.85), fundo, tam * 0.34), r); _letra(ci, t, r.get_center() + Vector2(0, -1), tam * 0.78, c)
static func _letra(ci: CanvasItem, t: String, m: Vector2, tam: float, c: Color) -> void:
	var s := int(tam); var w := FORTE.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x; ci.draw_string(FORTE, m + Vector2(-w / 2, s * 0.36), t, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)

## Quebra um texto com [teclas] em linhas; dois ou mais espaços seguidos separam grupos. Devolve {linhas: [{w, itens: [[x, texto, é_tecla, largura]]}], alt, larg}.
static func compor(texto: String, fonte: Font, tam: int, largura: float, controle: int) -> Dictionary:
	var esp := fonte.get_string_size(" ", HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x; var linhas: Array = []; var maior := 0.0
	for par in texto.split("\n"):
		var itens: Array = []; var x := 0.0; var resto := par; var vao := 0
		while resto != "":
			var pal := ""; var tec := false; var cola := false
			if resto.begins_with(" "): resto = resto.substr(1); vao += 1; continue
			if resto.begins_with("[") and resto.contains("]"): var f := resto.find("]"); pal = resto.substr(1, f - 1); resto = resto.substr(f + 1); tec = true
			else:
				var f := resto.length(); var a := resto.find(" "); var b := resto.find("[")
				if a >= 0: f = mini(f, a)
				if b > 0: f = mini(f, b)
				pal = resto.substr(0, f); resto = resto.substr(f)
			cola = not itens.is_empty() and not tec and pal[0] in [".", ",", ":", ";", "!", "?", ")"]
			var w := largura_tecla(pal, tam, controle) if tec else fonte.get_string_size(pal, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x; var pulo := 0.0
			if not itens.is_empty(): pulo = 3.0 if cola else (esp * 1.35 if tec or itens[-1][2] else esp) + maxi(vao - 1, 0) * esp * 1.6
			if x + pulo + w > largura and not itens.is_empty() and not cola: linhas.append({"w": x, "itens": itens}); maior = maxf(maior, x); itens = []; x = 0.0; pulo = 0.0
			itens.append([x + pulo, pal, tec, w]); x += pulo + w; vao = 0
		linhas.append({"w": x, "itens": itens}); maior = maxf(maior, x)
	var pl := tam * (1.62 if texto.contains("[") else 1.34)
	return {"linhas": linhas, "alt": linhas.size() * pl, "larg": maior, "pl": pl, "tam": tam, "fonte": fonte}

## Contorno escuro em camadas, macio, para a letra clara não sumir no amanhecer. No escuro ninguém vê.
static func apoia(ci: CanvasItem, f: Font, p: Vector2, t: String, tam: int, a: float) -> void:
	var r := clampf(tam * 0.09, 3.0, 6.0)
	for k: Array in [[5.4, 0.12], [3.4, 0.17], [1.8, 0.26]]: ci.draw_string_outline(f, p + Vector2(0, 1.5), t, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, int(r * k[0]), Color(0.0, 0.025, 0.02, a * k[1]))

## `p` é o canto de cima; alinhamento 0 esquerda, 0.5 centro, 1 direita (em relação a p.x).
static func pintar(ci: CanvasItem, c: Dictionary, p: Vector2, alinhamento: float, cor: Color, controle: int, viva := false, apoio := true) -> void:
	var y := p.y
	for l: Dictionary in c.linhas:
		var x0: float = p.x - l.w * alinhamento; var m: float = y + c.pl * 0.5
		for i: Array in l.itens:
			if i[2]: tecla(ci, i[1], Vector2(x0 + i[0], m), c.tam, controle, cor, viva)
			else:
				var o := Vector2(x0 + i[0], m + c.tam * 0.35)
				if apoio: apoia(ci, c.fonte, o, i[1], c.tam, cor.a)
				ci.draw_string(c.fonte, o, i[1], HORIZONTAL_ALIGNMENT_LEFT, -1, c.tam, cor)
		y += c.pl

static func distancia(u: float, cm: float) -> String:
	var v := u * cm
	return ("%.1f m" % (v / 100.0)).replace(".", ",") if v >= 100.0 else "%d cm" % int(round(v / 5.0) * 5)
