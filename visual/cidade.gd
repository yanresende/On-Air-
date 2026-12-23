extends "res://visual/ficha.gd"
## O mapa em que a equipe escolhe a fase dirigindo a van. O cenário é de mundo.gd; aqui ficam os
## avisos por cima dele: buzinas, placa da fase, estrelas, equipe e ajuda.

## A rua de uma fase foi liberada na frente de todos.
signal fase_abriu

const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const MesmoPc: GDScript = preload("res://base/comandos/mesmo_pc.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Cidade: GDScript = preload("res://tv/cidade.gd")
const Dados: GDScript = preload("res://dados/cidade.gd")
const Mundo: GDScript = preload("res://visual/mundo.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const TELA: Rect2 = Rect2(0, 0, 960, 540)
const PLACA: Vector2 = Vector2(348, 76)
const AJUDA: Rect2 = Rect2(370, 516, 400, 20)
const SEGUNDOS_PARA_ABRIR: float = 2.5
const SEGUNDOS_DA_BUZINA: float = 0.9

## Existe só quando várias pessoas jogam neste PC.
var mesmo_pc: MesmoPc
var _mundo: Mundo = Mundo.new()
var _turno: Turno
var _cidade: Cidade
var _van: Vector2
var _sou_anfitriao: bool = false
var _meu_id: int = 0
var _quem_saiu: String = ""
## As fases que já apareceram abertas. Vazio antes de a cidade aparecer pela primeira vez.
var _vistas: Array[int] = []
## Fase -> quanto falta para a rua terminar de abrir.
var _abrindo: Dictionary[int, float] = {}
## Jogador -> quanto falta para a buzina sumir.
var _buzinas: Dictionary[int, float] = {}


func _ready() -> void:
	_mundo.show_behind_parent = true
	add_child(_mundo)


func comecar() -> void:
	_vistas = []
	_abrindo.clear()
	_buzinas.clear()


func buzinar(jogador: int) -> void:
	_buzinas[jogador] = SEGUNDOS_DA_BUZINA


func mostrar(turno: Turno, cidade: Cidade, van: Vector2, meu_id: int, sou_anfitriao: bool, quem_saiu: String,
		delta: float) -> void:
	_turno = turno
	_cidade = cidade
	_van = van.round()
	_meu_id = meu_id
	_sou_anfitriao = sou_anfitriao
	_quem_saiu = quem_saiu
	for lista: Dictionary[int, float] in [_abrindo, _buzinas]:
		for id: int in lista.keys():
			lista[id] -= delta
			if lista[id] <= 0.0:
				lista.erase(id)
	for fase: int in turno.fases_abertas:
		if not _vistas.is_empty() and fase not in _vistas:
			_abrindo[fase] = SEGUNDOS_PARA_ABRIR
			fase_abriu.emit()
	_vistas = turno.fases_abertas.duplicate()
	var partes: Dictionary[int, float] = {}
	for fase: int in _abrindo:
		partes[fase] = _abrindo[fase] / SEGUNDOS_PARA_ABRIR
	_mundo.mostrar(turno.fases_abertas, turno.melhores, partes, delta)
	_mundo.van.mostrar(_van, cidade.direcao, turno.vagas)
	queue_redraw()


func _draw() -> void:
	if _turno == null:
		return
	_desenhar_buzinas()
	for fase: int in _abrindo:
		_desenhar_abertura(fase)
	var perto: int = _cidade.fase_por_perto()
	if perto != Cidade.NENHUMA:
		_desenhar_placa(perto)
	_desenhar_total()
	if not _turno.sozinho:
		_desenhar_equipe()
	_desenhar_ajuda()


func _desenhar_abertura(fase: int) -> void:
	var parada: Vector2 = Dados.LUGARES[fase]["parada"]
	var parte: float = 1.0 - _abrindo[fase] / SEGUNDOS_PARA_ABRIR
	for i: int in 8:
		_estrela(parada + Vector2(0, -50) + Vector2.from_angle(i * TAU / 8.0 + parte) * (20.0 + parte * 70.0), 9.0, Color(AMARELO, 1.0 - parte))
	var titulo: String = "FASE %d ABRIU!" % fase
	var faixa: Rect2 = Rect2(roundf(parada.x - _largura(titulo, 2) / 2.0) - 8.0, parada.y - 78.0, _largura(titulo, 2) + 16.0, 24)
	_caixa(faixa.grow(2.0), CONTORNO)
	_caixa(faixa, AMARELO)
	_letras(faixa.position + Vector2(8, 5), titulo, CONTORNO, 2)


func _desenhar_buzinas() -> void:
	var y: float = _van.y - 44.0
	for jogador: int in _buzinas:
		var balao: Rect2 = Rect2(_van.x - 25.0, y, 50, 18)
		_caixa(balao.grow(2.0), CONTORNO)
		_caixa(balao, Cores.da_vaga(_turno.vaga_de(jogador))["cor"])
		_letras(Vector2(_meio(balao, "BIBI!"), y + 6.0), "BIBI!", CONTORNO)
		y -= 24.0


func _desenhar_placa(fase: int) -> void:
	var aberta: bool = fase in _turno.fases_abertas
	var lugar: Vector2 = Dados.LUGARES[fase]["parada"] if aberta else Cidade.obra(fase)
	var area: Rect2 = Rect2(Vector2(roundf(lugar.x - PLACA.x / 2.0), lugar.y + 28.0), PLACA)
	area.position.x = clampf(area.position.x, 8.0, TELA.size.x - PLACA.x - 8.0)
	_caixa(area.grow(2.0), CONTORNO)
	_caixa(area, FUNDO)
	var recado: String = "O ANFITRIÃO ESCOLHE A FASE"
	var cor: Color = FRACO
	if not aberta:
		var faltam: int = Fases.estrelas_para_abrir(fase) - _turno.total_de_estrelas
		recado = "RUA EM OBRAS: %s" % ("FALTA 1 ESTRELA" if faltam == 1 else "FALTAM %d ESTRELAS" % faltam)
		cor = RUIM
	elif mesmo_pc != null:
		recado = "BOTÃO DE PEGAR: ENTRAR"
	elif _sou_anfitriao:
		recado = "%s: ENTRAR" % Comandos.nome(&"pegar_ou_soltar").to_upper()
	if aberta and _sou_anfitriao:
		cor = BOM.darkened(0.25)
	_desenhar_ficha(area, fase, _turno.melhores.get(fase, 0), recado, cor)


func _desenhar_total() -> void:
	var texto: String = str(_turno.total_de_estrelas)
	var area: Rect2 = Rect2(8, 5, 40.0 + _largura(texto, 2), 26)
	_caixa(area.grow(2.0), CONTORNO)
	_caixa(area, FUNDO)
	_estrela(Vector2(22, 19), 11.0, CONTORNO)
	_estrela(Vector2(22, 19), 8.0, AMARELO)
	_letras(Vector2(38, 11), texto, CONTORNO, 2)


## Quem está na van, em uma lista embaixo do total de estrelas.
func _desenhar_equipe() -> void:
	var y: float = 38.0
	for vaga: int in _turno.vagas.size():
		var id: int = _turno.vagas[vaga]
		if id == Turno.NENHUM:
			continue
		var texto: String = (Cores.da_vaga(vaga)["nome"] as String).to_upper()
		if mesmo_pc != null and mesmo_pc.aparelhos.has(id):
			texto += ": %s" % mesmo_pc.aparelhos[id].nome().to_upper()
		elif mesmo_pc == null and id == _meu_id:
			texto += ": VOCÊ"
		var area: Rect2 = Rect2(8, y, 26.0 + _largura(texto), 16)
		_caixa(area.grow(1.0), CONTORNO)
		_caixa(area, FUNDO)
		draw_rect(Rect2(12, y + 4.0, 8, 8), Cores.da_vaga(vaga)["cor"])
		_letras(Vector2(26, y + 5.0), texto, CONTORNO)
		y += 20.0


func _desenhar_ajuda() -> void:
	var texto: String = "%s: DIRIGIR    %s: ENTRAR NA FASE    %s: BUZINAR" % ["Direcional" if Comandos.no_controle else "Setas", Comandos.nome(&"pegar_ou_soltar"),
			Comandos.nome(&"sinalizar")]
	if mesmo_pc != null:
		texto = "TODOS DIRIGEM JUNTOS. O BOTÃO DE SINALIZAR BUZINA"
		if mesmo_pc.aparelhos.size() < Turno.JOGADORES_PARA_COMECAR:
			texto = "CADA UM APERTA O PRÓPRIO BOTÃO DE PEGAR PARA ENTRAR"
	elif not _sou_anfitriao:
		texto = "O ANFITRIÃO DIRIGE    %s: BUZINAR" % Comandos.nome(&"sinalizar")
	_caixa(AJUDA.grow(2.0), CONTORNO)
	_caixa(AJUDA, AMARELO)
	texto = texto.to_upper()
	_letras(Vector2(_meio(AJUDA, texto), AJUDA.position.y + 7), texto, CONTORNO)
	if _quem_saiu != "":
		var saiu: String = "%s SAIU OU A CONEXÃO CAIU" % _quem_saiu.to_upper()
		var area: Rect2 = Rect2(AJUDA.position + Vector2(0, -24), Vector2(AJUDA.size.x, 18))
		_caixa(area, RUIM)
		_letras(Vector2(_meio(area, saiu), area.position.y + 6), saiu, FUNDO)
