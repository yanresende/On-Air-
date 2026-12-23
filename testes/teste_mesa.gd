extends "res://testes/caso_com_turno.gd"
## O intervalo entre dois programas: alguém corta na mesa do diretor, ou vem a tela preta.

const MARGEM: float = 0.06


func teste_a_mesa_nao_encosta_em_outra_area() -> void:
	for fase: int in Fases.todas:
		var predio: Estudio = Fases.mapa(fase)
		verificar(predio.mesa.has_area(), "fase %d: tem mesa" % fase)
		for outra: Rect2 in predio.palcos.values() + predio.aguas + [predio.deposito, predio.camarim, predio.oficina]:
			verificar(not predio.mesa.intersects(outra), "%s: a mesa %s fora de %s" % [predio.mapa, predio.mesa, outra])
		for uso: int in predio.alavancas:
			verificar(not predio.mesa.intersects(predio.areas_de_uso[uso]), "%s: longe da alavanca" % predio.mapa)
		for parede: Rect2 in predio.paredes:
			verificar(not parede.has_point(predio.mesa.get_center()), "%s: dá para chegar" % predio.mapa)
		verificar(predio.chao.has_point(predio.mesa.get_center()), "%s: no chão" % predio.mapa)
	verificar_igual([Fases.intervalo(1, 1), Fases.intervalo(1, 2), Fases.intervalo(9, 1), Fases.intervalo(9, 4)], [15.0, 10.0, 20.0, 20.0], "segundos do intervalo")


func teste_alguem_corta_carregando_um_objeto() -> void:
	_ate_o_intervalo()
	for id: int in _turnos:
		verificar_igual(_turnos[id].corte, Turno.Corte.INTERVALO, "intervalo na tela de %d" % id)
		verificar(absf(_turnos[id].falta_para_o_ar(_partidas[id].tempo()) - 9.5) < 0.5, "a mesma contagem")
	# Os dois no meio do palco: com a câmera desligada, ninguém é pego.
	var antes: float = _turnos[1].audiencia
	var meio: Vector2 = _predio.quadros[_marca_ao_vivo()]
	_mundos[1].posicoes[1] = meio
	_andar_com_turno(120)
	verificar_igual(_turnos[1].audiencia, antes, "a audiência não muda no intervalo")
	_mundos[1].posicoes[CONVIDADO] = _predio.mesa.get_center()
	for mundo: Mundo in _mundos.values():
		mundo.objetos[1].dono = CONVIDADO
	_andar_com_turno(30)
	_usando = [CONVIDADO]
	_andar_com_turno(30)
	_usando = []
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_turnos[id].corte, Turno.Corte.FEITO, "no ar na tela de %d" % id)
		verificar_igual(_turnos[id].falta_para_o_ar(_partidas[id].tempo()), 0.0, "no ar")
		verificar_igual(_turnos[id].falta_para_o_ar(_partidas[id].tempo() - 5.0), 0.0, "mesmo com o relógio um pouco atrás")
		verificar(absf(_turnos[id].fim - _partidas[id].tempo() - Fases.segundos(1, 2, 2)) < 1.2, "o bloco começa inteiro")
	verificar(_turnos[1].audiencia < antes, "e a câmera já vale")


func teste_segurar_desde_antes_nao_corta() -> void:
	_mesa_e_receitas()
	_mundos[1].posicoes[1] = _predio.mesa.get_center()
	_andar_com_turno(5)
	_mundos[1].segurando[1] = true
	_usando = [1]
	_acabar_o_bloco()
	_andar_com_turno(60)
	verificar_igual(_turnos[1].corte, Turno.Corte.INTERVALO, "quem só segura não corta")
	_usando = []
	_andar_com_turno(5)
	_usando = [1]
	_andar_com_turno(5)
	verificar_igual(_turnos[1].corte, Turno.Corte.FEITO, "apertar de novo corta")
	_usando = []


func teste_tela_preta_custa_e_acaba_sozinha() -> void:
	_ate_o_intervalo()
	var antes: float = _turnos[1].audiencia
	while _turnos[1].corte == Turno.Corte.INTERVALO:
		_andar_com_turno(1)
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].corte, Turno.Corte.TELA_PRETA, "o convidado também vê")
	verificar(not _turnos[CONVIDADO].fora_do_ar(), "não é o mesmo que sair do ar")
	var passou: int = 30
	while _turnos[1].corte == Turno.Corte.TELA_PRETA:
		verificar(_turnos[1].falta_para_o_ar(_partidas[1].tempo()) > 0.0, "a câmera continua desligada")
		_andar_com_turno(1)
		passou += 1
	verificar(absf(passou / 60.0 - Ajustes.SEGUNDOS_DE_TELA_PRETA) < MARGEM, "durou %.2f s" % (passou / 60.0))
	verificar(absf(antes - _turnos[1]._regra_da_audiencia.valor - 20.0) < 0.5, "custou %.1f" % (antes - _turnos[1]._regra_da_audiencia.valor))
	verificar(absf(_turnos[1].fim - _partidas[1].tempo() - Fases.segundos(1, 2, 2)) < 0.1, "e o bloco começa inteiro")


func teste_a_tela_preta_nao_tira_do_ar() -> void:
	_ate_o_intervalo()
	_turnos[1]._regra_da_audiencia.valor = 5.0
	while _turnos[1].corte != Turno.Corte.FEITO:
		_andar_com_turno(1)
		verificar(not _turnos[1].fora_do_ar(), "continua")
	verificar(_turnos[1]._regra_da_audiencia.valor > Ajustes.AUDIENCIA_MINIMA_NA_TELA_PRETA - 0.1, "para no mínimo")


func teste_quem_estava_fora_do_ar_volta_no_proximo() -> void:
	_mesa_e_receitas()
	_turnos[1]._regra_da_audiencia.valor = 0.1
	_mundos[1].posicoes[1] = _predio.quadros[_marca_ao_vivo()]
	while not _turnos[1].fora_do_ar():
		_andar_com_turno(1)
	_acabar_o_bloco()
	_andar_com_turno(30)
	verificar(not _turnos[CONVIDADO].fora_do_ar(), "o intervalo acaba com isso")
	verificar_igual(_turnos[CONVIDADO].audiencia, Ajustes.AUDIENCIA_NA_VOLTA, "com a audiência da volta")


func _mesa_e_receitas() -> void:
	_ligar_turnos(9, 2, 0.0)
	_turnos[1]._segundos_por_bloco = 0.0
	for mundo: Mundo in _mundos.values():
		mundo.encaixes = _predio.marcas
		mundo.areas_de_uso = _predio.areas_de_uso
		mundo.areas_de_mao_cheia = Estudio.USOS_DE_MAO_CHEIA
		mundo.receitas = Objetos.receitas()
		for id: int in Fases.todos_os_objetos(1):
			mundo.adicionar_objeto(id, Vector2(420, 300))
			mundo.objetos[id].guardado = id not in Fases.no_deposito(1)
	while _turnos[1].bloco == 0 or _turnos[1].falta_para_o_ar(_partidas[1].tempo()) > 0.0:
		_andar_com_turno(1)
	_andar_com_turno(30)


func _acabar_o_bloco() -> void:
	_turnos[1].fim = _partidas[1].tempo() + 0.2
	while _turnos[1].bloco == 1:
		_andar_com_turno(1)


func _ate_o_intervalo() -> void:
	_mesa_e_receitas()
	_acabar_o_bloco()
	_andar_com_turno(30)
