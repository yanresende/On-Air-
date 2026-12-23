extends RefCounted
## As fases que o anfitrião pode escolher, em ordem. O número é o id da fase.
## "mapa" é o nome dele em arte/layout.json. "blocos" é opcional: sem ele, vale o dos ajustes.
## "programas" diz em que estúdio fica cada um: id de programas.gd -> número do estúdio. Eles se
## alternam no ar, por isso precisam de estúdios diferentes.
## "estrelas" é quantas a equipe precisa ter para abrir a fase, somando o melhor de cada uma.
## "deposito" é onde cada objeto começa, a partir do canto do depósito, com os programas
## misturados de propósito. Os objetos precisam ser os dos programas da fase.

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
		"deposito": {
			4: Vector2(67, 120),
			3: Vector2(162, 120),
			5: Vector2(208, 120),
			1: Vector2(22, 180),
			6: Vector2(94, 180),
			2: Vector2(174, 180),
		},
	},
	2: {
		"nome": "Dia de jogo",
		"estrelas": 2,
		"mapa": "mapa_2_estudios",
		"programas": { 2: 1, 3: 2 },
		"deposito": {
			4: Vector2(67, 120),
			8: Vector2(148, 120),
			5: Vector2(172, 120),
			9: Vector2(22, 180),
			6: Vector2(94, 180),
			7: Vector2(204, 180),
		},
	},
	3: {
		"nome": "Reviravolta",
		"estrelas": 4,
		"mapa": "mapa_2_estudios",
		"programas": { 1: 2, 4: 1 },
		"deposito": {
			10: Vector2(45, 120),
			3: Vector2(118, 120),
			11: Vector2(202, 120),
			1: Vector2(22, 180),
			12: Vector2(100, 180),
			2: Vector2(174, 180),
		},
	},
	4: {
		"nome": "Horário nobre",
		"estrelas": 6,
		"mapa": "mapa_3_estudios",
		"blocos": 6,
		"programas": { 5: 1, 4: 2, 1: 3 },
		"deposito": {
			11: Vector2(175, 56),
			15: Vector2(207, 56),
			10: Vector2(273, 51),
			13: Vector2(230, 116),
			3: Vector2(15, 138),
			12: Vector2(57, 138),
			2: Vector2(103, 136),
			14: Vector2(157, 171),
			1: Vector2(275, 171),
		},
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


## Objeto -> onde ele começa.
static func lugar_dos_objetos(fase: int) -> Dictionary[int, Vector2]:
	var lugares: Dictionary[int, Vector2] = {}
	for id: int in todas[fase]["deposito"]:
		lugares[id] = mapa(fase).deposito.position + todas[fase]["deposito"][id]
	return lugares


## A que vem depois, voltando à primeira no fim.
static func seguinte(fase: int, abertas: Array[int]) -> int:
	return abertas[(abertas.find(fase) + 1) % abertas.size()]


static func estrelas_para_abrir(fase: int) -> int:
	return todas[fase].get("estrelas", 0)
