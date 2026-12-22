extends Node2D
## Desenha cada jogador como um quadrado. O desta tela tem borda branca.

const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const COR_DO_ANFITRIAO: Color = Color(1.0, 0.55, 0.15)
const COR_DO_CONVIDADO: Color = Color(0.2, 0.85, 0.9)
const ANFITRIAO: int = 1

var _posicoes: Dictionary[int, Vector2] = {}
var _meu_id: int = 0


func mostrar(posicoes: Dictionary[int, Vector2], meu_id: int) -> void:
	_posicoes = posicoes
	_meu_id = meu_id
	queue_redraw()


func _draw() -> void:
	var tamanho: Vector2 = Vector2.ONE * Ajustes.TAMANHO_DO_JOGADOR
	for id: int in _posicoes:
		var quadrado: Rect2 = Rect2(_posicoes[id] - tamanho / 2.0, tamanho)
		draw_rect(quadrado, COR_DO_ANFITRIAO if id == ANFITRIAO else COR_DO_CONVIDADO)
		if id == _meu_id:
			draw_rect(quadrado.grow(-2.0), Color.WHITE, false, 4.0)
