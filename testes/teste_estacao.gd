extends "res://testes/caso_com_turno.gd"
## A Estação espacial: quatro salas sem corredor, ligadas por portais que trocam de par.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Portais: GDScript = preload("res://base/sim/portais.gd")
const FASE: int = 15
const PEQUENO: int = 5

var _estacao: Estudio = Estudio.new("estacao")


func teste_o_mapa_tem_salas_e_portais() -> void:
	verificar_igual(Fases.todas[FASE]["mapa"], "estacao", "a fase 15 é a estação")
	var portais: Portais = _portais()
	verificar(portais != null, "há portais")
	verificar_igual(portais.portais.size(), portais.salas_dos_portais.size(), "cada portal está em uma sala")
	verificar_igual(_estacao.salas_dos_portais.size(), 4, "quatro salas")
	verificar(not _estacao.paredes.is_empty(), "com paredes entre elas")
	for sala: Rect2 in _estacao.salas_dos_portais:
		verificar(_estacao.paredes.any(func(parede: Rect2) -> bool: return parede.intersects(sala.grow(2.0))), "a sala %s é fechada" % sala)


func teste_toda_combinacao_liga_todas_as_salas() -> void:
	var portais: Portais = _portais()
	for volta: int in portais.combinacoes.size():
		var ligadas: Array[int] = [0]
		var achou: bool = true
		while achou:
			achou = false
			for i: int in portais.portais.size():
				var outro: int = portais.par(i, volta)
				if outro == -1:
					continue
				var de: int = _sala(portais, i)
				var para: int = _sala(portais, outro)
				if de in ligadas and para not in ligadas:
					ligadas.append(para)
					achou = true
		verificar_igual(ligadas.size(), 4, "a combinação %d chega a todas as salas" % volta)
		for i: int in portais.portais.size():
			verificar(portais.par(i, volta) != -1, "na combinação %d, o portal %d leva a algum lugar" % [volta, i])
			verificar(_sala(portais, i) != _sala(portais, portais.par(i, volta)), "e a outra sala")


func teste_quem_pisa_no_portal_sai_no_par() -> void:
	var mundo: Mundo = _sala_do_mundo()
	var portais: Portais = _portais_de(mundo)
	var destino: int = portais.par(0)
	mundo.posicoes[1] = portais.portais[0].get_center()
	mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
	mundo.levar(PEQUENO, 1)
	var avisos: Array[int] = []
	mundo.atravessou.connect(func(jogador: int) -> void: avisos.append(jogador))
	mundo.acompanhar_passagens(1.0)
	verificar(portais.salas_dos_portais[destino].has_point(mundo.posicoes[1]), "saiu na sala do par")
	verificar(portais.portal_em(mundo.posicoes[1]) == -1, "fora do portal, para não voltar")
	verificar_igual(avisos, [1] as Array[int], "avisou")
	verificar_igual(mundo.objeto_na_mao(1), PEQUENO, "com o objeto na mão")
	mundo.acompanhar_passagens(1.1)
	verificar_igual(avisos.size(), 1, "não volta sozinho")


func teste_na_troca_os_portais_apagam_e_depois_levam_a_outro_lugar() -> void:
	var mundo: Mundo = _sala_do_mundo()
	var portais: Portais = _portais_de(mundo)
	var antes: int = portais.par(0)
	verificar_igual(portais.proximo_par(0), portais.par(0, 1), "o aviso mostra o próximo par")
	portais.mudar(Passagem.Estado.FECHADA, 10.0)
	mundo.posicoes[1] = portais.portais[0].get_center()
	mundo.acompanhar_passagens(1.0)
	verificar(portais.portais[0].has_point(mundo.posicoes[1]), "apagado, não leva")
	portais.mudar(Passagem.Estado.ABERTA, 20.0)
	verificar_igual(portais.voltas, 1, "virou a volta")
	verificar(portais.par(0) != antes, "o portal 0 leva a outro lugar")
	mundo.acompanhar_passagens(2.0)
	verificar(portais.salas_dos_portais[portais.par(0)].has_point(mundo.posicoes[1]), "e agora leva")


func teste_o_que_fica_no_portal_atravessa() -> void:
	var mundo: Mundo = _sala_do_mundo()
	var portais: Portais = _portais_de(mundo)
	mundo.posicoes[1] = Vector2(150, 400)
	mundo.adicionar_objeto(PEQUENO, portais.portais[4].get_center())
	var mudaram: Array[int] = []
	mundo.objeto_mudou.connect(func(id: int) -> void: mudaram.append(id))
	mundo.acompanhar_passagens(1.0)
	verificar(portais.salas_dos_portais[portais.par(4)].has_point(mundo.objetos[PEQUENO].posicao), "foi parar na outra sala")
	verificar_igual(mudaram, [PEQUENO] as Array[int], "e todas as telas sabem")


func teste_quem_nao_decide_nao_manda_objeto() -> void:
	var mundo: Mundo = _sala_do_mundo()
	mundo.decide_voos = false
	var portais: Portais = _portais_de(mundo)
	var lugar: Vector2 = portais.portais[4].get_center()
	mundo.adicionar_objeto(PEQUENO, lugar)
	mundo.acompanhar_passagens(1.0)
	verificar_igual(mundo.objetos[PEQUENO].posicao, lugar, "espera o anfitrião")


func teste_a_partida_na_estacao_tem_os_portais() -> void:
	_ligar_turnos(3, 0, 0.0)
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	var tem: bool = _turnos[CONVIDADO].passagens.any(func(passagem: Passagem) -> bool: return passagem is Portais)
	verificar(tem, "o convidado tem os portais")


func _portais() -> Portais:
	for passagem: Passagem in _estacao.novas_passagens():
		if passagem is Portais:
			return passagem
	return null


func _portais_de(mundo: Mundo) -> Portais:
	return mundo.passagens.filter(func(passagem: Passagem) -> bool: return passagem is Portais)[0]


func _sala(portais: Portais, portal: int) -> int:
	return _estacao.salas_dos_portais.find(portais.salas_dos_portais[portal])


func _sala_do_mundo() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.limitar(_estacao.chao)
	mundo.paredes = _estacao.paredes
	mundo.passagens = _estacao.novas_passagens()
	return mundo
