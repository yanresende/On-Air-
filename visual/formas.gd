extends RefCounted
## A silhueta de cada objeto, igual no chão, na mão e no roteiro.

const ESCURO: Color = Color(0.12, 0.12, 0.15)


static func desenhar(tela: CanvasItem, forma: String, c: Vector2) -> void:
	match forma:
		"fogao":
			_caixa(tela, c, Vector2(66, 60), Color(0.9, 0.9, 0.93))
			for canto: Vector2 in [Vector2(-16, -14), Vector2(16, -14), Vector2(-16, 14), Vector2(16, 14)]:
				tela.draw_circle(c + canto, 10, ESCURO)
				tela.draw_circle(c + canto, 5, Color(0.95, 0.35, 0.2))
		"panela":
			_caixa(tela, c, Vector2(52, 9), Color(0.35, 0.38, 0.45))
			tela.draw_circle(c, 18, Color(0.6, 0.65, 0.72))
			tela.draw_circle(c, 12, Color(0.85, 0.3, 0.2))
		"bolo":
			_caixa(tela, c + Vector2(0, 10), Vector2(44, 16), Color(0.75, 0.45, 0.25))
			_caixa(tela, c + Vector2(0, -4), Vector2(30, 14), Color(1.0, 0.75, 0.85))
			_caixa(tela, c + Vector2(0, -16), Vector2(4, 10), Color(1.0, 0.9, 0.4))
		"bancada":
			_caixa(tela, c, Vector2(96, 26), Color(0.25, 0.45, 0.85))
			_caixa(tela, c + Vector2(-34, 20), Vector2(14, 16), Color(0.18, 0.32, 0.62))
			_caixa(tela, c + Vector2(34, 20), Vector2(14, 16), Color(0.18, 0.32, 0.62))
		"microfone":
			_caixa(tela, c + Vector2(0, 8), Vector2(6, 30), Color(0.75, 0.75, 0.8))
			_caixa(tela, c + Vector2(0, 22), Vector2(24, 5), Color(0.75, 0.75, 0.8))
			tela.draw_circle(c + Vector2(0, -12), 10, Color(0.55, 0.55, 0.62))
		"mapa":
			_caixa(tela, c, Vector2(52, 38), Color(0.35, 0.75, 0.5))
			tela.draw_circle(c + Vector2(-11, -5), 8, Color(1.0, 0.9, 0.3))
			_caixa(tela, c + Vector2(10, 7), Vector2(20, 9), Color.WHITE)


static func _caixa(tela: CanvasItem, centro: Vector2, tamanho: Vector2, cor: Color) -> void:
	tela.draw_rect(Rect2(centro - tamanho / 2.0, tamanho), cor)


## O apresentador, com cerca de 40 x 90 pixels.
static func apresentador(tela: CanvasItem, c: Vector2, figurino: String) -> void:
	var pele: Color = Color(0.95, 0.76, 0.6)
	_caixa(tela, c + Vector2(-8, 34), Vector2(10, 26), Color(0.2, 0.2, 0.28))
	_caixa(tela, c + Vector2(8, 34), Vector2(10, 26), Color(0.2, 0.2, 0.28))
	match figurino:
		"avental":
			_caixa(tela, c, Vector2(38, 46), Color(0.85, 0.35, 0.3))
			_caixa(tela, c + Vector2(0, 8), Vector2(26, 40), Color(0.97, 0.97, 0.97))
			_caixa(tela, c + Vector2(0, 12), Vector2(14, 9), Color(0.8, 0.8, 0.85))
		"terno":
			_caixa(tela, c, Vector2(38, 46), Color(0.13, 0.17, 0.32))
			_caixa(tela, c + Vector2(0, -8), Vector2(12, 28), Color(0.97, 0.97, 0.97))
			_caixa(tela, c + Vector2(0, -5), Vector2(5, 26), Color(0.85, 0.15, 0.2))
	tela.draw_circle(c + Vector2(0, -34), 13, pele)
	tela.draw_circle(c + Vector2(-5, -36), 2, ESCURO)
	tela.draw_circle(c + Vector2(5, -36), 2, ESCURO)
	if figurino == "avental":
		_caixa(tela, c + Vector2(0, -48), Vector2(22, 10), Color(0.97, 0.97, 0.97))
		tela.draw_circle(c + Vector2(-7, -55), 8, Color(0.97, 0.97, 0.97))
		tela.draw_circle(c + Vector2(7, -55), 8, Color(0.97, 0.97, 0.97))
	else:
		_caixa(tela, c + Vector2(0, -46), Vector2(24, 7), Color(0.3, 0.18, 0.1))


## Por cima de um objeto quebrado.
static func rachadura(tela: CanvasItem, c: Vector2) -> void:
	var risco: PackedVector2Array = [c + Vector2(-20, -20), c + Vector2(-4, -7), c + Vector2(-9, 3), c + Vector2(8, 8),
			c + Vector2(3, 14), c + Vector2(20, 22)]
	tela.draw_polyline(risco, Color.WHITE, 9.0)
	tela.draw_polyline(risco, Color(0.75, 0.05, 0.05), 5.0)
