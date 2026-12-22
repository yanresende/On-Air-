extends "res://testes/caso_de_teste.gd"

const CENA: String = "res://visual/sala.tscn"


func teste_sala_e_a_cena_principal() -> void:
	verificar_igual(ProjectSettings.get_setting("application/run/main_scene"), CENA,
			"o jogo deve abrir na sala")


func teste_sala_abre() -> void:
	var cena: PackedScene = load(CENA) as PackedScene
	verificar(cena != null, "a cena da sala deve carregar")
	if cena == null:
		return
	var sala: Node = cena.instantiate()
	verificar(sala.has_node("Chao"), "a sala deve ter chão")
	sala.free()
