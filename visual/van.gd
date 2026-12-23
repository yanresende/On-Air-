extends Sprite2D
## A van na cidade. Tem um desenho por direção e nunca gira, para não borrar os pixels.
## A posição do nó é a base dela, para entrar na ordem de profundidade dos objetos.

const BASE: Vector2 = Vector2(0, 13)
const DESENHOS: Dictionary[Vector2, Texture2D] = {
	Vector2.RIGHT: preload("res://arte/mundo/sprites/van_direita.png"),
	Vector2.LEFT: preload("res://arte/mundo/sprites/van_esquerda.png"),
	Vector2.DOWN: preload("res://arte/mundo/sprites/van_frente.png"),
	Vector2.UP: preload("res://arte/mundo/sprites/van_costas.png"),
}
## Quanto um lado precisa ser maior que o outro para não contar como diagonal.
const LADO_CLARO: float = 1.5

var _lado: Vector2 = Vector2.ZERO


func _ready() -> void:
	centered = false
	texture = DESENHOS[Vector2.RIGHT]
	set_meta("sombra", true)


func mostrar(lugar: Vector2, direcao: Vector2) -> void:
	position = lugar + BASE
	_lado = lado_de(_lado, direcao)
	texture = DESENHOS[_lado]
	offset = Vector2(-floorf(texture.get_width() / 2.0), -texture.get_height())


## Para que lado a van fica virada. Na diagonal, mantém o lado de antes, a não ser que ande de ré.
static func lado_de(antes: Vector2, direcao: Vector2) -> Vector2:
	var tamanho: Vector2 = direcao.abs()
	var diagonal: bool = maxf(tamanho.x, tamanho.y) < LADO_CLARO * minf(tamanho.x, tamanho.y)
	if antes != Vector2.ZERO and (direcao == Vector2.ZERO or (diagonal and antes.dot(direcao) > 0.0)):
		return antes
	if tamanho.x >= tamanho.y:
		return Vector2.LEFT if direcao.x < 0.0 else Vector2.RIGHT
	return Vector2.UP if direcao.y < 0.0 else Vector2.DOWN
