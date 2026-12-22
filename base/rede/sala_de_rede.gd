extends RefCounted
## Cria uma sala ou entra em uma, e avisa quem está conectado.
## O resto do jogo usa só esta classe e não sabe qual é o tipo de conexão.

signal entrou
signal jogadores_mudaram(ids: Array[int])
## Outro jogador saiu ou caiu, e a sala continua. Vem antes de jogadores_mudaram.
signal jogador_saiu(id: int)
## A tentativa falhou ou a sala acabou. A mensagem pode ser mostrada ao jogador.
signal saiu(mensagem: String)
## "de" é o id de quem enviou, informado pela conexão.
signal mensagem_recebida(de: int, mensagem: Array)

enum Estado { FORA, CONECTANDO, DENTRO }

const TransporteEnet: GDScript = preload("res://base/rede/transporte_enet.gd")
const RedeRuim: GDScript = preload("res://base/rede/rede_ruim.gd")
const PORTA_PADRAO: int = 24680
const MAXIMO_DE_JOGADORES: int = 2
const ESPERA_MAXIMA: float = 5.0
const ANFITRIAO: int = 1

## Tempo sem resposta até considerar que o outro caiu. Na prática leva entre uma e duas
## vezes isso, porque a ENet só confere o limite ao tentar enviar de novo.
var silencio_maximo_ms: int = 5000
var estado: Estado = Estado.FORA

var _api: SceneMultiplayer
var _espera: float = 0.0
var _endereco: String = ""
## Só existe quando a rede ruim simulada está ligada.
var _rede_ruim: RedeRuim


func _init(api: SceneMultiplayer) -> void:
	_api = api
	_api.peer_connected.connect(_ao_chegar)
	_api.peer_disconnected.connect(_ao_sair_outro)
	_api.connected_to_server.connect(_ao_entrar)
	_api.connection_failed.connect(_ao_falhar)
	_api.server_disconnected.connect(_ao_perder_anfitriao)
	_api.peer_packet.connect(_ao_receber)


## Simula atraso e perda no que esta tela envia e no que recebe.
## Basta ligar em um dos lados; ligar nos dois soma os atrasos.
func simular_rede_ruim(atraso_ms: float, perda: float, semente: int) -> void:
	_rede_ruim = RedeRuim.new(atraso_ms, perda, semente)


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


## Chamar a cada quadro: entrega as mensagens atrasadas de propósito e desiste de
## entrar se ninguém responder a tempo.
func atualizar(delta: float) -> void:
	if _rede_ruim != null:
		_rede_ruim.avancar(delta)
	if estado != Estado.CONECTANDO:
		return
	_espera += delta
	if _espera >= ESPERA_MAXIMA:
		_ao_falhar()


func sair() -> void:
	estado = Estado.FORA
	if _rede_ruim != null:
		_rede_ruim.esvaziar()
	_api.multiplayer_peer.close()
	_api.multiplayer_peer = OfflineMultiplayerPeer.new()


func meu_id() -> int:
	return _api.get_unique_id()


## Mensagens confiáveis sempre chegam, e em ordem. As outras são mais rápidas,
## mas podem se perder ou chegar fora de ordem.
func enviar(para: int, mensagem: Array, confiavel: bool) -> void:
	# O primeiro byte diz se é confiável: quem recebe precisa saber para simular a perda.
	var bytes: PackedByteArray = [1 if confiavel else 0]
	bytes.append_array(var_to_bytes(mensagem))
	if _rede_ruim != null:
		_rede_ruim.atrasar(_enviar_bytes.bind(para, bytes, confiavel), confiavel)
	else:
		_enviar_bytes(para, bytes, confiavel)


func _enviar_bytes(para: int, bytes: PackedByteArray, confiavel: bool) -> void:
	if estado == Estado.DENTRO and para in _api.get_peers():
		_api.send_bytes(bytes, para, MultiplayerPeer.TRANSFER_MODE_RELIABLE
				if confiavel else MultiplayerPeer.TRANSFER_MODE_UNRELIABLE)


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


func _ao_chegar(id: int) -> void:
	# O convidado só tem ligação direta com o anfitrião.
	if _api.is_server() or id == ANFITRIAO:
		TransporteEnet.limitar_silencio(_api.multiplayer_peer, id, silencio_maximo_ms)
	if estado == Estado.DENTRO:
		jogadores_mudaram.emit(jogadores())


func _ao_sair_outro(id: int) -> void:
	# Sem o anfitrião a sala acaba: _ao_perder_anfitriao cuida disso.
	if estado == Estado.DENTRO and id != ANFITRIAO:
		jogador_saiu.emit(id)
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
	saiu.emit("O anfitrião saiu ou a conexão caiu. A sala foi encerrada.")


func _ao_receber(de: int, bytes: PackedByteArray) -> void:
	# Um byte de controle e pelo menos quatro da mensagem.
	if estado != Estado.DENTRO or bytes.size() < 5:
		return
	var mensagem: Variant = bytes_to_var(bytes.slice(1))
	if mensagem is not Array:
		return
	if _rede_ruim != null:
		_rede_ruim.atrasar(mensagem_recebida.emit.bind(de, mensagem), bytes[0] == 1)
	else:
		mensagem_recebida.emit(de, mensagem)
