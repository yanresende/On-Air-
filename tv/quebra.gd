extends RefCounted
## A máquina de espresso do balcão do chefão: avisa, quebra e espera alguém consertar.
## O anfitrião sorteia e decide; os outros recebem o estado e só mostram. O conserto é como o da
## oficina: segurar e soltar com a barra na faixa certa. Errar deixa tentar de novo.

enum Estado { FUNCIONANDO, AVISANDO, QUEBRADA }

## "a_cada": [mínimo, máximo] de segundos entre uma quebra e a seguinte, contados do começo do ato
## ou do conserto. Nunca nos primeiros nem nos últimos segundos do ato. Veja Chefao.quebra().
var estado: Estado = Estado.FUNCIONANDO
## Quando o estado de agora começou.
var desde: float = 0.0

var _regras: Dictionary
var _sorteio: RandomNumberGenerator
var _inicio: float
var _fim: float
var _segundos_do_conserto: float
var _zona: Vector2
## Quando ela começa a avisar, ou INF se não quebra mais neste ato.
var _proxima: float = INF
## Jogador -> há quantos segundos segura o conserto.
var _consertos: Dictionary[int, float] = {}


## "zona" é a faixa certa da barra, em partes de "segundos_do_conserto", como em Ajustes.ZONA_DO_CONSERTO.
func _init(regras: Dictionary, inicio: float, fim: float, segundos_do_conserto: float, zona: Vector2,
		semente: int) -> void:
	_regras = regras
	_inicio = inicio
	_fim = fim
	_segundos_do_conserto = segundos_do_conserto
	_zona = zona
	_sorteio = RandomNumberGenerator.new()
	_sorteio.seed = semente
	# Sem regras, como em quem só recebe o estado, ela nunca quebra sozinha.
	if not regras.is_empty():
		_sortear_a_proxima(inicio)


## Só no anfitrião. "consertando" são os jogadores que seguram o botão de usar no balcão agora, de mãos
## livres. Devolve verdadeiro se o estado mudou.
func passo(tempo: float, delta: float, consertando: Array[int]) -> bool:
	match estado:
		Estado.FUNCIONANDO:
			if tempo >= _proxima:
				_mudar(Estado.AVISANDO, tempo)
				return true
		Estado.AVISANDO:
			if tempo >= desde + float(_regras["aviso"]):
				_mudar(Estado.QUEBRADA, tempo)
				return true
		Estado.QUEBRADA:
			if avancar_conserto(delta, consertando):
				_mudar(Estado.FUNCIONANDO, tempo)
				_sortear_a_proxima(tempo)
				return true
	return false


## Também nos outros, só para a barra de quem conserta. Verdadeiro se alguém soltou na faixa certa.
func avancar_conserto(delta: float, consertando: Array[int]) -> bool:
	if estado != Estado.QUEBRADA:
		_consertos.clear()
		return false
	var certo: bool = false
	for jogador: int in _consertos.keys():
		if jogador in consertando:
			continue
		# Soltou: vale se a barra estava na faixa.
		certo = certo or _consertos[jogador] >= _zona.x * _segundos_do_conserto
		_consertos.erase(jogador)
	for jogador: int in consertando:
		_consertos[jogador] = _consertos.get(jogador, 0.0) + delta
		# Passou da faixa: a barra volta ao começo, e ele pode tentar de novo sem soltar.
		if _consertos[jogador] > _zona.y * _segundos_do_conserto:
			_consertos[jogador] = 0.0
	if certo:
		_consertos.clear()
	return certo


## De 0 a 1, ou 0 para quem não conserta.
func progresso(jogador: int) -> float:
	return _consertos.get(jogador, 0.0) / _segundos_do_conserto


## A faixa certa da barra, de 0 a 1.
func zona() -> Vector2:
	return _zona


## Outro ato do chefão: ela só quebra entre "inicio" e "fim". Se já está quebrada, continua.
func novo_ato(inicio: float, fim: float) -> void:
	_inicio = inicio
	_fim = fim
	if estado == Estado.FUNCIONANDO:
		_sortear_a_proxima(inicio)


## O estado que o anfitrião mandou.
func receber(novo_estado: int, novo_desde: float) -> void:
	estado = novo_estado as Estado
	desde = novo_desde
	if estado != Estado.QUEBRADA:
		_consertos.clear()


func _mudar(novo: Estado, tempo: float) -> void:
	estado = novo
	desde = tempo
	_consertos.clear()


func _sortear_a_proxima(depois_de: float) -> void:
	var a_cada: Array = _regras["a_cada"]
	_proxima = maxf(depois_de + _sorteio.randf_range(a_cada[0], a_cada[1]),
			_inicio + float(_regras["nunca_nos_primeiros"]))
	# Quebrada até o fim, ninguém teria tempo de consertar.
	if _proxima + float(_regras["aviso"]) > _fim - float(_regras["nunca_nos_ultimos"]):
		_proxima = INF
