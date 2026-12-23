extends "res://testes/caso_de_teste.gd"

const Progresso: GDScript = preload("res://tv/progresso.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
## Nunca o arquivo de verdade, que é de quem está rodando os testes.
const ARQUIVO: String = "user://teste_de_progresso.cfg"


func teste_comeca_so_com_a_primeira_fase() -> void:
	var progresso: Progresso = _novo()
	verificar_igual(progresso.abertas(), [Fases.PRIMEIRA] as Array[int], "só a primeira")
	verificar_igual(progresso.proxima_trancada(), 2, "a próxima é a 2")
	_apagar()


func teste_estrelas_abrem_as_fases_e_ficam_guardadas() -> void:
	var progresso: Progresso = _novo()
	progresso.registrar(1, 1)
	verificar(progresso.recorde and progresso.abriram.is_empty(), "uma estrela não abre a fase 2")
	progresso.registrar(1, 2)
	verificar_igual(progresso.abriram, [2] as Array[int], "duas abrem a fase 2")
	verificar_igual(progresso.antes, 1, "o recorde anterior")
	var de_novo: Progresso = Progresso.new(ARQUIVO)
	de_novo.comecar(Progresso.ONLINE)
	verificar_igual(de_novo.melhor(1), 2, "guardado no PC")
	verificar_igual(de_novo.abertas(), [1, 2] as Array[int], "a fase 2 continua aberta")
	_apagar()


func teste_resultado_pior_nao_apaga_o_melhor() -> void:
	var progresso: Progresso = _novo()
	progresso.registrar(1, 3)
	progresso.registrar(1, 1)
	verificar(not progresso.recorde, "não é recorde")
	verificar_igual(progresso.melhor(1), 3, "fica o melhor")
	progresso.registrar(1, 3)
	verificar(not progresso.recorde, "empatar não é recorde")
	_apagar()


## Cada modo tem o seu recorde, mas a mesma fase não soma duas vezes.
func teste_modos_separados_e_uma_soma_so() -> void:
	var progresso: Progresso = _novo()
	progresso.comecar(Progresso.SOZINHO)
	progresso.registrar(1, 2)
	progresso.comecar(Progresso.ONLINE)
	verificar_igual(progresso.melhor(1), 0, "outro modo, outro recorde")
	verificar(progresso.aberta(2), "as estrelas de um modo valem para todos")
	progresso.registrar(1, 3)
	verificar_igual(progresso.total(), 3, "só o melhor da fase")
	progresso.registrar(2, 3)
	verificar_igual(progresso.abriram, [3, 4] as Array[int], "abrem duas de uma vez")
	_apagar()


## As duas janelas de um teste no mesmo PC usam o mesmo arquivo.
func teste_duas_janelas_nao_se_apagam() -> void:
	var uma: Progresso = _novo()
	var outra: Progresso = Progresso.new(ARQUIVO)
	uma.registrar(1, 2)
	outra.registrar(2, 1)
	var de_novo: Progresso = Progresso.new(ARQUIVO)
	verificar_igual([de_novo.melhor(1), de_novo.melhor(2)], [2, 1], "as duas ficaram")
	_apagar()


func teste_opcao_libera_tudo_sem_inventar_estrelas() -> void:
	var progresso: Progresso = _novo()
	progresso.tudo_aberto = true
	verificar_igual(progresso.abertas().size(), Fases.todas.size(), "todas abertas")
	progresso.registrar(1, 2)
	verificar(progresso.abriram.is_empty(), "nada abre se já estava aberto")
	progresso.tudo_aberto = false
	verificar_igual(progresso.abertas(), [1, 2] as Array[int], "as estrelas contaram")
	_apagar()


func teste_arquivo_estragado_nao_atrapalha() -> void:
	_apagar()
	var dados: ConfigFile = ConfigFile.new()
	dados.set_value(Progresso.ONLINE, "fase_1", "muitas")
	dados.set_value(Progresso.ONLINE, "fase_2", 50)
	dados.set_value(Progresso.ONLINE, "fase_3", -4)
	dados.save(ARQUIVO)
	verificar_igual(Progresso.new(ARQUIVO).total(), 3, "só vale até o máximo de uma fase")
	_apagar()


## Dá para abrir cada fase só com as anteriores.
func teste_nenhuma_fase_fica_impossivel() -> void:
	var antes: int = 0
	for fase: int in Fases.todas:
		verificar(Fases.estrelas_para_abrir(fase) <= antes * 3, "dá para abrir a fase %d" % fase)
		antes += 1


func teste_trocar_de_fase_pula_as_trancadas() -> void:
	verificar_igual(Fases.seguinte(1, [1, 3] as Array[int]), 3, "pula a 2")
	verificar_igual(Fases.seguinte(3, [1, 3] as Array[int]), 1, "volta ao começo")
	verificar_igual(Fases.seguinte(1, [1] as Array[int]), 1, "não há outra")


func _novo() -> Progresso:
	_apagar()
	return Progresso.new(ARQUIVO)


func _apagar() -> void:
	if FileAccess.file_exists(ARQUIVO):
		DirAccess.remove_absolute(ARQUIVO)
