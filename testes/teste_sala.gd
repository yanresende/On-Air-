extends "res://testes/caso_de_teste.gd"

const PRINCIPAL: String = "res://visual/principal.tscn"


func teste_jogo_abre_na_cena_principal() -> void:
	verificar_igual(ProjectSettings.get_setting("application/run/main_scene"), PRINCIPAL,
			"cena que abre o jogo")


func teste_cena_principal_tem_menu_e_sala() -> void:
	var cena: PackedScene = load(PRINCIPAL) as PackedScene
	verificar(cena != null, "a cena principal deve carregar")
	if cena == null:
		return
	var principal: Node = cena.instantiate()
	verificar(principal.has_node("Interface/Menu"), "deve ter o menu")
	verificar(principal.has_node("Sala/Mapa"), "deve ter a sala com o mapa")
	principal.free()
