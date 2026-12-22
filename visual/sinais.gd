extends Node2D
## O que os jogadores sinalizaram: um destaque que pulsa, na cor de quem apontou.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const Jogadores: GDScript = preload("res://visual/jogadores.gd")
const ESCURO: Color = Color(0.05, 0.05, 0.08)

## Jogador -> { "tipo", "id", "lugar", "falta" }. Um sinal por jogador.
var _sinais: Dictionary[int, Dictionary] = {}
var _objetos: Dictionary[int, Mundo.Objeto] = {}
var _jogadores: Dictionary[int, Vector2] = {}


func adicionar(jogador: int, tipo: int, id: int, lugar: Vector2) -> void:
	_sinais[jogador] = { "tipo": tipo, "id": id, "lugar": lugar, "falta": Ajustes.SEGUNDOS_DO_SINAL }


func limpar() -> void:
	_sinais.clear()


func mostrar(objetos: Dictionary[int, Mundo.Objeto], jogadores: Dictionary[int, Vector2], delta: float) -> void:
	_objetos = objetos
	_jogadores = jogadores
	for jogador: int in _sinais.keys():
		_sinais[jogador]["falta"] -= delta
		if _sinais[jogador]["falta"] <= 0.0:
			_sinais.erase(jogador)
	queue_redraw()


func _draw() -> void:
	for jogador: int in _sinais:
		var sinal: Dictionary = _sinais[jogador]
		var cor: Color = Jogadores.COR_DO_ANFITRIAO if jogador == Jogadores.ANFITRIAO else Jogadores.COR_DO_CONVIDADO
		var pulso: float = absf(sin(sinal["falta"] * 5.0))
		var id: int = sinal["id"]
		match sinal["tipo"]:
			Mundo.Alvo.AREA:
				var area: Rect2 = DadosDoEstudio.AREAS_DE_USO[id]
				draw_rect(area.grow(3.0 + pulso * 5.0), cor, false, 6.0)
				_texto(area.get_center() + Vector2(0, area.size.y / 2.0 - 14), DadosDoEstudio.NOMES_DAS_AREAS[id], cor)
			Mundo.Alvo.OBJETO:
				# Acompanha o objeto, mesmo se alguém o levar.
				var objeto: Mundo.Objeto = _objetos[id]
				var centro: Vector2 = objeto.posicao
				if _jogadores.has(objeto.dono):
					centro = _jogadores[objeto.dono] + Vector2(0, -44)
				_anel(centro, pulso, DadosDosObjetos.TODOS[id]["nome"], cor)
			Mundo.Alvo.ENCAIXE:
				_anel(sinal["lugar"], pulso, "Marca %d" % id, cor)
			_:
				_anel(sinal["lugar"], pulso, "Aqui!", cor)


func _anel(centro: Vector2, pulso: float, texto: String, cor: Color) -> void:
	draw_arc(centro, 48.0 + pulso * 12.0, 0.0, TAU, 48, cor, 6.0)
	_texto(centro + Vector2(0, -68), texto, cor)


func _texto(centro: Vector2, texto: String, cor: Color) -> void:
	var lugar: Vector2 = centro - Vector2(150, 0)
	draw_string_outline(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, 300, 24, 8, ESCURO)
	draw_string(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, 300, 24, cor)
