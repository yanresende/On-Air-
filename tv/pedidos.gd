extends RefCounted
## Os pedidos do chefão: cada marca tem um cliente, e o prazo é a câmera chegar.
## Só o anfitrião tem esta regra. Ela não sabe de rede nem de mundo: quem a usa conta o que está
## em cada marca, onde a câmera está e para onde vai, e ela diz o que o cliente quer.
## As regras estão em arte/cafeteria/CAFETERIA.md.

enum Estado {
	## Se a câmera está nela, a audiência não sobe nem cai.
	SEM_PEDIDO,
	## Só o diretor sabe o quê. A câmera só chega depois do prazo.
	ABERTO,
	## O item certo está na marca.
	SERVIDO,
	## A câmera chegou com o item certo. Quando ela sai, o cliente come.
	MOSTRADO,
}

const NENHUM: int = 0
## Quantos pedidos abertos podem ser do mesmo item.
const IGUAIS_NO_MAXIMO: int = 2

var _sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
var _cardapio: Array[int] = []
var _abertos: int
var _prazo: float
var _novo_apos: float
## Marca -> Estado.
var estados: Dictionary[int, int] = {}
## Marca -> o item pedido, ou NENHUM.
var pedidos: Dictionary[int, int] = {}
## Marca -> o segundo item, que só o crítico pede, ou NENHUM.
var segundos: Dictionary[int, int] = {}
## A marca do crítico neste ato, ou NENHUM, e o que ele come junto com a bebida.
var _critico: int = NENHUM
var _comida: int = NENHUM
var _ultimo: Dictionary[int, int] = {}
## Marca -> quando o pedido abriu.
var _aberto_em: Dictionary[int, float] = {}
## Marca -> a partir de quando ela recebe outro pedido.
var _novo_em: Dictionary[int, float] = {}


## "abertos" é quantos pedidos podem esperar a câmera ao mesmo tempo. "prazo" é quanto ela espera
## antes de chegar a um pedido novo. "novo_apos" é a pausa entre o cliente comer e pedir de novo.
func _init(marcas: Array[int], cardapio: Array[int], abertos: int, prazo: float, novo_apos: float, semente: int) -> void:
	_cardapio = cardapio.duplicate()
	_abertos = abertos
	_prazo = prazo
	_novo_apos = novo_apos
	_sorteio.seed = semente
	for marca: int in marcas:
		estados[marca] = Estado.SEM_PEDIDO
		pedidos[marca] = NENHUM
		segundos[marca] = NENHUM
		_ultimo[marca] = NENHUM
		_novo_em[marca] = 0.0


## Outro ato: o que se pede e quantos esperam a câmera. Os pedidos que já estão abertos continuam.
## Com "critico", o próximo pedido dessa marca é uma bebida e "comida", juntas.
func mudar_ato(cardapio: Array[int], abertos: int, critico: int = NENHUM, comida: int = NENHUM) -> void:
	_cardapio = cardapio.duplicate()
	_abertos = abertos
	_critico = critico
	_comida = comida


## Abre pedidos até o limite e devolve as marcas que abriram. "proibidas" são as marcas em que a
## câmera está e para onde ela vai: um pedido aberto ali não teria prazo.
func abrir(tempo: float, proibidas: Array[int]) -> Array[int]:
	var abertas: Array[int] = []
	while esperando() < _abertos:
		var livres: Array[int] = estados.keys().filter(func(marca: int) -> bool:
			return estados[marca] == Estado.SEM_PEDIDO and _novo_em[marca] <= tempo and marca not in proibidas)
		if livres.is_empty():
			break
		var marca: int = livres[_sorteio.randi_range(0, livres.size() - 1)]
		var item: int = _sortear_item(marca)
		estados[marca] = Estado.ABERTO
		pedidos[marca] = item
		segundos[marca] = _comida if marca == _critico else NENHUM
		_ultimo[marca] = item
		_aberto_em[marca] = tempo
		abertas.append(marca)
	return abertas


## Confere o que está em cada marca: marca -> os itens em cima do móvel. Servir e tirar da marca mudam
## o estado. O pedido do crítico só vale com os dois itens.
func conferir(no_palco: Dictionary[int, Array]) -> void:
	for marca: int in estados:
		var ali: Array = no_palco.get(marca, [])
		var certo: bool = (pedidos[marca] != NENHUM and pedidos[marca] in ali
				and (segundos[marca] == NENHUM or segundos[marca] in ali))
		if estados[marca] == Estado.ABERTO and certo:
			estados[marca] = Estado.SERVIDO
		elif estados[marca] in [Estado.SERVIDO, Estado.MOSTRADO] and not certo:
			estados[marca] = Estado.ABERTO


## A câmera parou na marca. Com o item certo, ele foi mostrado.
func camera_chegou(marca: int) -> void:
	if estados.get(marca) == Estado.SERVIDO:
		estados[marca] = Estado.MOSTRADO


## A câmera saiu da marca. Devolve o item que o cliente comeu, ou NENHUM. Quem chama tira o item do palco.
func camera_saiu(marca: int, tempo: float) -> int:
	if estados.get(marca) != Estado.MOSTRADO:
		return NENHUM
	var comido: int = pedidos[marca]
	estados[marca] = Estado.SEM_PEDIDO
	pedidos[marca] = NENHUM
	segundos[marca] = NENHUM
	_novo_em[marca] = tempo + _novo_apos
	return comido


## A partir de quando a câmera pode chegar à marca sem furar o prazo de um pedido, aberto ou que
## ainda vai abrir. Uma marca sem pedido à vista está sempre livre.
func liberada_em(marca: int, tempo: float) -> float:
	match estados[marca]:
		Estado.ABERTO, Estado.SERVIDO:
			return _aberto_em[marca] + _prazo
		Estado.SEM_PEDIDO:
			return _novo_em[marca] + _prazo if _novo_em[marca] > tempo else 0.0
	return 0.0


## Quantos pedidos esperam a câmera.
func esperando() -> int:
	return estados.values().filter(func(estado: int) -> bool: return estado in [Estado.ABERTO, Estado.SERVIDO]).size()


func _sortear_item(marca: int) -> int:
	var cardapio: Array[int] = _cardapio
	if marca == _critico:
		# A comida dele já vem junto: o sorteio é só da bebida.
		cardapio = _cardapio.filter(func(item: int) -> bool: return item != _comida)
	var opcoes: Array[int] = cardapio.filter(func(item: int) -> bool:
		return item != _ultimo[marca] and _abertos_de(item) < IGUAIS_NO_MAXIMO)
	if opcoes.is_empty():
		opcoes = cardapio.filter(func(item: int) -> bool: return item != _ultimo[marca])
	if opcoes.is_empty():
		opcoes = cardapio
	return opcoes[_sorteio.randi_range(0, opcoes.size() - 1)]


func _abertos_de(item: int) -> int:
	return pedidos.keys().filter(func(marca: int) -> bool:
		return pedidos[marca] == item and estados[marca] in [Estado.ABERTO, Estado.SERVIDO]).size()
