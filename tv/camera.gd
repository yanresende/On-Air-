extends RefCounted
## A câmera do programa: fica parada em uma marca e desliza até outra.
## O anfitrião decide cada trajeto um pouco antes de ele começar e o envia aos outros.
## Um corte é um trajeto de uma marca até ela mesma.
## Todos calculam a posição pelo mesmo relógio, então a câmera aparece igual nas telas.

## [marca de origem, marca de destino, início, duração], com tempos em segundos.
signal trajeto_decidido(trajeto: Array)

const DURACAO_DO_CORTE: float = 0.001
## Quanto a câmera que espera o prazo demora para olhar de novo se alguma marca ficou livre.
const ESPERA_POR_MARCA_LIVRE: float = 0.25

var _marcas: Dictionary[int, Vector2]
var _quadro: Vector2
var _marca_inicial: int
var _trajeto: Array = []
# Só em quem dirige.
var _sorteio: RandomNumberGenerator
## As marcas entre as quais ela passeia.
var _opcoes: Array[int] = []
var _velocidade: float
var _parada_minima: float
var _parada_maxima: float
var _antecedencia: float
var _proxima_saida: float = -1.0
var _proxima_marca: int = 0
## Marca -> a partir de quando ela pode chegar lá.
var _livre_em: Dictionary[int, float] = {}
## Se nenhuma marca está livre, fica onde está em vez de ir à que espera há mais. No chefão, o prazo
## de um pedido nunca é furado.
var espera_o_prazo: bool = false
## Uma marca a que ela volta depois de, no máximo, "_paradas_no_maximo" paradas em outras, se não
## furar o prazo dela. Zero se nenhuma. É a do crítico, no chefão.
var _preferida: int = 0
var _paradas_no_maximo: int = 0
var _paradas_sem_ela: int = 0


func _init(marcas: Dictionary[int, Vector2], quadro: Vector2, marca_inicial: int) -> void:
	_marcas = marcas
	_quadro = quadro
	_marca_inicial = marca_inicial
	_opcoes = marcas.keys()


## Faz esta câmera escolher os trajetos. "antecedencia" deve ser menor que "parada_minima".
func dirigir(semente: int, velocidade: float, parada_minima: float, parada_maxima: float,
		antecedencia: float) -> void:
	_sorteio = RandomNumberGenerator.new()
	_sorteio.seed = semente
	_velocidade = velocidade
	_parada_minima = parada_minima
	_parada_maxima = parada_maxima
	_antecedencia = antecedencia


## Só em quem dirige. Vale para o que ainda não foi decidido, então vem antes de um corte.
func mudar_ritmo(velocidade: float, parada_minima: float, parada_maxima: float) -> void:
	_velocidade = velocidade
	_parada_minima = parada_minima
	_parada_maxima = parada_maxima


## Só em quem dirige: volta a "marca" depois de, no máximo, "paradas" paradas em outras. Zero desliga.
func preferir(marca: int, paradas: int) -> void:
	_preferida = marca
	_paradas_no_maximo = paradas
	_paradas_sem_ela = 0


## As mesmas marcas em outros lugares. O trajeto continua valendo.
func mover_marcas(marcas: Dictionary[int, Vector2]) -> void:
	_marcas = marcas


## O programa mudou de prédio. A câmera volta à marca inicial, até o próximo corte.
func mudar_marcas(marcas: Dictionary[int, Vector2]) -> void:
	_marcas = marcas
	_opcoes = marcas.keys()
	_trajeto = []


## Não faz nada em quem só recebe os trajetos.
func passo(tempo: float) -> void:
	if _sorteio == null:
		return
	if _proxima_saida < 0.0:
		_proxima_saida = tempo + _sortear_parada()
		_proxima_marca = _sortear_marca()
	elif _proxima_marca == _marca_atual() and (_trajeto.is_empty() or tempo >= _trajeto[2] + _trajeto[3]):
		_proxima_marca = _sortear_marca()
	if tempo < _proxima_saida - _antecedencia:
		return
	var origem: int = _marca_atual()
	if _proxima_marca == origem:
		# Esperando uma marca ficar livre: tenta de novo daqui a pouco, sem trajeto.
		_proxima_saida = tempo + _antecedencia + ESPERA_POR_MARCA_LIVRE
		return
	var duracao: float = _marcas[origem].distance_to(_marcas[_proxima_marca]) / _velocidade
	_trajeto = [origem, _proxima_marca, _proxima_saida, duracao]
	_paradas_sem_ela = 0 if _proxima_marca == _preferida else _paradas_sem_ela + 1
	_proxima_saida += duracao + _sortear_parada()
	trajeto_decidido.emit(_trajeto)


## Só em quem dirige: pula na hora para "marca" e passa a passear só entre "opcoes".
func cortar(tempo: float, marca: int, opcoes: Array[int]) -> void:
	_opcoes = opcoes
	_livre_em.clear()
	_trajeto = [marca, marca, tempo, DURACAO_DO_CORTE]
	_proxima_saida = tempo + _sortear_parada()
	_proxima_marca = _sortear_marca()
	trajeto_decidido.emit(_trajeto)


## Só em quem dirige: a câmera não chega a "marca" antes de "ate". Vale até o próximo corte.
func evitar(marca: int, ate: float) -> void:
	_livre_em[marca] = ate
	# Se ela já ia para lá, mas o trajeto ainda não foi decidido, escolhe de novo.
	if (_sorteio != null and marca == _proxima_marca and marca != _marca_atual()
			and _proxima_saida + _marcas[_marca_atual()].distance_to(_marcas[marca]) / _velocidade < ate):
		_proxima_marca = _sortear_marca()


## Segredo do diretor. Escolhida quando a câmera chega a uma marca, e vale até ela
## chegar à seguinte. Zero em quem não dirige a câmera.
func proxima_marca() -> int:
	return _proxima_marca


## Um trajeto enviado pelo anfitrião.
func receber(trajeto: Array) -> void:
	if (trajeto.size() == 4 and trajeto[0] is int and trajeto[1] is int
			and trajeto[2] is float and trajeto[3] is float
			and _marcas.has(trajeto[0]) and _marcas.has(trajeto[1])
			and is_finite(trajeto[2]) and is_finite(trajeto[3]) and trajeto[3] > 0.0):
		_trajeto = trajeto


## Para quem entra no meio. Vazio se a câmera ainda não saiu da primeira marca.
func trajeto_atual() -> Array:
	return _trajeto


## O que a câmera mostra: um retângulo, em pixels do estúdio.
func quadro(tempo: float) -> Rect2:
	var centro: Vector2 = _marcas[_marca_inicial]
	if not _trajeto.is_empty():
		var parte: float = clampf((tempo - _trajeto[2]) / _trajeto[3], 0.0, 1.0)
		centro = _marcas[_trajeto[0]].lerp(_marcas[_trajeto[1]], smoothstep(0.0, 1.0, parte))
	return Rect2(centro - _quadro / 2.0, _quadro)


## A marca em que a câmera está parada, ou zero se está a caminho de outra.
func marca_parada(tempo: float) -> int:
	if _trajeto.is_empty():
		return _marca_inicial
	if tempo <= _trajeto[2]:
		return _trajeto[0]
	return _trajeto[1] if tempo >= _trajeto[2] + _trajeto[3] else 0


## Quem tem qualquer parte do corpo dentro do quadro. "corpo" é a partir da posição do jogador.
func jogadores_no_quadro(tempo: float, posicoes: Dictionary[int, Vector2], corpo: Rect2) -> Array[int]:
	var ids: Array[int] = []
	var area: Rect2 = quadro(tempo)
	for id: int in posicoes:
		if area.intersects(Rect2(posicoes[id] + corpo.position, corpo.size)):
			ids.append(id)
	return ids


## Onde a câmera está ou, se já tem um trajeto, onde ele termina.
func _marca_atual() -> int:
	return _marca_inicial if _trajeto.is_empty() else _trajeto[1]


func _sortear_marca() -> int:
	var opcoes: Array[int] = _opcoes.duplicate()
	opcoes.erase(_marca_atual())
	var livres: Array[int] = opcoes.filter(func(marca: int) -> bool:
		var chegada: float = _proxima_saida + _marcas[_marca_atual()].distance_to(_marcas[marca]) / _velocidade
		return chegada >= _livre_em.get(marca, 0.0))
	if _preferida in livres and _paradas_sem_ela >= _paradas_no_maximo:
		return _preferida
	if not livres.is_empty():
		opcoes = livres
	elif espera_o_prazo:
		return _marca_atual()
	elif not opcoes.is_empty():
		# Todas pediram tempo: vai à que está esperando há mais.
		opcoes.sort_custom(func(a: int, b: int) -> bool: return _livre_em.get(a, 0.0) < _livre_em.get(b, 0.0))
		return opcoes[0]
	return opcoes[_sorteio.randi_range(0, opcoes.size() - 1)]


func _sortear_parada() -> float:
	return _sorteio.randf_range(_parada_minima, _parada_maxima)
