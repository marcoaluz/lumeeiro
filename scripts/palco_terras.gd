class_name PalcoTerras
extends RefCounted
## O que a tela, o som e o painel fazem de diferente nas cinco terras novas. Principal chama; a regra está em Fase.
var J: Node; var _got := 0; var _asa := 0.0; var _festa_k := 0; var _gav := 0.0; var _onda_agua := 0
const COR: Array[Color] = [Color(1, 0.7, 0.35), Color(0.40, 1.0, 0.72), Color(1.0, 0.80, 0.36), Color(0.72, 0.62, 1.0), Color(0.80, 0.90, 1.0), Color(1.0, 0.62, 0.28)]
const FLOR_SOM := ["flor_acende", "ninfeia_acende", "girassol_acende", "cristal_acende", "flor_da_lua_acende", "lanterna_colonia"]
## evento -> som (o mesmo nome quando falta) ; evento -> [efeito, força]
const SOM := {"prepara_libelula": "libelula_prepara", "prepara_abelha": "abelha_prepara", "prepara_mutuca": "", "prepara_gafanhoto": "", "prepara_aranhinha": "", "prepara_barata": "", "trovao_longe": "trovao_longe", "barata_pula": "gafanhoto_pula", "teia_rompe": "teia_rompe", "mariposa_bebe": "", "breu_come": "", "sapo_mira": "sapo_mira"}
const FX := {"breu_crava": ["poeira", 1.6], "breu_some": ["po_nuvem", 1.6], "breu_come": ["cura", 1.0], "breu_solta": ["impacto_casca", 2.0], "teia_rompe": ["teia_rompe", 0.6], "teia_gruda": ["teia_gruda", 1.0], "terra": ["terra", 1.0], "vidro_racha": ["impacto_casca", 3.0], "cauda_solta": ["terra", 1.0], "corrente_completa": ["polen", 2.0], "estrela_some": ["impacto", 1.5], "escudo_quebra": ["impacto_casca", 1.6], "escudo_volta": ["cura", 0.5], "papo_estoura": ["respingo", 1.2], "teiu_brasa": ["brasa_explode", 2.0], "mariposa_engasga": ["po_nuvem", 2.0], "mariposa_po": ["po_nuvem", 1.0], "pousa": ["poeira", 0.3]}
const TREME := {"breu_crava": 0.6, "breu_risada": 0.3, "breu_corre": 0.25, "breu_varre": 0.3, "breu_solta": 0.3, "sapo_coaxa": 0.55, "sapo_salto": 0.2, "teiu_irrompe": 0.6, "vidro_racha": 0.7, "teiu_rabada": 0.25, "raio_cai": 0.5, "cauda_solta": 0.4, "papo_estoura": 0.4, "aranha_bote": 0.15, "mariposa_canto": 0.2}
const MUDOS := ["prepara_mutuca", "aranha_teia_"]
func _init(principal: Node) -> void: J = principal
func f() -> Fase: return J.n
func m() -> int: return Mapa.mundo

# ---------------------------------------------------------------- a cada quadro
func mostra(dt: float) -> void:
	var n := f(); var vazio: Array[Vector3] = []; J.fx.marcas(n.lista_marcas(), dt)
	if n.trilha.is_empty(): J.polen.mostrar(vazio, 0, dt)
	else:
		var pts: Array[Vector3] = []; pts.assign(n.trilha.pts); J.polen.mostrar(pts, n.trilha.n, dt)
	var fim: bool = n.etapa == Noite.Etapa.VENCIDA; J._orbe.visible = n.etapa == Noite.Etapa.LUME and not m() in [Mapa.COPA, Mapa.GRUTA]
	if J._orbe.visible: J._orbe.global_position = n.objetivo() + Vector3.UP * sin(n.h.t * 1.3) * 0.5; J._orbe.mostrar(true, J.heroi.global_position, dt)
	if m() == Mapa.BREJO and n.etapa == Noite.Etapa.VOO and not n.demo:
		var k := n.semente_perto()
		if k >= 0 and n.pegas < 3 and (n.sementes[k].pos as Vector3).distance_to(n.h.pos) < 45.0: Som.tocar("fatuo", n.sementes[k].pos)
	match m():
		Mapa.CAMPO:
			var forca := 0.0; var raio := 24.0
			if n.u.get("tipo", "") == "gaviao": forca = {"grita": 0.55 * n.u.k, "ronda": 0.9, "bica": 1.0, "vai": 0.9 * (1.0 - n.u.k)}.get(n.u.passo, 0.0); raio = lerpf(24.0, 13.0, n.u.k) if n.u.passo == "bica" else 24.0; J.clima.gaviao(Vector2(n.u.pos.x, n.u.pos.z), raio, forca); _gav = 1.0
			elif _gav > 0.0: _gav = 0.0; J.clima.gaviao(Vector2.ZERO, raio, 0.0)
		Mapa.COPA:
			J.mata.flor_mae(0.06 + 0.24 * n.entrega if n.etapa == Noite.Etapa.LUME else (0.30 if fim else 0.0)); J.clima.amanhecer(0.0)
		Mapa.GRUTA:
			if n.etapa == Noite.Etapa.LUME: # o Pisco caiu do vidro e pisca fraquinho no chão
				var o := n.arena(VagalumeModelo.PES); J._pisco.visible = true; J._pisco.global_transform = Transform3D(Basis.looking_at(Vector3(0.6, 0, 1).normalized()), o); J._pisco.mostrar({"pos": o, "vel": Vector3.ZERO, "dir": Vector3(0.6, 0, 1), "brilho": 0.2 + 0.25 * maxf(0.0, sin(n.h.t * 2.6)), "humor": "cansado", "t": n.h.t}, dt)
		Mapa.CERNE: _cerne(n, dt)
	if m() == Mapa.MATA: return
	if n.chefe != null and n.chefe.tipo == "mariposa" and n.chefe.acao != "morre": _asa -= dt; if _asa <= 0.0: _asa = 0.85; Som.tocar("mariposa_asas", n.chefe.pos)
	if n.chefe != null and n.chefe.tipo != "breu":
		match String(n.chefe.acao):
			"corre": Som.tocar("teiu_corre", n.chefe.pts[2])
			"cava", "sob": Som.tocar("teiu_cava", n.chefe.pos)
			"anda": Som.tocar("aranha_passos", n.chefe.pos)
			"bebe": if n.h.brilho > 0.22: Som.tocar("mariposa_bebe", n.chefe.pos)
## no Cerne: a seiva acende com as lanternas, a gaiola racha com a luta, e o breu toma o salão
var _brk := 0.0; var _esc_i := 0
func _cerne(n: Fase, dt: float) -> void:
	var c: Dictionary = n.chefe if n.chefe != null else {}; var quer := 0.10; if not c.is_empty(): quer = 0.32 if c.fase == 1 else 0.52
	if n.breu_t > 0.0 or c.get("acao", "") == "apaga" and c.k > 0.3: quer = 0.92
	if String(c.get("passo", "")) in ["refaz", "olha"]: quer = 1.0
	if n.etapa in [Noite.Etapa.ULTIMA, Noite.Etapa.REI, Noite.Etapa.VENCIDA]: quer = 0.0
	_brk = move_toward(_brk, quer, dt * (0.9 if quer < _brk else 0.7)); J.clima.apagao(_brk); J.mata.seiva(0.85 if n.etapa == Noite.Etapa.REI else 0.05 * n.n_acesas() if n.etapa != Noite.Etapa.ULTIMA else 0.15 + 0.35 * n.h.queima)
	var racha := 0.0 if c.is_empty() else clampf((1.0 - c.vida / c.vida_max) * 0.9, 0.0, 0.88); J.mata.gaiola(1.0 if n.solto else racha, 0.6 + 0.2 * sin(n.h.t * 3.0))
## bicho pousado: baixa o modelo até os pés tocarem o chão ou a flor d'água
func assenta(b: Dictionary, p: Vector3) -> float:
	var quer := 0.0; if b.acao in ["chao", "prepara", "ataca"] and b.tipo in ["barata", "gafanhoto", "aranhinha"]: quer = Mapa.altura(p.x, p.z) + float(BichoTerras.PES[b.tipo]) * float(b.escala) - p.y; if quer < -2.5: quer = 0.0
	b["dy"] = lerpf(b.get("dy", 0.0), quer, 0.25); return b.dy
## onde fica o modelo do chefe; devolve false se ele não deve aparecer
func posa(mo: ChefeModelo, c: Dictionary, p: Vector3) -> bool:
	if c.tipo == "teiu": mo.global_transform = Transform3D.IDENTITY; return true
	var d: Vector3 = c.dir; if d.length() < 0.1: d = Vector3.FORWARD
	var up: Vector3 = c.get("cima", Vector3.UP); if absf(d.normalized().dot(up)) > 0.97: up = Vector3.BACK
	mo.global_transform = Transform3D(Basis.looking_at(d.normalized(), up), p); return c.get("passo", "") != "tocaia" and not (c.tipo == "breu" and c.acao == "some" and c.k >= 1.0)
func _corta_escolha() -> void: var h: Dictionary = f().h; var mi := Vector3(h.mira.x, 0, h.mira.z).normalized(); J._ant = h.pos; J.cam.aponta(mi); J.cam.corta_cinema(h.pos - mi * 5.6 + mi.cross(Vector3.UP) * 2.4 + Vector3.UP * 0.5, h.pos + mi * 6.0 + Vector3.UP * 1.6, 44.0)
func camera(dt: float) -> bool:
	var n := f()
	if n.etapa == Noite.Etapa.ESCOLHA: # o tempo para: os dois de perto, e no fundo os olhos dele
		var mi: Vector3 = Vector3(n.h.mira.x, 0, n.h.mira.z).normalized(); var ph: Vector3 = J.heroi.global_position; var ld := mi.cross(Vector3.UP); var k := smoothstep(0.0, 9.0, float(n.esc.t)); J.cam.cinema(ph - mi * lerpf(5.6, 4.2, k) + ld * lerpf(2.4, 1.7, k) + Vector3.UP * 0.5, ph + mi * 6.0 + ld * 0.3 + Vector3.UP * lerpf(1.6, 0.9, k), 44.0, dt, 1.5); return true
	if n.etapa != Noite.Etapa.VENCIDA: return false
	var k := smoothstep(0.0, 1.0, n.festa); var o := n.arena(9.0); var p: Vector3 = J.heroi.global_position
	var a: float = n.festa * 1.5 + 0.6; var q: Vector3 = Mapa.colide(o + Vector3(cos(a), 0, sin(a)) * lerpf(15.0, 40.0, k) + Vector3.UP * lerpf(3.0, 16.0, k), 1.0)[0]; J.cam.cinema(q, p.lerp(o + Vector3.UP * 4.0, 0.5 * k), 56, dt, 1.4); return true

# ---------------------------------------------------------------- painel
## devolve [o que fazer, texto de interagir, quanto já segurou]
func painel(mk: Array) -> Array:
	var n := f(); var T := n.T; var ob := ""; var it := ""; var ik: float = n.inter; var E := Noite.Etapa
	match n.etapa:
		E.VOO:
			var alvo := n.objetivo(); var sem := n.pegas < 3; var q: Dictionary = J._tela(alvo); q.tipo = "objetivo" if sem else "flor"; mk.append(q)
			if not n.trilha.is_empty(): ob = "Siga o pólen: %d de %d" % [n.trilha.pegos, n.trilha.pts.size()]
			elif sem: ob = T.pega[clampi(n.pegas, 0, 2)]
			else: ob = T.leva + String(T.flores[J._flor_de(alvo)].nome)
			if n.u.get("passo", "") in ["tocaia", "surge", "grita", "ronda", "bica", "desce", "sente", "bote"]: ob = T.perigo
			elif not n.raios.is_empty(): ob = T.perigo
		E.ONDAS: ob = T.defenda
		E.CHEFE: if n.chefe != null: ob = {"bebe": "Apague a lanterna: ela está bebendo a sua luz", "olhos": "Não olhe para as asas", "coaxa": "O papo está cheio: acerte agora", "danca": "A lanterna dela acendeu: acerte agora", "sol": "Ele está esquentando: não deixe", "preso": "O ferrão ficou preso: acerte agora", "devora": T.get("devora", "") % T.flores[maxi(0, int(n.chefe.get("lanterna", 0)))].nome if T.has("devora") else ""}.get(n.chefe.acao, "")
		E.ULTIMA: ob = T.ultima[1]
		E.REI: var qr: Dictionary = J._tela(n.objetivo()); qr.tipo = "perigo"; qr.k = 1.0; mk.append(qr); ob = "O último golpe: invista no Breu"
		E.FINAL: var q: Dictionary = J._tela(n.objetivo()); q.tipo = "objetivo"; mk.append(q); ob = T.vai
		E.LUME: var q: Dictionary = J._tela(n.objetivo()); q.tipo = "flor"; mk.append(q); ob = T.busca
	if n.h.get("enrolado", 0.0) > 0.0: ob = "Preso na teia: a investida solta"
	if n.pode_acender() or n.inter > 0: it = T.interage
	if n.etapa == E.ESCOLHA and n.esc.t > 3.0: it = "[F] %s     [Q] %s" % [T.escolha.aceita, T.escolha.recusa]; ik = n.esc.k
	if n.etapa == E.ULTIMA and n.ult > 7.0: it = "Segure: solte tudo"; ik = maxf(n.solta, (n.ult - 7.0) / 7.0)
	if n.etapa == E.CHEFE and n.chefe != null and n.chefe.acao == "devora": var qd: Dictionary = J._tela(n.objetivo()); qd.tipo = "flor"; qd.k = n.chefe.k; mk.append(qd)
	if n.pode_entregar() or n.entrega > 0.0 and n.etapa == E.LUME: it = "Segure para dar a luz à Flor-Mãe"; ik = n.entrega
	if n.chefe != null:
		var c: Dictionary = n.chefe; var ate: float = {"salto": 0.86, "bote": 0.6, "lingua": 0.45, "jorro": 0.30, "sopro": 0.36, "nada": 1.0, "sob": 1.0, "fio": 0.93, "rabada": 0.42, "rasante": 0.3, "garra": 0.44, "ferrao": 0.54, "varre": 0.4, "cai": 0.86}.get(c.acao, 0.0); if c.acao == "corre" and c.get("modo", 0) == 1: ate = 0.28
		if ate > 0.0 and c.k <= ate: var q: Dictionary = J._tela(c.pts[0] if not c.pts.is_empty() and c.acao != "sob" else (c.pos as Vector3) + Vector3.UP * 4.0); q.tipo = "perigo"; q.k = clampf(c.k / ate, 0, 1); mk.append(q)
	if n.u.get("passo", "") in ["tocaia", "bote", "sente"]: var q: Dictionary = J._tela(n.u.pos); q.tipo = "perigo"; q.k = n.u.k if n.u.passo != "sente" else n.exposto; mk.append(q)
	return [ob, it, ik]
func aulas() -> void:
	var n := f(); var T: Dictionary = n.T.dicas; var h: Dictionary = n.h
	if n.etapa == Noite.Etapa.VOO and n.u.is_empty() and h.t > 3.0: J._diz("semente", 6.0)
	for b in n.bichos: if T.has(b.tipo) and not J._ditas.has(b.tipo): J._diz(b.tipo, 5.5)
	for par: Array in [["tocaia", "agua"], ["grita", "gaviao"], ["desce", "tecela"]]: if n.u.get("passo", "") == par[0] and not J._ditas.has(par[1]): J._dica_t = 0; J._diz(par[1], 6.5)
	if n.etapa == Noite.Etapa.VOO and not n.raios.is_empty() and not J._ditas.has("raios"): J._dica_t = 0; J._diz("raios", 5.0)
	if n.chefe != null and n.etapa == Noite.Etapa.CHEFE and n.chefe.tipo == "breu" and n.h.t > 2.0: if n.chefe.luz < 0.25 and n.chefe.t > 0.8 and n.chefe.acao != "surge": J._diz("escuro", 6.5)
	if n.chefe != null and n.etapa == Noite.Etapa.CHEFE and T.has(n.chefe.acao) and not J._ditas.has(n.chefe.acao): J._dica_t = 0; J._diz(n.chefe.acao, 5.5)
## música, legendas do fim da fase e a passagem para a próxima; devolve [tema, intensidade] ou []
func climax() -> Array:
	var n := f(); var E := Noite.Etapa
	match n.etapa:
		E.FINAL: return ["espreita", 0.4]
		E.LUME: return ["voo", 0.0]
		E.ESCOLHA:
			var fl: Array = n.T.escolha.fala; if n.esc.t > 0.6 and _esc_i == 0: _esc_i = 1; J._conta(fl[0], 4.4)
			elif n.esc.t > 5.4 and _esc_i == 1: _esc_i = 2; J._conta(fl[1], 5.0)
			if n.esc.t > 3.4 and not J._ditas.has("preco"): J._ditas["preco"] = true; J.ui.dica(n.T.escolha.sub, 600.0) # o preço da escolha fica escrito até decidir
			return ["escolha", 0.0]
		E.ULTIMA:
			for q: Array in n.T.sacrificio: if n.ult > float(q[0]) and n.ult - 0.2 < float(q[0]) and not J._ditas.has(q[1]): J._ditas[q[1]] = true; J._conta(q[1], 4.4)
			return ["sacrificio", 1.0]
		E.REI: return ["rei", 1.0]
		E.VENCIDA:
			if m() >= Mapa.GRUTA: return [J._tema, 0.0]
			var s := n.festa * 12.0
			if s > 2.8 and _festa_k == 0: _festa_k = 1; J._conta(n.T.fim[0], 4.4)
			elif s > 7.6 and _festa_k == 1: _festa_k = 2; J._conta(n.T.fim[1], 4.4)
			elif n.festa >= 1.0 and _festa_k == 2 and not J._final_ok: _festa_k = 3; _acabou()
			return ["amanhecer", 0.0]
	return []

## a terra foi vencida e a cena final dela já passou
func _acabou() -> void:
	J._final_ok = true; print("VENCIDA ", Mapa.NOMES[m()]); if J._args.has("robo") and not J._args.has("jornada"): J.get_tree().quit()
	else: J._acaba_terra()

# ---------------------------------------------------------------- acontecimentos
## devolve true se já cuidou do evento
func evento(e: Array, mudo: bool) -> bool:
	var n := f(); var T := n.T; var nome: String = e[0]; var p: Vector3 = e[1]; var d: Vector3 = e[2]; var v: float = e[3]; var l := p.distance_to(n.h.pos); var perto := clampf(1.0 - l / 60.0, 0, 1); var fx: Efeitos = J.fx
	if mudo and not nome in ["teia_rasga", "gotejo", "respingo"]: return false
	match nome:
		"semente":
			fx.solta("cura", p); J.heroi.evento("cura"); Som.tocar({Mapa.GRUTA: "casulo_abre"}.get(m(), "melhoria")); J.clima.clarao(p, COR[m()], 0.8); J._guarda_noite(); if n.pegas == 3: J.ui.aviso(T.cheio[0], T.cheio[1], 3.2)
			return true
		"flor_chama": Som.tocar("onda_comeca"); J.ui.aviso(T.flores[n.flor].acorda, T.defenda, 3.6); J.cam.treme(0.2); return true
		"flor_acende":
			fx.solta("flor_acende", p, Vector3.UP, 1.5); Som.tocar(FLOR_SOM[m()]); J.clima.clarao(p, COR[m()], 2.2); J.cam.treme(0.35); J._alvo_ritmo = 0.45; J._lento = 1.1; J.heroi.evento("cura"); J.ui.aviso(["", "Uma luz acesa", "Duas luzes acesas", "As três luzes"][n.n_acesas()], "", 3.0); return true
		"chefe":
			if J._args.has("sobra"): J.n.chefe.vida = J.n.chefe.vida_max * float(J._args.sobra) # --sobra=0.1: vai direto ao fim da luta
			_esc_i = 0; if J._apresenta(n.chefe.tipo): return true
			J.ui.aviso(T.chefe[0], T.chefe[1], 5.0); if not J._vistos.has(n.chefe.tipo): J._narra(T.chefe[1])
			Som.tocar("breu_surge" if m() == Mapa.CERNE else "golpe_chao", p); J.cam.treme(0.5); return true
		"chefe_fase": if T.chefe_fase[int(v) - 1] != "": J._conta(T.chefe_fase[int(v) - 1], 3.2); J.cam.treme(0.4)
		"chefe_morre": Som.tocar("chefe_cai", p); J._chefes[n.chefe.tipo].evento("morte"); J.cam.treme(0.8); J.clima.clarao(p, COR[m()], 1.6); J._alvo_ritmo = 0.3; J._ritmo = 0.3; J._lento = 1.6; if not m() in [Mapa.GRUTA, Mapa.CERNE]: J._conta(T.chefe_morre, 4.5)
		"final": J.ui.aviso(T.arena[0], T.arena[1], 5.0); J._narra(T.arena[1]); J._guarda_noite(); return true
		"vagalumes_livres": fx.solta("vagalumes", p, Vector3.UP, 3.0); Som.tocar("vagalumes_livres", p); J.clima.clarao(p, Color(1, 0.85, 0.45), 2.4); J._conta(T.chefe_morre, 5.0); return true
		"lume_nasce": Som.tocar("lume_nasce", p); J.clima.clarao(p, COR[m()], 1.2); J._guarda_noite(); J.ui.aviso(T.lume[0], T.lume[1], 4.5); return true
		"lume_da_terra" when m() in [Mapa.GRUTA, Mapa.COPA]:
			J._limpa_bichos(); if J._pressa(): _acabou()
			else: var c := CenaMeio.new(); c.qual = "resgate" if m() == Mapa.GRUTA else "rapto"; J._toca_cena(c, _acabou)
			return true
		"breu_tomba": J._conta(T.refaz[0], 2.6); Som.tocar("chefe_cai", p); Som.tocar("gaiola_quebra", n.arena(30.0)); J.fx.solta("impacto_casca", n.arena(30.0), Vector3.UP, 3.0); J.cam.treme(0.8); J._alvo_ritmo = 0.35; J._ritmo = 0.35; J._lento = 1.6; J.clima.clarao(n.arena(30.0), Color(0.8, 1.0, 0.45), 1.6); _esc_i = 0; return true
		"breu_refaz": Som.tocar(nome, p); J._conta(T.refaz[1], 5.0); return true
		"breu_pousou": Som.tocar("golpe_chao", p); fx.solta("golpe_chao", p, Vector3.UP, 2.4); fx.solta("poeira", p, Vector3.UP, 2.4); J.cam.treme(0.9); return true
		"breu_onda": Som.tocar("breu_onda", p); fx.solta("coaxo", p, Vector3.UP, 62.0); J.cam.treme(0.4); return true
		"breu_cega": Som.tocar("apaga"); J.ui.legenda("Ele apagou a sua lanterna. Ela já volta.", 2.4); return true
		"lanterna_morre": Som.tocar("flor_dano", p); Som.tocar("apaga", p); J.ui.legenda("Uma lanterna se foi.", 2.6); return true
		"escolha": J._musica("escolha"); J.heroi.evento("cura"); J._pisco.evento("da_luz"); Som.tocar("pisco_voz_2", p); J.ui.limpa_recados(); J.ui.aviso(T.escolha.titulo, "", 3.2); J._abre_capa(-2); J._capa.get_child(0).modulate.a = 1.0; J._fecha_capa(1.1); _corta_escolha(); return true
		"recusa": J._ditas.erase("preco"); J.ui.limpa_recados(); Som.tocar("breu_risada", n.chefe.pos); J._conta(T.escolha.nao[mini(int(v) - 1, T.escolha.nao.size() - 1)], 4.0); J.cam.corta(n.h.pos); return true
		"ultima": J.ui.limpa_recados(); Som.tocar("pisco_da_luz", p); J._pisco.evento("da_luz"); fx.solta("melhoria", p); J.heroi.evento("melhoria"); J.clima.clarao(p, Color(1, 0.85, 0.5), 2.0); J.ui.aviso(T.ultima[0], T.ultima[1], 4.0); J.cam.corta(n.h.pos); J.cam.treme(0.4); return true
		"rei_cai": Som.tocar("apaga", p); Som.tocar("chefe_cai", n.chefe.pos); J.clima.clarao(p, Color(1, 0.9, 0.65), 1.6); J.cam.treme(0.6); J._coroa(); return true
		"golpe_rei": fx.solta("impacto_casca", p, -d, 2.5); fx.solta("golpe_chao", p, Vector3.UP, 2.4); Som.tocar("golpe_chao", p); Som.tocar("nova", p); J.cam.treme(1.0); return true
		"explosao_luz": Som.tocar("explosao_luz"); fx.solta("nova", p, Vector3.UP, 3.0); J.clima.clarao(p, Color(1, 0.9, 0.65), 6.0); J._comeca_final_cena(); return true
		"lume_da_terra": Som.tocar("flor_mae_abre" if m() == Mapa.COPA else "lume_da_terra"); _festa_k = 0; J._final_ok = false; J.ui.cinema = true; J._limpa_bichos(); fx.solta("flor_acende", p, Vector3.UP, 2.4); J.clima.clarao(p, COR[m()], 2.6); J.cam.corta_cinema(J.cam.global_position, n.h.pos, J.cam.fov); return true
		"polen": fx.solta("polen", p); Som.tocar("polen", p, 0.0, pow(2.0, [0, 2, 4, 7, 9, 12, 14, 16, 19, 21, 24, 26, 28, 31][clampi(int(v) - 1, 0, 13)] / 12.0 - 1.0)); return true
		"corrente_comeca": Som.tocar("corrente_comeca", p); J.ui.legenda("Siga o pólen", 2.0); return true
		"corrente_perdida": Som.tocar("corrente_perdida"); J.ui.legenda("A corrente se desfez. Toque na gota de sol outra vez.", 3.0); return true
		"teia_rasga": J.mata.rompe_teia(int(v)); fx.solta("teia_rompe", p, d, 1.6); Som.tocar("teia_rasga", p); return true
		"respingo": fx.solta("respingo", p, Vector3.UP, v * 1.7 if v > 1.0 else v); _agua(p, v); Som.tocar("respingo" if v > 0.7 else "respingo_leve", p); J.cam.treme(0.3 * v * perto); return true
		"gotejo":
			fx.solta("gotejo", p, d); _got += 1; if _got % 2 == 0: _agua(p, 0.22)
			if _got % 9 == 0: Som.tocar("respingo_leve", p, -9.0)
			return true
		"sapo_coaxa": fx.solta("coaxo", p, Vector3.UP, v); _agua(Vector3(p.x, 0, p.z), 1.4)
		"raio_cai": fx.solta("raio_cai", p); Som.tocar("raio_cai", p); J.cam.treme(0.6 * clampf(1.0 - l / 50.0, 0.1, 1)); if m() == Mapa.COPA: _relampago(p, 0.28)
		"raio_avisa": if randf() < 0.6: Som.tocar("raio_avisa", p)
		"trovao_longe": if m() == Mapa.COPA: _relampago(p, 0.6)
		"gaviao_grita", "aranha_fio": if n.chefe == null: J._conta(T.perigo, 4.0)
		"bolhas": J._conta(T.perigo, 2.6)
		"espreita_passou": J._conta(T.passou[J._rg.randi() % T.passou.size()], 3.0)
		"pousa": if l > 40.0: return true
		"golpe_chao": if m() == Mapa.BREJO: _agua(p, v)
	if nome == "raio_cai" or nome == "raio_avisa": return true
	if nome.begins_with("morte_") and not nome in ["morte_mutuca", "morte_vespa", "morte_bombardeiro", "morte_bruxa"]:
		var b: BichoModelo = J._bichos.get(int(v)); if b != null: b.evento("morte")
		fx.solta(nome, p, d); Som.tocar(nome, p); return true
	if FX.has(nome): fx.solta(FX[nome][0], p, d if d.length() > 0.1 else Vector3.UP, FX[nome][1] * (v if v > 0.05 and nome == "terra" else 1.0))
	if TREME.has(nome): J.cam.treme(TREME[nome] * clampf(1.0 - l / 70.0, 0.15, 1.0))
	var s: String = SOM.get(nome, nome if nome in IGUAIS else ""); if s != "": Som.tocar(s, p)
	return nome in IGUAIS or SOM.has(nome) or FX.has(nome)
const IGUAIS := ["breu_passos", "breu_garra", "breu_ferrao", "breu_crava", "breu_solta", "breu_varre", "breu_corre", "breu_cospe", "breu_apaga", "breu_some", "breu_cai", "breu_devora", "breu_brilha", "breu_come", "teia_gruda", "estrela_cai", "estrela_some", "corrente_completa", "bolhas", "gaviao_grita", "gaviao_mergulha", "sapo_salto", "sapo_mergulha", "sapo_enche", "sapo_lingua", "sapo_coaxa", "sapo_cospe", "papo_estoura", "espreita_passou", "aranha_espia", "aranha_bote", "aranha_fio", "aranha_teia", "aranha_mira", "aranha_ovos", "aranha_danca", "barata_jato", "gafanhoto_pula", "aranhinha_pula", "pousa", "mariposa_canto", "mariposa_rasante", "mariposa_po", "mariposa_engasga", "mariposa_olhos", "vidro_racha", "teiu_irrompe", "teiu_bote", "teiu_rabada", "teiu_sopro", "teiu_sol", "teiu_brasa", "cauda_solta", "escudo_quebra", "escudo_volta", "companheira_tiro"]
## clarão de raio: fraco nos golpes seguidos, e quase nada para quem desligou o tremor
func _relampago(p: Vector3, forca: float) -> void: J.clima.relampago(p, forca * (1.0 if Dados.opcoes.tremor else 0.3))
func _agua(p: Vector3, forca: float) -> void: if m() == Mapa.BREJO: J.mata.onda(Vector3(p.x, 0, p.z), forca * (2.4 if forca > 0.5 else 1.0))
