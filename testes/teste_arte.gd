extends "res://testes/caso_de_teste.gd"

const Layout: GDScript = preload("res://dados/layout.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const Programas: GDScript = preload("res://dados/programas.gd")


func teste_todo_objeto_e_programa_tem_arte() -> void:
	for id: int in Objetos.TODOS:
		verificar(ResourceLoader.exists(Objetos.TODOS[id]["sprite"]), "sprite de %s" % Objetos.TODOS[id]["nome"])
	for id: int in Figurinos.TODOS:
		verificar(ResourceLoader.exists(Figurinos.TODOS[id]["sprite"]), "apresentador de %s" % Figurinos.TODOS[id]["nome"])
	for mapa: String in Estudio.MAPAS:
		for movel: Dictionary in Layout.moveis(mapa):
			verificar(ResourceLoader.exists(Layout.SPRITES % movel["sprite"]), movel["sprite"])
	for jogador: Dictionary in Cores.TODOS:
		for lado: String in ["frente", "costas", "esquerda", "direita"]:
			for carga: String in ["", "_carregando"]:
				var nome: String = "personagens/%s_%s%s" % [jogador["sprite"], lado, carga]
				verificar(ResourceLoader.exists(Layout.SPRITES % nome), nome)
	for id: int in Programas.TODOS:
		for parte: String in ["painel", "piso"]:
			verificar(ResourceLoader.exists(Layout.sprite_do_programa(Programas.TODOS[id]["arte"], parte)),
					"%s de %s" % [parte, Programas.TODOS[id]["nome"]])


## A fonte de pixels não tem acentos nem minúsculas. Uma letra que falta sumiria da grade.
func teste_nomes_da_grade_cabem_na_fonte() -> void:
	var fonte: Font = load("res://visual/provisorio/fonte.fnt")
	for programa: Dictionary in Programas.TODOS.values():
		for letra: String in programa["grade"]:
			verificar(fonte.has_char(letra.unicode_at(0)), "%s em %s" % [letra, programa["grade"]])


func teste_medidas_do_estudio() -> void:
	var palco: Rect2 = Rect2(Vector2.ZERO, Layout.tamanho("palco"))
	verificar_igual(Layout.marcas().size(), 3, "três marcas")
	for marca: Vector2 in Layout.marcas().values():
		verificar(palco.has_point(marca), "marca no palco")
	verificar_igual(Layout.tamanho("moldura_ao_vivo"), Ajustes.QUADRO_DA_CAMERA, "a moldura é o quadro da câmera")
	verificar_igual(Layout.tamanho("painel").y, Layout.medida("palco_y_no_modulo"), "palco logo abaixo do painel")
