extends RefCounted
## As fases que o anfitrião pode escolher, em ordem. O número é o id da fase.
## "mapa" é o nome dele em arte/layout.json. "blocos" é opcional: sem ele, vale o dos ajustes.
## "programas" diz em que estúdio fica cada um: id de programas.gd -> número do estúdio. Eles se
## alternam no ar, por isso precisam de estúdios diferentes.
## "ordem" é opcional: a ordem dos programas. Sem ela, é sorteada.
## "novidades" é opcional: o recado no começo de cada bloco, só com as letras da fonte de pixels.
## O ritmo depende de quantas pessoas jogam. Cada lista vai de 1 a 4 jogadores:
## - "preparo" são os segundos para montar o primeiro cenário antes de ele entrar no ar.
## - "intervalo" é opcional, de 1 a 4 jogadores: os segundos para cortar na mesa, nos mapas em que é difícil chegar a ela.
## - "segundos" é a duração do bloco. O primeiro e o último são mais curtos.
## - "pecas" são os objetos que não vêm prontos. Mais peças enchem o depósito, e há um limite. Precisam de "pecas" em objetos.gd.
## - "gastam" são os que se gastam depois que a câmera os mostra. Precisam de "gasta" em objetos.gd.
## - "gastam_no_fim" vale no lugar de "gastam" no último bloco, quando não há próximo programa a montar.
## - "temas" é opcional: se o tema da cozinha é sorteado. Sem isso, é sempre o primeiro.
## - "distracoes" é quantos objetos de outros temas ficam no depósito, para confundir.
## - "moveis_montados" é opcional: os móveis que já começam na marca, sempre que o cenário recomeça.
## - "forno_queima" é opcional: se o que fica esquecido na máquina queima.
## "gastam_desde" é opcional: o bloco em que isso começa.
## "estrelas" é quantas a equipe precisa ter para abrir a fase, somando o melhor de cada uma.

const Estudio: GDScript = preload("res://dados/estudio.gd")
const DadosDaProducao: GDScript = preload("res://dados/producao.gd")
const Producao: GDScript = preload("res://base/sim/producao.gd")
const Moveis: GDScript = preload("res://dados/moveis.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const PRIMEIRA: int = 1
## Um objeto em cima de um móvel fica um pouco à frente da base dele, para ser desenhado depois.
const NA_FRENTE_DO_MOVEL: float = 1.0
const ULTIMO_BLOCO: String = "ÚLTIMO BLOCO: MAIS OBJETOS SE GASTAM!"
## Antes de começar, ninguém sabe quantos vão jogar. A arrumação certa vem com a partida.
const JOGADORES_NA_ESPERA: int = 2

## Os mapas já montados.
## [mapa, programas, sorteia o tema] -> o que "programas" responde.
static var _programas: Dictionary[Array, Dictionary] = {}
static var _mapas: Dictionary[String, Estudio] = {}
static var _moveis: Dictionary[int, Array] = {}
static var todas: Dictionary[int, Dictionary] = {
	1: {
		"nome": "Estreia",
		"mapa": "mapa_2_estudios",
		"programas": { 1: 2, 2: 1 },
		"ordem": [1, 2],
		"novidades": ["FAÇA O BOLO: FARINHA E OVOS NA BATEDEIRA", "NOVO: O MICROFONE PERDE A PILHA! RECARREGUE"],
		"gastam_desde": 2,
		"preparo": [30.0, 20.0, 15.0, 12.0],
		"segundos": [56.0, 26.0, 18.0, 15.0],
		"moveis_montados": [[2], [], [], []],
		"pecas": [[], [], [], []],
		"gastam": [[202, 5], [202, 5], [202, 5], [201, 202, 5, 6]],
		"gastam_no_fim": [[202, 5], [201, 202, 5, 6], [201, 202, 5, 6], [201, 202, 5, 6]],
	},
	2: {
		"nome": "Dia de jogo",
		"estrelas": 2,
		"mapa": "mapa_2_estudios",
		"programas": { 2: 1, 3: 2 },
		"preparo": [35.0, 24.0, 22.0, 20.0],
		"segundos": [40.0, 25.0, 19.0, 16.0],
		"pecas": [[], [], [], []],
		"gastam": [[5], [5, 9], [5, 6, 8, 9], [5, 6, 8, 9]],
		"gastam_no_fim": [[5, 9], [5, 6, 8, 9], [5, 6, 8, 9], [5, 6, 8, 9]],
	},
	3: {
		"nome": "Reviravolta",
		"estrelas": 4,
		"mapa": "mapa_2_estudios",
		"programas": { 1: 2, 4: 1 },
		"forno_queima": true,
		"preparo": [35.0, 22.0, 22.0, 20.0],
		"segundos": [53.0, 27.0, 20.0, 17.0],
		"pecas": [[], [], [], []],
		"gastam": [[202], [202, 11], [201, 202, 11, 12], [201, 202, 11, 12]],
		"gastam_no_fim": [[202, 11], [201, 202, 11, 12], [201, 202, 11, 12], [201, 202, 11, 12]],
	},
	4: {
		"nome": "Horário nobre",
		"estrelas": 6,
		"mapa": "mapa_3_estudios",
		"blocos": 6,
		"programas": { 5: 1, 4: 2, 1: 3 },
		"temas": true,
		"distracoes": 2,
		"preparo": [35.0, 22.0, 18.0, 16.0],
		"segundos": [50.0, 28.0, 23.0, 21.0],
		"pecas": [[13], [11, 13], [11, 13, 15], [11, 13, 15]],
		"gastam": [[202, 14], [202, 11, 14], [201, 202, 11, 12, 14, 15], [201, 202, 11, 12, 14, 15]],
		"gastam_no_fim": [[202, 11, 14], [201, 202, 11, 12, 14, 15], [201, 202, 11, 12, 14, 15], [201, 202, 11, 12, 14, 15]],
	},
	5: {
		"nome": "Praia",
		"estrelas": 8,
		"mapa": "praia",
		"programas": { 5: 1, 1: 2 },
		"novidades": ["UM ATALHO POR VEZ! NA JANGADA, UM DE CADA VEZ"],
		"moveis_montados": [[2, 3], [2], [], []],
		"preparo": [35.0, 24.0, 21.0, 19.0],
		"segundos": [75.0, 40.0, 22.0, 20.2],
		"pecas": [[], [], [], []],
		"gastam": [[202], [202, 16], [201, 202, 16, 15], [201, 202, 16, 15]],
		"gastam_no_fim": [[202, 16], [201, 202, 16, 15], [201, 202, 16, 15], [201, 202, 16, 15]],
	},
	# Chefão: ids a partir de 101, para não mudar o número das fases no progresso salvo. Fica na ordem
	# depois da fase 5. Um programa só, um palco que nunca troca e um bloco por ato. Os tempos, o
	# cardápio e os pedidos de cada ato vêm de chefao.gd. Os móveis começam fora do palco.
	101: {
		"nome": "Cafeteria",
		"chefao": true,
		"estrelas": 8,
		"mapa": "cafeteria",
		"programas": { 7: 1 },
		"blocos": Chefao.atos(),
		"forno_queima": true,
		"preparo": [Chefao.preparo(1), Chefao.preparo(2), Chefao.preparo(3), Chefao.preparo(4)],
		"segundos": [Chefao.segundos(1, 1), Chefao.segundos(2, 1), Chefao.segundos(3, 1), Chefao.segundos(4, 1)],
		"pecas": [[], [], [], []],
		"gastam": [[], [], [], []],
		"gastam_no_fim": [[], [], [], []],
	},
	6: {
		"nome": "Metrô",
		"estrelas": 10,
		"mapa": "metro",
		"intervalo": [25.0, 20.0, 10.0, 10.0],
		"programas": { 4: 1, 2: 2 },
		"novidades": ["SÓ DÁ PARA CRUZAR COM O TREM PARADO"],
		"preparo": [40.0, 25.0, 20.0, 16.0],
		"segundos": [65.0, 30.0, 20.0, 16.0],
		"pecas": [[], [], [], []],
		"gastam": [[5], [5, 11], [5, 6, 11, 12], [5, 6, 11, 12]],
		"gastam_no_fim": [[5, 11], [5, 6, 11, 12], [5, 6, 11, 12], [5, 6, 11, 12]],
	},
	7: {
		"nome": "Estrada",
		"estrelas": 12,
		"mapa": "estrada",
		"programas": { 2: 1, 1: 2 },
		"novidades": ["AS RAMPAS RECOLHEM! ESPALHEM-SE PELOS CAMINHÕES"],
		"moveis_montados": [[1, 2, 3], [2, 3], [], []],
		"preparo": [40.0, 28.0, 24.0, 22.0],
		"segundos": [56.0, 38.0, 26.0, 22.0],
		"pecas": [[], [], [], []],
		"gastam": [[], [202, 5], [201, 202, 5, 6], [201, 202, 5, 6]],
		"gastam_no_fim": [[202], [201, 202, 5, 6], [201, 202, 5, 6], [201, 202, 5, 6]],
	},
	8: {
		"nome": "Castelo",
		"estrelas": 14,
		"mapa": "castelo",
		"intervalo": [15.0, 15.0, 20.0, 20.0],
		"programas": { 1: 1, 6: 2 },
		"novidades": ["PISE NA PLACA E SEGURE O PORTÃO PARA O COLEGA"],
		"moveis_montados": [[1, 2, 3, 21, 22, 23], [1, 2, 3, 21, 22, 23], [2, 22], []],
		"preparo": [26.0, 22.0, 19.0, 17.0],
		"segundos": [52.0, 32.0, 28.0, 23.0],
		"pecas": [[], [], [], []],
		"gastam": [[], [202], [201, 202, 301, 302], [201, 202, 301, 302]],
		"gastam_no_fim": [[202], [202, 302], [201, 202, 301, 302], [201, 202, 301, 302]],
	},
	9: {
		"nome": "Palco giratório",
		"estrelas": 16,
		"mapa": "giratorio",
		"programas": { 6: 1, 3: 2 },
		"novidades": ["MONTE O PRÓXIMO NAS COSTAS DO PALCO"],
		"ordem": [6, 3],
		"intervalo": [15.0, 13.0, 13.0, 13.0],
		"moveis_montados": [[22, 23], [22], [], []],
		"preparo": [26.0, 20.0, 14.0, 12.0],
		"segundos": [44.0, 23.0, 17.0, 14.0],
		"pecas": [[], [], [], []],
		"gastam": [[], [8], [8, 9], [8, 9]],
		"gastam_no_fim": [[9], [8, 9], [8, 9], [8, 9]],
	},
	10: {
		"nome": "Lago gelado",
		"estrelas": 18,
		"mapa": "neve",
		"programas": { 2: 1, 4: 2 },
		"novidades": ["NO GELO, SOLTE ANTES DE CHEGAR", "MESMO PALCO: TIREM AS PEÇAS VELHAS"],
		"preparo": [40.0, 28.0, 24.0, 22.0],
		"segundos": [43.0, 24.0, 16.0, 14.0],
		"intervalo": [36.0, 20.0, 15.0, 13.0],
		"pecas": [[], [], [], []],
		"gastam": [[5], [5, 11], [5, 6, 11, 12], [5, 6, 11, 12]],
		"gastam_no_fim": [[5, 11], [5, 6, 11, 12], [5, 6, 11, 12], [5, 6, 11, 12]],
	},
	11: {
		"nome": "Parede de vidro",
		"estrelas": 20,
		"mapa": "emissora",
		"programas": { 2: 1, 4: 2 },
		"novidades": ["PARA CRUZAR O VIDRO, SÓ PELA ESTEIRA"],
		"preparo": [38.0, 28.0, 20.0, 18.0],
		"segundos": [48.0, 29.0, 23.0, 20.0],
		"pecas": [[], [], [], []],
		"gastam": [[], [5], [5, 11], [5, 6, 11, 12]],
		"gastam_no_fim": [[5], [5, 11], [5, 6, 11, 12], [5, 6, 11, 12]],
	},
	12: {
		"nome": "Cruzeiro",
		"estrelas": 22,
		"mapa": "navio",
		"programas": { 2: 1, 3: 2 },
		"novidades": ["O NAVIO BALANÇA: O QUE ESTÁ SOLTO ESCORREGA"],
		"preparo": [36.0, 26.0, 22.0, 20.0],
		"segundos": [42.0, 25.0, 17.0, 14.0],
		"pecas": [[], [], [], []],
		"gastam": [[5], [5, 9], [5, 6, 8, 9], [5, 6, 8, 9]],
		"gastam_no_fim": [[5, 9], [5, 6, 8, 9], [5, 6, 8, 9], [5, 6, 8, 9]],
	},
	13: {
		"nome": "Gincana na lama",
		"estrelas": 24,
		"mapa": "gincana",
		"programas": { 3: 1, 4: 2 },
		"novidades": ["O QUE SAI DO AR VOLTA SUJO: LAVE NO TANQUE"],
		"preparo": [38.0, 28.0, 22.0, 20.0],
		"segundos": [58.0, 30.0, 22.0, 18.0],
		"pecas": [[], [], [], []],
		"gastam": [[9], [9, 12], [8, 9, 11, 12], [8, 9, 11, 12]],
		"gastam_no_fim": [[9, 12], [8, 9, 11, 12], [8, 9, 11, 12], [8, 9, 11, 12]],
	},
	14: {
		"nome": "Externa na avenida",
		"estrelas": 26,
		"mapa": "avenida",
		"programas": { 2: 1, 4: 2 },
		"novidades": ["CUIDADO COM OS CARROS: USE A PASSARELA"],
		"preparo": [45.0, 28.0, 24.0, 22.0],
		"segundos": [66.0, 30.0, 21.0, 18.0],
		"pecas": [[], [], [], []],
		"gastam": [[5], [5, 12], [5, 6, 11, 12], [5, 6, 11, 12]],
		"gastam_no_fim": [[5, 12], [5, 6, 11, 12], [5, 6, 11, 12], [5, 6, 11, 12]],
	},
	15: {
		"nome": "Estação espacial",
		"estrelas": 28,
		"mapa": "estacao",
		"programas": { 2: 1, 1: 2 },
		"novidades": ["SÓ SE CHEGA PELOS PORTAIS, E ELES TROCAM!"],
		"preparo": [40.0, 30.0, 24.0, 22.0],
		"segundos": [62.0, 30.0, 21.0, 18.0],
		"pecas": [[], [], [], []],
		"gastam": [[5], [5, 202], [5, 6, 201, 202], [5, 6, 201, 202]],
		"gastam_no_fim": [[5, 202], [5, 6, 201, 202], [5, 6, 201, 202], [5, 6, 201, 202]],
	},
	16: {
		"nome": "Circo",
		"estrelas": 30,
		"mapa": "circo",
		"programas": { 3: 1, 1: 2 },
		"novidades": ["O CANHÃO LEVA PARA CIMA, O ESCORREGADOR TRAZ"],
		"preparo": [42.0, 26.0, 22.0, 20.0],
		"segundos": [58.0, 27.0, 18.0, 15.0],
		"pecas": [[], [], [], []],
		"gastam": [[9], [9, 202], [8, 9, 201, 202], [8, 9, 201, 202]],
		"gastam_no_fim": [[9, 202], [8, 9, 201, 202], [8, 9, 201, 202], [8, 9, 201, 202]],
	},
	17: {
		"nome": "Sessão da meia-noite",
		"estrelas": 32,
		"mapa": "meia_noite",
		"programas": { 4: 1, 6: 2 },
		"novidades": ["BASTIDOR NO ESCURO: LEVE A LANTERNA"],
		"extras": { 91: [250, 260] },
		"moveis_montados": [[21, 22, 23], [22], [], []],
		"preparo": [30.0, 28.0, 22.0, 20.0],
		"segundos": [36.0, 30.0, 22.0, 19.0],
		"pecas": [[], [], [], []],
		"gastam": [[12], [12, 301], [11, 12, 301, 302], [11, 12, 301, 302]],
		"gastam_no_fim": [[12, 301], [11, 12, 301, 302], [11, 12, 301, 302], [11, 12, 301, 302]],
	},
	18: {
		"nome": "Cozinha em chamas",
		"estrelas": 34,
		"mapa": "chamas",
		"programas": { 1: 1, 4: 2 },
		"novidades": ["FOGO NAS TOMADAS: USE O EXTINTOR"],
		"extras": { 92: [330, 330] },
		"preparo": [40.0, 26.0, 22.0, 20.0],
		"segundos": [55.0, 28.0, 20.0, 17.0],
		"pecas": [[], [], [], []],
		"gastam": [[202], [202, 11], [201, 202, 11, 12], [201, 202, 11, 12]],
		"gastam_no_fim": [[202, 11], [201, 202, 11, 12], [201, 202, 11, 12], [201, 202, 11, 12]],
	},
	19: {
		"nome": "Cobertura com ventania",
		"estrelas": 36,
		"mapa": "cobertura",
		"programas": { 2: 1, 3: 2 },
		"novidades": ["RAJADAS DE VENTO: SEGUREM TUDO"],
		"preparo": [36.0, 26.0, 22.0, 20.0],
		"segundos": [44.0, 25.0, 17.0, 14.0],
		"pecas": [[], [], [], []],
		"gastam": [[5], [5, 9], [5, 6, 8, 9], [5, 6, 8, 9]],
		"gastam_no_fim": [[5, 9], [5, 6, 8, 9], [5, 6, 8, 9], [5, 6, 8, 9]],
	},
}


## Se é uma fase de chefão: cada marca tem um cliente que faz pedidos, em vez de um roteiro.
static func chefao(fase: int) -> bool:
	return todas[fase].get("chefao", false)


## Os tipos do que os clientes do chefão podem pedir em algum ato. Vazio nas outras fases.
static func cardapio(fase: int) -> Array[int]:
	var lista: Array[int] = []
	if chefao(fase):
		for nome: String in Chefao.cardapio_todo():
			lista.append(DadosDaProducao.tipo(nome))
	return lista


## Só o que se pede neste ato do chefão.
static func cardapio_do_ato(fase: int, ato: int) -> Array[int]:
	var lista: Array[int] = []
	if chefao(fase):
		for nome: String in Chefao.cardapio(ato):
			lista.append(DadosDaProducao.tipo(nome))
	return lista


## O prédio em que a fase acontece. "virado" é com os dois estúdios trocados de lugar, no palco que gira.
static func mapa(fase: int, virado: bool = false) -> Estudio:
	var nome: String = todas[fase]["mapa"]
	var chave: String = nome + ("|virado" if virado else "")
	if not _mapas.has(chave):
		_mapas[chave] = Estudio.new(nome, virado)
	return _mapas[chave]


## O chão que os móveis do mapa e as caixas e máquinas da fase ocupam.
static func moveis(fase: int) -> Array[Rect2]:
	if not _moveis.has(fase):
		var lista: Array[Rect2] = mapa(fase).moveis()
		var postos: Producao = producao(fase, false)
		if postos != null:
			var desenhos: Dictionary[int, Dictionary] = DadosDaProducao.desenhos(todas[fase]["mapa"], postos)
			for id: int in desenhos:
				var desenho: Texture2D = load(desenhos[id]["sprites"]["vazia"])
				lista.append(Estudio.ocupado(postos.postos[id].lugar, desenho.get_width()))
		_moveis[fase] = lista
	var copia: Array[Rect2] = []
	copia.assign(_moveis[fase])
	return copia


## Objeto -> o chão que ele ocupa, a partir da base. Só os que barram.
static func volumes(fase: int) -> Dictionary[int, Rect2]:
	var lista: Dictionary[int, Rect2] = {}
	for id: int in todos_os_objetos(fase):
		if Objetos.barra(id):
			lista[id] = Estudio.ocupado(Vector2.ZERO, (load(Objetos.TODOS[id]["sprite"]) as Texture2D).get_width())
	return lista


## Quantos blocos tem a partida.
static func blocos(fase: int) -> int:
	return todas[fase].get("blocos", Ajustes.BLOCOS_POR_TURNO)


## Id -> o que programas.gd diz dele, só dos programas da fase, com os objetos que este mapa pede: os do
## tema fixo dele e os que se produzem. Se a fase sorteia o tema, o programa com móveis ganha "temas":
## as montagens possíveis.
static func programas(fase: int) -> Dictionary[int, Dictionary]:
	var chave: Array = [todas[fase]["mapa"], todas[fase]["programas"].keys(), todas[fase].get("temas", false)]
	if not _programas.has(chave):
		var lista: Dictionary[int, Dictionary] = {}
		for id: int in todas[fase]["programas"]:
			lista[id] = _neste_mapa(id, todas[fase]["mapa"], todas[fase].get("temas", false))
		_programas[chave] = lista
	return _programas[chave]


static func _neste_mapa(id: int, no_mapa: String, sorteia: bool) -> Dictionary:
	var programa: Dictionary = Programas.TODOS[id]
	var tema: String = DadosDaProducao.tema(no_mapa, id)
	if programa.has("moveis") and tema != "":
		var montagem: Dictionary[int, int] = Moveis.montagem(id, tema)
		return programa.merged({ "objetos": montagem.values(), "fixos": montagem }, true)
	if programa.has("moveis") and sorteia:
		return programa.merged({ "temas": Moveis.montagens(id) })
	var trocas: Dictionary = {}
	for novo: int in programa.get("no_lugar", {}):
		if novo in DadosDaProducao.produzidos(no_mapa, [id]):
			trocas[programa["no_lugar"][novo]] = novo
	if trocas.is_empty():
		return programa
	return programa.merged({ "objetos": programa["objetos"].map(func(objeto: int) -> int: return trocas.get(objeto, objeto)) }, true)


## Os objetos de todos os temas, ou vazio se a fase não sorteia.
static func dos_temas(fase: int) -> Array[int]:
	var lista: Array[int] = []
	for programa: Dictionary in programas(fase).values():
		for montagem: Dictionary in programa.get("temas", []):
			lista.append_array(montagem.values())
	return lista


## Os que ficam no prédio quando a cozinha pede estes: eles e alguns de outros temas, sorteados.
static func presentes(fase: int, pedidos: Array, sorteio: RandomNumberGenerator) -> Array[int]:
	var lista: Array[int] = []
	lista.assign(pedidos)
	var outros: Array[int] = dos_temas(fase).filter(func(id: int) -> bool: return id not in pedidos)
	for i: int in mini(todas[fase].get("distracoes", 0), outros.size()):
		lista.append(outros.pop_at(sorteio.randi_range(0, outros.size() - 1)))
	return lista


## O estúdio de um programa, ou zero se ele não é desta fase.
static func estudio_de(fase: int, programa: int) -> int:
	return todas[fase]["programas"].get(programa, 0)


## O número do estúdio que aparece na tela.
static func numero_do_estudio(fase: int, programa: int) -> int:
	return mapa(fase).numero_na_placa(estudio_de(fase, programa))


## Os figurinos que os programas da fase pedem, sem repetir.
static func figurinos(fase: int) -> Array[int]:
	var lista: Array[int] = []
	for programa: Dictionary in programas(fase).values():
		var pedidos: Array[int] = [programa["figurino"]]
		if programa.has("troca_de_roupa"):
			pedidos.append(programa["troca_de_roupa"]["figurino"])
		for figurino: int in pedidos:
			if figurino not in lista:
				lista.append(figurino)
	return lista


## Os objetos que os programas da fase pedem nas marcas.
static func objetos(fase: int) -> Array[int]:
	var lista: Array[int] = []
	for programa: Dictionary in programas(fase).values():
		lista.append_array(programa.get("moveis", {}).values())
		# No chefão, o que vai em cima dos móveis sai das máquinas.
		if not chefao(fase):
			lista.append_array(programa["objetos"])
	return lista


## Id do encaixe -> lugar: as marcas e, nos programas com móveis, em cima deles.
static func encaixes(fase: int, virado: bool = false) -> Dictionary[int, Vector2]:
	var lugares: Dictionary[int, Vector2] = mapa(fase, virado).marcas.duplicate()
	for marca: int in _marcas_com_movel(fase):
		var objeto: int = _marcas_com_movel(fase)[marca][1]
		lugares[Estudio.em_cima_da_marca(marca)] = lugares[marca] + Vector2(Objetos.TODOS[objeto]["em_cima"].x, NA_FRENTE_DO_MOVEL)
	if chefao(fase):
		var critico: int = marca_do_critico(fase)
		lugares[Estudio.ao_lado_na_marca(critico)] = lugares[Estudio.em_cima_da_marca(critico)] + Chefao.AO_LADO
	return lugares


## No chefão, a marca em que o crítico se senta: o móvel dela tem uma vaga a mais.
static func marca_do_critico(fase: int) -> int:
	return Estudio.id_da_marca(estudio_de(fase, todas[fase]["programas"].keys()[0]), Chefao.marca_do_critico())


## Encaixe -> os únicos objetos que cabem nele: em cima de um móvel, os de qualquer tema da fase.
## Os outros encaixes aceitam qualquer um.
static func aceitos(fase: int) -> Dictionary[int, Array]:
	var lista: Dictionary[int, Array] = {}
	var com_movel: Dictionary[int, Array] = _marcas_com_movel(fase)
	for marca: int in com_movel:
		lista[marca] = [com_movel[marca][0]]
		if chefao(fase):
			# Qualquer item do cardápio, em qualquer marca. O pedido de agora fica em Mundo.exigidos.
			lista[Estudio.em_cima_da_marca(marca)] = cardapio(fase)
			if marca == marca_do_critico(fase):
				lista[Estudio.ao_lado_na_marca(marca)] = cardapio(fase)
			continue
		var em_cima: Array[int] = [com_movel[marca][1]]
		for id: int in dos_temas(fase):
			if id not in em_cima and Estudio.numero_da_marca(id) == Estudio.numero_da_marca(marca):
				em_cima.append(id)
		lista[Estudio.em_cima_da_marca(marca)] = em_cima
	return lista


## Encaixe em cima de um móvel -> o encaixe do móvel.
static func suportes(fase: int) -> Dictionary[int, int]:
	var lista: Dictionary[int, int] = {}
	for marca: int in _marcas_com_movel(fase):
		lista[Estudio.em_cima_da_marca(marca)] = marca
	if chefao(fase):
		lista[Estudio.ao_lado_na_marca(marca_do_critico(fase))] = marca_do_critico(fase)
	return lista


## Id da marca -> [móvel, objeto].
static func _marcas_com_movel(fase: int) -> Dictionary[int, Array]:
	var lista: Dictionary[int, Array] = {}
	for id: int in programas(fase):
		var programa: Dictionary = programas(fase)[id]
		for marca: int in programa.get("moveis", {}):
			lista[Estudio.id_da_marca(estudio_de(fase, id), marca)] = [programa["moveis"][marca], programa["fixos"][marca]]
	return lista


## Móvel -> a marca em que ele já começa montado, para a fase não pesar demais.
static func moveis_montados(fase: int, jogadores: int) -> Dictionary[int, int]:
	var lista: Dictionary[int, int] = {}
	if not todas[fase].has("moveis_montados"):
		return lista
	var quais: Array = _do_ritmo(fase, "moveis_montados", jogadores)
	var com_movel: Dictionary[int, Array] = _marcas_com_movel(fase)
	for marca: int in com_movel:
		if com_movel[marca][0] in quais:
			lista[com_movel[marca][0]] = marca
	return lista


## Quanto a equipe tem para montar o cenário do primeiro programa, antes de a câmera ligar.
static func preparo(fase: int, jogadores: int, primeiro: int) -> float:
	if chefao(fase):
		return _do_ritmo(fase, "preparo", jogadores)
	return (_do_ritmo(fase, "preparo", jogadores) * Programas.TODOS[primeiro].get("vezes_o_preparo", 1.0)
			+ DadosDaProducao.tempo_extra(todas[fase]["mapa"], primeiro))


## Quanto a equipe tem para cortar na mesa do diretor, entre um programa e o seguinte.
static func intervalo(fase: int, jogadores: int) -> float:
	if chefao(fase):
		return Chefao.intervalo(jogadores)
	return maxf(_do_ritmo(fase, "intervalo", jogadores) if todas[fase].has("intervalo") else 0.0,
			Ajustes.SEGUNDOS_DO_INTERVALO_SOZINHO if jogadores == 1 else Ajustes.SEGUNDOS_DO_INTERVALO)


## A duração de um bloco. O primeiro vem depois da preparação, e no último não há próximo cenário.
static func segundos(fase: int, jogadores: int, bloco: int) -> float:
	if chefao(fase):
		return Chefao.segundos(jogadores, bloco)
	var duracao: float = _do_ritmo(fase, "segundos", jogadores)
	if bloco == blocos(fase):
		return duracao * Ajustes.PARTE_DO_ULTIMO_BLOCO
	if bloco == 1:
		var sem_pecas: bool = em_pecas(fase, jogadores).is_empty() and produzidos(fase).is_empty()
		return duracao * (Ajustes.PARTE_DO_PRIMEIRO_SEM_PECAS if sem_pecas else Ajustes.PARTE_DO_PRIMEIRO_BLOCO)
	return duracao


## Os objetos que voltam ao depósito em peças.
static func em_pecas(fase: int, jogadores: int) -> Array[int]:
	var lista: Array[int] = []
	lista.assign(_do_ritmo(fase, "pecas", jogadores))
	return lista


## Os objetos que, neste bloco, se gastam depois que a câmera os mostra.
static func que_se_gastam(fase: int, jogadores: int, bloco: int) -> Array[int]:
	var lista: Array[int] = []
	if bloco == blocos(fase):
		lista.assign(_do_ritmo(fase, "gastam_no_fim", jogadores))
	elif bloco >= todas[fase].get("gastam_desde", 1):
		lista.assign(_do_ritmo(fase, "gastam", jogadores))
	# As listas citam o primeiro tema. Vale o mesmo para o objeto da mesma marca nos outros.
	var desta_fase: Array[int] = []
	for id: int in objetos(fase) + dos_temas(fase):
		if id not in desta_fase and Objetos.TODOS[id].has("gasta") and Moveis.no_primeiro_tema(id) in lista:
			desta_fase.append(id)
	return desta_fase


## O recado do começo do bloco, ou vazio.
static func novidade(fase: int, bloco: int) -> String:
	var recados: Array = todas[fase].get("novidades", [])
	# O chefão tem um bloco só, e nada se gasta nele.
	if bloco > 0 and bloco == blocos(fase) and not chefao(fase):
		return ULTIMO_BLOCO
	return recados[bloco - 1] if bloco in range(1, recados.size() + 1) else ""


## A ordem dos programas, ou vazia se é sorteada.
static func ordem(fase: int) -> Array[int]:
	var lista: Array[int] = []
	lista.assign(todas[fase].get("ordem", []))
	return lista


static func _do_ritmo(fase: int, o_que: String, jogadores: int) -> Variant:
	var lista: Array = todas[fase][o_que]
	return lista[clampi(jogadores, 1, lista.size()) - 1]


## O que fica no depósito quando a partida começa: as peças no lugar dos objetos que não vêm prontos.
static func no_deposito(fase: int, jogadores: int = JOGADORES_NA_ESPERA) -> Array[int]:
	var lista: Array[int] = []
	var separados: Array[int] = em_pecas(fase, jogadores)
	for id: int in objetos(fase):
		if id in produzidos(fase):
			continue
		lista.append_array(Objetos.TODOS[id]["pecas"] if id in separados else [id])
	return lista


## Os objetos que a equipe faz nas máquinas. Nunca estão no depósito.
static func produzidos(fase: int) -> Array[int]:
	return DadosDaProducao.produzidos(todas[fase]["mapa"], todas[fase]["programas"].keys())


## Os produzidos, os ingredientes e o que mais sai das máquinas: tudo que some em vez de voltar ao depósito.
static func da_producao(fase: int) -> Array[int]:
	return DadosDaProducao.exemplares(todas[fase]["mapa"], todas[fase]["programas"].keys())


## As caixas, as máquinas e a lixeira da fase, vazias, ou null. Cada partida tem as suas.
static func producao(fase: int, sozinho: bool) -> Producao:
	return DadosDaProducao.postos(todas[fase]["mapa"], todas[fase]["programas"].keys(), todas[fase].get("forno_queima", false), sozinho)


## Tudo que pode aparecer na fase, com qualquer número de jogadores: os objetos e as peças.
static func todos_os_objetos(fase: int) -> Array[int]:
	var lista: Array[int] = objetos(fase)
	lista.append_array(extras(fase).keys())
	for id: int in objetos(fase):
		for pecas: Array in todas[fase]["pecas"]:
			if id in pecas and Objetos.TODOS[id]["pecas"][0] not in lista:
				lista.append_array(Objetos.TODOS[id]["pecas"])
	for id: int in dos_temas(fase) + da_producao(fase):
		if id not in lista:
			lista.append(id)
	return lista


## Objeto -> onde ele fica antes da primeira partida. É igual em todas as telas: a semente é a fase.
static func lugar_dos_objetos(fase: int) -> Dictionary[int, Vector2]:
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = fase
	return mapa(fase).lugares_no_deposito(no_deposito(fase), {} as Dictionary[int, Vector2], sorteio)


## Objeto que não é de programa -> onde ele começa, como a lanterna. Fica fora do depósito e do roteiro.
static func extras(fase: int) -> Dictionary[int, Vector2]:
	var lista: Dictionary[int, Vector2] = {}
	for id: int in todas[fase].get("extras", {}):
		lista[id] = Vector2(todas[fase]["extras"][id][0], todas[fase]["extras"][id][1])
	return lista


## O chefão que vem antes desta fase na ordem, ou 0. Para abrir a fase, ele precisa ter estrela.
static func chefao_antes(fase: int) -> int:
	var ultimo: int = 0
	for id: int in todas:
		if id == fase:
			return ultimo
		if chefao(id):
			ultimo = id
	return 0


## Quantas estrelas a equipe precisa ter.
static func estrelas_para_abrir(fase: int) -> int:
	return todas[fase].get("estrelas", 0)
