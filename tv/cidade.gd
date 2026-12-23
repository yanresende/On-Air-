extends RefCounted
## A van na cidade. Só o anfitrião chama passo(); os outros copiam a posição que ele envia.

const Cidade: GDScript = preload("res://dados/cidade.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const NENHUMA: int = 0

var posicao: Vector2
## Para onde a van aponta, com comprimento 1.
var direcao: Vector2 = Vector2.RIGHT
var _anterior: Vector2
var _velocidade: Vector2 = Vector2.ZERO
var _abertas: Array[int] = []


func _init(fase: int) -> void:
	posicao = Cidade.LUGARES[fase]["parada"]
	_anterior = posicao


## As ruas das outras fases ficam em obras.
func abrir(abertas: Array[int]) -> void:
	_abertas = abertas


## "pedida" tem comprimento de 0 a 1.
func passo(delta: float, pedida: Vector2) -> void:
	_anterior = posicao
	_velocidade = _velocidade.move_toward(pedida.limit_length(1.0) * Ajustes.VELOCIDADE_DA_VAN,
			Ajustes.ACELERACAO_DA_VAN * delta)
	posicao = _na_rua(posicao + _velocidade * delta)
	# A calçada segura a van: ela não continua com a velocidade que tinha contra a borda.
	_velocidade = ((posicao - _anterior) / delta).limit_length(_velocidade.length())
	if pedida != Vector2.ZERO:
		direcao = pedida.normalized()


## Ao sair para uma fase, a van volta parada.
func parar() -> void:
	_velocidade = Vector2.ZERO
	_anterior = posicao


func na_tela(fracao: float) -> Vector2:
	return _anterior.lerp(posicao, fracao)


## A fase da parada ou da obra ao lado da van, ou NENHUMA.
func fase_por_perto() -> int:
	for fase: int in Cidade.LUGARES:
		var lugar: Vector2 = Cidade.LUGARES[fase]["parada"] if fase in _abertas else obra(fase)
		if posicao.distance_to(lugar) <= Ajustes.ALCANCE_DA_FASE:
			return fase
	return NENHUMA


## Onde fica a obra da rua desta fase. Sem rua própria, é a parada.
static func obra(fase: int) -> Vector2:
	for rua: Dictionary in Cidade.RUAS:
		if rua.get("fase", NENHUMA) == fase:
			return (rua["de"] as Vector2).move_toward(rua["ate"], Cidade.DISTANCIA_DA_OBRA)
	return Cidade.LUGARES[fase]["parada"]


## O ponto mais perto em que a van cabe.
func _na_rua(ponto: Vector2) -> Vector2:
	var melhor: Vector2 = posicao
	var menor: float = INF
	for rua: Dictionary in Cidade.RUAS:
		var de: Vector2 = rua["de"]
		var ate: Vector2 = rua["ate"]
		if rua.has("fase") and rua["fase"] not in _abertas:
			ate = de.move_toward(ate, Cidade.ANTES_DA_OBRA)
		var no_meio: Vector2 = Geometry2D.get_closest_point_to_segment(ponto, de, ate)
		var distancia: float = ponto.distance_to(no_meio)
		if distancia <= Ajustes.FOLGA_DA_VAN:
			return ponto
		if distancia < menor:
			menor = distancia
			melhor = no_meio + (ponto - no_meio).limit_length(Ajustes.FOLGA_DA_VAN)
	return melhor
