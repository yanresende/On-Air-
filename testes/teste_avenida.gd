extends "res://testes/caso_com_turno.gd"
## A Externa na avenida: carros e ônibus cruzam a rua, e quem é pego vai para a calçada, tonto.

const Transito: GDScript = preload("res://base/sim/transito.gd")
const FASE: int = 14
const PEQUENO: int = 5
const PASSO: float = 1.0 / 60.0

var _avenida: Estudio = Estudio.new("avenida")


func teste_o_mapa_tem_a_rua() -> void:
	verificar_igual(Fases.todas[FASE]["mapa"], "avenida", "a fase 14 é a avenida")
	var transito: Transito = _avenida.novo_transito()
	verificar(transito != null, "há trânsito")
	verificar_igual(transito.faixas.size(), 2, "duas mãos")
	verificar_igual(transito.sentidos, [1.0, -1.0] as Array[float], "uma para cada lado")
	verificar(not transito.seguros.is_empty(), "há uma passarela")
	verificar(_avenida.avenida.has_area(), "a equipe simulada sabe onde é a rua")
	verificar(not _avenida.deposito.intersects(_avenida.avenida), "o depósito fica fora da rua")


func teste_a_mesma_semente_da_os_mesmos_carros() -> void:
	var um: Transito = _avenida.novo_transito()
	var outro: Transito = _avenida.novo_transito()
	um.recomecar(42, 10.0)
	outro.recomecar(42, 10.0)
	for tempo: float in [12.0, 30.5, 77.25, 200.0]:
		var de_um: Array = um.na_faixa(tempo).map(func(v: Transito.Veiculo) -> Rect2: return um.retangulo(v, tempo))
		var de_outro: Array = outro.na_faixa(tempo).map(func(v: Transito.Veiculo) -> Rect2: return outro.retangulo(v, tempo))
		verificar_igual(de_um, de_outro, "iguais em %s" % tempo)
	outro.recomecar(43, 10.0)
	var diferentes: bool = false
	for tempo: float in [12.0, 30.5, 77.25, 200.0]:
		diferentes = diferentes or um.na_faixa(tempo).size() != outro.na_faixa(tempo).size()
	verificar(diferentes, "outra semente, outros carros")


func teste_antes_de_comecar_nao_passa_nada() -> void:
	var transito: Transito = _avenida.novo_transito()
	verificar(transito.na_faixa(5.0).is_empty(), "sem semente, rua vazia")
	verificar(not transito.pega(transito.faixas[0].get_center(), 5.0), "e ninguém é pego")


func teste_veiculos_da_mesma_faixa_nunca_se_encostam() -> void:
	var transito: Transito = _avenida.novo_transito()
	transito.recomecar(7, 0.0)
	var passaram: int = 0
	var tempo: float = 0.0
	while tempo < 300.0:
		var lista: Array[Transito.Veiculo] = transito.na_faixa(tempo)
		passaram = maxi(passaram, lista.size())
		for a: Transito.Veiculo in lista:
			for b: Transito.Veiculo in lista:
				if a != b and a.faixa == b.faixa:
					verificar(not transito.retangulo(a, tempo).intersects(transito.retangulo(b, tempo)), "em %s" % tempo)
		tempo += 0.25
	verificar(passaram >= 2, "passa mais de um ao mesmo tempo: %d" % passaram)


func teste_a_seta_acende_antes_do_veiculo() -> void:
	var transito: Transito = _avenida.novo_transito()
	transito.recomecar(3, 0.0)
	var primeiro: Transito.Veiculo = _primeiro_da_faixa(transito, 0)
	verificar(primeiro in transito.chegando(primeiro.entra - 1.0), "avisado 1 s antes")
	verificar(primeiro not in transito.chegando(primeiro.entra - transito.aviso - 0.5), "mas não muito antes")
	verificar(primeiro not in transito.na_faixa(primeiro.entra - 0.1), "ainda fora da rua")


func teste_quem_esta_na_frente_do_carro_e_pego() -> void:
	var transito: Transito = _avenida.novo_transito()
	transito.recomecar(3, 0.0)
	var carro: Transito.Veiculo = _primeiro_da_faixa(transito, 0)
	var quando: float = carro.entra + 1.0
	var area: Rect2 = transito.retangulo(carro, quando)
	verificar(transito.pega(area.get_center(), quando), "no meio do carro, pego")
	verificar(not transito.pega(Vector2(area.get_center().x, transito.faixas[0].position.y - 10.0), quando), "na calçada, não")
	var passarela: Rect2 = transito.seguros[0]
	var na_passarela: Vector2 = Vector2(passarela.get_center().x, transito.faixas[0].get_center().y)
	var tempo: float = carro.entra
	while not transito.retangulo(carro, tempo).has_point(na_passarela):
		tempo += 0.05
	verificar(not transito.pega(na_passarela, tempo), "na passarela, o carro passa por baixo")


func teste_a_calcada_mais_perto() -> void:
	var transito: Transito = _avenida.novo_transito()
	verificar(transito.calcada(Vector2(100, 260)).y < 250.0, "perto de cima, sobe")
	verificar(transito.calcada(Vector2(100, 340)).y > 350.0, "perto de baixo, desce")


func teste_pego_larga_o_objeto_e_fica_tonto() -> void:
	var mundo: Mundo = _sala()
	var carro: Transito.Veiculo = _primeiro_da_faixa(mundo.transito, 1)
	var quando: float = carro.entra + 1.0
	var na_frente: Vector2 = mundo.transito.retangulo(carro, quando).get_center()
	mundo.posicoes[1] = na_frente
	mundo.adicionar_objeto(PEQUENO, na_frente)
	mundo.levar(PEQUENO, 1)
	var avisos: Array = []
	mundo.atropelado.connect(func(jogador: int, ate: float) -> void: avisos.append([jogador, ate]))
	mundo.acompanhar_passagens(quando)
	verificar_igual(avisos, [[1, quando + _avenida.segundos_tonto]], "avisa uma vez")
	verificar_igual(mundo.objeto_na_mao(1), Mundo.NENHUM, "largou o objeto")
	verificar(mundo.transito.na_rua(mundo.objetos[PEQUENO].posicao), "que ficou na rua")
	verificar(not mundo.transito.na_rua(mundo.posicoes[1]), "e foi para a calçada")
	verificar(mundo.posicoes[1].y > 350.0, "a de baixo, que era a mais perto")
	verificar(mundo.tonto(1), "tonto")
	verificar_igual(mundo.velocidade_de(1), 0.0, "não anda")
	mundo.acompanhar_passagens(quando + 0.5)
	verificar_igual(avisos.size(), 1, "tonto, não é pego de novo")
	mundo.acompanhar_passagens(quando + _avenida.segundos_tonto + 0.1)
	verificar(not mundo.tonto(1), "passou")
	verificar(mundo.velocidade_de(1) > 0.0, "anda de novo")


func teste_quem_nao_decide_so_obedece_o_aviso() -> void:
	var mundo: Mundo = _sala()
	mundo.decide_voos = false
	var carro: Transito.Veiculo = _primeiro_da_faixa(mundo.transito, 0)
	var quando: float = carro.entra + 1.0
	var na_frente: Vector2 = mundo.transito.retangulo(carro, quando).get_center()
	mundo.posicoes[1] = na_frente
	mundo.acompanhar_passagens(quando)
	verificar_igual(mundo.posicoes[1], na_frente, "o convidado não decide")
	mundo.atordoar(1, quando + 1.0)
	verificar(mundo.posicoes[1].y < 250.0, "mas obedece ao aviso do anfitrião")
	verificar(mundo.tonto(1), "e fica tonto")


func teste_a_partida_na_avenida_tem_os_mesmos_carros_para_todos() -> void:
	_ligar_turnos(3, 0, 0.0)
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	verificar(_turnos[CONVIDADO].transito != null, "o convidado tem a rua")
	_confirmar_todos()
	_andar_com_turno(60)
	verificar(not _turnos[1].transito.na_faixa(_partidas[1].tempo() + 30.0).is_empty()
			or not _turnos[1].transito.na_faixa(_partidas[1].tempo() + 31.0).is_empty(), "o anfitrião sorteou os carros")
	verificar_igual(_turnos[CONVIDADO].transito.semente, _turnos[1].transito.semente, "mesma semente")
	verificar_igual(_turnos[CONVIDADO].transito.inicio, _turnos[1].transito.inicio, "mesmo começo")


func _sala() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.limitar(_avenida.chao)
	mundo.paredes = []
	mundo.transito = _avenida.novo_transito()
	mundo.transito.recomecar(5, 0.0)
	mundo.segundos_tonto = _avenida.segundos_tonto
	return mundo


func _primeiro_da_faixa(transito: Transito, faixa: int) -> Transito.Veiculo:
	var tempo: float = 0.0
	while true:
		for veiculo: Transito.Veiculo in transito.chegando(tempo):
			if veiculo.faixa == faixa:
				return veiculo
		tempo += 0.5
	return null
