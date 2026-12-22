extends RefCounted
## Números de balanceamento.

## Pixels por segundo.
const VELOCIDADE_DO_JOGADOR: float = 320.0
const TAMANHO_DO_JOGADOR: float = 48.0
## Chão da sala. Precisa bater com visual/sala.tscn.
const CHAO: Rect2 = Rect2(40, 40, 1200, 640)
const PONTOS_DE_ENTRADA: Array[Vector2] = [Vector2(440, 360), Vector2(840, 360)]
