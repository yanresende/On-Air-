extends Node2D
## Desenha o mapa: palco claro e colorido, bastidores escuros, e as marcas no chão.

const Dados: GDScript = preload("res://dados/estudio.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const COR_DO_PALCO: Color = Color(0.72, 0.5, 0.34)
const COR_DO_DEPOSITO: Color = Color(0.27, 0.3, 0.38)
const COR_DA_OFICINA: Color = Color(0.36, 0.29, 0.22)
const COR_DO_CAMARIM: Color = Color(0.36, 0.23, 0.36)
const COR_DA_MARCA: Color = Color(1, 1, 1, 0.75)
const RAIO_DA_MARCA: float = 33.0

var _destaque: int = Mundo.NENHUM


## "destaque" é a marca que receberia o objeto se o jogador soltasse agora.
func mostrar(destaque: int) -> void:
	if destaque != _destaque:
		_destaque = destaque
		queue_redraw()


func _draw() -> void:
	_area(Dados.PALCO, COR_DO_PALCO, "PALCO")
	_area(Dados.DEPOSITO, COR_DO_DEPOSITO, "DEPÓSITO")
	_area(Dados.OFICINA, COR_DA_OFICINA, "OFICINA")
	_area(Dados.CAMARIM, COR_DO_CAMARIM, "CAMARIM")
	for id: int in Dados.MARCAS:
		var centro: Vector2 = Dados.MARCAS[id]
		if id == _destaque:
			draw_circle(centro, RAIO_DA_MARCA, Color(1, 1, 1, 0.35))
		draw_arc(centro, RAIO_DA_MARCA, 0.0, TAU, 48, COR_DA_MARCA, 2.25)
		_texto(str(id), centro + Vector2(0, RAIO_DA_MARCA + 18), 16, COR_DA_MARCA)


func _area(area: Rect2, cor: Color, nome: String) -> void:
	draw_rect(area, cor)
	draw_string(ThemeDB.fallback_font, area.position + Vector2(7.5, 16.5), nome,
			HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color(1, 1, 1, 0.6))


func _texto(texto: String, centro: Vector2, tamanho: int, cor: Color) -> void:
	draw_string(ThemeDB.fallback_font, centro - Vector2(75, 0), texto,
			HORIZONTAL_ALIGNMENT_CENTER, 150, tamanho, cor)
