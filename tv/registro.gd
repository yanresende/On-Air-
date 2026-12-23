extends RefCounted
## Anota os números de cada partida em um arquivo de texto deste PC, para acertar o equilíbrio.
## Só em quem conduz o turno. Não guarda nomes nem contas: cada pessoa é o número da vaga dela.

const Turno: GDScript = preload("res://tv/turno.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const ARQUIVO: String = "user://partidas.txt"
## Quem anda menos que isto em um passo, em pixels, está parado.
const ANDOU: float = 0.5
const NUNCA: float = -1.0


class Bloco:
	var numero: int
	var programa: int
	var segundos: float
	var entrou_em: float = NUNCA
	## Quantos itens estavam no palco ao entrar no ar.
	var prontos: int = 0
	## Desde quando o cenário está completo. NUNCA se falta algo.
	var completo_em: float = NUNCA
	## Quantos segundos depois de entrar no ar ele ficou completo pela primeira vez.
	var atraso: float = NUNCA
	var folga: float = NUNCA
	var tela_preta: float = 0.0
	var fora_do_ar: float = 0.0
	var audiencia_antes: float = 0.0
	var audiencia_depois: float = 0.0
	var flagrantes: int = 0
	## Vaga -> o maior tempo seguido sem andar nem usar nada.
	var parados: Dictionary[int, float] = {}


var _arquivo: String
var _turno: Turno
var _bloco: Bloco
var _linhas: PackedStringArray = []
var _fase_anterior: int = Turno.Fase.ESPERANDO
var _fase_do_mapa: int
var _equipe: int = 0
## Desde quando o cenário do próximo bloco está completo.
var _proximo_completo_em: float = NUNCA
## Jogador -> onde estava e há quanto tempo não faz nada.
var _lugares: Dictionary[int, Vector2] = {}
var _quietos: Dictionary[int, float] = {}


func _init(arquivo: String = ARQUIVO) -> void:
	_arquivo = arquivo


## Uma sala nova tem um turno novo.
func acompanhar(turno: Turno) -> void:
	_turno = turno
	_bloco = null
	_linhas.clear()
	_fase_anterior = Turno.Fase.ESPERANDO
	_turno.flagrante.connect(_contar_flagrante)


## Chamar depois do passo do turno.
func passo(tempo: float, delta: float, mundo: Mundo, usos: Dictionary[int, int]) -> void:
	if _turno.fase == Turno.Fase.NO_AR and _fase_anterior != Turno.Fase.NO_AR:
		_comecar()
	if _bloco != null and _turno.bloco != _bloco.numero:
		_fechar_bloco()
	if _turno.fase == Turno.Fase.NO_AR and _turno.bloco > 0:
		if _bloco == null:
			_abrir_bloco()
		_anotar(tempo, delta)
		_anotar_parados(delta, mundo, usos)
	elif _fase_anterior == Turno.Fase.NO_AR:
		_salvar(_turno.fase == Turno.Fase.RESULTADO)
	_fase_anterior = _turno.fase


func _comecar() -> void:
	_linhas.clear()
	_bloco = null
	_fase_do_mapa = _turno.escolha
	_equipe = _turno.quantos_jogadores()
	_proximo_completo_em = NUNCA
	_lugares.clear()


func _abrir_bloco() -> void:
	_bloco = Bloco.new()
	_bloco.numero = _turno.bloco
	_bloco.programa = _turno.programa
	_bloco.segundos = _turno.segundos_do_bloco
	_bloco.audiencia_antes = _turno.audiencia
	_bloco.completo_em = _proximo_completo_em
	_proximo_completo_em = NUNCA
	# O tempo parado conta de novo a cada bloco.
	_quietos.clear()


func _anotar(tempo: float, delta: float) -> void:
	_bloco.audiencia_depois = _turno.audiencia
	_bloco.completo_em = _desde_quando(_bloco.completo_em, _turno.prontos_agora, _bloco.programa, tempo)
	if _turno.proximo_programa != Turno.NENHUM:
		_proximo_completo_em = _desde_quando(_proximo_completo_em, _turno.prontos_no_proximo, _turno.proximo_programa, tempo)
	if _turno.corte == Turno.Corte.TELA_PRETA:
		_bloco.tela_preta += delta
	if _turno.falta_para_o_ar(tempo) > 0.0:
		return
	if _bloco.entrou_em == NUNCA:
		_bloco.entrou_em = tempo
		_bloco.prontos = _turno.prontos_agora
		if _bloco.completo_em != NUNCA:
			_bloco.folga = tempo - _bloco.completo_em
	elif _bloco.folga == NUNCA and _bloco.atraso == NUNCA and _bloco.completo_em != NUNCA:
		_bloco.atraso = tempo - _bloco.entrou_em
	if _turno.fora_do_ar():
		_bloco.fora_do_ar += delta


static func _desde_quando(antes: float, prontos: int, programa: int, tempo: float) -> float:
	if prontos < Programas.partes(programa):
		return NUNCA
	return tempo if antes == NUNCA else antes


## Atuar, montar, consertar e trocar a roupa contam como fazer algo. Quem viaja no trem não pode fazer nada.
func _anotar_parados(delta: float, mundo: Mundo, usos: Dictionary[int, int]) -> void:
	for id: int in mundo.posicoes:
		var vaga: int = _turno.vaga_de(id)
		if vaga == -1:
			continue
		var lugar: Vector2 = mundo.posicoes[id]
		var ocupado: bool = (lugar.distance_to(_lugares.get(id, Vector2.INF)) > ANDOU
				or usos.get(id, Mundo.NENHUM) != Mundo.NENHUM or mundo.viajando(id))
		_lugares[id] = lugar
		_quietos[id] = 0.0 if ocupado else _quietos.get(id, 0.0) + delta
		_bloco.parados[vaga] = maxf(_bloco.parados.get(vaga, 0.0), _quietos[id])


func _contar_flagrante(_jogador: int) -> void:
	if _bloco != null:
		_bloco.flagrantes += 1


func _fechar_bloco() -> void:
	var partes: int = Programas.partes(_bloco.programa)
	var cenario: String = "nunca ficou completo"
	if _bloco.entrou_em == NUNCA:
		cenario = "não entrou no ar"
	elif _bloco.folga != NUNCA:
		cenario = "completo %.0f s antes" % _bloco.folga
	elif _bloco.atraso != NUNCA:
		cenario = "completo %.0f s depois" % _bloco.atraso
	var parados: PackedStringArray = []
	var vagas: Array[int] = _bloco.parados.keys()
	vagas.sort()
	for vaga: int in vagas:
		parados.append("jogador %d: %.0f s" % [vaga + 1, _bloco.parados[vaga]])
	_linhas.append("  Bloco %d, %s, %.0f s | itens ao entrar no ar: %d de %d (%s) | tela preta: %.0f s | fora do ar: %.0f s | audiência: %.0f -> %.0f | flagrantes: %d | maior tempo parado: %s" % [
			_bloco.numero, Programas.TODOS[_bloco.programa]["grade"], _bloco.segundos, _bloco.prontos, partes, cenario,
			_bloco.tela_preta, _bloco.fora_do_ar, _bloco.audiencia_antes, _bloco.audiencia_depois, _bloco.flagrantes,
			", ".join(parados)])
	_bloco = null


func _salvar(terminou: bool) -> void:
	var modo: String = "sozinho" if _turno.sozinho else "no mesmo PC" if _turno.no_mesmo_pc else "online"
	var resultado: String = "INTERROMPIDA: alguém saiu"
	if terminou:
		resultado = "audiência média %.1f, %d estrela(s)" % [_turno.media, _turno.estrelas]
	var texto: String = "%s | Fase %d, %s | jogadores: %d, %s | %s\n%s\n\n" % [
			Time.get_datetime_string_from_system(false, true), _fase_do_mapa, Fases.todas[_fase_do_mapa]["nome"],
			_equipe, modo, resultado, "\n".join(_linhas)]
	var arquivo: FileAccess = FileAccess.open(_arquivo, FileAccess.READ_WRITE if FileAccess.file_exists(_arquivo) else FileAccess.WRITE)
	if arquivo == null:
		push_warning("Não deu para guardar a partida em %s" % _arquivo)
		return
	arquivo.seek_end()
	arquivo.store_string(texto)
	arquivo.close()
