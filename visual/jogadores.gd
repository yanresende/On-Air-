extends Node2D
## Desenha cada jogador como um quadrado. O desta tela tem borda branca,
## e quem está no quadro da câmera ganha uma moldura vermelha.

const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const COR_DO_ANFITRIAO: Color = Color(1.0, 0.55, 0.15)
const COR_DO_CONVIDADO: Color = Color(0.2, 0.85, 0.9)
const COR_NO_QUADRO: Color = Color(1.0, 0.2, 0.2)
const ANFITRIAO: int = 1

var _posicoes: Dictionary[int, Vector2] = {}
var _meu_id: int = 0
var _no_quadro: Array[int] = []


func mostrar(posicoes: Dictionary[int, Vector2], meu_id: int, no_quadro: Array[int]) -> void:
	_no_quadro = no_quadro
	_posicoes = posicoes
	_meu_id = meu_id
	queue_redraw()


func _draw() -> void:
	var tamanho: Vector2 = Vector2.ONE * Ajustes.TAMANHO_DO_JOGADOR
	for id: int in _posicoes:
		var quadrado: Rect2 = Rect2(_posicoes[id] - tamanho / 2.0, tamanho)
		if id in _no_quadro:
			draw_rect(quadrado.grow(9.0), COR_NO_QUADRO)
		draw_rect(quadrado, COR_DO_ANFITRIAO if id == ANFITRIAO else COR_DO_CONVIDADO)
		if id == _meu_id:
			draw_rect(quadrado.grow(-2.0), Color.WHITE, false, 4.0)
