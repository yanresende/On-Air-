extends RefCounted
## Um lugar que leva quem pisa nele até outro ponto, em um tempo fixo, sem que ele possa andar no
## caminho: um canhão que atira longe, um escorregador que só desce. Quem chega onde já há alguém
## pode derrubá-lo. Não sabe o que é circo: só zona, destino e segundos.

var zona: Rect2
var destino: Vector2
var segundos: float
## Se quem chega derruba quem está no destino.
var derruba: bool = false
## Até que distância do destino quem está lá é derrubado.
var raio_do_pouso: float = 28.0


func _init(nova_zona: Rect2, novo_destino: Vector2, duracao: float, derruba_no_pouso: bool) -> void:
	zona = nova_zona
	destino = novo_destino
	segundos = duracao
	derruba = derruba_no_pouso


## Onde está, nesta hora, quem saiu de "origem" em "inicio".
func no_caminho(origem: Vector2, inicio: float, tempo: float) -> Vector2:
	return origem.lerp(destino, clampf((tempo - inicio) / segundos, 0.0, 1.0))


func chegou(inicio: float, tempo: float) -> bool:
	return tempo - inicio >= segundos
