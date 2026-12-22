extends RefCounted
## Troca o figurino do apresentador enquanto alguém segura o botão. Soltar antes perde tudo.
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
		figurino = proximo(figurino)
		trocou.emit(figurino)


## Troca a lista de figurinos. Se o de agora não estiver nela, veste o primeiro.
func mudar_figurinos(figurinos: Array[int]) -> void:
	_figurinos = figurinos
	progresso = 0.0
	if figurino not in _figurinos:
		figurino = _figurinos[0]
		trocou.emit(figurino)


## O que vem depois deste figurino.
func proximo(atual: int) -> int:
	return _figurinos[(_figurinos.find(atual) + 1) % _figurinos.size()]
