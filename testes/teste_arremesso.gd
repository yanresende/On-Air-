extends "res://testes/caso_com_rede.gd"

const Arremesso: GDScript = preload("res://base/comandos/arremesso.gd")
const PEQUENO: int = 1
const GRANDE: int = 2
const OFICINA: int = 3
const AQUI: Vector2 = Vector2(200, 300)
const ALI: Vector2 = Vector2(500, 300)

var _consertos: Array[Array] = []


func teste_botao_pega_solta_ou_arremessa() -> void:
	var botao: Arremesso = Arremesso.new(0.2, 0.8, 120.0, 420.0)
	botao.passo(0.1, Vector2.RIGHT, true, true, false)
	verificar(botao.pegar_ou_soltar, "mão vazia ou objeto grande: vale ao apertar")
	botao.passo(0.1, Vector2.ZERO, false, true, true)
	botao.passo(0.1, Vector2.ZERO, false, false, true)
	verificar(not botao.pegar_ou_soltar, "largar o botão depois de pegar não solta")
	botao.passo(0.1, Vector2.ZERO, true, true, true)
	verificar(not botao.pegar_ou_soltar, "com objeto pequeno, espera largar")
	botao.passo(0.1, Vector2.ZERO, false, false, true)
	verificar(botao.pegar_ou_soltar and botao.arremesso == Vector2.ZERO, "toque rápido solta")
	botao.passo(0.1, Vector2.ZERO, true, true, true)
	for i: int in 30:
		botao.passo(0.1, Vector2.ZERO, false, true, true)
	verificar(botao.mira().is_equal_approx(Vector2(420, 0)), "mira para a última direção, até o máximo")
	botao.passo(0.1, Vector2.ZERO, false, false, true)
	verificar(botao.arremesso.is_equal_approx(Vector2(420, 0)) and not botao.pegar_ou_soltar, "largar arremessa")
	botao.passo(0.1, Vector2.ZERO, false, false, false)
	verificar_igual(botao.arremesso, Vector2.ZERO, "uma vez só")


func teste_arremesso_voa_cai_e_pode_quebrar() -> void:
	var quebrados: int = 0
	var mundo: Mundo = _preparar(_novo_mundo())
	mundo.chance_de_quebrar = 0.5
	mundo.sorteio.seed = 7
	mundo.posicoes = { 1: AQUI } as Dictionary[int, Vector2]
	for vez: int in 200:
		mundo.objetos[PEQUENO].posicao = AQUI
		mundo.objetos[PEQUENO].quebrado = false
		mundo.pegar(1, PEQUENO)
		mundo.arremessar(1, PEQUENO, Vector2(300, 0))
		mundo.pegar(1, PEQUENO)
		verificar_igual(mundo.objeto_na_mao(1), Mundo.NENHUM, "não dá para pegar de volta no ar")
		_passar(mundo, 0.6)
		verificar(mundo.objetos[PEQUENO].voo == null, "caiu")
		verificar_igual(mundo.objetos[PEQUENO].posicao, AQUI + Vector2(300, 0), "no lugar da mira")
		quebrados += int(mundo.objetos[PEQUENO].quebrado)
	verificar(quebrados > 70 and quebrados < 130, "quebra perto da metade das vezes (%d de 200)" % quebrados)


func teste_limites_do_arremesso() -> void:
	var mundo: Mundo = _preparar(_novo_mundo())
	mundo.posicoes = { 1: AQUI } as Dictionary[int, Vector2]
	mundo.objetos[GRANDE].dono = 1
	mundo.arremessar(1, GRANDE, Vector2(300, 0))
	verificar_igual(mundo.objetos[GRANDE].dono, 1, "objeto grande não voa")
	mundo.arremessar(1, PEQUENO, Vector2(300, 0))
	verificar(mundo.objetos[PEQUENO].voo == null, "só o que está na mão")
	mundo.soltar(1, GRANDE)
	mundo.pegar(1, PEQUENO)
	mundo.arremessar(1, PEQUENO, Vector2(NAN, 0))
	verificar_igual(mundo.objetos[PEQUENO].dono, 1, "direção inválida")
	mundo.arremessar(1, PEQUENO, Vector2(99999, 0))
	verificar_igual(mundo.objetos[PEQUENO].voo.destino, AQUI + Vector2(420, 0), "não passa da distância máxima")
	mundo.objetos[PEQUENO].voo = null
	mundo.objetos[PEQUENO].dono = 1
	mundo.arremessar(1, PEQUENO, Vector2(-400, 0))
	verificar_igual(mundo.objetos[PEQUENO].voo.destino.x, 0.0, "para na parede")


func teste_quem_esta_livre_agarra_no_ar() -> void:
	var mundo: Mundo = _preparar(_novo_mundo())
	mundo.chance_de_quebrar = 1.0
	mundo.posicoes = { 1: AQUI, 2: ALI } as Dictionary[int, Vector2]
	mundo.pegar(1, PEQUENO)
	mundo.arremessar(1, PEQUENO, ALI - AQUI)
	_passar(mundo, 0.6)
	verificar_igual(mundo.objetos[PEQUENO].dono, 2, "agarrou")
	verificar(not mundo.objetos[PEQUENO].quebrado, "e não quebrou")
	mundo.objetos[GRANDE].dono = 1
	mundo.arremessar(2, PEQUENO, AQUI - ALI)
	_passar(mundo, 0.6)
	verificar_igual(mundo.objetos[PEQUENO].dono, Mundo.NENHUM, "de mão ocupada não agarra")
	verificar(mundo.objetos[PEQUENO].quebrado, "caiu e quebrou")


func teste_acertar_a_marca_nao_quebra() -> void:
	# Onde cai, se a marca já tem outro objeto, se já estava quebrado -> se termina quebrado.
	for caso: Array in [
		[Vector2.ZERO, false, false, false],
		[Vector2(60, 0), false, false, false],
		[Vector2(100, 0), false, false, true],
		[Vector2.ZERO, true, false, true],
		[Vector2.ZERO, false, true, true],
	]:
		var mundo: Mundo = _preparar(_novo_mundo())
		mundo.chance_de_quebrar = 1.0
		mundo.encaixes = { 1: ALI } as Dictionary[int, Vector2]
		mundo.raio_do_encaixe = 80.0
		mundo.posicoes = { 1: AQUI } as Dictionary[int, Vector2]
		if caso[1]:
			mundo.objetos[GRANDE].posicao = ALI
		mundo.objetos[PEQUENO].quebrado = caso[2]
		mundo.pegar(1, PEQUENO)
		mundo.arremessar(1, PEQUENO, ALI - AQUI + caso[0])
		_passar(mundo, 1.2)
		verificar(mundo.objetos[PEQUENO].voo == null, "caiu: %s" % [caso])
		verificar_igual(mundo.objetos[PEQUENO].quebrado, caso[3], "quebrado: %s" % [caso])


func teste_arremesso_encaixa_na_marca() -> void:
	var mundo: Mundo = _preparar(_novo_mundo())
	mundo.encaixes = { 1: ALI } as Dictionary[int, Vector2]
	mundo.raio_do_encaixe = 80.0
	mundo.posicoes = { 1: AQUI } as Dictionary[int, Vector2]
	mundo.pegar(1, PEQUENO)
	mundo.arremessar(1, PEQUENO, ALI - AQUI + Vector2(40, 0))
	verificar_igual(mundo.objeto_no_encaixe(1), Mundo.NENHUM, "no ar ainda não conta")
	_passar(mundo, 0.7)
	verificar_igual(mundo.objeto_no_encaixe(1), PEQUENO, "caiu perto e encaixou")


func teste_conserto_exige_o_ponto_certo() -> void:
	# A barra leva 1 s, e a zona vai de 0,6 a 0,8.
	for caso: Array in [[35, false, false], [36, true, false], [48, true, false], [49, false, true], [90, false, true]]:
		var mundo: Mundo = _preparar(_novo_mundo())
		_na_oficina(mundo)
		_segurar(mundo, caso[0])
		_segurar_solto(mundo)
		verificar_igual(not mundo.objetos[PEQUENO].quebrado, caso[1], "%d passos segurando" % caso[0])
		verificar_igual(_consertos, [[caso[1], caso[2]]] as Array[Array], "um resultado, %d passos" % caso[0])


func teste_oficina_so_aceita_objeto_quebrado() -> void:
	var mundo: Mundo = _preparar(_novo_mundo())
	_na_oficina(mundo)
	mundo.segurando[1] = true
	verificar_igual(mundo.uso_de(1), OFICINA, "quebrado na mão")
	mundo.objetos[PEQUENO].quebrado = false
	verificar_igual(mundo.uso_de(1), Mundo.NENHUM, "inteiro")
	mundo.soltar(1, PEQUENO)
	verificar_igual(mundo.uso_de(1), Mundo.NENHUM, "mão vazia")


## O teste de justiça: largar no primeiro ou no último passo bom vale, com qualquer atraso.
func teste_conserto_justo_com_rede_ruim() -> void:
	for caso: Array in [[35, false], [36, true], [48, true], [49, false]]:
		_mundos.clear()
		_partidas.clear()
		_correio.clear()
		_ultima_confiavel.clear()
		_ligar(5, 3, 0.05)
		for mundo: Mundo in _mundos.values():
			_preparar(mundo)
			mundo.objetos[PEQUENO].quebrado = true
			mundo.objetos[PEQUENO].dono = CONVIDADO
		_mundos[1].posicoes[CONVIDADO] = AQUI
		_andar(60, false)
		_usando = [CONVIDADO]
		_andar(caso[0], false)
		_usando = []
		_andar(1, false)
		verificar_igual(not _mundos[CONVIDADO].objetos[PEQUENO].quebrado, caso[1], "na hora, com %d passos" % caso[0])
		_andar(60, false)
		verificar_igual(not _mundos[1].objetos[PEQUENO].quebrado, caso[1], "o anfitrião concorda, com %d passos" % caso[0])


func teste_atualizacao_antiga_nao_desfaz_o_conserto() -> void:
	_ligar(8, 0, 0.0)
	for mundo: Mundo in _mundos.values():
		_preparar(mundo)
		mundo.objetos[PEQUENO].quebrado = true
		mundo.objetos[PEQUENO].dono = CONVIDADO
	_mundos[1].posicoes[CONVIDADO] = AQUI
	_mundos[1].posicoes[1] = AQUI
	_andar(60, false)
	_usando = [CONVIDADO]
	_andar(40, false)
	_usando = []
	# O anfitrião pega outro objeto antes de saber que o convidado largou o botão.
	_apertando = [1]
	for i: int in 60:
		_andar(1, false)
		verificar(not _mundos[CONVIDADO].objetos[PEQUENO].quebrado, "continua consertado, passo %d" % i)
	verificar_igual(_mundos[CONVIDADO].objetos[GRANDE].dono, 1, "a atualização do outro objeto chegou")
	verificar(not _mundos[1].objetos[PEQUENO].quebrado, "o anfitrião concorda")


func teste_arremesso_igual_nas_duas_telas_e_sem_voltar_atras() -> void:
	_ligar(5, 3, 0.05)
	for mundo: Mundo in _mundos.values():
		_preparar(mundo)
		mundo.objetos[PEQUENO].dono = CONVIDADO
	_mundos[1].posicoes[CONVIDADO] = AQUI
	_mundos[1].posicoes[1] = Vector2(200, 550)
	_andar(60, false)
	_arremessando = { CONVIDADO: Vector2(400, 0) } as Dictionary[int, Vector2]
	_andar(1, false)
	verificar(_mundos[CONVIDADO].objetos[PEQUENO].voo != null, "voa na hora na tela de quem arremessou")
	var antes: float = 0.0
	for i: int in 80:
		_andar(1, false)
		var x: float = _mundos[CONVIDADO].objetos[PEQUENO].posicao.x
		verificar(x >= antes - 0.01, "não volta atrás (de %s para %s)" % [antes, x])
		antes = x
	for id: int in _mundos:
		verificar(_mundos[id].objetos[PEQUENO].voo == null, "caiu na tela de %d" % id)
		verificar_igual(_mundos[id].objetos[PEQUENO].posicao, AQUI + Vector2(400, 0), "lugar na tela de %d" % id)


func teste_convidado_agarra_o_que_o_anfitriao_arremessa() -> void:
	_ligar(5, 3, 0.05)
	for mundo: Mundo in _mundos.values():
		_preparar(mundo)
		mundo.objetos[PEQUENO].dono = 1
	_mundos[1].posicoes[1] = AQUI
	_mundos[1].posicoes[CONVIDADO] = ALI
	_andar(60, false)
	_arremessando = { 1: ALI - AQUI } as Dictionary[int, Vector2]
	_andar(80, false)
	for id: int in _mundos:
		verificar_igual(_mundos[id].objetos[PEQUENO].dono, CONVIDADO, "na mão do convidado na tela de %d" % id)


func _preparar(mundo: Mundo) -> Mundo:
	mundo.adicionar_objeto(PEQUENO, AQUI)
	mundo.adicionar_objeto(GRANDE, AQUI, true)
	mundo.arremesso_maximo = 420.0
	mundo.velocidade_do_arremesso = 600.0
	mundo.raio_de_captura = 50.0
	mundo.areas_de_uso = { OFICINA: Rect2(150, 250, 100, 100) } as Dictionary[int, Rect2]
	mundo.areas_de_conserto = [OFICINA]
	mundo.segundos_do_conserto = 1.0
	mundo.zona_do_conserto = Vector2(0.6, 0.8)
	return mundo


func _na_oficina(mundo: Mundo) -> void:
	_consertos = []
	mundo.posicoes = { 1: AQUI } as Dictionary[int, Vector2]
	mundo.objetos[PEQUENO].quebrado = true
	mundo.objetos[PEQUENO].dono = 1
	mundo.conserto_terminou.connect(_anotar_conserto)


func _anotar_conserto(_jogador: int, certo: bool, passou: bool) -> void:
	_consertos.append([certo, passou])


func _segurar(mundo: Mundo, passos: int) -> void:
	for i: int in passos:
		mundo.passo(Partida.PASSO, { 1: [true, Vector2.ZERO] } as Dictionary[int, Array])


func _segurar_solto(mundo: Mundo) -> void:
	mundo.passo(Partida.PASSO, { 1: [false, Vector2.ZERO] } as Dictionary[int, Array])


func _passar(mundo: Mundo, segundos: float) -> void:
	for i: int in roundi(segundos / Partida.PASSO):
		mundo.passo(Partida.PASSO, {} as Dictionary[int, Array])
