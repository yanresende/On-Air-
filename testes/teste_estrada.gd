extends "res://testes/caso_com_turno.gd"
## Os três caminhões lado a lado, ligados só por duas rampas, que recolhem juntas.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const PEQUENO: int = 5
const GRANDE: int = 10
const PASSO: float = 1.0 / 60.0
## A altura do meio de cada rampa, e o vão que ela cobre.
const RAMPAS: Array[float] = [289.0, 357.0]
const VAOS: Array[Vector2] = [Vector2(312, 368), Vector2(594, 650)]

var _estrada: Estudio = Estudio.new("estrada")


func teste_so_se_cruza_pelas_rampas() -> void:
	var mundo: Mundo = _caminhoes()
	for i: int in 2:
		verificar(_atravessar(mundo, i, RAMPAS[i]) > VAOS[i].y, "pela rampa %d" % (i + 1))
		for y: float in [230.0, RAMPAS[1 - i], 420.0]:
			verificar(_atravessar(mundo, i, y) < VAOS[i].x + 0.5, "sem rampa na altura %d" % y)
	for passagem: Passagem in mundo.passagens:
		passagem.mudar(Passagem.Estado.AVISANDO, 3.0)
	verificar(_atravessar(mundo, 0, RAMPAS[0]) > VAOS[0].y, "no aviso ainda dá")
	for passagem: Passagem in mundo.passagens:
		passagem.mudar(Passagem.Estado.FECHADA, 8.0)
	for i: int in 2:
		verificar(_atravessar(mundo, i, RAMPAS[i]) < VAOS[i].x + 0.5, "recolhida, ninguém cruza")


func teste_as_duas_mudam_juntas() -> void:
	_ligar_turnos(3, 2, 0.0)
	_turnos[1].escolher_fase(7)
	_andar_com_turno(30)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, 7])
	var fechou: bool = false
	var diferentes: int = 0
	for i: int in 60 * 30:
		_andar_com_turno(1)
		for turno: Turno in _turnos.values():
			if turno.passagens.size() == 2:
				diferentes += int(turno.passagens[0].estado != turno.passagens[1].estado)
				fechou = fechou or turno.passagens[0].estado == Passagem.Estado.FECHADA
	# Uma mensagem por rampa: no convidado, a segunda pode chegar logo depois.
	verificar(diferentes <= 6, "a mesma situação (%d passos diferentes)" % diferentes)
	verificar(fechou, "e recolheram")


func teste_quem_fica_na_rampa_volta_ao_caminhao_sem_o_objeto() -> void:
	for i: int in 2:
		for lado: float in [-14.0, 14.0]:
			var mundo: Mundo = _caminhoes()
			var meio: float = (VAOS[i].x + VAOS[i].y) / 2.0
			mundo.posicoes[1] = Vector2(meio + lado, RAMPAS[i])
			mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
			mundo.objetos[PEQUENO].dono = 1
			for passagem: Passagem in mundo.passagens:
				passagem.mudar(Passagem.Estado.FECHADA, 8.0)
			for passo: int in 65:
				mundo.passo(PASSO, { 1: [Vector2.ZERO] } as Dictionary[int, Array])
			var onde: float = mundo.posicoes[1].x
			verificar(onde < VAOS[i].x if lado < 0.0 else onde > VAOS[i].y, "no caminhão mais próximo (%.0f)" % onde)
			verificar(mundo.objetos[PEQUENO].guardado, "o objeto caiu na estrada")


func teste_nada_grande_fica_nas_rampas() -> void:
	var mundo: Mundo = _caminhoes()
	mundo.adicionar_objeto(GRANDE, Vector2(340, 289), true)
	mundo.objetos[GRANDE].dono = 1
	for i: int in 2:
		mundo.posicoes[1] = Vector2((VAOS[i].x + VAOS[i].y) / 2.0, RAMPAS[i])
		mundo.soltar(1, GRANDE)
		verificar_igual(mundo.objetos[GRANDE].dono, 1, "continua na mão na rampa %d" % (i + 1))


func teste_a_equipe_comeca_nos_tres_caminhoes() -> void:
	var caminhoes: Dictionary[int, bool] = {}
	for lugar: Vector2 in _estrada.pontos_de_entrada:
		verificar(not _estrada.aguas.any(func(agua: Rect2) -> bool: return agua.has_point(lugar)), "%s no caminhão" % lugar)
		caminhoes[int(lugar.x > VAOS[0].x) + int(lugar.x > VAOS[1].x)] = true
	verificar_igual(caminhoes.size(), 3, "alguém em cada um")


func _atravessar(mundo: Mundo, rampa: int, y: float) -> float:
	mundo.posicoes[1] = Vector2(VAOS[rampa].x - 8.0, y)
	for i: int in 60:
		mundo.mover_a(150.0, 1, Vector2.RIGHT, PASSO)
	return mundo.posicoes[1].x


func _caminhoes() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.limitar(_estrada.chao)
	mundo.aguas = _estrada.aguas
	mundo.passagens = _estrada.novas_passagens()
	mundo.velocidade_da_corrente = _estrada.velocidade_da_corrente()
	return mundo
