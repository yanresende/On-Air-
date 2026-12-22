extends RefCounted
## Regras dos jogadores e dos objetos na sala. Roda sem abrir o jogo.

## Um objeto foi pego ou solto.
signal objeto_mudou(id: int)

enum Tipo { PEGAR, SOLTAR }

## No lugar do id de um jogador ou de um objeto.
const NENHUM: int = 0


class Objeto:
	## Onde está no chão. Com dono, é onde foi pego.
	var posicao: Vector2
	var dono: int = NENHUM


class Pedido:
	var tipo: Tipo
	var objeto: int

	func _init(novo_tipo: Tipo, novo_objeto: int) -> void:
		tipo = novo_tipo
		objeto = novo_objeto


var posicoes: Dictionary[int, Vector2] = {}
var objetos: Dictionary[int, Objeto] = {}

var _velocidade: float
var _alcance: float
var _area: Rect2
var _entradas: Array[Vector2]


## "area" é onde o centro de um jogador pode estar.
func _init(velocidade: float, alcance: float, area: Rect2, entradas: Array[Vector2]) -> void:
	_velocidade = velocidade
	_alcance = alcance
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


## O que o jogador segurava cai onde ele estava, para nenhum objeto sumir.
func remover(id: int) -> void:
	soltar(id, objeto_na_mao(id))
	posicoes.erase(id)


func adicionar_objeto(id: int, posicao: Vector2) -> void:
	objetos[id] = Objeto.new()
	objetos[id].posicao = posicao


## acoes[id] é a lista do que o jogador pediu para este passo, em ordem: direções (Vector2)
## e pedidos (Pedido). Costuma ter uma direção; tem mais quando mensagens atrasadas chegam
## juntas, e cada uma vale um passo de movimento.
## Entre jogadores, vale a ordem em que aparecem em "acoes".
func passo(delta: float, acoes: Dictionary[int, Array]) -> void:
	for id: int in acoes:
		for acao: Variant in acoes[id]:
			if acao is Vector2:
				mover(id, acao, delta)
			elif acao is Pedido:
				atender(id, acao)


func atender(jogador: int, pedido: Pedido) -> void:
	match pedido.tipo:
		Tipo.PEGAR:
			pegar(jogador, pedido.objeto)
		Tipo.SOLTAR:
			soltar(jogador, pedido.objeto)


## Não faz nada se o jogador está longe, com a mão ocupada, ou se o objeto tem dono.
func pegar(jogador: int, id_objeto: int) -> void:
	if not posicoes.has(jogador) or objeto_na_mao(jogador) != NENHUM or not _alcanca(jogador, id_objeto):
		return
	objetos[id_objeto].dono = jogador
	objeto_mudou.emit(id_objeto)


func soltar(jogador: int, id_objeto: int) -> void:
	if id_objeto == NENHUM or objeto_na_mao(jogador) != id_objeto:
		return
	objetos[id_objeto].dono = NENHUM
	objetos[id_objeto].posicao = posicoes[jogador]
	objeto_mudou.emit(id_objeto)


func objeto_na_mao(jogador: int) -> int:
	for id: int in objetos:
		if objetos[id].dono == jogador:
			return id
	return NENHUM


## O objeto livre mais próximo que o jogador consegue pegar agora, ou NENHUM.
func objeto_ao_alcance(jogador: int) -> int:
	if not posicoes.has(jogador) or objeto_na_mao(jogador) != NENHUM:
		return NENHUM
	var melhor: int = NENHUM
	for id: int in objetos:
		if _alcanca(jogador, id) and (melhor == NENHUM
				or _distancia(jogador, id) < _distancia(jogador, melhor)):
			melhor = id
	return melhor


func mover(id: int, direcao: Vector2, delta: float) -> void:
	if not posicoes.has(id) or not direcao.is_finite():
		return
	var destino: Vector2 = posicoes[id] + direcao.limit_length(1.0) * _velocidade * delta
	posicoes[id] = destino.clamp(_area.position, _area.end)


func _alcanca(jogador: int, id_objeto: int) -> bool:
	return (objetos.has(id_objeto) and objetos[id_objeto].dono == NENHUM
			and _distancia(jogador, id_objeto) <= _alcance)


func _distancia(jogador: int, id_objeto: int) -> float:
	return posicoes[jogador].distance_to(objetos[id_objeto].posicao)
