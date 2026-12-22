extends Node
## Cena que abre o jogo: menu para criar ou entrar, e a sala depois de conectar.

const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const Opcoes: GDScript = preload("res://base/rede/opcoes.gd")

var _rede: SalaDeRede

@onready var _sala: Node2D = $Sala
@onready var _menu: Control = $Interface/Menu
@onready var _criar: Button = $Interface/Menu/Coluna/Criar
@onready var _endereco: LineEdit = $Interface/Menu/Coluna/Endereco
@onready var _entrar: Button = $Interface/Menu/Coluna/Entrar
@onready var _mensagem: Label = $Interface/Menu/Coluna/Mensagem
@onready var _situacao: Label = $Interface/Situacao


func _ready() -> void:
	_rede = SalaDeRede.new(multiplayer)
	_rede.entrou.connect(_mostrar_sala)
	_rede.jogadores_mudaram.connect(_mostrar_jogadores)
	_rede.saiu.connect(_mostrar_menu)
	_criar.pressed.connect(_rede.criar)
	_entrar.pressed.connect(_pedir_para_entrar)
	_endereco.text_submitted.connect(func(_texto: String) -> void: _pedir_para_entrar())
	_mostrar_menu("")

	var opcoes: Opcoes = Opcoes.ler(OS.get_cmdline_user_args())
	if opcoes.anfitriao:
		_rede.criar()
	elif opcoes.entrar:
		_endereco.text = opcoes.endereco
		_pedir_para_entrar()


func _process(delta: float) -> void:
	_rede.atualizar(delta)


func _pedir_para_entrar() -> void:
	_mensagem.text = "Conectando..."
	_travar_menu(true)
	_rede.entrar(_endereco.text)


func _mostrar_menu(mensagem: String) -> void:
	_sala.hide()
	_situacao.hide()
	_menu.show()
	_mensagem.text = mensagem
	_travar_menu(false)
	_criar.grab_focus()


func _mostrar_sala() -> void:
	_menu.hide()
	_sala.show()
	_situacao.show()


func _mostrar_jogadores(ids: Array[int]) -> void:
	_situacao.text = "%s  |  Jogadores conectados: %d de %d" % [
		"Você é o anfitrião" if _rede.sou_anfitriao() else "Você é o convidado",
		ids.size(), SalaDeRede.MAXIMO_DE_JOGADORES,
	]


func _travar_menu(travado: bool) -> void:
	_criar.disabled = travado
	_entrar.disabled = travado
	_endereco.editable = not travado
