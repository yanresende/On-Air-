extends "res://testes/caso_com_enet.gd"
## O fluxo da Steam sem a Steam: uma Steam falsa guarda as salas e os convites,
## e a conexão por baixo é ENet.


## As salas que as Steams falsas de todos os jogadores enxergam.
class Servidor:
	var membros: Dictionary[int, Array] = {}
	var dados: Dictionary[int, Dictionary] = {}
	var clientes: Dictionary[int, SteamFalsa] = {}
	var maximo: int = 0


class SteamFalsa:
	signal lobby_created(resultado: int, sala: int)
	signal lobby_joined(sala: int, permissoes: int, trancada: bool, resposta: int)
	signal lobby_invite(amigo: int, sala: int, jogo: int)
	signal join_requested(sala: int, amigo: int)

	var servidor: Servidor
	var conta: int
	var aberta: bool = true
	var responde: bool = true
	var _respostas: Array[Callable] = []

	func _init(novo_servidor: Servidor, nova_conta: int) -> void:
		servidor = novo_servidor
		conta = nova_conta
		servidor.clientes[conta] = self

	func steamInitEx(_app: int, _embutir: bool) -> Dictionary:
		return { "status": 0 if aberta else 2 }

	func initRelayNetworkAccess() -> void:
		pass

	func run_callbacks() -> void:
		var prontas: Array[Callable] = _respostas
		_respostas = []
		for resposta: Callable in prontas:
			resposta.call()

	func createLobby(_tipo: int, maximo: int) -> void:
		if not responde:
			return
		var sala: int = 900 + conta
		servidor.membros[sala] = [conta]
		servidor.dados[sala] = {}
		servidor.maximo = maximo
		_respostas.append(func() -> void:
			lobby_created.emit(1, sala)
			lobby_joined.emit(sala, 0, false, 1))

	func joinLobby(sala: int) -> void:
		var resposta: int = 1
		if not servidor.membros.has(sala):
			resposta = 2
		elif servidor.membros[sala].size() >= servidor.maximo:
			resposta = 4
		else:
			servidor.membros[sala].append(conta)
		_respostas.append(func() -> void: lobby_joined.emit(sala, 0, false, resposta))

	func leaveLobby(sala: int) -> void:
		servidor.membros[sala].erase(conta)
		if servidor.membros[sala].is_empty():
			servidor.membros.erase(sala)

	func setLobbyData(sala: int, chave: String, valor: String) -> void:
		servidor.dados[sala][chave] = valor

	func getLobbyData(sala: int, chave: String) -> String:
		return servidor.dados[sala].get(chave, "")

	func getNumLobbyMembers(sala: int) -> int:
		return servidor.membros[sala].size()

	func getLobbyMemberByIndex(sala: int, i: int) -> int:
		return servidor.membros[sala][i]

	func getFriendCount(_tipo: int) -> int:
		return 3

	func getFriendByIndex(i: int, _tipo: int) -> int:
		return [30, 20, 10][i]

	func getFriendPersonaState(amigo: int) -> int:
		return 0 if amigo == 20 else 1

	func getFriendPersonaName(amigo: int) -> String:
		return { 10: "Ana", 20: "Bia", 30: "caio" }.get(amigo, "")

	func inviteUserToLobby(sala: int, amigo: int) -> bool:
		var outro: SteamFalsa = servidor.clientes[amigo]
		outro._respostas.append(func() -> void: outro.lobby_invite.emit(conta, sala, 480))
		return true


class TransporteFalso extends "res://base/rede/transporte_steam.gd":
	var conta_de_quem_chega: int = 0

	func _criar_par() -> MultiplayerPeer:
		return ENetMultiplayerPeer.new()

	func _abrir_conexao(par: MultiplayerPeer, anfitriao: bool) -> Error:
		var enet: ENetMultiplayerPeer = par
		return enet.create_server(PORTA) if anfitriao else enet.create_client("127.0.0.1", PORTA)

	func _conta_de(_par: MultiplayerPeer, _id: int) -> int:
		return conta_de_quem_chega


var _servidor: Servidor = Servidor.new()
var _salas: Array[SalaDeRede] = []
var _transportes: Dictionary[int, TransporteFalso] = {}
var _convites: Array[Array] = []


func teste_convidar_e_entrar() -> void:
	var anfitriao: SalaDeRede = _com_steam(10)
	var convidado: SalaDeRede = _com_steam(30)
	convidado.iniciar_steam()
	anfitriao.criar_pela_steam()
	_esperar_steam(func() -> bool: return anfitriao.sou_anfitriao())
	verificar(anfitriao.pode_convidar(), "a sala da Steam permite convidar")
	verificar_igual(anfitriao.amigos(), { 10: "Ana", 30: "caio" } as Dictionary[int, String], "só amigos online")

	verificar(anfitriao.convidar(30), "convite enviado")
	_esperar_steam(func() -> bool: return not _convites.is_empty())
	verificar_igual(_convites, [["Ana", 910]] as Array[Array], "o convidado vê quem convidou")
	_transportes[10].conta_de_quem_chega = 30
	convidado.entrar_pela_steam(_convites[0][1])
	_esperar_steam(func() -> bool: return anfitriao.jogadores().size() == 2 and convidado.jogadores().size() == 2)
	verificar_igual(anfitriao.jogadores(), convidado.jogadores(), "os dois na mesma sala")
	verificar_igual(anfitriao.jogadores().size(), 2, "dois jogadores")
	anfitriao.atualizar(SalaDeRede.PRAZO_PARA_ESTAR_NA_SALA + 1.0)
	verificar_igual(anfitriao.jogadores().size(), 2, "o convidado não é expulso")

	convidado.sair()
	verificar_igual(_servidor.membros[910], [10], "quem sai deixa a vaga livre na Steam")
	_encerrar()


func teste_quem_nao_esta_na_sala_e_expulso() -> void:
	var anfitriao: SalaDeRede = _com_steam(10)
	anfitriao.criar_pela_steam()
	_esperar_steam(func() -> bool: return anfitriao.sou_anfitriao())
	_transportes[10].conta_de_quem_chega = 666
	var intruso: SalaDeRede = _nova()
	intruso.entrar("127.0.0.1", PORTA)
	_esperar_steam(func() -> bool: return intruso.jogadores().size() == 2 and anfitriao.jogadores().size() == 2)
	anfitriao.atualizar(SalaDeRede.PRAZO_PARA_ESTAR_NA_SALA - 0.1)
	verificar_igual(anfitriao.jogadores().size(), 2, "espera a Steam avisar que ele entrou")
	anfitriao.atualizar(0.2)
	_esperar_steam(func() -> bool: return not _mensagens.is_empty())
	verificar_igual(anfitriao.jogadores(), [1] as Array[int], "só o anfitrião na sala")
	verificar_igual(intruso.estado, SalaDeRede.Estado.FORA, "o intruso saiu")
	intruso.sair()
	_encerrar()


func teste_steam_fechada_avisa_e_o_endereco_continua() -> void:
	var sala: SalaDeRede = _com_steam(10)
	_servidor.clientes[10].aberta = false
	verificar(not sala.iniciar_steam(), "a Steam não inicia")
	sala.criar_pela_steam()
	verificar(_mensagens.size() == 1 and _mensagens[0].contains("Abra a Steam"), "mensagem clara: %s" % [_mensagens])
	sala.criar(PORTA)
	verificar(sala.sou_anfitriao() and not sala.pode_convidar(), "a sala por endereço funciona")
	_encerrar()


func teste_convite_que_nao_vale_mais() -> void:
	var sala: SalaDeRede = _com_steam(30)
	sala.entrar_pela_steam(12345)
	_esperar_steam(func() -> bool: return not _mensagens.is_empty())
	verificar_igual(_mensagens, ["Essa sala não existe mais. Peça outro convite."] as Array[String], "mensagem")
	verificar_igual(sala.estado, SalaDeRede.Estado.FORA, "volta ao menu")


func teste_convite_de_outro_jogo() -> void:
	_servidor.membros[555] = [99]
	_servidor.dados[555] = { "jogo": "outro" }
	_servidor.maximo = 4
	var sala: SalaDeRede = _com_steam(30)
	sala.entrar_pela_steam(555)
	_esperar_steam(func() -> bool: return not _mensagens.is_empty())
	verificar_igual(_mensagens, ["Esse convite é de outro jogo."] as Array[String], "mensagem")
	verificar_igual(_servidor.membros[555], [99], "sai da sala alheia")


func teste_steam_que_nao_responde() -> void:
	var sala: SalaDeRede = _com_steam(10)
	_servidor.clientes[10].responde = false
	sala.criar_pela_steam()
	sala.atualizar(SalaDeRede.ESPERA_MAXIMA_DA_STEAM + 0.1)
	verificar_igual(_mensagens.size(), 1, "avisa quando o tempo acaba")
	verificar_igual(sala.estado, SalaDeRede.Estado.FORA, "volta ao menu")


func _com_steam(conta: int) -> SalaDeRede:
	var transporte: TransporteFalso = TransporteFalso.new(SteamFalsa.new(_servidor, conta))
	_transportes[conta] = transporte
	var sala: SalaDeRede = _nova(transporte)
	sala.convite_recebido.connect(
			func(nome: String, convite: int) -> void: _convites.append([nome, convite]))
	_salas.append(sala)
	return sala


func _esperar_steam(pronto: Callable, limite_ms: int = 3000) -> void:
	_esperar(func() -> bool:
		for sala: SalaDeRede in _salas:
			sala.atualizar(0.0)
		return pronto.call(), limite_ms)


func _encerrar() -> void:
	_fechar(_salas)
	# As Steams falsas e o servidor apontam uns para os outros.
	_servidor.clientes.clear()
