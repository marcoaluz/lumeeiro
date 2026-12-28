extends Node
## O progresso sobrevive a arquivo cortado, vazio ou sumido. godot --headless res://testes/salvar_teste.tscn
func _ready() -> void:
	var c := "user://teste_salvar.json"; var ruim := 0; for x: String in ["", ".bak", ".novo"]: if FileAccess.file_exists(c + x): DirAccess.remove_absolute(c + x)
	var ve := func(nome: String, ok: bool) -> int: print("ok   " if ok else "RUIM ", nome); return int(not ok)
	ruim += ve.call("sem arquivo nenhum", Dados._le(c) == null)
	ruim += ve.call("grava", Dados.gravar(c, {"v": 1}) and int(Dados._le(c).v) == 1); ruim += ve.call("grava por cima", Dados.gravar(c, {"v": 2}) and int(Dados._le(c).v) == 2); ruim += ve.call("não sobra rascunho", not FileAccess.file_exists(c + ".novo"))
	for lixo: String in ["", "{\"v\": 2, \"noi"]:
		var f := FileAccess.open(c, FileAccess.WRITE); f.store_string(lixo); f.close(); ruim += ve.call("arquivo estragado volta ao anterior", int(Dados._le(c).v) == 1)
	ruim += ve.call("grava por cima do estragado", Dados.gravar(c, {"v": 3}) and int(Dados._le(c).v) == 3); DirAccess.remove_absolute(c); ruim += ve.call("cópia boa não foi trocada pela estragada", int(Dados._le(c).v) == 1)
	for x: String in ["", ".bak"]: if FileAccess.file_exists(c + x): DirAccess.remove_absolute(c + x)
	print("RESULTADO: ", "OK" if ruim == 0 else "FALHOU"); get_tree().quit(ruim)
