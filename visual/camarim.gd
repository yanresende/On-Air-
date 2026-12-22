extends Node2D
## Embaixo do camarim: o que o apresentador veste agora e o progresso da troca.

const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const COR: Color = Color("#ffd23f")
const CONTORNO: Color = Color("#2b1e34")

var _turno: Turno
var _perto: bool = false


## "perto" é se o jogador desta tela poderia usar o camarim agora.
func mostrar(turno: Turno, perto: bool) -> void:
	_turno = turno
	_perto = perto
	queue_redraw()


func _draw() -> void:
	if _turno == null or not Figurinos.TODOS.has(_turno.figurino):
		return
	var area: Rect2 = Fases.mapa(_turno.escolha).camarim
	var progresso: float = _turno.progresso_do_camarim()
	_texto(area.end.y + 8.0, "Vestindo: %s" % Figurinos.TODOS[_turno.figurino]["nome"], 13, Color.WHITE)
	if progresso > 0.0:
		var barra: Rect2 = Rect2(area.get_center().x - 58.0, area.end.y + 14.0, 116, 12)
		draw_rect(barra, CONTORNO)
		draw_rect(Rect2(barra.position, Vector2(barra.size.x * progresso, barra.size.y)), COR)
		draw_rect(barra, Color.WHITE, false, 1.5)
	elif _perto:
		_texto(area.end.y + 23.0, "Segure %s para trocar" % Comandos.nome(&"usar"), 12, COR)


func _texto(y: float, texto: String, tamanho: int, cor: Color) -> void:
	var lugar: Vector2 = Vector2(Fases.mapa(_turno.escolha).camarim.position.x, y)
	var largura: float = Fases.mapa(_turno.escolha).camarim.size.x
	draw_string_outline(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, 4, CONTORNO)
	draw_string(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)
