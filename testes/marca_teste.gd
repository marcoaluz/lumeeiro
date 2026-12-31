extends Node
## Confere a tela da marca (roda sem tela): surge, segura o tempo mínimo, sai sozinha, e um botão só encurta a espera, sem vazar para o menu.
## godot --headless --path . res://testes/marca_teste.tscn   Termina em "RESULTADO: OK".
var _vazou := 0; var _erros := 0
func _unhandled_input(e: InputEvent) -> void:
	if e is InputEventKey and e.pressed: _vazou += 1
func _confere(nome: String, ok: bool, extra := "") -> void:
	print("%s %s %s" % ["ok  " if ok else "ERRO", nome, extra]); _erros += 0 if ok else 1
func _tecla(solta: bool) -> void:
	var e := InputEventKey.new(); e.keycode = KEY_ENTER; e.physical_keycode = KEY_ENTER; e.pressed = not solta; Input.parse_input_event(e)
func _passa(aperta: bool, carga: float) -> float:
	var t := Time.get_ticks_msec(); var m := Marca.new(); add_child(m); await m.surge({"nome": "GDM Game Development Studio apresenta", "carga": "acendendo a mata"})
	if aperta: _tecla(false); _tecla(true)
	await get_tree().create_timer(carga).timeout
	_confere("continua na tela durante a carga", is_instance_valid(m) and not m.is_queued_for_deletion())
	await m.sai(); await get_tree().process_frame
	_confere("saiu da árvore", not is_instance_valid(m)); return (Time.get_ticks_msec() - t) / 1000.0
func _ready() -> void:
	_confere("logo existe", ResourceLoader.exists(Marca.IMAGEM))
	var textos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/noite.json")).get("marca", {}); _confere("textos no noite.json", textos.has("nome") and textos.has("carga"))
	var a: float = await _passa(false, 0.1); _confere("sem apertar nada, segura o mínimo", a > 3.4 and a < 4.6, "%.2f s" % a)
	var b: float = await _passa(true, 0.1); _confere("botão dispensa a espera", b < 2.2, "%.2f s" % b)
	var c: float = await _passa(true, 3.0); _confere("botão não encurta a carga", c > 4.0, "%.2f s" % c)
	_confere("o botão não chegou ao menu", _vazou == 0, str(_vazou))
	print("RESULTADO: %s" % ("OK" if _erros == 0 else "%d ERRO(S)" % _erros)); get_tree().quit(0 if _erros == 0 else 1)
