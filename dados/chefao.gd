extends RefCounted
## Os números do chefão da cafeteria, lidos de arte/cafeteria/chefao.json. As regras estão em
## arte/cafeteria/CAFETERIA.md. As listas do arquivo vão de 1 a 4 jogadores.
##
## Versão de teste (etapas 1 e 2 de arte/PEDIDO_CHEFOES.md): só o segundo ato, com os 3 móveis montados.
## Com café que esfria, quebra da máquina, bebida que cai e cachorro. Sem crítico nem intervalo.

const ARQUIVO: String = "res://arte/cafeteria/chefao.json"
## O ato que a versão de teste joga, de 1 a 3.
const ATO_DO_TESTE: int = 2
## O cardápio da versão de teste: o do segundo ato e o mocha, que é do terceiro, para já poder testá-lo.
const CARDAPIO_DO_TESTE: Array[String] = ["espresso", "latte", "cafe_gelado", "mocha", "croissant"]
## Itens que não entram em receita: o que o café vira ao esfriar e a caneca que cai.
const CAFE_FRIO: String = "cafe_frio"
const CANECA_QUEBRADA: String = "caneca_quebrada"
## Na versão de teste os móveis já estão montados: a preparação só dá tempo de cada um ir ao seu posto.
const PREPARO_DO_TESTE: float = 10.0
## A marca do balcão, onde fica a máquina de espresso que quebra.
const MARCA_DO_BALCAO: int = 1
## Até onde, da base do balcão, o botão de usar conserta a máquina em vez de atuar.
const ALCANCE_DO_BALCAO: float = 52.0

static var _dados: Dictionary = {}


## O ato que se joga agora.
static func ato() -> Dictionary:
	return _ler()["atos"][ATO_DO_TESTE - 1]


static func segundos(jogadores: int) -> float:
	return float(_por_equipe(ato()["segundos"], jogadores))


## Quantos pedidos esperam a câmera ao mesmo tempo.
static func pedidos_abertos(jogadores: int) -> int:
	return int(_por_equipe(ato()["pedidos_abertos"], jogadores))


## Quanto a câmera espera antes de chegar a um pedido novo.
static func prazo(jogadores: int) -> float:
	return float(_por_equipe(_ler()["pedido"]["camera_so_volta_depois_de"], jogadores))


## A pausa entre o cliente comer e pedir de novo.
static func novo_pedido_apos() -> float:
	return float(_ler()["pedido"]["novo_pedido_apos"])


## Os nomes do que pode ser pedido, como nas receitas.
static func cardapio() -> Array[String]:
	return CARDAPIO_DO_TESTE.duplicate()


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


## Se a máquina do balcão quebra e se o cachorro aparece no ato que se joga.
static func tem_quebra() -> bool:
	return ato()["quebra"]


static func tem_cachorro() -> bool:
	return ato()["cachorro"]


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
