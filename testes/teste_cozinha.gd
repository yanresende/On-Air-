extends "res://testes/caso_com_turno.gd"
## A cozinha: cada marca recebe um móvel, e cada móvel, um objeto.

const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Cozinha: GDScript = preload("res://dados/cozinha.gd")
const EstudioDeTv: GDScript = preload("res://visual/estudio_de_tv.gd")
const COZINHA: int = 1
const FOGAO: int = 1
const BANCADA: int = 2
const PANELA: int = 201
const BOLO: int = 202
const MICROFONE: int = 5
const LONGE: Vector2 = Vector2(420, 300)


func teste_dados_da_cozinha() -> void:
	var programa: Dictionary = Programas.TODOS[COZINHA]
	for id: int in Objetos.TODOS:
		for qual: String in ["sprite", "icone", "com_objeto"]:
			if Objetos.TODOS[id].has(qual):
				verificar(ResourceLoader.exists(Objetos.TODOS[id][qual]), "%d: %s existe" % [id, qual])
	for marca: int in Estudio.MARCAS_DO_PALCO:
		verificar(Objetos.TODOS[programa["moveis"][marca]]["grande"], "o móvel é grande")
		verificar(Objetos.TODOS[programa["fixos"][marca]].has("em_cima"), "e o objeto vai em cima")
	for fase: int in Fases.todas:
		var encaixes: Dictionary[int, Vector2] = Fases.encaixes(fase)
		var suportes: Dictionary[int, int] = Fases.suportes(fase)
		verificar_igual(suportes.size(), 3 if Fases.estudio_de(fase, COZINHA) != 0 else 0, "fase %d: só na cozinha" % fase)
		for em_cima: int in suportes:
			verificar(encaixes[em_cima].distance_to(encaixes[suportes[em_cima]]) < Ajustes.RAIO_DO_ENCAIXE, "logo ali")
			verificar_igual(Fases.aceitos(fase)[em_cima].size(), 1, "só um objeto cabe")


func teste_o_movel_vem_antes_do_objeto() -> void:
	var mundo: Mundo = _novo_palco()
	_levar(mundo, PANELA, 1)
	verificar_igual(mundo.recusa(1), Mundo.Recusa.FALTA_O_SUPORTE, "falta o fogão")
	mundo.soltar(1, PANELA)
	verificar_igual(mundo.objetos[PANELA].dono, Mundo.NENHUM, "pode ficar no chão")
	verificar_igual(mundo.objeto_final(_marca(1)), Mundo.NENHUM, "mas não conta")
	mundo.objetos[PANELA].posicao = LONGE
	_levar(mundo, FOGAO, 1)
	verificar_igual(mundo.recusa(1), Mundo.Recusa.NENHUMA, "o fogão cabe")
	mundo.soltar(1, FOGAO)
	verificar_igual(mundo.objeto_no_encaixe(_marca(1)), FOGAO, "encaixou")
	verificar_igual(mundo.objeto_final(_marca(1)), Mundo.NENHUM, "ainda falta a panela")
	_levar(mundo, PANELA, 1)
	mundo.soltar(1, PANELA)
	verificar_igual(mundo.objeto_final(_marca(1)), PANELA, "completa")


func teste_objeto_errado_continua_na_mao() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.objetos[FOGAO].posicao = mundo.encaixes[_marca(1)]
	for errado: int in [BOLO, BANCADA, MICROFONE]:
		_levar(mundo, errado, 1)
		verificar_igual(mundo.recusa(1), Mundo.Recusa.ERRADO, "%d não cabe" % errado)
		mundo.soltar(1, errado)
		verificar_igual(mundo.objetos[errado].dono, 1, "%d continua na mão" % errado)
		mundo.posicoes[1] = LONGE
		mundo.soltar(1, errado)
		verificar_igual(mundo.objetos[errado].dono, Mundo.NENHUM, "longe, solta")
	# Quem cai da partida larga o que levava, mesmo ali.
	_levar(mundo, BOLO, 1)
	mundo.remover(1)
	verificar_igual(mundo.objetos[BOLO].dono, Mundo.NENHUM, "quem sai larga tudo")


func teste_movel_com_objeto_nao_sai_do_lugar() -> void:
	var mundo: Mundo = _novo_palco()
	mundo.objetos[FOGAO].posicao = mundo.encaixes[_marca(1)]
	mundo.objetos[PANELA].posicao = mundo.encaixes[Estudio.em_cima_da_marca(_marca(1))]
	mundo.posicoes[1] = mundo.encaixes[_marca(1)]
	mundo.pegar(1, FOGAO)
	verificar_igual(mundo.objetos[FOGAO].dono, Mundo.NENHUM, "com a panela, ninguém tira o fogão")
	verificar_igual(mundo.objeto_ao_alcance(1), PANELA, "a panela sai")
	mundo.pegar(1, PANELA)
	mundo.posicoes[1] = LONGE
	mundo.soltar(1, PANELA)
	mundo.posicoes[1] = mundo.encaixes[_marca(1)]
	mundo.pegar(1, FOGAO)
	verificar_igual(mundo.objetos[FOGAO].dono, 1, "sem ela, sim")


## O convidado monta com a rede ruim, e as duas telas concordam.
func teste_montar_pela_rede_e_o_que_a_audiencia_ve() -> void:
	_ligar_turnos(9, 2, 0.05)
	for mundo: Mundo in _mundos.values():
		_por_palco(mundo)
	_andar_com_turno(60)
	_vestir_certo()
	verificar_igual(_turnos[1].programa, COZINHA, "a fase 1 começa pela cozinha")
	var no_ar: int = _marca_ao_vivo()
	_andar_com_turno(30)
	verificar_igual(_turnos[1].situacao, Audiencia.Situacao.MARCA_VAZIA, "nada na marca")
	_convidado_leva(BANCADA, no_ar)
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_mundos[id].objeto_no_encaixe(no_ar), BANCADA, "bancada na tela de %d" % id)
		verificar_igual(_turnos[id].prontos_agora, 1, "o móvel é uma das 6 partes")
	_mesma_situacao(no_ar, Audiencia.Situacao.SO_O_MOVEL, "falta o objeto")
	_convidado_leva(PANELA, no_ar)
	for id: int in _mundos:
		verificar_igual(_mundos[id].objetos[PANELA].dono, CONVIDADO, "a panela não cabe na bancada, na tela de %d" % id)
		_mundos[id].objetos[PANELA].dono = Mundo.NENHUM
		_mundos[id].objetos[PANELA].posicao = LONGE
	_convidado_leva(BOLO, no_ar)
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_mundos[id].objeto_final(no_ar), BOLO, "bolo na tela de %d" % id)
		verificar_igual(_turnos[id].prontos_agora, 2, "móvel e objeto na tela de %d" % id)
	_mesma_situacao(no_ar, Audiencia.Situacao.OBJETO_CERTO, "a audiência sobe")


func teste_a_barra_tem_uma_parte_por_peca() -> void:
	verificar_igual(Programas.partes(COZINHA), 6, "móveis e objetos")
	verificar_igual(Programas.partes(2), 3, "os outros programas não mudam")
	verificar(ResourceLoader.exists(Cozinha.enfeite(0)), "o enfeite do tema existe")
	for quantos: int in [3, 6]:
		var fim: float = -1.0
		for i: int in quantos:
			var x: float = EstudioDeTv.lugar_do_bloco(i, quantos).x
			verificar(x > fim, "um bloco não cobre o outro")
			fim = x + EstudioDeTv.largura_do_bloco(quantos)
		verificar_igual(fim, 61.0, "a barra tem o mesmo tamanho com %d" % quantos)


func teste_moveis_que_ja_comecam_montados() -> void:
	var montados: Dictionary[int, int] = Fases.moveis_montados(1, 1)
	verificar_igual(montados.keys(), [BANCADA], "sozinho, na fase 1, a bancada já está lá")
	verificar(Fases.moveis_montados(1, 2).is_empty(), "com mais gente, não")
	verificar(Fases.moveis_montados(4, 1).is_empty(), "nem nas outras fases")


## Com a câmera parada na marca e ninguém no quadro.
func _mesma_situacao(marca: int, esperada: Audiencia.Situacao, texto: String) -> void:
	for mundo: Mundo in _mundos.values():
		mundo.posicoes[CONVIDADO] = LONGE
	for i: int in PASSOS_DO_BLOCO:
		if _turnos[1]._camera.marca_parada(_partidas[1].tempo()) == marca:
			break
		_turnos[1].fim = _partidas[1].tempo() + 30.0
		_andar_com_turno(1)
	_andar_com_turno(30)
	for id: int in _turnos:
		verificar_igual(_turnos[id].situacao, esperada, "%s, na tela de %d" % [texto, id])


func _marca(numero: int) -> int:
	return Estudio.id_da_marca(Fases.estudio_de(1, COZINHA), numero)


## O convidado chega à marca com o objeto na mão e aperta o botão.
func _convidado_leva(id_objeto: int, marca: int) -> void:
	for mundo: Mundo in _mundos.values():
		mundo.objetos[id_objeto].dono = CONVIDADO
		mundo.posicoes[CONVIDADO] = mundo.encaixes[marca]
	_andar_com_turno(10)
	_apertando.append(CONVIDADO)
	_andar_com_turno(40)


func _novo_palco() -> Mundo:
	var mundo: Mundo = _novo_mundo()
	mundo.posicoes = { 1: LONGE } as Dictionary[int, Vector2]
	_por_palco(mundo)
	return mundo


func _por_palco(mundo: Mundo) -> void:
	mundo.encaixes = Fases.encaixes(1)
	mundo.aceitos = Fases.aceitos(1)
	mundo.suportes = Fases.suportes(1)
	mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
	for id: int in Fases.objetos(1):
		mundo.adicionar_objeto(id, LONGE)


func _levar(mundo: Mundo, id_objeto: int, marca: int) -> void:
	mundo.objetos[id_objeto].dono = 1
	mundo.posicoes[1] = mundo.encaixes[_marca(marca)]
