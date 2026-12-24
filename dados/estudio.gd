extends RefCounted
## O prédio de um mapa, montado a partir do que layout.gd lê. Mudar um estúdio ou um móvel de lugar
## nos arquivos muda também onde ele funciona. Tudo em pixels de uma tela de 960 x 540.

const Layout: GDScript = preload("res://dados/layout.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Esteira: GDScript = preload("res://base/sim/esteira.gd")
const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Disco: GDScript = preload("res://base/sim/disco.gd")
const Gelo: GDScript = preload("res://base/sim/gelo.gd")
const Inclinacao: GDScript = preload("res://base/sim/inclinacao.gd")
const Transito: GDScript = preload("res://base/sim/transito.gd")
const Portais: GDScript = preload("res://base/sim/portais.gd")
const Lancador: GDScript = preload("res://base/sim/lancador.gd")
const Fogo: GDScript = preload("res://base/sim/fogo.gd")
## O tamanho de um portal; a posição é o canto de cima à esquerda.
const TAMANHO_DO_PORTAL: Vector2 = Vector2(40, 48)
## Os números pintados no chão de cada palco. Na partida, cada marca tem um id próprio, com o
## número do estúdio na frente: 23 é a marca 3 do estúdio 2.
const MARCAS_DO_PALCO: Array[int] = [1, 2, 3]
const MARCA_DO_MEIO: int = 2
## O encaixe em cima do móvel da marca 23 é o 123.
const EM_CIMA: int = 100
## Onde a câmera fica antes da primeira partida.
const MARCA_INICIAL_DA_CAMERA: int = 12

## Lugares em que o botão de usar funciona.
const USO_PALCO_1: int = 1
const USO_CAMARIM: int = 2
const USO_OFICINA: int = 3
const USO_PALCO_2: int = 4
const USO_PALCO_3: int = 5
const USO_MESA: int = 8
## O primeiro tanque de lavar. Os outros vêm em seguida.
const USO_TANQUE: int = 20
## O chão na frente de um tanque, a partir da base dele.
const FRENTE_DO_TANQUE: Rect2 = Rect2(-28, -12, 56, 46)
## Nestes, dá para usar carregando algo.
const USOS_DE_MAO_CHEIA: Array[int] = [USO_MESA]
## Número do estúdio -> área de atuar no palco dele.
const USOS_DO_PALCO: Dictionary[int, int] = { 1: USO_PALCO_1, 2: USO_PALCO_2, 3: USO_PALCO_3 }
const NOMES_DAS_AREAS: Dictionary[int, String] = { USO_PALCO_1: "Estúdio 1", USO_PALCO_2: "Estúdio 2",
		USO_PALCO_3: "Estúdio 3", USO_CAMARIM: "Camarim", USO_OFICINA: "Oficina",
		USO_MESA: "Mesa do diretor" }

## Quanto uma estação alcança atrás e na frente da base dos móveis dela.
const ATRAS_DO_MOVEL: float = 16.0
const NA_FRENTE_DO_MOVEL: float = 34.0
## Quanto o desenho da esteira desce além da parte que anda.
const FRENTE_DA_ESTEIRA: float = 16.0
## Onde cabe algo em cima de uma bancada, a partir do meio dela, e a altura do tampo.
const VAGAS_NA_BANCADA: Array[float] = [-17.0, 17.0]
const ALTURA_DA_BANCADA: float = 25.0
## Destes, só o pé barra: desenho -> largura dele.
const TRONCOS: Dictionary[String, float] = { "praia/palmeira": 14.0, "praia/guarda_sol": 8.0, "neve/pinheiro": 14.0 }
## O chão em que cada máquina funciona, em volta do lugar dela.
const AREA_DA_CATAPULTA: Rect2 = Rect2(-46, -30, 92, 56)
## Como os arquivos chamam os estados de uma passagem.
const ESTADOS: Dictionary[String, int] = { "aberta": Passagem.Estado.ABERTA, "avisando": Passagem.Estado.AVISANDO,
		"fechada": Passagem.Estado.FECHADA }
## Dois objetos do depósito em alturas mais próximas que esta não podem ficar um na frente do outro.
const ALTURA_DA_FILEIRA: float = 30.0
const LARGURA_MINIMA: float = 24.0
const ESPACO_ENTRE_OBJETOS: float = 6.0
## Entre os objetos e a borda do depósito.
const MARGEM_DO_DEPOSITO: int = 9
## O sprite da borda das zonas só fecha as listras em tamanhos de 12n + 8 pixels.
const PASSO_DA_ZONA: float = 12.0
const CANTOS_DA_ZONA: float = 8.0
## Quantas arrumações são sorteadas até uma em que tudo cabe.
const TENTATIVAS: int = 60
## Depois destas, os objetos ficam encostados uns nos outros ou na borda.
const TENTATIVAS_LIVRES: int = 20

## Objeto -> largura do desenho dele. Ler o arquivo a cada sorteio seria lento.
static var _larguras: Dictionary[int, float] = {}

var mapa: String
## Onde os pés de alguém podem estar. Em cima ficam as paredes do prédio.
var chao: Rect2 = Rect2(0, 96, 960, 440)
## Número do estúdio -> canto do painel de fundo dele.
var estudios: Dictionary[int, Vector2]
## Os painéis de fundo não deixam passar.
var paredes: Array[Rect2]
## Número do estúdio -> palco.
var palcos: Dictionary[int, Rect2]
## Os dois programas usam o mesmo palco: os estúdios 1 e 2 ficam no mesmo lugar, e só se vê um.
var palco_unico: bool = false
var deposito: Rect2
## O depósito existe para as contas, mas não aparece: no chefão, tudo sai das caixas.
var sem_deposito: bool = false
## As alturas, dentro dele, em que os objetos ficam, de ponta a ponta.
var fileiras: Array[int] = []
var camarim: Rect2
var oficina: Rect2
## Onde alguém corta para o próximo programa.
var mesa: Rect2
var areas_de_uso: Dictionary[int, Rect2] = {}
## Id da marca -> onde fica o objeto encaixado nela.
var marcas: Dictionary[int, Vector2]
## Id da marca -> o meio do quadro da câmera parada nela.
var quadros: Dictionary[int, Vector2]
## As partes da parede de vidro. Também são paredes.
var vidros: Array[Rect2] = []
## As esteiras, em que se põe e de que se tira algo sem subir nelas, e o que cada uma barra em volta.
var balcoes: Array[Rect2] = []
var volta_dos_balcoes: Array[Rect2] = []
## As vagas em cima das bancadas de conserto.
var apoios: Array[Vector2] = []
## De onde se alcançam as placas dos portões. Sem tamanho, o mapa não tem portões.
var sala_das_placas: Rect2 = Rect2()
## Onde ela lança, e para onde. Sem tamanho, o mapa não tem uma.
var catapulta: Rect2 = Rect2()
var alvo: Vector2 = Vector2.ZERO
var pontos_de_entrada: Array[Vector2] = []
## Onde ninguém anda, e o que cai some.
var aguas: Array[Rect2] = []
## Por cima da água, onde só cabe uma pessoa de cada vez.
var jangadas: Array[Rect2] = []
## Onde se anda devagar, e o que cai fica sujo.
var lamas: Array[Rect2] = []
var fator_na_lama: float = 1.0
## O que sai do ar volta ao depósito sujo, e se lava nos tanques.
var suja_ao_sair_do_ar: bool = false
var segundos_de_lavar: float = 1.0
## Uso -> onde fica a base de cada tanque.
var tanques: Dictionary[int, Vector2] = {}
## Segundos que se perde, em média, esperando para atravessar a rua. Só a equipe simulada usa.
var espera_para_atravessar: float = 0.0
## As salas ligadas só por portais, e quanto se perde, em média, para ir de uma a outra. Só a
## equipe simulada usa.
var salas_dos_portais: Array[Rect2] = []
var espera_no_portal: float = 0.0
## O escuro: onde fica claro sem luz nenhuma (os estúdios entram sozinhos), as lâmpadas fixas
## (x, y e raio) e o raio da luz de cada um. Sem escuro, "escuro" fica falso.
var escuro: bool = false
var lampadas: Array[Vector3] = []
var raio_de_gente: float = 0.0
var raio_da_lanterna: float = 0.0
var raio_da_lanterna_no_chao: float = 0.0
var lanterna: int = 0
## Todas as faixas da rua juntas, ou vazio.
var avenida: Rect2 = Rect2()
var segundos_tonto: float = 1.0
## O chão que escorrega, ou null.
var gelo: Gelo = null
## O que arte/mapas/mapas.json diz do desafio deste mapa. Vazio nos outros.
var desafio: Dictionary = {}


## "virado" troca os estúdios 1 e 2 de lugar.
func _init(qual: String, virado: bool = false) -> void:
	mapa = qual
	var dados: Dictionary = Layout.da_fase(mapa)
	estudios = Layout.estudios(mapa)
	if virado:
		estudios.assign({ 1: estudios[2], 2: estudios[1] })
	palco_unico = dados.get("palco_unico", false)
	if palco_unico:
		estudios[2] = estudios[1]
	paredes = _paineis()
	palcos = _palcos()
	if dados.has("chao"):
		chao = _retangulo(dados["chao"])
	deposito = _retangulo(dados["deposito"])
	sem_deposito = dados.get("sem_deposito", false)
	fileiras.assign(dados["fileiras"])
	camarim = _zona(_na_frente_de(["bastidor/arara", "bastidor/camarim"]))
	oficina = _zona(_na_frente_de(["bastidor/bancada_conserto"]))
	mesa = _zona(_na_frente_de(Layout.moveis(mapa).map(func(movel: Dictionary) -> String: return movel["sprite"]).filter(
			func(sprite: String) -> bool: return sprite.begins_with("bastidor/mesa_diretor"))))
	for estudio: int in palcos:
		areas_de_uso[uso_do_palco(estudio)] = palcos[estudio]
	areas_de_uso[USO_CAMARIM] = camarim
	areas_de_uso[USO_OFICINA] = oficina
	areas_de_uso[USO_MESA] = mesa
	marcas = _nos_estudios(Layout.bases_das_marcas())
	quadros = _nos_estudios(Layout.centros_da_moldura())
	pontos_de_entrada.assign(dados["entradas"].map(_ponto))
	if not Layout.fundos(mapa).is_empty():
		desafio = dados
	aguas.assign(desafio.get("agua", []).map(_retangulo))
	jangadas.assign(desafio.get("jangadas", []).map(_retangulo))
	vidros.assign(desafio.get("vidros", []).map(_retangulo))
	paredes.append_array(vidros)
	balcoes.assign(desafio.get("esteiras", []).map(_retangulo))
	for balcao: Rect2 in balcoes:
		volta_dos_balcoes.append(balcao.grow_individual(Ajustes.FOLGA_DO_CORPO, 0.0, Ajustes.FOLGA_DO_CORPO, FRENTE_DA_ESTEIRA))
	for movel: Dictionary in Layout.moveis(mapa):
		if movel["sprite"] == "bastidor/bancada_conserto":
			for x: float in VAGAS_NA_BANCADA:
				apoios.append(movel["base"] + Vector2(x, 1.0))
	if desafio.has("sala_das_placas"):
		sala_das_placas = _retangulo(desafio["sala_das_placas"])
	if desafio.has("catapulta"):
		catapulta = Rect2(_ponto(desafio["catapulta"]) + AREA_DA_CATAPULTA.position, AREA_DA_CATAPULTA.size)
		alvo = _ponto(desafio["alvo"])
	if desafio.has("gelo"):
		var contorno: PackedVector2Array = []
		for ponto: Array in desafio["gelo"]["contorno"]:
			contorno.append(_ponto(ponto))
		gelo = Gelo.new(contorno, desafio["gelo"]["aceleracao"], desafio["gelo"]["freio"])
	for borda: Array in desafio.get("borda", []):
		paredes.append(_retangulo(borda))
	if desafio.has("transito"):
		espera_para_atravessar = desafio["transito"]["espera_para_atravessar"]
		segundos_tonto = desafio["transito"]["segundos_tonto"]
		for faixa: Rect2 in novo_transito().faixas:
			avenida = faixa if not avenida.has_area() else avenida.merge(faixa)
	segundos_tonto = desafio.get("segundos_tonto", segundos_tonto)
	if desafio.has("escuro"):
		var regras: Dictionary = desafio["escuro"]
		escuro = true
		for lampada: Array in regras["lampadas"]:
			lampadas.append(Vector3(lampada[0], lampada[1], lampada[2]))
		raio_de_gente = regras["raio_de_gente"]
		raio_da_lanterna = regras["raio_da_lanterna"]
		raio_da_lanterna_no_chao = regras["raio_da_lanterna_no_chao"]
		lanterna = regras["lanterna"]
	if desafio.has("portais"):
		salas_dos_portais.assign(desafio["portais"]["salas"].map(_retangulo))
		espera_no_portal = desafio["portais"]["espera_no_portal"]
	if desafio.has("lama"):
		var lama: Dictionary = desafio["lama"]
		lamas.assign(lama["pocas"].map(_retangulo))
		fator_na_lama = lama["fator"]
		suja_ao_sair_do_ar = lama["suja_ao_sair_do_ar"]
		segundos_de_lavar = lama["segundos_de_lavar"]
		for lugar: Array in lama["tanques"]:
			var uso: int = USO_TANQUE + tanques.size()
			tanques[uso] = _ponto(lugar)
			areas_de_uso[uso] = Rect2(tanques[uso] + FRENTE_DO_TANQUE.position, FRENTE_DO_TANQUE.size)


## O chão que os móveis e os enfeites ocupam. Os que uma máquina substitui não contam.
func moveis() -> Array[Rect2]:
	var lista: Array[Rect2] = []
	for movel: Dictionary in Layout.moveis(mapa):
		lista.append(ocupado(movel["base"], TRONCOS.get(movel["sprite"], (load(movel["arquivo"]) as Texture2D).get_width())))
	for sinal: Dictionary in desafio.get("sinal", []):
		lista.append(ocupado(Vector2(sinal["x"], sinal["y"]), (load(Layout.SPRITES_DOS_MAPAS % sinal["aberta"]) as Texture2D).get_width()))
	return lista


## O chão que algo desta largura, com a base neste lugar, tira de quem anda.
static func ocupado(base: Vector2, largura: float) -> Rect2:
	var metade: float = largura / 2.0 + Ajustes.FOLGA_DO_CORPO
	return Rect2(base - Vector2(metade, Ajustes.ATRAS_DA_BASE), Vector2(metade * 2.0, Ajustes.ATRAS_DA_BASE + Ajustes.NA_FRENTE_DA_BASE))


## O número que as pessoas leem. No palco único, os dois programas são do estúdio 1.
func numero_na_placa(estudio: int) -> int:
	return mini(estudio, 1) if palco_unico else estudio


## O que está mais perto de quem vê. No palco que gira, é o do programa no ar.
func estudio_da_frente() -> int:
	return estudios.keys().reduce(func(um: int, outro: int) -> int: return um if estudios[um].y >= estudios[outro].y else outro)


func uso_do_palco(estudio: int) -> int:
	return USOS_DO_PALCO[numero_na_placa(estudio)]


## As passagens deste mapa, todas abertas. Cada partida tem as suas.
func novas_passagens() -> Array[Passagem]:
	var lista: Array[Passagem] = []
	if desafio.has("disco"):
		var disco: Dictionary = desafio["disco"]
		# Ele gira quando o programa muda, e não de tempos em tempos.
		var novo: Disco = Disco.new(Vector2(disco["x"], disco["y"]), desafio["raio_de_andar"], desafio["raio_do_vao"],
				_retangulo(desafio["frente"]), _retangulo(desafio["fundo"]), { Passagem.Estado.ABERTA: 0.0,
				Passagem.Estado.AVISANDO: desafio["ciclo_s"]["aviso"], Passagem.Estado.FECHADA: desafio["ciclo_s"]["girando"] } as Dictionary[int, float])
		novo.chao = chao
		novo.pontes.assign(desafio["pontes"].map(_retangulo))
		lista.append(novo)
	if desafio.has("raio_de_visao"):
		# A nevasca tem o mesmo ciclo, mas não fecha lugar nenhum: só esconde.
		var ciclo: Dictionary = desafio["ciclo_s"]
		lista.append(Passagem.new(Rect2(), Rect2(), true, { Passagem.Estado.ABERTA: ciclo["calmo"],
				Passagem.Estado.AVISANDO: ciclo["aviso"], Passagem.Estado.FECHADA: ciclo["nevasca"] } as Dictionary[int, float]))
	if desafio.has("inclinacao"):
		var regras: Dictionary = desafio["inclinacao"]
		var ciclo: Dictionary = desafio["ciclo_s"]
		var conves: Inclinacao = Inclinacao.new(_retangulo(regras["chao"]), regras["empurrao"], regras["deslize"],
				{ Passagem.Estado.ABERTA: ciclo["reto"], Passagem.Estado.AVISANDO: ciclo["aviso"],
				Passagem.Estado.FECHADA: ciclo["inclinado"] } as Dictionary[int, float])
		conves.presos.append(deposito)
		conves.lados.assign(regras.get("lados", []).map(func(lado: float) -> float: return signf(lado)))
		conves.cai_pela_borda = regras.get("cai_pela_borda", false)
		lista.append(conves)
	if desafio.has("portais"):
		var regras: Dictionary = desafio["portais"]
		var ciclo: Dictionary = desafio["ciclo_s"]
		var lugares: Array[Rect2] = []
		var salas_deles: Array[Rect2] = []
		for canto: Array in regras["lugares"]:
			var portal: Rect2 = Rect2(_ponto(canto), TAMANHO_DO_PORTAL)
			lugares.append(portal)
			for sala: Array in regras["salas"]:
				if _retangulo(sala).has_point(portal.get_center()):
					salas_deles.append(_retangulo(sala))
		var combinacoes: Array[Array] = []
		for combinacao: Array in regras["combinacoes"]:
			combinacoes.append(combinacao.map(func(dupla: Array) -> Array: return [int(dupla[0]), int(dupla[1])]))
		lista.append(Portais.new(lugares, salas_deles, combinacoes, { Passagem.Estado.ABERTA: ciclo["ligados"],
				Passagem.Estado.AVISANDO: ciclo["aviso"], Passagem.Estado.FECHADA: ciclo["trocando"] } as Dictionary[int, float]))
	if desafio.has("esteiras"):
		var ciclo: Dictionary = desafio["ciclo_s"]
		var faixas: Array[Rect2] = []
		faixas.assign(desafio["esteiras"].map(_retangulo))
		var sentidos: Array[float] = []
		sentidos.assign(desafio["sentidos"])
		lista.append(Esteira.new(faixas, sentidos, desafio["velocidade_da_esteira"], { Passagem.Estado.ABERTA: ciclo["aberto"],
				Passagem.Estado.AVISANDO: ciclo["aviso"], Passagem.Estado.FECHADA: ciclo["fechado"] } as Dictionary[int, float]))
	for portao: Dictionary in desafio.get("portoes", []):
		lista.append(Passagem.new(_retangulo(portao["zona"]), _retangulo(portao["cobre"]), true, { Passagem.Estado.ABERTA: 0.0,
				Passagem.Estado.AVISANDO: segundos_do_portao(1), Passagem.Estado.FECHADA: 0.0 } as Dictionary[int, float]))
		if portao.has("placa"):
			lista[-1].placa = _retangulo(portao["placa"])
		lista[-1].salas.assign(portao["salas"].map(_retangulo) if portao.has("salas") else [sala_das_placas])
	for i: int in desafio.get("cobre", []).size():
		var ciclo: Dictionary = desafio["ciclo_s"]
		lista.append(Passagem.new(_retangulo(desafio["passagens"][i]), _retangulo(desafio["cobre"][i]),
				desafio["travessia"] == "horizontal", { Passagem.Estado.ABERTA: ciclo["aberto"],
				Passagem.Estado.AVISANDO: ciclo["aviso"], Passagem.Estado.FECHADA: ciclo["fechado"] } as Dictionary[int, float]))
		lista[i].leva_junto = desafio.get("leva_junto", false)
		if desafio.has("comeca"):
			lista[i].comeca = ESTADOS[desafio["comeca"][i]]
		if desafio["cobre"].size() < desafio["passagens"].size():
			# As portas ou rampas são só parte dela: nada grande fica em lugar nenhum.
			lista[i].zona = lista[i].cobre
	return lista


## Quanto um portão ainda espera depois que a placa fica livre. Sozinho, dá tempo de cruzar.
func segundos_do_portao(equipe: int) -> float:
	var lista: Array = desafio["portao_fecha_s"]
	return lista[clampi(equipe, 1, lista.size()) - 1]


## A maré leva qualquer um até a margem dentro do tempo do mapa.
func velocidade_da_corrente() -> float:
	var maior: float = 0.0
	for passagem: Passagem in novas_passagens():
		maior = maxf(maior, (passagem.cobre.size.x if passagem.horizontal else passagem.cobre.size.y) / 2.0)
	return (maior + Passagem.FORA) / segundos_ate_a_margem()


## As regras do bicho deste mapa, com os lugares já como Vector2, ou vazio.
## O fogo do mapa, apagado, ou null.
func novo_fogo() -> Fogo:
	if not desafio.has("fogo"):
		return null
	var regras: Dictionary = desafio["fogo"]
	var fogo: Fogo = Fogo.new()
	fogo.focos.assign(regras["tomadas"].map(_ponto))
	fogo.intervalo = _ponto(regras["intervalo"])
	fogo.espalha_em = regras["espalha_em"]
	fogo.raio = regras["raio"]
	fogo.queima_em = regras["queima_em"]
	fogo.maximo = int(regras["maximo"])
	return fogo


## O objeto que apaga o fogo, quão longe e em quanto tempo. Sem fogo, o extintor é 0.
func extintor() -> Dictionary:
	if not desafio.has("fogo"):
		return { "objeto": 0, "raio": 0.0, "segundos": 0.0 }
	var regras: Dictionary = desafio["fogo"]
	return { "objeto": int(regras["extintor"]), "raio": float(regras["raio_do_extintor"]), "segundos": float(regras["segundos_de_apagar"]) }


## Os canhões e escorregadores do mapa.
func novos_lancadores() -> Array[Lancador]:
	var lista: Array[Lancador] = []
	for regras: Dictionary in desafio.get("lancadores", []):
		lista.append(Lancador.new(_retangulo(regras["zona"]), _ponto(regras["destino"]), regras["segundos"], regras["derruba"]))
	return lista


## Os veículos do mapa, sem horários ainda, ou null.
func novo_transito() -> Transito:
	if not desafio.has("transito"):
		return null
	var regras: Dictionary = desafio["transito"]
	var transito: Transito = Transito.new()
	transito.faixas.assign(regras["faixas"].map(_retangulo))
	transito.sentidos.assign(regras["sentidos"])
	transito.seguros.assign(regras["seguros"].map(_retangulo))
	transito.intervalo = _ponto(regras["intervalo"])
	transito.chance_do_comprido = regras["chance_do_comprido"]
	transito.comum = Vector3(regras["comum"][0], regras["comum"][1], regras["comum"][2])
	transito.comprido = Vector3(regras["comprido"][0], regras["comprido"][1], regras["comprido"][2])
	transito.aviso = regras["aviso"]
	return transito


func caranguejo() -> Dictionary:
	if not desafio.has("caranguejo"):
		return {}
	var regras: Dictionary = desafio["caranguejo"].duplicate()
	regras["casa"] = _ponto(regras["casa"])
	regras["passeio"] = regras["passeio"].map(_ponto)
	return regras


## Quantos segundos leva para voltar o que caiu na água.
static func segundos_na_agua() -> float:
	return Layout.dos_mapas()["objeto_volta_s"]


## Quantos segundos, no máximo, alguém leva da passagem fechada até a margem.
static func segundos_ate_a_margem() -> float:
	return Layout.dos_mapas()["margem_s"]


## Se este lugar é chão livre: fora dos palcos, das estações, da água e das passagens.
func na_areia(lugar: Vector2) -> bool:
	# O depósito que não aparece, como o da cafeteria, é chão como outro qualquer.
	var zonas: Array[Rect2] = [camarim, oficina, mesa]
	if not sem_deposito:
		zonas.append(deposito)
	for area: Rect2 in palcos.values() + paredes + aguas + jangadas + zonas:
		if area.has_point(lugar):
			return false
	for zona: Array in desafio.get("pontes", desafio.get("passagens", [])):
		if _retangulo(zona).has_point(lugar):
			return false
	return chao.has_point(lugar)


static func _retangulo(numeros: Array) -> Rect2:
	return Rect2(numeros[0], numeros[1], numeros[2], numeros[3])


static func _ponto(numeros: Array) -> Vector2:
	return Vector2(numeros[0], numeros[1])


static func id_da_marca(estudio: int, marca: int) -> int:
	return estudio * 10 + marca


## O número pintado no chão.
static func numero_da_marca(id: int) -> int:
	return id % 10


static func estudio_da_marca(id: int) -> int:
	@warning_ignore("integer_division")
	return id % EM_CIMA / 10


## O id do encaixe em cima do móvel desta marca.
static func em_cima_da_marca(id: int) -> int:
	return EM_CIMA + id


## A segunda vaga em cima do móvel, onde houver: a do móvel da marca 23 é a 223.
static func ao_lado_na_marca(id: int) -> int:
	return 2 * EM_CIMA + id


static func marcas_do_estudio(estudio: int) -> Array[int]:
	var ids: Array[int] = []
	for marca: int in MARCAS_DO_PALCO:
		ids.append(id_da_marca(estudio, marca))
	return ids


## Sorteia onde cada objeto fica no depósito, sem um cobrir o outro. "ja_la" são os que ninguém tira
## do lugar.
func lugares_no_deposito(quais: Array[int], ja_la: Dictionary[int, Vector2], sorteio: RandomNumberGenerator) -> Dictionary[int, Vector2]:
	# Os largos primeiro, porque cabem em menos lugares.
	var em_ordem: Array[int] = quais.duplicate()
	em_ordem.sort_custom(func(a: int, b: int) -> bool: return _largura(a) > _largura(b) or (_largura(a) == _largura(b) and a < b))
	var melhor: Dictionary[int, Vector2] = {}
	var menos_apertados: int = quais.size() + 1
	for tentativa: int in TENTATIVAS:
		var lugares: Dictionary[int, Vector2] = ja_la.duplicate()
		var apertados: int = 0
		for id: int in em_ordem:
			var livres: Array[Vector2] = _vagas_para(id, lugares)
			if livres.is_empty():
				apertados += 1
				livres = _vagas_para(id, {} as Dictionary[int, Vector2])
			if tentativa >= TENTATIVAS_LIVRES:
				# Está difícil de caber: encostado em um lado, sobra mais lugar.
				livres = _encostados(livres)
			lugares[id] = livres[sorteio.randi_range(0, livres.size() - 1)]
		if apertados < menos_apertados:
			menos_apertados = apertados
			melhor = lugares
		if apertados == 0:
			break
	for id: int in ja_la:
		melhor.erase(id)
	return melhor


## Os lugares das fileiras em que o objeto cabe, de 2 em 2 pixels.
func _vagas_para(id: int, ocupados: Dictionary[int, Vector2]) -> Array[Vector2]:
	var livres: Array[Vector2] = []
	var metade: int = ceili(_largura(id) / 2.0)
	for fileira: int in fileiras:
		var y: float = deposito.position.y + fileira
		# De onde até onde o meio do objeto não pode ficar.
		var proibidos: Array[Vector2] = []
		for outro: int in ocupados:
			if absf(ocupados[outro].y - y) < ALTURA_DA_FILEIRA:
				var perto: float = (_largura(id) + _largura(outro)) / 2.0 + ESPACO_ENTRE_OBJETOS
				proibidos.append(Vector2(ocupados[outro].x - perto, ocupados[outro].x + perto))
		for no_deposito: int in range(MARGEM_DO_DEPOSITO + metade, int(deposito.size.x) - MARGEM_DO_DEPOSITO - metade + 1, 2):
			var x: float = deposito.position.x + no_deposito
			var cabe: bool = true
			for trecho: Vector2 in proibidos:
				if x > trecho.x and x < trecho.y:
					cabe = false
					break
			if cabe:
				livres.append(Vector2(x, y))
	return livres


## Só as pontas de cada trecho livre.
static func _encostados(livres: Array[Vector2]) -> Array[Vector2]:
	var pontas: Array[Vector2] = []
	for i: int in livres.size():
		if (i == 0 or i == livres.size() - 1 or livres[i].distance_to(livres[i - 1]) > 3.0
				or livres[i].distance_to(livres[i + 1]) > 3.0):
			pontas.append(livres[i])
	return pontas


## Se um objeto neste lugar foi posto ali pelo depósito.
func esta_na_fileira(lugar: Vector2) -> bool:
	return deposito.has_point(lugar) and lugar == lugar.round() and int(lugar.y - deposito.position.y) in fileiras


## O chão marcado no depósito para um objeto neste lugar.
static func vaga(objeto: int, lugar: Vector2) -> Rect2:
	var largura: float = _largura(objeto) + 4.0
	return Rect2(roundf(lugar.x - largura / 2.0), lugar.y - 15.0, largura, 18.0)


static func _largura(objeto: int) -> float:
	if not _larguras.has(objeto):
		_larguras[objeto] = maxf((load(Objetos.TODOS[objeto]["sprite"]) as Texture2D).get_width(), LARGURA_MINIMA)
	return _larguras[objeto]


func _paineis() -> Array[Rect2]:
	var lista: Array[Rect2] = []
	for canto: Vector2 in estudios.values():
		lista.append(Rect2(canto, Layout.tamanho("painel")))
	return lista


func _palcos() -> Dictionary[int, Rect2]:
	var lugares: Dictionary[int, Rect2] = {}
	for estudio: int in estudios:
		lugares[estudio] = Rect2(estudios[estudio] + Vector2(0, Layout.medida("palco_y_no_modulo")),
				Layout.tamanho("palco"))
	return lugares


func _nos_estudios(no_modulo: Dictionary[int, Vector2]) -> Dictionary[int, Vector2]:
	var lugares: Dictionary[int, Vector2] = {}
	for estudio: int in estudios:
		for marca: int in no_modulo:
			lugares[id_da_marca(estudio, marca)] = estudios[estudio] + no_modulo[marca]
	return lugares


## A área com o tamanho que o sprite da borda pede. Só cresce, para os lados e para a frente.
func _zona(area: Rect2) -> Rect2:
	if not area.has_area():
		# O mapa não tem esta estação.
		return Rect2()
	var tamanho: Vector2 = ((area.size - Vector2.ONE * CANTOS_DA_ZONA) / PASSO_DA_ZONA).ceil() * PASSO_DA_ZONA \
			+ Vector2.ONE * CANTOS_DA_ZONA
	return Rect2(roundf(area.get_center().x - tamanho.x / 2.0), area.position.y, tamanho.x, tamanho.y)


## O chão em volta da base de todos os móveis com estes sprites.
func _na_frente_de(sprites: Array) -> Rect2:
	var area: Rect2 = Rect2()
	for movel: Dictionary in Layout.moveis(mapa, true):
		if movel["sprite"] in sprites:
			var largura: float = Layout.largura_do_sprite(movel["sprite"])
			var parte: Rect2 = Rect2(movel["base"] - Vector2(largura / 2.0, ATRAS_DO_MOVEL),
					Vector2(largura, ATRAS_DO_MOVEL + NA_FRENTE_DO_MOVEL))
			area = area.merge(parte) if area.has_area() else parte
	return area
