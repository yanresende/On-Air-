extends RefCounted
## Focos que pegam fogo de tempos em tempos. O fogo passa de um foco ou objeto em chamas para o que
## está solto por perto, e o que queima tempo demais se estraga. Quem conduz sorteia e avança; os
## outros só recebem o que está queimando. Não sabe o que é tomada nem extintor.

## Onde o fogo pode começar.
var focos: Array[Vector2] = []
## Segundos entre um foco pegar fogo e o próximo: o menor e o maior.
var intervalo: Vector2 = Vector2(14.0, 22.0)
## Quantos focos podem estar acesos ao mesmo tempo.
var maximo: int = 2
## Quanto tempo em chamas até passar para o que está perto, e a que distância.
var espalha_em: float = 5.0
var raio: float = 56.0
## Quanto tempo um objeto queima até se estragar.
var queima_em: float = 7.0
## Foco -> desde quando está aceso.
var acesos: Dictionary[int, float] = {}
## Objeto -> desde quando está em chamas.
var em_chamas: Dictionary[int, float] = {}
var _sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
var _proximo: float = INF


## Apaga tudo e sorteia quando o primeiro foco acende.
func recomecar(semente: int, tempo: float) -> void:
	acesos.clear()
	em_chamas.clear()
	_sorteio.seed = semente
	_proximo = tempo + _sorteio.randf_range(intervalo.x, intervalo.y)


## Só quem conduz. "soltos" é objeto -> lugar, do que pode pegar fogo. Devolve os que se estragaram e
## se algo mudou.
func passo(tempo: float, soltos: Dictionary[int, Vector2]) -> Dictionary:
	var mudou: bool = false
	if tempo >= _proximo:
		_proximo = tempo + _sorteio.randf_range(intervalo.x, intervalo.y)
		var apagados: Array[int] = []
		for i: int in focos.size():
			if not acesos.has(i):
				apagados.append(i)
		if not apagados.is_empty() and acesos.size() < maximo:
			acesos[apagados[_sorteio.randi_range(0, apagados.size() - 1)]] = tempo
			mudou = true
	for id: int in em_chamas.keys():
		if not soltos.has(id):
			em_chamas.erase(id)
			mudou = true
	var fontes: Array[Vector2] = []
	for i: int in acesos:
		if tempo - acesos[i] >= espalha_em:
			fontes.append(focos[i])
	for id: int in em_chamas:
		if tempo - em_chamas[id] >= espalha_em:
			fontes.append(soltos[id])
	for id: int in soltos:
		if not em_chamas.has(id) and fontes.any(func(fonte: Vector2) -> bool: return fonte.distance_to(soltos[id]) <= raio):
			em_chamas[id] = tempo
			mudou = true
	var queimados: Array[int] = []
	for id: int in em_chamas.keys():
		if tempo - em_chamas[id] >= queima_em:
			queimados.append(id)
			em_chamas.erase(id)
			mudou = true
	return { "mudou": mudou, "queimados": queimados }


## Se há fogo a esta distância.
func perto(lugar: Vector2, distancia: float, soltos: Dictionary[int, Vector2]) -> bool:
	for i: int in acesos:
		if focos[i].distance_to(lugar) <= distancia:
			return true
	for id: int in em_chamas:
		if soltos.has(id) and soltos[id].distance_to(lugar) <= distancia:
			return true
	return false


## Apaga o que estiver a esta distância. Devolve se apagou algo.
func apagar_perto(lugar: Vector2, distancia: float, soltos: Dictionary[int, Vector2]) -> bool:
	var apagou: bool = false
	for i: int in acesos.keys():
		if focos[i].distance_to(lugar) <= distancia:
			acesos.erase(i)
			apagou = true
	for id: int in em_chamas.keys():
		if soltos.has(id) and soltos[id].distance_to(lugar) <= distancia:
			em_chamas.erase(id)
			apagou = true
	return apagou


## Quem recebe: o que está queimando agora. Os que já queimavam continuam com a hora que tinham.
func receber(novos_focos: PackedInt32Array, novos_objetos: PackedInt32Array, tempo: float) -> void:
	var antes_focos: Dictionary[int, float] = acesos.duplicate()
	var antes_objetos: Dictionary[int, float] = em_chamas.duplicate()
	acesos.clear()
	em_chamas.clear()
	for i: int in novos_focos:
		if i >= 0 and i < focos.size():
			acesos[i] = antes_focos.get(i, tempo)
	for id: int in novos_objetos:
		em_chamas[id] = antes_objetos.get(id, tempo)
