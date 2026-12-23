extends Node2D
## O que fazer em cada máquina do mapa, em cima dela: a mesa do diretor e a catapulta do castelo.

const Desenho: GDScript = preload("res://visual/desenho.gd")
const AMARELO: Color = Color("#ffd84d")

const CONTORNO: Color = Color("#2b1e34")

## Onde a seta aponta, ou infinito.
var _seta: Vector2 = Vector2.INF
var _relogio: float = 0.0
## Lugar -> texto.
var _textos: Dictionary[Vector2, String] = {}


## "seta" é o lugar que precisa de alguém agora, ou infinito.
func mostrar(textos: Dictionary[Vector2, String], seta: Vector2, delta: float) -> void:
	_relogio += delta
	if textos == _textos and seta == _seta and seta == Vector2.INF:
		return
	_textos = textos
	_seta = seta
	queue_redraw()


func _draw() -> void:
	if _seta != Vector2.INF:
		var ponta: Vector2 = _seta - Vector2(0, roundf(absf(sin(_relogio * 5.0)) * 8.0))
		for camada: Array in [[3.0, CONTORNO], [0.0, AMARELO]]:
			var folga: float = camada[0]
			draw_rect(Rect2(ponta + Vector2(-5, -24), Vector2(10, 12)).grow(folga), camada[1])
			draw_colored_polygon(PackedVector2Array([ponta + Vector2(0, folga * 1.6), ponta + Vector2(-13.0 - folga * 1.8, -13.0 - folga),
					ponta + Vector2(13.0 + folga * 1.8, -13.0 - folga)]), camada[1])
	for lugar: Vector2 in _textos:
		Desenho.escrever(self, lugar, _textos[lugar], AMARELO, 1, Desenho.FONTE_PEQUENA)
