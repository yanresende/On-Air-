extends Node2D
## Os jogadores. O desta tela tem um anel branco nos pés. Se todos são desta tela, cada um tem um
## anel da própria cor. Quem está no quadro da câmera ganha
## uma moldura: amarela se está atuando com fôlego, vermelha se não. Cada um anda, carrega, atua
## pulando de frente e usa as estações com uma ferramenta na mão.

const Boneco: GDScript = preload("res://visual/boneco.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const COR_NO_QUADRO: Color = Color("#e8323c")
const COR_ATUANDO: Color = Color("#ffd23f")
const SOMBRA: Color = Color(0.17, 0.12, 0.2, 0.35)
## Andar menos que isto entre dois quadros, em pixels, não vira o jogador.
const PASSO_MINIMO: float = 0.3
## Quem para de se mover ainda termina o passo, para o pé não tremer com a rede.
const SEGUNDOS_ATE_PARAR: float = 0.08
## Quanto cada braço fica em cima ou embaixo.
const SEGUNDOS_DO_ACENO: float = 0.16
const CONTORNO: Color = Color("#2b1e34")
const CABO: Color = Color("#b5793f")
const METAL: Color = Color("#c9d1e0")
const CERDAS: Color = Color("#ff9ebb")
## Na diagonal, só troca de lado se o outro eixo for bem maior.
const FOLGA_DA_DIAGONAL: float = 1.3

## Jogador -> para onde ele vai ou empurra. Só os que esta tela conhece; os outros viram ao andar.
var olhares: Dictionary[int, Vector2] = {}
## Onde ficam as estações.
var predio: Estudio
var _vagas: Dictionary[int, int] = {}
var _meu_id: int = 0
var _todos_daqui: bool = false
var _no_quadro: Array[int] = []
var _atuando: Array[int] = []
var _carregando: Array[int] = []
## Jogador -> a área que está usando.
var _usos: Dictionary[int, int] = {}
## Jogador -> parte do fôlego que resta, de 0 a 1.
var _folegos: Dictionary[int, float] = {}
var _relogio: float = 0.0
var _bonecos: Dictionary[int, Node2D] = {}
## Jogador -> "frente", "costas", "esquerda" ou "direita".
var _lados: Dictionary[int, String] = {}
var _anteriores: Dictionary[int, Vector2] = {}
## Jogador -> quanto já andou, e quanto falta para a animação parar.
var _distancias: Dictionary[int, float] = {}
var _faltas_para_parar: Dictionary[int, float] = {}
var _texturas: Dictionary[String, Texture2D] = {}


func mostrar(posicoes: Dictionary[int, Vector2], vagas: Dictionary[int, int], meu_id: int, no_quadro: Array[int],
		atuando: Array[int], carregando: Array[int], usos: Dictionary[int, int],
		folegos: Dictionary[int, float], delta: float, todos_daqui: bool = false) -> void:
	_todos_daqui = todos_daqui
	_vagas = vagas
	_meu_id = meu_id
	_no_quadro = no_quadro
	_atuando = atuando
	_carregando = carregando
	_usos = usos
	_folegos = folegos
	_relogio += delta
	for id: int in _bonecos.keys():
		if not posicoes.has(id):
			_bonecos[id].queue_free()
			_bonecos.erase(id)
			_lados.erase(id)
			_anteriores.erase(id)
			_distancias.erase(id)
			_faltas_para_parar.erase(id)
	for id: int in posicoes:
		if not _bonecos.has(id):
			_bonecos[id] = Node2D.new()
			_bonecos[id].draw.connect(_desenhar.bind(id))
			add_child(_bonecos[id])
		var andou: Vector2 = posicoes[id] - _anteriores.get(id, posicoes[id])
		_virar(id, andou, posicoes[id])
		_distancias[id] = _distancias.get(id, 0.0) + andou.length()
		_faltas_para_parar[id] = (SEGUNDOS_ATE_PARAR if andou.length() >= PASSO_MINIMO
				else maxf(_faltas_para_parar.get(id, 0.0) - delta, 0.0))
		_anteriores[id] = posicoes[id]
		_bonecos[id].position = posicoes[id].round()
		_bonecos[id].queue_redraw()


## Quem usa uma estação olha para ela.
func _virar(id: int, andou: Vector2, onde: Vector2) -> void:
	if _estacao(id) != 0:
		_lados[id] = "costas" if onde.y >= predio.areas_de_uso[_estacao(id)].get_center().y else "frente"
		return
	if id in _atuando or not _lados.has(id):
		_lados[id] = "frente"
	andou = olhares.get(id, andou)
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
	if id == _meu_id or _todos_daqui:
		var cor: Color = Cores.da_vaga(_vagas[id])["cor"] if _todos_daqui else Color.WHITE
		boneco.draw_arc(Vector2.ZERO, 18.0, 0.0, TAU, 40, cor, 3.0)
	boneco.draw_set_transform(Vector2.ZERO)
	var pose: Boneco.Pose = Boneco.parado(_relogio + id * 0.37)
	if _faltas_para_parar[id] > 0.0:
		pose = Boneco.andando(_distancias[id], _lados[id] in ["esquerda", "direita"])
	var carrega: bool = id in _carregando
	if carrega:
		# As mãos não podem se soltar do objeto.
		pose.corpo = 0.0
	var vez: int = floori(_relogio / SEGUNDOS_DO_ACENO) % 4
	var esquerda_em_cima: bool = carrega or (atua and vez != 2)
	var direita_em_cima: bool = carrega or (atua and vez != 0)
	var estacao: int = _estacao(id)
	if estacao != 0:
		# Consertando, a mão esquerda segura o objeto e a direita bate embaixo, sem ficar atrás dele.
		direita_em_cima = estacao == Estudio.USO_CAMARIM and vez % 2 == 0
	var pulo: float = roundf(absf(sin(_relogio * 10.0)) * 4.0) if atua else 0.0
	Boneco.desenhar(boneco, Vector2(0, -pulo), _textura(id, esquerda_em_cima), _textura(id, direita_em_cima), pose)
	if estacao != 0:
		_desenhar_ferramenta(boneco, estacao, vez % 2 == 0)
	if id in _no_quadro:
		var seguro: bool = atua and _folegos[id] > 0.0
		boneco.draw_rect(Ajustes.CORPO_DO_JOGADOR.grow(4.0), COR_ATUANDO if seguro else COR_NO_QUADRO, false, 2.0)
	if _folegos[id] < 1.0:
		boneco.draw_rect(Rect2(-17, 7, 34, 6), Color("#2b1e34"))
		boneco.draw_rect(Rect2(-16, 8, roundf(32.0 * _folegos[id]), 4), COR_ATUANDO)


## A estação em que o jogador está trabalhando, ou zero. Consertar exige um objeto nas mãos.
func _estacao(id: int) -> int:
	var uso: int = _usos.get(id, 0)
	if uso in [Estudio.USO_CAMARIM, Estudio.USO_OFICINA]:
		return uso
	return 0


## Um martelo na oficina e um pincel de maquiagem no camarim, na mão direita da tela.
func _desenhar_ferramenta(boneco: Node2D, estacao: int, levantada: bool) -> void:
	var mao: Vector2 = Vector2(12, -40) if estacao == Estudio.USO_CAMARIM and levantada else Vector2(10, -11)
	var cabo: Rect2 = Rect2(mao + Vector2(0, -8), Vector2(2, 10))
	var ponta: Rect2 = Rect2(mao + Vector2(-3, -12), Vector2(9, 5))
	if estacao == Estudio.USO_CAMARIM:
		ponta = Rect2(mao + Vector2(-1, -13), Vector2(4, 6))
	elif not levantada:
		cabo = Rect2(mao + Vector2(0, -1), Vector2(10, 2))
		ponta = Rect2(mao + Vector2(9, -4), Vector2(5, 9))
	for parte: Rect2 in [cabo, ponta]:
		boneco.draw_rect(parte.grow(1.0), CONTORNO)
	boneco.draw_rect(cabo, CABO)
	boneco.draw_rect(ponta, CERDAS if estacao == Estudio.USO_CAMARIM else METAL)


func _textura(id: int, bracos_para_cima: bool) -> Texture2D:
	var nome: String = "personagens/%s_%s%s" % [Cores.da_vaga(_vagas[id])["sprite"], _lados[id],
			"_carregando" if bracos_para_cima else ""]
	if not _texturas.has(nome):
		_texturas[nome] = load(Layout.SPRITES % nome)
	return _texturas[nome]
