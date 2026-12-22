extends "res://testes/caso_de_teste.gd"
## Base para testes com duas partidas ligadas por uma rede de mentira,
## com atraso, variação e perda.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Partida: GDScript = preload("res://base/rede/partida.gd")

const CONVIDADO: int = 2
const AREA: Rect2 = Rect2(0, 0, 1000, 600)
const VELOCIDADE: float = 300.0
const ALCANCE: float = 70.0

## Quem joga. O 1 é o anfitrião; os outros, convidados.
var _ids: Array[int] = [1, CONVIDADO]
var _sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
var _passo_atual: int = 0
var _correio: Array[Dictionary] = []
var _atraso: int = 0
var _variacao: int = 0
var _perda: float = 0.0
var _mundos: Dictionary[int, Mundo] = {}
var _partidas: Dictionary[int, Partida] = {}
## Quem aperta o botão de pegar ou soltar no próximo passo.
var _apertando: Array[int] = []
## Quem está segurando o botão de usar.
var _usando: Array[int] = []
## Quem arremessa no próximo passo, e para onde.
var _arremessando: Dictionary[int, Vector2] = {}
var _ultima_confiavel: Dictionary[int, int] = {}


func _novo_mundo() -> Mundo:
	return Mundo.new(VELOCIDADE, ALCANCE, AREA, [Vector2(300, 300), Vector2(700, 300)] as Array[Vector2])


## Atraso e variação em passos, só de ida. Perda de 0 a 1.
func _ligar(atraso: int, variacao: int, perda: float) -> void:
	_sorteio.seed = 12345
	_atraso = atraso
	_variacao = variacao
	_perda = perda
	for id: int in _ids:
		_mundos[id] = _novo_mundo()
		_partidas[id] = Partida.new(id, _mundos[id], _postar.bind(id))
	_partidas[1].atualizar_jogadores(_ids)


func _postar(para: int, mensagem: Array, confiavel: bool, de: int) -> void:
	var quando: int = _passo_atual + _atraso + _sorteio.randi_range(0, _variacao)
	if confiavel:
		# Nunca se perde nem passa na frente da anterior.
		quando = maxi(quando, _ultima_confiavel.get(para, 0))
		_ultima_confiavel[para] = quando
	if confiavel or _sorteio.randf() >= _perda:
		_correio.append({
			"quando": quando, "de": de, "para": para, "mensagem": mensagem.duplicate(true),
		})


func _andar(passos: int, mexendo: bool) -> void:
	for i: int in passos:
		_passo_atual += 1
		var prontas: Array[Dictionary] = _correio.filter(
				func(carta: Dictionary) -> bool: return carta["quando"] <= _passo_atual)
		_correio = _correio.filter(
				func(carta: Dictionary) -> bool: return carta["quando"] > _passo_atual)
		for carta: Dictionary in prontas:
			_partidas[carta["para"]].receber(carta["de"], carta["mensagem"])
		for id: int in _partidas:
			_partidas[id].passo(_direcao(id) if mexendo else Vector2.ZERO, id in _apertando, id in _usando,
					_arremessando.get(id, Vector2.ZERO))
			_partidas[id].avancar_tela(Partida.PASSO)
		_apertando.clear()
		_arremessando.clear()


## Muda a cada 20 passos, diferente para cada jogador.
func _direcao(id: int) -> Vector2:
	return Vector2.from_angle(floorf(_passo_atual / 20.0) * (1.7 + id))
