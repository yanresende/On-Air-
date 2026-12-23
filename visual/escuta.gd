extends RefCounted
## Descobre que sons os objetos fazem, comparando como eles estão na tela com o quadro anterior.
## Vale igual para o que este jogador faz e para o que os outros fazem.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")

## Objeto -> [dono, voando, quebrado, guardado, gasto].
var _antes: Dictionary[int, Array] = {}


func passo(objetos: Dictionary[int, Mundo.Objeto], encaixes: Array[Vector2]) -> Array[StringName]:
	var sons: Array[StringName] = []
	for id: int in objetos:
		var objeto: Mundo.Objeto = objetos[id]
		var agora: Array = [objeto.dono, objeto.voo != null, objeto.quebrado, objeto.guardado, objeto.gasto]
		var antes: Array = _antes.get(id, agora)
		_antes[id] = agora
		var som: StringName = &""
		if antes[3] == agora[3]:
			som = _som(antes, agora, objeto.posicao in encaixes)
		elif agora[0] != Mundo.NENHUM:
			# Tirou de uma caixa ou de uma máquina.
			som = &"pegar"
		elif antes[0] != Mundo.NENHUM and agora[3]:
			# Deixou em uma delas.
			som = &"encaixar"
		elif antes[3] and DadosDosObjetos.TODOS[id].has("pecas"):
			# Acabou de ser montado. As peças que voltam ao depósito não fazem som.
			som = &"consertar"
		if som != &"" and som not in sons:
			sons.append(som)
	return sons


func _som(antes: Array, agora: Array, encaixado: bool) -> StringName:
	if antes[4] and not agora[4]:
		return &"consertar"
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
