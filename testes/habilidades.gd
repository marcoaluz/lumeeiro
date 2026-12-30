extends "res://scripts/principal.gd"
## Filma as habilidades uma por uma, dentro do jogo de verdade: monta a cena, dispara a ação e põe a câmera de lado.
## godot --write-movie x.avi --fixed-fps 30 --resolution 640x360 res://testes/habilidades.tscn -- --robo --limpo --terra=1 --tomadas=sapo_lingua,sapo_salto
## Sai uma linha "TOMADA nome quadro_inicial quadro_final" por tomada, para cortar o filme depois (D:/DEV/lumeeiro/filme-habilidades/oficina: hab.py filma, corta.py corta em mp4 e gif, monta.py faz a página).
const PRE := 0.8; const ALTO := {"louva": 5.0, "lacraia": 2.0, "urutau": 9.0, "sapo": 5.0, "teiu": 2.0, "aranha": 7.0, "mariposa": 0.0, "breu": 7.0}; const TAM := {"louva": 11.0, "lacraia": 24.0, "urutau": 26.0, "sapo": 19.0, "teiu": 27.0, "aranha": 23.0, "mariposa": 32.0, "breu": 34.0}
## nome: [duração, distância do herói, fase]
const CHEFE := {
	"louva_golpe": [2.6, 9.0, 1], "louva_gira": [2.6, 9.5, 2], "louva_salto": [2.8, 20.0, 1], "louva_some": [3.8, 13.0, 3], "louva_asas": [2.5, 16.0, 2],
	"lacraia_corre": [2.8, 18.0, 1], "lacraia_cospe": [3.6, 18.0, 2], "lacraia_bote": [3.4, 17.0, 2], "lacraia_enrola": [3.6, 14.0, 1],
	"urutau_grita": [3.8, 26.0, 1], "urutau_mergulha": [3.2, 24.0, 1], "urutau_olha": [4.0, 24.0, 2], "urutau_persegue": [4.5, 20.0, 2],
	"sapo_lingua": [2.6, 21.0, 1], "sapo_salto": [3.0, 20.0, 1], "sapo_bote": [6.2, 20.0, 2], "sapo_coaxa": [5.4, 17.0, 1], "sapo_cospe": [2.2, 17.0, 2],
	"teiu_corre": [2.8, 24.0, 1], "teiu_bote": [2.8, 15.0, 2], "teiu_rabada": [2.4, 14.0, 1], "teiu_cava": [5.6, 20.0, 2], "teiu_cauda": [4.2, 14.0, 1], "teiu_sol": [5.4, 20.0, 1],
	"aranha_bote": [2.8, 20.0, 1], "aranha_teia": [1.9, 20.0, 1], "aranha_fio": [6.6, 16.0, 1], "aranha_danca": [4.8, 18.0, 2], "aranha_ovos": [4.0, 17.0, 3],
	"mariposa_rasante": [3.0, 28.0, 1], "mariposa_raio": [4.2, 24.0, 2], "mariposa_olhos": [4.4, 22.0, 2], "mariposa_po": [4.6, 22.0, 2], "mariposa_bebe": [7.0, 20.0, 1], "mariposa_chama": [4.0, 22.0, 2],
	"breu_garra": [3.0, 15.0, 2], "breu_ferrao": [3.6, 20.0, 1], "breu_varre": [2.8, 16.0, 1], "breu_corre": [3.2, 28.0, 1], "breu_cai": [4.6, 20.0, 2], "breu_cospe": [3.4, 24.0, 2], "breu_apaga": [4.0, 22.0, 2], "breu_devora": [5.0, 20.0, 3], "rei_investida": [3.4, 26.0, 3],
	"louva_voo": [3.6, 40.0, 1], "aranha_fios": [6.6, 34.0, 1], "louva_espinho": [3.0, 17.0, 2], "lacraia_bola": [5.6, 20.0, 2], "lacraia_gosma": [7.0, 18.0, 2], "urutau_guincho": [3.4, 19.0, 1], "sapo_jorro": [3.4, 24.0, 1], "teiu_sopro": [3.0, 22.0, 1], "breu_laser": [5.6, 27.0, 1],
	"louva_morta": [4.0, 14.0, 1], "lacraia_morta": [4.5, 16.0, 1], "sapo_morta": [4.5, 20.0, 1], "teiu_morta": [4.5, 18.0, 1], "aranha_morta": [5.0, 20.0, 1], "mariposa_morta": [5.5, 22.0, 1],
	"esquiva": [2.4, 8.5, 1], "vendaval_esquiva": [3.4, 8.5, 1]}
var _lista: PackedStringArray; var _i := -1; var _nome := ""; var _tg := 0.0; var _dur := 0.0; var _pre := PRE; var _marcou := false; var _q0 := 0; var _lado := 1.0; var _o := Vector3.ZERO; var _al := Vector3.ZERO; var _cortou := false; var _casa := {}; var _fez := {}; var _rumo := Vector3(0, 0, -1); var _espera_chefe := 0.0; var _alt0 := 6.0; var _seta: Polygon2D; var _canto := Vector3.INF; var _flor := 3; var _luz: DirectionalLight3D; var _ld := Vector3.RIGHT; var _depois_rei := 0.0
func _process(dt: float) -> void:
	super(dt)
	if _marcou and _nome == "rei_investida" and modo != Modo.JOGO: # o golpe do Rei emenda no epílogo (rode com --cenas)
		_depois_rei += dt; if _depois_rei > 2.4: print("TOMADA %s %d %d" % [_nome, _q0, Engine.get_process_frames()]); print("FIM DAS TOMADAS"); _marcou = false; get_tree().quit()
		return
	if not _pronto or n == null or modo != Modo.JOGO: return
	if _i < 0: _lista = String(_args.get("tomadas", "")).split(",", false); _proxima_tomada(); return
	_aponta()
	if not _marcou and _tg >= _pre + (0.5 if _nome == "urutau_persegue" else -0.25): _marcou = true; _q0 = Engine.get_process_frames()
	if _marcou and _tg >= _pre + _dur: print("TOMADA %s %d %d" % [_nome, _q0, Engine.get_process_frames()]); _proxima_tomada()
## de longe o besouro some no quadro: uma setinha dourada diz onde ele está
func _aponta() -> void:
	if _seta == null: var cl := CanvasLayer.new(); add_child(cl); _seta = Polygon2D.new(); _seta.polygon = PackedVector2Array([Vector2(-7, -11), Vector2(7, -11), Vector2(0, 0)]); _seta.color = Color(1.0, 0.82, 0.35, 0.9); cl.add_child(_seta)
	_seta.visible = CHEFE.has(_nome) and not cam.is_position_behind(heroi.global_position); _seta.scale = Vector2.ONE * get_viewport().get_visible_rect().size.y / 400.0; if _seta.visible: _seta.position = cam.unproject_position(heroi.global_position + Vector3.UP * 1.1)
func _proxima_tomada() -> void:
	_i += 1
	if _i >= _lista.size(): print("FIM DAS TOMADAS"); get_tree().quit(); return
	_nome = _lista[_i]; _tg = 0.0; _marcou = false; _cortou = false; _casa.clear(); _fez.clear(); _pre = PRE; n.bichos.clear(); n.tiros.clear(); n.gotas.clear(); n.gp.apaga(); n.freio = 0.0
	if n is Fase: var f: Fase = n; f.aneis.clear(); f.raios.clear(); f.nuvens.clear(); f.u.clear()
	var h: Dictionary = n.h; h.vel = Vector3.ZERO; h.inv = 0.0; h.inv_cd = 0.0; h.nova_cd = 0.0; h.lento = 0.0; h.cego = 0.0; h.aceso = true; h.brilho = 1.0; h.carga = 0.0; h.erase("enrolado"); h.garra = 0.0; h.embalo = 0; n.exposto = 0.0; n.seq = 0
	if CHEFE.has(_nome): _monta_chefe()
	else: _monta_heroi()
	h.vida = h.vida_max; h.lume = h.lume_max; _ant = h.pos; _acum = 0.0
func _centro() -> Vector3:
	if n is Fase: return (n as Fase).arena()
	if _canto != Vector3.INF: return _canto
	var melhor := -1.0 # na mata, a clareira mais aberta em volta da flor, sem a própria flor na frente
	for i in 5: for k in 16:
		var c: Vector3 = n.chao(Mapa.FLORES[i] + Vector2.from_angle(k * TAU / 16.0) * 19.0 if not _nome.begins_with("urutau") else Vector2(0, 74) + Vector2.from_angle(k * TAU / 16.0) * i * 9.0); var nota := 0.0
		for j in 12: var e := Vector3(0, 0, 1).rotated(Vector3.UP, j * TAU / 12.0); for r: float in [10.0, 18.0, 26.0]: nota += float(_livre_de(c + Vector3.UP * 5.0, n.chao(Vector2(c.x + e.x * r, c.z + e.z * r), 6.0)))
		if nota > melhor: melhor = nota; _canto = c; _flor = i
	print("CLAREIRA ", _canto, " flor ", _flor, " nota ", melhor, " de 36"); return _canto
func _livre_de(a: Vector3, b: Vector3) -> bool: return Mapa.ve(a, b)

# ---------------------------------------------------------------- chefes
func _monta_chefe() -> void:
	var v: Array = CHEFE[_nome]; var tipo := _nome.get_slice("_", 0); if tipo in ["esquiva", "vendaval"]: tipo = "louva"
	if tipo == "rei": tipo = "breu"
	_dur = float(v[0]) + float(_args.get("estica", 0.0)); var est := "vendaval" if _nome.begins_with("vendaval") else ""; if n.estilo != est: n.estilo = est; n._recalcula(); _atualiza_forma(); _pre = 2.4
	var c := _centro(); var melhor := -1.0; var d := Vector3(0, 0, 1)
	for k in 12: # o lado mais limpo: sem tronco entre a câmera, o herói e o chefe
		var e := Vector3(0, 0, 1).rotated(Vector3.UP, k * TAU / 12.0); var p := c + e * float(v[1]) + Vector3.UP * 6.0; var livre := float(_livre_de(p, c + Vector3.UP * 6.0)) * 2.0 + (1.0 - clampf((Mapa.colide(p, 2.0)[1] as Vector3).length(), 0, 1))
		for s: float in [-1.0, 1.0]:
			var dc := maxf(float(v[1]) * 0.72, float(TAM[tipo]) * 0.95) + 7.0; var o := (p + c) * 0.5 + e.cross(Vector3.UP) * s * dc + Vector3.UP * dc * 0.3; var nota := livre
			for alto: float in [1.0, 6.0, 13.0]: nota += float(_livre_de(o, c + Vector3.UP * alto)) + float(_livre_de(o, p + Vector3.UP * (alto - 6.0) * 0.4)) + float(_livre_de(o + Vector3.UP * 3.0, (p + c) * 0.5 + Vector3.UP * alto))
			if nota > melhor: melhor = nota; d = e; _lado = s
	var h: Dictionary = n.h; h.pos = n.chao(Vector2(c.x + d.x * v[1], c.z + d.z * v[1]), 5.0 if tipo != "mariposa" else 9.0) if not _nome in ["louva_voo", "aranha_fios", "louva_espinho", "teiu_sopro", "breu_laser", "lacraia_bola", "sapo_jorro"] else n.chao(Vector2(c.x + d.x * v[1], c.z + d.z * v[1]), 12.0); _alt0 = h.pos.y
	if n.chefe == null or n.chefe.tipo != tipo or n.chefe.acao == "persegue":
		if tipo == "urutau": n.etapa = Noite.Etapa.FINAL; n._nasce_urutau()
		else:
			if not n is Fase: n.flor = _flor; n.acesas[_flor] = true
			n._comeca_chefe(tipo)
		n.ev.clear(); _pre = 1.6
	if tipo in ["urutau", "breu"] and _luz == null: _luz = DirectionalLight3D.new(); _luz.light_energy = 0.9 if tipo == "urutau" else 1.9; _luz.light_color = Color(0.72, 0.85, 1.0); _luz.shadow_enabled = false; _luz.light_volumetric_fog_energy = 0.0; add_child(_luz) # luz de filmagem: a coruja e o Breu são da cor da noite
	var x: Dictionary = n.chefe; x.vida = x.vida_max * [0.95, 0.5, 0.2][int(v[2]) - 1]; x.fase = int(v[2]); x.pos = c; x.dir = -d; x.dir = d; x.vel = Vector3.ZERO; x.abertura = false; x.conta = 0; x["brecha"] = 0.0; x["solta"] = []
	if tipo in ["teiu", "lacraia"]:
		x["cauda"] = int(v[2]) == 1; var passo := 2.4 if tipo == "teiu" else 1.5; var lad := d.cross(Vector3.UP); for i: int in x.pts.size(): var q: Vector3 = c - d * (i * passo) + lad * sin(i * 0.35) * 2.0; x.pts[i] = n.chao(Vector2(q.x, q.z), 3.2 if tipo == "teiu" and i < 9 else 1.4)
	x.acao = {"louva": "atordoado", "lacraia": "atordoado", "urutau": "atordoado", "mariposa": "paira", "teiu": "atordoado", "aranha": "atordoado"}.get(tipo, "espera"); x.t = 0.0; x.k = 0.0; x.dur = 60.0
	if tipo == "mariposa": x.pos = c + Vector3.UP * 14.0
	if tipo == "aranha": x["ancora"] = Vector3(c.x, Mapa.teto(c.x, c.z), c.z)
	if _nome == "rei_investida": n.etapa = Noite.Etapa.REI; x.passo = "rei"; (n as Fase).levanta_rei(); h.mira = -d; h.pos = c + d * 21.0 + Vector3.UP * 7.0; x.pos = c; x.dir = d; _alt0 = h.pos.y; _atualiza_forma(); _pre = 3.0; n.ev.clear(); return
	if tipo == "breu": for i in n.nf: n.acesas[i] = true; n.abert[i] = 1.0
	if tipo == "breu": x.luz = 1.0; x.clarao = 9.0; x.passo = ""; x["prox"] = 1e9; x["lanterna"] = -1
func _age() -> void: # dispara a ação do chefe, com o mesmo preparo que a regra faz
	var x: Dictionary = n.chefe; var h: Dictionary = n.h; var f: Fase = n as Fase; var mira: Vector3 = f._na_roda(h.pos) if f != null else n.chao(Vector2(h.pos.x, h.pos.z))
	x["de"] = x.pos; x["para"] = mira; x["fez"] = false; x["puls"] = 0; x["n"] = 0; x["bateu"] = false
	match _nome:
		"louva_golpe", "esquiva", "vendaval_esquiva": n._c_acao("golpe", 1.25); n._e("louva_golpe", x.pos)
		"louva_gira": n._gira(x, 1.0)
		"louva_salto": n._c_acao("salto", 1.35); n._e("louva_salto", x.pos)
		"louva_voo": x["caca"] = 6.0; Ataques.comeca_voo(n, x, 1.0)
		"louva_some": n._c_acao("some", 1.6); n._e("louva_some", x.pos + Vector3.UP * 4)
		"louva_asas": n._c_acao("asas", 1.7); n._e("louva_asas", x.pos + Vector3.UP * 6)
		"lacraia_corre": n._c_acao("corre", 5.0); x.t = 2.4; x["modo"] = 1
		"lacraia_cospe": n._c_acao("cospe", 3.4); n._e("lacraia_cospe", x.pts[0])
		"lacraia_bote": n._c_acao("bote", 2.0); x["de"] = x.pts[0]; n._e("lacraia_cospe", x.pts[0])
		"lacraia_enrola": n._c_acao("enrola", 3.0); for i in 3: n.nasce("vespa" if i % 2 == 0 else "mutuca", x.pts[0] + Vector3.UP * 4)
		"urutau_grita": n._c_acao("grita", 1.5); n._e("urutau_grito", x.pos + Vector3.UP * 18)
		"urutau_mergulha": x.pos = x.pos + Vector3.UP * 26.0 - (x.dir as Vector3) * 14.0; x["de"] = x.pos; x["para"] = h.pos; n._c_acao("mergulha", 1.12); n._e("urutau_mergulha", x.pos)
		"urutau_olha": x["olhar"] = (x.dir as Vector3).rotated(Vector3.UP, 0.9); n._c_acao("olha", 8.0); n._e("urutau_abre", x.pos + Vector3.UP * 18)
		"louva_espinho": n._c_acao("espinho", 2.3); n._e("louva_ergue", x.pos + Vector3.UP * 8.0)
		"lacraia_bola": Ataques.comeca_bola(n, x)
		"lacraia_gosma": # três poças de idades diferentes; a do meio ele estoura
			n._c_acao("cospe", 3.4); n._e("lacraia_cospe", x.pts[0]); var ld := (x.dir as Vector3).cross(Vector3.UP)
			for i in 3: var g := n.chao(Vector2(h.pos.x, h.pos.z) + (Vector2(-x.dir.x, -x.dir.z) * 0.0 + Vector2(x.pos.x - h.pos.x, x.pos.z - h.pos.z) * 0.42) + Vector2(ld.x, ld.z) * (i - 1) * 6.5, 0.4); Ataques.gosma_cai(n, g); n.gosmas[-1].r = 1.2 + 1.0 * i; n.gosmas[-1].dano = 26.0 * float(i > 0)
		"urutau_guincho": x.pos = x.pos + Vector3.UP * 14.0; n._c_acao("guincho", 2.1); n._e("urutau_puxa", x.pos)
		"sapo_jorro": n._c_acao("jorro", 2.5); n._e("sapo_jorro", x.pos)
		"teiu_sopro": n._c_acao("sopro", 1.75); n._e("teiu_inspira", x.pts[0])
		"breu_laser": Ataques.comeca_laser(f, x, 1.0)
		"louva_morta", "lacraia_morta", "sapo_morta", "teiu_morta", "aranha_morta", "mariposa_morta": h.imune = 0.0; x.vida = 1.0; x["brecha"] = 1.0; n._fere_chefe(500.0, x.pos)
		"sapo_lingua": x["linguas"] = 1; n._c_acao("lingua", 1.18); n._e("sapo_mira", f._boca(x))
		"sapo_salto": n._c_acao("salto", 1.55); n._e("sapo_salto", x.pos)
		"sapo_bote": n._c_acao("mergulha", 1.1); n._e("sapo_mergulha", x.pos)
		"sapo_coaxa": n._c_acao("coaxa", 5.2); x["furou"] = false; n._e("sapo_enche", x.pos)
		"sapo_cospe": n._c_acao("cospe", 1.7)
		"teiu_corre": f._t_corre(x, 1)
		"teiu_bote": n._c_acao("bote", 1.35); n._e("teiu_bote", x.pts[0])
		"teiu_rabada": n._c_acao("rabada", 1.6); x["alta"] = true; x["lado"] = 1.0; n._e("teiu_rabada", x.pts[8])
		"teiu_cava": n._c_acao("cava", 1.35); n._e("teiu_cava", x.pts[0])
		"teiu_cauda": x.vida = x.vida_max * 0.5 # na segunda fase ela se solta
		"teiu_sol": n._c_acao("sol", 4.2); x["sol_vida"] = x.vida; n._e("teiu_sol", x.pts[0])
		"aranha_bote": n._c_acao("bote", 1.2); n._e("aranha_bote", x.pos)
		"aranha_teia": n._c_acao("teia", 1.7); n._e("aranha_mira", x.pos)
		"aranha_fios": x["caca"] = 6.0; x["caca_alto"] = true; x["puls"] = 0; x["de"] = x.pos + Vector3.UP * 7.0; n._c_acao("fio", 5.2); n._e("aranha_fio", x.pos)
		"aranha_fio": x["de"] = x.pos + Vector3.UP * 7.0; n._c_acao("fio", 5.2); n._e("aranha_fio", x.pos)
		"aranha_danca": n._c_acao("danca", 4.6); n._e("aranha_danca", x.pos)
		"aranha_ovos": n._c_acao("ovos", 1.8); n._e("aranha_ovos", x.pos)
		"mariposa_rasante": n._c_acao("rasante", 2.3)
		"mariposa_raio": n._c_acao("raio", 3.6); n._e("mariposa_canto", x.pos)
		"mariposa_olhos": n._c_acao("olhos", 4.4); n._e("mariposa_olhos", x.pos)
		"mariposa_po": n._c_acao("po", 2.4); n._e("mariposa_po", x.pos)
		"mariposa_bebe": n._c_acao("bebe", 6.5); n._e("mariposa_bebe", x.pos)
		"mariposa_chama": f._chama(["aleluia", "aleluia", "aleluia", "aleluia", "aleluia", "aleluia", "bruxa"], x.pos, 7); n._c_acao("paira", 6.0)
		"breu_garra": x["garra"] = 1; x["golpes"] = 2; n._c_acao("garra", 1.25); n._e("breu_garra", x.pos)
		"breu_ferrao": x["golpes"] = 1; n._c_acao("ferrao", 1.5); n._e("breu_ferrao", x.pos)
		"breu_varre": n._c_acao("varre", 2.1); n._e("breu_varre", x.pos)
		"breu_corre": n._c_acao("corre", 1.9); n._e("breu_corre", x.pos)
		"breu_cai": f._b_some(x, "cai")
		"breu_cospe": n._c_acao("cospe", 2.0)
		"breu_apaga": n._c_acao("apaga", 2.7); n._e("breu_apaga", x.pos)
		"breu_devora": x["lanterna"] = 0; f._b_devora(x)

# ---------------------------------------------------------------- herói, golpes e bichos (no escuro limpo da Gruta (--terra=3); o gavião é do Campo)
## nome: [duração, alvos (tipo, à frente, ao lado, acima)...]
const LEQUE := [["vespa", 13, -3, 0], ["vespa", 15, 0, 1], ["vespa", 13, 3, 0]]; const RODA := [["vespa", 7, 0, 0], ["vespa", 3, 6, 0], ["vespa", 3, -6, 1], ["vespa", -5, 4, 0], ["vespa", -5, -4, 0]]; const LONGE := [["vespa", 34, -4, 0], ["vespa", 38, 1, 1], ["vespa", 34, 5, 0]]
const HEROI := {
	"fagulha": [2.6, LEQUE], "investida": [2.0, [["vespa", 9, 0, 0]]], "carregada": [2.8, [["vespa", 9, 0, 0], ["vespa", 14, 0, 0], ["vespa", 19, 0, 0]]], "clarao": [2.4, RODA], "rasante": [3.4, []], "apagada": [3.8, RODA],
	"ariete_tiro": [2.6, [["vespa", 9, -2, 0], ["vespa", 10, 1, 0], ["vespa", 9, 3, 0]]], "ariete_embalo": [3.0, [["vespa", 8, 0, 0], ["vespa", 17, 1, 0], ["vespa", 26, 0, 0], ["mutuca", 25, 4, 0], ["mutuca", 25, -4, 0]]],
	"muralha_tiro": [2.8, LEQUE], "muralha_rancor": [2.6, RODA], "vendaval_tiro": [2.8, LEQUE], "vendaval_duas": [2.4, [["vespa", 10, 0, 0], ["vespa", 24, 0, 0]]], "farol_tiro": [2.6, LONGE], "farol_mira": [3.0, LONGE],
	"raio": [3.0, LEQUE], "raio_prisma": [3.0, LEQUE], "raio_agulha": [3.2, LEQUE], "abalo": [2.6, RODA], "abalo_espinheiro": [4.2, RODA], "abalo_casulo": [5.8, RODA], "trovao": [2.6, RODA], "trovao_corrente": [2.8, RODA], "trovao_tempestade": [5.0, RODA], "enxame": [4.2, LEQUE], "enxame_colmeia": [5.0, RODA], "enxame_sol": [4.8, LEQUE],
	"pisco_atira": [3.2, LEQUE], "pisco_clarao": [2.6, RODA], "pisco_levanta": [3.0, []], "guia": [4.0, []],
	"mutuca": [3.6, [["mutuca", 9, 0, 1], ["mutuca", 10, -2, 2], ["mutuca", 9, 2, 0], ["mutuca", 11, 1, 1]]], "vespa": [3.8, [["vespa", 10, 0, 1]]], "bombardeiro": [4.2, [["bombardeiro", 11, 0, 1]]], "bruxa": [4.0, [["bruxa", 9, 0, 1]]], "libelula": [3.8, [["libelula", 12, 0, 1]]],
	"barata": [4.4, [["barata", 11, 0, -4]]], "barata_bote": [3.4, [["barata", 7, 0, -4]]], "gafanhoto": [3.6, [["gafanhoto", 11, 0, -4]]], "abelha": [3.8, [["abelha", 9, 0, 1], ["abelha", 10, -2, 0], ["abelha", 9, 2, 1], ["abelha", 11, 1, 2]]], "aranhinha": [4.0, [["aranhinha", 10, 0, -4]]], "aranhinha_pula": [3.4, [["aranhinha", 7, 0, -4]]],
	"aleluia": [4.0, [["aleluia", 10, -3, 1], ["aleluia", 11, 0, 2], ["aleluia", 10, 3, 0], ["aleluia", 12, 2, 1], ["aleluia", 12, -1, 0], ["aleluia", 9, 1, 2], ["aleluia", 13, -3, 2]]], "gaviao": [3.6, []]}
const SOLTOS := ["mutuca", "vespa", "bombardeiro", "bruxa", "libelula", "barata", "barata_bote", "gafanhoto", "abelha", "aranhinha", "aranhinha_pula", "aleluia"]
func _monta_heroi() -> void:
	var v: Array = HEROI[_nome]; _dur = v[0]; n.chefe = null; n.etapa = Noite.Etapa.VOO; n.flor = -1; for i in n.sementes.size(): n._guarda[i] = true
	var a := _nome.get_slice("_", 0); var est := a if a in Noite.ESTILOS.values() else ""; n.arv = {"chifre": 3, "casca": 3, "asas": 3, "lanterna": 3}; var solto := _nome in SOLTOS
	if n.estilo != est: n.estilo = est; _pre = 2.6
	n.mudas = 4 if a == "pisco" else 3; n._recalcula(); n.gp.ativo = ""; n.gp.via = {}
	if Especial.RAMO.has(a): n.gp.ativo = a; n.gp.tem = [a]; n.gp.carga = 1.0; if "_" in _nome: n.gp.via = {a: _nome.get_slice("_", 1)}; n.gp.tem.append(_nome.get_slice("_", 1)); _pre = 2.2
	else: _pre = maxf(_pre, 1.2)
	_atualiza_forma(); var c := _centro(); _rumo = Vector3(0, 0, -1); var p := c - _rumo * 12.0; n.h.pos = n.chao(Vector2(p.x, p.z), 1.6 if _nome == "rasante" else 2.8 if a in ["barata", "gafanhoto", "aranhinha"] else 5.0); if _nome == "rasante": n.h.pos = n.chao(Vector2(p.x, p.z + 10.0), 1.6)
	n.h.mira = _rumo; _lado = 1.0; var d := _rumo.cross(Vector3.UP); var k := 0
	for b: Array in v[1]:
		if not _reserva.has(b[0]): _reserva[b[0]] = [] # bicho que não mora na Gruta
		var q: Vector3 = (n.h.pos as Vector3) + _rumo * float(b[1]) + d * float(b[2]) + Vector3.UP * float(b[3]); var ch := Mapa.altura(q.x, q.z); q.y = maxf(q.y, ch + 1.0); n.nasce(b[0], q); var x: Dictionary = n.bichos[-1]; x.vida = 1e6 if solto else (26.0 if a == "pisco" else 95.0); x.vida_max = x.vida; x["dir"] = -_rumo; x.cd = 0.0 if solto else 1e6; _casa[x.id] = q; x["pp"] = q; k += 1
	if _nome == "gaviao": n.u = {"tipo": "gaviao", "passo": "ronda", "acao": "", "pos": n.h.pos + Vector3(16, 0, -10), "dir": Vector3.FORWARD, "t": 0.0, "k": 0.0, "dur": 8.5, "abertura": false}; n.exposto = 0.2
func _uma_vez(q: String, quando: float, t: float) -> bool:
	if t < quando or _fez.has(q): return false
	_fez[q] = true; return true
func _entrada() -> Dictionary:
	if _i < 0 or _nome == "": return {"mover": Vector3.ZERO, "mira": n.h.mira, "investir": false, "nova": false, "apagar": false, "especial": false, "atirar": false, "interagir": false, "segura": false}
	_tg += Noite.DT; var h: Dictionary = n.h; var t := _tg - _pre; var r := {"mover": Vector3.ZERO, "mira": _rumo, "investir": false, "nova": false, "apagar": false, "especial": false, "atirar": false, "interagir": false, "segura": false}
	if h.imune <= 0.0 and _nome != "pisco_levanta": h.vida = h.vida_max
	if not CHEFE.has(_nome) or not _nome in ["mariposa_bebe"]: h.lume = maxf(h.lume, h.lume_max * 0.6)
	if n is Fase: (n as Fase).temporal = 99.0; (n as Fase).vibra = 0.0; (n as Fase).baixo = 0.0
	if n.chefe != null and CHEFE.has(_nome):
		var x: Dictionary = n.chefe; var foco := _foco(); r.mira = (foco - (h.pos as Vector3)).normalized()
		if _uma_vez("age", 0.0, t):
			if _nome == "urutau_persegue": _persegue()
			elif _nome != "rei_investida": _age()
		if t < 0.0: x.t = 0.0; h.pos.y = lerpf(h.pos.y, _alt0, 0.1); h.vel = Vector3.ZERO
		if x.tipo == "breu" and (t < 0.0 or not _nome in ["breu_cai", "breu_apaga"]): x.clarao = 9.0
		if _nome.ends_with("esquiva") and x.acao == "golpe" and x.k > 0.455 and _uma_vez("inv", 0.0, t): r.investir = true; r.mover = (r.mira as Vector3).cross(Vector3.UP) * _lado; r.mira = r.mover
		if _nome == "rei_investida": h.lume = h.lume_max; r.investir = _uma_vez("i", 0.7, t); if t < 0.0: (n as Fase).rei_t = 0.0
		if _nome == "urutau_persegue": r.mover = Vector3.UP
		if _nome == "lacraia_gosma": for g in n.gosmas: if t > 3.2 and g.acao != "morre" and g.r > 2.0: r.mira = ((g.pos as Vector3) + Vector3.UP * float(g.r) * 0.5 - h.pos).normalized(); r.atirar = true; break
		if _nome == "mariposa_bebe" and _uma_vez("apaga", 3.0, t): r.apagar = true
		return r
	for b in n.bichos: # alvos parados no lugar, até alguém mexer com eles
		if _casa.has(b.id) and (t < 0.0 or not _nome in SOLTOS):
			b.cd = 1e6 if not _nome in SOLTOS else 0.12
			if b.acao == "voa" or b.acao == "chao": b.pos = (b.pos as Vector3).lerp(_casa[b.id] + Vector3.UP * sin(_t * 3.0 + b.id) * 0.25, 0.25); b.vel = Vector3.ZERO; b.dir = -_rumo
	if t < 0.0: h.vel = Vector3.ZERO; h.tranco = Vector3.ZERO; if _nome in ["farol_tiro", "vendaval_tiro"]: h.garra = 0.0
	match _nome:
		"fagulha", "ariete_tiro", "muralha_tiro", "farol_tiro": r.atirar = t > 0.2; if _nome == "farol_tiro": h.garra = 0.0
		"investida": r.investir = _uma_vez("i", 0.5, t)
		"carregada": r.segura = t > 0.2 and t < 1.35
		"clarao", "muralha_rancor", "pisco_clarao": r.nova = _uma_vez("n", 0.6, t); if _nome == "muralha_rancor" and t < 0.6: h.garra = 1.0
		"rasante": var y := Mapa.altura(h.pos.x, h.pos.z) + 1.5; if t > -0.6: r.mover = _rumo + Vector3.UP * clampf((y - h.pos.y) * 0.8, -0.6, 0.6)
		"apagada": r.apagar = _uma_vez("a", 0.7, t) or _uma_vez("b", 2.8, t)
		"ariete_embalo": r.investir = _uma_vez("1", 0.4, t) or _uma_vez("2", 1.0, t) or _uma_vez("3", 1.6, t)
		"vendaval_duas": r.investir = _uma_vez("1", 0.5, t) or _uma_vez("2", 0.95, t)
		"vendaval_tiro": r.atirar = t > 0.2; r.mover = _rumo.cross(Vector3.UP) * (0.7 if fmod(maxf(t, 0.0), 1.2) < 0.6 else -0.7) if t > 0.0 else Vector3.ZERO; h.garra = clampf(t * 1.2, 0.0, 1.0); r.mira = (_casa.values()[1] - (h.pos as Vector3)).normalized()
		"farol_mira": h.garra = clampf(t / 1.1, 0.0, 1.0) if not _fez.has("s") else h.garra; r.atirar = _uma_vez("s", 1.5, t)
		"pisco_levanta": if _uma_vez("m", 0.7, t): h.pisco_ok = true; h["escudo"] = 0.0; h.vida = 1.0; h.imune = 0.0; n.machuca(30.0, h.pos + Vector3(3, 1, 0))
		"gaviao": if _uma_vez("g", 0.5, t): n.exposto = 1.0
	if Especial.RAMO.has(_nome.get_slice("_", 0)):
		if t < 0.0: n.gp.carga = 1.0
		r.especial = _uma_vez("e", 0.4, t)
	return r
func _persegue() -> void:
	n.h.pos = Vector3(0, 30, 33); n._comeca_fuga(); n.chefe.pos = Vector3(8, 12, 48); n.espera = 0.0; _cortou = false; _ant = n.h.pos
func m_longe(al: Vector3, lado: Vector3) -> Vector3: return al + lado * 14.0 + Vector3.UP * 15.0
func _foco() -> Vector3:
	if n.chefe == null: return _al
	var x: Dictionary = n.chefe; var y: float = ALTO[x.tipo]; if x.tipo == "teiu": return (x.pts[5] as Vector3).lerp(x.pts[0], 0.4) + Vector3.UP * y
	if x.tipo == "lacraia": return (x.pts[8] as Vector3).lerp(x.pts[0], 0.6) + Vector3.UP * y
	return x.pos + Vector3.UP * (y if x.tipo != "urutau" or x.acao in ["olha", "grita", "atordoado", "pousa"] else 0.0)
func _camera(_a: float, dt: float) -> void:
	if _i < 0: super(_a, dt); return
	var p := heroi.global_position; var o: Vector3; var al: Vector3; var campo := 50.0; var k := 2.5
	if n.chefe != null and CHEFE.has(_nome):
		var q := _foco(); if n.chefe.acao in ["some", "sob"] or _nome == "breu_cai" and n.chefe.k < 0.8: q = p + (q - p) * Vector3(1, 0, 1) + Vector3.UP * 3.0
		var s := q - p; s.y = 0.0; var l := s.length(); if l < 4.0: s = _al - _o; s = s.cross(Vector3.UP) * -_lado; s.y = 0.0
		var lado := s.normalized().cross(Vector3.UP) * -_lado; if _cortou: var ant := (_o - _al) * Vector3(1, 0, 1); lado = ant.normalized() # a câmera não troca de lado no meio
		var dist := maxf((q - p).length() * 0.72, float(TAM[n.chefe.tipo]) * 0.95) + 7.0; al = p.lerp(q, 0.56); o = al + lado * dist + Vector3.UP * dist * (0.24 if n is Fase else 0.38); k = 3.2
		if n.chefe.tipo == "lacraia": # bicho comprido e rasteiro: mais do alto, sem correr atrás dele
			var m := n.chao(Mapa.FLORES[_flor], 2.0) if _nome == "lacraia_enrola" else _centro().lerp(Vector3(p.x, _centro().y, p.z), 0.45); al = m + Vector3.UP * 1.5; o = m + lado * (11.5 if _nome != "lacraia_enrola" else 19.0) + Vector3.UP * (13.0 if _nome != "lacraia_enrola" else 14.0); k = 1.6
		if _nome == "lacraia_bola": al = p.lerp(q, 0.4); o = al + lado * 25.0 + Vector3.UP * 12.0; k = 3.0; campo = 58.0
		if _nome == "lacraia_gosma": o = m_longe(al, lado); k = 1.6
		if n.chefe.tipo == "urutau": # parada e perto, na frente do cogumelo grande
			if _cortou and _nome != "urutau_persegue": lado = _ld
			_ld = lado; campo = 64.0; al = Vector3(p.x, 0, p.z).lerp(Vector3(_centro().x, 0, _centro().z), 0.55) + Vector3.UP * (_alt0 + 7.5); o = al + lado.rotated(Vector3.UP, -0.18 * _lado) * 22.0; k = 2.0
		if n.chefe.tipo == "louva": o = al + lado * dist * 0.72 + Vector3.UP * dist * 0.62
		if _nome == "breu_devora" and n.chefe.acao == "devora": # ele vai até a lanterna: de lado, os dois no quadro
			var bd: Vector3 = n.chefe.dir; al = (n.chefe.pos as Vector3) + bd * 6.0 + Vector3.UP * 7.5; o = al + bd.cross(Vector3.UP) * 27.0 + Vector3.UP * 4.0; k = 60.0
		if _nome == "teiu_cauda": var so: Array = n.chefe.solta; var fim: Vector3 = so[3] if so.size() > 3 else n.chefe.pts[12]; al = (n.chefe.pts[6] as Vector3).lerp(fim, 0.55); o = al + lado * 23.0 + Vector3.UP * 10.0
		if _nome == "rei_investida": var rd := (q - p).normalized(); al = p.lerp(q, 0.5); o = p - rd * 5.0 + lado * 3.6 + Vector3.UP * 1.8; k = 5.0; campo = 58.0
		if _nome == "aranha_fios" and _fez.has("age"): var tras := Vector3(q.x - p.x, 0, q.z - p.z); tras = tras.normalized() if tras.length() > 4.0 else lado; o = q + tras * 8.0 + Vector3.UP * 1.5; al = q.lerp(p, 0.5) # de trás do besouro, olhando para o teto
		if _nome == "aranha_fio" and _fez.has("age"): al = p + Vector3.UP * 4.0; o = p + lado * 19.0 + Vector3.UP * 7.0 # ela está no teto: a câmera espera embaixo, onde ela cai
		if _nome == "louva_some" and _cortou and _fez.has("age"): o = _o; al = p.lerp(q, 0.4)
		if _nome == "urutau_persegue": al = p.lerp(q, 0.4); o = p + Vector3(10, 6, 24)
	else:
		var d := _rumo.cross(Vector3.UP) * _lado; var perto: bool = _nome in ["clarao", "apagada", "muralha_rancor", "pisco_clarao", "pisco_levanta", "gaviao"] or _nome.begins_with("abalo") or _nome.begins_with("trovao") or _nome == "enxame_colmeia"
		if _nome.begins_with("farol"): o = p - _rumo * 5.5 + d * 2.6 + Vector3.UP * 1.9; al = p + _rumo * 12.0
		elif _nome == "raio_prisma": o = p - _rumo * 6.5 + d * 1.5 + Vector3.UP * 5.0; al = p + _rumo * 9.0
		elif _nome in ["apagada", "pisco_levanta"]: o = p - _rumo * 3.6 + d * 3.4 + Vector3.UP * 1.7; al = p + _rumo * 0.8
		elif _nome == "rasante": o = p - _rumo * 3.6 + d * 4.6 + Vector3.UP * 1.3; al = p + _rumo * 2.5; k = 9.0
		elif perto: var z := 1.3 if _nome.begins_with("trovao") else 1.0; o = p + (d * 5.2 - _rumo * 7.0 + Vector3.UP * 3.6) * z; al = p
		elif _nome in SOLTOS and not n.bichos.is_empty(): # inimigo: de lado, os dois no quadro
			var b: Vector3 = _casa.values()[0]; b = b.lerp(n.bichos[0].pos, 0.25); var l := clampf(b.distance_to(p), 5.0, 14.0); al = p.lerp(b, 0.5); o = al + d * (l * 0.72 + 1.6) + Vector3.UP * (0.8 + l * 0.14); k = 2.0
		else: o = p - _rumo * 4.0 + d * 3.8 + Vector3.UP * 1.9; al = p + _rumo * 6.5
		if _nome == "gaviao": o = p + Vector3(14, 13, 15)
	var w := 1.0 if not _cortou else 1.0 - exp(-dt * k); o.y = maxf(o.y, Mapa.altura(o.x, o.z) + 1.2); _o = _o.lerp(o, w); _al = _al.lerp(al, w); _cortou = true; if _luz != null: _luz.look_at_from_position(_o + Vector3.UP * 12.0, _al)
	cam.corta_cinema(Mapa.colide(_o, 0.8)[0], _al, campo)

func _guia_luz(dt: float) -> void: # a luz da guia só entra na tomada dela
	if _i < 0: super(dt); return
	_guia.mostrar(_nome == "guia" and _tg > _pre + 0.4 and _tg < _pre + 3.2, heroi.global_position, heroi.global_position + _rumo * 30.0, cam.global_transform, dt)
