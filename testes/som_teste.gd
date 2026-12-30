extends Node3D
## Banca de prova do som (roda sem tela): simula exploração, 20 s de combate, a chegada do Urutau e a flor, e grava o que sai de cada barramento.
## godot --headless --path . res://testes/som_teste.tscn -- <pasta de saida> [terra]
## Com terra (brejo, campo, gruta, copa, cerne), simula nela: chegada, voo, combate com os bichos de lá, o chefe e a flor. Sem pasta: "- brejo".
## "-- so" pula a simulação e só confere arquivos, temas, terras e efeitos (uns 90 s). Termina em "RESULTADO: OK".
const BICHOS := {"brejo": ["libelula", "libelula", "barata", "barata"], "campo": ["abelha", "abelha", "abelha", "gafanhoto"], "gruta": ["aranhinha", "aranhinha", "aleluia", "aleluia"], "copa": ["aleluia", "libelula", "abelha", "abelha"], "cerne": ["aranhinha", "libelula", "barata", "aleluia"]}
const GOLPES := {"brejo": ["sapo_coaxa", "sapo_lingua", "sapo_salto", "respingo", "sapo_cospe", "sapo_mergulha", "bolhas"], "campo": ["teiu_bote", "teiu_rabada", "teiu_irrompe", "teiu_sopro", "cauda_solta"],
	"gruta": ["aranha_bote", "aranha_teia", "aranha_fio", "aranha_ovos", "aranha_danca", "vidro_racha", "teia_gruda"], "copa": ["mariposa_po", "mariposa_olhos", "raio_avisa", "raio_cai", "mariposa_rasante", "gaviao_grita", "mariposa_canto"], "cerne": ["breu_surge", "breu_garra", "breu_ferrao", "breu_crava", "breu_solta", "breu_brilha", "breu_risada"]}
const LACO := {"brejo": "fatuo", "campo": "teiu_corre", "gruta": "aranha_passos", "copa": "mariposa_bebe", "cerne": "breu_passos"}
const FLOR := {"brejo": "ninfeia_acende", "campo": "girassol_acende", "gruta": "cristal_acende", "copa": "flor_da_lua_acende", "cerne": "lanterna_colonia"}
## os nomes que a regra emite: se um sair da tabela, o teste acusa
const EXIGIDOS := "louva_espinho lacraia_bola gosma_estoura urutau_puxa urutau_guincho tonto sapo_jato teiu_ventania breu_carrega breu_laser especial_raio especial_trovao trovao especial_abalo especial_abre especial_enxame especial_vaga especial_sol_fim especial_pronto especial_falta especial_aprende libelula_prepara libelula_ataca barata_jato gafanhoto_pula abelha_prepara aranhinha_pula aleluia_nuvem morte_libelula morte_barata morte_gafanhoto morte_abelha morte_aranhinha morte_aleluia respingo respingo_leve bolhas sapo_coaxa sapo_lingua sapo_salto sapo_cospe sapo_mergulha sapo_enche sapo_mira papo_estoura teiu_corre teiu_bote teiu_rabada teiu_cava teiu_irrompe teiu_sopro teiu_sol teiu_brasa cauda_solta aranha_passos aranha_bote aranha_teia aranha_fio aranha_ovos aranha_danca aranha_mira aranha_espia vidro_racha vagalumes_livres teia_rompe teia_rasga teia_gruda mariposa_asas mariposa_bebe mariposa_po mariposa_olhos mariposa_canto mariposa_rasante mariposa_engasga raio_avisa raio_cai trovao_longe gaviao_grita gaviao_mergulha sombra_passa espreita_passou pousa polen corrente_comeca corrente_completa corrente_perdida fatuo casulo_abre estrela_cai estrela_some lume_nasce lume_da_terra cristal_acende ninfeia_acende girassol_acende flor_da_lua_acende flor_mae_abre escudo_quebra escudo_volta companheira_tiro terra_nova breu_surge breu_passos breu_garra breu_ferrao breu_crava breu_solta breu_varre breu_corre breu_cospe breu_apaga breu_some breu_cai breu_devora breu_ferido breu_brilha breu_refaz breu_morre breu_risada pisco_voz pisco_susto pisco_triste pisco_da_luz pisco_tiro pisco_clarao muda_racha muda_estoura muda_pronta ambar ambar_gasta ambar_falta breu_come breu_onda breu_pousa ambar_1 ambar_4 pisco_voz_1 pisco_voz_4 filhote_3 lanterna_colonia_2 chifre_carrega chifre_solta raio_luz espinhos explosao_luz floresce estatua_acende filhote gaiola_racha gaiola_quebra lanterna_colonia"
## as músicas de cena: nome e quanto duram, em segundos
const CENAS := {"queda": 60.0, "resgate": 41.0, "escolha": 24.0, "sacrificio": 52.5, "epilogo": 88.0}
var terra := ""
var t := 0.0; var bichos: Array = []; var gr := {}; var pasta := ""; var feito := {}; var tiro := 0.0; var marca: Array = []; var cam := Camera3D.new(); var acabou := false; var maxv := 0; var rel := AudioEffectCapture.new()
func uma(n: String, quando: float) -> bool:
	if t < quando or feito.has(n): return false
	feito[n] = true; marca.append([snappedf(t, 0.01), n]); return true
func _ready() -> void:
	var a := OS.get_cmdline_user_args(); pasta = a[0] if a.size() > 0 else ""; terra = a[1] if a.size() > 1 else ""  # sem pasta: não grava, só exercita
	var so := pasta == "so"; if so or pasta == "-": pasta = ""
	add_child(cam); cam.make_current(); seed(5)
	for i in 8: bichos.append({"id": i, "tipo": ["mutuca", "mutuca", "mutuca", "mutuca", "vespa", "vespa", "bombardeiro", "bruxa"][i], "pos": Vector3.ZERO, "vel": Vector3.ZERO, "acao": "voa", "k": 0.0, "escala": 1.0, "elite": i == 5})
	if terra != "": for i in 8: bichos[i].tipo = BICHOS[terra][i % 4]
	var solto := pasta == "solto"  # "-- solto": sem limite de quadros, para provar que o som se cala e nada quebra
	if solto: pasta = ""
	Engine.max_fps = 0 if solto else 60  # sem limite, o Godot sem tela roda milhares de quadros por segundo e tropeça na própria thread de áudio
	if pasta != "":
		AudioServer.add_bus_effect(0, rel)
		for n: String in ["Master", "Musica", "Efeitos", "Ambiente", "Canto"]: var r := AudioEffectRecord.new(); AudioServer.add_bus_effect(AudioServer.get_bus_index(n), r); gr[n] = r
		for n: String in gr: gr[n].set_recording_active(true)
	if terra != "": Som.terra(terra); Som.musica("chegada")
	else: Som.musica("voo")
	if so: cam.position = Vector3(0, 20, 0); Som.ouvinte(cam.global_transform); _fim()
func _process(dt: float) -> void:
	if acabou: return
	if gr.is_empty(): t += dt
	else: t = float(rel.get_pushed_frames() + rel.get_discarded_frames()) / AudioServer.get_mix_rate()  # o relógio é o do áudio, para as marcas baterem com a gravação
	if terra != "": _numa_terra(dt); return
	var luta := t > 8.0 and t < 28.0; var caca := t > 28.0 and t < 48.0
	var vel := Vector3(0, 2.0 * sin(t), -(14.0 + 26.0 * smoothstep(3.0, 6.0, t) * (1.0 if t < 8.0 else 0.25))); var h := {"pos": cam.position, "vel": vel, "veloz": clampf(vel.length() / 45.0, 0, 1), "rasante": 1.0 if t > 4.5 and t < 7.0 else 0.0, "aceso": not (caca and t > 32.0), "vida": 0.8, "investida": 0.0, "morto": 0.0}
	cam.position += Vector3(0, 0, -vel.length() * dt); Som.ouvinte(cam.global_transform); Som.estado(h, smoothstep(28.5, 31.0, t) * 0.8 if caca else 0.0, dt)
	if uma("progresso", 0.0): Som.progresso(0.4)
	if uma("combate", 8.0): Som.musica("combate"); Som.tocar("onda_comeca")
	if luta:
		Som.intensidade((t - 8.0) / 14.0)
		for i in bichos.size(): var b: Dictionary = bichos[i]; var p := cam.position + Vector3(sin(t * (0.9 + i * 0.13) + i) * (6 + i * 2.4), sin(t * 1.7 + i) * 3.0, -8.0 + cos(t * (0.7 + i * 0.1) + i * 2) * 14.0); b.vel = (p - b.pos) / maxf(dt, 0.001); b.pos = p; b.acao = "prepara" if i == 4 and fmod(t, 4.0) < 0.6 else "voa"
		Som.enxame(bichos); tiro -= dt
		if fmod(t, 5.0) < 3.6 and tiro <= 0.0: tiro = 0.12; Som.tocar("tiro", cam.position + Vector3(0, 0, -5)); if randf() < 0.45: Som.tocar("impacto" if randf() < 0.6 else "impacto_casca", bichos[randi() % 8].pos)
		for k in 6: if uma("m%d" % k, 10.0 + k * 2.7): Som.tocar(["morte_mutuca", "morte_vespa", "morte_mutuca", "morte_bombardeiro", "morte_bruxa", "morte_mutuca"][k], bichos[k].pos); for q in 5: Som.tocar("recolhe")
		for k in 4: if uma("v%d" % k, 11.0 + k * 4.0): Som.tocar("vespa_prepara", bichos[4].pos)
		if uma("investida", 13.2): Som.tocar("investida", cam.position)
		if uma("dano", 15.0): Som.tocar("dano")
		if uma("brasa", 17.0): Som.tocar("brasa_explode", bichos[6].pos)
		if uma("nova", 23.0): Som.tocar("nova")
	if uma("espreita", 28.0): Som.musica("espreita"); Som.tocar("urutau_canto", cam.position + Vector3(60, 30, -90))
	if uma("canto_perto", 40.0): Som.tocar("urutau_canto_perto", cam.position + Vector3(-20, 18, -30))
	if uma("flor", 51.0): Som.musica("voo"); Som.tocar("flor_acende", cam.position + Vector3(0, 0, -12))
	var n := 0
	for v: Dictionary in Som._vz: if v.p.playing: n += 1
	maxv = maxi(maxv, n)
	if t > 60.0: _fim()
## 0 a 24 s chegada (o voo entra sozinho perto dos 23), 24 a 36 voo e rasante, 36 a 50 combate, 50 a 66 chefe, 66 a 76 flor
func _numa_terra(dt: float) -> void:
	var ras := t > 31.0 and t < 35.0; var vel := Vector3(0, 2.0 * sin(t), -(42.0 if ras else 16.0)); cam.position += Vector3(0, 0, -vel.length() * dt)
	Som.ouvinte(cam.global_transform); Som.estado({"pos": cam.position, "vel": vel, "veloz": clampf(vel.length() / 45.0, 0, 1), "rasante": 1.0 if ras else 0.0, "aceso": true, "vida": 0.8, "investida": 0.0, "morto": 0.0}, 0.0, dt); Som.progresso(clampf(t / 40.0, 0.0, 0.7))
	if uma("terra_nova", 0.3): Som.tocar("terra_nova")
	for k in 7: if uma("polen%d" % k, 28.0 + k * 0.28): Som.tocar("polen", Vector3.INF, 0.0, pow(2.0, [0, 2, 4, 7, 9, 12, 14][k] / 12.0))
	if uma("corrente", 30.0): Som.tocar("corrente_completa")
	if uma("combate", 36.0): Som.musica("combate"); Som.tocar("onda_comeca")
	if t > 36.0 and t < 50.0:
		Som.intensidade((t - 36.0) / 10.0); tiro -= dt
		for i in bichos.size(): var b: Dictionary = bichos[i]; var p := cam.position + Vector3(sin(t * (0.9 + i * 0.13) + i) * (6 + i * 2.4), sin(t * 1.7 + i) * 3.0, -8.0 + cos(t * (0.7 + i * 0.1) + i * 2) * 14.0); b.vel = (p - b.pos) / maxf(dt, 0.001); b.pos = p
		Som.enxame(bichos)
		if tiro <= 0.0: tiro = 0.12; Som.tocar("tiro", cam.position + Vector3(0, 0, -5)); if randf() < 0.45: Som.tocar("impacto", bichos[randi() % 8].pos)
		for k in 6: if uma("m%d" % k, 38.0 + k * 1.9): Som.tocar("morte_" + String(bichos[k].tipo), bichos[k].pos)
	if uma("chefe", 50.0): Som.musica("chefe")
	if t > 58.0 and t < 66.0 and terra == "cerne": Som.ultima()
	if t > 50.0 and t < 66.0:
		Som.intensidade((t - 50.0) / 12.0); var G: Array = GOLPES[terra]; Som.tocar(LACO[terra], cam.position + Vector3(8, -4, -22))
		for k in 7: if uma("g%d" % k, 51.0 + k * 2.1): Som.tocar(G[k % G.size()], cam.position + Vector3(6, 0, -24))
	if uma("flor", 67.0): Som.musica("voo"); Som.intensidade(0.0); Som.tocar(FLOR[terra], cam.position + Vector3(0, 0, -12))
	if t > 77.0: _fim()
func _tocando() -> Array:
	var r: Array = []
	for q: String in Som._mus: if Som._mus[q].p.playing: r.append(q)
	return r
## As músicas de cena: entram pelo nome, sozinhas, com a duração certa; só a escolha dá voltas; momento() anda.
func _confere_cenas(falta: Array) -> void:
	for m: String in CENAS:
		Som.musica(m); await get_tree().create_timer(2.3).timeout; var toca := _tocando(); var q: Dictionary = Som._mus.get(m, {})
		if toca != [m]: falta.append([m, "tocando", toca]); continue
		if absf(float(q.dur) - float(CENAS[m])) > 0.05: falta.append([m, "duração", q.dur])
		if (q.s.get_sync_stream(0) as AudioStreamOggVorbis).loop != (m == "escolha"): falta.append([m, "laço"])
		if Som.momento() < 1.5 or Som.momento() > 4.0: falta.append([m, "momento", Som.momento()])
		print("cena ", m, ": ", snappedf(float(q.dur), 0.01), " s, momento ", snappedf(Som.momento(), 0.01))
## As três camadas do Breu: a última só entra quando pedida, puxa a fúria junto, some com a música, e não existe nos outros chefes.
func _confere_ultima(falta: Array) -> void:
	Som.musica("voo"); Som.terra("cerne"); Som.intensidade(0.0); Som.musica("chefe"); await get_tree().create_timer(1.5).timeout
	var c: Array = Som._mus.chefe_cerne.cam
	if c.size() != 3 or float(c[1]) > 0.01 or float(c[2]) > 0.01: falta.append(["ultima", "camadas no começo", c.duplicate()])
	Som.intensidade(0.5); await get_tree().create_timer(1.5).timeout; print("camadas do Breu: fase 2 ", c)
	if float(c[1]) < 0.98 or float(c[2]) > 0.01: falta.append(["ultima", "fase 2", c.duplicate()])
	Som.intensidade(1.0); await get_tree().create_timer(1.5).timeout; print("camadas do Breu: fase 3 ", c)
	if float(c[1]) < 0.98 or float(c[2]) < 0.98: falta.append(["ultima", "fase 3", c.duplicate()])
	Som.intensidade(0.0); await get_tree().create_timer(3.0).timeout; Som.ultima(); await get_tree().create_timer(1.5).timeout; print("camadas do Breu com ultima(): ", c)
	if float(c[1]) < 0.98 or float(c[2]) < 0.98: falta.append(["ultima", "não entrou", c.duplicate()])
	Som.musica("voo"); if Som._ultima != 0.0: falta.append("ultima não se apagou")
	Som.terra("copa"); Som.musica("chefe"); Som.ultima(); await get_tree().create_timer(1.5).timeout
	if Som._mus.chefe_copa.cam.size() != 2 or float(Som._mus.chefe_copa.cam[1]) > 0.01: falta.append(["ultima", "mexeu na copa", Som._mus.chefe_copa.cam])
	Som.musica(""); Som.terra("mata")
## Nomes que tocam em ordem: o âmbar sobe quatro degraus e recomeça depois de uma pausa; cada lanterna traz o seu pedaço.
func _confere_ordem(falta: Array) -> void:
	for n: String in Som.ORDEM: for k in int(Som.ORDEM[n]): if not Som.E.has("%s_%d" % [n, k + 1]): falta.append("ordem sem arquivo: %s_%d" % [n, k + 1])
	await get_tree().create_timer(1.8).timeout; var deu: Array = []
	for k in 6: Som.tocar("ambar"); deu.append(mini(Som._n_ambar, 3) + 1); await get_tree().create_timer(0.1).timeout
	if deu != [1, 2, 3, 4, 4, 4]: falta.append(["âmbar fora de ordem", deu])
	await get_tree().create_timer(1.8).timeout; Som.tocar("ambar"); if Som._n_ambar != 0: falta.append("âmbar não recomeçou")
	Som.terra("cerne")
	for k in 3: Som.tocar("lanterna_colonia"); if Som._flores != k + 1 or not Som._ultimo.has("lanterna_colonia_%d" % (k + 1)): falta.append(["lanterna", k, Som._flores])
	Som.terra("mata"); print("âmbar: ", deu)
	# do jeito que o jogo chama: variante pelo número, passo a cada quadro, o anel na segunda chamada, a pancada depois da descida
	Som.tocar("pisco_voz_3"); if not Som._ultimo.has("pisco_voz"): falta.append("pisco_voz_3 não tocou")
	Som.tocar("breu_passos"); var antes: float = Som._ultimo.breu_passos; Som._t += 0.1; Som.tocar("breu_passos"); if Som._ultimo.breu_passos != antes: falta.append("passos sem pausa")
	Som._ultimo.erase("breu_onda"); Som._ultimo.erase("breu_pousa"); Som._t += 5.0; Som.tocar("breu_apaga"); Som._t += 1.62; Som.tocar("breu_apaga"); Som.tocar("breu_cai"); Som._t += 1.3; Som.tocar("golpe_chao")
	if not Som._ultimo.has("breu_onda") or not Som._ultimo.has("breu_pousa"): falta.append("anel ou pancada não tocou")
## Cada terra: os temas certos, o ambiente certo, e a chegada que passa a bola para o voo.
func _confere_terras(falta: Array) -> void:
	for tr: String in ["brejo", "campo", "gruta", "copa", "cerne", "mata"]:
		Som.musica("voo"); Som.terra(tr); var suf := "" if tr == "mata" else "_" + tr
		for m: String in ["combate", "chefe", "voo", "chegada"]:
			Som.musica(m); await get_tree().create_timer(2.3).timeout; var quer := [m + suf]; var tem := _tocando()
			if tem != quer: falta.append([tr, m, tem])
			for q: String in tem: for i in Som._mus[q].s.stream_count: if Som._mus[q].s.get_sync_stream(i) == null: falta.append([tr, m, "camada", i])
		if tr != "mata":
			Som._mus["chegada" + suf].p.seek(float(Som._mus["chegada" + suf].dur) - 2.4); await get_tree().create_timer(4.2).timeout
			if _tocando() != ["calma" + suf]: falta.append([tr, "chegada não passou para o ambiente calmo", _tocando()])
			for k in 40: Som.ouvinte(cam.global_transform); Som.estado({"vel": Vector3.ZERO}, 0.0, 0.016); Som.progresso(0.6); Som._t_ponto = 0.0; await get_tree().process_frame
			for q: Array in Som.PONTOS[tr]: if not Som.E.has(q[0]): falta.append(q[0])
		var amb: Array = []
		for n: String in Som._amb: if Som._amb[n].p.playing: amb.append(n)
		for n: String in Som.AMBIENTE[tr]: if not n in amb: falta.append([tr, "sem ambiente", n])
		for n: String in amb: if n.count("_") > 1 and not Som.AMBIENTE[tr].has(n): falta.append([tr, "ambiente que sobrou", n])
		print("terra ", tr, ": ", _tocando(), " ambiente: ", amb)
	Som.terra("lugar_que_nao_existe")
	if Som._terra != "mata": falta.append("terra desconhecida mudou a terra")
func _fim() -> void:
	acabou = true
	for n: String in gr: gr[n].set_recording_active(false); gr[n].get_recording().save_to_wav(pasta.path_join(n + ".wav"))
	print("MARCAS ", JSON.stringify(marca)); print("VOZES ", maxv)
	if terra != "": print("RESULTADO: OK"); get_tree().quit(); return
	Som.terra("mata")
	var falta: Array = []  # todo nome da tabela tem de existir, em 2D e em 3D; todo tema abre e fecha
	for n: String in EXIGIDOS.split(" "): if not Som.E.has(n) and not Som.L.has(n) and not Som.ORDEM.has(n) and not (Som.E.has(n.left(n.rfind("_"))) and n.right(1).to_int() in range(1, int(Som.E[n.left(n.rfind("_"))][5]) + 1)): falta.append("fora da tabela: " + n)
	for n: String in Som.E:
		for k in int(Som.E[n][5]): if Som._carrega(n if int(Som.E[n][5]) == 1 else "%s_%d" % [n, k + 1]) == null: falta.append(n)
		Som.tocar(n); Som.tocar(n, cam.position + Vector3(3, 0, -9), -3.0, 1.1); await get_tree().process_frame
	for n: String in Som.L: for q in 12: Som.tocar(n, cam.position + Vector3(q * 0.2, 0, -6)); await get_tree().process_frame
	for m: String in ["titulo", "espreita", "chefe", "combate", "voo", "amanhecer", "fim", "final", ""]:
		Som.musica(m); await get_tree().create_timer(2.3).timeout; var toca := _tocando()
		print("tema '", m, "' tocando: ", toca)
		if m != "" and toca != [m]: falta.append(m)
	await _confere_terras(falta); await _confere_cenas(falta); await _confere_ultima(falta); await _confere_ordem(falta)
	Som.musica(""); Som.tocar("nome_que_nao_existe"); Som.volumes(); print("RESULTADO: ", "OK" if falta.is_empty() else "FALHOU"); print("FALTA ", falta, " LACOS VIVOS ", Som._lacos.size(), " CPU som ", snappedf(Performance.get_monitor(Performance.AUDIO_OUTPUT_LATENCY), 0.001)); get_tree().quit()
