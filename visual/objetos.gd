extends Node2D
## Os objetos: no chão, no ar ou acima de quem os carrega. Os quebrados têm uma rachadura
## provisória, e os gastos, um balão de aviso.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Dados: GDScript = preload("res://dados/objetos.gd")
const CONTORNO_DO_ALCANCE: Shader = preload("res://visual/contorno.gdshader")
const BALAO_DA_MAO: Texture2D = preload("res://arte/partida/interface/balao_mao.png")
const COR_DO_ALCANCE: Color = Color("#ffd84a")
## Espaço em volta do objeto para o contorno.
const FOLGA_DO_CONTORNO: float = 3.0
## O balão de quem se gastou, que a mão não pode cobrir.
const ALTURA_DO_BALAO_DE_GASTO: float = 18.0
## Onde fica a base do objeto na mão, a partir dos pés de quem carrega.
const NA_MAO: Vector2 = Vector2(0, -40)
const ALTURA_DO_VOO: float = 52.0
## Um objeto solto que aparece mais longe que isto foi levado ao depósito: a tela mostra o caminho.
const SALTO: float = 60.0
const SEGUNDOS_DO_SALTO: float = 0.7
const CONTORNO: Color = Color("#2b1e34")
const SOMBRA: Color = Color(0.17, 0.12, 0.2, 0.35)
const COR_DO_QUEBRADO: Color = Color(0.72, 0.66, 0.72)
const COR_DO_GASTO: Color = Color(0.5, 0.5, 0.58)
const AMARELO: Color = Color("#ffd84d")
const SEGUNDOS_DO_AVISO: float = 2.2
const MARGEM_DO_AVISO: float = 80.0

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
var _contornos: Dictionary[int, Node2D] = {}
var _texturas: Dictionary[int, Texture2D] = {}

## O que acabou de se gastar: [texto, lugar, quantos segundos faltam].
var _avisos: Array[Array] = []

## Por cima de tudo, para a mão e os avisos não ficarem atrás de nada.
@onready var _por_cima: Node2D = $PorCima


func _ready() -> void:
	var material_do_contorno: ShaderMaterial = ShaderMaterial.new()
	material_do_contorno.shader = CONTORNO_DO_ALCANCE
	material_do_contorno.set_shader_parameter("cor", COR_DO_ALCANCE)
	for id: int in Dados.TODOS:
		_texturas[id] = load(Dados.TODOS[id]["sprite"])
		_nos[id] = Node2D.new()
		_nos[id].draw.connect(_desenhar.bind(id))
		add_child(_nos[id])
		_contornos[id] = Node2D.new()
		_contornos[id].material = material_do_contorno
		_contornos[id].draw.connect(_desenhar_contorno.bind(id))
		_nos[id].add_child(_contornos[id])
	_por_cima.draw.connect(_desenhar_por_cima)


## "destaques" são os objetos que os jogadores desta tela pegariam agora: ganham o contorno e a mão.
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
		_contornos[id].visible = id in _destaques
		if _contornos[id].visible:
			_contornos[id].queue_redraw()
	for id: int in _receitas:
		if _soltos.has(id):
			# Se ele for desmontado, as peças saem de onde ele estava.
			for peca: int in _receitas[id]:
				_soltos[peca] = _soltos[id]
	for aviso: Array in _avisos:
		aviso[2] -= delta
	_avisos = _avisos.filter(func(aviso: Array) -> bool: return aviso[2] > 0.0)
	_por_cima.queue_redraw()


func avisar_que_gastou(id: int, lugar: Vector2) -> void:
	if Dados.TODOS.has(id) and Dados.TODOS[id].has("gasta"):
		_avisos.append([Dados.TODOS[id]["gasta"]["aviso"], lugar, SEGUNDOS_DO_AVISO])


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
	_avisos.clear()


func _desenhar(id: int) -> void:
	if not _objetos.has(id):
		return
	var no: Node2D = _nos[id]
	var objeto: Mundo.Objeto = _objetos[id]
	var area: Rect2 = _area(id)
	var tamanho: Vector2 = area.size
	if objeto.dono == Mundo.NENHUM:
		no.draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 6.0 / tamanho.x))
		no.draw_circle(Vector2.ZERO, tamanho.x / 2.0 + 2.0, SOMBRA)
		no.draw_set_transform(Vector2.ZERO)
	var cor: Color = Color.WHITE
	if objeto.gasto:
		cor = COR_DO_GASTO
	elif objeto.quebrado:
		cor = COR_DO_QUEBRADO
	no.draw_texture(_texturas[id], area.position, cor)
	if objeto.gasto:
		var balao: Rect2 = Rect2(Vector2(-6, area.position.y - 17), Vector2(12, 14))
		no.draw_rect(balao.grow(1.5), CONTORNO)
		no.draw_rect(balao, AMARELO)
		no.draw_rect(Rect2(balao.position + Vector2(5, 2), Vector2(2, 6)), CONTORNO)
		no.draw_rect(Rect2(balao.position + Vector2(5, 10), Vector2(2, 2)), CONTORNO)
	if objeto.quebrado:
		_desenhar_rachadura(no, area)


## O desenho do objeto, a partir do lugar dele.
func _area(id: int) -> Rect2:
	var tamanho: Vector2 = _texturas[id].get_size()
	return Rect2(Vector2(-floorf(tamanho.x / 2.0), -tamanho.y - _alturas[id]), tamanho)


func _desenhar_contorno(id: int) -> void:
	if _objetos.has(id):
		var folga: Rect2 = Rect2(Vector2.ZERO, _texturas[id].get_size()).grow(FOLGA_DO_CONTORNO)
		_contornos[id].draw_texture_rect_region(_texturas[id], _area(id).grow(FOLGA_DO_CONTORNO), folga, Color.WHITE, false, false)


func _desenhar_rachadura(no: Node2D, area: Rect2) -> void:
	var risco: PackedVector2Array = []
	for ponto: Vector2 in [Vector2(0.15, 0.1), Vector2(0.45, 0.35), Vector2(0.35, 0.5), Vector2(0.7, 0.65),
			Vector2(0.6, 0.78), Vector2(0.9, 0.95)]:
		risco.append(area.position + area.size * ponto)
	no.draw_polyline(risco, Color.WHITE, 5.0)
	no.draw_polyline(risco, Color("#c8102e"), 2.5)


func _desenhar_por_cima() -> void:
	for aviso: Array in _avisos:
		# Sobe devagar e some no fim.
		var cor: Color = Color(AMARELO, minf(aviso[2] * 2.0, 1.0))
		var meio: Vector2 = aviso[1]
		# Na marca da ponta, o texto não pode sair da tela.
		meio.x = clampf(meio.x, MARGEM_DO_AVISO, get_viewport_rect().size.x - MARGEM_DO_AVISO)
		var onde: Vector2 = meio + Vector2(-100, -50 - (SEGUNDOS_DO_AVISO - aviso[2]) * 8.0)
		_por_cima.draw_string_outline(ThemeDB.fallback_font, onde, aviso[0], HORIZONTAL_ALIGNMENT_CENTER, 200, 14, 5, Color(CONTORNO, cor.a))
		_por_cima.draw_string(ThemeDB.fallback_font, onde, aviso[0], HORIZONTAL_ALIGNMENT_CENTER, 200, 14, cor)
	for id: int in _destaques:
		if not _objetos.has(id):
			continue
		var topo: float = _area(id).position.y - FOLGA_DO_CONTORNO
		if _objetos[id].gasto:
			topo -= ALTURA_DO_BALAO_DE_GASTO
		_por_cima.draw_texture(BALAO_DA_MAO, _nos[id].position + Vector2(-BALAO_DA_MAO.get_width() / 2, topo - BALAO_DA_MAO.get_height()))
