extends RefCounted
## Os números do chefão da cafeteria, lidos de arte/cafeteria/chefao.json. As regras estão em
## arte/cafeteria/CAFETERIA.md. As listas do arquivo vão de 1 a 4 jogadores, e os atos de 1 a 3.

const ARQUIVO: String = "res://arte/cafeteria/chefao.json"
## Itens que não entram em receita: o que o café vira ao esfriar e a caneca que cai.
const CAFE_FRIO: String = "cafe_frio"
const CANECA_QUEBRADA: String = "caneca_quebrada"
## O que o crítico come junto com a bebida.
const COMIDA: String = "croissant"
## A marca do balcão, onde fica a máquina de espresso que quebra.
const MARCA_DO_BALCAO: int = 1
## Até onde, da base do balcão, o botão de usar conserta a máquina em vez de atuar.
const ALCANCE_DO_BALCAO: float = 52.0
## A segunda vaga em cima de um móvel fica este tanto ao lado da primeira. O crítico precisa dela.
const AO_LADO: Vector2 = Vector2(-24, 0)

static var _dados: Dictionary = {}


static func atos() -> int:
	return _ler()["atos"].size()


## Um ato, de 1 a atos().
static func ato(numero: int) -> Dictionary:
	return _ler()["atos"][clampi(numero, 1, atos()) - 1]


static func segundos(jogadores: int, numero: int) -> float:
	return float(_por_equipe(ato(numero)["segundos"], jogadores))


## Antes do primeiro ato, para montar os móveis.
static func preparo(jogadores: int) -> float:
	return float(_por_equipe(_ler()["preparo"], jogadores))


## O intervalo comercial entre dois atos.
static func intervalo(jogadores: int) -> float:
	return float(_por_equipe(_ler()["intervalo_comercial"], jogadores))


## Quantos pedidos esperam a câmera ao mesmo tempo.
static func pedidos_abertos(jogadores: int, numero: int) -> int:
	return int(_por_equipe(ato(numero)["pedidos_abertos"], jogadores))


## Quanto a câmera espera antes de chegar a um pedido novo.
static func prazo(jogadores: int) -> float:
	return float(_por_equipe(_ler()["pedido"]["camera_so_volta_depois_de"], jogadores))


## A pausa entre o cliente comer e pedir de novo.
static func novo_pedido_apos() -> float:
	return float(_ler()["pedido"]["novo_pedido_apos"])


## Os nomes do que pode ser pedido neste ato, como nas receitas.
static func cardapio(numero: int) -> Array[String]:
	var lista: Array[String] = []
	lista.assign(ato(numero)["cardapio"])
	return lista


## Tudo o que algum ato pede.
static func cardapio_todo() -> Array[String]:
	var lista: Array[String] = []
	for numero: int in range(1, atos() + 1):
		for nome: String in cardapio(numero):
			if nome not in lista:
				lista.append(nome)
	return lista


## As receitas e as máquinas, no formato de arte/producao/producao.json.
static func receitas() -> Array:
	return _ler()["receitas"]


static func maquinas() -> Dictionary:
	return _ler()["maquinas"]


## Quantos segundos o café fica quente com uma equipe. Sozinho, o dobro, como o resto da produção.
static func esfria_em() -> float:
	return float(_por_equipe(_ler()["esfria_em"], 2))


## As bebidas que esfriam e as que quebram ao cair: as quentes, o café gelado e o café frio.
static func bebidas_quentes() -> Array[String]:
	var lista: Array[String] = []
	lista.assign(_ler()["bebidas_quentes"])
	return lista


static func bebidas() -> Array[String]:
	return bebidas_quentes() + ["cafe_gelado", CAFE_FRIO] as Array[String]


## Se a máquina do balcão quebra, se o cachorro aparece e se o crítico vem neste ato.
static func tem_quebra(numero: int) -> bool:
	return ato(numero)["quebra"]


static func tem_cachorro(numero: int) -> bool:
	return ato(numero)["cachorro"]


static func tem_critico(numero: int) -> bool:
	return ato(numero)["critico"]


## O número da marca do crítico.
static func marca_do_critico() -> int:
	return int(_ler()["critico"]["marca"])


## Quantas vezes a câmera para em outra marca, no máximo, antes de voltar ao crítico.
static func paradas_antes_do_critico() -> int:
	return int(_ler()["critico"]["no_maximo_outras_paradas_entre_visitas"])


## A quebra: "a_cada" é [mínimo, máximo] entre uma e outra, por equipe; "nunca_nos_primeiros" e
## "nunca_nos_ultimos" contam do começo e do fim do ato; "aviso" é quanto ela avisa antes.
static func quebra(jogadores: int) -> Dictionary:
	var regras: Dictionary = _ler()["quebra"].duplicate()
	regras["a_cada"] = _por_equipe(regras["a_cada"], jogadores)
	return regras


static func estrelas_para_vencer() -> int:
	return int(_ler()["estrelas_para_vencer"])


static func _por_equipe(lista: Array, jogadores: int) -> Variant:
	return lista[clampi(jogadores, 1, lista.size()) - 1]


static func _ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	return _dados
