extends RefCounted
## O mapa do protótipo, em pixels de uma tela de 960 x 540.

const CHAO: Rect2 = Rect2(30, 30, 900, 480)
const PALCO: Rect2 = Rect2(195, 45, 570, 180)
const DEPOSITO: Rect2 = Rect2(45, 330, 345, 165)
const OFICINA: Rect2 = Rect2(465, 360, 180, 135)
const CAMARIM: Rect2 = Rect2(720, 360, 195, 135)

## Lugares em que o botão de usar funciona.
const USO_PALCO: int = 1
const USO_CAMARIM: int = 2
const USO_OFICINA: int = 3
const AREAS_DE_USO: Dictionary[int, Rect2] = { USO_PALCO: PALCO, USO_CAMARIM: CAMARIM,
		USO_OFICINA: OFICINA }
const NOMES_DAS_AREAS: Dictionary[int, String] = { USO_PALCO: "Palco", USO_CAMARIM: "Camarim",
		USO_OFICINA: "Oficina" }

## As marcas do palco, da esquerda para a direita. O número é o que aparece no chão.
const MARCAS: Dictionary[int, Vector2] = {
	1: Vector2(307.5, 142.5),
	2: Vector2(480, 142.5),
	3: Vector2(652.5, 142.5),
}

const PONTOS_DE_ENTRADA: Array[Vector2] = [Vector2(420, 285), Vector2(540, 285),
		Vector2(300, 285), Vector2(660, 285)]

## Onde cada objeto começa no depósito. Os programas ficam misturados de propósito.
const LUGAR_DOS_OBJETOS: Dictionary[int, Vector2] = {
	4: Vector2(97.5, 375),
	3: Vector2(217.5, 375),
	5: Vector2(337.5, 375),
	6: Vector2(97.5, 457.5),
	1: Vector2(217.5, 457.5),
	2: Vector2(337.5, 457.5),
}

const MARCA_INICIAL_DA_CAMERA: int = 2
