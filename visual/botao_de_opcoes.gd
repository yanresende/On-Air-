extends Button
## O botão do canto: a tecla em uma caixinha e, ao lado, o que ela faz.

const Desenho: GDScript = preload("res://visual/desenho.gd")
const ROTULO: String = "OPÇÕES"
const CONTORNO: Color = Color("#2b1e34")

var tecla: String = "":
	set(valor):
		tecla = valor.to_upper()
		queue_redraw()


func _draw() -> void:
	var caixa: Rect2 = Rect2(5, 5, Desenho.largura_pequena(tecla) + 8.0, 13)
	draw_rect(caixa, CONTORNO)
	draw_rect(caixa.grow_individual(-1, -1, -1, -2), Color.WHITE)
	var letra: Font = Desenho.FONTE_PEQUENA
	draw_string(letra, caixa.position + Vector2(4, 9), tecla, HORIZONTAL_ALIGNMENT_LEFT, -1, Desenho.TAMANHO_DA_FONTE, CONTORNO)
	var livre: float = size.x - 5.0 - caixa.end.x
	draw_string(letra, Vector2(caixa.end.x + roundf((livre - Desenho.largura_pequena(ROTULO)) / 2.0), 14), ROTULO,
			HORIZONTAL_ALIGNMENT_LEFT, -1, Desenho.TAMANHO_DA_FONTE, CONTORNO)
