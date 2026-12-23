extends "res://visual/desenho.gd"
## A ficha de uma fase: nome, melhores estrelas e programas. Aparece na grade do topo, fora do ar.

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const LARGURA_DAS_ESTRELAS: float = 55.0
## Entre o que está escrito e a borda.
const MARGEM_DA_FICHA: float = 14.0


## A área, mais larga se o nome da fase não cabe nela.
func _area_da_ficha(area: Rect2, fase: int) -> Rect2:
	var falta: float = _largura(_titulo_da_ficha(fase), 2) + LARGURA_DAS_ESTRELAS + MARGEM_DA_FICHA * 2.0 - area.size.x
	return area.grow_individual(ceilf(falta / 2.0), 0.0, ceilf(falta / 2.0), 0.0) if falta > 0.0 else area


static func _titulo_da_ficha(fase: int) -> String:
	return "FASE %d: %s" % [fase, (Fases.todas[fase]["nome"] as String).to_upper()]


func _desenhar_ficha(area: Rect2, fase: int, estrelas: int, recado: String, cor_do_recado: Color = FRACO) -> void:
	var titulo: String = _titulo_da_ficha(fase)
	var y: float = area.position.y
	var x: float = roundf(area.get_center().x - (_largura(titulo, 2) + LARGURA_DAS_ESTRELAS) / 2.0)
	_letras(Vector2(x, y + 10), titulo, CONTORNO, 2)
	x += _largura(titulo, 2) + 15.0
	for i: int in Audiencia.MAXIMO_DE_ESTRELAS:
		_estrela(Vector2(x + i * 16.0, y + 17), 8.0, CONTORNO)
		_estrela(Vector2(x + i * 16.0, y + 17), 5.5, AMARELO if i < estrelas else BARRA_VAZIA)
	var programas: Array[int] = Fases.programas(fase).keys()
	programas.sort_custom(func(a: int, b: int) -> bool: return Fases.estudio_de(fase, a) < Fases.estudio_de(fase, b))
	var largura: float = -16.0
	for id: int in programas:
		largura += 40.0 + _largura(Programas.TODOS[id]["grade"])
	x = roundf(area.get_center().x - largura / 2.0)
	for id: int in programas:
		_desenhar_numero(Vector2(x, y + 34), 17, Fases.numero_do_estudio(fase, id))
		_letras(Vector2(x + 23, y + 39), Programas.TODOS[id]["grade"], CONTORNO)
		x += 40.0 + _largura(Programas.TODOS[id]["grade"])
	_letras(Vector2(_meio(area, recado), y + 61), recado, cor_do_recado)


func _desenhar_numero(lugar: Vector2, lado: int, estudio: int) -> void:
	_caixa(Rect2(lugar, Vector2(lado, lado)), Layout.cor_do_estudio(estudio))
	_letras(lugar + Vector2((lado - 6) / 2.0, (lado - 7) / 2.0).floor(), str(estudio), FUNDO)
