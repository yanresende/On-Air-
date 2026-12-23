extends Node2D
## Os objetos: no chão, no ar ou acima de quem os carrega. Os quebrados têm uma rachadura provisória.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Dados: GDScript = preload("res://dados/objetos.gd")
## Onde fica a base do objeto na mão, a partir dos pés de quem carrega.
const NA_MAO: Vector2 = Vector2(0, -40)
const ALTURA_DO_VOO: float = 52.0
## Um objeto solto que aparece mais longe que isto foi levado ao depósito: a tela mostra o caminho.
const SALTO: float = 60.0
const SEGUNDOS_DO_SALTO: float = 0.7
const CONTORNO: Color = Color("#2b1e34")
const SOMBRA: Color = Color(0.17, 0.12, 0.2, 0.35)
const COR_DO_QUEBRADO: Color = Color(0.72, 0.66, 0.72)

var _objetos: Dictionary[int, Mundo.Objeto] = {}
## O que cada jogador desta tela pegaria agora.
var _destaques: Array[int] = []
## Objeto -> quanto o desenho sobe em relação ao lugar dele.
var _alturas: Dictionary[int, float] = {}
## Objeto -> onde estava solto na última vez, para notar quem mudou de lugar sozinho.
var _soltos: Dictionary[int, Vector2] = {}
## Objeto -> [de onde saiu, há quantos segundos].
var _saltos: Dictionary[int, Array] = {}
var _receitas: Dictionary[int, Array] = Dados.receitas()
var _nos: Dictionary[int, Node2D] = {}
var _texturas: Dictionary[int, Texture2D] = {}

## Por cima de tudo, para o nome não ficar atrás de nada.
@onready var _nome: Node2D = $Nome


func _ready() -> void:
	for id: int in Dados.TODOS:
		_texturas[id] = load(Dados.TODOS[id]["sprite"])
		_nos[id] = Node2D.new()
		_nos[id].draw.connect(_desenhar.bind(id))
		add_child(_nos[id])
	_nome.draw.connect(_desenhar_nome)


## "destaques" são os objetos que os jogadores desta tela pegariam agora: ganham uma moldura e o nome.
func mostrar(objetos: Dictionary[int, Mundo.Objeto], jogadores: Dictionary[int, Vector2], destaques: Array[int], delta: float) -> void:
	_objetos = objetos
	_destaques = destaques
	for id: int in _objetos:
		var objeto: Mundo.Objeto = _objetos[id]
		var lugar: Vector2 = objeto.posicao
		_alturas[id] = 0.0
		if objeto.guardado:
			_soltos.erase(id)
			_saltos.erase(id)
			continue
		if objeto.voo != null:
			_alturas[id] = roundf(sin(objeto.voo.parte() * PI) * ALTURA_DO_VOO + 15.0)
		elif jogadores.has(objeto.dono):
			# Um pouco à frente, para aparecer por cima de quem carrega.
			lugar = jogadores[objeto.dono].round() + Vector2(0, 0.1)
			_alturas[id] = -NA_MAO.y
		else:
			lugar = _no_caminho(id, lugar, delta).round()
		if objeto.voo != null or objeto.dono != Mundo.NENHUM:
			_soltos.erase(id)
			_saltos.erase(id)
		_nos[id].position = lugar
		_nos[id].queue_redraw()
	for id: int in _nos:
		_nos[id].visible = _objetos.has(id) and not _objetos[id].guardado
	for id: int in _receitas:
		if _soltos.has(id):
			# Se ele for desmontado, as peças saem de onde ele estava.
			for peca: int in _receitas[id]:
				_soltos[peca] = _soltos[id]
	_nome.queue_redraw()


## Onde desenhar um objeto solto: no lugar dele ou, se acabou de ser levado, a caminho.
func _no_caminho(id: int, lugar: Vector2, delta: float) -> Vector2:
	if _soltos.has(id) and _soltos[id].distance_to(lugar) > SALTO:
		_saltos[id] = [_soltos[id], 0.0]
	_soltos[id] = lugar
	if not _saltos.has(id):
		return lugar
	_saltos[id][1] += delta
	var parte: float = _saltos[id][1] / SEGUNDOS_DO_SALTO
	if parte >= 1.0:
		_saltos.erase(id)
		return lugar
	_alturas[id] = roundf(sin(parte * PI) * ALTURA_DO_VOO)
	return (_saltos[id][0] as Vector2).lerp(lugar, smoothstep(0.0, 1.0, parte))


## Para trocar de sala sem mostrar os objetos andando.
func esquecer() -> void:
	_soltos.clear()
	_saltos.clear()


func _desenhar(id: int) -> void:
	if not _objetos.has(id):
		return
	var no: Node2D = _nos[id]
	var objeto: Mundo.Objeto = _objetos[id]
	var tamanho: Vector2 = _texturas[id].get_size()
	var area: Rect2 = Rect2(Vector2(-floorf(tamanho.x / 2.0), -tamanho.y - _alturas[id]), tamanho)
	if objeto.dono == Mundo.NENHUM:
		no.draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 6.0 / tamanho.x))
		no.draw_circle(Vector2.ZERO, tamanho.x / 2.0 + 2.0, SOMBRA)
		no.draw_set_transform(Vector2.ZERO)
	no.draw_texture(_texturas[id], area.position, COR_DO_QUEBRADO if objeto.quebrado else Color.WHITE)
	if objeto.quebrado:
		_desenhar_rachadura(no, area)
	if id in _destaques:
		no.draw_rect(area.grow(3.0), Color.WHITE, false, 2.0)


func _desenhar_rachadura(no: Node2D, area: Rect2) -> void:
	var risco: PackedVector2Array = []
	for ponto: Vector2 in [Vector2(0.15, 0.1), Vector2(0.45, 0.35), Vector2(0.35, 0.5), Vector2(0.7, 0.65),
			Vector2(0.6, 0.78), Vector2(0.9, 0.95)]:
		risco.append(area.position + area.size * ponto)
	no.draw_polyline(risco, Color.WHITE, 5.0)
	no.draw_polyline(risco, Color("#c8102e"), 2.5)


func _desenhar_nome() -> void:
	for id: int in _destaques:
		if not _objetos.has(id):
			continue
		var nome: String = Dados.TODOS[id]["nome"]
		if _objetos[id].quebrado:
			nome += " (quebrou)"
		var lugar: Vector2 = _nos[id].position + Vector2(-75, -_texturas[id].get_height() - 8)
		_nome.draw_string_outline(ThemeDB.fallback_font, lugar, nome, HORIZONTAL_ALIGNMENT_CENTER, 150, 13, 4, CONTORNO)
		_nome.draw_string(ThemeDB.fallback_font, lugar, nome, HORIZONTAL_ALIGNMENT_CENTER, 150, 13, Color.WHITE)
