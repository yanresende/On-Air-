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
const ARTE: String = "res://arte/mundo/interface/%s.png"
const ESTRELA_GANHA: Texture2D = preload("res://arte/mundo/interface/estrela_ganha.png")
const ESTRELA_VAZIA: Texture2D = preload("res://arte/mundo/interface/estrela_vazia.png")
const ROSTO: String = "res://arte/sprites/personagens/%s_frente.png"
const RECORTE_DO_ROSTO: Rect2 = Rect2(2, 8, 28, 21)
## Quem cria a sala tem sempre este número.
const ANFITRIAO: int = 1
const TOTAL: Rect2 = Rect2(8, 8, 84, 32)
const EQUIPE: Rect2 = Rect2(8, 44, 118, 107)
const ALTURA_DA_VAGA: float = 24.0
## Embaixo, no meio: não cobre ruas nem fases.
const PLACA: Rect2 = Rect2(307, 461, 346, 73)
const FAIXA: Rect2 = Rect2(308, 507, 344, 19)
const AVISO: Rect2 = Rect2(320, 10, 320, 20)
const Y_DA_AJUDA: float = 509.0
## A ajuda fica dos dois lados da placa: uma termina aqui, a outra começa aqui.
const FIM_DA_ESQUERDA: float = 298.0
const COMECO_DA_DIREITA: float = 662.0
const ALTURA_DA_AJUDA: float = 23.0
const FIM_DAS_OPCOES: float = 952.0
const CORES_DAS_FASES: Dictionary[int, Color] = { 1: Color("#2fa79c"), 2: Color("#4d86c9"), 3: Color("#5fae4e"),
		4: Color("#a35fd0"), 5: Color("#e08a2e"),
		6: Color("#4a4f8f"), 7: Color("#b8503f"), 8: Color("#7d6a55"), 9: Color("#c8508c"),
		10: Color("#3f9fd0"), 11: Color("#3a8f8a"), 101: Color("#8a5a3c") }
const FAIXA_ABERTA: Color = Color("#2f8a45")
const FAIXA_FECHADA: Color = Color("#c92f3a")
const VAGA: Color = Color("#e6dccb")
const SEGUNDOS_PARA_ABRIR: float = 2.5
const SEGUNDOS_DA_BUZINA: float = 0.9

## Existe só quando várias pessoas jogam neste PC.
var mesmo_pc: MesmoPc
var _mundo: Mundo = Mundo.new()
var _creme: StyleBoxTexture = _esticar("painel_creme", Vector2(50, 37), 6.0)
var _amarelo: StyleBoxTexture = _esticar("painel_amarelo", Vector2(50, 37), 6.0)
var _tecla: StyleBoxTexture = _esticar("tecla_vazia", Vector2(13, 14), 4.0)
## Vaga -> o desenho com o rosto. Guardado aqui porque a tela só mostra desenhos que alguém segura.
var _rostos: Array[Texture2D] = []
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
	for pessoa: Dictionary in Cores.TODOS:
		_rostos.append(load(ROSTO % pessoa["sprite"]))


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
	_mundo.van.mostrar(_van, cidade.direcao)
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
	if _quem_saiu != "":
		_desenhar_saida()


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
	var y: float = _van.y - 57.0
	for jogador: int in _buzinas:
		var balao: Rect2 = Rect2(_van.x - 25.0, y, 50, 18)
		_caixa(balao.grow(2.0), CONTORNO)
		_caixa(balao, Cores.da_vaga(_turno.vaga_de(jogador))["cor"])
		_letras(Vector2(_meio(balao, "BIBI!"), y + 6.0), "BIBI!", CONTORNO)
		y -= 24.0


## Um desenho que estica só no meio, sem borrar os cantos.
static func _esticar(nome: String, tamanho: Vector2, margem: float) -> StyleBoxTexture:
	var caixa: StyleBoxTexture = StyleBoxTexture.new()
	caixa.texture = load(ARTE % nome)
	caixa.region_rect = Rect2(Vector2.ZERO, tamanho)
	caixa.set_texture_margin_all(margem)
	return caixa


func _desenhar_placa(fase: int) -> void:
	draw_style_box(_creme, PLACA)
	var selo: Rect2 = Rect2(315, 469, 58, 20)
	_caixa(selo, CORES_DAS_FASES[fase])
	draw_rect(Rect2(selo.position + Vector2(1, 0), Vector2(selo.size.x - 2.0, 2)), CORES_DAS_FASES[fase].lightened(0.3))
	_letras(Vector2(_meio(selo, "FASE %d" % fase), 476), "FASE %d" % fase, FUNDO)
	var titulo: String = (Fases.todas[fase]["nome"] as String).to_upper()
	_letras(Vector2(_meio(Rect2(374, 469, 222, 20), titulo, 2), 473), titulo, CONTORNO, 2)
	for i: int in Audiencia.MAXIMO_DE_ESTRELAS:
		draw_texture(ESTRELA_GANHA if i < _turno.melhores.get(fase, 0) else ESTRELA_VAZIA, Vector2(599 + i * 16, 474))
	_desenhar_programas(fase)
	var aberta: bool = fase in _turno.fases_abertas
	draw_rect(FAIXA, FAIXA_ABERTA if aberta else FAIXA_FECHADA)
	if aberta:
		_desenhar_convite()
		return
	var faltam: int = Fases.estrelas_para_abrir(fase) - _turno.total_de_estrelas
	var recado: String = "RUA EM OBRAS! " + ("FALTA 1 ESTRELA" if faltam == 1 else "FALTAM %d ESTRELAS" % faltam)
	if faltam <= 0 and Fases.chefao_antes(fase) != 0:
		# As estrelas já bastam: falta passar pelo chefão.
		recado = "RUA EM OBRAS! FALTA VENCER O CHEFÃO"
	var x: float = _meio(FAIXA, recado) + 7.0
	_letras(Vector2(x, 513), recado, FUNDO)
	draw_rect(Rect2(x - 14.0, 514, 8, 7), AMARELO)
	draw_rect(Rect2(x - 12.5, 510.5, 5, 4), AMARELO, false, 1.0)


func _desenhar_programas(fase: int) -> void:
	var programas: Array[int] = Fases.programas(fase).keys()
	programas.sort_custom(func(a: int, b: int) -> bool: return Fases.estudio_de(fase, a) < Fases.estudio_de(fase, b))
	var largura: float = -28.0
	for id: int in programas:
		largura += 47.0 + _largura(Programas.TODOS[id]["grade"])
	var x: float = roundf(PLACA.get_center().x - largura / 2.0)
	for id: int in programas:
		_desenhar_numero(Vector2(x, 492), 13, Fases.numero_do_estudio(fase, id))
		_letras(Vector2(x + 19.0, 495), Programas.TODOS[id]["grade"], CONTORNO)
		x += 47.0 + _largura(Programas.TODOS[id]["grade"])


## O que fazer diante de uma fase aberta.
func _desenhar_convite() -> void:
	if not _sou_anfitriao:
		_letras(Vector2(_meio(FAIXA, "O ANFITRIÃO ESCOLHE A FASE"), 513), "O ANFITRIÃO ESCOLHE A FASE", FUNDO)
		return
	if mesmo_pc != null:
		_letras(Vector2(_meio(FAIXA, "BOTÃO DE PEGAR: ENTRAR NA FASE"), 513), "BOTÃO DE PEGAR: ENTRAR NA FASE", FUNDO)
		return
	var tecla: String = Comandos.nome(&"pegar_ou_soltar").to_upper()
	var largura: float = _largura_da_tecla(tecla) + 7.0 + _largura("ENTRAR NA FASE")
	var x: float = roundf(FAIXA.get_center().x - largura / 2.0)
	_desenhar_tecla(Vector2(x, 509), tecla)
	_letras(Vector2(x + _largura_da_tecla(tecla) + 7.0, 513), "ENTRAR NA FASE", FUNDO)


func _largura_da_tecla(nome: String) -> float:
	return maxf(13.0, _largura(nome) + 8.0)


func _desenhar_tecla(lugar: Vector2, nome: String) -> void:
	var area: Rect2 = Rect2(lugar, Vector2(_largura_da_tecla(nome), 14))
	draw_style_box(_tecla, area)
	_letras(Vector2(_meio(area, nome), lugar.y + 3.0), nome, CONTORNO)


func _desenhar_total() -> void:
	draw_style_box(_creme, TOTAL)
	draw_texture_rect(ESTRELA_GANHA, Rect2(14, 12, 22, 22), false)
	_letras(Vector2(40, 16), str(_turno.total_de_estrelas), CONTORNO, 2)
	_letras(Vector2(68, 23), "/%d" % (Dados.LUGARES.size() * Audiencia.MAXIMO_DE_ESTRELAS), FRACO)


## Quem está na van e quantos ainda cabem.
func _desenhar_equipe() -> void:
	draw_style_box(_creme, EQUIPE)
	for vaga: int in Cores.TODOS.size():
		var y: float = EQUIPE.position.y + 5.0 + vaga * ALTURA_DA_VAGA
		var id: int = _turno.vagas[vaga] if vaga < _turno.vagas.size() else Turno.NENHUM
		if id == Turno.NENHUM:
			_caixa(Rect2(13, y, 24, 21), VAGA)
			draw_rect(Rect2(23, y + 10.0, 5, 1), FRACO)
			draw_rect(Rect2(25, y + 8.0, 1, 5), FRACO)
			_letras(Vector2(44, y + 7.0), "VAGA LIVRE", FRACO)
			continue
		var pessoa: Dictionary = Cores.da_vaga(vaga)
		draw_texture_rect_region(_rostos[vaga], Rect2(Vector2(11, y), RECORTE_DO_ROSTO.size), RECORTE_DO_ROSTO)
		_letras(Vector2(44, y + 1.0), (pessoa["nome"] as String).to_upper(), CONTORNO)
		_letras(Vector2(44, y + 13.0), _quem_e(id), (pessoa["cor"] as Color).darkened(0.4))


func _quem_e(id: int) -> String:
	if mesmo_pc != null:
		return mesmo_pc.aparelhos[id].nome().to_upper() if mesmo_pc.aparelhos.has(id) else ""
	if id == _meu_id:
		return "VOCÊ"
	return "ANFITRIÃO" if id == ANFITRIAO else "CONVIDADO"


func _desenhar_ajuda() -> void:
	if mesmo_pc != null:
		var dica: String = "TODOS DIRIGEM JUNTOS"
		if mesmo_pc.aparelhos.size() < Turno.JOGADORES_PARA_COMECAR:
			dica = "ENTRE COM O SEU BOTÃO DE PEGAR"
		_pilula(FIM_DA_ESQUERDA, Y_DA_AJUDA, "", dica, _amarelo, true)
		_pilula(COMECO_DA_DIREITA, Y_DA_AJUDA, "", "BOTÃO DE SINALIZAR: BUZINA", _creme)
	else:
		if _sou_anfitriao:
			_pilula(FIM_DA_ESQUERDA, Y_DA_AJUDA, "DIRECIONAL" if Comandos.no_controle else "SETAS", "DIRIGIR", _creme, true)
		else:
			_pilula(FIM_DA_ESQUERDA, Y_DA_AJUDA, "", "O ANFITRIÃO DIRIGE", _amarelo, true)
		_pilula(COMECO_DA_DIREITA, Y_DA_AJUDA, Comandos.nome(&"sinalizar").to_upper(), "BUZINAR", _creme)
	# O botão de verdade fica por cima, transparente, para o mouse.
	_pilula(FIM_DAS_OPCOES, TOTAL.position.y, Comandos.nome(&"opcoes").to_upper(), "OPÇÕES", _creme, true)


## Uma caixa com a tecla, se houver, e o que ela faz. "x" é onde começa, ou onde termina.
func _pilula(x: float, y: float, tecla: String, texto: String, caixa: StyleBoxTexture, termina: bool = false) -> void:
	var antes: float = 10.0 if tecla == "" else 5.0 + _largura_da_tecla(tecla) + 7.0
	var largura: float = antes + _largura(texto) + 10.0
	var canto: Vector2 = Vector2(x - largura if termina else x, y)
	draw_style_box(caixa, Rect2(canto, Vector2(largura, ALTURA_DA_AJUDA)))
	if tecla != "":
		_desenhar_tecla(canto + Vector2(5, 3), tecla)
	_letras(canto + Vector2(antes, 6), texto, CONTORNO)


func _desenhar_saida() -> void:
	var texto: String = "%s SAIU OU A CONEXÃO CAIU" % _quem_saiu.to_upper()
	_caixa(AVISO.grow(1.0), CONTORNO)
	_caixa(AVISO, FAIXA_FECHADA)
	_letras(Vector2(_meio(AVISO, texto), AVISO.position.y + 6.0), texto, FUNDO)
