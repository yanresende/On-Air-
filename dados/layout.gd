extends RefCounted
## Lê as medidas, as cores e as posições de arte/layout.json.

const ARQUIVO: String = "res://arte/layout.json"
const SPRITES: String = "res://arte/sprites/%s.png"
## Os mapas com desafio próprio ficam em outro arquivo, e as plantas novas em um terceiro.
const ARQUIVO_DOS_MAPAS: String = "res://arte/mapas/mapas.json"
const ARQUIVO_DAS_PLANTAS: String = "res://arte/plantas/plantas.json"
## O que o jogo acrescenta a eles. Todo mapa que se joga está aqui.
const COMPLEMENTO_DOS_MAPAS: String = "res://dados/mapas.json"
const Producao: GDScript = preload("res://dados/producao.gd")
const SPRITES_DOS_MAPAS: String = "res://arte/mapas/sprites/%s.png"
const SPRITES_DAS_PLANTAS: String = "res://arte/plantas/sprites/%s.png"
const FUNDOS: String = "res://arte/mapas/fundos/%s_%s.png"
const FUNDO_DA_PLANTA: String = "res://arte/plantas/fundos/%s.png"
## Os mapas novos, até a arte deles chegar: as posições ficam todas em dados/mapas.json.
const FUNDO_PROVISORIO: String = "res://visual/provisorio/plantas/%s.png"
const SPRITES_PROVISORIOS: String = "res://visual/provisorio/plantas/sprites/%s.png"
## A base de um objeto encaixado fica um pouco abaixo do meio da marca.
const BASE_NA_MARCA: Vector2 = Vector2(0, 10)
## A moldura da câmera começa um pouco acima do palco, para caber quem está em pé.
const TOPO_DA_MOLDURA: float = -3.0

static var _dados: Dictionary = {}
static var _dos_mapas: Dictionary = {}
## Mapa -> tudo que os arquivos dizem dele.
static var _mapas: Dictionary[String, Dictionary] = {}


## Uma medida do estúdio que tem x e y, como "painel" e "palco".
static func tamanho(nome: String) -> Vector2:
	var par: Array = _ler()["modulo"][nome]
	return Vector2(par[0], par[1])


## Uma medida do estúdio que é um número só.
static func medida(nome: String) -> float:
	return _ler()["modulo"][nome]


## Onde fica cada marca, a partir do canto do palco. As marcas começam em 1.
static func marcas() -> Dictionary[int, Vector2]:
	var lugares: Dictionary[int, Vector2] = {}
	for x: float in _ler()["modulo"]["marcas_camera_x"]:
		lugares[lugares.size() + 1] = Vector2(x, medida("marca_camera_y"))
	return lugares


## Onde fica a base do objeto encaixado em cada marca, a partir do canto do estúdio.
static func bases_das_marcas() -> Dictionary[int, Vector2]:
	return _mover(marcas(), Vector2(0, medida("palco_y_no_modulo")) + BASE_NA_MARCA)


## O meio do que a câmera mostra em cada marca, a partir do canto do estúdio.
static func centros_da_moldura() -> Dictionary[int, Vector2]:
	var y: float = medida("palco_y_no_modulo") + TOPO_DA_MOLDURA + tamanho("moldura_ao_vivo").y / 2.0
	return _mover(marcas(), Vector2(0, y - medida("marca_camera_y")))


## Número do estúdio -> canto do painel de fundo dele.
static func estudios(fase: String) -> Dictionary[int, Vector2]:
	var lugares: Dictionary[int, Vector2] = {}
	for estudio: Dictionary in da_fase(fase)["estudios"]:
		lugares[int(estudio["numero"])] = Vector2(estudio["x"], estudio["y"])
	# Em ordem, para as telas da mesa do diretor.
	lugares.sort()
	return lugares


## Os mapas que se jogam.
static func mapas() -> Array[String]:
	da_fase("")
	return _mapas.keys()


## O que os arquivos dizem de um mapa. O complemento vale mais que a arte.
static func da_fase(fase: String) -> Dictionary:
	if _mapas.is_empty():
		var acrescimos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(COMPLEMENTO_DOS_MAPAS))["mapas"]
		var plantas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO_DAS_PLANTAS))["plantas"]
		for mapa: String in acrescimos:
			var dados: Dictionary = {}
			if acrescimos[mapa].get("planta_nova", false):
				dados = plantas.get(mapa, {}).duplicate()
			elif not (_ler()["fases"].has(mapa) or dos_mapas()["mapas"].has(mapa)):
				# Mapa que ainda não tem arte: tudo está no complemento.
				dados = {}
			else:
				dados = (_ler()["fases"][mapa] if _ler()["fases"].has(mapa) else dos_mapas()["mapas"][mapa]).duplicate()
			dados.merge(acrescimos[mapa], true)
			_mapas[mapa] = dados
	return _mapas.get(fase, {})


static func dos_mapas() -> Dictionary:
	if _dos_mapas.is_empty():
		_dos_mapas = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO_DOS_MAPAS))
		_dos_mapas.merge(JSON.parse_string(FileAccess.get_file_as_string(COMPLEMENTO_DOS_MAPAS)))
	return _dos_mapas


## Os dois momentos de um mapa com desafio, ou o chão de uma planta. Vazio nos de ladrilho.
static func fundos(fase: String) -> Array[String]:
	var lista: Array[String] = []
	if da_fase(fase).get("planta_nova", false):
		lista.append(FUNDO_DA_PLANTA % fase if ResourceLoader.exists(FUNDO_DA_PLANTA % fase) else FUNDO_PROVISORIO % fase)
		return lista
	for momento: String in da_fase(fase).get("momentos", []):
		lista.append(FUNDOS % [fase, momento])
	return lista


## Os móveis e os enfeites da fase: { "sprite", "arquivo", "base" }. A base é o meio do pé do móvel.
## "todos" inclui os que uma máquina substitui.
static func moveis(fase: String, todos: bool = false) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for grupo: Array in [["bastidor", SPRITES], ["enfeites", SPRITES_DOS_MAPAS], ["pecas", SPRITES_DAS_PLANTAS],
			["provisorios", SPRITES_PROVISORIOS]]:
		for movel: Dictionary in da_fase(fase).get(grupo[0], []):
			var base: Vector2 = Vector2(movel["x"], movel["y"])
			if not todos and (base in Producao.SEM_ENFEITES.get(fase, []) or (movel["sprite"] == "bastidor/bancada_conserto" and Producao.usa_a_bancada(fase, base))):
				continue
			lista.append({ "sprite": movel["sprite"], "arquivo": grupo[1] % movel["sprite"], "base": Vector2(movel["x"], movel["y"]) })
	return lista


static func largura_do_sprite(sprite: String) -> float:
	return _ler()["tamanhos"][sprite][0]


static func cor_do_estudio(numero: int) -> Color:
	return Color(_ler()["cores_estudio"][str(numero)])


## "parte" é "painel" ou "piso".
static func sprite_do_programa(arte: String, parte: String) -> String:
	return SPRITES % _ler()["programas"][arte][parte]


static func _mover(lugares: Dictionary[int, Vector2], quanto: Vector2) -> Dictionary[int, Vector2]:
	for id: int in lugares:
		lugares[id] += quanto
	return lugares


static func _ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	return _dados
