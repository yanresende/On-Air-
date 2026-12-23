extends RefCounted
## As caixas, as máquinas e as receitas de arte/producao/producao.json. Uma receita entra em jogo no mapa
## que tem as caixas dela, se a fase tem o programa. Os nomes e o que a arte não diz ficam aqui.
## Cada tipo de ingrediente ou de peça pela metade tem alguns exemplares: o primeiro dá o id do tipo.

const Moveis: GDScript = preload("res://dados/moveis.gd")
const Producao: GDScript = preload("res://base/sim/producao.gd")
const ARQUIVO: String = "res://arte/producao/producao.json"
const PASTA: String = "res://arte/producao/%s.png"
const QUEIMADO: String = "queimado"
const NOMES: Dictionary[String, String] = { "farinha": "Farinha", "ovos": "Ovos", "massa": "Massa do bolo", QUEIMADO: "Queimado",
		"tomate": "Tomate", "pizza_crua": "Pizza crua", "cenoura": "Cenoura", "lamina": "Lâmina", "lamina_quente": "Lâmina quente",
		"cabo": "Cabo da espada", "ouro": "Ouro", "ouro_quente": "Ouro quente", "joia": "Joia", "erva": "Erva", "cristal": "Cristal",
		"tela": "Tela", "pe": "Pés da TV", "cupula": "Cúpula", "base": "Base do abajur", "capsula": "Cápsula do microfone",
		"pedestal": "Pedestal", "pano": "Pano", "haste": "Haste" }
const NOMES_DAS_MAQUINAS: Dictionary[String, String] = { "batedeira": "Batedeira", "forno": "Forno",
		"mesa_preparo": "Mesa de preparo", "oficina": "Bancada da oficina", "fornalha": "Fornalha", "bigorna": "Bigorna", "caldeirao": "Caldeirão" }
## Os objetos prontos que não são de um tema. Os da cozinha e os do reino estão em moveis.gd.
const PRONTOS: Dictionary[String, int] = { "mapa_tempo": 6, "bandeirinha": 8, "abajur": 11, "microfone": 16 }
const MODOS: Dictionary[String, int] = { "automatico": Producao.Modo.AUTOMATICO, "segurar": Producao.Modo.SEGURAR, "bater": Producao.Modo.BATER }
## Id do programa -> o nome dele no arquivo.
const PROGRAMAS: Dictionary[int, String] = { 1: "cozinha", 2: "jornal", 3: "esporte", 4: "novela", 5: "show", 6: "reino" }
## Mapa -> o nome dele no arquivo. Os que não estão aqui ainda não têm caixas.
static var mapas: Dictionary[String, String] = { "mapa_2_estudios": "atual", "metro": "metro", "praia": "praia", "estrada": "estrada", "neve": "neve",
		"castelo": "castelo", "emissora": "emissora", "giratorio": "giratorio" }
## Enfeites que ficariam no lugar das caixas e das máquinas, ou que parecem uma delas.
const SEM_ENFEITES: Dictionary[String, Array] = {
	"mapa_2_estudios": [Vector2(60, 470), Vector2(144, 470), Vector2(228, 470), Vector2(330, 508), Vector2(380, 506)],
}
const PRIMEIRO_TIPO: int = 1000
const ENTRE_TIPOS: int = 10
## Quantos de cada um podem existir ao mesmo tempo. Se todos estão em uso, um esquecido no chão volta à caixa.
const EXEMPLARES: int = 5
## Os objetos prontos: com mais de um, dá para adiantar o próximo enquanto o primeiro está no palco.
const EXEMPLARES_PRONTOS: int = 3
const PRIMEIRA_COPIA: int = 10000
## Os segundos finais antes de queimar.
const SEGUNDOS_DE_PERIGO: float = 3.0
## Quanto o tempo até queimar ou esfriar cresce para quem joga sozinho.
const VEZES_SOZINHO: float = 2.0

static var _dados: Dictionary = {}
static var _tipos: Dictionary[String, int] = {}


## Ingredientes, peças pela metade e o queimado, no formato de objetos.gd.
static func itens() -> Dictionary[int, Dictionary]:
	var lista: Dictionary[int, Dictionary] = {}
	var tipos: Dictionary[String, int] = _tipos_dos_itens()
	for nome: String in tipos:
		var dados: Dictionary = { "nome": NOMES.get(nome, nome.capitalize()), "sprite": PASTA % ("itens/%s" % nome), "grande": false, "item": nome }
		for i: int in EXEMPLARES:
			lista[tipos[nome] + i] = dados
	return lista


## Objeto pronto que se produz -> os exemplares dele além do primeiro.
static func copias() -> Dictionary[int, Array]:
	var lista: Dictionary[int, Array] = {}
	for receita: Dictionary in _ler()["receitas"]:
		var id: int = _objeto(receita["objeto"])
		if id != 0:
			lista[id] = range(PRIMEIRA_COPIA + id * ENTRE_TIPOS, PRIMEIRA_COPIA + id * ENTRE_TIPOS + EXEMPLARES_PRONTOS - 1)
	return lista


## Exemplar -> o tipo dele. Só os que não são o próprio tipo.
static func tipos() -> Dictionary[int, int]:
	var lista: Dictionary[int, int] = {}
	for tipo_do_item: int in _tipos_dos_itens().values():
		for i: int in range(1, EXEMPLARES):
			lista[tipo_do_item + i] = tipo_do_item
	var prontos: Dictionary[int, Array] = copias()
	for id: int in prontos:
		for copia: int in prontos[id]:
			lista[copia] = id
	return lista


static func e_item(id: int) -> bool:
	return id >= PRIMEIRO_TIPO and id < PRIMEIRA_COPIA


## As receitas que valem neste mapa com estes programas.
static func receitas(mapa: String, programas: Array) -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	if not mapas.has(mapa):
		return lista
	var temas: Dictionary = _do_mapa(mapa)["temas"]
	for receita: Dictionary in _ler()["receitas"]:
		var programa: Variant = PROGRAMAS.find_key(receita["programa"])
		if programa in programas and receita["tema"] == temas.get(receita["programa"]) and _tem_as_caixas(mapa, receita):
			lista.append(receita)
	return lista


## Se uma receita deste mapa usa a bancada que fica neste lugar: ela é desenhada como máquina.
static func usa_a_bancada(mapa: String, lugar: Vector2) -> bool:
	return (mapas.has(mapa) and _do_mapa(mapa)["maquinas"].any(func(maquina: Dictionary) -> bool: return maquina["id"] == "oficina" and _lugar(maquina) == lugar)
			and receitas(mapa, PROGRAMAS.keys()).any(func(receita: Dictionary) -> bool:
				return receita["etapas"].any(func(etapa: Dictionary) -> bool: return etapa["maquina"] == "oficina")))


## O tema fixo de um programa neste mapa, ou vazio.
static func tema(mapa: String, programa: int) -> String:
	return _do_mapa(mapa)["temas"].get(PROGRAMAS[programa], "") if mapas.has(mapa) else ""


static func _tem_as_caixas(mapa: String, receita: Dictionary) -> bool:
	var tenho: Array = _do_mapa(mapa)["caixas"].map(func(caixa: Dictionary) -> String: return caixa["item"])
	for etapa: Dictionary in receita["etapas"]:
		if not etapa["entradas"].all(func(nome: String) -> bool: return nome in tenho):
			return false
		tenho.append(etapa["saida"])
	return true


## Os objetos prontos que a equipe faz, em vez de achar no depósito.
static func produzidos(mapa: String, programas: Array) -> Array[int]:
	var lista: Array[int] = []
	for receita: Dictionary in receitas(mapa, programas):
		lista.append(_objeto(receita["objeto"]))
	return lista


## Tudo que pode existir por causa das receitas: itens, prontos e o queimado.
static func exemplares(mapa: String, programas: Array) -> Array[int]:
	var lista: Array[int] = []
	var nomes: Array[String] = []
	for receita: Dictionary in receitas(mapa, programas):
		for etapa: Dictionary in receita["etapas"]:
			for nome: String in etapa["entradas"]:
				if nome not in nomes:
					nomes.append(nome)
			if _ler()["maquinas"][etapa["maquina"]].has("queima_apos") and QUEIMADO not in nomes:
				nomes.append(QUEIMADO)
		lista.append(_objeto(receita["objeto"]))
		lista.append_array(copias()[_objeto(receita["objeto"])])
	for nome: String in nomes:
		lista.append_array(range(tipo(nome), tipo(nome) + EXEMPLARES))
	return lista


## As caixas, as máquinas e a lixeira, ou null se nada se produz aqui.
static func postos(mapa: String, programas: Array, queima: bool, sozinho: bool) -> Producao:
	var valem: Array[Dictionary] = receitas(mapa, programas)
	if valem.is_empty():
		return null
	var producao: Producao = Producao.new()
	var usados: Array = []
	var por_maquina: Dictionary[String, Array] = {}
	for receita: Dictionary in valem:
		for etapa: Dictionary in receita["etapas"]:
			usados.append_array(etapa["entradas"])
			por_maquina.get_or_add(etapa["maquina"], []).append(etapa)
	for caixa: Dictionary in _do_mapa(mapa)["caixas"]:
		if caixa["item"] in usados:
			_por(producao, Producao.Caixa.new(_lugar(caixa), tipo(caixa["item"])))
	for maquina: Dictionary in _do_mapa(mapa)["maquinas"]:
		if not por_maquina.has(maquina["id"]):
			continue
		var regra: Dictionary = _ler()["maquinas"][maquina["id"]]
		var dela: Array[Producao.Receita] = []
		for etapa: Dictionary in por_maquina[maquina["id"]]:
			var entradas: Array[int] = []
			for nome: String in etapa["entradas"]:
				entradas.append(tipo(nome))
			dela.append(Producao.Receita.new(entradas, tipo(etapa["saida"])))
		var queima_apos: float = INF
		if queima and regra.has("queima_apos"):
			queima_apos = float(regra["queima_apos"]) * (VEZES_SOZINHO if sozinho else 1.0)
		var nova: Producao.Maquina = Producao.Maquina.new(_lugar(maquina), dela, regra.get("tempo", regra.get("batidas")),
				queima_apos, tipo(QUEIMADO), SEGUNDOS_DE_PERIGO)
		nova.modo = MODOS[regra["modo"]] as Producao.Modo
		_por(producao, nova)
	for quente: String in _ler()["esfria"]:
		producao.esfriam[tipo(quente)] = tipo(_ler()["esfria"][quente]["vira"])
		producao.segundos_quente[tipo(quente)] = (float(_do_mapa(mapa).get("esfria_em", _ler()["esfria"][quente]["tempo"]))
				* (VEZES_SOZINHO if sozinho else 1.0))
	var lixo: Array[int] = []
	lixo.assign(_tipos_dos_itens().values())
	var lixeira: Array = _do_mapa(mapa)["lixeira"]
	_por(producao, Producao.Lixeira.new(Vector2(lixeira[0], lixeira[1]), lixo))
	return producao


## Posto -> o que desenhar nele: { "nome", "sprites" }. Os sprites da máquina são por estado do arquivo.
static func desenhos(mapa: String, producao: Producao) -> Dictionary[int, Dictionary]:
	var lista: Dictionary[int, Dictionary] = {}
	for id: int in producao.postos:
		var posto: Producao.Posto = producao.postos[id]
		if posto is Producao.Caixa:
			var nome: String = _tipos_dos_itens().find_key(posto.item)
			lista[id] = { "nome": "Caixa: %s" % NOMES.get(nome, nome), "sprites": { "vazia": PASTA % ("caixas/%s" % nome) } }
		elif posto is Producao.Lixeira:
			lista[id] = { "nome": "Lixeira", "sprites": { "vazia": PASTA % "maquinas/lixeira" } }
		else:
			for maquina: Dictionary in _do_mapa(mapa)["maquinas"]:
				if _lugar(maquina) == posto.lugar:
					var sprites: Dictionary = {}
					for estado: String in _ler()["maquinas"][maquina["id"]]["sprites"]:
						sprites[estado] = PASTA % ("maquinas/%s" % _ler()["maquinas"][maquina["id"]]["sprites"][estado])
					lista[id] = { "nome": NOMES_DAS_MAQUINAS.get(maquina["id"], maquina["id"]), "sprites": sprites }
	return lista


## Quantos segundos a mais para montar o cenário deste programa.
static func tempo_extra(mapa: String, programa: int) -> float:
	var extra: float = 0.0
	for receita: Dictionary in receitas(mapa, [programa]):
		var etapas: int = receita["etapas"].size()
		extra += float(_ler()["tempo_extra_de_preparo"]["receita_de_%d_etapa%s" % [etapas, "" if etapas == 1 else "s"]])
	return extra


## O id de um ingrediente, de uma peça ou de um objeto pronto.
static func tipo(nome: String) -> int:
	return _tipos_dos_itens()[nome] if _tipos_dos_itens().has(nome) else _objeto(nome)


static func _objeto(nome: String) -> int:
	return PRONTOS[nome] if PRONTOS.has(nome) else Moveis.id_do_objeto(nome)


static func _tipos_dos_itens() -> Dictionary[String, int]:
	if _tipos.is_empty():
		var nomes: Array[String] = []
		for receita: Dictionary in _ler()["receitas"]:
			for etapa: Dictionary in receita["etapas"]:
				for nome: String in etapa["entradas"]:
					if nome not in nomes:
						nomes.append(nome)
		nomes.append(QUEIMADO)
		for i: int in nomes.size():
			_tipos[nomes[i]] = PRIMEIRO_TIPO + i * ENTRE_TIPOS
	return _tipos


static func _por(producao: Producao, posto: Producao.Posto) -> void:
	producao.postos[producao.postos.size() + 1] = posto


static func _lugar(coisa: Dictionary) -> Vector2:
	return Vector2(coisa["x"], coisa["y"])


static func _do_mapa(mapa: String) -> Dictionary:
	return _ler()["mapas"][mapas[mapa]]


static func _ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	return _dados
