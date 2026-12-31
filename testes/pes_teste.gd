extends "res://testes/abuso_teste.gd"
## Pé no ar e corpo desmontado: luta de verdade com o robô, com o modelo do chefe por cima, e mede a cada passo se o pé que devia estar plantado encosta em alguma coisa.
## Na lacraia mede o vão entre um gomo e o outro. godot --headless -s testes/pes_teste.gd -- chefe=louva [n=1] [seg=18] [de=0] (semente; divida em processos)
const FOLGA := 0.75 # um pé pode ficar até isto acima do relevo: a sola e o musgo escondem
func _process(_d: float) -> bool:
	var a := {"chefe": "louva", "n": "1", "seg": "18", "de": "0"}; for x in OS.get_cmdline_user_args(): a[x.get_slice("=", 0)] = x.get_slice("=", 1)
	var tp: String = a.chefe; var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")); Mapa.troca(MUNDO[tp]); ChefeModelo.BICHOS[tp].preparar(); var ruim := 0; var tot := 0; var pior := 0.0; var onde := {}
	for j in int(a.n):
		var n := _prepara(dados, tp, 1, j + 1 + int(a.de)); var m := ChefeModelo.criar(tp); root.add_child(m); var t := 0
		while t < int(a.seg) * 60 and n.chefe != null and n.etapa in [Noite.Etapa.CHEFE, Noite.Etapa.FINAL]:
			t += 1; n.passo(Robo.joga(n, 0.6)); n.h.vida = n.h.vida_max; if n.chefe == null: break
			var c: Dictionary = n.chefe; var e := c.duplicate(); e.vida = float(c.vida) / float(c.vida_max); e.k = clampf(c.k, 0, 1); e["alvo"] = c.get("alvo", n.h.pos); e["pts"] = c.get("pts", []); _posa(m, c); m.mostrar(e, 1.0 / 60.0)
			if c.acao in ["surge", "some", "cai", "morre", "mergulha", "nada", "cava", "sob"]: continue
			for v: float in _pes(m.bicho, tp, String(c.acao)): tot += 1; pior = maxf(pior, v); if v > FOLGA: ruim += 1; onde[c.acao] = int(onde.get(c.acao, 0)) + 1
		m.free()
	var pc := 100.0 * ruim / maxi(1, tot); print("PÉS %-9s medidas %d | fora do lugar %.1f%% | pior %.2f | %s" % [tp, tot, pc, pior, onde]); print("RESULTADO: ", "OK" if pc < 1.0 else "FLUTUA"); quit(0 if pc < 1.0 else 1); return true
func _posa(m: ChefeModelo, c: Dictionary) -> void:
	if c.tipo in ["lacraia", "teiu"]: m.global_transform = Transform3D.IDENTITY; return
	var d: Vector3 = c.dir; d = d.normalized() if d.length() > 0.1 else Vector3.FORWARD; var up: Vector3 = c.get("cima", Vector3.UP); if absf(d.dot(up)) > 0.97: up = Vector3.BACK
	m.global_transform = Transform3D(Basis.looking_at(d, up), c.pos)
## quanto cada pé plantado está longe da superfície mais próxima
func _pes(b: Node3D, tp: String, acao: String) -> Array:
	var r := []
	match tp:
		"louva":
			if acao == "salto" and b.global_position.y - Mapa.altura(b.global_position.x, b.global_position.z) > 0.8: return r # no ar, de verdade
			for i in 4:
				if b.pes[i].k < 1.0: continue
				var o: int = b.ix["ps" + ("A" if i < 2 else "B") + ("D" if i % 2 == 0 else "E")]; r.append(_vao(b.esq.global_transform * (b.esq.get_bone_global_pose(o) * Vector3(0, -b.L[5], 0))))
		"sapo":
			if acao == "salto": return r
			for l: String in ["D", "E"]: r.append(maxf(0.0, _vao(b.esq.global_transform * b.esq.get_bone_global_pose(b.ix["pe" + l]).origin) - 0.5))
		"teiu":
			for q: Dictionary in b.patas: if q.k >= 1.0: r.append(_vao(q.p))
		"aranha", "breu":
			for i in 8: if b.pk[i] >= 1.0 and b.war[i] < 0.01: r.append(_vao(b.pes[i]))
		"lacraia":
			for i in range(1, 26): r.append(maxf(0.0, (b.ps[i] as Vector3).distance_to(b.ps[i - 1]) - 1.55 * 1.2))
	return r
func _vao(p: Vector3) -> float: return maxf(0.0, float(Mapa.colide(p, 0.0)[2]))
