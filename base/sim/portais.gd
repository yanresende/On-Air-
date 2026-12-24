extends "res://base/sim/passagem.gd"
## Portais que ligam salas sem corredor. Cada portal leva a outro, conforme a combinação da volta.
## Ligados, avisam a troca e se apagam um instante; na volta seguinte, a combinação é outra.
## Quem pisa em um portal ligado sai na frente do par dele; o que é largado nele também atravessa.

## Quanto à frente do portal de chegada, rumo ao meio da sala dele, se sai.
const A_FRENTE: float = 40.0

## Onde fica cada portal.
var portais: Array[Rect2] = []
## A sala de cada portal, para saber para que lado se sai.
var salas_dos_portais: Array[Rect2] = []
## Cada combinação é uma lista de pares de índices de portais. A volta escolhe a combinação.
var combinacoes: Array[Array] = []


func _init(novos_portais: Array[Rect2], suas_salas: Array[Rect2], novas_combinacoes: Array[Array],
		duracoes: Dictionary[int, float]) -> void:
	super(Rect2(), Rect2(), true, duracoes)
	portais = novos_portais
	salas_dos_portais = suas_salas
	combinacoes = novas_combinacoes
	leva_gente = false


## Apagados durante a troca.
func ligados() -> bool:
	return estado != Estado.FECHADA


## Para onde leva o portal nesta volta, ou -1 se ele não tem par nela.
func par(portal: int, volta: int = voltas) -> int:
	for dupla: Array in combinacoes[volta % combinacoes.size()]:
		if dupla[0] == portal:
			return dupla[1]
		if dupla[1] == portal:
			return dupla[0]
	return -1


## Para onde vai levar depois da troca, para o aviso.
func proximo_par(portal: int) -> int:
	return par(portal, voltas + 1)


## O portal neste lugar, ou -1.
func portal_em(lugar: Vector2) -> int:
	for i: int in portais.size():
		if portais[i].has_point(lugar):
			return i
	return -1


## Onde sai quem entra neste portal agora, ou o próprio lugar se ele não leva a nada.
func saida(portal: int, lugar: Vector2) -> Vector2:
	var destino: int = par(portal)
	if destino == -1 or not ligados():
		return lugar
	var centro: Vector2 = portais[destino].get_center()
	var rumo: Vector2 = (salas_dos_portais[destino].get_center() - centro).normalized()
	return centro + rumo * A_FRENTE


## Nunca fecha lugar nenhum: quem está nele atravessa.
func fecha(_lugar: Vector2) -> bool:
	return false


func derruba() -> bool:
	return false
