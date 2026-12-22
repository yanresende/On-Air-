extends Node2D
## O motivo de cada mudança da audiência, em cima do quadro da câmera, e os avisos perto do estúdio ao vivo.

const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const BOM: Color = Color(0.25, 0.75, 0.35)
const MEDIO: Color = Color(0.9, 0.6, 0.1)
const NEUTRO: Color = Color(0.35, 0.45, 0.85)
const RUIM: Color = Color(0.9, 0.2, 0.2)
const TAMANHO_DO_MOTIVO: Vector2 = Vector2(116, 15)
## Estúdio -> onde ficam os avisos, em um lugar livre do chão. O flagrante vem logo abaixo.
const AVISOS: Dictionary[int, Vector2] = { 1: Vector2(152, 256), 2: Vector2(440, 400) }
const ABAIXO_DO_AVISO: Vector2 = Vector2(0, 22)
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
var _aviso: String = ""
var _falta_do_flagrante: float = 0.0
var _texto_do_flagrante: String = ""


## "aviso" é para o jogador desta tela, quando ele está no quadro.
func mostrar(turno: Turno, quadro: Rect2, aviso: String, delta: float) -> void:
	_turno = turno
	_quadro = quadro
	_aviso = aviso
	_falta_do_flagrante = maxf(_falta_do_flagrante - delta, 0.0)
	queue_redraw()


## "quem" é o nome de quem apareceu.
func mostrar_flagrante(quem: String) -> void:
	_falta_do_flagrante = SEGUNDOS_DO_FLAGRANTE
	_texto_do_flagrante = "–%d  %s no quadro!" % [Ajustes.QUEDA_POR_JOGADOR, quem]


func _draw() -> void:
	if _turno == null or _turno.estudio_ao_vivo() == 0:
		return
	var estudio: int = _turno.estudio_ao_vivo()
	var palco: Rect2 = DadosDoEstudio.palcos[estudio]
	if _turno.fora_do_ar():
		draw_rect(palco, Color(0.03, 0.03, 0.05, 0.85))
		_texto("FORA DO AR", palco.get_center() + Vector2(0, 5), 34, RUIM)
		_texto("A audiência chegou a zero. Voltamos já!", palco.get_center() + Vector2(0, 28), 13, Color.WHITE)
	elif MOTIVOS.has(_turno.situacao):
		var faixa: Rect2 = Rect2(Vector2(_quadro.get_center().x - TAMANHO_DO_MOTIVO.x / 2.0,
				_quadro.position.y - TAMANHO_DO_MOTIVO.y - 1.0), TAMANHO_DO_MOTIVO)
		var cor: Color = MEDIO
		if _turno.situacao == Audiencia.Situacao.OBJETO_CERTO:
			cor = BOM
		elif _turno.situacao == Audiencia.Situacao.ATUACAO:
			cor = NEUTRO
		elif _turno.situacao == Audiencia.Situacao.JOGADOR_NO_QUADRO:
			cor = RUIM
		draw_rect(faixa, cor)
		_texto(MOTIVOS[_turno.situacao], faixa.get_center() + Vector2(0, 4), 11, Color.WHITE)
	if _aviso != "":
		_texto(_aviso, AVISOS[estudio], 16, Color.WHITE)
	if _falta_do_flagrante > 0.0:
		_texto(_texto_do_flagrante, AVISOS[estudio] + ABAIXO_DO_AVISO, 16,
				Color(1.0, 0.45, 0.4, minf(_falta_do_flagrante * 2.0, 1.0)))


func _texto(texto: String, centro: Vector2, tamanho: int, cor: Color) -> void:
	var lugar: Vector2 = centro - Vector2(300, 0)
	draw_string_outline(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, 600, tamanho, 4, Color(0.05, 0.05, 0.08, cor.a))
	draw_string(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, 600, tamanho, cor)
