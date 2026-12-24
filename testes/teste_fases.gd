extends "res://testes/caso_com_turno.gd"

const Figurinos: GDScript = preload("res://dados/figurinos.gd")
## Uma fase só destes testes: os mesmos programas com os estúdios trocados e só um figurino novo.
const DE_TESTE: int = 99


func teste_dados_de_cada_fase() -> void:
	var fonte: Font = load("res://visual/provisorio/fonte.fnt")
	for fase: int in Fases.todas:
		var nome: String = Fases.todas[fase]["nome"]
		var pedidos: Array[int] = []
		var estudios: Array[int] = []
		for programa: int in Fases.programas(fase):
			pedidos.append_array(Fases.programas(fase)[programa].get("moveis", {}).values())
			pedidos.append_array(Fases.programas(fase)[programa]["objetos"])
			estudios.append(Fases.estudio_de(fase, programa))
			verificar(Fases.mapa(fase).palcos.has(estudios[-1]), "%s: o estúdio existe" % nome)
			verificar_igual(estudios.count(estudios[-1]), 1, "%s: um programa por estúdio" % nome)
		var lugares: Dictionary[int, Vector2] = Fases.lugar_dos_objetos(fase)
		pedidos.sort()
		var no_deposito: Array[int] = lugares.keys()
		no_deposito.sort()
		var prontos: Array[int] = []
		var em_pecas: Array[int] = Fases.em_pecas(fase, Fases.JOGADORES_NA_ESPERA)
		for id: int in pedidos.filter(func(pedido: int) -> bool: return pedido not in Fases.produzidos(fase)):
			prontos.append_array(Objetos.TODOS[id]["pecas"] if id in em_pecas else [id])
		prontos.sort()
		if Fases.chefao(fase):
			# No chefão, os itens saem das máquinas: no depósito, só os móveis.
			prontos.assign(Fases.programas(fase).values().reduce(func(soma: Array, programa: Dictionary) -> Array:
					return soma + programa["moveis"].values(), []))
			prontos.sort()
		verificar_igual(no_deposito, prontos, "%s: só os objetos dos programas, em peças" % nome)
		for id: int in lugares:
			verificar(Fases.mapa(fase).deposito.has_point(lugares[id]), "%s: %s no depósito" % [nome, Objetos.TODOS[id]["nome"]])
		for figurino: int in Fases.figurinos(fase):
			verificar(Figurinos.TODOS.has(figurino), "%s: o figurino existe" % nome)
		for letra: String in nome.to_upper():
			verificar(fonte.has_char(letra.unicode_at(0)), "%s em %s" % [letra, nome])


## A câmera do esporte sai mais vezes das marcas, e a do telejornal continua como sempre foi.
func teste_cada_programa_tem_o_ritmo_dele() -> void:
	_na_espera()
	_turnos[1].escolher_fase(2)
	_confirmar_na_fase(2)
	var trajetos: Dictionary[int, Array] = { 2: [], 3: [] }
	_turnos[1]._camera.trajeto_decidido.connect(func(trajeto: Array) -> void:
		if trajeto[0] != trajeto[1]:
			trajetos[_turnos[1].programa].append(trajeto))
	_andar_com_turno(PASSOS_DO_BLOCO * 2)
	verificar(trajetos[3].size() > trajetos[2].size(), "esporte: %d saídas, telejornal: %d" % [
			trajetos[3].size(), trajetos[2].size()])
	for programa: int in trajetos:
		var ritmo: Dictionary = Programas.TODOS[programa].get("camera", {})
		var velocidade: float = ritmo.get("velocidade", Ajustes.VELOCIDADE_DA_CAMERA)
		for trajeto: Array in trajetos[programa]:
			var caminho: float = _predio.quadros[trajeto[0]].distance_to(_predio.quadros[trajeto[1]])
			verificar(is_equal_approx(trajeto[3], caminho / velocidade), "velocidade do programa")
		for i: int in range(1, trajetos[programa].size()):
			var parada: float = trajetos[programa][i][2] - trajetos[programa][i - 1][2] - trajetos[programa][i - 1][3]
			verificar(parada >= ritmo.get("parada_minima", Ajustes.CAMERA_PARADA_MINIMA) - 0.001
					and parada <= ritmo.get("parada_maxima", Ajustes.CAMERA_PARADA_MAXIMA) + 0.001, "parada do programa")
	for programa: Dictionary in Programas.TODOS.values():
		if programa.has("camera"):
			verificar(programa["camera"]["parada_minima"] > Ajustes.ANTECEDENCIA_DO_TRAJETO, "dá tempo de avisar")
	Fases.todas.erase(DE_TESTE)


func teste_escolha_chega_a_todos_e_desfaz_as_confirmacoes() -> void:
	_na_espera()
	_turnos[1].receber_pedido(1, [Turno.Pedido.PRONTO, 1])
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].prontos, PackedInt32Array([1]), "um confirmou")
	_turnos[1].escolher_fase(DE_TESTE)
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_turnos[id].escolha, DE_TESTE, "todos veem a escolha")
		verificar(_turnos[id].prontos.is_empty(), "precisa confirmar de novo")
		verificar_igual(_turnos[id].figurino, 2, "só há figurinos da fase")
	# Uma confirmação da fase anterior que chegou atrasada não vale.
	_turnos[1].receber_pedido(CONVIDADO, [Turno.Pedido.PRONTO, 1])
	_andar_com_turno(30)
	verificar(_turnos[1].prontos.is_empty(), "confirmou outra fase")
	_turnos[1].confirmar()
	_turnos[CONVIDADO].confirmar()
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].fase, Turno.Fase.NO_AR, "começou")
	verificar_igual(_turnos[CONVIDADO].programa, 2, "o programa da fase")
	verificar_igual(_turnos[CONVIDADO].estudio_ao_vivo(), 2, "no estúdio da fase")
	verificar(_turnos[1]._camera.marca_parada(_partidas[1].tempo()) > 20, "a câmera foi para lá")
	Fases.todas.erase(DE_TESTE)


func teste_so_o_anfitriao_escolhe_e_so_fora_do_ar() -> void:
	_na_espera()
	_turnos[CONVIDADO].escolher_fase(DE_TESTE)
	_turnos[1].escolher_fase(12345)
	_andar_com_turno(30)
	verificar_igual(_turnos[1].escolha, 1, "o convidado não escolhe, e a fase precisa existir")
	verificar_igual(_turnos[CONVIDADO].escolha, 1, "nem na tela dele")
	_confirmar_todos()
	_andar_com_turno(30)
	_turnos[1].escolher_fase(DE_TESTE)
	verificar_igual(_turnos[1].escolha, 1, "não muda no ar")
	Fases.todas.erase(DE_TESTE)


func teste_objetos_trocam_iguais_nas_duas_telas() -> void:
	_na_espera()
	for id: int in _mundos:
		_mundos[id].adicionar_objeto(1, _mundos[id].posicoes.get(CONVIDADO, Vector2(700, 300)))
		_turnos[id].escolha_mudou.connect(_trocar_objetos.bind(id))
	_apertando = [CONVIDADO]
	_andar_com_turno(60)
	verificar_igual(_mundos[1].objetos[1].dono, CONVIDADO, "na mão")
	# Pede para soltar o objeto que o anfitrião está tirando no mesmo instante.
	_apertando = [CONVIDADO]
	_turnos[1].escolher_fase(DE_TESTE)
	_andar_com_turno(60)
	for id: int in _mundos:
		verificar_igual(_mundos[id].objetos.keys(), [4], "só o objeto novo")
		verificar_igual(_mundos[id].objetos[4].dono, Mundo.NENHUM, "ninguém segura")
		verificar_igual(_mundos[id].objetos[4].posicao, Vector2(500, 200), "no lugar")
	Fases.todas.erase(DE_TESTE)


func teste_quem_chega_depois_recebe_a_fase() -> void:
	_na_espera()
	_turnos[1].escolher_fase(DE_TESTE)
	_enviados.clear()
	_turnos[1].atualizar_jogadores([1])
	_andar_com_turno(5)
	_turnos[1].atualizar_jogadores([1, CONVIDADO])
	_turnos[CONVIDADO].escolha = 1
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].escolha, DE_TESTE, "recebeu a escolha")
	Fases.todas.erase(DE_TESTE)


func _confirmar_na_fase(fase: int) -> void:
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, fase])


func _trocar_objetos(id: int) -> void:
	_mundos[id].tirar_objetos()
	_mundos[id].adicionar_objeto(4, Vector2(500, 200))
	_partidas[id].reenviar_objetos()


## Os dois na sala, sem ninguém pronto, com a fase de teste na lista.
func _na_espera() -> void:
	Fases.todas[DE_TESTE] = { "nome": "Teste", "mapa": "mapa_2_estudios", "programas": { 2: 2 },
			"preparo": [20.0], "segundos": [60.0], "pecas": [[]], "gastam": [[]], "gastam_no_fim": [[]] }
	_ligar_turnos(9, 2, 0.02)
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
