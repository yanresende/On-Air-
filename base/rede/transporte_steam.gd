extends RefCounted
## Único arquivo que conhece a Steam: salas, convites e a conexão entre os jogadores.
## Usa o GodotSteam pelo nome, e não direto, para o jogo abrir mesmo sem o plugin.

## A conexão está criada. "anfitriao" diz se a sala é desta tela.
signal conectou(par: MultiplayerPeer, anfitriao: bool)
signal falhou(mensagem: String)
## Um amigo convidou, com o jogo aberto.
signal convite_recebido(nome: String, sala: int)
## O jogador aceitou um convite pela própria Steam.
signal convite_aceito(sala: int)

## AppID público de teste da Valve (Spacewar).
const APP_ID: int = 480
## Muitos jogos em teste usam o mesmo AppID: esta marca separa as nossas salas.
const MARCA: String = "on_air"
const SO_AMIGOS: int = 1
const ONLINE_E_AMIGO: int = 4
const RESULTADO_OK: int = 1
const ENTRADA_OK: int = 1
const ENTRADA_NAO_EXISTE: int = 2
const ENTRADA_CHEIA: int = 4

var _steam: Object
var _iniciada: bool = false
var _sala: int = 0
var _criando: bool = false
var _entrando: bool = false


func _init(steam: Object = null) -> void:
	_steam = steam
	if _steam == null and Engine.has_singleton(&"Steam"):
		_steam = Engine.get_singleton(&"Steam")


## Pode ser chamada de novo: tenta outra vez se a Steam estava fechada.
func iniciar() -> bool:
	if _iniciada or _steam == null:
		return _iniciada
	var resposta: Dictionary = _steam.steamInitEx(APP_ID, false)
	_iniciada = resposta["status"] == 0
	if _iniciada:
		_steam.lobby_created.connect(_ao_criar)
		_steam.lobby_joined.connect(_ao_entrar)
		_steam.lobby_invite.connect(_ao_ser_convidado)
		_steam.join_requested.connect(func(sala: int, _amigo: int) -> void: convite_aceito.emit(sala))
		_steam.initRelayNetworkAccess()
	return _iniciada


## Chamar a cada quadro: a Steam só entrega respostas e convites aqui.
func atualizar() -> void:
	if _iniciada:
		_steam.run_callbacks()


func criar(maximo_de_jogadores: int) -> void:
	if not iniciar():
		falhou.emit(_motivo_sem_steam())
		return
	_criando = true
	_steam.createLobby(SO_AMIGOS, maximo_de_jogadores)


func entrar(sala: int) -> void:
	if not iniciar():
		falhou.emit(_motivo_sem_steam())
		return
	_entrando = true
	_steam.joinLobby(sala)


func sair() -> void:
	_criando = false
	_entrando = false
	if _sala != 0:
		_steam.leaveLobby(_sala)
		_sala = 0


func em_sala() -> bool:
	return _sala != 0


## A conexão da Steam aceita qualquer conta. Só quem está na sala pode jogar.
func pertence_a_sala(par: MultiplayerPeer, id: int) -> bool:
	var conta: int = _conta_de(par, id)
	for i: int in _steam.getNumLobbyMembers(_sala):
		if _steam.getLobbyMemberByIndex(_sala, i) == conta:
			return true
	return false


## Amigos online, em ordem alfabética: conta -> nome.
func amigos() -> Dictionary[int, String]:
	var contas: Array[int] = []
	var nomes: Dictionary[int, String] = {}
	for i: int in _steam.getFriendCount(ONLINE_E_AMIGO):
		var conta: int = _steam.getFriendByIndex(i, ONLINE_E_AMIGO)
		if _steam.getFriendPersonaState(conta) != 0:
			contas.append(conta)
			nomes[conta] = _steam.getFriendPersonaName(conta)
	contas.sort_custom(func(a: int, b: int) -> bool: return nomes[a].naturalnocasecmp_to(nomes[b]) < 0)
	var em_ordem: Dictionary[int, String] = {}
	for conta: int in contas:
		em_ordem[conta] = nomes[conta]
	return em_ordem


func convidar(conta: int) -> bool:
	return _sala != 0 and _steam.inviteUserToLobby(_sala, conta)


func _ao_criar(resultado: int, sala: int) -> void:
	if not _criando:
		# A resposta chegou depois de desistir.
		if resultado == RESULTADO_OK:
			_steam.leaveLobby(sala)
		return
	_criando = false
	if resultado != RESULTADO_OK:
		falhou.emit("A Steam não conseguiu criar a sala (código %d). Tente de novo." % resultado)
		return
	_sala = sala
	_steam.setLobbyData(sala, "jogo", MARCA)
	_conectar(_criar_par(), true)


## A Steam também avisa aqui quem acabou de criar a própria sala: esse caso é ignorado.
func _ao_entrar(sala: int, _permissoes: int, _trancada: bool, resposta: int) -> void:
	if not _entrando:
		if resposta == ENTRADA_OK and sala != _sala and not _criando:
			_steam.leaveLobby(sala)
		return
	_entrando = false
	if resposta != ENTRADA_OK:
		falhou.emit(_motivo_de_nao_entrar(resposta))
		return
	_sala = sala
	if _steam.getLobbyData(sala, "jogo") != MARCA:
		sair()
		falhou.emit("Esse convite é de outro jogo.")
		return
	_conectar(_criar_par(), false)


func _conectar(par: MultiplayerPeer, anfitriao: bool) -> void:
	if _abrir_conexao(par, anfitriao) != OK:
		sair()
		falhou.emit("A Steam não conseguiu abrir a conexão. Tente de novo.")
		return
	conectou.emit(par, anfitriao)


func _ao_ser_convidado(amigo: int, sala: int, jogo: int) -> void:
	# Os 24 primeiros bits do id do jogo são o AppID.
	if jogo & 0xFFFFFF == APP_ID:
		convite_recebido.emit(_steam.getFriendPersonaName(amigo), sala)


func _criar_par() -> MultiplayerPeer:
	return ClassDB.instantiate(&"SteamMultiplayerPeer")


func _abrir_conexao(par: MultiplayerPeer, anfitriao: bool) -> Error:
	return par.call(&"host_with_lobby" if anfitriao else &"connect_to_lobby", _sala)


func _conta_de(par: MultiplayerPeer, id: int) -> int:
	return par.call(&"get_steam_id_for_peer_id", id)


func _motivo_sem_steam() -> String:
	if _steam == null:
		return "O plugin da Steam não está disponível neste PC."
	return "Não foi possível falar com a Steam. Abra a Steam, entre na sua conta e tente de novo."


func _motivo_de_nao_entrar(resposta: int) -> String:
	match resposta:
		ENTRADA_NAO_EXISTE:
			return "Essa sala não existe mais. Peça outro convite."
		ENTRADA_CHEIA:
			return "A sala já está cheia."
	return "A Steam não deixou entrar na sala (código %d). Peça outro convite." % resposta
