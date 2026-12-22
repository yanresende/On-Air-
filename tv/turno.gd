extends RefCounted
## O andamento do programa: blocos, quem é o diretor e quem fica sabendo do quê.
## No anfitrião, conduz o turno e decide quem recebe cada evento. Em todos, guarda só o que
## este jogador pode saber: as variáveis públicas são preenchidas apenas pelos eventos
## recebidos, até no anfitrião. O que está nelas pode ir para a tela.

## Um evento para "para", que é o id de um jogador ou TODOS.
signal evento_a_enviar(para: int, evento: Array)
## Um jogador derrubou a audiência ao ficar no quadro. Para mostrar na tela.
signal flagrante(jogador: int)

## ROTEIRO e PROXIMA_MARCA vão só ao diretor. Os outros, a todos.
enum Evento { TRAJETO, BLOCO, ROTEIRO, PROXIMA_MARCA, AUDIENCIA, FLAGRANTE, FOLEGO }

const Camera: GDScript = preload("res://tv/camera.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const TODOS: int = 0
const NENHUM: int = 0
const JOGADORES_PARA_COMECAR: int = 2
const SEGUNDOS_ENTRE_AUDIENCIAS: float = 0.2

## De 1 a "total". Zero é fora do ar: no intervalo ou esperando jogadores.
var bloco: int = 0
var total: int = 0
var diretor: int = NENHUM
## Quando o bloco ou o intervalo acaba. Zero se está esperando jogadores.
var fim: float = 0.0
var audiencia: float = 0.0
var situacao: int = Audiencia.Situacao.CAMERA_EM_MOVIMENTO
var _folegos: Dictionary[int, float] = {}
## Só no diretor. Vazio ou zero para os outros.
var programa: int = NENHUM
var roteiro: Dictionary[int, int] = {}
var proxima_marca: int = NENHUM

var _meu_id: int
var _camera: Camera
# Só em quem conduz.
var _sorteio: RandomNumberGenerator
var _programas: Dictionary[int, Dictionary]
var _marcas: Array[int]
var _quantos_blocos: int
var _segundos_por_bloco: float
var _segundos_de_intervalo: float
var _jogadores: Array[int] = []
var _jogadores_mudaram: bool = false
var _blocos: Array[Roteiro.Bloco] = []
var _marca_avisada: int = NENHUM
var _tamanho_do_jogador: float
var _regra_da_audiencia: Audiencia
var _tempo_anterior: float = 0.0
var _audiencia_enviada_em: float = 0.0
var _folego_enviado_em: float = 0.0


func _init(meu_id: int, camera: Camera) -> void:
	_meu_id = meu_id
	_camera = camera


## Só no anfitrião. A câmera já deve estar sendo dirigida.
func conduzir(semente: int, programas: Dictionary[int, Dictionary], marcas: Array[int], quantos_blocos: int,
		segundos_por_bloco: float, segundos_de_intervalo: float, tamanho_do_jogador: float) -> void:
	_sorteio = RandomNumberGenerator.new()
	_sorteio.seed = semente
	_programas = programas
	_marcas = marcas
	_quantos_blocos = quantos_blocos
	_segundos_por_bloco = segundos_por_bloco
	_segundos_de_intervalo = segundos_de_intervalo
	_tamanho_do_jogador = tamanho_do_jogador
	_camera.trajeto_decidido.connect(_enviar_trajeto)


## Quando alguém entra ou sai, o turno recomeça ou espera.
func atualizar_jogadores(ids: Array[int]) -> void:
	var em_ordem: Array[int] = ids.duplicate()
	em_ordem.sort()
	if em_ordem != _jogadores:
		_jogadores = em_ordem
		_jogadores_mudaram = true


## Não faz nada em quem só recebe os eventos.
func passo(tempo: float, mundo: Mundo) -> void:
	if _sorteio == null:
		return
	var delta: float = tempo - _tempo_anterior
	_tempo_anterior = tempo
	_camera.passo(tempo)
	if _jogadores_mudaram:
		_jogadores_mudaram = false
		# Quem acabou de entrar não sabe onde a câmera está.
		if not _camera.trajeto_atual().is_empty():
			_enviar_trajeto(_camera.trajeto_atual())
		if _jogadores.size() >= JOGADORES_PARA_COMECAR:
			_comecar_turno(tempo)
		else:
			_enviar(TODOS, [Evento.BLOCO, 0, _quantos_blocos, NENHUM, 0.0])
	elif fim > 0.0 and tempo >= fim:
		if bloco == 0:
			_comecar_turno(tempo)
		elif bloco == _quantos_blocos:
			_enviar(TODOS, [Evento.BLOCO, 0, _quantos_blocos, NENHUM, tempo + _segundos_de_intervalo])
		else:
			_comecar_bloco(bloco + 1, tempo)
	if diretor != NENHUM and _camera.proxima_marca() != _marca_avisada:
		_marca_avisada = _camera.proxima_marca()
		_enviar(diretor, [Evento.PROXIMA_MARCA, _marca_avisada])
	if bloco > 0:
		_avaliar(tempo, delta, mundo)


## Um evento enviado pelo anfitrião. Os inválidos são ignorados.
func receber(evento: Array) -> void:
	if _formato(evento, Evento.TRAJETO, [TYPE_INT, TYPE_INT, TYPE_FLOAT, TYPE_FLOAT]):
		_camera.receber(evento.slice(1))
	elif _formato(evento, Evento.BLOCO, [TYPE_INT, TYPE_INT, TYPE_INT, TYPE_FLOAT]):
		bloco = evento[1]
		total = evento[2]
		diretor = evento[3]
		fim = evento[4]
		programa = NENHUM
		roteiro = {}
		proxima_marca = NENHUM
	elif _formato(evento, Evento.ROTEIRO, [TYPE_INT, TYPE_PACKED_INT32_ARRAY]):
		var pares: PackedInt32Array = evento[2]
		if pares.size() % 2 != 0:
			return
		programa = evento[1]
		roteiro = {}
		for i: int in range(0, pares.size(), 2):
			roteiro[pares[i]] = pares[i + 1]
	elif _formato(evento, Evento.PROXIMA_MARCA, [TYPE_INT]):
		proxima_marca = evento[1]
	elif _formato(evento, Evento.AUDIENCIA, [TYPE_FLOAT, TYPE_INT]):
		audiencia = evento[1]
		situacao = evento[2]
	elif _formato(evento, Evento.FLAGRANTE, [TYPE_INT]):
		flagrante.emit(evento[1])
	elif _formato(evento, Evento.FOLEGO, [TYPE_INT, TYPE_FLOAT]):
		_folegos[evento[1]] = evento[2]


## Quantos segundos o jogador ainda consegue atuar no quadro.
func folego(jogador: int) -> float:
	return _folegos.get(jogador, Ajustes.FOLEGO_DA_ATUACAO)


func fora_do_ar() -> bool:
	return bloco > 0 and situacao == Audiencia.Situacao.FORA_DO_AR


func _comecar_turno(tempo: float) -> void:
	_blocos = Roteiro.criar(_programas, _marcas, _quantos_blocos, _sorteio)
	_regra_da_audiencia = Audiencia.new()
	_regra_da_audiencia.flagrante.connect(_enviar_flagrante)
	_comecar_bloco(1, tempo)
	_enviar_audiencia(tempo)


func _comecar_bloco(numero: int, tempo: float) -> void:
	var novo_diretor: int = _jogadores[(numero - 1) % _jogadores.size()]
	_enviar(TODOS, [Evento.BLOCO, numero, _quantos_blocos, novo_diretor, tempo + _segundos_por_bloco])
	var pares: PackedInt32Array = []
	for marca: int in _blocos[numero - 1].objetos:
		pares.append_array([marca, _blocos[numero - 1].objetos[marca]])
	_enviar(novo_diretor, [Evento.ROTEIRO, _blocos[numero - 1].programa, pares])
	_marca_avisada = NENHUM


func _avaliar(tempo: float, delta: float, mundo: Mundo) -> void:
	var na_marca: Audiencia.Situacao = Audiencia.Situacao.CAMERA_EM_MOVIMENTO
	var marca: int = _camera.marca_parada(tempo)
	if marca != NENHUM:
		var objeto: int = mundo.objeto_no_encaixe(marca)
		if objeto == Mundo.NENHUM:
			na_marca = Audiencia.Situacao.MARCA_VAZIA
		elif objeto == _blocos[bloco - 1].objetos[marca]:
			na_marca = Audiencia.Situacao.OBJETO_CERTO
		else:
			na_marca = Audiencia.Situacao.OBJETO_ERRADO
	var atuando: Array[int] = []
	for id: int in mundo.posicoes:
		if mundo.uso_de(id) == Estudio.USO_PALCO:
			atuando.append(id)
	_regra_da_audiencia.passo(delta, na_marca,
			_camera.jogadores_no_quadro(tempo, mundo.posicoes, _tamanho_do_jogador), atuando)
	_enviar_folegos(tempo)
	if (_regra_da_audiencia.situacao != situacao
			or (_regra_da_audiencia.valor != audiencia
			and tempo - _audiencia_enviada_em >= SEGUNDOS_ENTRE_AUDIENCIAS)):
		_enviar_audiencia(tempo)


func _enviar_audiencia(tempo: float) -> void:
	_audiencia_enviada_em = tempo
	_enviar(TODOS, [Evento.AUDIENCIA, _regra_da_audiencia.valor, _regra_da_audiencia.situacao as int])


## Aos poucos enquanto muda, e na hora quando acaba ou enche.
func _enviar_folegos(tempo: float) -> void:
	var esta_na_hora: bool = tempo - _folego_enviado_em >= SEGUNDOS_ENTRE_AUDIENCIAS
	for id: int in _jogadores:
		var atual: float = _regra_da_audiencia.folego(id)
		if atual != folego(id) and (esta_na_hora or atual <= 0.0 or atual >= Ajustes.FOLEGO_DA_ATUACAO):
			_folego_enviado_em = tempo
			_enviar(TODOS, [Evento.FOLEGO, id, atual])


func _enviar_flagrante(jogador: int) -> void:
	_enviar(TODOS, [Evento.FLAGRANTE, jogador])


func _enviar_trajeto(trajeto: Array) -> void:
	_enviar(TODOS, [Evento.TRAJETO] + trajeto)


## O jogador desta tela recebe os próprios eventos sem passar pela rede.
func _enviar(para: int, evento: Array) -> void:
	if para == TODOS or para == _meu_id:
		receber(evento)
	if para != _meu_id:
		evento_a_enviar.emit(para, evento)


static func _formato(evento: Array, tipo: Evento, campos: Array[int]) -> bool:
	if evento.size() != campos.size() + 1 or typeof(evento[0]) != TYPE_INT or evento[0] != tipo:
		return false
	for i: int in campos.size():
		if typeof(evento[i + 1]) != campos[i]:
			return false
	return true
