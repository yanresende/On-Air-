extends RefCounted
## O mapa do protótipo, em pixels de uma tela de 1280 x 720.

const CHAO: Rect2 = Rect2(40, 40, 1200, 640)
const PALCO: Rect2 = Rect2(260, 60, 760, 240)
const DEPOSITO: Rect2 = Rect2(60, 440, 460, 220)
const OFICINA: Rect2 = Rect2(620, 480, 240, 180)
const CAMARIM: Rect2 = Rect2(960, 480, 260, 180)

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
	1: Vector2(410, 190),
	2: Vector2(640, 190),
	3: Vector2(870, 190),
}

const PONTOS_DE_ENTRADA: Array[Vector2] = [Vector2(560, 380), Vector2(720, 380),
		Vector2(400, 380), Vector2(880, 380)]

## Onde cada objeto começa no depósito. Os programas ficam misturados de propósito.
const LUGAR_DOS_OBJETOS: Dictionary[int, Vector2] = {
	4: Vector2(130, 500),
	3: Vector2(290, 500),
	5: Vector2(450, 500),
	6: Vector2(130, 610),
	1: Vector2(290, 610),
	2: Vector2(450, 610),
}

const MARCA_INICIAL_DA_CAMERA: int = 2
