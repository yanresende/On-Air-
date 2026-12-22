extends RefCounted
## Lê as medidas e as cores de arte/layout.json.

const ARQUIVO: String = "res://arte/layout.json"
const SPRITES: String = "res://arte/sprites/%s.png"

static var _dados: Dictionary = {}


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


static func cor_do_estudio(numero: int) -> Color:
	return Color(_ler()["cores_estudio"][str(numero)])


## "parte" é "painel" ou "piso".
static func sprite_do_programa(arte: String, parte: String) -> String:
	return SPRITES % _ler()["programas"][arte][parte]


static func _ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	return _dados
