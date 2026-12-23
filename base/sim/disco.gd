extends "res://base/sim/passagem.gd"
## Uma passagem redonda, com uma barreira no meio, que gira um quarto de volta cada vez que fecha.
## Quem está em cima gira junto e continua do mesmo lado da barreira. Em volta dela pode haver água.

const QUARTO: float = PI / 2.0
## Gira um pouco para dentro da borda, para ninguém cair por um arredondamento.
const FOLGA: float = 0.5

var centro: Vector2
var raio: float
## Metade da grossura da barreira. Ela vai de uma borda à outra e começa em pé.
var metade: float
## A hora em que o último giro acabou.
var _girou_ate: float = 0.0
## Até onde quem está em cima já foi levado, em radianos.
var _aplicado: float = 0.0


func _init(novo_centro: Vector2, novo_raio: float, grossura: float, duracoes: Dictionary[int, float]) -> void:
	var tudo: Rect2 = Rect2(novo_centro, Vector2.ZERO).grow(novo_raio)
	super(tudo, tudo, true, duracoes)
	centro = novo_centro
	raio = novo_raio
	metade = grossura / 2.0
	leva_junto = true


func mudar(novo: int, ate: float, novas_voltas: int = voltas_ao_mudar(novo)) -> void:
	var completou: bool = estado == Estado.FECHADA and novo == Estado.ABERTA
	var esperadas: int = voltas_ao_mudar(novo)
	if completou:
		_girou_ate = muda_em
	super(novo, ate, novas_voltas)
	if novas_voltas != esperadas:
		# Quem acabou de chegar só adota como ela está, sem levar ninguém.
		_girou_ate = 0.0
		_aplicado = voltas * QUARTO


func na_zona(lugar: Vector2) -> bool:
	return lugar.distance_to(centro) <= raio


func fecha(lugar: Vector2) -> bool:
	return estado == Estado.FECHADA and na_zona(lugar)


func segura(lugar: Vector2) -> bool:
	return na_zona(lugar)


func derruba() -> bool:
	return false


## Se a barreira está de cima para baixo. Girando, já conta como vai ficar.
func em_pe() -> bool:
	return (voltas + int(estado == Estado.FECHADA)) % 2 == 0


func barra(lugar: Vector2) -> bool:
	return na_zona(lugar) and absf(_da_barreira(lugar)) < metade


func fora_da_barreira(lugar: Vector2) -> Vector2:
	if not barra(lugar):
		return lugar
	var lado: float = metade if _da_barreira(lugar) >= 0.0 else -metade
	return Vector2(centro.x + lado, lugar.y) if em_pe() else Vector2(lugar.x, centro.y + lado)


## Quanto ela já girou desde o começo, em radianos. Também serve para um pouco antes de agora.
func angulo_em(tempo: float) -> float:
	var duracao: float = segundos[Estado.FECHADA]
	if estado == Estado.FECHADA:
		return (voltas + clampf(1.0 - (muda_em - tempo) / duracao, 0.0, 1.0)) * QUARTO
	return (voltas - clampf((_girou_ate - tempo) / duracao, 0.0, 1.0)) * QUARTO


func avancar(tempo: float) -> float:
	var antes: float = _aplicado
	_aplicado = angulo_em(tempo)
	return _aplicado - antes


func girado(lugar: Vector2, quanto: float) -> Vector2:
	if quanto == 0.0 or not na_zona(lugar):
		return lugar
	return centro + (lugar - centro).rotated(quanto).limit_length(raio - FOLGA)


func levado_desde(lugar: Vector2, quando: float) -> Vector2:
	return girado(lugar, _aplicado - angulo_em(quando))


func _da_barreira(lugar: Vector2) -> float:
	return lugar.x - centro.x if em_pe() else lugar.y - centro.y
