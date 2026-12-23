extends "res://testes/caso_com_turno.gd"
## Os dois caminhões: as rampas recolhem, e o de baixo se afasta com tudo o que está nele, só no desenho.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Mapa: GDScript = preload("res://visual/mapa.gd")
const FASE: int = 7
const PEQUENO: int = 5
const GRANDE: int = 10
const PASSO: float = 1.0 / 60.0
const RAMPAS: Array[float] = [388.0, 480.0]
const NA_RAMPA: Vector2 = Vector2(388, 280)

var _estrada: Estudio = Estudio.new("estrada")


func teste_so_se_cruza_pelas_rampas() -> void:
	var mundo: Mundo = _caminhoes()
	for x: float in RAMPAS:
		verificar(_descer(mundo, x) > 299.0, "pela rampa em %d" % x)
	for x: float in [100.0, 330.0, 445.0, 600.0, 780.0]:
		verificar(_descer(mundo, x) < 253.5, "sem rampa em %d" % x)
	mundo.passagens[0].mudar(Passagem.Estado.AVISANDO, 3.0)
	verificar(_descer(mundo, RAMPAS[0]) > 299.0, "no aviso ainda dá")
	mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 8.0)
	for x: float in RAMPAS:
		verificar(_descer(mundo, x) < 253.5, "recolhida, ninguém cruza")


func teste_quem_fica_na_rampa_volta_ao_caminhao_sem_o_objeto() -> void:
	for y: float in [262.0, 292.0]:
		var mundo: Mundo = _caminhoes()
		mundo.posicoes[1] = Vector2(388, y)
		mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
		mundo.objetos[PEQUENO].dono = 1
		mundo.passagens[0].mudar(Passagem.Estado.FECHADA, 8.0)
		for i: int in 65:
			mundo.passo(PASSO, { 1: [Vector2.ZERO] } as Dictionary[int, Array])
		var onde: float = mundo.posicoes[1].y
		verificar(onde < 253.0 if y < 276.0 else onde > 299.0, "no caminhão mais próximo (%.0f)" % onde)
		verificar(mundo.objetos[PEQUENO].guardado, "o objeto caiu na estrada")
		verificar(not mundo.viajando(1), "e a pessoa já pode agir")


func teste_nada_grande_fica_nas_rampas() -> void:
	var mundo: Mundo = _caminhoes()
	mundo.adicionar_objeto(GRANDE, NA_RAMPA, true)
	mundo.objetos[GRANDE].dono = 1
	for x: float in RAMPAS:
		mundo.posicoes[1] = Vector2(x, 280)
		mundo.soltar(1, GRANDE)
		verificar_igual(mundo.objetos[GRANDE].dono, 1, "continua na mão em %d" % x)


func teste_o_caminhao_anda_so_no_desenho() -> void:
	var mapa: Mapa = Mapa.new()
	mapa.montar(_estrada)
	var passagens: Array[Passagem] = _estrada.novas_passagens()
	var em_cima: Vector2 = _estrada.marcas[Estudio.id_da_marca(1, 2)]
	var embaixo: Vector2 = _estrada.marcas[Estudio.id_da_marca(2, 2)]
	mapa.mostrar_passagens(passagens, 0.0)
	verificar_igual(mapa.na_tela(embaixo), embaixo, "com as rampas, no lugar")
	passagens[0].mudar(Passagem.Estado.FECHADA, 108.0)
	for caso: Array in [[100.0, 0.0], [102.0, -34.0], [106.9, -34.0], [108.0, 0.0]]:
		mapa.mostrar_passagens(passagens, caso[0])
		verificar_igual(mapa.na_tela(embaixo), embaixo + Vector2(caso[1], 0), "aos %.1f s" % caso[0])
		verificar_igual(mapa.na_tela(em_cima), em_cima, "o de cima não anda")
		verificar_igual(mapa.estudios[2].position, _estrada.estudios[2] + Vector2(caso[1], 0), "o estúdio vai junto")
		verificar_igual(mapa.estudios[1].position, _estrada.estudios[1], "e o outro fica")
	mapa.mostrar_passagens(passagens, 104.0)
	mapa.montar(Estudio.new("metro"))
	verificar_igual(mapa.na_tela(embaixo), embaixo, "em outro mapa, nada anda")
	mapa.free()


func teste_ninguem_sai_da_tela_com_o_caminhao() -> void:
	var mundo: Mundo = _caminhoes()
	mundo.paredes = _estrada.paredes
	mundo.posicoes[1] = Vector2(100, 430)
	for i: int in 120:
		mundo.mover_a(150.0, 1, Vector2.LEFT, PASSO)
	var na_tela: float = mundo.posicoes[1].x + Ajustes.CORPO_DO_JOGADOR.position.x + _estrada.desafio["desliza"]["x"]
	verificar(na_tela >= 0.0 and na_tela < 20.0, "o corpo inteiro aparece (%.0f)" % na_tela)
	for area: Rect2 in [_estrada.deposito, _estrada.camarim, _estrada.oficina]:
		verificar(not area.intersects(Rect2(0, 253, 960, 46)), "estação fora da estrada")
		verificar(_estrada.chao.encloses(area), "%s dentro dos caminhões" % area)
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = Ajustes.VELOCIDADE_DO_ARREMESSO
	mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
	mundo.objetos[PEQUENO].dono = 1
	mundo.arremessar(1, PEQUENO, Vector2(-200, 0))
	for i: int in 60:
		mundo.passo(PASSO, {} as Dictionary[int, Array])
	verificar_igual(mundo.objetos[PEQUENO].posicao, Vector2(50, 430), "o que se arremessa para lá fica à vista")
	var em_cima: int = 0
	for lugar: Vector2 in _estrada.pontos_de_entrada:
		em_cima += int(lugar.y < 253.0)
		verificar(_estrada.chao.has_point(lugar), "%s no caminhão" % lugar)
	verificar_igual(em_cima, 2, "metade da equipe em cada um")


func _descer(mundo: Mundo, x: float) -> float:
	mundo.posicoes[1] = Vector2(x, 240)
	for i: int in 60:
		mundo.mover_a(150.0, 1, Vector2.DOWN, PASSO)
	return mundo.posicoes[1].y


func _caminhoes() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.limitar(_estrada.chao)
	mundo.aguas = _estrada.aguas
	mundo.passagens = _estrada.novas_passagens()
	mundo.velocidade_da_corrente = _estrada.velocidade_da_corrente()
	return mundo
