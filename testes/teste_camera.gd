extends "res://testes/caso_com_rede.gd"

const Camera: GDScript = preload("res://tv/camera.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")

var _predio: Estudio = Estudio.new("mapa_2_estudios")

var _cameras: Dictionary[int, Camera] = {}


func teste_cobre_uma_marca_por_vez_e_nao_salta() -> void:
	var camera: Camera = _nova_camera()
	_dirigir(camera, 7)
	var visitas: Dictionary[int, int] = { 11: 0, 12: 0, 13: 0 }
	var anterior: Vector2 = camera.quadro(0.0).get_center()
	var maior: float = 0.0
	var inteiras: int = 0
	var parada: int = 0
	for i: int in 5 * 60 * 60:
		var tempo: float = i * Partida.PASSO
		camera.passo(tempo)
		var quadro: Rect2 = camera.quadro(tempo)
		maior = maxf(maior, anterior.distance_to(quadro.get_center()))
		parada = parada + 1 if quadro.get_center() == anterior else 0
		anterior = quadro.get_center()
		var cobertas: int = 0
		for marca: int in _predio.quadros:
			if parada > 0 and quadro.has_point(_predio.quadros[marca]):
				cobertas += 1
			if parada == 60 and quadro.get_center() == _predio.quadros[marca]:
				visitas[marca] += 1
		inteiras = maxi(inteiras, cobertas)
	verificar_igual(inteiras, 1, "máximo de marcas no quadro com a câmera parada")
	# A suavização chega a 1,5 vez a velocidade média.
	verificar(maior <= Ajustes.VELOCIDADE_DA_CAMERA * 1.5 * Partida.PASSO + 0.01, "maior passo: %s" % maior)
	verificar(visitas.values().min() >= 3, "passa por todas as marcas: %s" % visitas)


func teste_trajeto_sai_pouco_antes_de_comecar() -> void:
	var camera: Camera = _nova_camera()
	_dirigir(camera, 7)
	var agora: Array[float] = [0.0]
	var folgas: Array[float] = []
	var anotar: Callable = func(trajeto: Array) -> void: folgas.append(trajeto[2] - agora[0])
	camera.trajeto_decidido.connect(anotar)
	for i: int in 60 * 60:
		agora[0] = i * Partida.PASSO
		camera.passo(agora[0])
	camera.trajeto_decidido.disconnect(anotar)
	verificar(folgas.size() >= 5, "houve trajetos (%d)" % folgas.size())
	for folga: float in folgas:
		verificar(folga > Ajustes.ANTECEDENCIA_DO_TRAJETO - 0.05 and folga <= Ajustes.ANTECEDENCIA_DO_TRAJETO,
				"enviado %s s antes" % folga)


func teste_mesma_semente_mesmo_programa() -> void:
	var a: Camera = _nova_camera()
	var b: Camera = _nova_camera()
	_dirigir(a, 99)
	_dirigir(b, 99)
	for i: int in 60 * 60:
		a.passo(i * Partida.PASSO)
		b.passo(i * Partida.PASSO)
	verificar(not a.trajeto_atual().is_empty(), "a câmera se moveu")
	verificar_igual(a.trajeto_atual(), b.trajeto_atual(), "mesmo trajeto")


func teste_quem_esta_no_quadro() -> void:
	var camera: Camera = _nova_camera()
	var quadro: Rect2 = camera.quadro(0.0)
	var corpo: Rect2 = Ajustes.CORPO_DO_JOGADOR
	var ao_lado: float = quadro.end.x - corpo.position.x
	var na_frente: float = quadro.end.y - corpo.position.y
	var posicoes: Dictionary[int, Vector2] = {
		1: Vector2(ao_lado - 1, quadro.end.y), 2: Vector2(ao_lado + 1, quadro.end.y), 3: quadro.get_center(),
		4: Vector2(600, 500), 5: Vector2(quadro.get_center().x, na_frente - 1),
		6: Vector2(quadro.get_center().x, na_frente + 1),
	}
	verificar_igual(camera.jogadores_no_quadro(0.0, posicoes, corpo), [1, 3, 5] as Array[int],
			"basta uma parte do corpo")


## Senão, daria para mexer na marca que está no ar sem risco.
func teste_da_borda_do_quadro_nao_se_alcanca_a_marca() -> void:
	var camera: Camera = _nova_camera()
	var marca: Vector2 = _predio.marcas[Estudio.MARCA_INICIAL_DA_CAMERA]
	for grau: int in 360:
		var jogador: Vector2 = marca + Vector2.from_angle(deg_to_rad(grau)) * maxf(Ajustes.ALCANCE, Ajustes.RAIO_DO_ENCAIXE)
		if _predio.chao.has_point(jogador):
			verificar_igual(camera.jogadores_no_quadro(0.0, { 1: jogador } as Dictionary[int, Vector2],
					Ajustes.CORPO_DO_JOGADOR).size(), 1, "aparece vindo de %d graus" % grau)


func teste_as_duas_telas_mostram_juntas() -> void:
	_ligar_cameras(4, 2, 0.05)
	_andar_com_camera(120)
	var diferencas: Array[float] = _andar_com_camera(2 * 60 * 60)
	verificar(not _cameras[CONVIDADO].trajeto_atual().is_empty(), "o convidado recebeu trajetos")
	verificar_igual(_cameras[CONVIDADO].trajeto_atual(), _cameras[1].trajeto_atual(), "mesmo trajeto")
	verificar(diferencas.max() < 10.0, "maior diferença entre as telas: %s px" % diferencas.max())


func teste_quem_entra_no_meio_ve_a_camera_certa() -> void:
	_ligar_cameras(4, 2, 0.0)
	_andar_com_camera(20 * 60)
	# A entrada: um convidado sem nada, e o anfitrião manda onde a câmera está.
	_cameras[CONVIDADO] = _nova_camera()
	_partidas[CONVIDADO].evento_recebido.connect(_cameras[CONVIDADO].receber)
	_enviar_trajeto(_cameras[1].trajeto_atual())
	_andar_com_camera(10)
	verificar_igual(_cameras[CONVIDADO].trajeto_atual(), _cameras[1].trajeto_atual(), "mesmo trajeto")


func teste_convidado_nao_manda_na_camera() -> void:
	_ligar_cameras(0, 0, 0.0)
	_partidas[1].evento_recebido.connect(_cameras[1].receber)
	var antes: Array = _cameras[1].trajeto_atual()
	_partidas[1].receber(CONVIDADO, [Partida.Mensagem.EVENTO, [12, 13, 0.0, 1.0]])
	verificar_igual(_cameras[1].trajeto_atual(), antes, "o anfitrião ignora")
	_partidas[CONVIDADO].receber(77, [Partida.Mensagem.EVENTO, [12, 13, 0.0, 1.0]])
	verificar_igual(_cameras[CONVIDADO].trajeto_atual(), [], "só vale o que vem do anfitrião")


func teste_trajetos_invalidos_sao_ignorados() -> void:
	var camera: Camera = _nova_camera()
	for invalido: Array in [[], [12, 13, 0.0], [12, 19, 0.0, 1.0], [12, 13, 0.0, 0.0], [12, 13, NAN, 1.0], ["12", 13, 0.0, 1.0]]:
		camera.receber(invalido)
		verificar_igual(camera.trajeto_atual(), [], "ignora %s" % [invalido])


func _nova_camera() -> Camera:
	return Camera.new(_predio.quadros, Ajustes.QUADRO_DA_CAMERA, Estudio.MARCA_INICIAL_DA_CAMERA)


func _dirigir(camera: Camera, semente: int) -> void:
	camera.dirigir(semente, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
			Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
	camera.cortar(0.0, 12, Estudio.marcas_do_estudio(1))


func _ligar_cameras(atraso: int, variacao: int, perda: float) -> void:
	_ligar(atraso, variacao, perda)
	for id: int in _partidas:
		_cameras[id] = _nova_camera()
	_dirigir(_cameras[1], 7)
	_cameras[1].trajeto_decidido.connect(_enviar_trajeto)
	_partidas[CONVIDADO].evento_recebido.connect(_cameras[CONVIDADO].receber)


func _enviar_trajeto(trajeto: Array) -> void:
	_partidas[1].enviar_evento(Partida.TODOS, trajeto)


## Devolve, a cada passo, a distância entre a câmera de uma tela e a da outra.
func _andar_com_camera(passos: int) -> Array[float]:
	var diferencas: Array[float] = []
	for i: int in passos:
		_andar(1, true)
		_cameras[1].passo(_partidas[1].tempo())
		diferencas.append(_centro(1).distance_to(_centro(CONVIDADO)))
	return diferencas


func _centro(id: int) -> Vector2:
	return _cameras[id].quadro(_partidas[id].tempo()).get_center()


func teste_corte_muda_de_estudio_na_hora() -> void:
	var camera: Camera = _nova_camera()
	_dirigir(camera, 7)
	for i: int in 20 * 60:
		camera.passo(i * Partida.PASSO)
	camera.cortar(20.0, 22, Estudio.marcas_do_estudio(2))
	verificar_igual(camera.marca_parada(20.0), 22, "parada na marca do meio")
	verificar_igual(camera.quadro(20.0).get_center(), _predio.quadros[22], "sem deslizar pelo mapa")
	var minimo: float = INF
	for i: int in 60 * 60:
		camera.passo(20.0 + i * Partida.PASSO)
		minimo = minf(minimo, camera.quadro(20.0 + i * Partida.PASSO).position.x)
	verificar(camera.trajeto_atual()[0] != camera.trajeto_atual()[1], "volta a passear")
	verificar(minimo > _predio.palcos[2].position.x - 10.0, "sem sair do estúdio 2")
