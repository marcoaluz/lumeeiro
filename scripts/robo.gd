class_name Robo
## Jogador automático: prova que a noite tem fim e anima o título. pericia 0..1
static func joga(n: Noite, pericia := 0.8) -> Dictionary:
	var i := _joga(n, pericia); i["especial"] = _especial(n, pericia); if i.apagar and n.h.aceso and not n.pode_apagar(): i.apagar = false # a luz ainda está descansando
	if i.apagar and not n.h.aceso and n.chefe != null and n.chefe.acao == "bebe": i.apagar = false # enquanto ela bebe, ele não acende: não daria para apagar de novo
	return i if pericia >= 0.7 else _humano(n, i, pericia)
## solta o golpe especial quando há gente em volta ou o chefe está perto (quem é bom espera a guarda abrir)
static func _especial(n: Noite, pericia: float) -> bool:
	if not n.gp.pronto() or not n.h.aceso: return false
	if n.chefe != null and n.chefe.acao != "morre" and n._dist_chefe(n.h.pos) < (13.0 if n.gp.ativo == "abalo" else 34.0): return n._guarda_aberta() or pericia < 0.7 or fmod(n.h.t, 12.0) < 0.5
	var perto := 0; for b in n.bichos: if b.acao != "morre" and (b.pos as Vector3).distance_to(n.h.pos) < (15.0 if n.gp.ativo == "abalo" else 30.0): perto += 1
	return perto >= 3
## erra a mira, demora a reagir e solta o gatilho de vez em quando
static func _humano(n: Noite, i: Dictionary, p: float) -> Dictionary:
	var t: float = n.h.t; var e := deg_to_rad(9.0) * (1.0 - p); i.mira = (i.mira as Vector3 + Vector3(sin(t * 2.3) + sin(t * 5.1), sin(t * 3.1), cos(t * 2.7)) * e).normalized(); i.atirar = i.atirar and fmod(t, 2.6) < 1.5; if i.investir and fmod(t * 0.77, 1.0) > p: i.investir = false
	if fmod(t, 3.7) < 0.7: i.mover = (i.mover as Vector3) * 0.3
	if i.nova and fmod(t, 5.0) > 2.0: i.nova = false
	return i
static func _joga(n: Noite, pericia: float) -> Dictionary:
	var h: Dictionary = n.h; var i := {"mover": Vector3.ZERO, "mira": h.mira, "investir": false, "atirar": false, "nova": false, "apagar": false, "interagir": false}; var t: float = h.t; var ang := t * 1.3
	var acende: bool = not h.aceso
	if n.mudas >= 1 and n.etapa in [Noite.Etapa.ONDAS, Noite.Etapa.CHEFE] and fmod(t, 9.0) < 1.6: i["segura"] = true
	if n is Fase and (pericia >= 0.7 or fmod(t * 0.31, 1.0) < pericia + 0.15 or n.etapa in [Noite.Etapa.LUME, Noite.Etapa.ESCOLHA, Noite.Etapa.ULTIMA, Noite.Etapa.REI]) and _terras(n, i, pericia): return i
	if n.etapa == Noite.Etapa.FUGA:
		var fora := Vector3(h.pos.x, 0, h.pos.z); var ideal := fora.normalized() * 44.0; i.mover = (Vector3(ideal.x - h.pos.x, 0, ideal.z - h.pos.z) * 0.05 + Vector3.UP).normalized(); i.mira = Vector3.UP * 0.9 + fora.normalized() * -0.2; i.investir = n.exposto > 0.72 and h.inv_cd <= 0; i.apagar = acende; return i
	# espreita: apaga e se afasta do cone
	var olha: bool = (not n.u.is_empty() and n.u.acao in ["olha", "tronco", "grita"]) or (n.chefe != null and n.chefe.tipo == "urutau" and n.chefe.acao == "olha")
	if olha:
		var quem: Dictionary = n.u if not n.u.is_empty() else n.chefe; i.apagar = h.aceso and pericia > 0.3; var d: Vector3 = h.pos - quem.pos; d.y = 0; var lado := d.normalized().cross(Vector3.UP); i.mover = _livre(n, (lado + d.normalized() * 0.15).normalized())
		if n.chefe != null: # contorna e chifra os olhos
			var olho: Vector3 = quem.pos + Vector3.UP * 18.5 + quem.dir * 5.0; var dd: Vector3 = olho - h.pos; i.mira = dd.normalized(); i.mover = _livre(n, (lado * 0.9 + dd.normalized() * (0.7 if dd.length() > 16 else 0.0)).normalized()) if (-(dd.normalized())).dot(quem.olhar) > 0.75 else dd.normalized(); i.investir = dd.length() < 11 and not h.aceso
		return i
	i.apagar = acende
	if not n.u.is_empty() and n.u.acao == "mergulha": i.investir = n.u.k > 0.74 and n.u.k < 0.9; i.mover = (h.pos - n.u.pos).cross(Vector3.UP).normalized(); i.mira = i.mover; return i
	# combate
	var alvo: Variant = null; var md := 1e9
	for b in n.bichos: if b.acao != "morre": var d: float = b.pos.distance_to(h.pos) * (0.6 if b.acao == "prepara" and b.tipo == "vespa" else 1.0); if d < md: md = d; alvo = b
	if n.chefe != null and n.chefe.acao != "morre" and (alvo == null or md > 12.0): var p := n._perto_chefe(h.pos); alvo = {"pos": p, "vel": Vector3.ZERO, "acao": n.chefe.acao, "tipo": "chefe", "dir": n.chefe.dir}; md = p.distance_to(h.pos)
	if alvo != null and (n.etapa != Noite.Etapa.VOO or md < 25):
		var d: Vector3 = alvo.pos - h.pos; var l := d.length(); i.mira = (alvo.pos + alvo.vel * l / 90.0 - h.pos).normalized().slerp(Vector3(sin(t * 5), cos(t * 4), sin(t * 3)).normalized(), 0.05 * (1.0 - pericia)).normalized(); i.atirar = h.lume > 8; var ideal: float = (15.0 if alvo.tipo == "chefe" else 11.0) + float({"ariete": -3.0, "farol": 3.0}.get(n.estilo, 0.0)); var tang := d.normalized().cross(Vector3.UP) * (1.0 if sin(t * 0.4) > 0 else -1.0); var m := tang + d.normalized() * clampf((l - ideal) * 0.2, -1, 1) + Vector3.UP * (clampf(alvo.pos.y + (6.0 if alvo.tipo == "chefe" else 1.0) - h.pos.y, -1, 1) * 0.6 + sin(ang) * 0.25)
		if h.lume < 25: m += Vector3.DOWN * 0.7  # rasante para acender
		i.mover = _livre(n, m.normalized()); i.nova = h.lume > 62 and (n.bichos.filter(func(b: Dictionary) -> bool: return b.pos.distance_to(h.pos) < 12).size() >= 3 or (alvo.tipo == "chefe" and l < 12))
		var perigo: bool = alvo.acao in ["prepara"] and alvo.get("k", 0.0) > 0.8 and l < 20
		if alvo.tipo == "chefe" and not n is Fase: var c: Dictionary = n.chefe; perigo = (c.acao == "golpe" and c.k > 0.36 and c.k < 0.5 and l < 15) or (c.acao == "gira" and c.k > 0.36 and c.k < 0.7 and l < 15) or (c.acao == "bote" and c.k > 0.38 and c.k < 0.6 and l < 34) or (c.acao == "salto" and c.k > 0.72 and c.k < 0.9 and c.pos.distance_to(h.pos) < 14) or (c.acao == "mergulha" and c.k > 0.74 and c.k < 0.95) or (c.tipo == "lacraia" and l < 5 and not c.abertura)
		if alvo.tipo == "chefe" and not n is Fase and _novos(n, i, pericia): return i
		if alvo.tipo == "chefe" and _distraido(n, pericia): perigo = false
		if h.inv_cd <= 0:
			if perigo and pericia > 0.4: i.investir = true; i.mover = (tang - d.normalized() * 0.4 + Vector3.UP * 0.3).normalized()
			elif (alvo.tipo == "bombardeiro" or alvo.tipo == "chefe" and n.chefe.abertura or alvo.acao == "atordoado") and l < 11: i.investir = true; i.mover = d.normalized()
		return i
	if n.etapa in [Noite.Etapa.ONDAS, Noite.Etapa.CHEFE]: var c: Vector3 = n.centro_flor() + Vector3(cos(ang), 0.2, sin(ang)) * 13.0 if n.flor >= 0 else h.pos; i.mover = _livre(n, (c - h.pos).normalized()); i.mira = i.mover if i.mover.length() > 0.1 else h.mira; return i
	if n.pode_acender(): var f: Vector3 = n.objetivo() - h.pos; i.interagir = true; i.mover = f * 0.05; i.mira = f.normalized() if f.length() > 0.5 else h.mira; return i
	# segue um caminho de verdade até o objetivo; refaz se mudar de alvo ou emperrar
	var o := n.objetivo(); var m: Dictionary = n.robo
	# emperrou (tora oca, forquilha): sai pelo lado mais aberto e só depois refaz o caminho
	m.parado = float(m.get("parado", 0.0)) + 1.0 / 60.0 if (h.vel as Vector3).length() < 1.5 else 0.0
	if t - float(m.get("onde_t", -9.0)) > 3.0: # três segundos quase no mesmo lugar também é emperrar
		if (m.get("onde", Vector3.INF) as Vector3).distance_to(h.pos) < 2.5: m.parado = 9.0
		m.onde = h.pos; m.onde_t = t
	if m.parado > 1.2: m.parado = 0.0; m.vezes = int(m.get("vezes", 0)) + 1; m.solta = (_aberto(h.pos) + Vector3.UP * [0.0, 0.8, -0.5][int(m.vezes) % 3]).normalized(); m.solta_t = t + 1.4 + 0.6 * (int(m.vezes) % 4); m.t = -99.0
	if t < float(m.get("solta_t", -1.0)): i.mover = m.solta; i.mira = m.solta; return i
	if (m.get("o", Vector3.INF) as Vector3).distance_to(o) > 5.0 or t - float(m.get("t", -9.0)) > 7.0: m.o = o; m.t = t; m.k = 0; m.rota = Mapa.caminho(h.pos, o)
	var rota: PackedVector3Array = m.rota
	while m.k < rota.size() - 1 and h.pos.distance_to(rota[m.k]) < 3.4: m.k += 1
	var d: Vector3 = (rota[m.k] if m.k < rota.size() else o) - h.pos; i.mover = d.normalized() * minf(1.0, d.length() * 0.4); i.mira = d.normalized() if d.length() > 0.5 else h.mira; return i
## os golpes novos da mata: espinhos, bola, gosma e guincho. Devolve true quando a decisão já está tomada
static func _novos(n: Noite, i: Dictionary, pericia: float) -> bool:
	var h: Dictionary = n.h; var p: Vector3 = h.pos; var c: Dictionary = n.chefe; if _distraido(n, pericia): return false
	for g in n.gosmas: # poça no caminho: contorna; grande demais: estoura de longe
		var d: Vector3 = p - g.pos; if g.acao == "morre": continue
		if d.length() < float(g.r) + 3.0: i.mover = _livre(n, (d.normalized() + Vector3.UP * 0.4).normalized()); return true
		if g.r > 2.4 and d.length() < 26.0 and pericia > 0.4 and h.lume > 20 and c.acao != "bola": i.mira = ((g.pos as Vector3) + Vector3.UP * float(g.r) * 0.45 - p).normalized(); i.atirar = true
	match String(c.acao):
		"espinho":
			for t in n.tiros: if t.tipo == "espinho" and (t.pos as Vector3).distance_to(p) < 13.0 and h.inv_cd <= 0 and pericia > 0.4: i.investir = true; i.mover = (t.vel as Vector3).normalized().cross(Vector3.UP).normalized(); return true
		"bola":
			var d: Vector3 = p - c.centro; var fora := d.normalized(); if d.length() < 11.0 and h.inv_cd <= 0 and pericia > 0.4 and c.recuo <= 0.0: i.investir = true; i.mover = (fora.cross(Vector3.UP).normalized() + fora * 0.2).normalized(); return true
			if d.length() < 20.0: i.mover = _livre(n, (fora + fora.cross(Vector3.UP).normalized() * 0.9).normalized()); return true
		"guincho":
			var d: Vector3 = p - c.pos; if d.length() < Ataques.RAIO_GUINCHO + 2.0: i.mover = _livre(n, d.normalized()); if c.k > Ataques.GUINCHO - 0.10 and c.k < Ataques.GUINCHO and h.inv_cd <= 0 and pericia > 0.4: i.investir = true
			return true
	return false
## gente erra: parte dos golpes do chefe ele nem percebe, tanto mais quanto menor a perícia (o mesmo golpe dá sempre a mesma resposta)
static func _distraido(n: Noite, pericia: float) -> bool:
	return n.chefe != null and fmod(absf(sin(roundf((float(n.h.t) - float(n.chefe.t)) * 4.0) * 12.9898)) * 437.585, 1.0) > pericia + 0.12
static func _aberto(p: Vector3) -> Vector3:
	var melhor := Vector3.UP; var ml := 0.0
	for k in 16:
		var d := Vector3(cos(k * TAU / 16.0), 0.0, sin(k * TAU / 16.0)); var l := 1.5
		while l < 40.0 and (Mapa.colide(p + d * l, 0.8)[1] as Vector3).length() < 0.01: l += 1.0
		if l > ml: ml = l; melhor = d
	return melhor
## as terras novas: o que o robô faz diante de cada perigo. Devolve true quando a decisão já está tomada
static func _terras(n: Fase, i: Dictionary, pericia: float) -> bool:
	var h: Dictionary = n.h; var p: Vector3 = h.pos; var chao := Mapa.altura(p.x, p.z); var apaga := false; var c: Dictionary = n.chefe if n.chefe != null else {}; var bebendo: bool = c.get("acao", "") == "bebe"
	if h.get("enrolado", 0.0) > 0.0: i.investir = true; i.mover = h.mira; return true
	if n.etapa == Noite.Etapa.ESCOLHA: i.apagar = n.recusas < int(n.robo.get("recusa", 0)); i.interagir = true; return true
	if n.etapa == Noite.Etapa.REI: var o := n.objetivo(); i.mover = (o - p).normalized(); i.mira = i.mover; i.investir = (n as Fase).rei_t > 1.5; return true
	if n.etapa == Noite.Etapa.ULTIMA: var o := n.objetivo(); i.mover = _livre(n, (o - p).normalized()) * (1.0 if p.distance_to(o) > 16.0 else 0.2); i.mira = (o - p).normalized(); i.atirar = true; i.interagir = true; return true
	if n.etapa == Noite.Etapa.LUME: var o := n.objetivo(); i.mover = _livre(n, (o - p).normalized()) * minf(1.0, p.distance_to(o) * 0.25); i.mira = (o - p).normalized(); i.interagir = n.pode_entregar(); i.apagar = not h.aceso; return true
	for r: Dictionary in n.raios: # sai do círculo do raio
		var d := Vector3(p.x - r.pos.x, 0, p.z - r.pos.z); if d.length() < 7.0 and r.t > r.dur * (0.75 - pericia * 0.6): i.mover = _livre(n, (d.normalized() if d.length() > 0.3 else Vector3.RIGHT)); i.investir = d.length() < 4.0 and r.dur - r.t < 0.25 and h.inv_cd <= 0; i.mira = h.mira; i.apagar = not h.aceso and not bebendo; return true
	for a: Dictionary in n.aneis: # onda de som: atravessa; onda no chão: sobe
		if a.get("bateu", false): continue
		var d: Vector3 = p - a.pos; var falta: float = (d.length() if a.esfera else Vector2(d.x, d.z).length()) - a.r
		if a.esfera and falta > 0.0 and falta < 4.6 and h.inv_cd <= 0 and pericia > 0.4: i.investir = true; i.mover = -d.normalized(); i.mira = -d.normalized(); return true
		if not a.esfera and falta > 0.0 and falta < 16.0 and p.y - chao < 6.0: i.mover = Vector3.UP; i.mira = h.mira; return true
	if not n.u.is_empty():
		var d: Vector3 = p - n.u.pos; var plano := Vector3(d.x, 0, d.z)
		match String(n.u.passo):
			"tocaia", "surge": i.mover = _livre(n, (plano.normalized() + Vector3.UP * 1.4).normalized()) if plano.length() > 0.3 else Vector3.UP; i.mira = h.mira; return true
			"grita", "ronda", "bica":
				var alto := p.y - chao; i.mover = Vector3(0, clampf((1.3 - alto) * 0.4, -1, 0.4), 0) if pericia > 0.3 else Vector3.ZERO; if Mapa.colide(p + Vector3.DOWN * 2.0, 0.6)[1] != Vector3.ZERO and alto > 3.0: i.mover += Vector3(0.7, 0, 0.3)
				i.mira = h.mira; return true
			"desce", "sente": i.mira = h.mira; return pericia > 0.3
			"bote": i.investir = n.u.k > 0.62 and h.inv_cd <= 0; i.mover = d.cross(Vector3.UP).normalized(); i.mira = i.mover; return true
	if n.etapa == Noite.Etapa.VOO and not n.trilha.is_empty(): var d := n.objetivo() - p; i.mover = d.normalized() if n.trilha.t < 1.2 and n.trilha.pegos > 0 or fmod(n.h.t, 8.0) < 4.0 else (_livre(n, d.normalized()) + Vector3.UP * 0.5).normalized(); i.mira = d.normalized(); i.apagar = not h.aceso; return true
	if n.etapa == Noite.Etapa.VOO and n.terra == Mapa.GRUTA and n.pegas < n.preciso and n.bichos.is_empty():
		var k := n.semente_perto()
		if k >= 0 and n.teias[k]: var q: Dictionary = MapaTerras.teias()[k]; var d: Vector3 = p - (q.c as Vector3); if d.length() < 13.0: var lado: Vector3 = q.n * (1.0 if d.dot(q.n) > 0 else -1.0); var pt: Vector3 = q.c + lado * 5.0; i.mira = -lado if absf(d.dot(q.n)) < 7.0 and (d - lado * d.dot(lado)).length() < 2.6 else (pt - p).normalized(); i.mover = i.mira; i.investir = i.mira == -lado and h.inv_cd <= 0; i.apagar = not h.aceso; return true
	if c.is_empty() or n.etapa != Noite.Etapa.CHEFE: return false
	var d: Vector3 = p - c.pos; var dh := Vector2(d.x, d.z).length(); var fora := Vector3(d.x, 0, d.z).normalized() if dh > 0.3 else Vector3.RIGHT; var lado := fora.cross(Vector3.UP) * (1.0 if sin(h.t * 0.4) > 0 else -1.0); var foge := false; var da := Vector3.ZERO
	match String(c.tipo):
		"sapo":
			if c.acao == "lingua" and c.k > 0.40 and c.k < 0.52: da = lado
			if c.acao == "jorro" and c.k > 0.24 and c.k < 0.86: foge = true; fora = lado; if c.get("feixe") != null and Ataques.seg(p, c.feixe.de, c.feixe.ate) < 5.0: da = lado
			if c.acao == "nada" or c.acao == "surge" and c.get("baixo", false) and c.k < 0.5: foge = dh < 14.0
			if c.acao == "salto" and p.distance_to(c.para) < 13.0: foge = true
		"teiu":
			var cab: Vector3 = c.pts[0]; var dc := p - cab
			if c.acao == "corre" and c.modo == 1 and c.k > 0.25 and dc.length() < 14.0: da = Vector3(-c.dir.z, 0.8, c.dir.x).normalized()
			if c.acao == "bote" and c.k > 0.34 and c.k < 0.46 and dc.length() < 18.0: da = lado
			if c.acao == "sopro": fora = (lado + Vector3.DOWN * 0.8).normalized(); foge = true; if c.k > 0.34 and c.k < 0.6 and dc.length() < 46.0: da = lado
			if c.acao == "rabada" and dh < 30.0: foge = true; fora = (fora + Vector3.UP * (1.0 if not c.get("alta", false) else -0.2)).normalized()
			if c.acao in ["sob", "cava"] or c.acao == "irrompe" and c.k < 0.45: foge = dh < 15.0
			for q: Vector3 in c.solta: if q.distance_to(p) < 5.0: foge = true; fora = (p - q + Vector3.UP * 2.0).normalized()
		"aranha":
			if c.acao == "fio" and c.k > 0.3 or c.acao == "bote" and p.distance_to(c.get("para", c.pos)) < 13.0: foge = dh < 15.0 or c.acao == "bote"
			if c.acao == "teia" and c.k > 0.4: foge = false
		"breu":
			if c.acao == "devora" and dh > 17.0:
				var o := n.objetivo(); var m: Dictionary = n.robo; i.mover = _livre(n, (o - p).normalized()); i.mira = (o - p).normalized(); i.investir = h.inv_cd <= 0 and dh > 30.0; i.atirar = dh < 40.0; return true
			if (c.luz < 0.55 or c.acao == "devora") and h.lume > n.custo_nova() + 4.0 and h.nova_cd <= 0 and dh < 26.0: i.nova = true
			if c.acao == "ferrao" and c.k > 0.34 and c.k < 0.6 and Vector2(p.x - c.ponta.x, p.z - c.ponta.z).length() < 8.0: da = Vector3(p.x - c.ponta.x, 0.2, p.z - c.ponta.z).normalized(); foge = true; fora = da
			if c.acao == "laser": i.mover = _livre(n, lado); i.mira = -fora; i.atirar = c.luz > 0.2; i.apagar = not h.aceso; if c.get("feixe") != null and c.feixe.tipo == "mira" and c.feixe.forca > 0.9 and h.inv_cd <= 0 and pericia > 0.4 and not _distraido(n, pericia): i.investir = true; i.mover = lado * (1.0 if c.saiu % 2 == 0 else -1.0)
			if c.acao == "laser": return true
			if c.acao == "garra" and c.k > 0.30 and c.k < 0.46 and dh < 18.0: da = (fora + Vector3.UP).normalized()
			if c.acao == "varre" and c.k < 0.74 and dh < 21.0: i.mover = Vector3.UP; i.mira = -fora; i.atirar = true; return true
			if c.acao == "corre" and c.k > 0.24 and dh < 20.0: da = (lado + Vector3.UP * 0.7).normalized()
			if c.acao == "cai" and p.distance_to(c.para) < 15.0: foge = true; fora = Vector3(p.x - c.para.x, 0.4, p.z - c.para.z).normalized()
			if c.acao in ["some", "apaga"] and dh < 12.0: foge = true
			if dh > 24.0 and not foge and da == Vector3.ZERO: i.mover = _livre(n, -fora); i.mira = (c.pos + Vector3.UP * 6.0 - p).normalized(); i.atirar = c.luz > 0.2; i.apagar = not h.aceso; return true
		"mariposa":
			if c.acao == "rasante" and c.k > 0.3 and d.length() < 22.0: da = Vector3.UP if d.y >= 0.0 else Vector3.DOWN; if p.y - chao < 4.0: da = Vector3.UP
			if bebendo and pericia > 0.45 and (c.roubo > 0.12 or h.lume < 45.0): i.apagar = h.aceso; i.mover = lado; i.mira = h.mira; return true
			if c.acao == "olhos": i.mira = (fora + lado * 0.6).normalized(); i.mover = (lado + fora * 0.8).normalized(); i.nova = h.lume > 60 and d.length() < 14; i.apagar = not h.aceso; return pericia > 0.3
	for q: Dictionary in n.nuvens: if (q.pos as Vector3).distance_to(p) < 5.5: foge = true; fora = (p - (q.pos as Vector3)).normalized()
	if _distraido(n, pericia): da = Vector3.ZERO; foge = false
	if da != Vector3.ZERO and h.inv_cd <= 0 and pericia > 0.4: i.investir = true; i.mover = da; i.mira = h.mira; return true
	if foge: i.mover = _livre(n, (fora + Vector3.UP * 0.25).normalized()); i.mira = -fora if not n.alvos_chefe().is_empty() else h.mira; i.atirar = not n.alvos_chefe().is_empty() and h.lume > 8; i.apagar = not h.aceso; return true
	return false
## escolhe a direção mais próxima de `d` que não bate em nada logo à frente
static func _livre(n: Noite, d: Vector3) -> Vector3:
	var p: Vector3 = n.h.pos; var melhor := d; var nota := -9.0
	for a: float in [0.0, 0.5, -0.5, 1.0, -1.0, 1.6, -1.6, 2.4]:
		for s: float in [0.0, 0.45]:
			var v := (d.rotated(Vector3.UP, a) + Vector3.UP * s).normalized(); var ok := 0.0
			for k: float in [4.0, 9.0, 15.0]:
				if (Mapa.colide(p + v * k, 0.9)[1] as Vector3).length() < 0.01: ok += 1.0
				else: break
			var q := ok * 0.9 + v.dot(d); if q > nota: nota = q; melhor = v
			if ok == 3.0 and a == 0.0 and s == 0.0: return v
	return melhor
