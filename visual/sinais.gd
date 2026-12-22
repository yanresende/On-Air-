extends Node2D
## O que os jogadores sinalizaram: um destaque que pulsa, na cor de quem apontou.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const ESCURO: Color = Color(0.05, 0.05, 0.08)

## Onde ficam as estações.
var predio: DadosDoEstudio
## Jogador -> { "tipo", "id", "lugar", "falta", "cor" }. Um sinal por jogador.
var _sinais: Dictionary[int, Dictionary] = {}
var _objetos: Dictionary[int, Mundo.Objeto] = {}
var _jogadores: Dictionary[int, Vector2] = {}


func adicionar(jogador: int, vaga: int, tipo: int, id: int, lugar: Vector2) -> void:
	_sinais[jogador] = { "tipo": tipo, "id": id, "lugar": lugar, "falta": Ajustes.SEGUNDOS_DO_SINAL,
			"cor": Cores.da_vaga(vaga)["cor"] }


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
		var cor: Color = sinal["cor"]
		var pulso: float = absf(sin(sinal["falta"] * 5.0))
		var id: int = sinal["id"]
		match sinal["tipo"]:
			Mundo.Alvo.AREA:
				var area: Rect2 = predio.areas_de_uso[id]
				draw_rect(area.grow(2.25 + pulso * 3.75), cor, false, 4.5)
				_texto(area.get_center() + Vector2(0, area.size.y / 2.0 - 10.5), DadosDoEstudio.NOMES_DAS_AREAS[id], cor)
			Mundo.Alvo.OBJETO:
				# Acompanha o objeto, mesmo se alguém o levar.
				var objeto: Mundo.Objeto = _objetos[id]
				var centro: Vector2 = objeto.posicao + Vector2(0, -16)
				if _jogadores.has(objeto.dono):
					centro = _jogadores[objeto.dono] + Vector2(0, -56)
				_anel(centro, pulso, DadosDosObjetos.TODOS[id]["nome"], cor)
			Mundo.Alvo.ENCAIXE:
				_anel(sinal["lugar"], pulso, "Marca %d" % DadosDoEstudio.numero_da_marca(id), cor)
			_:
				_anel(sinal["lugar"], pulso, "Aqui!", cor)


func _anel(centro: Vector2, pulso: float, texto: String, cor: Color) -> void:
	draw_arc(centro, 36.0 + pulso * 9.0, 0.0, TAU, 48, cor, 4.5)
	_texto(centro + Vector2(0, -51), texto, cor)


func _texto(centro: Vector2, texto: String, cor: Color) -> void:
	var lugar: Vector2 = centro - Vector2(112.5, 0)
	draw_string_outline(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, 225, 18, 6, ESCURO)
	draw_string(ThemeDB.fallback_font, lugar, texto, HORIZONTAL_ALIGNMENT_CENTER, 225, 18, cor)
