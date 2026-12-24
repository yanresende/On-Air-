extends "res://testes/caso_com_turno.gd"
## A Cozinha em chamas: tomadas que pegam fogo, o fogo que passa para o que está solto e o extintor.

const Fogo: GDScript = preload("res://base/sim/fogo.gd")
const FASE: int = 18
const LONGE: Vector2 = Vector2(900, 100)

var _chamas: Estudio = Estudio.new("chamas")


func _fogo_de_teste() -> Fogo:
	var fogo: Fogo = Fogo.new()
	fogo.focos.assign([Vector2(100, 100), Vector2(500, 100), Vector2(800, 100)])
	fogo.intervalo = Vector2(10, 10)
	fogo.espalha_em = 5.0
	fogo.raio = 60.0
	fogo.queima_em = 7.0
	fogo.maximo = 2
	fogo.recomecar(7, 0.0)
	return fogo


func teste_tomadas_acendem_no_intervalo_e_no_maximo() -> void:
	var fogo: Fogo = _fogo_de_teste()
	verificar(not fogo.passo(9.0, {} as Dictionary[int, Vector2])["mudou"], "antes do intervalo, nada")
	verificar(fogo.passo(10.0, {} as Dictionary[int, Vector2])["mudou"], "no intervalo, uma tomada acende")
	verificar_igual(fogo.acesos.size(), 1, "uma acesa")
	fogo.passo(20.0, {} as Dictionary[int, Vector2])
	fogo.passo(30.0, {} as Dictionary[int, Vector2])
	verificar_igual(fogo.acesos.size(), 2, "nunca mais que o máximo")
	var outro: Fogo = _fogo_de_teste()
	outro.passo(10.0, {} as Dictionary[int, Vector2])
	verificar_igual(outro.acesos.keys(), fogo.acesos.keys().slice(0, 1), "a mesma semente acende a mesma tomada")


func teste_o_fogo_passa_para_o_que_esta_perto_e_estraga() -> void:
	var fogo: Fogo = _fogo_de_teste()
	fogo.passo(10.0, {} as Dictionary[int, Vector2])
	var tomada: Vector2 = fogo.focos[fogo.acesos.keys()[0]]
	var soltos: Dictionary[int, Vector2] = { 1: tomada + Vector2(40, 0), 2: tomada + Vector2(95, 0), 3: LONGE }
	fogo.passo(14.0, soltos)
	verificar(fogo.em_chamas.is_empty(), "antes de espalhar, nada pega")
	fogo.passo(15.0, soltos)
	verificar(fogo.em_chamas.has(1), "o vizinho da tomada pega fogo")
	verificar(not fogo.em_chamas.has(2), "o que está a 95 px ainda não")
	fogo.passo(20.0, soltos)
	verificar(fogo.em_chamas.has(2), "e de um objeto passa para o outro")
	verificar(not fogo.em_chamas.has(3), "longe, nada")
	var resultado: Dictionary = fogo.passo(22.0, soltos)
	verificar_igual(resultado["queimados"], [1], "o primeiro queima demais e se estraga")


func teste_o_extintor_apaga_em_volta() -> void:
	var fogo: Fogo = _fogo_de_teste()
	fogo.passo(10.0, {} as Dictionary[int, Vector2])
	var tomada: Vector2 = fogo.focos[fogo.acesos.keys()[0]]
	verificar(fogo.perto(tomada + Vector2(50, 0), 64.0, {} as Dictionary[int, Vector2]), "há fogo perto")
	verificar(not fogo.apagar_perto(LONGE, 64.0, {} as Dictionary[int, Vector2]), "longe não apaga")
	verificar(fogo.apagar_perto(tomada + Vector2(50, 0), 64.0, {} as Dictionary[int, Vector2]), "perto apaga")
	verificar(fogo.acesos.is_empty(), "a tomada apagou")


func teste_no_mundo_nao_se_pega_objeto_em_chamas_e_o_extintor_apaga() -> void:
	var mundo: Mundo = Mundo.new(150.0, Ajustes.ALCANCE, Rect2(0, 0, 960, 540), [Vector2(480, 300)] as Array[Vector2])
	mundo.decide_voos = true
	mundo.fogo = _fogo_de_teste()
	mundo.extintor = 92
	mundo.raio_do_extintor = 70.0
	mundo.segundos_de_apagar = 0.8
	mundo.adicionar(1)
	mundo.adicionar(2)
	mundo.queimar(10.0)
	var tomada: Vector2 = mundo.fogo.focos[mundo.fogo.acesos.keys()[0]]
	mundo.adicionar_objeto(5, tomada + Vector2(30, 0))
	mundo.adicionar_objeto(92, LONGE)
	mundo.queimar(15.0)
	verificar(mundo.fogo.em_chamas.has(5), "o objeto perto pegou fogo")
	mundo.posicoes[1] = tomada + Vector2(30, 10)
	mundo.pegar(1, 5)
	verificar_igual(mundo.objeto_na_mao(1), Mundo.NENHUM, "objeto em chamas não se pega")
	mundo.posicoes[2] = LONGE
	mundo.pegar(2, 92)
	verificar_igual(mundo.objeto_na_mao(2), 92, "pegou o extintor")
	verificar(not mundo.fogo.em_chamas.has(92), "o extintor nunca queima")
	mundo.posicoes[2] = tomada + Vector2(0, 40)
	for i: int in 30:
		mundo.passo(0.05, { 2: [true] } as Dictionary[int, Array])
	verificar(mundo.fogo.acesos.is_empty() and mundo.fogo.em_chamas.is_empty(), "segurando com o extintor, apagou tudo em volta")
	mundo.queimar(30.0)
	verificar(not mundo.objetos[5].quebrado, "apagado a tempo, não se estragou")


func teste_a_fase_tem_fogo_e_extintor_fora_do_roteiro() -> void:
	verificar_igual(Fases.todas[FASE]["mapa"], "chamas", "a fase 18 é a cozinha em chamas")
	var fogo: Fogo = _chamas.novo_fogo()
	verificar(fogo != null and fogo.focos.size() == 4, "quatro tomadas")
	var extintor: int = _chamas.extintor()["objeto"]
	verificar(Objetos.TODOS.has(extintor), "o extintor existe")
	verificar(Fases.extras(FASE).has(extintor), "começa à vista")
	verificar(extintor not in Fases.objetos(FASE), "não é de programa")
	for tomada: Vector2 in fogo.focos:
		verificar(not _chamas.deposito.grow(fogo.raio).has_point(tomada), "a tomada não alcança o depósito direto")
		for numero: int in _chamas.palcos:
			verificar(not _chamas.palcos[numero].grow(fogo.raio).has_point(tomada), "nem o palco")
	verificar(Estudio.new("navio").novo_fogo() == null, "nos outros mapas não há fogo")
