class_name InterfaceGolpes
## A árvore dos golpes especiais: quatro galhos, um golpe em cada um e dois caminhos em cada golpe. Só desenho; quem decide é Especial.
const A = preload("res://scripts/interface_arte.gd")
const COR := {"raio": Color(1.0, 0.74, 0.34), "abalo": Color(0.62, 0.88, 0.42), "trovao": Color(0.56, 0.72, 1.0), "enxame": Color(1.0, 0.60, 0.28)}
## o desenho de cada golpe, em traço. lado: tamanho inteiro
static func glifo(ci: CanvasItem, id: String, c: Vector2, lado: float, cor: Color) -> void:
	var r := lado * 0.5; var g := maxf(1.6, lado * 0.055)
	var p := func(x: float, y: float) -> Vector2: return c + Vector2(x, y) * r
	var l := func(pts: Array, k := 1.0) -> void: ci.draw_polyline(PackedVector2Array(pts.map(func(q: Array) -> Vector2: return p.call(q[0], q[1]))), cor, g * k, true)
	var raio := func(x: float, y: float, k: float) -> void: ci.draw_colored_polygon(PackedVector2Array([[0.12, -0.9], [-0.42, 0.10], [-0.06, 0.10], [-0.20, 0.9], [0.42, -0.18], [0.05, -0.18], [0.36, -0.9]].map(func(q: Array) -> Vector2: return p.call(x + q[0] * k, y + q[1] * k))), cor)
	var gema := func(x: float, y: float, k: float) -> void: l.call([[x, y - 0.42 * k], [x + 0.22 * k, y - 0.10 * k], [x + 0.16 * k, y + 0.36 * k], [x - 0.16 * k, y + 0.36 * k], [x - 0.22 * k, y - 0.10 * k], [x, y - 0.42 * k], [x, y + 0.36 * k]])
	match id:
		"raio": gema.call(0.0, 0.48, 1.15); l.call([[0, -0.14], [0, -0.95]], 1.7); l.call([[-0.34, -0.30], [-0.34, -0.72]]); l.call([[0.34, -0.30], [0.34, -0.72]])
		"prisma": gema.call(0.0, 0.52, 1.05); l.call([[0, -0.06], [0, -0.95]], 1.4); l.call([[-0.18, 0.0], [-0.78, -0.80]], 1.4); l.call([[0.18, 0.0], [0.78, -0.80]], 1.4)
		"agulha": l.call([[0, -0.98], [0.13, 0.30], [0, 0.95], [-0.13, 0.30], [0, -0.98]]); l.call([[-0.42, 0.30], [0.42, 0.30]]); l.call([[0, -0.6], [0, 0.6]], 0.7)
		"abalo", "espinheiro":
			for q: Array in ([[-0.58, 0.55], [0.0, 1.0], [0.58, 0.55]] if id == "abalo" else [[-0.74, 0.40], [-0.38, 0.85], [0.0, 1.2], [0.38, 0.85], [0.74, 0.40]]): var w := 0.22 if id == "abalo" else 0.15; l.call([[q[0] - w, 0.55], [q[0] * 1.12, 0.55 - q[1] * 1.15], [q[0] + w, 0.55]])
			l.call([[-0.95, 0.72], [0.95, 0.72]]) if id == "abalo" else l.call([[-0.95, 0.72], [-0.45, 0.84], [0.0, 0.72], [0.45, 0.84], [0.95, 0.72]])
		"casulo": ci.draw_arc(c, r * 0.82, 0, TAU, 40, cor, g, true); for k in 3: ci.draw_arc(p.call(0.0, -0.95 + k * 0.42), r * 0.66, PI * 0.22, PI * 0.78, 20, cor, g, true)
		"trovao": raio.call(0.0, 0.0, 1.0)
		"corrente": raio.call(-0.40, -0.18, 0.66); raio.call(0.42, 0.20, 0.66); ci.draw_circle(p.call(-0.72, 0.72), g * 1.3, cor, true, -1, true); ci.draw_circle(p.call(0.76, -0.72), g * 1.3, cor, true, -1, true)
		"tempestade": l.call([[-0.78, -0.22], [-0.66, -0.58], [-0.26, -0.62], [0.02, -0.90], [0.40, -0.74], [0.50, -0.46], [0.82, -0.36], [0.78, -0.12], [-0.78, -0.12], [-0.78, -0.22]]); raio.call(-0.34, 0.42, 0.46); raio.call(0.36, 0.50, 0.46)
		"enxame", "colmeia":
			if id == "colmeia": l.call([[0, -0.44], [0.38, -0.22], [0.38, 0.22], [0, 0.44], [-0.38, 0.22], [-0.38, -0.22], [0, -0.44]])
			for k in 6: var a := k * TAU / 6.0 + 0.3; var d := 0.78 if id == "colmeia" or k % 2 == 0 else 0.42; ci.draw_circle(p.call(cos(a) * d, sin(a) * d), g * 1.55, cor, true, -1, true); ci.draw_arc(c, r * d, a - 0.62, a - 0.20, 8, Color(cor, cor.a * 0.6), g * 0.8, true)
		"sol": ci.draw_circle(c, r * 0.36, cor, true, -1, true); for k in 10: var a := k * TAU / 10.0; ci.draw_line(p.call(cos(a) * 0.54, sin(a) * 0.54), p.call(cos(a) * (0.95 if k % 2 == 0 else 0.76), sin(a) * (0.95 if k % 2 == 0 else 0.76)), cor, g, true)
static func _curva(a: Vector2, b: Vector2, n := 22) -> PackedVector2Array: # sai em pé de baixo e chega em pé em cima
	var r := PackedVector2Array(); var h := (a.y - b.y) * 0.55; for i in n + 1: r.append(a.bezier_interpolate(a - Vector2(0, h), b + Vector2(0, h), b, i / float(n)))
	return r
## um galho: casca escura, e a seiva acesa subindo por dentro quando o golpe já é dele
static func galho(ci: CanvasItem, a: Vector2, b: Vector2, w0: float, w1: float, luz: float, cor: Color, t: float) -> void:
	var p := _curva(a, b); var n := p.size() - 1
	for i in n: var k := i / float(n); var w := lerpf(w0, w1, k); ci.draw_line(p[i], p[i + 1], Color(0.16, 0.115, 0.070, 0.96), w, true); ci.draw_circle(p[i + 1], w * 0.5, Color(0.16, 0.115, 0.070, 0.96), true, -1, true)
	for i in n: var k := i / float(n); var w := lerpf(w0, w1, k); ci.draw_line(p[i] - Vector2(w * 0.24, 0), p[i + 1] - Vector2(w * 0.24, 0), Color(0.42, 0.31, 0.18, 0.55), maxf(1.0, w * 0.16), true)
	if luz > 0.01: for i in n: var k := i / float(n); var o := 0.55 + 0.45 * sin(k * 9.0 - t * 3.2); ci.draw_line(p[i], p[i + 1], Color(cor, luz * o), maxf(1.6, lerpf(w0, w1, k) * 0.22), true)
static func no(ci: CanvasItem, d: Dictionary, g: String, c: Vector2, r: float, f: float, t: float, a: float) -> void:
	var cor: Color = COR[g]; var tem: bool = d.tem; var vivo: bool = d.ativo; var livre: bool = d.livre; r *= 1.0 + 0.09 * f
	if vivo or f > 0.0: ci.draw_texture_rect(A.HALO, Rect2(c - Vector2.ONE * r * 2.7, Vector2.ONE * r * 5.4), false, Color(cor, a * ((0.42 + 0.08 * sin(t * 2.4)) * float(vivo) + 0.26 * f)))
	ci.draw_circle(c, r, Color(0.020, 0.050, 0.044, 0.94 * a), true, -1, true)
	if vivo: ci.draw_circle(c, r * 0.94, Color(cor, 0.20 * a), true, -1, true)
	ci.draw_arc(c, r, 0, TAU, 56, Color(cor if tem else A.MARFIM, a * (1.0 if vivo else (0.72 if tem else (0.50 if livre else 0.22)))), 4.0 if vivo else 2.2, true)
	glifo(ci, d.id, c, r * 1.12, Color(cor.lerp(A.MARFIM, 0.25) if tem else A.MARFIM, a * (1.0 if tem else (0.80 if livre else 0.30))))
