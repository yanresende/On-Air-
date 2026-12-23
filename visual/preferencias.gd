extends RefCounted
## Os volumes e a tela cheia, guardados neste PC entre uma partida e outra.

const ARQUIVO: String = "user://preferencias.cfg"
const SECAO: String = "geral"
const VOLUME_INICIAL: float = 0.8
const MUSICA_INICIAL: float = 0.6

## De 0 a 1.
var volume: float = VOLUME_INICIAL
## Só da música, de 0 a 1. Quem joga em chamada de voz pode querer tirar.
var musica: float = MUSICA_INICIAL
var tela_cheia: bool = false
## Abre todas as fases, mesmo sem as estrelas.
var todas_as_fases: bool = false
## As dicas da fase 1. Desligam sozinhas depois da primeira partida completa neste PC.
var dicas: bool = true
var _arquivo: String


func _init(arquivo: String = ARQUIVO) -> void:
	_arquivo = arquivo
	var dados: ConfigFile = ConfigFile.new()
	if dados.load(_arquivo) != OK:
		return
	volume = _de_zero_a_um(dados.get_value(SECAO, "volume", VOLUME_INICIAL), VOLUME_INICIAL)
	musica = _de_zero_a_um(dados.get_value(SECAO, "musica", MUSICA_INICIAL), MUSICA_INICIAL)
	tela_cheia = dados.get_value(SECAO, "tela_cheia", false) is bool and dados.get_value(SECAO, "tela_cheia", false)
	todas_as_fases = dados.get_value(SECAO, "todas_as_fases", false) is bool and dados.get_value(SECAO, "todas_as_fases", false)
	dicas = not dados.get_value(SECAO, "dicas", true) is bool or dados.get_value(SECAO, "dicas", true)


func salvar() -> void:
	var dados: ConfigFile = ConfigFile.new()
	dados.set_value(SECAO, "volume", volume)
	dados.set_value(SECAO, "musica", musica)
	dados.set_value(SECAO, "tela_cheia", tela_cheia)
	dados.set_value(SECAO, "todas_as_fases", todas_as_fases)
	dados.set_value(SECAO, "dicas", dicas)
	dados.save(_arquivo)


static func _de_zero_a_um(salvo: Variant, inicial: float) -> float:
	return clampf(salvo, 0.0, 1.0) if salvo is float or salvo is int else inicial
