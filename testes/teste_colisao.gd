extends "res://testes/caso_com_rede.gd"
## Os móveis, as esteiras e os objetos que barram quem anda, e o que se solta encostado neles.

const Fases: GDScript = preload("res://dados/fases.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const PASSO_DA_BUSCA: float = 6.0
const SORTEIOS: int = 12
const MOVEL: Rect2 = Rect2(400, 200, 80, 20)
const PEQUENO: int = 1
const LARGO: int = 2
const VOLUME: Rect2 = Rect2(-30, -12, 60, 17)


func teste_movel_barra_e_deixa_deslizar() -> void:
	var mundo: Mundo = _sala()
	mundo.moveis = [MOVEL] as Array[Rect2]
	mundo.posicoes[1] = Vector2(440, 260)
	_empurrar(mundo, Vector2.UP)
	verificar(mundo.posicoes[1].y >= MOVEL.end.y and mundo.posicoes[1].y < MOVEL.end.y + 10.0, "encosta: %s" % mundo.posicoes[1])
	_empurrar(mundo, Vector2(1, -1))
	verificar(mundo.posicoes[1].x > MOVEL.end.x and mundo.posicoes[1].y < MOVEL.position.y, "e contorna: %s" % mundo.posicoes[1])


func teste_objeto_largo_barra_so_quando_solto() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar_objeto(LARGO, Vector2(440, 200), true)
	mundo.volumes = { LARGO: VOLUME } as Dictionary[int, Rect2]
	mundo.posicoes[1] = Vector2(440, 260)
	_empurrar(mundo, Vector2.UP)
	verificar(mundo.posicoes[1].y >= 205.0, "barra: %s" % mundo.posicoes[1])
	mundo.adicionar(2)
	mundo.posicoes[2] = Vector2(440, 210)
	mundo.pegar(2, LARGO)
	_empurrar(mundo, Vector2.UP)
	verificar(mundo.posicoes[1].y < 180.0, "na mão de alguém, não: %s" % mundo.posicoes[1])


## Um objeto pode aparecer em cima de alguém: na volta ao depósito, por exemplo.
func teste_quem_ficou_dentro_consegue_sair() -> void:
	for direcao: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var mundo: Mundo = _sala()
		mundo.moveis = [MOVEL] as Array[Rect2]
		mundo.posicoes[1] = MOVEL.get_center()
		_empurrar(mundo, direcao)
		verificar(not MOVEL.has_point(mundo.posicoes[1]), "sai para %s" % direcao)


func teste_soltar_encostado_poe_no_balcao() -> void:
	var mundo: Mundo = _sala()
	var balcao: Rect2 = Rect2(400, 200, 200, 32)
	mundo.balcoes = [balcao] as Array[Rect2]
	mundo.volta_dos_balcoes = [balcao] as Array[Rect2]
	mundo.posicoes[1] = Vector2(500, 260)
	_dar(mundo, PEQUENO)
	_empurrar(mundo, Vector2.UP)
	verificar(not balcao.has_point(mundo.posicoes[1]), "ninguém sobe")
	mundo.soltar(1, PEQUENO)
	verificar_igual(mundo.objetos[PEQUENO].posicao, Vector2(500, 216), "no meio do balcão")
	verificar_igual(mundo.objeto_ao_alcance(1), PEQUENO, "e dá para pegar de volta")
	mundo.pegar(1, PEQUENO)
	mundo.mover(1, Vector2.DOWN, 0.01)
	mundo.soltar(1, PEQUENO)
	verificar_igual(mundo.objetos[PEQUENO].posicao, mundo.posicoes[1], "de costas, cai nos pés")


func teste_cada_vaga_da_bancada_cabe_um() -> void:
	var mundo: Mundo = _sala()
	mundo.moveis = [MOVEL] as Array[Rect2]
	mundo.apoios = [Vector2(423, 215), Vector2(457, 215)] as Array[Vector2]
	mundo.posicoes[1] = Vector2(425, 230)
	for i: int in 3:
		_dar(mundo, 10 + i)
		mundo.mover(1, Vector2.UP, 0.01)
		mundo.soltar(1, 10 + i)
	verificar_igual(mundo.objetos[10].posicao, Vector2(423, 215), "a mais perto")
	verificar_igual(mundo.objetos[11].posicao, Vector2(457, 215), "a outra")
	verificar_igual(mundo.objetos[12].posicao, mundo.posicoes[1], "cheia, cai nos pés")


func teste_objeto_largo_fica_na_frente_de_quem_solta() -> void:
	for direcao: Vector2 in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
		var mundo: Mundo = _sala()
		mundo.volumes = { LARGO: VOLUME } as Dictionary[int, Rect2]
		mundo.posicoes[1] = Vector2(500, 300)
		_dar(mundo, LARGO, true)
		mundo.mover(1, direcao, 0.01)
		mundo.soltar(1, LARGO)
		var ocupa: Rect2 = Rect2(mundo.objetos[LARGO].posicao + VOLUME.position, VOLUME.size)
		verificar(not ocupa.has_point(mundo.posicoes[1]), "%s: não prende os pés" % direcao)
		verificar_igual(mundo.objeto_ao_alcance(1), LARGO, "%s: dá para pegar de volta" % direcao)


func teste_arremesso_em_um_movel_cai_na_frente() -> void:
	var mundo: Mundo = _sala()
	mundo.arremesso_maximo = 400.0
	mundo.moveis = [MOVEL] as Array[Rect2]
	mundo.posicoes[1] = Vector2(440, 400)
	_dar(mundo, PEQUENO)
	mundo.arremessar(1, PEQUENO, Vector2(0, -190))
	verificar_igual(mundo.objetos[PEQUENO].voo.destino, Vector2(440, MOVEL.end.y), "na frente")


## O convidado vê na hora o mesmo lugar que o anfitrião decide, mesmo virando logo depois de soltar.
func teste_soltar_encostado_com_atraso() -> void:
	_ligar(5, 0, 0.0)
	_andar(60, false)
	var balcao: Rect2 = Rect2(640, 200, 120, 32)
	for mundo: Mundo in _mundos.values():
		mundo.balcoes = [balcao] as Array[Rect2]
		mundo.volta_dos_balcoes = [balcao] as Array[Rect2]
		mundo.posicoes[CONVIDADO] = Vector2(700, 262)
		mundo.adicionar_objeto(PEQUENO, Vector2(700, 262))
		mundo.objetos[PEQUENO].dono = CONVIDADO
	for i: int in 20:
		_partidas[CONVIDADO].passo(Vector2.UP)
		_andar(1, false)
	_partidas[CONVIDADO].passo(Vector2.UP, true)
	verificar_igual(_mundos[CONVIDADO].objetos[PEQUENO].posicao.y, 216.0, "na hora")
	for i: int in 30:
		_partidas[CONVIDADO].passo(Vector2.DOWN)
		_andar(1, false)
		verificar_igual(_mundos[CONVIDADO].objetos[PEQUENO].posicao.y, 216.0, "não volta aos pés")
	verificar_igual(_mundos[1].objetos[PEQUENO].posicao, _mundos[CONVIDADO].objetos[PEQUENO].posicao, "igual nas duas telas")


## Com qualquer arrumação do depósito, dá para chegar a cada objeto, e ninguém começa preso.
func teste_o_deposito_nunca_tranca_um_objeto() -> void:
	for fase: int in Fases.todas:
		var predio: Estudio = Fases.mapa(fase)
		var mundo: Mundo = Mundo.new(VELOCIDADE, Ajustes.ALCANCE, predio.chao, predio.pontos_de_entrada)
		mundo.paredes = predio.paredes
		mundo.aguas = predio.aguas
		mundo.passagens = predio.novas_passagens()
		mundo.moveis = Fases.moveis(fase)
		mundo.volta_dos_balcoes = predio.volta_dos_balcoes
		mundo.volumes = Fases.volumes(fase)
		for entrada: Vector2 in predio.pontos_de_entrada:
			verificar(mundo._livre(entrada), "fase %d: entrada livre em %s" % [fase, entrada])
		for semente: int in SORTEIOS:
			var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
			sorteio.seed = semente
			var lugares: Dictionary[int, Vector2] = predio.lugares_no_deposito(Fases.no_deposito(fase, 1 + semente % 4), {} as Dictionary[int, Vector2], sorteio)
			mundo.objetos.clear()
			for id: int in lugares:
				mundo.adicionar_objeto(id, lugares[id])
			var vistos: Dictionary[Vector2i, bool] = _em_volta(mundo, predio)
			for id: int in lugares:
				verificar(vistos.keys().any(func(casa: Vector2i) -> bool: return (Vector2(casa) * PASSO_DA_BUSCA).distance_to(lugares[id]) <= Ajustes.ALCANCE),
						"fase %d, semente %d: dá para pegar o %d" % [fase, semente, id])


## Tudo a que se chega a pé, a partir das entradas, sem ir longe do depósito.
func _em_volta(mundo: Mundo, predio: Estudio) -> Dictionary[Vector2i, bool]:
	var vistos: Dictionary[Vector2i, bool] = {}
	var fila: Array[Vector2i] = []
	for entrada: Vector2 in predio.pontos_de_entrada:
		fila.append(Vector2i(entrada / PASSO_DA_BUSCA))
		vistos[fila[-1]] = true
	while not fila.is_empty():
		var aqui: Vector2i = fila.pop_back()
		for lado: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
			var ali: Vector2i = aqui + lado
			var lugar: Vector2 = Vector2(ali) * PASSO_DA_BUSCA
			if not vistos.has(ali) and predio.chao.has_point(lugar) and mundo._livre(lugar):
				vistos[ali] = true
				fila.append(ali)
	return vistos


func _sala() -> Mundo:
	var mundo: Mundo = Mundo.new(VELOCIDADE, Ajustes.ALCANCE, AREA, [Vector2(300, 300)] as Array[Vector2])
	mundo.adicionar(1)
	return mundo


func _dar(mundo: Mundo, id: int, grande: bool = false) -> void:
	mundo.adicionar_objeto(id, mundo.posicoes[1], grande)
	mundo.objetos[id].dono = 1


func _empurrar(mundo: Mundo, direcao: Vector2) -> void:
	for i: int in 40:
		mundo.mover(1, direcao, Partida.PASSO)
