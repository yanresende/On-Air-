extends "res://base/rede/partida.gd"
## A partida de quem joga no mesmo PC: vários jogadores nesta tela e ninguém do outro lado.


## O que um jogador pediu neste passo.
class Entrada:
	var direcao: Vector2
	var pegar_ou_soltar: bool
	var segurando_usar: bool
	var arremesso: Vector2

	func _init(nova_direcao: Vector2, pegar: bool, usar: bool, novo_arremesso: Vector2) -> void:
		direcao = nova_direcao
		pegar_ou_soltar = pegar
		segurando_usar = usar
		arremesso = novo_arremesso


var _anteriores: Dictionary[int, Vector2] = {}


func _init(mundo: Mundo) -> void:
	super(ANFITRIAO, mundo, func(_para: int, _mensagem: Array, _confiavel: bool) -> void: pass)
	_mundo.remover(ANFITRIAO)


func atualizar_jogadores(ids: Array[int]) -> void:
	for id: int in _mundo.posicoes.keys():
		if id not in ids:
			_mundo.remover(id)
	for id: int in ids:
		if not _mundo.posicoes.has(id):
			_mundo.adicionar(id)
	_anteriores = _mundo.posicoes.duplicate()


func passo_de_todos(entradas: Dictionary[int, Entrada]) -> void:
	_numero += 1
	_anteriores = _mundo.posicoes.duplicate()
	var acoes: Dictionary[int, Array] = {}
	for id: int in entradas:
		var entrada: Entrada = entradas[id]
		acoes[id] = [entrada.segurando_usar, entrada.direcao]
		if ((entrada.pegar_ou_soltar or entrada.arremesso != Vector2.ZERO)
				and not _vai_usar(entrada.segurando_usar, id)):
			# Se dois pedem o mesmo objeto, o mundo recusa o segundo.
			var pedido: Mundo.Pedido = _novo_pedido(entrada.arremesso, id)
			if pedido != null:
				acoes[id].append(pedido)
	_mundo.passo(PASSO, acoes)
	_mundo.avancar_montagens(PASSO, usos())


func posicoes_na_tela(fracao: float) -> Dictionary[int, Vector2]:
	var posicoes: Dictionary[int, Vector2] = {}
	for id: int in _mundo.posicoes:
		posicoes[id] = _anteriores.get(id, _mundo.posicoes[id]).lerp(_mundo.posicoes[id], fracao)
	return posicoes
