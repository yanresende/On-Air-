extends RefCounted
## Quem joga neste PC e com qual aparelho. Cada pessoa entra apertando o próprio botão de pegar.

## Alguém entrou ou saiu.
signal mudou

const Aparelho: GDScript = preload("res://base/comandos/aparelho.gd")

## Jogador -> o que ele usa. Os ids começam em 1.
var aparelhos: Dictionary[int, Aparelho] = {}
## Jogadores cujo controle desligou no meio da partida.
var desligados: Array[int] = []
var _maximo: int


func _init(maximo: int) -> void:
	_maximo = maximo


func jogadores() -> Array[int]:
	var ids: Array[int] = aparelhos.keys()
	ids.sort()
	return ids


## Se o controle de alguém desligou, um aparelho livre assume o lugar dele.
func apertou_pegar(numero: int, pode_entrar: bool) -> void:
	if _quem_usa(numero) != 0:
		return
	if not desligados.is_empty():
		aparelhos[desligados.pop_front()] = Aparelho.new(numero)
	elif pode_entrar and aparelhos.size() < _maximo:
		var id: int = 1
		while aparelhos.has(id):
			id += 1
		aparelhos[id] = Aparelho.new(numero)
		mudou.emit()


func sair(id: int) -> void:
	aparelhos.erase(id)
	desligados.erase(id)
	mudou.emit()


## Fora da partida, quem perde o controle sai. No meio dela, o lugar dele espera.
func controle_mudou(numero: int, ligado: bool, jogando: bool) -> void:
	var id: int = _quem_usa(numero)
	if id == 0:
		return
	if ligado:
		desligados.erase(id)
	elif not jogando:
		sair(id)
	elif id not in desligados:
		desligados.append(id)


func esperar_soltar() -> void:
	for aparelho: Aparelho in aparelhos.values():
		aparelho.esperar_soltar()


func _quem_usa(numero: int) -> int:
	for id: int in aparelhos:
		if aparelhos[id].numero == numero:
			return id
	return 0
