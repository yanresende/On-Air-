extends "res://testes/caso_com_turno.gd"
## A passagem que abre e fecha, e o que a Praia faz com ela.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Bicho: GDScript = preload("res://tv/caranguejo.gd")
const FASE: int = 5
const NO_ATALHO: Vector2 = Vector2(342, 255)
const NA_JANGADA: Vector2 = Vector2(618, 352)
const PEQUENO: int = 15
const GRANDE: int = 13

var _praia: Estudio = Estudio.new("praia")


func teste_o_ciclo_passa_pelos_tres_estados_nas_duas_telas() -> void:
	_na_praia(6)
	var vistos: Array[int] = []
	var diferentes: int = 0
	for i: int in 60 * 40:
		_andar_com_turno(1)
		var daqui: Passagem = _turnos[1].passagens[0]
		if vistos.is_empty() or vistos[-1] != daqui.estado:
			vistos.append(daqui.estado)
		if _turnos[CONVIDADO].passagens[0].estado != daqui.estado:
			diferentes += 1
	verificar_igual(vistos.slice(0, 4), [Passagem.Estado.ABERTA, Passagem.Estado.AVISANDO, Passagem.Estado.FECHADA,
			Passagem.Estado.ABERTA], "aberta, avisando, fechada e aberta de novo")
	verificar(diferentes < 60, "o convidado só difere pela demora da rede (%d passos)" % diferentes)
	verificar_igual(_turnos[CONVIDADO].passagens[0].muda_em, _turnos[1].passagens[0].muda_em, "e sabe a hora da próxima")


func teste_o_convidado_nao_muda_a_passagem_sozinho() -> void:
	_na_praia(2)
	for i: int in 60 * 40:
		_turnos[CONVIDADO].passo(i / 60.0 + 100.0, _mundos[CONVIDADO], {} as Dictionary[int, int])
	verificar_igual(_turnos[CONVIDADO].passagens[0].estado, Passagem.Estado.ABERTA, "espera o anfitrião")


func teste_quem_esta_no_atalho_vai_a_margem_sem_o_objeto() -> void:
	for lado: float in [-1.0, 1.0]:
		var mundo: Mundo = _mundo_da_praia()
		mundo.posicoes[1] = _praia.novas_passagens()[0].cobre.get_center() + Vector2(lado, 0)
		mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
		mundo.objetos[PEQUENO].dono = 1
		mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 12.0)
		mundo.passo(1.0 / 60.0, {} as Dictionary[int, Array])
		verificar(mundo.objetos[PEQUENO].guardado, "o objeto caiu")
		verificar_igual(mundo.recolher_caidos().size(), 1, "uma vez só")
		for i: int in 60:
			# Mesmo tentando ficar.
			mundo.mover_a(300.0, 1, Vector2(-lado, 0), 1.0 / 60.0)
		verificar(not mundo.passagens[0].cobre.has_point(mundo.posicoes[1]), "saiu em um segundo")
		var antes: Vector2 = mundo.posicoes[1]
		mundo.mover_a(300.0, 1, Vector2(lado, 0), 1.0 / 60.0)
		verificar(mundo.posicoes[1] != antes, "e anda livre")


func teste_fechada_ninguem_entra_e_a_jangada_continua() -> void:
	var mundo: Mundo = _mundo_da_praia()
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 12.0)
	mundo.passagens[1].mudar(Passagem.Estado.FECHADA, 12.0)
	verificar(_atravessar(mundo, 255.0) < 324.0, "a água segura")
	verificar(_atravessar(mundo, 255.0, 570.0) < 602.0, "à direita também")
	verificar(_atravessar(mundo, 352.0, 570.0) > 650.0, "a jangada nunca fecha")
	verificar(_atravessar(mundo, 340.0) < 326.0, "no resto do rio ninguém entra")
	mundo.passagens[0].mudar(Passagem.Estado.ABERTA, 20.0)
	verificar(_atravessar(mundo, 255.0) > 370.0, "aberta, passa")


func teste_na_jangada_so_cabe_um() -> void:
	var mundo: Mundo = _mundo_da_praia()
	mundo.adicionar(2)
	mundo.posicoes[2] = NA_JANGADA
	verificar(_atravessar(mundo, 352.0, 570.0) < 583.0, "espera a vez")
	for i: int in 60:
		mundo.mover_a(150.0, 2, Vector2.RIGHT, 1.0 / 60.0)
	verificar(mundo.posicoes[2].x > 654.0, "quem está nela sai")
	verificar(_atravessar(mundo, 352.0, 570.0) > 650.0, "e o outro passa")
	mundo.posicoes[1] = NA_JANGADA
	mundo.adicionar_objeto(PEQUENO, NA_JANGADA)
	mundo.passo(1.0 / 60.0, {} as Dictionary[int, Array])
	verificar(not mundo.objetos[PEQUENO].guardado, "o que está nela não cai")
	mundo.adicionar_objeto(GRANDE, NA_JANGADA, true)
	mundo.objetos[GRANDE].dono = 1
	verificar_igual(mundo.recusa(1), Mundo.Recusa.NA_PASSAGEM, "móvel não fica nela")


## Nunca os dois abertos nem os dois fechados por mais de 3 segundos.
func teste_os_atalhos_se_alternam() -> void:
	_na_praia(2)
	var iguais: int = 0
	var maior: int = 0
	var trocas: int = 0
	var antes: bool = true
	for i: int in 60 * 70:
		_andar_com_turno(1)
		var fechados: Array = _turnos[1].passagens.map(func(passagem: Passagem) -> bool: return passagem.estado == Passagem.Estado.FECHADA)
		iguais = iguais + 1 if fechados[0] == fechados[1] else 0
		maior = maxi(maior, iguais)
		trocas += int(fechados[0] != antes)
		antes = fechados[0]
	verificar(maior <= 60 * 3, "%d passos com os dois iguais" % maior)
	verificar(trocas >= 4, "os dois lados tiveram a vez")


func teste_o_que_cai_na_agua_volta_ao_deposito() -> void:
	_na_praia(3)
	var mundo: Mundo = _mundos[1]
	mundo.objetos[PEQUENO].posicao = Vector2(342, 330)
	mundo.objetos[PEQUENO].guardado = false
	_andar_com_turno(5)
	verificar(mundo.objetos[PEQUENO].guardado, "sumiu na água")
	_andar_com_turno(int(Estudio.segundos_na_agua() * 60.0) - 20)
	verificar(mundo.objetos[PEQUENO].guardado, "ainda não voltou")
	_andar_com_turno(40)
	verificar(not mundo.objetos[PEQUENO].guardado, "voltou")
	verificar(_praia.esta_na_fileira(mundo.objetos[PEQUENO].posicao), "ao depósito")


func teste_movel_grande_nao_fica_no_atalho() -> void:
	var mundo: Mundo = _mundo_da_praia()
	mundo.posicoes[1] = NO_ATALHO
	for id: int in [PEQUENO, GRANDE]:
		mundo.adicionar_objeto(id, NO_ATALHO, id == GRANDE)
		mundo.objetos[id].dono = 1
		verificar_igual(mundo.recusa(1) == Mundo.Recusa.NA_PASSAGEM, id == GRANDE, "só o grande é recusado")
		mundo.soltar(1, id)
		verificar_igual(mundo.objetos[id].dono, 1 if id == GRANDE else Mundo.NENHUM, "e continua na mão")


func teste_o_caranguejo_leva_e_devolve() -> void:
	_na_praia(3)
	var mundo: Mundo = _mundos[1]
	var largado: Vector2 = Vector2(570, 340)
	for id: int in _ids:
		mundo.posicoes[id] = Vector2(100, 300)
	mundo.objetos[PEQUENO].guardado = false
	mundo.objetos[PEQUENO].posicao = largado
	verificar(_praia.na_areia(largado), "na areia")
	_andar_com_turno(60 * 8)
	verificar_igual(mundo.objetos[PEQUENO].dono, Bicho.BICHO, "o caranguejo pegou")
	verificar_igual(_mundos[CONVIDADO].objetos[PEQUENO].dono, Bicho.BICHO, "o convidado também vê")
	var tempo: float = _partidas[1].tempo()
	verificar(_turnos[1].caranguejo.posicao(tempo).distance_to(_turnos[CONVIDADO].caranguejo.posicao(tempo)) < 1.0, "no mesmo lugar")
	mundo.posicoes[1] = _turnos[1].caranguejo.posicao(tempo)
	_andar_com_turno(20)
	verificar_igual(mundo.objetos[PEQUENO].dono, Mundo.NENHUM, "encostar devolve")
	verificar(not mundo.objetos[PEQUENO].guardado, "no chão, ali mesmo")


func teste_no_deposito_o_caranguejo_nao_mexe() -> void:
	for lugar: Vector2 in Fases.lugar_dos_objetos(FASE).values():
		verificar(not _praia.na_areia(lugar), "o depósito é seguro")
	for marca: Vector2 in _praia.marcas.values():
		verificar(not _praia.na_areia(marca), "e o palco também")


func teste_o_caminho_dos_dois_lados_e_livre() -> void:
	verificar_igual(_praia.desafio["ciclo_s"], { "aberto": 12.0, "aviso": 4.0, "fechado": 16.0 }, "os tempos do arquivo")
	for lugar: Vector2 in _praia.pontos_de_entrada + _praia.caranguejo()["passeio"]:
		for agua: Rect2 in _praia.aguas:
			verificar(not agua.has_point(lugar), "%s fora da água" % lugar)


func _atravessar(mundo: Mundo, y: float, x: float = 300.0) -> float:
	mundo.posicoes[1] = Vector2(x, y)
	for i: int in 60:
		mundo.mover_a(150.0, 1, Vector2.RIGHT, 1.0 / 60.0)
	return mundo.posicoes[1].x


func _mundo_da_praia() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.aguas = _praia.aguas
	mundo.jangadas = _praia.jangadas
	mundo.passagens = _praia.novas_passagens()
	mundo.velocidade_da_corrente = _praia.velocidade_da_corrente()
	return mundo


## Já com o bloco 1 no ar.
func _na_praia(atraso: int) -> void:
	_ligar_turnos(atraso, 2, 0.0)
	_turnos[1]._pedidos.clear()
	for id: int in _turnos:
		_turnos[id].escolha_mudou.connect(func() -> void:
			var mundo: Mundo = _mundos[id]
			mundo.tirar_objetos()
			mundo.passagens = _turnos[id].passagens
			mundo.aguas = _praia.aguas
			mundo.encaixes = Fases.encaixes(FASE)
			for objeto: int in [PEQUENO, GRANDE]:
				mundo.adicionar_objeto(objeto, _praia.deposito.get_center(), objeto == GRANDE)
				mundo.objetos[objeto].guardado = true)
	_turnos[1].escolher_fase(FASE)
	_andar_com_turno(30)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
	_andar_com_turno(30)
