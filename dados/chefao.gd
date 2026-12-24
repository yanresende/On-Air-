extends RefCounted
## Os números do chefão da cafeteria, lidos de arte/cafeteria/chefao.json. As regras estão em
## arte/cafeteria/CAFETERIA.md. As listas do arquivo vão de 1 a 4 jogadores.
##
## Versão de teste (etapa 1 de arte/PEDIDO_CHEFOES.md): só o segundo ato, com os 3 móveis montados e
## um cardápio menor. Sem café que esfria, quebra, cachorro, crítico nem intervalo.

const ARQUIVO: String = "res://arte/cafeteria/chefao.json"
## O ato que a versão de teste joga, de 1 a 3.
const ATO_DO_TESTE: int = 2
## O cardápio da versão de teste, no lugar do do ato.
const CARDAPIO_DO_TESTE: Array[String] = ["espresso", "latte", "croissant"]
## Na versão de teste os móveis já estão montados: a preparação só dá tempo de cada um ir ao seu posto.
const PREPARO_DO_TESTE: float = 10.0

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


static func estrelas_para_vencer() -> int:
	return int(_ler()["estrelas_para_vencer"])


static func _por_equipe(lista: Array, jogadores: int) -> Variant:
	return lista[clampi(jogadores, 1, lista.size()) - 1]


static func _ler() -> Dictionary:
	if _dados.is_empty():
		_dados = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO))
	return _dados
