extends "res://testes/caso_de_teste.gd"
## A máquina de espresso do chefão: quando quebra, o aviso e o conserto como o da oficina.

const Quebra: GDScript = preload("res://tv/quebra.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DELTA: float = 1.0 / 60.0
const INICIO: float = 10.0
const FIM: float = 110.0


func teste_quebra_no_meio_do_ato_e_avisa_antes() -> void:
	for jogadores: int in range(1, 5):
		var regras: Dictionary = Chefao.quebra(jogadores)
		for semente: int in 50:
			var quebra: Quebra = _nova(regras, semente)
			var avisou: float = INF
			var quebrou: float = INF
			var tempo: float = INICIO
			while tempo < FIM:
				quebra.passo(tempo, DELTA, [] as Array[int])
				if quebra.estado == Quebra.Estado.AVISANDO:
					avisou = minf(avisou, tempo)
				if quebra.estado == Quebra.Estado.QUEBRADA:
					quebrou = minf(quebrou, tempo)
				tempo += DELTA
			if avisou == INF:
				continue
			verificar(avisou >= INICIO + float(regras["nunca_nos_primeiros"]) - DELTA, "nunca nos primeiros segundos")
			verificar(avisou - INICIO >= float(regras["a_cada"][0]) - DELTA, "nem antes do mínimo")
			verificar(absf(quebrou - avisou - float(regras["aviso"])) < 2.0 * DELTA, "avisa %.1f s antes" % (quebrou - avisou))
			verificar(quebrou <= FIM - float(regras["nunca_nos_ultimos"]), "nunca nos últimos segundos")
	verificar_igual(_quando_quebra(Chefao.quebra(2), 3), _quando_quebra(Chefao.quebra(2), 3), "a mesma semente, a mesma hora")


func teste_conserto_como_o_da_oficina() -> void:
	var quebra: Quebra = _quebrada()
	var zona: Vector2 = Ajustes.ZONA_DO_CONSERTO * Ajustes.SEGUNDOS_DO_CONSERTO
	# Soltar cedo demais não conserta, e ele tenta de novo.
	_segurar(quebra, zona.x * 0.5)
	verificar(not quebra.passo(100.0, DELTA, [] as Array[int]), "cedo demais")
	verificar_igual(quebra.estado, Quebra.Estado.QUEBRADA, "continua quebrada")
	# Passar da faixa faz a barra voltar ao começo.
	_segurar(quebra, zona.y + DELTA * 3.0)
	verificar(quebra.progresso(1) < zona.x / Ajustes.SEGUNDOS_DO_CONSERTO, "a barra voltou")
	verificar(not quebra.passo(100.0, DELTA, [] as Array[int]), "e soltar ali não vale")
	_segurar(quebra, (zona.x + zona.y) / 2.0)
	verificar(quebra.passo(100.0, DELTA, [] as Array[int]), "no verde, conserta")
	verificar_igual(quebra.estado, Quebra.Estado.FUNCIONANDO, "funcionando")


func _nova(regras: Dictionary, semente: int) -> Quebra:
	return Quebra.new(regras, INICIO, FIM, Ajustes.SEGUNDOS_DO_CONSERTO, Ajustes.ZONA_DO_CONSERTO, semente)


func _quando_quebra(regras: Dictionary, semente: int) -> float:
	var quebra: Quebra = _nova(regras, semente)
	var tempo: float = INICIO
	while tempo < FIM and quebra.estado == Quebra.Estado.FUNCIONANDO:
		quebra.passo(tempo, DELTA, [] as Array[int])
		tempo += DELTA
	return tempo


func _quebrada() -> Quebra:
	var quebra: Quebra = _nova(Chefao.quebra(2), 1)
	quebra.receber(Quebra.Estado.QUEBRADA, 50.0)
	return quebra


func _segurar(quebra: Quebra, segundos: float) -> void:
	for i: int in roundi(segundos / DELTA):
		quebra.passo(100.0, DELTA, [1] as Array[int])
