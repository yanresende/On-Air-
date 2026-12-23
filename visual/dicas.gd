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
const SEGUNDOS_PARA_ABRIR: float = 0.15

var _dica: int = Regra.NENHUMA
var _aberto: float = 0.0
## No mesmo PC, cada pessoa tem os próprios botões, então a dica diz o nome da ação.
var _nomes_das_acoes: bool = false


func mostrar(dica: int, nomes_das_acoes: bool, delta: float) -> void:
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
	area.size.y = roundf(AREA.size.y * _aberto)
	_caixa(area.grow(2.0), CONTORNO)
	_caixa(area, FUNDO)
	if _aberto < 1.0:
		return
	var placa: Rect2 = Rect2(area.position, Vector2(LARGURA_DA_PLACA, area.size.y))
	_caixa(placa, COR)
	_letras(Vector2(_meio(placa, "DICA"), area.position.y + 14), "DICA", FUNDO)
	_letras(area.position + Vector2(LARGURA_DA_PLACA + MARGEM, 6), Dados.TODAS[_dica]["titulo"], CONTORNO)
	_texto(area.position + Vector2(LARGURA_DA_PLACA + MARGEM, 28), texto(), 11, CONTORNO)
