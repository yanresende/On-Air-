extends Node2D
## O cartaz sobre o palco quando o programa não está no ar: espera, controles e resultado.

const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const FUNDO: Color = Color(0.07, 0.07, 0.11)
const AMARELO: Color = Color(1.0, 0.85, 0.3)
const VERDE: Color = Color(0.45, 0.9, 0.5)
const FRACO: Color = Color(1, 1, 1, 0.65)
const CONTROLES: Array[Array] = [
	["Setas ou WASD", "andar"],
	["Espaço", "pegar e soltar; segurar arremessa objeto pequeno"],
	["F (segurar)", "atuar no palco, trocar a roupa, consertar"],
	["Q", "sinalizar um objeto ou lugar para o outro"],
]

var _turno: Turno
var _meu_id: int = 0
var _alguem_saiu: bool = false


func mostrar(turno: Turno, meu_id: int, alguem_saiu: bool) -> void:
	_turno = turno
	_meu_id = meu_id
	_alguem_saiu = alguem_saiu
	queue_redraw()


func _draw() -> void:
	if _turno == null or _turno.fase == Turno.Fase.NO_AR:
		return
	var area: Rect2 = DadosDoEstudio.PALCO.grow_individual(0, 6, 0, 40)
	draw_rect(area, FUNDO)
	draw_rect(area, AMARELO, false, 3.0)
	match _turno.fase:
		Turno.Fase.ESPERANDO, Turno.Fase.INTERROMPIDA:
			_desenhar_espera()
		Turno.Fase.INICIO:
			_desenhar_controles()
			_desenhar_prontos("Enter: estou pronto")
		Turno.Fase.RESULTADO:
			_desenhar_resultado()
			_desenhar_prontos("Enter: jogar de novo")


func _desenhar_espera() -> void:
	if _turno.fase == Turno.Fase.INTERROMPIDA:
		_texto(130, "PARTIDA ENCERRADA", 40, AMARELO)
	else:
		_texto(130, "Esperando o outro jogador", 34, AMARELO)
	if _alguem_saiu:
		_texto(180, "O outro jogador saiu ou a conexão dele caiu.", 22)
		_texto(215, "A sala continua aberta para alguém entrar.", 20, FRACO)


func _desenhar_controles() -> void:
	_texto(94, "ON AIR!", 34, AMARELO)
	var y: float = 134.0
	for linha: Array in CONTROLES:
		draw_string(ThemeDB.fallback_font, Vector2(270, y), linha[0], HORIZONTAL_ALIGNMENT_RIGHT, 190, 20, AMARELO)
		draw_string(ThemeDB.fallback_font, Vector2(480, y), linha[1], HORIZONTAL_ALIGNMENT_LEFT, 530, 20)
		y += 32.0
	_texto(258, "No controle: A, X, Y e Start no lugar de Espaço, F, Q e Enter", 15, FRACO)


func _desenhar_resultado() -> void:
	_texto(94, "FIM DO PROGRAMA!", 32, AMARELO)
	for i: int in Audiencia.MAXIMO_DE_ESTRELAS:
		_estrela(Vector2(540 + i * 100, 156), 42.0, AMARELO if i < _turno.estrelas else Color(1, 1, 1, 0.15))
	_texto(240, "Audiência média: %d" % roundi(_turno.media), 26)


func _desenhar_prontos(convite: String) -> void:
	var eu: bool = _meu_id in _turno.prontos
	var outro: bool = _turno.prontos.size() > int(eu)
	if eu:
		_texto(292, "Você está pronto. Esperando o outro jogador...", 24, VERDE)
	else:
		_texto(292, convite, 26, VERDE)
		if outro:
			_texto(322, "O outro jogador já está pronto!", 18, AMARELO)


func _estrela(centro: Vector2, raio: float, cor: Color) -> void:
	var pontos: PackedVector2Array = []
	for i: int in 10:
		pontos.append(centro + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (raio if i % 2 == 0 else raio * 0.42))
	draw_colored_polygon(pontos, cor)


func _texto(y: float, texto: String, tamanho: int, cor: Color = Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(DadosDoEstudio.PALCO.position.x, y), texto,
			HORIZONTAL_ALIGNMENT_CENTER, DadosDoEstudio.PALCO.size.x, tamanho, cor)
