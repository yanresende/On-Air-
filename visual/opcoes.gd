extends Control
## Volume e tela cheia. Abre no menu e, com Esc, no meio da partida, que não para.

signal fechou
signal quer_sair_da_sala

const Preferencias: GDScript = preload("res://visual/preferencias.gd")

var _preferencias: Preferencias = Preferencias.new()

@onready var _rotulo_do_volume: Label = $Cartao/Coluna/RotuloDoVolume
@onready var _volume: HSlider = $Cartao/Coluna/Volume
@onready var _tela_cheia: Button = $Cartao/Coluna/TelaCheia
@onready var _sair_da_sala: Button = $Cartao/Coluna/SairDaSala
@onready var _voltar: Button = $Cartao/Coluna/Voltar


func _ready() -> void:
	hide()
	_volume.value = _preferencias.volume * 100.0
	_mostrar_volume()
	_volume.value_changed.connect(_mudar_volume)
	_tela_cheia.pressed.connect(alternar_tela_cheia)
	_sair_da_sala.pressed.connect(func() -> void: quer_sair_da_sala.emit())
	_voltar.pressed.connect(fechar)


func abrir(na_sala: bool) -> void:
	_sair_da_sala.visible = na_sala
	_voltar.text = "VOLTAR AO JOGO" if na_sala else "VOLTAR"
	_mostrar_tela_cheia()
	show()
	_voltar.grab_focus()


func fechar() -> void:
	hide()
	fechou.emit()


func quer_tela_cheia() -> bool:
	return _preferencias.tela_cheia


func alternar_tela_cheia() -> void:
	var janela: Window = get_window()
	_preferencias.tela_cheia = janela.mode != Window.MODE_FULLSCREEN
	janela.mode = Window.MODE_FULLSCREEN if _preferencias.tela_cheia else Window.MODE_WINDOWED
	_preferencias.salvar()
	_mostrar_tela_cheia()


func _mudar_volume(valor: float) -> void:
	_preferencias.volume = valor / 100.0
	_preferencias.salvar()
	_mostrar_volume()


func _mostrar_volume() -> void:
	_rotulo_do_volume.text = "VOLUME: %d%%" % roundi(_preferencias.volume * 100.0)
	AudioServer.set_bus_mute(0, _preferencias.volume == 0.0)
	AudioServer.set_bus_volume_db(0, linear_to_db(maxf(_preferencias.volume, 0.01)))


func _mostrar_tela_cheia() -> void:
	_tela_cheia.text = "TELA CHEIA: %s" % ("SIM" if get_window().mode == Window.MODE_FULLSCREEN else "NÃO")
