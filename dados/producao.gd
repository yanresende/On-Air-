extends RefCounted
## As caixas, as máquinas e as receitas de arte/producao/producao.json. Uma receita entra em jogo no mapa
## que tem as caixas dela, se a fase tem o programa. Os nomes e o que a arte não diz ficam aqui.
## Cada tipo de ingrediente ou de peça pela metade tem alguns exemplares: o primeiro dá o id do tipo.

const Moveis: GDScript = preload("res://dados/moveis.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const Producao: GDScript = preload("res://base/sim/producao.gd")
const ARQUIVO: String = "res://arte/producao/producao.json"
## As receitas e as máquinas do chefão ficam em arte/cafeteria/chefao.json, e o mapa dele, aqui.
const COMPLEMENTO_DA_CAFETERIA: String = "res://dados/cafeteria.json"
## As caixas e as máquinas dos mapas novos, enquanto a arte deles não chega.
const MAPAS_NOVOS: String = "res://dados/producao_nova.json"
const PASTA: String = "res://arte/producao/%s.png"
const QUEIMADO: String = "queimado"
const NOMES: Dictionary[String, String] = { "farinha": "Farinha", "ovos": "Ovos", "massa": "Massa do bolo", QUEIMADO: "Queimado",
		"tomate": "Tomate", "pizza_crua": "Pizza crua", "cenoura": "Cenoura", "lamina": "Lâmina", "lamina_quente": "Lâmina quente",
		"cabo": "Cabo da espada", "ouro": "Ouro", "ouro_quente": "Ouro quente", "joia": "Joia", "erva": "Erva", "cristal": "Cristal",
		"tela": "Tela", "pe": "Pés da TV", "cupula": "Cúpula", "base": "Base do abajur", "capsula": "Cápsula do microfone",
		"pedestal": "Pedestal", "pano": "Pano", "haste": "Haste", "graos": "Grãos de café", "leite": "Leite",
		"espresso": "Espresso", "croissant_cru": "Croissant cru", "chocolate": "Chocolate", "gelo": "Gelo",
		"mocha": "Mocha", "cafe_frio": "Café frio", "caneca_quebrada": "Caneca quebrada" }
const NOMES_DAS_MAQUINAS: Dictionary[String, String] = { "batedeira": "Batedeira", "forno": "Forno",
		"mesa_preparo": "Mesa de preparo", "oficina": "Bancada da oficina", "fornalha": "Fornalha", "bigorna": "Bigorna", "caldeirao": "Caldeirão",
		"maquina_de_cafe": "Máquina de café", "mesa_de_bebidas": "Mesa de bebidas" }
## Os objetos prontos que não são de um tema. Os da cozinha e os do reino estão em moveis.gd.
const PRONTOS: Dictionary[String, int] = { "mapa_tempo": 6, "bandeirinha": 8, "abajur": 11, "microfone": 16 }
const MODOS: Dictionary[String, int] = { "automatico": Producao.Modo.AUTOMATICO, "segurar": Producao.Modo.SEGURAR, "bater": Producao.Modo.BATER }
## Id do programa -> o nome dele no arquivo.
const PROGRAMAS: Dictionary[int, String] = { 1: "cozinha", 2: "jornal", 3: "esporte", 4: "novela", 5: "show", 6: "reino", 7: "cafeteria" }
## Mapa -> o nome dele no arquivo. Os que não estão aqui ainda não têm caixas.
static var mapas: Dictionary[String, String] = { "mapa_2_estudios": "atual", "metro": "metro", "praia": "praia", "estrada": "estrada", "neve": "neve",
		"castelo": "castelo", "emissora": "emissora", "giratorio": "giratorio", "cafeteria": "cafeteria", "navio": "navio", "gincana": "gincana", "avenida": "avenida", "estacao": "estacao", "circo": "circo", "meia_noite": "meia_noite", "chamas": "chamas", "cobertura": "cobertura" }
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
## Os desenhos provisórios: "itens", "caixas", "baloes" e um por máquina nova -> nome -> caminho.
static var _provisorios: Dictionary = {}


## Ingredientes, peças pela metade e o queimado, no formato de objetos.gd.
static func itens() -> Dictionary[int, Dictionary]:
	var lista: Dictionary[int, Dictionary] = {}
	var tipos: Dictionary[String, int] = _tipos_dos_itens()
	for nome: String in tipos:
		var dados: Dictionary = { "nome": NOMES.get(nome, nome.capitalize()), "sprite": _arquivo("itens", nome), "grande": false, "item": nome }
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
	var candidatas: Array = _ler()["receitas"].filter(func(receita: Dictionary) -> bool:
		return PROGRAMAS.find_key(receita["programa"]) in programas and receita["tema"] == temas.get(receita["programa"]))
	var tenho: Array = _do_mapa(mapa)["caixas"].map(func(caixa: Dictionary) -> String: return caixa["item"])
	# O que uma receita faz pode ser ingrediente de outra: o espresso vai no latte.
	var achou: bool = true
	while achou:
		achou = false
		for receita: Dictionary in candidatas:
			if receita not in lista and _tem_as_caixas(tenho, receita):
				lista.append(receita)
				tenho.append(receita["etapas"][-1]["saida"])
				achou = true
	# Na ordem do arquivo, como antes.
	return _na_ordem(lista)


static func _na_ordem(lista: Array[Dictionary]) -> Array[Dictionary]:
	var ordem: Array[Dictionary] = []
	for receita: Dictionary in _ler()["receitas"]:
		if receita in lista:
			ordem.append(receita)
	return ordem


## Se uma receita deste mapa usa a bancada que fica neste lugar: ela é desenhada como máquina.
static func usa_a_bancada(mapa: String, lugar: Vector2) -> bool:
	return (mapas.has(mapa) and _do_mapa(mapa)["maquinas"].any(func(maquina: Dictionary) -> bool: return maquina["id"] == "oficina" and _lugar(maquina) == lugar)
			and receitas(mapa, PROGRAMAS.keys()).any(func(receita: Dictionary) -> bool:
				return receita["etapas"].any(func(etapa: Dictionary) -> bool: return etapa["maquina"] == "oficina")))


## O tema fixo de um programa neste mapa, ou vazio.
static func tema(mapa: String, programa: int) -> String:
	return _do_mapa(mapa)["temas"].get(PROGRAMAS[programa], "") if mapas.has(mapa) else ""


static func _tem_as_caixas(caixas: Array, receita: Dictionary) -> bool:
	var tenho: Array = caixas.duplicate()
	for etapa: Dictionary in receita["etapas"]:
		if not etapa["entradas"].all(func(nome: String) -> bool: return nome in tenho):
			return false
		tenho.append(etapa["saida"])
	return true


## Os objetos prontos que a equipe faz, em vez de achar no depósito.
static func produzidos(mapa: String, programas: Array) -> Array[int]:
	var lista: Array[int] = []
	for receita: Dictionary in receitas(mapa, programas):
		# O espresso também é ingrediente: é um item, e não um objeto pronto.
		if _objeto(receita["objeto"]) != 0:
			lista.append(_objeto(receita["objeto"]))
	return lista


## Tudo que pode existir por causa das receitas: itens, prontos e o queimado.
static func exemplares(mapa: String, programas: Array) -> Array[int]:
	var lista: Array[int] = []
	var nomes: Array[String] = []
	for receita: Dictionary in receitas(mapa, programas):
		for etapa: Dictionary in receita["etapas"]:
			for nome: String in etapa["entradas"] + [etapa["saida"]]:
				if nome not in nomes and _tipos_dos_itens().has(nome):
					nomes.append(nome)
			if _ler()["maquinas"][etapa["maquina"]].has("queima_apos") and QUEIMADO not in nomes:
				nomes.append(QUEIMADO)
		if _objeto(receita["objeto"]) != 0:
			lista.append(_objeto(receita["objeto"]))
			lista.append_array(copias()[_objeto(receita["objeto"])])
		# O que ele vira ao esfriar ou ao cair também precisa existir.
		for nome: String in [receita["objeto"]] + nomes:
			for vira: String in [_ler()["esfria"].get(nome, {}).get("vira", ""), _ler().get("quebram", {}).get(nome, "")]:
				if vira != "" and vira not in nomes and _tipos_dos_itens().has(vira):
					nomes.append(vira)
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
		var regra: Dictionary = _regra(mapa, maquina["id"])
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
	producao.esfria_no_encaixe = _do_mapa(mapa).get("esfria_no_encaixe", true)
	for fragil: String in _ler().get("quebram", {}):
		producao.quebram[tipo(fragil)] = tipo(_ler()["quebram"][fragil])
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
			lista[id] = { "nome": "Caixa: %s" % NOMES.get(nome, nome), "sprites": { "vazia": _arquivo("caixas", nome) } }
		elif posto is Producao.Lixeira:
			lista[id] = { "nome": "Lixeira", "sprites": { "vazia": PASTA % "maquinas/lixeira" } }
		else:
			for maquina: Dictionary in _do_mapa(mapa)["maquinas"]:
				if _lugar(maquina) == posto.lugar:
					var sprites: Dictionary = {}
					for estado: String in _ler()["maquinas"][maquina["id"]]["sprites"]:
						sprites[estado] = _arquivo("maquinas", _ler()["maquinas"][maquina["id"]]["sprites"][estado])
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
		# Os que não entram em receita, ou só saem de uma, mas vão à mão como item.
		for nome: String in _ler().get("itens_extras", []):
			if nome not in nomes:
				nomes.append(nome)
		for i: int in nomes.size():
			_tipos[nomes[i]] = PRIMEIRO_TIPO + i * ENTRE_TIPOS
	return _tipos


static func _por(producao: Producao, posto: Producao.Posto) -> void:
	producao.postos[producao.postos.size() + 1] = posto


static func _lugar(coisa: Dictionary) -> Vector2:
	return Vector2(coisa["x"], coisa["y"])


static func _do_mapa(mapa: String) -> Dictionary:
	return _ler()["mapas"][mapas[mapa]]


## O nome de um tipo nas receitas, como "espresso" ou "latte", ou vazio.
static func nome_do_tipo(id: int) -> String:
	if _tipos_dos_itens().find_key(id) != null:
		return _tipos_dos_itens().find_key(id)
	for receita: Dictionary in _ler()["receitas"]:
		if _objeto(receita["objeto"]) == id:
			return receita["objeto"]
	return ""


## O balão de um pedido do chefão: o nome do item, ou "pergunta" para quem não sabe o que é.
static func balao(nome: String) -> String:
	_ler()
	return _provisorios["baloes"][nome]


## A regra de uma máquina, com o que o mapa muda nela: o forno da cafeteria queima em outro tempo.
static func _regra(mapa: String, id: String) -> Dictionary:
	return _ler()["maquinas"][id].merged(_do_mapa(mapa).get("regras", {}).get(id, {}), true)


## Um desenho de arte/producao/, ou o provisório que está no lugar dele.
static func _arquivo(pasta: String, nome: String) -> String:
	_ler()
	if nome.begins_with("res://"):
		return nome
	return _provisorios.get(pasta, {}).get(nome, PASTA % ("%s/%s" % [pasta, nome]))


static func _ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
		_juntar_a_cafeteria()
		var novos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(MAPAS_NOVOS))["mapas"]
		for mapa: String in novos:
			_dados["mapas"].get_or_add(mapa, novos[mapa])
	return _dados


## As receitas do chefão entram no fim, para não mudar o id dos ingredientes que já existiam.
static func _juntar_a_cafeteria() -> void:
	var cafeteria: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(COMPLEMENTO_DA_CAFETERIA))
	_provisorios = cafeteria["sprites"]
	for receita: Dictionary in Chefao.receitas():
		# Só as do cardápio da versão de teste.
		if receita["objeto"] not in Chefao.cardapio_todo():
			continue
		_dados["receitas"].append(receita.merged({ "programa": PROGRAMAS[7], "tema": "" }))
	var regras: Dictionary = Chefao.maquinas()
	for id: String in regras:
		if not _dados["maquinas"].has(id):
			_dados["maquinas"][id] = regras[id].merged({ "sprites": _provisorios[id] })
	_dados["mapas"]["cafeteria"] = cafeteria["producao"].merged({ "regras": regras })
	# O mocha só sai da mesa de bebidas, mas vai à mão e ao palco como o espresso.
	_dados["itens_extras"] = ["mocha", Chefao.CAFE_FRIO, Chefao.CANECA_QUEBRADA]
	for quente: String in Chefao.bebidas_quentes():
		_dados["esfria"][quente] = { "vira": Chefao.CAFE_FRIO, "tempo": Chefao.esfria_em() }
	_dados["quebram"] = {}
	for bebida: String in Chefao.bebidas():
		_dados["quebram"][bebida] = Chefao.CANECA_QUEBRADA
