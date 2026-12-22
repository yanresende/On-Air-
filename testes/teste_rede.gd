extends "res://testes/caso_de_teste.gd"
## Usa conexões ENet de verdade, em uma porta diferente da do jogo.

const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const Opcoes: GDScript = preload("res://base/rede/opcoes.gd")
const PORTA: int = 24681

var _apis: Array[SceneMultiplayer] = []
var _mensagens: Array[String] = []


func teste_dois_jogadores_se_conectam() -> void:
	var anfitriao: SalaDeRede = _nova()
	var convidado: SalaDeRede = _nova()
	anfitriao.criar(PORTA)
	verificar_igual(anfitriao.jogadores(), [1] as Array[int], "anfitrião sozinho")
	convidado.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return anfitriao.jogadores().size() == 2 and convidado.jogadores().size() == 2)
	verificar_igual(anfitriao.jogadores().size(), 2, "jogadores vistos pelo anfitrião")
	verificar_igual(convidado.jogadores(), anfitriao.jogadores(), "os dois veem os mesmos ids")
	verificar(anfitriao.sou_anfitriao(), "quem criou é o anfitrião")
	verificar(not convidado.sou_anfitriao(), "quem entrou não é o anfitrião")
	_fechar([convidado, anfitriao])


func teste_mensagem_chega_com_o_remetente() -> void:
	var anfitriao: SalaDeRede = _nova()
	var convidado: SalaDeRede = _nova()
	var recebidas: Array[Array] = []
	anfitriao.mensagem_recebida.connect(
			func(de: int, mensagem: Array) -> void: recebidas.append([de, mensagem]))
	anfitriao.criar(PORTA)
	convidado.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return convidado.jogadores().size() == 2)
	convidado.enviar_rapido(1, [7, Vector2.RIGHT])
	_esperar(func() -> bool: return not recebidas.is_empty())
	verificar_igual(recebidas, [[convidado.meu_id(), [7, Vector2.RIGHT]]] as Array[Array], "mensagem")
	_fechar([convidado, anfitriao])


func teste_terceiro_jogador_nao_entra() -> void:
	var anfitriao: SalaDeRede = _nova()
	var convidado: SalaDeRede = _nova()
	var terceiro: SalaDeRede = _nova()
	anfitriao.criar(PORTA)
	convidado.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return convidado.jogadores().size() == 2)
	terceiro.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return terceiro.estado == SalaDeRede.Estado.DENTRO, 500)
	terceiro.atualizar(SalaDeRede.ESPERA_MAXIMA)
	verificar_igual(terceiro.estado, SalaDeRede.Estado.FORA, "o terceiro fica de fora")
	verificar_igual(_mensagens.size(), 1, "o terceiro recebe uma mensagem")
	verificar_igual(anfitriao.jogadores().size(), 2, "a sala continua com dois")
	_fechar([terceiro, convidado, anfitriao])


func teste_sala_que_nao_existe_avisa_e_permite_tentar_de_novo() -> void:
	var convidado: SalaDeRede = _nova()
	convidado.entrar("127.0.0.1", PORTA)
	convidado.atualizar(SalaDeRede.ESPERA_MAXIMA - 0.1)
	verificar_igual(_mensagens.size(), 0, "ainda esperando")
	convidado.atualizar(0.2)
	verificar_igual(_mensagens.size(), 1, "avisa uma vez quando o tempo acaba")
	verificar_igual(convidado.estado, SalaDeRede.Estado.FORA, "volta ao começo")

	var anfitriao: SalaDeRede = _nova()
	anfitriao.criar(PORTA)
	convidado.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return convidado.jogadores().size() == 2)
	verificar_igual(convidado.jogadores().size(), 2, "a segunda tentativa funciona")
	_fechar([convidado, anfitriao])


func teste_endereco_vazio_avisa() -> void:
	var convidado: SalaDeRede = _nova()
	convidado.entrar("   ", PORTA)
	verificar_igual(_mensagens, ["Digite o endereço da sala."] as Array[String], "mensagem")
	verificar_igual(convidado.estado, SalaDeRede.Estado.FORA, "não tenta conectar")


func teste_opcoes_da_linha_de_comando() -> void:
	var nenhuma: Opcoes = Opcoes.ler([])
	verificar(not nenhuma.anfitriao and not nenhuma.entrar, "sem opções, abre o menu")
	verificar(Opcoes.ler(["--anfitriao"]).anfitriao, "--anfitriao")
	var entrar: Opcoes = Opcoes.ler(["--entrar=10.0.0.5"])
	verificar(entrar.entrar, "--entrar=")
	verificar_igual(entrar.endereco, "10.0.0.5", "endereço")


func _nova() -> SalaDeRede:
	var api: SceneMultiplayer = SceneMultiplayer.new()
	api.root_path = ^"/root"
	_apis.append(api)
	var sala: SalaDeRede = SalaDeRede.new(api)
	sala.saiu.connect(func(mensagem: String) -> void: _mensagens.append(mensagem))
	return sala


func _esperar(pronto: Callable, limite_ms: int = 3000) -> void:
	var fim: int = Time.get_ticks_msec() + limite_ms
	while not pronto.call() and Time.get_ticks_msec() < fim:
		for api: SceneMultiplayer in _apis:
			api.poll()
		OS.delay_msec(5)


func _fechar(salas: Array[SalaDeRede]) -> void:
	for sala: SalaDeRede in salas:
		sala.sair()
