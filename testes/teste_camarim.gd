extends "res://testes/caso_com_turno.gd"

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Camarim: GDScript = preload("res://tv/camarim.gd")
const DELTA: float = 1.0 / 60.0
const NINGUEM: Array[int] = []
const LONGE: Vector2 = Vector2(450, 300)

var _trocas: Array[int] = []


func teste_segurar_ate_o_fim_troca() -> void:
	var camarim: Camarim = _novo_camarim()
	_segurar(camarim, 149, [1])
	verificar_igual(_trocas, NINGUEM, "ainda não trocou")
	_segurar(camarim, 1, [1])
	verificar_igual(_trocas, [2] as Array[int], "2,5 s trocam para o próximo")
	_segurar(camarim, 400, [1])
	verificar_igual(camarim.figurino, 2, "continuar segurando não troca de novo")
	_segurar(camarim, 1, NINGUEM)
	_segurar(camarim, 150, [1])
	verificar_igual(camarim.figurino, 1, "dá para corrigir trocando outra vez")


func teste_soltar_antes_perde_o_progresso() -> void:
	var camarim: Camarim = _novo_camarim()
	_segurar(camarim, 140, [1])
	verificar(camarim.progresso > 0.9, "quase lá")
	_segurar(camarim, 1, NINGUEM)
	verificar_igual(camarim.progresso, 0.0, "perdeu tudo")
	_segurar(camarim, 140, [1])
	verificar_igual(_trocas, NINGUEM, "recomeça do zero")


func teste_dois_no_camarim_nao_trocam_duas_vezes() -> void:
	var camarim: Camarim = _novo_camarim()
	_segurar(camarim, 60, [1])
	_segurar(camarim, 60, [1, 2])
	verificar(camarim.progresso < 0.85, "dois não vão mais rápido")
	_segurar(camarim, 200, [1, 2])
	verificar_igual(_trocas.size(), 1, "uma troca só")
	_segurar(camarim, 60, [2])
	verificar_igual(camarim.ocupante, 2, "o segundo assume quando o primeiro sai")
	verificar(camarim.progresso < 0.5, "e começa do zero")


func teste_escolher_a_roupa() -> void:
	var camarim: Camarim = Camarim.new([5, 6, 4, 1] as Array[int], 6, 2.5)
	verificar_igual(camarim.escolha(), 4, "sem escolher, a próxima")
	_segurar(camarim, 100, [1])
	camarim.escolher(camarim.ao_lado(1))
	verificar_igual(camarim.escolha(), 1, "a da direita")
	verificar_igual(camarim.progresso, 0.0, "mudar recomeça a troca")
	verificar_igual(camarim.ao_lado(1), 5, "dá a volta")
	camarim.escolher(5)
	verificar_igual(camarim.ao_lado(1), 4, "pula a que já está vestida")
	verificar_igual(camarim.ao_lado(-1), 1, "para os dois lados")
	camarim.escolher(6)
	camarim.escolher(3)
	verificar_igual(camarim.escolha(), 5, "nem a vestida nem a de outra fase")
	_segurar(camarim, 150, [1])
	verificar_igual(camarim.figurino, 5, "uma troca só, direto para a escolhida")
	verificar_igual(camarim.escolha(), 6, "depois, volta à próxima da lista")


## Escolhe na hora na própria tela, e o anfitrião só aceita de quem está no camarim.
func teste_o_convidado_escolhe_pela_rede() -> void:
	_ligar_turnos(9, 2, 0.02)
	_turnos[1].atualizar_jogadores([1] as Array[int])
	_andar_com_turno(5)
	_turnos[1].escolher_fase(4)
	_turnos[1].atualizar_jogadores([1, CONVIDADO] as Array[int])
	_andar_com_turno(30)
	for id: int in _turnos:
		_mundos[id].areas_de_uso = Fases.mapa(4).areas_de_uso
		_mundos[id].posicoes[1] = LONGE
	_turnos[1]._camarim.figurino = 5
	_turnos[1]._enviar_figurino(5)
	_mundos[1].posicoes[CONVIDADO] = Fases.mapa(4).camarim.get_center()
	_andar_com_turno(60)
	_turnos[CONVIDADO].escolher_roupa(1)
	verificar_igual(_turnos[CONVIDADO].roupa_escolhida(), 6, "sem segurar o botão, não escolhe")
	_turnos[1].receber_pedido(1, [Turno.Pedido.ROUPA, 1])
	_andar_com_turno(5)
	verificar_igual(_turnos[1].roupa_escolhida(), 6, "de longe, não vale")
	_usando = [CONVIDADO]
	_andar_com_turno(20)
	_turnos[CONVIDADO].escolher_roupa(1)
	_andar_com_turno(3)
	_turnos[CONVIDADO].escolher_roupa(1)
	verificar_igual(_turnos[CONVIDADO].roupa_escolhida(), 1, "na hora na tela de quem escolhe")
	_andar_com_turno(40)
	for id: int in _turnos:
		verificar_igual(_turnos[id].roupa_escolhida(), 1, "a mesma na tela de %d" % id)
	_andar_com_turno(140)
	for id: int in _turnos:
		verificar_igual(_turnos[id].figurino, 1, "vestiu direto na tela de %d" % id)


## O jogo inteiro, com o convidado trocando a roupa por uma rede ruim.
func teste_figurino_vale_na_audiencia_e_aparece_nas_duas_telas() -> void:
	_ligar_turnos(4, 2, 0.02)
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = _predio.marcas
		mundo.areas_de_uso = _predio.areas_de_uso
		for id: int in Objetos.TODOS:
			mundo.adicionar_objeto(id, LONGE)
	_mundos[1].posicoes[1] = LONGE
	_mundos[1].posicoes[CONVIDADO] = _predio.camarim.get_center()
	# Começa com a roupa errada e o objeto certo.
	_andar_com_turno(1)
	_vestir_certo()
	_trazer_os_produzidos()
	_turnos[1]._camarim.figurino = _turnos[1]._camarim.proximo(_turnos[1]._camarim.figurino)
	_turnos[1]._enviar_figurino(_turnos[1]._camarim.figurino)
	var errado: int = _turnos[1].figurino
	_mundos[1].objetos[_turnos[1].roteiro[_marca_ao_vivo()]].posicao = _predio.marcas[_marca_ao_vivo()]
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_turnos[id].figurino, errado, "roupa na tela de %d" % id)
		verificar_igual(_turnos[id].situacao, Audiencia.Situacao.FIGURINO_ERRADO, "motivo na tela de %d" % id)
	_usando = [CONVIDADO]
	_andar_com_turno(60)
	verificar(_turnos[CONVIDADO].progresso_do_camarim() > 0.3, "o convidado vê o próprio progresso")
	verificar(_turnos[1].progresso_do_camarim() > 0.3, "o anfitrião também")
	_andar_com_turno(120)
	_usando = []
	_andar_com_turno(20)
	for id: int in _turnos:
		verificar(_turnos[id].figurino != errado, "roupa trocada na tela de %d" % id)
		verificar_igual(_turnos[id].situacao, Audiencia.Situacao.OBJETO_CERTO, "sobe na tela de %d" % id)


func _novo_camarim() -> Camarim:
	_trocas = []
	var camarim: Camarim = Camarim.new([1, 2] as Array[int], 1, 2.5)
	camarim.trocou.connect(_anotar_troca)
	return camarim


func _anotar_troca(figurino: int) -> void:
	_trocas.append(figurino)


func _segurar(camarim: Camarim, passos: int, usando: Array[int]) -> void:
	for i: int in passos:
		camarim.passo(DELTA, usando)
