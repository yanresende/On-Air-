extends "res://testes/caso_com_rede.gd"
## 10 minutos simulados com ações aleatórias e rede ruim.

const ITEM: int = 1
const PASSOS: int = 10 * 60 * 60

var _direcoes: Dictionary[int, Vector2] = { 1: Vector2.ZERO, CONVIDADO: Vector2.ZERO }
var _acoes: RandomNumberGenerator = RandomNumberGenerator.new()


func teste_dez_minutos_terminam_iguais() -> void:
	# Só de ida, em passos: 4 a 6 dão perto de 150 ms de ida e volta.
	_ligar(4, 2, 0.02)
	_acoes.seed = 2026
	var anfitriao: Mundo = _mundos[1]
	var convidado: Mundo = _mundos[CONVIDADO]
	anfitriao.adicionar_objeto(ITEM, Vector2(500, 300))
	_andar(60, false)

	var vezes: Dictionary[int, int] = { 1: 0, CONVIDADO: 0, Mundo.NENHUM: 0 }
	var contar: Callable = func(id: int) -> void: vezes[anfitriao.objetos[id].dono] += 1
	anfitriao.objeto_mudou.connect(contar)
	var trancos: int = 0
	for i: int in PASSOS:
		_escolher_acoes()
		var antes: Vector2 = convidado.posicoes[CONVIDADO]
		_andar(1, true)
		if antes.distance_to(convidado.posicoes[CONVIDADO]) > VELOCIDADE * Partida.PASSO + 0.01:
			trancos += 1
	_andar(120, false)
	anfitriao.objeto_mudou.disconnect(contar)

	verificar(vezes[1] > 50 and vezes[CONVIDADO] > 50, "os dois pegaram o item várias vezes: %s" % vezes)
	verificar_igual(trancos, 0, "correções visíveis no quadrado do convidado")
	verificar_igual(convidado.posicoes, anfitriao.posicoes, "posições dos jogadores")
	verificar_igual(convidado.objetos.size(), 1, "um item só no convidado")
	verificar_igual(anfitriao.objetos.size(), 1, "um item só no anfitrião")
	verificar_igual(convidado.objetos[ITEM].dono, anfitriao.objetos[ITEM].dono, "dono do item")
	verificar_igual(convidado.objetos[ITEM].posicao, anfitriao.objetos[ITEM].posicao, "lugar do item")


## Cada um vai até o item, vagueia ou para, e aperta o botão de vez em quando.
func _escolher_acoes() -> void:
	for id: int in _direcoes:
		if _acoes.randf() < 0.05:
			var ate_o_item: Vector2 = _mundos[id].objetos[ITEM].posicao - _mundos[id].posicoes[id]
			_direcoes[id] = [
				ate_o_item.normalized(),
				Vector2.from_angle(_acoes.randf_range(0.0, TAU)) * _acoes.randf(),
				Vector2.ZERO,
			][_acoes.randi_range(0, 2)]
		if _acoes.randf() < 0.05:
			_apertando.append(id)


func _direcao(id: int) -> Vector2:
	return _direcoes[id]
