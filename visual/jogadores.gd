extends Node2D
## Desenha cada jogador como um quadrado. O desta tela tem borda branca,
## e quem está no quadro da câmera ganha uma moldura vermelha.

const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const COR_NO_QUADRO: Color = Color(1.0, 0.2, 0.2)
const COR_ATUANDO: Color = Color(1.0, 0.85, 0.3)

var _posicoes: Dictionary[int, Vector2] = {}
var _meu_id: int = 0
## Jogador -> vaga na sala.
var _vagas: Dictionary[int, int] = {}
var _no_quadro: Array[int] = []
var _atuando: Array[int] = []
## Jogador -> parte do fôlego que resta, de 0 a 1.
var _folegos: Dictionary[int, float] = {}
var _relogio: float = 0.0


func mostrar(posicoes: Dictionary[int, Vector2], vagas: Dictionary[int, int], meu_id: int, no_quadro: Array[int], atuando: Array[int],
		folegos: Dictionary[int, float], delta: float) -> void:
	_atuando = atuando
	_folegos = folegos
	_relogio += delta
	_no_quadro = no_quadro
	_posicoes = posicoes
	_vagas = vagas
	_meu_id = meu_id
	queue_redraw()


func _draw() -> void:
	var tamanho: Vector2 = Vector2.ONE * Ajustes.TAMANHO_DO_JOGADOR
	for id: int in _posicoes:
		var quadrado: Rect2 = Rect2(_posicoes[id] - tamanho / 2.0, tamanho)
		var seguro: bool = id in _atuando and _folegos[id] > 0.0
		if id in _atuando:
			_desenhar_bracos(quadrado.get_center())
		if id in _no_quadro:
			draw_rect(quadrado.grow(6.75), COR_ATUANDO if seguro else COR_NO_QUADRO)
		draw_rect(quadrado, Cores.da_vaga(_vagas[id])["cor"])
		if id == _meu_id:
			draw_rect(quadrado.grow(-1.5), Color.WHITE, false, 3.0)
		if id in _atuando:
			_desenhar_sorriso(quadrado.get_center())
		if _folegos[id] < 1.0:
			_desenhar_folego(quadrado, _folegos[id])


func _desenhar_bracos(centro: Vector2) -> void:
	var aceno: float = sin(_relogio * 12.0) * 10.5
	draw_line(centro, centro + Vector2(-34.5, -19.5 + aceno), COR_ATUANDO, 6.75)
	draw_line(centro, centro + Vector2(34.5, -19.5 - aceno), COR_ATUANDO, 6.75)


func _desenhar_sorriso(centro: Vector2) -> void:
	draw_circle(centro + Vector2(-6.75, -4.5), 3, Color(0.1, 0.1, 0.1))
	draw_circle(centro + Vector2(6.75, -4.5), 3, Color(0.1, 0.1, 0.1))
	draw_arc(centro + Vector2(0, 1.5), 8.25, 0.2, PI - 0.2, 16, Color(0.1, 0.1, 0.1), 3.0)


func _desenhar_folego(quadrado: Rect2, folego: float) -> void:
	var barra: Rect2 = Rect2(quadrado.position + Vector2(-3, quadrado.size.y + 9), Vector2(quadrado.size.x + 6, 6))
	draw_rect(barra.grow(1.5), Color(0.08, 0.08, 0.12))
	draw_rect(Rect2(barra.position, Vector2(barra.size.x * folego, barra.size.y)), COR_ATUANDO)
