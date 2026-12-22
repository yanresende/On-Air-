extends "res://testes/caso_de_teste.gd"

const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const PartidaLocal: GDScript = preload("res://base/rede/partida_local.gd")
const Aparelho: GDScript = preload("res://base/comandos/aparelho.gd")
const MesmoPc: GDScript = preload("res://base/comandos/mesmo_pc.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Camera: GDScript = preload("res://tv/camera.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Fases: GDScript = preload("res://dados/fases.gd")


func teste_cada_um_entra_com_o_proprio_aparelho() -> void:
	var pc: MesmoPc = MesmoPc.new(4)
	for numero: int in [Aparelho.TECLADO_DIREITO, 0, 0, Aparelho.TECLADO_ESQUERDO, 1, 2]:
		pc.apertou_pegar(numero, true)
	verificar_igual(pc.jogadores(), [1, 2, 3, 4] as Array[int], "quatro no máximo, um por aparelho")
	verificar_igual(pc.aparelhos[1].numero, Aparelho.TECLADO_DIREITO, "na ordem em que entraram")
	pc.sair(2)
	pc.apertou_pegar(2, false)
	verificar_igual(pc.jogadores(), [1, 3, 4] as Array[int], "no meio da partida ninguém entra")
	pc.apertou_pegar(2, true)
	verificar_igual(pc.aparelhos[2].numero, 2, "ocupa o lugar que ficou livre")


func teste_controle_desligado_guarda_o_lugar_na_partida() -> void:
	var pc: MesmoPc = MesmoPc.new(4)
	pc.apertou_pegar(0, true)
	pc.apertou_pegar(1, true)
	pc.controle_mudou(1, false, true)
	verificar_igual(pc.desligados, [2] as Array[int], "espera o controle")
	pc.controle_mudou(1, true, true)
	verificar(pc.desligados.is_empty(), "voltou")
	pc.controle_mudou(1, false, true)
	pc.apertou_pegar(0, false)
	verificar_igual(pc.desligados.size(), 1, "o controle de outra pessoa não serve")
	pc.apertou_pegar(Aparelho.TECLADO_ESQUERDO, false)
	verificar(pc.desligados.is_empty() and pc.aparelhos[2].numero == Aparelho.TECLADO_ESQUERDO, "outro assumiu")
	pc.controle_mudou(0, false, false)
	verificar_igual(pc.jogadores(), [2] as Array[int], "fora da partida, quem desliga sai")


func teste_o_evento_diz_qual_aparelho() -> void:
	var tecla: InputEventKey = InputEventKey.new()
	tecla.pressed = true
	for caso: Array in [[KEY_SPACE, Aparelho.TECLADO_ESQUERDO], [KEY_ENTER, Aparelho.TECLADO_DIREITO], [KEY_F, Aparelho.NENHUM]]:
		tecla.physical_keycode = caso[0]
		verificar_igual(Aparelho.que_apertou_pegar(tecla), caso[1], "tecla %d" % caso[0])
	var botao: InputEventJoypadButton = InputEventJoypadButton.new()
	botao.device = 3
	botao.button_index = JOY_BUTTON_A
	verificar_igual(Aparelho.que_apertou_pegar(botao), Aparelho.NENHUM, "soltar não conta")
	botao.pressed = true
	verificar_igual(Aparelho.que_apertou_pegar(botao), 3, "o controle 4")


func teste_as_metades_do_teclado_nao_dividem_teclas() -> void:
	var usadas: Array[int] = []
	for teclado: int in Aparelho.TECLAS:
		for tecla: int in Aparelho.TECLAS[teclado].values():
			verificar(tecla not in usadas, "tecla repetida")
			usadas.append(tecla)


func teste_a_sala_nao_tem_rede() -> void:
	var sala: SalaDeRede = SalaDeRede.new(SceneMultiplayer.new())
	sala.jogar_no_mesmo_pc()
	verificar(sala.no_mesmo_pc and sala.sem_rede() and not sala.sozinho, "modo próprio")
	verificar(not sala.pode_convidar(), "não mistura com o online")
	sala.sair()
	verificar(not sala.sem_rede(), "a próxima sala volta a ser comum")


func teste_todos_andam_e_so_um_pega_o_mesmo_objeto() -> void:
	var mundo: Mundo = _mundo()
	var partida: PartidaLocal = PartidaLocal.new(mundo)
	verificar(mundo.posicoes.is_empty(), "começa vazio")
	partida.atualizar_jogadores([1, 2, 3, 4])
	var antes: Dictionary[int, Vector2] = mundo.posicoes.duplicate()
	partida.passo_de_todos(_entradas(Vector2.UP, false))
	for id: int in antes:
		verificar(mundo.posicoes[id].y < antes[id].y, "o jogador %d andou" % id)
		verificar_igual(partida.posicoes_na_tela(0.0)[id], antes[id], "a tela parte da posição anterior")
	mundo.adicionar_objeto(1, Vector2(300, 300))
	for id: int in mundo.posicoes:
		mundo.posicoes[id] = Vector2(300, 300)
	partida.passo_de_todos(_entradas(Vector2.ZERO, true))
	verificar_igual(mundo.objetos[1].dono, 1, "só o primeiro")
	partida.atualizar_jogadores([2, 3])
	verificar_igual(mundo.objetos[1].dono, Mundo.NENHUM, "quem sai solta")
	verificar_igual(mundo.posicoes.size(), 2, "ficaram dois")


func teste_a_tela_recebe_o_roteiro_mesmo_sem_o_jogador_1() -> void:
	var camera: Camera = Camera.new(Fases.mapa(1).quadros, Ajustes.QUADRO_DA_CAMERA, 12)
	camera.dirigir(3, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
			Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
	var turno: Turno = Turno.new(1, camera)
	turno.no_mesmo_pc = true
	turno.conduzir(3, Estudio.MARCAS_DO_PALCO, 6.0, Ajustes.CORPO_DO_JOGADOR)
	var mundo: Mundo = _mundo()
	mundo.adicionar(2)
	turno.atualizar_jogadores([2])
	turno.confirmar(2)
	turno.passo(0.1, mundo, {} as Dictionary[int, int])
	verificar_igual(turno.fase, Turno.Fase.ESPERANDO, "um só ainda espera")
	mundo.adicionar(3)
	turno.atualizar_jogadores([2, 3])
	turno.passo(0.2, mundo, {} as Dictionary[int, int])
	turno.confirmar(2)
	turno.passo(0.3, mundo, {} as Dictionary[int, int])
	verificar_igual(turno.fase, Turno.Fase.INICIO, "falta o outro")
	turno.confirmar(3)
	var tempo: float = 0.3
	var blocos: Dictionary[int, bool] = {}
	while turno.fase != Turno.Fase.RESULTADO and tempo < 60.0:
		tempo += 0.05
		turno.passo(tempo, mundo, {} as Dictionary[int, int])
		if turno.bloco > 0:
			blocos[turno.bloco] = true
			verificar(not turno.roteiro.is_empty() and turno.roupa_pedida != 0, "o roteiro está na tela")
	verificar_igual(blocos.size(), Fases.blocos(1), "a partida inteira")


func _entradas(direcao: Vector2, pegar: bool) -> Dictionary[int, PartidaLocal.Entrada]:
	var entradas: Dictionary[int, PartidaLocal.Entrada] = {}
	for id: int in [1, 2, 3, 4]:
		entradas[id] = PartidaLocal.Entrada.new(direcao, pegar, false, Vector2.ZERO)
	return entradas


func _mundo() -> Mundo:
	return Mundo.new(200.0, 50.0, Rect2(0, 0, 960, 540),
			[Vector2(200, 400), Vector2(300, 400), Vector2(400, 400), Vector2(500, 400)] as Array[Vector2])
