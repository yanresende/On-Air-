extends RefCounted
## Cria uma sala ou entra em uma, e avisa quem está conectado.
## O resto do jogo usa só esta classe e não sabe qual é o tipo de conexão.

signal entrou
signal jogadores_mudaram(ids: Array[int])
## A tentativa falhou ou a sala acabou. A mensagem pode ser mostrada ao jogador.
signal saiu(mensagem: String)

enum Estado { FORA, CONECTANDO, DENTRO }

const TransporteEnet: GDScript = preload("res://base/rede/transporte_enet.gd")
const PORTA_PADRAO: int = 24680
const MAXIMO_DE_JOGADORES: int = 2
const ESPERA_MAXIMA: float = 5.0

var estado: Estado = Estado.FORA

var _api: MultiplayerAPI
var _espera: float = 0.0
var _endereco: String = ""


func _init(api: MultiplayerAPI) -> void:
	_api = api
	_api.peer_connected.connect(_ao_mudar_jogadores)
	_api.peer_disconnected.connect(_ao_mudar_jogadores)
	_api.connected_to_server.connect(_ao_entrar)
	_api.connection_failed.connect(_ao_falhar)
	_api.server_disconnected.connect(_ao_perder_anfitriao)


func criar(porta: int = PORTA_PADRAO) -> void:
	if estado != Estado.FORA:
		return
	var par: MultiplayerPeer = TransporteEnet.criar(porta, MAXIMO_DE_JOGADORES - 1)
	if par == null:
		saiu.emit("Não foi possível criar a sala. Talvez já exista uma aberta neste PC.")
		return
	_api.multiplayer_peer = par
	_ao_entrar()


func entrar(endereco: String, porta: int = PORTA_PADRAO) -> void:
	if estado != Estado.FORA:
		return
	_endereco = endereco.strip_edges()
	if _endereco == "":
		saiu.emit("Digite o endereço da sala.")
		return
	var ip: String = _endereco
	if not ip.is_valid_ip_address():
		ip = IP.resolve_hostname(_endereco, IP.TYPE_IPV4)
	if ip == "":
		saiu.emit("O endereço \"%s\" não foi encontrado. Confira se digitou certo." % _endereco)
		return
	var par: MultiplayerPeer = TransporteEnet.entrar(ip, porta)
	if par == null:
		saiu.emit("Não foi possível iniciar a conexão com %s." % _endereco)
		return
	_espera = 0.0
	estado = Estado.CONECTANDO
	_api.multiplayer_peer = par


## Chamar a cada quadro: desiste se ninguém responder a tempo.
func atualizar(delta: float) -> void:
	if estado != Estado.CONECTANDO:
		return
	_espera += delta
	if _espera >= ESPERA_MAXIMA:
		_ao_falhar()


func sair() -> void:
	estado = Estado.FORA
	_api.multiplayer_peer.close()
	_api.multiplayer_peer = OfflineMultiplayerPeer.new()


func sou_anfitriao() -> bool:
	return estado == Estado.DENTRO and _api.is_server()


## Ids de todos na sala, inclusive o próprio. O anfitrião é sempre o 1.
func jogadores() -> Array[int]:
	var ids: Array[int] = []
	if estado == Estado.DENTRO:
		ids.append(_api.get_unique_id())
		ids.append_array(_api.get_peers())
		ids.sort()
	return ids


func _ao_entrar() -> void:
	estado = Estado.DENTRO
	entrou.emit()
	jogadores_mudaram.emit(jogadores())


func _ao_mudar_jogadores(_id: int) -> void:
	if estado == Estado.DENTRO:
		jogadores_mudaram.emit(jogadores())


func _ao_falhar() -> void:
	if estado != Estado.CONECTANDO:
		return
	sair()
	saiu.emit("Não foi possível entrar em %s. Confira o endereço, se a sala está aberta e se ainda há vaga."
			% _endereco)


func _ao_perder_anfitriao() -> void:
	if estado != Estado.DENTRO:
		return
	sair()
	saiu.emit("A conexão com o anfitrião terminou.")
