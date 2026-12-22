extends RefCounted
## O andamento do programa: blocos, quem é o diretor e quem fica sabendo do quê.
## No anfitrião, conduz o turno e decide quem recebe cada evento. Em todos, guarda só o que
## este jogador pode saber: as variáveis públicas são preenchidas apenas pelos eventos
## recebidos, até no anfitrião. O que está nelas pode ir para a tela.

## Um evento para "para", que é o id de um jogador ou TODOS.
signal evento_a_enviar(para: int, evento: Array)

## TRAJETO e BLOCO vão a todos. ROTEIRO e PROXIMA_MARCA, só ao diretor.
enum Evento { TRAJETO, BLOCO, ROTEIRO, PROXIMA_MARCA }

const Camera: GDScript = preload("res://tv/camera.gd")
const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const TODOS: int = 0
const NENHUM: int = 0
const JOGADORES_PARA_COMECAR: int = 2

## De 1 a "total". Zero é fora do ar: no intervalo ou esperando jogadores.
var bloco: int = 0
var total: int = 0
var diretor: int = NENHUM
## Quando o bloco ou o intervalo acaba. Zero se está esperando jogadores.
var fim: float = 0.0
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


func _init(meu_id: int, camera: Camera) -> void:
	_meu_id = meu_id
	_camera = camera


## Só no anfitrião. A câmera já deve estar sendo dirigida.
func conduzir(semente: int, programas: Dictionary[int, Dictionary], marcas: Array[int], quantos_blocos: int,
		segundos_por_bloco: float, segundos_de_intervalo: float) -> void:
	_sorteio = RandomNumberGenerator.new()
	_sorteio.seed = semente
	_programas = programas
	_marcas = marcas
	_quantos_blocos = quantos_blocos
	_segundos_por_bloco = segundos_por_bloco
	_segundos_de_intervalo = segundos_de_intervalo
	_camera.trajeto_decidido.connect(_enviar_trajeto)


## Quando alguém entra ou sai, o turno recomeça ou espera.
func atualizar_jogadores(ids: Array[int]) -> void:
	var em_ordem: Array[int] = ids.duplicate()
	em_ordem.sort()
	if em_ordem != _jogadores:
		_jogadores = em_ordem
		_jogadores_mudaram = true


## Não faz nada em quem só recebe os eventos.
func passo(tempo: float) -> void:
	if _sorteio == null:
		return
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


func _comecar_turno(tempo: float) -> void:
	_blocos = Roteiro.criar(_programas, _marcas, _quantos_blocos, _sorteio)
	_comecar_bloco(1, tempo)


func _comecar_bloco(numero: int, tempo: float) -> void:
	var novo_diretor: int = _jogadores[(numero - 1) % _jogadores.size()]
	_enviar(TODOS, [Evento.BLOCO, numero, _quantos_blocos, novo_diretor, tempo + _segundos_por_bloco])
	var pares: PackedInt32Array = []
	for marca: int in _blocos[numero - 1].objetos:
		pares.append_array([marca, _blocos[numero - 1].objetos[marca]])
	_enviar(novo_diretor, [Evento.ROTEIRO, _blocos[numero - 1].programa, pares])
	_marca_avisada = NENHUM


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
