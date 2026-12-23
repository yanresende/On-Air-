extends "res://testes/caso_com_turno.gd"

const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const FASE: int = 3
const NOVELA: int = 4

var _avisos: Dictionary[int, Array] = { 1: [], CONVIDADO: [] }


func teste_troca_duas_marcas_e_a_proxima_montagem_e_diferente() -> void:
	for semente: int in 100:
		var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
		sorteio.seed = semente
		var final: Dictionary[int, int] = {}
		for bloco: Roteiro.Bloco in Roteiro.criar(Fases.programas(FASE), Estudio.MARCAS_DO_PALCO, 4, sorteio):
			if bloco.programa != NOVELA:
				verificar(bloco.depois.is_empty(), "só a novela tem reviravolta")
				continue
			var mudaram: int = 0
			for marca: int in bloco.objetos:
				mudaram += 1 if bloco.depois[marca] != bloco.objetos[marca] else 0
			verificar_igual(mudaram, 2, "duas marcas trocam")
			verificar(bloco.objetos != final, "o bloco seguinte não começa pronto")
			final = bloco.depois


func teste_so_o_diretor_fica_sabendo_no_meio_do_bloco() -> void:
	_comecar_a_novela()
	var diretor: int = _turnos[1].diretor
	var outro: int = CONVIDADO if diretor == 1 else 1
	_enviados.clear()
	_andar_com_turno(PASSOS_DO_BLOCO / 2 - 120)
	verificar(_avisos[diretor].is_empty(), "ainda não")
	var antes: Dictionary[int, int] = _turnos[diretor].roteiro.duplicate()
	_andar_com_turno(180)
	verificar_igual(_avisos[diretor].size(), 1, "o diretor foi avisado uma vez")
	verificar(_avisos[outro].is_empty(), "o outro não")
	verificar(_turnos[outro].roteiro.is_empty(), "nem vê o roteiro")
	verificar_igual(_avisos[diretor][0].size(), 2, "duas mudanças")
	for marca: int in antes:
		verificar_igual(_turnos[diretor].roteiro[marca], _avisos[diretor][0].get(marca, antes[marca]), "roteiro novo")
	verificar_igual(_turnos[diretor].roteiro.size(), antes.size(), "o próximo bloco continua no roteiro")
	for envio: Dictionary in _enviados:
		if envio["evento"][0] == Turno.Evento.REVIRAVOLTA:
			verificar_igual(envio["para"], diretor, "na rede, só para o diretor")
	_andar_com_turno(PASSOS_DO_BLOCO / 3)
	verificar_igual(_avisos[diretor].size(), 1, "uma vez por bloco")


## Quem deixou tudo como estava só é punido depois que a câmera passa por mais uma marca.
func teste_da_tempo_de_corrigir() -> void:
	var foi_punido: int = 0
	for semente: int in 6:
		_comecar_a_novela(semente)
		_montar(_turnos[1]._certos)
		while not _turnos[1]._virou:
			_andar_com_turno(1)
		var virou_em: float = _partidas[1].tempo()
		var perdoadas: Array = _turnos[1]._perdoados.keys()
		verificar(perdoadas.size() in [1, 2], "a marca no ar e a próxima")
		while _turnos[1].programa == NOVELA and _turnos[1]._regra_da_audiencia.situacao != Audiencia.Situacao.OBJETO_ERRADO:
			_andar_com_turno(1)
		if _turnos[1].programa != NOVELA:
			continue
		foi_punido += 1
		verificar(_partidas[1].tempo() - virou_em > Ajustes.CAMERA_PARADA_MINIMA,
				"só %.1f s para corrigir" % (_partidas[1].tempo() - virou_em))
		_montar(_turnos[1]._certos)
		_andar_com_turno(2)
		verificar_igual(_turnos[1]._regra_da_audiencia.situacao, Audiencia.Situacao.OBJETO_CERTO, "corrigido")
	verificar(foi_punido > 0, "quem não corrige acaba punido")


## Quem corrige na hora também não é punido.
func teste_corrigir_logo_nao_pune() -> void:
	_comecar_a_novela()
	_montar(_turnos[1]._certos)
	while not _turnos[1]._virou:
		_andar_com_turno(1)
	_montar(_turnos[1]._certos)
	while _turnos[1].programa == NOVELA:
		verificar(_turnos[1]._regra_da_audiencia.situacao != Audiencia.Situacao.OBJETO_ERRADO, "o novo já vale")
		_andar_com_turno(1)


func _comecar_a_novela(semente: int = 0) -> void:
	_enviados.clear()
	_correio.clear()
	_ultima_confiavel.clear()
	_passo_atual = 0
	_ligar_turnos(9, 2, 0.0)
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
	_turnos[1]._sorteio.seed = semente
	_turnos[1].escolher_fase(FASE)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
		_turnos[id].reviravolta.connect(func(mudancas: Dictionary) -> void: _avisos[id].append(mudancas))
		_mundos[id].encaixes = _predio.marcas
		for objeto: int in Fases.objetos(FASE):
			_mundos[id].adicionar_objeto(objeto, Vector2(500, 500))
	_andar_com_turno(1)
	while _turnos[1].programa != NOVELA:
		_andar_com_turno(10)


func _montar(certos: Dictionary[int, int]) -> void:
	_vestir_certo()
	for marca: int in certos:
		_mundos[1].objetos[certos[marca]].posicao = _predio.marcas[marca]
		# Aqui só interessa a marca: a lâmpada do abajur não atrapalha.
		_mundos[1].objetos[certos[marca]].gasto = false
