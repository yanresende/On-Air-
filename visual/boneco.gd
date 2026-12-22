extends RefCounted
## Anima um personagem a partir de um sprite parado: recorta as pernas e os braços e move cada
## parte. Vale para todos os sprites de arte/sprites/personagens, que têm o mesmo molde.

const TAMANHO: Vector2 = Vector2(32, 50)
## A linha onde acaba a roupa e começam as pernas.
const CINTURA: float = 42.0
const PERNA_ESQUERDA: Rect2 = Rect2(8, 42, 8, 8)
const PERNA_DIREITA: Rect2 = Rect2(16, 42, 8, 8)
const PASSOS: int = 4
## Quantos pixels o personagem anda em cada quadro do passo.
const PIXELS_POR_QUADRO: float = 18.0


class Pose:
	## Quanto o corpo desce, com a cabeça e os braços.
	var corpo: float = 0.0
	var esquerda: Vector2 = Vector2.ZERO
	var direita: Vector2 = Vector2.ZERO


static func parado(relogio: float) -> Pose:
	var pose: Pose = Pose.new()
	pose.corpo = 1.0 if fmod(relogio, 1.2) > 0.6 else 0.0
	return pose


## "distancia" é quanto já andou. Um pé sobe de cada vez, com os dois no chão entre um e outro.
static func andando(distancia: float, de_lado: bool) -> Pose:
	var pose: Pose = Pose.new()
	var quadro: int = floori(distancia / PIXELS_POR_QUADRO) % PASSOS
	var no_chao: bool = quadro % 2 == 1
	pose.corpo = 1.0 if no_chao else 0.0
	if de_lado:
		var abertura: float = 2.0 if no_chao else -3.0
		pose.esquerda.x = -abertura
		pose.direita.x = abertura
	if quadro == 0:
		pose.esquerda.y = -3.0
	elif quadro == 2:
		pose.direita.y = -3.0
	return pose


## "pes" é o centro da base. A metade esquerda do corpo sai de uma textura e a direita de outra,
## para cada braço poder estar em cima ou embaixo.
static func desenhar(onde: Node2D, pes: Vector2, metade_esquerda: Texture2D, metade_direita: Texture2D, pose: Pose) -> void:
	var canto: Vector2 = pes - Vector2(TAMANHO.x / 2.0, TAMANHO.y)
	_parte(onde, canto + pose.esquerda, metade_esquerda, PERNA_ESQUERDA)
	_parte(onde, canto + pose.direita, metade_direita, PERNA_DIREITA)
	var metade: Vector2 = Vector2(TAMANHO.x / 2.0, CINTURA)
	_parte(onde, canto + Vector2(0, pose.corpo), metade_esquerda, Rect2(Vector2.ZERO, metade))
	_parte(onde, canto + Vector2(0, pose.corpo), metade_direita, Rect2(Vector2(metade.x, 0), metade))


static func _parte(onde: Node2D, canto: Vector2, textura: Texture2D, parte: Rect2) -> void:
	onde.draw_texture_rect_region(textura, Rect2(canto + parte.position, parte.size), parte)
