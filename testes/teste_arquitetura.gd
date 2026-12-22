extends "res://testes/caso_de_teste.gd"

const Verificador: GDScript = preload("res://testes/verificador_da_base.gd")


func teste_base_nao_usa_o_resto_do_jogo() -> void:
	verificar(DirAccess.dir_exists_absolute("res://base"), "a pasta base/ deve existir")
	var problemas: Array[String] = Verificador.problemas_na_pasta("res://base")
	verificar(problemas.is_empty(), "\n          ".join(problemas))


func teste_verificador_acha_usos_proibidos() -> void:
	var nomes: Array[String] = ["CameraDeTv"]
	var proibidos: Array[String] = [
		'preload("res://tv/camera.gd")',
		'load("res://dados/objetos.tres")',
		'extends "../../visual/sala.gd"',
		'DirAccess.get_files_at("res://dados")',
		'var camera: CameraDeTv = null',
	]
	for codigo: String in proibidos:
		verificar_igual(Verificador.usos_proibidos(codigo, nomes).size(), 1, codigo)


func teste_verificador_aceita_usos_permitidos() -> void:
	var nomes: Array[String] = ["CameraDeTv"]
	var permitidos: Array[String] = [
		'preload("res://base/sim/jogador.gd")',
		'preload("res://base/sim/dados/x.gd")',
		'var dados: Dictionary = {}',
		'var visual: int = 1',
		'# não usar res://tv/ aqui',
		'var x: CameraDeTvOutra = null',
	]
	for codigo: String in permitidos:
		verificar_igual(Verificador.usos_proibidos(codigo, nomes).size(), 0, codigo)


func teste_verificador_le_class_name() -> void:
	verificar_igual(Verificador.nome_da_classe("class_name Camera\nextends RefCounted"), "Camera", "simples")
	verificar_igual(Verificador.nome_da_classe("@tool class_name Camera extends Node"), "Camera", "com anotação")
	verificar_igual(Verificador.nome_da_classe("# class_name Camera"), "", "comentário")
