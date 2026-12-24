extends "res://testes/caso_com_turno.gd"

const FASE: int = 4


func teste_cada_mapa_cabe_na_sala() -> void:
	for mapa: String in Estudio.Layout.mapas():
		var predio: Estudio = Estudio.new(mapa)
		verificar_igual(predio.marcas.size(), predio.estudios.size() * 3, "%s: três marcas por estúdio" % mapa)
		for marca: int in predio.marcas:
			verificar(predio.palcos[Estudio.estudio_da_marca(marca)].has_point(predio.marcas[marca]), "marca no palco")
		for area: Rect2 in predio.palcos.values() + [predio.deposito, predio.oficina, predio.camarim]:
			if not area.has_area():
				# Sem oficina ou camarim, no chefão.
				continue
			verificar(predio.chao.encloses(area), "%s: área dentro da sala" % mapa)
		for lugar: Vector2 in predio.pontos_de_entrada:
			verificar(predio.chao.has_point(lugar), "%s: entrada na sala" % mapa)
			for parede: Rect2 in predio.paredes:
				verificar(not parede.grow(5.0).has_point(lugar), "%s: entrada fora da parede" % mapa)
			for quadro: Vector2 in predio.quadros.values():
				var visto: Rect2 = Rect2(quadro - Ajustes.QUADRO_DA_CAMERA / 2.0, Ajustes.QUADRO_DA_CAMERA)
				verificar(not visto.intersects(Rect2(lugar + Ajustes.CORPO_DO_JOGADOR.position,
						Ajustes.CORPO_DO_JOGADOR.size)), "%s: entrada longe da câmera" % mapa)
	for fase: int in Fases.todas:
		var lugares: Dictionary[int, Vector2] = Fases.lugar_dos_objetos(fase)
		for id: int in lugares:
			for parede: Rect2 in Fases.mapa(fase).paredes:
				verificar(not parede.has_point(lugares[id]), "%s fora da parede" % Objetos.TODOS[id]["nome"])
			for outro: int in lugares:
				verificar(id == outro or lugares[id].distance_to(lugares[outro]) >= 20.0, "dá para escolher qual pegar")


## Seis blocos com rede ruim: o ao vivo passa pelos três, sempre na mesma ordem, nas duas telas.
func teste_ao_vivo_passa_pelos_tres() -> void:
	_na_fase()
	var visitados: Array[int] = []
	var fora: int = 0
	for i: int in PASSOS_DO_BLOCO * 6 - 60:
		_andar_com_turno(1)
		var turno: Turno = _turnos[CONVIDADO]
		if turno.bloco == 0:
			continue
		if visitados.size() < turno.bloco:
			visitados.append(turno.estudio_ao_vivo())
			var depois: int = turno.programa_depois_do_proximo()
			verificar_igual(depois != 0, turno.bloco <= 4, "há um terceiro no bloco %d" % turno.bloco)
			if depois != 0:
				verificar(depois not in [turno.programa, turno.proximo_programa], "os três são diferentes")
				verificar_igual(depois, _turnos[1]._blocos[turno.bloco + 1].programa, "é o que vem mesmo")
		var centro: Vector2 = turno._camera.quadro(_partidas[CONVIDADO].tempo()).get_center()
		if not Fases.mapa(FASE).palcos[turno.estudio_ao_vivo()].grow(10.0).has_point(centro):
			fora += 1
	verificar_igual(visitados.size(), 6, "seis blocos")
	verificar_igual(visitados.slice(0, 3), visitados.slice(3), "a mesma ordem de novo")
	for estudio: int in [1, 2, 3]:
		verificar(estudio in visitados, "passou pelo estúdio %d" % estudio)
	verificar(fora < 30, "a câmera do convidado acompanha (%d passos fora)" % fora)


func teste_o_diretor_so_recebe_dois_roteiros() -> void:
	_na_fase()
	_andar_com_turno(60)
	var diretor: Turno = _turnos[_turnos[1].diretor]
	verificar_igual(diretor.roteiro.size(), 6, "o que está no ar e o próximo")
	for marca: int in diretor.roteiro:
		verificar(Estudio.estudio_da_marca(marca) in [diretor.estudio_ao_vivo(), diretor.proximo_estudio()], "marca %d" % marca)


## A troca de prédio põe todo mundo nas entradas novas, igual nas duas telas, e a volta também.
func teste_trocar_de_predio_leva_os_jogadores() -> void:
	_ligar_turnos(9, 2, 0.02)
	_turnos[1]._pedidos.clear()
	for id: int in _turnos:
		_turnos[id].escolha_mudou.connect(func() -> void:
			var predio: Estudio = Fases.mapa(_turnos[id].escolha)
			_mundos[id].paredes = predio.paredes
			if id == 1:
				_mundos[1].mudar_entradas(predio.pontos_de_entrada))
	_andar_com_turno(30)
	for fase: int in [FASE, 1]:
		_mundos[1].posicoes[CONVIDADO] = Vector2(480, 350)
		_andar_com_turno(30)
		_turnos[1].escolher_fase(fase)
		_andar_com_turno(60)
		verificar_igual(_mundos[CONVIDADO].posicoes, _mundos[1].posicoes, "as duas telas iguais")
		for id: int in _mundos[1].posicoes:
			verificar(_mundos[1].posicoes[id] in Fases.mapa(fase).pontos_de_entrada, "em uma entrada")
		verificar_igual(_turnos[CONVIDADO]._camera.quadro(0.0).get_center(), Fases.mapa(fase).quadros[12], "a câmera também")


func _na_fase() -> void:
	_ligar_turnos(9, 2, 0.02)
	_turnos[1]._pedidos.clear()
	_andar_com_turno(30)
	_turnos[1].escolher_fase(FASE)
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, FASE])
		_mundos[id].encaixes = Fases.mapa(FASE).marcas
	_andar_com_turno(5)
