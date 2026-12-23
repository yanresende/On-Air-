extends RefCounted
## O prédio de um mapa, montado a partir de arte/layout.json. Mudar um estúdio ou um móvel de lugar
## lá muda também onde ele funciona. Tudo em pixels de uma tela de 960 x 540.

const Layout: GDScript = preload("res://dados/layout.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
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
## prateleiras e cobre o chão livre em volta delas. Os objetos ficam nas "fileiras" dele: a altura,
## e de onde até onde vai. Quem entra aparece em "entradas".
const MAPAS: Dictionary[String, Dictionary] = {
	"mapa_2_estudios": {
		"deposito": Vector2(238, 184),
		"fileiras": [[120, 0, 238], [180, 0, 238]],
		"entradas": [Vector2(430, 340), Vector2(530, 340), Vector2(330, 340), Vector2(630, 340)],
	},
	"mapa_3_estudios": {
		"deposito": Vector2(310, 184),
		"fileiras": [[54, 160, 310], [114, 160, 310], [138, 0, 150], [171, 90, 205], [171, 245, 310]],
		"entradas": [Vector2(645, 345), Vector2(645, 445), Vector2(645, 395), Vector2(645, 495)],
	},
}

## Dois objetos do depósito em alturas mais próximas que esta não podem ficar um na frente do outro.
const ALTURA_DA_FILEIRA: float = 30.0
const LARGURA_MINIMA: float = 24.0
const ESPACO_ENTRE_OBJETOS: float = 6.0
## Quantas arrumações são sorteadas até uma em que tudo cabe.
const TENTATIVAS: int = 100

## Objeto -> largura do desenho dele. Ler o arquivo a cada sorteio seria lento.
static var _larguras: Dictionary[int, float] = {}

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


## Sorteia onde cada objeto fica no depósito, sem um cobrir o outro. "ja_la" são os que ninguém tira
## do lugar.
func lugares_no_deposito(quais: Array[int], ja_la: Dictionary[int, Vector2], sorteio: RandomNumberGenerator) -> Dictionary[int, Vector2]:
	# Os largos primeiro, porque cabem em menos lugares.
	var em_ordem: Array[int] = quais.duplicate()
	em_ordem.sort_custom(func(a: int, b: int) -> bool: return _largura(a) > _largura(b) or (_largura(a) == _largura(b) and a < b))
	var melhor: Dictionary[int, Vector2] = {}
	var menos_apertados: int = quais.size() + 1
	for tentativa: int in TENTATIVAS:
		var lugares: Dictionary[int, Vector2] = ja_la.duplicate()
		var apertados: int = 0
		for id: int in em_ordem:
			var livres: Array[Vector2] = _vagas_para(id, lugares)
			if livres.is_empty():
				apertados += 1
				livres = _vagas_para(id, {} as Dictionary[int, Vector2])
			lugares[id] = livres[sorteio.randi_range(0, livres.size() - 1)]
		if apertados < menos_apertados:
			menos_apertados = apertados
			melhor = lugares
		if apertados == 0:
			break
	for id: int in ja_la:
		melhor.erase(id)
	return melhor


## Os lugares das fileiras em que o objeto cabe, de 2 em 2 pixels.
func _vagas_para(id: int, ocupados: Dictionary[int, Vector2]) -> Array[Vector2]:
	var livres: Array[Vector2] = []
	var metade: int = ceili(_largura(id) / 2.0)
	for fileira: Array in MAPAS[mapa]["fileiras"]:
		var y: float = deposito.position.y + fileira[0]
		# De onde até onde o meio do objeto não pode ficar.
		var proibidos: Array[Vector2] = []
		for outro: int in ocupados:
			if absf(ocupados[outro].y - y) < ALTURA_DA_FILEIRA:
				var perto: float = (_largura(id) + _largura(outro)) / 2.0 + ESPACO_ENTRE_OBJETOS
				proibidos.append(Vector2(ocupados[outro].x - perto, ocupados[outro].x + perto))
		for no_deposito: int in range(fileira[1] + metade, fileira[2] - metade + 1, 2):
			var x: float = deposito.position.x + no_deposito
			var cabe: bool = true
			for trecho: Vector2 in proibidos:
				if x > trecho.x and x < trecho.y:
					cabe = false
					break
			if cabe:
				livres.append(Vector2(x, y))
	return livres


static func _largura(objeto: int) -> float:
	if not _larguras.has(objeto):
		_larguras[objeto] = maxf((load(Objetos.TODOS[objeto]["sprite"]) as Texture2D).get_width(), LARGURA_MINIMA)
	return _larguras[objeto]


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
