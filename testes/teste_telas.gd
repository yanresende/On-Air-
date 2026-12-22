extends "res://testes/caso_de_teste.gd"
## Abre a cena principal e joga um pouco em cada modo. Um erro de script em qualquer desenho ou
## botão aparece aqui, mesmo que as regras estejam certas.

const PRINCIPAL: PackedScene = preload("res://visual/principal.tscn")
const Turno: GDScript = preload("res://tv/turno.gd")
const PORTA: int = 25377

var _tela: Node


func teste_sozinho() -> void:
	_abrir()
	_tela._rede.jogar_sozinho()
	_andar(5)
	_tela._turno.confirmar()
	_conferir_a_partida()


func teste_no_mesmo_pc() -> void:
	_abrir()
	_tela._rede.jogar_no_mesmo_pc()
	_andar(5)
	_tela._mesmo_pc.apertou_pegar(0, true)
	_tela._mesmo_pc.apertou_pegar(-1, true)
	_andar(5)
	_tela._turno.confirmar(1)
	_tela._turno.confirmar(2)
	_conferir_a_partida()


func teste_sala_comum() -> void:
	_abrir()
	_tela._rede.criar(PORTA)
	_andar(5)
	verificar_igual(_tela._turno.fase, Turno.Fase.ESPERANDO, "espera a equipe")
	# Como se outro jogador já tivesse chegado.
	_tela._mostrar_jogadores([1, 2] as Array[int])
	_andar(5)
	_tela._turno.confirmar()
	_tela._turno.receber_pedido(2, [Turno.Pedido.PRONTO, _tela._turno.escolha])
	_conferir_a_partida()


func _abrir() -> void:
	_tela = PRINCIPAL.instantiate()
	_tela.com_steam = false
	(Engine.get_main_loop() as SceneTree).root.add_child(_tela)


func _conferir_a_partida() -> void:
	_andar(5)
	verificar_igual(_tela._turno.fase, Turno.Fase.NO_AR, "a partida começou")
	# Cada um em uma estação, para as dicas aparecerem.
	for lugar: Vector2 in [_tela._predio.camarim.get_center(), _tela._predio.oficina.get_center(),
			_tela._camera.quadro(_tela._partida.tempo()).get_center()]:
		for id: int in _tela._mundo.posicoes:
			_tela._mundo.posicoes[id] = lugar
		_andar(20)
	_tela._mostrar_opcoes()
	_andar(2)
	_tela._opcoes.fechar()
	_andar(2)
	_tela._sair_da_sala()
	_andar(2)
	verificar(_tela._menu.visible and _tela._partida == null, "voltou ao menu")
	_tela.free()


func _andar(passos: int) -> void:
	for i: int in passos:
		_tela._physics_process(1.0 / 60.0)
		_tela._process(1.0 / 60.0)
