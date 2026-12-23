extends "res://testes/caso_de_teste.gd"
## O painel do topo: tudo que ele mostra tem ícone e cabe no lugar.

const Painel: GDScript = preload("res://visual/painel.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const TAMANHO_DO_ICONE: Vector2 = Vector2(16, 16)


func teste_todo_pedido_do_roteiro_tem_icone() -> void:
	var vistos: Dictionary[String, bool] = {}
	for programa: Dictionary in Programas.TODOS.values():
		for id: int in programa["objetos"] + programa.get("moveis", {}).values():
			_conferir_icone(Objetos.TODOS[id], vistos)
	for figurino: Dictionary in Figurinos.TODOS.values():
		_conferir_icone(figurino, vistos)


func teste_os_nomes_e_avisos_cabem() -> void:
	var painel: Painel = Painel.new()
	for id: int in Programas.TODOS:
		var nome: String = Programas.TODOS[id]["grade"]
		verificar(painel._largura(nome) <= Painel.COMPACTO.size.x - 4.0, "cabe no cartão pequeno: %s" % nome)
		verificar(24.0 + painel._largura(nome) < Painel.VAGAS_DOS_OBJETOS[0].x, "não encosta nos ícones: %s" % nome)
	for fase: int in Fases.todas:
		var ficha: Rect2 = painel._area_da_ficha(Painel.AREA_DA_FICHA, fase)
		verificar(painel._largura(Painel._titulo_da_ficha(fase), 2) + Painel.LARGURA_DAS_ESTRELAS + 20.0 <= ficha.size.x, "o nome da fase %d cabe na ficha" % fase)
		# Até o botão de opções, no canto.
		verificar(ficha.position.x >= 0.0 and ficha.end.x <= 860.0, "e a ficha da fase %d cabe na tela" % fase)
		for bloco: int in range(1, Fases.blocos(fase) + 1):
			# O espaço livre entre os dois estúdios de cima.
			verificar(painel._largura(Fases.novidade(fase, bloco)) + 30.0 <= 360.0, "aviso da fase %d, bloco %d" % [fase, bloco])
	painel.free()


func _conferir_icone(de_que: Dictionary, vistos: Dictionary[String, bool]) -> void:
	var icone: String = de_que.get("icone", "")
	verificar(icone != "" and ResourceLoader.exists(icone), "%s tem ícone" % de_que["nome"])
	verificar(not vistos.has(icone), "%s tem um ícone só dele" % de_que["nome"])
	vistos[icone] = true
	if ResourceLoader.exists(icone):
		verificar_igual((load(icone) as Texture2D).get_size(), TAMANHO_DO_ICONE, de_que["nome"])
