extends RefCounted
## As melhores estrelas de cada fase, guardadas neste PC e separadas por modo, e as fases que elas abrem.

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const ARQUIVO: String = "user://progresso.cfg"
const ONLINE: String = "online"
const SOZINHO: String = "sozinho"
const MESMO_PC: String = "mesmo_pc"
const MODOS: Array[String] = [ONLINE, SOZINHO, MESMO_PC]

## O modo da sala atual.
var modo: String = ONLINE
## A opção de liberar todas as fases. As estrelas continuam sendo guardadas.
var tudo_aberto: bool = false
## O que mudou na última partida: se bateu o recorde, quantas estrelas ele tinha e as fases que abriram.
var recorde: bool = false
var antes: int = 0
var abriram: Array[int] = []

var _arquivo: String
## Modo -> fase -> estrelas.
var _melhores: Dictionary[String, Dictionary] = {}


func _init(arquivo: String = ARQUIVO) -> void:
	_arquivo = arquivo
	ler()


## Fica com o melhor entre o arquivo e o que já sabia: outra janela do jogo pode ter guardado algo.
func ler() -> void:
	var dados: ConfigFile = ConfigFile.new()
	if dados.load(_arquivo) != OK:
		return
	for do_modo: String in MODOS:
		for fase: int in Fases.todas:
			var salvo: Variant = dados.get_value(do_modo, _chave(fase), 0)
			if salvo is int:
				_guardar(do_modo, fase, clampi(salvo, 0, Audiencia.MAXIMO_DE_ESTRELAS))


## Uma sala nova não mostra o que mudou na anterior.
func comecar(novo_modo: String) -> void:
	modo = novo_modo
	recorde = false
	abriram = []
	ler()


## O fim de uma partida no modo atual.
func registrar(fase: int, estrelas: int) -> void:
	var abertas_antes: Array[int] = abertas()
	antes = melhor(fase)
	recorde = estrelas > antes
	_guardar(modo, fase, estrelas)
	abriram = []
	for id: int in abertas():
		if id not in abertas_antes:
			abriram.append(id)
	if recorde:
		_salvar()


## As estrelas da fase no modo atual, ou zero se ninguém terminou uma partida nela.
func melhor(fase: int) -> int:
	return _estrelas(modo, fase)


## Cada fase conta uma vez, com o melhor de todos os modos.
func total() -> int:
	var soma: int = 0
	for fase: int in Fases.todas:
		soma += _maior(fase)
	return soma


## Além das estrelas somadas, as fases depois de um chefão pedem uma estrela nele.
func aberta(fase: int) -> bool:
	return tudo_aberto or (total() >= Fases.estrelas_para_abrir(fase) and chefao_vencido(Fases.chefao_antes(fase)))


## Com uma estrela em qualquer modo. Quem já tinha estrela numa fase depois dele, de antes de o chefão
## existir, também passou.
func chefao_vencido(chefao: int) -> bool:
	if chefao == 0 or _maior(chefao) >= 1:
		return true
	var depois: bool = false
	for fase: int in Fases.todas:
		if depois and _maior(fase) >= 1:
			return true
		depois = depois or fase == chefao
	return false


## O melhor de todos os modos.
func _maior(fase: int) -> int:
	var maior: int = 0
	for do_modo: String in MODOS:
		maior = maxi(maior, _estrelas(do_modo, fase))
	return maior


func abertas() -> Array[int]:
	var ids: Array[int] = []
	for fase: int in Fases.todas:
		if aberta(fase):
			ids.append(fase)
	return ids


## Fase -> as melhores estrelas no modo atual.
func melhores() -> Dictionary[int, int]:
	var todas: Dictionary[int, int] = {}
	for fase: int in Fases.todas:
		todas[fase] = melhor(fase)
	return todas


func _salvar() -> void:
	ler()
	var dados: ConfigFile = ConfigFile.new()
	for do_modo: String in _melhores:
		for fase: int in _melhores[do_modo]:
			dados.set_value(do_modo, _chave(fase), _melhores[do_modo][fase])
	dados.save(_arquivo)


func _estrelas(do_modo: String, fase: int) -> int:
	return _melhores.get(do_modo, {}).get(fase, 0)


func _guardar(do_modo: String, fase: int, estrelas: int) -> void:
	if estrelas > _estrelas(do_modo, fase):
		_melhores.get_or_add(do_modo, {})[fase] = estrelas


static func _chave(fase: int) -> String:
	return "fase_%d" % fase
