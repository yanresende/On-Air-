extends "res://testes/caso_de_teste.gd"
## Base para testes com conexões ENet de verdade, em uma porta diferente da do jogo.

const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const TransporteSteam: GDScript = preload("res://base/rede/transporte_steam.gd")
const PORTA: int = 24681

var _apis: Array[SceneMultiplayer] = []
var _mensagens: Array[String] = []


func _nova(transporte: TransporteSteam = null) -> SalaDeRede:
	var api: SceneMultiplayer = SceneMultiplayer.new()
	api.root_path = ^"/root"
	_apis.append(api)
	var sala: SalaDeRede = SalaDeRede.new(api, transporte)
	sala.saiu.connect(func(mensagem: String) -> void: _mensagens.append(mensagem))
	return sala


func _esperar(pronto: Callable, limite_ms: int = 3000) -> void:
	var fim: int = Time.get_ticks_msec() + limite_ms
	while not pronto.call() and Time.get_ticks_msec() < fim:
		for api: SceneMultiplayer in _apis:
			api.poll()
		OS.delay_msec(5)


func _fechar(salas: Array[SalaDeRede]) -> void:
	for sala: SalaDeRede in salas:
		sala.sair()
