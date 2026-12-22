extends Node2D
## Os dois painéis ao lado do palco: o andamento do programa e o roteiro.
## Só desenha o que o turno deste jogador sabe.

const Turno: GDScript = preload("res://tv/turno.gd")
const Formas: GDScript = preload("res://visual/formas.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const ANDAMENTO: Rect2 = Rect2(36, 45, 153, 180)
const ROTEIRO: Rect2 = Rect2(771, 45, 153, 180)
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
		_texto(ROTEIRO, 22.5, "ROTEIRO", 15, FRACO)
		_texto(ROTEIRO, 67.5, "Só o diretor vê.\nPergunte a ele o\nque montar!", 15)


func _desenhar_andamento() -> void:
	draw_rect(ANDAMENTO, FUNDO)
	if _turno.bloco == 0:
		_texto(ANDAMENTO, 82.5, "Fora do ar", 16, FRACO)
		return
	var falta: int = maxi(ceili(_turno.fim - _tempo), 0)
	@warning_ignore("integer_division")
	var relogio: String = "%d:%02d" % [falta / 60, falta % 60]
	_texto(ANDAMENTO, 22.5, "BLOCO %d DE %d" % [_turno.bloco, _turno.total], 15, FRACO)
	_texto(ANDAMENTO, 67.5, relogio, 37)
	if _sou_diretor:
		draw_rect(Rect2(ANDAMENTO.position + Vector2(0, 97.5), Vector2(ANDAMENTO.size.x, 60)), COR_DO_DIRETOR)
		_texto(ANDAMENTO, 123, "VOCÊ É O\nDIRETOR", 18, Color(0.1, 0.1, 0.1))
	else:
		var quem: Dictionary = Cores.da_vaga(_turno.vaga_de(_turno.diretor))
		_texto(ANDAMENTO, 117, "O diretor é", 13, FRACO)
		_texto(ANDAMENTO, 142, quem["nome"], 21, quem["cor"])


func _desenhar_roteiro() -> void:
	draw_rect(ROTEIRO, COR_DO_DIRETOR, false, 2.25)
	if _turno.programa == Turno.NENHUM:
		return
	var programa: Dictionary = Programas.TODOS[_turno.programa]
	_texto(ROTEIRO, 19.5, programa["nome"], 16, COR_DO_DIRETOR)
	var y: float = 48.0
	for marca: int in _turno.roteiro:
		var objeto: Dictionary = DadosDosObjetos.TODOS[_turno.roteiro[marca]]
		var linha: Vector2 = ROTEIRO.position + Vector2(0, y)
		draw_string(ThemeDB.fallback_font, linha + Vector2(6, 6.75), str(marca), HORIZONTAL_ALIGNMENT_LEFT, -1, 18)
		draw_set_transform(linha + Vector2(42, 0), 0.0, Vector2.ONE * 0.6)
		Formas.desenhar(self, objeto["forma"], Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
		draw_string(ThemeDB.fallback_font, linha + Vector2(69, 4.5), objeto["nome"],
				HORIZONTAL_ALIGNMENT_LEFT, -1, 10)
		y += 37.5
	_texto(ROTEIRO, 159, "Figurino: %s" % Figurinos.TODOS[programa["figurino"]]["nome"], 12)
	_texto(ROTEIRO, 174, "Só você vê isto", 10, FRACO)


func _desenhar_proxima_marca() -> void:
	if _turno.proxima_marca == Turno.NENHUM:
		return
	var tamanho: Vector2 = Ajustes.QUADRO_DA_CAMERA
	var quadro: Rect2 = Rect2(DadosDoEstudio.MARCAS[_turno.proxima_marca] - tamanho / 2.0, tamanho).grow(-3.0)
	var direita: Vector2 = Vector2(quadro.end.x, quadro.position.y)
	var embaixo: Vector2 = Vector2(quadro.position.x, quadro.end.y)
	for lado: Array in [[quadro.position, direita], [direita, quadro.end], [quadro.end, embaixo], [embaixo, quadro.position]]:
		draw_dashed_line(lado[0], lado[1], COR_DO_DIRETOR, 3.0, 10.5)
	_texto(quadro, quadro.size.y - 7.5, "CÂMERA VEM AQUI", 13, COR_DO_DIRETOR)


func _texto(area: Rect2, y: float, texto: String, tamanho: int, cor: Color = Color.WHITE) -> void:
	draw_multiline_string(ThemeDB.fallback_font, area.position + Vector2(0, y), texto,
			HORIZONTAL_ALIGNMENT_CENTER, area.size.x, tamanho, -1, cor)
