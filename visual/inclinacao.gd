extends Node2D
## O convés que balança: setas no chão apontando para o lado baixo. No aviso, piscam paradas;
## inclinado, andam para o lado em que tudo escorrega.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Inclinacao: GDScript = preload("res://base/sim/inclinacao.gd")
const COR_DO_AVISO: Color = Color("#ffd23f", 0.55)
const COR_INCLINADO: Color = Color("#ffffff", 0.5)
const CONTORNO: Color = Color("#2b1e34", 0.35)
const ENTRE_SETAS: Vector2 = Vector2(96, 72)
const TAMANHO: Vector2 = Vector2(10, 12)
const VELOCIDADE: float = 60.0
const PISCADAS_POR_SEGUNDO: float = 3.0

var _conves: Inclinacao = null
var _tempo: float = 0.0


## Sem convés no mapa, "conves" é null.
func mostrar(conves: Inclinacao, tempo: float) -> void:
	_conves = conves
	_tempo = tempo
	visible = conves != null and conves.estado != Passagem.Estado.ABERTA
	if visible:
		queue_redraw()


func _draw() -> void:
	if _conves == null:
		return
	var lado: float = _conves.lado()
	var inclinado: bool = _conves.estado == Passagem.Estado.FECHADA
	if not inclinado and fmod(_tempo * PISCADAS_POR_SEGUNDO, 1.0) > 0.6:
		return
	var desvio: float = fposmod(_tempo * VELOCIDADE * lado, ENTRE_SETAS.x) if inclinado else 0.0
	var chao: Rect2 = _conves.chao
	var y: float = chao.position.y + ENTRE_SETAS.y * 2.5
	var linha: int = 0
	while y < chao.end.y - 20.0:
		var x: float = chao.position.x + desvio + (ENTRE_SETAS.x / 2.0 if linha % 2 == 1 else 0.0)
		while x < chao.end.x:
			_seta(Vector2(roundf(x), roundf(y)), lado, COR_INCLINADO if inclinado else COR_DO_AVISO)
			x += ENTRE_SETAS.x
		y += ENTRE_SETAS.y
		linha += 1


func _seta(ponta: Vector2, lado: float, cor: Color) -> void:
	var pontos: PackedVector2Array = [ponta, ponta + Vector2(-lado * TAMANHO.x, -TAMANHO.y / 2.0),
			ponta + Vector2(-lado * TAMANHO.x, TAMANHO.y / 2.0)]
	draw_colored_polygon(pontos, cor)
	draw_polyline(pontos + PackedVector2Array([ponta]), CONTORNO, 1.0)
