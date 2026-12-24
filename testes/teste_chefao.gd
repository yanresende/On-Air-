extends "res://testes/caso_com_turno.gd"
## O chefão da cafeteria, na versão de teste: dados, mapa, receitas e o turno pela rede.

const Producao: GDScript = preload("res://base/sim/producao.gd")
const DadosDaProducao: GDScript = preload("res://dados/producao.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const Pedidos: GDScript = preload("res://tv/pedidos.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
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


func teste_dados_da_versao_de_teste() -> void:
	verificar_igual(Fases.blocos(CAFETERIA), 1, "um bloco só: o segundo ato")
	for jogadores: int in range(1, 5):
		verificar_igual(Fases.segundos(CAFETERIA, jogadores, 1), Chefao.segundos(jogadores), "%d jogadores: a duração do ato" % jogadores)
		verificar_igual(Fases.preparo(CAFETERIA, jogadores, 7), Chefao.PREPARO_DO_TESTE, "%d jogadores: preparo curto" % jogadores)
		verificar_igual(Fases.moveis_montados(CAFETERIA, jogadores).size(), 3, "%d jogadores: os 3 móveis montados" % jogadores)
	verificar_igual(Chefao.segundos(2), 100.0, "100 s")
	verificar_igual(Fases.novidade(CAFETERIA, 1), "", "sem o aviso de último bloco: o chefão tem um bloco só")
	verificar(not Fases.mapa(CAFETERIA).camarim.has_area(), "sem camarim, e sem o texto do que a barista veste")
	var cardapio: Array[int] = Fases.cardapio(CAFETERIA)
	verificar_igual(cardapio.size(), 3, "espresso, latte e croissant")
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
	_enviados.clear()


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


func _esperar(mundo: Mundo, segundos: float) -> void:
	for i: int in roundi(segundos * 60.0):
		mundo.passo(DELTA, {} as Dictionary[int, Array])
