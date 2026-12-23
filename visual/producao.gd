extends Node2D
## As caixas, as máquinas e a lixeira, com os balões que ensinam a receita. As caixas e os balões
## aparecem para todos: a equipe sabe como fazer, e só o diretor sabe o que o programa pede.

const Producao: GDScript = preload("res://base/sim/producao.gd")
const Estado: Dictionary = Producao.Estado
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Desenho: GDScript = preload("res://visual/desenho.gd")
const CONTORNO_DO_ALCANCE: Shader = preload("res://visual/contorno.gdshader")
const BALOES: Array[Texture2D] = [preload("res://arte/producao/avisos/balao_1.png"), preload("res://arte/producao/avisos/balao_2.png")]
const VAGA_CHEIA: Texture2D = preload("res://arte/producao/avisos/vaga_cheia.png")
const VAGA_VAZIA: Texture2D = preload("res://arte/producao/avisos/vaga_vazia.png")
const PRONTO: Texture2D = preload("res://arte/producao/avisos/pronto.png")
const PERIGO: Texture2D = preload("res://arte/producao/avisos/perigo.png")
const COR_DO_ALCANCE: Color = Color("#ffd84a")
const COR_DO_VISTO: Color = Color("#2f9e44")
const SOMBRA: Color = Color(0.17, 0.12, 0.2, 0.35)
const FUMACA: Color = Color(0.2, 0.17, 0.25, 0.8)
const APAGADO: Color = Color(1, 1, 1, 0.45)
const FOLGA_DO_CONTORNO: float = 3.0
## Entre o alto da máquina e a ponta do balão.
const ACIMA_DA_MAQUINA: float = 3.0
## Onde fica cada vaga dentro do balão, e a distância até a seguinte.
const PRIMEIRA_VAGA: Vector2 = Vector2(5, 4)
const ENTRE_VAGAS: float = 24.0
## Quanto tempo a máquina se mexe depois de cada segundo de trabalho ou batida.
const SEGUNDOS_DA_BATIDA: float = 0.15
const COR_DA_FAISCA: Color = Color("#ffd84a")
const BARRA: Vector2 = Vector2(38, 6)
## Estado -> o nome dele no arquivo da arte.
const NOMES_DOS_ESTADOS: Dictionary[int, String] = { Estado.VAZIA: "vazia", Estado.ESPERANDO: "esperando",
		Estado.TRABALHANDO: "trabalhando", Estado.PRONTA: "pronta", Estado.QUEIMANDO: "queimando", Estado.QUEIMADA: "queimando" }
## O som de quando uma máquina passa para cada estado.
const SONS: Dictionary[int, StringName] = { Estado.TRABALHANDO: &"maquina", Estado.PRONTA: &"pronto",
		Estado.QUEIMANDO: &"perigo", Estado.QUEIMADA: &"queimou" }

var _producao: Producao
## Posto -> estado -> desenho.
var _texturas: Dictionary[int, Dictionary] = {}
var _nos: Dictionary[int, Node2D] = {}
var _contornos: Dictionary[int, Node2D] = {}
var _estados: Dictionary[int, int] = {}
## Máquina -> [quanto já trabalhou, quando mudou], nas que esperam alguém.
var _trabalhos: Dictionary[int, Array] = {}
var _ao_alcance: Array[int] = []
## Máquina vazia -> o ingrediente que alguém desta tela traz para ela.
var _trazem: Dictionary[int, int] = {}
var _relogio: float = 0.0
var _material: ShaderMaterial = ShaderMaterial.new()

@onready var _por_cima: Node2D = $PorCima


func _ready() -> void:
	_material.shader = CONTORNO_DO_ALCANCE
	_material.set_shader_parameter("cor", COR_DO_ALCANCE)
	_por_cima.draw.connect(_desenhar_por_cima)


## "desenhos" é o que dados/producao.gd diz de cada posto. "producao" é null se a fase não produz nada.
func montar(producao: Producao, desenhos: Dictionary[int, Dictionary]) -> void:
	for no: Node2D in _nos.values():
		# Ele só some no fim do quadro. Até lá, não pode ser desenhado.
		no.hide()
		no.queue_free()
	_nos.clear()
	_contornos.clear()
	_texturas.clear()
	_estados.clear()
	_trabalhos.clear()
	_trazem.clear()
	_ao_alcance.clear()
	_producao = producao
	for id: int in desenhos:
		_texturas[id] = {}
		for estado: String in desenhos[id]["sprites"]:
			_texturas[id][estado] = load(desenhos[id]["sprites"][estado])
		_nos[id] = Node2D.new()
		_nos[id].position = producao.postos[id].lugar
		_nos[id].draw.connect(_desenhar.bind(id))
		add_child(_nos[id])
		_contornos[id] = Node2D.new()
		_contornos[id].material = _material
		_contornos[id].draw.connect(_desenhar_contorno.bind(id))
		_nos[id].add_child(_contornos[id])
	_por_cima.queue_redraw()


## Devolve os sons do que acabou de mudar.
func mostrar(ao_alcance: Array[int], trazem: Dictionary[int, int], delta: float) -> Array[StringName]:
	var sons: Array[StringName] = []
	if _producao == null:
		return sons
	_relogio += delta
	_ao_alcance = ao_alcance
	_trazem = trazem
	var maquinas: Dictionary[int, Producao.Maquina] = _producao.maquinas()
	for id: int in _nos:
		_contornos[id].visible = id in _ao_alcance
		if maquinas.has(id):
			var estado: int = maquinas[id].estado()
			if estado != _estados.get(id, estado) and SONS.has(estado):
				sons.append(SONS[estado])
			if maquinas[id].espera_alguem():
				var antes: Array = _trabalhos.get(id, [0.0, -1.0])
				if maquinas[id].decorrido > antes[0]:
					_trabalhos[id] = [maquinas[id].decorrido, _relogio]
					if maquinas[id].modo == Producao.Modo.BATER:
						sons.append(&"batida")
			else:
				_trabalhos.erase(id)
			_estados[id] = estado
		_nos[id].queue_redraw()
		_contornos[id].queue_redraw()
	_por_cima.queue_redraw()
	return sons


func _textura(id: int) -> Texture2D:
	return _texturas[id].get(NOMES_DOS_ESTADOS[_estados.get(id, Estado.VAZIA)], _texturas[id]["vazia"])


## A partir da base. A máquina ligada treme.
func _area(id: int) -> Rect2:
	var tamanho: Vector2 = _textura(id).get_size()
	var treme: float = float(int(_relogio * 16.0) % 2) if _trabalha(id) else 0.0
	return Rect2(Vector2(treme - floorf(tamanho.x / 2.0), -tamanho.y), tamanho)


## As que esperam alguém só se mexem enquanto alguém trabalha nelas.
func _trabalha(id: int) -> bool:
	if _estados.get(id) != Estado.TRABALHANDO:
		return false
	if _producao.maquinas()[id].modo == Producao.Modo.AUTOMATICO:
		return true
	return _trabalhos.has(id) and _relogio - float(_trabalhos[id][1]) < SEGUNDOS_DA_BATIDA


func _desenhar(id: int) -> void:
	var no: Node2D = _nos[id]
	var area: Rect2 = _area(id)
	no.draw_set_transform(Vector2(0, -2), 0.0, Vector2(1.0, 8.0 / area.size.x))
	no.draw_circle(Vector2.ZERO, area.size.x / 2.0 + 2.0, SOMBRA)
	no.draw_set_transform(Vector2.ZERO)
	no.draw_texture(_textura(id), area.position)
	if _trabalha(id) and _producao.maquinas()[id].modo != Producao.Modo.AUTOMATICO:
		for i: int in 5:
			var angulo: float = -PI * (i + 0.5) / 5.0
			var raio: float = 10.0 + fmod(_relogio * 90.0 + i * 5.0, 14.0)
			no.draw_rect(Rect2((Vector2(0, area.position.y + 10.0) + Vector2.from_angle(angulo) * raio).round(), Vector2(2, 2)), COR_DA_FAISCA)
	if _estados.get(id) in [Estado.QUEIMANDO, Estado.QUEIMADA]:
		for i: int in 4:
			var parte: float = fmod(_relogio * 0.7 + i / 4.0, 1.0)
			var lugar: Vector2 = Vector2(area.end.x - 6.0 + sin(parte * 6.0 + i) * 4.0, area.position.y + 14.0 - parte * 34.0)
			no.draw_rect(Rect2(lugar.round(), Vector2(6, 6)), Color(FUMACA, FUMACA.a * (1.0 - parte)))


func _desenhar_contorno(id: int) -> void:
	var folga: Rect2 = Rect2(Vector2.ZERO, _textura(id).get_size()).grow(FOLGA_DO_CONTORNO)
	_contornos[id].draw_texture_rect_region(_textura(id), _area(id).grow(FOLGA_DO_CONTORNO), folga, Color.WHITE, false, false)


func _desenhar_por_cima() -> void:
	if _producao == null:
		return
	var maquinas: Dictionary[int, Producao.Maquina] = _producao.maquinas()
	for id: int in maquinas:
		var ponta: Vector2 = maquinas[id].lugar - Vector2(0, _textura(id).get_height() + ACIMA_DA_MAQUINA)
		match maquinas[id].estado():
			Estado.VAZIA, Estado.ESPERANDO:
				_desenhar_vagas(maquinas[id], _trazem.get(id, Producao.NENHUM), ponta)
			Estado.TRABALHANDO:
				var barra: Rect2 = Rect2(ponta - Vector2(BARRA.x / 2.0, BARRA.y + 2.0), BARRA)
				_por_cima.draw_rect(barra.grow(1.0), Desenho.CONTORNO)
				_por_cima.draw_rect(barra, Desenho.FUNDO)
				_por_cima.draw_rect(Rect2(barra.position, Vector2(roundf(BARRA.x * maquinas[id].progresso()), BARRA.y)), Desenho.BOM)
			Estado.PRONTA:
				_balao(PRONTO, ponta - Vector2(0, roundf(absf(sin(_relogio * 4.0)) * 3.0)))
			Estado.QUEIMANDO:
				if fmod(_relogio, 0.4) < 0.28:
					_balao(PERIGO, ponta)
			Estado.QUEIMADA:
				_balao(PERIGO, ponta)


func _balao(qual: Texture2D, ponta: Vector2) -> void:
	_por_cima.draw_texture(qual, (ponta - Vector2(qual.get_width() / 2.0, qual.get_height())).round())


## Uma vaga por ingrediente. Enquanto mais de uma receita serve, só o que já entrou.
func _desenhar_vagas(maquina: Producao.Maquina, trazem: int, ponta: Vector2) -> void:
	if maquina.entradas.is_empty() and trazem == Producao.NENHUM:
		return
	var possiveis: Array[Producao.Receita] = maquina.possiveis(trazem)
	if possiveis.is_empty():
		possiveis = maquina.possiveis()
	var vagas: Array[int] = maquina.entradas.duplicate()
	if possiveis.size() == 1:
		vagas = possiveis[0].entradas
	if vagas.is_empty():
		return
	var balao: Texture2D = BALOES[mini(vagas.size(), BALOES.size()) - 1]
	var canto: Vector2 = (ponta - Vector2(balao.get_width() / 2.0, balao.get_height())).round()
	_por_cima.draw_texture(balao, canto)
	for i: int in vagas.size():
		var dentro: bool = vagas[i] in maquina.entradas
		var fundo: Texture2D = VAGA_CHEIA if dentro else VAGA_VAZIA
		var vaga: Vector2 = canto + PRIMEIRA_VAGA + Vector2(i * ENTRE_VAGAS, 0)
		_por_cima.draw_texture(fundo, vaga)
		var item: Texture2D = load(Objetos.TODOS[vagas[i]]["sprite"])
		_por_cima.draw_texture(item, vaga + ((fundo.get_size() - item.get_size()) / 2.0).floor(), Color.WHITE if dentro else APAGADO)
		if dentro:
			var visto: Vector2 = vaga + Vector2(16, 15)
			_por_cima.draw_circle(visto, 4.5, COR_DO_VISTO)
			_por_cima.draw_polyline(PackedVector2Array([visto + Vector2(-2, 0), visto + Vector2(-0.5, 1.5), visto + Vector2(2, -1.5)]), Color.WHITE, 1.0)
