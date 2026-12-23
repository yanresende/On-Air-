extends "res://testes/caso_com_rede.gd"

const Estudio: GDScript = preload("res://dados/estudio.gd")

var _predio: Estudio = Estudio.new("mapa_2_estudios")


func teste_parede_nao_deixa_passar_mas_deixa_deslizar() -> void:
	var mundo: Mundo = _novo_mundo()
	mundo.paredes = [Rect2(400, 200, 100, 100)] as Array[Rect2]
	mundo.arremesso_maximo = 400.0
	mundo.adicionar(1)
	mundo.posicoes[1] = Vector2(300, 250)
	for i: int in 40:
		mundo.mover(1, Vector2(1, 0.2), Partida.PASSO)
	verificar(mundo.posicoes[1].x < 400.0 and mundo.posicoes[1].x > 390.0, "parou na parede: %s" % mundo.posicoes[1])
	verificar(mundo.posicoes[1].y > 270.0, "e deslizou")
	mundo.posicoes[1] = Vector2(300, 250)
	mundo.adicionar_objeto(1, Vector2(300, 250))
	mundo.pegar(1, 1)
	mundo.arremessar(1, 1, Vector2(150, 0))
	verificar_igual(mundo.objetos[1].voo.destino, Vector2(450, 300), "o objeto cai na frente da parede")


func teste_parede_segura_o_jogador() -> void:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	for i: int in 600:
		mundo.passo(Partida.PASSO, { 1: [Vector2(-1, -1)] } as Dictionary[int, Array])
	verificar_igual(mundo.posicoes[1], Vector2.ZERO, "para no canto")


func teste_direcao_exagerada_ou_invalida_nao_acelera() -> void:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	var inicio: Vector2 = mundo.posicoes[1]
	mundo.mover(1, Vector2(1000, 0), 0.1)
	verificar(is_equal_approx(mundo.posicoes[1].x - inicio.x, VELOCIDADE * 0.1), "velocidade limitada")
	var antes: Vector2 = mundo.posicoes[1]
	mundo.mover(1, Vector2(NAN, INF), 0.1)
	verificar_igual(mundo.posicoes[1], antes, "direção inválida é ignorada")


func teste_jogadores_entram_em_pontos_diferentes() -> void:
	var mundo: Mundo = Mundo.new(VELOCIDADE, ALCANCE, _predio.chao, _predio.pontos_de_entrada)
	mundo.adicionar(1)
	mundo.adicionar(2)
	verificar(mundo.posicoes[1] != mundo.posicoes[2], "não começam um sobre o outro")


func teste_convidado_responde_na_hora_mesmo_com_atraso() -> void:
	_ligar(9, 0, 0.0)
	_andar(60, false)
	var antes: Vector2 = _mundos[CONVIDADO].posicoes[CONVIDADO]
	_partidas[CONVIDADO].passo(Vector2.RIGHT)
	verificar(_mundos[CONVIDADO].posicoes[CONVIDADO].x > antes.x, "anda no mesmo passo")


func teste_previsao_nao_e_corrigida_sem_motivo() -> void:
	_ligar(5, 4, 0.05)
	_andar(60, false)
	var maior: float = 0.0
	for i: int in 1200:
		var antes: Vector2 = _mundos[CONVIDADO].posicoes[CONVIDADO]
		_andar(1, true)
		maior = maxf(maior, antes.distance_to(_mundos[CONVIDADO].posicoes[CONVIDADO]))
	verificar(maior <= VELOCIDADE * Partida.PASSO + 0.01, "nenhum tranco no próprio quadrado (maior: %s)" % maior)


func teste_posicoes_batem_com_rede_ruim() -> void:
	_ligar(5, 4, 0.05)
	_andar(1800, true)
	_andar(120, false)
	for id: int in [1, CONVIDADO]:
		verificar_igual(_mundos[CONVIDADO].posicoes[id], _mundos[1].posicoes[id], "posição de %d" % id)
		var na_tela: Vector2 = _partidas[3 - id].posicoes_na_tela(1.0)[id]
		verificar(na_tela.distance_to(_mundos[1].posicoes[id]) < 0.01, "posição de %d na outra tela" % id)


func teste_outro_jogador_aparece_sem_saltos() -> void:
	_ligar(3, 3, 0.02)
	_andar(60, false)
	# Dois quadros de movimento é o limite: acima disso o olho percebe um salto.
	var limite: float = VELOCIDADE * Partida.PASSO * 2.0
	var maior: Dictionary[int, float] = { 1: 0.0, CONVIDADO: 0.0 }
	for i: int in 1200:
		var antes: Dictionary[int, Vector2] = {}
		for id: int in [1, CONVIDADO]:
			antes[id] = _partidas[3 - id].posicoes_na_tela(1.0)[id]
		_andar(1, true)
		for id: int in [1, CONVIDADO]:
			maior[id] = maxf(maior[id], antes[id].distance_to(_partidas[3 - id].posicoes_na_tela(1.0)[id]))
	verificar(maior[1] < limite, "anfitrião visto pelo convidado (maior: %s)" % maior[1])
	verificar(maior[CONVIDADO] < limite, "convidado visto pelo anfitrião (maior: %s)" % maior[CONVIDADO])


func teste_anfitriao_desfaz_posicao_falsa() -> void:
	_ligar(2, 0, 0.0)
	_andar(30, false)
	var certa: Vector2 = _mundos[1].posicoes[CONVIDADO]
	_mundos[CONVIDADO].posicoes[CONVIDADO] = Vector2(5, 5)
	_andar(30, false)
	verificar_igual(_mundos[1].posicoes[CONVIDADO], certa, "o anfitrião não aceita a posição falsa")
	verificar_igual(_mundos[CONVIDADO].posicoes[CONVIDADO], certa, "o convidado é corrigido")


func teste_enviar_direcoes_demais_nao_acelera() -> void:
	_ligar(0, 0, 0.0)
	_mundos[1].posicoes[CONVIDADO] = Vector2.ZERO
	var direcoes: PackedVector2Array = []
	direcoes.resize(Partida.DIRECOES_POR_ENVIO)
	direcoes.fill(Vector2.RIGHT)
	var usos: PackedByteArray = []
	usos.resize(direcoes.size())
	for i: int in range(1, 121):
		_partidas[1].receber(CONVIDADO, [Partida.Mensagem.DIRECOES, i * direcoes.size(), direcoes, usos, PackedInt32Array()])
		_partidas[1].passo(Vector2.ZERO)
	var normal: float = VELOCIDADE * Partida.PASSO * 120
	verificar(_mundos[1].posicoes[CONVIDADO].x < normal * 1.2,
			"andou %s; o normal é %s" % [_mundos[1].posicoes[CONVIDADO].x, normal])


func teste_mensagens_invalidas_sao_ignoradas() -> void:
	_ligar(0, 0, 0.0)
	var antes: Dictionary[int, Vector2] = _mundos[1].posicoes.duplicate()
	var direita: PackedVector2Array = [Vector2.RIGHT]
	var nenhum: PackedInt32Array = []
	var solto: PackedByteArray = [0]
	var invalidas: Array[Array] = [
		[], ["x"], [Partida.Mensagem.DIRECOES], [Partida.Mensagem.DIRECOES, "1", direita, solto, nenhum],
		[Partida.Mensagem.DIRECOES, 1, [Vector2.RIGHT], solto, nenhum],
		[Partida.Mensagem.DIRECOES, -5, direita, solto, nenhum], [Partida.Mensagem.DIRECOES, 1, direita, solto, PackedInt32Array([1])],
		[Partida.Mensagem.DIRECOES, 1, direita, PackedByteArray(), nenhum],
		[Partida.Mensagem.ESTADO, 99, PackedInt32Array([1]), PackedInt64Array([1]), PackedVector2Array([Vector2.ONE]), nenhum, PackedVector2Array([Vector2.ZERO])],
	]
	for mensagem: Array in invalidas:
		_partidas[1].receber(CONVIDADO, mensagem)
	_partidas[1].receber(77, [Partida.Mensagem.DIRECOES, 1, direita, solto, nenhum])
	_partidas[1].passo(Vector2.ZERO)
	verificar_igual(_mundos[1].posicoes, antes, "nada mudou no anfitrião")


func teste_quem_sai_some_das_duas_listas() -> void:
	_ligar(0, 0, 0.0)
	_andar(10, true)
	_partidas[1].atualizar_jogadores([1])
	verificar_igual(_partidas[1].posicoes_na_tela(1.0).keys(), [1], "só o anfitrião continua")
