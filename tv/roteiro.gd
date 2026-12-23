extends RefCounted
## Sorteia o que deve estar em cada marca, bloco a bloco.


class Bloco:
	var programa: int
	## Marca -> objeto.
	var objetos: Dictionary[int, int] = {}
	## O mesmo, depois da reviravolta. Vazio se o programa não tem uma.
	var depois: Dictionary[int, int] = {}
	var figurino: int
	## O que passa a valer no meio do bloco, ou zero se não muda.
	var figurino_depois: int = 0


## Os programas se alternam a cada bloco, na ordem pedida ou em uma sorteada. Quando um volta, a montagem é diferente da anterior.
static func criar(programas: Dictionary[int, Dictionary], marcas: Array[int], quantos: int,
		sorteio: RandomNumberGenerator, ordem_fixa: Array[int] = []) -> Array[Bloco]:
	var ordem: Array[int] = ordem_fixa.duplicate()
	if ordem.is_empty():
		ordem = programas.keys()
		_embaralhar(ordem, sorteio)
	var blocos: Array[Bloco] = []
	var montagens: Dictionary[int, Array] = {}
	var vezes: Dictionary[int, int] = {}
	var ultimo_tema: Dictionary[int, int] = {}
	for i: int in quantos:
		var bloco: Bloco = Bloco.new()
		bloco.programa = ordem[i % ordem.size()]
		var anterior: Array = montagens.get(bloco.programa, [])
		var fixos: Dictionary = programas[bloco.programa].get("fixos", {})
		var temas: Array = programas[bloco.programa].get("temas", [])
		if not temas.is_empty():
			# Nunca o mesmo duas vezes seguidas.
			var podem: Array = range(temas.size()).filter(func(tema: int) -> bool: return tema != ultimo_tema.get(bloco.programa, -1))
			ultimo_tema[bloco.programa] = podem[sorteio.randi_range(0, podem.size() - 1)]
			fixos = temas[ultimo_tema[bloco.programa]]
		var livres: Array[int] = marcas.filter(func(marca: int) -> bool: return not fixos.has(marca))
		var objetos: Array[int] = []
		objetos.assign(programas[bloco.programa]["objetos"].filter(
				func(objeto: int) -> bool: return objeto not in fixos.values()))
		_embaralhar(objetos, sorteio)
		if objetos == anterior and objetos.size() > 1:
			# Girar uma posição muda todas as marcas livres.
			objetos.push_back(objetos.pop_front())
		for marca: int in marcas:
			bloco.objetos[marca] = fixos[marca] if fixos.has(marca) else objetos[livres.find(marca)]
		if programas[bloco.programa].has("reviravolta"):
			var trocadas: Array[int] = livres.duplicate()
			_embaralhar(trocadas, sorteio)
			bloco.depois = bloco.objetos.duplicate()
			bloco.depois[trocadas[0]] = bloco.objetos[trocadas[1]]
			bloco.depois[trocadas[1]] = bloco.objetos[trocadas[0]]
			objetos.assign(livres.map(func(marca: int) -> int: return bloco.depois[marca]))
		montagens[bloco.programa] = objetos
		bloco.figurino = programas[bloco.programa]["figurino"]
		if programas[bloco.programa].has("troca_de_roupa"):
			bloco.figurino_depois = programas[bloco.programa]["troca_de_roupa"]["figurino"]
			if vezes.get(bloco.programa, 0) % 2 == 1:
				# Uma vez em cada ordem, para ninguém decorar.
				bloco.figurino_depois = bloco.figurino
				bloco.figurino = programas[bloco.programa]["troca_de_roupa"]["figurino"]
		vezes[bloco.programa] = vezes.get(bloco.programa, 0) + 1
		blocos.append(bloco)
	return blocos


## O shuffle() da Godot não aceita a semente da partida.
static func _embaralhar(lista: Array[int], sorteio: RandomNumberGenerator) -> void:
	for i: int in range(lista.size() - 1, 0, -1):
		var outro: int = sorteio.randi_range(0, i)
		var valor: int = lista[i]
		lista[i] = lista[outro]
		lista[outro] = valor
