extends Node
## Autoload: progresso, opções e controles.
var caminho := "user://lumeeiro.json"; var caminho_opcoes := "user://lumeeiro_opcoes.json"
var opcoes := {"musica": 0.7, "efeitos": 0.85, "narracao": 1.0, "qualidade": 1, "escala": 1.0, "brilho": 1.0, "tela_cheia": false, "sincronia": true, "limite": 0, "sensibilidade": 1.0, "inverter_y": false, "tremor": true, "vibracao": true, "aracno": false, "dificuldade": 1}
var jogo := {}
func _enter_tree() -> void:
	var o: Variant = _le(caminho_opcoes); if o is Dictionary: opcoes.merge(o, true)
	jogo = {"noite": {}, "venceu": false, "recorde_onda": 0, "mortes": 0, "terra_max": 0, "passaportes": {}, "completou": false}; var d: Variant = _le(caminho); if d is Dictionary: jogo.merge(d, true)
	_t("frente", [KEY_W, KEY_UP], JOY_AXIS_LEFT_Y, -1); _t("tras", [KEY_S, KEY_DOWN], JOY_AXIS_LEFT_Y, 1); _t("esquerda", [KEY_A, KEY_LEFT], JOY_AXIS_LEFT_X, -1); _t("direita", [KEY_D, KEY_RIGHT], JOY_AXIS_LEFT_X, 1)
	_t("subir", [KEY_SPACE], -1, 0, JOY_BUTTON_RIGHT_SHOULDER); _t("descer", [KEY_CTRL, KEY_C], -1, 0, JOY_BUTTON_LEFT_SHOULDER); _t("investir", [KEY_SHIFT], -1, 0, JOY_BUTTON_A); _t("nova", [KEY_E], -1, 0, JOY_BUTTON_X); _t("apagar", [KEY_Q], -1, 0, JOY_BUTTON_B); _t("interagir", [KEY_F], -1, 0, JOY_BUTTON_Y); _t("evoluir", [KEY_TAB, KEY_T], -1, 0, JOY_BUTTON_DPAD_UP); _t("pausa", [KEY_ESCAPE], -1, 0, JOY_BUTTON_START); _t("foto", [KEY_P], -1, 0, JOY_BUTTON_BACK); _t("avancar", [KEY_SPACE, KEY_ENTER], -1, 0, JOY_BUTTON_A)
	_t("especial", [KEY_R], -1, 0, JOY_BUTTON_RIGHT_STICK); _m("especial", MOUSE_BUTTON_MIDDLE)
	_t("atirar", [], JOY_AXIS_TRIGGER_RIGHT, 1); _t("mirar", [], JOY_AXIS_TRIGGER_LEFT, 1); _m("atirar", MOUSE_BUTTON_LEFT); _m("investir", MOUSE_BUTTON_RIGHT)
	_t("olhar_e", [], JOY_AXIS_RIGHT_X, -1); _t("olhar_d", [], JOY_AXIS_RIGHT_X, 1); _t("olhar_c", [], JOY_AXIS_RIGHT_Y, -1); _t("olhar_b", [], JOY_AXIS_RIGHT_Y, 1)
func _m(n: String, b: int) -> void: var e := InputEventMouseButton.new(); e.button_index = b as MouseButton; InputMap.action_add_event(n, e)
func _t(n: String, teclas: Array, eixo := -1, lado := 0, botao := -1) -> void:
	if not InputMap.has_action(n): InputMap.add_action(n, 0.18)
	for k: int in teclas: var e := InputEventKey.new(); e.physical_keycode = k as Key; InputMap.action_add_event(n, e)
	if eixo >= 0: var j := InputEventJoypadMotion.new(); j.axis = eixo as JoyAxis; j.axis_value = lado; j.device = -1; InputMap.action_add_event(n, j)
	if botao >= 0: var b := InputEventJoypadButton.new(); b.button_index = botao as JoyButton; b.device = -1; InputMap.action_add_event(n, b)
func _json(c: String) -> Variant: return JSON.parse_string(FileAccess.get_file_as_string(c)) if FileAccess.file_exists(c) else null
## qual controle está na mão de quem joga (-1: teclado e mouse). A Interface atualiza
var pad := -1
## f: 0..1, a mesma força do tremor de câmera. Motor fraco para toque, forte para pancada
var joga := false # o robô que voa atrás do título não mexe com a mão de ninguém. O Principal atualiza
var vib := 0.0; var _vib_fim := 0.0
func vibra(f: float) -> void:
	var t := Time.get_ticks_msec() / 1000.0; f = clampf(f, 0.0, 1.0)
	if pad < 0 or not joga or not opcoes.vibracao or f < 0.05 or (t < _vib_fim and f < vib): return # a fraca não corta a forte
	vib = f; _vib_fim = t + 0.10 + 0.28 * f; Input.start_joy_vibration(pad, f * 0.6, f * f, _vib_fim - t)
## se o arquivo se perdeu no meio de uma gravação (queda de luz), vale a cópia anterior
func _le(c: String) -> Variant: var d: Variant = _json(c); return d if d is Dictionary else _json(c + ".bak")
## escreve ao lado, confere, guarda o anterior como .bak e só então troca: nunca há um instante sem progresso inteiro no disco
func gravar(c: String, d: Dictionary) -> bool:
	var novo := c + ".novo"; var f := FileAccess.open(novo, FileAccess.WRITE)
	if f == null: push_warning("Não deu para gravar " + c); return false
	f.store_string(JSON.stringify(d)); f.close()
	if not _json(novo) is Dictionary: push_warning("Gravação incompleta de " + c); return false
	if _json(c) is Dictionary: DirAccess.copy_absolute(c, c + ".bak")
	return DirAccess.rename_absolute(novo, c) == OK
func salvar() -> void: gravar(caminho, jogo)
