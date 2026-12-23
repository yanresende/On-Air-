extends "res://testes/caso_com_turno.gd"
## O trem: só dá para cruzar com ele parado, e quem fica dentro volta na próxima parada.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const FASE: int = 6
const PEQUENO: int = 5
const GRANDE: int = 10
const PASSO: float = 1.0 / 60.0
const NO_VAGAO: Vector2 = Vector2(382, 280)

var _metro: Estudio = Estudio.new("metro")


func teste_so_se_cruza_pelas_portas_com_o_trem_parado() -> void:
	var mundo: Mundo = _estacao()
	for x: float in [382.0, 578.0]:
		verificar(_descer(mundo, x) > 318.0, "pela porta em %d" % x)
	for x: float in [150.0, 320.0, 480.0, 640.0, 800.0]:
		verificar(_descer(mundo, x) < 244.5, "sem porta em %d" % x)
	mundo.posicoes[1] = NO_VAGAO
	for i: int in 180:
		mundo.mover_a(150.0, 1, Vector2.RIGHT, PASSO)
	verificar(mundo.posicoes[1].x > 578.0 and mundo.posicoes[1].x < 672.0, "dentro, anda de uma porta à outra")
	mundo.passagens[0].mudar(Passagem.Estado.AVISANDO, 3.0)
	verificar(_descer(mundo, 382.0) > 318.0, "no aviso ainda dá")
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 10.0)
	for x: float in [382.0, 578.0]:
		verificar(_descer(mundo, x) < 244.5, "sem trem, ninguém cruza")


func teste_quem_fica_no_trem_volta_na_mesma_porta() -> void:
	var mundo: Mundo = _estacao()
	mundo.posicoes[1] = NO_VAGAO
	mundo.adicionar_objeto(PEQUENO, NO_VAGAO)
	mundo.adicionar_objeto(7, NO_VAGAO)
	mundo.objetos[PEQUENO].dono = 1
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 10.0)
	verificar(mundo.viajando(1), "foi com o trem")
	for i: int in 120:
		mundo.passo(PASSO, { 1: [Vector2.DOWN] } as Dictionary[int, Array])
	mundo.soltar(1, PEQUENO)
	mundo.arremessar(1, PEQUENO, Vector2(0, 100))
	verificar_igual(mundo.posicoes[1], NO_VAGAO, "não sai do lugar")
	verificar_igual(mundo.objetos[PEQUENO].dono, 1, "continua com o objeto")
	verificar(mundo.objetos[7].guardado, "o que ficou no chão caiu")
	mundo.objetos[PEQUENO].dono = Mundo.NENHUM
	mundo.objetos[PEQUENO].posicao = NO_VAGAO + Vector2(5, 0)
	verificar_igual(mundo.objeto_ao_alcance(1), Mundo.NENHUM, "não alcança nada")
	mundo.passagens[0].mudar(Passagem.Estado.ABERTA, 20.0)
	verificar(not mundo.viajando(1), "voltou")
	for i: int in 60:
		mundo.mover_a(150.0, 1, Vector2.DOWN, PASSO)
	verificar(mundo.posicoes[1].y > 318.0, "e sai pela mesma porta")


func teste_quem_viaja_nao_pega_o_que_passa_voando() -> void:
	for fechada: bool in [false, true]:
		var mundo: Mundo = _estacao()
		mundo.adicionar(2)
		mundo.posicoes[1] = Vector2(382, 230)
		mundo.posicoes[2] = NO_VAGAO
		mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
		mundo.objetos[PEQUENO].dono = 1
		if fechada:
			mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 10.0)
		mundo.arremessar(1, PEQUENO, Vector2(0, 110))
		for i: int in 90:
			mundo.passo(PASSO, {} as Dictionary[int, Array])
		verificar_igual(mundo.objetos[PEQUENO].dono, Mundo.NENHUM if fechada else 2, "com o trem parado, pega")
		if fechada:
			verificar(not mundo.objetos[PEQUENO].guardado and mundo.objetos[PEQUENO].posicao.y > 318.0, "passa por cima dos trilhos")


func teste_nada_grande_fica_no_vagao() -> void:
	var mundo: Mundo = _estacao()
	mundo.adicionar_objeto(GRANDE, NO_VAGAO, true)
	mundo.objetos[GRANDE].dono = 1
	for x: float in [382.0, 480.0, 578.0]:
		mundo.posicoes[1] = Vector2(x, 280)
		mundo.soltar(1, GRANDE)
		verificar_igual(mundo.objetos[GRANDE].dono, 1, "continua na mão em %d" % x)


## Com 150 ms e perda, o convidado some e volta junto com o que o anfitrião decidiu.
func teste_a_viagem_e_igual_nas_duas_telas() -> void:
	_ligar_turnos(5, 2, 0.02)
	_turnos[1]._pedidos.clear()
	for id: int in _turnos:
		_turnos[id].escolha_mudou.connect(func() -> void:
			_mundos[id].tirar_objetos()
			_mundos[id].passagens = _turnos[id].passagens
			_mundos[id].aguas = _metro.aguas
			_mundos[id].encaixes = Fases.encaixes(FASE))
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
	_andar_com_turno(30)
	_mundos[1].posicoes[CONVIDADO] = NO_VAGAO
	_andar_com_turno(30)
	var viagens: int = 0
	var antes: bool = false
	var diferentes: int = 0
	for i: int in 60 * 50:
		_andar_com_turno(1)
		var viaja: bool = _mundos[1].viajando(CONVIDADO)
		viagens += int(viaja and not antes)
		antes = viaja
		diferentes += int(viaja != _mundos[CONVIDADO].viajando(CONVIDADO))
	verificar_igual(viagens, 2, "duas partidas do trem")
	verificar(diferentes < 60, "as telas só diferem pela demora da rede (%d passos)" % diferentes)
	verificar(_mundos[CONVIDADO].posicoes[CONVIDADO].distance_to(NO_VAGAO) < 1.0, "na mesma porta")


func teste_a_estacao_e_livre_dos_dois_lados() -> void:
	var em_cima: int = 0
	for lugar: Vector2 in _metro.pontos_de_entrada:
		em_cima += int(lugar.y < 244.0)
		for agua: Rect2 in _metro.aguas:
			verificar(not agua.has_point(lugar), "%s fora da vala" % lugar)
	verificar_igual(em_cima, 2, "metade da equipe de cada lado")
	for area: Rect2 in [_metro.deposito, _metro.camarim, _metro.oficina]:
		verificar(not area.intersects(Rect2(0, 244, 960, 74)), "estação fora da vala")


func _descer(mundo: Mundo, x: float) -> float:
	mundo.posicoes[1] = Vector2(x, 230)
	for i: int in 120:
		mundo.mover_a(150.0, 1, Vector2.DOWN, PASSO)
	return mundo.posicoes[1].y


func _estacao() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.aguas = _metro.aguas
	mundo.passagens = _metro.novas_passagens()
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = Ajustes.VELOCIDADE_DO_ARREMESSO
	mundo.raio_de_captura = Ajustes.RAIO_DE_CAPTURA
	mundo.velocidade_da_corrente = _metro.velocidade_da_corrente()
	return mundo
