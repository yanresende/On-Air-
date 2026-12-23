extends "res://testes/caso_com_turno.gd"

const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const FASE: int = 4
const SHOW: int = 5
const FOLGA: float = Programas.TODOS[SHOW]["troca_de_roupa"]["folga"]

var _avisos: Dictionary[int, Array] = { 1: [], CONVIDADO: [] }


func teste_so_o_show_troca_e_inverte_na_segunda_vez() -> void:
	for semente: int in 30:
		var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
		sorteio.seed = semente
		var pares: Array[Array] = []
		for bloco: Roteiro.Bloco in Roteiro.criar(Fases.programas(FASE), Estudio.MARCAS_DO_PALCO, 6, sorteio):
			if bloco.programa == SHOW:
				pares.append([bloco.figurino, bloco.figurino_depois])
			else:
				verificar_igual(bloco.figurino_depois, 0, "só o show troca")
				verificar_igual(bloco.figurino, Programas.TODOS[bloco.programa]["figurino"], "o do programa")
		verificar_igual(pares, [[5, 6], [6, 5]] as Array[Array], "uma vez em cada ordem")
	verificar_igual(Fases.figurinos(FASE).size(), 4, "as duas roupas do show estão no camarim")


func teste_da_tempo_de_chegar_ao_camarim() -> void:
	var trocas: int = Fases.figurinos(FASE).size() - 1
	var caminho: float = Fases.mapa(FASE).palcos[3].get_center().distance_to(Fases.mapa(FASE).camarim.get_center())
	verificar(trocas * Ajustes.SEGUNDOS_PARA_TROCAR_FIGURINO + caminho / Ajustes.VELOCIDADE_DO_JOGADOR < FOLGA,
			"a volta inteira no camarim cabe na folga")


func teste_so_o_diretor_sabe_da_troca() -> void:
	_comecar_o_show()
	var diretor: int = _turnos[1].diretor
	var outro: int = CONVIDADO if diretor == 1 else 1
	verificar_igual(_turnos[diretor].roupa_pedida, 5, "o diretor sabe a primeira")
	verificar_igual(_turnos[outro].roupa_pedida, 0, "o outro não")
	_enviados.clear()
	while _turnos[1]._roupa_certa == 5:
		_andar_com_turno(1)
	_andar_com_turno(30)
	verificar_igual(_avisos[diretor], [6], "o diretor foi avisado uma vez")
	verificar(_avisos[outro].is_empty(), "o outro não")
	verificar_igual(_turnos[outro].roupa_pedida, 0, "nem depois")
	verificar_igual(_turnos[diretor].roupa_pedida, 6, "o roteiro dele mudou")
	for envio: Dictionary in _enviados:
		if envio["evento"][0] in [Turno.Evento.OUTRA_ROUPA, Turno.Evento.ROUPAS]:
			verificar_igual(envio["para"], diretor, "na rede, só para o diretor")
	_andar_com_turno(PASSOS_DO_BLOCO / 3)
	verificar_igual(_avisos[diretor].size(), 1, "uma vez por bloco")


## A roupa antiga vale durante a folga, a nova vale desde o aviso, e depois só a nova.
func teste_a_folga_vale_para_as_duas_roupas() -> void:
	for troca_na_hora: bool in [false, true]:
		_comecar_o_show()
		for marca: int in _turnos[1]._certos:
			_mundos[1].objetos[_turnos[1]._certos[marca]].posicao = Fases.mapa(FASE).marcas[marca]
		_vestir_certo()
		while _turnos[1]._roupa_certa == 5:
			_andar_com_turno(1)
			verificar(_situacao() != Audiencia.Situacao.FIGURINO_ERRADO, "certa antes da troca")
		if troca_na_hora:
			_vestir_certo()
		for i: int in int(FOLGA * 60.0) - 2:
			_andar_com_turno(1)
			verificar(_situacao() != Audiencia.Situacao.FIGURINO_ERRADO, "ninguém é punido na folga")
		var punido: bool = false
		while _turnos[1].programa == SHOW:
			_andar_com_turno(1)
			punido = punido or (_turnos[1].programa == SHOW and _situacao() == Audiencia.Situacao.FIGURINO_ERRADO)
		verificar_igual(punido, not troca_na_hora, "depois, só a roupa nova")


## Em qualquer bloco, de qualquer tamanho de equipe, não trocar tem custo, e quem troca tem a folga inteira.
func teste_ignorar_a_troca_sempre_custa() -> void:
	for jogadores: int in range(1, 5):
		for bloco: int in range(1, Fases.blocos(FASE) + 1):
			var duracao: float = Fases.segundos(FASE, jogadores, bloco)
			var falta: float = Programas.falta_na_troca(SHOW, duracao)
			verificar(falta < duracao, "%d jogadores, bloco %d: o pedido vem depois do começo" % [jogadores, bloco])
			verificar(falta - FOLGA >= 2.9, "%d jogadores, bloco %d: sobra tempo só para a nova" % [jogadores, bloco])
	for fase: int in Fases.todas:
		if SHOW in Fases.programas(fase):
			for bloco: int in [1, Fases.blocos(fase)]:
				verificar(Fases.segundos(fase, 4, bloco) > 15.0, "fase %d: cabe o pedido no bloco %d" % [fase, bloco])
	# O bloco mais curto que existe: o último, com quatro pessoas.
	_comecar_o_show(Fases.segundos(FASE, 4, Fases.blocos(FASE)))
	var antiga: int = _turnos[1]._roupa_certa
	_vestir_certo()
	while _turnos[1]._roupa_certa == antiga:
		_andar_com_turno(1)
	var bloco_do_show: int = _turnos[1].bloco
	var valeu_por: int = 0
	var recusada_por: int = 0
	while _turnos[1].bloco == bloco_do_show:
		if _turnos[1]._roupa_vale(_partidas[1].tempo()):
			valeu_por += 1
		else:
			recusada_por += 1
		_andar_com_turno(1)
	verificar(absf(valeu_por / 60.0 - FOLGA) < 0.1, "a antiga valeu %.1f s" % (valeu_por / 60.0))
	verificar(recusada_por / 60.0 > 2.8, "e deixou de valer por %.1f s" % (recusada_por / 60.0))


func _situacao() -> int:
	return _turnos[1]._regra_da_audiencia.situacao


func _comecar_o_show(segundos_do_bloco: float = 60.0) -> void:
	_enviados.clear()
	_correio.clear()
	_ultima_confiavel.clear()
	_passo_atual = 0
	_ligar_turnos(9, 2, 0.0)
	_turnos[1]._pedidos.clear()
	_turnos[1]._segundos_por_bloco = segundos_do_bloco
	_andar_com_turno(30)
	_turnos[1].escolher_fase(FASE)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
		_turnos[id].pediu_outra_roupa.connect(func(nova: int, _ate: float) -> void: _avisos[id].append(nova))
		_mundos[id].encaixes = Fases.mapa(FASE).marcas
		for objeto: int in Fases.objetos(FASE):
			_mundos[id].adicionar_objeto(objeto, Vector2(700, 500))
	_andar_com_turno(1)
	while _turnos[1].programa != SHOW:
		_andar_com_turno(10)
	_andar_com_turno(20)
