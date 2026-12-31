extends SceneTree
## Os golpes especiais: comprar, carregar, soltar cada uma das doze formas, guardar e voltar. godot --headless -s testes/especial_teste.gd
var ruins := 0
func _init() -> void:
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json"))
	_compra(dados)
	for g: String in Especial.RAMO: for v: String in [""] + Especial.VIAS[g]: _solta(dados, g, v)
	_casulo(dados); _estado(dados)
	print("RESULTADO: ", "OK" if ruins == 0 else "FALHOU"); quit(mini(1, ruins))
func diz(nome: String, ok: bool, nota: Variant = "") -> void: ruins += int(not ok); print("%-26s %s %s" % [nome, "ok" if ok else "RUIM", nota])
func _parado(n: Noite, golpe := false) -> Dictionary: return {"mover": Vector3.ZERO, "mira": n.h.mira, "investir": false, "atirar": false, "nova": false, "apagar": false, "especial": golpe}
func _dono(dados: Dictionary, g: String, v: String) -> Noite:
	var n := Noite.new(dados, 1, 3); n.arv[Especial.RAMO[g]] = 3; n._recalcula(); n.ambar = 9999; n.gp.pega(n, g); if v != "": n.gp.pega(n, v)
	return n
func _compra(dados: Dictionary) -> void:
	var n := Noite.new(dados, 1, 1); n.ambar = 9999; var r := []
	r.append(n.gp.pega(n, "raio") == "" and n.gp.ativo == "") # sem o ramo não abre
	n.arv.chifre = 1; r.append(n.gp.pega(n, "raio") == "compra" and n.ambar == 9999 - n.gp.custo(n, "raio")); r.append(n.gp.pega(n, "prisma") == "") # caminho pede o terceiro nível
	n.arv.chifre = 3; r.append(n.gp.pega(n, "prisma") == "compra" and n.gp.via_ativa() == "prisma"); r.append(n.gp.pega(n, "agulha") == "compra" and n.gp.via_ativa() == "agulha")
	var antes := n.ambar; r.append(n.gp.pega(n, "prisma") == "escolhe" and n.gp.via_ativa() == "prisma" and n.ambar == antes); r.append(n.gp.pega(n, "raio") == "escolhe" and n.gp.via_ativa() == "")
	n.ambar = 0; n.arv.asas = 1; n.mudas = 1; r.append(n.gp.pega(n, "trovao") == "") # sem âmbar não leva
	diz("comprar e escolher", not false in r, r)
## cada forma solta uma vez no meio de seis bichos e uma vez contra um chefe: tem de ferir os dois, acabar no tempo e voltar a carregar
func _solta(dados: Dictionary, g: String, v: String) -> void:
	var n := _dono(dados, g, v); n.etapa = Noite.Etapa.ONDAS; n.flor = 0; var p := Noite.chao(Mapa.FLORES[0]) + Vector3(0, 5, 9); n.h.pos = p; n.h.mira = Vector3(0, 0, -1); var gente := []
	for i in 6: n.nasce("mutuca", p + Vector3((i - 2.5) * 1.2, 0.4, -8.0 - (i % 2) * 2.0)); gente.append(n.bichos[-1])
	for b: Dictionary in gente: b.vida = 9999.0
	n.gp.carga = 1.0; var nomes := {}; var t := 0.0; var fim := 0.0
	while t < 14.0:
		n.h.imune = 1.0; n.h.vida = n.h.vida_max; n.flor_vida = 100.0; n.ev.clear(); n.gp.passo(n, _parado(n, t == 0.0)); t += 1.0 / 60.0
		for e: Array in n.ev: nomes[e[0]] = int(nomes.get(e[0], 0)) + 1
		if t > 0.05 and n.gp.vivo.is_empty(): fim = t; break
	var dano := 0.0; var quantos := 0
	for b: Dictionary in gente: dano += 9999.0 - b.vida; quantos += int(b.vida < 9998.0)
	var c := _dono(dados, g, v); c.acesas[0] = true; c.flor = 0; c._comeca_chefe("louva"); c.chefe.pos = Noite.chao(Mapa.FLORES[0]); c.chefe.acao = "anda"; c.h.pos = (c.chefe.pos as Vector3) + Vector3(0, 4, 8); c.h.mira = Vector3(0, -0.1, -1).normalized(); c.gp.carga = 1.0; var cheia: float = c.chefe.vida
	for i in 900: c.gp.passo(c, _parado(c, i == 0)); if i > 3 and c.gp.vivo.is_empty(): break
	var no_chefe := cheia - float(c.chefe.vida)
	diz("%s %s" % [g, v], dano > 60.0 and quantos >= 2 and no_chefe > 4.0 and fim > 0.2 and fim < 12.0 and nomes.has("especial_" + g) and n.gp.feixes.is_empty() and n.gp.vagas.is_empty() and n.gp.carga < 0.3, "durou %.1f s, feriu %d de 6, dano %d; no chefe %d (%.1f%% da vida)" % [fim, quantos, dano, no_chefe, 100.0 * no_chefe / cheia])
func _casulo(dados: Dictionary) -> void:
	var d := []
	for aberto in 2:
		var n := _dono(dados, "abalo", "casulo"); n.etapa = Noite.Etapa.ONDAS; if aberto == 1: n.gp.casulo = 3.0
		n.h.imune = 0.0; n.h.esq = 0.0; var v: float = n.h.vida; n.machuca(20, n.h.pos + Vector3(0, 0, 4)); d.append(v - n.h.vida)
	diz("casulo protege", d[1] < d[0] * 0.4 and d[1] > 0.0, d)
func _estado(dados: Dictionary) -> void:
	var n := _dono(dados, "trovao", "tempestade"); var g: Dictionary = JSON.parse_string(JSON.stringify(n.guardar())); var o := Noite.new(dados, 1, 1); o.evolui_de(g); var r := [o.gp.ativo == "trovao", o.gp.via_ativa() == "tempestade", o.gp.tem.size() == 2, o.forma().golpe == "trovao", o.forma().via == "tempestade"]
	g.erase("gp"); var velho := Noite.new(dados, 1, 1); velho.evolui_de(g); r.append(velho.gp.ativo == "" and velho.gp.tem.is_empty()) # gravação de antes dos golpes
	n.gp.carga = 0.2; n.gp.passo(n, _parado(n, true)); r.append(n.gp.vivo.is_empty()); n.gp.carga = 1.0; n.gp.passo(n, _parado(n, true)); r.append(n.gp.vivo.is_empty() and n.gp.carga >= 1.0) # sem carga não sai; sem ninguém por perto o trovão não se gasta
	diz("guardar e voltar", not false in r, r)
