class_name Noite
extends RefCounted
## A regra inteira do jogo, sem nada de tela: voo, combate, ondas, espreita do Urutau, chefes e final. 60 passos por segundo.
## Tela, robô de teste e modo sem fim usam esta classe. Eventos do passo em `ev`: [nome, posição, direção, valor].
const DT := 1.0 / 60.0
enum Etapa { VOO, ONDAS, CHEFE, MELHORIA, FINAL, FUGA, AMANHECE, MORTO, LUME, VENCIDA, ESCOLHA, ULTIMA, REI }
const TIPOS := {"mutuca": {"vida": 14.0, "raio": 0.45, "vel": 15.0, "dano": 9.0, "gotas": 1}, "vespa": {"vida": 38.0, "raio": 0.8, "vel": 13.0, "dano": 18.0, "gotas": 2}, "bombardeiro": {"vida": 70.0, "raio": 1.2, "vel": 7.0, "dano": 12.0, "gotas": 4}, "bruxa": {"vida": 48.0, "raio": 1.1, "vel": 10.0, "dano": 0.0, "gotas": 4},
	"libelula": {"vida": 44.0, "raio": 1.1, "vel": 19.0, "dano": 17.0, "gotas": 3}, "barata": {"vida": 95.0, "raio": 1.5, "vel": 9.0, "dano": 14.0, "gotas": 4}, "gafanhoto": {"vida": 62.0, "raio": 1.3, "vel": 10.0, "dano": 19.0, "gotas": 3}, "abelha": {"vida": 26.0, "raio": 0.7, "vel": 14.0, "dano": 12.0, "gotas": 2}, "aranhinha": {"vida": 40.0, "raio": 0.9, "vel": 9.0, "dano": 15.0, "gotas": 2}, "aleluia": {"vida": 6.0, "raio": 0.4, "vel": 16.0, "dano": 6.0, "gotas": 1}}
const IDEAL := {"mutuca": 7.0, "vespa": 15.0, "bombardeiro": 18.0, "bruxa": 9.5, "libelula": 20.0, "abelha": 9.0}; const PREPARA := {"mutuca": 0.42, "vespa": 0.85, "bombardeiro": 0.95, "libelula": 0.62, "abelha": 0.55}; const ATACA := {"mutuca": 0.55, "vespa": 0.62, "bombardeiro": 0.5, "libelula": 0.75, "abelha": 0.5}; const BOTE := {"mutuca": 25.0, "vespa": 47.0, "libelula": 54.0, "abelha": 30.0}; const NA_FLOR := {"mutuca": 0.55, "vespa": 0.25, "bombardeiro": 0.7, "bruxa": 0.0, "libelula": 0.2, "barata": 0.5, "gafanhoto": 0.35, "abelha": 0.4, "aranhinha": 0.35, "aleluia": 0.5}
var dados: Dictionary; var h := {}; var bichos: Array[Dictionary] = []; var tiros: Array[Dictionary] = []; var gotas: Array[Dictionary] = []; var chefe: Variant = null; var ev: Array = []; var etapa := Etapa.VOO; var etapa_morte := Etapa.VOO; var nf := 5; var acesas: Array[bool] = []; var abert: Array[float] = []; var melh := {}
var sementes: Array = []; var pegas := 0; var _guarda := {}; var robo := {}; var flor := -1; var flor_vida := 100.0; var quedas := 0; var na_fuga := false; var onda := 0; var espera := 0.0; var inter := 0.0; var opcoes: Array = []; var tempo := 0.0; var mortes := 0; var derrotados := 0; var seq := 0; var seq_t := 0.0; var melhor_seq := 0; var dific := 1; var sem_fim := false; var demo := false; var onda_max := 0
var ameaca := 0.0; var exposto := 0.0; var escondido := false; var u := {}; var u_espera := 20.0; var sol := 0.0; var _id := 0; var _volta := Vector3.ZERO; var _rg := RandomNumberGenerator.new(); var _ap := 0.0; var _pend: Array = []; var preciso := 3; var apagada: Array[bool] = []
## evolução: âmbar no bolso, níveis comprados por ramo, quantas vezes ele já trocou de casca (0 a 5) e as gotas de âmbar espalhadas pela terra
var ambar := 0; var arv := {"chifre": 0, "casca": 0, "asas": 0, "lanterna": 0}; var mudas := 0; var pepitas: Array = []; var cortes: Array[Dictionary] = []; var _espeta := false; var _depois := Etapa.VOO; var _aviso_chefe := 0.0
## estilo de luta (um por vez, aberto no segundo nível do ramo; no quarto ele fica completo), lentidão do Vendaval e a ordem em que os chefes aparecem na jornada
var estilo := ""; var freio := 0.0; var _meio := false
## os golpes especiais, um por ramo: a regra deles está em Especial
var gp := Especial.new()
const ESTILOS := {"chifre": "ariete", "casca": "muralha", "asas": "vendaval", "lanterna": "farol"}
const ORDEM: Array[String] = ["louva", "lacraia", "urutau", "sapo", "teiu", "aranha", "mariposa", "breu"]
func _init(d: Dictionary, dificuldade := 1, semente := 0) -> void:
	dados = d; dific = dificuldade; nf = Mapa.FLORES.size(); acesas.resize(nf); abert.resize(nf); apagada.resize(nf)
	if semente: _rg.seed = semente
	else: _rg.randomize()
	for p: Vector3 in Mapa.sementes(): sementes.append({"pos": p, "tem": true})
	for p: Vector3 in Mapa.pepitas(): pepitas.append({"pos": p, "tem": true})
	h = {"pos": chao(Mapa.INICIO, 3.0), "vel": Vector3.ZERO, "mira": Vector3(0, 0, -1), "vida": 100.0, "vida_max": 100.0, "lume": 70.0, "lume_max": 100.0, "aceso": true, "brilho": 1.0, "inv": 0.0, "inv_dir": Vector3.FORWARD, "inv_cd": 0.0, "nova": 0.0, "nova_cd": 0.0, "tiro_cd": 0.0, "atirando": false, "rasante": 0.0, "imune": 0.0, "morto": 0.0, "livre": 9.0, "lento": 0.0, "tranco": Vector3.ZERO, "t": 0.0, "carga": 0.0, "forte": false, "rajada": 0, "inv_cd_max": 0.85, "pisco_ok": true, "eco_t": 0.0, "cego": 0.0, "calmo": 9.0, "muda": 0.0, "queima": 0.0, "deitado": 0.0, "esq": 0.0, "esq_cd": 0.0, "foco": 0.0, "embalo": 0, "embalo_t": 0.0, "garra": 0.0, "tonto": 0.0, "prensa": 0.0}; _volta = h.pos
static func chao(p: Vector2, alt := 0.0) -> Vector3: return Vector3(p.x, Mapa.altura(p.x, p.y) + alt, p.y)
func tem(m: String) -> int: return int(melh.get(m, 0))
func ramo(r: String) -> int: return int(arv[r])
func pisco_aqui() -> bool: return mudas >= 4
func custo_nova() -> float: return 38.0 - 8.0 * tem("nova") - (6.0 if ramo("lanterna") >= 4 else 0.0)
## vida e lume máximos vêm sempre daqui: cartas, âmbar e troca de casca somados
func _recalcula() -> void: h.vida_max = 100.0 + 30.0 * tem("carapaca") + [0.0, 25.0, 25.0, 60.0, 60.0][ramo("casca")] + (40.0 if mudas >= 5 else 0.0) + (50.0 if estilo == "muralha" else -20.0 if estilo == "vendaval" else -15.0 if estilo == "farol" else 0.0); h.vida = minf(h.vida, h.vida_max); h.lume_max = 100.0 + 30.0 * tem("lanterna") + (30.0 if ramo("lanterna") >= 1 else 0.0) + (30.0 if mudas >= 5 else 0.0)
## os estilos: um de cada vez, e trocar não custa nada
func mestre(e: String) -> bool: return estilo == e and ramo(ESTILOS.find_key(e)) >= 4
func escolhe_estilo(r: String) -> bool:
	if ramo(r) < 2: return false
	var v: float = h.vida / h.vida_max; estilo = "" if estilo == ESTILOS[r] else ESTILOS[r]; h.embalo = 0; h.garra = 0.0; freio = 0.0; _recalcula(); h.vida = v * h.vida_max; return true
## a árvore abre aos poucos: cada terra libera até certo nível, e um golpe especial a mais. Os bichos de cada terra têm VEIO de âmbar ao todo, e cada flor acesa solta mais um pedaço: ficar caçando no mesmo lugar não rende, avançar rende
const TETO_RAMO := [1, 2, 3, 3, 4, 4]; const VEIO := 360
var tirado := 0 # quanto os bichos desta terra já soltaram
func veio() -> int: return maxi(0, floori(VEIO * (n_acesas() + 1.0) / (nf + 1.0)) - tirado)
func teto_ramo() -> int: return TETO_RAMO[clampi(mudas, 0, 5)]
func travado(r: String) -> bool: return ramo(r) >= teto_ramo() and custo(r) >= 0
## em que terra (0 a 5) o próximo nível deste ramo abre
func abre_em(r: String) -> int:
	for m in 6: if TETO_RAMO[m] > ramo(r): return m
	return 5
## só se gasta âmbar no santuário, e com calma: sem bicho por perto e sem ninguém procurando. Na noite sem fim não há viagem, então vale em qualquer lugar
func perto_santuario() -> bool: return (h.pos as Vector3).distance_to(Mapa.santuario() + Vector3.UP * 3.0) < 8.5
func no_santuario() -> bool: return sem_fim or perto_santuario() and etapa in [Etapa.VOO, Etapa.LUME, Etapa.FINAL] and chefe == null and u.is_empty() and bichos.is_empty()
func custo(r: String) -> int: var l: Array = dados.evolucao[r].niveis; return int(l[ramo(r)].custo) if ramo(r) < l.size() else -1
func pode_comprar() -> bool: return arv.keys().any(func(r: String) -> bool: return custo(r) >= 0 and custo(r) <= ambar and not travado(r))
func compra(r: String) -> bool:
	var c := custo(r); if c < 0 or c > ambar or travado(r): return false
	var v: float = h.vida_max; ambar -= c; arv[r] = ramo(r) + 1; _recalcula(); h.vida = minf(h.vida_max, h.vida + h.vida_max - v); h.lume = h.lume_max; return true
## o robô gasta sozinho no que estiver mais barato
func compra_auto() -> void:
	_golpe_auto(false); _compra_tudo(); _golpe_auto(true); var q := String(robo.get("estilo", "")); var m := ""
	for r: String in arv: if ramo(r) >= 2 and (ESTILOS[r] == q or q == "" and (m == "" or ramo(r) > ramo(m))): m = r
	if m != "" and estilo != ESTILOS[m] and (estilo == "" or q != ""): escolhe_estilo(m)
func _golpe_auto(vias: bool) -> void: # o golpe vem do ramo pedido (--golpe=trovao, --via=tempestade) ou do primeiro que der
	if robo.get("golpe", "") == "nenhum": return
	var g := String(robo.get("golpe", gp.ativo if gp.ativo != "" else {"ariete": "raio", "muralha": "abalo", "vendaval": "trovao", "farol": "enxame"}.get(String(robo.get("estilo", "")), "raio")))
	if not g in gp.tem: gp.pega(self, g)
	elif gp.ativo != g: gp.pega(self, g)
	if vias and g in gp.tem and gp.via_ativa() == "": gp.pega(self, String(robo.get("via", Especial.VIAS[g][mudas % 2])))
func _compra_tudo() -> void:
	while pode_comprar():
		var m := ""; for r: String in arv: if custo(r) >= 0 and not travado(r) and (m == "" or custo(r) < custo(m)): m = r
		if m == "" or not compra(m): return
## a aparência que a evolução dá ao besouro, para o modelo
func forma() -> Dictionary: var m := mudas / 5.0; return {"chifre": minf(1.0, m * 0.6 + ramo("chifre") * 0.12), "casca": minf(1.0, m * 0.6 + ramo("casca") * 0.12), "asa": minf(1.0, m * 0.6 + ramo("asas") * 0.12), "lanterna": minf(1.0, m * 0.6 + ramo("lanterna") * 0.12), "rei": 1.0 if etapa == Etapa.REI else 0.0, "golpe": gp.ativo, "via": gp.via_ativa(), "estilo": estilo, "mestre": 1.0 if estilo != "" and mestre(estilo) else 0.0}
func n_acesas() -> int: return acesas.count(true)
func progresso() -> float:
	var s := 0.0; for a in abert: s += a
	return s / nf
func _e(nome: String, pos: Vector3, dir := Vector3.UP, valor := 1.0) -> void: ev.append([nome, pos, dir, valor])
func guardar() -> Dictionary: return {"fase": Mapa.mundo, "acesas": acesas.duplicate(), "melh": melh.duplicate(), "tempo": tempo, "mortes": mortes, "derrotados": derrotados, "melhor": melhor_seq, "dific": dific, "pegas": pegas, "ambar": ambar, "tirado": tirado, "arv": arv.duplicate(), "mudas": mudas, "estilo": estilo, "corpos": corpos.map(_corpo_guarda), "gp": gp.guarda(), "pep": pepitas.map(func(p: Dictionary) -> bool: return p.tem), "sem": sementes.map(func(s: Dictionary) -> bool: return s.tem), "x": _volta.x, "y": _volta.y, "z": _volta.z}
func evolui_de(s: Dictionary) -> void:
	ambar = int(s.get("ambar", 0)); tirado = int(s.get("tirado", 0)); mudas = int(s.get("mudas", 0)); var a: Dictionary = s.get("arv", {}); for r: String in arv: arv[r] = int(a.get(r, 0))
	estilo = String(s.get("estilo", "")); gp.volta(s.get("gp", {}))
	_recalcula()
func retomar(s: Dictionary) -> void:
	evolui_de(s); for i in mini(pepitas.size(), s.get("pep", []).size()): pepitas[i].tem = bool(s.pep[i])
	for i in nf: acesas[i] = bool(s.acesas[i]); abert[i] = float(acesas[i])
	for k: String in s.melh: for i in int(s.melh[k]): _aplica(k)
	pegas = int(s.get("pegas", 0)); for i in mini(sementes.size(), s.get("sem", []).size()): sementes[i].tem = bool(s.sem[i]); _guarda[i] = not sementes[i].tem
	corpos.clear(); for x: Dictionary in s.get("corpos", []): corpos.append(_corpo_volta(x))
	tempo = s.tempo; mortes = int(s.mortes); derrotados = int(s.derrotados); melhor_seq = int(s.melhor); dific = int(s.dific); _volta = Vector3(s.x, s.y, s.z); h.pos = _volta; h.vida = h.vida_max
	if n_acesas() == nf: _comeca_final()

# ---------------------------------------------------------------- passo
## i: mover (Vector3 no mundo, até 1), mira (Vector3), investir/nova/apagar (aperto), atirar/interagir (segurando)
func passo(i: Dictionary) -> void:
	ev.clear(); tempo += DT if etapa != Etapa.AMANHECE else 0.0; h.t += DT; h.calmo += DT
	if etapa == Etapa.MELHORIA: h.vel *= 0.94; h.pos += h.vel * DT; _colide_heroi(); return
	if etapa == Etapa.MORTO:
		h.morto = minf(1, h.morto + DT / 1.6); h.vel = h.vel * 0.97 + Vector3.DOWN * 12 * DT; h.pos += h.vel * DT; h.pos = Mapa.colide(h.pos, 0.4)[0]; h.brilho = maxf(0, h.brilho - DT); return
	freio = maxf(0.0, freio - DT); _meio = freio > 0.0 and int(h.t * 60.0) % 2 == 0 # na lentidão, bichos, tiros e chefe andam passo sim, passo não
	if h.tonto > 0.0: i = Ataques.entrada_tonta(self, i)
	_heroi(i); _nos_corpos(); Ataques.gosmas(self); gp.passo(self, i); _tiros(); _gotas(); _pepitas(); _cortes()
	if not _meio: _bichos()
	_espreita(); seq_t -= DT
	if seq_t <= 0: seq = 0
	for k in nf: abert[k] = move_toward(abert[k], float(acesas[k] and not apagada[k]), DT / 7.0)
	match etapa:
		Etapa.VOO: _voo(i)
		Etapa.ONDAS: _ondas()
		Etapa.CHEFE: if not _meio: _chefe()
		Etapa.FINAL: _urutau_final()
		Etapa.FUGA: _fuga()
		Etapa.AMANHECE: sol = minf(1, sol + DT / 14.0); _cai_urutau()
	ameaca = move_toward(ameaca, _ameaca_alvo(), DT * 0.55)

## apagar a luz tem fôlego: dura ESCURO segundos, e depois precisa descansar. Quanto mais tempo no escuro, maior o descanso
const ESCURO := 6.0; const DESCANSO := [3.0, 8.0]
var _ap_cd := 0.0; var _ap_cd_max := 8.0
func escuro() -> float: return ESCURO + (4.0 if tem("sombra") > 0 else 0.0)
func pode_apagar() -> bool: return h.aceso and _ap_cd <= 0.0
func apagar_pronta() -> float: return 1.0 - _ap_cd / _ap_cd_max if h.aceso else clampf(1.0 - _ap / escuro(), 0.0, 0.998)
func _reacende() -> void: h.aceso = true; _ap_cd_max = lerpf(DESCANSO[0], DESCANSO[1], clampf(_ap / escuro(), 0.0, 1.0)); _ap_cd = _ap_cd_max; _ap = 0; _e("acende", h.pos)
func _heroi(i: Dictionary) -> void:
	_dons(i); h.mira = (i.mira as Vector3).normalized(); h.inv_cd = maxf(0, h.inv_cd - DT); h.nova_cd = maxf(0, h.nova_cd - DT); h.tiro_cd = maxf(0, h.tiro_cd - DT); h.imune = maxf(0, h.imune - DT); h.lento = maxf(0, h.lento - DT); h.nova = maxf(0, h.nova - DT / 0.9)
	h.esq = maxf(0, h.esq - DT); h.esq_cd = maxf(0, h.esq_cd - DT); h.foco = maxf(0, h.foco - DT); h.embalo_t = maxf(0, h.embalo_t - DT); if h.embalo_t <= 0.0: h.embalo = 0
	if _espeta: _espinhos()
	if h.cego > 0.0:
		h.cego -= DT; h.aceso = false; if h.cego <= 0.0: h.aceso = true; _ap = 0; _e("acende", h.pos)
	elif i.get("apagar", false):
		if not h.aceso: _reacende()
		elif pode_apagar(): h.aceso = false; _ap = 0; _e("apaga", h.pos)
		else: _e("apaga_falta", h.pos)
	_ap_cd = maxf(0.0, _ap_cd - DT * (1.5 if tem("sombra") > 0 else 1.0))
	if ramo("casca") >= 4 and h.calmo > 4.0: h.vida = minf(h.vida_max, h.vida + 2.4 * DT)
	h.brilho = move_toward(h.brilho, clampf(0.35 + 0.65 * h.lume / h.lume_max, 0, 1) if h.aceso else 0.0, DT * 2.6)
	if not h.aceso:
		_ap += DT; if _ap >= escuro() and h.cego <= 0.0: _reacende() # o fôlego do escuro acabou: a luz volta sozinha
	if i.get("investir", false) and h.inv_cd <= 0:
		h.inv = 1.0; h.inv_dir = (i.mover as Vector3).normalized() if (i.mover as Vector3).length() > 0.3 and (i.mover as Vector3).normalized().dot(h.mira) < 0.35 else h.mira; h.inv_cd_max = 0.85 * (0.7 if ramo("chifre") >= 3 else 1.0); h.inv_cd = h.inv_cd_max; h.imune = maxf(h.imune, 0.34); h.esq = 0.34; h.forte = false; _e("investida", h.pos, h.inv_dir)
	if mudas >= 1: _carrega(i)
	var mv: Vector3 = i.mover; var vmax: float = 15.5 * (1.0 + 0.12 * tem("asa") + [0.0, 0.08, 0.08, 0.18, 0.18][ramo("asas")]) * (0.92 if estilo == "muralha" else 1.06 if estilo == "vendaval" else 1.0) * (1.0 + h.rasante * (1.25 if ramo("asas") < 2 else 1.45)) * (1.0 - 0.3 * h.carga) * (0.5 if h.lento > 0 else 1.0) * (0.26 if h.get("enrolado", 0.0) > 0.0 else 1.0) * (1.0 + minf(0.2, seq * 0.015))
	if etapa == Etapa.FUGA: vmax *= 0.62 + 0.10 * h.rasante  # subir solto é lento; colado na casca é que se foge
	if h.inv > 0:
		h.inv = maxf(0, h.inv - DT / (0.45 if h.forte else (0.27 if ramo("chifre") < 2 else 0.32))); h.vel = h.inv_dir * (72.0 if h.forte else 58.0) * (0.55 + 0.45 * h.inv); if ramo("asas") >= 4 and int(h.t * 60.0) % 3 == 0: cortes.append({"pos": h.pos, "t": 0.9}); _e("corte", h.pos, h.inv_dir)
		if h.inv <= 0: h.vel = h.inv_dir * vmax
		_chifrada()
	else: h.vel = (h.vel as Vector3).lerp(mv.limit_length(1.0) * vmax, 1.0 - exp(-DT * (4.6 if mv.length() > 0.1 else 3.0)))
	if h.prensa > 0.0: Ataques.prensa(h)
	h.vel += h.tranco; h.tranco = Vector3.ZERO; h.pos += h.vel * DT; _colide_heroi()
	if h.forte and h.inv <= 0.0: _fim_forte()
	Besouro.passo(self)
	var ras := clampf(1.0 - h.livre / 3.0, 0, 1) * smoothstep(9.0, 15.0, (h.vel as Vector3).length()) if h.inv <= 0 else 0.0; h.rasante = move_toward(h.rasante, ras, DT * (2.2 if ras > h.rasante else 0.9))
	if h.aceso: h.lume = minf(h.lume_max, h.lume + DT * (h.rasante * 13.0 * (1.0 + 0.5 * tem("vento") + (0.3 if ramo("asas") >= 2 else 0.0)) + (4.0 if h.lume < 45 else 0.0) + (4.0 if mudas >= 5 else 0.0)))
	h.atirando = bool(i.get("atirar", false)) and h.aceso and h.carga < 0.3
	if not h.atirando and h.tiro_cd <= 0.0: h.rajada = 0
	if h.atirando and h.tiro_cd <= 0 and h.lume >= 1.0:
		var cad: float = Besouro.TIRO[estilo].cad; h.tiro_cd = 0.135 * cad * (0.82 if ramo("lanterna") >= 3 else 1.0); h.lume = maxf(0.0, h.lume - cad); h.rajada += 1; var al := _alvo_mira(); var o: Vector3 = h.pos + h.mira * 0.8 + Vector3.UP * 0.1; var d: Vector3 = ((al[1] as Vector3) - o).normalized() if al[0] else h.mira
		Besouro.atira(self, o, d, al[0])
		if tem("leque") > 0:
			h["leque"] = int(h.get("leque", 0)) + 1
			if h.leque % (4 - tem("leque")) == 0: for lado: float in [-0.13, 0.13]: tiros.append({"id": _novo(), "tipo": "fagulha", "pos": o, "vel": d.rotated(Vector3.UP, lado) * 82.0 + h.vel * 0.35, "t": 0.8, "alvo": null, "forca": 0.7 * cad})
	if i.get("nova", false) and h.nova_cd <= 0 and h.aceso:
		var custo_ := custo_nova()
		if h.lume >= custo_:
			h.lume -= custo_; var rev: float = Besouro.clarao(self); h.nova = 1.0; h.nova_cd = 2.6; var r := 15.0 * (1.0 + 0.25 * tem("nova") + (0.25 if ramo("lanterna") >= 4 else 0.0)); if pisco_aqui(): h.eco_t = 0.65
			_e("nova", h.pos, Vector3.UP, r); h.vida = minf(h.vida_max, h.vida + 11.0 * tem("eco"))
			for b in bichos: var dist: float = b.pos.distance_to(h.pos); if dist < r and b.acao != "morre": b.vel = (b.pos - h.pos).normalized() * 18.0; b.acao = "atordoado"; b.k = 0; b.dur = 1.1; _fere(b, 46.0 * rev, (b.pos - h.pos).normalized())
			for t in tiros: if t.tipo != "fagulha" and t.pos.distance_to(h.pos) < r: t.t = 0
			Ataques.varre_gosmas(self, h.pos, r)
			if chefe != null and _dist_chefe(h.pos) < r: _fere_chefe(60.0 * rev, h.pos); if mestre("farol"): _brecha(1.5)
## investida carregada (primeira troca de casca): continue segurando depois do bote e solte
func _carrega(i: Dictionary) -> void:
	if i.get("segura", false) and h.inv <= 0.0:
		var antes: float = h.carga; h.carga = minf(1.0, h.carga + DT / (0.45 if estilo == "ariete" else 0.75)); if antes < 0.12 and h.carga >= 0.12: _e("carrega", h.pos)
		if antes < 1.0 and h.carga >= 1.0: _e("carga_cheia", h.pos)
	elif not i.get("segura", false):
		if h.carga >= 1.0: h.inv = 1.0; h.forte = true; h.inv_dir = h.mira; h.inv_cd = h.inv_cd_max; h.imune = maxf(h.imune, 0.62); _e("investida_forte", h.pos, h.inv_dir)
		h.carga = 0.0
func _fim_forte() -> void:
	h.forte = false; _e("forte_fim", h.pos, h.inv_dir, 8.0)
	for b in bichos: if b.acao != "morre" and b.pos.distance_to(h.pos) < 8.0: _fere(b, 58.0, (b.pos - h.pos).normalized())
	if chefe != null and _dist_chefe(h.pos) < 6.0: _fere_chefe(55.0, h.pos)
## couraça de espinho (segunda troca): quem acerta de perto leva
func _espinhos() -> void:
	_espeta = false; _e("espinhos", h.pos, Vector3.UP, 7.0)
	for b in bichos: if b.acao != "morre" and b.pos.distance_to(h.pos) < 7.0: _fere(b, 34.0, (b.pos - h.pos).normalized())
	if chefe != null and _dist_chefe(h.pos) < 5.0: _fere_chefe(34.0, h.pos)
## rastro cortante da investida
func _cortes() -> void:
	if cortes.is_empty(): return
	for q in cortes:
		q.t -= DT; for b in bichos: if b.acao != "morre" and h.t > float(b.get("corte", -1.0)) and (b.pos as Vector3).distance_squared_to(q.pos) < 6.5: b["corte"] = h.t + 0.22; _fere(b, 13.0, Vector3.UP)
	cortes = cortes.filter(func(q: Dictionary) -> bool: return q.t > 0.0)
func _pepitas() -> void:
	for p in pepitas: if p.tem and (p.pos as Vector3).distance_squared_to(h.pos) < 6.2: p.tem = false; ambar += 10; h.lume = minf(h.lume_max, h.lume + 8.0); _e("pepita", p.pos, Vector3.UP, 10)
## melhorias das terras novas: segundo fôlego, escudo e o Pisco, que voa junto depois da gruta
func _dons(i: Dictionary) -> void:
	if tem("folego") > 0 or estilo == "vendaval":
		h["folego"] = minf(1.0, float(h.get("folego", 1.0)) + DT / (3.4 - 0.9 * tem("folego"))); if i.get("investir", false) and h.inv_cd > 0 and h.inv <= 0 and h.folego >= 1.0: h.folego = 0.0; h.inv_cd = 0.0
	if tem("escudo") > 0:
		var antes: float = h.get("escudo", 1.0); h["escudo"] = minf(1.0, antes + DT / (18.0 - 5.0 * tem("escudo"))); if antes < 1.0 and h.escudo >= 1.0: _e("escudo_volta", h.pos)
	if pisco_aqui():
		var B := Basis.looking_at(Vector3(h.mira.x, 0, h.mira.z).normalized() if Vector2(h.mira.x, h.mira.z).length() > 0.05 else Vector3.FORWARD, Vector3.UP); var quer: Vector3 = (h.pos as Vector3) + B * Vector3(1.9 + sin(h.t * 0.7) * 0.4, 1.0 + sin(h.t * 2.3) * 0.35, 0.5 + cos(h.t * 0.9) * 0.5)
		var pc: Vector3 = h.get("comp", quer); if pc.distance_to(quer) > 14.0: pc = quer
		var nv := (quer - pc) * 7.0 + (h.vel as Vector3) * 0.55; h["comp_v"] = (h.get("comp_v", Vector3.ZERO) as Vector3).lerp(nv, 0.16); h["comp"] = pc + (h.comp_v as Vector3) * DT; h["comp_cd"] = float(h.get("comp_cd", 0.5)) - DT
		if h.eco_t > 0.0: # ele repete o clarão do herói, um pouco menor
			h.eco_t -= DT; if h.eco_t <= 0.0:
				_e("pisco_clarao", h.comp, Vector3.UP, 11.0); for b in bichos: if b.acao != "morre" and b.pos.distance_to(h.comp) < 11.0: b.acao = "atordoado"; b.k = 0; b.dur = 0.9; _fere(b, 28.0, (b.pos - h.comp).normalized())
				if chefe != null and _dist_chefe(h.comp) < 11.0: _fere_chefe(34.0, h.comp)
		if h.comp_cd <= 0:
			var melhor: Variant = null; var md := 36.0; var mp := Vector3.ZERO
			for b in bichos: if b.acao != "morre" and b.pos.distance_to(h.pos) < md: md = b.pos.distance_to(h.pos); melhor = b; mp = b.pos
			if melhor == null and chefe != null and _dist_chefe(h.pos) < 40.0: melhor = chefe; mp = _perto_chefe(h.pos)
			h.comp_cd = 0.25 if melhor == null else 0.8 / (1.0 + 0.45 * tem("companheira"))
			if melhor != null: tiros.append({"id": _novo(), "tipo": "fagulha", "pos": h.comp, "vel": (mp - (h.comp as Vector3)).normalized() * 70.0, "t": 1.0, "alvo": melhor, "forca": 0.9, "pisco": true}); _e("companheira_tiro", h.comp)
func _colide_heroi() -> void:
	var c := Mapa.colide(h.pos, 0.55); h.livre = c[2]; var n: Vector3 = c[1]; h.pos = c[0]
	if n.length() > 0.01: n = n.normalized(); var vn: float = (h.vel as Vector3).dot(n); if vn < 0: h.vel -= n * vn; if h.inv > 0 and vn < -30: h.inv = 0; _e("poeira", h.pos, n)
	var l := Vector2(h.pos.x, h.pos.z).length(); if l > Mapa.RAIO: var d := Vector3(h.pos.x, 0, h.pos.z).normalized(); h.pos -= d * (l - Mapa.RAIO)
	var teto := Mapa.altura(h.pos.x, h.pos.z) + Mapa.TETO; if etapa != Etapa.FUGA and etapa != Etapa.AMANHECE and h.pos.y > teto: h.pos.y = lerpf(h.pos.y, teto, 0.2); h.vel.y = minf(h.vel.y, 0)
## [alvo ou null, ponto previsto]: ajuda de mira num cone estreito
func _alvo_mira() -> Array:
	var melhor: Variant = null; var mp := Vector3.ZERO; var nota := 0.0
	for b in bichos:
		if b.acao == "morre": continue
		var d: Vector3 = b.pos - h.pos; var l := d.length(); if l > 75: continue
		var c := (d / l).dot(h.mira); var lim := cos(deg_to_rad(7.0) + atan(float(TIPOS[b.tipo].raio) * 1.4 / l)); if c > lim and c - l * 0.0004 > nota: nota = c - l * 0.0004; melhor = b; mp = b.pos + b.vel * (l / 88.0)
	for g in gosmas:
		if g.acao == "morre" or g.r < 1.2: continue
		var alto: Vector3 = (g.pos as Vector3) + Vector3.UP * float(g.r) * 0.45; var d: Vector3 = alto - h.pos; var l := d.length(); if l > 45.0 or l < 0.1: continue
		var c := (d / l).dot(h.mira); if c > cos(deg_to_rad(2.5) + atan(float(g.r) * 0.8 / l)) and c - 0.002 > nota: nota = c - 0.002; melhor = g; mp = alto # o meio da bolha: na base, o tiro morre no chão
	if chefe != null and _mira_chefe():
		for p: Vector3 in alvos_chefe(): var d: Vector3 = p - h.pos; var l := d.length(); var c := (d / l).dot(h.mira); if l < 90 and c > cos(deg_to_rad(8.0)) and c > nota: nota = c; melhor = chefe; mp = p
	return [melhor, mp]
func _mira_chefe() -> bool: return true
func quente() -> bool: return _alvo_mira()[0] != null
func _mult() -> float: return 1.0 + minf(0.4, seq * 0.02)
func _chifrada() -> void:
	for b in bichos:
		if b.acao == "morre" or b.get("inv_id", -1) == int(h.t * 2.0): continue
		if b.pos.distance_to(h.pos) < float(TIPOS[b.tipo].raio) * b.escala + 1.5:
			b["inv_id"] = int(h.t * 2.0); if b.tipo == "bombardeiro": b.acao = "atordoado"; b.k = 0; b.dur = 1.6
			_fere(b, 44.0 * _chifre(), h.inv_dir); if ramo("chifre") >= 4: _explode(b.pos, 4.5, 24.0)
			_e("impacto_casca", b.pos, h.inv_dir); if tem("brasa") > 0: _explode(b.pos, 5.0, 26.0 * tem("brasa"))
			_embala(); if b.vida <= 0: h.inv_cd = 0.0; h.lume = minf(h.lume_max, h.lume + 5)
	if chefe != null and not h.get("bateu", false) and _dist_chefe(h.pos) < 2.6:
		h["bateu"] = true; if mestre("ariete") and h.embalo >= 2: _brecha(0.5)
		_fere_chefe(58.0 * _chifre(), h.pos); _embala(); _e("impacto_casca", h.pos, h.inv_dir); h.inv = 0; h.vel = -h.inv_dir * 16.0
	if h.inv <= 0.02: h["bateu"] = false
## Aríete: acertar devolve a investida quase na hora e soma força, até três vezes
func _embala() -> void:
	if estilo == "ariete": h.embalo = mini(3, int(h.embalo) + 1); h.embalo_t = 2.6; h.inv_cd = minf(h.inv_cd, 0.24); Besouro.embalado(self)
func _chifre() -> float: return (1.0 + 0.25 * float(h.embalo)) * (0.7 if estilo == "farol" else 1.0) * (1.35 if h.foco > 0.0 else 1.0) * (1.0 + 0.4 * tem("chifre") + [0.0, 0.25, 0.5, 0.5, 0.8][ramo("chifre")]) * (2.2 if h.forte else 1.0)
func _fogo() -> float: return 11.5 * (1.35 if h.foco > 0.0 else 1.0) * (1.0 + 0.3 * tem("faisca") + (0.2 if ramo("lanterna") >= 2 else 0.0)) * _mult()
func _explode(p: Vector3, r: float, dano: float) -> void:
	_e("brasa_explode", p, Vector3.UP, r); Ataques.varre_gosmas(self, p, r)
	for b in bichos: if b.acao != "morre" and b.pos.distance_to(p) < r: _fere(b, dano, (b.pos - p).normalized())
func machuca(dano: float, de: Vector3, forca := 9.0) -> bool:
	if h.imune > 0 and h.esq > 0.0: _esquiva(de)
	if h.imune > 0 or etapa in [Etapa.MORTO, Etapa.AMANHECE, Etapa.MELHORIA, Etapa.ESCOLHA, Etapa.ULTIMA, Etapa.REI]: return false
	if tem("escudo") > 0 and float(h.get("escudo", 0.0)) >= 1.0: h["escudo"] = 0.0; h.imune = 0.6; _e("escudo_quebra", h.pos, (de - h.pos).normalized()); return false
	h.vida -= dano * [0.5, 1.0, 1.55][dific] * (lerpf(1.0, 1.3, _grau()) * float(MAO.get(chefe.tipo, 1.0)) if chefe != null else 1.0) * (0.85 if estilo == "muralha" else 1.0) * (0.88 if ramo("casca") >= 2 else 1.0) * (0.9 if mudas >= 2 else 1.0) * (0.3 if gp.casulo > 0.0 else 1.0); h.imune = 0.75; h.calmo = 0.0; h.carga = 0.0; h.tonto = 0.0; _espeta = mudas >= 2 or gp.casulo > 0.0; h.tranco = ((h.pos as Vector3) - de).normalized() * forca; seq = 0; Besouro.guarda(self, 0.5); _e("dano", h.pos, (de - h.pos).normalized(), dano)
	if h.vida <= 0 and pisco_aqui() and h.pisco_ok: h.pisco_ok = false; h.vida = h.vida_max * 0.45; h.imune = 2.4; h.lume = h.lume_max; _e("pisco_salva", h.pos); return true
	if h.vida <= 0: h.vida = 0; h.morto = 0; etapa_morte = etapa; etapa = Etapa.MORTO; mortes += 1; _e("morte", h.pos)
	return true
## desviar com a investida bem na hora do golpe: devolve lume, dá força por um instante e faz o chefe abrir a guarda
func _esquiva(de: Vector3) -> void:
	if h.esq_cd > 0.0 or etapa in [Etapa.MORTO, Etapa.AMANHECE, Etapa.MELHORIA, Etapa.ESCOLHA, Etapa.ULTIMA, Etapa.REI]: return
	h.esq_cd = 0.9; gp.enche(0.10); h.lume = minf(h.lume_max, h.lume + 15.0); h.foco = 2.5; _e("esquiva", h.pos, (de - h.pos).normalized()); _brecha(2.4 if estilo == "muralha" else 1.3)
	if estilo == "vendaval": freio = 2.2 if mestre("vendaval") else 1.4
	if estilo == "muralha":
		Besouro.guarda(self, 0.34); if mestre("muralha"): h.vida = minf(h.vida_max, h.vida + 14.0)
		_e("espinhos", h.pos, Vector3.UP, 7.0); for b in bichos: if b.acao != "morre" and b.pos.distance_to(h.pos) < 7.0: b.acao = "atordoado"; b.k = 0; b.dur = 1.6; _fere(b, 60.0, (b.pos - h.pos).normalized())
		if chefe != null and _dist_chefe(h.pos) < 14.0: _fere_chefe(80.0, _perto_chefe(h.pos))
## a guarda do chefe fica aberta por `s` segundos, sem parar o que ele faz
func _brecha(s: float) -> void:
	if chefe == null or chefe.acao in ["morre", "surge", "some"]: return
	if float(chefe.get("brecha", 0.0)) <= 0.0 and not chefe.abertura: _e("brecha", _perto_chefe(h.pos))
	chefe["brecha"] = maxf(float(chefe.get("brecha", 0.0)), s)
## o primeiro chefe já vem na metade do aperto (0,5); o último está em 1
func _grau() -> float: return clampf((0.5 + 0.5 * maxi(0, ORDEM.find(String(chefe.tipo))) / 7.0) * [0.55, 1.0, 1.15][dific], 0.0, 1.15) if chefe != null else 0.0
## quanto o chefe sente: cada um protege mais o corpo do que o anterior, e paga mais caro quando abre a guarda
func _guarda_aberta() -> bool: return chefe.abertura or float(chefe.get("brecha", 0.0)) > 0.0
func _sente() -> float: return lerpf(1.7, 2.1, _grau()) if _guarda_aberta() else lerpf(0.55, 0.36 if chefe.tipo == "breu" else 0.27, _grau())
## depois da tela de morte
func renascer() -> void:
	if etapa_morte == Etapa.ONDAS and not sem_fim: pegas = preciso # caiu defendendo a flor: as sementes voltam com ele
	var guarda := [acesas.duplicate(), flor]; bichos.clear(); tiros.clear(); gotas.clear(); gp.apaga(); chefe = null; u.clear(); u_espera = 26; exposto = 0; ameaca = 0; sol = 0; h.pos = _volta; h.vel = Vector3.ZERO; h.vida = h.vida_max; h.lume = maxf(h.lume_max * 0.7, h.lume); h.aceso = true; _ap = 0; _ap_cd = 0.0; h.morto = 0.0; h.imune = 2.0; h.inv = 0; h.forte = false; h.carga = 0.0; h.cego = 0.0; h.pisco_ok = true; cortes.clear(); gosmas.clear(); h.tonto = 0.0; h.prensa = 0.0; flor = -1; onda = 0; _pend.clear(); etapa = Etapa.VOO; _e("renasce", h.pos)
	if sem_fim: _comeca_sem_fim()
	elif n_acesas() == nf:
		_comeca_final(); if na_fuga: _nasce_urutau(); h.pos = chao(Vector2(0, 34), 7.0); _comeca_fuga()  # quem já feriu o Urutau recomeça da subida
	elif _aviso_chefe > 0: flor = guarda[1]; _comeca_chefe("louva" if n_acesas() == 2 else "lacraia")

# ---------------------------------------------------------------- tiros e gotas
func _novo() -> int: _id += 1; return _id
func _tiros() -> void:
	for t in tiros:
		if _meio and t.tipo != "fagulha": continue
		t.t -= DT; if t.t <= 0: continue
		if t.tipo == "fagulha":
			if t.alvo != null and (not t.alvo.has("acao") or t.alvo.acao != "morre"): var ap: Vector3 = t.alvo.pos if t.alvo.has("escala") else _perto_chefe(t.pos); t.vel = (t.vel as Vector3).lerp((ap - t.pos).normalized() * 84.0, 0.11)
			t.pos += t.vel * DT; var foi := false; var longe: float = Besouro.peso(self, t)
			for b in bichos:
				if b.acao == "morre": continue
				var r: float = float(TIPOS[b.tipo].raio) * b.escala + 0.5; if (b.pos - t.pos).length_squared() < r * r:
					var dano: float = _fogo() * longe * float(t.get("forca", 1.0)); if b.id in t.get("furou", []): continue
					if b.tipo == "bombardeiro" and b.acao != "atordoado" and (t.vel as Vector3).normalized().dot(b.dir) < -0.35: dano *= 0.3; _e("impacto_casca", t.pos, -t.vel.normalized(), 0.4)
					else: _e("impacto", t.pos, -t.vel.normalized())
					_fere(b, dano, t.vel.normalized()); if t.get("furou", []).size() < (tem("perfura") + Besouro.fura(t) if not t.get("lanca", false) else 99): t["furou"] = t.get("furou", []) + [b.id]; t.alvo = null; continue
					Besouro.bateu(self, t, dano); foi = true; break
			if not foi and not gosmas.is_empty() and Ataques.tiro_na_gosma(self, t.pos, _fogo() * longe * float(t.get("forca", 1.0))): foi = true
			if not foi and chefe != null and _dist_chefe(t.pos) < 0.6: var chega := _chega(t); _fere_chefe(_fogo() * longe * chega * float(t.get("forca", 1.0)), t.pos); _e("impacto", t.pos, -t.vel.normalized(), chega); Besouro.bateu(self, t, 0.0); foi = true
			if foi: t.t = 0; continue
		else:
			if not t.tipo in ["farpa", "ferrao", "espinho"] and not t.has("reto"): t.vel.y -= 15.0 * DT
			t.pos += t.vel * DT
			if t.pos.distance_to(h.pos) < 1.3: _estoura(t); continue
			if flor >= 0 and etapa == Etapa.ONDAS and t.pos.distance_to(centro_flor()) < 4.0: flor_vida -= 2.6 * [0.6, 1.0, 1.4][dific]; _e("flor_dano", t.pos); _estoura(t); continue
		if (_id + int(t.id)) % 2 == 0 or t.tipo != "fagulha":
			var c := Mapa.colide(t.pos, 0.12)
			if (c[1] as Vector3).length() > 0.01: # bateu no chão ou num tronco: acabou o voo dele
				t.t = 0; if t.tipo == "fagulha": _e("impacto", t.pos, (c[1] as Vector3).normalized(), 0.5)
			if t.t > 0: continue
			if t.tipo != "fagulha": _estoura(t)
	for i in range(tiros.size() - 1, -1, -1): if tiros[i].t <= 0: tiros.remove_at(i)
## a fagulha esfria no caminho: contra chefe, de 45 em diante ela perde força. O Farol queima de longe, é o jeito dele
func _chega(t: Dictionary) -> float: return 1.0 if estilo == "farol" else lerpf(1.0, 0.3, smoothstep(45.0, 64.0, (t.pos as Vector3).distance_to(h.pos)))
func _estoura(t: Dictionary) -> void:
	if t.tipo == "espinho": t.t = 0; _e("espinho_bate", t.pos, -(t.vel as Vector3).normalized()); if h.pos.distance_to(t.pos) < 1.7: machuca(t.dano, (t.pos as Vector3) - (t.vel as Vector3).normalized(), 9.0)
	if t.tipo == "espinho": return
	if t.tipo == "gosma" and chefe != null and chefe.tipo == "lacraia" and h.pos.distance_to(t.pos) > 2.4: t.t = 0; Ataques.gosma_cai(self, t.pos); return
	t.t = 0; var r := 3.4 if t.tipo == "brasa" else 2.0; _e("brasa_explode", t.pos, Vector3.UP, r)
	if h.pos.distance_to(t.pos) < r + 0.4 and machuca(t.get("dano", 12.0), t.pos): if t.tipo == "gosma": h.lento = 1.6
func _gotas() -> void:
	var al := 13.0 * (1.0 + tem("ima"))
	for g in gotas:
		g.t -= DT; var d: Vector3 = h.pos - g.pos; var l := d.length()
		if l < al and g.t < 13.4: g.vel = (g.vel as Vector3).lerp(d / l * 34.0, 0.13)
		else: g.vel = g.vel * 0.96 + Vector3.UP * sin(h.t * 2.0 + g.id) * 0.03
		g.pos += g.vel * DT; if l < 1.1 and g.has("ambar"): g.t = 0; ambar += int(g.ambar); _e("ambar", g.pos, Vector3.UP, g.ambar)
		elif l < 1.1: g.t = 0; h.lume = minf(h.lume_max, h.lume + 6.0 * (1.0 + 0.4 * tem("ima"))); h.vida = minf(h.vida_max, h.vida + 1.6); _e("recolhe", g.pos)
	for i in range(gotas.size() - 1, -1, -1): if gotas[i].t <= 0: gotas.remove_at(i)
func _solta_gotas(p: Vector3, n: int) -> void: for i in n: gotas.append({"id": _novo(), "pos": p, "vel": Vector3(_rg.randf_range(-1, 1), _rg.randf_range(0.2, 1.4), _rg.randf_range(-1, 1)) * 7.0, "t": 14.0})

func _do_veio(p: Vector3, v: int) -> void:
	if sem_fim: _solta_ambar(p, v); return
	v = mini(v, veio()); if v <= 0: return
	tirado += v; _solta_ambar(p, v); if veio() <= 0: _e("veio_seco", p)
func _solta_ambar(p: Vector3, v: int, cada := 3) -> void:
	if demo: return
	while v > 0: gotas.append({"id": _novo(), "pos": p, "vel": Vector3(_rg.randf_range(-1, 1), _rg.randf_range(0.5, 1.8), _rg.randf_range(-1, 1)) * 8.0, "t": 14.0, "ambar": mini(v, cada)}); v -= cada

# ---------------------------------------------------------------- inimigos comuns
## o que as ondas ganham em cada terra: [vida dos bichos, peso do golpe, pressa entre um ataque e outro, quantos vão na flor em vez dele]; acertado com testes/dureza_teste.gd (chefe=ondas1 a ondas5)
const APERTO := [[1.3, 1.0, 0.45, 0.6], [1.15, 0.45, 0.9, 0.7], [1.15, 2.7, 0.5, 0.12], [1.75, 2.8, 0.3, 0.28], [2.1, 3.0, 0.25, 0.25], [1.3, 2.7, 0.42, 0.12]]
func aperto(i: int) -> float: return APERTO[clampi(Mapa.mundo, 0, 5)][i]
func nasce(tipo: String, p: Vector3, elite := false) -> void:
	var v: float = TIPOS[tipo].vida * (2.4 if elite else 1.0) * [0.75, 1.0, 1.3][dific] * aperto(0); bichos.append({"id": _novo(), "tipo": tipo, "pos": p, "vel": Vector3.ZERO, "dir": Vector3.FORWARD, "vida": v, "vida_max": v, "acao": "voa", "k": 0.0, "dur": 1.0, "elite": elite, "escala": 1.35 if elite else 1.0, "alvo": Vector3.ZERO, "t": _rg.randf() * 9.0, "cd": _rg.randf_range(1.2, 3.0), "fase": _rg.randf() * TAU, "na_flor": _rg.randf() < float(NA_FLOR[tipo]) * aperto(3)})
func _fere(b: Dictionary, dano: float, dir: Vector3) -> void:
	if b.acao == "morre": return
	gp.enche(minf(dano, b.vida) / 620.0); b.vida -= dano; b.vel += dir * minf(9.0, dano * 0.25); b["dano_t"] = 0.15; _e("bicho_dano", b.pos, dir, b.id)
	if b.tipo == "bruxa" and b.vida > 0 and b.acao == "voa" and _rg.randf() < 0.4: b.vel += (dir.cross(Vector3.UP) * (1 if _rg.randf() < 0.5 else -1) + Vector3.UP * 0.4) * 22.0
	if b.vida <= 0: b.acao = "morre"; b.k = 0; b.dur = 0.45; derrotados += 1; seq += 1; seq_t = 4.5; melhor_seq = maxi(melhor_seq, seq); _e("morte_" + b.tipo, b.pos, dir, b.id); _solta_gotas(b.pos, int(TIPOS[b.tipo].gotas) * (2 if b.elite else 1)); _do_veio(b.pos, (int(TIPOS[b.tipo].gotas) + 1) * (3 if b.elite else 1))
func centro_flor() -> Vector3: return chao(Mapa.FLORES[maxi(0, flor)], 7.0)
func _bichos() -> void:
	for b in bichos:
		b.t += DT; b.cd -= DT; b["dano_t"] = maxf(0, b.get("dano_t", 0.0) - DT); var tp: Dictionary = TIPOS[b.tipo]; var na_flor: bool = b.na_flor and flor >= 0 and etapa == Etapa.ONDAS and b.pos.distance_to(h.pos) > 9.0; var alvo: Vector3 = centro_flor() if na_flor else h.pos; b.alvo = alvo; var d: Vector3 = alvo - b.pos; var l := maxf(0.01, d.length()); var quer := Vector3.ZERO; var acel := 3.2
		if not na_flor and not h.aceso and l > 12.0: d = d.rotated(Vector3.UP, sin(b.t) * 1.4); l = maxf(l, 20.0)  # no breu eles perdem o herói
		if b.acao == "morre":
			b.k += DT / b.dur; b.vel = b.vel * 0.95 + Vector3.DOWN * 14 * DT; b.pos += b.vel * DT; continue
		if _bicho_proprio(b, alvo, d, l, na_flor): continue
		if b.acao == "atordoado":
			b.k += DT / b.dur; b.vel *= 0.94; if b.k >= 1: b.acao = "voa"; b.k = 0; b.cd = 1.0
		elif b.acao == "voa":
			var tang := Vector3(-d.z, 0, d.x).normalized() * (1.0 if int(b.id) % 2 else -1.0); var ideal: float = IDEAL[b.tipo] + (3.0 if na_flor else 0.0); quer = d / l * clampf((l - ideal) * 0.5, -1, 1) + tang * 0.75 + Vector3.UP * (sin(b.t * 1.7 + b.fase) * 0.45 + clampf(alvo.y + (2.5 if b.tipo != "bombardeiro" else 4.0) - b.pos.y, -1, 1) * 0.5); quer = quer.limit_length(1.0) * tp.vel * (1.0 if l < 30 else 1.9)
			if b.tipo == "bruxa": if l < 13.0 and h.aceso and Mapa.ve(b.pos, h.pos) and h.lume > 4: h.lume -= 8.5 * DT; b.acao = "voa"; b["suga"] = 1.0
			if b.cd <= 0 and l < ideal * 1.9 + 4 and b.tipo != "bruxa" and _atacando() < 3 + dific + bichos.size() / 5 + (Mapa.mundo + 1) / 2: b.acao = "prepara"; b.k = 0; b.dur = PREPARA[b.tipo] * [1.3, 1.0, 0.85][dific] * (1.0 - 0.04 * Mapa.mundo); b["lead"] = _rg.randf_range(0.35, 1.05) * [0.55, 0.9, 1.0][dific]; _e("prepara_" + b.tipo, b.pos, d / l, b.id)
		elif b.acao == "prepara":
			b.k += DT / b.dur; quer = -d / l * 2.5; acel = 5.0; if b.k < 0.75: b["mirou"] = ((alvo + ((h.vel as Vector3) * float(b.lead) * (0.12 + l / 25.0 if b.tipo == "mutuca" else 0.2 + l / 47.0) if not na_flor else Vector3.ZERO)) - b.pos).normalized()
			if b.k >= 1:
				b.acao = "ataca"; b.k = 0; b.dur = ATACA[b.tipo]
				if b.tipo == "bombardeiro":
					for s in (3 if not b.elite else 5): var tv := clampf(l / 24.0, 0.5, 1.7); var mira: Vector3 = alvo + Vector3(_rg.randf_range(-1, 1), _rg.randf_range(-0.5, 0.5), _rg.randf_range(-1, 1)) * s * 1.4; var v: Vector3 = (mira - b.pos) / tv + Vector3.UP * 7.5 * tv; tiros.append({"id": _novo(), "tipo": "brasa", "pos": b.pos + b.mirou * 1.4, "vel": v, "t": 5.0, "dano": tp.dano}); _e("brasa", b.pos, b.mirou)
				else: b.vel = b.mirou * float(BOTE[b.tipo])
		elif b.acao == "ataca":
			b.k += DT / b.dur; acel = 0.0; quer = b.vel
			if b.tipo != "bombardeiro" and not b.get("acertou", false):
				if b.pos.distance_to(h.pos) < tp.raio * b.escala + 0.75: b["acertou"] = true; machuca(tp.dano * (1.5 if b.elite else 1.0), b.pos)
				elif na_flor and l < 3.6: b["acertou"] = true; flor_vida -= (1.1 if b.tipo == "mutuca" else 2.6) * [0.6, 1.0, 1.4][dific]; _e("flor_dano", b.pos)
			if b.k >= 1: b.acao = "voa"; b.k = 0; b["acertou"] = false; b.cd = _rg.randf_range(1.6, 3.6) * [1.4, 1.0, 0.75][dific] * aperto(2)
		if acel > 0: b.vel = (b.vel as Vector3).lerp(quer, 1.0 - exp(-DT * acel))
		if b.acao == "voa" or b.acao == "atordoado":
			for o in bichos: if o.id != b.id: var s: Vector3 = b.pos - o.pos; var q := s.length_squared(); if q < 9.0 and q > 0.001: b.vel += s / q * 0.5
		b.pos += b.vel * DT; var c := Mapa.colide(b.pos, tp.raio); b.pos = c[0]; var n: Vector3 = c[1]
		if n.length() > 0.01:
			n = n.normalized(); var vn: float = (b.vel as Vector3).dot(n)
			if b.tipo in ["vespa", "libelula"] and b.acao == "ataca" and vn < -18.0: b.acao = "atordoado"; b.k = 0; b.dur = 1.9; b.vel = n * 7.0; b["acertou"] = false; _e("impacto_casca", b.pos, n); _fere(b, 8, n)  # vespa que bate no tronco fica tonta
			elif vn < 0: b.vel -= n * vn * 1.2; b.vel += n * 2.0 + Vector3.UP * 1.2
		var fr: Vector3 = b.mirou if b.acao in ["prepara", "ataca"] and b.has("mirou") else (d / l if b.acao == "voa" else b.dir); b.dir = (b.dir as Vector3).slerp(fr, 0.16).normalized() if (b.dir as Vector3).dot(fr) > -0.98 else (b.dir as Vector3).rotated(Vector3.UP, 0.2)
	for i in range(bichos.size() - 1, -1, -1): if bichos[i].acao == "morre" and bichos[i].k >= 1: bichos.remove_at(i)
func _atacando() -> int:
	var c := 0; for b in bichos: c += int(b.acao in ["prepara", "ataca"])
	return c

# ---------------------------------------------------------------- caminho da noite
func objetivo() -> Vector3:
	if etapa == Etapa.FUGA: return Vector3(h.pos.x, 190, h.pos.z)
	if etapa == Etapa.FINAL: return chao(Vector2(0, 70), 8)
	if flor >= 0: return centro_flor()
	if pegas < preciso:
		var s := semente_perto(); if s >= 0: return sementes[s].pos
	var m := Vector3.ZERO; var d := 1e9
	for k in nf: if not acesas[k]: var p := chao(Mapa.FLORES[k], 7.0); if p.distance_to(h.pos) < d: d = p.distance_to(h.pos); m = p
	return m
func _voo(i: Dictionary) -> void:
	var perto := -1
	if pegas < preciso and n_acesas() < nf and semente_perto() < 0 and _livre_de_corrente(): _guarda.clear(); _devolve() # nunca faltam sementes para a próxima flor
	for k in nf: if not acesas[k] and chao(Mapa.FLORES[k], 7.0).distance_to(h.pos) < 11.0: perto = k
	_sementes()
	if perto >= 0 and h.aceso and u.is_empty() and pegas >= preciso:
		if i.get("interagir", false): inter = minf(1, inter + DT / 1.3)
		else: inter = maxf(0, inter - DT)
		if inter >= 1: inter = 0; pegas -= preciso; flor = perto; flor_vida = 100; onda = 0; etapa = Etapa.ONDAS; espera = 2.6; _volta = chao(Mapa.FLORES[perto] + Vector2(10, 10), 5.0); _e("flor_chama", centro_flor())
	else: inter = 0.0
func semente_perto() -> int:
	var m := -1; var d := 1e9
	for k in sementes.size(): if sementes[k].tem: var l: float = sementes[k].pos.distance_to(h.pos); if l < d: d = l; m = k
	return m
func _sementes() -> void:
	for k in sementes.size():
		var s: Dictionary = sementes[k]
		if not s.tem: continue
		var l: float = s.pos.distance_to(h.pos)
		if l < 1.9: s.tem = false; pegas += 1; h.lume = minf(h.lume_max, h.lume + 30); h.vida = minf(h.vida_max, h.vida + 12); _e("semente", s.pos, Vector3.UP, pegas)
		elif l < 34.0 and not _guarda.has(k) and u.is_empty() and bichos.size() < 3:
			_guarda[k] = true; var g: Array = [["mutuca", "mutuca", "mutuca"], ["mutuca", "vespa", "mutuca"], ["vespa", "bombardeiro", "mutuca"], ["bruxa", "vespa", "vespa"], ["bombardeiro", "bruxa", "vespa", "mutuca"]][mini(4, n_acesas())]
			for j in g.size(): var a := j * TAU / g.size() + k; nasce(g[j], Mapa.colide(s.pos + Vector3(cos(a) * 9, 4, sin(a) * 9), 1.5)[0])
func pode_acender() -> bool: return etapa == Etapa.VOO and pegas >= preciso and u.is_empty() and h.aceso and flor_perto()
func flor_perto() -> bool:
	for k in nf: if not acesas[k] and chao(Mapa.FLORES[k], 7.0).distance_to(h.pos) < 11.0: return true
	return false
func _ondas() -> void:
	if not _pend.is_empty():
		espera -= DT; if espera <= 0: espera = 0.28; var x: Array = _pend.pop_front(); nasce(x[0], x[1], x[2])
		return
	if not bichos.is_empty():
		if flor_vida <= 0 and not sem_fim: flor_vida = 100; bichos.clear(); tiros.clear(); espera = 4.0; onda = maxi(0, onda - 1); quedas += 1; _e("flor_caiu", centro_flor())
		return
	espera -= DT; if espera > 0: return
	var tab: Array = _tabela(); var tot := 999 if sem_fim else tab.size()
	if onda >= tot: _flor_vencida(); return
	if onda > 0: flor_vida = minf(100, flor_vida + 25)
	var comp: Array = tab[onda] if not sem_fim else _onda_infinita(); onda += 1; onda_max = maxi(onda_max, onda); espera = 0.5; _e("onda", centro_flor(), Vector3.UP, onda); var c := centro_flor()
	for k in range(0, comp.size(), 2):
		for j in maxi(1, roundi(float(comp[k + 1]) * (1.0 - 0.17 * mini(quedas, 3)))): var a := _rg.randf() * TAU; var p := Vector2(c.x, c.z) + Vector2.from_angle(a) * _rg.randf_range(30, 40); _pend.append([comp[k], chao(p, _rg.randf_range(6, 16)), (n_acesas() >= 2 or sem_fim) and _rg.randf() < 0.08 + 0.03 * n_acesas() + 0.03 * Mapa.mundo])
	_pend.shuffle(); espera = 0.9
## o que muda de terra para terra (ver Fase)
func _livre_de_corrente() -> bool: return true
func _devolve() -> void:
	for s: Dictionary in sementes: s.tem = true
func _tabela() -> Array: return dados.ondas[mini(4, n_acesas())]
func _bicho_proprio(_b: Dictionary, _alvo: Vector3, _d: Vector3, _l: float, _na_flor: bool) -> bool: return false
func _onda_infinita() -> Array: var n := onda + 1; return ["mutuca", 3 + n / 2 + n % 3, "vespa", n / 2, "bombardeiro", n / 4, "bruxa", n / 5]
func _flor_vencida() -> void:
	quedas = 0; acesas[flor] = true; h.pisco_ok = true; _e("flor_acende", centro_flor(), Vector3.UP, flor); h.vida = minf(h.vida_max, h.vida + h.vida_max * 0.5); h.lume = h.lume_max; var n := n_acesas()
	if n == 2 or n == 4: _comeca_chefe("louva" if n == 2 else "lacraia")
	else: _oferece()
func _oferece() -> void:
	var l: Array = dados.melhorias.duplicate(); l = l.filter(func(m: Dictionary) -> bool: return tem(m.id) < (1 if m.id == "sombra" else 2)); for i in range(l.size() - 1, 0, -1): var j := _rg.randi() % (i + 1); var x: Variant = l[i]; l[i] = l[j]; l[j] = x
	opcoes = l.slice(0, 3); etapa = Etapa.MELHORIA; _e("oferta", h.pos)
func escolhe(k: int) -> void:
	if etapa != Etapa.MELHORIA: return
	_aplica(opcoes[k].id); _e("melhoria", h.pos); flor = -1; u_espera = _rg.randf_range(14, 24); etapa = Etapa.VOO; if n_acesas() == nf: _comeca_final()
func _aplica(id: String) -> void:
	melh[id] = tem(id) + 1
	match id:
		"lanterna": _recalcula(); h.lume = h.lume_max
		"carapaca": _recalcula(); h.vida = h.vida_max
		"escudo": h["escudo"] = 1.0
func comeca_sem_fim() -> void: sem_fim = true; _comeca_sem_fim()
func _comeca_sem_fim() -> void: flor = 0; flor_vida = 100; onda = 0; etapa = Etapa.ONDAS; espera = 2.0; _volta = chao(Mapa.FLORES[0] + Vector2(10, 10), 5.0); h.pos = _volta

# ---------------------------------------------------------------- Urutau: a espreita
func _ameaca_alvo() -> float:
	if etapa == Etapa.FUGA: return 0.30
	if etapa == Etapa.FINAL and chefe != null: return 0.55 if chefe.acao in ["olha", "mergulha", "grita"] else 0.28
	if u.is_empty(): return 0.0
	return {"canto": 0.45, "tronco": 0.6, "olha": 0.75 + 0.25 * exposto, "grita": 1.0, "mergulha": 1.0, "voa": 0.35}[u.acao]
func _espreita() -> void:
	if u.is_empty():
		exposto = maxf(0, exposto - DT)
		if etapa == Etapa.VOO and n_acesas() >= 1 and n_acesas() < nf:
			u_espera -= DT; if u_espera <= 0 and bichos.is_empty() and not flor_perto(): _comeca_espreita()
		return
	u.t += DT; u.k = clampf(u.t / u.dur, 0, 1); var olho: Vector3 = u.pos + Vector3.UP * 19.0 if u.acao != "mergulha" else u.pos; var d: Vector3 = h.pos - olho; var l := d.length()
	match String(u.acao):
		"canto": if u.t > u.dur: _u_acao("tronco", 2.2)
		"tronco": if u.t > u.dur: _u_acao("olha", _rg.randf_range(7.5, 10.0)); _e("urutau_abre", olho)
		"olha":
			var busca := d / l if h.aceso or l < 16 else Vector3(sin(u.t * 0.9 + u.fase) * 1.0, -0.22, cos(u.t * 0.7 + u.fase)).normalized(); u.olhar = (u.olhar as Vector3).slerp(busca, 1.0 - exp(-DT * (1.1 if h.aceso else 0.8))).normalized() if (u.olhar as Vector3).dot(busca) > -0.97 else (u.olhar as Vector3).rotated(Vector3.UP, 0.03)
			var vendo: bool = l < 105.0 and (d / l).dot(u.olhar) > cos(deg_to_rad(23)) and (h.brilho > 0.3 or l < 13.0) and Mapa.ve(olho, h.pos); escondido = not vendo; exposto = clampf(exposto + (DT / (1.5 - 0.3 * dific) if vendo else -DT / 2.2), 0, 1)
			if exposto >= 1.0: _u_acao("grita", 0.75); _e("urutau_grito", olho)
			elif u.t > u.dur or l > 125.0: _u_acao("voa", 4.0); _e("urutau_passou", olho); h.lume = minf(h.lume_max, h.lume + 25)
		"grita": u.olhar = d / l; if u.t > u.dur: u["de"] = u.pos + Vector3.UP * 17.0; u["para"] = h.pos; _u_acao("mergulha", 1.25); _e("urutau_mergulha", olho)
		"mergulha":
			if u.k < 0.72: u.para = h.pos + (h.vel as Vector3) * 0.16
			u.pos = (u.de as Vector3).lerp(u.para, smoothstep(0.0, 1.0, pow(u.k, 1.5))) + Vector3.UP * sin(u.k * PI) * 9.0; u.dir = ((u.para as Vector3) - u.de).normalized()
			if u.k >= 1.0: if h.pos.distance_to(u.pos) < 5.5: h.imune = 0; machuca(42.0, u.pos, 30.0); h.lume *= 0.5
			if u.k >= 1.0: _e("golpe_chao", u.pos, Vector3.UP, 2.0); exposto = 0; _u_acao("voa", 4.0)
		"voa": u.pos += ((u.dir as Vector3) * 26.0 + Vector3.UP * 17.0) * DT; if u.t > u.dur: u.clear(); u_espera = _rg.randf_range(32, 50)
func _u_acao(a: String, dur: float) -> void: u.acao = a; u.t = 0.0; u.k = 0.0; u.dur = dur
func _comeca_espreita() -> void:
	var melhor := Vector3.ZERO; var nota := -1e9; var ida := (objetivo() - (h.pos as Vector3)).normalized()
	for i in 40: # um lugar aberto à frente, à vista do caminho
		var p := Vector2(h.pos.x, h.pos.z) + Vector2(ida.x, ida.z).rotated(_rg.randf_range(-1.1, 1.1)).normalized() * _rg.randf_range(42, 74); if p.length() > Mapa.RAIO - 18 or p.length() < 60: continue
		var b := chao(p, 0.0); var c := Mapa.colide(b + Vector3.UP * 9.0, 7.0); var n := -(c[1] as Vector3).length() * 30.0 + (25.0 if Mapa.ve(b + Vector3.UP * 19.0, h.pos) else 0.0) - absf(p.distance_to(Vector2(h.pos.x, h.pos.z)) - 55.0) * 0.3; if n > nota: nota = n; melhor = b
	var d: Vector3 = ((h.pos as Vector3) - melhor); d.y = 0; u = {"acao": "canto", "t": 0.0, "k": 0.0, "dur": 3.4, "pos": melhor, "dir": d.normalized(), "olhar": d.normalized().rotated(Vector3.UP, 1.2), "fase": _rg.randf() * TAU, "vida": 1.0, "tipo": "urutau", "abertura": false}; _e("urutau_canto", melhor + Vector3.UP * 20)

# ---------------------------------------------------------------- chefes
## O chefe vencido não some: fica deitado onde caiu, em `corpos` (o próprio estado dele, com o relógio parado), até a pessoa sair da terra
var corpos: Array[Dictionary] = []; var gosmas: Array[Dictionary] = []
## quem morre no ar ou na parede desce até o chão enquanto cai
func _ao_chao(c: Dictionary) -> void:
	if (c.pts as Array).is_empty(): c.pos.y = move_toward(c.pos.y, Mapa.altura(c.pos.x, c.pos.z) + (3.4 if c.tipo == "mariposa" else 0.0), DT * (5.0 + 26.0 * c.k)); return
	var alto := 1.2 if c.tipo == "lacraia" else 2.0
	for i in c.pts.size(): var q: Vector3 = c.pts[i]; q.y = move_toward(q.y, Mapa.altura(q.x, q.z) + alto, DT * (5.0 + 26.0 * c.k)); c.pts[i] = q
	c.pos = c.pts[0]
func _deita(c: Dictionary) -> void: c.k = 1.0; c.dano_t = 0.0; c.vel = Vector3.ZERO; c.abertura = false; c.erase("pp"); corpos.append(c)
static func _linha(v: Vector3) -> Array: return [v.x, v.y, v.z]
static func _ponto(l: Array) -> Vector3: return Vector3(l[0], l[1], l[2])
func _corpo_guarda(c: Dictionary) -> Dictionary: return {"tipo": c.tipo, "t": c.t, "pos": _linha(c.pos), "dir": _linha(c.dir), "pts": (c.pts as Array).map(_linha)}
func _corpo_volta(x: Dictionary) -> Dictionary: var p := _ponto(x.pos); return {"tipo": String(x.tipo), "pos": p, "dir": _ponto(x.dir), "vida": 0.0, "vida_max": 1.0, "fase": 3, "acao": "morre", "k": 1.0, "t": float(x.t), "dur": 3.2, "alvo": p + _ponto(x.dir) * 20.0, "olhar": _ponto(x.dir), "abertura": false, "pts": (x.pts as Array).map(_ponto), "vel": Vector3.ZERO, "conta": 0, "dano_t": 0.0}
## quem passa por cima escorrega pelo corpo, sem atravessar
const VOLUME := {"louva": [[Vector3(0, 1.8, 0), 3.0], [Vector3(0, 1.6, 4.0), 2.6]], "urutau": [[Vector3(0, 3.0, 0), 4.2]], "sapo": [[Vector3(0, 3.6, 0), 6.0]], "aranha": [[Vector3(0, 2.6, -1.0), 3.4], [Vector3(0, 3.6, 5.0), 4.2]], "mariposa": [[Vector3(0, 0, 0), 2.6]]}
func _nos_corpos() -> void:
	for c in corpos:
		if h.pos.distance_squared_to(c.pos) > 3600.0: continue
		if not (c.pts as Array).is_empty(): for q: Vector3 in c.pts: _escorrega(q, 2.0 if c.tipo == "lacraia" else 2.4)
		elif VOLUME.has(c.tipo): var b := Basis.looking_at(c.dir, Vector3.UP) if absf(c.dir.y) < 0.95 else Basis.IDENTITY; for v: Array in VOLUME[c.tipo]: _escorrega((c.pos as Vector3) + b * (v[0] as Vector3), v[1])
func _escorrega(o: Vector3, r: float) -> void:
	var d: Vector3 = h.pos - o; var l := d.length(); if l < r: h.pos += ((d / l if l > 0.05 else Vector3.UP) + Vector3.UP * 0.35).normalized() * (r - l) * 0.35

const VIDA := {"louva": 1900.0, "lacraia": 3300.0, "urutau": 3000.0}
## o peso da mão dos chefes da mata (o das terras está em PESO, fase.gd)
const MAO := {"louva": 0.75, "lacraia": 1.25, "urutau": 0.82}
## a mata ensina: no Vaga-lume e no Cavaleiro os três chefes dela avisam mais devagar e ficam abertos por mais tempo
const AVISO := {"louva": 1.25, "lacraia": 1.35, "urutau": 1.4}; const ABERTO := {"louva": 1.35, "lacraia": 2.2, "urutau": 1.9}
## a folga é de quem está perto, lutando: quem fica longe só atirando não ganha tempo nenhum
func _ensina() -> bool: return dific < 2 and h.pos.distance_to(chefe.pos) < Ataques.LONGE + 4.0
func _aviso(s: float) -> float: return s * float(AVISO[chefe.tipo]) if dific == 1 and (chefe.tipo == "urutau" or _ensina()) else s # ela vem de longe: o mergulho avisa sempre
func _folga(s: float) -> float: chefe["base"] = s; return s * float(ABERTO[chefe.tipo]) if _ensina() else s
## o Urutau: passou da abertura de sempre e a pessoa se afastou, ele se recompõe. A sobra é de quem veio lutar, senão circular de longe compensa
func _recompoe(c: Dictionary) -> void:
	var b: float = c.get("base", 0.0); if c.acao == "atordoado" and b > 0.0 and is_equal_approx(c.dur, b * float(ABERTO[c.tipo])) and c.t >= b and not _ensina(): c.t = c.dur; c.k = 1.0
func _comeca_chefe(tipo: String) -> void:
	corpos = corpos.filter(func(x: Dictionary) -> bool: return x.tipo != tipo); etapa = Etapa.CHEFE; _aviso_chefe = 1.0; flor = maxi(flor, 0); if not acesas[flor]: flor = acesas.rfind(true)
	var c := chao(Mapa.FLORES[flor] - Vector2(h.pos.x - Mapa.FLORES[flor].x, h.pos.z - Mapa.FLORES[flor].y).normalized() * 18.0); var v: float = VIDA[tipo] * [0.7, 1.0, 1.35][dific]
	chefe = {"tipo": tipo, "pos": c, "dir": Vector3.FORWARD, "vida": v, "vida_max": v, "fase": 1, "acao": "surge", "k": 0.0, "t": 0.0, "dur": 1.8, "alvo": h.pos, "olhar": Vector3.FORWARD, "abertura": false, "pts": [], "vel": Vector3.ZERO, "conta": 0, "dano_t": 0.0}
	if tipo == "lacraia": for i in 26: chefe.pts.append(c + Vector3.DOWN * (3.0 + i * 0.4))
	_e("chefe", c, Vector3.UP, 0 if tipo == "louva" else 1)
## avisos no chão para a tela (as terras têm a lista delas em fase.gd)
func lista_marcas() -> Array:
	if chefe == null or chefe.acao != "guincho" or chefe.k > Ataques.GUINCHO: return []
	return [{"pos": chao(Vector2(chefe.pos.x, chefe.pos.z)), "r": Ataques.RAIO_GUINCHO, "k": chefe.k / Ataques.GUINCHO, "tipo": "queda"}]
func alvos_chefe() -> Array:
	if chefe == null or chefe.acao == "morre": return []
	match String(chefe.tipo):
		"louva": return [] if chefe.acao == "some" else [chefe.pos + Vector3.UP * 4.6 + chefe.dir * 1.0, chefe.pos + Vector3.UP * 7.8 + chefe.dir * 2.0]
		"lacraia": return chefe.pts.filter(func(p: Vector3) -> bool: return p.y > Mapa.altura(p.x, p.z) - 0.5)
	return [chefe.pos + (Vector3.UP * 18.5 + chefe.dir * 5.0 if chefe.acao in ["olha", "tronco", "pousa", "atordoado", "grita"] else chefe.dir * 8.0)]
func _raio_chefe() -> float: return {"louva": 2.4, "lacraia": 1.7, "urutau": 4.5}[chefe.tipo]
func _dist_chefe(p: Vector3) -> float:
	var m := 1e9; for a: Vector3 in alvos_chefe(): m = minf(m, a.distance_to(p) - _raio_chefe())
	return m
func _perto_chefe(p: Vector3) -> Vector3:
	var m := 1e9; var r := p + Vector3.UP; for a: Vector3 in alvos_chefe(): if a.distance_to(p) < m: m = a.distance_to(p); r = a
	return r
func _fere_chefe(dano: float, onde: Vector3) -> void:
	if chefe == null or chefe.acao in ["morre", "some", "surge"]: return
	gp.enche(dano * _sente() / 1100.0); chefe.vida -= dano * _sente(); chefe.dano_t = 0.12; _e("chefe_dano", onde, Vector3.UP, 1.0 if _guarda_aberta() else 0.4); if _rg.randf() < 0.1: _solta_gotas(onde, 1)
	if chefe.tipo == "urutau" and etapa == Etapa.FINAL and chefe.vida < chefe.vida_max * 0.3: _comeca_fuga(); return
	if chefe.vida <= 0: _c_acao("morre", 3.2); chefe.abertura = false; _e("chefe_morre", chefe.pos + Vector3.UP * 4); bichos.clear(); tiros.clear(); _solta_gotas(chefe.pos + Vector3.UP * 4, 14); _solta_ambar(chefe.pos + Vector3.UP * 4, 30 + 10 * Mapa.mundo, 5)
func _c_acao(a: String, dur: float) -> void: chefe.acao = a; chefe.t = 0.0; chefe.k = 0.0; chefe.dur = dur; chefe["fez"] = false; _e("chefe_acao", chefe.pos, chefe.dir)
func _chefe() -> void:
	var c: Dictionary = chefe; c.t += DT; c.k = clampf(c.t / c.dur, 0, 1); c.dano_t = maxf(0, c.dano_t - DT); c["brecha"] = maxf(0.0, float(c.get("brecha", 0.0)) - DT); c.alvo = h.pos; c.fase = 1 if c.vida > c.vida_max * 0.6 else (2 if c.vida > c.vida_max * 0.28 else 3)
	if c.acao == "morre":
		_ao_chao(c)
		if c.k >= 1: _deita(c); chefe = null; _aviso_chefe = 0; h.vida = h.vida_max; h.lume = h.lume_max; _oferece()
		return
	Ataques.vigia(self, c)
	if c.tipo == "louva": _louva(c)
	else: _lacraia(c)
func _vira(c: Dictionary, vel: float) -> void: var d: Vector3 = h.pos - c.pos; d.y = 0; if d.length() > 0.5: d = d.normalized(); c.dir = (c.dir as Vector3).rotated(Vector3.UP, clampf((c.dir as Vector3).signed_angle_to(d, Vector3.UP), -vel * DT, vel * DT)).normalized()
func _louva(c: Dictionary) -> void:
	var d: Vector3 = h.pos - c.pos; var dh := Vector2(d.x, d.z).length(); var f: int = c.fase; var pr: float = [1.25, 1.0, 0.85][dific] * [1.0, 0.86, 0.74][f - 1] * lerpf(1.05, 0.88, _grau()) * _aviso(1.0)
	match String(c.acao):
		"surge": _vira(c, 3.0); if c.k >= 1: _c_acao("anda", 0.9)
		"anda":
			_vira(c, 2.6); if dh > 8 and Vector2(c.pos.x, c.pos.z).distance_to(Mapa.FLORES[flor]) < Ataques.cerco(c, 34.0): c.pos += c.dir * (9.0 + f * 2.0) * DT
			if c.k >= 1 or dh < 7.5 or d.length() > 22.0 and c.k > 0.5:
				var r := _rg.randf(); if c.get("ante", "") == "espinho": c["ante"] = "espinho_"
				elif c.get("ante", "") == "espinho_": c["ante"] = ""
				if d.length() > 22.0: # longe: espinhos, salto longo, espinhos
					c["alterna"] = int(c.get("alterna", 0)) + 1; if c.alterna % 2 == 1 or not Ataques.comeca_voo(self, c, pr): _c_acao("espinho", 2.3 * pr); _e("louva_ergue", c.pos + Vector3.UP * 8.0)
					return
				if (_na_arena(c.pos) - (c.pos as Vector3)).length() > 14.0 and not Ataques.cacando(c): c["de"] = c.pos; c["para"] = chao(Vector2(c.pos.x, c.pos.z) + (Mapa.FLORES[flor] - Vector2(c.pos.x, c.pos.z)).limit_length(45.0)); _c_acao("salto", 1.35 * pr); _e("louva_salto", c.pos); return # a caçada acabou: volta para perto da flor
				if f >= 2 and dh < 13.0 and d.y < 9.0 and _de_frente(c, d) < 0.1: _gira(c, pr) # as costas dele não são lugar seguro
				elif (d.y > 8.0 or dh > 19.0) and r < 0.62 and c.get("ante", "") != "espinho": c["ante"] = "espinho"; _c_acao("espinho", 2.3 * pr); _e("louva_ergue", c.pos + Vector3.UP * 8.0); return # no alto ou longe: espinhos
				elif d.y > 9.5 and dh < 24.0 and r < 0.9: c["de"] = c.pos; c["para"] = _na_arena(h.pos + h.vel * 0.45); _c_acao("salto", 1.3 * pr); _e("louva_salto", c.pos) # voar por cima dele também não é lugar seguro
				elif dh < 12.5 and d.y < 11 and r < 0.68: _c_acao("golpe", 1.25 * pr); _e("louva_golpe", c.pos)
				elif f >= 2 and r < 0.28: _c_acao("some", 1.6); _e("louva_some", c.pos + Vector3.UP * 4)
				elif f >= 2 and r > 0.82 and bichos.size() < 4: _c_acao("asas", 1.7); _e("louva_asas", c.pos + Vector3.UP * 6)
				else: c["de"] = c.pos; c["para"] = _na_arena(h.pos + h.vel * 0.5); _c_acao("salto", 1.35 * pr); _e("louva_salto", c.pos)
		"golpe":
			if c.k < 0.42: _vira(c, 3.4)
			if c.k > 0.47 and c.k < 0.62 and not c.fez: if dh < 11.5 and d.y > -2 and d.y < 10.5 and Vector2(d.x, d.z).normalized().dot(Vector2(c.dir.x, c.dir.z)) > 0.45: c.fez = true; machuca(26, c.pos + Vector3.UP * 4, 20)
			if c.k >= 1:
				c.conta += 1
				if f >= 2 and dh < 13.0 and _de_frente(c, d) < 0.1: _gira(c, pr)
				elif c.conta % (2 if f < 3 else 3) != 0 and dh < 15: _c_acao("golpe", 0.95 * pr); _e("louva_golpe", c.pos)
				else: _c_acao("atordoado", _folga(2.1)); c.abertura = true
		"espinho": Ataques.espinho(self, c)
		"gira": # abre as patas, encolhe e varre a volta inteira; escapa quem sobe ou se afasta
			if c.k > 0.42 and c.k < 0.74:
				c.dir = (c.gira0 as Vector3).rotated(Vector3.UP, TAU * smoothstep(0.42, 0.72, c.k)).normalized(); if not c.has("girou"): c["girou"] = true; _e("louva_salto", c.pos)
				if not c.fez and dh < 12.0 and d.y > -2 and d.y < 8.0 and _de_frente(c, d) > 0.5: c.fez = true; machuca(22, c.pos + Vector3.UP * 4, 26)
			if c.k >= 1: c.erase("girou"); _c_acao("atordoado", _folga(2.1)); c.abertura = true
		"salto":
			if c.get("voo", false): Ataques.voo(self, c)
			else: c.pos = (c.de as Vector3).lerp(c.para, smoothstep(0.18, 0.86, c.k)); c.pos.y = Mapa.altura(c.pos.x, c.pos.z) + sin(PI * clampf((c.k - 0.18) / 0.68, 0, 1)) * float(c.get("alto", 15.0))
			if c.k < 0.18: c["alto"] = clampf(d.y + 1.0, 12.0, 21.0)
			if c.k > 0.26 and c.k < 0.8 and not c.get("pegou", false) and ((c.pos as Vector3) + Vector3.UP * 5.0).distance_to(h.pos) < 5.2: c["pegou"] = true; machuca(20, c.pos + Vector3.UP * 4.0, 18)
			if c.k > 0.86 and not c.fez: c.fez = true; _e("golpe_chao", c.pos, Vector3.UP, 1.5); if dh < 9.5 and d.y < 6.5: machuca(23, c.pos, 22)
			if c.k >= 1: c["pegou"] = false; c.erase("voo"); c.erase("subiu"); _c_acao("atordoado", _folga(1.6)); c.abertura = true
		"asas":
			if c.k > 0.35 and not c.fez: c.fez = true; if dh < 26: h.tranco = Vector3(d.x, 3, d.z).normalized() * 30.0
				# chama o enxame
			if c.k > 0.35 and not c.has("chamou"): c["chamou"] = true; for i in 3 + f: nasce("mutuca", c.pos + Vector3(_rg.randf_range(-5, 5), 9, _rg.randf_range(-5, 5)))
			if c.k >= 1: c.erase("chamou"); _c_acao("anda", 0.8)
		"some": # vira folha e dá a volta correndo: quem olha com atenção acompanha o vulto
			if not c.fez: c.fez = true; c["de"] = c.pos; var lado := 1.0 if _rg.randf() < 0.5 else -1.0; var v0 := Vector3(-d.x, 0, -d.z).normalized() if dh > 0.5 else Vector3.RIGHT; c["para"] = _na_arena(h.pos + v0.rotated(Vector3.UP, lado * _rg.randf_range(1.6, 2.6)) * 11.0)
			var de_: Vector3 = c.de; var pa_: Vector3 = c.para; var x := smoothstep(0.12, 1.0, c.k); var fora := (de_ + pa_) * 0.5 - (h.pos as Vector3); fora.y = 0; c.pos = de_.lerp(pa_, x) + fora.normalized() * sin(x * PI) * 5.0; _vira(c, 5.0)
			if c.k >= 1: _c_acao("surge2", 0.7); c.acao = "surge"; c["bote"] = true; _e("louva_surge", c.pos)
		"atordoado": if c.k >= 1: c.abertura = false; _c_acao("anda", 0.9)
	if c.acao == "surge" and c.get("bote", false) and c.k >= 0.95: c.bote = false; _c_acao("golpe", 0.95 * pr); _e("louva_golpe", c.pos)
	if c.acao != "salto": c.pos.y = lerpf(c.pos.y, Mapa.altura(c.pos.x, c.pos.z), 0.3)
func _de_frente(c: Dictionary, d: Vector3) -> float: return Vector2(d.x, d.z).normalized().dot(Vector2(c.dir.x, c.dir.z))
func _gira(c: Dictionary, pr: float) -> void: _c_acao("gira", 1.7 * pr); c["gira0"] = c.dir; _e("louva_golpe", c.pos)
func _na_arena(p: Vector3) -> Vector3:
	var f := Mapa.FLORES[flor]; var q := Vector2(p.x, p.z) - f; q = q.limit_length(23.0); if q.length() < 6: q = q.normalized() * 6.0
	return chao(f + q)
func _lacraia(c: Dictionary) -> void:
	var cab: Vector3 = c.pts[0]; var f: int = c.fase; var vel := 17.0 + f * 2.5; var alvo: Vector3 = h.pos; var d := alvo - cab; var fl := Mapa.FLORES[flor]
	if c.acao == "bola": Ataques.bola(self, c); return
	if Ataques.conta_alto(self, c, 8.5) > [3.6, 2.6, 2.0][dific] and c.acao == "corre" and c.t > 0.8 and c.conta > int(c.get("rolou", -1)): Ataques.comeca_bola(self, c); return # ficou só voando: ela vira bola e vai buscar
	if Ataques.cacando(c) and c.acao == "corre" and c.t > 0.6 and c.respostas == 0: # fugiu para longe: uma vez ela cospe na rota, na outra a bola sai do cercado
		c.respostas = 1; c["alterna"] = int(c.get("alterna", 0)) + 1; if c.alterna % 2 == 1: _c_acao("cospe", 3.4); _e("lacraia_cospe", cab)
		else: Ataques.comeca_bola(self, c)
		return
	match String(c.acao):
		"surge": alvo = chao(fl, 5.0); if c.k >= 1: _c_acao("corre", 5.0); c["modo"] = 0
		"corre":
			c.modo = int(c.t / 2.4) % 2; if c.modo == 0: var a: float = c.t * 1.1 + c.conta; alvo = Vector3(h.pos.x, 0, h.pos.z) + Vector3(cos(a), 0, sin(a)) * 15.0; alvo.y = Mapa.altura(alvo.x, alvo.z) + 1.4
			else: vel *= 1.45; alvo = h.pos; alvo.y = minf(alvo.y, Mapa.altura(alvo.x, alvo.z) + 13.0)
			if c.k >= 1:
				c.conta += 1
				if c.conta % 5 == 3 or f >= 2 and c.conta % 5 == 0: Ataques.comeca_bola(self, c); return
				elif f >= 2 and c.conta % 3 == 2: _c_acao("bote", _aviso([2.3, 2.0, 1.75][dific])); c["de"] = cab; _e("lacraia_cospe", cab)
				elif c.conta % 2 == 1: _c_acao("cospe", 3.4); _e("lacraia_cospe", cab)
				else:
					_c_acao("enrola", 3.0)
					if bichos.size() < 5:
						for i in 1 + f: nasce("vespa" if i % 2 == 0 else "mutuca", cab + Vector3.UP * 4)
		"cospe":
			vel = 0.0 if c.k > 0.1 else vel; c.abertura = c.k > 0.12; var n := int(c.k * (4 + f * 2)); if n > int(c.get("n", 0)) and c.k > 0.2:
				for s in 3: var foge := d.length() > 28.0; var tv := clampf(d.length() / 26.0, 0.4, 1.6) + (0.3 * s if foge else 0.0); var cai := Ataques.adiante(self, c, tv if foge else tv + 0.55 * s) + Vector3(_rg.randf_range(-3, 3), 0, _rg.randf_range(-3, 3)) * s * (0.3 if foge else 1.0); tiros.append({"id": _novo(), "tipo": "gosma", "pos": cab + Vector3.UP, "vel": (cai - cab) / tv + Vector3.UP * 7.5 * tv, "t": 5.0, "dano": 13.0}) # uma no caminho, as outras mais adiante
				_e("brasa", cab, d.normalized())
			c["n"] = n; if c.k >= 1: c.abertura = false; c.n = 0; _c_acao("corre", 5.5)
		"bote": # ergue o pescoço, abre as pinças, escolhe o ponto e se atira; errou, fica com elas cravadas no chão
			vel = 0.0
			if c.k < 0.45:
				cab.y = lerpf(cab.y, Mapa.altura(cab.x, cab.z) + 7.5, 0.07); var dl := Vector3(d.x, 0, d.z); if dl.length() > 0.5: c.dir = (c.dir as Vector3).lerp(dl.normalized(), 0.08).normalized() if (c.dir as Vector3).dot(dl.normalized()) > -0.9 else dl.normalized()
				if c.k < 0.38: c["de"] = cab; var q := Vector2(h.pos.x, h.pos.z) - fl; q = q.limit_length(34.0); var pa := Vector3(fl.x + q.x, h.pos.y, fl.y + q.y); pa = cab + (pa - cab).limit_length(32.0); pa.y = maxf(pa.y, Mapa.altura(pa.x, pa.z) + 1.2); c["para"] = pa
				else: c.de = cab
			elif c.k < 0.62:
				var x := smoothstep(0.45, 0.60, c.k); cab = (c.de as Vector3).lerp(c.para, x); cab.y = maxf(cab.y, Mapa.altura(cab.x, cab.z) + 1.2); var v: Vector3 = (c.para as Vector3) - c.de; if v.length() > 0.5: c.dir = v.normalized()
				if not c.fez and cab.distance_to(h.pos) < 3.2: c.fez = true; machuca(25, cab, 24)
			else: cab.y = lerpf(cab.y, Mapa.altura(cab.x, cab.z) + 1.3, 0.12); if not c.abertura: c.abertura = true; _e("golpe_chao", cab, Vector3.UP, 1.2)
			if c.k >= 1: _c_acao("atordoado", _folga(1.7)); c.abertura = true
		"enrola": var a: float = c.t * 2.6; alvo = chao(fl + Vector2(cos(a), sin(a)) * lerpf(11.0, 6.0, c.k), 1.4); vel = 24.0; if c.k >= 1: _c_acao("atordoado", _folga(2.2)); c.abertura = true
		"atordoado": vel = 0; if c.k >= 1: c.abertura = false; _c_acao("corre", 5.0)
	if vel > 0:
		var q := Vector2(alvo.x, alvo.z) - fl; if q.length() > 34: q = q.normalized() * 34; alvo = Vector3(fl.x + q.x, alvo.y, fl.y + q.y)
		var quer := (alvo - cab).normalized(); var vd: Vector3 = c.dir; vd = vd.slerp(quer, 1.0 - exp(-DT * (3.0 if c.acao == "corre" and c.modo == 1 else 4.5))).normalized() if vd.dot(quer) > -0.97 else vd.rotated(Vector3.UP, 0.1); c.dir = vd; cab += vd * vel * DT; var ch := Mapa.altura(cab.x, cab.z); cab.y = clampf(cab.y, ch + 1.2, ch + 15.0) if c.acao != "surge" else maxf(cab.y, ch - 3 + c.k * 5)
	elif c.acao == "cospe": cab.y = lerpf(cab.y, Mapa.altura(cab.x, cab.z) + 7.5, 0.05)
	elif c.acao != "bote": cab.y = lerpf(cab.y, Mapa.altura(cab.x, cab.z) + 1.4, 0.08)
	c.pts[0] = cab
	for i in range(1, 26):
		var p: Vector3 = c.pts[i]; var a: Vector3 = c.pts[i - 1]; var v := p - a; var l := v.length(); if l > 1.55: p = a + v / l * 1.55
		var ch := Mapa.altura(p.x, p.z) + 1.3; if p.y > ch: p.y = maxf(ch, p.y - 9.0 * DT)
		if p.y < ch and c.acao != "surge": p.y = lerpf(p.y, ch, 0.15)
		c.pts[i] = p
		if c.acao not in ["atordoado", "surge"] and not (c.acao == "bote" and c.abertura) and p.distance_to(h.pos) < 2.15 and h.imune <= 0.0: machuca(13, p, 14) # encostar no corpo não conta como golpe desviado
	if cab.distance_to(h.pos) < 2.6 and c.acao == "corre": machuca(20, cab, 20)
	c.pos = cab

# ---------------------------------------------------------------- final
func _comeca_final() -> void:
	etapa = Etapa.FINAL; u.clear(); flor = -1; chefe = null; espera = 1.0; _volta = chao(Vector2(20, 118), 6.0); _e("final", chao(Vector2.ZERO, 30))
func _urutau_final() -> void:
	if chefe == null:
		var o := chao(Vector2(0, 74), 8.0); if h.pos.distance_to(o) < 34.0: _nasce_urutau()
		return
	var c: Dictionary = chefe; c.t += DT; c.k = clampf(c.t / c.dur, 0, 1); c.dano_t = maxf(0, c.dano_t - DT); c["brecha"] = maxf(0.0, float(c.get("brecha", 0.0)) - DT); c.alvo = h.pos; c.fase = 1 if c.vida > c.vida_max * 0.62 else 2; var d: Vector3 = h.pos - c.pos; Ataques.vigia(self, c); _recompoe(c)
	match String(c.acao):
		"tronco": if c.k >= 1: _c_acao("grita", 1.5); _e("urutau_grito", c.pos + Vector3.UP * 18)
		"grita": _vira(c, 2.0); if c.k >= 1: _c_acao("voa", 4.2)
		"voa":
			var a: float = c.t * 0.55 + float(c.conta) * 1.7; var alvo := Vector3(cos(a) * 58, 0, 20 + sin(a) * 58); alvo.y = Mapa.altura(alvo.x, alvo.z) + 27.0; var v: Vector3 = (alvo - c.pos).limit_length(30.0); c.vel = (c.vel as Vector3).lerp(v, 0.04); c.pos += c.vel * DT; if c.vel.length() > 1: c.dir = c.vel.normalized()
			if c.k > 0.45 and not c.fez: c.fez = true; if bichos.size() < 4: for i in 2 + c.fase + dific: nasce(["mutuca", "vespa"][i % 2], c.pos + Vector3.DOWN * 6)
			if c.k >= 1 or Ataques.cacando(c) and c.k > 0.5: # de quem fica longe ele não espera a volta inteira
				if c.conta % 3 == 1 and c.get("ante", -1) != c.conta and not Ataques.cacando(c): c["ante"] = c.conta; _c_acao("guincho", _aviso([2.5, 2.1, 1.8][dific])); _e("urutau_puxa", c.pos)
				elif c.fase == 2 and c.conta % 2 == 1: c["de"] = c.pos; c["para"] = _pouso(); _c_acao("pousa", 1.6)
				else: c["de"] = c.pos; c["para"] = h.pos; _c_acao("mergulha", _aviso([1.5, 1.12, 0.92][dific])); _e("urutau_mergulha", c.pos)
		"guincho": Ataques.guincho(self, c)
		"mergulha":
			if c.k < 0.7: c.para = Ataques.adiante(self, c, (1.0 - float(c.k)) * float(c.dur)) if Ataques.cacando(c) else h.pos + (h.vel as Vector3) * 0.2
			c.pos = (c.de as Vector3).lerp(c.para, pow(c.k, 1.8)); c.dir = ((c.para as Vector3) - c.de).normalized(); if c.k >= 1:
				_e("golpe_chao", c.pos, Vector3.UP, 2.5); if h.pos.distance_to(c.pos) < 6.5: h.imune = minf(h.imune, 0.0) if h.inv <= 0 else h.imune; machuca(34, c.pos, 28)
				c.pos = chao(Vector2(c.pos.x, c.pos.z)); c.dir.y = 0; c.dir = (c.dir as Vector3).normalized(); c.conta += 1; _c_acao("atordoado", _folga(3.6)); c.abertura = true
		"pousa": c.pos = (c.de as Vector3).lerp(c.para, smoothstep(0, 1, c.k)); c.dir = (Vector3(h.pos.x, c.pos.y, h.pos.z) - c.pos).normalized(); if c.k >= 1: c.olhar = c.dir; _c_acao("olha", 8.0); _e("urutau_abre", c.pos + Vector3.UP * 18)
		"olha": # apague-se, contorne e acerte os olhos por fora do cone
			var olho: Vector3 = c.pos + Vector3.UP * 18.5; var dd: Vector3 = h.pos - olho; var l := dd.length(); var busca := dd / l if h.aceso or l < 9 else Vector3(sin(c.t * 1.3), -0.3, cos(c.t * 1.1)).normalized(); c.olhar = (c.olhar as Vector3).slerp(busca, 1.0 - exp(-DT * 1.6)).normalized() if (c.olhar as Vector3).dot(busca) > -0.97 else (c.olhar as Vector3).rotated(Vector3.UP, 0.04); var vendo: bool = (dd / l).dot(c.olhar) > cos(deg_to_rad(24)) and (h.brilho > 0.3 or l < 9) and Mapa.ve(olho, h.pos); escondido = not vendo; exposto = clampf(exposto + (DT / 1.2 if vendo else -DT / 2.0), 0, 1); var fr: Vector3 = c.olhar; fr.y = 0; c.dir = (c.dir as Vector3).slerp(fr.normalized(), 0.02).normalized()
			if c.dano_t > 0.1 and not vendo: exposto = 0; c.conta += 1; _c_acao("atordoado", _folga(4.4)); c.abertura = true; _e("urutau_grito", olho)
			elif exposto >= 1 or c.k >= 1: exposto = 0; c.conta += 1; c["de"] = olho; c["para"] = h.pos; _c_acao("mergulha", _aviso([1.25, 1.0, 0.85][dific])); _e("urutau_mergulha", olho)
		"atordoado": if c.k >= 1: c.abertura = false; _c_acao("voa", 4.4 if c.fase == 1 else 3.4)
## amanheceu: as asas dela param no meio do ar, e ela cai lá de cima até o pé da árvore
func _cai_urutau() -> void:
	if chefe == null: return
	var c: Dictionary = chefe; var piso := Mapa.altura(c.pos.x, c.pos.z); if c.pos.y <= piso: return
	c.t += DT; c.k = minf(0.40, c.t / 1.6); c.vel = (c.vel as Vector3) * Vector3(0.985, 1, 0.985); c.vel.y = maxf(c.vel.y - 17.0 * DT, -46.0); c.pos += (c.vel as Vector3) * DT; var rumo := Vector3(c.dir.x, 0, c.dir.z); c.dir = (c.dir as Vector3).slerp(rumo.normalized() if rumo.length() > 0.1 else Vector3.FORWARD, 0.03).normalized()
	if c.pos.y <= piso: c.pos.y = piso; c.k = 1.0; c.vel = Vector3.ZERO; _e("golpe_chao", c.pos, Vector3.UP, 2.5)
func _pouso() -> Vector3: var a := _rg.randf() * TAU; return chao(Vector2(cos(a), sin(a)) * 30.0 + Vector2(0, 74))
func _nasce_urutau() -> void:
	var v: float = VIDA.urutau * [0.7, 1.0, 1.35][dific]; var p := chao(Vector2(-14, 58)); var d: Vector3 = h.pos - p; d.y = 0; chefe = {"tipo": "urutau", "pos": p, "dir": d.normalized(), "vida": v, "vida_max": v, "fase": 1, "acao": "tronco", "k": 0.0, "t": 0.0, "dur": 2.6, "alvo": h.pos, "olhar": d.normalized(), "abertura": false, "pts": [], "vel": Vector3.ZERO, "conta": 0, "dano_t": 0.0}; _volta = chao(Vector2(20, 118), 6.0); _e("urutau_canto", p + Vector3.UP * 20); _e("chefe", p, Vector3.UP, 2)
func _comeca_fuga() -> void:
	na_fuga = true; etapa = Etapa.FUGA; bichos.clear(); tiros.clear(); chefe.abertura = false; _c_acao("persegue", 999.0); chefe["atras"] = 60.0; h.lume = h.lume_max; h.vida = maxf(h.vida, h.vida_max * 0.6); h.aceso = true; exposto = 0; espera = 1.5; _e("fuga", h.pos)
func _fuga() -> void: # suba a Árvore-Mãe até furar a copa; o Urutau vem atrás
	var c: Dictionary = chefe; c.t += DT; var sub := clampf(h.pos.y / 175.0, 0, 1); var d: Vector3 = h.pos - c.pos; var l := d.length(); var vel: float = lerpf(10.5, 17.5, sub) * [0.86, 1.0, 1.1][dific] + maxf(0, l - 45) * 0.6
	sol = 0.30 * smoothstep(0.15, 1.0, sub)  # o dia vai furando a copa conforme se sobe
	espera -= DT; if espera < 0: c.vel = (c.vel as Vector3).lerp(d / l * vel, 0.05); c.pos += c.vel * DT; c.dir = (c.dir as Vector3).slerp(d / l, 0.06).normalized() if (c.dir as Vector3).dot(d / l) > -0.97 else d / l
	exposto = clampf(1.0 - (l - 9.0) / 40.0, 0, 1); if l < 7.5 and espera < 0: if machuca(17, c.pos, 24): espera = 1.4; c.vel *= -0.4; h.vel += Vector3.UP * 14
	if fmod(c.t, 0.42) < DT and h.pos.y < 160: # farpas de casca que o Urutau arranca lá de cima
		var a := atan2(h.pos.z, h.pos.x) + _rg.randf_range(-0.22, 0.22); var rr := Vector2(h.pos.x, h.pos.z).length() + _rg.randf_range(-1.5, 2.5); tiros.append({"id": _novo(), "tipo": "farpa", "pos": Vector3(cos(a) * rr, h.pos.y + 46.0, sin(a) * rr), "vel": Vector3(0, -15.0, 0), "t": 6.0, "dano": 11.0})
	if h.pos.y > 178.0: etapa = Etapa.AMANHECE; chefe.acao = "morre"; chefe.t = 0.0; chefe.k = 0.0; chefe.dur = 6.0; for i in nf: abert[i] = 1.0
	if etapa == Etapa.AMANHECE: _e("amanhece", h.pos)
