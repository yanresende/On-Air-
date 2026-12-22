extends RefCounted
## O prédio de um mapa, montado a partir de arte/layout.json. Mudar um estúdio ou um móvel de lugar
## lá muda também onde ele funciona. Tudo em pixels de uma tela de 960 x 540.

const Layout: GDScript = preload("res://dados/layout.gd")
## Os números pintados no chão de cada palco. Na partida, cada marca tem um id próprio, com o
## número do estúdio na frente: 23 é a marca 3 do estúdio 2.
const MARCAS_DO_PALCO: Array[int] = [1, 2, 3]
const MARCA_DO_MEIO: int = 2
## Onde a câmera fica antes da primeira partida.
const MARCA_INICIAL_DA_CAMERA: int = 12

## Lugares em que o botão de usar funciona.
const USO_PALCO_1: int = 1
const USO_CAMARIM: int = 2
const USO_OFICINA: int = 3
const USO_PALCO_2: int = 4
const USO_PALCO_3: int = 5
## Número do estúdio -> área de atuar no palco dele.
const USOS_DO_PALCO: Dictionary[int, int] = { 1: USO_PALCO_1, 2: USO_PALCO_2, 3: USO_PALCO_3 }
const NOMES_DAS_AREAS: Dictionary[int, String] = { USO_PALCO_1: "Estúdio 1", USO_PALCO_2: "Estúdio 2",
		USO_PALCO_3: "Estúdio 3", USO_CAMARIM: "Camarim", USO_OFICINA: "Oficina" }

## Quanto uma estação alcança atrás e na frente da base dos móveis dela.
const ATRAS_DO_MOVEL: float = 16.0
const NA_FRENTE_DO_MOVEL: float = 34.0
## O que muda de um mapa para outro e não está no desenho. O depósito começa no canto das
## prateleiras e cobre o chão livre em volta delas. Quem entra aparece em "entradas".
const MAPAS: Dictionary[String, Dictionary] = {
	"mapa_2_estudios": {
		"deposito": Vector2(238, 184),
		"entradas": [Vector2(430, 340), Vector2(530, 340), Vector2(330, 340), Vector2(630, 340)],
	},
	"mapa_3_estudios": {
		"deposito": Vector2(310, 184),
		"entradas": [Vector2(645, 345), Vector2(645, 445), Vector2(645, 395), Vector2(645, 495)],
	},
}

var mapa: String
## Onde os pés de alguém podem estar. Em cima ficam as paredes do prédio.
var chao: Rect2 = Rect2(0, 96, 960, 440)
## Número do estúdio -> canto do painel de fundo dele.
var estudios: Dictionary[int, Vector2]
## Os painéis de fundo não deixam passar.
var paredes: Array[Rect2]
## Número do estúdio -> palco.
var palcos: Dictionary[int, Rect2]
var deposito: Rect2
var camarim: Rect2
var oficina: Rect2
var areas_de_uso: Dictionary[int, Rect2] = {}
## Id da marca -> onde fica o objeto encaixado nela.
var marcas: Dictionary[int, Vector2]
## Id da marca -> o meio do quadro da câmera parada nela.
var quadros: Dictionary[int, Vector2]
var pontos_de_entrada: Array[Vector2] = []


func _init(qual: String) -> void:
	mapa = qual
	estudios = Layout.estudios(mapa)
	paredes = _paineis()
	palcos = _palcos()
	deposito = Rect2(_na_frente_de(["bastidor/prateleira_a", "bastidor/prateleira_b"]).position,
			MAPAS[mapa]["deposito"])
	camarim = _na_frente_de(["bastidor/arara", "bastidor/camarim"])
	oficina = _na_frente_de(["bastidor/bancada_conserto"])
	for estudio: int in palcos:
		areas_de_uso[USOS_DO_PALCO[estudio]] = palcos[estudio]
	areas_de_uso[USO_CAMARIM] = camarim
	areas_de_uso[USO_OFICINA] = oficina
	marcas = _nos_estudios(Layout.bases_das_marcas())
	quadros = _nos_estudios(Layout.centros_da_moldura())
	pontos_de_entrada.assign(MAPAS[mapa]["entradas"])


static func id_da_marca(estudio: int, marca: int) -> int:
	return estudio * 10 + marca


## O número pintado no chão.
static func numero_da_marca(id: int) -> int:
	return id % 10


static func estudio_da_marca(id: int) -> int:
	@warning_ignore("integer_division")
	return id / 10


static func marcas_do_estudio(estudio: int) -> Array[int]:
	var ids: Array[int] = []
	for marca: int in MARCAS_DO_PALCO:
		ids.append(id_da_marca(estudio, marca))
	return ids


func _paineis() -> Array[Rect2]:
	var lista: Array[Rect2] = []
	for canto: Vector2 in estudios.values():
		lista.append(Rect2(canto, Layout.tamanho("painel")))
	return lista


func _palcos() -> Dictionary[int, Rect2]:
	var lugares: Dictionary[int, Rect2] = {}
	for estudio: int in estudios:
		lugares[estudio] = Rect2(estudios[estudio] + Vector2(0, Layout.medida("palco_y_no_modulo")),
				Layout.tamanho("palco"))
	return lugares


func _nos_estudios(no_modulo: Dictionary[int, Vector2]) -> Dictionary[int, Vector2]:
	var lugares: Dictionary[int, Vector2] = {}
	for estudio: int in estudios:
		for marca: int in no_modulo:
			lugares[id_da_marca(estudio, marca)] = estudios[estudio] + no_modulo[marca]
	return lugares


## O chão em volta da base de todos os móveis com estes sprites.
func _na_frente_de(sprites: Array[String]) -> Rect2:
	var area: Rect2 = Rect2()
	for movel: Dictionary in Layout.moveis(mapa):
		if movel["sprite"] in sprites:
			var largura: float = Layout.largura_do_sprite(movel["sprite"])
			var parte: Rect2 = Rect2(movel["base"] - Vector2(largura / 2.0, ATRAS_DO_MOVEL),
					Vector2(largura, ATRAS_DO_MOVEL + NA_FRENTE_DO_MOVEL))
			area = area.merge(parte) if area.has_area() else parte
	return area
