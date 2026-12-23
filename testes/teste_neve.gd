extends "res://testes/caso_com_turno.gd"
## O lago que escorrega e a nevasca, que só esconde.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Nevasca: GDScript = preload("res://visual/nevasca.gd")
const FASE: int = 10
const VELHO: int = 5
const NOVO: int = 10
const PASSO: float = 1.0 / 60.0
const NO_LAGO: Vector2 = Vector2(230, 440)
const NA_NEVE: Vector2 = Vector2(480, 460)

var _neve: Estudio = Estudio.new("neve")


func teste_no_gelo_demora_a_andar_e_a_parar() -> void:
	var mundo: Mundo = _novo_lago()
	mundo.posicoes[1] = NO_LAGO
	_mover(mundo, Vector2.RIGHT, 12)
	verificar(mundo.posicoes[1].x - NO_LAGO.x < 20.0, "sai devagar: %.1f" % mundo.posicoes[1].x)
	mundo.posicoes[1] = NO_LAGO
	mundo.embalos[1] = Vector2(Ajustes.VELOCIDADE_DO_JOGADOR, 0)
	_mover(mundo, Vector2.ZERO, 90)
	var longe: float = mundo.posicoes[1].x - NO_LAGO.x
	verificar(longe > 60.0 and longe < 130.0, "desliza ao soltar: %.1f" % longe)
	verificar_igual(mundo.embalos[1], Vector2.ZERO, "e para")


func teste_na_neve_anda_e_para_na_hora() -> void:
	var mundo: Mundo = _novo_lago()
	mundo.posicoes[1] = NA_NEVE
	_mover(mundo, Vector2.UP, 30)
	verificar(absf(mundo.posicoes[1].y - (NA_NEVE.y - Ajustes.VELOCIDADE_DO_JOGADOR / 2.0)) < 0.5, "sem demora: %s" % mundo.posicoes[1])
	var antes: Vector2 = mundo.posicoes[1]
	_mover(mundo, Vector2.ZERO, 10)
	verificar_igual(mundo.posicoes[1], antes, "parou")


func teste_quem_entra_correndo_leva_o_embalo_e_para_na_margem() -> void:
	var mundo: Mundo = _novo_lago()
	mundo.posicoes[1] = Vector2(180, 300)
	_mover(mundo, Vector2.RIGHT, 10)
	verificar(_neve.gelo.tem(mundo.posicoes[1]), "já está no lago")
	verificar(mundo.embalos[1].x > 230.0, "na mesma velocidade")
	mundo.posicoes[1] = Vector2(300, 300)
	_mover(mundo, Vector2.ZERO, 30)
	verificar(not _neve.gelo.tem(mundo.posicoes[1]) and mundo.posicoes[1].x < 335.0, "a neve segura: %s" % mundo.posicoes[1])


func teste_da_para_chegar_ao_palco_pela_neve() -> void:
	for lugar: Vector2 in [Vector2(190, 520), Vector2(400, 525), Vector2(530, 525), Vector2(770, 520),
			Vector2(480, 460), Vector2(480, 380), Vector2(325, 300), Vector2(630, 300), Vector2(190, 260), Vector2(780, 270)]:
		verificar(not _neve.gelo.tem(lugar) and _neve.chao.has_point(lugar), "neve em %s" % lugar)
	for area: Rect2 in [_neve.mesa, _neve.camarim, _neve.oficina, _neve.deposito]:
		verificar(area.has_area(), "a estação existe")
		for canto: Vector2 in [area.position, area.end, Vector2(area.end.x, area.position.y), Vector2(area.position.x, area.end.y)]:
			verificar(not _neve.gelo.tem(canto), "nenhuma estação no gelo")


func teste_os_dois_programas_usam_o_mesmo_palco() -> void:
	_na_neve()
	verificar_igual(_neve.palcos[1], _neve.palcos[2], "o mesmo lugar")
	verificar_igual([_neve.numero_na_placa(1), _neve.numero_na_placa(2)], [1, 1], "e o mesmo número")
	var turno: Turno = _turnos[1]
	var mundo: Mundo = _mundos[1]
	var antes: int = turno.estudio_ao_vivo()
	mundo.adicionar_objeto(VELHO, mundo.encaixes[Estudio.id_da_marca(antes, 1)])
	_andar_com_turno(60 * 2)
	while turno.bloco == 1:
		_andar_com_turno(30)
	_andar_com_turno(30)
	verificar(turno.estudio_ao_vivo() != antes, "entrou o outro programa")
	var marca: int = Estudio.id_da_marca(turno.estudio_ao_vivo(), 1)
	verificar_igual(mundo.objeto_no_encaixe(marca), VELHO, "a peça velha ficou no palco")
	mundo.adicionar_objeto(NOVO, mundo.encaixes[marca])
	mundo.objetos[NOVO].dono = 1
	mundo.posicoes[1] = mundo.encaixes[marca]
	mundo.soltar(1, NOVO)
	verificar(mundo.objetos[NOVO].posicao != mundo.encaixes[marca], "a nova não cabe em cima dela")


func teste_a_nevasca_vem_e_vai_sem_fechar_nada() -> void:
	_na_neve()
	var nevasca: Passagem = _turnos[1].passagens[0]
	var vistos: Dictionary[int, bool] = {}
	for i: int in 60 * 45:
		_andar_com_turno(1)
		vistos[nevasca.estado] = true
		verificar_igual(_mundos[1].recolher_caidos().size(), 0, "nada se perde")
		if vistos.size() == 3 and nevasca.voltas == 1:
			break
	_andar_com_turno(30)
	verificar_igual(vistos.size(), 3, "calmo, aviso e nevasca")
	verificar(not nevasca.fecha(NO_LAGO) and not nevasca.fecha(Vector2.ZERO), "nenhum caminho fecha")
	verificar_igual(_turnos[CONVIDADO].passagens[0].voltas, 1, "igual na outra tela")


func teste_a_nevoa_cresce_no_aviso_e_some_depois() -> void:
	var nevasca: Passagem = _neve.novas_passagens()[0]
	verificar_igual(Nevasca.forca(null, 0.0), 0.0, "sem nevasca no mapa")
	nevasca.mudar(Passagem.Estado.ABERTA, 25.0)
	verificar_igual(Nevasca.forca(nevasca, 0.1), 0.0, "o começo é limpo")
	nevasca.mudar(Passagem.Estado.AVISANDO, 28.0)
	verificar(Nevasca.forca(nevasca, 27.0) < 0.3, "no aviso ainda se vê")
	nevasca.mudar(Passagem.Estado.FECHADA, 38.0)
	verificar_igual(Nevasca.forca(nevasca, 32.0), 1.0, "fechou")
	nevasca.mudar(Passagem.Estado.ABERTA, 63.0)
	verificar(Nevasca.forca(nevasca, 38.0) > 0.9, "some aos poucos")
	verificar_igual(Nevasca.forca(nevasca, 40.0), 0.0, "e acaba")


func teste_o_convidado_escorrega_sem_trancos_com_rede_ruim() -> void:
	_ligar_turnos(9, 2, 0.05)
	for id: int in _mundos:
		_mundos[id].gelo = _neve.gelo
		_mundos[id].posicoes[CONVIDADO] = NO_LAGO
	var maior: float = 0.0
	var antes: Vector2 = NO_LAGO
	for i: int in 60 * 6:
		_andar(1, i < 60 * 4)
		var agora: Vector2 = _mundos[CONVIDADO].posicoes[CONVIDADO]
		if i > 30:
			maior = maxf(maior, agora.distance_to(antes))
		antes = agora
	verificar(maior < VELOCIDADE * PASSO + 1.0, "sem trancos: no máximo %.1f px em um passo" % maior)
	verificar(_mundos[1].posicoes[CONVIDADO].distance_to(antes) < 1.0, "as duas telas concordam")


func _novo_lago() -> Mundo:
	var mundo: Mundo = Mundo.new(Ajustes.VELOCIDADE_DO_JOGADOR, Ajustes.ALCANCE, _neve.chao, _neve.pontos_de_entrada)
	mundo.paredes = _neve.paredes
	mundo.gelo = _neve.gelo
	mundo.adicionar(1)
	return mundo


func _mover(mundo: Mundo, direcao: Vector2, passos: int) -> void:
	for i: int in passos:
		mundo.mover(1, direcao, PASSO)


func _na_neve() -> void:
	_ligar_turnos(5, 1, 0.0)
	_turnos[1]._pedidos.clear()
	for id: int in _turnos:
		_turnos[id].escolha_mudou.connect(func() -> void:
			_mundos[id].tirar_objetos()
			_mundos[id].passagens = _turnos[id].passagens
			_mundos[id].encaixes = Fases.encaixes(FASE))
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
	_andar_com_turno(30)
