extends "res://testes/caso_com_turno.gd"
## A ponte levadiça, as alavancas que a baixam antes da hora e a catapulta que lança por cima do fosso.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const FASE: int = 8
const PEQUENO: int = 11
const GRANDE: int = 10
const PASSO: float = 1.0 / 60.0
const NA_PONTE: Vector2 = Vector2(480, 265)

var _castelo: Estudio = Estudio.new("castelo")


func teste_so_se_cruza_pela_ponte_abaixada() -> void:
	var mundo: Mundo = _patio()
	verificar(_atravessar(mundo, 265.0) > 536.0, "pela ponte")
	for y: float in [150.0, 220.0, 310.0, 450.0]:
		verificar(_atravessar(mundo, y) < 428.5, "sem ponte em %d" % y)
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 15.0)
	verificar(_atravessar(mundo, 265.0) < 428.5, "erguida, ninguém cruza")


func teste_quem_esta_na_ponte_vai_a_margem_sem_o_objeto() -> void:
	var mundo: Mundo = _patio()
	mundo.posicoes[1] = NA_PONTE + Vector2(5, 0)
	_dar(mundo, 1, PEQUENO)
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 15.0)
	for i: int in 65:
		mundo.passo(PASSO, { 1: [Vector2.LEFT] } as Dictionary[int, Array])
	verificar(mundo.objetos[PEQUENO].guardado, "o objeto caiu no fosso")
	verificar(mundo.posicoes[1].distance_to(Vector2(540, 265)) < 5.0, "foi à margem mais próxima")


func teste_a_catapulta_lanca_no_alvo_sem_quebrar() -> void:
	var mundo: Mundo = _patio()
	mundo.chance_de_quebrar = 1.0
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 15.0)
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
	mundo.posicoes[1] = Vector2(300, 260)
	verificar(not mundo.pode_lancar(1), "longe da catapulta, também não")


func teste_so_quem_esta_no_alvo_agarra_o_lancado() -> void:
	for lugar: Vector2 in [Vector2(405, 385), _castelo.alvo + Vector2(10, 0)]:
		var mundo: Mundo = _patio()
		mundo.adicionar(2)
		mundo.posicoes[1] = _castelo.catapulta.get_center()
		mundo.posicoes[2] = lugar
		_dar(mundo, 1, PEQUENO)
		mundo.arremessar(1, PEQUENO, Vector2.RIGHT)
		_esperar(mundo)
		verificar_igual(mundo.objetos[PEQUENO].dono, 2 if lugar.x > 536.0 else Mundo.NENHUM, "em %s" % lugar)


func teste_a_alavanca_baixa_a_ponte_e_depois_espera() -> void:
	_no_castelo()
	var turno: Turno = _turnos[1]
	_mundos[CONVIDADO].posicoes[CONVIDADO] = _castelo.alavancas[Estudio.USO_ALAVANCA_2]
	_mundos[1].posicoes[CONVIDADO] = _castelo.alavancas[Estudio.USO_ALAVANCA_2]
	_ate(Passagem.Estado.FECHADA, 30.0)
	_andar_com_turno(60)
	verificar_igual(turno.passagens[0].estado, Passagem.Estado.FECHADA, "sem ninguém puxar, continua erguida")
	_segurar(CONVIDADO, true)
	verificar_igual(turno.passagens[0].estado, Passagem.Estado.ABERTA, "o convidado baixou a ponte")
	verificar_igual(_turnos[CONVIDADO].passagens[0].estado, Passagem.Estado.ABERTA, "e já sabe disso")
	verificar(turno.passagens[0].muda_em - _partidas[1].tempo() > 18.0, "por um ciclo inteiro")
	# Continua segurando até ela subir de novo.
	_ate(Passagem.Estado.FECHADA, 30.0)
	_andar_com_turno(30)
	var falta: float = turno.alavanca_livre_em - _partidas[1].tempo()
	verificar(falta > 9.0 and falta <= 10.0, "espera de 10 s (%.1f)" % falta)
	verificar_igual(_turnos[CONVIDADO].alavanca_livre_em, turno.alavanca_livre_em, "igual nas duas telas")
	_segurar(CONVIDADO, false)
	_segurar(CONVIDADO, true)
	verificar_igual(turno.passagens[0].estado, Passagem.Estado.FECHADA, "antes disso, não funciona")
	_andar_com_turno(60 * 10)
	verificar_igual(turno.passagens[0].estado, Passagem.Estado.FECHADA, "segurar não puxa de novo")
	_segurar(CONVIDADO, false)
	_segurar(CONVIDADO, true)
	verificar_igual(turno.passagens[0].estado, Passagem.Estado.ABERTA, "depois, funciona")


func teste_longe_da_alavanca_nada_acontece() -> void:
	_no_castelo()
	_mundos[1].posicoes[CONVIDADO] = Vector2(640, 400)
	_mundos[CONVIDADO].posicoes[CONVIDADO] = Vector2(640, 400)
	_ate(Passagem.Estado.FECHADA, 30.0)
	_segurar(CONVIDADO, true)
	verificar_igual(_turnos[1].passagens[0].estado, Passagem.Estado.FECHADA, "a ponte não desce")


func teste_da_para_puxar_com_algo_na_mao() -> void:
	var mundo: Mundo = _patio()
	mundo.posicoes[1] = _castelo.alavancas[Estudio.USO_ALAVANCA_1]
	_dar(mundo, 1, PEQUENO)
	mundo.segurando[1] = true
	verificar_igual(mundo.uso_de(1), Estudio.USO_ALAVANCA_1, "de mãos cheias")
	mundo.posicoes[1] = _castelo.camarim.get_center()
	verificar_igual(mundo.uso_de(1), Mundo.NENHUM, "no camarim, só de mãos livres")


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


func teste_o_patio_tem_tudo_no_lugar() -> void:
	var a_esquerda: int = 0
	for lugar: Vector2 in _castelo.pontos_de_entrada:
		a_esquerda += int(lugar.x < 428.0)
		for agua: Rect2 in _castelo.aguas:
			verificar(not agua.has_point(lugar), "%s fora do fosso" % lugar)
	verificar_igual(a_esquerda, 2, "metade da equipe de cada lado")
	verificar_igual(_castelo.alavancas.size(), 2, "uma alavanca de cada lado")
	verificar(_castelo.alvo.x > 536.0 and _castelo.catapulta.end.x < 424.0, "lança para o outro lado")
	var areas: Array = _castelo.areas_de_uso.values() + [_castelo.deposito, _castelo.catapulta]
	for i: int in areas.size():
		for j: int in i:
			verificar(not (areas[i] as Rect2).intersects(areas[j]), "%s e %s separadas" % [areas[i], areas[j]])


func _segurar(quem: int, apertado: bool) -> void:
	if apertado:
		_usando.append(quem)
	else:
		_usando.erase(quem)
	_andar_com_turno(30)


func _ate(estado: int, segundos: float) -> void:
	for i: int in int(segundos * 60.0):
		if _turnos[1].passagens[0].estado == estado and _turnos[CONVIDADO].passagens[0].estado == estado:
			return
		_andar_com_turno(1)
	verificar(false, "a ponte não chegou ao estado %d" % estado)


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
	mundo.areas_de_mao_cheia = Estudio.USOS_DA_ALAVANCA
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


func _atravessar(mundo: Mundo, y: float) -> float:
	mundo.posicoes[1] = Vector2(415, y)
	for i: int in 70:
		mundo.mover_a(150.0, 1, Vector2.RIGHT, PASSO)
	return mundo.posicoes[1].x
