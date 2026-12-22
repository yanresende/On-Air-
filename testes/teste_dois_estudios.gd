extends "res://testes/caso_com_turno.gd"

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const LONGE: Vector2 = Vector2(450, 412)


## Quatro blocos com rede ruim: em cada passo e em cada tela, só o estúdio do bloco está ao vivo.
func teste_nunca_ha_dois_ao_vivo() -> void:
	_preparar(5, 3, 0.05)
	var visitados: Array[int] = []
	var cameras_fora: Dictionary[int, int] = { 1: 0, CONVIDADO: 0 }
	var diferentes: int = 0
	for i: int in PASSOS_DO_BLOCO * 4 - 30:
		_andar_com_turno(1)
		var ao_vivo: int = _turnos[1].estudio_ao_vivo()
		if visitados.is_empty() or visitados[-1] != ao_vivo:
			visitados.append(ao_vivo)
		verificar(ao_vivo != _turnos[1].proximo_estudio(), "o próximo não está ao vivo")
		diferentes += int(_turnos[CONVIDADO].estudio_ao_vivo() != ao_vivo)
		for id: int in _turnos:
			var estudio: int = _turnos[id].estudio_ao_vivo()
			var centro: Vector2 = _turnos[id]._camera.quadro(_partidas[id].tempo()).get_center()
			if estudio != 0 and not Estudio.palcos[estudio].grow(10.0).has_point(centro):
				cameras_fora[id] += 1
	verificar_igual(visitados.size(), 4, "troca a cada bloco: %s" % [visitados])
	verificar(visitados[0] != visitados[1] and visitados[0] == visitados[2], "um de cada vez: %s" % [visitados])
	verificar_igual(cameras_fora[1], 0, "a câmera do anfitrião só mostra o estúdio ao vivo")
	verificar(cameras_fora[CONVIDADO] < 20, "a do convidado também (%d passos)" % cameras_fora[CONVIDADO])
	verificar(diferentes < 80, "o convidado troca logo depois (%d passos no total)" % diferentes)
	verificar_igual(_turnos[1].proximo_estudio(), 0, "nada a montar no último bloco")


func teste_montar_antes_vale_quando_entra_no_ar() -> void:
	_preparar(4, 2, 0.02)
	_andar_com_turno(60)
	var diretor: Turno = _turnos[_turnos[1].diretor]
	for marca: int in diretor.roteiro:
		if Estudio.estudio_da_marca(marca) == diretor.proximo_estudio():
			_mundos[1].objetos[diretor.roteiro[marca]].posicao = Estudio.marcas[marca]
	_andar_com_turno(60)
	verificar_igual(_turnos[1].situacao, Audiencia.Situacao.MARCA_VAZIA, "o que está ao vivo continua vazio")
	_andar_com_turno(PASSOS_DO_BLOCO - 90)
	_vestir_certo()
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_turnos[id].bloco, 2, "bloco na tela de %d" % id)
		verificar_igual(_turnos[id].situacao, Audiencia.Situacao.OBJETO_CERTO, "pronto na tela de %d" % id)


func teste_sem_estar_pronto_entra_no_ar_e_cai() -> void:
	_preparar(4, 2, 0.02)
	_andar_com_turno(PASSOS_DO_BLOCO + 60)
	verificar_igual(_turnos[CONVIDADO].bloco, 2, "entrou no ar mesmo assim")
	verificar_igual(_turnos[CONVIDADO].situacao, Audiencia.Situacao.MARCA_VAZIA, "e a audiência cai")


## Montar o próximo não tem câmera, mas quem fica no palco é pego quando ele entra no ar.
func teste_so_o_estudio_ao_vivo_flagra() -> void:
	_preparar(4, 2, 0.02)
	_andar_com_turno(30)
	var vistos: Array[int] = []
	var anotar: Callable = func(jogador: int) -> void: vistos.append(jogador)
	_turnos[1].flagrante.connect(anotar)
	_mundos[1].posicoes[CONVIDADO] = Estudio.marcas[Estudio.id_da_marca(_turnos[1].proximo_estudio(), 2)]
	_andar_com_turno(PASSOS_DO_BLOCO - 60)
	verificar_igual(vistos.size(), 0, "ninguém vê o estúdio que está sendo montado")
	_andar_com_turno(90)
	_turnos[1].flagrante.disconnect(anotar)
	verificar_igual(vistos, [CONVIDADO] as Array[int], "pego quando a câmera chegou")


## O novo diretor recebe o que falta do bloco que o anterior já conhecia.
func teste_o_proximo_roteiro_nao_muda_quando_entra_no_ar() -> void:
	_preparar(4, 2, 0.02)
	_andar_com_turno(60)
	var antes: Dictionary[int, int] = _turnos[1].roteiro.duplicate()
	var estudio: int = _turnos[1].proximo_estudio()
	_andar_com_turno(PASSOS_DO_BLOCO)
	verificar_igual(_turnos[1].roteiro.size(), 0, "quem deixou de dirigir não recebe mais")
	for marca: int in Estudio.marcas_do_estudio(estudio):
		verificar_igual(_turnos[CONVIDADO].roteiro[marca], antes[marca], "marca %d" % marca)


func _preparar(atraso: int, variacao: int, perda: float) -> void:
	_ligar_turnos(atraso, variacao, perda)
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = Estudio.marcas
		mundo.areas_de_uso = Estudio.areas_de_uso
		for id: int in Objetos.TODOS:
			mundo.adicionar_objeto(id, LONGE)
	for id: int in _mundos[1].posicoes:
		_mundos[1].posicoes[id] = LONGE
