extends Node2D
## Desenha cada objeto com uma silhueta própria: no chão, ou acima de quem o segura.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Dados: GDScript = preload("res://dados/objetos.gd")
const NA_MAO: Vector2 = Vector2(0, -44)
const NA_MAO_GRANDE: Vector2 = Vector2(0, -56)
const ESCURO: Color = Color(0.12, 0.12, 0.15)

var _objetos: Dictionary[int, Mundo.Objeto] = {}
var _jogadores: Dictionary[int, Vector2] = {}
var _destaque: int = Mundo.NENHUM


## "destaque" é o objeto que o jogador pegaria agora: ganha um contorno e o nome.
func mostrar(objetos: Dictionary[int, Mundo.Objeto], jogadores: Dictionary[int, Vector2], destaque: int) -> void:
	_objetos = objetos
	_jogadores = jogadores
	_destaque = destaque
	queue_redraw()


func _draw() -> void:
	# Os do chão primeiro, para o que está na mão ficar por cima.
	for na_mao: bool in [false, true]:
		for id: int in _objetos:
			var objeto: Mundo.Objeto = _objetos[id]
			if _jogadores.has(objeto.dono) != na_mao:
				continue
			var centro: Vector2 = objeto.posicao
			if na_mao:
				centro = _jogadores[objeto.dono] + (NA_MAO_GRANDE if objeto.grande else NA_MAO)
			_desenhar(Dados.TODOS[id]["forma"], centro)
	if _destaque != Mundo.NENHUM:
		_destacar(_objetos[_destaque], Dados.TODOS[_destaque]["nome"])


func _destacar(objeto: Mundo.Objeto, nome: String) -> void:
	var raio: float = 50.0 if objeto.grande else 32.0
	draw_arc(objeto.posicao, raio, 0.0, TAU, 40, Color.WHITE, 3.0)
	var lugar: Vector2 = objeto.posicao + Vector2(-100, -raio - 8)
	draw_string_outline(ThemeDB.fallback_font, lugar, nome, HORIZONTAL_ALIGNMENT_CENTER, 200, 18, 6, ESCURO)
	draw_string(ThemeDB.fallback_font, lugar, nome, HORIZONTAL_ALIGNMENT_CENTER, 200, 18, Color.WHITE)


func _desenhar(forma: String, c: Vector2) -> void:
	match forma:
		"fogao":
			_caixa(c, Vector2(66, 60), Color(0.9, 0.9, 0.93))
			for canto: Vector2 in [Vector2(-16, -14), Vector2(16, -14), Vector2(-16, 14), Vector2(16, 14)]:
				draw_circle(c + canto, 10, ESCURO)
				draw_circle(c + canto, 5, Color(0.95, 0.35, 0.2))
		"panela":
			_caixa(c, Vector2(52, 9), Color(0.35, 0.38, 0.45))
			draw_circle(c, 18, Color(0.6, 0.65, 0.72))
			draw_circle(c, 12, Color(0.85, 0.3, 0.2))
		"bolo":
			_caixa(c + Vector2(0, 10), Vector2(44, 16), Color(0.75, 0.45, 0.25))
			_caixa(c + Vector2(0, -4), Vector2(30, 14), Color(1.0, 0.75, 0.85))
			_caixa(c + Vector2(0, -16), Vector2(4, 10), Color(1.0, 0.9, 0.4))
		"bancada":
			_caixa(c, Vector2(96, 26), Color(0.25, 0.45, 0.85))
			_caixa(c + Vector2(-34, 20), Vector2(14, 16), Color(0.18, 0.32, 0.62))
			_caixa(c + Vector2(34, 20), Vector2(14, 16), Color(0.18, 0.32, 0.62))
		"microfone":
			_caixa(c + Vector2(0, 8), Vector2(6, 30), Color(0.75, 0.75, 0.8))
			_caixa(c + Vector2(0, 22), Vector2(24, 5), Color(0.75, 0.75, 0.8))
			draw_circle(c + Vector2(0, -12), 10, Color(0.55, 0.55, 0.62))
		"mapa":
			_caixa(c, Vector2(52, 38), Color(0.35, 0.75, 0.5))
			draw_circle(c + Vector2(-11, -5), 8, Color(1.0, 0.9, 0.3))
			_caixa(c + Vector2(10, 7), Vector2(20, 9), Color.WHITE)


func _caixa(centro: Vector2, tamanho: Vector2, cor: Color) -> void:
	draw_rect(Rect2(centro - tamanho / 2.0, tamanho), cor)
