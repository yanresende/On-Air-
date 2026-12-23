extends Node2D
## Tela de conferência da E1: os quatro estados do estúdio lado a lado.
## Espaço alterna entre o que o diretor vê e o que os outros veem.

const EstudioDeTv: GDScript = preload("res://visual/estudio_de_tv.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const SEGUNDOS: int = 12

## Por estúdio: marca -> objeto encaixado, e marca -> objeto que falta.
const ENCAIXADOS: Dictionary[int, Dictionary] = { 1: { 1: 5, 2: 4, 3: 6 }, 2: { 1: 1, 2: 2 }, 3: { 1: 5 } }
const FALTAM: Dictionary[int, Dictionary] = { 2: { 1: 201, 2: 202, 3: 3 }, 3: { 2: 4, 3: 6 } }

var _diretor: bool = true
var _tempo: float = 0.0


func _ready() -> void:
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	for numero: int in ENCAIXADOS:
		for marca: int in ENCAIXADOS[numero]:
			_por_sprite(numero, Objetos.TODOS[ENCAIXADOS[numero][marca]]["sprite"],
					_estudio(numero).base_da_marca(marca))
	_por_sprite(1, Layout.SPRITES % "personagens/ancora_a", Vector2(144, 128))
	_mostrar()


func _process(delta: float) -> void:
	_tempo += delta
	_estudio(2).contagem = SEGUNDOS - int(_tempo) % (SEGUNDOS + 1)
	_estudio(1).camera_x = 144.0 + 96.0 * clampf(1.5 * sin(_tempo * 0.6), -1.0, 1.0)


func _unhandled_key_input(evento: InputEvent) -> void:
	if evento.is_pressed() and not evento.is_echo() and evento.keycode == KEY_SPACE:
		_diretor = not _diretor
		_mostrar()


func _mostrar() -> void:
	for numero: int in FALTAM:
		var faltam: Dictionary[int, int] = {}
		if _diretor:
			faltam.assign(FALTAM[numero])
		_estudio(numero).mostrar_o_que_falta(faltam)
		var placas: Dictionary[int, int] = {}
		for marca: int in [1, 2, 3]:
			placas[marca] = EstudioDeTv.Placa.NUMERO if marca in FALTAM[numero] or not _diretor else EstudioDeTv.Placa.FEITA
		var no_lugar: Dictionary[int, Array] = {}
		for marca: int in ENCAIXADOS[numero]:
			no_lugar[marca] = [ENCAIXADOS[numero][marca]]
		_estudio(numero).mostrar_placas(placas, no_lugar)
		var partes: Array[bool] = []
		for marca: int in [1, 2, 3]:
			partes.append(marca in ENCAIXADOS[numero])
			if numero == 2:
				partes.append(false)
		_estudio(numero).partes = partes


func _estudio(numero: int) -> EstudioDeTv:
	return get_node("Estudio%d" % numero)


## "base" é o meio da base do sprite.
func _por_sprite(numero: int, caminho: String, base: Vector2) -> void:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.texture = load(caminho)
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width() / 2, -sprite.texture.get_height())
	sprite.position = _estudio(numero).position + base
	$Objetos.add_child(sprite)
