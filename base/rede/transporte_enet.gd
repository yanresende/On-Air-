extends RefCounted
## Único arquivo que conhece a ENet. Devolve um MultiplayerPeer, ou null se falhar.


static func criar(porta: int, maximo_de_convidados: int) -> MultiplayerPeer:
	var par: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	return par if par.create_server(porta, maximo_de_convidados) == OK else null


static func entrar(ip: String, porta: int) -> MultiplayerPeer:
	var par: ENetMultiplayerPeer = ENetMultiplayerPeer.new()
	return par if par.create_client(ip, porta) == OK else null


## Quanto esperar por um jogador que parou de responder antes de considerar que ele caiu.
static func limitar_silencio(par: MultiplayerPeer, id: int, milissegundos: int) -> void:
	# A Steam tem o próprio limite, de cerca de 10 segundos.
	if par is not ENetMultiplayerPeer:
		return
	var conexao: ENetPacketPeer = (par as ENetMultiplayerPeer).get_peer(id)
	if conexao != null:
		conexao.set_timeout(0, milissegundos, milissegundos)
