extends "res://testes/caso_com_turno.gd"

const Cidade: GDScript = preload("res://tv/cidade.gd")
const Dados: GDScript = preload("res://dados/cidade.gd")
const Cenario: GDScript = preload("res://dados/mundo.gd")
const Van: GDScript = preload("res://visual/van.gd")
const PASSO: float = 1.0 / 60.0
## Só um lugar por fase, e só as fases de verdade. A 101 é o chefão da cafeteria.
const TODAS: Array[int] = [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 101]


func teste_cada_fase_tem_um_lugar_ligado_as_ruas() -> void:
	verificar_igual(Dados.LUGARES.keys(), TODAS, "um lugar por fase")
	for fase: int in TODAS:
		verificar(Fases.todas.has(fase), "a fase %d existe" % fase)
		verificar(Dados.RUAS.any(func(rua: Dictionary) -> bool:
				return Dados.LUGARES[fase]["parada"] in [rua["de"], rua["ate"]]), "há rua até a fase %d" % fase)
	for rua: Dictionary in Dados.RUAS:
		var lugar: Vector2 = rua["de"]
		while lugar != rua["ate"]:
			lugar = lugar.move_toward(rua["ate"], 2.0)
			var perto: Array[int] = TODAS.filter(func(fase: int) -> bool:
					return Cidade.obra(fase).distance_to(lugar) <= Ajustes.ALCANCE_DA_FASE)
			verificar(perto.size() <= 1, "uma placa por vez em %s: %s" % [lugar, perto])


func teste_as_ruas_sao_as_do_desenho() -> void:
	var arte: Dictionary = Cenario.ler()
	for fase: int in arte["fases"].keys().map(func(nome: String) -> int: return int(nome)):
		var lugar: Dictionary = arte["fases"][str(fase)]
		verificar_igual(Dados.LUGARES[fase]["parada"], Vector2(lugar["x"], lugar["y"]), "parada da fase %d" % fase)
	verificar_igual(Cidade.obra(4), Vector2(arte["bloqueio_fase_4"]["x"], arte["bloqueio_fase_4"]["y"]), "a barreira")
	verificar(ResourceLoader.exists(Cenario.CHAO), "há o chão")
	verificar_igual(Cenario.placas().keys(), TODAS, "uma placa por fase")
	verificar(ResourceLoader.exists(Cenario.desenho("placa_fase_101")), "a placa do chefão tem desenho")
	for nome: String in Cenario.CHAO_A_MAIS:
		verificar(ResourceLoader.exists(Cenario.PROVISORIOS % nome), "o ramal do chefão tem desenho")
	for fase: int in TODAS:
		verificar(ResourceLoader.exists(Cenario.desenho("placa_fase_%d" % fase)), "há a placa %d" % fase)
	for aberto: bool in [false, true]:
		for objeto: Dictionary in Cenario.objetos(aberto):
			verificar(ResourceLoader.exists(Cenario.desenho(objeto["sprite"])), "há o desenho %s" % objeto["sprite"])


func teste_nada_fica_em_cima_das_ruas() -> void:
	var pes: Array[Vector2] = Cenario.placas().values()
	for objeto: Dictionary in Cenario.objetos(true):
		pes.append(objeto["base"])
	for pe: Vector2 in pes:
		for rua: Dictionary in Dados.RUAS:
			var perto: Vector2 = Geometry2D.get_closest_point_to_segment(pe, rua["de"], rua["ate"])
			verificar(perto.distance_to(pe) > Cenario.ler()["largura_da_rua"] / 2.0, "%s fora da rua" % pe)


func teste_da_para_dirigir_ate_cada_fase_e_voltar() -> void:
	var cidade: Cidade = Cidade.new(1)
	cidade.abrir(TODAS)
	for caminho: Array in [[Vector2(422, 413), Vector2(422, 236), Vector2(228, 236)], [Vector2(75, 236)], [Vector2(422, 236), Vector2(422, 110)], [Vector2(422, 236), Vector2(667, 236)], [Vector2(885, 236)], [Vector2(842, 236), Vector2(842, 110)], [Vector2(842, 236), Vector2(500, 236), Vector2(500, 338)],
			[Vector2(422, 236), Vector2(422, 413), Vector2(250, 413), Vector2(250, 484)], [Vector2(250, 413), Vector2(422, 413), Vector2(810, 413)], [Vector2(735, 413), Vector2(735, 495)],
			[Vector2(735, 413), Vector2(422, 413), Vector2(198, 413)]]:
		for ponto: Vector2 in caminho:
			verificar(_dirigir(cidade, ponto), "chegou a %s" % ponto)
		verificar(cidade.fase_por_perto() != Cidade.NENHUMA, "a placa aparece")


func teste_a_obra_segura_a_van_e_mostra_a_placa() -> void:
	var cidade: Cidade = Cidade.new(1)
	cidade.abrir([1] as Array[int])
	verificar(_dirigir(cidade, Vector2(422, 413)), "a primeira rua é livre")
	verificar_igual(cidade.fase_por_perto(), Cidade.NENHUMA, "no cruzamento, nenhuma placa")
	for i: int in 180:
		cidade.passo(PASSO, Vector2.RIGHT)
	verificar(cidade.posicao.x < Cidade.obra(4).x, "parou antes da obra")
	verificar_igual(cidade.fase_por_perto(), 4, "a placa diz o que falta")
	cidade.abrir(TODAS)
	for i: int in 180:
		cidade.passo(PASSO, Vector2.RIGHT)
	verificar_igual(cidade.posicao.x, 810.0 + Ajustes.FOLGA_DA_VAN, "depois de abrir, passa")


func teste_a_van_nunca_sai_da_rua() -> void:
	var cidade: Cidade = Cidade.new(1)
	cidade.abrir([1, 2] as Array[int])
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = 5
	var fora: int = 0
	for i: int in 200:
		var direcao: Vector2 = Vector2.from_angle(sorteio.randf() * TAU)
		for j: int in 20:
			cidade.passo(PASSO, direcao)
			if cidade._na_rua(cidade.posicao).distance_to(cidade.posicao) > 0.01:
				fora += 1
	verificar_igual(fora, 0, "sempre na rua")


func teste_a_van_vira_para_quatro_lados() -> void:
	for lado: Vector2 in Van.DESENHOS:
		verificar_igual(Van.lado_de(Vector2.ZERO, lado), lado, "lado %s" % lado)
		verificar_igual(Van.lado_de(lado, Vector2.ZERO), lado, "parada, continua igual")
		verificar_igual(Van.lado_de(lado, lado.rotated(0.2)), lado, "o analógico não precisa ser exato")
		verificar_igual(Van.lado_de(lado, lado.rotated(PI / 4.0)), lado, "na diagonal, mantém")
		verificar_igual(Van.lado_de(lado, lado.rotated(-PI / 4.0)), lado, "nas duas diagonais")
		verificar(Van.lado_de(lado, -lado.rotated(PI / 4.0)) != lado, "não anda de ré")


func teste_so_o_anfitriao_leva_a_equipe() -> void:
	_na_cidade([1, 2])
	for id: int in _turnos:
		verificar(_turnos[id].na_cidade, "os dois estão na cidade")
		verificar_igual(_turnos[id].fases_abertas, [1, 2] as Array[int], "as fases do anfitrião")
		verificar_igual(_turnos[id].total_de_estrelas, 3, "as estrelas dele")
		verificar_igual(_turnos[id].melhores.get(1), 3, "e o recorde")
	_confirmar_todos()
	_turnos[CONVIDADO].entrar_na_fase(2)
	_turnos[1].entrar_na_fase(3)
	_andar_com_turno(30)
	verificar(_turnos[1].na_cidade and _turnos[1].prontos.is_empty(), "o convidado não entra, nem em fase trancada")
	_turnos[1].entrar_na_fase(2)
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar(not _turnos[id].na_cidade, "saíram da cidade")
		verificar_igual(_turnos[id].escolha, 2, "na fase da parada")
	for id: int in _turnos:
		_turnos[id].confirmar()
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].fase, Turno.Fase.NO_AR, "começou")
	_turnos[1].ir_a_cidade([1] as Array[int], 0, {} as Dictionary[int, int])
	verificar(not _turnos[1].na_cidade, "não se sai no meio do programa")


func teste_a_van_e_a_buzina_chegam_ao_convidado() -> void:
	_na_cidade([1])
	var buzinas: Array[int] = []
	_turnos[1].buzinou.connect(func(jogador: int) -> void: buzinas.append(jogador))
	var cidade: Cidade = Cidade.new(1)
	cidade.abrir([1] as Array[int])
	for i: int in 120:
		cidade.passo(PASSO, Vector2.RIGHT if i < 60 else Vector2.ZERO)
		_partidas[1].enviar_veiculo(cidade.posicao, cidade.direcao)
		_turnos[CONVIDADO].buzinar()
		_andar_com_turno(1)
	verificar(_partidas[CONVIDADO].recebeu_veiculo() and not _partidas[1].recebeu_veiculo(), "só o convidado recebe")
	verificar(_partidas[CONVIDADO].posicao_do_veiculo().distance_to(cidade.posicao) < 1.0, "no mesmo lugar")
	verificar(buzinas.size() >= 2 and buzinas.size() <= 5 and buzinas.all(func(id: int) -> bool: return id == CONVIDADO),
			"buzinou, com pausa entre uma e outra: %d" % buzinas.size())


func teste_quem_chega_na_cidade_recebe_as_fases() -> void:
	_na_cidade([1, 2, 3])
	_turnos[1].atualizar_jogadores([1])
	_andar_com_turno(5)
	_turnos[CONVIDADO].na_cidade = false
	_turnos[CONVIDADO].fases_abertas = []
	_turnos[1].atualizar_jogadores([1, CONVIDADO])
	_andar_com_turno(30)
	verificar(_turnos[CONVIDADO].na_cidade, "vai direto à cidade")
	verificar_igual(_turnos[CONVIDADO].fases_abertas, [1, 2, 3] as Array[int], "com as fases")


func _na_cidade(abertas: Array[int]) -> void:
	_ligar_turnos(9, 2, 0.02)
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
	_turnos[1].ir_a_cidade(abertas, 3, { 1: 3 } as Dictionary[int, int])
	_andar_com_turno(30)


## Aponta para o ponto até chegar perto, como uma pessoa faria. Falso se demorar demais.
func _dirigir(cidade: Cidade, ponto: Vector2) -> bool:
	for i: int in 600:
		if cidade.posicao.distance_to(ponto) < 10.0:
			return true
		cidade.passo(PASSO, cidade.posicao.direction_to(ponto))
	return false
