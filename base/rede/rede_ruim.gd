extends RefCounted
## Finge uma conexão ruim: segura as mensagens por um tempo e descarta algumas.

var _espera: float
var _perda: float
var _sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
var _relogio: float = 0.0
var _horas: Array[float] = []
var _entregas: Array[Callable] = []


## Atraso de ida e volta em ms: cada sentido leva metade. Perda em %, de 0 a 100.
func _init(atraso_ms: float, perda: float, semente: int) -> void:
	_espera = atraso_ms / 2000.0
	_perda = perda / 100.0
	_sorteio.seed = semente


## Chama "entrega" depois do atraso, ou nunca, se a mensagem se perder.
## Mensagens confiáveis nunca se perdem.
func atrasar(entrega: Callable, confiavel: bool) -> void:
	if not confiavel and _sorteio.randf() < _perda:
		return
	_horas.append(_relogio + _espera)
	_entregas.append(entrega)


func avancar(delta: float) -> void:
	_relogio += delta
	# A espera é igual para todas, então a ordem de chegada é a de envio.
	while not _horas.is_empty() and _horas[0] <= _relogio:
		_horas.pop_front()
		var entrega: Callable = _entregas.pop_front()
		entrega.call()


func esvaziar() -> void:
	_horas.clear()
	_entregas.clear()
