extends Node2D
## O manequim do camarim: o que o apresentador veste agora e o progresso da troca.

const Turno: GDScript = preload("res://tv/turno.gd")
const Formas: GDScript = preload("res://visual/formas.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const COR: Color = Color(1.0, 0.85, 0.3)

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
	var area: Rect2 = DadosDoEstudio.CAMARIM
	var atual: Dictionary = Figurinos.TODOS[_turno.figurino]
	Formas.apresentador(self, area.position + Vector2(36, 69), atual["forma"])
	_texto(area.position + Vector2(67.5, 45), "Vestindo:", 11, Color(1, 1, 1, 0.65))
	_texto(area.position + Vector2(67.5, 63), atual["nome"], 16, Color.WHITE)
	var progresso: float = _turno.progresso_do_camarim()
	if progresso > 0.0:
		var barra: Rect2 = Rect2(area.position + Vector2(67.5, 76.5), Vector2(116.25, 13.5))
		draw_rect(barra, Color(0.08, 0.08, 0.12))
		draw_rect(Rect2(barra.position, Vector2(barra.size.x * progresso, barra.size.y)), COR)
		draw_rect(barra, Color.WHITE, false, 1.5)
	elif _perto:
		_texto(area.position + Vector2(67.5, 87), "Segure F para trocar", 11, COR)


func _texto(lugar: Vector2, texto: String, tamanho: int, cor: Color) -> void:
	draw_string(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
