extends Node2D
## O apresentador, que acompanha a câmera. Fica atrás dos objetos grandes e ao lado dos outros.

const Figurinos: GDScript = preload("res://dados/figurinos.gd")
## A partir da base do objeto na marca.
const ATRAS: Vector2 = Vector2(0, -26)
const AO_LADO: Vector2 = Vector2(33, 5)
const RAPIDEZ: float = 5.0

var _lugar: Vector2 = AO_LADO
var _texturas: Dictionary[int, Texture2D] = {}

@onready var _sprite: Sprite2D = $Sprite


## "base" é a do objeto que está, ou estaria, no meio do quadro.
func mostrar(base: Vector2, figurino: int, objeto_grande: bool, delta: float) -> void:
	visible = Figurinos.TODOS.has(figurino)
	if not visible:
		return
	if not _texturas.has(figurino):
		_texturas[figurino] = load(Figurinos.TODOS[figurino]["sprite"])
	_lugar = _lugar.lerp(ATRAS if objeto_grande else AO_LADO, minf(RAPIDEZ * delta, 1.0))
	_sprite.texture = _texturas[figurino]
	_sprite.offset = Vector2(-_sprite.texture.get_width() / 2, -_sprite.texture.get_height())
	_sprite.position = (base + _lugar).round()
