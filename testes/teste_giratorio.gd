extends "res://testes/caso_com_turno.gd"
## O disco que liga os quatro cantos, dois a dois, e leva quem está em cima quando gira.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Disco: GDScript = preload("res://base/sim/disco.gd")
const FASE: int = 9
const PEQUENO: int = 9
const GRANDE: int = 7
const PASSO: float = 1.0 / 60.0
const CENTRO: Vector2 = Vector2(480, 284)

var _palco: Estudio = Estudio.new("giratorio")
var _tempo: float = 0.0


func teste_em_pe_liga_cima_e_baixo() -> void:
	var mundo: Mundo = _novo_palco()
	verificar(_vai(mundo, Vector2(420, 235), Vector2(420, 340)), "pela esquerda, desce")
	verificar(_vai(mundo, Vector2(540, 340), Vector2(540, 235)), "pela direita, sobe")
	verificar(not _vai(mundo, Vector2(430, 260), Vector2(530, 260)), "a parede não deixa passar de lado")
	verificar(not _vai(mundo, Vector2(200, 240), Vector2(200, 320)), "a vala não deixa descer")
	verificar(not _vai(mundo, Vector2(430, 480), Vector2(530, 480)), "nem ir para o lado")


func teste_deitada_liga_os_lados() -> void:
	var mundo: Mundo = _novo_palco()
	_girar(mundo)
	verificar(_vai(mundo, Vector2(400, 240), Vector2(560, 240)), "por cima, atravessa")
	verificar(_vai(mundo, Vector2(560, 330), Vector2(400, 330)), "por baixo, também")
	verificar(not _vai(mundo, Vector2(420, 240), Vector2(420, 330)), "a parede não deixa descer")
	_girar(mundo)
	verificar(_vai(mundo, Vector2(420, 235), Vector2(420, 340)), "depois de outro giro, volta a ligar cima e baixo")


func teste_quem_esta_em_cima_gira_junto_com_o_que_leva() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.posicoes[1] = CENTRO + Vector2(-60, -30)
	_dar(mundo, 1, GRANDE)
	mundo.objetos[GRANDE].grande = true
	mundo.adicionar_objeto(PEQUENO, CENTRO + Vector2(40, 50))
	mundo.adicionar(2)
	mundo.posicoes[2] = Vector2(330, 200)
	# Anda o tempo todo, e não adianta.
	_girar(mundo, Vector2.LEFT)
	verificar(mundo.posicoes[1].distance_to(CENTRO + Vector2(30, -60)) < 0.5, "um quarto de volta: %s" % mundo.posicoes[1])
	verificar_igual(mundo.objetos[GRANDE].dono, 1, "com o móvel na mão")
	verificar(mundo.objetos[PEQUENO].posicao.distance_to(CENTRO + Vector2(-50, 40)) < 0.5, "o que está no chão também")
	verificar(not mundo.objetos[PEQUENO].guardado, "e não cai")
	verificar_igual(mundo.posicoes[2], Vector2(330, 200), "quem está fora não gira")


func teste_ninguem_atravessa_a_parede_nem_cai_girando() -> void:
	var mundo: Mundo = _novo_palco()
	for volta: int in 8:
		var disco: Disco = mundo.passagens[0]
		for angulo: int in range(0, 360, 5):
			var lugar: Vector2 = CENTRO + Vector2.from_angle(deg_to_rad(angulo)) * 111.9
			if disco.barra(lugar):
				continue
			var depois: Vector2 = disco.girado(lugar, Disco.QUARTO)
			disco.voltas += 1
			verificar(disco.na_zona(depois) and not disco.barra(depois), "a %d graus" % angulo)
			disco.voltas -= 1
		disco.voltas += 1


func teste_girando_ninguem_entra_nem_pega_nada() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, _tempo + 2.0)
	verificar(not _vai(mundo, Vector2(385, 210), Vector2(440, 250)), "ninguém entra")
	mundo.posicoes[1] = CENTRO + Vector2(50, 0)
	mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
	verificar_igual(mundo.objeto_ao_alcance(1), Mundo.NENHUM, "nem mexe em nada")


func teste_movel_nao_fica_no_disco_e_a_vala_engole() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.posicoes[1] = CENTRO + Vector2(50, 0)
	_dar(mundo, 1, GRANDE)
	mundo.objetos[GRANDE].grande = true
	verificar_igual(mundo.recusa(1), Mundo.Recusa.NA_PASSAGEM, "móvel, não")
	mundo.soltar(1, GRANDE)
	verificar_igual(mundo.objetos[GRANDE].dono, 1, "continua na mão")
	mundo.posicoes[1] = Vector2(200, 240)
	mundo.objetos[GRANDE].dono = Mundo.NENHUM
	_dar(mundo, 1, PEQUENO)
	mundo.arremessar(1, PEQUENO, Vector2(0, 40))
	for i: int in 60:
		mundo.passo(PASSO, {} as Dictionary[int, Array])
	verificar(mundo.objetos[PEQUENO].guardado, "o que cai na vala some")


func teste_o_convidado_gira_junto_mesmo_com_atraso() -> void:
	_no_palco()
	var disco: Passagem = _turnos[1].passagens[0]
	for id: int in _mundos:
		_mundos[id].posicoes[CONVIDADO] = CENTRO + Vector2(-70, 40)
		_mundos[id].adicionar_objeto(GRANDE, Vector2.ZERO)
		_mundos[id].adicionar_objeto(PEQUENO, CENTRO + Vector2(60, -50))
	while disco.estado != Passagem.Estado.FECHADA:
		_andar_com_turno(1)
	var maior: float = 0.0
	var antes: Vector2 = _mundos[CONVIDADO].posicoes[CONVIDADO]
	for i: int in 60 * 3:
		_andar_com_turno(1)
		maior = maxf(maior, _mundos[CONVIDADO].posicoes[CONVIDADO].distance_to(antes))
		antes = _mundos[CONVIDADO].posicoes[CONVIDADO]
	verificar(maior < 12.0, "sem pulos: no máximo %.1f px em um passo" % maior)
	for id: int in _mundos:
		verificar(_mundos[id].posicoes[CONVIDADO].distance_to(CENTRO + Vector2(-40, -70)) < 1.0,
				"na tela de %d, parou em %s" % [id, _mundos[id].posicoes[CONVIDADO]])
		verificar(_mundos[id].objetos[PEQUENO].posicao.distance_to(CENTRO + Vector2(50, 60)) < 1.0,
				"na tela de %d, o objeto parou em %s" % [id, _mundos[id].objetos[PEQUENO].posicao])
		verificar_igual(_turnos[id].passagens[0].voltas, 1, "a mesma volta")


func teste_quem_chega_depois_ve_a_parede_no_lugar() -> void:
	var disco: Disco = _palco.novas_passagens()[0]
	disco.mudar(Passagem.Estado.ABERTA, 50.0, 3)
	verificar_igual(disco.avancar(40.0), 0.0, "sem levar ninguém")
	verificar(not disco.em_pe(), "depois de três giros, está deitada")


func teste_o_palco_tem_tudo_no_lugar() -> void:
	var disco: Disco = _palco.novas_passagens()[0]
	var cantos: Dictionary[Vector2, bool] = {}
	for lugar: Vector2 in _palco.pontos_de_entrada:
		cantos[(lugar - CENTRO).sign()] = true
		verificar(not disco.na_zona(lugar), "%s fora do disco" % lugar)
	verificar_igual(cantos.size(), 4, "um ponto de entrada em cada canto")
	for area: Rect2 in _palco.areas_de_uso.values() + [_palco.deposito]:
		for agua: Rect2 in _palco.aguas:
			verificar(not area.intersects(agua), "%s fora da vala" % area)
		for canto: Vector2 in [area.position, area.end, Vector2(area.end.x, area.position.y), Vector2(area.position.x, area.end.y)]:
			verificar(not disco.na_zona(canto), "%s fora do disco" % area)


func _no_palco() -> void:
	_ligar_turnos(5, 1, 0.0)
	_turnos[1]._pedidos.clear()
	for id: int in _turnos:
		_turnos[id].escolha_mudou.connect(func() -> void:
			_mundos[id].tirar_objetos()
			_mundos[id].aguas = _palco.aguas
			_mundos[id].passagens = _turnos[id].passagens
			_mundos[id].encaixes = Fases.encaixes(FASE))
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
	_andar_com_turno(30)


func _novo_palco() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.aguas = _palco.aguas
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = Ajustes.VELOCIDADE_DO_ARREMESSO
	mundo.passagens = _palco.novas_passagens()
	return mundo


func _dar(mundo: Mundo, jogador: int, objeto: int) -> void:
	mundo.adicionar_objeto(objeto, mundo.posicoes[jogador])
	mundo.objetos[objeto].dono = jogador


func _girar(mundo: Mundo, direcao: Vector2 = Vector2.ZERO) -> void:
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, _tempo + 2.0)
	for i: int in 121:
		mundo.passo(PASSO, { 1: [direcao] } as Dictionary[int, Array])
		_tempo += PASSO
		mundo.acompanhar_passagens(_tempo)
	mundo.passagens[0].mudar(Passagem.Estado.ABERTA, 0.0)
	mundo.acompanhar_passagens(_tempo)


func _vai(mundo: Mundo, de: Vector2, para: Vector2) -> bool:
	mundo.posicoes[1] = de
	for i: int in 90:
		mundo.mover_a(150.0, 1, (para - mundo.posicoes[1]).normalized() if mundo.posicoes[1].distance_to(para) > 2.0 else Vector2.ZERO, PASSO)
	return mundo.posicoes[1].distance_to(para) < 4.0
