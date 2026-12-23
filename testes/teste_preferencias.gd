extends "res://testes/caso_de_teste.gd"

const Preferencias: GDScript = preload("res://visual/preferencias.gd")
## Nunca o arquivo de verdade, que é de quem está rodando os testes.
const ARQUIVO: String = "user://teste_de_preferencias.cfg"


func teste_guarda_e_le_de_novo() -> void:
	_apagar()
	var preferencias: Preferencias = Preferencias.new(ARQUIVO)
	verificar_igual(preferencias.volume, Preferencias.VOLUME_INICIAL, "volume inicial")
	verificar_igual(preferencias.tela_cheia, false, "começa em janela")
	preferencias.volume = 0.3
	preferencias.musica = 0.0
	preferencias.tela_cheia = true
	verificar_igual(preferencias.dicas, true, "as dicas começam ligadas")
	preferencias.todas_as_fases = true
	preferencias.dicas = false
	preferencias.salvar()
	var de_novo: Preferencias = Preferencias.new(ARQUIVO)
	verificar_igual(de_novo.volume, 0.3, "volume guardado")
	verificar_igual(de_novo.musica, 0.0, "música desligada")
	verificar_igual(de_novo.tela_cheia, true, "tela cheia guardada")
	verificar_igual(de_novo.todas_as_fases, true, "fases liberadas guardadas")
	verificar_igual(de_novo.dicas, false, "dicas desligadas guardadas")
	_apagar()


func teste_arquivo_estragado_nao_atrapalha() -> void:
	var dados: ConfigFile = ConfigFile.new()
	dados.set_value(Preferencias.SECAO, "volume", "alto")
	dados.set_value(Preferencias.SECAO, "tela_cheia", 7)
	dados.save(ARQUIVO)
	var preferencias: Preferencias = Preferencias.new(ARQUIVO)
	verificar_igual(preferencias.volume, Preferencias.VOLUME_INICIAL, "volume inicial")
	verificar_igual(preferencias.tela_cheia, false, "em janela")
	dados.set_value(Preferencias.SECAO, "volume", 50)
	dados.save(ARQUIVO)
	verificar_igual(Preferencias.new(ARQUIVO).volume, 1.0, "nunca acima do máximo")
	_apagar()


func _apagar() -> void:
	if FileAccess.file_exists(ARQUIVO):
		DirAccess.remove_absolute(ARQUIVO)
