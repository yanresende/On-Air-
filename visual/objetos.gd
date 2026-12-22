extends Node2D
## Desenha cada objeto com uma silhueta própria: no chão, ou acima de quem o segura.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Dados: GDScript = preload("res://dados/objetos.gd")
const Formas: GDScript = preload("res://visual/formas.gd")
const NA_MAO: Vector2 = Vector2(0, -33)
const NA_MAO_GRANDE: Vector2 = Vector2(0, -42)
const ALTURA_DO_VOO: float = 52.5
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
			if objeto.voo != null:
				# A sombra fica no chão, e o objeto sobe e desce.
				draw_circle(centro, 10.5, Color(0, 0, 0, 0.35))
				centro.y -= sin(objeto.voo.parte() * PI) * ALTURA_DO_VOO + 15.0
			if na_mao:
				centro = _jogadores[objeto.dono] + (NA_MAO_GRANDE if objeto.grande else NA_MAO)
			Formas.desenhar(self, Dados.TODOS[id]["forma"], centro)
			if objeto.quebrado:
				Formas.rachadura(self, centro)
	if _destaque != Mundo.NENHUM:
		_destacar(_objetos[_destaque], Dados.TODOS[_destaque]["nome"])


func _destacar(objeto: Mundo.Objeto, nome: String) -> void:
	var raio: float = 37.5 if objeto.grande else 24.0
	draw_arc(objeto.posicao, raio, 0.0, TAU, 40, Color.WHITE, 2.25)
	if objeto.quebrado:
		nome += " (quebrou)"
	var lugar: Vector2 = objeto.posicao + Vector2(-75, -raio - 6)
	draw_string_outline(ThemeDB.fallback_font, lugar, nome, HORIZONTAL_ALIGNMENT_CENTER, 150, 13, 4, ESCURO)
	draw_string(ThemeDB.fallback_font, lugar, nome, HORIZONTAL_ALIGNMENT_CENTER, 150, 13, Color.WHITE)
