extends "res://testes/caso_com_turno.gd"
## A Sessão da meia-noite: o bastidor no escuro e a lanterna, um objeto que não é de programa nenhum.

const FASE: int = 17

var _meia_noite: Estudio = Estudio.new("meia_noite")


func teste_o_mapa_tem_escuro_e_lampadas() -> void:
	verificar_igual(Fases.todas[FASE]["mapa"], "meia_noite", "a fase 17 é a meia-noite")
	verificar(_meia_noite.escuro, "o bastidor é escuro")
	verificar_igual(_meia_noite.lampadas.size(), 2, "duas lâmpadas fixas")
	verificar(_meia_noite.lampadas.any(func(l: Vector3) -> bool: return _meia_noite.deposito.grow(l.z).has_point(Vector2(l.x, l.y))),
			"uma marca o depósito")
	verificar(_meia_noite.lampadas.any(func(l: Vector3) -> bool: return _meia_noite.camarim.grow(l.z).has_point(Vector2(l.x, l.y))),
			"outra, o camarim")
	verificar(_meia_noite.raio_da_lanterna > _meia_noite.raio_da_lanterna_no_chao, "na mão a lanterna ilumina mais")
	verificar(_meia_noite.raio_da_lanterna_no_chao > _meia_noite.raio_de_gente, "e largada, mais que ninguém")
	verificar(not Estudio.new("navio").escuro, "nos outros mapas não há escuro")


func teste_a_lanterna_e_um_objeto_da_fase_fora_do_roteiro() -> void:
	var lanterna: int = _meia_noite.lanterna
	verificar(Objetos.TODOS.has(lanterna), "a lanterna existe")
	verificar(not Objetos.TODOS[lanterna]["grande"], "e é pequena")
	verificar(lanterna in Fases.todos_os_objetos(FASE), "está na fase")
	verificar(lanterna not in Fases.objetos(FASE), "mas não é de programa")
	verificar(Fases.extras(FASE).has(lanterna), "começa à vista")
	verificar(not Fases.lugar_dos_objetos(FASE).has(lanterna), "fora do depósito")
	verificar(not _meia_noite.deposito.has_point(Fases.extras(FASE)[lanterna]), "longe das prateleiras")
	for marca: int in Fases.aceitos(FASE):
		verificar(lanterna not in Fases.aceitos(FASE)[marca], "não encaixa na marca %d" % marca)
	for fase: int in Fases.todas:
		if fase != FASE:
			verificar(lanterna not in Fases.todos_os_objetos(fase), "fase %d não tem lanterna" % fase)


func teste_a_lanterna_vai_para_as_duas_telas() -> void:
	_ligar_turnos(3, 0, 0.0)
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	verificar_igual(_turnos[CONVIDADO].escolha, FASE, "o convidado está na meia-noite")
