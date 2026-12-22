extends RefCounted
## O volume e a tela cheia, guardados neste PC entre uma partida e outra.

const ARQUIVO: String = "user://preferencias.cfg"
const SECAO: String = "geral"
const VOLUME_INICIAL: float = 0.8

## De 0 a 1.
var volume: float = VOLUME_INICIAL
var tela_cheia: bool = false
var _arquivo: String


func _init(arquivo: String = ARQUIVO) -> void:
	_arquivo = arquivo
	var dados: ConfigFile = ConfigFile.new()
	if dados.load(_arquivo) != OK:
		return
	var volume_salvo: Variant = dados.get_value(SECAO, "volume", VOLUME_INICIAL)
	if volume_salvo is float or volume_salvo is int:
		volume = clampf(volume_salvo, 0.0, 1.0)
	tela_cheia = dados.get_value(SECAO, "tela_cheia", false) is bool and dados.get_value(SECAO, "tela_cheia", false)


func salvar() -> void:
	var dados: ConfigFile = ConfigFile.new()
	dados.set_value(SECAO, "volume", volume)
	dados.set_value(SECAO, "tela_cheia", tela_cheia)
	dados.save(_arquivo)
