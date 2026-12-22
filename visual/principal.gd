extends Node
## Cena que abre o jogo: menu para criar ou entrar, e a sala depois de conectar.

const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const Opcoes: GDScript = preload("res://base/rede/opcoes.gd")
const Partida: GDScript = preload("res://base/rede/partida.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Jogadores: GDScript = preload("res://visual/jogadores.gd")
const Objetos: GDScript = preload("res://visual/objetos.gd")
const ID_DO_ITEM: int = 1

var _rede: SalaDeRede
var _comandos: Comandos = Comandos.new()
## Existe só enquanto o jogador está em uma sala.
var _partida: Partida
var _texto_da_rede_ruim: String = ""

@onready var _sala: Node2D = $Sala
@onready var _jogadores: Jogadores = $Sala/Jogadores
@onready var _objetos: Objetos = $Sala/Objetos
@onready var _menu: Control = $Interface/Menu
@onready var _criar: Button = $Interface/Menu/Coluna/Criar
@onready var _endereco: LineEdit = $Interface/Menu/Coluna/Endereco
@onready var _entrar: Button = $Interface/Menu/Coluna/Entrar
@onready var _mensagem: Label = $Interface/Menu/Coluna/Mensagem
@onready var _situacao: Label = $Interface/Situacao
@onready var _aviso: Label = $Interface/Aviso


func _ready() -> void:
	_rede = SalaDeRede.new(multiplayer)
	_rede.entrou.connect(_comecar_partida)
	_rede.jogadores_mudaram.connect(_mostrar_jogadores)
	_rede.jogador_saiu.connect(_avisar_saida)
	_rede.mensagem_recebida.connect(_receber)
	_rede.saiu.connect(_mostrar_menu)
	_criar.pressed.connect(_rede.criar)
	_entrar.pressed.connect(_pedir_para_entrar)
	_endereco.text_submitted.connect(func(_texto: String) -> void: _pedir_para_entrar())
	_mostrar_menu("")

	var opcoes: Opcoes = Opcoes.ler(OS.get_cmdline_user_args())
	if opcoes.atraso > 0.0 or opcoes.perda > 0.0:
		_rede.simular_rede_ruim(opcoes.atraso, opcoes.perda, randi())
		_texto_da_rede_ruim = "  |  Rede simulada: %d ms, %s%%" % [opcoes.atraso, opcoes.perda]
	if opcoes.anfitriao:
		_rede.criar()
	elif opcoes.entrar:
		_endereco.text = opcoes.endereco
		_pedir_para_entrar()


func _process(delta: float) -> void:
	_rede.atualizar(delta)
	if _partida != null:
		_partida.avancar_tela(delta)
		var posicoes: Dictionary[int, Vector2] = _partida.posicoes_na_tela(
				Engine.get_physics_interpolation_fraction())
		_jogadores.mostrar(posicoes, _rede.meu_id())
		_objetos.mostrar(_partida.objetos(), posicoes, _partida.objeto_ao_alcance())


func _physics_process(_delta: float) -> void:
	if _partida != null:
		_partida.passo(_comandos.direcao(), _comandos.apertou_pegar_ou_soltar())


func _receber(de: int, mensagem: Array) -> void:
	if _partida != null:
		_partida.receber(de, mensagem)


func _pedir_para_entrar() -> void:
	_mensagem.text = "Conectando..."
	_travar_menu(true)
	_rede.entrar(_endereco.text)


func _mostrar_menu(mensagem: String) -> void:
	_partida = null
	_sala.hide()
	_situacao.hide()
	_aviso.hide()
	_menu.show()
	_mensagem.text = mensagem
	_travar_menu(false)
	_criar.grab_focus()


func _comecar_partida() -> void:
	var area: Rect2 = Ajustes.CHAO.grow(-Ajustes.TAMANHO_DO_JOGADOR / 2.0)
	var mundo: Mundo = Mundo.new(Ajustes.VELOCIDADE_DO_JOGADOR, Ajustes.ALCANCE, area,
			Ajustes.PONTOS_DE_ENTRADA)
	# O convidado recebe os objetos do anfitrião.
	if _rede.sou_anfitriao():
		mundo.adicionar_objeto(ID_DO_ITEM, Ajustes.POSICAO_DO_ITEM)
	_partida = Partida.new(_rede.meu_id(), mundo, _rede.enviar)
	_menu.hide()
	_sala.show()
	_situacao.show()


func _mostrar_jogadores(ids: Array[int]) -> void:
	_partida.atualizar_jogadores(ids)
	if ids.size() == SalaDeRede.MAXIMO_DE_JOGADORES:
		_aviso.hide()
	_situacao.text = "%s  |  Jogadores conectados: %d de %d" % [
		"Você é o anfitrião" if _rede.sou_anfitriao() else "Você é o convidado",
		ids.size(), SalaDeRede.MAXIMO_DE_JOGADORES,
	] + _texto_da_rede_ruim


func _avisar_saida(_id: int) -> void:
	_aviso.text = "O outro jogador saiu ou a conexão dele caiu. A sala continua aberta."
	_aviso.show()


func _travar_menu(travado: bool) -> void:
	_criar.disabled = travado
	_entrar.disabled = travado
	_endereco.editable = not travado
