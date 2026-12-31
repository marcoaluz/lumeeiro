class_name Ataques
## Os golpes que não deixam ninguém viver voando no alto: os espinhos do louva-a-deus, a bola e a gosma da lacraia, o guincho do urutau,
## o jorro do sapo, a ventania do teiú e o ferrão de luz do Breu. Só regra, sem nada de tela (o desenho está em ataques_fx.gd).
## Quem chama é a máquina de cada chefe (noite.gd e fase.gd). `c.feixe` diz à tela o que desenhar: {tipo: agua|laser|mira|ar, de, ate, forca}.
const DT := 1.0 / 60.0
static func alto(n: Noite) -> float: return n.h.pos.y - Mapa.altura(n.h.pos.x, n.h.pos.z)
## conta há quanto tempo a pessoa está lá em cima
static func conta_alto(n: Noite, c: Dictionary, a: float) -> float:
	c["alto_t"] = float(c.get("alto_t", 0.0)) + DT if alto(n) > a else maxf(0.0, float(c.get("alto_t", 0.0)) - DT * 2.0); return c.alto_t
## até onde um feixe vai antes de bater em alguma coisa
static func alcance(o: Vector3, d: Vector3, ate: float) -> float:
	var l := 2.0
	while l < ate:
		var p := o + d * l; if p.y < Mapa.altura(p.x, p.z) or l > 5.0 and (Mapa.colide(p, 0.25)[1] as Vector3).length() > 0.01: return l
		l += 2.0
	return ate
static func seg(p: Vector3, a: Vector3, b: Vector3) -> float: var ab := b - a; return p.distance_to(a + ab * clampf((p - a).dot(ab) / maxf(0.001, ab.length_squared()), 0.0, 1.0))

# ---------------------------------------------------------------- quem foge para longe: a perseguição
## Ficou a mais de LONGE do chefe por PACIENCIA segundos: ele sai do cercado e vai buscar, por CACA segundos. Depois volta para a arena.
const LONGE := 26.0; const PACIENCIA: Array[float] = [4.0, 3.0, 2.5]; const CACA := 6.0; const SOLTO := 110.0
static func vigia(n: Noite, c: Dictionary) -> void:
	var v := Vector2(n.h.vel.x, n.h.vel.z); var va: Vector2 = c.get("v_ant", v); var w := clampf(va.angle_to(v) / DT, -1.5, 1.5) if v.length() > 5.0 and va.length() > 5.0 else 0.0
	c["v_ant"] = v; c["curva"] = lerpf(float(c.get("curva", 0.0)), w, 0.08); c["caca"] = maxf(0.0, float(c.get("caca", 0.0)) - DT); var l: float = n._perto_chefe(n.h.pos).distance_to(n.h.pos)
	c["longe_t"] = float(c.get("longe_t", 0.0)) + DT if l > LONGE and c.caca <= 0.0 else maxf(0.0, float(c.get("longe_t", 0.0)) - DT * 2.0)
	if c.longe_t > PACIENCIA[n.dific]: c.longe_t = 0.0; c.caca = CACA; c["respostas"] = 0
static func cacando(c: Dictionary) -> bool: return float(c.get("caca", 0.0)) > 0.0
## o limite do cercado de cada chefe, maior enquanto ele persegue
static func cerco(c: Dictionary, raio: float) -> float: return SOLTO if cacando(c) else raio
## onde a pessoa vai estar daqui a `tv` segundos se continuar fazendo a mesma curva. Mudou de rumo, escapou
static func adiante(n: Noite, c: Dictionary, tv: float) -> Vector3:
	var p: Vector3 = (n.h.pos as Vector3) + (n.h.vel as Vector3).rotated(Vector3.UP, -float(c.get("curva", 0.0)) * tv * 0.5) * tv; p.y = maxf(p.y, Mapa.altura(p.x, p.z) + 1.0); return p

# ---------------------------------------------------------------- louva-a-deus: o salto longo e os espinhos das garras
## o salto longo: agacha, trava o ponto onde a pessoa vai passar, corta o caminho dela no ar e cai um pouco adiante
const VOO_SAI := 0.18; const VOO_TRAVA := 0.30; const VOO_PEGA := 0.50; const VOO_CAI := 0.86
static func comeca_voo(n: Noite, c: Dictionary, pr: float) -> bool:
	if Vector2(n.h.pos.x, n.h.pos.z).distance_to(Mapa.FLORES[n.flor]) > cerco(c, 36.0): return false # só sai do cercado quando está caçando
	if not Mapa.ve((c.pos as Vector3) + Vector3.UP * 8.0, n.h.pos): return false # tronco no meio: ele não atravessa
	c["de"] = c.pos; c["voo"] = true; n._c_acao("salto", 2.2 * pr); n._e("louva_ergue", (c.pos as Vector3) + Vector3.UP * 8.0); return true
static func voo(n: Noite, c: Dictionary) -> void:
	if c.k < VOO_TRAVA:
		n._vira(c, 6.0); var m := adiante(n, c, (VOO_PEGA - float(c.k)) * float(c.dur)); var o: Vector3 = c.de; m = o + (m - o).limit_length(SOLTO); var ru := Vector3(m.x - o.x, 0, m.z - o.z).normalized()
		var fl := Mapa.FLORES[n.flor]; var q := (Vector2(m.x + ru.x * 9.0, m.z + ru.z * 9.0) - fl).limit_length(SOLTO) + fl; q = q.limit_length(Mapa.RAIO - 12.0); var s: Vector3 = Mapa.colide(n.chao(q, 4.0), 3.0)[0]; c["meio"] = m; c["para"] = n.chao(Vector2(s.x, s.z)); if c.k < VOO_SAI: return
	if not c.has("subiu"): c["subiu"] = true; n._e("louva_salto", c.pos)
	var u := clampf((float(c.k) - VOO_SAI) / (VOO_CAI - VOO_SAI), 0.0, 1.0); var um := (VOO_PEGA - VOO_SAI) / (VOO_CAI - VOO_SAI); var de: Vector3 = c.de; var m: Vector3 = c.meio; var pa: Vector3 = c.para; var alto := maxf(m.y - 5.0, Mapa.altura(m.x, m.z) + 5.0); var p: Vector3
	if u < um: var x := u / um; p = de.lerp(m, x); p.y = lerpf(de.y, alto, sin(x * PI * 0.5))
	else: var x := (u - um) / (1.0 - um); p = m.lerp(pa, x); p.y = lerpf(alto, pa.y, 1.0 - cos(x * PI * 0.5))
	c.pos = p; var d := Vector3(pa.x - de.x, 0, pa.z - de.z); if d.length() > 1.0: c.dir = (c.dir as Vector3).slerp(d.normalized(), 0.2).normalized() if (c.dir as Vector3).dot(d.normalized()) > -0.9 else d.normalized()
static func espinho(n: Noite, c: Dictionary) -> void:
	var f: int = c.fase; var h: Dictionary = n.h; n._vira(c, 4.0); if c.k < 0.34: c["leva"] = 0; return
	var levas := 2 + f; var q := int((float(c.k) - 0.34) / 0.54 * levas) + 1
	if q > int(c.leva) and q <= levas:
		c.leva = q; var s := 1.0 if q % 2 == 0 else -1.0; var b := Basis.looking_at(c.dir, Vector3.UP); var o: Vector3 = (c.pos as Vector3) + b * Vector3(1.9 * s, 8.6, -4.2); var l: float = o.distance_to(h.pos); var ve := remap(clampf(l, 25.0, 55.0), 25.0, 55.0, 62.0, 84.0); var abre := minf(0.085, 2.3 / maxf(1.0, l)); var d: Vector3 = ((adiante(n, c, o.distance_to(h.pos) / ve) if q % 2 == 1 else (h.pos as Vector3)) - o).normalized() # uma leva onde você vai estar, a outra onde você está
		n._e("louva_espinho", o, d)
		for k in 3: n.tiros.append({"id": n._novo(), "tipo": "espinho", "pos": o, "vel": d.rotated(Vector3.UP, (k - 1) * abre) * ve, "t": 105.0 / ve, "dano": 14.0})
	if c.k >= 1: n._c_acao("atordoado", n._folga(1.6)); c.abertura = true

# ---------------------------------------------------------------- lacraia: a bola e a gosma que fica
const RAIO_BOLA := 4.2
static func comeca_bola(n: Noite, c: Dictionary) -> void:
	var p: Vector3 = c.pts[0]; c["alto_t"] = 0.0; c["rolou"] = c.conta; c["centro"] = Vector3(p.x, maxf(p.y, Mapa.altura(p.x, p.z) + RAIO_BOLA + 0.3), p.z); c["rola"] = 0.0; c["recuo"] = 0.0; c["rumo"] = Vector3(c.dir.x, 0.0, c.dir.z).normalized() if Vector2(c.dir.x, c.dir.z).length() > 0.1 else Vector3.FORWARD; c["pinga"] = 0.0; c["fora"] = cacando(c)
	var ro: float = [5.2, 6.4, 7.4][n.dific]; var en: float = ro * 0.15 * (1.7 if n.dific == 1 and n._ensina() else 1.0) # no Cavaleiro, com você perto, ela demora mais para se enrolar
	n._c_acao("bola", ro * 0.85 + en); c["enrolou"] = en / (ro * 0.85 + en); n._e("lacraia_bola", c.centro)
static func bola(n: Noite, c: Dictionary) -> void:
	var h: Dictionary = n.h; var f: int = c.fase; var o: Vector3 = c.centro; var ru: Vector3 = c.rumo; var d: Vector3 = (h.pos as Vector3) - o; var vel := 0.0; c.recuo = maxf(0.0, float(c.recuo) - DT)
	var en: float = c.enrolou; if cacando(c) or d.length() > 30.0 and c.k < en: c["fora"] = true # fugiu no meio do giro: ela sai do cercado atrás
	if c.k > en: # enrolou: sai girando, no chão e no ar, e vira devagar, para dar tempo de sair da frente
		vel = ([18.0, 22.0, 24.0][n.dific] + 2.5 * f) * smoothstep(en, en + 0.09, float(c.k)) * (1.4 if c.get("fora", false) and d.length() > 16.0 else 1.0); var quer := d.normalized() if c.recuo <= 0.0 else ru
		if c.recuo <= 0.0 and c.get("fora", false): quer = (adiante(n, c, minf(1.4, d.length() / maxf(8.0, vel))) - o).normalized() # atrás de quem foge, ela corta o caminho
		ru = ru.slerp(quer, 1.0 - exp(-DT * (1.7 + 0.25 * f))).normalized() if ru.dot(quer) > -0.95 else ru.rotated(Vector3.UP, 0.05).normalized()
		if c.recuo > 0.0: vel *= 0.7
		o += ru * vel * DT; var q: Array = Mapa.colide(o, RAIO_BOLA); var nn: Vector3 = q[1]; o = q[0]
		if nn.length() > 0.01: # bateu: quica
			nn = nn.normalized(); if ru.dot(nn) < -0.35: n._e("golpe_chao", o - nn * RAIO_BOLA, nn, 0.8); ru = ru.bounce(nn).lerp(d.normalized(), 0.35).normalized()
		var fl := Mapa.FLORES[n.flor]; var fora := Vector2(o.x, o.z) - fl; fora = fora.limit_length(SOLTO if c.get("fora", false) else 42.0); o.x = fl.x + fora.x; o.z = fl.y + fora.y
		if o.distance_to(h.pos) < RAIO_BOLA + 1.3 and c.recuo <= 0.0 and (h.imune <= 0.0 or h.esq > 0.0): n.machuca(24, o, 26); ru = -d.normalized() if d.length() > 0.1 else ru; c.recuo = 0.55
		if f >= 2: c.pinga = float(c.pinga) + DT; if c.pinga > [1.6, 1.15, 0.85][n.dific]: c.pinga = 0.0; n.tiros.append({"id": n._novo(), "tipo": "gosma", "pos": o + Vector3.DOWN * RAIO_BOLA, "vel": Vector3(n._rg.randf_range(-3, 3), 2.0, n._rg.randf_range(-3, 3)), "t": 5.0, "dano": 13.0})
	c.rumo = ru; c.centro = o; c.dir = ru; c.pos = o; c.rola = float(c.rola) + (4.0 if vel <= 0.0 else vel / RAIO_BOLA * 1.25) * DT
	var ei := ru.cross(Vector3.UP); ei = ei.normalized() if ei.length() > 0.05 else c.get("eixo", Vector3.RIGHT);
	c["eixo"] = ((c.get("eixo", ei) as Vector3).slerp(ei, 0.12) if (c.get("eixo", ei) as Vector3).dot(ei) > -0.9 else ei).normalized(); var u := (c.eixo as Vector3).cross(Vector3.UP).normalized(); var v := u.cross(c.eixo).normalized(); var junta := 1.0 if c.k > en else smoothstep(0.0, en, float(c.k)) * 0.3
	var a: float = -c.rola; var ra := RAIO_BOLA
	for i in 26: # uma espiral só: o anel de fora entra no de dentro sem abrir vão entre os gomos
		var r := lerpf(RAIO_BOLA, 2.35, clampf((i - 14) / 4.0, 0.0, 1.0)); a += 0.0 if i == 0 else 1.55 / ((r + ra) * 0.5); ra = r; var p: Vector3 = o + (u * cos(a) + v * sin(a)) * r + (c.eixo as Vector3) * lerpf(0.55 * sin(i * 0.74), 0.9 * cos((i - 17) * 0.75), clampf((i - 14) / 4.0, 0.0, 1.0)); c.pts[i] = (c.pts[i] as Vector3).lerp(p, junta)
	if c.k >= 1: c.erase("eixo"); c.dir = Vector3(ru.x, 0, ru.z).normalized() if Vector2(ru.x, ru.z).length() > 0.1 else Vector3.FORWARD; n._c_acao("atordoado", n._folga(2.3)); c.abertura = true; n._e("golpe_chao", o, Vector3.UP, 1.3)
## cada poça cresce até alguém estourar. Tocou, estourou em cima de você
const GOSMAS := 16; const GOSMA_MAX := 4.2
static func gosma_cai(n: Noite, p: Vector3) -> void:
	for g in n.gosmas:
		if g.acao != "morre" and (g.pos as Vector3).distance_to(p) < float(g.r) + 1.4: g.r = minf(GOSMA_MAX, float(g.r) + 0.8); n._e("gosma_cai", p, Vector3.UP, g.r); return
	if n.gosmas.size() >= GOSMAS: return
	n.gosmas.append({"id": n._novo(), "pos": p, "vel": Vector3.ZERO, "r": 0.7, "escala": 1.0, "acao": "voa", "dano": 0.0, "k": 0.0, "nasceu": 0.0}); n._e("gosma_cai", p, Vector3.UP, 0.7)
static func gosmas(n: Noite) -> void:
	if n.gosmas.is_empty(): return
	var luta: bool = n.chefe != null and n.chefe.tipo == "lacraia" and n.chefe.acao != "morre"
	for g in n.gosmas:
		g.nasceu = minf(1.0, float(g.nasceu) + DT / 0.3)
		if g.acao == "morre": g.k = float(g.k) + DT / 0.35; continue
		if not luta: # sem ela, tudo murcha
			g.r = float(g.r) - DT * 2.2; if g.r < 0.15: g.acao = "morre"; g.k = 1.0
		else: g.r = minf(GOSMA_MAX, float(g.r) + DT * [0.18, 0.25, 0.32][n.dific])
		if (n.h.pos as Vector3).distance_to(g.pos) < float(g.r) + 0.75: var r: float = g.r; estoura_gosma(n, g); if n.h.imune <= 0.0 and luta and n.machuca(9.0 + 4.0 * r, g.pos, 14.0 + 3.0 * r): n.h.lento = 1.6
	n.gosmas = n.gosmas.filter(func(g: Dictionary) -> bool: return g.acao != "morre" or g.k < 1.0)
static func estoura_gosma(n: Noite, g: Dictionary) -> void:
	if g.acao == "morre": return
	g.acao = "morre"; g.k = 0.0; n._e("gosma_estoura", g.pos, Vector3.UP, g.r)
	if n.chefe != null and n.chefe.tipo == "lacraia" and n._dist_chefe(g.pos) < float(g.r) + 3.0: n._fere_chefe(16.0 + 14.0 * float(g.r), n._perto_chefe(g.pos)) # estourar perto dela dói nela
## a fagulha que passa por uma poça gasta a poça. Devolve true se a fagulha parou ali
static func tiro_na_gosma(n: Noite, p: Vector3, dano: float) -> bool:
	for g in n.gosmas:
		if g.acao == "morre" or (g.pos as Vector3).distance_to(p) >= float(g.r) + 0.5: continue
		g.dano = float(g.dano) + dano; n._e("impacto", p, Vector3.UP); if g.dano >= 10.0 + 11.0 * float(g.r): estoura_gosma(n, g)
		return true
	return false
static func varre_gosmas(n: Noite, p: Vector3, r: float) -> void: for g in n.gosmas: if (g.pos as Vector3).distance_to(p) < r + float(g.r): estoura_gosma(n, g)

# ---------------------------------------------------------------- urutau: o guincho que deixa tonto
const RAIO_GUINCHO := 24.0; const GUINCHO := 0.70
static func guincho(n: Noite, c: Dictionary) -> void:
	var h: Dictionary = n.h; var d: Vector3 = (h.pos as Vector3) - c.pos
	if c.k < 0.45: var lado := Vector3(-d.x, 0, -d.z); lado = lado.normalized() if lado.length() > 0.5 else Vector3.FORWARD; var alvo: Vector3 = (h.pos as Vector3) + lado * 15.0 + Vector3.UP * 5.0; alvo.y = maxf(alvo.y, Mapa.altura(alvo.x, alvo.z) + 10.0); c.vel = (c.vel as Vector3).lerp(((alvo - (c.pos as Vector3)) * 2.6).limit_length(42.0), 0.09)
	else: c.vel = (c.vel as Vector3) * 0.90
	c.pos += (c.vel as Vector3) * DT; var ru := Vector3(d.x, d.y * 0.35, d.z).normalized(); c.dir = (c.dir as Vector3).slerp(ru, 0.10).normalized() if (c.dir as Vector3).dot(ru) > -0.95 else (c.dir as Vector3).rotated(Vector3.UP, 0.12)
	if c.k >= GUINCHO and not c.fez:
		c.fez = true; n._e("urutau_guincho", c.pos, c.dir, RAIO_GUINCHO)
		if d.length() < RAIO_GUINCHO and atordoa(n, c.pos, [1.3, 1.7, 2.0][n.dific]): c["de"] = c.pos; c["para"] = h.pos; c["bote"] = true; n._c_acao("mergulha", [1.1, 0.85, 0.72][n.dific]); n._e("urutau_mergulha", c.pos); return
	if c.k >= 1: n._c_acao("voa", 1.7)
static func atordoa(n: Noite, de: Vector3, s: float) -> bool:
	var h: Dictionary = n.h
	if h.imune > 0.0: if h.esq > 0.0: n._esquiva(de)
	if h.imune > 0.0 or n.etapa in [Noite.Etapa.MORTO, Noite.Etapa.AMANHECE]: return false
	h.tonto = s; h.carga = 0.0; h.inv = 0.0; n._e("tonto", h.pos, Vector3.UP, s); return true
## tonto: as asas não obedecem, a mira balança, e ele vai descendo
static func entrada_tonta(n: Noite, i: Dictionary) -> Dictionary:
	var t: float = n.h.t; n.h.tonto = maxf(0.0, float(n.h.tonto) - DT); var r := i.duplicate(); r.mover = Vector3(sin(t * 5.0) * 0.12, -0.16, cos(t * 4.1) * 0.12); r.mira = (n.h.mira as Vector3).rotated(Vector3.UP, sin(t * 6.0) * 0.02)
	for q: String in ["investir", "nova", "atirar", "especial", "segura", "apagar", "interagir"]: r[q] = false
	return r

# ---------------------------------------------------------------- sapo-boi: jorro de água
static func jorro(n: Fase, c: Dictionary) -> void:
	var h: Dictionary = n.h; var o := n._boca(c) + Vector3.DOWN * 1.2; var quer := ((h.pos as Vector3) + (h.vel as Vector3) * 0.06 - o).normalized(); n._vira(c, 3.6 if c.k < 0.30 else 1.7); c.ponta = o
	if c.k < 0.30: c["mirou"] = quer; c["corre"] = 0.0; c["feixe"] = null; return
	if c.k < 0.86:
		if not c.has("abriu"): c["abriu"] = true; n._e("sapo_jato", o, c.mirou)
		var m: Vector3 = c.mirou; var ang := m.angle_to(quer); if ang > 0.001: m = m.slerp(quer, minf(1.0, [0.62, 0.85, 1.05][n.dific] * (1.0 + 0.12 * int(c.fase)) * DT / ang)).normalized()
		c.mirou = m; c.corre = minf(64.0, float(c.corre) + 105.0 * DT); var l := alcance(o, m, c.corre); var ate := o + m * l; c.feixe = {"tipo": "agua", "de": o, "ate": ate, "forca": smoothstep(0.30, 0.34, float(c.k)) * (1.0 - smoothstep(0.80, 0.86, float(c.k)))}
		if int(c.t * 60.0) % 5 == 0 and l < 63.0: n._e("respingo", ate, -m, 0.7)
		if seg(h.pos, o, ate) < 1.7 and (h.imune <= 0.0 or h.esq > 0.0) and n.machuca(20, (h.pos as Vector3) - m, 1.0): h.tranco = m * 34.0
	else: c.feixe = null
	if c.k >= 1: c.erase("abriu"); n._abre(1.5)

# ---------------------------------------------------------------- teiú: a ventania que derruba
const BAFO := 48.0; const BAFO_LONGO := 80.0 # atrás de quem foge ele enche mais o peito
static func ventania(n: Fase, c: Dictionary, cab: Vector3) -> void:
	var h: Dictionary = n.h; var o := cab + (c.dir as Vector3) * 2.6 + Vector3.UP * 0.4; var d: Vector3 = (h.pos as Vector3) - o
	if c.k < 0.36: c["mirou"] = d.normalized(); c["feixe"] = null; c["bafo"] = BAFO_LONGO if cacando(c) else BAFO; return
	var bafo: float = c.bafo
	var frente: float = (float(c.k) - 0.36) * float(c.dur) * 95.0; if not c.has("abriu"): c["abriu"] = true; n._e("teiu_ventania", o, c.mirou)
	var m: Vector3 = c.mirou; c.feixe = {"tipo": "ar", "de": o, "ate": o + m * minf(bafo, frente), "forca": 1.0 - smoothstep(0.80, 1.0, float(c.k))} if c.k < 0.98 else null
	if not c.fez and frente > d.length() and d.length() < bafo: # a frente do vento chegou nele
		c.fez = true; if m.dot(d.normalized()) > cos(minf(deg_to_rad(23.0), atan(19.0 / maxf(1.0, d.length())))) and Mapa.ve(o, h.pos) and n.machuca(15, (h.pos as Vector3) + Vector3.UP * 2.0, 6.0): h["prensa"] = [1.1, 1.6, 2.0][n.dific]; h.inv = 0.0; n._e("derruba", h.pos)
	if c.k >= 1:
		c.erase("abriu"); c.feixe = null; if bafo > BAFO and h.prensa <= 0.0: n._abre(1.6) # escapou do sopro longo: ele fica sem ar. Quem caiu ainda tem de sair da frente dele
		else: n._t_corre(c, 1)
## enquanto o vento prende, ninguém sobe
static func prensa(h: Dictionary) -> void:
	h.prensa = maxf(0.0, float(h.prensa) - DT); if h.inv > 0.0: return
	h.vel.y = minf(h.vel.y, -34.0) if h.pos.y - Mapa.altura(h.pos.x, h.pos.z) > 2.8 else minf(h.vel.y, 0.6)

# ---------------------------------------------------------------- Tecelã: os fios que descem do teto
## três levas enquanto ela procura por cima: uma onde você está, outra onde você vai estar. Cada uma estala antes (o sinal é o mesmo da teia do chão)
static func fios(n: Fase, c: Dictionary) -> void:
	var q := int(c.k > 0.36) + int(c.k > 0.50) + int(c.k > 0.64); if c.k > 0.28 and not c.has("mirou"): c["mirou"] = true; n._e("aranha_mira", c.pos)
	if q <= int(c.puls): return
	c.puls = q; if q == 3: c.erase("mirou")
	var o: Vector3 = (c.pos as Vector3) + Vector3.DOWN * 4.0; var l := o.distance_to(n.h.pos); var ve := remap(clampf(l, 25.0, 60.0), 25.0, 60.0, 46.0, 72.0); var on: Vector3 = adiante(n, c, l / ve) if q % 2 == 1 else (n.h.pos as Vector3); var d := (on - o).normalized(); n._e("aranha_teia", o)
	var lado := d.cross(Vector3.UP if absf(d.y) < 0.9 else Vector3.RIGHT).normalized()
	for s in range(-1, 2): n.tiros.append({"id": n._novo(), "tipo": "teia", "reto": true, "pos": o, "vel": (d + lado * s * minf(0.09, 2.6 / maxf(1.0, l))).normalized() * ve, "t": 110.0 / ve, "dano": 7.0})

# ---------------------------------------------------------------- Breu: a luz do ferrão, três ou cinco tiros
const CARGA := 0.95; const TIRO := 0.74
static func comeca_laser(n: Fase, c: Dictionary, pr: float) -> void: c["rajada"] = 5 if n._rg.randf() < 0.5 else 3; c["passo_t"] = pr; c["saiu"] = 0; c["mirou"] = c.dir; n._c_acao("laser", (CARGA + TIRO * int(c.rajada) + 0.25) * pr); n._e("breu_carrega", (c.pos as Vector3) + Vector3.UP * 22.0, Vector3.UP, c.rajada)
static func laser(n: Fase, c: Dictionary) -> void:
	var h: Dictionary = n.h; var o: Vector3 = (c.pos as Vector3) + Vector3.UP * 22.0; var pr: float = c.passo_t; n._vira(c, 2.2); var s: float = float(c.t) / pr - CARGA; var q := floori(s / TIRO); var x := s / TIRO - q; c["veneno"] = clampf(float(c.t) / pr / CARGA, 0.0, 1.0)
	if q >= int(c.rajada):
		c.feixe = null
		if c.k >= 1: n._abre(1.8)
	else:
		if s < 0.0: q = 0; x = 0.0
		var ante: float = 0.0 if q % 2 == 0 else [0.10, 0.20, 0.27][n.dific] # um tiro onde você está, o outro para onde você vai
		if x < 0.55: var quer := ((h.pos as Vector3) + (h.vel as Vector3) * ante - o).normalized(); c.mirou = (c.mirou as Vector3).slerp(quer, 0.30).normalized() if (c.mirou as Vector3).dot(quer) > -0.9 else quer
		var m: Vector3 = c.mirou; var ate := o + m * alcance(o, m, 95.0)
		if x < 0.80: c.feixe = {"tipo": "mira", "de": o, "ate": ate, "forca": (0.35 if s >= 0.0 else 0.35 * smoothstep(-CARGA, 0.0, s)) if x < 0.55 else 1.0}
		else:
			c.feixe = {"tipo": "laser", "de": o, "ate": ate, "forca": 1.0 - smoothstep(0.93, 1.0, x)}
			if int(c.saiu) <= q: c.saiu = q + 1; c.fez = false; c.clarao = maxf(float(c.clarao), 0.6); n._e("breu_laser", o, m); n._e("breu_queima", ate, -m, 1.0)
			if not c.fez and seg(h.pos, o, ate) < 1.45 and (h.imune <= 0.0 or h.esq > 0.0): c.fez = true; n.machuca(30, (h.pos as Vector3) - m * 2.0, 22.0)
