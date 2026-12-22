extends Node2D
## O apresentador, que acompanha a câmera. Fica atrás dos objetos grandes e ao lado dos outros.
## Anda até o lugar, fala quando está parado e some em uma nuvem ao trocar de roupa.

const Boneco: GDScript = preload("res://visual/boneco.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
## A partir da base do objeto na marca.
const ATRAS: Vector2 = Vector2(0, -26)
const AO_LADO: Vector2 = Vector2(33, 5)
const RAPIDEZ: float = 5.0
## Mais que isto entre dois quadros é a câmera cortando para outro estúdio, e não um passo.
const MAIOR_PASSO: float = 40.0
const SEGUNDOS_ATE_PARAR: float = 0.12
const BOCA: Rect2 = Rect2(-1, -23, 2, 2)
const COR_DA_BOCA: Color = Color("#8c2f39")
const SEGUNDOS_DA_NUVEM: float = 0.4

var _lugar: Vector2 = AO_LADO
var _texturas: Dictionary[int, Texture2D] = {}
var _figurino: int = 0
var _relogio: float = 0.0
var _distancia: float = 0.0
var _falta_para_parar: float = 0.0
var _falta_da_nuvem: float = 0.0
var _posicao: Vector2 = Vector2.ZERO

@onready var _boneco: Node2D = $Boneco


func _ready() -> void:
	_boneco.draw.connect(_desenhar)


## "base" é a do objeto que está, ou estaria, no meio do quadro.
func mostrar(base: Vector2, figurino: int, objeto_grande: bool, delta: float) -> void:
	visible = Figurinos.TODOS.has(figurino)
	if not visible:
		return
	if not _texturas.has(figurino):
		_texturas[figurino] = load(Figurinos.TODOS[figurino]["sprite"])
	if figurino != _figurino:
		_falta_da_nuvem = SEGUNDOS_DA_NUVEM if _figurino != 0 else 0.0
		_figurino = figurino
	_relogio += delta
	_falta_da_nuvem = maxf(_falta_da_nuvem - delta, 0.0)
	_falta_para_parar = maxf(_falta_para_parar - delta, 0.0)
	_lugar = _lugar.lerp(ATRAS if objeto_grande else AO_LADO, minf(RAPIDEZ * delta, 1.0))
	var andou: float = _posicao.distance_to(base + _lugar)
	_posicao = base + _lugar
	if andou > 10.0 * delta and andou < MAIOR_PASSO:
		_distancia += andou
		_falta_para_parar = SEGUNDOS_ATE_PARAR
	_boneco.position = _posicao.round()
	_boneco.queue_redraw()


func _desenhar() -> void:
	if not _texturas.has(_figurino):
		return
	var textura: Texture2D = _texturas[_figurino]
	var anda: bool = _falta_para_parar > 0.0
	var pose: Boneco.Pose = Boneco.andando(_distancia, false) if anda else Boneco.parado(_relogio)
	Boneco.desenhar(_boneco, Vector2.ZERO, textura, textura, pose)
	# Fala em frases, com uma pausa entre elas.
	if not anda and fmod(_relogio, 2.6) < 2.0 and fmod(_relogio, 0.26) < 0.13:
		_boneco.draw_rect(Rect2(BOCA.position + Vector2(0, pose.corpo), BOCA.size), COR_DA_BOCA)
	if _falta_da_nuvem > 0.0:
		_desenhar_nuvem(1.0 - _falta_da_nuvem / SEGUNDOS_DA_NUVEM)


func _desenhar_nuvem(parte: float) -> void:
	for i: int in 9:
		var lugar: Vector2 = Vector2(0, -22) + Vector2.from_angle(i * TAU / 9.0) * Vector2(16, 20) * (0.5 + parte * 0.7)
		var lado: float = roundf(16.0 * (1.0 - parte))
		_boneco.draw_rect(Rect2((lugar - Vector2(lado, lado) / 2.0).round(), Vector2(lado, lado)), Color("#fffaf0"))
