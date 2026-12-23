extends "res://testes/caso_com_turno.gd"
## Os portões que abrem com peso na placa, e a catapulta que lança do pátio para a sala do meio.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const FASE: int = 8
const PEQUENO: int = 11
const GRANDE: int = 10
const PASSO: float = 1.0 / 60.0
const NO_PORTAO: Vector2 = Vector2(308, 222)
const NO_DEPOSITO: Vector2 = Vector2(150, 285)
const NO_MEIO: Vector2 = Vector2(430, 290)
## O portão do depósito e o da torre.
const VERDE: int = 0
const VERMELHO: int = 1

var _castelo: Estudio = Estudio.new("castelo")


func teste_portao_fechado_segura_e_aberto_deixa_passar() -> void:
	var mundo: Mundo = _patio()
	verificar(_atravessar(mundo, Vector2(290, 222)) > 320.0, "aberto, passa")
	for y: float in [150.0, 270.0]:
		verificar(_atravessar(mundo, Vector2(290, y)) < 301.0, "no muro em %d, não" % y)
	mundo.passagens[VERDE].mudar(Passagem.Estado.FECHADA, 0.0)
	verificar(_atravessar(mundo, Vector2(290, 222)) < 301.0, "fechado, ninguém cruza")
	verificar(_atravessar(mundo, Vector2(630, 235)) > 662.0, "o outro portão não muda")


func teste_a_placa_abre_o_portao_dela() -> void:
	_no_castelo()
	_por(1, NO_MEIO)
	_por(CONVIDADO, NO_DEPOSITO)
	_andar_com_turno(60 * 6)
	verificar_igual(_estados(), [Passagem.Estado.FECHADA, Passagem.Estado.FECHADA], "sem ninguém nas placas, fechados")
	_por(1, _castelo.novas_passagens()[VERDE].placa.get_center())
	_andar_com_turno(20)
	verificar_igual(_estados(), [Passagem.Estado.ABERTA, Passagem.Estado.FECHADA], "só o verde abriu")
	verificar_igual(_turnos[CONVIDADO].passagens[VERDE].estado, Passagem.Estado.ABERTA, "o convidado já sabe")
	_andar_com_turno(60 * 10)
	verificar_igual(_estados()[VERDE], Passagem.Estado.ABERTA, "enquanto alguém pisa, não fecha")
	_por(1, NO_MEIO)
	_andar_com_turno(20)
	verificar_igual(_estados()[VERDE], Passagem.Estado.AVISANDO, "avisa antes de fechar")
	_andar_com_turno(60 * 4)
	verificar_igual(_estados()[VERDE], Passagem.Estado.FECHADA, "e fecha")


func teste_um_movel_segura_a_placa_e_um_objeto_pequeno_nao() -> void:
	_no_castelo()
	_por(1, NO_MEIO)
	_por(CONVIDADO, NO_DEPOSITO)
	var na_placa: Vector2 = _castelo.novas_passagens()[VERMELHO].placa.get_center()
	for id: int in [PEQUENO, GRANDE]:
		_mundos[1].adicionar_objeto(id, na_placa, id == GRANDE)
		_andar_com_turno(60 * 5)
		verificar_igual(_estados()[VERMELHO], Passagem.Estado.ABERTA if id == GRANDE else Passagem.Estado.FECHADA, "objeto %d" % id)


func teste_ninguem_fica_preso_nem_debaixo_do_portao() -> void:
	_no_castelo()
	_por(1, NO_MEIO)
	_por(CONVIDADO, NO_PORTAO)
	_andar_com_turno(60 * 6)
	verificar_igual(_estados(), [Passagem.Estado.ABERTA, Passagem.Estado.FECHADA], "não fecha em cima de ninguém")
	for longe: Vector2 in [NO_DEPOSITO, Vector2(850, 320)]:
		_por(1, longe)
		_por(CONVIDADO, NO_DEPOSITO)
		_andar_com_turno(60)
		verificar_igual(_estados(), [Passagem.Estado.ABERTA, Passagem.Estado.ABERTA], "sem ninguém no meio, os dois abertos")
		_por(1, NO_MEIO)
		_andar_com_turno(60 * 6)
		verificar_igual(_estados(), [Passagem.Estado.FECHADA, Passagem.Estado.FECHADA], "com alguém de novo, fecham")


## Do meio, quem pisa na placa chega ao portão antes de ele fechar.
func teste_da_para_abrir_para_si() -> void:
	var portoes: Array[Passagem] = _castelo.novas_passagens()
	for equipe: int in range(1, 5):
		for portao: Passagem in portoes:
			var longe: float = portao.placa.get_center().distance_to(portao.cobre.get_center())
			verificar(longe / Ajustes.VELOCIDADE_DO_JOGADOR < _castelo.segundos_do_portao(equipe), "%d pessoas: %.0f pixels" % [equipe, longe])
		verificar(_castelo.segundos_do_portao(equipe) <= _castelo.segundos_do_portao(1), "sozinho, espera mais")


func teste_as_salas_tem_tudo_no_lugar() -> void:
	var no_meio: int = 0
	for lugar: Vector2 in _castelo.pontos_de_entrada:
		no_meio += int(_castelo.sala_das_placas.has_point(lugar))
		verificar(not _castelo.paredes.any(func(muro: Rect2) -> bool: return muro.has_point(lugar)), "%s fora dos muros" % lugar)
	verificar_igual(no_meio, 2, "metade da equipe na sala das placas")
	verificar(_castelo.sala_das_placas.has_point(_castelo.pontos_de_entrada[0]), "sozinho, começa nela")
	for portao: Passagem in _castelo.novas_passagens():
		verificar(_castelo.sala_das_placas.encloses(portao.placa), "a placa fica na sala")
	verificar(_castelo.sala_das_placas.has_point(_castelo.alvo) and _castelo.catapulta.end.x < 300.0, "lança do pátio para o meio")
	var areas: Array = _castelo.areas_de_uso.values() + [_castelo.deposito, _castelo.catapulta]
	for i: int in areas.size():
		for j: int in i:
			verificar(not (areas[i] as Rect2).intersects(areas[j]), "%s e %s separadas" % [areas[i], areas[j]])


func teste_a_catapulta_lanca_no_alvo_sem_quebrar() -> void:
	var mundo: Mundo = _patio()
	mundo.chance_de_quebrar = 1.0
	mundo.posicoes[1] = _castelo.catapulta.get_center() + Vector2(-20, 5)
	for id: int in [PEQUENO, 12]:
		_dar(mundo, 1, id)
		verificar(mundo.pode_lancar(1), "tem o que lançar")
		# Para onde ele mira não importa.
		mundo.arremessar(1, id, Vector2(-80, 0))
		_esperar(mundo)
		verificar(not mundo.objetos[id].quebrado and not mundo.objetos[id].guardado, "chegou inteiro")
	verificar_igual(mundo.objetos[PEQUENO].posicao, _castelo.alvo, "no alvo")
	verificar_igual(mundo.objetos[12].posicao, _castelo.alvo + Vector2(Mundo.ENTRE_LANCADOS, 0), "o segundo, ao lado")


func teste_a_catapulta_nao_lanca_o_que_e_grande() -> void:
	var mundo: Mundo = _patio()
	mundo.posicoes[1] = _castelo.catapulta.get_center()
	mundo.adicionar_objeto(GRANDE, mundo.posicoes[1], true)
	mundo.objetos[GRANDE].dono = 1
	verificar(not mundo.pode_lancar(1), "não lança")
	mundo.arremessar(1, GRANDE, Vector2(100, 0))
	verificar_igual(mundo.objetos[GRANDE].dono, 1, "continua na mão")
	_dar(mundo, 1, PEQUENO)
	mundo.objetos[GRANDE].dono = Mundo.NENHUM
	mundo.posicoes[1] = Vector2(400, 260)
	verificar(not mundo.pode_lancar(1), "longe da catapulta, também não")


func teste_so_quem_esta_no_alvo_agarra_o_lancado() -> void:
	for lugar: Vector2 in [Vector2(330, 340), _castelo.alvo + Vector2(10, 0)]:
		var mundo: Mundo = _patio()
		mundo.adicionar(2)
		mundo.posicoes[1] = _castelo.catapulta.get_center()
		mundo.posicoes[2] = lugar
		_dar(mundo, 1, PEQUENO)
		mundo.arremessar(1, PEQUENO, Vector2.RIGHT)
		_esperar(mundo)
		verificar_igual(mundo.objetos[PEQUENO].dono, 2 if lugar.x > 500.0 else Mundo.NENHUM, "em %s" % lugar)


func teste_o_lancamento_do_convidado_aparece_na_hora() -> void:
	_no_castelo()
	for id: int in _mundos:
		_mundos[id].posicoes[CONVIDADO] = _castelo.catapulta.get_center()
	var objeto: int = 12
	for id: int in _mundos:
		if not _mundos[id].objetos.has(objeto):
			_mundos[id].adicionar_objeto(objeto, Vector2.ZERO)
		_mundos[id].objetos[objeto].dono = CONVIDADO
	_partidas[CONVIDADO].passo(Vector2.ZERO, true)
	verificar(_mundos[CONVIDADO].objetos[objeto].voo != null, "o convidado já vê voando")
	_andar_com_turno(180)
	for id: int in _mundos:
		verificar(_mundos[id].objetos[objeto].posicao.distance_to(_castelo.alvo) < 1.0, "e cai no alvo na tela de %d" % id)


func _estados() -> Array:
	return _turnos[1].passagens.map(func(passagem: Passagem) -> int: return passagem.estado)


func _por(quem: int, lugar: Vector2) -> void:
	for mundo: Mundo in _mundos.values():
		mundo.posicoes[quem] = lugar


func _no_castelo() -> void:
	_ligar_turnos(3, 0, 0.0)
	_turnos[1]._pedidos.clear()
	for id: int in _turnos:
		_turnos[id].escolha_mudou.connect(func() -> void:
			_mundos[id].tirar_objetos()
			_preparar(_mundos[id])
			_mundos[id].passagens = _turnos[id].passagens
			_mundos[id].encaixes = Fases.encaixes(FASE))
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
	_andar_com_turno(30)


func _preparar(mundo: Mundo) -> void:
	mundo.aguas = _castelo.aguas
	mundo.areas_de_uso = _castelo.areas_de_uso
	mundo.paredes = _castelo.paredes
	mundo.limitar(_castelo.chao)
	mundo.catapulta = _castelo.catapulta
	mundo.alvo = _castelo.alvo
	mundo.velocidade_da_corrente = _castelo.velocidade_da_corrente()
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = Ajustes.VELOCIDADE_DO_ARREMESSO
	mundo.raio_de_captura = Ajustes.RAIO_DE_CAPTURA


func _patio() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	_preparar(mundo)
	mundo.passagens = _castelo.novas_passagens()
	return mundo


func _dar(mundo: Mundo, jogador: int, objeto: int) -> void:
	mundo.adicionar_objeto(objeto, mundo.posicoes[jogador])
	mundo.objetos[objeto].dono = jogador


func _esperar(mundo: Mundo) -> void:
	for i: int in 150:
		mundo.passo(PASSO, {} as Dictionary[int, Array])


func _atravessar(mundo: Mundo, de: Vector2) -> float:
	mundo.posicoes[1] = de
	for i: int in 30:
		mundo.mover_a(150.0, 1, Vector2.RIGHT, PASSO)
	return mundo.posicoes[1].x
