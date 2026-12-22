extends Node2D
## Desenha cada objeto como um losango: no chão, ou acima de quem o segura.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const COR: Color = Color(1.0, 0.85, 0.2)
const RAIO: float = 18.0
const NA_MAO: Vector2 = Vector2(0, -40)

var _objetos: Dictionary[int, Mundo.Objeto] = {}
var _jogadores: Dictionary[int, Vector2] = {}
var _destaque: int = Mundo.NENHUM


## "destaque" é o objeto que o jogador pegaria agora: ganha um contorno branco.
func mostrar(objetos: Dictionary[int, Mundo.Objeto], jogadores: Dictionary[int, Vector2], destaque: int) -> void:
	_objetos = objetos
	_jogadores = jogadores
	_destaque = destaque
	queue_redraw()


func _draw() -> void:
	for id: int in _objetos:
		var objeto: Mundo.Objeto = _objetos[id]
		var centro: Vector2 = objeto.posicao
		if _jogadores.has(objeto.dono):
			centro = _jogadores[objeto.dono] + NA_MAO
		if id == _destaque:
			_losango(centro, RAIO + 5.0, Color.WHITE)
		_losango(centro, RAIO, COR)


func _losango(centro: Vector2, raio: float, cor: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		centro + Vector2(0, -raio), centro + Vector2(raio, 0),
		centro + Vector2(0, raio), centro + Vector2(-raio, 0),
	]), cor)
