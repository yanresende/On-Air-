extends "res://testes/caso_com_turno.gd"

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const DELTA: float = 1.0 / 60.0
const NINGUEM: Array[int] = []
const NO_PALCO: Vector2 = Vector2(152, 144)
const FORA_DO_PALCO: Vector2 = Vector2(480, 300)
const VAZIA: Audiencia.Situacao = Audiencia.Situacao.MARCA_VAZIA


func teste_usar_exige_lugar_e_maos_livres() -> void:
	var mundo: Mundo = _preparar(_novo_mundo())
	mundo.posicoes = { 1: FORA_DO_PALCO } as Dictionary[int, Vector2]
	mundo.segurando[1] = true
	verificar_igual(mundo.uso_de(1), Mundo.NENHUM, "fora do palco")
	mundo.posicoes[1] = NO_PALCO
	verificar_igual(mundo.uso_de(1), Estudio.USO_PALCO_1, "no palco")
	mundo.pegar(1, 1)
	verificar_igual(mundo.objeto_na_mao(1), Mundo.NENHUM, "quem atua não pega objetos")
	mundo.mover(1, Vector2.RIGHT, 0.1)
	verificar_igual(mundo.posicoes[1], NO_PALCO, "quem atua não anda")
	mundo.segurando[1] = false
	mundo.pegar(1, 1)
	mundo.segurando[1] = true
	verificar_igual(mundo.uso_de(1), Mundo.NENHUM, "com a mão ocupada não atua")


func teste_atuar_segura_por_3_segundos_e_depois_cai() -> void:
	verificar_igual(Ajustes.FOLEGO_DA_ATUACAO, 3.0, "fôlego")
	var regra: Audiencia = Audiencia.new()
	for i: int in 180:
		regra.passo(DELTA, VAZIA, [1], [1])
	verificar_igual(regra.valor, Ajustes.AUDIENCIA_INICIAL, "3 s com a marca vazia sem perder nada")
	verificar_igual(regra.situacao, Audiencia.Situacao.ATUACAO, "motivo")
	for i: int in 13:
		regra.passo(DELTA, VAZIA, [1], [1])
	verificar_igual(regra.situacao, Audiencia.Situacao.JOGADOR_NO_QUADRO, "depois da margem, conta como intruso")
	verificar(regra.valor <= Ajustes.AUDIENCIA_INICIAL - Ajustes.QUEDA_POR_JOGADOR, "e a audiência cai")


func teste_apertar_rapido_nao_engana() -> void:
	var regra: Audiencia = Audiencia.new()
	# Um passo atuando para cada cinco sem atuar.
	for i: int in 30:
		var atuando: Array[int] = []
		if i % 6 == 0:
			atuando.append(1)
		regra.passo(DELTA, Audiencia.Situacao.CAMERA_EM_MOVIMENTO, [1], atuando)
	verificar(regra.valor < Ajustes.AUDIENCIA_INICIAL, "a margem não se renova")


func teste_folego_so_volta_fora_do_quadro() -> void:
	var regra: Audiencia = Audiencia.new()
	for i: int in 120:
		regra.passo(DELTA, VAZIA, [1], [1])
	verificar(absf(regra.folego(1) - 1.0) < 0.01, "gastou 2 s")
	for i: int in 6:
		regra.passo(DELTA, VAZIA, [1], NINGUEM)
	verificar(absf(regra.folego(1) - 1.0) < 0.01, "não volta no quadro")
	for i: int in 60:
		regra.passo(DELTA, VAZIA, NINGUEM, [1])
	verificar(absf(regra.folego(1) - 2.0) < 0.01, "1 s fora devolve 1 s")
	for i: int in 300:
		regra.passo(DELTA, VAZIA, NINGUEM, NINGUEM)
	verificar_igual(regra.folego(1), 3.0, "não passa do máximo")


func teste_atuar_nao_protege_o_outro() -> void:
	var regra: Audiencia = Audiencia.new()
	for i: int in 13:
		regra.passo(DELTA, VAZIA, [1, 2], [1])
	verificar_igual(regra.valor, Ajustes.AUDIENCIA_INICIAL - Ajustes.QUEDA_POR_JOGADOR, "o outro derruba")


func teste_nas_duas_telas_com_rede_ruim() -> void:
	_ligar_turnos(4, 2, 0.02)
	for mundo: Mundo in _mundos.values():
		_preparar(mundo)
	_mundos[1].posicoes[1] = FORA_DO_PALCO
	_mundos[1].posicoes[CONVIDADO] = FORA_DO_PALCO
	_andar_com_turno(60)
	_usando = [CONVIDADO]
	_andar_com_turno(1)
	verificar_igual(_partidas[CONVIDADO].usos()[CONVIDADO], Mundo.NENHUM, "fora do palco o botão não faz nada")
	_mundos[1].posicoes[CONVIDADO] = Estudio.palcos[_turnos[1].estudio_ao_vivo()].get_center()
	_andar_com_turno(60)
	for id: int in _partidas:
		verificar_igual(_partidas[id].usos()[CONVIDADO], Estudio.USOS_DO_PALCO[_turnos[1].estudio_ao_vivo()],
				"a tela de %d mostra a atuação" % id)
		verificar_igual(_turnos[id].situacao, Audiencia.Situacao.ATUACAO, "situação na tela de %d" % id)
		verificar(_turnos[id].folego(CONVIDADO) < 2.8, "fôlego na tela de %d" % id)
	_usando = []
	_andar_com_turno(1)
	verificar_igual(_partidas[CONVIDADO].usos()[CONVIDADO], Mundo.NENHUM, "para na hora ao soltar")


func _preparar(mundo: Mundo) -> Mundo:
	mundo.areas_de_uso = Estudio.areas_de_uso
	mundo.encaixes = Estudio.marcas
	mundo.adicionar_objeto(1, NO_PALCO + Vector2(0, 30))
	return mundo
