extends "res://base/sim/passagem.gd"
## Um chão que inclina: fica reto, avisa e inclina para um lado; depois reto de novo, avisa e inclina
## para o outro. Inclinado, o que está solto nele escorrega para o lado baixo, e quem anda é empurrado.
## Não fecha lugar nenhum: "fechada" é só inclinada.

## Um salto do relógio, em quem acabou de entrar, não empurra nada.
const MAIOR_SALTO: float = 0.25

## Onde o chão inclina. O que está fora não escorrega.
var chao: Rect2
## Onde nada escorrega mesmo dentro do chão, como as prateleiras do depósito.
var presos: Array[Rect2] = []
## Em pixels por segundo.
var empurrao_de_gente: float
var velocidade_dos_objetos: float
## Para que lado inclina na primeira vez: -1 para a esquerda, 1 para a direita.
var primeiro_lado: float = -1.0
## Se não vazia, o lado de cada volta, em ordem, e depois de novo: rajadas de vento que não alternam.
var lados: Array[float] = []
## O que escorrega passa da borda do chão em vez de parar nela, e cai onde não há chão.
var cai_pela_borda: bool = false
var _agora: float = 0.0


func _init(novo_chao: Rect2, empurrao: float, deslize: float, duracoes: Dictionary[int, float]) -> void:
	super(Rect2(), Rect2(), true, duracoes)
	chao = novo_chao
	empurrao_de_gente = empurrao
	velocidade_dos_objetos = deslize


## Para que lado inclina, ou vai inclinar, nesta volta: -1 para a esquerda, 1 para a direita.
func lado() -> float:
	if not lados.is_empty():
		return lados[voltas % lados.size()]
	return primeiro_lado * (1.0 if voltas % 2 == 0 else -1.0)


func virada() -> bool:
	return lado() != (lados[0] if not lados.is_empty() else primeiro_lado)


func inclinada() -> bool:
	return estado == Estado.FECHADA


## Se o que está solto neste lugar escorrega.
func escorrega(lugar: Vector2) -> bool:
	return chao.has_point(lugar) and not presos.any(func(area: Rect2) -> bool: return area.has_point(lugar))


## Quantos segundos inclinada se passaram desde a última chamada.
func avancar(tempo: float) -> float:
	var passou: float = tempo - _agora
	_agora = tempo
	if passou <= 0.0 or passou > MAIOR_SALTO or not inclinada():
		return 0.0
	return passou


## Nunca fecha: inclinada, ainda se anda por ela.
func fecha(_lugar: Vector2) -> bool:
	return false


func derruba() -> bool:
	return false
