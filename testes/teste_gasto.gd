extends "res://testes/caso_com_turno.gd"
## Objetos que se gastam depois que a câmera os mostra.

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const CULINARIA: int = 1
const TELEJORNAL: int = 2
const BOLO: int = 3
const MICROFONE: int = 5
const LONGE: Vector2 = Vector2(420, 300)

## [tela, objeto, lugar] de cada aviso.
var _avisos: Array[Array] = []


func teste_dados_do_que_se_gasta() -> void:
	verificar_igual(Fases.todas[1]["gastam"], [BOLO], "na fase 1, só o bolo")
	for fase: int in Fases.todas:
		for id: int in Fases.todas[fase]["gastam"]:
			verificar(id in Fases.objetos(fase), "fase %d: %d é da fase" % [fase, id])
			var regra: Dictionary = Objetos.TODOS[id]["gasta"]
			verificar(regra["volta"] > 0.0 and regra["aviso"] != "", "regra completa")
			verificar(regra.get("some", false) == not regra.has("estado"), "ou some, ou tem um estado para mostrar")
			verificar(not regra.get("some", false) or Objetos.TODOS[id].has("pecas"), "só some o que se monta")
		for programa: Dictionary in Fases.programas(fase).values():
			var quantos: int = 0
			for id: int in programa["objetos"]:
				quantos += int(Fases.gasta(fase, id))
			verificar(quantos <= 1, "um por programa: sempre sobra uma marca para a câmera")


func teste_comem_o_bolo_e_as_pecas_voltam() -> void:
	_no_ar(1, CULINARIA)
	var marca: int = _montar_tudo(BOLO)
	_ate_a_camera_sair_de(marca)
	_andar_com_turno(30)
	verificar_igual(_avisos.size(), 2, "um aviso em cada tela")
	for aviso: Array in _avisos:
		verificar_igual(aviso.slice(1), [BOLO, _predio.marcas[marca]], "o aviso é do bolo, na marca")
	for id: int in _mundos:
		verificar(_mundos[id].objetos[BOLO].guardado, "o bolo sumiu na tela de %d" % id)
		for peca: int in Objetos.TODOS[BOLO]["pecas"]:
			verificar(not _mundos[id].objetos[peca].guardado, "as peças voltaram na tela de %d" % id)
			verificar(_predio.deposito.has_point(_mundos[id].objetos[peca].posicao), "ao depósito")
	_ate_a_camera_chegar_a(marca)
	verificar_igual(_turnos[1]._regra_da_audiencia.situacao, Audiencia.Situacao.MARCA_VAZIA, "a marca ficou vazia")


func teste_microfone_fica_sem_pilha_ate_a_oficina() -> void:
	_no_ar(2, TELEJORNAL)
	var marca: int = _montar_tudo(MICROFONE)
	_ate_a_camera_sair_de(marca)
	_andar_com_turno(30)
	for id: int in _mundos:
		verificar(_mundos[id].objetos[MICROFONE].gasto, "gasto na tela de %d" % id)
		verificar_igual(_mundos[id].objetos[MICROFONE].posicao, _predio.marcas[marca], "continua na marca")
	_ate_a_camera_chegar_a(marca)
	verificar_igual(_turnos[1]._regra_da_audiencia.situacao, Audiencia.Situacao.OBJETO_GASTO, "não vale mais")
	# O convidado recarrega, com a rede atrasada.
	for mundo: Mundo in _mundos.values():
		mundo.objetos[MICROFONE].dono = CONVIDADO
		mundo.posicoes[CONVIDADO] = _predio.oficina.get_center()
	_usando.append(CONVIDADO)
	_andar_com_turno(roundi((Ajustes.ZONA_DO_CONSERTO.x + 0.1) * Ajustes.SEGUNDOS_DO_CONSERTO * 60))
	_usando.clear()
	_andar_com_turno(40)
	for id: int in _mundos:
		verificar(not _mundos[id].objetos[MICROFONE].gasto, "recarregado na tela de %d" % id)


func teste_so_gasta_o_que_valeu() -> void:
	for caso: String in ["quebrado", "tirado", "errado", "outra fase"]:
		_no_ar(2, TELEJORNAL)
		var marca: int = _montar_tudo(MICROFONE)
		match caso:
			"quebrado":
				_mundos[1].objetos[MICROFONE].quebrado = true
			"errado":
				_turnos[1]._certos[marca] = 4
			"outra fase":
				Fases.todas[2]["gastam"] = []
		_ate_a_camera_chegar_a(marca)
		_andar_com_turno(30)
		if caso == "tirado":
			_mundos[1].objetos[MICROFONE].posicao = LONGE
		_ate_a_camera_sair_de(marca)
		_andar_com_turno(5)
		verificar(not _mundos[1].objetos[MICROFONE].gasto, "%s: não gasta" % caso)
		verificar(_avisos.is_empty(), "%s: sem aviso" % caso)
		Fases.todas[2]["gastam"] = [5, 9]


## O tempo de repor é garantido, e a câmera volta com frequência suficiente para valer a pena.
func teste_a_camera_da_tempo_de_repor() -> void:
	for fase: int in Fases.todas:
		for programa: int in Fases.programas(fase):
			var gasto: int = Turno.NENHUM
			for id: int in Fases.programas(fase)[programa]["objetos"]:
				if Fases.gasta(fase, id):
					gasto = id
			if gasto == Turno.NENHUM:
				continue
			var predio: Estudio = Fases.mapa(fase)
			var ritmo: Dictionary = Programas.TODOS[programa].get("camera", {})
			var marcas: Array[int] = Estudio.marcas_do_estudio(Fases.estudio_de(fase, programa))
			var voltas: int = 0
			for semente: int in 60:
				var camera: Camera = Camera.new(predio.quadros, Ajustes.QUADRO_DA_CAMERA, 12)
				camera.dirigir(semente, ritmo.get("velocidade", Ajustes.VELOCIDADE_DA_CAMERA),
						ritmo.get("parada_minima", Ajustes.CAMERA_PARADA_MINIMA),
						ritmo.get("parada_maxima", Ajustes.CAMERA_PARADA_MAXIMA), Ajustes.ANTECEDENCIA_DO_TRAJETO)
				camera.cortar(0.0, marcas[1], marcas)
				var alvo: int = marcas[semente % 3]
				var antes: int = marcas[1]
				var saiu: float = -1.0
				for i: int in 600:
					var tempo: float = i * 0.1
					camera.passo(tempo)
					var agora: int = camera.marca_parada(tempo)
					if antes == alvo and agora != alvo:
						saiu = tempo
						camera.evitar(alvo, tempo + Objetos.TODOS[gasto]["gasta"]["volta"])
					elif agora == alvo and antes != alvo and saiu >= 0.0:
						voltas += 1
						verificar(tempo - saiu >= Objetos.TODOS[gasto]["gasta"]["volta"] - 0.2,
								"%s: voltou em %.1f s" % [Objetos.TODOS[gasto]["nome"], tempo - saiu])
					antes = agora
			print("  fase %d, %s: a câmera volta %.1f vez por bloco" % [fase, Objetos.TODOS[gasto]["nome"], voltas / 60.0])
			verificar(voltas >= 36, "a câmera volta na maioria dos blocos (%d em 60)" % voltas)


func _no_ar(fase: int, programa: int) -> void:
	_avisos.clear()
	_correio.clear()
	_ultima_confiavel.clear()
	_passo_atual = 0
	_ligar_turnos(9, 2, 0.0)
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
	if fase != 1:
		_turnos[1].escolher_fase(fase)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, fase])
		_turnos[id].gastou.connect(func(objeto: int, lugar: Vector2) -> void: _avisos.append([id, objeto, lugar]))
		var mundo: Mundo = _mundos[id]
		mundo.encaixes = _predio.marcas
		mundo.areas_de_uso = _predio.areas_de_uso
		mundo.areas_de_conserto = [Estudio.USO_OFICINA]
		mundo.segundos_do_conserto = Ajustes.SEGUNDOS_DO_CONSERTO
		mundo.zona_do_conserto = Ajustes.ZONA_DO_CONSERTO
		mundo.receitas = Objetos.receitas()
		for objeto: int in Fases.todos_os_objetos(fase):
			mundo.adicionar_objeto(objeto, LONGE)
	_andar_com_turno(1)
	while _turnos[1].programa != programa:
		_andar_com_turno(10)


## Põe tudo nas marcas certas e devolve a marca do objeto.
func _montar_tudo(objeto: int) -> int:
	_vestir_certo()
	var certos: Dictionary[int, int] = _turnos[1]._certos
	for marca: int in certos:
		_mundos[1].objetos[certos[marca]].posicao = _predio.marcas[marca]
		_mundos[1].objetos[certos[marca]].guardado = false
	_partidas[1].reenviar_objetos()
	return certos.find_key(objeto)


func _ate_a_camera_chegar_a(marca: int) -> void:
	for i: int in PASSOS_DO_BLOCO:
		if _turnos[1]._camera.marca_parada(_partidas[1].tempo()) == marca:
			break
		# O teste não depende de quanto falta para o bloco acabar.
		_turnos[1].fim = _partidas[1].tempo() + 30.0
		_andar_com_turno(1)
	_andar_com_turno(2)


func _ate_a_camera_sair_de(marca: int) -> void:
	_ate_a_camera_chegar_a(marca)
	while _turnos[1]._camera.marca_parada(_partidas[1].tempo()) == marca:
		_turnos[1].fim = _partidas[1].tempo() + 30.0
		_andar_com_turno(1)
	_andar_com_turno(1)
