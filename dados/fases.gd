extends RefCounted
## As fases que o anfitrião pode escolher, em ordem. O número é o id da fase.
## "mapa" é o nome dele em arte/layout.json. "blocos" é opcional: sem ele, vale o dos ajustes.
## "programas" diz em que estúdio fica cada um: id de programas.gd -> número do estúdio. Eles se
## alternam no ar, por isso precisam de estúdios diferentes.
## "estrelas" é quantas a equipe precisa ter para abrir a fase, somando o melhor de cada uma.

const Estudio: GDScript = preload("res://dados/estudio.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const PRIMEIRA: int = 1

## Os mapas já montados.
static var _mapas: Dictionary[String, Estudio] = {}
static var todas: Dictionary[int, Dictionary] = {
	1: {
		"nome": "Estreia",
		"mapa": "mapa_2_estudios",
		"programas": { 1: 2, 2: 1 },
	},
	2: {
		"nome": "Dia de jogo",
		"estrelas": 2,
		"mapa": "mapa_2_estudios",
		"programas": { 2: 1, 3: 2 },
	},
	3: {
		"nome": "Reviravolta",
		"estrelas": 4,
		"mapa": "mapa_2_estudios",
		"programas": { 1: 2, 4: 1 },
	},
	4: {
		"nome": "Horário nobre",
		"estrelas": 6,
		"mapa": "mapa_3_estudios",
		"blocos": 6,
		"programas": { 5: 1, 4: 2, 1: 3 },
	},
}


## O prédio em que a fase acontece.
static func mapa(fase: int) -> Estudio:
	var nome: String = todas[fase]["mapa"]
	if not _mapas.has(nome):
		_mapas[nome] = Estudio.new(nome)
	return _mapas[nome]


## Quantos blocos tem a partida.
static func blocos(fase: int) -> int:
	return todas[fase].get("blocos", Ajustes.BLOCOS_POR_TURNO)


## Id -> o que programas.gd diz dele, só dos programas da fase.
static func programas(fase: int) -> Dictionary[int, Dictionary]:
	var lista: Dictionary[int, Dictionary] = {}
	for id: int in todas[fase]["programas"]:
		lista[id] = Programas.TODOS[id]
	return lista


## O estúdio de um programa, ou zero se ele não é desta fase.
static func estudio_de(fase: int, programa: int) -> int:
	return todas[fase]["programas"].get(programa, 0)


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


## Os objetos de todos os programas da fase.
static func objetos(fase: int) -> Array[int]:
	var lista: Array[int] = []
	for programa: Dictionary in programas(fase).values():
		lista.append_array(programa["objetos"])
	return lista


## Objeto -> onde ele fica antes da primeira partida. É igual em todas as telas: a semente é a fase.
static func lugar_dos_objetos(fase: int) -> Dictionary[int, Vector2]:
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = fase
	return mapa(fase).lugares_no_deposito(objetos(fase), {} as Dictionary[int, Vector2], sorteio)


## Quantas estrelas a equipe precisa ter.
static func estrelas_para_abrir(fase: int) -> int:
	return todas[fase].get("estrelas", 0)
