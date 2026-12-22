extends RefCounted
## A silhueta de cada objeto, igual no chão, na mão e no roteiro.

const ESCURO: Color = Color(0.12, 0.12, 0.15)


static func desenhar(tela: CanvasItem, forma: String, c: Vector2) -> void:
	match forma:
		"fogao":
			_caixa(tela, c, Vector2(49.5, 45), Color(0.9, 0.9, 0.93))
			for canto: Vector2 in [Vector2(-12, -10.5), Vector2(12, -10.5), Vector2(-12, 10.5), Vector2(12, 10.5)]:
				tela.draw_circle(c + canto, 7.5, ESCURO)
				tela.draw_circle(c + canto, 3.75, Color(0.95, 0.35, 0.2))
		"panela":
			_caixa(tela, c, Vector2(39, 6.75), Color(0.35, 0.38, 0.45))
			tela.draw_circle(c, 13.5, Color(0.6, 0.65, 0.72))
			tela.draw_circle(c, 9, Color(0.85, 0.3, 0.2))
		"bolo":
			_caixa(tela, c + Vector2(0, 7.5), Vector2(33, 12), Color(0.75, 0.45, 0.25))
			_caixa(tela, c + Vector2(0, -3), Vector2(22.5, 10.5), Color(1.0, 0.75, 0.85))
			_caixa(tela, c + Vector2(0, -12), Vector2(3, 7.5), Color(1.0, 0.9, 0.4))
		"bancada":
			_caixa(tela, c, Vector2(72, 19.5), Color(0.25, 0.45, 0.85))
			_caixa(tela, c + Vector2(-25.5, 15), Vector2(10.5, 12), Color(0.18, 0.32, 0.62))
			_caixa(tela, c + Vector2(25.5, 15), Vector2(10.5, 12), Color(0.18, 0.32, 0.62))
		"microfone":
			_caixa(tela, c + Vector2(0, 6), Vector2(4.5, 22.5), Color(0.75, 0.75, 0.8))
			_caixa(tela, c + Vector2(0, 16.5), Vector2(18, 3.75), Color(0.75, 0.75, 0.8))
			tela.draw_circle(c + Vector2(0, -9), 7.5, Color(0.55, 0.55, 0.62))
		"mapa":
			_caixa(tela, c, Vector2(39, 28.5), Color(0.35, 0.75, 0.5))
			tela.draw_circle(c + Vector2(-8.25, -3.75), 6, Color(1.0, 0.9, 0.3))
			_caixa(tela, c + Vector2(7.5, 5.25), Vector2(15, 6.75), Color.WHITE)


static func _caixa(tela: CanvasItem, centro: Vector2, tamanho: Vector2, cor: Color) -> void:
	tela.draw_rect(Rect2(centro - tamanho / 2.0, tamanho), cor)


## O apresentador, com cerca de 40 x 90 pixels.
static func apresentador(tela: CanvasItem, c: Vector2, figurino: String) -> void:
	var pele: Color = Color(0.95, 0.76, 0.6)
	_caixa(tela, c + Vector2(-6, 25.5), Vector2(7.5, 19.5), Color(0.2, 0.2, 0.28))
	_caixa(tela, c + Vector2(6, 25.5), Vector2(7.5, 19.5), Color(0.2, 0.2, 0.28))
	match figurino:
		"avental":
			_caixa(tela, c, Vector2(28.5, 34.5), Color(0.85, 0.35, 0.3))
			_caixa(tela, c + Vector2(0, 6), Vector2(19.5, 30), Color(0.97, 0.97, 0.97))
			_caixa(tela, c + Vector2(0, 9), Vector2(10.5, 6.75), Color(0.8, 0.8, 0.85))
		"terno":
			_caixa(tela, c, Vector2(28.5, 34.5), Color(0.13, 0.17, 0.32))
			_caixa(tela, c + Vector2(0, -6), Vector2(9, 21), Color(0.97, 0.97, 0.97))
			_caixa(tela, c + Vector2(0, -3.75), Vector2(3.75, 19.5), Color(0.85, 0.15, 0.2))
	tela.draw_circle(c + Vector2(0, -25.5), 9.75, pele)
	tela.draw_circle(c + Vector2(-3.75, -27), 1.5, ESCURO)
	tela.draw_circle(c + Vector2(3.75, -27), 1.5, ESCURO)
	if figurino == "avental":
		_caixa(tela, c + Vector2(0, -36), Vector2(16.5, 7.5), Color(0.97, 0.97, 0.97))
		tela.draw_circle(c + Vector2(-5.25, -41.25), 6, Color(0.97, 0.97, 0.97))
		tela.draw_circle(c + Vector2(5.25, -41.25), 6, Color(0.97, 0.97, 0.97))
	else:
		_caixa(tela, c + Vector2(0, -34.5), Vector2(18, 5.25), Color(0.3, 0.18, 0.1))


## Por cima de um objeto quebrado.
static func rachadura(tela: CanvasItem, c: Vector2) -> void:
	var risco: PackedVector2Array = [c + Vector2(-15, -15), c + Vector2(-3, -5.25), c + Vector2(-6.75, 2.25), c + Vector2(6, 6),
			c + Vector2(2.25, 10.5), c + Vector2(15, 16.5)]
	tela.draw_polyline(risco, Color.WHITE, 6.75)
	tela.draw_polyline(risco, Color(0.75, 0.05, 0.05), 3.75)
