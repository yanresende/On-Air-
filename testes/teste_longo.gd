extends "res://testes/caso_com_rede.gd"
## 10 minutos simulados com ações aleatórias e rede ruim, com os objetos e as marcas do jogo.

const Estudio: GDScript = preload("res://dados/estudio.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Producao: GDScript = preload("res://dados/producao.gd")
const PASSOS: int = 10 * 60 * 60

var _predio: Estudio = Estudio.new("mapa_2_estudios")

var _direcoes: Dictionary[int, Vector2] = { 1: Vector2.ZERO, CONVIDADO: Vector2.ZERO }
var _acoes: RandomNumberGenerator = RandomNumberGenerator.new()


func teste_dez_minutos_terminam_iguais() -> void:
	# Só de ida, em passos: 4 a 6 dão perto de 150 ms de ida e volta.
	_ligar(4, 2, 0.02)
	_acoes.seed = 2026
	for mundo: Mundo in _mundos.values():
		mundo.fator_com_objeto_grande = 0.6
		mundo.encaixes = _predio.marcas
		mundo.raio_do_encaixe = 80.0
		mundo.areas_de_uso = _predio.areas_de_uso
		mundo.areas_de_conserto = [Estudio.USO_OFICINA]
		mundo.segundos_do_conserto = 1.6
		mundo.zona_do_conserto = Vector2(0.4, 0.8)
		mundo.arremesso_maximo = 420.0
		mundo.velocidade_do_arremesso = 600.0
		mundo.raio_de_captura = 50.0
		mundo.chance_de_quebrar = 0.5
		mundo.receitas = Objetos.receitas()
		mundo.inquebraveis.assign(Producao.itens().keys())
		mundo.areas_de_montagem = [Estudio.USO_OFICINA]
		mundo.segundos_da_montagem = 1.0
		for id: int in Fases.todos_os_objetos(1):
			# Metade do mapa, para os dois se encontrarem mais.
			mundo.adicionar_objeto(id, Fases.lugar_dos_objetos(1).get(id, Vector2.ZERO) * 0.9, Objetos.TODOS[id]["grande"])
			mundo.objetos[id].guardado = Objetos.TODOS[id].has("pecas")
	# Com esta semente, uma atualização antiga chega logo depois de um conserto do convidado.
	_mundos[1].sorteio.seed = 6
	var anfitriao: Mundo = _mundos[1]
	var convidado: Mundo = _mundos[CONVIDADO]
	_andar(60, false)

	var vezes: Dictionary[int, int] = { 1: 0, CONVIDADO: 0, Mundo.NENHUM: 0 }
	var encaixados: Array[int] = [0]
	var contar: Callable = func(id: int) -> void:
		vezes[anfitriao.objetos[id].dono] += 1
		if anfitriao.objetos[id].dono == Mundo.NENHUM and anfitriao.objetos[id].posicao in _predio.marcas.values():
			encaixados[0] += 1
	anfitriao.objeto_mudou.connect(contar)
	var consertos: Array[int] = [0]
	var contar_conserto: Callable = func(_jogador: int, certo: bool, _passou: bool) -> void: consertos[0] += int(certo)
	anfitriao.conserto_terminou.connect(contar_conserto)
	var no_ar: int = 0
	var recusas: int = 0
	var desde_a_recusa: int = 1000
	var trancos_sem_recusa: int = 0
	var maior: float = 0.0
	var passos_usando: int = 0
	for i: int in PASSOS:
		_escolher_acoes()
		var apertou: bool = CONVIDADO in _apertando or _arremessando.has(CONVIDADO)
		var tinha: int = convidado.objeto_na_mao(CONVIDADO)
		var antes: Vector2 = convidado.posicoes[CONVIDADO]
		_andar(1, true)
		desde_a_recusa += 1
		if convidado.objeto_na_mao(CONVIDADO) != tinha and not apertou:
			# A mão mudou sem apertar o botão: o anfitrião recusou.
			recusas += 1
			desde_a_recusa = 0
		elif tinha != Mundo.NENHUM and apertou and anfitriao.objeto_na_mao(CONVIDADO) != tinha:
			# Largou antes de o anfitrião confirmar que pegou: a recusa, se vier, não aparece na mão.
			desde_a_recusa = 0
		var andou: float = antes.distance_to(convidado.posicoes[CONVIDADO])
		maior = maxf(maior, andou)
		if andou > VELOCIDADE * Partida.PASSO + 0.01 and desde_a_recusa > 20:
			trancos_sem_recusa += 1
		for objeto: Mundo.Objeto in anfitriao.objetos.values():
			no_ar += int(objeto.voo != null)
		if anfitriao.uso_de(CONVIDADO) != Mundo.NENHUM:
			passos_usando += 1
	_usando.clear()
	_andar(120, false)
	anfitriao.objeto_mudou.disconnect(contar)
	anfitriao.conserto_terminou.disconnect(contar_conserto)

	verificar(vezes[1] > 50 and vezes[CONVIDADO] > 50, "os dois pegaram objetos várias vezes: %s" % vezes)
	verificar(encaixados[0] > 20, "as marcas foram usadas (%d vezes)" % encaixados[0])
	verificar(passos_usando > 300, "o convidado usou o palco (%d passos)" % passos_usando)
	verificar(no_ar > 600, "houve arremessos (%d passos no ar)" % no_ar)
	verificar(consertos[0] > 3, "houve consertos (%d)" % consertos[0])
	verificar(recusas > 0, "houve recusas (%d)" % recusas)
	# Só uma recusa muda a velocidade já prevista, e a correção é menor que meio jogador.
	verificar_igual(trancos_sem_recusa, 0, "correções sem motivo no quadrado do convidado")
	verificar(maior < 24.0, "maior passo do convidado: %s" % maior)
	verificar_igual(convidado.posicoes, anfitriao.posicoes, "posições dos jogadores")
	verificar_igual(convidado.objetos.size(), anfitriao.objetos.size(), "mesma quantidade de objetos")
	var na_mao: Dictionary[int, int] = {}
	for id: int in anfitriao.objetos:
		var certo: Mundo.Objeto = anfitriao.objetos[id]
		verificar_igual(convidado.objetos[id].dono, certo.dono, "dono do objeto %d" % id)
		verificar_igual(convidado.objetos[id].posicao, certo.posicao, "lugar do objeto %d" % id)
		verificar_igual(convidado.objetos[id].quebrado, certo.quebrado, "objeto %d quebrado" % id)
		verificar_igual(convidado.objetos[id].guardado, certo.guardado, "objeto %d guardado" % id)
		verificar(certo.voo == null and convidado.objetos[id].voo == null, "objeto %d no chão" % id)
		if certo.dono != Mundo.NENHUM:
			verificar(not na_mao.has(certo.dono), "ninguém segura dois objetos")
			na_mao[certo.dono] = id


## Cada um vai até um objeto ou uma marca, vagueia ou para, e aperta o botão de vez em quando.
func _escolher_acoes() -> void:
	for id: int in _direcoes:
		if _acoes.randf() < 0.05:
			var mundo: Mundo = _mundos[id]
			var escolhido: int = mundo.objetos.keys()[_acoes.randi_range(0, mundo.objetos.size() - 1)]
			var destino: Vector2 = mundo.objetos[escolhido].posicao
			if mundo.objeto_na_mao(id) != Mundo.NENHUM:
				destino = _predio.marcas[Estudio.id_da_marca(1, _acoes.randi_range(1, 3))]
				if mundo.objeto_na_mao(id) > 30:
					destino = _predio.oficina.get_center()
			_direcoes[id] = [
				(destino - mundo.posicoes[id]).normalized(),
				(destino - mundo.posicoes[id]).normalized(),
				Vector2.from_angle(_acoes.randf_range(0.0, TAU)) * _acoes.randf(),
				Vector2.ZERO,
			][_acoes.randi_range(0, 3)]
		var na_mao: int = _mundos[id].objeto_na_mao(id)
		if na_mao != Mundo.NENHUM and _mundos[id].objetos[na_mao].quebrado and _acoes.randf() < 0.98:
			# Quase sempre leva o quebrado até a oficina e tenta consertar.
			_direcoes[id] = (_predio.oficina.get_center() - _mundos[id].posicoes[id]).normalized()
			if _predio.oficina.has_point(_mundos[id].posicoes[id]) and _acoes.randf() < 0.03:
				_alternar_uso(id)
			continue
		if _acoes.randf() < 0.05:
			_apertando.append(id)
		elif _acoes.randf() < 0.02:
			_arremessando[id] = Vector2.from_angle(_acoes.randf_range(0.0, TAU)) * _acoes.randf_range(120.0, 420.0)
		if _acoes.randf() < 0.03:
			_alternar_uso(id)


func _alternar_uso(id: int) -> void:
	if id in _usando:
		_usando.erase(id)
	else:
		_usando.append(id)


func _direcao(id: int) -> Vector2:
	return _direcoes[id]
