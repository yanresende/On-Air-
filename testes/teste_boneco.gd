extends "res://testes/caso_de_teste.gd"

const Boneco: GDScript = preload("res://visual/boneco.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const Layout: GDScript = preload("res://dados/layout.gd")


## Um sprite novo fora do molde seria recortado no lugar errado.
func teste_sprites_seguem_o_molde() -> void:
	var caminhos: Array[String] = []
	for figurino: Dictionary in Figurinos.TODOS.values():
		caminhos.append(figurino["sprite"])
	for jogador: Dictionary in Cores.TODOS:
		for lado: String in ["frente", "costas", "esquerda", "direita"]:
			for carga: String in ["", "_carregando"]:
				caminhos.append(Layout.SPRITES % ("personagens/%s_%s%s" % [jogador["sprite"], lado, carga]))
	for caminho: String in caminhos:
		var imagem: Image = (load(caminho) as Texture2D).get_image()
		verificar_igual(Vector2(imagem.get_size()), Boneco.TAMANHO, "tamanho de %s" % caminho)
		var pernas: Rect2 = Boneco.PERNA_ESQUERDA.merge(Boneco.PERNA_DIREITA)
		var fora: int = 0
		for y: int in range(int(Boneco.CINTURA), imagem.get_height()):
			for x: int in imagem.get_width():
				fora += int(imagem.get_pixel(x, y).a > 0.0 and not pernas.has_point(Vector2(x, y)))
		verificar_igual(fora, 0, "só as pernas abaixo da cintura em %s" % caminho)


func teste_um_pe_sempre_no_chao() -> void:
	for de_lado: bool in [false, true]:
		var levantados: Dictionary[String, bool] = {}
		for quadro: int in Boneco.PASSOS:
			var pose: Boneco.Pose = Boneco.andando(quadro * Boneco.PIXELS_POR_QUADRO + 1.0, de_lado)
			verificar(pose.esquerda.y == 0.0 or pose.direita.y == 0.0, "um pé no chão")
			if pose.esquerda.y < 0.0:
				levantados["esquerda"] = true
			if pose.direita.y < 0.0:
				levantados["direita"] = true
		verificar_igual(levantados.size(), 2, "os dois pés se revezam")
