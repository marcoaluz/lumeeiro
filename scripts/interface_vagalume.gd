class_name InterfaceVagalume
extends Control
## A luz que passeia pelos menus. É ela que ilumina as letras; onde ela pousa está o foco.
var alvo := Vector2.ZERO; var pos := Vector2.ZERO; var forca := 0.0; var forca_alvo := 1.0; var tamanho := 420.0
var _vel := Vector2.ZERO; var _t := 0.0; var _halo: ColorRect; var _mat: ShaderMaterial; var _novo := true; var _rastro: PackedVector2Array = []
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; set_anchors_preset(PRESET_FULL_RECT)
	_halo = ColorRect.new(); _halo.mouse_filter = MOUSE_FILTER_IGNORE; _mat = ShaderMaterial.new(); _mat.shader = preload("res://shaders/tela_halo.gdshader"); _halo.material = _mat; add_child(_halo)
func pousa(p: Vector2, ja := false) -> void:
	alvo = p
	if _novo or ja: pos = p; _vel = Vector2.ZERO; _novo = false; _rastro.clear()
func passo(dt: float) -> void:
	_t += dt; forca = lerpf(forca, forca_alvo, 1.0 - exp(-dt * 7.0)); var n := maxi(1, ceili(dt / 0.012)); var h := dt / n
	for i in n: _vel += ((alvo - pos) * 260.0 - _vel * 25.0) * h; pos += _vel * h
	var v := ponto(); _rastro.append(v)
	while _rastro.size() > 14: _rastro.remove_at(0)
	_halo.size = Vector2(tamanho, tamanho); _halo.position = v - _halo.size / 2; _mat.set_shader_parameter("forca", forca * (0.62 + 0.07 * sin(_t * 5.1) + 0.05 * sin(_t * 11.7))); _halo.visible = forca > 0.01; queue_redraw()
func ponto() -> Vector2: return pos + Vector2(sin(_t * 1.9) * 2.6 + sin(_t * 4.3) * 1.2, cos(_t * 2.3) * 3.0)
func _draw() -> void:
	if forca < 0.02: return
	for i in range(1, _rastro.size()):
		if _rastro[i].distance_to(_rastro[i - 1]) > 1.5: draw_line(_rastro[i - 1], _rastro[i], Color(1, 0.72, 0.32, 0.5 * forca * i / _rastro.size()), 1.0 + 2.4 * i / _rastro.size(), true)
	var v := ponto(); draw_circle(v, 5.4, Color(1, 0.74, 0.34, 0.75 * forca), true, -1, true); draw_circle(v, 3.3, Color(1, 0.97, 0.86, forca), true, -1, true)
