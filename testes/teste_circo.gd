extends "res://testes/caso_com_turno.gd"
## O Circo: canhões que lançam até as redes, escorregadores que descem, e quem cai na rede ocupada
## derruba quem está lá.

const Lancador: GDScript = preload("res://base/sim/lancador.gd")
const FASE: int = 16
const PEQUENO: int = 5
const OUTRO_PEQUENO: int = 6
const PASSO: float = 1.0 / 60.0
const EMBAIXO: Vector2 = Vector2(480, 470)

var _circo: Estudio = Estudio.new("circo")


func teste_o_mapa_tem_canhoes_e_escorregadores() -> void:
	verificar_igual(Fases.todas[FASE]["mapa"], "circo", "a fase 16 é o circo")
	var lancadores: Array[Lancador] = _circo.novos_lancadores()
	verificar_igual(lancadores.filter(func(l: Lancador) -> bool: return l.derruba).size(), 2, "dois canhões")
	verificar_igual(lancadores.filter(func(l: Lancador) -> bool: return not l.derruba).size(), 2, "dois escorregadores")
	for lancador: Lancador in lancadores:
		verificar(lancadores.all(func(outro: Lancador) -> bool: return not outro.zona.has_point(lancador.destino)),
				"quem chega em %s não é lançado de novo" % lancador.destino)
		verificar(not _circo.paredes.any(func(parede: Rect2) -> bool: return parede.has_point(lancador.destino)), "o destino é chão")
		if lancador.derruba:
			verificar(lancador.destino.y < lancador.zona.position.y, "o canhão leva para cima")
		else:
			verificar(lancador.destino.y > lancador.zona.end.y, "o escorregador desce")


func teste_o_canhao_leva_em_um_segundo_sem_andar() -> void:
	var mundo: Mundo = _sala()
	var canhao: Lancador = mundo.lancadores[0]
	mundo.posicoes[1] = canhao.zona.get_center()
	mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
	mundo.levar(PEQUENO, 1)
	var lancados: Array[int] = []
	mundo.lancado.connect(func(jogador: int, _qual: int) -> void: lancados.append(jogador))
	_rodar(mundo, 0.0, 0.5)
	verificar_igual(lancados, [1] as Array[int], "lançado uma vez")
	verificar(mundo.lancado_agora(1), "no ar")
	verificar_igual(mundo.velocidade_de(1), 0.0, "não anda no ar")
	verificar(mundo.posicoes[1].y < canhao.zona.position.y, "já subiu um pouco")
	_rodar(mundo, 0.5, canhao.segundos + 0.1)
	verificar(not mundo.lancado_agora(1), "chegou")
	verificar(mundo.posicoes[1].distance_to(canhao.destino) < 1.0, "na rede")
	verificar_igual(mundo.objeto_na_mao(1), PEQUENO, "com o objeto")
	verificar_igual(lancados.size(), 1, "não volta")


func teste_rede_ocupada_derruba_os_dois() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar(2)
	var canhao: Lancador = mundo.lancadores[0]
	mundo.posicoes[2] = canhao.destino
	mundo.adicionar_objeto(OUTRO_PEQUENO, canhao.destino)
	mundo.levar(OUTRO_PEQUENO, 2)
	mundo.posicoes[1] = canhao.zona.get_center()
	mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
	mundo.levar(PEQUENO, 1)
	var derrubadas: Array = []
	mundo.derrubou.connect(func(jogador: int, outro: int) -> void: derrubadas.append([jogador, outro]))
	_rodar(mundo, 0.0, canhao.segundos + 0.1)
	verificar_igual(derrubadas, [[1, 2]], "o que chegou derrubou o que estava")
	verificar_igual(mundo.objeto_na_mao(1), Mundo.NENHUM, "um largou")
	verificar_igual(mundo.objeto_na_mao(2), Mundo.NENHUM, "o outro também")
	verificar(mundo.tonto(1) and mundo.tonto(2), "os dois tontos")


func teste_o_escorregador_desce_e_nao_derruba() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar(2)
	var escorregador: Lancador = mundo.lancadores.filter(func(l: Lancador) -> bool: return not l.derruba)[0]
	mundo.posicoes[2] = escorregador.destino
	mundo.posicoes[1] = escorregador.zona.get_center()
	var derrubadas: Array = []
	mundo.derrubou.connect(func(jogador: int, outro: int) -> void: derrubadas.append([jogador, outro]))
	_rodar(mundo, 0.0, escorregador.segundos + 0.1)
	verificar(mundo.posicoes[1].distance_to(escorregador.destino) < 1.0, "desceu")
	verificar(derrubadas.is_empty(), "sem derrubar ninguém")


func teste_quem_nao_decide_nao_larga_objeto() -> void:
	var mundo: Mundo = _sala()
	mundo.decide_voos = false
	mundo.adicionar(2)
	var canhao: Lancador = mundo.lancadores[0]
	mundo.posicoes[2] = canhao.destino
	mundo.adicionar_objeto(OUTRO_PEQUENO, canhao.destino)
	mundo.levar(OUTRO_PEQUENO, 2)
	mundo.posicoes[1] = canhao.zona.get_center()
	_rodar(mundo, 0.0, canhao.segundos + 0.1)
	verificar_igual(mundo.objeto_na_mao(2), OUTRO_PEQUENO, "espera o anfitrião")
	verificar(mundo.tonto(2), "mas mostra tonto")


func _sala() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.posicoes[1] = EMBAIXO
	mundo.limitar(_circo.chao)
	mundo.paredes = _circo.paredes
	mundo.lancadores = _circo.novos_lancadores()
	mundo.segundos_tonto = _circo.segundos_tonto
	return mundo


func _rodar(mundo: Mundo, de: float, ate: float) -> void:
	for i: int in roundi((ate - de) / PASSO):
		mundo.acompanhar_passagens(de + (i + 1) * PASSO)
