class_name Mapa
## A mata vista da altura de um besouro. FONTE DA VERDADE do relevo e dos obstáculos: a regra colide com isto e a arte modela em cima disto.
## Unidade = 1 altura do herói. Y para cima. Mundo = círculo de raio 250.
## São seis terras. `troca(m)` escolhe a terra; tudo o mais (relevo, obstáculos, sementes, caminhos) passa a responder por ela.
enum { MATA, BREJO, CAMPO, GRUTA, COPA, CERNE }
enum { TRONCO, RAIZ, TORA, COGUMELO, PEDRA, TALO, PONTA, CRISTAL }  # TALO: haste fina (taboa, flor do campo); PONTA: estalagmite ou estalactite
const NOMES := ["mata", "brejo", "campo", "gruta", "copa", "cerne"]
const TERRAS := [
	{"raio": 250.0, "inicio": Vector2(0, 192), "flores": [Vector2(96, 122), Vector2(146, -14), Vector2(72, -138), Vector2(-80, -132), Vector2(-142, 20)], "arena": Vector2(0, 74), "teto": 46.0},
	{"raio": 205.0, "inicio": Vector2(0, 168), "flores": [Vector2(122, 58), Vector2(34, -134), Vector2(-126, 12)], "arena": Vector2(0, 0), "teto": 46.0},
	{"raio": 215.0, "inicio": Vector2(-20, 176), "flores": [Vector2(-132, 40), Vector2(-30, -140), Vector2(130, 4)], "arena": Vector2(8, 10), "teto": 58.0},
	{"raio": 165.0, "inicio": Vector2(0, 138), "flores": [Vector2(96, 44), Vector2(28, -108), Vector2(-100, 6)], "arena": Vector2(0, -4), "teto": 90.0},
	{"raio": 205.0, "inicio": Vector2(0, 172), "flores": [Vector2(-124, 46), Vector2(-46, -130), Vector2(126, -26)], "arena": Vector2(0, 0), "teto": 66.0},
	{"raio": 150.0, "inicio": Vector2(0, 122), "flores": [Vector2(92, 22), Vector2(-94, 16), Vector2(-6, -104)], "arena": Vector2(0, 0), "teto": 58.0},
]
const ARVORE := Vector2(0, 0); const R_ARVORE := 24.0; const CLAREIRA := 27.0; const R_ARENA := 46.0
static var mundo := 0; static var RAIO := 250.0; static var INICIO := Vector2(0, 192); static var ARENA := Vector2(0, 74); static var TETO := 46.0
static var FLORES: Array[Vector2] = [Vector2(96, 122), Vector2(146, -14), Vector2(72, -138), Vector2(-80, -132), Vector2(-142, 20)]
static var _ru: FastNoiseLite; static var _rm: FastNoiseLite; static var _obs: Array = []; static var _grade := {}
const CEL := 16.0
static func troca(m: int) -> void:
	if m == mundo: return
	mundo = m; var t: Dictionary = TERRAS[m]; RAIO = t.raio; INICIO = t.inicio; ARENA = t.arena; TETO = t.teto; FLORES.assign(t.flores); _obs = []; _grade = {}; _liv = {}; _sem = []; _pep = []; _sant = Vector3.INF
static func _r() -> void:
	if _ru: return
	_ru = FastNoiseLite.new(); _ru.seed = 11; _ru.frequency = 0.0075; _ru.fractal_octaves = 4; _rm = FastNoiseLite.new(); _rm.seed = 5; _rm.frequency = 0.045; _rm.fractal_octaves = 3
## Superfície em que se anda e se bate: o chão, a flor d'água no brejo, o mar de nuvens na copa.
static func altura(x: float, z: float) -> float: return _mata(x, z) if mundo == MATA else maxf(MapaTerras.terreno(x, z), 0.0) if mundo in [BREJO, COPA] else MapaTerras.terreno(x, z)
## Só na gruta há teto; nas outras terras é o céu.
static func teto(x: float, z: float) -> float: return MapaTerras.teto(x, z) if mundo == GRUTA else 1e6
static func molhado(x: float, z: float) -> bool: return mundo == BREJO and MapaTerras.terreno(x, z) < 0.0
static func _mata(x: float, z: float) -> float:
	_r(); var h := _ru.get_noise_2d(x, z) * 17.0 + _rm.get_noise_2d(x, z) * 2.2; var p := Vector2(x, z)
	for f in FLORES: h = lerpf(h, _ru.get_noise_2d(f.x, f.y) * 10.0, 1.0 - smoothstep(14.0, 40.0, p.distance_to(f)))
	h = lerpf(h, 0.0, 1.0 - smoothstep(12.0, 34.0, p.distance_to(INICIO)))
	h += 13.0 * exp(-pow(p.length() / 42.0, 2.0)) + 46.0 * pow(smoothstep(205.0, 268.0, p.length()), 1.6)  # pé da Árvore-Mãe e borda do vale
	return h
static func normal(x: float, z: float) -> Vector3: return Vector3(altura(x - 0.6, z) - altura(x + 0.6, z), 1.2, altura(x, z - 0.6) - altura(x, z + 0.6)).normalized()
## Obstáculos: {t, id, pts: [Vector3...], r: [raio em cada ponto], oco: raio interno ou 0, chapeu: {c, rx, ry} no cogumelo}
static func obstaculos() -> Array:
	if not _obs.is_empty(): return _obs
	if mundo != MATA: _obs = MapaTerras.obstaculos(); _indexa(); _firma_santuario(); return _obs
	_r(); var g := RandomNumberGenerator.new(); g.seed = 77; var ch := func(p: Vector2, d := 0.0) -> Vector3: return Vector3(p.x, altura(p.x, p.y) + d, p.y)
	var livre := func(p: Vector2, r: float) -> bool:
		if p.length() > RAIO - 6 or p.length() < R_ARVORE + r + 16 or p.distance_to(INICIO) < 18 + r: return false
		for f in FLORES: if p.distance_to(f) < CLAREIRA + r: return false
		for o: Dictionary in _obs:
			if o.t == TORA: for q: Vector3 in o.pts: if p.distance_to(Vector2(q.x, q.z)) < r + 10.0: return false
			if o.t != RAIZ and p.distance_to(Vector2(o.pts[0].x, o.pts[0].z)) < r + float(o.r[0]) + (3.0 if o.t == COGUMELO else 7.0): return false
		return true
	_obs.append({"t": TRONCO, "id": 0, "pts": [ch.call(ARVORE, -6.0), ch.call(ARVORE, 40.0), ch.call(ARVORE, 220.0)], "r": [R_ARVORE + 7.0, R_ARVORE, R_ARVORE - 6.0], "oco": 0.0})
	for i in 11: # raízes da Árvore-Mãe, em arco: dá para voar por baixo
		var a := i * TAU / 11.0 + g.randf_range(-0.15, 0.15); var alc := g.randf_range(58, 92); var alto := g.randf_range(9, 20); var tor := g.randf_range(-0.5, 0.5); var pts: Array = []; var rs: Array = []
		for k in 11: var t := k / 10.0; var d := Vector2.from_angle(a + tor * t * t) * lerpf(R_ARVORE - 3, alc, t); pts.append(ch.call(d, (1.0 - t) * alto * 1.4 + sin(t * PI * 2.0 + 0.4) * alto * 0.55 * (1.0 - t * 0.6) - t * 3.0)); rs.append(lerpf(6.5, 1.3, t))
		_obs.append({"t": RAIZ, "id": _obs.size(), "pts": pts, "r": rs, "oco": 0.0})
	var n := 0
	for i in 900:
		if n >= 46: break
		var p := Vector2.from_angle(g.randf() * TAU) * sqrt(g.randf()) * (RAIO - 8); var r := g.randf_range(4.0, 10.5)
		if not livre.call(p, r + 3): continue
		n += 1; var inc := Vector3(g.randf_range(-9, 9), 0, g.randf_range(-9, 9)); _obs.append({"t": TRONCO, "id": _obs.size(), "pts": [ch.call(p, -4.0), ch.call(p, 22.0) + inc * 0.12, ch.call(p, 170.0) + inc], "r": [r * 1.5, r, r * 0.7], "oco": 0.0})
		for k in g.randi_range(2, 4): # raízes menores do tronco
			var a := g.randf() * TAU; var pts: Array = []; var rs: Array = []; var alc := r * g.randf_range(2.2, 3.6)
			for j in 6: var t := j / 5.0; var d := p + Vector2.from_angle(a + t * 0.5) * lerpf(r * 0.8, alc, t); pts.append(ch.call(d, r * 0.75 * pow(1.0 - t, 1.6) - t * 0.8)); rs.append(lerpf(r * 0.34, 0.5, t))
			_obs.append({"t": RAIZ, "id": _obs.size(), "pts": pts, "r": rs, "oco": 0.0})
	n = 0
	for i in 600: # toras ocas: túneis de voo
		if n >= 9: break
		var p := Vector2.from_angle(g.randf() * TAU) * sqrt(g.randf_range(0.08, 0.85)) * RAIO; var r := g.randf_range(6.5, 9.0); var a := g.randf() * TAU; var comp := g.randf_range(34, 58); var d := Vector2.from_angle(a) * comp * 0.5
		if not livre.call(p, 14) or not livre.call(p + d, r + 2) or not livre.call(p - d, r + 2): continue
		n += 1; var pts: Array = []
		for k in 5: var q := p + d * (k / 2.0 - 1.0); pts.append(ch.call(q, r * 0.55))
		_obs.append({"t": TORA, "id": _obs.size(), "pts": pts, "r": [r, r, r * 1.02, r, r * 0.97], "oco": r * 0.78})
	n = 0
	for i in 2500:
		if n >= 150: break
		var p := Vector2.from_angle(g.randf() * TAU) * sqrt(g.randf()) * (RAIO - 12); var e := pow(g.randf(), 2.2); var h := lerpf(3.0, 26.0, e); var r := h * g.randf_range(0.05, 0.085) + 0.12; var cr := h * g.randf_range(0.3, 0.55)
		if not livre.call(p, cr * 0.7 + 0.5): continue
		n += 1; var t: Vector3 = ch.call(p, h) + Vector3(g.randf_range(-1, 1), 0, g.randf_range(-1, 1)) * h * 0.08; _obs.append({"t": COGUMELO, "id": _obs.size(), "pts": [ch.call(p, -0.5), t], "r": [r * 1.3, r], "oco": 0.0, "chapeu": {"c": t, "rx": cr, "ry": cr * g.randf_range(0.3, 0.6)}, "familia": g.randi() % 3})
	n = 0
	for i in 800:
		if n >= 42: break
		var p := Vector2.from_angle(g.randf() * TAU) * sqrt(g.randf()) * (RAIO - 10); var r := g.randf_range(1.8, 7.0)
		if not livre.call(p, r): continue
		n += 1; _obs.append({"t": PEDRA, "id": _obs.size(), "pts": [ch.call(p, -r * 0.25), ch.call(p, r * 0.25)], "r": [r, r * 0.85], "oco": 0.0})
	_indexa(); _firma_santuario(); return _obs
static func _indexa() -> void:
	for o: Dictionary in _obs: _na_grade(o)
static func _na_grade(o: Dictionary) -> void:
	var b := AABB(o.pts[0], Vector3.ZERO); var m := 0.0
	for i in o.pts.size(): b = b.expand(o.pts[i]); m = maxf(m, o.r[i])
	if o.has("chapeu"): m = maxf(m, o.chapeu.rx)
	b = b.grow(m + 2.5)
	for x in range(floori(b.position.x / CEL), floori(b.end.x / CEL) + 1): for z in range(floori(b.position.z / CEL), floori(b.end.z / CEL) + 1):
		var k := Vector2i(x, z); if not _grade.has(k): _grade[k] = []
		_grade[k].append(o)
static func perto(p: Vector3) -> Array: obstaculos(); return _grade.get(Vector2i(floori(p.x / CEL), floori(p.z / CEL)), [])
## Empurra uma esfera para fora de tudo. Devolve [posição, normal somada, distância livre até a superfície mais próxima]
static func colide(p: Vector3, r: float) -> Array:
	var n := Vector3.ZERO; var livre := 99.0; var h := altura(p.x, p.z)
	if p.y - h < r: var nn := normal(p.x, p.z); p.y = h + r; n += nn
	livre = p.y - h - r
	if mundo == GRUTA:
		var tt := teto(p.x, p.z); if p.y + r > tt: p.y = tt - r; n += MapaTerras.normal_teto(p.x, p.z)
		livre = minf(livre, tt - p.y - r)
	for o: Dictionary in perto(p):
		for i in o.pts.size() - 1:
			var a: Vector3 = o.pts[i]; var ab: Vector3 = o.pts[i + 1] - a; var t := clampf((p - a).dot(ab) / ab.length_squared(), 0, 1); var d := p - (a + ab * t); var l := d.length(); var rr := lerpf(o.r[i], o.r[i + 1], t)
			if l < 0.001: continue
			if o.oco > 0.0:
				if t <= 0.0 or t >= 1.0: continue
				var eixo := ab.normalized(); d -= eixo * d.dot(eixo); l = maxf(0.001, d.length())
				if l < o.oco:
					livre = minf(livre, o.oco - l - r); if l > o.oco - r: p -= d / l * (l - (o.oco - r)); n -= d / l
				elif l < rr + r: if l < (o.oco + rr) * 0.5: p -= d / l * (l - (o.oco - r)); n -= d / l
				if l >= (o.oco + rr) * 0.5 and l < rr + r: p += d / l * (rr + r - l); n += d / l
				if l > rr: livre = minf(livre, l - rr - r)
				continue
			if l < rr + r: p += d / l * (rr + r - l); n += d / l
			livre = minf(livre, l - rr - r)
		if o.has("chapeu"):
			var c: Dictionary = o.chapeu; var e := Vector3(c.rx + r, c.ry + r, c.rx + r); var q: Vector3 = (p - (c.c as Vector3)) / e; var l := q.length()
			if l < 1.0 and l > 0.001 and p.y > c.c.y - c.ry * 0.35: var nn := (q / e).normalized(); p = c.c + q / l * e; n += nn
			livre = minf(livre, (l - 1.0) * minf(c.rx, c.ry))
	return [p, n, maxf(0.0, livre)]
## Caminho de voo entre dois pontos (A* em grade de 3 m, só olha as células que precisa)
static var _liv := {}
static func _cel(c: Vector3i) -> bool:
	if _liv.has(c): return _liv[c]
	var p := Vector3(c) * 3.0; var ok := p.y > altura(p.x, p.z) + 1.3 and p.y < (46.0 if mundo == MATA else altura(p.x, p.z) + TETO) and Vector2(p.x, p.z).length() < RAIO - 6.0 and (colide(p, 1.0)[1] as Vector3).length() < 0.01
	_liv[c] = ok; return ok
static func _perto_livre(p: Vector3) -> Vector3i:
	var c := Vector3i((p / 3.0).round()); var m := c; var d := 1e9
	for x in range(-2, 3):
		for y in range(-1, 4):
			for z in range(-2, 3):
				var q := c + Vector3i(x, y, z); var l := (Vector3(q) * 3.0).distance_to(p)
				if l < d and _cel(q) and _reta(p, Vector3(q) * 3.0): d = l; m = q
	return m
static func _reta(a: Vector3, b: Vector3) -> bool:
	var n := ceili(a.distance_to(b) / 1.2)
	for k in n: if (colide(a.lerp(b, (k + 0.5) / n), 0.5)[1] as Vector3).length() > 0.01: return false
	return true
static func caminho(a: Vector3, b: Vector3, limite := 9000) -> PackedVector3Array: var s := busca(a, b, limite); busca_anda(s, limite); return busca_rota(s)
## a mesma busca em fatias, para quem pode começar antes de precisar: busca_anda(s, 24) por passo até devolver true; o resultado é igual ao de caminho()
static func busca(a: Vector3, b: Vector3, limite := 9000) -> Dictionary:
	var i := _perto_livre(a); return {"b": b, "i": i, "f": _perto_livre(b), "veio": {i: i}, "g": {i: 0.0}, "heap": [[0.0, i]], "melhor": i, "md": 1e9, "n": 0, "limite": limite, "fim": false}
static func busca_anda(s: Dictionary, quantos: int) -> bool:
	if s.fim: return true
	var f: Vector3i = s.f; var veio: Dictionary = s.veio; var g: Dictionary = s.g; var heap: Array = s.heap; var melhor: Vector3i = s.melhor; var md: float = s.md; var n: int = s.n; var ate := mini(s.limite, n + quantos); var chegou := false
	while not heap.is_empty() and n < ate:
		n += 1; var u: Vector3i = _tira(heap)[1]; var h := Vector3(u - f).length()
		if h < md: md = h; melhor = u
		if u == f: chegou = true; break
		for v: Vector3i in VIZ:
			var w := u + v; var custo: float = g[u] + Vector3(v).length() + absf(v.y) * 0.25
			if custo < g.get(w, 1e9) - 0.001 and _cel(w) and (absi(v.x) + absi(v.y) + absi(v.z) == 1 or (colide(Vector3(u + w) * 1.5, 0.9)[1] as Vector3).length() < 0.01): g[w] = custo; veio[w] = u; _poe(heap, [custo + Vector3(w - f).length() * 1.25, w])
	s.melhor = melhor; s.md = md; s.n = n; s.fim = chegou or heap.is_empty() or n >= int(s.limite); return s.fim
static func busca_rota(s: Dictionary) -> PackedVector3Array:
	var i: Vector3i = s.i; var b: Vector3 = s.b; var md: float = s.md; var veio: Dictionary = s.veio; var r := PackedVector3Array(); var c: Vector3i = s.melhor
	while c != i: r.append(Vector3(c) * 3.0); c = veio[c]
	r.reverse()
	if md < 2.0 or (not r.is_empty() and _reta(r[-1], b)): r.append(b)
	return r
const VIZ: Array[Vector3i] = [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1), Vector3i(1, 0, 1), Vector3i(1, 0, -1), Vector3i(-1, 0, 1), Vector3i(-1, 0, -1), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(1, 1, 0), Vector3i(-1, 1, 0), Vector3i(0, 1, 1), Vector3i(0, 1, -1), Vector3i(1, -1, 0), Vector3i(-1, -1, 0), Vector3i(0, -1, 1), Vector3i(0, -1, -1)]
static func _poe(h: Array, e: Array) -> void:
	h.append(e); var k := h.size() - 1
	while k > 0:
		var p := (k - 1) / 2
		if h[p][0] <= h[k][0]: return
		var t: Variant = h[p]; h[p] = h[k]; h[k] = t; k = p
static func _tira(h: Array) -> Array:
	var r: Array = h[0]; var u: Array = h.pop_back()
	if h.is_empty(): return r
	h[0] = u; var k := 0; var n := h.size()
	while true:
		var m := k; var e := 2 * k + 1
		if e < n and h[e][0] < h[m][0]: m = e
		if e + 1 < n and h[e + 1][0] < h[m][0]: m = e + 1
		if m == k: break
		var t: Variant = h[m]; h[m] = h[k]; h[k] = t; k = m
	return r
## o santuário: um só por terra, no chão, perto de onde se chega. É onde o âmbar vira casca
static var _sant := Vector3.INF
static func santuario() -> Vector3:
	if _sant == Vector3.INF: obstaculos() # montar os obstáculos já escolhe o lugar e firma as pedras
	if _sant != Vector3.INF: return _sant
	var nota := -1e9; var ida := (FLORES[0] - INICIO).normalized()
	for i in 1400: # em espiral a partir da chegada: o lugar mais aberto e mais plano, ao lado do caminho
		var p := INICIO + Vector2.from_angle(i * 2.39996) * (24.0 + (34.0 if mundo != COPA else 80.0) * sqrt(i / 1400.0)); if p.length() > RAIO - 14.0 or p.distance_to(ARENA) < R_ARENA + 8.0: continue
		var y := altura(p.x, p.y); if mundo in [BREJO, COPA] and y < 0.6 or teto(p.x, p.y) - y < 13.0: continue
		if FLORES.any(func(f: Vector2) -> bool: return f.distance_to(p) < CLAREIRA + 6.0): continue
		var c := Vector3(p.x, y, p.y); var baixo := 0.0; for k in 8: var q := p + Vector2.from_angle(k * TAU / 8.0) * 4.2; baixo = maxf(baixo, absf(altura(q.x, q.y) - y))
		var r: Array = colide(c + Vector3.UP * 5.0, 4.4); if (r[1] as Vector3).length() > 0.01: continue
		if sementes().any(func(s: Vector3) -> bool: return s.distance_to(c) < 12.0): continue
		var n := minf(float(r[2]), 9.0) - baixo * 5.0 - absf(p.distance_to(INICIO) - 36.0) * 0.12 + 2.0 * (p - INICIO).normalized().dot(ida); if n > nota: nota = n; _sant = c
	if _sant == Vector3.INF: _sant = Vector3(INICIO.x, altura(INICIO.x, INICIO.y - 20.0), INICIO.y - 20.0)
	return _sant
## as seis pedras em pé (a sétima é a porta), no chão do santuário: [transformação, altura, largura]. O desenho e a colisão saem daqui
static func pedras_santuario() -> Array:
	var l: Array = []; var r := RandomNumberGenerator.new(); r.seed = 40 + mundo; var porta := atan2(INICIO.x - santuario().x, INICIO.y - santuario().z)
	for i in range(1, 7): var a := porta + i * TAU / 7.0 + r.randf_range(-0.10, 0.10); var h := r.randf_range(2.1, 3.6); var w := r.randf_range(0.55, 0.80); l.append([Transform3D(Basis(Vector3.UP, a) * Basis(Vector3.RIGHT, r.randf_range(-0.16, -0.05)) * Basis(Vector3.BACK, r.randf_range(-0.08, 0.08)) * Basis.from_scale(Vector3(1.0, 1.0, 0.62)), Vector3(sin(a), 0, cos(a)) * r.randf_range(3.35, 3.65)), h, w])
	return l
static func _firma_santuario() -> void: # só na grade: a lista de obstáculos é a da arte, e não muda
	var c := santuario(); _na_grade({"t": PEDRA, "id": -1, "pts": [c + Vector3.DOWN, c + Vector3.UP * 1.3, c + Vector3.UP * 4.2], "r": [0.9, 0.9, 0.7], "oco": 0.0})
	for p: Array in pedras_santuario(): var t: Transform3D = p[0]; _na_grade({"t": PEDRA, "id": -1, "pts": [c + t * Vector3.DOWN, c + t * (Vector3.UP * (float(p[1]) - 0.3))], "r": [float(p[2]) * 0.85, float(p[2]) * 0.6], "oco": 0.0})
## gotas de âmbar escondidas pela terra: perto do chão, das cascas e dos cantos, sempre em lugar livre
static var _pep: Array = []
static func pepitas() -> Array:
	if not _pep.is_empty(): return _pep
	var g := RandomNumberGenerator.new(); g.seed = 31 + mundo; var quer := 12 if mundo == CERNE else 20
	for i in 4000:
		if _pep.size() >= quer: break
		var p := Vector2.from_angle(g.randf() * TAU) * sqrt(g.randf()) * (RAIO - 20.0); var y := altura(p.x, p.y); if mundo == COPA and y < 0.5: continue
		var c := Vector3(p.x, y + 1.6 + pow(g.randf(), 2.0) * 16.0, p.y); var r := colide(c, 1.2); if (r[1] as Vector3).length() > 0.01 or float(r[2]) > 4.5 and c.y - y > 3.0: continue
		if mundo == CERNE and p.distance_to(ARENA) < R_ARENA: continue
		var ok := true
		for q: Vector3 in _pep: if q.distance_to(c) < 26.0: ok = false
		if ok: _pep.append(c)
	return _pep
## 15 sementes de lume, 3 por flor, em lugares que pedem voo: dentro das toras, sobre chapéus altos, debaixo de raízes
static var _sem: Array = []
static func sementes() -> Array:
	if not _sem.is_empty(): return _sem
	if mundo != MATA: _sem = MapaTerras.sementes(); return _sem
	var cand: Array = []
	for o: Dictionary in obstaculos():
		if o.t == TORA:
			var e: Vector3 = (o.pts[-1] - o.pts[0]).normalized(); var livres := int(_reta(o.pts[2], o.pts[0] - e * 5.0)) + int(_reta(o.pts[2], o.pts[-1] + e * 5.0))
			if livres > 0: cand.append([o.pts[2] as Vector3, 1 + livres])
		elif o.t == COGUMELO and o.chapeu.ry > 2.2: cand.append([(o.chapeu.c as Vector3) + Vector3.UP * (float(o.chapeu.ry) + 1.6), 2])
		elif o.t == RAIZ and float(o.r[0]) > 5.0: var m: Vector3 = o.pts[4]; var h := altura(m.x, m.z); if m.y - float(o.r[4]) - h > 3.5: cand.append([Vector3(m.x, h + 2.2, m.z), 3])
	for f in FLORES:
		var l := cand.filter(func(c: Array) -> bool: var d := Vector2(c[0].x, c[0].z).distance_to(f); return d > 34 and d < 125 and (colide(c[0], 0.9)[1] as Vector3).length() < 0.01)
		l.sort_custom(func(a: Array, b: Array) -> bool: return absf(Vector2(a[0].x, a[0].z).distance_to(f) - 72.0) - a[1] * 9.0 < absf(Vector2(b[0].x, b[0].z).distance_to(f) - 72.0) - b[1] * 9.0); var n := 0
		for c: Array in l:
			if n >= 3: break
			var ok := true
			for s: Vector3 in _sem: if s.distance_to(c[0]) < 38.0: ok = false
			if ok: _sem.append(c[0]); n += 1
	return _sem
## Linha livre entre dois pontos (para mira, inimigos e o olhar do Urutau)
static func ve(a: Vector3, b: Vector3) -> bool:
	var l := a.distance_to(b); var k := maxi(2, ceili(l / 3.0))
	for i in range(1, k):
		var p := a.lerp(b, float(i) / k)
		if p.y < altura(p.x, p.z) or p.y > teto(p.x, p.z): return false
		for o: Dictionary in perto(p):
			if o.has("chapeu"): var q: Vector3 = (p - (o.chapeu.c as Vector3)) / Vector3(o.chapeu.rx, o.chapeu.ry, o.chapeu.rx); if q.length() < 1.0 and q.y > -0.35: return false
			for j in o.pts.size() - 1:
				var pa: Vector3 = o.pts[j]; var ab: Vector3 = o.pts[j + 1] - pa; var t := clampf((p - pa).dot(ab) / ab.length_squared(), 0, 1); var d := p.distance_to(pa + ab * t)
				if d < lerpf(o.r[j], o.r[j + 1], t) and d > o.oco: return false
	return true
