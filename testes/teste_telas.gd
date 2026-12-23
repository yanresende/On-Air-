extends "res://testes/caso_de_teste.gd"
## Abre a cena principal e joga um pouco em cada modo. Um erro de script em qualquer desenho ou
## botão aparece aqui, mesmo que as regras estejam certas.

const PRINCIPAL: PackedScene = preload("res://visual/principal.tscn")
const Turno: GDScript = preload("res://tv/turno.gd")
const Progresso: GDScript = preload("res://tv/progresso.gd")
const PORTA: int = 25377
const Preferencias: GDScript = preload("res://visual/preferencias.gd")
const Registro: GDScript = preload("res://tv/registro.gd")
const PREFERENCIAS: String = "user://teste_de_telas_preferencias.cfg"
const ARQUIVO: String = "user://teste_de_telas.cfg"
const REGISTRO: String = "user://teste_de_telas_partidas.txt"

var _tela: Node


func teste_sozinho() -> void:
	_abrir()
	_tela._rede.jogar_sozinho()
	_entrar_na_fase()
	_tela._turno.confirmar()
	_conferir_a_partida()


func teste_no_mesmo_pc() -> void:
	_abrir()
	_tela._rede.jogar_no_mesmo_pc()
	_andar(5)
	_tela._mesmo_pc.apertou_pegar(0, true)
	_tela._mesmo_pc.apertou_pegar(-1, true)
	_entrar_na_fase()
	_tela._turno.confirmar(1)
	_tela._turno.confirmar(2)
	_conferir_a_partida()


func teste_sala_comum() -> void:
	_abrir()
	_tela._rede.criar(PORTA)
	_entrar_na_fase()
	verificar_igual(_tela._turno.fase, Turno.Fase.ESPERANDO, "espera a equipe")
	# Como se outro jogador já tivesse chegado.
	_tela._mostrar_jogadores([1, 2] as Array[int])
	_andar(5)
	_tela._turno.confirmar()
	_tela._turno.receber_pedido(2, [Turno.Pedido.PRONTO, _tela._turno.escolha])
	_conferir_a_partida()


## O convidado sabe que a partida começou antes de receber o primeiro bloco.
func teste_dicas_esperam_o_primeiro_bloco() -> void:
	_abrir()
	_tela._rede.jogar_sozinho()
	_entrar_na_fase()
	_tela._turno.fase = Turno.Fase.NO_AR
	verificar_igual(_tela._turno.bloco, 0, "ainda sem bloco")
	_tela._mostrar_dicas(_tela._mundo.posicoes, 0.1)
	verificar_igual(_tela._desenho_das_dicas._dica, -1, "sem dica e sem erro")
	_tela._sair_da_sala()
	_tela.free()


func teste_resultado_guarda_as_estrelas_e_abre_a_fase() -> void:
	_apagar()
	Progresso.new(ARQUIVO).registrar(2, 1)
	_abrir()
	# Se quem roda os testes liberou todas as fases, aqui elas continuam trancadas.
	_tela._progresso.tudo_aberto = false
	_tela._rede.jogar_sozinho()
	_tela._turno._segundos_por_bloco = 1.0
	_entrar_na_fase()
	_tela._turno.confirmar()
	_andar(10)
	verificar(_tela._desenho_das_dicas._dica != -1, "a primeira partida tem dicas")
	verificar(_tela._opcoes.quer_dicas(), "ligadas até terminar")
	_andar(300)
	verificar(not _tela._opcoes.quer_dicas(), "desligam sozinhas depois da primeira")
	verificar_igual(_tela._turno.fase, Turno.Fase.RESULTADO, "a partida terminou")
	verificar(_tela._progresso.recorde, "é recorde")
	verificar_igual(_tela._progresso.abriram, [2] as Array[int], "a fase 2 abriu")
	# O mesmo botão que começa a partida sai do resultado.
	_tela._turno.confirmar()
	_andar(5)
	verificar(_tela._desenho_da_cidade.visible and not _tela._sala.visible, "voltou à cidade")
	verificar(_tela._desenho_da_cidade._abrindo.has(2), "a rua abre na frente de todos")
	verificar_igual(_tela._turno.fase, Turno.Fase.INICIO, "o resultado ficou para trás")
	_tela.free()
	var de_novo: Progresso = Progresso.new(ARQUIVO)
	de_novo.comecar(Progresso.SOZINHO)
	verificar(de_novo.melhor(1) >= 1, "guardado no modo certo")
	_apagar()


func _apagar() -> void:
	for arquivo: String in [ARQUIVO, REGISTRO]:
		if FileAccess.file_exists(arquivo):
			DirAccess.remove_absolute(arquivo)


func _abrir() -> void:
	_tela = PRINCIPAL.instantiate()
	_tela.com_steam = false
	_tela._progresso = Progresso.new(ARQUIVO)
	_tela._registro = Registro.new(REGISTRO)
	# Terminar uma partida desliga as dicas: nunca no arquivo de quem roda os testes.
	if FileAccess.file_exists(PREFERENCIAS):
		DirAccess.remove_absolute(PREFERENCIAS)
	_tela.get_node("Interface/Opcoes")._preferencias = Preferencias.new(PREFERENCIAS)
	(Engine.get_main_loop() as SceneTree).root.add_child(_tela)


## Da cidade, com a buzina e as placas de todas as fases, para a fase 1.
func _entrar_na_fase() -> void:
	_andar(5)
	verificar(_tela._desenho_da_cidade.visible, "começa na cidade")
	_tela._turno.buzinar()
	for fase: int in [4, 3, 2, 1]:
		_tela._cidade.posicao = _tela.Cidade.obra(fase)
		_tela._mostrar_cidade(0.1)
	_tela._cidade.posicao = Vector2(200, 410)
	_tela._turno.entrar_na_fase(1)
	_andar(5)
	verificar(_tela._sala.visible and not _tela._desenho_da_cidade.visible, "entrou na fase")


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
