class_name Especial
extends RefCounted
## Os golpes especiais do besouro: a regra. Um golpe por ramo da evolução, e dois caminhos em cada golpe. Só um fica aceso de cada vez; trocar não custa nada.
## A carga enche batendo, desviando na hora e, devagar, com o tempo. Textos e preços em data/noite.json (`especiais`). Quem desenha é GolpesFx; quem muda o corpo é HeroiModelo.
const DT := 1.0 / 60.0
const RAMO := {"raio": "chifre", "abalo": "casca", "trovao": "asas", "enxame": "lanterna"}
const VIAS := {"raio": ["prisma", "agulha"], "abalo": ["espinheiro", "casulo"], "trovao": ["corrente", "tempestade"], "enxame": ["colmeia", "sol"]}
const DURA := {"raio": 1.5, "agulha": 2.0, "trovao": 1.0, "tempestade": 4.4, "abalo": 0.8, "enxame": 7.0, "colmeia": 9.0, "sol": 3.6}
var tem: Array[String] = []; var ativo := ""; var via := {}; var carga := 0.5
## o que está no ar agora, para a regra e para o desenho
var vivo := {}; var feixes: Array = []; var vagas: Array[Dictionary] = []; var sol := {}; var espinhos := {}; var casulo := 0.0

static func golpe_de(id: String) -> String:
	if RAMO.has(id): return id
	for g: String in VIAS: if id in VIAS[g]: return g
	return ""
func via_ativa() -> String: return String(via.get(ativo, ""))
func ficha(n: Noite, id: String) -> Dictionary:
	var g := golpe_de(id); var f: Dictionary = n.dados.especiais[RAMO[g]]; if id == g: return f
	return f.vias[(VIAS[g] as Array).find(id)]
func custo(n: Noite, id: String) -> int: return int(ficha(n, id).custo)
func n_golpes() -> int: return tem.filter(func(x: String) -> bool: return RAMO.has(x)).size()
## o golpe pede o primeiro nível do ramo, e cada terra ensina um só; o caminho pede o golpe e o terceiro nível
func livre(n: Noite, id: String) -> bool:
	var g := golpe_de(id); return n.ramo(RAMO[g]) >= 1 and (id in tem or n_golpes() <= n.mudas) if id == g else (g in tem and n.ramo(RAMO[g]) >= 3)
func paga(n: Noite, id: String) -> bool: return not id in tem and livre(n, id) and custo(n, id) <= n.ambar
func pode_algo(n: Noite) -> bool:
	for g: String in RAMO: if paga(n, g) or paga(n, VIAS[g][0]) or paga(n, VIAS[g][1]): return true
	return false
## compra o que ainda não é dele; o que já é, acende. Tocar no caminho aceso volta ao golpe simples. Devolve "compra", "escolhe" ou ""
func pega(n: Noite, id: String) -> String:
	var g := golpe_de(id); if g == "": return ""
	var novo := not id in tem
	if novo:
		if not paga(n, id): return ""
		n.ambar -= custo(n, id); tem.append(id)
	apaga(); var era := ativo == g; ativo = g
	if id != g: via[g] = id if novo or not era or via.get(g, "") != id else ""
	elif era and not novo: via[g] = ""
	return "compra" if novo else "escolhe"
func guarda() -> Dictionary: return {"tem": tem.duplicate(), "ativo": ativo, "via": via.duplicate()}
func volta(d: Dictionary) -> void:
	tem.clear(); for x: Variant in d.get("tem", []): if golpe_de(String(x)) != "": tem.append(String(x))
	ativo = String(d.get("ativo", "")); if not ativo in tem: ativo = ""
	via = {}; var v: Dictionary = d.get("via", {}); for g: String in v: if String(v[g]) in tem: via[g] = String(v[g])
func apaga() -> void: vivo = {}; feixes.clear(); vagas.clear(); sol = {}; espinhos = {}; casulo = 0.0
func enche(q: float) -> void: if ativo != "" and vivo.is_empty(): carga = minf(1.0, carga + q)
func pronto() -> bool: return ativo != "" and carga >= 1.0 and vivo.is_empty()

func passo(n: Noite, i: Dictionary) -> void:
	if ativo == "" and vivo.is_empty(): return
	if not n.etapa in [Noite.Etapa.VOO, Noite.Etapa.ONDAS, Noite.Etapa.CHEFE, Noite.Etapa.FINAL, Noite.Etapa.FUGA]: apaga(); return
	var antes := carga; enche(DT / 45.0)
	if antes < 1.0 and carga >= 1.0: n._e("especial_pronto", n.h.pos)
	if i.get("especial", false):
		if pronto() and n.h.aceso: _solta(n)
		elif vivo.is_empty(): n._e("especial_falta", n.h.pos)
	if vivo.is_empty(): return
	vivo.t += DT
	match String(vivo.id):
		"raio": _raio(n)
		"trovao": _trovao(n)
		"abalo": _abalo(n)
		"enxame": _enxame(n)
	if not vivo.is_empty() and vivo.t >= vivo.dur: _acaba(n)
func _forca(n: Noite) -> float: return (1.0 + 0.16 * Mapa.mundo) * (1.25 if n.h.foco > 0.0 else 1.0)
func _tonto(b: Dictionary, s: float) -> void: if b.acao != "morre": b.acao = "atordoado"; b.k = 0.0; b.dur = s
func _solta(n: Noite) -> void:
	var v := via_ativa(); var d: float = DURA.get(v, DURA[ativo])
	if ativo == "trovao" and _proximo(n, n.h.pos, [], 46.0, true).is_empty(): n._e("especial_falta", n.h.pos); return # sem ninguém por perto o raio não se gasta à toa
	vivo = {"id": ativo, "via": v, "t": 0.0, "dur": d, "dir": n.h.mira, "ja": [], "prox": 0.0, "conta": 0}; carga = 0.0; n._e("especial_" + ativo, n.h.pos, n.h.mira)
	match ativo:
		"abalo":
			n.h.imune = maxf(n.h.imune, 0.6); var c := Noite.chao(Vector2(n.h.pos.x, n.h.pos.z)); vivo["chao"] = c
			if v == "espinheiro": espinhos = {"pos": c, "t": 0.0, "dur": 6.0, "r": 11.0}; vivo.dur = 6.0
			elif v == "casulo": casulo = 4.6; vivo.dur = 4.6
		"enxame":
			if v == "sol": sol = {"pos": (n.h.pos as Vector3) + (n.h.mira as Vector3) * 2.4, "vel": (n.h.mira as Vector3) * 15.0, "t": 0.0, "r": 6.5}
			else:
				for k in (10 if v == "" else 8): var a := k * TAU / (10.0 if v == "" else 8.0); vagas.append({"id": n._novo(), "pos": (n.h.pos as Vector3) + Vector3(cos(a), 0.4, sin(a)) * 0.7, "vel": Vector3(cos(a), 0.7, sin(a)) * 13.0, "a": a, "cd": 0.25 + k * 0.06, "alvo": null, "t": 0.0})
func _acaba(n: Noite) -> void:
	if vivo.id == "abalo" and vivo.via == "casulo": _estoura(n, n.h.pos, 11.0, 50.0, 55.0); n._e("especial_abre", n.h.pos, Vector3.UP, 11.0)
	if not sol.is_empty(): _estoura(n, sol.pos, 11.0, 85.0, 65.0); n._e("especial_sol_fim", sol.pos, Vector3.UP, 11.0)
	for v in vagas: n._e("especial_vaga_some", v.pos)
	apaga()
func _estoura(n: Noite, p: Vector3, r: float, dano: float, no_chefe: float) -> void:
	var f := _forca(n)
	for b in n.bichos: if b.acao != "morre" and (b.pos as Vector3).distance_to(p) < r: _tonto(b, 0.9); n._fere(b, dano * f, ((b.pos as Vector3) - p).normalized())
	if n.chefe != null and n._dist_chefe(p) < r: n._fere_chefe(no_chefe, n._perto_chefe(p))

# ---------------------------------------------------------------- raio de sol, da ponta do chifre
const ESQUENTA := 0.22
func _raio(n: Noite) -> void:
	var h: Dictionary = n.h; var v: String = vivo.via; var al := n._alvo_mira(); var o: Vector3 = (h.pos as Vector3) + Vector3.UP * 0.25; var quer: Vector3 = ((al[1] as Vector3) - o).normalized() if al[0] != null else h.mira
	var d: Vector3 = vivo.dir; d = d.lerp(quer, 0.13 if v != "agulha" else 0.09); d = d.normalized() if d.length() > 0.05 else quer; vivo.dir = d; h.vel *= 0.955
	if vivo.t < ESQUENTA: return
	var passos := int(vivo.conta); vivo.conta = passos + 1; var lados: Array = [0.0] if v != "prisma" else [-0.17, 0.0, 0.17]
	if passos % 3 == 0 or feixes.size() != lados.size(): vivo["l"] = lados.map(func(a: float) -> float: return _ate(o, d.rotated(Vector3.UP, a)))
	feixes.clear(); for k in lados.size(): var dk := d.rotated(Vector3.UP, lados[k]); feixes.append([o + dk * 0.8, o + dk * float(vivo.l[k])])
	if passos % 6 != 0: return
	var f: float = _forca(n) * {"": 1.0, "prisma": 0.72, "agulha": 1.3}[v]; var gordo: float = 0.55 if v == "agulha" else 0.95; var feriu := false
	for q: Array in feixes:
		var a: Vector3 = q[0]; var z: Vector3 = q[1]; var dz := (z - a).normalized()
		for b in n.bichos: if b.acao != "morre" and Geometry3D.get_closest_point_to_segment(b.pos, a, z).distance_to(b.pos) < float(Noite.TIPOS[b.tipo].raio) * b.escala + gordo: n._fere(b, 17.0 * f, dz)
		if n.chefe != null and not (feriu and v == "prisma" and passos % 12 == 0):
			for p: Vector3 in n.alvos_chefe():
				var c := Geometry3D.get_closest_point_to_segment(p, a, z)
				if n._dist_chefe(c) < gordo: n._fere_chefe({"": 13.0, "prisma": 8.5, "agulha": 7.0}[v], c); feriu = true; if v == "agulha" and not vivo.get("furou", false): vivo["furou"] = true; n._brecha(1.4); break
				if feriu: break
	for t in n.tiros: if t.tipo != "fagulha" and feixes.any(func(q: Array) -> bool: return Geometry3D.get_closest_point_to_segment(t.pos, q[0], q[1]).distance_to(t.pos) < gordo + 0.6): t.t = 0.0
func _ate(o: Vector3, d: Vector3) -> float:
	var l := 2.0
	while l < 64.0 and (Mapa.colide(o + d * l, 0.2)[1] as Vector3).length() < 0.01: l += 2.0
	return l

# ---------------------------------------------------------------- trovão: salta de inimigo em inimigo, ou cai do céu
## o alvo mais perto de `p` que ainda não levou: {"b": bicho} ou {"chefe": true}. Com `mira`, prefere quem está na frente
func _proximo(n: Noite, p: Vector3, ja: Array, r: float, mira := false) -> Dictionary:
	var m := 1e9; var q := {}
	for b in n.bichos:
		if b.acao == "morre" or b.id in ja: continue
		var d: Vector3 = (b.pos as Vector3) - p; var l := d.length(); if l > r: continue
		if mira: l *= 1.6 - 0.9 * d.normalized().dot(n.h.mira)
		if l < m: m = l; q = {"b": b}
	if n.chefe != null and not "chefe" in ja and n.alvos_chefe().size() > 0:
		var d: Vector3 = n._perto_chefe(p) - p; var l := maxf(0.0, n._dist_chefe(p)); if l < r: if mira: l *= 1.6 - 0.9 * d.normalized().dot(n.h.mira)
		if l < m and l < r: q = {"chefe": true}
	return q
func _trovao(n: Noite) -> void:
	vivo.prox -= DT; if vivo.prox > 0.0: return
	var v: String = vivo.via; var f := _forca(n)
	if v == "tempestade":
		vivo.prox = 0.31; var l: Array = n.bichos.filter(func(b: Dictionary) -> bool: return b.acao != "morre" and (b.pos as Vector3).distance_to(n.h.pos) < 36.0); var p: Vector3 = (n.h.pos as Vector3) + Vector3(n._rg.randf_range(-14, 14), 0, n._rg.randf_range(-14, 14)); p = Noite.chao(Vector2(p.x, p.z)); var ch := false
		if n.chefe != null and n._dist_chefe(n.h.pos) < 44.0 and (l.is_empty() or n._rg.randf() < 0.6): p = n._perto_chefe(p); ch = true
		elif not l.is_empty(): p = l[n._rg.randi() % l.size()].pos
		n._e("trovao", p, Vector3(n._rg.randf_range(-5, 5), 30.0, n._rg.randf_range(-5, 5)), 1.0)
		for b in n.bichos: if b.acao != "morre" and (b.pos as Vector3).distance_to(p) < 3.6: _tonto(b, 0.8); n._fere(b, 48.0 * f, Vector3.DOWN)
		if ch: n._fere_chefe(17.0, p)
		return
	var de: Vector3 = vivo.get("de", n.h.pos); var saltos := 5 if v == "" else 9; var q := _proximo(n, de, vivo.ja, 46.0 if vivo.conta == 0 else 19.0, vivo.conta == 0)
	if q.is_empty() and n.chefe != null and int(vivo.get("nochefe", 0)) < (2 if v == "" else 5) and n._dist_chefe(de) < 24.0 and n.alvos_chefe().size() > 0: q = {"chefe": true} # sem mais ninguém, ele volta ao chefe
	if q.is_empty() or vivo.conta >= saltos: vivo.dur = minf(vivo.dur, vivo.t + 0.25); vivo.prox = 9.0; return
	vivo.prox = 0.075; vivo.conta += 1; var ate: Vector3
	if q.has("b"): var b: Dictionary = q.b; ate = b.pos; (vivo.ja as Array).append(b.id); _tonto(b, 0.9 if v == "" else 1.5); n._fere(b, 66.0 * f, (ate - de).normalized())
	else:
		var L := n.alvos_chefe(); ate = n._perto_chefe(de) if not "chefe" in vivo.ja else L[n._rg.randi() % L.size()]; vivo["nochefe"] = int(vivo.get("nochefe", 0)) + 1; if not "chefe" in vivo.ja: (vivo.ja as Array).append("chefe")
		n._fere_chefe(70.0 if vivo.nochefe == 1 else 38.0, ate); vivo.prox = 0.14
	n._e("trovao", ate, de - ate, 0.6); vivo["de"] = ate

# ---------------------------------------------------------------- abalo: a onda de espinhos
func _abalo(n: Noite) -> void:
	var t: float = vivo.t; var f := _forca(n); var p: Vector3 = vivo.get("o", n.h.pos); vivo["o"] = p
	if t < 0.62:
		var r := 17.0 * (1.0 - pow(1.0 - t / 0.62, 2.0)); vivo["r"] = r; var ja: Array = vivo.ja
		for b in n.bichos: if b.acao != "morre" and not b.id in ja and (b.pos as Vector3).distance_to(p) < r: ja.append(b.id); _tonto(b, 1.3); n._fere(b, 74.0 * f, (((b.pos as Vector3) - p).normalized() + Vector3.UP * 0.8).normalized())
		for x in n.tiros: if x.tipo != "fagulha" and (x.pos as Vector3).distance_to(p) < r: x.t = 0.0
		if n.chefe != null and not "chefe" in ja and n._dist_chefe(p) < r: ja.append("chefe"); n._brecha(1.0); n._fere_chefe(62.0, n._perto_chefe(p))
	if not espinhos.is_empty():
		espinhos.t += DT; vivo.prox -= DT; var c: Vector3 = espinhos.pos
		if vivo.prox <= 0.0 and t > 0.5:
			vivo.prox = 0.4
			for b in n.bichos: if b.acao != "morre" and Vector2(b.pos.x - c.x, b.pos.z - c.z).length() < espinhos.r and b.pos.y - c.y < 13.0: b.vel *= 0.35; n._fere(b, 20.0 * f, Vector3.UP)
			if n.chefe != null and n._dist_chefe(c + Vector3.UP * 3.0) < espinhos.r: n._fere_chefe(5.5, n._perto_chefe(c))
	if casulo > 0.0: casulo = maxf(0.0, casulo - DT); n.h.vel *= 0.985

# ---------------------------------------------------------------- enxame: vaga-lumes de luz que perseguem, ou um pequeno sol
func _enxame(n: Noite) -> void:
	var f := _forca(n); var h: Dictionary = n.h; var t: float = vivo.t
	if not sol.is_empty():
		var p: Vector3 = sol.pos; var q := _proximo(n, p, [], 16.0); if not q.is_empty(): var a: Vector3 = q.b.pos if q.has("b") else n._perto_chefe(p); sol.vel = (sol.vel as Vector3).lerp((a - p).limit_length(6.0), 0.05)
		sol.vel *= 0.985; var c := Mapa.colide(p + (sol.vel as Vector3) * DT, 1.6); sol.pos = c[0]; sol.t += DT; vivo.prox -= DT
		for b in n.bichos: var d: Vector3 = p - b.pos; if b.acao != "morre" and d.length() < 12.0 and d.length() > 1.0: b.vel += d.normalized() * 26.0 * DT
		if vivo.prox <= 0.0:
			vivo.prox = 0.2; for b in n.bichos: if b.acao != "morre" and (b.pos as Vector3).distance_to(p) < sol.r: n._fere(b, 12.0 * f, Vector3.UP * 0.2)
			if n.chefe != null and n._dist_chefe(p) < sol.r: n._fere_chefe(6.5, n._perto_chefe(p))
			for x in n.tiros: if x.tipo != "fagulha" and (x.pos as Vector3).distance_to(p) < sol.r: x.t = 0.0
		return
	var ronda: bool = vivo.via == "colmeia"
	for v in vagas:
		v.t += DT; v.cd -= DT; var p: Vector3 = v.pos; var a: float = float(v.a) + t * 2.6; var casa: Vector3 = (h.pos as Vector3) + Vector3(cos(a) * 2.6, 0.5 + sin(a * 1.7) * 0.9, sin(a) * 2.6)
		if v.cd <= 0.0 and (v.alvo == null or v.alvo is Dictionary and v.alvo.get("acao", "") == "morre"):
			var pega_: Array = vagas.filter(func(w: Dictionary) -> bool: return w.alvo is Dictionary and w.alvo.has("id")).map(func(w: Dictionary) -> int: return w.alvo.id); var q := _proximo(n, h.pos if ronda else p, pega_, 17.0 if ronda else 38.0); if q.is_empty(): q = _proximo(n, h.pos if ronda else p, [], 17.0 if ronda else 38.0)
			v.alvo = null if q.is_empty() else (q.b if q.has("b") else "chefe")
		if v.alvo is String and (n.chefe == null or n.alvos_chefe().is_empty()): v.alvo = null
		var ate := casa; if v.alvo != null and v.cd <= 0.0: ate = v.alvo.pos if v.alvo is Dictionary else n._perto_chefe(p)
		var d := ate - p; var vq := d.normalized() * (34.0 if v.alvo != null and v.cd <= 0.0 else minf(30.0, d.length() * 7.0)) + (h.vel as Vector3) * (0.0 if v.alvo != null and v.cd <= 0.0 else 0.85); v.vel = (v.vel as Vector3).lerp(vq, 0.13); v.pos = p + (v.vel as Vector3) * DT
		if v.alvo != null and v.cd <= 0.0 and d.length() < (1.7 if v.alvo is Dictionary else 3.4):
			if v.alvo is Dictionary: n._fere(v.alvo, (20.0 if ronda else 30.0) * f, d.normalized())
			else: n._fere_chefe(5.5 if ronda else 15.0, ate)
			n._e("especial_vaga", v.pos); v.alvo = null; v.vel = -(v.vel as Vector3) * 0.5; v.cd = 1.1 if ronda else 99.0; if not ronda: v.t = 99.0
		if ronda and v.cd <= 0.6: for x in n.tiros: if x.tipo != "fagulha" and x.t > 0.0 and (x.pos as Vector3).distance_to(h.pos) < 4.2: x.t = 0.0; v.pos = x.pos; v.cd = 1.1; v.alvo = null; n._e("especial_vaga", x.pos); break
	if not ronda: vagas = vagas.filter(func(w: Dictionary) -> bool: return w.t < 90.0); if vagas.is_empty(): vivo.dur = minf(vivo.dur, t)
