extends "res://testes/caso_com_enet.gd"

const RedeRuim: GDScript = preload("res://base/rede/rede_ruim.gd")


func teste_mensagem_espera_metade_do_atraso_e_chega_em_ordem() -> void:
	var rede: RedeRuim = RedeRuim.new(150.0, 0.0, 1)
	var chegaram: Array[int] = []
	for i: int in 3:
		rede.atrasar(func() -> void: chegaram.append(i), i == 1)
	rede.avancar(0.074)
	verificar_igual(chegaram, [] as Array[int], "antes de 75 ms não chega nada")
	rede.avancar(0.002)
	verificar_igual(chegaram, [0, 1, 2] as Array[int], "chegam todas, em ordem")


func teste_perda_so_atinge_as_nao_confiaveis() -> void:
	var rede: RedeRuim = RedeRuim.new(0.0, 2.0, 1)
	var chegaram: Dictionary[bool, int] = { true: 0, false: 0 }
	for confiavel: bool in [true, false]:
		for i: int in 10000:
			rede.atrasar(func() -> void: chegaram[confiavel] += 1, confiavel)
	rede.avancar(0.01)
	verificar_igual(chegaram[true], 10000, "confiáveis chegam todas")
	var perdidas: int = 10000 - chegaram[false]
	verificar(perdidas > 150 and perdidas < 250, "perto de 2%% de perda (perdidas: %d)" % perdidas)


## A rede ruim ligada só no convidado atrasa a ida e a volta.
func teste_atraso_em_conexao_de_verdade() -> void:
	var anfitriao: SalaDeRede = _nova()
	var convidado: SalaDeRede = _nova()
	convidado.simular_rede_ruim(200.0, 0.0, 1)
	anfitriao.mensagem_recebida.connect(
			func(de: int, mensagem: Array) -> void: anfitriao.enviar(de, mensagem, true))
	var respostas: Array[Array] = []
	convidado.mensagem_recebida.connect(
			func(_de: int, mensagem: Array) -> void: respostas.append(mensagem))
	anfitriao.criar(PORTA)
	convidado.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return convidado.jogadores().size() == 2 and anfitriao.jogadores().size() == 2)

	var inicio: int = Time.get_ticks_msec()
	var antes: Array[int] = [inicio]
	convidado.enviar(1, ["oi"], true)
	_esperar(func() -> bool:
		var agora: int = Time.get_ticks_msec()
		convidado.atualizar((agora - antes[0]) / 1000.0)
		antes[0] = agora
		return not respostas.is_empty())
	var demora: int = Time.get_ticks_msec() - inicio
	verificar_igual(respostas, [["oi"]] as Array[Array], "a resposta chega inteira")
	verificar(demora >= 195 and demora < 300, "ida e volta perto de 200 ms (levou %d)" % demora)
	_fechar([convidado, anfitriao])
	# Quebra o ciclo entre a sala e a função que a usa.
	for ligacao: Dictionary in anfitriao.mensagem_recebida.get_connections():
		anfitriao.mensagem_recebida.disconnect(ligacao["callable"])
