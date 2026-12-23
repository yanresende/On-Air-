extends RefCounted
## O que uma pessoa usa quando várias jogam no mesmo PC: um controle ou uma metade do teclado.
## Lê o aparelho direto, sem o mapa de ações da Godot, que mistura todos.

## No lugar do número de um controle, que começa em zero.
const TECLADO_ESQUERDO: int = -1
const TECLADO_DIREITO: int = -2
const NENHUM: int = -3
const ZONA_MORTA: float = 0.2
## Sem Shift nem Ctrl: apertados muitas vezes ou por muito tempo, eles abrem avisos do Windows.
const TECLAS: Dictionary[int, Dictionary] = {
	TECLADO_ESQUERDO: { &"cima": KEY_W, &"baixo": KEY_S, &"esquerda": KEY_A, &"direita": KEY_D,
			&"pegar": KEY_SPACE, &"usar": KEY_F, &"sinalizar": KEY_Q },
	TECLADO_DIREITO: { &"cima": KEY_UP, &"baixo": KEY_DOWN, &"esquerda": KEY_LEFT, &"direita": KEY_RIGHT,
			&"pegar": KEY_ENTER, &"usar": KEY_PERIOD, &"sinalizar": KEY_COMMA },
}
const BOTOES: Dictionary[StringName, JoyButton] = {
	&"cima": JOY_BUTTON_DPAD_UP, &"baixo": JOY_BUTTON_DPAD_DOWN,
	&"esquerda": JOY_BUTTON_DPAD_LEFT, &"direita": JOY_BUTTON_DPAD_RIGHT,
	&"pegar": JOY_BUTTON_A, &"usar": JOY_BUTTON_X, &"sinalizar": JOY_BUTTON_Y,
	&"confirmar": JOY_BUTTON_START, &"sair": JOY_BUTTON_B,
}

var numero: int
var _agora: Dictionary[StringName, bool] = {}
var _antes: Dictionary[StringName, bool] = {}


func _init(novo_numero: int) -> void:
	numero = novo_numero
	esperar_soltar()


## O aparelho em que alguém apertou o botão de pegar neste evento, ou NENHUM.
static func que_apertou_pegar(evento: InputEvent) -> int:
	if not evento.is_pressed() or evento.is_echo():
		return NENHUM
	if evento is InputEventJoypadButton and evento.button_index == BOTOES[&"pegar"]:
		return evento.device
	if evento is InputEventKey:
		for teclado: int in TECLAS:
			if evento.physical_keycode == TECLAS[teclado][&"pegar"]:
				return teclado
	return NENHUM


## Chamar uma vez por passo, antes de perguntar o que foi apertado.
func passo() -> void:
	_antes = _agora
	_agora = {}
	for acao: StringName in BOTOES:
		_agora[acao] = _apertado(acao)


## O que está apertado agora não conta como novo: é preciso soltar e apertar de novo.
func esperar_soltar() -> void:
	_agora = {}
	for acao: StringName in BOTOES:
		_agora[acao] = true


func apertou(acao: StringName) -> bool:
	return _agora[acao] and not _antes[acao]


func segurando(acao: StringName) -> bool:
	return _agora[acao]


## Com comprimento de 0 a 1.
func direcao() -> Vector2:
	var pedida: Vector2 = Vector2(float(_agora[&"direita"]) - float(_agora[&"esquerda"]),
			float(_agora[&"baixo"]) - float(_agora[&"cima"]))
	if pedida == Vector2.ZERO and numero >= 0:
		pedida = Vector2(Input.get_joy_axis(numero, JOY_AXIS_LEFT_X), Input.get_joy_axis(numero, JOY_AXIS_LEFT_Y))
		if pedida.length() < ZONA_MORTA:
			return Vector2.ZERO
	return pedida.limit_length(1.0)


func nome() -> String:
	return { TECLADO_ESQUERDO: "WASD", TECLADO_DIREITO: "Setas" }.get(numero, "Controle %d" % (numero + 1))


## A tecla ou o botão de usar, para as dicas.
func nome_de_pegar() -> String:
	return { TECLADO_ESQUERDO: "Espaço", TECLADO_DIREITO: "Enter" }.get(numero, "A")


func nome_de_usar() -> String:
	return { TECLADO_ESQUERDO: "F", TECLADO_DIREITO: "ponto" }.get(numero, "X")


func _apertado(acao: StringName) -> bool:
	if numero >= 0:
		return Input.is_joy_button_pressed(numero, BOTOES[acao])
	return TECLAS[numero].has(acao) and Input.is_physical_key_pressed(TECLAS[numero][acao])
