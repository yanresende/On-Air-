extends RefCounted
## Mantém o mundo igual entre os jogadores.
## O convidado se move na hora e envia as direções. O anfitrião simula essas direções
## e devolve o resultado, que corrige o convidado se for diferente.
## Com objetos é igual: o convidado pede e já mostra, e o anfitrião confirma ou desfaz.
## Os dois lados começam com os mesmos objetos e encaixes no mundo.

## O anfitrião mandou um evento do jogo, que esta classe não interpreta.
signal evento_recebido(dados: Array)
## Só no anfitrião: um convidado pediu algo do jogo, que esta classe também não interpreta.
signal evento_pedido(de: int, dados: Array)
## Só no convidado: o objeto que ele viu encaixar voltou à mão, porque o anfitrião recusou.
signal soltar_recusado

## DIRECOES, ESTADO e VEICULO vão por canal não confiável. PEDIDO, OBJETOS e EVENTO, por canal confiável.
enum Mensagem { DIRECOES, ESTADO, PEDIDO, OBJETOS, EVENTO, VEICULO }

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Producao: GDScript = preload("res://base/sim/producao.gd")
const Interpolador: GDScript = preload("res://base/rede/interpolador.gd")

## No lugar do id de um jogador, em enviar_evento().
const TODOS: int = 0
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
## Quantos passos um pedido espera pela direção do momento em que foi feito.
const ESPERA_DO_PEDIDO: int = 30
## Diferença de relógio, em passos, a partir da qual é melhor saltar do que ajustar aos poucos.
const DIFERENCA_MAXIMA_DO_RELOGIO: float = 18.0
const AJUSTE_DO_RELOGIO: float = 0.1
## No lugar da hora em que um voo ou uma máquina começou.
const SEM_VOO: float = -1000.0
## O estado de um objeto, somado em um byte.
const QUEBRADO: int = 1
const GUARDADO: int = 2
const GASTO: int = 4
const SUJO: int = 8


## Um pedido de pegar ou soltar que ainda não foi atendido ou respondido.
class PedidoFeito:
	var numero: int
	## Passo do convidado em que o botão foi apertado.
	var passo: int
	var pedido: Mundo.Pedido
	## Só no convidado: onde ele estava ao apertar.
	var posicao: Vector2
	var olhar: Vector2 = Vector2.DOWN
	## Só no anfitrião: há quantos passos espera.
	var espera: int = 0


## O que o anfitrião guarda sobre cada convidado.
class Convidado:
	var fila: Array[Vector2] = []
	## Se o botão de usar estava apertado em cada direção da fila.
	var fila_de_usos: Array[bool] = []
	var numero_recebido: int = 0
	var credito: float = CREDITO_MAXIMO
	var pedidos: Array[PedidoFeito] = []
	var ultimo_pedido: int = 0
	var pedido_respondido: int = 0
	var falta_responder: bool = false
	## Pedidos que as direções anunciaram e ainda não chegaram: número -> passo em que foi feito.
	var a_caminho: Dictionary[int, int] = {}
	var espera_a_caminho: int = 0

	func numero_processado() -> int:
		return numero_recebido - fila.size()

	## As direções podem chegar antes de um pedido feito no meio delas. Processar sem ele
	## usaria a velocidade errada, então o jogador espera um pouco. O tempo limite evita
	## ficar parado para sempre.
	func deve_esperar_pedido() -> bool:
		for numero: int in a_caminho.keys():
			if numero <= ultimo_pedido:
				a_caminho.erase(numero)
		for feito_no_passo: int in a_caminho.values():
			if feito_no_passo <= numero_processado():
				return espera_a_caminho < ESPERA_DO_PEDIDO
		espera_a_caminho = 0
		return false


var _meu_id: int
var _mundo: Mundo
## func(para: int, mensagem: Array, confiavel: bool) -> void
var _enviar: Callable
var _numero: int = 0
var _posicao_anterior: Vector2
var _interpoladores: Dictionary[int, Interpolador] = {}
# Só no anfitrião.
var _convidados: Dictionary[int, Convidado] = {}
# Só no convidado.
## O veículo que leva todos, fora do mundo. O anfitrião move, e aqui ele só aparece.
var _veiculo: Interpolador = Interpolador.new()
var _direcao_do_veiculo: Vector2 = Vector2.RIGHT
var _ultimo_veiculo: int = 0
var _pendentes: Array[Vector2] = []
## A velocidade em cada passo pendente: muda ao pegar ou soltar um objeto grande.
var _velocidades_pendentes: Array[float] = []
var _ultimo_estado: int = 0
var _usos_pendentes: PackedByteArray = []
## O que os outros estão usando, segundo o anfitrião.
var _usos_dos_outros: Dictionary[int, int] = {}
## Em que passo o anfitrião deve estar agora.
var _passo_do_anfitriao_agora: float = 0.0
var _pedidos_sem_resposta: Array[PedidoFeito] = []
var _numero_do_pedido: int = 0
## Objetos que este convidado consertou e em que passo. O anfitrião pode ainda não saber.
var _consertados: Dictionary[int, int] = {}


func _init(meu_id: int, mundo: Mundo, enviar: Callable) -> void:
	_meu_id = meu_id
	_mundo = mundo
	_enviar = enviar
	_mundo.girou.connect(_ao_girar)
	if _sou_anfitriao():
		_mundo.adicionar(_meu_id)
		_posicao_anterior = _mundo.posicoes[_meu_id]
		_mundo.objeto_mudou.connect(_ao_mudar_objeto)
		_mundo.conserto_terminou.connect(_ao_terminar_conserto)
	else:
		_mundo.decide_voos = false
		_mundo.conserto_terminou.connect(_ao_consertar)


## Só o anfitrião decide quem está no mundo. O convidado descobre pelo estado.
func atualizar_jogadores(ids: Array[int]) -> void:
	if not _sou_anfitriao():
		return
	for id: int in ids:
		if not _mundo.posicoes.has(id):
			_mundo.adicionar(id)
			_convidados[id] = Convidado.new()
			_convidados[id].falta_responder = true
	for id: int in _convidados.keys():
		if id not in ids:
			_mundo.remover(id)
			_convidados.erase(id)
			_interpoladores.erase(id)


## Um passo fixo, de duração PASSO, com o que o jogador desta tela pediu.
func passo(direcao: Vector2, pegar_ou_soltar: bool = false, segurando_usar: bool = false,
		arremesso: Vector2 = Vector2.ZERO) -> void:
	if not _mundo.posicoes.has(_meu_id):
		return
	_numero += 1
	_posicao_anterior = _mundo.posicoes[_meu_id]
	if _sou_anfitriao():
		_passo_do_anfitriao(direcao, pegar_ou_soltar, segurando_usar, arremesso)
	else:
		_passo_do_convidado(direcao, pegar_ou_soltar, segurando_usar, arremesso)


## Avança a animação dos outros jogadores. Chamar a cada quadro.
func avancar_tela(delta: float) -> void:
	for interpolador: Interpolador in _interpoladores.values():
		interpolador.avancar(delta)
	_veiculo.avancar(delta)


## Onde desenhar cada jogador. "fracao" é quanto já passou do passo atual, de 0 a 1.
func posicoes_na_tela(fracao: float) -> Dictionary[int, Vector2]:
	var posicoes: Dictionary[int, Vector2] = {}
	for id: int in _interpoladores:
		posicoes[id] = _interpoladores[id].posicao()
	if _mundo.posicoes.has(_meu_id):
		posicoes[_meu_id] = _posicao_anterior.lerp(_mundo.posicoes[_meu_id], fracao)
	return posicoes


## Os segundos da partida, iguais para todos no mesmo instante.
## "fracao" é quanto já passou do passo atual, de 0 a 1.
func tempo(fracao: float = 1.0) -> float:
	var passos: float = float(_numero) if _sou_anfitriao() else _passo_do_anfitriao_agora
	return (passos - 1.0 + fracao) * PASSO


## Só o anfitrião. Chega a um convidado ou a TODOS eles, na ordem e sem se perder.
func enviar_evento(para: int, dados: Array) -> void:
	for id: int in _convidados:
		if para == id or para == TODOS:
			_enviar.call(id, [Mensagem.EVENTO, dados], true)


## Só o anfitrião. Chamar a cada passo em que o veículo estiver na tela.
func enviar_veiculo(posicao: Vector2, direcao: Vector2) -> void:
	if _numero % PASSOS_ENTRE_ESTADOS == 0:
		for id: int in _convidados:
			_enviar.call(id, [Mensagem.VEICULO, _numero, posicao, direcao], false)


## Só o convidado.
func recebeu_veiculo() -> bool:
	return _ultimo_veiculo > 0


func posicao_do_veiculo() -> Vector2:
	return _veiculo.posicao()


func direcao_do_veiculo() -> Vector2:
	return _direcao_do_veiculo


## Só o anfitrião. Conta de novo a todos onde estão os objetos, depois de trocar os do mundo.
func reenviar_objetos() -> void:
	_ao_mudar_objeto(Mundo.NENHUM)


## Só o convidado. Chega ao anfitrião sem se perder.
func pedir_evento(dados: Array) -> void:
	_enviar.call(ANFITRIAO, [Mensagem.EVENTO, dados], true)


## Só para desenhar. Um objeto com dono aparece na mão dele.
func objetos() -> Dictionary[int, Mundo.Objeto]:
	return _mundo.objetos


## A área que cada jogador está usando, ou Mundo.NENHUM.
func usos() -> Dictionary[int, int]:
	var resultado: Dictionary[int, int] = {}
	for id: int in _mundo.posicoes:
		var sei_direto: bool = _sou_anfitriao() or id == _meu_id
		resultado[id] = _mundo.uso_de(id) if sei_direto else _usos_dos_outros.get(id, Mundo.NENHUM)
	return resultado


## O objeto que um jogador desta tela pegaria se apertasse agora, ou Mundo.NENHUM.
func objeto_ao_alcance(jogador: int = _meu_id) -> int:
	return _mundo.objeto_ao_alcance(jogador)


## O encaixe que receberia o objeto se um jogador desta tela o soltasse agora, ou Mundo.NENHUM.
func encaixe_ao_alcance(jogador: int = _meu_id) -> int:
	if _mundo.objeto_na_mao(jogador) == Mundo.NENHUM:
		return Mundo.NENHUM
	return _mundo.encaixe_ao_alcance(jogador)


## "de" vem da conexão, nunca do conteúdo da mensagem.
func receber(de: int, mensagem: Array) -> void:
	if mensagem.is_empty():
		return
	if _sou_anfitriao():
		if not _convidados.has(de):
			return
		if _formato(mensagem, Mensagem.DIRECOES, [TYPE_INT, TYPE_PACKED_VECTOR2_ARRAY,
				TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_INT32_ARRAY]):
			_receber_direcoes(_convidados[de], mensagem[1], mensagem[2], mensagem[3], mensagem[4])
		elif _formato(mensagem, Mensagem.PEDIDO, [TYPE_INT, TYPE_INT, TYPE_INT, TYPE_INT, TYPE_VECTOR2]):
			_receber_pedido(_convidados[de], mensagem[1], mensagem[2], mensagem[3], mensagem[4], mensagem[5])
		elif _formato(mensagem, Mensagem.EVENTO, [TYPE_ARRAY]):
			evento_pedido.emit(de, mensagem[1])
	elif de == ANFITRIAO:
		if _formato(mensagem, Mensagem.ESTADO,
				[TYPE_INT, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT64_ARRAY, TYPE_PACKED_VECTOR2_ARRAY,
				TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_VECTOR2_ARRAY]):
			_receber_estado(mensagem[1], mensagem[2], mensagem[3], mensagem[4], mensagem[5], mensagem[6])
		elif _formato(mensagem, Mensagem.OBJETOS,
				[TYPE_INT, TYPE_INT, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_VECTOR2_ARRAY,
				TYPE_PACKED_BYTE_ARRAY, TYPE_PACKED_VECTOR2_ARRAY, TYPE_PACKED_FLOAT64_ARRAY, TYPE_INT,
				TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_FLOAT64_ARRAY]):
			_receber_maquinas(mensagem[10], mensagem[11])
			_receber_objetos(mensagem[1], mensagem[2], mensagem[3], mensagem[4], mensagem[5], mensagem[6],
					mensagem[7], mensagem[8], mensagem[9])
		elif _formato(mensagem, Mensagem.VEICULO, [TYPE_INT, TYPE_VECTOR2, TYPE_VECTOR2]):
			if mensagem[1] > _ultimo_veiculo:
				_ultimo_veiculo = mensagem[1]
				_veiculo.adicionar(mensagem[1] * PASSO, mensagem[2])
				_direcao_do_veiculo = mensagem[3]
		elif _formato(mensagem, Mensagem.EVENTO, [TYPE_ARRAY]):
			evento_recebido.emit(mensagem[1])


func _sou_anfitriao() -> bool:
	return _meu_id == ANFITRIAO


## Os convidados vêm antes do anfitrião: os pedidos deles já tinham chegado quando
## o passo começou.
func _passo_do_anfitriao(direcao: Vector2, pegar_ou_soltar: bool, segurando_usar: bool,
		arremesso: Vector2) -> void:
	var acoes: Dictionary[int, Array] = {}
	for id: int in _convidados:
		var convidado: Convidado = _convidados[id]
		convidado.credito = minf(convidado.credito + CREDITO_POR_PASSO, CREDITO_MAXIMO)
		var lista: Array = []
		_juntar_pedidos_prontos(convidado, lista)
		while (convidado.credito >= 1.0 and not convidado.fila.is_empty()
				and not convidado.deve_esperar_pedido()):
			convidado.credito -= 1.0
			lista.append(convidado.fila_de_usos.pop_front())
			lista.append(convidado.fila.pop_front())
			_juntar_pedidos_prontos(convidado, lista)
		if convidado.deve_esperar_pedido():
			convidado.espera_a_caminho += 1
		for feito: PedidoFeito in convidado.pedidos:
			feito.espera += 1
		acoes[id] = lista
	acoes[_meu_id] = [segurando_usar, direcao]
	if (pegar_ou_soltar or arremesso != Vector2.ZERO) and not _vai_usar(segurando_usar):
		# Se um convidado pegar o mesmo objeto neste passo, o mundo recusa este pedido.
		var pedido: Mundo.Pedido = _novo_pedido(arremesso)
		if pedido != null:
			acoes[_meu_id].append(pedido)
	_mundo.passo(PASSO, acoes)
	_mundo.avancar_montagens(PASSO, usos())

	for id: int in _convidados:
		if _convidados[id].falta_responder:
			_convidados[id].falta_responder = false
			_enviar_objetos(id)
	for id: int in _convidados:
		_mostrar_outro(id, _convidados[id].numero_processado(), _mundo.posicoes[id])
	if _numero % PASSOS_ENTRE_ESTADOS == 0:
		_enviar_estado()


## O pedido do anfitrião é montado antes do passo, quando o mundo ainda não sabe do botão.
func _vai_usar(segurando_usar: bool, jogador: int = _meu_id) -> bool:
	_mundo.segurando[jogador] = segurando_usar
	return _mundo.uso_de(jogador) != Mundo.NENHUM


func _enviar_estado() -> void:
	var ids: PackedInt32Array = []
	var numeros: PackedInt64Array = []
	var posicoes: PackedVector2Array = []
	var usando: PackedInt32Array = []
	var embalos: PackedVector2Array = []
	for id: int in _mundo.posicoes:
		ids.append(id)
		numeros.append(_convidados[id].numero_processado() if _convidados.has(id) else _numero)
		posicoes.append(_mundo.posicoes[id])
		usando.append(_mundo.uso_de(id))
		embalos.append(_mundo.embalos.get(id, Vector2.ZERO))
	for id: int in _convidados:
		_enviar.call(id, [Mensagem.ESTADO, _numero, ids, numeros, posicoes, usando, embalos], false)


func _enviar_objetos(para: int) -> void:
	var ids: PackedInt32Array = []
	var donos: PackedInt32Array = []
	# No ar, a posição enviada é a de onde o objeto saiu.
	var posicoes: PackedVector2Array = []
	var estados: PackedByteArray = []
	var destinos: PackedVector2Array = []
	var inicios: PackedFloat64Array = []
	for id: int in _mundo.objetos:
		var objeto: Mundo.Objeto = _mundo.objetos[id]
		ids.append(id)
		donos.append(objeto.dono)
		estados.append((QUEBRADO if objeto.quebrado else 0) + (GUARDADO if objeto.guardado else 0)
				+ (GASTO if objeto.gasto else 0) + (SUJO if objeto.sujo else 0))
		posicoes.append(objeto.voo.origem if objeto.voo != null else objeto.posicao)
		destinos.append(objeto.voo.destino if objeto.voo != null else Vector2.ZERO)
		inicios.append(tempo() - objeto.voo.decorrido if objeto.voo != null else SEM_VOO)
	var maquinas: PackedInt32Array = []
	var ligadas_em: PackedFloat64Array = []
	if _mundo.producao != null:
		maquinas = _mundo.producao.resumo()
		for maquina: Producao.Maquina in _mundo.producao.maquinas().values():
			if maquina.modo != Producao.Modo.AUTOMATICO:
				# Sem um relógio próprio: vai o trabalho já feito.
				ligadas_em.append(maquina.decorrido)
			else:
				ligadas_em.append(tempo() - maquina.decorrido if maquina.decorrido != Producao.PARADA else SEM_VOO)
	_enviar.call(para, [Mensagem.OBJETOS, _convidados[para].pedido_respondido,
			_convidados[para].numero_processado(), ids, donos, posicoes, estados,
			destinos, inicios, _numero, maquinas, ligadas_em], true)


## Avisa mesmo quando não deu certo, caso o convidado tenha visto outro resultado.
func _ao_terminar_conserto(_jogador: int, _certo: bool, _passou: bool) -> void:
	_ao_mudar_objeto(Mundo.NENHUM)


func _ao_mudar_objeto(_id: int) -> void:
	for convidado: Convidado in _convidados.values():
		convidado.falta_responder = true


## Um pedido só é atendido depois da direção do passo em que foi feito. Assim o
## anfitrião confere a distância no mesmo lugar em que o convidado estava ao apertar.
func _juntar_pedidos_prontos(convidado: Convidado, lista: Array) -> void:
	while not convidado.pedidos.is_empty():
		var feito: PedidoFeito = convidado.pedidos[0]
		if feito.passo > convidado.numero_processado() and feito.espera < ESPERA_DO_PEDIDO:
			return
		convidado.pedidos.pop_front()
		lista.append(feito.pedido)
		convidado.pedido_respondido = feito.numero
		convidado.falta_responder = true


func _receber_pedido(convidado: Convidado, numero: int, numero_do_passo: int, tipo: int, objeto: int,
		vetor: Vector2) -> void:
	if (numero <= convidado.ultimo_pedido or convidado.pedidos.size() >= FILA_MAXIMA
			or tipo not in Mundo.Tipo.values()):
		return
	convidado.ultimo_pedido = numero
	var feito: PedidoFeito = PedidoFeito.new()
	feito.numero = numero
	feito.passo = numero_do_passo
	feito.pedido = Mundo.Pedido.new(tipo as Mundo.Tipo, objeto, vetor)
	convidado.pedidos.append(feito)


func _receber_direcoes(convidado: Convidado, ultimo_numero: int, direcoes: PackedVector2Array,
		usando: PackedByteArray, pedidos: PackedInt32Array) -> void:
	if usando.size() != direcoes.size():
		return
	if direcoes.size() > DIRECOES_POR_ENVIO or pedidos.size() > FILA_MAXIMA * 2 or pedidos.size() % 2 != 0:
		return
	for i: int in range(0, pedidos.size(), 2):
		if pedidos[i] > convidado.ultimo_pedido and convidado.a_caminho.size() < FILA_MAXIMA:
			convidado.a_caminho[pedidos[i]] = pedidos[i + 1]
	var novas: int = mini(ultimo_numero - convidado.numero_recebido, direcoes.size())
	if novas <= 0:
		return
	convidado.numero_recebido = ultimo_numero
	for i: int in range(direcoes.size() - novas, direcoes.size()):
		convidado.fila.append(direcoes[i])
		convidado.fila_de_usos.append(usando[i] != 0)
	while convidado.fila.size() > FILA_MAXIMA:
		convidado.fila.pop_front()
		convidado.fila_de_usos.pop_front()


## O que o botão de pegar ou soltar significa agora, ou null se não há o que fazer.
func _novo_pedido(arremesso: Vector2, jogador: int = _meu_id) -> Mundo.Pedido:
	var na_mao: int = _mundo.objeto_na_mao(jogador)
	if _mundo.pode_lancar(jogador):
		return Mundo.Pedido.new(Mundo.Tipo.ARREMESSAR, na_mao, _mundo.alvo - _mundo.posicoes[jogador])
	if arremesso != Vector2.ZERO:
		return Mundo.Pedido.new(Mundo.Tipo.ARREMESSAR, na_mao, arremesso) if na_mao != Mundo.NENHUM else null
	var posto: int = _mundo.posto_ao_alcance(jogador)
	if posto != Mundo.NENHUM:
		return Mundo.Pedido.new(Mundo.Tipo.INTERAGIR, posto)
	if _mundo.posto_que_recusa(jogador) != Mundo.NENHUM:
		return null
	if na_mao != Mundo.NENHUM:
		return Mundo.Pedido.new(Mundo.Tipo.SOLTAR, na_mao)
	var perto: int = _mundo.objeto_ao_alcance(jogador)
	return Mundo.Pedido.new(Mundo.Tipo.PEGAR, perto) if perto != Mundo.NENHUM else null


func _passo_do_convidado(direcao: Vector2, pegar_ou_soltar: bool, segurando_usar: bool,
		arremesso: Vector2) -> void:
	_passo_do_anfitriao_agora += 1.0
	_mundo.segurando[_meu_id] = segurando_usar
	_pendentes.append(direcao)
	_usos_pendentes.append(1 if segurando_usar else 0)
	if _usos_pendentes.size() > DIRECOES_POR_ENVIO:
		_usos_pendentes.remove_at(0)
	_velocidades_pendentes.append(_mundo.velocidade_de(_meu_id))
	if _pendentes.size() > MAXIMO_PENDENTE:
		_pendentes.pop_front()
		_velocidades_pendentes.pop_front()
	_mundo.passo(PASSO, { _meu_id: [segurando_usar, direcao] } as Dictionary[int, Array])
	_mundo.avancar_montagens(PASSO, usos())
	var direcoes: PackedVector2Array = PackedVector2Array(_pendentes.slice(-DIRECOES_POR_ENVIO))
	# Cada pedido sem resposta vai como um par: número e passo.
	var pedidos: PackedInt32Array = []
	for feito: PedidoFeito in _pedidos_sem_resposta.slice(-FILA_MAXIMA):
		pedidos.append_array([feito.numero, feito.passo])
	_enviar.call(ANFITRIAO, [Mensagem.DIRECOES, _numero,
			direcoes, _usos_pendentes.slice(-direcoes.size()), pedidos], false)
	if (pegar_ou_soltar or arremesso != Vector2.ZERO) and _mundo.uso_de(_meu_id) == Mundo.NENHUM:
		_pedir_ao_anfitriao(arremesso)


## Mostra o resultado na hora e guarda o pedido até o anfitrião responder.
func _pedir_ao_anfitriao(arremesso: Vector2) -> void:
	var pedido: Mundo.Pedido = _novo_pedido(arremesso)
	if pedido == null:
		return
	_numero_do_pedido += 1
	var feito: PedidoFeito = PedidoFeito.new()
	feito.numero = _numero_do_pedido
	feito.passo = _numero
	feito.pedido = pedido
	feito.posicao = _mundo.posicoes[_meu_id]
	feito.olhar = _mundo.olhares.get(_meu_id, Vector2.DOWN)
	_pedidos_sem_resposta.append(feito)
	_mundo.atender(_meu_id, pedido)
	_enviar.call(ANFITRIAO, [Mensagem.PEDIDO, feito.numero, feito.passo, pedido.tipo, pedido.objeto,
			pedido.vetor], true)


func _ao_consertar(jogador: int, certo: bool, _passou: bool) -> void:
	if certo and jogador == _meu_id:
		_consertados[_mundo.objeto_na_mao(jogador)] = _numero


## Antes dos objetos, porque refazer os pedidos sem resposta mexe nelas.
func _receber_maquinas(maquinas: PackedInt32Array, ligadas_em: PackedFloat64Array) -> void:
	if _mundo.producao == null:
		return
	var decorridos: Array[float] = []
	var maquinas_daqui: Array[Producao.Maquina] = _mundo.producao.maquinas().values()
	for i: int in ligadas_em.size():
		if i < maquinas_daqui.size() and maquinas_daqui[i].modo != Producao.Modo.AUTOMATICO:
			decorridos.append(ligadas_em[i])
		else:
			decorridos.append(maxf(tempo() - ligadas_em[i], 0.0) if ligadas_em[i] != SEM_VOO else Producao.PARADA)
	_mundo.producao.adotar(maquinas, decorridos)


## Adota o que o anfitrião decidiu e refaz por cima só os pedidos que ele ainda não viu.
## Um pedido recusado some aqui.
func _receber_objetos(pedido_respondido: int, meu_numero_processado: int, ids: PackedInt32Array, donos: PackedInt32Array,
		posicoes: PackedVector2Array, estados: PackedByteArray, destinos: PackedVector2Array,
		inicios: PackedFloat64Array, numero: int) -> void:
	for tamanho: int in [donos.size(), posicoes.size(), estados.size(), destinos.size(), inicios.size()]:
		if tamanho != ids.size():
			return
	var voos_antes: Dictionary[int, Mundo.Voo] = {}
	var soltos_antes: Array = _mundo.objetos.keys().filter(func(id: int) -> bool: return _mundo.objetos[id].dono != _meu_id)
	for i: int in ids.size():
		if _mundo.objetos.has(ids[i]):
			var objeto: Mundo.Objeto = _mundo.objetos[ids[i]]
			if objeto.voo != null:
				voos_antes[ids[i]] = objeto.voo
			objeto.posicao = posicoes[i] if inicios[i] != SEM_VOO else _mundo.levado_desde(posicoes[i], _hora_do_estado(numero))
			objeto.dono = donos[i]
			objeto.quebrado = estados[i] & QUEBRADO != 0
			objeto.guardado = estados[i] & GUARDADO != 0
			objeto.gasto = estados[i] & GASTO != 0
			objeto.sujo = estados[i] & SUJO != 0
			if _consertados.has(ids[i]):
				if _consertados[ids[i]] > meu_numero_processado and objeto.dono == _meu_id:
					# O anfitrião enviou isto antes de ver o conserto.
					objeto.quebrado = false
					objeto.gasto = false
				else:
					_consertados.erase(ids[i])
			objeto.voo = null
			if inicios[i] != SEM_VOO:
				objeto.voo = Mundo.Voo.new(posicoes[i], destinos[i], _mundo.velocidade_do_arremesso)
				objeto.voo.decorrido = maxf(tempo() - inicios[i], 0.0)

	var recusou: bool = false
	while not _pedidos_sem_resposta.is_empty() and _pedidos_sem_resposta[0].numero <= pedido_respondido:
		var pedido: Mundo.Pedido = _pedidos_sem_resposta.pop_front().pedido
		if pedido.tipo == Mundo.Tipo.SOLTAR and soltos_antes.has(pedido.objeto):
			recusou = _mundo.objetos[pedido.objeto].dono == _meu_id
	for feito: PedidoFeito in _pedidos_sem_resposta:
		# Refaz como o jogador estava ao apertar: naquele lugar e sem usar nada.
		var agora: Vector2 = _mundo.posicoes[_meu_id]
		var olhava: Vector2 = _mundo.olhares.get(_meu_id, Vector2.DOWN)
		var segurando: bool = _mundo.segurando.get(_meu_id, false)
		_mundo.segurando[_meu_id] = false
		_mundo.posicoes[_meu_id] = feito.posicao
		_mundo.olhares[_meu_id] = feito.olhar
		_mundo.atender(_meu_id, feito.pedido)
		_mundo.posicoes[_meu_id] = agora
		_mundo.olhares[_meu_id] = olhava
		_mundo.segurando[_meu_id] = segurando
	# Quem arremessou viu o voo começar antes: não volta atrás.
	for id: int in voos_antes:
		var voo: Mundo.Voo = _mundo.objetos[id].voo
		if voo != null and voo.mesmo_caminho(voos_antes[id]):
			voo.decorrido = maxf(voo.decorrido, voos_antes[id].decorrido)
	for id: int in _mundo.objetos:
		if _mundo.objetos[id].voo != null:
			_mundo.objetos[id].posicao = _mundo.objetos[id].voo.posicao()
	if recusou:
		soltar_recusado.emit()


func _receber_estado(numero: int, ids: PackedInt32Array, numeros: PackedInt64Array,
		posicoes: PackedVector2Array, usando: PackedInt32Array, embalos: PackedVector2Array) -> void:
	if (numero <= _ultimo_estado or ids.size() != numeros.size() or ids.size() != posicoes.size()
			or ids.size() != usando.size() or ids.size() != embalos.size()):
		return
	_ultimo_estado = numero
	for i: int in ids.size():
		if ids[i] == _meu_id:
			_acertar_relogio(numero, numeros[i])
			_corrigir_previsao(numeros[i], _mundo.levado_desde(posicoes[i], _hora_do_estado(numero), true), embalos[i])
		else:
			_mundo.posicoes[ids[i]] = _mundo.levado_desde(posicoes[i], _hora_do_estado(numero), true)
			_usos_dos_outros[ids[i]] = usando[i]
			_mostrar_outro(ids[i], numeros[i], _mundo.posicoes[ids[i]])
	for id: int in _mundo.posicoes.keys():
		if id not in ids:
			_mundo.remover(id)
			_interpoladores.erase(id)


## Até quando as passagens que giram já tinham levado todos, no que o anfitrião mandou neste passo.
static func _hora_do_estado(numero: int) -> float:
	return (numero - 1) * PASSO


## Desde que o anfitrião mandou o estado, passou o tempo da vinda: metade da ida e volta.
func _acertar_relogio(numero_do_anfitriao: int, meu_numero_processado: int) -> void:
	var ida_e_volta: int = maxi(_numero - meu_numero_processado, 0)
	var diferenca: float = numero_do_anfitriao + ida_e_volta / 2.0 - _passo_do_anfitriao_agora
	if absf(diferenca) > DIFERENCA_MAXIMA_DO_RELOGIO:
		_passo_do_anfitriao_agora += diferenca
	else:
		_passo_do_anfitriao_agora += diferenca * AJUSTE_DO_RELOGIO


## Parte da posição decidida pelo anfitrião e refaz as direções que ele ainda não viu.
func _corrigir_previsao(numero_processado: int, posicao: Vector2, embalo: Vector2) -> void:
	var prevista: Vector2 = _mundo.posicoes.get(_meu_id, posicao)
	if not _mundo.posicoes.has(_meu_id):
		_posicao_anterior = posicao
	while _pendentes.size() > maxi(_numero - numero_processado, 0):
		_pendentes.pop_front()
		_velocidades_pendentes.pop_front()
	_mundo.posicoes[_meu_id] = posicao
	_mundo.embalos[_meu_id] = embalo
	for i: int in _pendentes.size():
		_mundo.mover_a(_velocidades_pendentes[i], _meu_id, _pendentes[i], PASSO)
	_posicao_anterior += _mundo.posicoes[_meu_id] - prevista


func _ao_girar(passagem: RefCounted, quanto: float) -> void:
	var muda: Callable = func(lugar: Vector2) -> Vector2: return passagem.girado(lugar, quanto)
	_posicao_anterior = muda.call(_posicao_anterior)
	for interpolador: Interpolador in _interpoladores.values():
		interpolador.mudar_posicoes(muda)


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
