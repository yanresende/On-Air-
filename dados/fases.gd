extends RefCounted
## As fases que o anfitrião pode escolher, em ordem. O número é o id da fase.
## "mapa" é o nome dele em arte/layout.json. "blocos" é opcional: sem ele, vale o dos ajustes.
## "programas" diz em que estúdio fica cada um: id de programas.gd -> número do estúdio. Eles se
## alternam no ar, por isso precisam de estúdios diferentes.
## "ordem" é opcional: a ordem dos programas. Sem ela, é sorteada.
## "novidades" é opcional: o recado no começo de cada bloco, só com as letras da fonte de pixels.
## O ritmo depende de quantas pessoas jogam. Cada lista vai de 1 a 4 jogadores:
## - "preparo" são os segundos para montar o primeiro cenário antes de ele entrar no ar.
## - "segundos" é a duração do bloco. O primeiro e o último são mais curtos.
## - "pecas" são os objetos que não vêm prontos. Mais peças enchem o depósito, e há um limite. Precisam de "pecas" em objetos.gd.
## - "gastam" são os que se gastam depois que a câmera os mostra. Precisam de "gasta" em objetos.gd.
## - "gastam_no_fim" vale no lugar de "gastam" no último bloco, quando não há próximo programa a montar.
## "pecas_desde" e "gastam_desde" são opcionais: o bloco em que isso começa.
## "estrelas" é quantas a equipe precisa ter para abrir a fase, somando o melhor de cada uma.

const Estudio: GDScript = preload("res://dados/estudio.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const PRIMEIRA: int = 1
const ULTIMO_BLOCO: String = "ÚLTIMO BLOCO: MAIS OBJETOS SE GASTAM!"
## Antes de começar, ninguém sabe quantos vão jogar. A arrumação certa vem com a partida.
const JOGADORES_NA_ESPERA: int = 2

## Os mapas já montados.
static var _mapas: Dictionary[String, Estudio] = {}
static var todas: Dictionary[int, Dictionary] = {
	1: {
		"nome": "Estreia",
		"mapa": "mapa_2_estudios",
		"programas": { 1: 2, 2: 1 },
		"ordem": [1, 2],
		"novidades": ["LEVE OS OBJETOS ÀS MARCAS E TROQUE A ROUPA", "NOVO: MONTE AS PEÇAS NA BANCADA DA OFICINA",
				"NOVO: O BOLO É COMIDO! FAÇA OUTRO A TEMPO"],
		"pecas_desde": 2,
		"gastam_desde": 3,
		"preparo": [30.0, 20.0, 15.0, 12.0],
		"segundos": [57.0, 38.0, 32.0, 28.0],
		"pecas": [[3, 6], [3, 6], [3, 6, 5], [3, 6, 5]],
		"gastam": [[3], [3], [3, 5], [2, 3, 5, 6]],
		"gastam_no_fim": [[3, 5], [3, 2, 5, 6], [3, 2, 5, 6], [3, 2, 5, 6]],
	},
	2: {
		"nome": "Dia de jogo",
		"estrelas": 2,
		"mapa": "mapa_2_estudios",
		"programas": { 2: 1, 3: 2 },
		"preparo": [35.0, 24.0, 22.0, 20.0],
		"segundos": [56.0, 40.0, 35.0, 29.0],
		"pecas": [[7], [6, 7], [6, 7, 5], [6, 7, 5]],
		"gastam": [[5], [5, 9], [5, 6, 8, 9], [5, 6, 8, 9]],
		"gastam_no_fim": [[5, 9], [5, 6, 8, 9], [5, 6, 8, 9], [5, 6, 8, 9]],
	},
	3: {
		"nome": "Reviravolta",
		"estrelas": 4,
		"mapa": "mapa_2_estudios",
		"programas": { 1: 2, 4: 1 },
		"preparo": [35.0, 22.0, 22.0, 20.0],
		"segundos": [62.0, 38.0, 36.0, 30.0],
		"pecas": [[3], [3, 11], [3, 11, 2, 12], [3, 11, 2, 12]],
		"gastam": [[3], [3, 11], [2, 3, 11, 12], [2, 3, 11, 12]],
		"gastam_no_fim": [[3, 11], [2, 3, 11, 12], [2, 3, 11, 12], [2, 3, 11, 12]],
	},
	4: {
		"nome": "Horário nobre",
		"estrelas": 6,
		"mapa": "mapa_3_estudios",
		"blocos": 6,
		"programas": { 5: 1, 4: 2, 1: 3 },
		"preparo": [35.0, 22.0, 18.0, 16.0],
		"segundos": [65.0, 38.0, 34.0, 30.0],
		"pecas": [[3, 13], [3, 11, 13], [3, 11, 13, 15], [3, 11, 13, 15]],
		"gastam": [[3, 14], [3, 11, 14], [2, 3, 11, 12, 14, 15], [2, 3, 11, 12, 14, 15]],
		"gastam_no_fim": [[3, 11, 14], [2, 3, 11, 12, 14, 15], [2, 3, 11, 12, 14, 15], [2, 3, 11, 12, 14, 15]],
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


## Os objetos que os programas da fase pedem nas marcas.
static func objetos(fase: int) -> Array[int]:
	var lista: Array[int] = []
	for programa: Dictionary in programas(fase).values():
		lista.append_array(programa["objetos"])
	return lista


## Quanto a equipe tem para montar o primeiro cenário, antes de a câmera ligar.
static func preparo(fase: int, jogadores: int) -> float:
	return _do_ritmo(fase, "preparo", jogadores)


## A duração de um bloco. O primeiro vem depois da preparação, e no último não há próximo cenário.
static func segundos(fase: int, jogadores: int, bloco: int) -> float:
	var duracao: float = _do_ritmo(fase, "segundos", jogadores)
	if bloco == blocos(fase):
		return duracao * Ajustes.PARTE_DO_ULTIMO_BLOCO
	if bloco == 1:
		var sem_pecas: bool = em_pecas(fase, jogadores, bloco).is_empty()
		return duracao * (Ajustes.PARTE_DO_PRIMEIRO_SEM_PECAS if sem_pecas else Ajustes.PARTE_DO_PRIMEIRO_BLOCO)
	return duracao


## Os objetos que, neste bloco, voltam ao depósito em peças.
static func em_pecas(fase: int, jogadores: int, bloco: int) -> Array[int]:
	var lista: Array[int] = []
	if bloco >= todas[fase].get("pecas_desde", 1):
		lista.assign(_do_ritmo(fase, "pecas", jogadores))
	return lista


## Se as peças de algum programa aparecem pela primeira vez neste bloco. Vale um bloco por programa.
static func estreia_pecas(fase: int, bloco: int) -> bool:
	var desde: int = todas[fase].get("pecas_desde", 1)
	return desde > 1 and bloco >= desde and bloco < desde + programas(fase).size()


## Os objetos que, neste bloco, se gastam depois que a câmera os mostra.
static func que_se_gastam(fase: int, jogadores: int, bloco: int) -> Array[int]:
	var lista: Array[int] = []
	if bloco == blocos(fase):
		lista.assign(_do_ritmo(fase, "gastam_no_fim", jogadores))
	elif bloco >= todas[fase].get("gastam_desde", 1):
		lista.assign(_do_ritmo(fase, "gastam", jogadores))
	return lista


## O recado do começo do bloco, ou vazio.
static func novidade(fase: int, bloco: int) -> String:
	var recados: Array = todas[fase].get("novidades", [])
	if bloco > 0 and bloco == blocos(fase):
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
	var separados: Array[int] = em_pecas(fase, jogadores, 1)
	for id: int in objetos(fase):
		lista.append_array(Objetos.TODOS[id]["pecas"] if id in separados else [id])
	return lista


## Tudo que pode aparecer na fase, com qualquer número de jogadores: os objetos e as peças.
static func todos_os_objetos(fase: int) -> Array[int]:
	var lista: Array[int] = objetos(fase)
	for id: int in objetos(fase):
		for pecas: Array in todas[fase]["pecas"]:
			if id in pecas and Objetos.TODOS[id]["pecas"][0] not in lista:
				lista.append_array(Objetos.TODOS[id]["pecas"])
	return lista


## Objeto -> onde ele fica antes da primeira partida. É igual em todas as telas: a semente é a fase.
static func lugar_dos_objetos(fase: int) -> Dictionary[int, Vector2]:
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = fase
	return mapa(fase).lugares_no_deposito(no_deposito(fase), {} as Dictionary[int, Vector2], sorteio)


## Quantas estrelas a equipe precisa ter.
static func estrelas_para_abrir(fase: int) -> int:
	return todas[fase].get("estrelas", 0)
