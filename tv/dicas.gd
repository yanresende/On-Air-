extends RefCounted
## Escolhe a dica de agora, uma por vez e cada uma só uma vez por partida, conforme o que as
## pessoas desta tela já fizeram. Só ajuda a ler o jogo: não muda nenhuma regra.

const Dados: GDScript = preload("res://dados/dicas.gd")
const Dica: Dictionary = Dados.Dica
const NENHUMA: int = -1
## Estas passam na frente da que estiver na tela, que volta depois.
const URGENTES: Array[int] = [Dica.CORTE, Dica.FUJA, Dica.REFACA, Dica.RECARREGUE]
## As outras, na ordem em que aparecem se mais de uma servir.
const EM_ORDEM: Array[int] = [Dica.DIRETOR, Dica.EQUIPE, Dica.ROTEIRO, Dica.PEGUE, Dica.LEVE, Dica.ROUPA, Dica.PROXIMO,
		Dica.PRODUZA, Dica.MONTE]
## Ficam até a pessoa conseguir, mas dão a vez a qualquer outra.
const DE_FUNDO: Array[int] = [Dica.PRODUZA, Dica.MONTE]


## O que se vê nesta tela agora.
class Situacao:
	var sou_diretor: bool = false
	## Sozinho ou no mesmo PC, todos veem o roteiro.
	var roteiro_de_todos: bool = false
	## Alguém desta tela carrega um objeto, ou está no palco ao vivo.
	var carregando: bool = false
	## Nenhum objeto que se faz nas máquinas está pronto.
	var falta_produzir: bool = false
	## O que se carrega é uma peça ou um ingrediente, que não vai para o palco.
	var leva_peca: bool = false
	var no_palco: bool = false
	## Quantos objetos estão nas marcas.
	var nas_marcas: int = 0
	var figurino: int = 0
	var falta_do_bloco: float = 0.0
	var tem_proximo: bool = false
	## Quantos objetos ainda estão em peças.
	var em_pecas: int = 0
	## Falta alguém cortar na mesa do diretor.
	var falta_o_corte: bool = false


var _aviso_da_roupa: float
var _agora: int = NENHUMA
## Dica -> há quanto tempo aparece.
var _tempos: Dictionary[int, float] = {}
var _prontas: Dictionary[int, bool] = {}
## O que já aconteceu e ainda pede uma dica.
var _chamadas: Dictionary[int, bool] = {}
var _ja_soltou: bool = false
var _carregava: bool = false
var _marcas_antes: int = 0
var _figurino_antes: int = 0
var _pecas_antes: int = 0
var _faltava_o_corte: bool = false
var _faltava_produzir: bool = false


## "aviso_da_roupa" é quantos segundos antes do fim do bloco lembrar do figurino.
func _init(aviso_da_roupa: float) -> void:
	_aviso_da_roupa = aviso_da_roupa


## Um objeto parou de valer depois de aparecer. "some" é o caso do bolo.
func gastou(some: bool) -> void:
	_chamadas[Dica.REFACA if some else Dica.RECARREGUE] = true


## A dica que deve estar na tela, ou NENHUMA.
func passo(delta: float, situacao: Situacao) -> int:
	_notar(situacao)
	if _agora != NENHUMA:
		_tempos[_agora] = _tempos.get(_agora, 0.0) + delta
		if _tempos[_agora] >= Dados.TODAS[_agora]["segundos"]:
			_prontas[_agora] = true
	if _agora != NENHUMA and not _serve(_agora, situacao):
		_agora = NENHUMA
	if _agora not in URGENTES or (situacao.falta_o_corte and _agora != Dica.CORTE):
		for dica: int in URGENTES:
			if _serve(dica, situacao):
				_agora = dica
				break
	if _agora == NENHUMA or _agora in DE_FUNDO:
		for dica: int in EM_ORDEM:
			if _serve(dica, situacao):
				_agora = dica
				break
	return _agora


## Quem já fez não precisa mais da dica.
func _notar(situacao: Situacao) -> void:
	if situacao.carregando:
		_prontas[Dica.PEGUE] = true
	if _carregava and not situacao.carregando and situacao.nas_marcas > _marcas_antes:
		_prontas[Dica.LEVE] = true
		_ja_soltou = true
	if _figurino_antes != 0 and situacao.figurino != _figurino_antes:
		_prontas[Dica.ROUPA] = true
	if situacao.em_pecas < _pecas_antes:
		_prontas[Dica.MONTE] = true
	if _faltava_produzir and not situacao.falta_produzir:
		_prontas[Dica.PRODUZA] = true
	_faltava_produzir = situacao.falta_produzir
	if situacao.no_palco:
		_chamadas[Dica.FUJA] = true
	if _faltava_o_corte and not situacao.falta_o_corte:
		_prontas[Dica.CORTE] = true
	_faltava_o_corte = situacao.falta_o_corte
	_carregava = situacao.carregando
	_marcas_antes = situacao.nas_marcas
	_figurino_antes = situacao.figurino
	_pecas_antes = situacao.em_pecas


func _serve(dica: int, situacao: Situacao) -> bool:
	if _prontas.has(dica):
		return false
	match dica:
		Dica.CORTE:
			return situacao.falta_o_corte
		Dica.DIRETOR:
			return situacao.sou_diretor and not situacao.roteiro_de_todos
		Dica.EQUIPE:
			return not situacao.sou_diretor and not situacao.roteiro_de_todos
		Dica.ROTEIRO:
			return situacao.roteiro_de_todos
		Dica.PEGUE:
			return true
		Dica.LEVE:
			return situacao.carregando and not situacao.leva_peca
		Dica.ROUPA:
			return situacao.tem_proximo and situacao.falta_do_bloco <= _aviso_da_roupa
		Dica.PRODUZA:
			return situacao.falta_produzir
		Dica.MONTE:
			return situacao.em_pecas > 0
		Dica.PROXIMO:
			return situacao.tem_proximo and _ja_soltou
	return _chamadas.has(dica)
