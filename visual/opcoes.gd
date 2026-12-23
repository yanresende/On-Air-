extends Control
## Volumes e tela cheia. Abre no menu e, com Esc, no meio da partida, que só para se não há ninguém pela rede.

signal fechou
signal quer_sair_da_sala

const Preferencias: GDScript = preload("res://visual/preferencias.gd")

var _preferencias: Preferencias = Preferencias.new()

@onready var _rotulo_do_volume: Label = $Cartao/Coluna/RotuloDoVolume
@onready var _volume: HSlider = $Cartao/Coluna/Volume
@onready var _rotulo_da_musica: Label = $Cartao/Coluna/RotuloDaMusica
@onready var _musica: HSlider = $Cartao/Coluna/Musica
@onready var _tela_cheia: Button = $Cartao/Coluna/TelaCheia
@onready var _todas_as_fases: Button = $Cartao/Coluna/TodasAsFases
@onready var _dicas: Button = $Cartao/Coluna/Dicas
@onready var _sair_da_sala: Button = $Cartao/Coluna/SairDaSala
@onready var _voltar: Button = $Cartao/Coluna/Voltar


func _ready() -> void:
	hide()
	_volume.value = _preferencias.volume * 100.0
	_musica.value = _preferencias.musica * 100.0
	_mostrar_volumes()
	_volume.value_changed.connect(_mudar_volume)
	_musica.value_changed.connect(_mudar_musica)
	_tela_cheia.pressed.connect(alternar_tela_cheia)
	_todas_as_fases.pressed.connect(_alternar_fases)
	_dicas.pressed.connect(func() -> void: ligar_dicas(not _preferencias.dicas))
	_sair_da_sala.pressed.connect(func() -> void: quer_sair_da_sala.emit())
	_voltar.pressed.connect(fechar)


func abrir(na_sala: bool, sem_rede: bool = false) -> void:
	_sair_da_sala.text = "SAIR PARA O MENU" if sem_rede else "SAIR DA SALA"
	_sair_da_sala.visible = na_sala
	_voltar.text = "VOLTAR AO JOGO" if na_sala else "VOLTAR"
	_mostrar_tela_cheia()
	_mostrar_fases()
	_mostrar_dicas()
	show()
	_voltar.grab_focus()


func fechar() -> void:
	hide()
	fechou.emit()


func quer_tela_cheia() -> bool:
	return _preferencias.tela_cheia


func todas_as_fases() -> bool:
	return _preferencias.todas_as_fases


func quer_dicas() -> bool:
	return _preferencias.dicas


func ligar_dicas(ligadas: bool) -> void:
	_preferencias.dicas = ligadas
	_preferencias.salvar()
	_mostrar_dicas()


func alternar_tela_cheia() -> void:
	var janela: Window = get_window()
	_preferencias.tela_cheia = janela.mode != Window.MODE_FULLSCREEN
	janela.mode = Window.MODE_FULLSCREEN if _preferencias.tela_cheia else Window.MODE_WINDOWED
	_preferencias.salvar()
	_mostrar_tela_cheia()


func _alternar_fases() -> void:
	_preferencias.todas_as_fases = not _preferencias.todas_as_fases
	_preferencias.salvar()
	_mostrar_fases()


func _mostrar_fases() -> void:
	_todas_as_fases.text = "LIBERAR TODAS AS FASES: %s" % ("SIM" if _preferencias.todas_as_fases else "NÃO")


func _mostrar_dicas() -> void:
	_dicas.text = "DICAS NA FASE 1: %s" % ("SIM" if _preferencias.dicas else "NÃO")


func _mudar_volume(valor: float) -> void:
	_preferencias.volume = valor / 100.0
	_preferencias.salvar()
	_mostrar_volumes()


func _mudar_musica(valor: float) -> void:
	_preferencias.musica = valor / 100.0
	_preferencias.salvar()
	_mostrar_volumes()


func _mostrar_volumes() -> void:
	_rotulo_do_volume.text = "VOLUME: %d%%" % roundi(_preferencias.volume * 100.0)
	_rotulo_da_musica.text = "MÚSICA: %d%%" % roundi(_preferencias.musica * 100.0)
	_ajustar(0, _preferencias.volume)
	_ajustar(AudioServer.get_bus_index(&"Musica"), _preferencias.musica)


func _ajustar(canal: int, volume: float) -> void:
	AudioServer.set_bus_mute(canal, volume == 0.0)
	AudioServer.set_bus_volume_db(canal, linear_to_db(maxf(volume, 0.01)))


func _mostrar_tela_cheia() -> void:
	_tela_cheia.text = "TELA CHEIA: %s" % ("SIM" if get_window().mode == Window.MODE_FULLSCREEN else "NÃO")
