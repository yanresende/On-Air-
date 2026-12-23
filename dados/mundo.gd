extends RefCounted
## Lê o cenário do mapa de fases em arte/mundo/mundo.json. As ruas em que a van anda ficam em cidade.gd.

const ARQUIVO: String = "res://arte/mundo/mundo.json"
const PASTA: String = "res://arte/mundo/%s.png"
const SPRITES: String = "res://arte/mundo/sprites/%s.png"
## A última que a arte da cidade traz.
const ULTIMA_FASE: int = 4
## As outras têm rua e placa provisórias, até a arte da cidade ter lugar para elas. "rua" é o canto do
## desenho, "placa" é o pé dela, e os enfeites da arte dentro de "limpa" somem.
const PROVISORIAS: Dictionary[int, Dictionary] = {
	5: { "rua": Vector2(710, 432), "limpa": Rect2(690, 440, 130, 70), "placa": Vector2(790, 512) },
	6: { "rua": Vector2(667, 211), "limpa": Rect2(690, 214, 245, 76), "placa": Vector2(885, 208) },
	7: { "rua": Vector2(50, 211), "limpa": Rect2(40, 211, 150, 74), "placa": Vector2(82, 208) },
	8: { "rua": Vector2(397, 85), "limpa": Rect2(380, 85, 95, 120), "placa": Vector2(477, 128) },
	9: { "rua": Vector2(817, 85), "limpa": Rect2(770, 80, 110, 132), "placa": Vector2(790, 128) },
	10: { "rua": Vector2(475, 255), "limpa": Rect2(455, 262, 130, 122), "placa": Vector2(554, 352) },
	11: { "rua": Vector2(225, 432), "limpa": Rect2(165, 425, 115, 90), "placa": Vector2(200, 500) },
}
const RUA_PROVISORIA: String = "res://visual/provisorio/rua_da_fase_%d.png"
const PLACA_PROVISORIA: String = "res://visual/provisorio/placa_fase_%d.png"

static var _dados: Dictionary = {}


static func ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	return _dados


static func chao(liberada: bool) -> String:
	return PASTA % _estado(liberada)["chao"]


## Os objetos do cenário: { "sprite", "base" }. A base é o meio do pé.
static func objetos(liberada: bool) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for objeto: Dictionary in _estado(liberada)["objetos"]:
		lista.append({ "sprite": objeto["sprite"], "base": Vector2(objeto["x"], objeto["y"]) })
	return lista


## O canto de cada estrela, a partir do canto da placa.
static func estrelas_na_placa() -> Array[Vector2]:
	var lugares: Array[Vector2] = []
	for x: float in ler()["estrelas_na_placa"]["x"]:
		lugares.append(Vector2(x, ler()["estrelas_na_placa"]["y"]))
	return lugares


static func _estado(liberada: bool) -> Dictionary:
	return ler()["estados"]["fase4_liberada" if liberada else "fase4_bloqueada"]
