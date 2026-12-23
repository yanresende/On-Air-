extends "res://visual/desenho.gd"
## Quem foi embora com o trem: onde estava, de que cor é e quando volta.

const Cores: GDScript = preload("res://dados/jogadores.gd")
const ALTURA: float = 15.0

## [lugar, vaga] de cada um.
var _quem: Array[Array] = []
var _falta: float = 0.0


func mostrar(quem: Array[Array], falta: float) -> void:
	if quem.is_empty() and _quem.is_empty():
		return
	_quem = quem
	_falta = falta
	queue_redraw()


func _draw() -> void:
	var y: float = 0.0
	for pessoa: Array in _quem:
		var dados: Dictionary = Cores.da_vaga(pessoa[1])
		var texto: String = "%s NO TREM  %d" % [(dados["nome"] as String).to_upper(), ceili(_falta)]
		var area: Rect2 = Rect2(0, 0, _largura(texto) + 14.0, ALTURA)
		# Duas pessoas na mesma porta não podem se cobrir.
		area.position = Vector2(roundf(pessoa[0].x - area.size.x / 2.0), roundf(pessoa[0].y - ALTURA / 2.0) + y)
		y += ALTURA + 1.0
		_caixa(area, CONTORNO)
		_caixa(area.grow(-1.0), dados["cor"])
		_letras(area.position + Vector2(7, 4), texto, CONTORNO)
