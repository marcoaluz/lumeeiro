class_name Besouro
## Os quatro besouros, um por estilo: o que cada um atira e o que acumula. Noite chama; o corpo de cada um está em HeroiCouraca.
## cad: espera entre tiros (1 = a de sempre; o lume gasto acompanha); forca: dano de cada um; vel: metros por segundo; t: quanto dura; quantos e abre: cacos por tiro e o cone deles; fura: bichos que atravessa; estoura: raio do estouro
const TIRO := {
	"": {"cad": 1.0, "forca": 1.0, "vel": 82.0, "t": 1.1, "quantos": 1, "abre": 0.0, "fura": 0, "estoura": 0.0},
	"ariete": {"cad": 1.7, "forca": 0.42, "vel": 78.0, "t": 0.32, "quantos": 5, "abre": 0.085, "fura": 0, "estoura": 0.0},
	"muralha": {"cad": 3.3, "forca": 3.0, "vel": 60.0, "t": 1.3, "quantos": 1, "abre": 0.0, "fura": 0, "estoura": 3.8},
	"vendaval": {"cad": 0.8, "forca": 0.72, "vel": 104.0, "t": 0.8, "quantos": 1, "abre": 0.0, "fura": 1, "estoura": 0.0},
	"farol": {"cad": 1.9, "forca": 1.7, "vel": 128.0, "t": 0.95, "quantos": 1, "abre": 0.0, "fura": 0, "estoura": 0.0}}
const LANCA := {"farol": 4.6} # força da lança de luz de cada um (3,4 para os outros)
## h.garra, de 0 a 1, é o que cada besouro acumula: embalo (Aríete), rancor (Muralha), vento (Vendaval), mira (Farol)
static func passo(n: Noite) -> void:
	var h: Dictionary = n.h; var v: float = (h.vel as Vector3).length()
	match n.estilo:
		"ariete": h["garra"] = float(h.embalo) / 3.0
		"muralha": h["garra"] = maxf(0.0, float(h.get("garra", 0.0)) - Noite.DT / 40.0) # o rancor esfria devagar
		"vendaval": h["garra"] = move_toward(float(h.get("garra", 0.0)), smoothstep(9.0, 26.0, v), Noite.DT * 2.5)
		"farol": if h.aceso and h.garra < 1.0: h.garra = minf(1.0, h.garra + Noite.DT / (1.1 if v < 7.0 else 2.6)); if h.garra >= 1.0: n._e("mira_firme", h.pos)
		_: h["garra"] = 0.0
## um aperto do gatilho: devolve a espera até o próximo
static func atira(n: Noite, o: Vector3, d: Vector3, alvo: Variant) -> void:
	var h: Dictionary = n.h; var q: Dictionary = TIRO[n.estilo]; var lanca: bool = n.mudas >= 3 and int(h.rajada) % maxi(3, roundi(8.0 / float(q.cad))) == 0
	if n.estilo == "farol" and h.garra >= 1.0: lanca = true; h.garra = 0.0
	if lanca: n.tiros.append({"id": n._novo(), "tipo": "fagulha", "pos": o, "vel": d * 118.0 + h.vel * 0.35, "t": 1.1, "alvo": alvo, "forca": float(LANCA.get(n.estilo, 3.4)), "lanca": true, "jeito": n.estilo}); n._e("lanca", o, d); return
	var lado := d.cross(Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT).normalized(); var cima := lado.cross(d)
	for i in int(q.quantos):
		var a := i * TAU / 5.0 + float(h.rajada); var f := d if q.quantos == 1 else (d + (lado * cos(a) + cima * sin(a)) * float(q.abre)).normalized()
		n.tiros.append({"id": n._novo(), "tipo": "fagulha", "pos": o, "vel": f * float(q.vel) + h.vel * 0.35, "t": q.t, "alvo": alvo if q.quantos == 1 else null, "forca": q.forca, "jeito": n.estilo})
	n._e("tiro", o, d, 1.0)
## quanto um tiro dele vale agora
static func peso(n: Noite, t: Dictionary) -> float:
	if t.get("pisco", false): return 1.0
	if n.estilo == "vendaval": return 0.8 + 0.6 * float(n.h.garra)
	if n.estilo == "farol": return 1.0 + 0.5 * clampf((t.pos as Vector3).distance_to(n.h.pos) / 45.0, 0.0, 1.0) # queima mais de longe
	return 1.0
static func fura(t: Dictionary) -> int: return int(TIRO[t.get("jeito", "")].fura)
## a brasa da Muralha estoura onde bate
static func bateu(n: Noite, t: Dictionary, dano: float) -> void:
	var r: float = TIRO[t.get("jeito", "")].estoura; if r <= 0.0 or t.get("lanca", false): return
	n._e("pedra", t.pos, Vector3.UP, r)
	for b in n.bichos: if b.acao != "morre" and not b.id in t.get("furou", []) and (b.pos as Vector3).distance_to(t.pos) < r + 1.0: n._fere(b, dano * 0.6, ((b.pos as Vector3) - t.pos).normalized())
## Muralha guarda o que apanha (e o que desvia) e o clarão devolve; os outros não mudam nada
static func guarda(n: Noite, quanto: float) -> void: if n.estilo == "muralha": n.h["garra"] = minf(1.0, float(n.h.get("garra", 0.0)) + quanto)
static func clarao(n: Noite) -> float:
	if n.estilo != "muralha": return 1.0
	var g: float = n.h.garra; n.h.garra = 0.0; if g >= 0.99: n._brecha(1.2)
	if g > 0.3: n._e("revide", n.h.pos, Vector3.UP, g)
	return 1.0 + 2.0 * g
## Aríete embalado: a terceira chifrada em diante atordoa quem está em volta
static func embalado(n: Noite) -> void:
	if n.estilo != "ariete" or n.h.embalo < 3: return
	n._e("embalado", n.h.pos, n.h.inv_dir)
	for b in n.bichos: if b.acao != "morre" and (b.pos as Vector3).distance_to(n.h.pos) < 7.0: b.acao = "atordoado"; b.k = 0; b.dur = 1.2; n._fere(b, 18.0, ((b.pos as Vector3) - n.h.pos).normalized())
