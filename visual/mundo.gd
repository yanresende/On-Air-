extends Node2D
## O cenário do mapa de fases: chão, prédios, árvores, placas, van e nuvens, nos lugares de mundo.json.
## Os objetos e a van entram na mesma ordem de profundidade.

const Mundo: GDScript = preload("res://dados/mundo.gd")
const Cidade: GDScript = preload("res://tv/cidade.gd")
const Van: GDScript = preload("res://visual/van.gd")
const TELA: Vector2 = Vector2(960, 540)
const SOMBRA: Color = Color("#2b1e34", 0.27)
const ALTURA_DA_SOMBRA: float = 4.0
const SEM_SOMBRA: Array[String] = ["barco"]
## A partir do meio da obra. Os cones ficam do lado fechado da rua.
const BARREIRA: Vector2 = Vector2(0, 27)
const CONES: Array[Vector2] = [Vector2(36, -9), Vector2(40, 21)]
## O canto de cada nuvem e do dirigível. Eles vão e voltam devagar em volta dali.
const CEU: Array[Dictionary] = [
	{ "sprite": "nuvem_a", "canto": Vector2(-61, 300), "vai": 10.0 },
	{ "sprite": "nuvem_a", "canto": Vector2(906, 216), "vai": 10.0 },
	{ "sprite": "nuvem_b", "canto": Vector2(-46, 508), "vai": 14.0 },
	{ "sprite": "nuvem_b", "canto": Vector2(884, 508), "vai": 14.0 },
	{ "sprite": "nuvem_a", "canto": Vector2(878, -10), "vai": 8.0 },
	{ "sprite": "dirigivel", "canto": Vector2(424, 34), "vai": 30.0 },
]
const SEGUNDOS_DA_VOLTA: float = 40.0
const SOMBRA_DO_DIRIGIVEL: Vector2 = Vector2(68, 122)
## Os cantos da tela escurecem em três degraus: quanto a elipse cresce -> quanto escurece a mais.
const MEIO_DA_VINHETA: Vector2 = Vector2(480, 271)
const RAIO_DA_VINHETA: Vector2 = Vector2(546.5, 322)
const DEGRAUS_DA_VINHETA: Dictionary[float, float] = { 1.0: 0.081, 1.087: 0.101, 1.175: 0.125 }
const COR_DA_VINHETA: Color = Color("#1e1345")

var van: Van = Van.new()
var _chao: Sprite2D = Sprite2D.new()
var _sombras: Node2D = Node2D.new()
var _objetos: Node2D = Node2D.new()
var _do_ceu: Array[Sprite2D] = []
## Fase -> a barreira da rua dela.
var _barreiras: Dictionary[int, Sprite2D] = {}
## O que já está montado, para só refazer quando mudar.
var _montado: Array = []
var _ruas: Node2D = Node2D.new()
var _relogio: float = 0.0


func _ready() -> void:
	_chao.centered = false
	_objetos.y_sort_enabled = true
	_objetos.add_child(van)
	_sombras.draw.connect(_desenhar_sombras)
	for fase: int in Mundo.PROVISORIAS:
		var rua: Sprite2D = Sprite2D.new()
		rua.texture = load(Mundo.RUA_PROVISORIA % fase)
		rua.centered = false
		rua.position = Mundo.PROVISORIAS[fase]["rua"]
		_ruas.add_child(rua)
	for no: Node2D in [_chao, _ruas, _sombras, _objetos]:
		add_child(no)
	for coisa: Dictionary in CEU:
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = load(Mundo.SPRITES % coisa["sprite"])
		sprite.centered = false
		add_child(sprite)
		_do_ceu.append(sprite)
	var vinheta: Node2D = Node2D.new()
	vinheta.draw.connect(_desenhar_vinheta.bind(vinheta))
	add_child(vinheta)


## "abrindo" leva cada fase recém-aberta a quanto falta para a barreira sumir, de 1 a 0.
func mostrar(abertas: Array[int], melhores: Dictionary[int, int], abrindo: Dictionary[int, float], delta: float) -> void:
	var agora: Array = [abertas.duplicate(), melhores.duplicate(), abrindo.keys()]
	if agora != _montado:
		_montado = agora
		_montar(abertas, melhores, abrindo.keys())
	for fase: int in abrindo:
		_barreiras[fase].position.y = Cidade.obra(fase).y + BARREIRA.y
		_barreiras[fase].offset.y = -_barreiras[fase].texture.get_height() - roundf((1.0 - abrindo[fase]) * 40.0)
		_barreiras[fase].modulate.a = abrindo[fase]
	_relogio += delta
	for i: int in CEU.size():
		var vai: float = sin(_relogio * TAU / SEGUNDOS_DA_VOLTA + i) - sin(i)
		_do_ceu[i].position = (CEU[i]["canto"] + Vector2(vai * CEU[i]["vai"], 0)).round()
	_sombras.queue_redraw()


func _montar(abertas: Array[int], melhores: Dictionary[int, int], abrindo: Array) -> void:
	for antigo: Node in _objetos.get_children():
		if antigo != van:
			antigo.free()
	_barreiras.clear()
	var liberada: bool = Mundo.ULTIMA_FASE in abertas
	_chao.texture = load(Mundo.chao(liberada))
	for objeto: Dictionary in Mundo.objetos(liberada):
		var nome: String = objeto["sprite"]
		if nome == "barreira" or _no_lugar_de_uma_rua(objeto["base"]):
			continue
		if not nome.begins_with("placa_"):
			_por(nome, objeto["base"])
			continue
		var fase: int = Mundo.ULTIMA_FASE if nome == "placa_bloqueada" else int(nome.trim_prefix("placa_fase_"))
		var placa: Sprite2D = _por(nome if fase in abertas else "placa_bloqueada", objeto["base"])
		_por_estrelas(placa, melhores.get(fase, 0))
	for fase: int in Mundo.PROVISORIAS:
		var placa: Sprite2D = _por("placa_bloqueada", Mundo.PROVISORIAS[fase]["placa"])
		if fase in abertas:
			placa.texture = load(Mundo.PLACA_PROVISORIA % fase)
		_por_estrelas(placa, melhores.get(fase, 0))
	for fase: int in Cidade.Cidade.LUGARES:
		var obra: Vector2 = Cidade.obra(fase)
		if fase not in abertas or fase in abrindo:
			_barreiras[fase] = _por("barreira", obra + BARREIRA)
		# A arte já traz os cones da última fase.
		if fase not in abertas and fase != Mundo.ULTIMA_FASE:
			var lado: float = signf(Cidade.Cidade.LUGARES[fase]["parada"].x - obra.x)
			for cone: Vector2 in CONES:
				_por("cone", obra + Vector2(cone.x * lado, cone.y))


func _no_lugar_de_uma_rua(base: Vector2) -> bool:
	return Mundo.PROVISORIAS.values().any(func(lugar: Dictionary) -> bool: return lugar["limpa"].has_point(base))


func _por(nome: String, base: Vector2) -> Sprite2D:
	var sprite: Sprite2D = Sprite2D.new()
	sprite.name = nome
	sprite.texture = load(Mundo.SPRITES % nome)
	sprite.centered = false
	@warning_ignore("integer_division")
	sprite.offset = Vector2(-(sprite.texture.get_width() / 2), -sprite.texture.get_height())
	sprite.position = base
	sprite.set_meta("sombra", nome not in SEM_SOMBRA)
	_objetos.add_child(sprite, true)
	return sprite


func _por_estrelas(placa: Sprite2D, quantas: int) -> void:
	var lugares: Array[Vector2] = Mundo.estrelas_na_placa()
	for i: int in mini(quantas, lugares.size()):
		var estrela: Sprite2D = Sprite2D.new()
		estrela.texture = load(Mundo.PASTA % "interface/estrela_ganha")
		estrela.centered = false
		estrela.position = placa.offset + lugares[i]
		placa.add_child(estrela)


func _desenhar_sombras() -> void:
	for no: Node in _objetos.get_children():
		if no is Sprite2D and no.get_meta("sombra"):
			_sombra(no.position, no.texture.get_width() / 2.0, ALTURA_DA_SOMBRA, no.modulate.a)
	_sombra(_do_ceu[-1].position + SOMBRA_DO_DIRIGIVEL, 46.5, 11.0, 1.0)


func _sombra(meio: Vector2, raio: float, altura: float, forca: float) -> void:
	_sombras.draw_set_transform(meio, 0.0, Vector2(1.0, altura / raio))
	_sombras.draw_circle(Vector2.ZERO, raio, Color(SOMBRA, SOMBRA.a * forca))
	_sombras.draw_set_transform(Vector2.ZERO)


func _desenhar_vinheta(no: Node2D) -> void:
	for tamanho: float in DEGRAUS_DA_VINHETA:
		_escurecer_cantos(no, RAIO_DA_VINHETA * tamanho, Color(COR_DA_VINHETA, DEGRAUS_DA_VINHETA[tamanho]))


func _escurecer_cantos(no: Node2D, raio: Vector2, cor: Color) -> void:
	for lado: Vector2 in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var canto: Vector2 = Vector2(TELA.x if lado.x > 0 else 0.0, TELA.y if lado.y > 0 else 0.0)
		var longe: Vector2 = ((canto - MEIO_DA_VINHETA) / raio).abs()
		var de: float = acos(longe.x)
		var ate: float = asin(longe.y)
		var pontos: PackedVector2Array = [canto]
		for i: int in 33:
			pontos.append(MEIO_DA_VINHETA + Vector2.from_angle(lerpf(de, ate, i / 32.0)) * raio * lado)
		no.draw_colored_polygon(pontos, cor)
