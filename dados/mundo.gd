extends RefCounted
## Lê o cenário do mapa de fases: os lugares em arte/final/cidade.json e o resto em arte/mundo/mundo.json.
## As ruas em que a van anda ficam em cidade.gd.

const ARQUIVO: String = "res://arte/mundo/mundo.json"
const LUGARES: String = "res://arte/final/cidade.json"
const PASTA: String = "res://arte/mundo/%s.png"
const SPRITES: String = "res://arte/mundo/sprites/%s.png"
const FINAIS: String = "res://arte/final/%s.png"
const CHAO: String = "res://arte/final/chao_cidade.png"
## Enquanto a fase do show está fechada, o palco fica apagado e a obra dela tem um guindaste.
const FASE_DO_SHOW: int = 4
const DA_OBRA_DO_SHOW: Dictionary[String, Vector2] = { "guindaste": Vector2(672, 432), "caixa": Vector2(548, 436) }

static var _dados: Dictionary = {}
static var _lugares: Dictionary = {}


static func ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	return _dados


static func lugares() -> Dictionary:
	if _lugares.is_empty():
		_lugares = JSON.parse_string(FileAccess.get_file_as_string(LUGARES))
	return _lugares


## O arquivo de um desenho da cidade.
static func desenho(nome: String) -> String:
	return FINAIS % nome if ResourceLoader.exists(FINAIS % nome) else SPRITES % nome


## Os objetos do cenário, sem as placas: { "sprite", "base" }. A base é o meio do pé.
static func objetos(show_aberto: bool) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for objeto: Dictionary in lugares()["objetos"] + lugares()["predios"]:
		var nome: String = objeto["sprite"]
		if nome == "palco_show_aceso" and not show_aberto:
			nome = "palco_show_apagado"
		lista.append({ "sprite": nome, "base": Vector2(objeto["x"], objeto["y"]) })
	if not show_aberto:
		for nome: String in DA_OBRA_DO_SHOW:
			lista.append({ "sprite": nome, "base": DA_OBRA_DO_SHOW[nome] })
	return lista


## Fase -> o pé da placa dela.
static func placas() -> Dictionary[int, Vector2]:
	var lista: Dictionary[int, Vector2] = {}
	for fase: String in lugares()["placas"]:
		lista[int(fase)] = Vector2(lugares()["placas"][fase]["x"], lugares()["placas"][fase]["y"])
	return lista


## O canto de cada estrela, a partir do canto da placa.
static func estrelas_na_placa() -> Array[Vector2]:
	var lugares: Array[Vector2] = []
	for x: float in ler()["estrelas_na_placa"]["x"]:
		lugares.append(Vector2(x, ler()["estrelas_na_placa"]["y"]))
	return lugares
