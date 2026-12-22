extends RefCounted
## Regras dos jogadores e dos objetos na sala. Roda sem abrir o jogo.

## Um objeto foi pego ou solto.
signal objeto_mudou(id: int)

enum Tipo { PEGAR, SOLTAR }

## No lugar do id de um jogador ou de um objeto.
const NENHUM: int = 0


class Objeto:
	## Onde está no chão. Com dono, é onde foi pego.
	var posicao: Vector2
	var dono: int = NENHUM
	## Deixa mais lento quem carrega.
	var grande: bool = false


class Pedido:
	var tipo: Tipo
	var objeto: int

	func _init(novo_tipo: Tipo, novo_objeto: int) -> void:
		tipo = novo_tipo
		objeto = novo_objeto


var posicoes: Dictionary[int, Vector2] = {}
var objetos: Dictionary[int, Objeto] = {}
## Lugares do chão que puxam para si um objeto solto por perto. Cada um cabe um objeto.
var encaixes: Dictionary[int, Vector2] = {}
var raio_do_encaixe: float = 0.0
## Onde segurar o botão de usar faz alguma coisa. O que cada área faz é regra do jogo.
var areas_de_uso: Dictionary[int, Rect2] = {}
## Quem está com o botão de usar apertado, em qualquer lugar.
var segurando: Dictionary[int, bool] = {}
## Quanto da velocidade sobra ao carregar um objeto grande.
var fator_com_objeto_grande: float = 1.0

var _velocidade: float
var _alcance: float
var _area: Rect2
var _entradas: Array[Vector2]


## "area" é onde o centro de um jogador pode estar.
func _init(velocidade: float, alcance: float, area: Rect2, entradas: Array[Vector2]) -> void:
	_velocidade = velocidade
	_alcance = alcance
	_area = area
	_entradas = entradas


## Coloca o jogador no ponto de entrada mais longe dos outros.
func adicionar(id: int) -> void:
	var melhor: Vector2 = _entradas[0]
	var maior_distancia: float = -1.0
	for entrada: Vector2 in _entradas:
		var distancia: float = INF
		for posicao: Vector2 in posicoes.values():
			distancia = minf(distancia, entrada.distance_to(posicao))
		if distancia > maior_distancia:
			maior_distancia = distancia
			melhor = entrada
	posicoes[id] = melhor


## O que o jogador segurava cai onde ele estava, para nenhum objeto sumir.
func remover(id: int) -> void:
	soltar(id, objeto_na_mao(id))
	posicoes.erase(id)
	segurando.erase(id)


func adicionar_objeto(id: int, posicao: Vector2, grande: bool = false) -> void:
	objetos[id] = Objeto.new()
	objetos[id].posicao = posicao
	objetos[id].grande = grande


## acoes[id] é a lista do que o jogador pediu para este passo, em ordem: botão de usar
## apertado ou não (bool), direções (Vector2) e pedidos (Pedido). Costuma ter uma direção; tem mais quando mensagens atrasadas chegam
## juntas, e cada uma vale um passo de movimento.
## Entre jogadores, vale a ordem em que aparecem em "acoes".
func passo(delta: float, acoes: Dictionary[int, Array]) -> void:
	for id: int in acoes:
		for acao: Variant in acoes[id]:
			if acao is bool:
				segurando[id] = acao
			elif acao is Vector2:
				mover(id, acao, delta)
			elif acao is Pedido:
				atender(id, acao)


func atender(jogador: int, pedido: Pedido) -> void:
	match pedido.tipo:
		Tipo.PEGAR:
			pegar(jogador, pedido.objeto)
		Tipo.SOLTAR:
			soltar(jogador, pedido.objeto)


## A área que o jogador está usando, ou NENHUM. Precisa estar com as mãos livres.
## Enquanto usa, ele não anda nem pega objetos.
func uso_de(jogador: int) -> int:
	if not segurando.get(jogador, false) or not posicoes.has(jogador) or objeto_na_mao(jogador) != NENHUM:
		return NENHUM
	for id: int in areas_de_uso:
		if areas_de_uso[id].has_point(posicoes[jogador]):
			return id
	return NENHUM


## Não faz nada se o jogador está usando algo, longe, com a mão ocupada, ou se o objeto tem dono.
func pegar(jogador: int, id_objeto: int) -> void:
	if (not posicoes.has(jogador) or objeto_na_mao(jogador) != NENHUM or uso_de(jogador) != NENHUM
			or not _alcanca(jogador, id_objeto)):
		return
	objetos[id_objeto].dono = jogador
	objeto_mudou.emit(id_objeto)


## Cai aos pés do jogador ou, se houver um encaixe livre por perto, no centro dele.
func soltar(jogador: int, id_objeto: int) -> void:
	if id_objeto == NENHUM or objeto_na_mao(jogador) != id_objeto:
		return
	var encaixe: int = encaixe_ao_alcance(jogador)
	objetos[id_objeto].posicao = encaixes[encaixe] if encaixe != NENHUM else posicoes[jogador]
	objetos[id_objeto].dono = NENHUM
	objeto_mudou.emit(id_objeto)


## O encaixe livre mais próximo em que o jogador soltaria um objeto agora, ou NENHUM.
func encaixe_ao_alcance(jogador: int) -> int:
	var melhor: int = NENHUM
	var menor: float = raio_do_encaixe
	for id: int in encaixes:
		var distancia: float = posicoes[jogador].distance_to(encaixes[id])
		if distancia <= menor and objeto_no_encaixe(id) == NENHUM:
			menor = distancia
			melhor = id
	return melhor


func objeto_no_encaixe(encaixe: int) -> int:
	for id: int in objetos:
		if objetos[id].dono == NENHUM and objetos[id].posicao == encaixes[encaixe]:
			return id
	return NENHUM


func objeto_na_mao(jogador: int) -> int:
	for id: int in objetos:
		if objetos[id].dono == jogador:
			return id
	return NENHUM


## O objeto livre mais próximo que o jogador consegue pegar agora, ou NENHUM.
func objeto_ao_alcance(jogador: int) -> int:
	if not posicoes.has(jogador) or objeto_na_mao(jogador) != NENHUM or uso_de(jogador) != NENHUM:
		return NENHUM
	var melhor: int = NENHUM
	for id: int in objetos:
		if _alcanca(jogador, id) and (melhor == NENHUM
				or _distancia(jogador, id) < _distancia(jogador, melhor)):
			melhor = id
	return melhor


func mover(id: int, direcao: Vector2, delta: float) -> void:
	mover_a(velocidade_de(id), id, direcao, delta)


## A velocidade do jogador agora, conforme o que ele carrega.
func velocidade_de(id: int) -> float:
	if uso_de(id) != NENHUM:
		return 0.0
	var na_mao: int = objeto_na_mao(id)
	if na_mao != NENHUM and objetos[na_mao].grande:
		return _velocidade * fator_com_objeto_grande
	return _velocidade


func mover_a(velocidade: float, id: int, direcao: Vector2, delta: float) -> void:
	if not posicoes.has(id) or not direcao.is_finite():
		return
	var destino: Vector2 = posicoes[id] + direcao.limit_length(1.0) * velocidade * delta
	posicoes[id] = destino.clamp(_area.position, _area.end)


func _alcanca(jogador: int, id_objeto: int) -> bool:
	return (objetos.has(id_objeto) and objetos[id_objeto].dono == NENHUM
			and _distancia(jogador, id_objeto) <= _alcance)


func _distancia(jogador: int, id_objeto: int) -> float:
	return posicoes[jogador].distance_to(objetos[id_objeto].posicao)
