extends "res://testes/caso_com_rede.gd"
## Caixas, máquinas e lixeira: a receita do bolo, o que queima, o que cada posto aceita e a rede.

const Producao: GDScript = preload("res://base/sim/producao.gd")
const Dados: GDScript = preload("res://dados/producao.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Estado: Dictionary = Producao.Estado
const BOLO: int = 202
const LONGE: Vector2 = Vector2(700, 100)


func teste_dados_do_bolo() -> void:
	verificar_igual(Fases.produzidos(1), [BOLO], "na fase 1, a equipe faz o bolo")
	verificar_igual(Fases.produzidos(3), [BOLO], "e na 3")
	for fase: int in Fases.todas:
		var producao: Producao = Fases.producao(fase, false)
		verificar_igual(producao == null, Fases.produzidos(fase).is_empty(), "fase %d: máquinas só com receita" % fase)
		for id: int in Fases.produzidos(fase):
			verificar(id not in Fases.no_deposito(fase, 2), "fase %d: %d não está no depósito" % [fase, id])
		if producao == null:
			continue
		for posto: Producao.Posto in producao.postos.values():
			verificar(Fases.mapa(fase).chao.has_point(posto.lugar), "fase %d: dá para chegar" % fase)
			for outro: Producao.Posto in producao.postos.values():
				verificar(outro == posto or posto.lugar.distance_to(outro.lugar) > 40.0, "separados")
		for desenho: Dictionary in Dados.desenhos(Fases.mapa(fase).mapa, producao).values():
			for sprite: String in desenho["sprites"].values():
				verificar(ResourceLoader.exists(sprite), sprite)
	for id: int in Dados.exemplares("mapa_2_estudios", [1]):
		verificar(ResourceLoader.exists(Objetos.TODOS[id]["sprite"]) and Objetos.TODOS[id]["nome"] != "", "desenho e nome de %d" % id)
	verificar_igual(_maquina(_cozinha(1, false), "forno").queima_apos, INF, "na primeira fase, não queima")
	verificar_igual(_maquina(_cozinha(3, false), "forno").queima_apos, 6.0, "na outra, sim")
	verificar_igual(_maquina(_cozinha(3, true), "forno").queima_apos, 12.0, "sozinho, o dobro do tempo")


func teste_receita_inteira() -> void:
	var mundo: Mundo = _cozinha(3, false)
	_pegar_em(mundo, "ovos", "ovos")
	_por_em(mundo, "batedeira")
	verificar_igual(_maquina(mundo, "batedeira").estado(), Estado.ESPERANDO, "falta a farinha")
	_ir(mundo, "batedeira")
	mundo.interagir(1, mundo.posto_ao_alcance(1))
	verificar_igual(_na_mao(mundo), Dados.tipo("ovos"), "de mãos livres, devolve o último")
	_por_em(mundo, "batedeira")
	_pegar_em(mundo, "farinha", "farinha")
	_por_em(mundo, "batedeira")
	verificar_igual(_maquina(mundo, "batedeira").estado(), Estado.TRABALHANDO, "começa sozinha")
	verificar_igual(mundo.posto_ao_alcance(1), Mundo.NENHUM, "ainda não há o que tirar")
	_esperar(mundo, 4.1)
	_pegar_em(mundo, "batedeira", "massa")
	verificar_igual(_maquina(mundo, "batedeira").estado(), Estado.VAZIA, "livre de novo")
	_por_em(mundo, "forno")
	_esperar(mundo, 8.1)
	_ir(mundo, "forno")
	mundo.interagir(1, mundo.posto_ao_alcance(1))
	verificar_igual(_na_mao(mundo), BOLO, "o bolo")
	# Com um pronto, dá para fazer outro.
	_largar(mundo)
	_assar(mundo)
	_esperar(mundo, 8.1)
	_ir(mundo, "forno")
	mundo.interagir(1, mundo.posto_ao_alcance(1))
	verificar_igual(_na_mao(mundo), BOLO, "outro bolo")
	verificar(mundo.objeto_na_mao(1) != BOLO, "de outro exemplar")


func teste_o_que_cada_posto_recusa() -> void:
	var mundo: Mundo = _cozinha(3, false)
	_pegar_em(mundo, "farinha", "farinha")
	_ir(mundo, "forno")
	verificar_igual(mundo.posto_ao_alcance(1), Mundo.NENHUM, "farinha não vai ao forno")
	verificar(mundo.posto_que_recusa(1) != Mundo.NENHUM, "e o jogo diz")
	_ir(mundo, "ovos")
	verificar_igual(mundo.posto_ao_alcance(1), Mundo.NENHUM, "nem à caixa dos ovos")
	_por_em(mundo, "batedeira")
	_pegar_em(mundo, "farinha", "farinha")
	_ir(mundo, "batedeira")
	verificar_igual(mundo.posto_ao_alcance(1), Mundo.NENHUM, "nem duas vezes à batedeira")
	_por_em(mundo, "farinha")
	verificar_igual(_na_mao(mundo), 0, "a caixa aceita de volta o que é dela")
	_pegar_em(mundo, "farinha", "farinha")
	_por_em(mundo, "lixeira")
	verificar_igual(_na_mao(mundo), 0, "a lixeira aceita ingrediente")
	mundo.objetos[BOLO].guardado = false
	mundo.objetos[BOLO].dono = 1
	_ir(mundo, "lixeira")
	verificar_igual(mundo.posto_ao_alcance(1), Mundo.NENHUM, "mas não o bolo pronto")


func teste_o_forno_queima() -> void:
	var mundo: Mundo = _cozinha(3, false)
	_assar(mundo)
	_esperar(mundo, 8.5)
	verificar_igual(_maquina(mundo, "forno").estado(), Estado.PRONTA, "pronto")
	_esperar(mundo, 3.0)
	verificar_igual(_maquina(mundo, "forno").estado(), Estado.QUEIMANDO, "nos 3 segundos finais, avisa")
	_esperar(mundo, 3.0)
	verificar_igual(_maquina(mundo, "forno").estado(), Estado.QUEIMADA, "queimou")
	_ir(mundo, "forno")
	mundo.interagir(1, mundo.posto_ao_alcance(1))
	verificar_igual(_na_mao(mundo), Dados.tipo("queimado"), "sai queimado")
	_ir(mundo, "batedeira")
	verificar_igual(mundo.posto_ao_alcance(1), Mundo.NENHUM, "que não serve para nada")
	_por_em(mundo, "lixeira")
	verificar_igual(_na_mao(mundo), 0, "só para a lixeira")
	mundo = _cozinha(1, false)
	_assar(mundo)
	_esperar(mundo, 60.0)
	verificar_igual(_maquina(mundo, "forno").estado(), Estado.PRONTA, "na primeira fase, espera para sempre")


## O segundo bolo é outro objeto, mas cabe e vale igual ao primeiro.
func teste_qualquer_bolo_vale_no_palco() -> void:
	var mundo: Mundo = _cozinha(3, false)
	mundo.encaixes = Fases.encaixes(3)
	mundo.aceitos = Fases.aceitos(3)
	mundo.suportes = Fases.suportes(3)
	mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
	mundo.adicionar_objeto(2, mundo.encaixes[22], true)
	var outro: int = Dados.copias()[BOLO][0]
	mundo.objetos[outro].guardado = false
	mundo.objetos[outro].dono = 1
	mundo.posicoes[1] = mundo.encaixes[22]
	mundo.soltar(1, outro)
	verificar_igual(mundo.objeto_final(22), outro, "em cima da bancada")
	verificar_igual(mundo.tipo(outro), BOLO, "e conta como o bolo")


## A caixa nunca acaba: o ingrediente esquecido mais longe volta a ela.
func teste_a_caixa_nunca_acaba() -> void:
	var mundo: Mundo = _cozinha(3, false)
	for i: int in Dados.EXEMPLARES + 3:
		_pegar_em(mundo, "ovos", "ovos")
		_largar(mundo)
	var no_chao: int = mundo.objetos.keys().filter(func(id: int) -> bool:
			return mundo.tipo(id) == Dados.tipo("ovos") and not mundo.objetos[id].guardado).size()
	verificar_igual(no_chao, Dados.EXEMPLARES, "nunca mais que isto no chão")
	verificar_igual(mundo.posto_ao_alcance(99), Mundo.NENHUM, "quem ainda não tem posição não alcança nada")
	verificar_igual(mundo.posto_que_recusa(99), Mundo.NENHUM, "nem é recusado")


## O convidado faz o bolo inteiro com a rede ruim, e as duas telas concordam.
func teste_pela_rede() -> void:
	_ligar(9, 2, 0.05)
	for mundo: Mundo in _mundos.values():
		_por_cozinha(mundo, 3, false)
	for passo: Array in [["ovos", 0], ["batedeira", 0], ["farinha", 0], ["batedeira", 300], ["batedeira", 0], ["forno", 520], ["forno", 0]]:
		for mundo: Mundo in _mundos.values():
			mundo.posicoes[CONVIDADO] = _maquina(mundo, passo[0]).lugar + Vector2(0, 12)
		# Até chegarem as posições que já estavam a caminho.
		_andar(25, false)
		_apertando.append(CONVIDADO)
		_andar(45 + passo[1], false)
		for id: int in _maquinas_de(1):
			verificar_igual(_maquinas_de(CONVIDADO)[id].entradas, _maquinas_de(1)[id].entradas, "%s: o mesmo dentro" % passo[0])
			verificar_igual(_maquinas_de(CONVIDADO)[id].estado(), _maquinas_de(1)[id].estado(), "%s: o mesmo estado" % passo[0])
	for mundo: Mundo in _mundos.values():
		verificar_igual(mundo.tipo(mundo.objeto_na_mao(CONVIDADO)), BOLO, "com o bolo na mão")


## Os dois pedem o mesmo bolo: o primeiro leva, e o outro fica de mãos vazias.
func teste_dois_pedem_ao_mesmo_tempo() -> void:
	_ligar(9, 0, 0.0)
	for mundo: Mundo in _mundos.values():
		_por_cozinha(mundo, 3, false)
		for jogador: int in _ids:
			mundo.posicoes[jogador] = _maquina(mundo, "forno").lugar
	_maquina(_mundos[1], "forno").por(Dados.tipo("massa"))
	_partidas[1].reenviar_objetos()
	_andar(60 * 9, false)
	_apertando.assign([1, CONVIDADO])
	_andar(3, false)
	_andar(60, false)
	for mundo: Mundo in _mundos.values():
		verificar_igual(mundo.tipo(mundo.objeto_na_mao(1)), BOLO, "o anfitrião pediu antes")
		verificar_igual(mundo.objeto_na_mao(CONVIDADO), Mundo.NENHUM, "o outro não leva nada")


func _maquinas_de(tela: int) -> Dictionary:
	return _mundos[tela].producao.maquinas()


func _cozinha(fase: int, sozinho: bool) -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.posicoes = { 1: LONGE } as Dictionary[int, Vector2]
	_por_cozinha(mundo, fase, sozinho)
	return mundo


func _por_cozinha(mundo: Mundo, fase: int, sozinho: bool) -> void:
	mundo._alcance = Ajustes.ALCANCE
	mundo.tipos = Dados.tipos()
	mundo.producao = Fases.producao(fase, sozinho)
	for id: int in Fases.da_producao(fase):
		mundo.adicionar_objeto(id, LONGE)
		mundo.objetos[id].guardado = true


## O posto pelo nome da arte.
func _maquina(mundo: Mundo, nome: String) -> Producao.Posto:
	var desenhos: Dictionary[int, Dictionary] = Dados.desenhos("mapa_2_estudios", mundo.producao)
	for id: int in desenhos:
		if nome in (desenhos[id]["sprites"]["vazia"] as String):
			return mundo.producao.postos[id]
	return null


func _ir(mundo: Mundo, nome: String) -> void:
	mundo.posicoes[1] = _maquina(mundo, nome).lugar + Vector2(0, 12)


func _pegar_em(mundo: Mundo, nome: String, item: String) -> void:
	_ir(mundo, nome)
	mundo.interagir(1, mundo.posto_ao_alcance(1))
	verificar_igual(_na_mao(mundo), Dados.tipo(item), "%s de %s" % [item, nome])


func _por_em(mundo: Mundo, nome: String) -> void:
	_ir(mundo, nome)
	mundo.interagir(1, mundo.posto_ao_alcance(1))
	verificar_igual(_na_mao(mundo), 0, "deixou em %s" % nome)


func _assar(mundo: Mundo) -> void:
	for nome: String in ["farinha", "ovos"]:
		_pegar_em(mundo, nome, nome)
		_por_em(mundo, "batedeira")
	_esperar(mundo, 4.1)
	_pegar_em(mundo, "batedeira", "massa")
	_por_em(mundo, "forno")


func _largar(mundo: Mundo) -> void:
	mundo.posicoes[1] = LONGE
	mundo.soltar(1, mundo.objeto_na_mao(1))


func _na_mao(mundo: Mundo) -> int:
	return mundo.tipo(mundo.objeto_na_mao(1))


func _esperar(mundo: Mundo, segundos: float) -> void:
	for i: int in roundi(segundos * 60.0):
		mundo.passo(1.0 / 60.0, {} as Dictionary[int, Array])
