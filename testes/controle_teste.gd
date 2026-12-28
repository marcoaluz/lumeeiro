extends Node
## Controle em qualquer porta, vibração e pausa quando a pilha acaba. godot --headless --fixed-fps 60 res://testes/controle_teste.tscn
var ruim := 0
func ve(nome: String, ok: bool) -> void: print("ok   " if ok else "RUIM ", nome); ruim += int(not ok)
func bota(b: JoyButton, porta: int, aperta: bool) -> void: var e := InputEventJoypadButton.new(); e.button_index = b; e.device = porta; e.pressed = aperta; Input.parse_input_event(e)
func eixo(a: JoyAxis, porta: int, v: float) -> void: var e := InputEventJoypadMotion.new(); e.axis = a; e.device = porta; e.axis_value = v; Input.parse_input_event(e)
func quadros(n: int) -> void: for i in n: await get_tree().process_frame
func _ready() -> void:
	Dados.caminho = "user://teste_controle.json"; Dados.caminho_opcoes = "user://teste_controle_opcoes.json"; Dados.jogo.noite = {}; Dados.opcoes.vibracao = true
	var p: Node = load("res://principal.tscn").instantiate(); add_child(p)
	while not p._pronto: await get_tree().process_frame
	var M: Dictionary = p.get_script().get_script_constant_map()["Modo"]; await quadros(30); bota(JOY_BUTTON_DPAD_DOWN, 3, true); await quadros(2); bota(JOY_BUTTON_DPAD_DOWN, 3, false); await quadros(2)
	ve("reconhece o controle da porta 3", Dados.pad == 3); Dados.vibra(1.0); ve("não vibra no título", Dados.vib == 0.0)
	p.ui.noite_sem_fim.emit(); while p.modo != M.JOGO: await get_tree().process_frame
	await quadros(60); var z: Vector3 = p.n.h.pos; var y: float = p.cam.yaw; eixo(JOY_AXIS_LEFT_Y, 3, -1.0); eixo(JOY_AXIS_RIGHT_X, 3, 1.0); await quadros(60); eixo(JOY_AXIS_LEFT_Y, 3, 0.0); eixo(JOY_AXIS_RIGHT_X, 3, 0.0)
	ve("voa com o analógico (%.1f)" % z.distance_to(p.n.h.pos), z.distance_to(p.n.h.pos) > 2.0); ve("olha com o analógico (%.2f)" % (p.cam.yaw - y), absf(p.cam.yaw - y) > 0.3)
	Dados._vib_fim = 0.0; p.cam.treme(0.8); ve("a pancada vibra", is_equal_approx(Dados.vib, 0.8)); p.cam.soco(1.0); ve("a fraca não corta a forte", is_equal_approx(Dados.vib, 0.8))
	Dados.opcoes.vibracao = false; Dados._vib_fim = 0.0; Dados.vibra(0.9); ve("desligada não vibra", is_equal_approx(Dados.vib, 0.8)); Dados.opcoes.vibracao = true
	Input.joy_connection_changed.emit(1, false); await quadros(5); ve("outro controle saiu: segue o jogo", p.modo == M.JOGO); Input.joy_connection_changed.emit(3, false); await quadros(5); ve("o controle saiu: pausa", p.modo == M.PAUSA and Dados.pad == -1)
	print("RESULTADO: ", "OK" if ruim == 0 else "FALHOU"); get_tree().quit(ruim)
