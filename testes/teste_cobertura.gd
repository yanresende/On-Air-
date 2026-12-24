extends "res://testes/caso_com_turno.gd"
## A Cobertura com ventania: rajadas que empurram para um lado sorteado e levam o solto pela borda.

const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Inclinacao: GDScript = preload("res://base/sim/inclinacao.gd")
const FASE: int = 19
const PEQUENO: int = 5
const PASSO: float = 1.0 / 60.0
const PERTO_DA_BORDA: Vector2 = Vector2(860, 330)

var _cobertura: Estudio = Estudio.new("cobertura")


func teste_as_rajadas_seguem_a_lista_de_lados() -> void:
	verificar_igual(Fases.todas[FASE]["mapa"], "cobertura", "a fase 19 é na cobertura")
	var vento: Inclinacao = _vento(_cobertura.novas_passagens())
	verificar(vento.cai_pela_borda, "o que voa cai do prédio")
	var lados: Array[float] = []
	for volta: int in 8:
		vento.voltas = volta
		lados.append(vento.lado())
	verificar_igual(lados, [1.0, 1.0, -1.0, 1.0, -1.0, -1.0, 1.0, -1.0], "os lados vêm da lista")
	vento.voltas = 1
	verificar(not vento.virada(), "dois para a direita seguidos usam o mesmo aviso")
	vento.voltas = 2
	verificar(vento.virada(), "para a esquerda, o outro aviso")
	verificar(not _vento(Estudio.new("navio").novas_passagens()).cai_pela_borda, "no navio, para na amurada")


func teste_o_vento_leva_o_solto_pela_borda_e_ele_cai() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar_objeto(PEQUENO, PERTO_DA_BORDA)
	_vento(mundo.passagens).mudar(Passagem.Estado.FECHADA, 60.0, 0)
	for i: int in roundi(2.0 / PASSO):
		mundo.acompanhar_passagens(i * PASSO)
		mundo.passo(PASSO, {} as Dictionary[int, Array])
	verificar(mundo.objetos[PEQUENO].guardado, "passou da borda e caiu")
	var caidos: Array[Array] = mundo.recolher_caidos()
	verificar_igual(caidos.size(), 1, "e o turno sabe, para devolver ao depósito")


func teste_na_mao_nada_voa() -> void:
	var mundo: Mundo = _sala()
	mundo.adicionar_objeto(PEQUENO, mundo.posicoes[1])
	mundo.pegar(1, PEQUENO)
	_vento(mundo.passagens).mudar(Passagem.Estado.FECHADA, 60.0, 0)
	for i: int in roundi(2.0 / PASSO):
		mundo.acompanhar_passagens(i * PASSO)
		mundo.passo(PASSO, {} as Dictionary[int, Array])
	verificar_igual(mundo.objeto_na_mao(1), PEQUENO, "continua na mão")
	verificar(not mundo.objetos[PEQUENO].guardado, "não caiu")
	verificar(_cobertura.chao.has_point(mundo.posicoes[1]), "quem anda não cai do prédio")


func _sala() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.adicionar(1)
	mundo.posicoes[1] = Vector2(880, 400)
	mundo.limitar(_cobertura.chao)
	mundo.paredes = []
	mundo.aguas = _cobertura.aguas
	mundo.decide_voos = true
	mundo.passagens = _cobertura.novas_passagens()
	return mundo


func _vento(passagens: Array) -> Inclinacao:
	return passagens.filter(func(passagem: Passagem) -> bool: return passagem is Inclinacao)[0]
