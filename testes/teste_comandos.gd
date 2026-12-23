extends "res://testes/caso_de_teste.gd"

const Comandos: GDScript = preload("res://base/comandos/comandos.gd")


func teste_as_dicas_seguem_o_ultimo_aparelho_usado() -> void:
	Comandos.voltar_ao_teclado()
	verificar_igual(Comandos.nome(&"usar"), "F", "começa no teclado")
	verificar(Comandos.observar(_botao(JOY_BUTTON_A)), "avisa que mudou")
	verificar_igual(Comandos.nome(&"usar"), "X", "passou para o controle")
	verificar(not Comandos.observar(_botao(JOY_BUTTON_B)), "continua no controle")
	var tecla: InputEventKey = InputEventKey.new()
	tecla.pressed = true
	verificar(Comandos.observar(tecla), "voltou ao teclado")
	verificar_igual(Comandos.nome(&"usar"), "F", "e as dicas também")


func teste_um_controle_parado_nao_muda_as_dicas() -> void:
	Comandos.voltar_ao_teclado()
	var analogico: InputEventJoypadMotion = InputEventJoypadMotion.new()
	analogico.axis_value = 0.15
	verificar(not Comandos.observar(analogico), "oscilação")
	verificar(not Comandos.observar(InputEventMouseMotion.new()), "nem mexer o mouse")
	analogico.axis_value = -0.9
	verificar(Comandos.observar(analogico), "andar com o analógico conta")
	Comandos.voltar_ao_teclado()


func teste_cada_dica_corresponde_ao_botao_registrado() -> void:
	Comandos.new()
	var botoes: Dictionary[String, JoyButton] = { "X": JOY_BUTTON_X, "Start": JOY_BUTTON_START,
			"RB": JOY_BUTTON_RIGHT_SHOULDER, "LB": JOY_BUTTON_LEFT_SHOULDER, "Back": JOY_BUTTON_BACK,
			"A": JOY_BUTTON_A, "Y": JOY_BUTTON_Y }
	var teclas: Dictionary[String, Key] = { "F": KEY_F, "Enter": KEY_ENTER, "T": KEY_T, "C": KEY_C, "Esc": KEY_ESCAPE,
			"Espaço": KEY_SPACE, "Q": KEY_Q }
	for acao: StringName in Comandos.NOMES:
		var tecla: InputEventKey = InputEventKey.new()
		tecla.physical_keycode = teclas[Comandos.NOMES[acao][0]]
		verificar(InputMap.event_is_action(tecla, acao), "tecla de %s" % acao)
		verificar(InputMap.event_is_action(_botao(botoes[Comandos.NOMES[acao][1]]), acao), "botão de %s" % acao)
	verificar(InputMap.event_is_action(_botao(JOY_BUTTON_A), "ui_accept"), "A confirma nos menus")


func _botao(qual: JoyButton) -> InputEventJoypadButton:
	var evento: InputEventJoypadButton = InputEventJoypadButton.new()
	evento.button_index = qual
	evento.pressed = true
	return evento
