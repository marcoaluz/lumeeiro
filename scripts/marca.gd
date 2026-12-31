class_name Marca
extends CanvasLayer
## A marca do estúdio enquanto o jogo abre e carrega. Fica parada de propósito: a carga segura os quadros, e uma animação ali engasgaria.
## Principal: `await surge()` antes da carga pesada, `await sai()` quando tudo está pronto. Qualquer botão dispensa a espera mínima, nunca a carga.
const IMAGEM := "res://assets/interface/marca_gdm.png"
const SURGE := 0.7; const MINIMO := 2.4; const SOME := 0.6
const FUNDO := Color(0.012, 0.018, 0.017) # o mesmo escuro da cortina
var _c: Control; var _t0 := 0; var _pulou := false
func _ready() -> void: layer = 60; process_mode = Node.PROCESS_MODE_ALWAYS
func surge(textos: Dictionary) -> void:
	Input.mouse_mode = Input.MOUSE_MODE_HIDDEN # o título devolve o cursor em _rato(false)
	_c = Control.new(); _c.set_anchors_preset(Control.PRESET_FULL_RECT); _c.modulate.a = 0.0; add_child(_c)
	var f := ColorRect.new(); f.color = FUNDO; f.set_anchors_preset(Control.PRESET_FULL_RECT); add_child(f); move_child(f, 0)
	var t: Texture2D = load(IMAGEM); var r := TextureRect.new(); r.texture = t; r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE; r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var w := minf(900.0, t.get_width() * 1.4); var h := w * t.get_height() / t.get_width(); r.set_anchors_preset(Control.PRESET_CENTER)
	r.offset_left = -w * 0.5; r.offset_right = w * 0.5; r.offset_top = -h * 0.5 - 40.0; r.offset_bottom = h * 0.5 - 40.0; _c.add_child(r)
	_letra(textos.nome, "Titulo", 34, Color(0.949, 0.910, 0.816), h * 0.5 + 30.0, 0.5)
	_letra(textos.carga, "Texto", 24, Color(0.86, 0.62, 0.34), -64.0, 1.0)
	var tw := create_tween(); tw.tween_property(_c, "modulate:a", 1.0, SURGE); await tw.finished; _t0 = Time.get_ticks_msec()
func sai() -> void:
	while not _pulou and Time.get_ticks_msec() - _t0 < MINIMO * 1000.0: await get_tree().process_frame
	var tw := create_tween(); tw.tween_property(_c, "modulate:a", 0.0, SOME); await tw.finished; queue_free()
func _letra(t: String, fonte: String, tam: int, cor: Color, y: float, ancora: float) -> void:
	var l := Label.new(); l.text = t; l.add_theme_font_override("font", load("res://assets/fontes/%s.ttf" % fonte)); l.add_theme_font_size_override("font_size", tam); l.add_theme_color_override("font_color", cor)
	l.anchor_left = 0.0; l.anchor_right = 1.0; l.anchor_top = ancora; l.anchor_bottom = ancora; l.offset_top = y - 30.0; l.offset_bottom = y + 30.0; l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER; _c.add_child(l)
## o botão que dispensa a marca não pode escolher nada no menu que vem depois
func _input(e: InputEvent) -> void:
	if (e is InputEventKey or e is InputEventMouseButton or e is InputEventJoypadButton) and e.is_pressed() and not e.is_echo(): _pulou = true
	if not e is InputEventMouseMotion: get_viewport().set_input_as_handled()
