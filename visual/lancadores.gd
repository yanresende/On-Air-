extends Node2D
## Os canhões com as redes de pouso e os escorregadores do circo, e as estrelinhas de quem caiu.
## Formas simples até a arte chegar.

const Lancador: GDScript = preload("res://base/sim/lancador.gd")
const CONTORNO: Color = Color("#2b1e34")
const CANHAO: Color = Color("#3a3f58")
const BOCA: Color = Color("#d9473b")
const RODA: Color = Color("#8a5a2b")
const REDE: Color = Color("#f2efe6")
const FUNDO_DA_REDE: Color = Color("#c9332b")
const ESCORREGADOR: Color = Color("#ffd23f")
const ESTRELA: Color = Color("#fff36b")
const TAMANHO_DA_REDE: Vector2 = Vector2(64, 32)
const LARGURA_DO_ESCORREGADOR: float = 28.0
const ACIMA_DA_CABECA: Vector2 = Vector2(0, -44)

var _lancadores: Array[Lancador] = []
var _tontos: Array[Vector2] = []
var _tempo: float = 0.0


func mostrar(lancadores: Array[Lancador], tontos: Array[Vector2]) -> void:
	_lancadores = lancadores
	_tontos = tontos
	_tempo += get_process_delta_time()
	visible = not lancadores.is_empty()
	queue_redraw()


func _draw() -> void:
	for lancador: Lancador in _lancadores:
		if lancador.derruba:
			_rede(lancador.destino)
			_canhao(lancador.zona)
		else:
			_escorregador(lancador.zona.get_center(), lancador.destino)
	for pes: Vector2 in _tontos:
		for i: int in 3:
			var angulo: float = _tempo * 6.0 + i * TAU / 3.0
			var lugar: Vector2 = (pes + ACIMA_DA_CABECA + Vector2(cos(angulo) * 10.0, sin(angulo) * 3.0)).round()
			draw_rect(Rect2(lugar - Vector2(2, 2), Vector2(4, 4)), CONTORNO)
			draw_rect(Rect2(lugar - Vector2(1, 1), Vector2(2, 2)), ESTRELA)


func _canhao(zona: Rect2) -> void:
	var meio: float = zona.get_center().x
	# O cano aponta para cima, sobre duas rodas.
	var cano: Rect2 = Rect2(meio - 12.0, zona.position.y, 24, zona.size.y - 10.0)
	draw_rect(cano, CONTORNO)
	draw_rect(cano.grow(-1.0), CANHAO)
	draw_rect(Rect2(cano.position.x + 1.0, cano.position.y + 1.0, cano.size.x - 2.0, 6), BOCA)
	for x: float in [zona.position.x + 8.0, zona.end.x - 8.0]:
		draw_circle(Vector2(x, zona.end.y - 8.0), 8.0, CONTORNO)
		draw_circle(Vector2(x, zona.end.y - 8.0), 6.0, RODA)


func _rede(centro: Vector2) -> void:
	var area: Rect2 = Rect2(centro - TAMANHO_DA_REDE / 2.0, TAMANHO_DA_REDE)
	draw_rect(area, CONTORNO)
	draw_rect(area.grow(-1.0), FUNDO_DA_REDE)
	var x: float = area.position.x + 4.0
	while x < area.end.x:
		draw_line(Vector2(x, area.position.y + 2.0), Vector2(x, area.end.y - 2.0), REDE)
		x += 8.0
	var y: float = area.position.y + 4.0
	while y < area.end.y:
		draw_line(Vector2(area.position.x + 2.0, y), Vector2(area.end.x - 2.0, y), REDE)
		y += 8.0


func _escorregador(de: Vector2, para: Vector2) -> void:
	var lado: Vector2 = (para - de).orthogonal().normalized() * LARGURA_DO_ESCORREGADOR / 2.0
	var pontos: PackedVector2Array = [de + lado, para + lado, para - lado, de - lado]
	draw_colored_polygon(pontos, ESCORREGADOR)
	draw_polyline(pontos + PackedVector2Array([pontos[0]]), CONTORNO, 2.0)
	# Faixas que mostram para que lado desce.
	for parte: float in [0.25, 0.5, 0.75]:
		var meio: Vector2 = de.lerp(para, parte)
		var frente: Vector2 = (para - de).normalized() * 6.0
		draw_polyline([meio + lado * 0.7 - frente, meio + frente, meio - lado * 0.7 - frente], CONTORNO, 2.0)
