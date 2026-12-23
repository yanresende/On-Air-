extends Node2D
## O estilo da interface: as cores, a fonte de pixels e o cartão de cantos cortados.
## O painel do topo e o cartaz desenham com isto. A fonte grande é para títulos, e a pequena, para frases. Os botões usam as mesmas cores em tema.tres.

const FONTE: Font = preload("res://visual/provisorio/fonte.fnt")
const FONTE_PEQUENA: Font = preload("res://visual/provisorio/fonte_pequena.fnt")
const TAMANHO_DA_FONTE: int = 7
## Quanto os textos escritos no estúdio ficam longe das bordas da tela.
const MARGEM_DA_TELA: float = 6.0
const FUNDO: Color = Color("#fffaf0")
const CONTORNO: Color = Color("#2b1e34")
const FRACO: Color = Color("#7a6a80")
const AMARELO: Color = Color("#ffd23f")
const LINHA: Color = Color("#ddd0c0")
const CARTAO_EM_ESPERA: Color = Color("#ebe0cf")
const BARRA_VAZIA: Color = Color("#cbbfae")
const PRONTO: Color = Color("#8ac926")
const BOM: Color = Color("#5fae4e")
const MEDIO: Color = Color("#ff9d3c")
const RUIM: Color = Color("#e8323c")


## Na fonte pequena, para frases. "lugar" é a base da primeira letra. A fonte só tem maiúsculas.
func _texto(lugar: Vector2, texto: String, cor: Color) -> void:
	draw_string(FONTE_PEQUENA, lugar, texto.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DA_FONTE, cor)


func _texto_no_meio(area: Rect2, y: float, texto: String, cor: Color) -> void:
	_texto(Vector2(roundf(area.get_center().x - largura_pequena(texto) / 2.0), y), texto, cor)


static func largura_pequena(texto: String) -> float:
	return FONTE_PEQUENA.get_string_size(texto.to_upper(), HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DA_FONTE).x - 1.0


## Com contorno, para ler em cima do cenário. "base" é o meio da linha de baixo das letras. O texto
## anda para o lado quando não cabe na tela.
static func escrever(onde: CanvasItem, base: Vector2, texto: String, cor: Color, vezes: int = 1, fonte: Font = FONTE) -> void:
	texto = texto.to_upper()
	var largura: float = (fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DA_FONTE).x - 1.0) * vezes
	var fim: float = onde.get_viewport_rect().size.x - MARGEM_DA_TELA - largura
	var lugar: Vector2 = Vector2(clampf(base.x - largura / 2.0, MARGEM_DA_TELA, maxf(fim, MARGEM_DA_TELA)), base.y).round()
	for y: int in [-1, 0, 1]:
		for x: int in [-1, 0, 1]:
			if x != 0 or y != 0:
				onde.draw_set_transform(lugar + Vector2(x, y) * vezes, 0.0, Vector2.ONE * vezes)
				onde.draw_string(fonte, Vector2.ZERO, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DA_FONTE, Color(CONTORNO, cor.a))
	onde.draw_set_transform(lugar, 0.0, Vector2.ONE * vezes)
	onde.draw_string(fonte, Vector2.ZERO, texto, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DA_FONTE, cor)
	onde.draw_set_transform(Vector2.ZERO)


## Um retângulo com os cantos cortados.
func _caixa(area: Rect2, cor: Color) -> void:
	draw_rect(area.grow_individual(0, -1, 0, -1), cor)
	draw_rect(area.grow_individual(-1, 0, -1, 0), cor)


## Na fonte de pixels, ampliada "vezes". "lugar" é o canto superior esquerdo da primeira letra.
func _letras(lugar: Vector2, texto: String, cor: Color, vezes: int = 1) -> void:
	draw_set_transform(lugar, 0.0, Vector2.ONE * vezes)
	draw_string(FONTE, Vector2(0, FONTE.get_ascent(TAMANHO_DA_FONTE)), texto, HORIZONTAL_ALIGNMENT_LEFT, -1,
			TAMANHO_DA_FONTE, cor)
	draw_set_transform(Vector2.ZERO)


func _largura(texto: String, vezes: int = 1) -> float:
	return (FONTE.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, TAMANHO_DA_FONTE).x - 1.0) * vezes


## Onde o texto começa para ficar no meio da área.
func _meio(area: Rect2, texto: String, vezes: int = 1) -> float:
	return roundf(area.get_center().x - _largura(texto, vezes) / 2.0)


func _estrela(centro: Vector2, raio: float, cor: Color) -> void:
	var pontos: PackedVector2Array = []
	for i: int in 10:
		pontos.append(centro + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (raio if i % 2 == 0 else raio * 0.48))
	draw_colored_polygon(pontos, cor)
