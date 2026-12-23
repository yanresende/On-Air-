extends "res://testes/caso_com_turno.gd"

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const DELTA: float = 1.0 / 60.0
const NINGUEM: Array[int] = []
const LONGE: Vector2 = Vector2(450, 412)

var _flagrantes: Array[int] = []


func teste_sobe_com_o_objeto_certo() -> void:
	var regra: Audiencia = _nova_regra()
	_passar(regra, 2.0, Audiencia.Situacao.OBJETO_CERTO)
	_perto(regra.valor, Ajustes.AUDIENCIA_INICIAL + 2.0 * Ajustes.AUDIENCIA_SOBE, "depois de 2 s")
	_passar(regra, 60.0, Audiencia.Situacao.OBJETO_CERTO)
	verificar_igual(regra.valor, 100.0, "não passa de 100")


func teste_cai_aos_poucos_com_marca_vazia_ou_errada() -> void:
	for motivo: Audiencia.Situacao in [Audiencia.Situacao.MARCA_VAZIA, Audiencia.Situacao.OBJETO_ERRADO]:
		var regra: Audiencia = _nova_regra()
		_passar(regra, 2.0, motivo)
		_perto(regra.valor, Ajustes.AUDIENCIA_INICIAL - 2.0 * Ajustes.AUDIENCIA_CAI, "depois de 2 s")
		verificar_igual(regra.situacao, motivo, "motivo")


func teste_camera_em_movimento_nao_muda() -> void:
	var regra: Audiencia = _nova_regra()
	_passar(regra, 5.0, Audiencia.Situacao.CAMERA_EM_MOVIMENTO)
	verificar_igual(regra.valor, Ajustes.AUDIENCIA_INICIAL, "valor")


func teste_jogador_tem_margem_e_depois_cai_de_uma_vez() -> void:
	verificar_igual(Ajustes.MARGEM_NO_QUADRO, 0.2, "margem")
	var regra: Audiencia = _nova_regra()
	var parada: Audiencia.Situacao = Audiencia.Situacao.CAMERA_EM_MOVIMENTO
	# 12 passos são 0,2 segundo.
	for i: int in 12:
		regra.passo(DELTA, parada, [1])
	verificar_igual(regra.valor, Ajustes.AUDIENCIA_INICIAL, "sair em 0,2 s não custa nada")
	regra.passo(DELTA, parada, NINGUEM)
	for i: int in 12:
		regra.passo(DELTA, parada, [1])
	verificar_igual(_flagrantes, NINGUEM, "a margem volta inteira depois de sair")
	regra.passo(DELTA, parada, [1])
	verificar_igual(regra.valor, Ajustes.AUDIENCIA_INICIAL - Ajustes.QUEDA_POR_JOGADOR, "queda de uma vez")
	verificar_igual(regra.situacao, Audiencia.Situacao.JOGADOR_NO_QUADRO, "motivo")
	verificar_igual(_flagrantes, [1] as Array[int], "flagrante")


func teste_ficar_no_quadro_pune_de_novo() -> void:
	var regra: Audiencia = _nova_regra()
	for i: int in roundi((Ajustes.MARGEM_NO_QUADRO + Ajustes.REPETICAO_DA_QUEDA) * 60.0) + 2:
		regra.passo(DELTA, Audiencia.Situacao.OBJETO_CERTO, [1])
	verificar_igual(_flagrantes, [1, 1] as Array[int], "duas quedas")
	_perto(regra.valor, Ajustes.AUDIENCIA_INICIAL + 0.2 * Ajustes.AUDIENCIA_SOBE - 2.0 * Ajustes.QUEDA_POR_JOGADOR,
			"o objeto certo só conta durante a margem")


func teste_cada_jogador_tem_a_propria_margem() -> void:
	var regra: Audiencia = _nova_regra()
	for i: int in 10:
		regra.passo(DELTA, Audiencia.Situacao.CAMERA_EM_MOVIMENTO, [1])
	for i: int in 10:
		regra.passo(DELTA, Audiencia.Situacao.CAMERA_EM_MOVIMENTO, [2])
	verificar_igual(_flagrantes, NINGUEM, "o tempo de um não conta para o outro")
	for i: int in 13:
		regra.passo(DELTA, Audiencia.Situacao.CAMERA_EM_MOVIMENTO, [1, 2])
	verificar_igual(_flagrantes, [2, 1] as Array[int], "cada um no seu tempo")


func teste_em_zero_sai_do_ar_por_5_segundos_e_volta_baixa() -> void:
	verificar_igual(Ajustes.SEGUNDOS_FORA_DO_AR, 5.0, "tempo fora do ar")
	var regra: Audiencia = _nova_regra()
	var passos: int = 0
	while regra.situacao != Audiencia.Situacao.FORA_DO_AR and passos < 10000:
		regra.passo(DELTA, Audiencia.Situacao.MARCA_VAZIA, NINGUEM)
		passos += 1
	verificar_igual(regra.valor, 0.0, "chegou a zero")
	for i: int in 299:
		regra.passo(DELTA, Audiencia.Situacao.OBJETO_CERTO, [1])
	verificar_igual(regra.situacao, Audiencia.Situacao.FORA_DO_AR, "quase 5 s: ainda fora do ar")
	verificar_igual(regra.valor, 0.0, "nada conta fora do ar")
	verificar_igual(_flagrantes, NINGUEM, "nem jogador no quadro")
	regra.passo(DELTA, Audiencia.Situacao.CAMERA_EM_MOVIMENTO, [1])
	verificar_igual(regra.situacao, Audiencia.Situacao.CAMERA_EM_MOVIMENTO, "voltou")
	verificar_igual(regra.valor, Ajustes.AUDIENCIA_NA_VOLTA, "volta com audiência baixa")


## Daqui para baixo, o jogo inteiro: mundo, câmera, roteiro e rede.
func teste_palco_certo_vazio_e_errado_nas_duas_telas() -> void:
	_ligar_audiencia()
	_andar_com_turno(60)
	_mesma_situacao(Audiencia.Situacao.MARCA_VAZIA)
	_vestir_certo()
	_trazer_os_produzidos()
	var certo: int = _turnos[1].roteiro[_marca_ao_vivo()]
	_por_na_marca(certo)
	_andar_com_turno(30)
	_mesma_situacao(Audiencia.Situacao.OBJETO_CERTO)
	_mundos[1].objetos[certo].posicao = LONGE
	_por_na_marca(certo % 6 + 1)
	_andar_com_turno(30)
	_mesma_situacao(Audiencia.Situacao.OBJETO_ERRADO)


func teste_montar_tudo_leva_a_audiencia_ao_alto() -> void:
	_ligar_audiencia()
	_andar_com_turno(10)
	_vestir_certo()
	_trazer_os_produzidos()
	for marca: int in _turnos[1]._certos:
		_mundos[1].objetos[_turnos[1].roteiro[marca]].posicao = _predio.marcas[marca]
	_andar_com_turno(50 * 60)
	verificar(_turnos[CONVIDADO].audiencia > 95.0, "audiência no alto: %s" % _turnos[CONVIDADO].audiencia)


func teste_convidado_no_quadro_e_flagrado_nas_duas_telas() -> void:
	_ligar_audiencia()
	_andar_com_turno(60)
	var vistos: Array[int] = []
	var anotar: Callable = func(jogador: int) -> void: vistos.append(jogador)
	for turno: Turno in _turnos.values():
		turno.flagrante.connect(anotar)
	_mundos[1].posicoes[CONVIDADO] = _predio.marcas[_marca_ao_vivo()]
	_andar_com_turno(60)
	for turno: Turno in _turnos.values():
		turno.flagrante.disconnect(anotar)
	verificar_igual(vistos, [CONVIDADO, CONVIDADO] as Array[int], "um aviso em cada tela")
	_mesma_situacao(Audiencia.Situacao.JOGADOR_NO_QUADRO)


func teste_audiencia_recomeca_a_cada_turno() -> void:
	_ligar_audiencia()
	_andar_com_turno(20 * 60)
	verificar(_turnos[1].audiencia < Ajustes.AUDIENCIA_INICIAL, "caiu com o palco vazio")
	_turnos[1].atualizar_jogadores([1] as Array[int])
	_andar_com_turno(5)
	_turnos[1].atualizar_jogadores([1, CONVIDADO] as Array[int])
	_confirmar_todos()
	_andar_com_turno(20)
	verificar(absf(_turnos[CONVIDADO].audiencia - Ajustes.AUDIENCIA_INICIAL) < 2.0, "recomeça do valor inicial")


func _nova_regra() -> Audiencia:
	_flagrantes = []
	var regra: Audiencia = Audiencia.new()
	regra.flagrante.connect(_anotar_flagrante)
	return regra


func _anotar_flagrante(jogador: int) -> void:
	_flagrantes.append(jogador)


func _passar(regra: Audiencia, segundos: float, na_marca: Audiencia.Situacao) -> void:
	for i: int in roundi(segundos / DELTA):
		regra.passo(DELTA, na_marca, NINGUEM)


func _perto(valor: float, esperado: float, texto: String) -> void:
	verificar(absf(valor - esperado) < 0.1, "%s: %s, esperado %s" % [texto, valor, esperado])


func _ligar_audiencia() -> void:
	_ligar_turnos(4, 2, 0.02)
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = _predio.marcas
		for id: int in Objetos.TODOS:
			mundo.adicionar_objeto(id, LONGE)
	for id: int in _mundos[1].posicoes:
		_mundos[1].posicoes[id] = LONGE


func _por_na_marca(objeto: int) -> void:
	_mundos[1].objetos[objeto].posicao = _predio.marcas[_marca_ao_vivo()]


func _mesma_situacao(esperada: Audiencia.Situacao) -> void:
	for id: int in _turnos:
		verificar_igual(_turnos[id].situacao, esperada, "situação na tela de %d" % id)
	verificar(absf(_turnos[1].audiencia - _turnos[CONVIDADO].audiencia) < 1.0, "mesma audiência nas duas telas")
