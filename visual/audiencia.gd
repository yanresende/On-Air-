extends Node2D
## O motivo de cada mudança da audiência, em cima do quadro da câmera, e os avisos perto do estúdio ao vivo.

const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Desenho: GDScript = preload("res://visual/desenho.gd")
const BOM: Color = Color(0.25, 0.75, 0.35)
const MEDIO: Color = Color(0.9, 0.6, 0.1)
const NEUTRO: Color = Color(0.35, 0.45, 0.85)
const RUIM: Color = Color(0.9, 0.2, 0.2)
const TAMANHO_DO_MOTIVO: Vector2 = Vector2(116, 15)
## Mapa -> estúdio -> onde ficam os avisos, em um lugar livre do chão. O flagrante vem logo abaixo.
const AVISOS: Dictionary[String, Dictionary] = {
	"mapa_2_estudios": { 1: Vector2(152, 256), 2: Vector2(440, 400) },
	"mapa_3_estudios": { 1: Vector2(480, 282), 2: Vector2(808, 256), 3: Vector2(480, 282) },
	"emissora": { 1: Vector2(580, 232), 2: Vector2(580, 480) },
	"castelo": { 1: Vector2(158, 262), 2: Vector2(760, 262) },
	"estrada": { 1: Vector2(425, 205), 2: Vector2(385, 440) },
	"giratorio": { 1: Vector2(720, 400), 2: Vector2(720, 400) },
	"metro": { 1: Vector2(420, 205), 2: Vector2(480, 440) },
	"neve": { 1: Vector2(158, 256), 2: Vector2(790, 280) },
	"praia": { 1: Vector2(158, 256), 2: Vector2(790, 270) },
	"cafeteria": { 1: Vector2(800, 280) },
}
const ABAIXO_DO_AVISO: Vector2 = Vector2(0, 22)
const ABAIXO_DO_PALCO: float = 70.0
const SEGUNDOS_DO_FLAGRANTE: float = 1.8
const MOTIVOS: Dictionary[int, String] = {
	Audiencia.Situacao.OBJETO_CERTO: "+  Tudo certo",
	Audiencia.Situacao.MARCA_VAZIA: "–  Marca vazia",
	Audiencia.Situacao.SO_O_MOVEL: "–  Falta o objeto",
	Audiencia.Situacao.OBJETO_ERRADO: "–  Objeto errado",
	Audiencia.Situacao.OBJETO_QUEBRADO: "–  Objeto quebrado",
	Audiencia.Situacao.OBJETO_GASTO: "–  Objeto gasto",
	Audiencia.Situacao.OBJETO_SUJO: "–  Objeto sujo",
	Audiencia.Situacao.FIGURINO_ERRADO: "–  Figurino errado",
	Audiencia.Situacao.ATUACAO: "=  Atuação segurando",
	Audiencia.Situacao.JOGADOR_NO_QUADRO: "–  Jogador no quadro",
	Audiencia.Situacao.SEM_PEDIDO: "=  Cliente sem pedido",
	Audiencia.Situacao.PEDIDO_ABERTO: "–  Pedido não servido",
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
	var palco: Rect2 = Fases.mapa(_turno.escolha, _turno.virado).palcos[estudio]
	# Nos mapas novos, logo abaixo do palco.
	var avisos: Vector2 = AVISOS.get(Fases.mapa(_turno.escolha).mapa, {}).get(estudio, Vector2(palco.get_center().x, palco.end.y + ABAIXO_DO_PALCO))
	if _turno.corte == Turno.Corte.TELA_PRETA:
		draw_rect(palco, Color(0.0, 0.0, 0.0, 0.9))
		Desenho.escrever(self, palco.get_center() + Vector2(0, 5), "TELA PRETA", RUIM, 3)
		Desenho.escrever(self, palco.get_center() + Vector2(0, 28), "Corte na mesa do diretor!", Color.WHITE, 1, Desenho.FONTE_PEQUENA)
	elif _turno.fora_do_ar():
		draw_rect(palco, Color(0.03, 0.03, 0.05, 0.85))
		Desenho.escrever(self, palco.get_center() + Vector2(0, 5), "FORA DO AR", RUIM, 3)
		Desenho.escrever(self, palco.get_center() + Vector2(0, 28), "A audiência chegou a zero. Voltamos já!", Color.WHITE, 1, Desenho.FONTE_PEQUENA)
	elif MOTIVOS.has(_turno.situacao):
		var faixa: Rect2 = Rect2(Vector2(_quadro.get_center().x - TAMANHO_DO_MOTIVO.x / 2.0,
				_quadro.position.y - TAMANHO_DO_MOTIVO.y - 1.0), TAMANHO_DO_MOTIVO)
		var cor: Color = MEDIO
		if _turno.situacao == Audiencia.Situacao.OBJETO_CERTO:
			cor = BOM
		elif _turno.situacao in [Audiencia.Situacao.ATUACAO, Audiencia.Situacao.SEM_PEDIDO]:
			cor = NEUTRO
		elif _turno.situacao == Audiencia.Situacao.JOGADOR_NO_QUADRO:
			cor = RUIM
		draw_rect(faixa, cor)
		Desenho.escrever(self, faixa.get_center() + Vector2(0, 4), MOTIVOS[_turno.situacao], Color.WHITE, 1, Desenho.FONTE_PEQUENA)
	if _aviso != "":
		Desenho.escrever(self, avisos, _aviso, Color.WHITE, 2, Desenho.FONTE_PEQUENA)
	if _falta_do_flagrante > 0.0:
		Desenho.escrever(self, avisos + ABAIXO_DO_AVISO, _texto_do_flagrante,
				Color(1.0, 0.45, 0.4, minf(_falta_do_flagrante * 2.0, 1.0)), 2, Desenho.FONTE_PEQUENA)
