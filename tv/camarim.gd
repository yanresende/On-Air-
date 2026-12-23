extends RefCounted
## Troca o figurino do apresentador enquanto alguém segura o botão. Soltar antes perde o progresso.
## Quem segura pode escolher outra roupa. Sem escolher, é a próxima da lista.
## Só o do anfitrião vale. Nos outros, serve para mostrar o progresso sem esperar a rede.

signal trocou(figurino: int)

const NENHUM: int = 0
const FOLGA: float = 0.0001

var figurino: int
## Quem está trocando. Cabe um por vez; quem chega depois espera.
var ocupante: int = NENHUM
## De 0 a 1.
var progresso: float = 0.0

var _figurinos: Array[int]
## A roupa escolhida, ou NENHUM para a próxima da lista.
var _escolhido: int = NENHUM
var _segundos: float
## Depois de uma troca, é preciso soltar o botão para começar outra.
var _falta_soltar: bool = false


func _init(figurinos: Array[int], inicial: int, segundos: float) -> void:
	_figurinos = figurinos
	figurino = inicial
	_segundos = segundos


## "usando" é quem segura o botão no camarim.
func passo(delta: float, usando: Array[int]) -> void:
	if ocupante not in usando:
		ocupante = NENHUM if usando.is_empty() else usando[0]
		progresso = 0.0
		_falta_soltar = false
	if ocupante == NENHUM or _falta_soltar:
		return
	progresso += delta / _segundos
	if progresso >= 1.0 - FOLGA:
		progresso = 0.0
		_falta_soltar = true
		figurino = escolha()
		_escolhido = NENHUM
		trocou.emit(figurino)


## Troca a lista de figurinos. Se o de agora não estiver nela, veste o primeiro.
func mudar_figurinos(figurinos: Array[int]) -> void:
	_figurinos = figurinos
	_escolhido = NENHUM
	progresso = 0.0
	if figurino not in _figurinos:
		figurino = _figurinos[0]
		trocou.emit(figurino)


## O que será vestido se alguém segurar até o fim.
func escolha() -> int:
	return _escolhido if _escolhido != NENHUM and _escolhido != figurino else proximo(figurino)


## Mudar de ideia recomeça a troca. A roupa que já está vestida não conta.
func escolher(novo: int) -> void:
	if novo in _figurinos and novo != figurino and novo != escolha():
		_escolhido = novo
		progresso = 0.0


## A roupa à esquerda (-1) ou à direita (1) da escolhida, pulando a que já está vestida.
func ao_lado(lado: int) -> int:
	var i: int = _figurinos.find(escolha())
	for passo_na_lista: int in _figurinos.size():
		i = posmod(i + lado, _figurinos.size())
		if _figurinos[i] != figurino:
			break
	return _figurinos[i]


## O anfitrião contou o que o apresentador veste.
func vestir(novo: int) -> void:
	if novo != figurino:
		figurino = novo
		_escolhido = NENHUM


## O que vem depois deste figurino.
func proximo(atual: int) -> int:
	return _figurinos[(_figurinos.find(atual) + 1) % _figurinos.size()]
