extends SceneTree
## Morrer defendendo cada flor não pode deixar o jogo sem sementes. Cobre as cinco terras e um salvamento já preso.
func _init() -> void:
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); var ruim := 0
	for m in 5:
		Mapa.troca(m); var n: Noite = Noite.new(dados, 1, 3) if m == 0 else Fase.new(dados, 1, 3); var parado := {"mover": Vector3.ZERO, "mira": Vector3.FORWARD}
		for q in n.nf:
			for v in 2: # morre uma vez, na segunda acende
				n.pegas = 0; for k in 3: var s := n.semente_perto(); if s >= 0: n.sementes[s].tem = false; n.pegas += 1
				if n.pegas < 3: n.etapa = Noite.Etapa.VOO; n.passo(parado); if n.semente_perto() < 0: ruim += 1; print(Mapa.NOMES[m], " ficou sem sementes na flor ", q)
				n.flor = q; n.etapa = Noite.Etapa.ONDAS; n.pegas = 0
				if v == 0: n.h.vida = 0.5; n.h.imune = 0.0; n.h.inv = 0.0; n.machuca(50.0, n.h.pos + Vector3.UP); n.renascer(); if n.pegas != 3: ruim += 1; print(Mapa.NOMES[m], " não devolveu as sementes")
			n.acesas[q] = true; n.flor = -1; n.etapa = Noite.Etapa.VOO; n.chefe = null
	print("RESULTADO: ", "OK" if ruim == 0 else "FALHOU %d" % ruim); quit(ruim)
