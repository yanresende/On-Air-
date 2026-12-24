extends "res://testes/caso_de_teste.gd"
## A regra dos pedidos do chefão, sem mundo nem rede.

const Pedidos: GDScript = preload("res://tv/pedidos.gd")
const Camera: GDScript = preload("res://tv/camera.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")

const MARCAS: Array[int] = [11, 12, 13]
const ESPRESSO: int = 1
const LATTE: int = 2
const CROISSANT: int = 3
const CARDAPIO: Array[int] = [ESPRESSO, LATTE, CROISSANT]
const PRAZO: float = 24.0
const NOVO_APOS: float = 2.0
const PASSO: float = 1.0 / 60.0


func teste_abre_ate_o_limite_e_nunca_onde_a_camera_esta() -> void:
	var pedidos: Pedidos = Pedidos.new(MARCAS, CARDAPIO, 2, PRAZO, NOVO_APOS, 1)
	var abertas: Array[int] = pedidos.abrir(0.0, [11] as Array[int])
	verificar_igual(abertas.size(), 2, "abre dois")
	verificar(11 not in abertas, "nenhum na marca da câmera")
	verificar_igual(pedidos.abrir(1.0, [] as Array[int]).size(), 0, "o limite vale")
	verificar_igual(pedidos.estados[11], Pedidos.Estado.SEM_PEDIDO, "a terceira continua sem pedido")


func teste_o_ciclo_do_pedido() -> void:
	var pedidos: Pedidos = Pedidos.new([11] as Array[int], CARDAPIO, 1, PRAZO, NOVO_APOS, 3)
	pedidos.abrir(0.0, [] as Array[int])
	var item: int = pedidos.pedidos[11]
	verificar(item in CARDAPIO, "pede algo do cardápio")
	verificar_igual(pedidos.liberada_em(11, 0.0), PRAZO, "a câmera só chega depois do prazo")
	pedidos.conferir({ 11: [_outro(item)] } as Dictionary[int, Array])
	verificar_igual(pedidos.estados[11], Pedidos.Estado.ABERTO, "item errado não serve")
	pedidos.camera_chegou(11)
	verificar_igual(pedidos.estados[11], Pedidos.Estado.ABERTO, "a câmera chegou antes: continua o mesmo pedido")
	verificar_igual(pedidos.camera_saiu(11, 1.0), Pedidos.NENHUM, "ninguém come nada")
	pedidos.conferir({ 11: [item] } as Dictionary[int, Array])
	verificar_igual(pedidos.estados[11], Pedidos.Estado.SERVIDO, "servido")
	pedidos.conferir({} as Dictionary[int, Array])
	verificar_igual(pedidos.estados[11], Pedidos.Estado.ABERTO, "tirar o item reabre o pedido")
	pedidos.conferir({ 11: [item] } as Dictionary[int, Array])
	pedidos.camera_chegou(11)
	verificar_igual(pedidos.estados[11], Pedidos.Estado.MOSTRADO, "mostrado")
	verificar_igual(pedidos.camera_saiu(11, 30.0), item, "o cliente come quando a câmera sai")
	verificar_igual(pedidos.estados[11], Pedidos.Estado.SEM_PEDIDO, "sem pedido")
	verificar_igual(pedidos.liberada_em(11, 30.0), 30.0 + NOVO_APOS + PRAZO, "o próximo pedido já segura a câmera")
	verificar_igual(pedidos.abrir(31.0, [] as Array[int]).size(), 0, "espera antes de pedir de novo")
	verificar_igual(pedidos.abrir(32.0, [] as Array[int]), [11] as Array[int], "e pede")
	verificar(pedidos.pedidos[11] != item, "a marca não repete o último pedido dela")


func teste_no_maximo_dois_pedidos_iguais() -> void:
	for semente: int in 200:
		var pedidos: Pedidos = Pedidos.new(MARCAS, [ESPRESSO, LATTE] as Array[int], 3, PRAZO, NOVO_APOS, semente)
		pedidos.abrir(0.0, [] as Array[int])
		var espressos: int = pedidos.pedidos.values().count(ESPRESSO)
		verificar(espressos in [1, 2], "semente %d: %s" % [semente, pedidos.pedidos])


func teste_o_mesmo_sorteio_com_a_mesma_semente() -> void:
	var um: Pedidos = Pedidos.new(MARCAS, CARDAPIO, 3, PRAZO, NOVO_APOS, 42)
	var outro: Pedidos = Pedidos.new(MARCAS, CARDAPIO, 3, PRAZO, NOVO_APOS, 42)
	um.abrir(0.0, [] as Array[int])
	outro.abrir(0.0, [] as Array[int])
	verificar_igual(um.pedidos, outro.pedidos, "mesmos pedidos")


func teste_a_camera_espera_em_vez_de_furar_o_prazo() -> void:
	var camera: Camera = _nova_camera()
	camera.espera_o_prazo = true
	camera.evitar(11, 100.0)
	camera.evitar(13, 100.0)
	var saiu_antes: bool = false
	for i: int in 90 * 60:
		camera.passo(i * PASSO)
		saiu_antes = saiu_antes or camera.marca_parada(i * PASSO) != 12
	verificar(not saiu_antes, "fica na marca enquanto as outras esperam o prazo")
	var saiu: bool = false
	for i: int in range(90 * 60, 110 * 60):
		camera.passo(i * PASSO)
		saiu = saiu or camera.marca_parada(i * PASSO) != 12
	verificar(saiu, "e sai quando uma fica livre")


## Uma equipe que serve na hora: a câmera nunca chega a um pedido antes do prazo, e todos são servidos.
func teste_a_camera_respeita_o_prazo_de_cada_pedido() -> void:
	for semente: int in 5:
		var camera: Camera = _nova_camera()
		camera.espera_o_prazo = true
		var pedidos: Pedidos = Pedidos.new(MARCAS, CARDAPIO, 3, PRAZO, NOVO_APOS, semente)
		var no_palco: Dictionary[int, Array] = {}
		var aberto_em: Dictionary[int, float] = {}
		var parada: int = 12
		var mostrados: int = 0
		for i: int in 300 * 60:
			var tempo: float = i * PASSO
			for marca: int in pedidos.abrir(tempo, [camera.marca_parada(tempo), camera.proxima_marca()] as Array[int]):
				aberto_em[marca] = tempo
			for marca: int in MARCAS:
				camera.evitar(marca, pedidos.liberada_em(marca, tempo))
				# Serve três segundos depois de abrir.
				if pedidos.estados[marca] == Pedidos.Estado.ABERTO and tempo - aberto_em[marca] >= 3.0:
					no_palco[marca] = [pedidos.pedidos[marca]]
			pedidos.conferir(no_palco)
			camera.passo(tempo)
			var agora: int = camera.marca_parada(tempo)
			if agora != parada:
				if parada != 0 and pedidos.camera_saiu(parada, tempo) != Pedidos.NENHUM:
					no_palco.erase(parada)
					mostrados += 1
				if agora != 0:
					var estado: int = pedidos.estados[agora]
					if estado != Pedidos.Estado.SEM_PEDIDO:
						verificar(tempo - aberto_em[agora] >= PRAZO - 0.01, "semente %d: chegou a %d %.1f s depois do pedido" % [semente, agora, tempo - aberto_em[agora]])
						verificar_igual(estado, Pedidos.Estado.SERVIDO, "semente %d: tudo servido" % semente)
					pedidos.camera_chegou(agora)
				parada = agora
		verificar(mostrados >= 20, "semente %d: a câmera mostrou %d pedidos em 5 minutos" % [semente, mostrados])


func _outro(item: int) -> int:
	return CARDAPIO[(CARDAPIO.find(item) + 1) % CARDAPIO.size()]


func _nova_camera() -> Camera:
	var predio: Estudio = Estudio.new("mapa_2_estudios")
	var camera: Camera = Camera.new(predio.quadros, Ajustes.QUADRO_DA_CAMERA, 12)
	camera.dirigir(7, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
			Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
	camera.cortar(0.0, 12, MARCAS)
	return camera


## O crítico pede uma bebida e o croissant. Com um só, a marca não está servida.
func teste_o_critico_pede_dois_itens() -> void:
	var pedidos: Pedidos = Pedidos.new(MARCAS, CARDAPIO, 3, PRAZO, NOVO_APOS, 5)
	pedidos.mudar_ato(CARDAPIO, 3, 12, CROISSANT)
	pedidos.abrir(0.0, [] as Array[int])
	for semente: int in 20:
		verificar(pedidos.pedidos[12] != CROISSANT, "o sorteio do crítico é só da bebida")
		verificar_igual(pedidos.segundos[12], CROISSANT, "e o croissant vem junto")
		verificar_igual(pedidos.segundos[11], Pedidos.NENHUM, "os outros pedem um item")
	var bebida: int = pedidos.pedidos[12]
	pedidos.conferir({ 12: [bebida] } as Dictionary[int, Array])
	verificar_igual(pedidos.estados[12], Pedidos.Estado.ABERTO, "só a bebida não vale")
	pedidos.conferir({ 12: [CROISSANT, bebida] } as Dictionary[int, Array])
	verificar_igual(pedidos.estados[12], Pedidos.Estado.SERVIDO, "os dois, em qualquer vaga")
	pedidos.camera_chegou(12)
	verificar_igual(pedidos.camera_saiu(12, 10.0), bebida, "ele comeu")
	verificar_igual(pedidos.segundos[12], Pedidos.NENHUM, "e o croissant também")
	# Sem crítico no ato, a marca volta a pedir um item só.
	pedidos.mudar_ato(CARDAPIO, 3)
	pedidos.abrir(20.0, [] as Array[int])
	verificar_igual(pedidos.segundos[12], Pedidos.NENHUM, "sem crítico, um item")


## A câmera volta ao crítico depois de, no máximo, duas paradas em outras marcas, sem furar o prazo.
func teste_a_camera_volta_ao_critico() -> void:
	for semente: int in 10:
		var camera: Camera = _nova_camera()
		camera.espera_o_prazo = true
		camera.dirigir(semente, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
				Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
		camera.cortar(0.0, 11, MARCAS)
		camera.preferir(12, 2)
		var paradas_sem_ele: int = 0
		var pior: int = 0
		var parada: int = 11
		for i: int in 200 * 60:
			var tempo: float = i * PASSO
			camera.passo(tempo)
			var agora: int = camera.marca_parada(tempo)
			if agora != 0 and agora != parada:
				paradas_sem_ele = 0 if agora == 12 else paradas_sem_ele + 1
				pior = maxi(pior, paradas_sem_ele)
				parada = agora
		verificar(pior <= 2, "semente %d: %d paradas sem o crítico" % [semente, pior])
	# O prazo vem antes: com o crítico esperando, ela não chega antes da hora.
	var presa: Camera = _nova_camera()
	presa.cortar(0.0, 11, MARCAS)
	presa.espera_o_prazo = true
	presa.preferir(12, 0)
	presa.evitar(12, 50.0)
	for i: int in 40 * 60:
		presa.passo(i * PASSO)
		verificar(presa.marca_parada(i * PASSO) != 12, "não fura o prazo")
		if presa.marca_parada(i * PASSO) == 12:
			break
