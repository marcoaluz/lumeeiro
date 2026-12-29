extends Node
## A narração tem volume próprio e abaixa a música só enquanto fala. godot --headless res://testes/voz_teste.tscn
func _ready() -> void:
	var ruim := 0; var ve := func(nome: String, ok: bool) -> int: print("ok   " if ok else "RUIM ", nome); return int(not ok)
	Dados.opcoes.narracao = 0.5; Dados.opcoes.efeitos = 0.0; Som.volumes(); var b := AudioServer.get_bus_index("Voz"); ruim += ve.call("barramento próprio, solto dos efeitos", b > 0 and AudioServer.get_bus_send(b) == &"Master" and not AudioServer.is_bus_mute(b)); ruim += ve.call("obedece à opção", absf(AudioServer.get_bus_volume_db(b) - linear_to_db(0.5)) < 0.1)
	ruim += ve.call("o eco do narrador está no barramento", AudioServer.get_bus_effect_count(b) == 2)
	var pr: GDScript = load("res://scripts/principal.gd"); var falta: Array = []; var en: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/narracao_en.json"))
	for t: String in en: var c: String = pr.voz_de(t); if c == "" or (load(c) as AudioStream).get_length() < 0.4: falta.append(t)
	ruim += ve.call("%d frases com voz, faltam %s" % [en.size() - falta.size(), falta], falta.is_empty())
	for i in 3: await get_tree().process_frame # o quadro longo da carga acima não pode contar no cronômetro
	var v := AudioStreamPlayer.new(); v.bus = "Voz"; v.stream = AudioStreamGenerator.new(); add_child(v); v.play(); Som.narra(v)
	await get_tree().create_timer(1.2, true, false, true).timeout
	ruim += ve.call("a música recua (%.1f dB)" % Som._ab_mus, Som._ab_mus < -5.0); v.stop()
	await get_tree().create_timer(6.0, true, false, true).timeout
	ruim += ve.call("calou, a música volta (%.1f dB)" % Som._ab_mus, Som._ab_mus > -0.5); print("RESULTADO: ", "OK" if ruim == 0 else "FALHOU"); get_tree().quit(ruim)
