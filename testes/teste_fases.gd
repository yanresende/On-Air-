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
			pedidos.append_array(Fases.programas(fase)[programa]["objetos"])
			estudios.append(Fases.estudio_de(fase, programa))
			verificar(Estudio.palcos.has(estudios[-1]), "%s: o estúdio existe" % nome)
			verificar_igual(estudios.count(estudios[-1]), 1, "%s: um programa por estúdio" % nome)
		var lugares: Dictionary[int, Vector2] = Fases.lugar_dos_objetos(fase)
		pedidos.sort()
		var no_deposito: Array[int] = lugares.keys()
		no_deposito.sort()
		verificar_igual(no_deposito, pedidos, "%s: só os objetos dos programas" % nome)
		for id: int in lugares:
			verificar(Estudio.deposito.has_point(lugares[id]), "%s: %s no depósito" % [nome, Objetos.TODOS[id]["nome"]])
		for figurino: int in Fases.figurinos(fase):
			verificar(Figurinos.TODOS.has(figurino), "%s: o figurino existe" % nome)
		for letra: String in nome.to_upper():
			verificar(fonte.has_char(letra.unicode_at(0)), "%s em %s" % [letra, nome])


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


func _trocar_objetos(id: int) -> void:
	_mundos[id].tirar_objetos()
	_mundos[id].adicionar_objeto(4, Vector2(500, 200))
	_partidas[id].reenviar_objetos()


## Os dois na sala, sem ninguém pronto, com a fase de teste na lista.
func _na_espera() -> void:
	Fases.todas[DE_TESTE] = { "nome": "Teste", "programas": { 2: 2 }, "deposito": {} }
	_ligar_turnos(9, 2, 0.02)
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
