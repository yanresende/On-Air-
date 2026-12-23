extends Node2D
## O bicho do mapa, se houver um. O que ele leva é desenhado por objetos.gd.

const DESENHO: Texture2D = preload("res://arte/mapas/sprites/praia/caranguejo.png")
const SOMBRA: Color = Color(0.17, 0.12, 0.2, 0.35)


func _draw() -> void:
	draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 0.3))
	draw_circle(Vector2.ZERO, 18.0, SOMBRA)
	draw_set_transform(Vector2.ZERO)
	draw_texture(DESENHO, Vector2(-DESENHO.get_width() / 2.0, -DESENHO.get_height()).round())
