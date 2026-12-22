extends "res://testes/caso_com_enet.gd"

const Opcoes: GDScript = preload("res://base/rede/opcoes.gd")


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
	convidado.enviar(1, [7, Vector2.RIGHT], true)
	_esperar(func() -> bool: return not recebidas.is_empty())
	verificar_igual(recebidas, [[convidado.meu_id(), [7, Vector2.RIGHT]]] as Array[Array], "mensagem")
	_fechar([convidado, anfitriao])


func teste_sala_cheia_nao_aceita_mais_ninguem() -> void:
	var salas: Array[SalaDeRede] = [_nova()]
	salas[0].criar(PORTA)
	for vaga: int in range(1, SalaDeRede.MAXIMO_DE_JOGADORES):
		salas.append(_nova())
		salas[vaga].entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return salas.all(
			func(sala: SalaDeRede) -> bool: return sala.jogadores().size() == SalaDeRede.MAXIMO_DE_JOGADORES))
	for sala: SalaDeRede in salas:
		verificar_igual(sala.jogadores(), salas[0].jogadores(), "todos veem os mesmos jogadores")
	var sobrando: SalaDeRede = _nova()
	sobrando.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return sobrando.estado == SalaDeRede.Estado.DENTRO, 500)
	sobrando.atualizar(SalaDeRede.ESPERA_MAXIMA)
	verificar_igual(sobrando.estado, SalaDeRede.Estado.FORA, "quem sobra fica de fora")
	verificar_igual(_mensagens.size(), 1, "e recebe uma mensagem")
	verificar_igual(salas[0].jogadores().size(), SalaDeRede.MAXIMO_DE_JOGADORES, "a sala continua cheia")
	salas.append(sobrando)
	salas.reverse()
	_fechar(salas)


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
	var ruim: Opcoes = Opcoes.ler(["--atraso=150", "--perda=2"])
	verificar(ruim.atraso == 150.0 and ruim.perda == 2.0, "--atraso e --perda")
	var absurda: Opcoes = Opcoes.ler(["--atraso=-5", "--perda=300"])
	verificar(absurda.atraso == 0.0 and absurda.perda == 100.0, "valores fora do limite")
