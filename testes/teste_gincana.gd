extends "res://testes/caso_com_turno.gd"
## A Gincana na lama: o que sai do ar volta sujo, a poça suja e atrasa, e os tanques lavam.

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const FASE: int = 13
const PEQUENO: int = 4
const PASSO: float = 1.0 / 60.0

var _gincana: Estudio = Estudio.new("gincana")


func teste_o_mapa_tem_lama_e_tanques() -> void:
	verificar_igual(Fases.todas[FASE]["mapa"], "gincana", "a fase 13 é a gincana")
	verificar(not _gincana.lamas.is_empty(), "há uma poça")
	verificar_igual(_gincana.tanques.size(), 2, "dois tanques")
	verificar(_gincana.suja_ao_sair_do_ar, "o que sai do ar volta sujo")
	for uso: int in _gincana.tanques:
		verificar(_gincana.areas_de_uso.has(uso), "dá para usar o tanque %d" % uso)
		verificar(_gincana.chao.encloses(_gincana.areas_de_uso[uso]), "há chão na frente do tanque %d" % uso)


func teste_o_que_cai_na_lama_fica_sujo() -> void:
	var mundo: Mundo = _sala()
	var na_lama: Vector2 = _gincana.lamas[0].get_center()
	mundo.posicoes[1] = na_lama
	mundo.adicionar_objeto(PEQUENO, na_lama)
	mundo.levar(PEQUENO, 1)
	mundo.soltar(1, PEQUENO)
	verificar(_gincana.lamas[0].has_point(mundo.objetos[PEQUENO].posicao), "caiu na lama")
	verificar(mundo.objetos[PEQUENO].sujo, "largado na lama, suja")
	mundo.posicoes[1] = Vector2(200, 400)
	mundo.adicionar_objeto(PEQUENO + 1, Vector2(200, 400))
	mundo.levar(PEQUENO + 1, 1)
	mundo.soltar(1, PEQUENO + 1)
	verificar(not mundo.objetos[PEQUENO + 1].sujo, "fora da lama, não")


func teste_na_lama_se_anda_devagar() -> void:
	var mundo: Mundo = _sala()
	var na_lama: Vector2 = _gincana.lamas[0].get_center()
	mundo.posicoes[1] = na_lama
	mundo.mover(1, Vector2.RIGHT, 0.1)
	var andou: float = mundo.posicoes[1].x - na_lama.x
	verificar(absf(andou - mundo.velocidade_de(1) * 0.1 * _gincana.fator_na_lama) < 0.01, "metade da velocidade: %s" % andou)


func teste_lavar_e_segurar_no_tanque() -> void:
	var mundo: Mundo = _sala()
	var uso: int = _gincana.tanques.keys()[0]
	mundo.posicoes[1] = _gincana.areas_de_uso[uso].get_center()
	mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
	mundo.levar(PEQUENO, 1)
	mundo.sujar(PEQUENO)
	verificar_igual(mundo.progresso_da_lavagem(PEQUENO), -1.0, "ninguém lavou ainda")
	_segurar(mundo, 1.0)
	verificar(mundo.objetos[PEQUENO].sujo, "ainda sujo")
	verificar(mundo.progresso_da_lavagem(PEQUENO) > 0.2, "mas já começou")
	_segurar(mundo, 0.5, false)
	verificar(mundo.progresso_da_lavagem(PEQUENO) > 0.2, "soltar no meio não perde o que lavou")
	_segurar(mundo, _gincana.segundos_de_lavar)
	verificar(not mundo.objetos[PEQUENO].sujo, "lavado")
	verificar_igual(mundo.uso_de(1), Mundo.NENHUM, "com o objeto limpo, o tanque não faz nada")


func teste_longe_do_tanque_nao_lava() -> void:
	var mundo: Mundo = _sala()
	mundo.posicoes[1] = Vector2(200, 400)
	mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
	mundo.levar(PEQUENO, 1)
	mundo.sujar(PEQUENO)
	_segurar(mundo, _gincana.segundos_de_lavar * 2.0)
	verificar(mundo.objetos[PEQUENO].sujo, "continua sujo")


func teste_sujo_na_marca_derruba_a_audiencia() -> void:
	var audiencia: Audiencia = Audiencia.new()
	var antes: float = audiencia.valor
	audiencia.passo(1.0, Audiencia.Situacao.OBJETO_SUJO, [] as Array[int])
	verificar(audiencia.valor < antes, "cai: %s -> %s" % [antes, audiencia.valor])


func teste_o_que_sai_do_ar_volta_sujo_nas_duas_telas() -> void:
	_ligar_turnos(3, 0, 0.0)
	var palco: Rect2 = _predio.palcos[1]
	for id: int in _mundos:
		_mundos[id].encaixes = Fases.encaixes(Fases.PRIMEIRA)
		_mundos[id].adicionar_objeto(PEQUENO, palco.get_center())
	_turnos[1]._guardar_objetos(_mundos[1], [palco] as Array[Rect2], [] as Array[int], true)
	verificar(_mundos[1].objetos[PEQUENO].sujo, "voltou sujo")
	verificar(_predio.deposito.has_point(_mundos[1].objetos[PEQUENO].posicao), "para o depósito")
	_andar_com_turno(30)
	verificar(_mundos[CONVIDADO].objetos[PEQUENO].sujo, "o convidado também vê sujo")
	_turnos[1]._guardar_objetos(_mundos[1], [_predio.deposito] as Array[Rect2], [] as Array[int])
	verificar(_mundos[1].objetos[PEQUENO].sujo, "sem lama no mapa, ninguém lava sozinho")


func _sala() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.limitar(_gincana.chao)
	mundo.areas_de_uso = _gincana.areas_de_uso
	mundo.lamas = _gincana.lamas
	mundo.fator_na_lama = _gincana.fator_na_lama
	mundo.areas_de_lavar.assign(_gincana.tanques.keys())
	mundo.segundos_de_lavar = _gincana.segundos_de_lavar
	return mundo


func _segurar(mundo: Mundo, segundos: float, apertado: bool = true) -> void:
	for i: int in roundi(segundos / PASSO):
		mundo.passo(PASSO, { 1: [apertado] } as Dictionary[int, Array])
