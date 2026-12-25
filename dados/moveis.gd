extends RefCounted
## Os programas em que cada marca recebe um móvel fixo, e cada móvel, um objeto que depende do tema:
## a cozinha e o reino. Tudo é lido do arquivo da arte de cada um, com o que o jogo acrescenta a ele.
## Os móveis têm o id da marca mais "moveis". Os objetos do primeiro tema têm o id da marca mais
## "objetos"; os do segundo, 10 a mais...

const PROGRAMAS: Dictionary[int, Dictionary] = {
	1: { "arte": "res://arte/cozinha/cozinha.json", "complemento": "res://dados/cozinha.json",
			"pasta": "res://arte/cozinha/%s.png", "moveis": 0, "objetos": 200 },
	6: { "arte": "res://arte/medieval/reino.json", "complemento": "res://dados/reino.json",
			"pasta": "res://arte/medieval/%s.png", "moveis": 20, "objetos": 300 },
	7: { "arte": "res://arte/cafeteria/cafeteria.json", "complemento": "res://dados/cafeteria.json",
			"pasta": "res://arte/cafeteria/%s.png", "moveis": 40, "objetos": 400 },
}
const ENTRE_TEMAS: int = 10
const ENTRE_PROGRAMAS: int = 100

static var _dados: Dictionary[int, Dictionary] = {}


## No formato de objetos.gd, com mais alguns campos:
## - "com_objeto" e "com_objeto_dx", nos móveis: o sprite quando há um objeto em cima, e quanto ele anda para o lado.
## - "apresentador", nos móveis: onde ele fica, a partir da base. Sem isso, ao lado.
## - "encaixe", nos móveis: da base do móvel até a do que vai em cima, para o que não tem "em_cima" próprio.
## - "em_cima", nos objetos: de onde a base do móvel está até a do objeto.
static func todos() -> Dictionary[int, Dictionary]:
	var lista: Dictionary[int, Dictionary] = {}
	for programa: int in PROGRAMAS:
		var pasta: String = PROGRAMAS[programa]["pasta"]
		var arte: Dictionary = _ler(programa)
		for movel: Dictionary in arte["moveis"]:
			var dados: Dictionary = { "nome": movel["nome"], "sprite": pasta % ("moveis/%s" % movel["sprite"]),
					"icone": pasta % ("icones/%s" % movel.get("icone", movel["id"])), "grande": true,
					"com_objeto": pasta % ("moveis/%s" % movel["sprite_com_objeto"]),
					"com_objeto_dx": arte.get("%s_dx" % movel["sprite_com_objeto"], 0.0),
					"encaixe": _vetor(movel["encaixe"]) }
			if movel.has("apresentador"):
				dados["apresentador"] = _vetor(movel["apresentador"])
			lista[PROGRAMAS[programa]["moveis"] + int(movel["marca"])] = dados
		var temas: Array = arte["temas"].keys()
		for tema: int in temas.size():
			for movel: Dictionary in arte["moveis"]:
				var nome: String = arte["temas"][temas[tema]]["objetos"][movel["id"]]
				var dados: Dictionary = { "sprite": pasta % ("objetos/%s" % nome), "icone": pasta % ("icones/%s" % nome),
						"grande": false, "em_cima": _vetor(movel["encaixe"]), "vapor": movel.get("vapor", false) }
				dados.merge(arte["objetos"][nome])
				lista[_id(programa, tema, movel)] = dados
	return lista


## O que cada tema do programa pede: marca -> objeto.
static func montagens(programa: int) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for tema: String in _ler(programa)["temas"]:
		lista.append(montagem(programa, tema))
	return lista


## O que um tema pede: marca -> objeto.
static func montagem(programa: int, tema: String) -> Dictionary[int, int]:
	var lista: Dictionary[int, int] = {}
	for movel: Dictionary in _ler(programa)["moveis"]:
		lista[int(movel["marca"])] = _id(programa, _ler(programa)["temas"].keys().find(tema), movel)
	return lista


## O id de um objeto pelo nome dele no arquivo, ou zero.
static func id_do_objeto(nome: String) -> int:
	for programa: int in PROGRAMAS:
		var temas: Array = _ler(programa)["temas"].values()
		for tema: int in temas.size():
			for movel: Dictionary in _ler(programa)["moveis"]:
				if temas[tema]["objetos"][movel["id"]] == nome:
					return _id(programa, tema, movel)
	return 0


## O objeto que ocupa o mesmo móvel no primeiro tema do programa. Os que não são de um tema, eles mesmos.
static func no_primeiro_tema(id: int) -> int:
	if programa_do_objeto(id) == 0:
		return id
	@warning_ignore("integer_division")
	return id / ENTRE_PROGRAMAS * ENTRE_PROGRAMAS + id % ENTRE_TEMAS


## O programa com móveis a que este objeto pertence, ou zero.
static func programa_do_objeto(id: int) -> int:
	for programa: int in PROGRAMAS:
		if id > PROGRAMAS[programa]["objetos"] and id < PROGRAMAS[programa]["objetos"] + ENTRE_PROGRAMAS:
			return programa
	return 0


## O que aparece no alto do cenário quando a montagem do tema deste objeto está completa.
static func enfeite(id: int) -> String:
	return _do_tema(id, "enfeite")


## O fundo do cenário completo, ou vazio se ele não muda.
static func painel(id: int) -> String:
	var nome: String = _do_tema(id, "painel")
	return nome.replace("/painel", "/estudio/painel")


static func _do_tema(id: int, o_que: String) -> String:
	var programa: int = programa_do_objeto(id)
	@warning_ignore("integer_division")
	var tema: Dictionary = _ler(programa)["temas"].values()[id % ENTRE_PROGRAMAS / ENTRE_TEMAS]
	return PROGRAMAS[programa]["pasta"] % tema[o_que] if tema.has(o_que) else ""


static func _id(programa: int, tema: int, movel: Dictionary) -> int:
	return PROGRAMAS[programa]["objetos"] + tema * ENTRE_TEMAS + int(movel["marca"])


static func _vetor(par: Array) -> Vector2:
	return Vector2(par[0], par[1])


static func _ler(programa: int) -> Dictionary:
	if not _dados.has(programa):
		var arte: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PROGRAMAS[programa]["arte"]))
		var complemento: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PROGRAMAS[programa]["complemento"]))
		for movel: Dictionary in arte["moveis"]:
			movel.merge(complemento["moveis"][movel["id"]])
		arte.merge(complemento)
		_dados[programa] = arte
	return _dados[programa]
