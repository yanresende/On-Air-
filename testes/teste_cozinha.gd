extends "res://testes/caso_com_turno.gd"
## A cozinha: cada marca recebe um móvel, e cada móvel, um objeto.

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Moveis: GDScript = preload("res://dados/moveis.gd")
const EstudioDeTv: GDScript = preload("res://visual/estudio_de_tv.gd")
const COZINHA: int = 1
const FOGAO: int = 1
const BANCADA: int = 2
const PANELA: int = 201
const BOLO: int = 202
const MICROFONE: int = 5
const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const LONGE: Vector2 = Vector2(420, 300)


func teste_dados_da_cozinha() -> void:
	var programa: Dictionary = Programas.TODOS[COZINHA]
	for id: int in Objetos.TODOS:
		for qual: String in ["sprite", "icone", "com_objeto"]:
			if Objetos.TODOS[id].has(qual):
				verificar(ResourceLoader.exists(Objetos.TODOS[id][qual]), "%d: %s existe" % [id, qual])
	for marca: int in Estudio.MARCAS_DO_PALCO:
		verificar(Objetos.TODOS[programa["moveis"][marca]]["grande"], "o móvel é grande")
		verificar(Objetos.TODOS[programa["fixos"][marca]].has("em_cima"), "e o objeto vai em cima")
	for fase: int in Fases.todas:
		var encaixes: Dictionary[int, Vector2] = Fases.encaixes(fase)
		var suportes: Dictionary[int, int] = Fases.suportes(fase)
		var com_moveis: Array = Fases.programas(fase).values().filter(func(outro: Dictionary) -> bool: return outro.has("moveis"))
		# O sofá do crítico, no chefão, tem uma vaga a mais.
		verificar_igual(suportes.size(), 3 * com_moveis.size() + int(Fases.chefao(fase)), "fase %d: só na cozinha e no reino" % fase)
		for em_cima: int in suportes:
			verificar(encaixes[em_cima].distance_to(encaixes[suportes[em_cima]]) < Ajustes.RAIO_DO_ENCAIXE, "logo ali")
			# No chefão, qualquer item do cardápio serve em qualquer marca.
			var quantos: int = Fases.cardapio(fase).size() if Fases.chefao(fase) else 3 if Fases.todas[fase].has("temas") else 1
			verificar_igual(Fases.aceitos(fase)[em_cima].size(), quantos, "fase %d: um objeto por tema" % fase)


func teste_o_movel_vem_antes_do_objeto() -> void:
	var mundo: Mundo = _novo_palco()
	_levar(mundo, PANELA, 1)
	verificar_igual(mundo.recusa(1), Mundo.Recusa.FALTA_O_SUPORTE, "falta o fogão")
	mundo.soltar(1, PANELA)
	verificar_igual(mundo.objetos[PANELA].dono, Mundo.NENHUM, "pode ficar no chão")
	verificar_igual(mundo.objeto_final(_marca(1)), Mundo.NENHUM, "mas não conta")
	mundo.objetos[PANELA].posicao = LONGE
	_levar(mundo, FOGAO, 1)
	verificar_igual(mundo.recusa(1), Mundo.Recusa.NENHUMA, "o fogão cabe")
	mundo.soltar(1, FOGAO)
	verificar_igual(mundo.objeto_no_encaixe(_marca(1)), FOGAO, "encaixou")
	verificar_igual(mundo.objeto_final(_marca(1)), Mundo.NENHUM, "ainda falta a panela")
	_levar(mundo, PANELA, 1)
	mundo.soltar(1, PANELA)
	verificar_igual(mundo.objeto_final(_marca(1)), PANELA, "completa")


func teste_objeto_errado_continua_na_mao() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.objetos[FOGAO].posicao = mundo.encaixes[_marca(1)]
	for errado: int in [BOLO, BANCADA, MICROFONE]:
		_levar(mundo, errado, 1)
		verificar_igual(mundo.recusa(1), Mundo.Recusa.ERRADO, "%d não cabe" % errado)
		mundo.soltar(1, errado)
		verificar_igual(mundo.objetos[errado].dono, 1, "%d continua na mão" % errado)
		mundo.posicoes[1] = LONGE
		mundo.soltar(1, errado)
		verificar_igual(mundo.objetos[errado].dono, Mundo.NENHUM, "longe, solta")
	# Quem cai da partida larga o que levava, mesmo ali.
	_levar(mundo, BOLO, 1)
	mundo.remover(1)
	verificar_igual(mundo.objetos[BOLO].dono, Mundo.NENHUM, "quem sai larga tudo")


func teste_movel_com_objeto_nao_sai_do_lugar() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.objetos[FOGAO].posicao = mundo.encaixes[_marca(1)]
	mundo.objetos[PANELA].posicao = mundo.encaixes[Estudio.em_cima_da_marca(_marca(1))]
	mundo.posicoes[1] = mundo.encaixes[_marca(1)]
	mundo.pegar(1, FOGAO)
	verificar_igual(mundo.objetos[FOGAO].dono, Mundo.NENHUM, "com a panela, ninguém tira o fogão")
	verificar_igual(mundo.objeto_ao_alcance(1), PANELA, "a panela sai")
	mundo.pegar(1, PANELA)
	mundo.posicoes[1] = LONGE
	mundo.soltar(1, PANELA)
	mundo.posicoes[1] = mundo.encaixes[_marca(1)]
	mundo.pegar(1, FOGAO)
	verificar_igual(mundo.objetos[FOGAO].dono, 1, "sem ela, sim")


## O convidado monta com a rede ruim, e as duas telas concordam.
func teste_montar_pela_rede_e_o_que_a_audiencia_ve() -> void:
	_ligar_turnos(9, 2, 0.05)
	for mundo: Mundo in _mundos.values():
		_por_palco(mundo)
	_andar_com_turno(60)
	_trazer_os_produzidos()
	_vestir_certo()
	verificar_igual(_turnos[1].programa, COZINHA, "a fase 1 começa pela cozinha")
	var no_ar: int = _marca_ao_vivo()
	_andar_com_turno(30)
	verificar_igual(_turnos[1].situacao, Audiencia.Situacao.MARCA_VAZIA, "nada na marca")
	_convidado_leva(BANCADA, no_ar)
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_mundos[id].objeto_no_encaixe(no_ar), BANCADA, "bancada na tela de %d" % id)
		verificar_igual(_turnos[id].prontos_agora, 1, "o móvel é uma das 6 partes")
	_mesma_situacao(no_ar, Audiencia.Situacao.SO_O_MOVEL, "falta o objeto")
	_convidado_leva(PANELA, no_ar)
	for id: int in _mundos:
		verificar_igual(_mundos[id].objetos[PANELA].dono, CONVIDADO, "a panela não cabe na bancada, na tela de %d" % id)
		_mundos[id].objetos[PANELA].dono = Mundo.NENHUM
		_mundos[id].objetos[PANELA].posicao = LONGE
	_convidado_leva(BOLO, no_ar)
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_mundos[id].objeto_final(no_ar), BOLO, "bolo na tela de %d" % id)
		verificar_igual(_turnos[id].prontos_agora, 2, "móvel e objeto na tela de %d" % id)
	_mesma_situacao(no_ar, Audiencia.Situacao.OBJETO_CERTO, "a audiência sobe")


func teste_a_barra_tem_uma_parte_por_peca() -> void:
	verificar_igual(Programas.partes(COZINHA), 6, "móveis e objetos")
	verificar_igual(Programas.partes(2), 3, "os outros programas não mudam")
	verificar(ResourceLoader.exists(Moveis.enfeite(201)), "o enfeite do tema existe")
	for quantos: int in [3, 6]:
		var fim: float = -1.0
		for i: int in quantos:
			var x: float = EstudioDeTv.lugar_do_bloco(i, quantos).x
			verificar(x > fim, "um bloco não cobre o outro")
			fim = x + EstudioDeTv.largura_do_bloco(quantos)
		verificar_igual(fim, 61.0, "a barra tem o mesmo tamanho com %d" % quantos)


func teste_moveis_que_ja_comecam_montados() -> void:
	var montados: Dictionary[int, int] = Fases.moveis_montados(1, 1)
	verificar_igual(montados.keys(), [BANCADA], "sozinho, na fase 1, a bancada já está lá")
	verificar(Fases.moveis_montados(1, 2).is_empty(), "com mais gente, não")
	verificar(Fases.moveis_montados(4, 1).is_empty(), "nem nas outras fases")


func teste_o_tema_e_sorteado_e_nunca_repete_seguido() -> void:
	verificar(Fases.dos_temas(1).is_empty() and Fases.dos_temas(3).is_empty(), "onde se faz o bolo, é sempre o aniversário")
	for fase: int in Fases.todas:
		if Fases.dos_temas(fase).is_empty():
			continue
		var vistos: Dictionary[int, bool] = {}
		for semente: int in 40:
			var anterior: int = -1
			for bloco: Roteiro.Bloco in Roteiro.criar(Fases.programas(fase), Estudio.MARCAS_DO_PALCO, 9, _sorteio_com(semente), Fases.ordem(fase)):
				if bloco.programa != COZINHA:
					continue
				var tema: int = _tema_de(bloco.objetos[1])
				for marca: int in bloco.objetos:
					verificar_igual(_tema_de(bloco.objetos[marca]), tema, "os três são do mesmo tema")
					verificar_igual(Estudio.numero_da_marca(bloco.objetos[marca]), marca, "cada um no seu móvel")
				verificar(tema != anterior, "nunca duas vezes seguidas")
				anterior = tema
				vistos[tema] = true
		verificar_igual(vistos.size(), 3, "fase %d: todos os temas aparecem" % fase)


func teste_distracoes_cabem_no_deposito() -> void:
	for fase: int in [4]:
		for semente: int in 60:
			var sorteio: RandomNumberGenerator = _sorteio_com(semente)
			var pedidos: Array = Moveis.montagens(COZINHA)[semente % 3].values()
			var presentes: Array[int] = Fases.presentes(fase, pedidos, sorteio)
			verificar_igual(presentes.size(), 3 + int(Fases.todas[fase].get("distracoes", 0)), "os do tema e as distrações")
			verificar(pedidos.all(func(id: int) -> bool: return id in presentes), "nenhum do tema falta")
			var quais: Array[int] = presentes.duplicate()
			for id: int in Fases.no_deposito(fase, 4):
				if id not in Fases.dos_temas(fase):
					quais.append(id)
			var lugares: Dictionary[int, Vector2] = Fases.mapa(fase).lugares_no_deposito(quais, {} as Dictionary[int, Vector2], sorteio)
			for id: int in quais:
				for outro: int in quais:
					if outro > id:
						var distancia: Vector2 = (lugares[id] - lugares[outro]).abs()
						verificar(distancia.y >= Estudio.ALTURA_DA_FILEIRA
								or distancia.x >= (Estudio._largura(id) + Estudio._largura(outro)) / 2.0,
								"fase %d, semente %d: %d não cobre %d" % [fase, semente, id, outro])


func teste_objeto_de_outro_tema_nao_encaixa() -> void:
	var mundo: Mundo = _novo_palco(4)
	var em_cima: int = Estudio.em_cima_da_marca(_marca(1, 4))
	mundo.exigidos = { em_cima: 211 } as Dictionary[int, int]
	mundo.objetos[FOGAO].posicao = mundo.encaixes[_marca(1, 4)]
	_levar(mundo, PANELA, 1, 4)
	verificar_igual(mundo.recusa(1), Mundo.Recusa.ERRADO, "é de outro tema")
	mundo.soltar(1, PANELA)
	verificar_igual(mundo.objetos[PANELA].dono, 1, "continua na mão")
	mundo.remover(1)
	verificar(mundo.objeto_no_encaixe(em_cima) != PANELA, "nem quando quem leva sai da partida")
	# Arremessado, cai no chão.
	mundo.posicoes[1] = LONGE
	mundo.decide_voos = true
	mundo.chance_de_quebrar = 0.0
	mundo.arremesso_maximo = 1000.0
	mundo.velocidade_do_arremesso = 300.0
	for id: int in [PANELA, 211]:
		mundo.objetos[id].posicao = LONGE
		mundo.objetos[id].dono = 1
		mundo.arremessar(1, id, mundo.encaixes[em_cima] - LONGE)
		for i: int in 600:
			mundo.passo(1.0 / 60.0, {} as Dictionary[int, Array])
		verificar(mundo.objetos[id].voo == null, "o voo acabou")
		verificar_igual(mundo.objeto_no_encaixe(em_cima), Mundo.NENHUM if id == PANELA else 211, "só a do tema encaixa")
		mundo.objetos[PANELA].posicao = LONGE


## O convidado não sabe o tema: vê encaixar e, quando o anfitrião recusa, o objeto volta à mão.
func teste_o_convidado_recebe_a_recusa() -> void:
	_ligar(9, 2, 0.05)
	for mundo: Mundo in _mundos.values():
		_por_palco(mundo, 4)
		mundo.objetos[FOGAO].posicao = mundo.encaixes[_marca(1, 4)]
		mundo.objetos[PANELA].dono = CONVIDADO
		mundo.posicoes[CONVIDADO] = mundo.encaixes[_marca(1, 4)]
	var em_cima: int = Estudio.em_cima_da_marca(_marca(1, 4))
	_mundos[1].exigidos = { em_cima: 211 } as Dictionary[int, int]
	var recusas: Array[int] = [0]
	_partidas[CONVIDADO].soltar_recusado.connect(func() -> void: recusas[0] += 1)
	_andar(10, false)
	_apertando.append(CONVIDADO)
	_andar(90, false)
	for id: int in _mundos:
		verificar_igual(_mundos[id].objetos[PANELA].dono, CONVIDADO, "na mão, na tela de %d" % id)
	verificar_igual(recusas[0], 1, "um aviso só")


## Uma partida inteira da fase 4, com o tema trocando depois de cada cozinha.
func teste_os_objetos_acompanham_o_tema() -> void:
	_ligar(9, 2, 0.0)
	var turno: Turno = Turno.new(1, _nova_camera())
	turno._camera.dirigir(7, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA, Ajustes.CAMERA_PARADA_MAXIMA,
			Ajustes.ANTECEDENCIA_DO_TRAJETO)
	turno.sozinho = true
	turno.conduzir(5, Estudio.MARCAS_DO_PALCO, 5.0, Ajustes.CORPO_DO_JOGADOR)
	turno.escolher_fase(4)
	turno.atualizar_jogadores([1] as Array[int])
	var mundo: Mundo = _mundos[1]
	_por_palco(mundo, 4)
	for id: int in Fases.dos_temas(4):
		mundo.objetos[id].guardado = _tema_de(id) != 0
	var tempo: float = 0.0
	var conferidos: Dictionary[int, bool] = {}
	for i: int in 60 * 30:
		tempo += 1.0 / 60.0
		if turno.fase == Turno.Fase.INICIO:
			turno.confirmar()
		turno.passo(tempo, mundo, {} as Dictionary[int, int])
		if turno.bloco == 0 or conferidos.has(turno.bloco):
			continue
		conferidos[turno.bloco] = true
		for pedido: Roteiro.Bloco in turno._blocos.slice(turno.bloco - 1):
			if pedido.programa == COZINHA:
				var em_cena: Array = Fases.dos_temas(4).filter(func(id: int) -> bool: return not mundo.objetos[id].guardado)
				verificar_igual(em_cena.size(), 3 + int(Fases.todas[4]["distracoes"]), "bloco %d: só estes" % turno.bloco)
				for marca: int in pedido.objetos:
					verificar(pedido.objetos[marca] in em_cena, "bloco %d: a do tema está lá" % turno.bloco)
					verificar_igual(mundo.exigidos[Estudio.em_cima_da_marca(_marca(marca, 4))], pedido.objetos[marca], "e é a que encaixa")
				break
	verificar_igual(conferidos.size(), Fases.blocos(4), "a partida inteira")


func _sorteio_com(semente: int) -> RandomNumberGenerator:
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = semente
	return sorteio


## Com a câmera parada na marca e ninguém no quadro.
func _mesma_situacao(marca: int, esperada: Audiencia.Situacao, texto: String) -> void:
	for mundo: Mundo in _mundos.values():
		mundo.posicoes[CONVIDADO] = LONGE
	for i: int in PASSOS_DO_BLOCO:
		if _turnos[1]._camera.marca_parada(_partidas[1].tempo()) == marca:
			break
		_turnos[1].fim = _partidas[1].tempo() + 30.0
		_andar_com_turno(1)
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_turnos[id].situacao, esperada, "%s, na tela de %d" % [texto, id])


func _marca(numero: int, fase: int = 1) -> int:
	return Estudio.id_da_marca(Fases.estudio_de(fase, COZINHA), numero)


## O convidado chega à marca com o objeto na mão e aperta o botão.
func _convidado_leva(id_objeto: int, marca: int) -> void:
	for mundo: Mundo in _mundos.values():
		mundo.objetos[id_objeto].dono = CONVIDADO
		mundo.posicoes[CONVIDADO] = mundo.encaixes[marca]
	_andar_com_turno(10)
	_apertando.append(CONVIDADO)
	_andar_com_turno(40)


func _novo_palco(fase: int = 1) -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.posicoes = { 1: LONGE } as Dictionary[int, Vector2]
	_por_palco(mundo, fase)
	return mundo


func _por_palco(mundo: Mundo, fase: int = 1) -> void:
	mundo.encaixes = Fases.encaixes(fase)
	mundo.aceitos = Fases.aceitos(fase)
	mundo.suportes = Fases.suportes(fase)
	mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
	for id: int in Fases.todos_os_objetos(fase):
		mundo.adicionar_objeto(id, LONGE)


func _levar(mundo: Mundo, id_objeto: int, marca: int, fase: int = 1) -> void:
	mundo.objetos[id_objeto].dono = 1
	mundo.posicoes[1] = mundo.encaixes[_marca(marca, fase)]


func _tema_de(id: int) -> int:
	@warning_ignore("integer_division")
	return id % 100 / 10
