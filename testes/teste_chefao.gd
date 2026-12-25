extends "res://testes/caso_com_turno.gd"
## O chefão da cafeteria, na versão de teste: dados, mapa, receitas e o turno pela rede.

const Producao: GDScript = preload("res://base/sim/producao.gd")
const DadosDaProducao: GDScript = preload("res://dados/producao.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const Pedidos: GDScript = preload("res://tv/pedidos.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Quebra: GDScript = preload("res://tv/quebra.gd")
const Caranguejo: GDScript = preload("res://tv/caranguejo.gd")
const CAFETERIA: int = 101
const MOVEIS: Array[int] = [41, 42, 43]
const DELTA: float = 1.0 / 60.0
## A planta pede no máximo uns 300 px das máquinas até qualquer marca.
const MAXIMO_ATE_A_MARCA: float = 300.0


func teste_fica_depois_da_praia_sem_mudar_o_numero_das_fases() -> void:
	var ordem: Array = Fases.todas.keys()
	verificar_igual(ordem[ordem.find(5) + 1], CAFETERIA, "logo depois da fase 5")
	for fase: int in range(1, 12):
		verificar(Fases.todas.has(fase), "a fase %d continua com o mesmo número" % fase)
	verificar(Fases.chefao(CAFETERIA), "é um chefão")
	verificar(not Fases.chefao(5), "a praia não")


func teste_dados_dos_tres_atos() -> void:
	verificar_igual(Fases.blocos(CAFETERIA), 3, "um bloco por ato")
	for jogadores: int in range(1, 5):
		for ato: int in range(1, 4):
			verificar_igual(Fases.segundos(CAFETERIA, jogadores, ato), Chefao.segundos(jogadores, ato), "%d jogadores: a duração do ato %d" % [jogadores, ato])
		verificar_igual(Fases.preparo(CAFETERIA, jogadores, 7), Chefao.preparo(jogadores), "%d jogadores: preparo para montar" % jogadores)
		verificar_igual(Fases.intervalo(CAFETERIA, jogadores), Chefao.intervalo(jogadores), "%d jogadores: intervalo comercial" % jogadores)
		verificar(Fases.moveis_montados(CAFETERIA, jogadores).is_empty(), "%d jogadores: os móveis começam fora do palco" % jogadores)
	verificar_igual(Chefao.segundos(2, 2), 100.0, "o segundo ato tem 100 s")
	verificar(Fases.mapa(CAFETERIA).mesa.has_area(), "tem mesa do diretor")
	for ato: int in range(1, 4):
		verificar_igual(Fases.novidade(CAFETERIA, ato), "", "sem o aviso de último bloco no ato %d: nada se gasta" % ato)
	verificar_igual(Fases.cardapio_do_ato(CAFETERIA, 1).size(), 2, "a abertura pede só espresso e croissant")
	verificar(DadosDaProducao.tipo("mocha") in Fases.cardapio_do_ato(CAFETERIA, 3), "o mocha é do terceiro ato")
	verificar(DadosDaProducao.tipo("mocha") not in Fases.cardapio_do_ato(CAFETERIA, 2), "e não do segundo")
	verificar(not Chefao.tem_quebra(1) and not Chefao.tem_cachorro(1) and not Chefao.tem_critico(1), "a abertura é calma")
	verificar(Chefao.tem_critico(3) and not Chefao.tem_critico(2), "o crítico vem no terceiro")
	verificar(not Fases.mapa(CAFETERIA).camarim.has_area(), "sem camarim, e sem o texto do que a barista veste")
	var cardapio: Array[int] = Fases.cardapio(CAFETERIA)
	verificar_igual(cardapio.size(), 5, "espresso, latte, café gelado, mocha e croissant")
	verificar(DadosDaProducao.tipo("espresso") in cardapio, "o espresso pode ser pedido")
	verificar_igual(Fases.objetos(CAFETERIA), MOVEIS, "no depósito, só os móveis")
	for marca: int in Estudio.marcas_do_estudio(1):
		verificar_igual(Fases.aceitos(CAFETERIA)[Estudio.em_cima_da_marca(marca)], cardapio, "qualquer item em qualquer marca")
	for nome: String in ["croissant", "latte"]:
		verificar(DadosDaProducao.tipo(nome) in Fases.produzidos(CAFETERIA), "%s sai das máquinas" % nome)


func teste_as_maquinas_ficam_perto_de_todas_as_marcas() -> void:
	var postos: Producao = Fases.producao(CAFETERIA, false)
	var maquinas: Dictionary[int, Producao.Maquina] = postos.maquinas()
	verificar_igual(maquinas.size(), 4, "duas máquinas de café, a mesa de bebidas e o forno")
	var encaixes: Dictionary[int, Vector2] = Fases.encaixes(CAFETERIA)
	for id: int in maquinas:
		for marca: int in Estudio.marcas_do_estudio(1):
			var distancia: float = maquinas[id].lugar.distance_to(encaixes[marca])
			verificar(distancia <= MAXIMO_ATE_A_MARCA, "máquina em %s até a marca %d: %.0f px" % [maquinas[id].lugar, marca, distancia])


## Quem vem de baixo chega a cada marca sem entrar no quadro das outras.
func teste_cada_marca_se_alcanca_por_fora_do_quadro_das_outras() -> void:
	var predio: Estudio = Fases.mapa(CAFETERIA)
	var encaixes: Dictionary[int, Vector2] = Fases.encaixes(CAFETERIA)
	for marca: int in Estudio.marcas_do_estudio(1):
		var alvo: Vector2 = encaixes[Estudio.em_cima_da_marca(marca)]
		for y: float in range(int(alvo.y + Ajustes.RAIO_DO_ENCAIXE * 0.8), int(predio.palcos[1].end.y) + 60):
			var corpo: Rect2 = Rect2(Vector2(alvo.x, y) + Ajustes.CORPO_DO_JOGADOR.position, Ajustes.CORPO_DO_JOGADOR.size)
			for outra: int in Estudio.marcas_do_estudio(1):
				if outra == marca:
					continue
				var quadro: Rect2 = Rect2(predio.quadros[outra] - Ajustes.QUADRO_DA_CAMERA / 2.0, Ajustes.QUADRO_DA_CAMERA)
				if quadro.intersects(corpo):
					verificar(false, "para chegar à marca %d, passa no quadro da %d em y=%d" % [marca, outra, y])
					return
	verificar(true, "todas alcançáveis")


func teste_espresso_latte_e_croissant() -> void:
	var mundo: Mundo = _cafeteria_sem_rede()
	var espresso: int = DadosDaProducao.tipo("espresso")
	_pegar_na_caixa(mundo, "graos")
	_por_na_maquina(mundo, "maquina_de_cafe")
	_esperar(mundo, 4.1)
	_tirar_da_maquina(mundo, "maquina_de_cafe")
	verificar_igual(mundo.tipo(mundo.objeto_na_mao(1)), espresso, "espresso em 4 s")
	_por_na_maquina(mundo, "mesa_de_bebidas")
	_pegar_na_caixa(mundo, "leite")
	_por_na_maquina(mundo, "mesa_de_bebidas")
	_segurar(mundo, 2.1)
	_tirar_da_maquina(mundo, "mesa_de_bebidas")
	verificar_igual(mundo.tipo(mundo.objeto_na_mao(1)), DadosDaProducao.tipo("latte"), "latte segurando 2 s")
	mundo.soltar(1, mundo.objeto_na_mao(1))
	mundo.objetos[mundo.objeto_ao_alcance(1)].guardado = true
	_pegar_na_caixa(mundo, "croissant_cru")
	_por_na_maquina(mundo, "forno")
	_esperar(mundo, 8.1)
	_tirar_da_maquina(mundo, "forno")
	verificar_igual(mundo.tipo(mundo.objeto_na_mao(1)), DadosDaProducao.tipo("croissant"), "croissant em 8 s")


func teste_cafe_gelado_e_mocha() -> void:
	var mundo: Mundo = _cafeteria_sem_rede()
	for receita: Array in [["gelo", "cafe_gelado"], ["chocolate", "mocha"]]:
		_pegar_na_caixa(mundo, "graos")
		_por_na_maquina(mundo, "maquina_de_cafe")
		_esperar(mundo, 4.1)
		_tirar_da_maquina(mundo, "maquina_de_cafe")
		_por_na_maquina(mundo, "mesa_de_bebidas")
		_pegar_na_caixa(mundo, receita[0])
		_por_na_maquina(mundo, "mesa_de_bebidas")
		_segurar(mundo, 2.1)
		_tirar_da_maquina(mundo, "mesa_de_bebidas")
		verificar_igual(mundo.tipo(mundo.objeto_na_mao(1)), DadosDaProducao.tipo(receita[1]), "%s na mesa de bebidas" % receita[1])
		verificar(mundo.tipo(mundo.objeto_na_mao(1)) in Fases.cardapio(CAFETERIA), "%s pode ser pedido" % receita[1])
		_jogar_fora(mundo)


## Na mão esfria; servido na marca, espera quente. Sozinho, demora o dobro.
func teste_o_cafe_esfria_menos_no_palco() -> void:
	verificar_igual(Fases.producao(CAFETERIA, false).segundos_quente[DadosDaProducao.tipo("espresso")], Chefao.esfria_em(), "com equipe")
	verificar_igual(Fases.producao(CAFETERIA, true).segundos_quente[DadosDaProducao.tipo("espresso")], 40.0, "sozinho")
	var mundo: Mundo = _cafeteria_sem_rede()
	var frio: int = DadosDaProducao.tipo(Chefao.CAFE_FRIO)
	var na_mao: int = _exemplar(mundo, DadosDaProducao.tipo("latte"))
	var servido: int = _exemplar(mundo, DadosDaProducao.tipo("espresso"))
	mundo.objetos[na_mao].guardado = false
	mundo.objetos[na_mao].dono = 1
	mundo.objetos[servido].guardado = false
	mundo.objetos[servido].posicao = mundo.encaixes[Estudio.em_cima_da_marca(Estudio.id_da_marca(1, 2))]
	_esperar(mundo, Chefao.esfria_em() - 1.0)
	verificar_igual(mundo.tipo(mundo.objeto_na_mao(1)), DadosDaProducao.tipo("latte"), "ainda quente")
	_esperar(mundo, 2.0)
	verificar_igual(mundo.tipo(mundo.objeto_na_mao(1)), frio, "esfriou na mão")
	verificar(not mundo.objetos[servido].guardado, "o servido continua lá")
	verificar_igual(mundo.tipo(servido), DadosDaProducao.tipo("espresso"), "e quente")
	var lixeira: Producao.Posto = _posto(mundo, "lixeira")
	verificar(lixeira != null and frio in (lixeira as Producao.Lixeira).aceita, "café frio vai para a lixeira")
	verificar(frio not in Fases.cardapio(CAFETERIA), "e não serve para pedido")


## Bebida arremessada que ninguém agarra vira caneca quebrada. O croissant não quebra.
func teste_bebida_que_cai_se_perde() -> void:
	var mundo: Mundo = _cafeteria_sem_rede()
	var quebrada: int = DadosDaProducao.tipo(Chefao.CANECA_QUEBRADA)
	for nome: String in ["espresso", "latte", "mocha", "cafe_gelado"]:
		var bebida: int = _exemplar(mundo, DadosDaProducao.tipo(nome))
		_dar(mundo, bebida)
		mundo.arremessar(1, bebida, Vector2(0, -120))
		_esperar(mundo, 1.0)
		var no_chao: int = _perto(mundo, mundo.posicoes[1] + Vector2(0, -120))
		verificar_igual(mundo.tipo(no_chao), quebrada, "%s quebrou" % nome)
		verificar(mundo.objetos[bebida].guardado, "e a bebida saiu de jogo")
		mundo.objetos[no_chao].guardado = true
	var croissant: int = _exemplar(mundo, DadosDaProducao.tipo("croissant"))
	_dar(mundo, croissant)
	mundo.arremessar(1, croissant, Vector2(0, -120))
	_esperar(mundo, 1.0)
	verificar(not mundo.objetos[croissant].guardado and not mundo.objetos[croissant].quebrado, "o croissant não quebra")


## O cachorro pega o croissant largado no chão dos bastidores, e só ele.
func teste_o_cachorro_so_quer_croissant() -> void:
	var regras: Dictionary = Fases.mapa(CAFETERIA).caranguejo()
	verificar(not regras.is_empty(), "a cafeteria tem cachorro")
	var cachorro: Caranguejo = Caranguejo.new(regras)
	var mundo: Mundo = _cafeteria_sem_rede()
	mundo.posicoes[1] = Vector2(100, 520)
	var croissant: int = _exemplar(mundo, DadosDaProducao.tipo("croissant"))
	var espresso: int = _exemplar(mundo, DadosDaProducao.tipo("espresso"))
	for id: int in [croissant, espresso]:
		mundo.objetos[id].guardado = false
		mundo.objetos[id].posicao = Vector2(760, 250) if id == croissant else Vector2(800, 250)
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	var levou: int = Mundo.NENHUM
	for i: int in 900:
		var trajeto: Array = cachorro.passo(i / 60.0, mundo, Fases.mapa(CAFETERIA).na_areia, sorteio)
		if not trajeto.is_empty():
			cachorro.seguir(trajeto[0], trajeto[1], trajeto[2], trajeto[3])
		if cachorro.objeto != Mundo.NENHUM:
			levou = cachorro.objeto
	verificar_igual(levou, croissant, "levou o croissant")
	verificar_igual(mundo.objetos[espresso].dono, Mundo.NENHUM, "e deixou o café")
	verificar(Fases.mapa(CAFETERIA).na_areia(Vector2(150, 200)), "o depósito que não aparece é chão como outro")


## A máquina quebrada para o café dos bastidores, chega a todos, e o conserto no balcão a faz voltar.
func teste_a_quebra_pela_rede() -> void:
	_comecar_a_cafeteria()
	verificar(_turnos[1].quebra == null, "a abertura não tem quebra")
	_ir_ao_ato(2)
	var quebra: Quebra = _turnos[1].quebra
	verificar(quebra != null, "o segundo ato tem quebra")
	var maquina: Producao.Maquina = _posto(_mundos[CONVIDADO], "maquina_de_cafe") as Producao.Maquina
	# Os blocos do turno de teste são curtos: aqui só interessa o que vem depois da quebra.
	while _turnos[1].falta_para_o_ar(_partidas[1].tempo()) > 0.0:
		_andar_com_turno(1)
	quebra._proxima = _partidas[1].tempo() + 1.0
	var passos: int = 0
	while quebra.estado != Quebra.Estado.QUEBRADA and passos < PASSOS_DO_BLOCO * 2:
		_andar_com_turno(1)
		passos += 1
	verificar_igual(quebra.estado, Quebra.Estado.QUEBRADA, "quebrou no ato")
	_andar_com_turno(30)
	verificar(_turnos[CONVIDADO].quebra != null and _turnos[CONVIDADO].quebra.estado == Quebra.Estado.QUEBRADA, "o convidado sabe")
	verificar(maquina.parada, "e o café para também na tela dele")
	# Alguém de mãos livres segura o botão no balcão e solta na faixa verde.
	var balcao: Vector2 = _predio_da_cafeteria().marcas[Estudio.id_da_marca(1, Chefao.MARCA_DO_BALCAO)]
	_mundos[1].posicoes[1] = balcao + Vector2(0, 16)
	var usando: Dictionary[int, int] = { 1: _predio_da_cafeteria().uso_do_palco(1) }
	verificar_igual(_turnos[1].consertando(_mundos[1], usando), [1] as Array[int], "no balcão, o botão conserta")
	var segurar: float = (Ajustes.ZONA_DO_CONSERTO.x + Ajustes.ZONA_DO_CONSERTO.y) / 2.0 * Ajustes.SEGUNDOS_DO_CONSERTO
	for i: int in roundi(segurar * 60.0):
		quebra.passo(_partidas[1].tempo(), DELTA, [1] as Array[int])
	verificar(quebra.passo(_partidas[1].tempo(), DELTA, [] as Array[int]), "soltou no verde")
	verificar_igual(quebra.estado, Quebra.Estado.FUNCIONANDO, "consertada")


## No terceiro ato, o crítico se senta no sofá e pede dois itens. Só o diretor sabe quais.
func teste_o_critico_no_terceiro_ato() -> void:
	verificar(Fases.encaixes(CAFETERIA).has(Estudio.ao_lado_na_marca(Fases.marca_do_critico(CAFETERIA))), "o sofá tem duas vagas")
	verificar_igual(Fases.suportes(CAFETERIA)[Estudio.ao_lado_na_marca(Fases.marca_do_critico(CAFETERIA))],
			Fases.marca_do_critico(CAFETERIA), "a segunda também em cima do sofá")
	_comecar_a_cafeteria()
	_ir_ao_ato(3)
	var critico: int = Fases.marca_do_critico(CAFETERIA)
	var regra: Pedidos = _turnos[1]._pedidos_do_chefao
	# Ninguém serviu nada nos outros atos: o cliente do sofá come o que pediu antes, e o crítico chega.
	regra.estados[critico] = Pedidos.Estado.SEM_PEDIDO
	regra.pedidos[critico] = Pedidos.NENHUM
	var passos: int = 0
	while regra.segundos[critico] == Pedidos.NENHUM and passos < 60 * 60:
		_andar_com_turno(1)
		passos += 1
	verificar_igual(regra.segundos[critico], DadosDaProducao.tipo("croissant"), "o crítico pede o croissant junto")
	_andar_com_turno(10)
	var diretor: int = _turnos[1].diretor
	var outro: int = CONVIDADO if diretor == 1 else 1
	verificar_igual(_turnos[diretor].pedidos_das_marcas[critico].slice(1),
			[regra.pedidos[critico], regra.segundos[critico]], "o diretor sabe os dois")
	verificar_igual(_turnos[outro].pedidos_das_marcas[critico].slice(1),
			[Turno.ESCONDIDO, Turno.ESCONDIDO], "o outro, não")
	# Servir só a bebida não basta; com o croissant ao lado, sim.
	var mundo: Mundo = _mundos[1]
	var bebida: int = _exemplar(mundo, regra.pedidos[critico])
	var croissant: int = _exemplar(mundo, regra.segundos[critico])
	mundo.objetos[bebida].guardado = false
	mundo.objetos[bebida].posicao = mundo.encaixes[Estudio.em_cima_da_marca(critico)]
	_andar_com_turno(2)
	verificar_igual(regra.estados[critico], Pedidos.Estado.ABERTO, "só a bebida")
	# Quem solta o croissant perto da bebida o põe na vaga do lado.
	mundo.objetos[croissant].guardado = false
	mundo.objetos[croissant].dono = 1
	mundo.posicoes[1] = mundo.encaixes[Estudio.em_cima_da_marca(critico)] + Vector2(0, 16)
	verificar_igual(mundo.encaixe_ao_alcance(1), Estudio.ao_lado_na_marca(critico), "o croissant vai à vaga livre")
	mundo.soltar(1, croissant)
	_andar_com_turno(2)
	verificar(regra.estados[critico] in [Pedidos.Estado.SERVIDO, Pedidos.Estado.MOSTRADO], "os dois: servido")


## Com menos estrelas que as do chefão, confirmar no resultado joga de novo, em vez de voltar à cidade.
func teste_tentar_de_novo() -> void:
	_comecar_a_cafeteria()
	var voltou: Array[bool] = [false]
	_turnos[1].resultado_visto.connect(func() -> void: voltou[0] = true)
	_turnos[1]._audiencia_somada = 0.0
	_turnos[1]._segundos_somados = 1.0
	_turnos[1]._mostrar_resultado()
	_andar_com_turno(30)
	verificar(_turnos[CONVIDADO].tenta_de_novo(), "sem estrelas, o chefão não foi vencido")
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, CAFETERIA])
	_andar_com_turno(2)
	verificar(not voltou[0], "não volta à cidade")
	verificar_igual(_turnos[1].fase, Turno.Fase.NO_AR, "joga de novo")
	verificar_igual(_turnos[1].bloco, 1, "desde o primeiro ato")
	for movel: int in MOVEIS:
		verificar(_mundos[1].objetos[movel].posicao not in Fases.encaixes(CAFETERIA).values(), "os móveis saem do palco")
	# Vencido, volta à cidade.
	_turnos[1]._audiencia_somada = 1000.0
	_turnos[1]._mostrar_resultado()
	_andar_com_turno(30)
	verificar(not _turnos[1].tenta_de_novo(), "com estrelas, vencido")
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, CAFETERIA])
	_andar_com_turno(2)
	verificar(voltou[0], "e volta à cidade")


## O roteiro e o conteúdo dos pedidos nunca chegam a quem não é o diretor.
func teste_o_pedido_so_chega_ao_diretor() -> void:
	_comecar_a_cafeteria()
	_andar_com_turno(PASSOS_DO_BLOCO / 2)
	var diretor: int = _turnos[1].diretor
	var outro: int = CONVIDADO if diretor == 1 else 1
	var pedidos: int = 0
	for envio: Dictionary in _enviados:
		var evento: Array = envio["evento"]
		verificar(evento[0] != Turno.Evento.ROTEIRO, "no chefão, ninguém recebe roteiro")
		if evento[0] == Turno.Evento.PEDIDO and evento[3] > 0:
			pedidos += 1
			verificar_igual(envio["para"], envio["diretor"], "o conteúdo vai só ao diretor")
	for marca: int in _turnos[outro].pedidos_das_marcas:
		var pedido: Array = _turnos[outro].pedidos_das_marcas[marca]
		verificar(pedido[1] in [Pedidos.NENHUM, Turno.ESCONDIDO], "o outro vê só que há pedido: %s" % [pedido])
	var abertos: int = 0
	for marca: int in _turnos[diretor].pedidos_das_marcas:
		if _turnos[diretor].pedidos_das_marcas[marca][0] == Pedidos.Estado.ABERTO:
			abertos += 1
			verificar(_turnos[diretor].pedidos_das_marcas[marca][1] in Fases.cardapio(CAFETERIA), "o diretor sabe o que é")
	verificar(abertos > 0, "há pedidos abertos")
	verificar(pedidos > 0 or diretor == 1, "o convidado diretor recebeu pela rede")


## Servir antes de a câmera chegar faz a audiência subir; quando ela sai, o cliente come e pede outro.
## A câmera nunca chega a um pedido antes do prazo.
func teste_servir_antes_da_camera() -> void:
	_comecar_a_cafeteria()
	var regra: Pedidos = _turnos[1]._pedidos_do_chefao
	var prazo: float = Chefao.prazo(2)
	var aberto_em: Dictionary[int, float] = {}
	var parada: int = Turno.NENHUM
	var comidos: int = 0
	var subiu: bool = false
	while _turnos[1].fase == Turno.Fase.NO_AR:
		var tempo: float = _partidas[1].tempo()
		for marca: int in regra.estados:
			if regra.estados[marca] == Pedidos.Estado.ABERTO:
				aberto_em.get_or_add(marca, tempo)
				if tempo - aberto_em[marca] >= 3.0:
					_servir(marca, regra.pedidos[marca])
			elif regra.estados[marca] == Pedidos.Estado.SEM_PEDIDO:
				aberto_em.erase(marca)
		var antes: Dictionary = regra.estados.duplicate()
		_andar_com_turno(1)
		var agora: int = _turnos[1]._camera.marca_parada(_partidas[1].tempo())
		if agora != parada and agora != Turno.NENHUM and antes[agora] != Pedidos.Estado.SEM_PEDIDO:
			verificar(_partidas[1].tempo() - aberto_em[agora] >= prazo - 0.1,
					"chegou à marca %d %.1f s depois do pedido" % [agora, _partidas[1].tempo() - aberto_em[agora]])
		parada = agora
		for marca: int in regra.estados:
			if antes[marca] == Pedidos.Estado.MOSTRADO and regra.estados[marca] == Pedidos.Estado.SEM_PEDIDO:
				comidos += 1
				verificar_igual(_mundos[1].objeto_final(marca), Mundo.NENHUM, "o cliente comeu")
		subiu = subiu or _turnos[1]._regra_da_audiencia.situacao == Audiencia.Situacao.OBJETO_CERTO
		if comidos >= 2 and subiu:
			break
	verificar(comidos >= 1, "a câmera mostrou %d pedidos" % comidos)
	verificar(subiu, "a audiência subiu com o pedido servido")


## O que não é o pedido não encaixa e continua na mão.
func teste_item_errado_nao_encaixa() -> void:
	_comecar_a_cafeteria()
	var regra: Pedidos = _turnos[1]._pedidos_do_chefao
	var marca: int = Turno.NENHUM
	for i: int in 600:
		_andar_com_turno(1)
		for qual: int in regra.estados:
			if regra.estados[qual] == Pedidos.Estado.ABERTO:
				marca = qual
		if marca != Turno.NENHUM:
			break
	verificar(marca != Turno.NENHUM, "um pedido abriu")
	var errado: int = Fases.cardapio(CAFETERIA).filter(func(tipo: int) -> bool: return tipo != regra.pedidos[marca])[0]
	var mundo: Mundo = _mundos[1]
	var exemplar: int = _exemplar(mundo, errado)
	mundo.objetos[exemplar].guardado = false
	mundo.posicoes[1] = mundo.encaixes[Estudio.em_cima_da_marca(marca)] + Vector2(0, 20)
	mundo.objetos[exemplar].dono = 1
	verificar_igual(mundo.recusa(1), Mundo.Recusa.ERRADO, "o errado é recusado")
	mundo.soltar(1, exemplar)
	verificar_igual(mundo.objeto_na_mao(1), exemplar, "e continua na mão")


func _comecar_a_cafeteria() -> void:
	_enviados.clear()
	_correio.clear()
	_ultima_confiavel.clear()
	_passo_atual = 0
	_ligar_turnos(9, 2, 0.0)
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
	_turnos[1].escolher_fase(CAFETERIA)
	for id: int in _turnos:
		_por_a_cafeteria(_mundos[id])
	_andar_com_turno(10)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, CAFETERIA])
	_andar_com_turno(1)
	_turnos[1]._camarim.figurino = 8
	for id: int in _turnos:
		_montar_os_moveis(_mundos[id])
	_enviados.clear()


## Os três móveis nas marcas, como a equipe faz na preparação.
func _montar_os_moveis(mundo: Mundo) -> void:
	var lugares: Dictionary[int, Vector2] = {}
	for marca: int in Estudio.marcas_do_estudio(1):
		lugares[mundo.aceitos[marca][0]] = mundo.encaixes[marca]
	mundo.levar_objetos(lugares)


## Anda até o ato pedido entrar no ar. O intervalo acaba sozinho, depois da tela preta.
func _ir_ao_ato(ato: int) -> void:
	var passos: int = 0
	while not (_turnos[1].bloco == ato and _turnos[1].falta_para_o_ar(_partidas[1].tempo()) == 0.0) and passos < 60 * 400:
		_andar_com_turno(1)
		passos += 1


func _por_a_cafeteria(mundo: Mundo) -> void:
	mundo.encaixes = Fases.encaixes(CAFETERIA)
	mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
	mundo.aceitos = Fases.aceitos(CAFETERIA)
	mundo.suportes = Fases.suportes(CAFETERIA)
	mundo.tipos = DadosDaProducao.tipos()
	mundo.producao = Fases.producao(CAFETERIA, false)
	for id: int in Fases.todos_os_objetos(CAFETERIA):
		if not mundo.objetos.has(id):
			mundo.adicionar_objeto(id, Vector2(500, 500), Objetos.TODOS[id]["grande"])
		mundo.objetos[id].guardado = id not in MOVEIS


func _cafeteria_sem_rede() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.posicoes = { 1: Vector2(480, 520) } as Dictionary[int, Vector2]
	mundo._alcance = Ajustes.ALCANCE
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = Ajustes.VELOCIDADE_DO_ARREMESSO
	mundo.raio_de_captura = Ajustes.RAIO_DE_CAPTURA
	_por_a_cafeteria(mundo)
	return mundo


## Põe um exemplar do item em cima do móvel da marca, como se alguém tivesse servido.
func _servir(marca: int, tipo: int) -> void:
	var mundo: Mundo = _mundos[1]
	var encaixe: int = Estudio.em_cima_da_marca(marca)
	if mundo.objeto_no_encaixe(encaixe) != Mundo.NENHUM:
		return
	var exemplar: int = _exemplar(mundo, tipo)
	mundo.objetos[exemplar].guardado = false
	mundo.objetos[exemplar].dono = Mundo.NENHUM
	mundo.objetos[exemplar].posicao = mundo.encaixes[encaixe]


func _exemplar(mundo: Mundo, tipo: int) -> int:
	for id: int in mundo.objetos:
		if mundo.tipo(id) == tipo and mundo.objetos[id].guardado:
			return id
	return Mundo.NENHUM


func _posto(mundo: Mundo, nome: String) -> Producao.Posto:
	var desenhos: Dictionary[int, Dictionary] = DadosDaProducao.desenhos("cafeteria", mundo.producao)
	for id: int in desenhos:
		if nome in (desenhos[id]["sprites"]["vazia"] as String):
			return mundo.producao.postos[id]
	return null


func _pegar_na_caixa(mundo: Mundo, item: String) -> void:
	mundo.posicoes[1] = _posto(mundo, "caixa_" + item).lugar + Vector2(0, 12)
	mundo.interagir(1, mundo.posto_ao_alcance(1))
	verificar_igual(mundo.tipo(mundo.objeto_na_mao(1)), DadosDaProducao.tipo(item), "pegou %s" % item)


func _por_na_maquina(mundo: Mundo, nome: String) -> void:
	mundo.posicoes[1] = _posto(mundo, nome).lugar + Vector2(0, 12)
	mundo.interagir(1, mundo.posto_ao_alcance(1))
	verificar_igual(mundo.objeto_na_mao(1), Mundo.NENHUM, "deixou em %s" % nome)


func _tirar_da_maquina(mundo: Mundo, nome: String) -> void:
	mundo.posicoes[1] = _posto(mundo, nome).lugar + Vector2(0, 12)
	mundo.interagir(1, mundo.posto_ao_alcance(1))


## Segura o botão de usar onde o jogador está.
func _segurar(mundo: Mundo, segundos: float) -> void:
	for i: int in roundi(segundos / DELTA):
		mundo.passo(DELTA, { 1: [true] } as Dictionary[int, Array])
		mundo.avancar_montagens(DELTA, { 1: mundo.uso_de(1) } as Dictionary[int, int])
	mundo.passo(DELTA, { 1: [false] } as Dictionary[int, Array])


func _predio_da_cafeteria() -> Estudio:
	return Fases.mapa(CAFETERIA)


func _dar(mundo: Mundo, id: int) -> void:
	mundo.objetos[id].guardado = false
	mundo.objetos[id].posicao = mundo.posicoes[1]
	mundo.objetos[id].dono = 1


func _jogar_fora(mundo: Mundo) -> void:
	var na_mao: int = mundo.objeto_na_mao(1)
	mundo.objetos[na_mao].dono = Mundo.NENHUM
	mundo.objetos[na_mao].guardado = true


## O objeto solto mais perto deste lugar.
func _perto(mundo: Mundo, lugar: Vector2) -> int:
	var melhor: int = Mundo.NENHUM
	for id: int in mundo.objetos:
		if mundo.esta_solto(id) and (melhor == Mundo.NENHUM or mundo.objetos[id].posicao.distance_to(lugar) < mundo.objetos[melhor].posicao.distance_to(lugar)):
			melhor = id
	return melhor


func _esperar(mundo: Mundo, segundos: float) -> void:
	for i: int in roundi(segundos * 60.0):
		mundo.passo(DELTA, {} as Dictionary[int, Array])


## Qualquer item do cardápio vai em qualquer móvel; os que não têm medida própria, como o espresso e o
## mocha, usam a do móvel, para a tela saber a que altura desenhá-los.
func teste_todo_item_do_cardapio_tem_altura_em_cada_movel() -> void:
	const DesenhoDosObjetos: GDScript = preload("res://visual/objetos.gd")
	for movel: int in Fases.objetos(CAFETERIA):
		verificar(Objetos.TODOS[movel].has("encaixe"), "%s sabe onde fica o que vai em cima" % Objetos.TODOS[movel]["nome"])
		for item: int in Fases.cardapio(CAFETERIA):
			verificar(DesenhoDosObjetos._em_cima_de(item, movel) != Vector2.ZERO,
					"%s em cima de %s" % [Objetos.TODOS[item]["nome"], Objetos.TODOS[movel]["nome"]])
