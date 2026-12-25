extends Node2D
## Os objetos: no chão, no ar ou acima de quem os carrega. Os quebrados têm uma rachadura
## provisória, e os gastos, um balão de aviso.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Caranguejo: GDScript = preload("res://tv/caranguejo.gd")
const Dados: GDScript = preload("res://dados/objetos.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Desenho: GDScript = preload("res://visual/desenho.gd")
const CONTORNO_DO_ALCANCE: Shader = preload("res://visual/contorno.gdshader")
## Antes de esfriar, a peça pisca.
const SEGUNDOS_PISCANDO: float = 3.0
const COR_DO_FRIO: Color = Color(0.55, 0.65, 0.95)
const BALAO_DA_MAO: Texture2D = preload("res://arte/partida/interface/balao_mao.png")
const COR_DO_ALCANCE: Color = Color("#ffd84a")
## Espaço em volta do objeto para o contorno.
const FOLGA_DO_CONTORNO: float = 3.0
## O balão de quem se gastou, que a mão não pode cobrir.
const ALTURA_DO_BALAO_DE_GASTO: float = 18.0
## Onde fica a base do objeto na mão, a partir dos pés de quem carrega.
const NA_MAO: Vector2 = Vector2(0, -40)
## O mesmo, para o caranguejo.
const NAS_GARRAS: Vector2 = Vector2(0, -21)
const ALTURA_DO_VOO: float = 52.0
## Um objeto solto que aparece mais longe que isto foi levado ao depósito: a tela mostra o caminho.
## Quanto o que está na mão balança ao andar.
const BALANCO: float = 14.0
const SALTO: float = 60.0
const SEGUNDOS_DO_SALTO: float = 0.7
const CONTORNO: Color = Color("#2b1e34")
const SOMBRA: Color = Color(0.17, 0.12, 0.2, 0.35)
const COR_DO_QUEBRADO: Color = Color(0.72, 0.66, 0.72)
const COR_DO_SUJO: Color = Color(0.78, 0.62, 0.45)
const LAMA: Color = Color("#5a3a22")
## Manchas de lama, a partir do meio do desenho, em fração do tamanho dele.
const MANCHAS: Array[Vector3] = [Vector3(-0.25, -0.1, 0.18), Vector3(0.2, 0.15, 0.22), Vector3(0.05, -0.3, 0.12)]
const BARRA_DA_LAVAGEM: Vector2 = Vector2(24, 4)
const AGUA: Color = Color("#5aa0dc")
const COR_DO_GASTO: Color = Color(0.5, 0.5, 0.58)
const AMARELO: Color = Color("#ffd84d")
const SEGUNDOS_DO_AVISO: float = 2.2

var _objetos: Dictionary[int, Mundo.Objeto] = {}
## O que cada jogador desta tela pegaria agora.
var _destaques: Array[int] = []
## Objeto -> quanto o desenho sobe em relação ao lugar dele.
var _alturas: Dictionary[int, float] = {}
## Objeto -> onde estava solto na última vez, para notar quem mudou de lugar sozinho.
var _soltos: Dictionary[int, Vector2] = {}
## Objeto -> [de onde saiu, há quantos segundos].
var _saltos: Dictionary[int, Array] = {}
## Quem carrega -> onde estava no quadro anterior.
var _com_quem: Dictionary[int, Vector2] = {}
var _receitas: Dictionary[int, Array] = Dados.receitas()
var _nos: Dictionary[int, Node2D] = {}
var _contornos: Dictionary[int, Node2D] = {}
var _texturas: Dictionary[int, Texture2D] = {}

## Objeto -> o móvel embaixo dele. Os dois mudam de desenho.
var _em_cima: Dictionary[int, int] = {}
## Os móveis com algo em cima: o fogão aceso e a geladeira aberta.
var _texturas_com_objeto: Dictionary[int, Texture2D] = {}
var _relogio: float = 0.0
## As vagas em cima das bancadas, e onde cairia o que cada jogador desta tela carrega, se encostado em algo.
var apoios: Array[Vector2] = []
## Objeto -> de 0 a 1, quanto já foi lavado. Os que não estão aqui ninguém está lavando.
var lavagens: Dictionary[int, float] = {}
var onde_soltar: Array[Vector2] = []
## Lugar -> onde desenhar, enquanto o chão gira.
var na_tela: Callable = func(lugar: Vector2) -> Vector2: return lugar

## Os avisos no lugar em que algo aconteceu: [texto, lugar, quantos segundos faltam].
var _avisos: Array[Array] = []

## Objeto quente -> quantos segundos falta para esfriar. Quem muda é a tela.
var quentes: Dictionary[int, float] = {}
## Por cima de tudo, para a mão e os avisos não ficarem atrás de nada.
@onready var _por_cima: Node2D = $PorCima


func _ready() -> void:
	var material_do_contorno: ShaderMaterial = ShaderMaterial.new()
	material_do_contorno.shader = CONTORNO_DO_ALCANCE
	material_do_contorno.set_shader_parameter("cor", COR_DO_ALCANCE)
	for id: int in Dados.TODOS:
		_texturas[id] = load(Dados.TODOS[id]["sprite"])
		if Dados.TODOS[id].has("com_objeto"):
			_texturas_com_objeto[id] = load(Dados.TODOS[id]["com_objeto"])
		_nos[id] = Node2D.new()
		_nos[id].draw.connect(_desenhar.bind(id))
		add_child(_nos[id])
		_contornos[id] = Node2D.new()
		_contornos[id].material = material_do_contorno
		_contornos[id].draw.connect(_desenhar_contorno.bind(id))
		_nos[id].add_child(_contornos[id])
	_por_cima.draw.connect(_desenhar_por_cima)


## "destaques" são os objetos que os jogadores desta tela pegariam agora: ganham o contorno e a mão.
## "jogadores" inclui o caranguejo, se ele leva algo, e não quem viaja no trem. "em_cima" diz em que móvel está cada objeto encaixado em um.
func mostrar(objetos: Dictionary[int, Mundo.Objeto], jogadores: Dictionary[int, Vector2], destaques: Array[int],
		em_cima: Dictionary[int, int], delta: float) -> void:
	_objetos = objetos
	_em_cima = em_cima
	_relogio += delta
	_destaques = destaques
	for id: int in _objetos:
		var objeto: Mundo.Objeto = _objetos[id]
		var lugar: Vector2 = na_tela.call(objeto.posicao) if objeto.voo == null else objeto.posicao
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
			if _com_quem.get(objeto.dono, lugar).distance_to(lugar) > 0.5 and not objeto.grande:
				lugar.x += roundf(sin(_relogio * BALANCO))
			_com_quem[objeto.dono] = jogadores[objeto.dono]
			_alturas[id] = -NAS_GARRAS.y if objeto.dono == Caranguejo.BICHO else -NA_MAO.y
		else:
			lugar = _no_caminho(id, lugar, delta).round()
			if objeto.posicao in apoios:
				_alturas[id] += Estudio.ALTURA_DA_BANCADA
			if _em_cima.has(id):
				_alturas[id] = lugar.y - na_tela.call(_objetos[_em_cima[id]].posicao).y - _em_cima_de(id, _em_cima[id]).y
		if objeto.voo != null or objeto.dono != Mundo.NENHUM:
			_soltos.erase(id)
			_saltos.erase(id)
		_nos[id].position = lugar
		_nos[id].queue_redraw()
	for id: int in _nos:
		_nos[id].visible = (_objetos.has(id) and not _objetos[id].guardado
				and (_objetos[id].dono == Mundo.NENHUM or jogadores.has(_objetos[id].dono)))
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
		avisar(Dados.TODOS[id]["gasta"]["aviso"], lugar)


## Um aviso igual e recente dá lugar a este.
func avisar(texto: String, lugar: Vector2) -> void:
	_avisos = _avisos.filter(func(aviso: Array) -> bool: return aviso[0] != texto)
	_avisos.append([texto, lugar, SEGUNDOS_DO_AVISO])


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


## Da base do móvel até a do objeto. No chefão, qualquer item vai em qualquer móvel: o que não tem medida
## própria, como o espresso, usa a do móvel.
static func _em_cima_de(id: int, movel: int) -> Vector2:
	if Dados.TODOS[id].has("em_cima"):
		return Dados.TODOS[id]["em_cima"]
	return Dados.TODOS[movel].get("encaixe", Vector2.ZERO) if Dados.TODOS.has(movel) else Vector2.ZERO


func _desenhar(id: int) -> void:
	if not _objetos.has(id):
		return
	var no: Node2D = _nos[id]
	var objeto: Mundo.Objeto = _objetos[id]
	var area: Rect2 = _area(id)
	var tamanho: Vector2 = area.size
	if objeto.dono == Mundo.NENHUM and not _em_cima.has(id) and objeto.posicao not in apoios:
		no.draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 6.0 / tamanho.x))
		no.draw_circle(Vector2.ZERO, tamanho.x / 2.0 + 2.0, SOMBRA)
		no.draw_set_transform(Vector2.ZERO)
	var cor: Color = Color.WHITE
	if objeto.gasto:
		cor = COR_DO_GASTO
	elif objeto.quebrado:
		cor = COR_DO_QUEBRADO
	elif objeto.sujo:
		cor = COR_DO_SUJO
	elif quentes.get(id, INF) < SEGUNDOS_PISCANDO and fmod(_relogio, 0.3) < 0.15:
		cor = COR_DO_FRIO
	no.draw_texture(_textura(id), area.position, cor)
	if _em_cima.has(id) and not objeto.precisa_de_conserto():
		if Dados.TODOS[id].get("vapor", false):
			_desenhar_vapor(no, area)
		if Dados.TODOS[id].get("vela", false):
			_desenhar_chama(no, area)
	if quentes.has(id):
		_desenhar_vapor(no, area)
	if objeto.gasto:
		var balao: Rect2 = Rect2(Vector2(-6, area.position.y - 17), Vector2(12, 14))
		no.draw_rect(balao.grow(1.5), CONTORNO)
		no.draw_rect(balao, AMARELO)
		no.draw_rect(Rect2(balao.position + Vector2(5, 2), Vector2(2, 6)), CONTORNO)
		no.draw_rect(Rect2(balao.position + Vector2(5, 10), Vector2(2, 2)), CONTORNO)
	if objeto.quebrado:
		_desenhar_rachadura(no, area)
	if objeto.sujo:
		for mancha: Vector3 in MANCHAS:
			no.draw_circle((area.get_center() + Vector2(mancha.x, mancha.y) * area.size).round(), maxf(roundf(mancha.z * area.size.x), 2.0), LAMA)
	if lavagens.has(id):
		var barra: Rect2 = Rect2(Vector2(-BARRA_DA_LAVAGEM.x / 2.0, area.position.y - 10.0), BARRA_DA_LAVAGEM)
		no.draw_rect(barra.grow(1.0), CONTORNO)
		no.draw_rect(Rect2(barra.position, Vector2(barra.size.x * lavagens[id], barra.size.y)), AGUA)


## O desenho do objeto, a partir do lugar dele.
func _area(id: int) -> Rect2:
	var tamanho: Vector2 = _textura(id).get_size()
	var para_o_lado: float = Dados.TODOS[id].get("com_objeto_dx", 0.0) if id in _em_cima.values() else 0.0
	return Rect2(Vector2(para_o_lado - floorf(tamanho.x / 2.0), -tamanho.y - _alturas[id]), tamanho)


func _textura(id: int) -> Texture2D:
	return _texturas_com_objeto[id] if _texturas_com_objeto.has(id) and id in _em_cima.values() else _texturas[id]


## Três quadradinhos que sobem da panela e somem.
func _desenhar_vapor(no: Node2D, area: Rect2) -> void:
	for i: int in 3:
		var parte: float = fmod(_relogio * 0.6 + i / 3.0, 1.0)
		var lugar: Vector2 = Vector2(area.get_center().x - 2.0 + sin(parte * 6.0 + i) * 3.0, area.position.y - 1.0 - parte * 16.0)
		no.draw_rect(Rect2(lugar.round(), Vector2(4, 4)), Color(1.0, 1.0, 1.0, 0.75 * (1.0 - parte)))


func _desenhar_chama(no: Node2D, area: Rect2) -> void:
	var alta: bool = fmod(_relogio, 0.4) < 0.2
	var pavio: Vector2 = Vector2(roundf(area.get_center().x) - 1.0, area.position.y + 1.0)
	no.draw_circle(pavio + Vector2(1, 0), 6.0, Color(1.0, 0.85, 0.3, 0.3))
	no.draw_rect(Rect2(pavio - Vector2(0, 3 if alta else 2), Vector2(2, 4 if alta else 3)), Color("#ff8a2b"))
	no.draw_rect(Rect2(pavio - Vector2(0, 0), Vector2(2, 1)), AMARELO)


func _desenhar_contorno(id: int) -> void:
	if _objetos.has(id):
		var folga: Rect2 = Rect2(Vector2.ZERO, _textura(id).get_size()).grow(FOLGA_DO_CONTORNO)
		_contornos[id].draw_texture_rect_region(_textura(id), _area(id).grow(FOLGA_DO_CONTORNO), folga, Color.WHITE, false, false)


func _desenhar_rachadura(no: Node2D, area: Rect2) -> void:
	var risco: PackedVector2Array = []
	for ponto: Vector2 in [Vector2(0.15, 0.1), Vector2(0.45, 0.35), Vector2(0.35, 0.5), Vector2(0.7, 0.65),
			Vector2(0.6, 0.78), Vector2(0.9, 0.95)]:
		risco.append(area.position + area.size * ponto)
	no.draw_polyline(risco, Color.WHITE, 5.0)
	no.draw_polyline(risco, Color("#c8102e"), 2.5)


func _desenhar_por_cima() -> void:
	for lugar: Vector2 in onde_soltar:
		var centro: Vector2 = lugar - Vector2(0, Estudio.ALTURA_DA_BANCADA if lugar in apoios else 0.0)
		var pulso: float = roundf(absf(sin(_relogio * 5.0)) * 2.0)
		for lado: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
			var canto: Vector2 = centro + lado * (Vector2(13, 8) + Vector2.ONE * pulso)
			for braco: Vector2 in [Vector2(-lado.x * 6.0, 0), Vector2(0, -lado.y * 5.0)]:
				_por_cima.draw_line(canto, canto + braco, CONTORNO, 4.0)
			for braco: Vector2 in [Vector2(-lado.x * 6.0, 0), Vector2(0, -lado.y * 5.0)]:
				_por_cima.draw_line(canto, canto + braco, AMARELO, 2.0)
	for aviso: Array in _avisos:
		# Sobe devagar e some no fim.
		var cor: Color = Color(AMARELO, minf(aviso[2] * 2.0, 1.0))
		var onde: Vector2 = aviso[1] + Vector2(0, -50 - (SEGUNDOS_DO_AVISO - aviso[2]) * 8.0)
		Desenho.escrever(_por_cima, onde, aviso[0], cor)
	for id: int in _destaques:
		if not _objetos.has(id):
			continue
		var topo: float = _area(id).position.y - FOLGA_DO_CONTORNO
		if _objetos[id].gasto:
			topo -= ALTURA_DO_BALAO_DE_GASTO
		_por_cima.draw_texture(BALAO_DA_MAO, _nos[id].position + Vector2(-BALAO_DA_MAO.get_width() / 2, topo - BALAO_DA_MAO.get_height()))
