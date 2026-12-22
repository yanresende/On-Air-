extends "res://testes/caso_de_teste.gd"
## Duas partidas ligadas por uma rede de mentira, com atraso, variação e perda.

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Partida: GDScript = preload("res://base/rede/partida.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")

const CONVIDADO: int = 2
const AREA: Rect2 = Rect2(0, 0, 1000, 600)
const VELOCIDADE: float = 300.0

var _sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
var _passo_atual: int = 0
var _correio: Array[Dictionary] = []
var _atraso: int = 0
var _variacao: int = 0
var _perda: float = 0.0
var _mundos: Dictionary[int, Mundo] = {}
var _partidas: Dictionary[int, Partida] = {}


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
	var mundo: Mundo = Mundo.new(VELOCIDADE, Ajustes.CHAO, Ajustes.PONTOS_DE_ENTRADA)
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
	for i: int in range(1, 121):
		_partidas[1].receber(CONVIDADO, [Partida.Mensagem.DIRECOES, i * direcoes.size(), direcoes])
		_partidas[1].passo(Vector2.ZERO)
	var normal: float = VELOCIDADE * Partida.PASSO * 120
	verificar(_mundos[1].posicoes[CONVIDADO].x < normal * 1.2,
			"andou %s; o normal é %s" % [_mundos[1].posicoes[CONVIDADO].x, normal])


func teste_mensagens_invalidas_sao_ignoradas() -> void:
	_ligar(0, 0, 0.0)
	var antes: Dictionary[int, Vector2] = _mundos[1].posicoes.duplicate()
	var direita: PackedVector2Array = [Vector2.RIGHT]
	var invalidas: Array[Array] = [
		[], ["x"], [Partida.Mensagem.DIRECOES], [Partida.Mensagem.DIRECOES, "1", direita],
		[Partida.Mensagem.DIRECOES, 1, [Vector2.RIGHT]], [Partida.Mensagem.DIRECOES, -5, direita],
		[Partida.Mensagem.ESTADO, 99, PackedInt32Array([1]), PackedInt64Array([1]), PackedVector2Array([Vector2.ONE])],
	]
	for mensagem: Array in invalidas:
		_partidas[1].receber(CONVIDADO, mensagem)
	_partidas[1].receber(77, [Partida.Mensagem.DIRECOES, 1, direita])
	_partidas[1].passo(Vector2.ZERO)
	verificar_igual(_mundos[1].posicoes, antes, "nada mudou no anfitrião")


func teste_quem_sai_some_das_duas_listas() -> void:
	_ligar(0, 0, 0.0)
	_andar(10, true)
	_partidas[1].atualizar_jogadores([1])
	verificar_igual(_partidas[1].posicoes_na_tela(1.0).keys(), [1], "só o anfitrião continua")


func _novo_mundo() -> Mundo:
	return Mundo.new(VELOCIDADE, AREA, [Vector2(300, 300), Vector2(700, 300)] as Array[Vector2])


## Atraso e variação em passos, só de ida. Perda de 0 a 1.
func _ligar(atraso: int, variacao: int, perda: float) -> void:
	_sorteio.seed = 12345
	_atraso = atraso
	_variacao = variacao
	_perda = perda
	for id: int in [1, CONVIDADO]:
		_mundos[id] = _novo_mundo()
		_partidas[id] = Partida.new(id, _mundos[id], _postar.bind(id))
	_partidas[1].atualizar_jogadores([1, CONVIDADO])


func _postar(para: int, mensagem: Array, de: int) -> void:
	if _sorteio.randf() >= _perda:
		_correio.append({
			"quando": _passo_atual + _atraso + _sorteio.randi_range(0, _variacao),
			"de": de, "para": para, "mensagem": mensagem.duplicate(true),
		})


func _andar(passos: int, mexendo: bool) -> void:
	for i: int in passos:
		_passo_atual += 1
		var prontas: Array[Dictionary] = _correio.filter(
				func(carta: Dictionary) -> bool: return carta["quando"] <= _passo_atual)
		_correio = _correio.filter(
				func(carta: Dictionary) -> bool: return carta["quando"] > _passo_atual)
		for carta: Dictionary in prontas:
			_partidas[carta["para"]].receber(carta["de"], carta["mensagem"])
		for id: int in _partidas:
			# Muda de direção a cada 20 passos, diferente para cada jogador.
			var angulo: float = floorf(_passo_atual / 20.0) * (1.7 + id)
			_partidas[id].passo(Vector2.from_angle(angulo) if mexendo else Vector2.ZERO)
			_partidas[id].avancar_tela(Partida.PASSO)
