extends "res://testes/caso_com_turno.gd"
## A volta dos objetos ao depósito e o ritmo de cada fase.

const Equipe: GDScript = preload("res://testes/equipe_simulada.gd")
const Moveis: GDScript = preload("res://dados/moveis.gd")
const LONGE: Vector2 = Vector2(420, 300)
const SORTEIOS: int = 16


func teste_arrumacoes_do_deposito() -> void:
	for caso: Array in [[1, 2], [2, 4], [3, 4], [4, 1], [4, 4]]:
		var fase: int = caso[0]
		var quais: Array[int] = []
		for id: int in Fases.objetos(fase):
			quais.append_array(Objetos.TODOS[id]["pecas"] if id in Fases.em_pecas(fase, caso[1]) else [id])
		var predio: Estudio = Fases.mapa(fase)
		var vistos: Dictionary[int, Dictionary] = {}
		for semente: int in 200:
			var lugares: Dictionary[int, Vector2] = predio.lugares_no_deposito(quais,
					{} as Dictionary[int, Vector2], _sorteio_com(semente))
			verificar_igual(lugares.size(), quais.size(), "fase %d: todos têm lugar" % fase)
			for id: int in lugares:
				vistos.get_or_add(id, {})[lugares[id]] = true
				verificar(predio.deposito.has_point(lugares[id]) and predio.chao.has_point(lugares[id]), "no depósito")
				for parede: Rect2 in predio.paredes:
					verificar(not parede.has_point(lugares[id]), "fora da parede")
				for outro: int in lugares:
					if outro > id:
						var distancia: Vector2 = (lugares[id] - lugares[outro]).abs()
						verificar(distancia.y >= Estudio.ALTURA_DA_FILEIRA
								or distancia.x >= (Estudio._largura(id) + Estudio._largura(outro)) / 2.0,
								"fase %d, semente %d: %d não cobre %d" % [fase, semente, id, outro])
		for id: int in vistos:
			verificar(vistos[id].size() > 10, "fase %d: %d muda de lugar (%d lugares)" % [fase, id, vistos[id].size()])


func teste_objetos_voltam_quando_o_estudio_sai_do_ar() -> void:
	_no_ar()
	var anfitriao: Mundo = _mundos[1]
	var saindo: Array = Fases.programas(1)[_turnos[1].programa]["objetos"]
	var entrando: Array = Fases.programas(1)[_turnos[1].proximo_programa]["objetos"]
	_trazer_os_produzidos()
	var estudio: int = _turnos[1].estudio_ao_vivo()
	# Um no palco, um quebrado no palco e um na mão. No outro estúdio, um já montado.
	_por(saindo[0], _predio.marcas[Estudio.id_da_marca(estudio, 1)])
	_por(saindo[1], _predio.marcas[Estudio.id_da_marca(estudio, 2)])
	anfitriao.objetos[saindo[0]].quebrado = true
	_por(saindo[2], LONGE)
	anfitriao.posicoes[1] = LONGE
	anfitriao.pegar(1, saindo[2])
	var marca_pronta: Vector2 = _predio.marcas[Estudio.id_da_marca(3 - estudio, 1)]
	_por(entrando[0], marca_pronta)
	while _turnos[1].bloco == 1:
		_andar_com_turno(1)
	_andar_com_turno(60)
	for id: int in _mundos:
		var objetos: Dictionary[int, Mundo.Objeto] = _mundos[id].objetos
		verificar(_predio.deposito.has_point(objetos[saindo[0]].posicao), "voltou, na tela de %d" % id)
		verificar(objetos[saindo[0]].quebrado, "continua quebrado")
		verificar(objetos[saindo[1]].guardado, "o que a equipe fez some, na tela de %d" % id)
		verificar_igual(objetos[saindo[2]].dono, 1, "continua na mão")
		verificar_igual(objetos[entrando[0]].posicao, marca_pronta, "o que já estava montado fica")
		for objeto: int in objetos:
			verificar_igual(objetos[objeto].posicao, anfitriao.objetos[objeto].posicao, "igual nas duas telas")


func teste_cada_partida_comeca_arrumada_de_outro_jeito() -> void:
	_no_ar()
	var antes: Dictionary[int, Vector2] = {}
	for id: int in Fases.no_deposito(1):
		antes[id] = _mundos[1].objetos[id].posicao
		verificar(_predio.deposito.has_point(antes[id]), "a partida começa no depósito")
	_turnos[1]._segundos_por_bloco = 1.0
	while _turnos[1].fase == Turno.Fase.NO_AR:
		_andar_com_turno(10)
	_por(1, LONGE)
	_confirmar_todos()
	_andar_com_turno(5)
	var mudaram: int = 0
	for id: int in antes:
		verificar(_predio.deposito.has_point(_mundos[1].objetos[id].posicao), "todos de volta")
		mudaram += int(_mundos[1].objetos[id].posicao != antes[id])
	verificar(mudaram >= 4, "%d mudaram de lugar" % mudaram)


## Uma equipe simulada, que nunca se confunde, joga cada fase. Quem joga de verdade demora mais.
func teste_a_equipe_tem_o_que_fazer_nas_fases_1_a_4() -> void:
	_a_equipe_tem_o_que_fazer(1, 4)


func teste_a_equipe_tem_o_que_fazer_nas_fases_5_a_8() -> void:
	_a_equipe_tem_o_que_fazer(5, 8)


func teste_a_equipe_tem_o_que_fazer_nas_ultimas_fases() -> void:
	_a_equipe_tem_o_que_fazer(9, 98)


func _a_equipe_tem_o_que_fazer(primeira: int, ultima: int) -> void:
	for fase: int in Fases.todas:
		if fase < primeira or fase > ultima:
			continue
		for jogadores: int in range(1, 5):
			var equipe: Equipe = Equipe.new(fase, jogadores)
			for semente: int in SORTEIOS:
				equipe.jogar(semente)
			equipe.sobras.sort()
			equipe.esperas.sort()
			@warning_ignore("integer_division")
			var sobra: float = equipe.sobras[equipe.sobras.size() / 2]
			@warning_ignore("integer_division")
			var espera: float = equipe.esperas[equipe.esperas.size() / 2]
			var prontos: int = equipe.sobras.filter(func(valor: float) -> bool: return valor >= 0.0).size()
			var qual: String = "fase %d com %d" % [fase, jogadores]
			print("  %s: %s, %d%% dos cenários prontos a tempo, maior espera de %.0f s" % [qual,
					"faltam segundos" if sobra < 0.0 else "sobram %.0f s" % sobra, 100 * prontos / equipe.sobras.size(), espera])
			# O intervalo também serve para montar, então conta como sobra.
			verificar(sobra < Fases.intervalo(fase, jogadores) + 15.0, "%s: a montagem acaba perto do fim do bloco" % qual)
			var pretas: int = equipe.telas_pretas.filter(func(valor: float) -> bool: return valor > 0.0).size()
			print("    tela preta em %d%% dos intervalos, no máximo %.0f s" % [100 * pretas / equipe.telas_pretas.size(), equipe.telas_pretas.max()])
			verificar(pretas * 10 <= equipe.telas_pretas.size() * 7, "%s: dá para chegar à mesa" % qual)
			verificar(prontos * 5 >= equipe.sobras.size(), "%s: dá para acabar a tempo" % qual)
			equipe.prontos_no_ar.sort()
			equipe.atrasos.sort()
			@warning_ignore("integer_division")
			var no_ar: int = equipe.prontos_no_ar[SORTEIOS / 2]
			print("    ao entrar no ar: %s de 4 prontos, tudo pronto em %+.0f s" % [equipe.prontos_no_ar, equipe.atrasos[SORTEIOS / 2]])
			verificar(no_ar >= 2, "%s: dá para montar a metade antes de entrar no ar" % qual)
			@warning_ignore("integer_division")
			verificar(equipe.atrasos[SORTEIOS / 2] < 15.0, "%s: e o resto logo depois" % qual)
			verificar(espera < 22.0, "%s: ninguém fica parado muito tempo" % qual)


func teste_ritmo_muda_com_a_equipe() -> void:
	for fase: int in Fases.todas:
		for o_que: String in ["preparo", "segundos", "pecas", "gastam", "gastam_no_fim"]:
			verificar_igual(Fases.todas[fase][o_que].size(), 4, "fase %d: %s de 1 a 4 jogadores" % [fase, o_que])
		for jogadores: int in range(1, 5):
			for id: int in Fases.todas[fase]["pecas"][jogadores - 1]:
				verificar(id in Fases.objetos(fase) and Objetos.TODOS[id].has("pecas"), "%d se monta" % id)
			for id: int in Fases.todas[fase]["gastam"][jogadores - 1] + Fases.todas[fase]["gastam_no_fim"][jogadores - 1]:
				# A lista cita o primeiro tema; na fase, vale o objeto da mesma marca.
				verificar((Fases.objetos(fase) + Fases.dos_temas(fase)).any(func(outro: int) -> bool:
						return Moveis.no_primeiro_tema(outro) == id and Objetos.TODOS[outro].has("gasta")), "fase %d: %d se gasta" % [fase, id])
			# O ato do chefão dura o mesmo com qualquer equipe.
			if jogadores > 1 and not Fases.chefao(fase):
				verificar(Fases.segundos(fase, jogadores, 2) < Fases.segundos(fase, jogadores - 1, 2), "mais gente, menos tempo")


## Antes do primeiro programa, a câmera fica desligada e a audiência não muda, nem com alguém no palco.
func teste_preparacao_antes_de_entrar_no_ar() -> void:
	_no_ar_com_tudo()
	var preparo: float = Fases.preparo(1, 2, 1)
	var sobra: float = _turnos[1].falta_para_o_ar(_partidas[1].tempo())
	verificar(sobra > preparo - 2.0 and sobra <= preparo, "%.1f s para montar" % sobra)
	verificar(not _turnos[_turnos[1].diretor].roteiro.is_empty(), "o diretor já tem o roteiro")
	verificar(_turnos[CONVIDADO if _turnos[1].diretor == 1 else 1].roteiro.is_empty(), "só ele")
	var estudio: int = _turnos[1].estudio_ao_vivo()
	_mundos[1].posicoes[1] = _predio.quadros[Estudio.id_da_marca(estudio, Estudio.MARCA_DO_MEIO)]
	var flagrantes: Array[int] = []
	_turnos[CONVIDADO].flagrante.connect(func(jogador: int) -> void: flagrantes.append(jogador))
	while _turnos[1].falta_para_o_ar(_partidas[1].tempo()) > 0.1:
		_andar_com_turno(1)
		verificar_igual(_turnos[1].audiencia, Ajustes.AUDIENCIA_INICIAL, "parada")
		verificar_igual(_turnos[1].proxima_marca + _turnos[CONVIDADO].proxima_marca, 0, "a câmera ainda não vai a lugar nenhum")
	verificar(flagrantes.is_empty(), "ninguém é pego antes da hora")
	verificar(absf(_turnos[CONVIDADO].falta_para_o_ar(_partidas[CONVIDADO].tempo()) - 0.1) < 0.1, "a contagem é a mesma nas duas telas")
	_andar_com_turno(60)
	verificar(1 in flagrantes, "quem ficou no quadro é pego")
	verificar(_turnos[1].audiencia < Ajustes.AUDIENCIA_INICIAL, "e a audiência vale")
	verificar(absf(_turnos[1].fim - _partidas[1].tempo() - Fases.segundos(1, 2, 1)) < 1.5, "o bloco começa inteiro")
	_ate_o_bloco(2)
	verificar_igual(_turnos[1].falta_para_o_ar(_partidas[1].tempo()), 0.0, "depois do corte, está no ar")


## A fase 1 começa sem gasto.
func teste_novidades_da_primeira_fase() -> void:
	var fonte: Font = load("res://visual/provisorio/fonte.fnt")
	for jogadores: int in range(1, 5):
		verificar(Fases.que_se_gastam(1, jogadores, 1).is_empty(), "bloco 1: nada se gasta")
		verificar(5 in Fases.que_se_gastam(1, jogadores, 2), "bloco 2: o microfone")
	for fase: int in Fases.todas:
		for bloco: int in range(1, Fases.blocos(fase) + 1):
			var texto: String = Fases.novidade(fase, bloco)
			var ultimo: bool = bloco == Fases.blocos(fase) and not Fases.chefao(fase)
			verificar((texto != "") == (bloco <= Fases.todas[fase].get("novidades", []).size() or ultimo), "fase %d, bloco %d" % [fase, bloco])
			verificar(fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 7).x <= 320.0, "cabe: %s" % texto)
			for letra: String in texto:
				verificar(letra == " " or fonte.has_char(letra.unicode_at(0)), "%s em %s" % [letra, texto])


## Na partida, com a duração da fase. O que a equipe faz some quando o programa sai do ar.
func teste_producao_e_duracao_na_partida() -> void:
	_no_ar_com_tudo()
	for rodada: int in 2:
		verificar_igual(_turnos[1].programa, 1, "a fase 1 começa pela culinária")
		verificar(_mundos[CONVIDADO].objetos[6].guardado, "o mapa do tempo não vem pronto")
		verificar_igual(_turnos[CONVIDADO].segundos_do_bloco, Fases.segundos(1, 2, 1), "a duração chega ao convidado")
		verificar_igual(_turnos[CONVIDADO].segundos_depois, Fases.segundos(1, 2, 2) * 2.0 + Fases.segundos(1, 2, 4)
				+ Fases.intervalo(1, 2) * 3.0, "e o resto, com os intervalos")
		_trazer_os_produzidos()
		_por(202, _predio.marcas[_marca_ao_vivo()])
		_ate_o_bloco(2)
		verificar(_mundos[CONVIDADO].objetos[202].guardado, "o bolo some")
		verificar(not _mundos[CONVIDADO].objetos[6].guardado, "o mapa do tempo do próximo programa fica")
		_por(6, _predio.marcas[_marca_ao_vivo(1)])
		_ate_o_bloco(3)
		verificar(_mundos[CONVIDADO].objetos[6].guardado, "e some quando o telejornal sai")
		if rodada == 0:
			while _turnos[1].fase == Turno.Fase.NO_AR:
				_turnos[1].fim = minf(_turnos[1].fim, _partidas[1].tempo() + 0.2)
				_andar_com_turno(5)
				_cortar()
			_confirmar_todos()
			_andar_com_turno(30)


## Na fase 4, a grade diz quando entra o terceiro programa.
func teste_a_hora_do_terceiro_programa() -> void:
	_ligar_turnos(9, 2, 0.0)
	_turnos[1]._segundos_por_bloco = 0.0
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
	_turnos[1].escolher_fase(4)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, 4])
	_andar_com_turno(30)
	var terceiro: int = _turnos[CONVIDADO].programa_depois_do_proximo()
	var previsto: float = _turnos[CONVIDADO].fim + _turnos[CONVIDADO].segundos_do_proximo
	while _turnos[1].bloco == 1:
		_andar_com_turno(1)
	verificar_igual(_turnos[1].corte, Turno.Corte.INTERVALO, "o intervalo começou")
	while _turnos[1].falta_para_o_ar(_partidas[1].tempo()) > 0.05:
		_andar_com_turno(1)
	_cortar()
	while _turnos[1].programa != terceiro:
		_andar_com_turno(1)
	verificar(absf(_partidas[1].tempo() - previsto) < 0.1, "entrou %.1f s depois do previsto" % (_partidas[1].tempo() - previsto))
	_ate_o_bloco(Fases.blocos(4))
	verificar_igual(_turnos[CONVIDADO].segundos_do_proximo, 0.0, "não há próximo no fim")


func _ate_o_bloco(numero: int) -> void:
	while _turnos[1].bloco < numero:
		_turnos[1].fim = minf(_turnos[1].fim, _partidas[1].tempo() + 0.2)
		_andar_com_turno(1)
		_cortar()
	_andar_com_turno(30)


func _no_ar_com_tudo() -> void:
	_ligar_turnos(9, 2, 0.0)
	_turnos[1]._segundos_por_bloco = 0.0
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = _predio.marcas
		mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
		mundo.receitas = Objetos.receitas()
		for id: int in Fases.todos_os_objetos(1):
			mundo.adicionar_objeto(id, LONGE)
			mundo.objetos[id].guardado = id not in Fases.no_deposito(1)
	_andar_com_turno(30)


func _sorteio_com(semente: int) -> RandomNumberGenerator:
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = semente
	return sorteio


func _no_ar() -> void:
	_ligar_turnos(9, 2, 0.0)
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = _predio.marcas
		mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
		for id: int in Fases.objetos(1):
			mundo.adicionar_objeto(id, LONGE)
	_andar_com_turno(30)


func _por(id: int, lugar: Vector2) -> void:
	_mundos[1].objetos[id].posicao = lugar
