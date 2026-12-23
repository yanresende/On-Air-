extends "res://base/sim/passagem.gd"
## Uma ou mais esteiras que levam o que está solto nelas até a ponta e, de tempos em tempos, invertem
## juntas. Ninguém é levado, e nada fecha: fechada, ela só está parada, trocando de sentido.

## Até onde um objeto vai, a partir da ponta.
const PONTA: float = 16.0
## Um salto do relógio, em quem acabou de entrar, não empurra nada.
const MAIOR_SALTO: float = 0.25

var faixas: Array[Rect2] = []
## Para onde cada faixa começa a andar: 1 para a direita, -1 para a esquerda.
var sentidos: Array[float] = []
## Em pixels por segundo.
var velocidade: float
## Quanto a primeira faixa já andou, em pixels. Para a esquerda, diminui.
var andou: float = 0.0
var _agora: float = 0.0


func _init(novas_faixas: Array[Rect2], novos_sentidos: Array[float], nova_velocidade: float, duracoes: Dictionary[int, float]) -> void:
	super(Rect2(), Rect2(), true, duracoes)
	faixas = novas_faixas
	sentidos = novos_sentidos
	velocidade = nova_velocidade
	leva_gente = false


## Para onde esta faixa anda agora, 1 ou -1.
func sentido(faixa: int) -> float:
	return sentidos[faixa] * (1.0 if voltas % 2 == 0 else -1.0)


## A faixa neste lugar, ou -1.
func faixa_em(lugar: Vector2) -> int:
	return faixas.find_custom(func(faixa: Rect2) -> bool: return faixa.has_point(lugar))


func avancar(tempo: float) -> float:
	var passou: float = tempo - _agora
	_agora = tempo
	if passou <= 0.0 or passou > MAIOR_SALTO or estado == Estado.FECHADA:
		return 0.0
	andou += passou * velocidade * sentido(0)
	return passou * velocidade


func girado(lugar: Vector2, quanto: float) -> Vector2:
	var faixa: int = faixa_em(lugar)
	if faixa == -1 or quanto == 0.0:
		return lugar
	var ponta: float = faixas[faixa].end.x - PONTA if sentido(faixa) > 0.0 else faixas[faixa].position.x + PONTA
	# Quem já passou da ponta não volta.
	if (ponta - lugar.x) * sentido(faixa) <= 0.0:
		return lugar
	return Vector2(move_toward(lugar.x, ponta, quanto), lugar.y)


func levado_desde(lugar: Vector2, quando: float) -> Vector2:
	if estado == Estado.FECHADA:
		return lugar
	return girado(lugar, clampf(_agora - quando, 0.0, MAIOR_SALTO) * velocidade)
