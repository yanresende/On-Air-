extends "res://visual/desenho.gd"
## O prédio: chão, parede, estúdios e móveis, nos lugares de arte/layout.json.
## Os estúdios e os móveis entram na mesma ordem de profundidade dos jogadores.

const Dados: GDScript = preload("res://dados/estudio.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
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
const FIM_DA_PAREDE: float = 85.0
const FAIXA_DA_ZONA: Texture2D = preload("res://arte/partida/interface/faixa_zona.png")
const MARGEM_DA_FAIXA: float = 4.0
const COR_DA_VAGA: Color = Color("#c3cade")
const CANTO_DA_VAGA: Vector2 = Vector2(9, 2)
const LADO_DA_VAGA: Vector2 = Vector2(2, 5)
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
## Objeto -> a vaga dele no depósito. Continua marcada quando alguém o leva.
var _vagas: Dictionary[int, Rect2] = {}
var _borda: StyleBoxTexture = StyleBoxTexture.new()


func _ready() -> void:
	_borda.texture = FAIXA_DA_ZONA
	_borda.set_texture_margin_all(MARGEM_DA_FAIXA)
	_borda.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	_borda.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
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
	_vagas.clear()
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


## Marca no chão onde o depósito pôs cada objeto.
func mostrar_vagas(objetos: Dictionary[int, Mundo.Objeto]) -> void:
	for id: int in _vagas.keys():
		if not objetos.has(id):
			_vagas.erase(id)
			queue_redraw()
	for id: int in objetos:
		var objeto: Mundo.Objeto = objetos[id]
		if objeto.guardado or objeto.voo != null or objeto.dono != Mundo.NENHUM or not _predio.esta_na_fileira(objeto.posicao):
			continue
		var vaga: Rect2 = Dados.vaga(id, objeto.posicao)
		if _vagas.get(id, Rect2()) == vaga:
			continue
		# A vaga vazia de outro sai de baixo desta.
		for outro: int in _vagas.keys():
			if _vagas[outro].intersects(vaga):
				_vagas.erase(outro)
		_vagas[id] = vaga
		queue_redraw()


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
	_desenhar_zona(_predio.deposito, "DEPÓSITO")
	_desenhar_zona(_predio.camarim, "CAMARIM")
	_desenhar_zona(_predio.oficina, "OFICINA")
	for vaga: Rect2 in _vagas.values():
		_desenhar_vaga(vaga)


## As listras cercam onde a ação funciona, e a placa diz o que é.
func _desenhar_zona(area: Rect2, nome: String) -> void:
	draw_style_box(_borda, area)
	var placa: Rect2 = Rect2(0, area.end.y - 9.0, _largura(nome) + 16.0, 15)
	placa.position.x = roundf(area.get_center().x - placa.size.x / 2.0)
	_caixa(placa, CONTORNO)
	_caixa(placa.grow(-1.0), AMARELO)
	_letras(Vector2(_meio(placa, nome), placa.position.y + 5), nome, CONTORNO)


## Os quatro cantos de uma vaga do depósito.
func _desenhar_vaga(vaga: Rect2) -> void:
	for x: float in [0.0, 1.0]:
		for y: float in [0.0, 1.0]:
			var canto: Vector2 = vaga.position + vaga.size * Vector2(x, y)
			draw_rect(Rect2(canto - CANTO_DA_VAGA * Vector2(x, y), CANTO_DA_VAGA), COR_DA_VAGA)
			draw_rect(Rect2(canto - LADO_DA_VAGA * Vector2(x, y), LADO_DA_VAGA), COR_DA_VAGA)


func _desenhar_seta(caminho: Array, cor: Color) -> void:
	for i: int in caminho.size() - 1:
		var trecho: Rect2 = Rect2(caminho[i], Vector2.ZERO).expand(caminho[i + 1]).grow(2.0)
		draw_rect(trecho, cor)
	var ponta: Vector2 = caminho[-1]
	var frente: Vector2 = (ponta - caminho[-2]).normalized()
	var lado: Vector2 = frente.orthogonal() * 8.0
	draw_colored_polygon(PackedVector2Array([ponta + frente * 11.0, ponta + lado, ponta - lado]), cor)
