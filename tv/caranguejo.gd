extends RefCounted
## Um bicho que pega objetos pequenos largados no chão e passeia com eles até alguém encostar nele.
## Só quem conduz chama passo(). Os outros recebem cada trajeto e calculam onde ele está.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const DadosDaProducao: GDScript = preload("res://dados/producao.gd")
## No lugar do id de um jogador, como dono do que ele leva.
const BICHO: int = -1

## O trajeto de agora, e o que ele leva.
var de: Vector2
var para: Vector2
var inicio: float = 0.0
var objeto: int = Mundo.NENHUM

## Veja "caranguejo" em arte/mapas/mapas.json.
var _regras: Dictionary
var _alvo: int = Mundo.NENHUM
var _descansa_ate: float = 0.0
## Objeto -> [onde está largado, desde quando].
var _largados: Dictionary[int, Array] = {}
## Os únicos tipos que ele pega, ou vazio para qualquer objeto pequeno. Veja "so" nas regras.
var _so: Array[int] = []


func _init(regras: Dictionary) -> void:
	_regras = regras
	for nome: String in regras.get("so", []):
		_so.append(DadosDaProducao.tipo(nome))
	de = regras["casa"]
	para = de


## O desenho do bicho, se as regras disserem um, ou vazio para o caranguejo.
func sprite() -> String:
	return _regras.get("sprite", "")


func posicao(tempo: float) -> Vector2:
	var velocidade: float = _regras["velocidade_vazio"] if objeto == Mundo.NENHUM else _regras["velocidade_levando"]
	return de.move_toward(para, velocidade * maxf(tempo - inicio, 0.0))


func seguir(novo_de: Vector2, novo_para: Vector2, novo_inicio: float, novo_objeto: int) -> void:
	de = novo_de
	para = novo_para
	inicio = novo_inicio
	objeto = novo_objeto


## Devolve o trajeto novo, como seguir() recebe, ou vazio se nada mudou. "na_areia" diz se ele pega algo
## largado em um lugar.
func passo(tempo: float, mundo: Mundo, na_areia: Callable, sorteio: RandomNumberGenerator) -> Array:
	var aqui: Vector2 = posicao(tempo)
	_olhar_o_chao(tempo, mundo, na_areia)
	if objeto != Mundo.NENHUM:
		if not mundo.objetos.has(objeto) or mundo.objetos[objeto].dono != BICHO:
			return _para_casa(aqui, tempo)
		for lugar: Vector2 in mundo.posicoes.values():
			if lugar.distance_to(aqui) <= _regras["alcance"]:
				mundo.largar(objeto, aqui)
				_descansa_ate = tempo + _regras["descanso_s"]
				return _para_casa(aqui, tempo)
		return [aqui, _passear(aqui, sorteio), tempo, objeto] if aqui == para else []
	if _alvo != Mundo.NENHUM and not _largados.has(_alvo):
		return _para_casa(aqui, tempo)
	if _alvo == Mundo.NENHUM:
		if tempo < _descansa_ate:
			return []
		_alvo = _mais_perto(aqui, tempo)
		return [aqui, _largados[_alvo][0], tempo, Mundo.NENHUM] if _alvo != Mundo.NENHUM else []
	if aqui != para:
		return []
	var pego: int = _alvo
	_alvo = Mundo.NENHUM
	mundo.levar(pego, BICHO)
	return [aqui, _passear(aqui, sorteio), tempo, pego]


## Larga o que leva e volta ao começo.
func recomecar(tempo: float, mundo: Mundo) -> Array:
	if objeto != Mundo.NENHUM and mundo.objetos.has(objeto) and mundo.objetos[objeto].dono == BICHO:
		mundo.largar(objeto, posicao(tempo))
	_alvo = Mundo.NENHUM
	_descansa_ate = 0.0
	_largados.clear()
	return [_regras["casa"], _regras["casa"], tempo, Mundo.NENHUM]


func _para_casa(aqui: Vector2, tempo: float) -> Array:
	_alvo = Mundo.NENHUM
	return [aqui, _regras["casa"], tempo, Mundo.NENHUM]


func _olhar_o_chao(tempo: float, mundo: Mundo, na_areia: Callable) -> void:
	for id: int in mundo.objetos:
		var lugar: Vector2 = mundo.objetos[id].posicao
		if (mundo.objetos[id].grande or not mundo.esta_solto(id) or not na_areia.call(lugar)
				or (not _so.is_empty() and mundo.tipo(id) not in _so)):
			_largados.erase(id)
		elif not _largados.has(id) or _largados[id][0] != lugar:
			_largados[id] = [lugar, tempo]
	for id: int in _largados.keys():
		if not mundo.objetos.has(id):
			_largados.erase(id)


func _mais_perto(aqui: Vector2, tempo: float) -> int:
	var melhor: int = Mundo.NENHUM
	for id: int in _largados:
		if tempo - _largados[id][1] < _regras["espera_s"]:
			continue
		if melhor == Mundo.NENHUM or aqui.distance_to(_largados[id][0]) < aqui.distance_to(_largados[melhor][0]):
			melhor = id
	return melhor


## Outro ponto da ilha em que ele está.
func _passear(aqui: Vector2, sorteio: RandomNumberGenerator) -> Vector2:
	var pontos: Array = _regras["passeio"].filter(func(ponto: Vector2) -> bool:
			return ponto != aqui and _ilha(ponto) == _ilha(aqui))
	if pontos.is_empty():
		return _regras["casa"]
	return pontos[sorteio.randi_range(0, pontos.size() - 1)]


## Quantos rios há à esquerda deste lugar.
func _ilha(lugar: Vector2) -> int:
	return _regras["meios"].filter(func(meio: float) -> bool: return lugar.x > meio).size()
