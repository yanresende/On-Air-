extends "res://testes/caso_de_teste.gd"

const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Camera: GDScript = preload("res://tv/camera.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Fases: GDScript = preload("res://dados/fases.gd")


func teste_a_sala_sem_rede_tem_um_jogador_e_fecha() -> void:
	var sala: SalaDeRede = SalaDeRede.new(SceneMultiplayer.new())
	var entradas: Array[int] = []
	sala.entrou.connect(func() -> void: entradas.append(1))
	sala.jogar_sozinho()
	verificar_igual(entradas.size(), 1, "entrou na hora")
	verificar(sala.sozinho and sala.sou_anfitriao(), "quem joga sozinho decide tudo")
	verificar_igual(sala.jogadores(), [1] as Array[int], "só um jogador")
	verificar(not sala.pode_convidar(), "não há convite")
	sala.sair()
	verificar(not sala.sozinho, "ao sair, a próxima sala volta a ser comum")
	verificar_igual(sala.estado, SalaDeRede.Estado.FORA, "saiu")


func teste_um_jogador_joga_todas_as_fases_como_diretor() -> void:
	for fase: int in Fases.todas:
		var turno: Turno = _turno(true)
		turno.escolher_fase(fase)
		turno.confirmar()
		var mundo: Mundo = _mundo()
		var tempo: float = 0.0
		var blocos: Dictionary[int, bool] = {}
		while turno.fase != Turno.Fase.RESULTADO and tempo < 60.0:
			tempo += 0.05
			turno.passo(tempo, mundo, {} as Dictionary[int, int])
			if turno.fase == Turno.Fase.NO_AR and turno.bloco > 0:
				blocos[turno.bloco] = true
				# No chefão, em vez do roteiro, o diretor vê os pedidos.
				verificar(turno.diretor == 1 and (not turno.roteiro.is_empty() or Fases.chefao(fase)), "sempre o diretor")
		verificar_igual(blocos.size(), Fases.blocos(fase), "jogou todos os blocos")
		verificar_igual(turno.fase, Turno.Fase.RESULTADO, "chegou ao resultado")


func teste_com_a_sala_comum_um_jogador_ainda_espera() -> void:
	var turno: Turno = _turno(false)
	turno.confirmar()
	turno.passo(0.1, _mundo(), {} as Dictionary[int, int])
	verificar_igual(turno.fase, Turno.Fase.ESPERANDO, "falta mais um")


func teste_as_metas_de_estrelas_sao_proprias() -> void:
	for quantas: int in [1, 2, 3]:
		var meta: float = Audiencia.media_para(quantas, true)
		verificar(meta < Audiencia.media_para(quantas, false), "mais baixa do que em equipe")
		verificar_igual(Audiencia.estrelas(meta, true), quantas, "na meta")
		verificar_igual(Audiencia.estrelas(meta - 0.1, true), quantas - 1, "abaixo dela")


func _turno(sozinho: bool) -> Turno:
	var camera: Camera = Camera.new(Fases.mapa(1).quadros, Ajustes.QUADRO_DA_CAMERA, 12)
	camera.dirigir(3, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
			Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
	var turno: Turno = Turno.new(1, camera)
	turno.sozinho = sozinho
	turno.conduzir(3, Estudio.MARCAS_DO_PALCO, 6.0, Ajustes.CORPO_DO_JOGADOR)
	turno.atualizar_jogadores([1])
	return turno


func _mundo() -> Mundo:
	var mundo: Mundo = Mundo.new(Ajustes.VELOCIDADE_DO_JOGADOR, Ajustes.ALCANCE, Rect2(0, 0, 960, 540),
			[Vector2(480, 500)] as Array[Vector2])
	mundo.adicionar(1)
	return mundo
