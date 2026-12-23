extends Node2D
## A nevasca: flocos por toda a tela e uma névoa que só deixa ver em volta de quem joga aqui.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const TELA: Vector2 = Vector2(960, 540)
const NEVOA: Color = Color("#dfeef9")
const FLOCO: Color = Color("#ffffff")
## Quanto a névoa esconde, e quanto ela já aparece no aviso.
const FORCA: float = 0.86
const FORCA_NO_AVISO: float = 0.25
const SEGUNDOS_PARA_FECHAR: float = 0.8
const FLOCOS: int = 110
const VENTO: Vector2 = Vector2(420, 210)
const RISCO: Vector2 = Vector2(8, 4)
## O meio do corpo, a partir dos pés.
const DOS_PES: Vector2 = Vector2(0, -16)

var _forca: float = 0.0
var _tempo: float = 0.0
var _flocos: Node2D = Node2D.new()


func _ready() -> void:
	add_child(_flocos)
	_flocos.draw.connect(_desenhar_flocos)
	hide()


## "centros" é onde estão os pés de quem joga nesta tela. Sem nevasca no mapa, "passagem" é null.
func mostrar(passagem: Passagem, tempo: float, centros: Array[Vector2], raio: float) -> void:
	_forca = forca(passagem, tempo)
	visible = _forca > 0.0
	if not visible:
		return
	_tempo = tempo
	var meios: PackedVector2Array = []
	for lugar: Vector2 in centros:
		meios.append((lugar + DOS_PES).round())
	var nevoa: ShaderMaterial = material
	nevoa.set_shader_parameter("quantos", meios.size())
	meios.resize(4)
	nevoa.set_shader_parameter("centros", meios)
	nevoa.set_shader_parameter("raio", raio)
	nevoa.set_shader_parameter("forca", _forca * FORCA)
	_flocos.queue_redraw()


## De 0 a 1. Cresce um pouco no aviso, fecha depressa e some no começo da calma.
static func forca(passagem: Passagem, tempo: float) -> float:
	if passagem == null or passagem.muda_em <= 0.0:
		return 0.0
	var passou: float = passagem.segundos[passagem.estado] - (passagem.muda_em - tempo)
	match passagem.estado:
		Passagem.Estado.AVISANDO:
			return FORCA_NO_AVISO * clampf(passou / passagem.segundos[passagem.estado], 0.0, 1.0)
		Passagem.Estado.FECHADA:
			return lerpf(FORCA_NO_AVISO, 1.0, clampf(passou / SEGUNDOS_PARA_FECHAR, 0.0, 1.0))
	if passagem.voltas == 0:
		return 0.0
	return 1.0 - clampf(passou / SEGUNDOS_PARA_FECHAR, 0.0, 1.0)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, TELA), NEVOA)


func _desenhar_flocos() -> void:
	for i: int in roundi(FLOCOS * _forca):
		# Cada um tem um começo e uma pressa próprios, sempre os mesmos.
		var comeco: Vector2 = Vector2(fmod(i * 173.0, TELA.x), fmod(i * 97.0, TELA.y))
		var onde: Vector2 = (comeco + VENTO * _tempo * (0.8 + i % 5 * 0.1)).posmodv(TELA).round()
		_flocos.draw_line(onde, onde + RISCO * (0.5 + i % 3 * 0.5), FLOCO, 1.0)
