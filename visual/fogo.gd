extends Node2D
## As tomadas, as chamas nelas e nos objetos, e a espuma de quem segura o extintor. Formas simples
## até a arte chegar. Só mostra: quem decide o fogo é o mundo do anfitrião.

const Fogo: GDScript = preload("res://base/sim/fogo.gd")
const CONTORNO: Color = Color("#2b1e34")
const TOMADA: Color = Color("#d6d0c8")
const CHAMA_FORA: Color = Color("#e8452c")
const CHAMA_MEIO: Color = Color("#ff9a2e")
const CHAMA_DENTRO: Color = Color("#ffe14d")
const ESPUMA: Color = Color(1, 1, 1, 0.85)
const TAMANHO_DA_TOMADA: Vector2 = Vector2(24, 16)
const ALCANCE_DA_ESPUMA: float = 48.0

var _fogo: Fogo = null
var _lugares: Dictionary[int, Vector2] = {}
## Jogador apagando -> [onde está, para onde olha].
var _apagando: Array[Array] = []
var _tempo: float = 0.0


func mostrar(fogo: Fogo, lugares: Dictionary[int, Vector2], apagando: Array[Array], tempo: float) -> void:
	_fogo = fogo
	_lugares = lugares
	_apagando = apagando
	_tempo = tempo
	visible = fogo != null
	queue_redraw()


func _draw() -> void:
	if _fogo == null:
		return
	for i: int in _fogo.focos.size():
		var area: Rect2 = Rect2(_fogo.focos[i] - TAMANHO_DA_TOMADA / 2.0, TAMANHO_DA_TOMADA)
		draw_rect(area, CONTORNO)
		draw_rect(area.grow(-1.0), TOMADA)
		draw_rect(Rect2(area.position + Vector2(6, 5), Vector2(3, 5)), CONTORNO)
		draw_rect(Rect2(area.position + Vector2(15, 5), Vector2(3, 5)), CONTORNO)
		if _fogo.acesos.has(i):
			_chama(_fogo.focos[i], i)
	for id: int in _fogo.em_chamas:
		if _lugares.has(id):
			_chama(_lugares[id] + Vector2(0, -6), id)
	for apagando: Array in _apagando:
		var de: Vector2 = apagando[0] + Vector2(0, -20)
		var rumo: Vector2 = apagando[1]
		for i: int in 6:
			var parte: float = fmod(_tempo * 3.0 + i / 6.0, 1.0)
			var lugar: Vector2 = de + rumo * ALCANCE_DA_ESPUMA * parte + rumo.orthogonal() * sin(i * 2.3) * 8.0 * parte
			draw_circle(lugar.round(), 3.0 + 4.0 * parte, ESPUMA)


## Três camadas que tremem, cada fogo num ritmo.
func _chama(base: Vector2, semente: int) -> void:
	var tremor: float = sin(_tempo * 14.0 + semente) * 2.0
	for camada: Array in [[CHAMA_FORA, 12.0, 26.0], [CHAMA_MEIO, 8.0, 18.0], [CHAMA_DENTRO, 4.0, 10.0]]:
		var largura: float = camada[1]
		var altura: float = camada[2] + tremor
		var pontos: PackedVector2Array = [base + Vector2(-largura, 0), base + Vector2(tremor * 0.5, -altura), base + Vector2(largura, 0)]
		draw_colored_polygon(pontos, camada[0])
