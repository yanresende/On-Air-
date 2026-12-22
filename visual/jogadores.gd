extends Node2D
## Os jogadores. O desta tela tem um anel branco nos pés, e quem está no quadro da câmera ganha
## uma moldura: amarela se está atuando com fôlego, vermelha se não.

const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const COR_NO_QUADRO: Color = Color("#e8323c")
const COR_ATUANDO: Color = Color("#ffd23f")
const SOMBRA: Color = Color(0.17, 0.12, 0.2, 0.35)
## Andar menos que isto entre dois quadros, em pixels, não vira o jogador.
const PASSO_MINIMO: float = 0.3
## Na diagonal, só troca de lado se o outro eixo for bem maior.
const FOLGA_DA_DIAGONAL: float = 1.3

var _vagas: Dictionary[int, int] = {}
var _meu_id: int = 0
var _no_quadro: Array[int] = []
var _atuando: Array[int] = []
var _carregando: Array[int] = []
## Jogador -> parte do fôlego que resta, de 0 a 1.
var _folegos: Dictionary[int, float] = {}
var _relogio: float = 0.0
var _bonecos: Dictionary[int, Node2D] = {}
## Jogador -> "frente", "costas", "esquerda" ou "direita".
var _lados: Dictionary[int, String] = {}
var _anteriores: Dictionary[int, Vector2] = {}
var _texturas: Dictionary[String, Texture2D] = {}


func mostrar(posicoes: Dictionary[int, Vector2], vagas: Dictionary[int, int], meu_id: int, no_quadro: Array[int],
		atuando: Array[int], carregando: Array[int], folegos: Dictionary[int, float], delta: float) -> void:
	_vagas = vagas
	_meu_id = meu_id
	_no_quadro = no_quadro
	_atuando = atuando
	_carregando = carregando
	_folegos = folegos
	_relogio += delta
	for id: int in _bonecos.keys():
		if not posicoes.has(id):
			_bonecos[id].queue_free()
			_bonecos.erase(id)
			_lados.erase(id)
			_anteriores.erase(id)
	for id: int in posicoes:
		if not _bonecos.has(id):
			_bonecos[id] = Node2D.new()
			_bonecos[id].draw.connect(_desenhar.bind(id))
			add_child(_bonecos[id])
		_virar(id, posicoes[id] - _anteriores.get(id, posicoes[id]))
		_anteriores[id] = posicoes[id]
		_bonecos[id].position = posicoes[id].round()
		_bonecos[id].queue_redraw()


func _virar(id: int, andou: Vector2) -> void:
	if id in _atuando or not _lados.has(id):
		_lados[id] = "frente"
	if andou.length() < PASSO_MINIMO or id in _atuando:
		return
	var de_lado: bool = _lados[id] in ["esquerda", "direita"]
	var x: float = absf(andou.x) * (FOLGA_DA_DIAGONAL if de_lado else 1.0)
	var y: float = absf(andou.y) * (1.0 if de_lado else FOLGA_DA_DIAGONAL)
	if x > y:
		_lados[id] = "direita" if andou.x > 0.0 else "esquerda"
	else:
		_lados[id] = "frente" if andou.y > 0.0 else "costas"


func _desenhar(id: int) -> void:
	var boneco: Node2D = _bonecos[id]
	var atua: bool = id in _atuando
	boneco.draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 0.4))
	boneco.draw_circle(Vector2.ZERO, 15.0, SOMBRA)
	if id == _meu_id:
		boneco.draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 40, Color.WHITE, 3.0)
	boneco.draw_set_transform(Vector2.ZERO)
	# Atuar ainda não tem desenho próprio: o jogador acena com os braços para cima.
	var textura: Texture2D = _textura(id, atua or id in _carregando)
	var pulo: float = roundf(absf(sin(_relogio * 10.0)) * 4.0) if atua else 0.0
	boneco.draw_texture(textura, Vector2(-textura.get_width() / 2, -textura.get_height() - pulo))
	if id in _no_quadro:
		var seguro: bool = atua and _folegos[id] > 0.0
		boneco.draw_rect(Ajustes.CORPO_DO_JOGADOR.grow(4.0), COR_ATUANDO if seguro else COR_NO_QUADRO, false, 2.0)
	if _folegos[id] < 1.0:
		boneco.draw_rect(Rect2(-17, 7, 34, 6), Color("#2b1e34"))
		boneco.draw_rect(Rect2(-16, 8, roundf(32.0 * _folegos[id]), 4), COR_ATUANDO)


func _textura(id: int, bracos_para_cima: bool) -> Texture2D:
	var nome: String = "personagens/%s_%s%s" % [Cores.da_vaga(_vagas[id])["sprite"], _lados[id],
			"_carregando" if bracos_para_cima else ""]
	if not _texturas.has(nome):
		_texturas[nome] = load(Layout.SPRITES % nome)
	return _texturas[nome]
