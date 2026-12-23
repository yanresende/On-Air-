extends "res://testes/caso_com_turno.gd"
## A volta dos objetos ao depósito e quanto tempo a montagem de cada programa pede.

const LONGE: Vector2 = Vector2(420, 300)
const CELULA: float = 8.0
const SORTEIOS: int = 8


func teste_arrumacoes_do_deposito() -> void:
	for fase: int in Fases.todas:
		var predio: Estudio = Fases.mapa(fase)
		var vistos: Dictionary[int, Dictionary] = {}
		for semente: int in 200:
			var lugares: Dictionary[int, Vector2] = predio.lugares_no_deposito(Fases.no_deposito(fase),
					{} as Dictionary[int, Vector2], _sorteio_com(semente))
			verificar_igual(lugares.size(), Fases.no_deposito(fase).size(), "fase %d: todos têm lugar" % fase)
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
	var estudio: int = _turnos[1].estudio_ao_vivo()
	# Um no palco, um quebrado no palco e um na mão. No outro estúdio, um já montado.
	_por(saindo[0], _predio.marcas[Estudio.id_da_marca(estudio, 1)])
	_por(saindo[1], _predio.marcas[Estudio.id_da_marca(estudio, 2)])
	anfitriao.objetos[saindo[1]].quebrado = true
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
		for voltou: int in [saindo[0], saindo[1]]:
			verificar(_predio.deposito.has_point(objetos[voltou].posicao), "voltou, na tela de %d" % id)
		verificar(objetos[saindo[1]].quebrado, "continua quebrado")
		verificar_igual(objetos[saindo[2]].dono, 1, "continua na mão")
		verificar_igual(objetos[entrando[0]].posicao, marca_pronta, "o que já estava montado fica")
		for objeto: int in objetos:
			verificar_igual(objetos[objeto].posicao, anfitriao.objetos[objeto].posicao, "igual nas duas telas")


func teste_cada_partida_comeca_arrumada_de_outro_jeito() -> void:
	_no_ar()
	var antes: Dictionary[int, Vector2] = {}
	for id: int in Fases.objetos(1):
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


## O mínimo para montar cada cenário, andando sem errar o caminho. Não conta o figurino.
func teste_tempo_minimo_de_montagem() -> void:
	for fase: int in Fases.todas:
		var predio: Estudio = Fases.mapa(fase)
		var grade: AStarGrid2D = _grade(predio)
		for programa: int in Fases.programas(fase):
			var objetos: Array[int] = []
			objetos.assign(Fases.programas(fase)[programa]["objetos"])
			var marcas: Array[int] = Estudio.marcas_do_estudio(Fases.estudio_de(fase, programa))
			var tempos: Array[float] = [0.0, 0.0]
			for semente: int in SORTEIOS:
				var sorteio: RandomNumberGenerator = _sorteio_com(semente)
				var lugares: Dictionary[int, Vector2] = predio.lugares_no_deposito(Fases.no_deposito(fase),
						{} as Dictionary[int, Vector2], sorteio)
				var voltas: Array[Vector2] = []
				for i: int in objetos.size():
					var marca: Vector2 = predio.marcas[marcas[(i + semente) % 3]]
					var fator: float = Ajustes.VELOCIDADE_COM_OBJETO_GRANDE if Objetos.TODOS[objetos[i]]["grande"] else 1.0
					if lugares.has(objetos[i]):
						var caminho: float = _segundos(grade, lugares[objetos[i]], marca, Ajustes.RAIO_DO_ENCAIXE)
						voltas.append(Vector2(caminho / fator, _segundos(grade, marca, lugares[objetos[i]], Ajustes.ALCANCE)))
						continue
					# Uma peça, a volta, a outra peça, a montagem e a ida até a marca.
					var pecas: Array = Objetos.TODOS[objetos[i]]["pecas"]
					var bancada: Vector2 = predio.oficina.get_center()
					var total: float = Ajustes.SEGUNDOS_DA_MONTAGEM
					for peca: int in pecas:
						total += _segundos(grade, lugares[peca], bancada, 0.0)
					total += _segundos(grade, bancada, lugares[pecas[1]], Ajustes.ALCANCE)
					total += _segundos(grade, bancada, marca, Ajustes.RAIO_DO_ENCAIXE) / fator
					voltas.append(Vector2(total, _segundos(grade, marca, lugares[pecas[0]], Ajustes.ALCANCE)))
				tempos[0] += _de_uma_pessoa(voltas) / SORTEIOS
				tempos[1] += _de_uma_dupla(voltas) / SORTEIOS
			print("  fase %d, %s: %.0f s sozinho, %.0f s em dupla" % [fase, Programas.TODOS[programa]["nome"],
					tempos[0], tempos[1]])
			verificar(tempos[0] > 0.0 and tempos[0] < Ajustes.SEGUNDOS_POR_BLOCO, "dá para montar sozinho em um bloco")
			verificar(tempos[1] < tempos[0], "em dupla é mais rápido")


## Vai e volta com todos, menos a volta do último: a mais longa.
static func _de_uma_pessoa(voltas: Array[Vector2]) -> float:
	var soma: float = 0.0
	var maior: float = 0.0
	for volta: Vector2 in voltas:
		soma += volta.x + volta.y
		maior = maxf(maior, volta.y)
	return soma - maior


## A melhor divisão dos objetos entre dois.
static func _de_uma_dupla(voltas: Array[Vector2]) -> float:
	var melhor: float = INF
	for divisao: int in 1 << voltas.size():
		var partes: Array = [[] as Array[Vector2], [] as Array[Vector2]]
		for i: int in voltas.size():
			partes[(divisao >> i) & 1].append(voltas[i])
		melhor = minf(melhor, maxf(_de_uma_pessoa(partes[0]), _de_uma_pessoa(partes[1])))
	return melhor


func _grade(predio: Estudio) -> AStarGrid2D:
	var grade: AStarGrid2D = AStarGrid2D.new()
	grade.region = Rect2i(0, 0, ceili(predio.chao.end.x / CELULA), ceili(predio.chao.end.y / CELULA))
	grade.cell_size = Vector2(CELULA, CELULA)
	grade.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grade.update()
	for x: int in grade.region.size.x:
		for y: int in grade.region.size.y:
			var lugar: Vector2 = Vector2(x, y) * CELULA
			grade.set_point_solid(Vector2i(x, y), not predio.chao.has_point(lugar)
					or predio.paredes.any(func(parede: Rect2) -> bool: return parede.has_point(lugar)))
	return grade


func _segundos(grade: AStarGrid2D, de: Vector2, para: Vector2, sobra: float) -> float:
	return maxf(_caminho(grade, de, para) - sobra, 0.0) / Ajustes.VELOCIDADE_DO_JOGADOR


func _caminho(grade: AStarGrid2D, de: Vector2, para: Vector2) -> float:
	var pontos: PackedVector2Array = grade.get_point_path(Vector2i((de / CELULA).round()), Vector2i((para / CELULA).round()))
	verificar(pontos.size() > 0, "há caminho de %s a %s" % [de, para])
	var soma: float = 0.0
	for i: int in range(1, pontos.size()):
		soma += pontos[i].distance_to(pontos[i - 1])
	return soma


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
