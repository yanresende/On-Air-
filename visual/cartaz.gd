extends Node2D
## O cartaz sobre o palco quando o programa não está no ar: espera, controles e resultado.

const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const FUNDO: Color = Color(0.07, 0.07, 0.11)
const AMARELO: Color = Color(1.0, 0.85, 0.3)
const VERDE: Color = Color(0.45, 0.9, 0.5)
const FRACO: Color = Color(1, 1, 1, 0.65)
const CONTROLES: Array[Array] = [
	["Setas ou WASD", "andar"],
	["Espaço", "pegar e soltar; segurar arremessa objeto pequeno"],
	["F (segurar)", "atuar no palco, trocar a roupa, consertar"],
	["Q", "sinalizar um objeto ou lugar para a equipe"],
]

var _turno: Turno
var _meu_id: int = 0
## O nome de quem saiu por último, ou vazio.
var _quem_saiu: String = ""


func mostrar(turno: Turno, meu_id: int, quem_saiu: String) -> void:
	_turno = turno
	_meu_id = meu_id
	_quem_saiu = quem_saiu
	queue_redraw()


func _draw() -> void:
	if _turno == null or _turno.fase == Turno.Fase.NO_AR:
		return
	var area: Rect2 = DadosDoEstudio.PALCO.grow_individual(0, 4.5, 0, 30)
	draw_rect(area, FUNDO)
	draw_rect(area, AMARELO, false, 2.25)
	match _turno.fase:
		Turno.Fase.ESPERANDO, Turno.Fase.INTERROMPIDA:
			_desenhar_espera()
			if _turno.quantos_jogadores() >= Turno.JOGADORES_PARA_COMECAR:
				_desenhar_prontos("Enter: começar outra partida")
		Turno.Fase.INICIO:
			_desenhar_controles()
			_desenhar_prontos("Enter: estou pronto")
		Turno.Fase.RESULTADO:
			_desenhar_resultado()
			_desenhar_prontos("Enter: jogar de novo")


func _desenhar_espera() -> void:
	if _turno.fase == Turno.Fase.INTERROMPIDA:
		_texto(97.5, "PARTIDA ENCERRADA", 30, AMARELO)
	else:
		_texto(97.5, "Esperando mais jogadores", 25, AMARELO)
	if _quem_saiu != "":
		_texto(135, "%s saiu ou a conexão caiu." % _quem_saiu, 16)
		_texto(161.25, "A sala continua aberta para alguém entrar.", 15, FRACO)


func _desenhar_controles() -> void:
	_texto(70.5, "ON AIR!", 25, AMARELO)
	var y: float = 100.5
	for linha: Array in CONTROLES:
		draw_string(ThemeDB.fallback_font, Vector2(202.5, y), linha[0], HORIZONTAL_ALIGNMENT_RIGHT, 142.5, 15, AMARELO)
		draw_string(ThemeDB.fallback_font, Vector2(360, y), linha[1], HORIZONTAL_ALIGNMENT_LEFT, 397.5, 15)
		y += 24.0
	_texto(193.5, "No controle: A, X, Y e Start no lugar de Espaço, F, Q e Enter", 11, FRACO)


func _desenhar_resultado() -> void:
	_texto(70.5, "FIM DO PROGRAMA!", 24, AMARELO)
	for i: int in Audiencia.MAXIMO_DE_ESTRELAS:
		_estrela(Vector2(405 + i * 75, 117), 31.5, AMARELO if i < _turno.estrelas else Color(1, 1, 1, 0.15))
	_texto(180, "Audiência média: %d" % roundi(_turno.media), 19)


func _desenhar_prontos(convite: String) -> void:
	if _meu_id in _turno.prontos:
		_texto(217.5, "Você está pronto. Falta o resto da equipe...", 18, VERDE)
	else:
		_texto(217.5, convite, 19, VERDE)
	# Um quadrado por jogador: cheio se está pronto, só o contorno se ainda não.
	var x: float = DadosDoEstudio.PALCO.get_center().x - _turno.quantos_jogadores() * 15.0
	for vaga: int in _turno.vagas.size():
		var id: int = _turno.vagas[vaga]
		if id == Turno.NENHUM:
			continue
		var quadrado: Rect2 = Rect2(x + 6.75, 229.5, 16.5, 16.5)
		var cor: Color = Cores.da_vaga(vaga)["cor"]
		draw_rect(quadrado, cor, id in _turno.prontos, -1.0 if id in _turno.prontos else 2.25)
		x += 30.0


func _estrela(centro: Vector2, raio: float, cor: Color) -> void:
	var pontos: PackedVector2Array = []
	for i: int in 10:
		pontos.append(centro + Vector2.from_angle(-PI / 2.0 + i * PI / 5.0) * (raio if i % 2 == 0 else raio * 0.42))
	draw_colored_polygon(pontos, cor)


func _texto(y: float, texto: String, tamanho: int, cor: Color = Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(DadosDoEstudio.PALCO.position.x, y), texto,
			HORIZONTAL_ALIGNMENT_CENTER, DadosDoEstudio.PALCO.size.x, tamanho, cor)
