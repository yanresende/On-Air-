extends "res://testes/caso_com_turno.gd"

const Cores: GDScript = preload("res://dados/jogadores.gd")
const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const PEQUENO: int = 2


func teste_ha_cor_e_entrada_para_todos() -> void:
	verificar_igual(Cores.TODOS.size(), SalaDeRede.MAXIMO_DE_JOGADORES, "uma cor por jogador")
	var mundo: Mundo = Mundo.new(300.0, 70.0, _predio.chao, _predio.pontos_de_entrada)
	for id: int in range(1, SalaDeRede.MAXIMO_DE_JOGADORES + 1):
		mundo.adicionar(id)
		for outro: int in range(1, id):
			verificar(mundo.posicoes[id].distance_to(mundo.posicoes[outro]) >= 100.0, "%d e %d separados" % [id, outro])


func teste_quatro_andam_e_todos_veem_igual() -> void:
	_comecar(4)
	_andar(600, true)
	_andar(90, false)
	for id: int in _ids:
		verificar_igual(_mundos[id].posicoes.size(), 4, "quatro na tela de %d" % id)
		for outro: int in _ids:
			verificar_igual(_mundos[id].posicoes[outro], _mundos[1].posicoes[outro], "%d na tela de %d" % [outro, id])


func teste_quatro_disputam_o_mesmo_objeto() -> void:
	_comecar(4)
	for mundo: Mundo in _mundos.values():
		mundo.adicionar_objeto(PEQUENO, Vector2(500, 300))
	for id: int in _ids:
		_mundos[1].posicoes[id] = Vector2(500, 300)
	_andar(60, false)
	var vitorias: Dictionary[int, int] = {}
	for vez: int in 80:
		var ordem: Array[int] = [2, 3, 4]
		for id: int in ordem:
			if _sorteio.randf() < 0.8:
				_apertando.append(id)
		_andar(_sorteio.randi_range(1, 10), false)
		_apertando = [1]
		_andar(50, false)
		var dono: int = _mundos[1].objetos[PEQUENO].dono
		vitorias[dono] = vitorias.get(dono, 0) + 1
		for id: int in _ids:
			verificar_igual(_mundos[id].objetos[PEQUENO].dono, dono, "disputa %d na tela de %d" % [vez, id])
		if dono != Mundo.NENHUM:
			_apertando = [dono]
			_andar(50, false)
	verificar(vitorias.size() >= 3, "vários ganham: %s" % vitorias)


func teste_diretor_passa_por_todos_e_continua_na_proxima_partida() -> void:
	_comecar(3, false)
	_turnos[1]._segundos_por_bloco = 5.0
	var ordem: Array[int] = []
	for partida: int in 3:
		_confirmar_todos()
		for bloco: int in 4:
			_andar_com_turno(30)
			ordem.append(_turnos[3].diretor)
			for id: int in _ids:
				verificar_igual(_turnos[id].roteiro.is_empty(), id != _turnos[id].diretor, "só o diretor sabe (%d)" % id)
			_andar_com_turno(270)
		_andar_com_turno(30)
	verificar_igual(ordem, [1, 2, 3, 1, 2, 3, 1, 2, 3, 1, 2, 3] as Array[int], "ordem")


func teste_so_comeca_com_todos_prontos() -> void:
	_comecar(4, false)
	for id: int in [1, 2, 3]:
		_turnos[id].confirmar()
	_andar_com_turno(60)
	verificar_igual(_turnos[1].fase, Turno.Fase.INICIO, "falta um")
	verificar_igual(_turnos[4].prontos.size(), 3, "todos veem quem está pronto")
	_turnos[4].confirmar()
	_andar_com_turno(30)
	verificar_igual(_turnos[2].fase, Turno.Fase.NO_AR, "começou")


func teste_quem_nao_esta_pronto_sai_e_os_outros_comecam() -> void:
	_comecar(3, false)
	_turnos[1].confirmar()
	_turnos[2].confirmar()
	_andar_com_turno(30)
	_sair(3)
	_andar_com_turno(30)
	verificar_igual(_turnos[2].fase, Turno.Fase.NO_AR, "quem ficou já tinha confirmado")


func teste_alguem_sai_no_ar_e_a_partida_acaba_para_todos() -> void:
	_comecar(4)
	_andar_com_turno(120)
	_sair(2)
	_andar_com_turno(30)
	for id: int in [1, 3, 4]:
		verificar_igual(_turnos[id].fase, Turno.Fase.INTERROMPIDA, "encerrada na tela de %d" % id)
		verificar_igual(_turnos[id].vaga_de(4), 3, "ninguém troca de cor")
	for id: int in [1, 3, 4]:
		_turnos[id].confirmar()
	_andar_com_turno(30)
	verificar_igual(_turnos[4].fase, Turno.Fase.NO_AR, "os três começam outra")


func teste_quem_chega_no_meio_entra_jogando() -> void:
	_comecar(4)
	_sair(4)
	_andar_com_turno(30)
	for id: int in [1, 2, 3]:
		_turnos[id].confirmar()
	_andar_com_turno(8 * 60)
	var roteiro: Dictionary = _turnos[_turnos[1].diretor].roteiro.duplicate()
	verificar_igual(roteiro.size(), 6, "o diretor tem o roteiro")
	_entrar(5)
	_andar_com_turno(60)
	verificar_igual(_turnos[1].fase, Turno.Fase.NO_AR, "a partida continua")
	verificar_igual(_turnos[_turnos[1].diretor].roteiro, roteiro, "o diretor não perde o roteiro")
	for campo: String in ["fase", "bloco", "total", "diretor", "fim", "programa", "proximo_programa", "figurino", "vagas"]:
		verificar_igual(_turnos[5].get(campo), _turnos[1].get(campo), "quem chegou sabe: %s" % campo)
	verificar(_turnos[5].roteiro.is_empty(), "mas não o roteiro")
	verificar_igual(_turnos[5].vaga_de(5), 3, "ocupa a vaga livre")
	var tempo: float = _partidas[5].tempo()
	verificar(_turnos[5]._camera.quadro(tempo).position.distance_to(_turnos[1]._camera.quadro(tempo).position) < 1.0,
			"e onde a câmera está")


func _comecar(quantos: int, confirmar: bool = true) -> void:
	_ids.assign(range(1, quantos + 1))
	_ligar_turnos(4, 2, 0.02)
	if not confirmar:
		_turnos[1]._pedidos.clear()
	_andar_com_turno(30)


func _sair(id: int) -> void:
	_ids.erase(id)
	_partidas.erase(id)
	_turnos.erase(id)
	_mundos.erase(id)
	_correio = _correio.filter(func(carta: Dictionary) -> bool: return id not in [carta["para"], carta["de"]])
	_partidas[1].atualizar_jogadores(_ids)
	_turnos[1].atualizar_jogadores(_ids)


func _entrar(id: int) -> void:
	_ids.append(id)
	_mundos[id] = _novo_mundo()
	_partidas[id] = Partida.new(id, _mundos[id], _postar.bind(id))
	_turnos[id] = Turno.new(id, _nova_camera())
	_ligar_convidado(id)
	_partidas[1].atualizar_jogadores(_ids)
	_turnos[1].atualizar_jogadores(_ids)
