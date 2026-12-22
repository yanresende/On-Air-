extends "res://testes/caso_de_teste.gd"

const Layout: GDScript = preload("res://dados/layout.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Programas: GDScript = preload("res://dados/programas.gd")


func teste_todo_objeto_e_programa_tem_arte() -> void:
	for id: int in Objetos.TODOS:
		verificar(ResourceLoader.exists(Objetos.TODOS[id]["sprite"]), "sprite de %s" % Objetos.TODOS[id]["nome"])
	for id: int in Programas.TODOS:
		for parte: String in ["painel", "piso"]:
			verificar(ResourceLoader.exists(Layout.sprite_do_programa(Programas.TODOS[id]["arte"], parte)),
					"%s de %s" % [parte, Programas.TODOS[id]["nome"]])


func teste_medidas_do_estudio() -> void:
	var palco: Rect2 = Rect2(Vector2.ZERO, Layout.tamanho("palco"))
	verificar_igual(Layout.marcas().size(), 3, "três marcas")
	for marca: Vector2 in Layout.marcas().values():
		verificar(palco.has_point(marca), "marca no palco")
	verificar_igual(Layout.tamanho("painel").y, Layout.medida("palco_y_no_modulo"), "palco logo abaixo do painel")
