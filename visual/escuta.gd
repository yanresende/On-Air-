extends RefCounted
## Descobre que sons os objetos fazem, comparando como eles estão na tela com o quadro anterior.
## Vale igual para o que este jogador faz e para o que os outros fazem.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")

## Objeto -> [dono, voando, quebrado].
var _antes: Dictionary[int, Array] = {}


func passo(objetos: Dictionary[int, Mundo.Objeto], encaixes: Array[Vector2]) -> Array[StringName]:
	var sons: Array[StringName] = []
	for id: int in objetos:
		var objeto: Mundo.Objeto = objetos[id]
		var agora: Array = [objeto.dono, objeto.voo != null, objeto.quebrado]
		var antes: Array = _antes.get(id, agora)
		_antes[id] = agora
		var som: StringName = _som(antes, agora, objeto.posicao in encaixes)
		if som != &"" and som not in sons:
			sons.append(som)
	return sons


func _som(antes: Array, agora: Array, encaixado: bool) -> StringName:
	if agora[2] != antes[2]:
		return &"quebrar" if agora[2] else &"consertar"
	if agora[1] and not antes[1]:
		return &"arremessar"
	if agora[0] != Mundo.NENHUM and antes[0] == Mundo.NENHUM:
		return &"pegar"
	var largou: bool = agora[0] == Mundo.NENHUM and antes[0] != Mundo.NENHUM
	if not agora[1] and (largou or antes[1]):
		return &"encaixar" if encaixado else &"soltar"
	return &""
