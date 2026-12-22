extends Node2D
## Desenha o quadro da câmera por cima do estúdio.

const COR: Color = Color(1.0, 0.25, 0.25)
const CANTO: float = 36.0

var _quadro: Rect2 = Rect2()
var _aviso: String = ""


## "aviso" é para o jogador desta tela, quando ele está no quadro.
func mostrar(quadro: Rect2, aviso: String) -> void:
	_quadro = quadro
	_aviso = aviso
	queue_redraw()


func _draw() -> void:
	draw_rect(_quadro, Color(1, 1, 1, 0.16))
	draw_rect(_quadro, Color(COR, 0.6), false, 2.0)
	for x: float in [0.0, 1.0]:
		for y: float in [0.0, 1.0]:
			var ponta: Vector2 = _quadro.position + _quadro.size * Vector2(x, y)
			var para_dentro: Vector2 = Vector2(1.0 - 2.0 * x, 1.0 - 2.0 * y) * CANTO
			draw_line(ponta, ponta + Vector2(para_dentro.x, 0), COR, 7.0)
			draw_line(ponta, ponta + Vector2(0, para_dentro.y), COR, 7.0)
	var luz: Vector2 = _quadro.position + Vector2(20, 20)
	draw_circle(luz, 7, COR)
	_texto("AO VIVO", luz + Vector2(14, 6), 100, HORIZONTAL_ALIGNMENT_LEFT, 16)
	if _aviso != "":
		_texto(_aviso, Vector2(140, 374), 1000, HORIZONTAL_ALIGNMENT_CENTER, 34)


func _texto(texto: String, lugar: Vector2, largura: float, lado: HorizontalAlignment, tamanho: int) -> void:
	draw_string_outline(ThemeDB.fallback_font, lugar, texto, lado, largura, tamanho, 8, Color(0.12, 0.05, 0.05))
	draw_string(ThemeDB.fallback_font, lugar, texto, lado, largura, tamanho, Color.WHITE)
