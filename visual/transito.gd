extends Node2D
## Os carros e ônibus da avenida, a passarela por cima deles, as setas na calçada para o que vem
## e as estrelinhas de quem foi pego. Formas simples até a arte chegar.

const Transito: GDScript = preload("res://base/sim/transito.gd")
const CONTORNO: Color = Color("#2b1e34")
const CORES: Array[Color] = [Color("#d9473b"), Color("#3b7dd9"), Color("#e8b83a")]
const COR_DO_ONIBUS: Color = Color("#f08a24")
const VIDRO: Color = Color("#bfe6ff")
const PNEU: Color = Color("#1b1b22")
const PISO_DA_PASSARELA: Color = Color("#9a8f86")
const CORRIMAO: Color = Color("#d6d0c8")
const AVISO: Color = Color("#ffd23f")
const ESTRELA: Color = Color("#fff36b")
## O meio da cabeça, a partir dos pés.
const ACIMA_DA_CABECA: Vector2 = Vector2(0, -44)

var _transito: Transito = null
var _tempo: float = 0.0
var _tontos: Array[Vector2] = []


## Sem avenida no mapa, "transito" é null. "tontos" é onde estão os pés de quem foi pego.
func mostrar(transito: Transito, tempo: float, tontos: Array[Vector2]) -> void:
	_transito = transito
	_tempo = tempo
	_tontos = tontos
	visible = transito != null
	queue_redraw()


func _draw() -> void:
	if _transito == null:
		return
	for veiculo: Transito.Veiculo in _transito.chegando(_tempo):
		if fmod(_tempo * 4.0, 1.0) < 0.6:
			_seta(veiculo)
	for veiculo: Transito.Veiculo in _transito.na_faixa(_tempo):
		var area: Rect2 = _transito.retangulo(veiculo, _tempo)
		_veiculo(Rect2(area.position.round(), area.size), veiculo)
	for area: Rect2 in _transito.seguros:
		draw_rect(area, CONTORNO)
		draw_rect(area.grow(-1.0), PISO_DA_PASSARELA)
		draw_rect(Rect2(area.position + Vector2(1, 1), Vector2(4, area.size.y - 2)), CORRIMAO)
		draw_rect(Rect2(Vector2(area.end.x - 5, area.position.y + 1), Vector2(4, area.size.y - 2)), CORRIMAO)
	for pes: Vector2 in _tontos:
		for i: int in 3:
			var angulo: float = _tempo * 6.0 + i * TAU / 3.0
			var lugar: Vector2 = (pes + ACIMA_DA_CABECA + Vector2(cos(angulo) * 10.0, sin(angulo) * 3.0)).round()
			draw_rect(Rect2(lugar - Vector2(2, 2), Vector2(4, 4)), CONTORNO)
			draw_rect(Rect2(lugar - Vector2(1, 1), Vector2(2, 2)), ESTRELA)


func _veiculo(area: Rect2, veiculo: Transito.Veiculo) -> void:
	var cor: Color = COR_DO_ONIBUS if veiculo.tipo == 1 else CORES[veiculo.cor]
	for x: float in [area.position.x + 14.0, area.end.x - 22.0]:
		draw_rect(Rect2(x, area.end.y - 6.0, 10, 8), PNEU)
	draw_rect(area, CONTORNO)
	draw_rect(area.grow(-1.0), cor)
	# Janelas: muitas no ônibus, o para-brisa na frente do carro.
	var frente: float = 1.0 if _transito.sentidos[veiculo.faixa] > 0.0 else -1.0
	if veiculo.tipo == 1:
		var x: float = area.position.x + 8.0
		while x < area.end.x - 18.0:
			draw_rect(Rect2(x, area.position.y + 6.0, 14, 12), VIDRO)
			x += 20.0
	else:
		var vidro: float = area.end.x - 34.0 if frente > 0.0 else area.position.x + 10.0
		draw_rect(Rect2(vidro, area.position.y + 6.0, 24, 14), VIDRO)


func _seta(veiculo: Transito.Veiculo) -> void:
	var faixa: Rect2 = _transito.faixas[veiculo.faixa]
	var direita: bool = _transito.sentidos[veiculo.faixa] > 0.0
	var ponta: Vector2 = Vector2(faixa.position.x + 34.0 if direita else faixa.end.x - 34.0, faixa.get_center().y)
	var lado: float = 1.0 if direita else -1.0
	var pontos: PackedVector2Array = [ponta, ponta + Vector2(-lado * 14.0, -9.0), ponta + Vector2(-lado * 14.0, 9.0)]
	draw_colored_polygon(pontos, AVISO)
	draw_polyline(pontos + PackedVector2Array([ponta]), CONTORNO, 1.0)
