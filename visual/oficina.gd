extends Node2D
## As barras de conserto e de montagem da oficina, a mira do arremesso e o resultado do conserto.

const Desenho: GDScript = preload("res://visual/desenho.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const VERDE: Color = Color(0.3, 0.85, 0.4)
const VERMELHO: Color = Color(1.0, 0.45, 0.4)
const AMARELO: Color = Color(1.0, 0.85, 0.3)
const SEGUNDOS_DO_RESULTADO: float = 1.4

var predio: DadosDoEstudio
## Onde ficam a barra e o texto, se não for a oficina do mapa: no chefão, embaixo do balcão.
var lugar_do_conserto: Rect2 = Rect2()
## Progresso de 0 a 1, ou negativo se ninguém está consertando.
var _progresso: float = -1.0
## Quanto da montagem está feito, de 0 a 1, ou negativo.
var _montagem: float = -1.0
var _dica: String = ""
## De onde -> para onde, a partir dali, cada jogador desta tela mira.
var _miras: Dictionary[Vector2, Vector2] = {}
var _resultado: String = ""
var _cor_do_resultado: Color = VERDE
var _falta_do_resultado: float = 0.0


func mostrar(progresso: float, montagem: float, dica: String, miras: Dictionary[Vector2, Vector2], delta: float) -> void:
	_progresso = progresso
	_montagem = montagem
	_dica = dica
	_miras = miras
	_falta_do_resultado = maxf(_falta_do_resultado - delta, 0.0)
	queue_redraw()


func mostrar_resultado(certo: bool, passou: bool) -> void:
	_resultado = "Consertado!" if certo else ("Passou! Quebrou de novo" if passou else "Cedo demais!")
	_cor_do_resultado = VERDE if certo else VERMELHO
	_falta_do_resultado = SEGUNDOS_DO_RESULTADO


func _area() -> Rect2:
	return lugar_do_conserto if lugar_do_conserto.has_area() else predio.oficina


func _draw() -> void:
	var area: Rect2 = _area()
	if _progresso >= 0.0:
		var barra: Rect2 = Rect2(Vector2(area.position.x, area.end.y + 18.0), Vector2(area.size.x, 13))
		var zona: Vector2 = Ajustes.ZONA_DO_CONSERTO
		draw_rect(barra, Color(0.08, 0.08, 0.12))
		draw_rect(Rect2(barra.position + Vector2(barra.size.x * zona.x, 0),
				Vector2(barra.size.x * (zona.y - zona.x), barra.size.y)), VERDE)
		draw_rect(barra, Color.WHITE, false, 1.5)
		var x: float = barra.position.x + barra.size.x * _progresso
		draw_line(Vector2(x, barra.position.y - 4.5), Vector2(x, barra.end.y + 4.5), Color.WHITE, 3.75)
	elif _montagem >= 0.0:
		var feito: Rect2 = Rect2(Vector2(area.position.x, area.end.y + 18.0), Vector2(area.size.x, 13))
		draw_rect(feito, Color(0.08, 0.08, 0.12))
		draw_rect(Rect2(feito.position, Vector2(feito.size.x * _montagem, feito.size.y)), AMARELO)
		draw_rect(feito, Color.WHITE, false, 1.5)
	if _falta_do_resultado > 0.0:
		_texto(_resultado, _cor_do_resultado, Desenho.FONTE)
	elif _dica != "":
		_texto(_dica, AMARELO, Desenho.FONTE_PEQUENA)
	for de: Vector2 in _miras:
		draw_dashed_line(de, de + _miras[de], AMARELO, 3.0, 9.0)
		draw_arc(de + _miras[de], 15, 0.0, TAU, 32, AMARELO, 3.0)


func _texto(texto: String, cor: Color, fonte: Font) -> void:
	Desenho.escrever(self, Vector2(_area().get_center().x, _area().end.y + 17.0), texto, cor, 1, fonte)
