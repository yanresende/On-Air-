extends "res://testes/caso_com_turno.gd"
## O palco que gira meia volta quando o programa muda: o estúdio do fundo vem para a frente, e tudo que está
## no disco vai junto.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Disco: GDScript = preload("res://base/sim/disco.gd")
const FASE: int = 9
const PEQUENO: int = 9
const GRANDE: int = 7
const PASSO: float = 1.0 / 60.0

var _frente: Estudio = Estudio.new("giratorio")
var _verso: Estudio = Estudio.new("giratorio", true)
var _tempo: float = 0.0


func teste_o_giro_leva_cada_marca_a_mesma_marca_do_outro_lado() -> void:
	var disco: Disco = _frente.novas_passagens()[0]
	for marca: int in _frente.marcas:
		verificar_igual(disco.do_outro_lado(_frente.marcas[marca]), _verso.marcas[marca], "marca %d" % marca)
	var de_pe: Dictionary[int, Vector2] = Fases.encaixes(FASE)
	var virados: Dictionary[int, Vector2] = Fases.encaixes(FASE, true)
	for encaixe: int in de_pe:
		verificar_igual(disco.girado(de_pe[encaixe], 1.0), virados[encaixe], "encaixe %d" % encaixe)
	verificar_igual(_frente.estudio_da_frente(), 1, "o 1 começa na frente")
	verificar_igual(_verso.estudio_da_frente(), 2, "e depois do giro, o 2")


func teste_ninguem_cai_nem_fica_preso_no_giro() -> void:
	var mundo: Mundo = _novo_palco()
	var disco: Disco = mundo.passagens[0]
	for x: int in range(200, 764, 6):
		for y: int in range(96, 536, 6):
			var lugar: Vector2 = Vector2(x, y)
			if not disco.no_disco(lugar) or not mundo._livre(lugar):
				continue
			var depois: Vector2 = disco.do_outro_lado(lugar)
			verificar(mundo._livre(depois) and disco.no_disco(depois) and _frente.chao.has_point(depois), "%s foi para %s" % [lugar, depois])
			var na_tela: Vector2 = disco.na_tela(lugar, PI)
			verificar(na_tela.distance_to(depois) < 110.0, "o desenho de %s acaba perto: %s" % [lugar, na_tela])


func teste_so_se_entra_pelas_pontes() -> void:
	var mundo: Mundo = _novo_palco()
	verificar(_vai(mundo, Vector2(100, 266), Vector2(260, 266)), "pela esquerda")
	verificar(_vai(mundo, Vector2(700, 266), Vector2(850, 266)), "pela direita")
	verificar(not _vai(mundo, Vector2(120, 400), Vector2(300, 400)), "o vão não deixa entrar")
	verificar(not _vai(mundo, Vector2(700, 380), Vector2(860, 380)), "nem sair")


func teste_girando_ninguem_entra_nem_se_mexe() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.adicionar(2)
	mundo.posicoes[1] = Vector2(250, 250)
	mundo.posicoes[2] = Vector2(480, 440)
	_dar(mundo, 1, GRANDE)
	mundo.objetos[GRANDE].grande = true
	mundo.adicionar_objeto(PEQUENO, Vector2(700, 300))
	_girar(mundo, Vector2.RIGHT)
	verificar_igual(mundo.posicoes[1], Vector2(710, 273), "quem estava na esquerda foi para a direita")
	verificar_igual(mundo.objetos[GRANDE].dono, 1, "com o móvel na mão")
	verificar_igual(mundo.posicoes[2], Vector2(480, 138), "quem estava no palco foi com ele")
	verificar_igual(mundo.objetos[PEQUENO].posicao, Vector2(260, 223), "e o que estava no chão")
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, _tempo + 2.0)
	verificar(not _vai(mundo, Vector2(100, 266), Vector2(260, 266)), "ninguém entra")


func teste_movel_fica_no_disco_mas_nao_na_ponte() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.posicoes[1] = Vector2(187, 266)
	_dar(mundo, 1, GRANDE)
	mundo.objetos[GRANDE].grande = true
	verificar_igual(mundo.recusa(1), Mundo.Recusa.NA_PASSAGEM, "na ponte, não")
	mundo.posicoes[1] = Vector2(260, 266)
	verificar_igual(mundo.recusa(1), Mundo.Recusa.NENHUMA, "no disco, sim")


func teste_o_que_se_joga_no_vao_para_na_beira() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.posicoes[1] = Vector2(240, 400)
	_dar(mundo, 1, PEQUENO)
	mundo.arremessar(1, PEQUENO, Vector2(-30, 0))
	for i: int in 60:
		mundo.passo(PASSO, {} as Dictionary[int, Array])
	verificar(not mundo.objetos[PEQUENO].guardado and mundo._livre(mundo.objetos[PEQUENO].posicao), "em chão livre")


func teste_o_programa_no_ar_esta_sempre_na_frente_em_todas_as_telas() -> void:
	_no_palco()
	var viradas: Array[int] = [0]
	_turnos[CONVIDADO].palco_virou.connect(func() -> void: viradas[0] += 1)
	var avisou: bool = false
	var conferidos: Array[int] = []
	for i: int in 60 * 400:
		_cortar_parado()
		_andar_com_turno(1)
		if _turnos[1].fase != Turno.Fase.NO_AR:
			break
		avisou = avisou or _turnos[CONVIDADO].disco().estado == Passagem.Estado.AVISANDO
		if _turnos[1].bloco not in conferidos and _turnos[1].falta_para_o_ar(_partidas[1].tempo()) == 0.0:
			conferidos.append(_turnos[1].bloco)
			verificar_igual(_turnos[1]._predio().estudio_da_frente(), _turnos[1].estudio_ao_vivo(), "bloco %d" % _turnos[1].bloco)
	verificar(avisou, "avisa antes")
	verificar_igual(conferidos, [1, 2, 3, 4] as Array[int], "os quatro blocos foram ao ar")
	verificar_igual(viradas[0], 3, "três trocas em quatro blocos")
	verificar_igual(_turnos[1].virado, _turnos[CONVIDADO].virado, "as telas concordam")


func teste_o_convidado_gira_junto_mesmo_com_atraso() -> void:
	_no_palco()
	for id: int in _mundos:
		_mundos[id].posicoes[CONVIDADO] = Vector2(250, 250)
		_mundos[id].objetos[PEQUENO].posicao = Vector2(700, 300)
	while not _turnos[1].virado:
		_cortar_parado()
		_andar_com_turno(1)
	_andar_com_turno(60)
	for id: int in _mundos:
		verificar(_mundos[id].posicoes[CONVIDADO].distance_to(Vector2(710, 273)) < 1.0, "na tela de %d: %s" % [id, _mundos[id].posicoes[CONVIDADO]])
		verificar(_mundos[id].objetos[PEQUENO].posicao.distance_to(Vector2(260, 223)) < 1.0, "e o objeto: %s" % _mundos[id].objetos[PEQUENO].posicao)
	verificar(_partidas[1].posicoes_na_tela(1.0)[CONVIDADO].distance_to(Vector2(710, 273)) < 1.0, "e no desenho")


func teste_quem_chega_depois_ve_o_palco_virado() -> void:
	var disco: Disco = _frente.novas_passagens()[0]
	disco.mudar(Passagem.Estado.ABERTA, 0.0, 3)
	verificar_igual(disco.avancar(40.0), 0.0, "sem levar ninguém")
	verificar(disco.virado(), "depois de três giros")


## Durante o giro, a mesa espera.
func _cortar_parado() -> void:
	if _turnos[1].disco().estado != Passagem.Estado.FECHADA:
		_cortar()


func _no_palco() -> void:
	_ligar_turnos(5, 1, 0.0)
	_turnos[1]._segundos_por_bloco = 0.0
	_turnos[1]._pedidos.clear()
	for id: int in _turnos:
		_turnos[id].escolha_mudou.connect(_por_o_palco.bind(id))
		_turnos[id].palco_virou.connect(func() -> void:
			_mundos[id].encaixes = Fases.encaixes(FASE, _turnos[id].virado))
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
	_andar_com_turno(30)


func _por_o_palco(id: int) -> void:
	_mundos[id].tirar_objetos()
	_mundos[id].limitar(_frente.chao)
	_mundos[id].paredes = _frente.paredes
	_mundos[id].aguas = []
	_mundos[id].passagens = _turnos[id].passagens
	_mundos[id].encaixes = Fases.encaixes(FASE)
	for objeto: int in Fases.todos_os_objetos(FASE):
		_mundos[id].adicionar_objeto(objeto, _frente.deposito.get_center(), Objetos.TODOS[objeto]["grande"])


func _novo_palco() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.limitar(_frente.chao)
	mundo.paredes = _frente.paredes
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = Ajustes.VELOCIDADE_DO_ARREMESSO
	mundo.passagens = _frente.novas_passagens()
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
	for i: int in 120:
		mundo.mover_a(150.0, 1, (para - mundo.posicoes[1]).normalized() if mundo.posicoes[1].distance_to(para) > 2.0 else Vector2.ZERO, PASSO)
	return mundo.posicoes[1].distance_to(para) < 4.0
