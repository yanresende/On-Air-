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


## O jogo inteiro, com o convidado trocando a roupa por uma rede ruim.
func teste_figurino_vale_na_audiencia_e_aparece_nas_duas_telas() -> void:
	_ligar_turnos(4, 2, 0.02)
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = Estudio.marcas
		mundo.areas_de_uso = Estudio.areas_de_uso
		for id: int in Objetos.TODOS:
			mundo.adicionar_objeto(id, LONGE)
	_mundos[1].posicoes[1] = LONGE
	_mundos[1].posicoes[CONVIDADO] = Estudio.camarim.get_center()
	# Começa com a roupa errada e o objeto certo.
	_andar_com_turno(1)
	_vestir_certo()
	_turnos[1]._camarim.figurino = _turnos[1]._camarim.proximo(_turnos[1]._camarim.figurino)
	_turnos[1]._enviar_figurino(_turnos[1]._camarim.figurino)
	var errado: int = _turnos[1].figurino
	_mundos[1].objetos[_turnos[1].roteiro[_marca_ao_vivo()]].posicao = Estudio.marcas[_marca_ao_vivo()]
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
