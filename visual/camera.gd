extends Node2D
## Desenha o quadro da câmera por cima do estúdio.

const Formas: GDScript = preload("res://visual/formas.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
## O apresentador acompanha a câmera, ao lado da marca.
const APRESENTADOR: Vector2 = Vector2(60, -6)
const COR: Color = Color(1.0, 0.25, 0.25)
const CANTO: float = 27.0

var _quadro: Rect2 = Rect2()
var _aviso: String = ""
var _figurino: int = 0


## "aviso" é para o jogador desta tela, quando ele está no quadro.
func mostrar(quadro: Rect2, aviso: String, figurino: int) -> void:
	_quadro = quadro
	_aviso = aviso
	_figurino = figurino
	queue_redraw()


func _draw() -> void:
	draw_rect(_quadro, Color(1, 1, 1, 0.16))
	if Figurinos.TODOS.has(_figurino):
		Formas.apresentador(self, _quadro.get_center() + APRESENTADOR, Figurinos.TODOS[_figurino]["forma"])
	draw_rect(_quadro, Color(COR, 0.6), false, 1.5)
	for x: float in [0.0, 1.0]:
		for y: float in [0.0, 1.0]:
			var ponta: Vector2 = _quadro.position + _quadro.size * Vector2(x, y)
			var para_dentro: Vector2 = Vector2(1.0 - 2.0 * x, 1.0 - 2.0 * y) * CANTO
			draw_line(ponta, ponta + Vector2(para_dentro.x, 0), COR, 5.25)
			draw_line(ponta, ponta + Vector2(0, para_dentro.y), COR, 5.25)
	var luz: Vector2 = _quadro.position + Vector2(15, 15)
	draw_circle(luz, 5.25, COR)
	_texto("AO VIVO", luz + Vector2(10.5, 4.5), 75, HORIZONTAL_ALIGNMENT_LEFT, 12)
	if _aviso != "":
		_texto(_aviso, Vector2(105, 280.5), 750, HORIZONTAL_ALIGNMENT_CENTER, 25)


func _texto(texto: String, lugar: Vector2, largura: float, lado: HorizontalAlignment, tamanho: int) -> void:
	draw_string_outline(ThemeDB.fallback_font, lugar, texto, lado, largura, tamanho, 6, Color(0.12, 0.05, 0.05))
	draw_string(ThemeDB.fallback_font, lugar, texto, lado, largura, tamanho, Color.WHITE)
