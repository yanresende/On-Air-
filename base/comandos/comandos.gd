extends RefCounted
## Transforma teclado e controle em ações do jogo.

const ZONA_MORTA: float = 0.2


func _init() -> void:
	_registrar("mover_esquerda", [KEY_LEFT, KEY_A], JOY_BUTTON_DPAD_LEFT, JOY_AXIS_LEFT_X, -1.0)
	_registrar("mover_direita", [KEY_RIGHT, KEY_D], JOY_BUTTON_DPAD_RIGHT, JOY_AXIS_LEFT_X, 1.0)
	_registrar("mover_cima", [KEY_UP, KEY_W], JOY_BUTTON_DPAD_UP, JOY_AXIS_LEFT_Y, -1.0)
	_registrar("mover_baixo", [KEY_DOWN, KEY_S], JOY_BUTTON_DPAD_DOWN, JOY_AXIS_LEFT_Y, 1.0)


## Direção pedida pelo jogador, com comprimento de 0 a 1.
func direcao() -> Vector2:
	return Input.get_vector("mover_esquerda", "mover_direita", "mover_cima", "mover_baixo", ZONA_MORTA)


func _registrar(acao: StringName, teclas: Array[Key], botao: JoyButton, eixo: JoyAxis, sentido: float) -> void:
	if InputMap.has_action(acao):
		return
	InputMap.add_action(acao, ZONA_MORTA)
	for tecla: Key in teclas:
		var evento_tecla: InputEventKey = InputEventKey.new()
		evento_tecla.physical_keycode = tecla
		InputMap.action_add_event(acao, evento_tecla)
	var evento_botao: InputEventJoypadButton = InputEventJoypadButton.new()
	evento_botao.device = -1
	evento_botao.button_index = botao
	InputMap.action_add_event(acao, evento_botao)
	var evento_eixo: InputEventJoypadMotion = InputEventJoypadMotion.new()
	evento_eixo.device = -1
	evento_eixo.axis = eixo
	evento_eixo.axis_value = sentido
	InputMap.action_add_event(acao, evento_eixo)
