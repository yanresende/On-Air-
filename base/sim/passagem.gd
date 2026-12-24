extends RefCounted
## Um caminho que abre e fecha: maré, trem, portão. Serve a qualquer mapa e não sabe o que ela é.
## Quem conduz decide a hora de cada mudança e a conta a todos; aqui só fica o que foi decidido.

enum Estado { ABERTA, AVISANDO, FECHADA }

## Quanto além da borda alguém é deixado.
const FORA: float = 4.0

## O caminho todo. Nada grande pode ser largado aqui.
var zona: Rect2
## O que fecha. Ninguém entra, e quem estava dentro é levado para fora.
var cobre: Rect2
## É um portão se tem salas: em vez de ter hora, abre com peso na placa ou quando não há ninguém em uma
## destas salas, para ninguém ficar preso.
var salas: Array[Rect2] = []
## Sem tamanho, o portão não tem placa.
var placa: Rect2 = Rect2()
## Se o caminho atravessa de um lado para o outro. Senão, atravessa de cima para baixo.
var horizontal: bool = true
## Quem fica dentro some com ela e volta quando abrir, no mesmo lugar, em vez de ir para fora. É um trem.
var leva_junto: bool = false
## Se quem está em cima anda com ela, além dos objetos.
var leva_gente: bool = true
## Estado -> quantos segundos dura.
var segundos: Dictionary[int, float] = {}
var estado: int = Estado.ABERTA
## Em que estado ela começa cada partida. Duas podem se alternar.
var comeca: int = Estado.ABERTA
## Quantas vezes já fechou e abriu de novo.
var voltas: int = 0
## A hora da próxima mudança, em segundos da partida. Zero se não vai mudar.
var muda_em: float = 0.0


func _init(nova_zona: Rect2, o_que_cobre: Rect2, na_horizontal: bool, duracoes: Dictionary[int, float]) -> void:
	zona = nova_zona
	cobre = o_que_cobre
	horizontal = na_horizontal
	segundos = duracoes


## "novas_voltas" vem de quem conduz, para quem chegou depois saber quantas foram.
func mudar(novo: int, ate: float, novas_voltas: int = voltas_ao_mudar(novo)) -> void:
	voltas = novas_voltas
	estado = novo
	muda_em = ate


## Quantas voltas terá ao passar agora para este estado.
func voltas_ao_mudar(novo: int) -> int:
	return voltas + int(estado == Estado.FECHADA and novo == Estado.ABERTA)


func e_portao() -> bool:
	return not salas.is_empty()


func seguinte() -> int:
	return (estado + 1) % Estado.size()


func esta_na_hora(tempo: float) -> bool:
	return muda_em > 0.0 and tempo >= muda_em


## Se este lugar está fechado agora.
func fecha(lugar: Vector2) -> bool:
	return estado == Estado.FECHADA and cobre.has_point(lugar)


func na_zona(lugar: Vector2) -> bool:
	return zona.has_point(lugar)


## Se aqui dá para pisar mesmo com água embaixo.
func segura(_lugar: Vector2) -> bool:
	return false


## Se o que está solto nela cai quando fecha.
## Se esta volta usa o texto "_virada" do aviso. Por padrão, uma volta sim, outra não.
func virada() -> bool:
	return voltas % 2 == 1


func derruba() -> bool:
	return true


## Se há uma barreira neste lugar, com a passagem em qualquer estado.
func barra(_lugar: Vector2) -> bool:
	return false


## O lugar ou, se há uma barreira nele, o mais perto fora dela.
func fora_da_barreira(lugar: Vector2) -> Vector2:
	return lugar


## Quanto ela girou desde a última chamada, em radianos.
func avancar(_tempo: float) -> float:
	return 0.0


## Onde fica, depois de girar tanto, o que estava neste lugar.
func girado(lugar: Vector2, _quanto: float) -> Vector2:
	return lugar


## Onde está agora o que estava neste lugar em "quando" e só foi levado por ela.
func levado_desde(lugar: Vector2, _quando: float) -> Vector2:
	return lugar


## O lugar livre mais perto, em uma das duas pontas do caminho.
func margem(lugar: Vector2) -> Vector2:
	var antes: Vector2 = cobre.position - Vector2.ONE * FORA
	var depois: Vector2 = cobre.end + Vector2.ONE * FORA
	var meio: Vector2 = cobre.get_center()
	if horizontal:
		return Vector2(antes.x if lugar.x < meio.x else depois.x, lugar.y)
	return Vector2(lugar.x, antes.y if lugar.y < meio.y else depois.y)
