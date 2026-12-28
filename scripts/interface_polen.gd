class_name InterfacePolen
extends Control
## Pólen no ar, na frente dos menus. Só aparece quando passa perto da luz.
var luz := Vector2.ZERO; var forca := 1.0; var _g: Array = []; var _t := 0.0
func _init() -> void:
	mouse_filter = MOUSE_FILTER_IGNORE; set_anchors_preset(PRESET_FULL_RECT); var r := RandomNumberGenerator.new(); r.seed = 77
	for i in 54: _g.append([Vector2(r.randf(), r.randf()), r.randf_range(0.7, 2.4), r.randf_range(0, TAU), r.randf_range(0.004, 0.012)])
func passo(dt: float) -> void: _t += dt; queue_redraw()
func _draw() -> void:
	for g: Array in _g:
		var p := Vector2(fposmod(g[0].x + _t * g[3] + sin(_t * 0.3 + g[2]) * 0.012, 1.0), fposmod(g[0].y - _t * g[3] * 0.5 + cos(_t * 0.23 + g[2]) * 0.015, 1.0)) * size
		var k := exp(-p.distance_squared_to(luz) / 90000.0); draw_circle(p, g[1], Color(1.0, 0.85, 0.58, forca * (0.10 + 0.62 * k) * (0.7 + 0.3 * sin(_t * 1.3 + g[2]))), true, -1, true)
