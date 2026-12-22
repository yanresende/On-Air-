extends "res://testes/caso_com_rede.gd"

const ITEM: int = 1
const MEIO: Vector2 = Vector2(500, 300)


func teste_dois_pedidos_no_mesmo_passo() -> void:
	var mundo: Mundo = _mundo_com_dois(MEIO, MEIO)
	var pegar: Mundo.Pedido = Mundo.Pedido.new(Mundo.Tipo.PEGAR, ITEM)
	mundo.passo(Partida.PASSO, { CONVIDADO: [pegar], 1: [pegar] } as Dictionary[int, Array])
	verificar_igual(mundo.objetos[ITEM].dono, CONVIDADO, "fica com quem pediu primeiro")
	verificar_igual(mundo.objeto_na_mao(1), Mundo.NENHUM, "o outro fica sem nada")


func teste_pedido_de_longe() -> void:
	var mundo: Mundo = _mundo_com_dois(MEIO + Vector2(ALCANCE + 1.0, 0), MEIO + Vector2(ALCANCE - 1.0, 0))
	mundo.pegar(1, ITEM)
	verificar_igual(mundo.objetos[ITEM].dono, Mundo.NENHUM, "fora do alcance")
	mundo.pegar(CONVIDADO, ITEM)
	verificar_igual(mundo.objetos[ITEM].dono, CONVIDADO, "dentro do alcance")


func teste_pedido_com_a_mao_ocupada() -> void:
	var mundo: Mundo = _mundo_com_dois(MEIO, MEIO)
	mundo.adicionar_objeto(2, MEIO)
	mundo.pegar(1, ITEM)
	mundo.pegar(1, 2)
	verificar_igual(mundo.objeto_na_mao(1), ITEM, "continua com o primeiro")
	verificar_igual(mundo.objetos[2].dono, Mundo.NENHUM, "o segundo continua livre")


func teste_soltar_so_o_que_esta_na_mao() -> void:
	var mundo: Mundo = _mundo_com_dois(MEIO, MEIO)
	mundo.pegar(1, ITEM)
	mundo.soltar(CONVIDADO, ITEM)
	verificar_igual(mundo.objetos[ITEM].dono, 1, "ninguém solta o item do outro")
	mundo.posicoes[1] = Vector2(100, 100)
	mundo.soltar(1, ITEM)
	verificar_igual(mundo.objetos[ITEM].dono, Mundo.NENHUM, "solto")
	verificar_igual(mundo.objetos[ITEM].posicao, Vector2(100, 100), "cai onde o jogador está")


func teste_quem_sai_deixa_o_item() -> void:
	var mundo: Mundo = _mundo_com_dois(MEIO, MEIO)
	mundo.pegar(1, ITEM)
	mundo.remover(1)
	verificar_igual(mundo.objetos[ITEM].dono, Mundo.NENHUM, "o item não some com o jogador")


func teste_pegar_aparece_na_hora_e_e_confirmado() -> void:
	_ligar_com_item(9, 0, 0.0)
	_apertar([CONVIDADO])
	verificar_igual(_dono(CONVIDADO), CONVIDADO, "aparece na mão no mesmo passo")
	verificar_igual(_dono(1), Mundo.NENHUM, "o anfitrião ainda não sabe")
	_andar(60, false)
	verificar_igual(_dono(1), CONVIDADO, "o anfitrião aceitou")
	verificar_igual(_dono(CONVIDADO), CONVIDADO, "continua na mão")


func teste_pegar_recusado_e_desfeito() -> void:
	_ligar_com_item(9, 0, 0.0)
	_apertar([1, CONVIDADO])
	verificar_igual(_dono(CONVIDADO), CONVIDADO, "o convidado acha que pegou")
	_andar(60, false)
	verificar_igual(_dono(1), 1, "o pedido do anfitrião chegou primeiro")
	verificar_igual(_dono(CONVIDADO), 1, "a tela do convidado é corrigida")


func teste_soltar_andando_cai_no_mesmo_lugar() -> void:
	_ligar_com_item(6, 3, 0.05)
	_apertar([CONVIDADO])
	_andar(45, true)
	_apertar([CONVIDADO], true)
	var onde: Vector2 = _mundos[CONVIDADO].objetos[ITEM].posicao
	verificar_igual(_dono(CONVIDADO), Mundo.NENHUM, "solto na hora")
	_andar(60, true)
	verificar_igual(_mundos[1].objetos[ITEM].posicao, onde, "mesmo lugar no anfitrião")
	verificar_igual(_mundos[CONVIDADO].objetos[ITEM].posicao, onde, "o item não pula no convidado")


func teste_passar_o_item() -> void:
	_ligar_com_item(5, 0, 0.0)
	for vez: int in 3:
		for id: int in [1, CONVIDADO]:
			_apertar([id])
			_andar(30, false)
			verificar(_dono(1) == id and _dono(CONVIDADO) == id, "%d pegou nas duas telas" % id)
			_apertar([id])
			_andar(30, false)


func teste_disputas_nunca_duplicam_nem_somem() -> void:
	_ligar_com_item(5, 4, 0.05)
	var vitorias: Dictionary[int, int] = { 1: 0, CONVIDADO: 0 }
	for vez: int in 200:
		# O convidado aperta um pouco antes ou junto, para os dois ganharem às vezes.
		_apertar([CONVIDADO])
		_andar(_sorteio.randi_range(0, 12), false)
		_apertar([1])
		_andar(40, false)
		var dono: int = _dono(1)
		verificar(dono != Mundo.NENHUM and _dono(CONVIDADO) == dono, "disputa %d: um dono só" % vez)
		if dono == Mundo.NENHUM:
			return
		vitorias[dono] += 1
		_apertar([dono])
		_andar(40, false)
		verificar(_dono(1) == Mundo.NENHUM and _dono(CONVIDADO) == Mundo.NENHUM, "disputa %d: solto" % vez)
	verificar(vitorias[1] > 0 and vitorias[CONVIDADO] > 0, "os dois ganham às vezes: %s" % vitorias)


func teste_apertar_sem_parar_termina_igual() -> void:
	_ligar_com_item(5, 4, 0.05)
	var trocas: Array[int] = [0]
	_mundos[1].objeto_mudou.connect(func(_id: int) -> void: trocas[0] += 1)
	for i: int in 3000:
		for id: int in [1, CONVIDADO]:
			if _sorteio.randf() < 0.15:
				_apertando.append(id)
		_andar(1, i % 200 < 40)
	_andar(60, false)
	verificar(trocas[0] > 100, "houve bastante disputa (%d trocas)" % trocas[0])
	verificar_igual(_dono(CONVIDADO), _dono(1), "mesmo dono")
	verificar_igual(_mundos[CONVIDADO].objetos[ITEM].posicao, _mundos[1].objetos[ITEM].posicao, "mesmo lugar")


func teste_anfitriao_recusa_pedidos_falsos() -> void:
	_ligar_com_item(0, 0, 0.0)
	_mundos[1].posicoes[CONVIDADO] = Vector2.ZERO
	var tipo: int = Partida.Mensagem.PEDIDO
	var falsos: Array[Array] = [
		[tipo, 1, 0, Mundo.Tipo.PEGAR, ITEM, Vector2.ZERO],
		[tipo, 2, 999999, Mundo.Tipo.PEGAR, ITEM, Vector2.ZERO],
		[tipo, 3, 0, Mundo.Tipo.PEGAR, 55, Vector2.ZERO],
		[tipo, 4, 0, Mundo.Tipo.SOLTAR, ITEM, Vector2.ZERO],
		[tipo, 5, 0, 9, ITEM, Vector2.ZERO],
		[tipo, 6, 0, Mundo.Tipo.PEGAR, Vector2.ZERO],
		[tipo, 6, 0, Mundo.Tipo.ARREMESSAR, ITEM, Vector2(100, 0)],
		[tipo, "7", 0, Mundo.Tipo.PEGAR, ITEM, Vector2.ZERO],
	]
	for mensagem: Array in falsos:
		_partidas[1].receber(CONVIDADO, mensagem)
	_partidas[1].receber(77, [tipo, 1, 0, Mundo.Tipo.PEGAR, ITEM, Vector2.ZERO])
	for i: int in Partida.ESPERA_DO_PEDIDO + 5:
		_partidas[1].passo(Vector2.ZERO)
	verificar_igual(_dono(1), Mundo.NENHUM, "ninguém pegou")
	verificar_igual(_mundos[1].objetos.size(), 1, "continua um item só")


func _mundo_com_dois(primeiro: Vector2, segundo: Vector2) -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.posicoes = { 1: primeiro, CONVIDADO: segundo } as Dictionary[int, Vector2]
	mundo.adicionar_objeto(ITEM, MEIO)
	return mundo


## Os dois jogadores começam sobre o item, já com o mundo igual dos dois lados.
func _ligar_com_item(atraso: int, variacao: int, perda: float) -> void:
	_ligar(atraso, variacao, perda)
	for mundo: Mundo in _mundos.values():
		mundo.adicionar_objeto(ITEM, MEIO)
	_mundos[1].posicoes[1] = MEIO
	_mundos[1].posicoes[CONVIDADO] = MEIO
	_andar(60, false)


func _apertar(ids: Array[int], mexendo: bool = false) -> void:
	_apertando = ids
	_andar(1, mexendo)


func _dono(tela: int) -> int:
	return _mundos[tela].objetos[ITEM].dono
