extends Node2D
## Um estúdio: painel, palco, luzes, placa e câmera. A posição é o canto do painel de fundo.
## Só mostra o que recebe. Quem decide o estado é a simulação.

enum Estado { LIVRE, MONTANDO, A_SEGUIR, AO_VIVO }
## O que aparece em cima de uma marca do palco: o número dela ou o visto.
enum Placa { NUMERO, FEITA }

const Layout: GDScript = preload("res://dados/layout.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const FONTE: Font = preload("res://visual/provisorio/fonte.fnt")
const TAMANHO_DA_FONTE: int = 7
const Chefao: GDScript = preload("res://dados/chefao.gd")
const AMARELO_DA_FAISCA: Color = Color(1.0, 0.85, 0.3)
const SILHUETA: Shader = preload("res://visual/silhueta.gdshader")
const CAMERA_AO_VIVO: Texture2D = preload("res://arte/sprites/bastidor/camera_ao_vivo.png")
const CAMERA_EM_ESPERA: Texture2D = preload("res://arte/sprites/bastidor/camera_em_espera.png")
const PAINEL_VAZIO: Texture2D = preload("res://arte/sprites/estudio/painel_vazio.png")
const PISO_VAZIO: Texture2D = preload("res://arte/sprites/estudio/piso_vazio.png")

const NUMEROS: Array[Texture2D] = [preload("res://arte/partida/interface/posicao_1.png"),
		preload("res://arte/partida/interface/posicao_2.png"), preload("res://arte/partida/interface/posicao_3.png")]
const FEITA: Texture2D = preload("res://arte/partida/interface/posicao_feita.png")

const NENHUM: int = 0

const CONTORNO: Color = Color("#2b1e34")
const BRANCO: Color = Color("#fffaf0")
const VERMELHO: Color = Color("#e8323c")
const FITA: Color = Color("#ffd23f")
const BLOCO_PRONTO: Color = Color("#5fae4e")
const BLOCO_VAZIO: Color = Color("#6b6080")
const METAL: Color = Color("#454b63")
const LAMPADA: Color = Color("#ffe89a")
const TRILHO: Color = Color("#8d96b0")
const DORMENTE: Color = Color("#454f70")
const SOMBRA: Color = Color("#140a40")

## Por estado: o texto e as cores da placa, e quanto a luz baixa.
const APARENCIA: Dictionary[int, Dictionary] = {
	Estado.LIVRE: { "nome": "LIVRE", "placa": Color("#5a4a78"), "letra": Color("#d9cff0"), "escuro": 0.3 },
	Estado.MONTANDO: { "nome": "MONTANDO", "placa": Color("#ff9d3c"), "letra": CONTORNO, "escuro": 0.2 },
	Estado.A_SEGUIR: { "nome": "A SEGUIR", "placa": FITA, "letra": CONTORNO, "escuro": 0.12 },
	Estado.AO_VIVO: { "nome": "AO VIVO", "placa": VERMELHO, "letra": BRANCO, "escuro": 0.0 },
}
## Do alto do painel até o enfeite.
const ALTURA_DO_ENFEITE: float = 1.0
## Os blocos da montagem ficam em três grupos, um por marca.
const GRUPOS_DE_BLOCOS: int = 3
const LARGURA_DO_GRUPO: int = 19
const LUMINARIAS: Array[float] = [40.0, 101.0, 187.0, 248.0]
const MEIO_DO_FEIXE: float = 34.0

@export var numero: int = 1:
	set(valor):
		numero = valor
		_redesenhar()
@export var estado: Estado = Estado.LIVRE:
	set(valor):
		if estado != valor:
			estado = valor
			_redesenhar()
## O id em programas.gd, ou NENHUM. Um estúdio livre não mostra o programa.
@export var programa: int = NENHUM:
	set(valor):
		if programa != valor:
			programa = valor
			_redesenhar()
## De 0 a 1: quanto do painel e do piso já foi trocado. Só vale montando.
@export_range(0.0, 1.0) var cenario: float = 0.0:
	set(valor):
		if cenario != valor:
			cenario = valor
			_redesenhar()
## Quais partes da montagem já estão certas. Só aparecem antes de entrar no ar.
var partes: Array[bool] = []:
	set(valor):
		if partes != valor:
			partes = valor
			_redesenhar()
## O sprite que vai no alto do cenário, ou vazio.
var enfeite: String = "":
	set(valor):
		if enfeite != valor:
			enfeite = valor
			_redesenhar()
## O fundo que vale no lugar do do programa, ou vazio.
var painel: String = "":
	set(valor):
		if painel != valor:
			painel = valor
			_redesenhar()
## Segundos até entrar no ar. Só aparece a seguir.
@export var contagem: int = 0:
	set(valor):
		if contagem != valor:
			contagem = valor
			_redesenhar()
## Onde a câmera está, a partir do canto do palco.
@export var camera_x: float = 144.0:
	set(valor):
		if camera_x != valor:
			camera_x = valor
			_redesenhar()
## No chefão: marca -> os desenhos dos balões do cliente dela, um por item, lado a lado. Ficam em cima
## do que está na marca.
var baloes: Dictionary[int, Array] = {}:
	set(valor):
		if baloes != valor:
			baloes = valor
			_redesenhar()
## No chefão, a máquina de espresso do balcão: 0 funcionando, 1 avisando com faísca, 2 quebrada com fumaça.
var maquina_do_balcao: int = 0:
	set(valor):
		if maquina_do_balcao != valor:
			maquina_do_balcao = valor
			_redesenhar()
## Os segundos que animam a faísca e a fumaça.
var animacao: float = 0.0:
	set(valor):
		animacao = valor
		if maquina_do_balcao != 0:
			_redesenhar()
## A marca que receberia o objeto se o jogador soltasse agora, ou NENHUM.
@export var destaque: int = NENHUM:
	set(valor):
		if destaque != valor:
			destaque = valor
			_redesenhar()

var _painel: Vector2 = Layout.tamanho("painel")
var _palco: Rect2 = Rect2(Vector2(0, Layout.medida("palco_y_no_modulo")), Layout.tamanho("palco"))
var _marcas: Dictionary[int, Vector2] = Layout.marcas()
var _bases: Dictionary[int, Vector2] = Layout.bases_das_marcas()
## Marca -> objeto que falta nela.
var _faltam: Dictionary[int, int] = {}
## Marca -> Placa, e marca -> altura do que está nela.
var _placas: Dictionary[int, int] = {}
var _alturas: Dictionary[int, float] = {}
## Caminho -> textura. O desenho só guarda o número da textura: sem isto, ela some da memória.
var _texturas: Dictionary[String, Texture2D] = {}

@onready var _fundo: Node2D = $Fundo
@onready var _silhuetas: Node2D = $Silhuetas
@onready var _luz: Node2D = $Luz
@onready var _frente: Node2D = $Frente
## Separada, para um jogador poder passar na frente dela.
@onready var _camera: Sprite2D = $Camera


func _ready() -> void:
	_fundo.draw.connect(_desenhar_fundo)
	_luz.draw.connect(_desenhar_luz)
	_frente.draw.connect(_desenhar_frente)
	_montar_silhuetas()


## O lugar da base de um objeto encaixado na marca, a partir da posição do estúdio.
func base_da_marca(marca: int) -> Vector2:
	return _bases[marca]


## Mostra a silhueta dos objetos que faltam, por marca. Vazio esconde todas.
func mostrar_o_que_falta(faltam: Dictionary[int, int]) -> void:
	if faltam == _faltam:
		return
	_faltam = faltam.duplicate()
	if is_node_ready():
		_montar_silhuetas()


## "placas" é marca -> Placa, e "no_lugar", marca -> os objetos que estão nela: a placa fica em cima deles.
func mostrar_placas(placas: Dictionary[int, int], no_lugar: Dictionary[int, Array]) -> void:
	var alturas: Dictionary[int, float] = {}
	for marca: int in no_lugar:
		for objeto: int in no_lugar[marca]:
			alturas[marca] = maxf(alturas.get(marca, 0.0), _altura(objeto))
	if placas == _placas and alturas == _alturas:
		return
	_placas = placas
	_alturas = alturas
	_redesenhar()


## Do chão ao topo dele, já em cima do móvel se for o caso.
func _altura(objeto: int) -> float:
	return _textura(Objetos.TODOS[objeto]["sprite"]).get_height() - _em_cima(objeto).y


static func _em_cima(objeto: int) -> Vector2:
	return Objetos.TODOS[objeto].get("em_cima", Vector2.ZERO)


func _montar_silhuetas() -> void:
	for antiga: Node in _silhuetas.get_children():
		antiga.queue_free()
	for marca: int in _faltam:
		var textura: Texture2D = _textura(Objetos.TODOS[_faltam[marca]]["sprite"])
		var silhueta: Sprite2D = Sprite2D.new()
		silhueta.texture = textura
		silhueta.centered = false
		# Uma folga de 1 pixel, para o contorno.
		silhueta.region_enabled = true
		silhueta.region_rect = Rect2(Vector2.ZERO, textura.get_size()).grow(1.0)
		silhueta.offset = Vector2(-textura.get_width() / 2 - 1, -textura.get_height() - 1)
		silhueta.position = base_da_marca(marca)
		var em_cima: Vector2 = _em_cima(_faltam[marca])
		if em_cima != Vector2.ZERO:
			# Na frente do móvel, que já está ali.
			silhueta.position += Vector2(em_cima.x, 1.0)
			silhueta.offset.y += em_cima.y - 1.0
		silhueta.material = ShaderMaterial.new()
		silhueta.material.shader = SILHUETA
		_silhuetas.add_child(silhueta)
	_redesenhar()


func _redesenhar() -> void:
	if is_node_ready():
		for parte: Node2D in [_fundo, _luz, _frente]:
			parte.queue_redraw()
		_camera.texture = CAMERA_AO_VIVO if estado == Estado.AO_VIVO else CAMERA_EM_ESPERA
		_camera.offset = Vector2(-_camera.texture.get_width() / 2, -_camera.texture.get_height())
		_camera.position = Vector2(roundf(camera_x), _palco.position.y + Layout.medida("trilho_camera_y_no_palco") + 6)


func _textura(caminho: String) -> Texture2D:
	if not _texturas.has(caminho):
		_texturas[caminho] = load(caminho)
	return _texturas[caminho]


func _desenhar_fundo() -> void:
	var cor: Color = Layout.cor_do_estudio(numero)
	var fim: float = _palco.end.y
	# Contorno do painel, do palco e da borda.
	_fundo.draw_rect(Rect2(-1, -1, _painel.x + 2, _painel.y + 2), CONTORNO)
	_fundo.draw_rect(Rect2(-2, _palco.position.y - 1, _palco.size.x + 4, _palco.size.y + 1), CONTORNO)
	_fundo.draw_rect(Rect2(-3, fim + 5, _palco.size.x + 6, 11), CONTORNO)
	_fundo.draw_texture(PAINEL_VAZIO, Vector2.ZERO)
	_fundo.draw_texture(PISO_VAZIO, _palco.position)
	var pronto: float = cenario if estado == Estado.MONTANDO else 1.0
	if estado != Estado.LIVRE and programa != NENHUM and pronto > 0.0:
		_trocar_parte(painel if painel != "" else Programas.sprite(programa, "painel"), Vector2.ZERO, pronto)
		_trocar_parte(Programas.sprite(programa, "piso"), _palco.position, pronto)
	if enfeite != "":
		_fundo.draw_texture(_textura(enfeite), Vector2(0, ALTURA_DO_ENFEITE))
	_fundo.draw_rect(Rect2(0, _palco.position.y - 1, _palco.size.x, 1), CONTORNO)
	# A penumbra fica embaixo dos objetos e das silhuetas, para eles se destacarem.
	_fundo.draw_rect(Rect2(Vector2.ZERO, Vector2(_painel.x, fim)), Color(SOMBRA, APARENCIA[estado]["escuro"]))
	if _marcas.has(destaque):
		_fundo.draw_set_transform(_palco.position + _marcas[destaque], 0.0, Vector2(1.0, 0.7))
		_fundo.draw_circle(Vector2.ZERO, 24.0, Color(FITA, 0.6))
		_fundo.draw_set_transform(Vector2.ZERO)
	_desenhar_borda(cor, fim)
	_desenhar_trilho()


## Mostra só o começo da textura, da esquerda para a direita.
func _trocar_parte(caminho: String, lugar: Vector2, quanto: float) -> void:
	var textura: Texture2D = _textura(caminho)
	var parte: Vector2 = Vector2(roundf(textura.get_width() * quanto), textura.get_height())
	_fundo.draw_texture_rect_region(textura, Rect2(lugar, parte), Rect2(Vector2.ZERO, parte))


func _desenhar_borda(cor: Color, y: float) -> void:
	var acesa: bool = estado == Estado.AO_VIVO
	var largura: float = _palco.size.x
	_fundo.draw_rect(Rect2(0, y, largura, 2), cor.lightened(0.3))
	_fundo.draw_rect(Rect2(0, y + 2, largura, 7), cor.darkened(0.1))
	_fundo.draw_rect(Rect2(0, y + 9, largura, 2), cor.darkened(0.4))
	for x: int in range(8, int(largura), 16):
		_fundo.draw_rect(Rect2(x, y + 4, 6, 3), LAMPADA if acesa else cor.darkened(0.5))
	# Os degraus.
	for x: float in [20.0, largura - 52.0]:
		_fundo.draw_rect(Rect2(x, y + 2, 32, 6), cor.darkened(0.25))
		_fundo.draw_rect(Rect2(x, y + 8, 32, 2), cor.lightened(0.3))
		_fundo.draw_rect(Rect2(x, y + 10, 32, 5), cor.darkened(0.25))


func _desenhar_trilho() -> void:
	var y: float = _palco.position.y + Layout.medida("trilho_camera_y_no_palco") - 2.0
	for trilho: float in [2.0, 7.0]:
		_fundo.draw_rect(Rect2(30, y + trilho, 228, 2), TRILHO)
	for x: int in range(34, 258, 16):
		_fundo.draw_rect(Rect2(x, y, 3, 9), DORMENTE)


func _desenhar_luz() -> void:
	if estado != Estado.AO_VIVO:
		return
	for x: float in LUMINARIAS:
		_luz.draw_colored_polygon(PackedVector2Array([Vector2(x - 8, 8), Vector2(x + 8, 8),
				Vector2(x + MEIO_DO_FEIXE, _palco.end.y - 8), Vector2(x - MEIO_DO_FEIXE, _palco.end.y - 8)]),
				Color(1.0, 0.95, 0.75, 0.1))


func _desenhar_frente() -> void:
	for marca: int in _placas:
		_desenhar_placa_da_marca(marca)
	for marca: int in baloes:
		var largura: float = 0.0
		for caminho: String in baloes[marca]:
			largura += _textura(caminho).get_width()
		var x: float = -largura / 2.0
		for caminho: String in baloes[marca]:
			var balao: Texture2D = _textura(caminho)
			_frente.draw_texture(balao, base_da_marca(marca) + Vector2(roundf(x), -(_alturas.get(marca, 0.0) + 2.0 + balao.get_height())))
			x += balao.get_width()
	if maquina_do_balcao != 0:
		_desenhar_maquina_do_balcao()
	for x: float in LUMINARIAS:
		_desenhar_luminaria(x)
	if estado == Estado.AO_VIVO:
		_desenhar_moldura()
	_desenhar_placa()


## Formas simples no lugar do desenho que ainda falta: faísca no aviso e fumaça quando quebra.
func _desenhar_maquina_do_balcao() -> void:
	var maquina: Vector2 = base_da_marca(Chefao.MARCA_DO_BALCAO) + Vector2(24, -maxf(_alturas.get(Chefao.MARCA_DO_BALCAO, 0.0), 30.0) + 6.0)
	if maquina_do_balcao == 1:
		# A faísca pisca e muda de lado.
		if fmod(animacao, 0.3) < 0.18:
			var lado: float = 1.0 if fmod(animacao, 0.6) < 0.3 else -1.0
			for i: int in 4:
				var angulo: float = lado * (0.4 + i * 0.5)
				_frente.draw_line(maquina, maquina + Vector2(sin(angulo), -cos(angulo)) * (6.0 + i * 2.0), AMARELO_DA_FAISCA, 2.0)
		return
	for i: int in 3:
		var parte: float = fmod(animacao * 0.6 + i / 3.0, 1.0)
		var lugar: Vector2 = maquina + Vector2(sin(parte * 6.0 + i) * 4.0, -parte * 34.0)
		_frente.draw_circle(lugar, 4.0 + parte * 6.0, Color(0.35, 0.34, 0.38, 0.9 * (1.0 - parte)))


## Em cima do objeto, da silhueta ou, com a marca vazia, no chão.
func _desenhar_placa_da_marca(marca: int) -> void:
	var textura: Texture2D = FEITA if _placas[marca] == Placa.FEITA else NUMEROS[marca - 1]
	var topo: float = _alturas.get(marca, 0.0)
	if _faltam.has(marca):
		topo = maxf(topo, _altura(_faltam[marca]))
	_frente.draw_texture(textura, base_da_marca(marca) - Vector2(textura.get_width() / 2, topo + 3.0 + textura.get_height()))


func _desenhar_luminaria(x: float) -> void:
	_frente.draw_rect(Rect2(x - 2, -6, 4, 3), CONTORNO)
	_frente.draw_rect(Rect2(x - 5, -4, 10, 4), CONTORNO)
	_frente.draw_rect(Rect2(x - 7, -1, 14, 6), CONTORNO)
	_frente.draw_rect(Rect2(x - 9, 3, 18, 5), CONTORNO)
	_frente.draw_rect(Rect2(x - 4, -3, 8, 3), METAL)
	_frente.draw_rect(Rect2(x - 6, 0, 12, 4), METAL)
	_frente.draw_rect(Rect2(x - 8, 4, 16, 3), LAMPADA if estado == Estado.AO_VIVO else METAL.darkened(0.2))


## A moldura cobre mais acima da marca do que abaixo, para caber quem está em pé.
func _desenhar_moldura() -> void:
	var tamanho: Vector2 = Layout.tamanho("moldura_ao_vivo")
	var area: Rect2 = Rect2(Vector2(roundf(camera_x) - tamanho.x / 2.0, _palco.position.y + Layout.TOPO_DA_MOLDURA), tamanho)
	_cantos(area, 24.0, 6.0, CONTORNO)
	_cantos(area.grow(-1.0), 22.0, 4.0, VERMELHO)


func _desenhar_placa() -> void:
	var aparencia: Dictionary = APARENCIA[estado]
	var texto: float = _largura(aparencia["nome"])
	var tempo: String = "%d:%02d" % [contagem / 60, contagem % 60] if estado == Estado.A_SEGUIR else ""
	var espaco_do_tempo: float = _largura(tempo) + 11.0 if tempo != "" else 0.0
	var caixa: Rect2 = Rect2(0, -8, 18 + texto + 14 + 4 + espaco_do_tempo, 21)
	caixa.position.x = roundf((_painel.x - caixa.size.x) / 2.0)
	_frente.draw_rect(caixa, CONTORNO)
	_frente.draw_rect(caixa.grow(-1.0), METAL.darkened(0.25))
	_frente.draw_rect(caixa.grow(-2.0), aparencia["placa"])
	_frente.draw_rect(Rect2(caixa.position + Vector2(2, 2), Vector2(18, 17)), Layout.cor_do_estudio(numero))
	_texto(_frente, caixa.position + Vector2(8, 7), str(numero), BRANCO)
	_texto(_frente, caixa.position + Vector2(27, 7), aparencia["nome"], aparencia["letra"])
	if tempo != "":
		var lado: Rect2 = Rect2(caixa.end.x - 2 - espaco_do_tempo, caixa.position.y + 2, espaco_do_tempo, 17)
		_frente.draw_rect(lado, CONTORNO)
		_frente.draw_rect(lado.grow_individual(-1, 0, 0, 0), BRANCO)
		_texto(_frente, lado.position + Vector2(6, 5), tempo, VERMELHO)
	if estado == Estado.MONTANDO or estado == Estado.A_SEGUIR:
		_desenhar_blocos()


static func largura_do_bloco(quantos: int) -> int:
	@warning_ignore("integer_division")
	return (LARGURA_DO_GRUPO + 1) / maxi(quantos / GRUPOS_DE_BLOCOS, 1) - 1


## A partir do primeiro bloco: 1 pixel entre os do mesmo grupo e 2 entre os grupos.
static func lugar_do_bloco(i: int, quantos: int) -> Vector2:
	@warning_ignore("integer_division")
	var por_grupo: int = maxi(quantos / GRUPOS_DE_BLOCOS, 1)
	@warning_ignore("integer_division")
	return Vector2((LARGURA_DO_GRUPO + 2) * (i / por_grupo) + (largura_do_bloco(quantos) + 1) * (i % por_grupo), 0)


## Um bloco por parte da montagem, cheio se ela está pronta.
func _desenhar_blocos() -> void:
	var caixa: Rect2 = Rect2(roundf(_painel.x / 2.0) - 32, 13, 64, 8)
	_frente.draw_rect(caixa, CONTORNO)
	for i: int in partes.size():
		_frente.draw_rect(Rect2(caixa.position + Vector2(1, 1) + lugar_do_bloco(i, partes.size()),
				Vector2(largura_do_bloco(partes.size()), 5)), BLOCO_PRONTO if partes[i] else BLOCO_VAZIO)


func _cantos(area: Rect2, comprimento: float, grossura: float, cor: Color) -> void:
	for direita: bool in [false, true]:
		for baixo: bool in [false, true]:
			var x: float = area.end.x if direita else area.position.x
			var y: float = area.end.y if baixo else area.position.y
			_frente.draw_rect(Rect2(x - (comprimento if direita else 0.0), y - (grossura if baixo else 0.0),
					comprimento, grossura), cor)
			_frente.draw_rect(Rect2(x - (grossura if direita else 0.0), y - (comprimento if baixo else 0.0),
					grossura, comprimento), cor)


## "lugar" é o canto superior esquerdo da primeira letra.
func _texto(onde: Node2D, lugar: Vector2, texto: String, cor: Color) -> void:
	onde.draw_string(FONTE, lugar + Vector2(0, FONTE.get_ascent(TAMANHO_DA_FONTE)), texto,
			HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DA_FONTE, cor)


func _largura(texto: String) -> float:
	return FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DA_FONTE).x - 1.0
