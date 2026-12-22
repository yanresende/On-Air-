extends Node2D
## O painel provisório no topo: andamento, audiência e roteiro. No palco, a próxima parada da
## câmera. Só desenha o que o turno deste jogador sabe.

const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const AREA: Rect2 = Rect2(314, 0, 332, 76)
const BARRA: Rect2 = Rect2(322, 26, 316, 16)
const FUNDO: Color = Color("#fffaf0")
const CONTORNO: Color = Color("#2b1e34")
const FRACO: Color = Color("#7a6a80")
const COR_DO_DIRETOR: Color = Color("#ffd23f")
const BOM: Color = Color("#5fae4e")
const MEDIO: Color = Color("#ff9d3c")
const RUIM: Color = Color("#e8323c")

var _turno: Turno
var _tempo: float = 0.0
var _sou_diretor: bool = false
## Alcança o valor aos poucos. A diferença, ao cair, aparece em vermelho na barra.
var _valor_mostrado: float = 0.0


func mostrar(turno: Turno, tempo: float, meu_id: int, delta: float) -> void:
	_turno = turno
	_tempo = tempo
	_sou_diretor = turno.diretor == meu_id
	_valor_mostrado = lerpf(_valor_mostrado, turno.audiencia, minf(4.0 * delta, 1.0))
	queue_redraw()


func _draw() -> void:
	if _turno == null:
		return
	draw_rect(AREA.grow_individual(2, 0, 2, 2), CONTORNO)
	draw_rect(AREA, FUNDO)
	if _turno.bloco == 0:
		_texto(44, "Fora do ar", 18, FRACO)
		return
	_desenhar_andamento()
	_desenhar_barra()
	if _sou_diretor:
		_desenhar_roteiro()
		_desenhar_proxima_marca()
	else:
		_desenhar_programas()


func _desenhar_andamento() -> void:
	var falta: int = maxi(ceili(_turno.fim - _tempo), 0)
	@warning_ignore("integer_division")
	var relogio: String = "%d:%02d" % [falta / 60, falta % 60]
	_texto(19, "Bloco %d de %d" % [_turno.bloco, _turno.total], 12, FRACO, HORIZONTAL_ALIGNMENT_LEFT)
	_texto(21, relogio, 20, RUIM if falta <= 10 else CONTORNO)
	if _sou_diretor:
		draw_rect(Rect2(AREA.end.x - 116, 4, 110, 19), COR_DO_DIRETOR)
		_texto(18, "Você é o diretor", 12, CONTORNO, HORIZONTAL_ALIGNMENT_RIGHT)
	else:
		var quem: Dictionary = Cores.da_vaga(_turno.vaga_de(_turno.diretor))
		draw_rect(Rect2(AREA.end.x - 116, 4, 110, 19), CONTORNO)
		_texto(18, "Diretor: %s" % quem["nome"], 12, quem["cor"], HORIZONTAL_ALIGNMENT_RIGHT)


func _desenhar_barra() -> void:
	var valor: float = _turno.audiencia
	draw_rect(BARRA.grow(1.0), CONTORNO)
	draw_rect(_pedaco(maxf(valor, _valor_mostrado)), RUIM.lightened(0.4) if _valor_mostrado > valor else BOM.lightened(0.4))
	draw_rect(_pedaco(minf(valor, _valor_mostrado)), RUIM if valor < 25.0 else (MEDIO if valor < 50.0 else BOM))
	draw_string_outline(ThemeDB.fallback_font, Vector2(BARRA.position.x, 39), "Audiência  %d" % ceili(valor),
			HORIZONTAL_ALIGNMENT_CENTER, BARRA.size.x, 13, 4, CONTORNO)
	draw_string(ThemeDB.fallback_font, Vector2(BARRA.position.x, 39), "Audiência  %d" % ceili(valor),
			HORIZONTAL_ALIGNMENT_CENTER, BARRA.size.x, 13, Color.WHITE)


func _pedaco(valor: float) -> Rect2:
	return Rect2(BARRA.position, Vector2(BARRA.size.x * valor / Audiencia.MAXIMO, BARRA.size.y))


## Uma linha para o que está no ar e outra para o que vem depois.
func _desenhar_roteiro() -> void:
	_texto(56, "No ar: %s" % _pedido(_turno.programa), 10, CONTORNO)
	_texto(70, "A seguir: %s" % _pedido(_turno.proximo_programa), 10, CONTORNO)


func _pedido(id: int) -> String:
	if not Programas.TODOS.has(id):
		return "fim da partida"
	var partes: PackedStringArray = []
	for marca: int in _turno.roteiro:
		if DadosDoEstudio.estudio_da_marca(marca) == Programas.estudio_de(id):
			partes.append("%d %s" % [DadosDoEstudio.numero_da_marca(marca),
					DadosDosObjetos.TODOS[_turno.roteiro[marca]]["nome"]])
	return "%s  (%s)" % ["  ".join(partes), Figurinos.TODOS[Programas.TODOS[id]["figurino"]]["nome"]]


func _desenhar_programas() -> void:
	var texto: String = "No ar: %s" % _nome(_turno.programa)
	if _turno.proximo_programa != Turno.NENHUM:
		texto += "    A seguir: %s" % _nome(_turno.proximo_programa)
	_texto(56, texto, 12, CONTORNO)
	_texto(70, "Só o diretor sabe o que montar. Pergunte!", 11, FRACO)


func _nome(id: int) -> String:
	return Programas.TODOS[id]["nome"] if Programas.TODOS.has(id) else ""


func _desenhar_proxima_marca() -> void:
	if _turno.proxima_marca == Turno.NENHUM:
		return
	var tamanho: Vector2 = Ajustes.QUADRO_DA_CAMERA
	var quadro: Rect2 = Rect2(DadosDoEstudio.quadros[_turno.proxima_marca] - tamanho / 2.0, tamanho).grow(-3.0)
	var direita: Vector2 = Vector2(quadro.end.x, quadro.position.y)
	var embaixo: Vector2 = Vector2(quadro.position.x, quadro.end.y)
	for lado: Array in [[quadro.position, direita], [direita, quadro.end], [quadro.end, embaixo], [embaixo, quadro.position]]:
		draw_dashed_line(lado[0], lado[1], COR_DO_DIRETOR, 2.0, 8.0)
	var lugar: Vector2 = embaixo + Vector2(-10, 26)
	draw_string_outline(ThemeDB.fallback_font, lugar, "A câmera vem aqui", HORIZONTAL_ALIGNMENT_CENTER, quadro.size.x + 20.0, 11, 4, CONTORNO)
	draw_string(ThemeDB.fallback_font, lugar, "A câmera vem aqui", HORIZONTAL_ALIGNMENT_CENTER, quadro.size.x + 20.0, 11, COR_DO_DIRETOR)


func _texto(y: float, texto: String, tamanho: int, cor: Color,
		lado: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(AREA.position.x + 10, y), texto, lado, AREA.size.x - 20, tamanho, cor)
