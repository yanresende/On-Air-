extends "res://testes/caso_com_turno.gd"
## O convés do Cruzeiro, que inclina para um lado e para o outro.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Inclinacao: GDScript = preload("res://base/sim/inclinacao.gd")
const FASE: int = 12
const PEQUENO: int = 5
const GRANDE: int = 7
const PASSO: float = 1.0 / 60.0
const NO_MEIO: Vector2 = Vector2(480, 330)

var _navio: Estudio = Estudio.new("navio")


func teste_o_mapa_tem_o_conves() -> void:
	var lista: Array = _navio.novas_passagens().filter(func(passagem: Passagem) -> bool: return passagem is Inclinacao)
	verificar_igual(lista.size(), 1, "um convés")
	var conves: Inclinacao = lista[0]
	verificar(conves.chao.has_point(NO_MEIO), "o meio do mapa inclina")
	verificar(not conves.escorrega(_navio.deposito.get_center()), "o depósito não escorrega")
	verificar_igual(conves.lado(), -1.0, "primeiro para a esquerda")
	conves.voltas = 1
	verificar_igual(conves.lado(), 1.0, "depois para a direita")
	verificar(Fases.todas.has(FASE) and Fases.todas[FASE]["mapa"] == "navio", "a fase 12 é no navio")


func teste_reto_nada_escorrega() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar_objeto(PEQUENO, NO_MEIO)
	_rodar(mundo, 0.0, 3.0)
	verificar_igual(mundo.objetos[PEQUENO].posicao, NO_MEIO, "parado")
	verificar_igual(mundo.posicoes[1], Vector2(300, 330), "ninguém é empurrado")


func teste_inclinado_o_solto_escorrega_ate_a_borda() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar_objeto(PEQUENO, NO_MEIO)
	_inclinar(mundo, 0)
	_rodar(mundo, 0.0, 1.0)
	var depois_de_um: float = mundo.objetos[PEQUENO].posicao.x
	verificar(depois_de_um < NO_MEIO.x - 100.0 and depois_de_um > NO_MEIO.x - 200.0, "anda para a esquerda: %s" % depois_de_um)
	verificar_igual(mundo.objetos[PEQUENO].posicao.y, NO_MEIO.y, "só de lado")
	_rodar(mundo, 1.0, 6.0)
	verificar_igual(mundo.objetos[PEQUENO].posicao.x, _conves(mundo).chao.position.x + Mundo.LONGE_DA_BORDA, "para na amurada")


func teste_na_outra_volta_escorrega_para_a_direita() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar_objeto(PEQUENO, NO_MEIO)
	_inclinar(mundo, 1)
	_rodar(mundo, 0.0, 1.0)
	verificar(mundo.objetos[PEQUENO].posicao.x > NO_MEIO.x + 100.0, "para a direita")


func teste_encaixado_na_mao_e_no_deposito_nao_escorregam() -> void:
	var mundo: Mundo = _sala()
	mundo.encaixes = { 1: NO_MEIO }
	mundo.adicionar_objeto(PEQUENO, NO_MEIO)
	var na_prateleira: Vector2 = _navio.deposito.get_center()
	mundo.adicionar_objeto(PEQUENO + 1, na_prateleira)
	mundo.adicionar_objeto(GRANDE, Vector2(600, 300), true)
	mundo.levar(GRANDE, 1)
	_inclinar(mundo, 0)
	_rodar(mundo, 0.0, 2.0)
	verificar_igual(mundo.objetos[PEQUENO].posicao, NO_MEIO, "encaixado fica")
	verificar_igual(mundo.objetos[PEQUENO + 1].posicao, na_prateleira, "no depósito fica")
	verificar_igual(mundo.objetos[GRANDE].dono, 1, "na mão continua na mão")


func teste_o_que_escorrega_para_no_que_esta_no_caminho() -> void:
	var mundo: Mundo = _sala()
	mundo.moveis = [Rect2(380, 320, 20, 20)]
	mundo.adicionar_objeto(PEQUENO, NO_MEIO)
	_inclinar(mundo, 0)
	_rodar(mundo, 0.0, 3.0)
	var x: float = mundo.objetos[PEQUENO].posicao.x
	verificar(x >= 400.0 and x < 410.0, "parou encostado no móvel: %s" % x)


func teste_quem_anda_e_empurrado_para_o_lado_baixo() -> void:
	var mundo: Mundo = _sala()
	mundo.posicoes[1] = NO_MEIO
	_inclinar(mundo, 0)
	_rodar(mundo, 0.0, 1.0)
	var empurrao: float = _conves(mundo).empurrao_de_gente
	verificar(absf(mundo.posicoes[1].x - (NO_MEIO.x - empurrao)) < 3.0, "parado, desliza devagar: %s" % mundo.posicoes[1])
	# Subindo, anda mais devagar que no reto.
	mundo.posicoes[1] = NO_MEIO
	for i: int in 60:
		mundo.mover(1, Vector2.RIGHT, PASSO)
		mundo.acompanhar_passagens(1.0 + (i + 1) * PASSO)
	var subiu: float = mundo.posicoes[1].x - NO_MEIO.x
	var no_reto: float = mundo.velocidade_de(1)
	verificar(absf(subiu - (no_reto - empurrao)) < 6.0, "subindo: %s, no reto: %s" % [subiu, no_reto])


func teste_na_volta_todas_as_telas_acertam_o_que_escorregou() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar_objeto(PEQUENO, NO_MEIO)
	mundo.adicionar_objeto(PEQUENO + 1, _navio.deposito.get_center())
	var mudaram: Array[int] = []
	mundo.objeto_mudou.connect(func(id: int) -> void: mudaram.append(id))
	_inclinar(mundo, 0)
	_rodar(mundo, 0.0, 1.0)
	var conves: Inclinacao = _conves(mundo)
	conves.mudar(Passagem.Estado.ABERTA, 20.0)
	_rodar(mundo, 1.0, 1.1)
	verificar_igual(mudaram, [PEQUENO] as Array[int], "só o que escorregou")


func teste_a_partida_no_navio_balanca_igual_para_todos() -> void:
	_ligar_turnos(3, 0, 0.0)
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].escolha, FASE, "o convidado está no navio")
	var conves: Inclinacao = null
	for passagem: Passagem in _turnos[1].passagens:
		if passagem is Inclinacao:
			conves = passagem
	verificar(conves != null, "a partida tem o convés")


func _sala() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.posicoes[1] = Vector2(300, 330)
	mundo.limitar(_navio.chao)
	mundo.paredes = []
	mundo.passagens = _navio.novas_passagens()
	return mundo


func _conves(mundo: Mundo) -> Inclinacao:
	return mundo.passagens.filter(func(passagem: Passagem) -> bool: return passagem is Inclinacao)[0]


func _inclinar(mundo: Mundo, voltas: int) -> void:
	_conves(mundo).mudar(Passagem.Estado.FECHADA, 60.0, voltas)


func _rodar(mundo: Mundo, de: float, ate: float) -> void:
	for i: int in roundi((ate - de) / PASSO) + 1:
		mundo.acompanhar_passagens(de + i * PASSO)
