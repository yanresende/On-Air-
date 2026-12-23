extends Node2D
## O prédio: chão, parede, estúdios e móveis, nos lugares de arte/layout.json.
## Os estúdios e os móveis entram na mesma ordem de profundidade dos jogadores.

const Dados: GDScript = preload("res://dados/estudio.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const EstudioDeTv: GDScript = preload("res://visual/estudio_de_tv.gd")
const CENA_DO_ESTUDIO: PackedScene = preload("res://visual/estudio_de_tv.tscn")
const TELA: Vector2 = Vector2(960, 540)
const LADRILHO: int = 32
const CHAO: Array[Color] = [Color("#5d6a8c"), Color("#586488")]
const REJUNTE: Color = Color("#4f5a7c")
const PAREDE: Color = Color("#3b3160")
const PAREDE_ESCURA: Color = Color("#322952")
const PAREDE_CLARA: Color = Color("#453a6e")
const CONTORNO: Color = Color("#2b1e34")
const FIM_DA_PAREDE: float = 85.0
## As listras em volta de onde se conserta, monta e troca a roupa.
const LISTRA_CLARA: Color = Color("#ffd23f")
const LARGURA_DA_FAIXA: int = 5
const LARGURA_DA_LISTRA: int = 6
## Mapa -> estúdio -> o caminho pintado no chão até ele.
const SETAS: Dictionary[String, Dictionary] = {
	"mapa_2_estudios": {
		1: [Vector2(400, 271), Vector2(400, 222), Vector2(318, 222)],
		2: [Vector2(561, 299), Vector2(561, 440), Vector2(643, 440)],
	},
	"mapa_3_estudios": {
		1: [Vector2(420, 271), Vector2(420, 222), Vector2(318, 222)],
		2: [Vector2(540, 271), Vector2(540, 222), Vector2(643, 222)],
		3: [Vector2(301, 300), Vector2(301, 440), Vector2(317, 440)],
	},
}

## Número -> estúdio.
var estudios: Dictionary[int, EstudioDeTv] = {}
## Os móveis desenhados.
var _moveis: Array[Sprite2D] = []
var _predio: Dados


func _ready() -> void:
	montar(Fases.mapa(Fases.PRIMEIRA))


## Troca os estúdios e os móveis pelos deste prédio.
func montar(predio: Dados) -> void:
	if predio == _predio:
		return
	_predio = predio
	for antigo: Node in get_children():
		antigo.free()
	estudios.clear()
	_moveis.clear()
	queue_redraw()
	for numero: int in _predio.estudios:
		var estudio: EstudioDeTv = CENA_DO_ESTUDIO.instantiate()
		estudio.numero = numero
		estudio.position = _predio.estudios[numero]
		add_child(estudio)
		estudios[numero] = estudio
	for movel: Dictionary in Layout.moveis(_predio.mapa):
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = load(Layout.SPRITES % movel["sprite"])
		sprite.centered = false
		sprite.offset = Vector2(-sprite.texture.get_width() / 2, -sprite.texture.get_height())
		sprite.position = movel["base"]
		add_child(sprite)
		_moveis.append(sprite)


## Some com os enfeites iguais a um objeto da fase, para ninguém tentar pegar o errado.
func esconder_iguais(sprites: Array[String]) -> void:
	for movel: Sprite2D in _moveis:
		movel.visible = movel.texture.resource_path not in sprites


func _draw() -> void:
	for y: int in range(0, int(TELA.y), LADRILHO):
		for x: int in range(0, int(TELA.x), LADRILHO):
			@warning_ignore("integer_division")
			draw_rect(Rect2(x, y, LADRILHO, LADRILHO), CHAO[(x / LADRILHO + y / LADRILHO) % 2])
			draw_rect(Rect2(x, y, LADRILHO, 1), REJUNTE)
			draw_rect(Rect2(x, y, 1, LADRILHO), REJUNTE)
	draw_rect(Rect2(0, 0, TELA.x, FIM_DA_PAREDE), PAREDE)
	for x: int in range(0, int(TELA.x), LADRILHO):
		draw_rect(Rect2(x, 0, 1, 74), PAREDE_ESCURA)
		draw_rect(Rect2(x + 1, 0, 1, 74), PAREDE_CLARA)
	draw_rect(Rect2(0, 40, TELA.x, 2), PAREDE_ESCURA)
	draw_rect(Rect2(0, 74, TELA.x, 1), Color("#5a4a86"))
	draw_rect(Rect2(0, 75, TELA.x, 5), Color("#2b2348"))
	draw_rect(Rect2(0, 80, TELA.x, FIM_DA_PAREDE - 80), CONTORNO)
	var setas: Dictionary = SETAS[_predio.mapa]
	for numero: int in setas:
		_desenhar_seta(setas[numero], Layout.cor_do_estudio(numero))


	for area: Rect2 in [_predio.oficina, _predio.camarim]:
		_desenhar_faixa(area)


## Listras inclinadas na borda, por dentro: com os pés ali, o botão de usar funciona.
func _desenhar_faixa(area: Rect2) -> void:
	draw_rect(area, Color(LISTRA_CLARA, 0.1))
	var largura: int = int(area.size.x)
	var altura: int = int(area.size.y)
	for y: int in altura:
		if y < LARGURA_DA_FAIXA or y >= altura - LARGURA_DA_FAIXA:
			_desenhar_listras(area.position, 0, largura, y)
		else:
			_desenhar_listras(area.position, 0, LARGURA_DA_FAIXA, y)
			_desenhar_listras(area.position, largura - LARGURA_DA_FAIXA, largura, y)


## Uma linha de pixels, de "de" até antes de "ate", trocando de cor a cada listra.
func _desenhar_listras(canto: Vector2, de: int, ate: int, y: int) -> void:
	var x: int = de
	while x < ate:
		var fim: int = mini(x + LARGURA_DA_LISTRA - (x + y) % LARGURA_DA_LISTRA, ate)
		@warning_ignore("integer_division")
		var clara: bool = (x + y) / LARGURA_DA_LISTRA % 2 == 0
		draw_rect(Rect2(canto + Vector2(x, y), Vector2(fim - x, 1)), LISTRA_CLARA if clara else CONTORNO)
		x = fim


func _desenhar_seta(caminho: Array, cor: Color) -> void:
	for i: int in caminho.size() - 1:
		var trecho: Rect2 = Rect2(caminho[i], Vector2.ZERO).expand(caminho[i + 1]).grow(2.0)
		draw_rect(trecho, cor)
	var ponta: Vector2 = caminho[-1]
	var frente: Vector2 = (ponta - caminho[-2]).normalized()
	var lado: Vector2 = frente.orthogonal() * 8.0
	draw_colored_polygon(PackedVector2Array([ponta + frente * 11.0, ponta + lado, ponta - lado]), cor)
