extends "res://testes/caso_com_turno.gd"
## A parede de vidro que divide a equipe, as esteiras que a cruzam e a porta para quem ficou sozinho.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Esteira: GDScript = preload("res://base/sim/esteira.gd")
const FASE: int = 11
const PEQUENO: int = 11
const GRANDE: int = 10
const PASSO: float = 1.0 / 60.0
const NA_ESQUERDA: Vector2 = Vector2(300, 350)
const NA_DIREITA: Vector2 = Vector2(600, 370)
const NA_PORTA: Vector2 = Vector2(448, 230)
const ESTEIRA: int = 0
const PORTA: int = 1

var _emissora: Estudio = Estudio.new("emissora")


func teste_a_esteira_leva_objetos_e_nao_gente() -> void:
	var mundo: Mundo = _sala()
	mundo.posicoes[1] = Vector2(350, 166)
	mundo.adicionar_objeto(PEQUENO, Vector2(350, 166))
	mundo.adicionar_objeto(GRANDE, Vector2(560, 292), true)
	mundo.adicionar_objeto(PEQUENO + 1, Vector2(350, 230))
	_rodar(mundo, 0.0, 6.0)
	verificar_igual(mundo.objetos[PEQUENO].posicao, Vector2(564, 166), "chegou à ponta do outro lado do vidro")
	verificar_igual(mundo.objetos[GRANDE].posicao, Vector2(346, 292), "a do meio anda ao contrário, e leva os pesados")
	verificar_igual(mundo.objetos[PEQUENO + 1].posicao, Vector2(350, 230), "fora dela, nada anda")
	verificar_igual(mundo.posicoes[1], Vector2(350, 166), "ninguém é levado")
	mundo.passagens[ESTEIRA].mudar(Passagem.Estado.FECHADA, 7.0)
	mundo.passagens[ESTEIRA].mudar(Passagem.Estado.ABERTA, 30.0)
	_rodar(mundo, 6.0, 12.0)
	verificar_igual(mundo.objetos[PEQUENO].posicao, Vector2(346, 166), "invertida, traz de volta")


func teste_na_ponta_os_objetos_fazem_fila() -> void:
	var mundo: Mundo = _sala()
	for i: int in 4:
		mundo.adicionar_objeto(PEQUENO + i, Vector2(340 + i * 3, 166))
	_rodar(mundo, 0.0, 8.0)
	var lugares: Array = range(4).map(func(i: int) -> float: return mundo.objetos[PEQUENO + i].posicao.x)
	lugares.sort()
	for i: int in 3:
		verificar(lugares[i + 1] - lugares[i] >= Mundo.ENTRE_NA_ESTEIRA - 2.0, "um atrás do outro: %s" % [lugares])


func teste_sempre_ha_uma_esteira_em_cada_sentido() -> void:
	var esteira: Esteira = _emissora.novas_passagens()[ESTEIRA]
	for volta: int in 2:
		esteira.voltas = volta
		var sentidos: Array = range(esteira.faixas.size()).map(esteira.sentido)
		verificar(1.0 in sentidos and -1.0 in sentidos, "volta %d: %s" % [volta, sentidos])
	for faixa: Rect2 in esteira.faixas:
		verificar(faixa.position.x < 430.0 and faixa.end.x > 466.0, "ela cruza o vidro")
		verificar(faixa.size.x / esteira.velocidade < esteira.segundos[Passagem.Estado.ABERTA], "dá tempo de cruzar")


func teste_o_vidro_barra_gente_arremesso_e_mao() -> void:
	var mundo: Mundo = _sala()
	mundo.passagens[PORTA].mudar(Passagem.Estado.FECHADA, 0.0)
	for y: float in [120.0, 166.0, 230.0, 350.0, 500.0]:
		mundo.posicoes[1] = Vector2(415, y)
		for i: int in 40:
			mundo.mover_a(150.0, 1, Vector2.RIGHT, PASSO)
		verificar(mundo.posicoes[1].x < 430.5, "ninguém cruza em %d" % y)
	for de: Vector2 in [Vector2(400, 350), Vector2(500, 350), Vector2(400, 230)]:
		mundo.posicoes[1] = de
		mundo.adicionar_objeto(PEQUENO, de)
		mundo.objetos[PEQUENO].dono = 1
		mundo.arremessar(1, PEQUENO, Vector2(150 if de.x < 448.0 else -150, 0))
		for i: int in 120:
			mundo.passo(PASSO, {} as Dictionary[int, Array])
		verificar((mundo.objetos[PEQUENO].posicao.x < 448.0) == (de.x < 448.0), "o arremesso de %s cai do mesmo lado" % de)
	mundo.posicoes[1] = Vector2(428, 350)
	mundo.adicionar_objeto(PEQUENO, Vector2(468, 350))
	verificar_igual(mundo.objeto_ao_alcance(1), Mundo.NENHUM, "através do vidro, ninguém pega")


func teste_a_porta_so_abre_com_um_lado_vazio() -> void:
	_na_emissora()
	_por(1, NA_ESQUERDA)
	_por(CONVIDADO, NA_DIREITA)
	_andar_com_turno(60 * 6)
	verificar_igual(_turnos[1].passagens[PORTA].estado, Passagem.Estado.FECHADA, "um de cada lado: fechada")
	_por(CONVIDADO, NA_ESQUERDA)
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].passagens[PORTA].estado, Passagem.Estado.ABERTA, "um lado ficou vazio: abre para todos")
	_por(CONVIDADO, NA_PORTA)
	_andar_com_turno(60 * 5)
	verificar_igual(_turnos[1].passagens[PORTA].estado, Passagem.Estado.ABERTA, "não fecha em cima de ninguém")
	_por(CONVIDADO, NA_DIREITA)
	_andar_com_turno(60 * 5)
	verificar_igual(_turnos[1].passagens[PORTA].estado, Passagem.Estado.FECHADA, "com os dois lados ocupados, fecha")


## O objeto que um manda aparece no mesmo lugar para o outro, mesmo depois de a esteira inverter.
func teste_as_duas_telas_veem_o_objeto_no_mesmo_lugar() -> void:
	_na_emissora(9)
	_por(1, NA_ESQUERDA)
	_por(CONVIDADO, NA_DIREITA)
	_mundos[1].adicionar_objeto(PEQUENO, Vector2(345, 166))
	_mundos[CONVIDADO].adicionar_objeto(PEQUENO, Vector2(345, 166))
	_mundos[1].objeto_mudou.emit(PEQUENO)
	var maior: float = 0.0
	for i: int in 90:
		_andar_com_turno(20)
		if i > 3:
			maior = maxf(maior, _mundos[1].objetos[PEQUENO].posicao.distance_to(_mundos[CONVIDADO].objetos[PEQUENO].posicao))
	verificar(_turnos[1].passagens[ESTEIRA].voltas > 0, "inverteu no caminho")
	verificar(maior < 40.0, "com 150 ms, a maior diferença foi de %.0f pixels" % maior)
	verificar(_mundos[1].objetos[PEQUENO].posicao.distance_to(_mundos[CONVIDADO].objetos[PEQUENO].posicao) < 4.0, "no fim, iguais")


func teste_metade_da_equipe_de_cada_lado() -> void:
	for quantos: int in range(2, 5):
		var mundo: Mundo = Mundo.new(VELOCIDADE, 40.0, _emissora.chao, _emissora.pontos_de_entrada)
		for id: int in range(1, quantos + 1):
			mundo.adicionar(id)
		var na_esquerda: int = mundo.posicoes.values().filter(func(lugar: Vector2) -> bool: return lugar.x < 448.0).size()
		verificar_igual(na_esquerda, ceili(quantos / 2.0), "%d pessoas" % quantos)


## Com a porta fechada, cada lado alcança uma ponta de cada esteira e tudo o mais que é dele.
func teste_cada_lado_tem_o_que_fazer() -> void:
	for area: Rect2 in [_emissora.deposito, _emissora.camarim, _emissora.oficina, _emissora.mesa]:
		verificar(area.end.x < 430.0, "%s na esquerda" % area)
	for estudio: int in _emissora.palcos:
		verificar(_emissora.palcos[estudio].position.x > 466.0, "o estúdio %d na direita" % estudio)
	var areas: Array = _emissora.areas_de_uso.values() + [_emissora.deposito] + (_emissora.novas_passagens()[ESTEIRA] as Esteira).faixas
	for i: int in areas.size():
		for j: int in i:
			verificar(not (areas[i] as Rect2).intersects(areas[j]), "%s e %s separadas" % [areas[i], areas[j]])


func _sala() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	_preparar(mundo)
	return mundo


func _preparar(mundo: Mundo) -> void:
	mundo.limitar(_emissora.chao)
	mundo.paredes = _emissora.paredes
	mundo.vidros = _emissora.vidros
	mundo.passagens = _emissora.novas_passagens()
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = 300.0


func _rodar(mundo: Mundo, de: float, ate: float) -> void:
	for i: int in roundi((ate - de) / PASSO) + 1:
		mundo.acompanhar_passagens(de + i * PASSO)


func _por(quem: int, lugar: Vector2) -> void:
	for mundo: Mundo in _mundos.values():
		mundo.posicoes[quem] = lugar


func _na_emissora(atraso: int = 3) -> void:
	_ligar_turnos(atraso, 0, 0.0)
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
