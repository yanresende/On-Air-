extends Node2D
## Os portais da estação: cada par tem uma cor. No aviso, piscam entre a cor de agora e a do próximo
## par; trocando, ficam apagados. Formas simples até a arte chegar.

const Portais: GDScript = preload("res://base/sim/portais.gd")
const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const CONTORNO: Color = Color("#2b1e34")
const APAGADO: Color = Color("#5a5a6e")
## Uma cor para cada par da combinação, na ordem dela.
const CORES: Array[Color] = [Color("#3fa7ff"), Color("#ff9a2e"), Color("#5ad65a"), Color("#c46bff")]
const PISCA_POR_SEGUNDO: float = 3.0

var _portais: Portais = null
var _tempo: float = 0.0


## Sem portais no mapa, "portais" é null.
func mostrar(portais: Portais, tempo: float) -> void:
	_portais = portais
	_tempo = tempo
	visible = portais != null
	queue_redraw()


func _draw() -> void:
	if _portais == null:
		return
	var avisando: bool = _portais.estado == Passagem.Estado.AVISANDO
	var proxima: bool = avisando and fmod(_tempo * PISCA_POR_SEGUNDO, 1.0) < 0.5
	for i: int in _portais.portais.size():
		var area: Rect2 = _portais.portais[i]
		var cor: Color = APAGADO
		if _portais.ligados():
			cor = _cor_do_par(i, _portais.voltas + (1 if proxima else 0))
		draw_rect(area, CONTORNO)
		draw_rect(area.grow(-2.0), cor.darkened(0.45))
		draw_rect(area.grow(-6.0), cor)
		if _portais.ligados():
			# Um brilho que gira no meio.
			var centro: Vector2 = area.get_center()
			var angulo: float = _tempo * 4.0 + i
			draw_rect(Rect2(centro + Vector2(cos(angulo), sin(angulo)) * 8.0 - Vector2(2, 2), Vector2(4, 4)), Color.WHITE)


func _cor_do_par(portal: int, volta: int) -> Color:
	var combinacao: Array = _portais.combinacoes[volta % _portais.combinacoes.size()]
	for indice: int in combinacao.size():
		if portal in combinacao[indice]:
			return CORES[indice % CORES.size()]
	return APAGADO
