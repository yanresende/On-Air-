extends "res://testes/caso_com_rede.gd"

const Estudio: GDScript = preload("res://dados/estudio.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const LEVE: int = 1
const Producao: GDScript = preload("res://dados/producao.gd")
const PESADO: int = 2
const PASSO_DA_BUSCA: float = 8.0
const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Portais: GDScript = preload("res://base/sim/portais.gd")
const MEIO: Vector2 = Vector2(500, 300)
const MARCA: Vector2 = Vector2(500, 120)

var _predio: Estudio = Estudio.new("mapa_2_estudios")


func teste_dados_batem_com_o_gdd() -> void:
	var grandes: Array[String] = []
	for id: int in Objetos.TODOS:
		if Objetos.TODOS[id]["grande"]:
			grandes.append(Objetos.TODOS[id]["nome"])
	var da_producao: int = Producao.itens().size() + Producao.copias().size() * (Producao.EXEMPLARES_PRONTOS - 1)
	verificar_igual(Objetos.TODOS.size() - Objetos.receitas().size() * 2 - da_producao, 37,
			"13 dos outros programas, 3 móveis e 3 objetos por tema da cozinha, os da cafeteria, a lanterna e o extintor")
	verificar_igual(grandes, ["Fogão", "Bancada da cozinha", "Geladeira", "Mesa do reino", "Trono", "Baú", "Balcão", "Sofá com mesa", "Mesa xadrez",
			"Bancada", "Gol", "Sofá", "Bateria"] as Array[String], "objetos grandes")
	verificar_igual(_predio.marcas.size(), 6, "três marcas por estúdio")
	for marca: int in _predio.marcas:
		verificar(_predio.palcos[Estudio.estudio_da_marca(marca)].has_point(_predio.marcas[marca]), "marca no palco")
	for area: Rect2 in [_predio.palcos[1], _predio.palcos[2], _predio.deposito, _predio.oficina, _predio.camarim]:
		verificar(_predio.chao.encloses(area), "área dentro da sala")


## As listras do sprite só fecham em certos tamanhos, e o depósito é o do desenho do Yan.
func teste_zonas_tem_o_tamanho_do_sprite() -> void:
	verificar_igual(_predio.deposito, Rect2(668, 144, 284, 152), "o de arte/partida/partida.json")
	for mapa: String in Estudio.Layout.mapas():
		var predio: Estudio = Estudio.new(mapa)
		for zona: Rect2 in [predio.deposito, predio.camarim, predio.oficina]:
			if not zona.has_area():
				# O mapa não tem esta estação: veja teste_todo_mapa_diz_onde_fica_cada_coisa.
				continue
			verificar(int(zona.size.x) % 12 == 8 and int(zona.size.y) % 12 == 8, "%s: %s em 12n + 8" % [mapa, zona])
			verificar_igual(zona, Rect2(zona.position.round(), zona.size.round()), "%s: em pixels inteiros" % mapa)
			for parede: Rect2 in predio.paredes + (predio.palcos.values() as Array[Rect2]):
				verificar(not parede.intersects(zona), "%s: fora dos estúdios" % mapa)


func teste_vagas_do_deposito_ficam_dentro_e_separadas() -> void:
	for fase: int in Fases.todas:
		var predio: Estudio = Fases.mapa(fase)
		var lugares: Dictionary[int, Vector2] = Fases.lugar_dos_objetos(fase)
		for id: int in lugares:
			var vaga: Rect2 = Estudio.vaga(id, lugares[id])
			verificar(predio.esta_na_fileira(lugares[id]), "%s em uma vaga" % Objetos.TODOS[id]["nome"])
			verificar(predio.deposito.grow(-4.0).encloses(vaga), "a vaga não encosta nas listras")
			for outro: int in lugares:
				verificar(id == outro or not vaga.intersects(Estudio.vaga(outro, lugares[outro])), "uma vaga para cada")
	verificar(not _predio.esta_na_fileira(_predio.deposito.position + Vector2(50, 40)), "o que alguém larga não ganha vaga")


func teste_objeto_grande_deixa_mais_lento() -> void:
	var mundo: Mundo = _preparar(_novo_mundo())
	mundo.posicoes = { 1: MEIO } as Dictionary[int, Vector2]
	mundo.pegar(1, LEVE)
	verificar_igual(mundo.velocidade_de(1), VELOCIDADE, "com objeto pequeno")
	mundo.soltar(1, LEVE)
	mundo.pegar(1, PESADO)
	verificar_igual(mundo.velocidade_de(1), VELOCIDADE * 0.5, "com objeto grande")
	mundo.soltar(1, PESADO)
	verificar_igual(mundo.velocidade_de(1), VELOCIDADE, "depois de soltar")


func teste_soltar_perto_da_marca_encaixa() -> void:
	var mundo: Mundo = _preparar(_novo_mundo())
	mundo.posicoes = { 1: MEIO, 2: MEIO } as Dictionary[int, Vector2]
	mundo.pegar(1, LEVE)
	mundo.pegar(2, PESADO)
	mundo.posicoes[1] = MARCA + Vector2(81, 0)
	mundo.soltar(1, LEVE)
	verificar_igual(mundo.objetos[LEVE].posicao, MARCA + Vector2(81, 0), "longe da marca não encaixa")
	mundo.posicoes[1] = MARCA + Vector2(60, 0)
	mundo.pegar(1, LEVE)
	mundo.soltar(1, LEVE)
	verificar_igual(mundo.objeto_no_encaixe(1), LEVE, "perto encaixa")

	mundo.posicoes[2] = MARCA + Vector2(-30, 0)
	mundo.soltar(2, PESADO)
	verificar_igual(mundo.objetos[PESADO].posicao, MARCA + Vector2(-30, 0), "marca ocupada não recebe outro")
	mundo.pegar(1, LEVE)
	verificar_igual(mundo.objeto_no_encaixe(1), Mundo.NENHUM, "pegar libera a marca")


func teste_encaixe_aparece_na_hora_e_bate_nos_dois_lados() -> void:
	_ligar_estudio(9, 2, 0.05)
	_mundos[1].posicoes[CONVIDADO] = MARCA + Vector2(50, 40)
	_mundos[1].objetos[LEVE].posicao = MARCA + Vector2(50, 40)
	_mundos[CONVIDADO].objetos[LEVE].posicao = MARCA + Vector2(50, 40)
	_andar(60, false)
	_apertando = [CONVIDADO]
	_andar(30, false)
	_apertando = [CONVIDADO]
	_andar(1, false)
	verificar_igual(_mundos[CONVIDADO].objeto_no_encaixe(1), LEVE, "encaixa na hora na tela do convidado")
	_andar(60, false)
	verificar_igual(_mundos[1].objeto_no_encaixe(1), LEVE, "e no anfitrião")


## Pegar ou soltar algo pesado muda a velocidade no meio dos passos ainda sem resposta.
func teste_pegar_pesado_andando_nao_da_tranco() -> void:
	_ligar_estudio(9, 3, 0.05)
	for mundo: Mundo in _mundos.values():
		mundo.objetos.erase(LEVE)
	var limite: float = VELOCIDADE * Partida.PASSO + 0.01
	var maior: float = 0.0
	var pegou: int = 0
	for i: int in 1200:
		# Vai e volta sobre o objeto, que muda de lugar a cada vez.
		if i % 45 == 0:
			_apertando = [CONVIDADO]
		var antes: Vector2 = _mundos[CONVIDADO].posicoes[CONVIDADO]
		var tinha: bool = _mundos[CONVIDADO].objeto_na_mao(CONVIDADO) != Mundo.NENHUM
		_andar(1, true)
		if not tinha and _mundos[CONVIDADO].objeto_na_mao(CONVIDADO) != Mundo.NENHUM:
			pegou += 1
		maior = maxf(maior, antes.distance_to(_mundos[CONVIDADO].posicoes[CONVIDADO]))
	verificar(pegou >= 5, "pegou o objeto várias vezes (%d)" % pegou)
	verificar(maior <= limite, "maior passo do convidado: %s (limite %s)" % [maior, limite])
	_andar(90, false)
	verificar_igual(_mundos[CONVIDADO].posicoes, _mundos[1].posicoes, "mesmas posições no fim")


## Um jogador sozinho leva qualquer objeto a qualquer marca do estúdio dele em poucos segundos.
func teste_caminho_do_deposito_nao_e_longo() -> void:
	for fase: int in Fases.todas:
		var lugares: Dictionary[int, Vector2] = Fases.lugar_dos_objetos(fase)
		var programas: Dictionary[int, Dictionary] = Fases.programas(fase)
		for programa: int in programas:
			for id: int in programas[programa]["objetos"]:
				var velocidade: float = Ajustes.VELOCIDADE_DO_JOGADOR
				if Objetos.TODOS[id]["grande"]:
					velocidade *= Ajustes.VELOCIDADE_COM_OBJETO_GRANDE
				if not lugares.has(id):
					continue
				for marca: int in Estudio.marcas_do_estudio(Fases.estudio_de(fase, programa)):
					var segundos: float = lugares[id].distance_to(Fases.mapa(fase).marcas[marca]) / velocidade
					verificar(segundos < 7.0, "%s até a marca em %.1f s" % [Objetos.TODOS[id]["nome"], segundos])


func _direcao(_id: int) -> Vector2:
	return Vector2.RIGHT if (_passo_atual / 40) % 2 == 0 else Vector2.LEFT


func _preparar(mundo: Mundo) -> Mundo:
	mundo.fator_com_objeto_grande = 0.5
	mundo.encaixes = { 1: MARCA } as Dictionary[int, Vector2]
	mundo.raio_do_encaixe = 80.0
	mundo.adicionar_objeto(LEVE, MEIO)
	mundo.adicionar_objeto(PESADO, MEIO, true)
	return mundo


func _ligar_estudio(atraso: int, variacao: int, perda: float) -> void:
	_ligar(atraso, variacao, perda)
	for mundo: Mundo in _mundos.values():
		_preparar(mundo)
	_mundos[1].posicoes[CONVIDADO] = MEIO
	_andar(60, false)


## Tudo que o mapa tem vem dos arquivos, e nenhum esquece um campo que o jogo lê.
func teste_todo_mapa_diz_onde_fica_cada_coisa() -> void:
	for mapa: String in Estudio.Layout.mapas():
		var dados: Dictionary = Estudio.Layout.da_fase(mapa)
		var predio: Estudio = Estudio.new(mapa)
		verificar(dados["painel"] in ["topo_centro", "canto_esquerdo"], "%s: lugar do painel" % mapa)
		verificar(predio.fileiras.size() > 0, "%s: fileiras" % mapa)
		verificar_igual(predio.pontos_de_entrada.size(), 4, "%s: entradas" % mapa)
		for ponto: Vector2 in predio.pontos_de_entrada:
			verificar(predio.chao.has_point(ponto) and not predio.paredes.any(func(parede: Rect2) -> bool: return parede.has_point(ponto))
					and not predio.aguas.any(func(agua: Rect2) -> bool: return agua.has_point(ponto)), "%s: entrada em chão livre" % mapa)
		# O chefão da cafeteria, na versão de teste, não tem camarim, oficina nem mesa.
		var de_chefao: bool = Fases.todas.values().any(func(fase: Dictionary) -> bool: return fase.get("chefao", false) and fase["mapa"] == mapa)
		verificar(predio.deposito.has_area(), "%s: depósito" % mapa)
		for zona: Rect2 in [predio.camarim, predio.oficina, predio.mesa]:
			verificar(zona.has_area() or de_chefao, "%s: zona" % mapa)


## A pé, com as passagens abertas, dá para sair da entrada e chegar a tudo que se usa. O que o botão
## alcança não precisa ser pisado.
func teste_da_para_chegar_a_tudo() -> void:
	for fase: int in Fases.todas:
		var predio: Estudio = Fases.mapa(fase)
		var mundo: Mundo = _novo_mundo()
		mundo.limitar(predio.chao)
		mundo.paredes = predio.paredes
		mundo.aguas = predio.aguas
		mundo.jangadas = predio.jangadas
		mundo.passagens = predio.novas_passagens()
		mundo.moveis = Fases.moveis(fase)
		mundo.volta_dos_balcoes = predio.volta_dos_balcoes
		for partida: Vector2 in predio.pontos_de_entrada:
			var vistos: Dictionary[Vector2i, bool] = { Vector2i(partida / PASSO_DA_BUSCA): true }
			var fila: Array[Vector2i] = [Vector2i(partida / PASSO_DA_BUSCA)]
			while not fila.is_empty():
				var aqui: Vector2i = fila.pop_back()
				var vizinhos: Array[Vector2i] = []
				for lado: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
					vizinhos.append(aqui + lado)
				# Um portal leva a qualquer par que ele tenha em alguma volta.
				for passagem: Passagem in mundo.passagens:
					if passagem is Portais and passagem.portal_em(Vector2(aqui) * PASSO_DA_BUSCA) != -1:
						var portal: int = passagem.portal_em(Vector2(aqui) * PASSO_DA_BUSCA)
						for volta: int in passagem.combinacoes.size():
							passagem.voltas = volta
							vizinhos.append(Vector2i(passagem.saida(portal, Vector2(aqui) * PASSO_DA_BUSCA) / PASSO_DA_BUSCA))
						passagem.voltas = 0
				for ali: Vector2i in vizinhos:
					if not vistos.has(ali) and predio.chao.has_point(Vector2(ali) * PASSO_DA_BUSCA) and mundo._livre(Vector2(ali) * PASSO_DA_BUSCA):
						vistos[ali] = true
						fila.append(ali)
			var alvos: Dictionary[String, Vector2] = { "depósito": predio.deposito.get_center() }
			var zonas: Dictionary[String, Rect2] = { "camarim": predio.camarim, "oficina": predio.oficina, "mesa": predio.mesa }
			for nome: String in zonas:
				# O chefão não tem estas: teste_todo_mapa_diz_onde_fica_cada_coisa confere que só ele.
				if zonas[nome].has_area() or not Fases.chefao(fase):
					alvos[nome] = zonas[nome].get_center()
			for marca: int in predio.marcas:
				alvos["marca %d" % marca] = predio.marcas[marca]
			var producao: RefCounted = Fases.producao(fase, false)
			if producao != null:
				for posto: int in producao.postos:
					alvos["posto %d" % posto] = producao.postos[posto].lugar
			for nome: String in alvos:
				verificar(vistos.keys().any(func(casa: Vector2i) -> bool: return (Vector2(casa) * PASSO_DA_BUSCA).distance_to(alvos[nome]) <= Ajustes.ALCANCE),
						"fase %d: %s a partir de %s" % [fase, nome, partida])
