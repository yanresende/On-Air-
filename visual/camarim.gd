extends "res://visual/desenho.gd"
## Embaixo do camarim: o que o apresentador veste agora e o progresso da troca. Em cima, enquanto
## alguém está lá, as roupas da fase, com a escolhida em amarelo.

const Turno: GDScript = preload("res://tv/turno.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const COR: Color = Color("#ffd23f")
## Quanto o quadro das roupas fica acima da área, para não cobrir o espelho.
const ALTURA_DAS_ROUPAS: float = 46.0
const ROUPA: Vector2 = Vector2(34, 36)
const ESPACO_DA_SETA: float = 14.0

var _turno: Turno
var _tecla: String = ""
var _texturas: Dictionary[int, Texture2D] = {}


## "tecla" é a de usar de quem poderia usar o camarim agora, ou vazio se ninguém desta tela pode.
func mostrar(turno: Turno, tecla: String) -> void:
	_turno = turno
	_tecla = tecla
	queue_redraw()


func _draw() -> void:
	if _turno == null or not Figurinos.TODOS.has(_turno.figurino):
		return
	var area: Rect2 = Fases.mapa(_turno.escolha).camarim
	var progresso: float = _turno.progresso_do_camarim()
	if progresso > 0.0 or _tecla != "":
		_desenhar_roupas(area)
	# Embaixo da placa da zona só cabe uma coisa por vez.
	if progresso > 0.0:
		var barra: Rect2 = Rect2(area.get_center().x - 58.0, area.end.y + 10.0, 116, 12)
		draw_rect(barra, CONTORNO)
		draw_rect(Rect2(barra.position, Vector2(barra.size.x * progresso, barra.size.y)), COR)
		draw_rect(barra, Color.WHITE, false, 1.5)
	elif _tecla != "":
		var escolher: bool = Fases.figurinos(_turno.escolha).size() > 2
		_legenda(area.end.y + 20.0, ("Segure %s e escolha com os lados" if escolher else "Segure %s para trocar") % _tecla, 12, COR)
	else:
		_legenda(area.end.y + 20.0, "Vestindo: %s" % Figurinos.TODOS[_turno.figurino]["nome"], 13, Color.WHITE)


func _desenhar_roupas(area: Rect2) -> void:
	var roupas: Array[int] = Fases.figurinos(_turno.escolha)
	var escolhida: int = _turno.roupa_escolhida()
	var da_para_escolher: bool = roupas.size() > 2
	var tamanho: Vector2 = Vector2(roupas.size() * ROUPA.x + 2.0 * ESPACO_DA_SETA, ROUPA.y + 22.0)
	var quadro: Rect2 = Rect2((Vector2(area.get_center().x - tamanho.x / 2.0,
			area.position.y - ALTURA_DAS_ROUPAS - tamanho.y)).round(), tamanho)
	_caixa(quadro.grow(2.0), CONTORNO)
	_caixa(quadro, FUNDO)
	var titulo: String = (Figurinos.TODOS[escolhida]["nome"] as String).to_upper()
	_letras(Vector2(_meio(quadro, titulo), quadro.position.y + 5), titulo, CONTORNO)
	for i: int in roupas.size():
		var id: int = roupas[i]
		var cartao: Rect2 = Rect2(quadro.position + Vector2(ESPACO_DA_SETA + i * ROUPA.x, 17), ROUPA).grow(-1.0)
		_caixa(cartao, RUIM if id == escolhida else CARTAO_EM_ESPERA)
		_caixa(cartao.grow(-2.0), AMARELO if id == escolhida else CARTAO_EM_ESPERA)
		if not _texturas.has(id):
			_texturas[id] = load(Figurinos.TODOS[id]["sprite"])
		# A que já está vestida fica apagada: não há o que trocar.
		draw_texture_rect_region(_texturas[id], Rect2(cartao.position + Vector2(0, 2), Vector2(32, 31)), Rect2(0, 0, 32, 31),
				Color(1, 1, 1, 0.35) if id == _turno.figurino else Color.WHITE)
	if da_para_escolher:
		for lado: float in [-1.0, 1.0]:
			var ponta: Vector2 = Vector2(quadro.get_center().x + lado * (tamanho.x / 2.0 - 4.0), quadro.position.y + 17.0 + ROUPA.y / 2.0)
			draw_colored_polygon(PackedVector2Array([ponta, ponta + Vector2(-lado * 7.0, -6), ponta + Vector2(-lado * 7.0, 6)]), RUIM)


func _legenda(y: float, texto: String, tamanho: int, cor: Color) -> void:
	var lugar: Vector2 = Vector2(Fases.mapa(_turno.escolha).camarim.position.x - 20.0, y)
	var largura: float = Fases.mapa(_turno.escolha).camarim.size.x + 40.0
	draw_string_outline(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, 4, CONTORNO)
	draw_string(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)
