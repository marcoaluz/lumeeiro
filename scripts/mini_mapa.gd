class_name MiniMapa
## O mapa do canto. O chão vira uma imagem só, feita uma vez quando a terra é montada, a partir da mesma conta do relevo e dos obstáculos; depois é só um desenho 2D por quadro. Nada de segunda câmera: a Copa e o Brejo não têm folga para isso.
const LADO := 192; const ALCANCE := 95.0 # quanto do mundo cabe do meio até a borda
const TINTA := [[Color(0.05, 0.13, 0.09), Color(0.30, 0.46, 0.27)], [Color(0.07, 0.13, 0.10), Color(0.34, 0.42, 0.24)], [Color(0.20, 0.17, 0.07), Color(0.62, 0.55, 0.27)], [Color(0.05, 0.08, 0.14), Color(0.30, 0.38, 0.52)], [Color(0.07, 0.15, 0.13), Color(0.36, 0.55, 0.42)], [Color(0.11, 0.05, 0.03), Color(0.46, 0.27, 0.16)]]
const AGUA := [Color(0.04, 0.17, 0.20), Color(0.10, 0.13, 0.22)] # a água do Brejo e as nuvens embaixo da Copa
static var _tex: ImageTexture; static var _de := -1; static var meio := 0.0
static func imagem() -> ImageTexture:
	if _tex != null and _de == Mapa.mundo: return _tex
	_de = Mapa.mundo; meio = Mapa.RAIO + 14.0; var im := Image.create_empty(LADO, LADO, false, Image.FORMAT_RGBA8); var cel := meio * 2.0 / LADO; var hs := PackedFloat32Array(); hs.resize(LADO * LADO); var lo := 1e9; var hi := -1e9
	for y in LADO: for x in LADO:
		var p := Vector2((x + 0.5) * cel - meio, (y + 0.5) * cel - meio); var h := -99.0; if p.length() < Mapa.RAIO + 6.0: h = Mapa.altura(p.x, p.y); lo = minf(lo, h); hi = maxf(hi, h)
		hs[y * LADO + x] = h
	hi = minf(hi, lo + 34.0); var t: Array = TINTA[Mapa.mundo]
	for y in LADO: for x in LADO:
		var h := hs[y * LADO + x]; if h < -98.0: continue
		var p := Vector2((x + 0.5) * cel - meio, (y + 0.5) * cel - meio); var v := hs[y * LADO + maxi(0, x - 1)]; var c: Color = (t[0] as Color).lerp(t[1], 0.12 + 0.70 * clampf((h - lo) / maxf(1.0, hi - lo), 0.0, 1.0)); if v > -98.0: c = c.lightened(clampf((h - v) * 0.10, 0.0, 0.25)) if h > v else c.darkened(clampf((v - h) * 0.12, 0.0, 0.35))
		if Mapa.mundo == Mapa.BREJO and Mapa.molhado(p.x, p.y): c = AGUA[0]
		elif Mapa.mundo == Mapa.COPA and h < 0.5: c = AGUA[1]
		c.a = smoothstep(Mapa.RAIO + 5.0, Mapa.RAIO - 6.0, p.length()); im.set_pixel(x, y, c)
	for o: Dictionary in Mapa.obstaculos(): # troncos, pedras e raízes: mais claros, para se saber por onde não passa
		for i in o.pts.size() - 1:
			var a: Vector3 = o.pts[i]; var b: Vector3 = o.pts[i + 1]; if minf(a.y, b.y) - Mapa.altura(a.x, a.z) > 14.0: continue
			var n := maxi(1, ceili(Vector2(a.x - b.x, a.z - b.z).length() / cel)); var r: float = maxf(o.r[i], 0.6)
			for k in n + 1: _pinta(im, a.lerp(b, k / float(n)), r, cel, (t[1] as Color).lightened(0.22))
	_tex = ImageTexture.create_from_image(im); return _tex
static func _pinta(im: Image, p: Vector3, r: float, cel: float, c: Color) -> void:
	var q := Vector2((p.x + meio) / cel, (p.z + meio) / cel); var l := r / cel
	for y in range(floori(q.y - l), floori(q.y + l) + 1): for x in range(floori(q.x - l), floori(q.x + l) + 1):
		if x < 0 or y < 0 or x >= LADO or y >= LADO or (Vector2(x + 0.5, y + 0.5) - q).length() > maxf(l, 0.75): continue
		var v := im.get_pixel(x, y); if v.a > 0.05: im.set_pixel(x, y, Color(v.lerp(c, 0.55), v.a))
