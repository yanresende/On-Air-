extends "res://testes/caso_com_turno.gd"
## Objetos que se montam na bancada a partir de peças.

const MONTADO: int = 5
const PE: int = 51
const CABECA: int = 52
const LONGE: Vector2 = Vector2(420, 300)
const PASSOS_DA_MONTAGEM: int = 180


func teste_montar_com_uma_rede_ruim() -> void:
	_preparar(9, 2, 0.05)
	_na_bancada(CONVIDADO)
	_usando.append(CONVIDADO)
	_andar(60, false)
	verificar(_mundos[1].objetos[MONTADO].guardado, "ainda não ficou pronto")
	for id: int in _mundos:
		var parte: float = _mundos[id].progresso_da_montagem(Estudio.USO_OFICINA)
		verificar(parte > 0.1 and parte < 0.5, "a barra anda na tela de %d (%s)" % [id, parte])
	_andar(PASSOS_DA_MONTAGEM, false)
	_usando.clear()
	_andar(30, false)
	for id: int in _mundos:
		_montado(id, true)
	_apertando.append(CONVIDADO)
	_andar(40, false)
	for id: int in _mundos:
		verificar_igual(_mundos[id].objetos[MONTADO].dono, CONVIDADO, "quem montou já pode levar")


func teste_duas_pessoas_levam_a_metade() -> void:
	for quantos: int in [1, 2]:
		_preparar(0, 0, 0.0)
		_na_bancada(1)
		_na_bancada(CONVIDADO)
		_usando.assign([1, CONVIDADO].slice(0, quantos))
		var passos: int = 0
		while _mundos[1].objetos[MONTADO].guardado and passos < 400:
			_andar(1, false)
			passos += 1
		@warning_ignore("integer_division")
		verificar(absi(passos - PASSOS_DA_MONTAGEM / quantos) <= 4, "%d pessoas: %d passos" % [quantos, passos])
		_usando.clear()


func teste_parar_no_meio_guarda_o_que_foi_feito() -> void:
	_preparar(0, 0, 0.0)
	_na_bancada(1)
	_usando.append(1)
	_andar(100, false)
	_usando.clear()
	_andar(60, false)
	verificar(_mundos[1].progresso_da_montagem(Estudio.USO_OFICINA) > 0.5, "continua de onde parou")
	_usando.append(1)
	_andar(90, false)
	_usando.clear()
	_montado(1, true)


func teste_o_que_impede_de_montar() -> void:
	for caso: String in ["falta peça", "peça quebrada", "peça na mão de outro", "longe", "mãos ocupadas"]:
		_preparar(0, 0, 0.0)
		_na_bancada(1)
		var mundo: Mundo = _mundos[1]
		match caso:
			"falta peça":
				mundo.objetos[CABECA].posicao = LONGE
			"peça quebrada":
				mundo.objetos[CABECA].quebrado = true
			"peça na mão de outro":
				mundo.objetos[CABECA].dono = CONVIDADO
			"longe":
				mundo.posicoes[1] = LONGE
			"mãos ocupadas":
				mundo.adicionar_objeto(1, LONGE)
				mundo.objetos[1].dono = 1
		_usando.append(1)
		_andar(PASSOS_DA_MONTAGEM * 2, false)
		_usando.clear()
		_montado(1, false, caso)


func teste_objeto_guardado_nao_existe_para_ninguem() -> void:
	_preparar(0, 0, 0.0)
	var mundo: Mundo = _mundos[1]
	mundo.objetos[MONTADO].posicao = Vector2(800, 560)
	mundo.posicoes[1] = Vector2(800, 560)
	verificar_igual(mundo.objeto_ao_alcance(1), Mundo.NENHUM, "ninguém pega")
	mundo.pegar(1, MONTADO)
	verificar_igual(mundo.objetos[MONTADO].dono, Mundo.NENHUM, "nem pedindo")
	verificar(not mundo.pode_sinalizar(1, Mundo.Alvo.OBJETO, MONTADO), "ninguém aponta")


func teste_no_fim_do_bloco_volta_em_pecas() -> void:
	# Uma fase 1 com o microfone em peças, como nas que ainda não têm caixas.
	var antes: Array = Fases.todas[1]["pecas"]
	Fases.todas[1]["pecas"] = [[MONTADO], [MONTADO], [MONTADO], [MONTADO]]
	_ligar_turnos(9, 2, 0.0)
	for mundo: Mundo in _mundos.values():
		_por_objetos(mundo)
	_andar_com_turno(30)
	for id: int in _mundos:
		_montado(id, false, "a partida começa em peças")
	while _turnos[1].programa != 2:
		_andar_com_turno(30)
	# Pronto na marca, como se a equipe tivesse montado.
	_mundos[1].objetos[MONTADO].guardado = false
	_mundos[1].objetos[MONTADO].posicao = _predio.marcas[_marca_ao_vivo()]
	for peca: int in [PE, CABECA]:
		_mundos[1].objetos[peca].guardado = true
	_partidas[1].reenviar_objetos()
	_andar_com_turno(30)
	_montado(CONVIDADO, true)
	var bloco: int = _turnos[1].bloco
	while _turnos[1].bloco == bloco:
		_andar_com_turno(1)
	_andar_com_turno(30)
	for id: int in _mundos:
		_montado(id, false, "desmontou na tela de %d" % id)
		for peca: int in [PE, CABECA]:
			verificar(_predio.deposito.has_point(_mundos[id].objetos[peca].posicao), "as peças voltam ao depósito")
	Fases.todas[1]["pecas"] = antes


func _preparar(atraso: int, variacao: int, perda: float) -> void:
	_correio.clear()
	_ultima_confiavel.clear()
	_passo_atual = 0
	_ligar(atraso, variacao, perda)
	for mundo: Mundo in _mundos.values():
		_por_objetos(mundo)
		for peca: int in [PE, CABECA]:
			mundo.objetos[peca].posicao = _predio.oficina.get_center()
	_andar(30, false)


func _por_objetos(mundo: Mundo) -> void:
	mundo.encaixes = _predio.marcas
	mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
	mundo.areas_de_uso = _predio.areas_de_uso
	mundo.areas_de_conserto = [Estudio.USO_OFICINA]
	mundo.receitas = Objetos.receitas()
	mundo.areas_de_montagem = [Estudio.USO_OFICINA]
	mundo.segundos_da_montagem = Ajustes.SEGUNDOS_DA_MONTAGEM
	for id: int in Fases.todos_os_objetos(1) + ([PE, CABECA] as Array[int]):
		mundo.adicionar_objeto(id, LONGE)
		mundo.objetos[id].guardado = Objetos.TODOS[id].has("pecas")


func _na_bancada(jogador: int) -> void:
	for mundo: Mundo in _mundos.values():
		mundo.posicoes[jogador] = _predio.oficina.get_center()


func _montado(tela: int, pronto: bool, texto: String = "montado") -> void:
	var objetos: Dictionary[int, Mundo.Objeto] = _mundos[tela].objetos
	verificar_igual(objetos[MONTADO].guardado, not pronto, "%s: microfone na tela de %d" % [texto, tela])
	for peca: int in [PE, CABECA]:
		verificar_igual(objetos[peca].guardado, pronto, "%s: peça %d na tela de %d" % [texto, peca, tela])
