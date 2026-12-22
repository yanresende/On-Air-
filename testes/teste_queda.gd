extends "res://testes/caso_com_enet.gd"

const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Partida: GDScript = preload("res://base/rede/partida.gd")
const ITEM: int = 1
const MEIO: Vector2 = Vector2(500, 300)
const SILENCIO_MS: int = 1000

var _anfitriao: SalaDeRede
var _convidado: SalaDeRede
var _mundo: Mundo
var _partida: Partida
var _saidas: Array[int] = []


func teste_convidado_sai_segurando_o_item() -> void:
	var id: int = _comecar_com_item_no_convidado()
	_convidado.sair()
	_esperar(func() -> bool: return not _saidas.is_empty())
	_verificar_item_no_chao(id)
	_anfitriao.sair()


func teste_convidado_cai_sem_avisar() -> void:
	var id: int = _comecar_com_item_no_convidado()
	# Parar de atualizar a conexão é o que acontece se o jogo trava ou a internet cai.
	_apis.remove_at(1)
	_esperar(func() -> bool: return not _saidas.is_empty(), SILENCIO_MS * 4)
	_verificar_item_no_chao(id)
	_fechar([_convidado, _anfitriao])


func teste_anfitriao_sai() -> void:
	_comecar_com_item_no_convidado()
	_anfitriao.sair()
	_esperar(func() -> bool: return not _mensagens.is_empty())
	_verificar_convidado_avisado()


func teste_anfitriao_cai_sem_avisar() -> void:
	_comecar_com_item_no_convidado()
	_apis.remove_at(0)
	_esperar(func() -> bool: return not _mensagens.is_empty(), SILENCIO_MS * 4)
	_anfitriao.sair()
	_verificar_convidado_avisado()


func teste_convidado_volta_para_a_sala() -> void:
	_comecar_com_item_no_convidado()
	_convidado.sair()
	_esperar(func() -> bool: return not _saidas.is_empty())
	_convidado.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return _anfitriao.jogadores().size() == 2 and _convidado.jogadores().size() == 2)
	verificar_igual(_mundo.posicoes.keys(), [1, _convidado.meu_id()], "o mundo tem o anfitrião e o convidado novo")
	verificar_igual(_mundo.objetos.size(), 1, "continua um item só")
	_fechar([_convidado, _anfitriao])


## Devolve o id do convidado.
func _comecar_com_item_no_convidado() -> int:
	_anfitriao = _nova()
	_convidado = _nova()
	_anfitriao.silencio_maximo_ms = SILENCIO_MS
	_convidado.silencio_maximo_ms = SILENCIO_MS
	_mundo = Mundo.new(300.0, 70.0, Rect2(0, 0, 1000, 600), [Vector2(300, 300), MEIO] as Array[Vector2])
	_mundo.adicionar_objeto(ITEM, MEIO)
	_anfitriao.criar(PORTA)
	_partida = Partida.new(1, _mundo, _anfitriao.enviar)
	_anfitriao.jogadores_mudaram.connect(_partida.atualizar_jogadores)
	_anfitriao.jogador_saiu.connect(func(id: int) -> void: _saidas.append(id))
	_convidado.entrar("127.0.0.1", PORTA)
	_esperar(func() -> bool: return _anfitriao.jogadores().size() == 2 and _convidado.jogadores().size() == 2)
	var id_do_convidado: int = _convidado.meu_id()
	_mundo.pegar(id_do_convidado, ITEM)
	verificar_igual(_mundo.objetos[ITEM].dono, id_do_convidado, "o convidado começa com o item")
	return id_do_convidado


func _verificar_item_no_chao(id: int) -> void:
	verificar_igual(_saidas, [id] as Array[int], "o anfitrião é avisado uma vez")
	verificar_igual(_mundo.objetos[ITEM].dono, Mundo.NENHUM, "o item fica livre")
	verificar_igual(_mundo.objetos[ITEM].posicao, MEIO, "o item cai onde o convidado estava")
	verificar_igual(_mundo.posicoes.keys(), [1], "o quadrado do convidado some")
	verificar_igual(_anfitriao.estado, SalaDeRede.Estado.DENTRO, "a sala continua aberta")


func _verificar_convidado_avisado() -> void:
	verificar_igual(_mensagens.size(), 1, "o convidado recebe um aviso")
	verificar_igual(_convidado.estado, SalaDeRede.Estado.FORA, "o convidado sai da sala")
	_convidado.criar(PORTA)
	verificar(_convidado.sou_anfitriao(), "e consegue criar outra sala")
	_convidado.sair()
