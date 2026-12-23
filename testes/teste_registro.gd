extends "res://testes/caso_com_turno.gd"
## O arquivo com os números de cada partida.

const Registro: GDScript = preload("res://tv/registro.gd")
## Nunca o arquivo de verdade, que é de quem está rodando os testes.
const ARQUIVO: String = "user://teste_de_registro.txt"

var _registro: Registro


func teste_uma_partida_vira_um_texto() -> void:
	_comecar()
	_jogar_ate(Turno.Fase.RESULTADO)
	var texto: String = _ler()
	verificar(texto.contains("Fase 1, Estreia") and texto.contains("jogadores: 2, online"), "a fase e a equipe: %s" % texto)
	verificar(texto.contains("audiência média %.1f, %d estrela" % [_turnos[1].media, _turnos[1].estrelas]), "o resultado")
	verificar_igual(texto.count("  Bloco "), 4, "um por bloco")
	verificar(texto.contains("itens ao entrar no ar: 0 de 6 (nunca ficou completo)"), "ninguém montou nada")
	verificar_igual(texto.count("jogador 1: 60 s, jogador 2: 60 s"), 4, "e os dois ficaram parados, um bloco de cada vez")
	_apagar()


func teste_as_partidas_se_acumulam() -> void:
	_comecar()
	_jogar_ate(Turno.Fase.RESULTADO)
	_voltar_a_fase()
	_confirmar_todos()
	_andar_e_anotar(10)
	_turnos[1].atualizar_jogadores([1] as Array[int])
	_andar_e_anotar(10)
	var texto: String = _ler()
	verificar_igual(texto.count("Fase 1, Estreia"), 2, "as duas no mesmo arquivo")
	verificar_igual(texto.count("INTERROMPIDA"), 1, "e a segunda foi interrompida")
	_apagar()


func teste_quem_anda_ou_usa_algo_nao_esta_parado() -> void:
	_comecar()
	_andar_e_anotar(5)
	for i: int in 120:
		_mundos[1].posicoes[1] += Vector2(1, 0)
		_registro.passo(_partidas[1].tempo(), Partida.PASSO, _mundos[1], { 1: Mundo.NENHUM, 2: Estudio.USO_OFICINA } as Dictionary[int, int])
	verificar(_registro._bloco.parados[0] < 0.2, "quem anda: %s" % _registro._bloco.parados)
	verificar(_registro._bloco.parados[1] < 0.2, "quem usa algo")
	for i: int in 120:
		_registro.passo(_partidas[1].tempo(), Partida.PASSO, _mundos[1], {} as Dictionary[int, int])
	verificar(absf(_registro._bloco.parados[0] - 2.0) < 0.1, "dois segundos parado")
	_apagar()


func teste_o_cenario_completo_conta_antes_e_depois() -> void:
	_comecar()
	_andar_e_anotar(5)
	var turno: Turno = _turnos[1]
	var bloco: Registro.Bloco = _registro._bloco
	turno.prontos_agora = Programas.partes(turno.programa)
	turno.prontos_no_proximo = Programas.partes(turno.proximo_programa)
	_registro._anotar(bloco.entrou_em + 7.0, 0.0)
	verificar(absf(bloco.atraso - 7.0) < 0.01, "sete segundos depois: %s" % bloco.atraso)
	verificar(absf(_registro._proximo_completo_em - bloco.entrou_em - 7.0) < 0.01, "o próximo já está completo")
	turno.prontos_no_proximo -= 1
	_registro._anotar(bloco.entrou_em + 8.0, 0.0)
	verificar_igual(_registro._proximo_completo_em, Registro.NUNCA, "alguém tirou um item")
	_apagar()


func _comecar() -> void:
	_apagar()
	_ligar_turnos(2, 0, 0.0)
	_registro = Registro.new(ARQUIVO)
	_registro.acompanhar(_turnos[1])


func _andar_e_anotar(passos: int) -> void:
	for i: int in passos:
		_andar_com_turno(1)
		_registro.passo(_partidas[1].tempo(), Partida.PASSO, _mundos[1], _partidas[1].usos())


func _jogar_ate(fase: int) -> void:
	for i: int in 60 * 300:
		_andar_e_anotar(1)
		if _turnos[1].fase == fase:
			return
	verificar(false, "a partida não acabou")


func _ler() -> String:
	return FileAccess.get_file_as_string(ARQUIVO)


func _apagar() -> void:
	if FileAccess.file_exists(ARQUIVO):
		DirAccess.remove_absolute(ARQUIVO)
