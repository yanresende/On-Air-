extends Node2D
## Os dois painéis ao lado do palco: o andamento do programa e o roteiro.
## Só desenha o que o turno deste jogador sabe.

const Turno: GDScript = preload("res://tv/turno.gd")
const Formas: GDScript = preload("res://visual/formas.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const ANDAMENTO: Rect2 = Rect2(48, 60, 204, 240)
const ROTEIRO: Rect2 = Rect2(1028, 60, 204, 240)
const FUNDO: Color = Color(0.08, 0.08, 0.12, 0.9)
const COR_DO_DIRETOR: Color = Color(1.0, 0.85, 0.3)
const FRACO: Color = Color(1, 1, 1, 0.65)

var _turno: Turno
var _tempo: float = 0.0
var _sou_diretor: bool = false


func mostrar(turno: Turno, tempo: float, meu_id: int) -> void:
	_turno = turno
	_tempo = tempo
	_sou_diretor = turno.diretor == meu_id
	queue_redraw()


func _draw() -> void:
	if _turno == null:
		return
	_desenhar_andamento()
	if _turno.bloco == 0:
		return
	draw_rect(ROTEIRO, FUNDO)
	if _sou_diretor:
		_desenhar_roteiro()
		_desenhar_proxima_marca()
	else:
		_texto(ROTEIRO, 30, "ROTEIRO", 20, FRACO)
		_texto(ROTEIRO, 90, "Só o diretor vê.\nPergunte a ele o\nque montar!", 20)


func _desenhar_andamento() -> void:
	draw_rect(ANDAMENTO, FUNDO)
	if _turno.fim == 0.0:
		_texto(ANDAMENTO, 100, "Esperando o\noutro jogador\npara começar", 20)
		return
	var falta: int = maxi(ceili(_turno.fim - _tempo), 0)
	@warning_ignore("integer_division")
	var relogio: String = "%d:%02d" % [falta / 60, falta % 60]
	if _turno.bloco == 0:
		_texto(ANDAMENTO, 60, "Fim do programa!", 20)
		_texto(ANDAMENTO, 100, "O próximo começa em", 16, FRACO)
		_texto(ANDAMENTO, 155, relogio, 44)
		return
	_texto(ANDAMENTO, 30, "BLOCO %d DE %d" % [_turno.bloco, _turno.total], 20, FRACO)
	_texto(ANDAMENTO, 90, relogio, 50)
	if _sou_diretor:
		draw_rect(Rect2(ANDAMENTO.position + Vector2(0, 130), Vector2(ANDAMENTO.size.x, 80)), COR_DO_DIRETOR)
		_texto(ANDAMENTO, 164, "VOCÊ É O\nDIRETOR", 24, Color(0.1, 0.1, 0.1))
	else:
		_texto(ANDAMENTO, 160, "O diretor é o\noutro jogador", 20)


func _desenhar_roteiro() -> void:
	draw_rect(ROTEIRO, COR_DO_DIRETOR, false, 3.0)
	if _turno.programa == Turno.NENHUM:
		return
	var programa: Dictionary = Programas.TODOS[_turno.programa]
	_texto(ROTEIRO, 26, programa["nome"], 22, COR_DO_DIRETOR)
	var y: float = 64.0
	for marca: int in _turno.roteiro:
		var objeto: Dictionary = DadosDosObjetos.TODOS[_turno.roteiro[marca]]
		var linha: Vector2 = ROTEIRO.position + Vector2(0, y)
		draw_string(ThemeDB.fallback_font, linha + Vector2(8, 9), str(marca), HORIZONTAL_ALIGNMENT_LEFT, -1, 24)
		draw_set_transform(linha + Vector2(56, 0), 0.0, Vector2.ONE * 0.6)
		Formas.desenhar(self, objeto["forma"], Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
		draw_string(ThemeDB.fallback_font, linha + Vector2(92, 6), objeto["nome"],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
		y += 50.0
	_texto(ROTEIRO, 212, "Figurino: %s" % Figurinos.TODOS[programa["figurino"]]["nome"], 16)
	_texto(ROTEIRO, 232, "Só você vê isto", 13, FRACO)


func _desenhar_proxima_marca() -> void:
	if _turno.proxima_marca == Turno.NENHUM:
		return
	var tamanho: Vector2 = Ajustes.QUADRO_DA_CAMERA
	var quadro: Rect2 = Rect2(DadosDoEstudio.MARCAS[_turno.proxima_marca] - tamanho / 2.0, tamanho).grow(-4.0)
	var direita: Vector2 = Vector2(quadro.end.x, quadro.position.y)
	var embaixo: Vector2 = Vector2(quadro.position.x, quadro.end.y)
	for lado: Array in [[quadro.position, direita], [direita, quadro.end], [quadro.end, embaixo], [embaixo, quadro.position]]:
		draw_dashed_line(lado[0], lado[1], COR_DO_DIRETOR, 4.0, 14.0)
	_texto(quadro, quadro.size.y - 10, "CÂMERA VEM AQUI", 18, COR_DO_DIRETOR)


func _texto(area: Rect2, y: float, texto: String, tamanho: int, cor: Color = Color.WHITE) -> void:
	draw_multiline_string(ThemeDB.fallback_font, area.position + Vector2(0, y), texto,
			HORIZONTAL_ALIGNMENT_CENTER, area.size.x, tamanho, -1, cor)
