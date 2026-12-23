extends Node2D
## O que fazer em cada máquina do mapa, em cima dela: as alavancas e a catapulta do castelo.

const Desenho: GDScript = preload("res://visual/desenho.gd")
const AMARELO: Color = Color("#ffd84d")

## Lugar -> texto.
var _textos: Dictionary[Vector2, String] = {}


func mostrar(textos: Dictionary[Vector2, String]) -> void:
	if textos == _textos:
		return
	_textos = textos
	queue_redraw()


func _draw() -> void:
	for lugar: Vector2 in _textos:
		Desenho.escrever(self, lugar, _textos[lugar], AMARELO, 1, Desenho.FONTE_PEQUENA)
