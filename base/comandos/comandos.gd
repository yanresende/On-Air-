extends RefCounted
## Transforma teclado e controle em ações do jogo.

const ZONA_MORTA: float = 0.2
## O analógico precisa andar isto para contar como uso: um controle parado oscila um pouco.
const USO_DO_ANALOGICO: float = 0.5
## Como cada ação aparece na tela: a tecla e o botão do controle.
const NOMES: Dictionary[StringName, Array] = {
	&"usar": ["F", "X"],
	&"confirmar": ["Enter", "Start"],
	&"pegar_ou_soltar": ["Espaço", "A"],
	&"sinalizar": ["Q", "Y"],
	&"cidade": ["T", "RB"],
	&"convidar": ["C", "LB"],
	&"opcoes": ["Esc", "Back"],
}

## Se a última coisa usada foi um controle. Uma só para o jogo todo, porque a tela é uma só.
static var no_controle: bool = false


func _init() -> void:
	_registrar("mover_esquerda", [KEY_LEFT, KEY_A], JOY_BUTTON_DPAD_LEFT)
	_registrar_eixo("mover_esquerda", JOY_AXIS_LEFT_X, -1.0)
	_registrar("mover_direita", [KEY_RIGHT, KEY_D], JOY_BUTTON_DPAD_RIGHT)
	_registrar_eixo("mover_direita", JOY_AXIS_LEFT_X, 1.0)
	_registrar("mover_cima", [KEY_UP, KEY_W], JOY_BUTTON_DPAD_UP)
	_registrar_eixo("mover_cima", JOY_AXIS_LEFT_Y, -1.0)
	_registrar("mover_baixo", [KEY_DOWN, KEY_S], JOY_BUTTON_DPAD_DOWN)
	_registrar_eixo("mover_baixo", JOY_AXIS_LEFT_Y, 1.0)
	_registrar("pegar_ou_soltar", [KEY_SPACE, KEY_E], JOY_BUTTON_A)
	_registrar("usar", [KEY_F], JOY_BUTTON_X)
	_registrar("sinalizar", [KEY_Q], JOY_BUTTON_Y)
	_registrar("confirmar", [KEY_ENTER, KEY_KP_ENTER], JOY_BUTTON_START)
	_registrar("cidade", [KEY_T], JOY_BUTTON_RIGHT_SHOULDER)
	_registrar("opcoes", [KEY_ESCAPE], JOY_BUTTON_BACK)
	_registrar("convidar", [KEY_C], JOY_BUTTON_LEFT_SHOULDER)
	_registrar("voltar", [], JOY_BUTTON_B)
	# A Godot já move o foco dos menus com o controle, mas não aperta os botões.
	_registrar("ui_accept", [], JOY_BUTTON_A)


## O nome da tecla ou do botão, conforme o que a pessoa está usando.
static func nome(acao: StringName) -> String:
	return NOMES[acao][1 if no_controle else 0]


static func voltar_ao_teclado() -> void:
	no_controle = false


## Chamar com cada evento de entrada. Verdadeiro se a pessoa trocou de aparelho.
static func observar(evento: InputEvent) -> bool:
	var antes: bool = no_controle
	if evento is InputEventJoypadButton and evento.is_pressed():
		no_controle = true
	elif evento is InputEventJoypadMotion and absf((evento as InputEventJoypadMotion).axis_value) >= USO_DO_ANALOGICO:
		no_controle = true
	elif (evento is InputEventKey or evento is InputEventMouseButton) and evento.is_pressed():
		no_controle = false
	return no_controle != antes


## Direção pedida pelo jogador, com comprimento de 0 a 1.
func direcao() -> Vector2:
	return Input.get_vector("mover_esquerda", "mover_direita", "mover_cima", "mover_baixo", ZONA_MORTA)


## Verdadeiro só no passo em que o botão foi apertado.
func apertou_pegar_ou_soltar() -> bool:
	return Input.is_action_just_pressed("pegar_ou_soltar")


func segurando_pegar() -> bool:
	return Input.is_action_pressed("pegar_ou_soltar")


func segurando_usar() -> bool:
	return Input.is_action_pressed("usar")


func apertou_sinalizar() -> bool:
	return Input.is_action_just_pressed("sinalizar")


func apertou_confirmar() -> bool:
	return Input.is_action_just_pressed("confirmar")


func apertou_cidade() -> bool:
	return Input.is_action_just_pressed("cidade")


func apertou_opcoes() -> bool:
	return Input.is_action_just_pressed("opcoes")


func apertou_convidar() -> bool:
	return Input.is_action_just_pressed("convidar")


## Só no controle. No teclado, Esc já faz isso.
func apertou_voltar() -> bool:
	return Input.is_action_just_pressed("voltar")


func _registrar(acao: StringName, teclas: Array[Key], botao: JoyButton) -> void:
	if not InputMap.has_action(acao):
		InputMap.add_action(acao, ZONA_MORTA)
	for tecla: Key in teclas:
		var evento_tecla: InputEventKey = InputEventKey.new()
		evento_tecla.physical_keycode = tecla
		InputMap.action_add_event(acao, evento_tecla)
	var evento_botao: InputEventJoypadButton = InputEventJoypadButton.new()
	evento_botao.device = -1
	evento_botao.button_index = botao
	InputMap.action_add_event(acao, evento_botao)


func _registrar_eixo(acao: StringName, eixo: JoyAxis, sentido: float) -> void:
	var evento_eixo: InputEventJoypadMotion = InputEventJoypadMotion.new()
	evento_eixo.device = -1
	evento_eixo.axis = eixo
	evento_eixo.axis_value = sentido
	InputMap.action_add_event(acao, evento_eixo)
