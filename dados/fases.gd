extends RefCounted
## As fases que o anfitrião pode escolher, em ordem. O número é o id da fase.
## "programas" diz em que estúdio fica cada um: id de programas.gd -> número do estúdio. Eles se
## alternam no ar, por isso precisam de estúdios diferentes.
## "deposito" é onde cada objeto começa, a partir do canto do depósito, com os programas
## misturados de propósito. Os objetos precisam ser os dos programas da fase.

const Estudio: GDScript = preload("res://dados/estudio.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const PRIMEIRA: int = 1

static var todas: Dictionary[int, Dictionary] = {
	1: {
		"nome": "Estreia",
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
}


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
		if programa["figurino"] not in lista:
			lista.append(programa["figurino"])
	return lista


## Objeto -> onde ele começa.
static func lugar_dos_objetos(fase: int) -> Dictionary[int, Vector2]:
	var lugares: Dictionary[int, Vector2] = {}
	for id: int in todas[fase]["deposito"]:
		lugares[id] = Estudio.deposito.position + todas[fase]["deposito"][id]
	return lugares


## A que vem depois, voltando à primeira no fim.
static func seguinte(fase: int) -> int:
	var ids: Array[int] = todas.keys()
	return ids[(ids.find(fase) + 1) % ids.size()]
