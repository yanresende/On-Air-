extends "res://testes/caso_com_rede.gd"

const Camera: GDScript = preload("res://tv/camera.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const PASSOS_DO_BLOCO: int = 60 * 60

var _turnos: Dictionary[int, Turno] = {}
## Tudo que o anfitrião pôs na rede como evento: { "para", "evento", "diretor", "tempo" }.
var _enviados: Array[Dictionary] = []


func teste_programas_batem_com_o_gdd() -> void:
	for programa: Dictionary in Programas.TODOS.values():
		verificar_igual(programa["objetos"].size(), Estudio.MARCAS.size(), "%s: um objeto por marca" % programa["nome"])
		for objeto: int in programa["objetos"]:
			verificar(Objetos.TODOS.has(objeto), "%s: objeto %d existe" % [programa["nome"], objeto])
	verificar_igual(Ajustes.BLOCOS_POR_TURNO, 4, "blocos")
	verificar_igual(Ajustes.SEGUNDOS_POR_BLOCO, 60.0, "duração do bloco")


func teste_roteiro_alterna_programas_e_nunca_repete_a_montagem() -> void:
	var primeiros: Dictionary[int, bool] = {}
	for semente: int in 200:
		var blocos: Array[Roteiro.Bloco] = _criar(semente)
		verificar_igual(blocos.size(), 4, "quatro blocos")
		primeiros[blocos[0].programa] = true
		for i: int in blocos.size():
			var usados: Array = blocos[i].objetos.values()
			usados.sort()
			verificar_igual(blocos[i].objetos.keys(), Estudio.MARCAS.keys(), "todas as marcas")
			verificar_igual(usados, Programas.TODOS[blocos[i].programa]["objetos"], "os objetos do programa")
			if i > 0:
				verificar(blocos[i].programa != blocos[i - 1].programa, "programas alternados")
			if i > 1:
				verificar(blocos[i].objetos != blocos[i - 2].objetos, "montagem diferente")
	verificar_igual(primeiros.size(), 2, "qualquer programa pode abrir")
	verificar_igual(_criar(5)[2].objetos, _criar(5)[2].objetos, "mesma semente, mesmo roteiro")


## O teste central da P3. Olha as mensagens que saem para a rede, não o que a tela mostra.
func teste_segredos_nunca_chegam_a_quem_nao_e_diretor() -> void:
	_ligar_turnos(4, 2, 0.02)
	_andar_com_turno(PASSOS_DO_BLOCO * 5)
	var segredos: int = 0
	var publicos: int = 0
	for envio: Dictionary in _enviados:
		var evento: Array = envio["evento"]
		match evento[0]:
			Turno.Evento.ROTEIRO, Turno.Evento.PROXIMA_MARCA:
				segredos += 1
				verificar_igual(envio["para"], envio["diretor"], "segredo enviado só ao diretor")
			Turno.Evento.BLOCO:
				publicos += 1
				verificar_igual(evento.size(), 5, "o anúncio do bloco não leva mais nada")
			Turno.Evento.TRAJETO:
				publicos += 1
				verificar(evento[3] - envio["tempo"] <= Ajustes.ANTECEDENCIA_DO_TRAJETO + 0.001,
						"o trajeto só vai a todos quando a câmera está saindo")
			_:
				verificar(false, "evento desconhecido na rede: %s" % [evento])
	verificar(segredos > 10, "o convidado foi diretor e recebeu os segredos (%d)" % segredos)
	verificar(publicos > 10, "houve eventos públicos (%d)" % publicos)


func teste_so_o_diretor_sabe_e_o_papel_troca() -> void:
	_ligar_turnos(4, 2, 0.02)
	for numero: int in range(1, 5):
		_andar_com_turno(60 if numero == 1 else PASSOS_DO_BLOCO)
		var diretor: int = 1 if numero % 2 == 1 else CONVIDADO
		var equipe: int = CONVIDADO if diretor == 1 else 1
		for id: int in _turnos:
			verificar_igual(_turnos[id].bloco, numero, "bloco na tela de %d" % id)
			verificar_igual(_turnos[id].diretor, diretor, "diretor do bloco %d" % numero)
		verificar_igual(_turnos[diretor].roteiro.size(), 3, "o diretor tem o roteiro")
		verificar(_turnos[diretor].proxima_marca != Turno.NENHUM, "o diretor sabe a próxima marca")
		verificar_igual(_turnos[equipe].roteiro.size(), 0, "a equipe não tem o roteiro")
		verificar_igual(_turnos[equipe].programa, Turno.NENHUM, "nem o programa")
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
			conferidos += 1
			verificar_igual(trajeto[1], prevista, "destino")
	verificar(conferidos >= 4, "a câmera saiu %d vezes" % conferidos)


func teste_turno_acaba_e_outro_comeca() -> void:
	_ligar_turnos(4, 2, 0.02)
	_andar_com_turno(PASSOS_DO_BLOCO * 4 + 60)
	for id: int in _turnos:
		verificar_igual(_turnos[id].bloco, 0, "intervalo na tela de %d" % id)
		verificar_igual(_turnos[id].diretor, Turno.NENHUM, "ninguém dirige no intervalo")
		verificar(_turnos[id].roteiro.is_empty(), "sem roteiro no intervalo")
	_andar_com_turno(11 * 60)
	verificar_igual(_turnos[CONVIDADO].bloco, 1, "outro turno começou")


func teste_queda_para_o_turno_e_volta_recomeca() -> void:
	_ligar_turnos(0, 0, 0.0)
	_andar_com_turno(PASSOS_DO_BLOCO + 60)
	_turnos[1].atualizar_jogadores([1] as Array[int])
	_andar_com_turno(PASSOS_DO_BLOCO * 2)
	verificar_igual(_turnos[1].bloco, 0, "sozinho, espera")
	verificar_igual(_turnos[1].fim, 0.0, "sem relógio correndo")
	_turnos[1].atualizar_jogadores([CONVIDADO, 1] as Array[int])
	_andar_com_turno(10)
	verificar_igual(_turnos[1].bloco, 1, "recomeça do primeiro bloco")
	verificar_igual(_turnos[1].roteiro.size(), 3, "com roteiro para o diretor")


func teste_eventos_invalidos_sao_ignorados() -> void:
	var turno: Turno = Turno.new(CONVIDADO, _nova_camera())
	for invalido: Array in [[], ["x"], [99], [Turno.Evento.ROTEIRO, 1], [Turno.Evento.BLOCO, 1, 4, 2, "1"],
			[Turno.Evento.ROTEIRO, 1, PackedInt32Array([1])]]:
		turno.receber(invalido)
	verificar_igual(turno.bloco, 0, "bloco")
	verificar(turno.roteiro.is_empty(), "roteiro")


func _criar(semente: int) -> Array[Roteiro.Bloco]:
	var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
	sorteio.seed = semente
	return Roteiro.criar(Programas.TODOS, Estudio.MARCAS.keys(), 4, sorteio)


func _nova_camera() -> Camera:
	return Camera.new(Estudio.MARCAS, Ajustes.QUADRO_DA_CAMERA, Estudio.MARCA_INICIAL_DA_CAMERA)


func _ligar_turnos(atraso: int, variacao: int, perda: float) -> void:
	_ligar(atraso, variacao, perda)
	for id: int in _partidas:
		var camera: Camera = _nova_camera()
		if id == 1:
			camera.dirigir(7, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
					Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
		_turnos[id] = Turno.new(id, camera)
	_turnos[1].conduzir(8, Programas.TODOS, Estudio.MARCAS.keys(), 4, 60.0, 10.0)
	_turnos[1].evento_a_enviar.connect(_partidas[1].enviar_evento)
	_turnos[1].atualizar_jogadores([1, CONVIDADO] as Array[int])
	_partidas[CONVIDADO].evento_recebido.connect(_turnos[CONVIDADO].receber)


func _andar_com_turno(passos: int) -> void:
	for i: int in passos:
		_andar(1, false)
		_turnos[1].passo(_partidas[1].tempo())


func _postar(para: int, mensagem: Array, confiavel: bool, de: int) -> void:
	if de == 1 and mensagem[0] == Partida.Mensagem.EVENTO:
		verificar(confiavel, "eventos vão por canal confiável")
		_enviados.append({ "para": para, "evento": mensagem[1], "diretor": _turnos[1].diretor,
				"tempo": _partidas[1].tempo() })
	super(para, mensagem, confiavel, de)
