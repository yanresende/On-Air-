extends RefCounted
## Regras dos jogadores na sala. Roda sem abrir o jogo.

var posicoes: Dictionary[int, Vector2] = {}

var _velocidade: float
var _area: Rect2
var _entradas: Array[Vector2]


## "area" é onde o centro de um jogador pode estar.
func _init(velocidade: float, area: Rect2, entradas: Array[Vector2]) -> void:
	_velocidade = velocidade
	_area = area
	_entradas = entradas


## Coloca o jogador no ponto de entrada mais longe dos outros.
func adicionar(id: int) -> void:
	var melhor: Vector2 = _entradas[0]
	var maior_distancia: float = -1.0
	for entrada: Vector2 in _entradas:
		var distancia: float = INF
		for posicao: Vector2 in posicoes.values():
			distancia = minf(distancia, entrada.distance_to(posicao))
		if distancia > maior_distancia:
			maior_distancia = distancia
			melhor = entrada
	posicoes[id] = melhor


func remover(id: int) -> void:
	posicoes.erase(id)


## acoes[id] é a lista de direções que o jogador pediu para este passo. Costuma ter uma;
## tem mais quando mensagens atrasadas chegam juntas, e cada uma vale um passo de movimento.
func passo(delta: float, acoes: Dictionary[int, Array]) -> void:
	for id: int in acoes:
		for direcao: Vector2 in acoes[id]:
			mover(id, direcao, delta)


func mover(id: int, direcao: Vector2, delta: float) -> void:
	if not posicoes.has(id) or not direcao.is_finite():
		return
	var destino: Vector2 = posicoes[id] + direcao.limit_length(1.0) * _velocidade * delta
	posicoes[id] = destino.clamp(_area.position, _area.end)
