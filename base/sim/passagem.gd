extends RefCounted
## Um caminho que abre e fecha: maré, trem, ponte. Serve a qualquer mapa e não sabe o que ela é.
## Quem conduz decide a hora de cada mudança e a conta a todos; aqui só fica o que foi decidido.

enum Estado { ABERTA, AVISANDO, FECHADA }

## Quanto além da borda alguém é deixado.
const FORA: float = 4.0

## O caminho todo. Nada grande pode ser largado aqui.
var zona: Rect2
## O que fecha. Ninguém entra, e quem estava dentro é levado para fora.
var cobre: Rect2
## Se o caminho atravessa de um lado para o outro. Senão, atravessa de cima para baixo.
var horizontal: bool = true
## Quem fica dentro some com ela e volta quando abrir, no mesmo lugar, em vez de ir para fora. É um trem.
var leva_junto: bool = false
## Estado -> quantos segundos dura.
var segundos: Dictionary[int, float] = {}
var estado: int = Estado.ABERTA
## A hora da próxima mudança, em segundos da partida. Zero se não vai mudar.
var muda_em: float = 0.0


func _init(nova_zona: Rect2, o_que_cobre: Rect2, na_horizontal: bool, duracoes: Dictionary[int, float]) -> void:
	zona = nova_zona
	cobre = o_que_cobre
	horizontal = na_horizontal
	segundos = duracoes


func mudar(novo: int, ate: float) -> void:
	estado = novo
	muda_em = ate


func seguinte() -> int:
	return (estado + 1) % Estado.size()


func esta_na_hora(tempo: float) -> bool:
	return muda_em > 0.0 and tempo >= muda_em


## Se este lugar está fechado agora.
func fecha(lugar: Vector2) -> bool:
	return estado == Estado.FECHADA and cobre.has_point(lugar)


## O lugar livre mais perto, em uma das duas pontas do caminho.
func margem(lugar: Vector2) -> Vector2:
	var antes: Vector2 = cobre.position - Vector2.ONE * FORA
	var depois: Vector2 = cobre.end + Vector2.ONE * FORA
	var meio: Vector2 = cobre.get_center()
	if horizontal:
		return Vector2(antes.x if lugar.x < meio.x else depois.x, lugar.y)
	return Vector2(lugar.x, antes.y if lugar.y < meio.y else depois.y)
