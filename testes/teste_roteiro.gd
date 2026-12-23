extends "res://testes/caso_com_turno.gd"

const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")


func teste_programas_batem_com_o_gdd() -> void:
	for programa: Dictionary in Programas.TODOS.values():
		verificar_igual(programa["objetos"].size(), Estudio.MARCAS_DO_PALCO.size(), "%s: um objeto por marca" % programa["nome"])
		for objeto: int in programa["objetos"]:
			verificar(Figurinos.TODOS.has(programa["figurino"]), "%s: figurino existe" % programa["nome"])
			verificar(Objetos.TODOS.has(objeto), "%s: objeto %d existe" % [programa["nome"], objeto])
	verificar_igual(Ajustes.BLOCOS_POR_TURNO, 4, "blocos")


func teste_roteiro_alterna_programas_e_nunca_repete_a_montagem() -> void:
	var primeiros: Dictionary[int, bool] = {}
	for semente: int in 200:
		var blocos: Array[Roteiro.Bloco] = _criar(semente)
		verificar_igual(blocos.size(), 4, "quatro blocos")
		primeiros[blocos[0].programa] = true
		for i: int in blocos.size():
			var usados: Array = blocos[i].objetos.values()
			usados.sort()
			verificar_igual(blocos[i].objetos.keys(), Estudio.MARCAS_DO_PALCO, "todas as marcas")
			verificar_igual(usados, Programas.TODOS[blocos[i].programa]["objetos"], "os objetos do programa")
			var fixos: Dictionary = Programas.TODOS[blocos[i].programa].get("fixos", {})
			for marca: int in fixos:
				verificar_igual(blocos[i].objetos[marca], fixos[marca], "objeto fixo na marca %d" % marca)
			if i > 0:
				verificar(blocos[i].programa != blocos[i - 1].programa, "programas alternados")
				verificar(Fases.estudio_de(1, blocos[i].programa) != Fases.estudio_de(1, blocos[i - 1].programa),
						"o próximo é montado em outro estúdio")
			if i > 1 and fixos.size() < Estudio.MARCAS_DO_PALCO.size():
				verificar(blocos[i].objetos != blocos[i - 2].objetos, "montagem diferente")
	verificar_igual(primeiros.size(), 2, "qualquer programa pode abrir")
	verificar_igual(_criar(5)[2].objetos, _criar(5)[2].objetos, "mesma semente, mesmo roteiro")


## O teste central da P3. Olha as mensagens que saem para a rede, não o que a tela mostra.
func teste_segredos_nunca_chegam_a_quem_nao_e_diretor() -> void:
	_ligar_turnos(4, 2, 0.02)
	_andar_com_turno(PASSOS_DO_BLOCO * 4 + 60)
	_confirmar_todos()
	_andar_com_turno(PASSOS_DO_BLOCO)
	var segredos: int = 0
	var publicos: int = 0
	for envio: Dictionary in _enviados:
		var evento: Array = envio["evento"]
		match evento[0]:
			Turno.Evento.ROTEIRO, Turno.Evento.PROXIMA_MARCA, Turno.Evento.REVIRAVOLTA, \
					Turno.Evento.ROUPAS, Turno.Evento.OUTRA_ROUPA:
				segredos += 1
				verificar_igual(envio["para"], envio["diretor"], "segredo enviado só ao diretor")
			Turno.Evento.BLOCO:
				publicos += 1
				verificar_igual(evento.size(), 10, "o anúncio do bloco não leva mais nada")
			Turno.Evento.TRAJETO:
				publicos += 1
				verificar(evento[3] - envio["tempo"] <= Ajustes.ANTECEDENCIA_DO_TRAJETO + 0.001,
						"o trajeto só vai a todos quando a câmera está saindo")
			Turno.Evento.AUDIENCIA, Turno.Evento.FLAGRANTE, Turno.Evento.FOLEGO, Turno.Evento.FIGURINO, \
					Turno.Evento.FASE, Turno.Evento.RESULTADO, Turno.Evento.VAGAS, \
					Turno.Evento.ESCOLHA:
				publicos += 1
				verificar(evento.size() <= 3, "a audiência não leva mais nada")
			Turno.Evento.ROUPA_ESCOLHIDA:
				verificar_igual(evento.size(), 2, "a escolha do camarim só leva a roupa")
			Turno.Evento.PRONTOS:
				publicos += 1
				verificar_igual(evento.size(), 3, "só quantos objetos estão prontos, e não quais")
			Turno.Evento.PASSAGEM, Turno.Evento.CAIU, Turno.Evento.CARANGUEJO:
				publicos += 1
			Turno.Evento.CORTE:
				publicos += 1
				verificar_igual(evento.size(), 3, "só se falta o corte e quando o bloco acaba")
			Turno.Evento.ALAVANCA:
				publicos += 1
				verificar_igual(evento.size(), 2, "só a hora em que as alavancas voltam a funcionar")
			Turno.Evento.CIDADE:
				publicos += 1
				verificar_igual(evento.size(), 5, "a cidade só leva fases e estrelas")
			_:
				verificar(false, "evento desconhecido na rede: %s" % [evento])
	verificar(segredos > 10, "o convidado foi diretor e recebeu os segredos (%d)" % segredos)
	verificar(publicos > 10, "houve eventos públicos (%d)" % publicos)


## Quem não dirige sabe quantos objetos estão prontos, e nada além disso.
func teste_a_equipe_so_sabe_quantos_estao_prontos() -> void:
	_ligar_turnos(9, 2, 0.02)
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = _predio.marcas
		mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
		for id: int in Fases.objetos(1):
			mundo.adicionar_objeto(id, Vector2(420, 300))
	_andar_com_turno(60)
	_trazer_os_produzidos()
	var diretor: int = _turnos[1].diretor
	var outro: int = CONVIDADO if diretor == 1 else 1
	verificar(_turnos[outro].roteiro.is_empty(), "sem o roteiro")
	verificar_igual(_turnos[outro].roupa_pedida + _turnos[outro].proxima_roupa, 0, "nem as roupas")
	var agora: Dictionary[int, int] = _turnos[1]._montagem(1)
	var depois: Dictionary[int, int] = _turnos[1]._montagem(2)
	var marcas: Array = agora.keys()
	_mundos[1].objetos[agora[marcas[0]]].posicao = _predio.marcas[marcas[0]]
	_mundos[1].objetos[agora[marcas[1]]].posicao = _predio.marcas[marcas[1]]
	for marca: int in depois:
		_mundos[1].objetos[depois[marca]].posicao = _predio.marcas[marca]
	_conferir_contagem(2, 3, "certos nos dois estúdios")
	_mundos[1].objetos[agora[marcas[1]]].posicao = _predio.marcas[marcas[2]]
	_conferir_contagem(1, 3, "na marca errada não conta")
	_mundos[1].objetos[agora[marcas[0]]].quebrado = true
	_conferir_contagem(0, 3, "quebrado não conta")
	_mundos[1].objetos[agora[marcas[0]]].quebrado = false
	_mundos[1].objetos[agora[marcas[0]]].gasto = true
	_conferir_contagem(0, 3, "gasto não conta")
	verificar(_turnos[outro].roteiro.is_empty(), "continua sem o roteiro")


func _conferir_contagem(agora: int, depois: int, o_que: String) -> void:
	_andar_com_turno(40)
	for id: int in _turnos:
		verificar_igual(_turnos[id].prontos_agora, agora, "%s, na tela de %d" % [o_que, id])
		verificar_igual(_turnos[id].prontos_no_proximo, depois, "%s: o próximo, na tela de %d" % [o_que, id])


func teste_so_o_diretor_sabe_e_o_papel_troca() -> void:
	_ligar_turnos(4, 2, 0.02)
	for numero: int in range(1, 5):
		_andar_com_turno(60 if numero == 1 else PASSOS_DO_BLOCO)
		var diretor: int = 1 if numero % 2 == 1 else CONVIDADO
		var equipe: int = CONVIDADO if diretor == 1 else 1
		for id: int in _turnos:
			verificar_igual(_turnos[id].bloco, numero, "bloco na tela de %d" % id)
			verificar_igual(_turnos[id].diretor, diretor, "diretor do bloco %d" % numero)
		verificar_igual(_turnos[diretor].roteiro.size(), 6 if numero < 4 else 3,
				"o diretor tem o roteiro deste bloco e do próximo")
		verificar(_turnos[diretor].proxima_marca != Turno.NENHUM, "o diretor sabe a próxima marca")
		verificar_igual(_turnos[equipe].roteiro.size(), 0, "a equipe não tem o roteiro")
		verificar_igual(_turnos[equipe].programa, _turnos[diretor].programa, "mas sabe o programa, que o cenário mostra")
		verificar_igual(_turnos[equipe].proxima_marca, Turno.NENHUM, "nem a próxima marca")


func teste_camera_vai_para_onde_o_diretor_viu() -> void:
	_ligar_turnos(0, 0, 0.0)
	var conferidos: int = 0
	var prevista: int = Turno.NENHUM
	var ultimo: Array = []
	for i: int in PASSOS_DO_BLOCO - 60:
		prevista = _turnos[1].proxima_marca
		_andar_com_turno(1)
		var trajeto: Array = _turnos[1]._camera.trajeto_atual()
		if trajeto != ultimo:
			ultimo = trajeto
			if trajeto[0] == trajeto[1]:
				continue # O corte que abre o bloco.
			conferidos += 1
			verificar_igual(trajeto[1], prevista, "destino")
	verificar(conferidos >= 4, "a câmera saiu %d vezes" % conferidos)


func teste_turno_acaba_e_so_sai_do_resultado_com_os_dois() -> void:
	_ligar_turnos(4, 2, 0.02)
	_andar_com_turno(PASSOS_DO_BLOCO * 4 + 60)
	for id: int in _turnos:
		verificar_igual(_turnos[id].bloco, 0, "fim na tela de %d" % id)
		verificar_igual(_turnos[id].fase, Turno.Fase.RESULTADO, "resultado na tela de %d" % id)
		verificar_igual(_turnos[id].diretor, Turno.NENHUM, "ninguém dirige no resultado")
		verificar(_turnos[id].roteiro.is_empty(), "sem roteiro no resultado")
	var vistos: Array[bool] = []
	_turnos[1].resultado_visto.connect(func() -> void:
		vistos.append(true)
		_turnos[1].ir_a_cidade([1] as Array[int], 0, {} as Dictionary[int, int]))
	_turnos[CONVIDADO].confirmar()
	_andar_com_turno(20 * 60)
	verificar_igual(_turnos[1].fase, Turno.Fase.RESULTADO, "um só não tira a equipe do resultado")
	verificar_igual(_turnos[CONVIDADO].prontos, PackedInt32Array([CONVIDADO]), "mas aparece como pronto")
	_turnos[1].confirmar()
	_andar_com_turno(20)
	verificar_igual(vistos.size(), 1, "pede a cidade uma vez")
	verificar(_turnos[CONVIDADO].na_cidade, "a equipe volta à cidade")
	verificar_igual(_turnos[CONVIDADO].bloco, 0, "e a mesma fase não recomeça sozinha")


func teste_queda_para_o_turno_e_volta_recomeca() -> void:
	_ligar_turnos(0, 0, 0.0)
	_andar_com_turno(PASSOS_DO_BLOCO + 60)
	_turnos[1].atualizar_jogadores([1] as Array[int])
	_andar_com_turno(PASSOS_DO_BLOCO * 2)
	verificar_igual(_turnos[1].bloco, 0, "sozinho, espera")
	verificar_igual(_turnos[1].fase, Turno.Fase.INTERROMPIDA, "a partida foi encerrada")
	_turnos[1].atualizar_jogadores([CONVIDADO, 1] as Array[int])
	_andar_com_turno(10)
	verificar_igual(_turnos[1].fase, Turno.Fase.INICIO, "espera os dois confirmarem")
	_confirmar_todos()
	_andar_com_turno(10)
	verificar_igual(_turnos[1].bloco, 1, "recomeça do primeiro bloco")
	verificar_igual(_turnos[1].roteiro.size(), 6, "com roteiro para o diretor")


func teste_eventos_invalidos_sao_ignorados() -> void:
	var turno: Turno = Turno.new(CONVIDADO, _nova_camera())
	for invalido: Array in [[], ["x"], [99], [Turno.Evento.ROTEIRO, 1], [Turno.Evento.BLOCO, 1, 4, 2, "1", 1, 2],
			[Turno.Evento.ROTEIRO, PackedInt32Array([1])]]:
		turno.receber(invalido)
	verificar_igual(turno.bloco, 0, "bloco")
	verificar(turno.roteiro.is_empty(), "roteiro")


func _criar(semente: int) -> Array[Roteiro.Bloco]:
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = semente
	return Roteiro.criar(Fases.programas(1), Estudio.MARCAS_DO_PALCO, 4, sorteio)
