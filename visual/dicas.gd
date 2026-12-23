extends "res://visual/desenho.gd"
## O cartão das dicas de quem joga pela primeira vez, embaixo do roteiro e dos avisos.

const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const Dados: GDScript = preload("res://dados/dicas.gd")
const Regra: GDScript = preload("res://tv/dicas.gd")
const AREA: Rect2 = Rect2(303, 140, 384, 35)
const LARGURA_DA_PLACA: float = 38.0
const MARGEM: float = 8.0
const COR: Color = Color("#2f6fb0")
const NOMES_NO_MESMO_PC: Dictionary[StringName, String] = { &"pegar_ou_soltar": "o botão de pegar",
		&"usar": "o botão de usar", &"sinalizar": "o botão de sinalizar" }
const ENTRE_LINHAS: float = 14.0
const SEGUNDOS_PARA_ABRIR: float = 0.15

var _dica: int = Regra.NENHUMA
var _aberto: float = 0.0
## A área que a dica aponta com uma seta, ou vazia.
var _alvo: Rect2
var _relogio: float = 0.0
## No mesmo PC, cada pessoa tem os próprios botões, então a dica diz o nome da ação.
var _nomes_das_acoes: bool = false


func mostrar(dica: int, nomes_das_acoes: bool, delta: float, alvo: Rect2 = Rect2()) -> void:
	_alvo = alvo
	_relogio += delta
	if dica != _dica:
		_dica = dica
		_aberto = 0.0
	_aberto = minf(_aberto + delta / SEGUNDOS_PARA_ABRIR, 1.0)
	_nomes_das_acoes = nomes_das_acoes
	queue_redraw()


func texto() -> String:
	var nomes: Dictionary = {}
	for acao: StringName in NOMES_NO_MESMO_PC:
		nomes[String(acao)] = NOMES_NO_MESMO_PC[acao] if _nomes_das_acoes else Comandos.nome(acao)
	return (Dados.TODAS[_dica]["texto"] as String).format(nomes)


func _draw() -> void:
	if _dica == Regra.NENHUMA:
		return
	var area: Rect2 = AREA
	var linhas: PackedStringArray = texto().split("\n")
	area.size.y = roundf((AREA.size.y + ENTRE_LINHAS * (linhas.size() - 1)) * _aberto)
	_caixa(area.grow(2.0), CONTORNO)
	_caixa(area, FUNDO)
	if _aberto < 1.0:
		return
	var placa: Rect2 = Rect2(area.position, Vector2(LARGURA_DA_PLACA, area.size.y))
	_caixa(placa, COR)
	_letras(Vector2(_meio(placa, "DICA"), roundf(area.get_center().y) - 4), "DICA", FUNDO)
	_letras(area.position + Vector2(LARGURA_DA_PLACA + MARGEM, 6), Dados.TODAS[_dica]["titulo"], CONTORNO)
	for i: int in linhas.size():
		_texto(area.position + Vector2(LARGURA_DA_PLACA + MARGEM, 28 + i * ENTRE_LINHAS), linhas[i], 11, CONTORNO)
	if _alvo.has_area():
		_desenhar_seta()


## Pula em cima do lugar, para se achar de longe.
func _desenhar_seta() -> void:
	draw_rect(_alvo, Color(AMARELO, 0.55 + 0.45 * sin(_relogio * 6.0)), false, 2.0)
	var ponta: Vector2 = Vector2(_alvo.get_center().x, _alvo.position.y - 16.0 - roundf(absf(sin(_relogio * 5.0)) * 8.0))
	for camada: Array in [[3.0, CONTORNO], [0.0, AMARELO]]:
		var folga: float = camada[0]
		draw_rect(Rect2(ponta + Vector2(-5, -30), Vector2(10, 16)).grow(folga), camada[1])
		draw_colored_polygon(PackedVector2Array([ponta + Vector2(0, folga * 1.6), ponta + Vector2(-13.0 - folga * 1.8, -15.0 - folga),
				ponta + Vector2(13.0 + folga * 1.8, -15.0 - folga)]), camada[1])
