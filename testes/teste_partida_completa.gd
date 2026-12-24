extends "res://testes/caso_com_turno.gd"

const Audiencia: GDScript = preload("res://tv/audiencia.gd")

var _sinais: Dictionary[int, Array] = {}


func teste_estrelas_conforme_a_media() -> void:
	for caso: Array in [[0.0, 0], [19.9, 0], [20.0, 1], [39.9, 1], [40.0, 2], [64.9, 2], [65.0, 3], [100.0, 3]]:
		verificar_igual(Audiencia.estrelas(caso[0]), caso[1], "média %s" % caso[0])


func teste_tres_partidas_seguidas_terminam_iguais() -> void:
	_ligar_turnos(5, 3, 0.05)
	_preparar_mundos()
	_turnos[1]._segundos_por_bloco = 15.0
	for partida: int in 3:
		if partida > 0:
			_voltar_a_fase()
			for id: int in _turnos:
				_turnos[id].confirmar()
		for bloco: int in range(1, 5):
			_andar_com_turno(30)
			verificar_igual(_turnos[CONVIDADO].bloco, bloco, "partida %d" % partida)
			if partida == 1:
				_montar_o_palco()
			_andar_com_turno(15 * 60 - 30)
		_andar_com_turno(60)
		for id: int in _turnos:
			verificar_igual(_turnos[id].fase, Turno.Fase.RESULTADO, "fim da partida %d na tela de %d" % [partida, id])
		verificar_igual(_turnos[CONVIDADO].media, _turnos[1].media, "mesma média")
		verificar_igual(_turnos[CONVIDADO].estrelas, _turnos[1].estrelas, "mesmas estrelas")
		# Sem montar nada, a audiência fica abaixo da primeira estrela.
		verificar_igual(_turnos[1].estrelas, 3 if partida == 1 else 0, "partida %d, média %s" % [partida, _turnos[1].media])
		if partida == 1:
			for id: int in Fases.objetos(1):
				_mundos[1].objetos[id].posicao = Vector2(97, 450)


func teste_precisa_dos_dois_para_comecar() -> void:
	_ligar_turnos(4, 2, 0.02)
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].fase, Turno.Fase.INICIO, "espera")
	_turnos[1].receber_pedido(99, [Turno.Pedido.PRONTO, 1])
	for vez: int in 3:
		_turnos[1].confirmar()
		_andar_com_turno(30)
	verificar_igual(_turnos[1].fase, Turno.Fase.INICIO, "um confirmando três vezes não basta")
	_turnos[CONVIDADO].confirmar()
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_turnos[id].fase, Turno.Fase.NO_AR, "no ar na tela de %d" % id)


func teste_queda_no_resultado_so_espera() -> void:
	_ligar_turnos(0, 0, 0.0)
	_andar_com_turno(PASSOS_DO_BLOCO * 4 + 60)
	_turnos[1].atualizar_jogadores([1] as Array[int])
	_andar_com_turno(5)
	verificar_igual(_turnos[1].fase, Turno.Fase.ESPERANDO, "a partida já tinha acabado")


func teste_sinal_aparece_para_os_dois() -> void:
	_ligar_turnos(4, 2, 0.02)
	_preparar_mundos()
	_ouvir_sinais()
	# No começo da partida os objetos vão para lugares sorteados.
	_andar_com_turno(30)
	# [onde está, o que sinaliza]
	for caso: Array in [
		[_mundos[1].objetos[2].posicao, [Mundo.Alvo.OBJETO, 2]],
		[_predio.marcas[23], [Mundo.Alvo.ENCAIXE, 23]],
		[_predio.camarim.get_center(), [Mundo.Alvo.AREA, Estudio.USO_CAMARIM]],
		[Vector2(420, 300), [Mundo.Alvo.LUGAR, 0]],
	]:
		_mundos[1].posicoes[CONVIDADO] = caso[0]
		_andar_com_turno(60)
		var alvo: Array[int] = _mundos[CONVIDADO].alvo_do_sinal(CONVIDADO)
		verificar_igual(alvo, caso[1], "alvo em %s" % caso[0])
		_turnos[CONVIDADO].sinalizar(alvo)
		_andar_com_turno(30)
		for id: int in _turnos:
			verificar_igual(_sinais[id].size(), 1, "um sinal na tela de %d" % id)
			if not _sinais[id].is_empty():
				verificar_igual(_sinais[id][0].slice(0, 3), [CONVIDADO] + caso[1], "sinal na tela de %d" % id)
			_sinais[id].clear()


func teste_sinais_falsos_ou_em_excesso_sao_recusados() -> void:
	_ligar_turnos(0, 0, 0.0)
	_preparar_mundos()
	_ouvir_sinais()
	_mundos[1].posicoes[CONVIDADO] = Vector2(420, 300)
	for falso: Array in [[], ["x"], [Turno.Pedido.SINAL], [Turno.Pedido.SINAL, "1", 2], [7, 1, 1],
			[Turno.Pedido.SINAL, Mundo.Alvo.OBJETO, 99], [Turno.Pedido.SINAL, Mundo.Alvo.OBJETO, 4],
			[Turno.Pedido.SINAL, Mundo.Alvo.ENCAIXE, 9], [Turno.Pedido.SINAL, Mundo.Alvo.AREA, 2],
			[Turno.Pedido.SINAL, 9, 1], [Turno.Pedido.SINAL, Mundo.Alvo.LUGAR, 5]]:
		_turnos[1].receber_pedido(CONVIDADO, falso)
		_andar_com_turno(2)
	verificar_igual(_sinais[1].size(), 0, "nenhum sinal falso")
	for i: int in 60:
		_turnos[CONVIDADO].sinalizar([Mundo.Alvo.LUGAR, 0] as Array[int])
		_andar_com_turno(1)
	verificar(_sinais[1].size() in [2, 3], "apertar sem parar não enche a tela (%d)" % _sinais[1].size())


func _preparar_mundos() -> void:
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = _predio.marcas
		mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
		mundo.areas_de_uso = _predio.areas_de_uso
		for id: int in Fases.objetos(1):
			mundo.adicionar_objeto(id, _predio.deposito.position + Vector2(id * 30, 120))
	for id: int in _mundos[1].posicoes:
		_mundos[1].posicoes[id] = Vector2(420, 300)


## Põe tudo no lugar certo, sem passar pelos jogadores.
func _montar_o_palco() -> void:
	_vestir_certo()
	for id: int in Fases.objetos(1):
		_mundos[1].objetos[id].posicao = Vector2(97, 450)
	var certos: Dictionary[int, int] = _turnos[1]._certos
	for marca: int in certos:
		_mundos[1].objetos[certos[marca]].posicao = _predio.marcas[marca]


func _ouvir_sinais() -> void:
	for id: int in _turnos:
		_sinais[id] = []
		_turnos[id].sinalizado.connect(_anotar_sinal.bind(id))


func _anotar_sinal(jogador: int, tipo: int, alvo: int, lugar: Vector2, tela: int) -> void:
	_sinais[tela].append([jogador, tipo, alvo, lugar])
