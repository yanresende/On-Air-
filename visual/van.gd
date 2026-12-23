extends "res://visual/desenho.gd"
## A van na cidade, em formas simples até a etapa 2 do visual novo. No teto, a cor de quem está dentro.
## A posição do nó é a base dela, para entrar na ordem de profundidade dos objetos.

const Turno: GDScript = preload("res://tv/turno.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const BASE: Vector2 = Vector2(0, 13)

var _vagas: Array[int] = []
var _angulo: float = 0.0


func mostrar(lugar: Vector2, direcao: Vector2, vagas: Array[int]) -> void:
	position = lugar + BASE
	_angulo = snappedf(direcao.angle(), PI / 4.0)
	_vagas = vagas
	queue_redraw()


func _draw() -> void:
	draw_set_transform(-BASE, _angulo)
	draw_rect(Rect2(-22, -13, 44, 26), CONTORNO)
	draw_rect(Rect2(-20, -11, 40, 22), FUNDO)
	draw_rect(Rect2(-20, -2, 30, 4), RUIM)
	draw_rect(Rect2(11, -9, 6, 18), Color("#5a7fb8"))
	draw_circle(Vector2(-13, 0), 6.0, CONTORNO)
	draw_circle(Vector2(-13, 0), 4.0, BARRA_VAZIA)
	for vaga: int in _vagas.size():
		if _vagas[vaga] != Turno.NENHUM:
			var lugar: Vector2 = Vector2(-3 + floorf(vaga / 2.0) * 8.0, -6.5 if vaga % 2 == 0 else 6.5)
			draw_circle(lugar, 3.5, CONTORNO)
			draw_circle(lugar, 2.5, Cores.da_vaga(vaga)["cor"])
