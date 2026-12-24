extends Node2D
## O bicho do mapa, se houver um. O que ele leva é desenhado por objetos.gd.

const SOMBRA: Color = Color(0.17, 0.12, 0.2, 0.35)

## O do caranguejo da Praia, ou o que as regras do bicho do mapa dizem em "sprite".
var desenho: Texture2D = preload("res://arte/mapas/sprites/praia/caranguejo.png"):
	set(novo):
		desenho = novo
		queue_redraw()


func _draw() -> void:
	draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 18.0, SOMBRA)
	draw_set_transform(Vector2.ZERO)
	draw_texture(desenho, Vector2(-desenho.get_width() / 2.0, -desenho.get_height()).round())
