extends RefCounted
## Cria uma sala ou entra em uma, e avisa quem está conectado.
## O resto do jogo usa só esta classe e não sabe qual é o tipo de conexão.

## Começou a tentar criar ou entrar. Termina em "entrou" ou "saiu".
signal tentando
signal entrou
signal jogadores_mudaram(ids: Array[int])
## Outro jogador saiu ou caiu, e a sala continua. Vem antes de jogadores_mudaram.
signal jogador_saiu(id: int)
## A tentativa falhou ou a sala acabou. A mensagem pode ser mostrada ao jogador.
signal saiu(mensagem: String)
## "de" é o id de quem enviou, informado pela conexão.
signal mensagem_recebida(de: int, mensagem: Array)
## Um amigo da Steam convidou. Para aceitar, chamar entrar_pela_steam(convite).
signal convite_recebido(nome: String, convite: int)

enum Estado { FORA, CONECTANDO, DENTRO }

const TransporteEnet: GDScript = preload("res://base/rede/transporte_enet.gd")
const TransporteSteam: GDScript = preload("res://base/rede/transporte_steam.gd")
const RedeRuim: GDScript = preload("res://base/rede/rede_ruim.gd")
const PORTA_PADRAO: int = 24680
const MAXIMO_DE_JOGADORES: int = 4
const ESPERA_MAXIMA: float = 5.0
## A Steam primeiro responde pela sala e depois acha um caminho entre as duas casas.
const ESPERA_MAXIMA_DA_STEAM: float = 25.0
## Quem conecta pode aparecer aqui um pouco antes de a Steam avisar que entrou na sala.
const PRAZO_PARA_ESTAR_NA_SALA: float = 5.0
const ANFITRIAO: int = 1

## Tempo sem resposta até considerar que o outro caiu. Na prática leva entre uma e duas
## vezes isso, porque a ENet só confere o limite ao tentar enviar de novo.
var silencio_maximo_ms: int = 5000
var estado: Estado = Estado.FORA
## Uma sala sem rede, em que ninguém mais entra.
var sozinho: bool = false
## Também sem rede, mas com várias pessoas neste PC.
var no_mesmo_pc: bool = false

var _api: SceneMultiplayer
var _steam: TransporteSteam
var _espera: float = 0.0
var _limite_da_espera: float = ESPERA_MAXIMA
var _mensagem_de_falha: String = ""
## Só no anfitrião pela Steam: há quanto tempo cada um está conectado sem estar na sala.
var _sem_convite: Dictionary[int, float] = {}
## Só existe quando a rede ruim simulada está ligada.
var _rede_ruim: RedeRuim


func _init(api: SceneMultiplayer, steam: TransporteSteam = null) -> void:
	_api = api
	_steam = steam if steam != null else TransporteSteam.new()
	_steam.conectou.connect(_ao_conectar_pela_steam)
	_steam.falhou.connect(_ao_falhar_a_steam)
	_steam.convite_recebido.connect(convite_recebido.emit)
	_steam.convite_aceito.connect(entrar_pela_steam)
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


func jogar_sozinho() -> void:
	if estado != Estado.FORA:
		return
	sozinho = true
	_entrar_sem_rede()


func jogar_no_mesmo_pc() -> void:
	if estado != Estado.FORA:
		return
	no_mesmo_pc = true
	_entrar_sem_rede()


func sem_rede() -> bool:
	return sozinho or no_mesmo_pc


func _entrar_sem_rede() -> void:
	_api.multiplayer_peer = OfflineMultiplayerPeer.new()
	_ao_entrar()


func entrar(endereco: String, porta: int = PORTA_PADRAO) -> void:
	if estado != Estado.FORA:
		return
	var limpo: String = endereco.strip_edges()
	if limpo == "":
		saiu.emit("Digite o endereço da sala.")
		return
	var ip: String = limpo
	if not ip.is_valid_ip_address():
		ip = IP.resolve_hostname(limpo, IP.TYPE_IPV4)
	if ip == "":
		saiu.emit("O endereço \"%s\" não foi encontrado. Confira se digitou certo." % limpo)
		return
	var par: MultiplayerPeer = TransporteEnet.entrar(ip, porta)
	if par == null:
		saiu.emit("Não foi possível iniciar a conexão com %s." % limpo)
		return
	_tentar(ESPERA_MAXIMA,
			"Não foi possível entrar em %s. Confira o endereço, se a sala está aberta e se ainda há vaga."
			% limpo)
	_api.multiplayer_peer = par


## Liga a Steam para receber convites. Falso se ela não está aberta.
func iniciar_steam() -> bool:
	return _steam.iniciar()


func criar_pela_steam() -> void:
	if estado != Estado.FORA:
		return
	_tentar(ESPERA_MAXIMA_DA_STEAM, "A Steam demorou demais para criar a sala. Tente de novo.")
	_steam.criar(MAXIMO_DE_JOGADORES)


## Aceitar um convite dentro de uma sala troca de sala.
func entrar_pela_steam(convite: int) -> void:
	if estado != Estado.FORA:
		sair()
		saiu.emit("")
	_tentar(ESPERA_MAXIMA_DA_STEAM, "Não foi possível conectar com o anfitrião pela Steam. Peça outro convite.")
	_steam.entrar(convite)


## Só dá para convidar em uma sala criada pela Steam.
func pode_convidar() -> bool:
	return sou_anfitriao() and _steam.em_sala()


## Amigos online: conta -> nome.
func amigos() -> Dictionary[int, String]:
	return _steam.amigos()


func convidar(conta: int) -> bool:
	return _steam.convidar(conta)


## Chamar a cada quadro: entrega as mensagens atrasadas de propósito e desiste de
## entrar se ninguém responder a tempo.
func atualizar(delta: float) -> void:
	_steam.atualizar()
	if _rede_ruim != null:
		_rede_ruim.avancar(delta)
	_conferir_convidados(delta)
	if estado != Estado.CONECTANDO:
		return
	_espera += delta
	if _espera >= _limite_da_espera:
		_ao_falhar()


func sair() -> void:
	estado = Estado.FORA
	sozinho = false
	no_mesmo_pc = false
	_sem_convite.clear()
	if _rede_ruim != null:
		_rede_ruim.esvaziar()
	_api.multiplayer_peer.close()
	_api.multiplayer_peer = OfflineMultiplayerPeer.new()
	_steam.sair()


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


func _tentar(limite: float, mensagem_de_falha: String) -> void:
	_espera = 0.0
	_limite_da_espera = limite
	_mensagem_de_falha = mensagem_de_falha
	estado = Estado.CONECTANDO
	tentando.emit()


func _ao_conectar_pela_steam(par: MultiplayerPeer, anfitriao: bool) -> void:
	_api.multiplayer_peer = par
	if anfitriao:
		_ao_entrar()


func _ao_falhar_a_steam(mensagem: String) -> void:
	_mensagem_de_falha = mensagem
	_ao_falhar()


func _ao_entrar() -> void:
	estado = Estado.DENTRO
	entrou.emit()
	jogadores_mudaram.emit(jogadores())


func _ao_chegar(id: int) -> void:
	if pode_convidar():
		_sem_convite[id] = 0.0
	# O convidado só tem ligação direta com o anfitrião.
	if _api.is_server() or id == ANFITRIAO:
		TransporteEnet.limitar_silencio(_api.multiplayer_peer, id, silencio_maximo_ms)
	if estado == Estado.DENTRO:
		jogadores_mudaram.emit(jogadores())


func _conferir_convidados(delta: float) -> void:
	for id: int in _sem_convite.keys():
		_sem_convite[id] += delta
		if _steam.pertence_a_sala(_api.multiplayer_peer, id):
			_sem_convite.erase(id)
		elif _sem_convite[id] >= PRAZO_PARA_ESTAR_NA_SALA:
			_sem_convite.erase(id)
			_api.disconnect_peer(id)


func _ao_sair_outro(id: int) -> void:
	_sem_convite.erase(id)
	# Sem o anfitrião a sala acaba: _ao_perder_anfitriao cuida disso.
	if estado == Estado.DENTRO and id != ANFITRIAO:
		jogador_saiu.emit(id)
		jogadores_mudaram.emit(jogadores())


func _ao_falhar() -> void:
	if estado != Estado.CONECTANDO:
		return
	sair()
	saiu.emit(_mensagem_de_falha)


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
