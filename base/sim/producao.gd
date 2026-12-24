extends RefCounted
## As caixas de ingredientes, as máquinas e a lixeira de uma sala, chamadas de postos. Aqui fica só o
## estado deles: quem mexe nos objetos é o mundo. Tudo usa o tipo dos objetos, e não o id de cada um.

## Como uma máquina trabalha: sozinha, enquanto alguém segura o botão, ou uma batida por aperto.
enum Modo { AUTOMATICO, SEGURAR, BATER }
enum Estado { VAZIA, ESPERANDO, TRABALHANDO, PRONTA, QUEIMANDO, QUEIMADA }
const NENHUM: int = 0
const PARADA: float = -1.0
## Só quem decide completa o trabalho. Nos outros, a barra para um pouco antes do fim.
const QUASE: float = 0.01


class Posto:
	## A base do desenho. A distância até ela diz quem alcança.
	var lugar: Vector2

	func _init(novo_lugar: Vector2) -> void:
		lugar = novo_lugar


## Dá sempre o mesmo ingrediente e aceita ele de volta.
class Caixa extends Posto:
	var item: int

	func _init(novo_lugar: Vector2, novo_item: int) -> void:
		super(novo_lugar)
		item = novo_item


## Aceita só estes tipos. O que entra some.
class Lixeira extends Posto:
	var aceita: Array[int]

	func _init(novo_lugar: Vector2, quais: Array[int]) -> void:
		super(novo_lugar)
		aceita = quais


class Receita:
	var entradas: Array[int]
	var saida: int

	func _init(novas_entradas: Array[int], nova_saida: int) -> void:
		entradas = novas_entradas
		saida = nova_saida


## Tudo sai de quanto ela já trabalhou desde que a receita ficou completa, então o convidado só precisa
## saber o que entrou e quanto falta. Nas que pedem batidas, elas contam como segundos.
class Maquina extends Posto:
	var receitas: Array[Receita]
	var segundos: float
	## Quanto tempo o que ficou pronto espera antes de queimar. INF se não queima.
	var queima_apos: float
	## No que vira o que queimou.
	var queimado: int
	## Os últimos segundos antes de queimar, com aviso.
	var segundos_de_aviso: float
	## Os tipos que já entraram, em ordem.
	var entradas: Array[int] = []
	var decorrido: float = PARADA
	var modo: Modo = Modo.AUTOMATICO
	## Enquanto parada, a automática não anda: o que está nela espera, sem se perder.
	var parada: bool = false

	func _init(novo_lugar: Vector2, novas_receitas: Array[Receita], novos_segundos: float,
			novo_queima_apos: float = INF, novo_queimado: int = NENHUM, aviso: float = 0.0) -> void:
		super(novo_lugar)
		receitas = novas_receitas
		segundos = novos_segundos
		queima_apos = novo_queima_apos
		queimado = novo_queimado
		segundos_de_aviso = aviso

	func estado() -> Estado:
		if decorrido == PARADA:
			return Estado.VAZIA if entradas.is_empty() else Estado.ESPERANDO
		if decorrido < segundos:
			return Estado.TRABALHANDO
		if decorrido >= segundos + queima_apos:
			return Estado.QUEIMADA
		return Estado.QUEIMANDO if decorrido >= segundos + queima_apos - segundos_de_aviso else Estado.PRONTA

	## Se ela só anda com alguém trabalhando nela.
	func espera_alguem() -> bool:
		return modo != Modo.AUTOMATICO and estado() == Estado.TRABALHANDO

	## Verdadeiro se ficou pronta agora.
	func trabalhar(quanto: float, decide: bool) -> bool:
		if not espera_alguem():
			return false
		decorrido = minf(decorrido + quanto, segundos if decide else segundos - QUASE)
		return estado() == Estado.PRONTA

	## De 0 a 1.
	func progresso() -> float:
		return clampf(decorrido / segundos, 0.0, 1.0)

	## As receitas que ainda dá para completar, com mais este tipo se ele for dado.
	func possiveis(mais_um: int = NENHUM) -> Array[Receita]:
		return receitas.filter(func(receita: Receita) -> bool:
				var faltam: Array[int] = receita.entradas.duplicate()
				for item: int in entradas + ([mais_um] if mais_um != NENHUM else []):
					if item not in faltam:
						return false
					faltam.erase(item)
				return true)

	func aceita(item: int) -> bool:
		return decorrido == PARADA and item != NENHUM and not possiveis(item).is_empty()

	func por(item: int) -> void:
		entradas.append(item)
		if _completa() != null:
			decorrido = 0.0

	## O que alguém de mãos livres tiraria agora, ou NENHUM: o que ficou pronto ou o último ingrediente.
	func na_saida() -> int:
		match estado():
			Estado.ESPERANDO:
				return entradas[-1]
			Estado.PRONTA, Estado.QUEIMANDO:
				return _completa().saida
			Estado.QUEIMADA:
				return queimado
		return NENHUM

	func tirar() -> void:
		if decorrido == PARADA:
			entradas.pop_back()
		else:
			esvaziar()

	func esvaziar() -> void:
		entradas.clear()
		decorrido = PARADA

	func _completa() -> Receita:
		for receita: Receita in possiveis():
			if receita.entradas.size() == entradas.size():
				return receita
		return null


## Em ordem de id, que começa em 1.
var postos: Dictionary[int, Posto] = {}
## Tipo do que está quente -> no que vira ao esfriar, e em quantos segundos na mão ou no chão.
var esfriam: Dictionary[int, int] = {}
var segundos_quente: Dictionary[int, float] = {}
## Se o que está quente esfria também encaixado em uma marca. Falso: ali ele espera quente.
var esfria_no_encaixe: bool = true
## Tipo do que quebra sempre ao cair de um arremesso que ninguém agarrou -> no que vira.
var quebram: Dictionary[int, int] = {}


func passo(delta: float) -> void:
	for maquina: Maquina in maquinas().values():
		if maquina.decorrido != PARADA and maquina.modo == Modo.AUTOMATICO and not maquina.parada:
			maquina.decorrido += delta


func maquinas() -> Dictionary[int, Maquina]:
	var lista: Dictionary[int, Maquina] = {}
	for id: int in postos:
		if postos[id] is Maquina:
			lista[id] = postos[id]
	return lista


func esvaziar() -> void:
	for maquina: Maquina in maquinas().values():
		maquina.esvaziar()


## Para enviar: por máquina, o id, quantas entradas e quais.
func resumo() -> PackedInt32Array:
	var numeros: PackedInt32Array = []
	var todas: Dictionary[int, Maquina] = maquinas()
	for id: int in todas:
		numeros.append_array([id, todas[id].entradas.size()])
		numeros.append_array(todas[id].entradas)
	return numeros


## O contrário de resumo(). "decorridos" vem na mesma ordem. Falso, sem mudar nada, se não faz sentido.
func adotar(numeros: PackedInt32Array, decorridos: Array[float]) -> bool:
	var todas: Dictionary[int, Maquina] = maquinas()
	var novas: Dictionary[int, Array] = {}
	var i: int = 0
	while i + 1 < numeros.size():
		var quantas: int = numeros[i + 1]
		if not todas.has(numeros[i]) or quantas < 0 or i + 2 + quantas > numeros.size():
			return false
		novas[numeros[i]] = Array(numeros.slice(i + 2, i + 2 + quantas))
		i += 2 + quantas
	if i != numeros.size() or novas.size() != todas.size() or decorridos.size() != novas.size():
		return false
	var qual: int = 0
	for id: int in novas:
		var iguais: bool = Array(todas[id].entradas) == novas[id]
		todas[id].entradas.assign(novas[id])
		# As batidas desta tela que ainda estão a caminho não voltam atrás.
		if iguais and todas[id].espera_alguem() and decorridos[qual] != PARADA:
			decorridos[qual] = maxf(decorridos[qual], todas[id].decorrido)
		# Só uma receita completa trabalha.
		todas[id].decorrido = decorridos[qual] if todas[id]._completa() != null else PARADA
		qual += 1
	return true
