extends RefCounted
## Os móveis e os objetos da cozinha, lidos de arte/cozinha/cozinha.json. Cada marca recebe um móvel
## fixo, e cada móvel recebe um objeto, que depende do tema.
## Os móveis têm os ids 1, 2 e 3. Os objetos do primeiro tema são 201, 202 e 203; os do segundo, 211...

const ARQUIVO: String = "res://arte/cozinha/cozinha.json"
## O que o jogo acrescenta a ele.
const COMPLEMENTO: String = "res://dados/cozinha.json"
const PASTA: String = "res://arte/cozinha/%s.png"
const PRIMEIRO_OBJETO: int = 200
const ENTRE_TEMAS: int = 10

static var _dados: Dictionary = {}


## No formato de objetos.gd, com mais alguns campos:
## - "com_objeto" e "com_objeto_dx", nos móveis: o sprite quando há um objeto em cima, e quanto ele anda para o lado.
## - "apresentador", nos móveis: onde ele fica, a partir da base. Sem isso, ao lado.
## - "em_cima", nos objetos: de onde a base do móvel está até a do objeto.
static func todos() -> Dictionary[int, Dictionary]:
	var lista: Dictionary[int, Dictionary] = {}
	for movel: Dictionary in _ler()["moveis"]:
		var dados: Dictionary = { "nome": movel["nome"], "sprite": PASTA % ("moveis/%s" % movel["sprite"]),
				"icone": PASTA % ("icones/%s" % movel["id"]), "grande": true,
				"com_objeto": PASTA % ("moveis/%s" % movel["sprite_com_objeto"]),
				"com_objeto_dx": _ler().get("%s_dx" % movel["sprite_com_objeto"], 0.0) }
		if movel.has("apresentador"):
			dados["apresentador"] = _vetor(movel["apresentador"])
		lista[int(movel["marca"])] = dados
	var temas: Array = _ler()["temas"].keys()
	for tema: int in temas.size():
		var do_tema: Dictionary = _ler()["temas"][temas[tema]]["objetos"]
		for movel: Dictionary in _ler()["moveis"]:
			var nome: String = do_tema[movel["id"]]
			var dados: Dictionary = { "sprite": PASTA % ("objetos/%s" % nome), "icone": PASTA % ("icones/%s" % nome),
					"grande": false, "em_cima": _vetor(movel["encaixe"]), "vapor": movel.get("vapor", false) }
			dados.merge(_ler()["objetos"][nome])
			lista[PRIMEIRO_OBJETO + tema * ENTRE_TEMAS + int(movel["marca"])] = dados
	return lista


## O que cada tema pede: marca -> objeto. O primeiro é o das fases que não sorteiam.
static func montagens() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for tema: int in _ler()["temas"].size():
		var montagem: Dictionary[int, int] = {}
		for movel: Dictionary in _ler()["moveis"]:
			var marca: int = int(movel["marca"])
			montagem[marca] = PRIMEIRO_OBJETO + tema * ENTRE_TEMAS + marca
		lista.append(montagem)
	return lista


## O id de um objeto pelo nome dele no arquivo, ou zero.
static func id_do_objeto(nome: String) -> int:
	var temas: Array = _ler()["temas"].values()
	for tema: int in temas.size():
		for movel: Dictionary in _ler()["moveis"]:
			if temas[tema]["objetos"][movel["id"]] == nome:
				return PRIMEIRO_OBJETO + tema * ENTRE_TEMAS + int(movel["marca"])
	return 0


static func tema_do_objeto(id: int) -> int:
	@warning_ignore("integer_division")
	return (id - PRIMEIRO_OBJETO) / ENTRE_TEMAS


## O que aparece no alto do cenário quando a montagem deste tema está completa.
static func enfeite(tema: int) -> String:
	return PASTA % _ler()["temas"].values()[tema]["enfeite"]


static func _vetor(par: Array) -> Vector2:
	return Vector2(par[0], par[1])


static func _ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
		var complemento: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(COMPLEMENTO))
		for movel: Dictionary in _dados["moveis"]:
			movel.merge(complemento["moveis"][movel["id"]])
		_dados.merge(complemento)
	return _dados
