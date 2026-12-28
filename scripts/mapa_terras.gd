class_name MapaTerras
## Relevo, obstáculos e lugares das cinco terras novas. Só Mapa fala com isto; o resto do jogo pergunta a Mapa.
## Todo obstáculo é uma cadeia de esferas {t, id, pts, r, oco}, com `chapeu` opcional {c, rx, ry}. A arte modela POR CIMA disto.
static var _a: FastNoiseLite; static var _b: FastNoiseLite; static var _de := -1; static var _ilhas: Array = []; static var _teias: Array = []; static var _g: RandomNumberGenerator
static func _r() -> void:
	if _de == Mapa.mundo: return
	_de = Mapa.mundo; _a = FastNoiseLite.new(); _a.seed = 40 + _de * 7; _a.frequency = [0, 0.0105, 0.0062, 0.013, 0.02, 0.012][_de]; _a.fractal_octaves = 4; _b = FastNoiseLite.new(); _b.seed = 90 + _de * 5; _b.frequency = 0.045; _b.fractal_octaves = 3; _teias = []; _ilhas = []
	if _de == Mapa.COPA:
		_g = RandomNumberGenerator.new(); _g.seed = 31; _ilhas.append([Mapa.ARENA, 62.0, 19.0]); _ilhas.append([Mapa.INICIO, 32.0, 9.0]); for f in Mapa.FLORES: _ilhas.append([f, 40.0, 12.0])
		for i in 700:
			if _ilhas.size() >= 21: break
			var p := Vector2.from_angle(_g.randf() * TAU) * sqrt(_g.randf_range(0.10, 1.0)) * (Mapa.RAIO - 10.0); var r := _g.randf_range(13, 27); var ok := true
			for q: Array in _ilhas: if p.distance_to(q[0]) < r + float(q[1]) + 9.0: ok = false
			if ok: _ilhas.append([p, r, _g.randf_range(3, 13)])
## 1 perto do centro das clareiras (flores, arena, início), 0 longe
static func _clareira(p: Vector2, de: float, ate: float) -> float:
	var m := 1.0 - smoothstep(Mapa.R_ARENA * de / 27.0, Mapa.R_ARENA * ate / 27.0, p.distance_to(Mapa.ARENA)); for f in Mapa.FLORES: m = maxf(m, 1.0 - smoothstep(de, ate, p.distance_to(f)))
	return m
static func terreno(x: float, z: float) -> float:
	_r(); var p := Vector2(x, z); var l := p.length(); var R := Mapa.RAIO; var a := _a.get_noise_2d(x, z); var b := _b.get_noise_2d(x, z)
	match Mapa.mundo:
		Mapa.BREJO: # ilhas de lodo e raiz, com água escura no meio; as flores e a arena ficam dentro d'água
			var h := a * 15.0 + b * 1.8 + 0.1; h = lerpf(h, -3.0 + b * 0.8, _clareira(p, 20.0, 34.0)); h = lerpf(h, 1.6 + b * 0.5, 1.0 - smoothstep(10.0, 24.0, p.distance_to(Mapa.INICIO))); return h + 34.0 * pow(smoothstep(R - 34.0, R + 26.0, l), 1.5)
		Mapa.CAMPO: # colinas suaves
			var h := a * 30.0 + b * 1.1; h = lerpf(h, _a.get_noise_2d(p.x * 0.2, p.y * 0.2) * 12.0 + b * 0.5, _clareira(p, 18.0, 40.0)); h = lerpf(h, 2.0, 1.0 - smoothstep(12.0, 34.0, p.distance_to(Mapa.INICIO))); return h + 40.0 * pow(smoothstep(R - 40.0, R + 40.0, l), 1.7)
		Mapa.GRUTA:
			var h := a * 15.0 + b * 3.0; h = lerpf(h, b * 1.2, _clareira(p, 18.0, 36.0)); h = lerpf(h, b, 1.0 - smoothstep(12.0, 30.0, p.distance_to(Mapa.INICIO))); return h + 62.0 * pow(smoothstep(R - 34.0, R + 14.0, l), 1.4)
		Mapa.CERNE: # o oco da Árvore-Mãe: chão de lenho em anéis, parede que sobe até sumir
			var h := a * 11.0 + b * 1.7 + 1.1 * sin(l * 0.30 + a * 7.0); h = lerpf(h, b * 0.9, _clareira(p, 18.0, 34.0)); h = lerpf(h, 1.0 + b * 0.5, 1.0 - smoothstep(12.0, 28.0, p.distance_to(Mapa.INICIO))); return h + 150.0 * pow(smoothstep(R - 24.0, R + 16.0, l), 1.7)
	var h := -9.0; for q: Array in _ilhas: var d := p.distance_to(q[0]) / float(q[1]); if d < 1.0: h = maxf(h, -9.0 + (float(q[2]) + 9.0) * pow(1.0 - pow(smoothstep(0.30, 1.0, d), 1.3), 0.8))
	return h + b * 1.5 * smoothstep(-9.0, -5.0, h) + a * 1.0
static func teto(x: float, z: float) -> float:
	_r(); var p := Vector2(x, z); var t := 46.0 + _a.get_noise_2d(x + 700.0, z - 300.0) * 22.0 + _b.get_noise_2d(x - 90.0, z + 40.0) * 4.0 + 30.0 * exp(-pow(p.distance_to(Mapa.ARENA) / 52.0, 2.0)); for f in Mapa.FLORES: t += 9.0 * exp(-pow(p.distance_to(f) / 30.0, 2.0))
	return maxf(t - 54.0 * pow(smoothstep(Mapa.RAIO - 46.0, Mapa.RAIO + 14.0, p.length()), 1.3), terreno(x, z) + 1.5)
static func normal_teto(x: float, z: float) -> Vector3: return -Vector3(teto(x - 0.6, z) - teto(x + 0.6, z), 1.2, teto(x, z - 0.6) - teto(x, z + 0.6)).normalized()
static func _c(p: Vector2, d := 0.0) -> Vector3: return Vector3(p.x, terreno(p.x, p.y) + d, p.y)
static func _livre(o: Array, p: Vector2, r: float, folga := 6.0) -> bool:
	if p.length() > Mapa.RAIO - 5 or p.distance_to(Mapa.INICIO) < 17 + r or p.distance_to(Mapa.ARENA) < Mapa.R_ARENA + r: return false
	for f in Mapa.FLORES: if p.distance_to(f) < Mapa.CLAREIRA + r: return false
	for x: Dictionary in o:
		if x.t == Mapa.RAIZ: continue
		if x.t == Mapa.TORA: for q: Vector3 in x.pts: if p.distance_to(Vector2(q.x, q.z)) < r + 10.0: return false
		if p.distance_to(Vector2(x.pts[0].x, x.pts[0].z)) < r + float(x.r[0]) + folga: return false
	return true
static func _lugar(raio := 6.0, de := 0.0) -> Vector2: return Vector2.from_angle(_g.randf() * TAU) * sqrt(_g.randf_range(de, 1.0)) * (Mapa.RAIO - raio)
static func _poe(o: Array, t: int, pts: Array, r: Array, oco := 0.0, mais := {}) -> void: var d := {"t": t, "id": o.size(), "pts": pts, "r": r, "oco": oco}; d.merge(mais); o.append(d)
static func _toras(o: Array, quantas: int, fundo: float) -> void:
	var n := 0
	for i in 900:
		if n >= quantas: break
		var p := _lugar(20.0, 0.06); var r := _g.randf_range(6.5, 8.8); var comp := _g.randf_range(32, 54); var d := Vector2.from_angle(_g.randf() * TAU) * comp * 0.5
		if not _livre(o, p, 14) or not _livre(o, p + d, r + 2) or not _livre(o, p - d, r + 2): continue
		n += 1; var pts: Array = []; for k in 5: var q := p + d * (k / 2.0 - 1.0); pts.append(Vector3(q.x, maxf(terreno(q.x, q.y), 0.0 if Mapa.mundo == Mapa.BREJO else -1e6) + r * fundo, q.y))
		_poe(o, Mapa.TORA, pts, [r, r, r * 1.02, r, r * 0.97], r * 0.78)
static func _pedras(o: Array, quantas: int, a: float, b: float) -> void:
	var n := 0
	for i in 900:
		if n >= quantas: break
		var p := _lugar(10.0); var r := _g.randf_range(a, b); if not _livre(o, p, r): continue
		n += 1; _poe(o, Mapa.PEDRA, [_c(p, -r * 0.25), _c(p, r * 0.25)], [r, r * 0.85])
static func obstaculos() -> Array:
	_r(); _g = RandomNumberGenerator.new(); _g.seed = 700 + Mapa.mundo; var o: Array = []
	match Mapa.mundo:
		Mapa.BREJO: _brejo(o)
		Mapa.CAMPO: _campo(o)
		Mapa.GRUTA: _gruta(o)
		Mapa.COPA: _copa(o)
		Mapa.CERNE: _cerne(o)
	return o
## Mangues de raiz-escora (voa-se por baixo dos arcos), toras boiando, taboas grossas, pedras
static func _brejo(o: Array) -> void:
	var n := 0
	for i in 900:
		if n >= 27: break
		var p := _lugar(12.0); var r := _g.randf_range(2.8, 6.4); if not _livre(o, p, r + 8, 9.0): continue
		n += 1; var pe := maxf(terreno(p.x, p.y), 0.0) + r * 1.5 + _g.randf_range(2, 6); var inc := Vector3(_g.randf_range(-8, 8), 0, _g.randf_range(-8, 8)); var b := Vector3(p.x, pe, p.y)
		_poe(o, Mapa.TRONCO, [b, b + Vector3(inc.x * 0.15, 20, inc.z * 0.15), b + Vector3(inc.x, 135, inc.z)], [r * 1.1, r, r * 0.6])
		var m := _g.randi_range(5, 8); var a0 := _g.randf() * TAU
		for k in m: # escoras: saem do tronco e fincam no lodo
			var a := a0 + k * TAU / m + _g.randf_range(-0.25, 0.25); var alc := r + _g.randf_range(8, 19); var alto := _g.randf_range(4, 13); var tor := _g.randf_range(-0.4, 0.4); var pts: Array = []; var rs: Array = []; var ini := b + Vector3(0, _g.randf_range(0.5, 5.0), 0)
			for j in 9: var t := j / 8.0; var d := Vector2.from_angle(a + tor * t) * lerpf(r * 0.5, alc, t); var q := p + d; pts.append(Vector3(q.x, lerpf(ini.y, minf(terreno(q.x, q.y), 0.0) - 2.5, pow(t, 1.7)) + sin(t * PI) * alto * 0.55, q.y)); rs.append(lerpf(r * 0.30, maxf(0.42, r * 0.13), t))
			_poe(o, Mapa.RAIZ, pts, rs)
	_toras(o, 7, 0.28); _pedras(o, 16, 2.0, 6.0); n = 0
	for i in 1200: # taboas grossas em moitas: haste e espiga
		if n >= 26: break
		var c := _lugar(12.0); if absf(terreno(c.x, c.y) + 0.8) > 1.6 or not _livre(o, c, 5.0): continue
		n += 1
		for k in _g.randi_range(3, 5):
			var p := c + Vector2.from_angle(_g.randf() * TAU) * _g.randf_range(0.5, 5.5); var h := _g.randf_range(15, 31); var inc := Vector3(_g.randf_range(-1, 1), 0, _g.randf_range(-1, 1)) * h * 0.10; var b := _c(p, -0.5); var e := h * 0.20
			_poe(o, Mapa.TALO, [b, b + inc * 0.45 + Vector3.UP * h * 0.55, b + inc + Vector3.UP * (h - e), b + inc * 1.12 + Vector3.UP * h], [0.42, 0.34, 0.85, 0.80], 0.0, {"familia": 0, "alto": h, "espiga": e})
## Flores do tamanho de prédios. chapeu = miolo com pétalas. familia: 0 margarida, 1 girassol, 2 dente-de-leão, 3 papoula, 4 campânula
static func _campo(o: Array) -> void:
	var n := 0
	for i in 500: # cupinzeiros
		if n >= 7: break
		var p := _lugar(24.0, 0.1); var r := _g.randf_range(6.5, 10.0); if not _livre(o, p, r + 4): continue
		n += 1; var h := r * _g.randf_range(2.6, 3.9); var inc := Vector3(_g.randf_range(-3, 3), 0, _g.randf_range(-3, 3)); _poe(o, Mapa.TRONCO, [_c(p, -2.0), _c(p, h * 0.55) + inc * 0.5, _c(p, h) + inc], [r * 1.25, r * 0.78, r * 0.34])
	_pedras(o, 22, 2.5, 11.0); _toras(o, 3, 0.55); n = 0
	for i in 4000:
		if n >= 150: break
		var p := _lugar(9.0); var e := pow(_g.randf(), 1.5); var f: int = [0, 0, 1, 2, 2, 3, 3, 4][_g.randi() % 8]; var h: float = lerpf(9.0, 46.0, e) * [1.0, 1.12, 0.85, 0.82, 0.9][f]; var cr: float = h * _g.randf_range(0.17, 0.26) * [1.0, 1.05, 0.72, 0.9, 0.55][f] + 0.8
		if not _livre(o, p, cr * 0.55, 4.0): continue
		n += 1; var dir := Vector2.from_angle(_g.randf() * TAU); var cu := h * _g.randf_range(0.05, 0.20); var b := _c(p, -0.6); var k1 := b + Vector3(dir.x, 0, dir.y) * cu * 0.25 + Vector3.UP * h * 0.45; var k2 := b + Vector3(dir.x, 0, dir.y) * cu * 0.7 + Vector3.UP * h * 0.82; var t := b + Vector3(dir.x, 0, dir.y) * cu * 1.15 + Vector3.UP * h; var r := h * 0.017 + 0.16
		_poe(o, Mapa.TALO, [b, k1, k2, t], [r * 1.5, r * 1.15, r, r * 1.1], 0.0, {"familia": f, "alto": h, "chapeu": {"c": t, "rx": cr, "ry": cr * [0.20, 0.24, 1.0, 0.55, 0.8][f]}})
## Colunas do chão ao teto, espetos de pedra, cristais e as raízes da Árvore-Mãe que furaram a rocha
static func _gruta(o: Array) -> void:
	var n := 0
	for i in 900:
		if n >= 24: break
		var p := _lugar(26.0); var r := _g.randf_range(2.6, 6.6); if not _livre(o, p, r + 3, 8.0): continue
		n += 1; var b := _c(p, -2.0); var t := Vector3(p.x + _g.randf_range(-4, 4), teto(p.x, p.y) + 3.0, p.y + _g.randf_range(-4, 4)); _poe(o, Mapa.TRONCO, [b, b.lerp(t, 0.25), b.lerp(t, 0.55), b.lerp(t, 0.82), t], [r * 1.7, r * 0.95, r * 0.72, r * 1.0, r * 1.9])
	n = 0
	for i in 300: # raízes que descem do teto, em arco, e entram no chão
		if n >= 9: break
		var p := _lugar(40.0); var q := p + Vector2.from_angle(_g.randf() * TAU) * _g.randf_range(34, 70); if q.length() > Mapa.RAIO - 26 or not _livre(o, p, 4, 3.0) or not _livre(o, q, 4, 3.0): continue
		var ok := true; for k in 9: if p.lerp(q, k / 8.0).distance_to(Mapa.ARENA) < 40: ok = false
		if not ok: continue
		n += 1; var pts: Array = []; var rs: Array = []; var r := _g.randf_range(1.6, 3.0); var tor := _g.randf_range(-9, 9); var y0 := teto(p.x, p.y) + 3.0; var y1 := terreno(q.x, q.y) - 2.0
		for k in 11: var t := k / 10.0; var d := p.lerp(q, t) + (q - p).orthogonal().normalized() * sin(t * PI * 1.5) * tor; pts.append(Vector3(d.x, lerpf(y0, y1, smoothstep(0.0, 1.0, t)) + sin(t * TAU) * 3.0, d.y)); rs.append(lerpf(r, r * 0.45, t))
		_poe(o, Mapa.RAIZ, pts, rs)
	n = 0
	for i in 1600:
		if n >= 78: break
		var p := _lugar(18.0); var h := lerpf(4.0, 24.0, pow(_g.randf(), 1.7)); var r := h * _g.randf_range(0.10, 0.17) + 0.4; if not _livre(o, p, r, 3.0) or h > teto(p.x, p.y) - terreno(p.x, p.y) - 9.0: continue
		n += 1; var b := _c(p, -1.0); _poe(o, Mapa.PONTA, [b, b + Vector3(_g.randf_range(-0.5, 0.5), h * 0.5, _g.randf_range(-0.5, 0.5)), b + Vector3(_g.randf_range(-1, 1), h, _g.randf_range(-1, 1))], [r, r * 0.5, 0.10], 0.0, {"cima": 1.0})
	n = 0
	for i in 1600:
		if n >= 92: break
		var p := _lugar(18.0); var y := teto(p.x, p.y); var vao := y - terreno(p.x, p.y); var h := minf(lerpf(5.0, 30.0, pow(_g.randf(), 1.6)), vao - 12.0); if h < 4.0: continue
		var r := h * _g.randf_range(0.08, 0.14) + 0.4; n += 1; var b := Vector3(p.x, y + 1.0, p.y); _poe(o, Mapa.PONTA, [b, b + Vector3(0, -h * 0.5, 0), b + Vector3(_g.randf_range(-0.6, 0.6), -h, _g.randf_range(-0.6, 0.6))], [r, r * 0.48, 0.08], 0.0, {"cima": -1.0})
	n = 0
	for i in 900: # drusas: o primeiro cristal de cada moita é o maior
		if n >= 26: break
		var p := _lugar(20.0); if not _livre(o, p, 4.0, 4.0): continue
		n += 1; var a0 := _g.randf() * TAU; var fam := _g.randi() % 3
		for k in _g.randi_range(3, 6): var a := a0 + k * 1.9; var h := _g.randf_range(9, 19) if k == 0 else _g.randf_range(3.5, 9.0); var inc := Vector3(cos(a), 0, sin(a)) * (0.12 if k == 0 else _g.randf_range(0.4, 0.9)); var b := _c(p + Vector2(cos(a), sin(a)) * (0.0 if k == 0 else 2.2), -1.0); var d := (Vector3.UP + inc).normalized(); var r := h * _g.randf_range(0.10, 0.15) + 0.25; _poe(o, Mapa.CRISTAL, [b, b + d * h * 0.84, b + d * h], [r, r * 0.95, 0.12], 0.0, {"familia": fam})
	_pedras(o, 24, 1.6, 6.5)
## Fibras em pé do chão ao alto, costelas que descem da parede, galerias caídas, lascas, orelhas-de-pau e bolhas de âmbar
static func _cerne(o: Array) -> void:
	var n := 0
	for i in 700:
		if n >= 15: break
		var p := _lugar(26.0, 0.1); var r := _g.randf_range(2.4, 5.4); if not _livre(o, p, r + 4, 11.0): continue
		n += 1; var b := _c(p, -2.0); var t := Vector3(p.x + _g.randf_range(-10, 10), 135.0, p.y + _g.randf_range(-10, 10)); _poe(o, Mapa.TRONCO, [b, b.lerp(t, 0.08), b.lerp(t, 0.3), b.lerp(t, 0.6), t], [r * 1.8, r * 1.05, r * 0.8, r * 0.95, r * 1.5])
		for k in _g.randi_range(1, 3): # orelhas-de-pau na fibra
			var a := _g.randf() * TAU; var y := _g.randf_range(9, 40); var c := b.lerp(t, y / 135.0); var cr := _g.randf_range(3.0, 6.5); var d := Vector3(cos(a), 0, sin(a)); var q := c + d * (r + cr * 0.62); if Vector2(q.x, q.z).distance_to(Mapa.ARENA) < Mapa.R_ARENA + cr: continue
			_poe(o, Mapa.COGUMELO, [c, q], [0.7, 0.5], 0.0, {"familia": 3, "chapeu": {"c": q, "rx": cr, "ry": cr * 0.24}})
	n = 0
	for i in 500: # costelas: nascem na parede, no alto, e fincam no chão
		if n >= 13: break
		var a := (n + _g.randf_range(-0.3, 0.3)) * TAU / 13.0; var p := Vector2.from_angle(a) * (Mapa.RAIO - 3.0); var q := Vector2.from_angle(a + _g.randf_range(-0.45, 0.45)) * _g.randf_range(66, 100); if not _livre(o, q, 3.0, 5.0): continue
		n += 1; var pts: Array = []; var rs: Array = []; var r := _g.randf_range(2.6, 4.6); var alto := _g.randf_range(34, 62); var y1 := terreno(q.x, q.y) - 2.5
		for k in 11: var t := k / 10.0; var d := p.lerp(q, pow(t, 0.75)); pts.append(Vector3(d.x, lerpf(alto, y1, pow(t, 1.9)) + sin(t * PI) * 5.0, d.y)); rs.append(lerpf(r * 1.3, r * 0.5, t))
		_poe(o, Mapa.RAIZ, pts, rs, 0.0, {"familia": 0})
	_toras(o, 5, 0.55); n = 0
	for i in 1300: # lascas
		if n >= 46: break
		var p := _lugar(18.0); var h := lerpf(3.5, 19.0, pow(_g.randf(), 1.7)); var r := h * _g.randf_range(0.09, 0.15) + 0.35; if not _livre(o, p, r, 3.0): continue
		n += 1; var b := _c(p, -1.0); var inc := Vector3(_g.randf_range(-1, 1), 0, _g.randf_range(-1, 1)) * h * 0.22; _poe(o, Mapa.PONTA, [b, b + inc * 0.4 + Vector3.UP * h * 0.5, b + inc + Vector3.UP * h], [r, r * 0.55, 0.10], 0.0, {"cima": 1.0})
	_pedras(o, 20, 1.5, 5.2)
## Galhos da Árvore-Mãe furando o mar de nuvens, ligando ilhas de folhagem
static func _copa(o: Array) -> void:
	var c := Mapa.ARENA
	for i in range(1, _ilhas.size()): # um galho grosso da coroa até cada flor, e entre ilhas vizinhas
		var a: Vector2 = _ilhas[i][0]; var b := c; var grosso := i >= 2 and i <= 4 or i == 1
		if not grosso:
			var m := 1e9; for j in _ilhas.size(): if j != i: var q: Vector2 = _ilhas[j][0]; var d := q.distance_to(a) - (30.0 if j == 0 else 0.0); if d < m and (j < i or d > 24): m = d; b = q
		if a.distance_to(b) > 130 and not grosso: continue
		var e := (a - b).normalized(); var ra: float = 26.0 if grosso else 5.0; var p0 := b + e * (43.0 if b == c else 14.0); var p1 := a - e * ra; if p0.distance_to(p1) < 12: continue
		var L := p0.distance_to(p1); var alto := _g.randf_range(9, 18) if grosso else _g.randf_range(4, 15); var tor := _g.randf_range(-0.16, 0.16) * L; var r := _g.randf_range(4.2, 5.4) if grosso else _g.randf_range(1.6, 3.0); var pts: Array = []; var rs: Array = []; var nn := 12 if grosso else 8
		for k in nn + 1: var t := k / float(nn); var q := p0.lerp(p1, t) + e.orthogonal() * sin(t * PI) * tor; pts.append(Vector3(q.x, lerpf(terreno(p0.x, p0.y) - 3.0, terreno(p1.x, p1.y) - 2.0, t) + sin(t * PI) * alto + sin(t * PI * 3.0 + i) * 1.6, q.y)); rs.append(lerpf(r, r * 0.55, t))
		_poe(o, Mapa.RAIZ, pts, rs, 0.0, {"familia": 0})
		for k in _g.randi_range(3, 5) if grosso else _g.randi_range(1, 3): # ramos que sobem
			var at: Vector3 = pts[_g.randi_range(2, nn - 2)]; if Vector2(at.x, at.z).distance_to(c) < 50: continue
			_ramo(o, at, r * 0.42, _g.randf_range(12, 27))
	var n := 0
	for i in 700: # pontas de árvores vizinhas
		if n >= 20: break
		var p := _lugar(9.0); if not _livre(o, p, 6.0, 10.0): continue
		n += 1; var h := _g.randf_range(17, 42); var r := _g.randf_range(1.3, 2.9); var inc := Vector3(_g.randf_range(-5, 5), 0, _g.randf_range(-5, 5)); var b := Vector3(p.x, minf(terreno(p.x, p.y), 0.0) - 8.0, p.y); var t := Vector3(p.x, h, p.y) + inc; _poe(o, Mapa.TRONCO, [b, b.lerp(t, 0.5) - inc * 0.2, t], [r * 1.3, r, r * 0.35])
		for k in _g.randi_range(2, 4): _ramo(o, b.lerp(t, _g.randf_range(0.5, 0.9)) - inc * 0.1, r * 0.45, _g.randf_range(8, 17))
static func _ramo(o: Array, de: Vector3, r: float, comp: float) -> void:
	var a := _g.randf() * TAU; var d := Vector3(cos(a), _g.randf_range(0.5, 1.3), sin(a)).normalized(); var pts: Array = []; var rs: Array = []; var p := de
	for k in 6: pts.append(p); rs.append(lerpf(r, 0.16, k / 5.0)); p += d * comp / 5.0; d = (d + Vector3(_g.randf_range(-0.3, 0.3), _g.randf_range(-0.05, 0.25), _g.randf_range(-0.3, 0.3))).normalized()
	for q: Vector3 in pts: if Vector2(q.x, q.z).distance_to(Mapa.ARENA) < Mapa.R_ARENA + 2.0 and q.y > 14.0: return
	_poe(o, Mapa.RAIZ, pts, rs, 0.0, {"familia": 1})
static func ilhas() -> Array: _r(); return _ilhas  # copa: [centro, raio, altura]
## Gruta: teias armadas entre colunas {c: centro, n: normal, r: raio}. As nove primeiras guardam as sementes.
static func teias() -> Array:
	_r(); if Mapa.mundo != Mapa.GRUTA or not _teias.is_empty(): return _teias
	var cand: Array = []; var ob := Mapa.obstaculos(); var g := RandomNumberGenerator.new(); g.seed = 5
	for o: Dictionary in ob:
		if o.t != Mapa.TRONCO and o.t != Mapa.RAIZ: continue
		for k in 26:
			var i := g.randi_range(0, o.pts.size() - 2); var base: Vector3 = (o.pts[i] as Vector3).lerp(o.pts[i + 1], g.randf()); var rr: float = lerpf(o.r[i], o.r[i + 1], 0.5); var a := g.randf() * TAU; var d := Vector3(cos(a), 0, sin(a)); var r := g.randf_range(4.2, 7.0); var c := base + d * (rr + r * 0.92)
			if Vector2(c.x, c.z).distance_to(Mapa.ARENA) < Mapa.R_ARENA + 4 or c.y - r < Mapa.altura(c.x, c.z) + 2.5 or c.y > 30.0 or c.y + r > teto(c.x, c.z) - 2.0: continue
			var n := d.cross(Vector3.UP).rotated(Vector3.UP, g.randf_range(-0.2, 0.2)); var ok := (Mapa.colide(c, r * 0.72)[1] as Vector3).length() < 0.01 and (Mapa.colide(c + n * 5.0, 1.6)[1] as Vector3).length() < 0.01 and (Mapa.colide(c - n * 5.0, 1.6)[1] as Vector3).length() < 0.01
			if ok: cand.append({"c": c, "n": n, "r": r})
	var usa := func(q: Dictionary, sep: float) -> bool:
		for x: Dictionary in _teias: if (x.c as Vector3).distance_to(q.c) < sep: return false
		return true
	for f in Mapa.FLORES:
		var l := cand.duplicate(); l.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return absf(Vector2(a.c.x, a.c.z).distance_to(f) - 48.0) < absf(Vector2(b.c.x, b.c.z).distance_to(f) - 48.0)); var n := 0
		for q: Dictionary in l:
			if n >= 3: break
			if usa.call(q, 24.0): _teias.append(q); n += 1
	for q: Dictionary in cand:
		if _teias.size() >= 26: break
		if usa.call(q, 17.0): _teias.append(q)
	return _teias
static func sementes() -> Array:
	var out: Array = []; var alc := 60.0 if Mapa.mundo != Mapa.CERNE else 46.0; var cota := 3 if Mapa.mundo != Mapa.CERNE else 1; var cand: Array = []; var g := RandomNumberGenerator.new(); g.seed = 12
	if Mapa.mundo == Mapa.GRUTA: for i in mini(9, teias().size()): out.append(teias()[i].c)
	if not out.is_empty(): return out
	if Mapa.mundo == Mapa.CAMPO:
		for o: Dictionary in Mapa.obstaculos():
			if o.has("chapeu") and o.alto > 20.0 and o.familia != 2: cand.append((o.chapeu.c as Vector3) + Vector3.UP * (float(o.chapeu.ry) + 3.0))
	else:
		for i in 900:
			var p := Vector2.from_angle(g.randf() * TAU) * sqrt(g.randf()) * (Mapa.RAIO - 22.0); var h := g.randf_range(4, 8) if Mapa.mundo == Mapa.BREJO else (g.randf_range(3, 7) if Mapa.mundo == Mapa.CERNE else g.randf_range(9, 20))
			if Mapa.mundo != Mapa.BREJO or Mapa.molhado(p.x, p.y): cand.append(Vector3(p.x, Mapa.altura(p.x, p.y) + h, p.y))
	cand = cand.filter(func(c: Vector3) -> bool: return (Mapa.colide(c, 2.6)[1] as Vector3).length() < 0.01 and Vector2(c.x, c.z).distance_to(Mapa.ARENA) > Mapa.R_ARENA and Vector2(c.x, c.z).length() < Mapa.RAIO - 16.0)
	for f in Mapa.FLORES:
		var l := cand.duplicate(); l.sort_custom(func(a: Vector3, b: Vector3) -> bool: return absf(Vector2(a.x, a.z).distance_to(f) - alc) < absf(Vector2(b.x, b.z).distance_to(f) - alc)); var n := 0
		for c: Vector3 in l:
			if n >= cota: break
			var ok := true; for s: Vector3 in out: if s.distance_to(c) < 34.0: ok = false
			if ok: out.append(c); n += 1
	return out
