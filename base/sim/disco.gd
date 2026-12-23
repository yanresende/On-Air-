extends "res://base/sim/passagem.gd"
## Um chão redondo que dá meia volta cada vez que fecha, com um vão em volta que só se cruza pelas pontes.
## Girando, ninguém entra nem se mexe. No fim, tudo que está nele aparece do lado oposto de uma vez: o caminho
## até lá é só desenho.

## Para ninguém parar em cima da borda por um arredondamento.
const FOLGA: float = 0.5

var centro: Vector2
## Até onde se anda nele.
var raio: float
## Onde o vão em volta acaba.
var fora: float
var pontes: Array[Rect2] = []
## Os dois lugares, na frente e no fundo, que trocam entre si sem virar de cabeça para baixo.
var frente: Rect2
var fundo: Rect2
## Onde se anda, de cima a baixo. Quem cairia além disto fica na beira.
var chao: Rect2
## O ponto em torno do qual um lugar cai exatamente no outro.
var _meio: Vector2
## A hora em que o último giro acabou.
var _girou_ate: float = 0.0
## Quantas meias voltas quem está em cima já deu.
var _aplicado: int = 0


func _init(novo_centro: Vector2, novo_raio: float, novo_fora: float, na_frente: Rect2, no_fundo: Rect2,
		duracoes: Dictionary[int, float]) -> void:
	var tudo: Rect2 = Rect2(novo_centro, Vector2.ZERO).grow(novo_raio)
	super(tudo, tudo, true, duracoes)
	centro = novo_centro
	raio = novo_raio
	fora = novo_fora
	frente = na_frente
	fundo = no_fundo
	chao = tudo
	_meio = (frente.position + fundo.end) / 2.0
	leva_junto = true


func mudar(novo: int, ate: float, novas_voltas: int = voltas_ao_mudar(novo)) -> void:
	var esperadas: int = voltas_ao_mudar(novo)
	if estado == Estado.FECHADA and novo == Estado.ABERTA:
		_girou_ate = muda_em
	super(novo, ate, novas_voltas)
	if novas_voltas != esperadas:
		# Quem acabou de chegar só adota como ele está, sem levar ninguém.
		_girou_ate = 0.0
		_aplicado = voltas


## Só nas pontes: em cima dele dá para largar qualquer coisa.
func na_zona(lugar: Vector2) -> bool:
	return pontes.any(func(ponte: Rect2) -> bool: return ponte.has_point(lugar))


func no_disco(lugar: Vector2) -> bool:
	return lugar.distance_to(centro) <= raio


func fecha(lugar: Vector2) -> bool:
	return estado == Estado.FECHADA and no_disco(lugar)


func derruba() -> bool:
	return false


func barra(lugar: Vector2) -> bool:
	var longe: float = lugar.distance_to(centro)
	return longe > raio and longe < fora and not na_zona(lugar)


func fora_da_barreira(lugar: Vector2) -> Vector2:
	if not barra(lugar):
		return lugar
	var para_dentro: bool = lugar.distance_to(centro) < (raio + fora) / 2.0
	return centro + centro.direction_to(lugar) * (raio - FOLGA if para_dentro else fora + FOLGA)


## Se o que começou no fundo está agora na frente.
func virado() -> bool:
	return _aplicado % 2 == 1


## Quanto o desenho dele já girou desta vez, em radianos. Zero quando está parado.
func giro(tempo: float) -> float:
	if estado != Estado.FECHADA or _aplicado > voltas:
		return 0.0
	return clampf(1.0 - (muda_em - tempo) / segundos[Estado.FECHADA], 0.0, 1.0) * PI


## Onde desenhar o que está neste lugar no meio de um giro. Os dois lugares andam sem se inclinar.
func na_tela(lugar: Vector2, quanto: float) -> Vector2:
	if quanto == 0.0 or not (no_disco(lugar) or frente.has_point(lugar) or fundo.has_point(lugar)):
		return lugar
	for parte: Rect2 in [frente, fundo]:
		if parte.has_point(lugar):
			var ate_o_canto: Vector2 = Vector2(0, (parte.position.y - _outra(parte).position.y) / 2.0)
			return lugar + ate_o_canto.rotated(quanto) - ate_o_canto
	return _meio + (lugar - _meio).rotated(quanto)


func avancar(tempo: float) -> float:
	var antes: int = _aplicado
	_aplicado = _meias_em(tempo)
	return _aplicado - antes


func girado(lugar: Vector2, quanto: float) -> Vector2:
	return do_outro_lado(lugar) if absi(int(quanto)) % 2 == 1 and no_disco(lugar) else lugar


func levado_desde(lugar: Vector2, quando: float) -> Vector2:
	return girado(lugar, _aplicado - _meias_em(quando))


func do_outro_lado(lugar: Vector2) -> Vector2:
	for parte: Rect2 in [frente, fundo]:
		if parte.has_point(lugar):
			var na_outra: Vector2 = lugar - parte.position + _outra(parte).position
			# Os cantos do lugar da frente encostam na borda.
			return na_outra if no_disco(na_outra) else centro + (na_outra - centro).limit_length(raio - FOLGA)
	var novo: Vector2 = 2.0 * _meio - lugar
	novo.y = clampf(novo.y, chao.position.y, chao.end.y)
	var largura: float = sqrt(maxf(pow(raio - FOLGA, 2.0) - pow(novo.y - centro.y, 2.0), 0.0))
	novo.x = clampf(novo.x, centro.x - largura, centro.x + largura)
	if frente.has_point(novo):
		novo.y = frente.position.y - 1.0
	elif fundo.has_point(novo):
		novo.y = fundo.end.y
	return novo


func _outra(parte: Rect2) -> Rect2:
	return fundo if parte == frente else frente


## Também serve para um pouco antes de agora.
func _meias_em(tempo: float) -> int:
	if estado == Estado.FECHADA:
		return voltas + int(tempo >= muda_em)
	return voltas - int(tempo < _girou_ate)
