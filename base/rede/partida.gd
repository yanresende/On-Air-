extends RefCounted
## Mantém o mundo igual entre os jogadores.
## O convidado se move na hora e envia as direções. O anfitrião simula essas direções
## e devolve o resultado, que corrige o convidado se for diferente.

enum Mensagem { DIRECOES, ESTADO }

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Interpolador: GDScript = preload("res://base/rede/interpolador.gd")

const PASSO: float = 1.0 / 60.0
const ANFITRIAO: int = 1
const PASSOS_ENTRE_ESTADOS: int = 2
## Cada envio repete as últimas direções, para uma mensagem perdida não fazer falta.
const DIRECOES_POR_ENVIO: int = 12
## Direções ainda sem resposta que o convidado guarda para refazer a previsão.
const MAXIMO_PENDENTE: int = 120
## O anfitrião aceita uma direção por passo, com folga para relógios diferentes
## e para mensagens que chegam juntas. Isso impede andar mais rápido que o permitido.
const CREDITO_POR_PASSO: float = 1.05
const CREDITO_MAXIMO: float = 12.0
const FILA_MAXIMA: int = 30


## O que o anfitrião guarda sobre cada convidado.
class Convidado:
	var fila: Array[Vector2] = []
	var numero_recebido: int = 0
	var credito: float = CREDITO_MAXIMO

	func numero_processado() -> int:
		return numero_recebido - fila.size()


var _meu_id: int
var _mundo: Mundo
## func(para: int, mensagem: Array) -> void, por canal não confiável.
var _enviar: Callable
var _numero: int = 0
var _posicao_anterior: Vector2
var _interpoladores: Dictionary[int, Interpolador] = {}
# Só no anfitrião.
var _convidados: Dictionary[int, Convidado] = {}
# Só no convidado.
var _pendentes: Array[Vector2] = []
var _ultimo_estado: int = 0


func _init(meu_id: int, mundo: Mundo, enviar: Callable) -> void:
	_meu_id = meu_id
	_mundo = mundo
	_enviar = enviar
	if _sou_anfitriao():
		_mundo.adicionar(_meu_id)
		_posicao_anterior = _mundo.posicoes[_meu_id]


## Só o anfitrião decide quem está no mundo. O convidado descobre pelo estado.
func atualizar_jogadores(ids: Array[int]) -> void:
	if not _sou_anfitriao():
		return
	for id: int in ids:
		if not _mundo.posicoes.has(id):
			_mundo.adicionar(id)
			_convidados[id] = Convidado.new()
	for id: int in _convidados.keys():
		if id not in ids:
			_mundo.remover(id)
			_convidados.erase(id)
			_interpoladores.erase(id)


## Um passo fixo, de duração PASSO, com a direção pedida pelo jogador desta tela.
func passo(direcao: Vector2) -> void:
	if not _mundo.posicoes.has(_meu_id):
		return
	_numero += 1
	_posicao_anterior = _mundo.posicoes[_meu_id]
	if _sou_anfitriao():
		_passo_do_anfitriao(direcao)
	else:
		_passo_do_convidado(direcao)


## Avança a animação dos outros jogadores. Chamar a cada quadro.
func avancar_tela(delta: float) -> void:
	for interpolador: Interpolador in _interpoladores.values():
		interpolador.avancar(delta)


## Onde desenhar cada jogador. "fracao" é quanto já passou do passo atual, de 0 a 1.
func posicoes_na_tela(fracao: float) -> Dictionary[int, Vector2]:
	var posicoes: Dictionary[int, Vector2] = {}
	for id: int in _interpoladores:
		posicoes[id] = _interpoladores[id].posicao()
	if _mundo.posicoes.has(_meu_id):
		posicoes[_meu_id] = _posicao_anterior.lerp(_mundo.posicoes[_meu_id], fracao)
	return posicoes


## "de" vem da conexão, nunca do conteúdo da mensagem.
func receber(de: int, mensagem: Array) -> void:
	if mensagem.is_empty():
		return
	if _sou_anfitriao():
		if _convidados.has(de) and _formato(mensagem, Mensagem.DIRECOES, [TYPE_INT, TYPE_PACKED_VECTOR2_ARRAY]):
			_receber_direcoes(_convidados[de], mensagem[1], mensagem[2])
	elif de == ANFITRIAO and _formato(mensagem, Mensagem.ESTADO,
			[TYPE_INT, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_VECTOR2_ARRAY]):
		_receber_estado(mensagem[1], mensagem[2], mensagem[3], mensagem[4])


func _sou_anfitriao() -> bool:
	return _meu_id == ANFITRIAO


func _passo_do_anfitriao(direcao: Vector2) -> void:
	var acoes: Dictionary[int, Array] = { _meu_id: [direcao] }
	for id: int in _convidados:
		var convidado: Convidado = _convidados[id]
		convidado.credito = minf(convidado.credito + CREDITO_POR_PASSO, CREDITO_MAXIMO)
		var direcoes: Array[Vector2] = []
		while convidado.credito >= 1.0 and not convidado.fila.is_empty():
			convidado.credito -= 1.0
			direcoes.append(convidado.fila.pop_front())
		acoes[id] = direcoes
	_mundo.passo(PASSO, acoes)

	for id: int in _convidados:
		_mostrar_outro(id, _convidados[id].numero_processado(), _mundo.posicoes[id])
	if _numero % PASSOS_ENTRE_ESTADOS == 0:
		_enviar_estado()


func _enviar_estado() -> void:
	var ids: PackedInt32Array = []
	var numeros: PackedInt64Array = []
	var posicoes: PackedVector2Array = []
	for id: int in _mundo.posicoes:
		ids.append(id)
		numeros.append(_convidados[id].numero_processado() if _convidados.has(id) else _numero)
		posicoes.append(_mundo.posicoes[id])
	for id: int in _convidados:
		_enviar.call(id, [Mensagem.ESTADO, _numero, ids, numeros, posicoes])


func _receber_direcoes(convidado: Convidado, ultimo_numero: int, direcoes: PackedVector2Array) -> void:
	if direcoes.size() > DIRECOES_POR_ENVIO:
		return
	var novas: int = mini(ultimo_numero - convidado.numero_recebido, direcoes.size())
	if novas <= 0:
		return
	convidado.numero_recebido = ultimo_numero
	for direcao: Vector2 in direcoes.slice(direcoes.size() - novas):
		convidado.fila.append(direcao)
	while convidado.fila.size() > FILA_MAXIMA:
		convidado.fila.pop_front()


func _passo_do_convidado(direcao: Vector2) -> void:
	_pendentes.append(direcao)
	if _pendentes.size() > MAXIMO_PENDENTE:
		_pendentes.pop_front()
	_mundo.passo(PASSO, { _meu_id: [direcao] } as Dictionary[int, Array])
	_enviar.call(ANFITRIAO, [Mensagem.DIRECOES, _numero,
			PackedVector2Array(_pendentes.slice(-DIRECOES_POR_ENVIO))])


func _receber_estado(numero: int, ids: PackedInt32Array, numeros: PackedInt64Array,
		posicoes: PackedVector2Array) -> void:
	if numero <= _ultimo_estado or ids.size() != numeros.size() or ids.size() != posicoes.size():
		return
	_ultimo_estado = numero
	for i: int in ids.size():
		if ids[i] == _meu_id:
			_corrigir_previsao(numeros[i], posicoes[i])
		else:
			_mundo.posicoes[ids[i]] = posicoes[i]
			_mostrar_outro(ids[i], numeros[i], posicoes[i])
	for id: int in _mundo.posicoes.keys():
		if id not in ids:
			_mundo.remover(id)
			_interpoladores.erase(id)


## Parte da posição decidida pelo anfitrião e refaz as direções que ele ainda não viu.
func _corrigir_previsao(numero_processado: int, posicao: Vector2) -> void:
	var prevista: Vector2 = _mundo.posicoes.get(_meu_id, posicao)
	if not _mundo.posicoes.has(_meu_id):
		_posicao_anterior = posicao
	while _pendentes.size() > maxi(_numero - numero_processado, 0):
		_pendentes.pop_front()
	_mundo.posicoes[_meu_id] = posicao
	for direcao: Vector2 in _pendentes:
		_mundo.mover(_meu_id, direcao, PASSO)
	_posicao_anterior += _mundo.posicoes[_meu_id] - prevista


func _mostrar_outro(id: int, numero: int, posicao: Vector2) -> void:
	if not _interpoladores.has(id):
		_interpoladores[id] = Interpolador.new()
	_interpoladores[id].adicionar(numero * PASSO, posicao)


static func _formato(mensagem: Array, tipo: Mensagem, campos: Array[int]) -> bool:
	if mensagem.size() != campos.size() + 1 or typeof(mensagem[0]) != TYPE_INT or mensagem[0] != tipo:
		return false
	for i: int in campos.size():
		if typeof(mensagem[i + 1]) != campos[i]:
			return false
	return true
