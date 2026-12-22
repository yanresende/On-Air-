extends Node2D
## A barra de audiência, embaixo do palco, e o motivo de cada mudança, dentro do quadro da câmera.

const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const BARRA: Rect2 = Rect2(195, 229.5, 570, 19.5)
const BOM: Color = Color(0.25, 0.75, 0.35)
const MEDIO: Color = Color(0.9, 0.6, 0.1)
const NEUTRO: Color = Color(0.35, 0.45, 0.85)
const RUIM: Color = Color(0.9, 0.2, 0.2)
const ALTURA_DO_MOTIVO: float = 21.0
const SEGUNDOS_DO_FLAGRANTE: float = 1.8
const MOTIVOS: Dictionary[int, String] = {
	Audiencia.Situacao.OBJETO_CERTO: "+  Tudo certo",
	Audiencia.Situacao.MARCA_VAZIA: "–  Marca vazia",
	Audiencia.Situacao.OBJETO_ERRADO: "–  Objeto errado",
	Audiencia.Situacao.OBJETO_QUEBRADO: "–  Objeto quebrado",
	Audiencia.Situacao.FIGURINO_ERRADO: "–  Figurino errado",
	Audiencia.Situacao.ATUACAO: "=  Atuação segurando",
	Audiencia.Situacao.JOGADOR_NO_QUADRO: "–  Jogador no quadro",
}

var _turno: Turno
var _quadro: Rect2
## Alcança o valor aos poucos. A diferença, ao cair, aparece em vermelho na barra.
var _valor_mostrado: float = 0.0
var _falta_do_flagrante: float = 0.0
var _texto_do_flagrante: String = ""


func mostrar(turno: Turno, quadro: Rect2, delta: float) -> void:
	_turno = turno
	_quadro = quadro
	_valor_mostrado = lerpf(_valor_mostrado, turno.audiencia, minf(4.0 * delta, 1.0))
	_falta_do_flagrante = maxf(_falta_do_flagrante - delta, 0.0)
	queue_redraw()


## "quem" é o nome de quem apareceu.
func mostrar_flagrante(quem: String) -> void:
	_falta_do_flagrante = SEGUNDOS_DO_FLAGRANTE
	_texto_do_flagrante = "–%d  %s no quadro!" % [Ajustes.QUEDA_POR_JOGADOR, quem]


func _draw() -> void:
	if _turno == null or _turno.bloco == 0:
		return
	_desenhar_barra()
	if _turno.fora_do_ar():
		draw_rect(DadosDoEstudio.PALCO, Color(0.03, 0.03, 0.05, 0.85))
		_texto("FORA DO AR", DadosDoEstudio.PALCO.get_center() + Vector2(0, 7.5), 52, RUIM)
		_texto("A audiência chegou a zero. Voltamos já!", DadosDoEstudio.PALCO.get_center() + Vector2(0, 41.25), 16, Color.WHITE)
	elif MOTIVOS.has(_turno.situacao):
		var faixa: Rect2 = Rect2(_quadro.position.x, _quadro.end.y - ALTURA_DO_MOTIVO, _quadro.size.x, ALTURA_DO_MOTIVO)
		var cor: Color = MEDIO
		if _turno.situacao == Audiencia.Situacao.OBJETO_CERTO:
			cor = BOM
		elif _turno.situacao == Audiencia.Situacao.ATUACAO:
			cor = NEUTRO
		elif _turno.situacao == Audiencia.Situacao.JOGADOR_NO_QUADRO:
			cor = RUIM
		draw_rect(faixa, cor)
		_texto(MOTIVOS[_turno.situacao], faixa.get_center() + Vector2(0, 4.5), 13, Color.WHITE)
	if _falta_do_flagrante > 0.0:
		_texto(_texto_do_flagrante, Vector2(BARRA.get_center().x, 309), 21,
				Color(1.0, 0.45, 0.4, minf(_falta_do_flagrante * 2.0, 1.0)))


func _desenhar_barra() -> void:
	var valor: float = _turno.audiencia
	draw_rect(BARRA, Color(0.08, 0.08, 0.12))
	draw_rect(_pedaco(maxf(valor, _valor_mostrado)), Color(1.0, 0.5, 0.45) if _valor_mostrado > valor else BOM.lightened(0.4))
	draw_rect(_pedaco(minf(valor, _valor_mostrado)), RUIM if valor < 25.0 else (MEDIO if valor < 50.0 else BOM))
	draw_rect(BARRA, Color(1, 1, 1, 0.5), false, 1.5)
	_texto("AUDIÊNCIA  %d" % ceili(valor), BARRA.get_center() + Vector2(0, 5.25), 14, Color.WHITE)


func _pedaco(valor: float) -> Rect2:
	return Rect2(BARRA.position, Vector2(BARRA.size.x * valor / Audiencia.MAXIMO, BARRA.size.y))


func _texto(texto: String, centro: Vector2, tamanho: int, cor: Color) -> void:
	var lugar: Vector2 = centro - Vector2(300, 0)
	draw_string_outline(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, 600, tamanho, 4, Color(0.05, 0.05, 0.08, cor.a))
	draw_string(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, 600, tamanho, cor)
