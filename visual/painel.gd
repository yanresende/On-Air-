extends "res://visual/desenho.gd"
## No topo, a audiência, o tempo e a grade de programação. Embaixo dela, quem dirige e, só para o
## diretor, o roteiro. No palco, a próxima parada da câmera. Só desenha o que este jogador sabe.

const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Progresso: GDScript = preload("res://tv/progresso.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const AREA: Rect2 = Rect2(314, 0, 332, 76)
const BARRA: Rect2 = Rect2(396, 15, 120, 7)
## O do programa ao vivo. Os dos próximos ficam à direita, mais estreitos se a fase tem três.
const CARTAO: Rect2 = Rect2(350, 32, 126, 37)
const CARTAO_DE_TRES: Rect2 = Rect2(322, 32, 100, 37)
## As melhores estrelas da fase, ao lado do nome dela.
const LARGURA_DAS_ESTRELAS: float = 55.0
const ENTRE_CARTOES: float = 8.0
## O aviso da reviravolta, logo embaixo do roteiro.
const AVISO: Rect2 = Rect2(314, 115, 332, 21)
const SEGUNDOS_DO_AVISO: float = 7.0

var progresso: Progresso
var _turno: Turno
var _tempo: float = 0.0
var _sou_diretor: bool = false
var _sou_anfitriao: bool = false
## Quanto do próximo estúdio está montado, ou negativo para quem não pode ver.
var _montagem: float = -1.0
## Alcança o valor aos poucos. A diferença, ao cair, aparece em vermelho na barra.
var _valor_mostrado: float = 0.0
## Marca -> objeto do que mudou, e por quanto tempo ainda avisar.
var _mudancas: Dictionary[int, int] = {}
var _falta_do_aviso: float = 0.0
## O figurino que o programa passou a pedir, e até quando o anterior ainda vale.
var _roupa_nova: int = 0
var _roupa_ate: float = 0.0


func mostrar(turno: Turno, tempo: float, meu_id: int, sou_anfitriao: bool, montagem: float,
		delta: float) -> void:
	_turno = turno
	_tempo = tempo
	_sou_diretor = turno.diretor == meu_id
	_sou_anfitriao = sou_anfitriao
	_montagem = montagem
	_valor_mostrado = lerpf(_valor_mostrado, turno.audiencia, minf(4.0 * delta, 1.0))
	_falta_do_aviso = maxf(_falta_do_aviso - delta, 0.0)
	queue_redraw()


func avisar_reviravolta(mudancas: Dictionary[int, int]) -> void:
	_mudancas = mudancas
	_falta_do_aviso = SEGUNDOS_DO_AVISO


func avisar_outra_roupa(nova: int, ate: float) -> void:
	_roupa_nova = nova
	_roupa_ate = ate


func _draw() -> void:
	if _turno == null:
		return
	_caixa(AREA.grow_individual(2, 0, 2, 2), CONTORNO)
	_caixa(AREA, FUNDO)
	if _turno.bloco == 0:
		_desenhar_fase()
		return
	_desenhar_audiencia()
	_desenhar_relogio()
	draw_rect(Rect2(AREA.position.x + 8, 27, AREA.size.x - 16, 1), LINHA)
	var cartao: Rect2 = CARTAO if Fases.programas(_turno.escolha).size() < 3 else CARTAO_DE_TRES
	_desenhar_ao_vivo(cartao)
	cartao.position.x += cartao.size.x + ENTRE_CARTOES
	_desenhar_proximo(cartao)
	cartao.position.x += cartao.size.x + ENTRE_CARTOES
	_desenhar_depois(cartao)
	if _sou_diretor:
		_desenhar_roteiro()
		_desenhar_proxima_marca()
		if _falta_do_aviso > 0.0:
			_desenhar_reviravolta()
		elif _tempo < _roupa_ate and _turno.roupa_pedida == _roupa_nova:
			_desenhar_outra_roupa()
	else:
		_desenhar_quem_dirige()


## Fora do ar, a fase escolhida e os programas dela, na ordem dos estúdios.
func _desenhar_fase() -> void:
	var titulo: String = "FASE %d: %s" % [_turno.escolha, (Fases.todas[_turno.escolha]["nome"] as String).to_upper()]
	var x: float = roundf(AREA.get_center().x - (_largura(titulo, 2) + LARGURA_DAS_ESTRELAS) / 2.0)
	_letras(Vector2(x, 10), titulo, CONTORNO, 2)
	x += _largura(titulo, 2) + 15.0
	for i: int in Audiencia.MAXIMO_DE_ESTRELAS:
		_estrela(Vector2(x + i * 16.0, 17), 8.0, CONTORNO)
		_estrela(Vector2(x + i * 16.0, 17), 5.5, AMARELO if i < progresso.melhor(_turno.escolha) else BARRA_VAZIA)
	var programas: Array[int] = Fases.programas(_turno.escolha).keys()
	programas.sort_custom(func(a: int, b: int) -> bool: return _turno.estudio_de(a) < _turno.estudio_de(b))
	var largura: float = -16.0
	for id: int in programas:
		largura += 40.0 + _largura(Programas.TODOS[id]["grade"])
	x = roundf(AREA.get_center().x - largura / 2.0)
	for id: int in programas:
		_desenhar_numero(Vector2(x, 34), 17, _turno.estudio_de(id))
		_letras(Vector2(x + 23, 39), Programas.TODOS[id]["grade"], CONTORNO)
		x += 40.0 + _largura(Programas.TODOS[id]["grade"])
	var recado: String = "O ANFITRIÃO ESCOLHE A FASE"
	if _sou_anfitriao:
		var partes: PackedStringArray = []
		if progresso.abertas().size() > 1:
			partes.append("%s: TROCAR DE FASE" % Comandos.nome(&"trocar_fase"))
		var trancada: int = progresso.proxima_trancada()
		if trancada > 0:
			var faltam: int = Fases.estrelas_para_abrir(trancada) - progresso.total()
			partes.append("FASE %d: %s" % [trancada, "FALTA 1 ESTRELA" if faltam == 1 else "FALTAM %d ESTRELAS" % faltam])
		recado = "   ".join(partes)
	_letras(Vector2(_meio(AREA, recado), 61), recado, FRACO)


func _desenhar_audiencia() -> void:
	var valor: float = _turno.audiencia
	# O olho.
	draw_rect(Rect2(326, 9, 10, 10), CONTORNO)
	draw_rect(Rect2(323, 11, 16, 6), CONTORNO)
	draw_rect(Rect2(321, 13, 20, 2), CONTORNO)
	draw_rect(Rect2(326, 11, 10, 6), Color.WHITE)
	draw_rect(Rect2(324, 13, 14, 2), Color.WHITE)
	draw_rect(Rect2(328, 11, 6, 6), Color("#4c86c8"))
	draw_rect(Rect2(330, 13, 2, 2), CONTORNO)
	_letras(Vector2(346, 7), str(ceili(valor)), RUIM if valor < 25.0 else CONTORNO, 2)
	_letras(Vector2(BARRA.position.x, 5), "BLOCO %d DE %d" % [_turno.bloco, _turno.total], FRACO)
	draw_rect(BARRA.grow(1.0), CONTORNO)
	draw_rect(_pedaco(maxf(valor, _valor_mostrado)), RUIM.lightened(0.4) if _valor_mostrado > valor else BOM.lightened(0.4))
	draw_rect(_pedaco(minf(valor, _valor_mostrado)), RUIM if valor < 25.0 else (MEDIO if valor < 50.0 else BOM))


func _pedaco(valor: float) -> Rect2:
	return Rect2(BARRA.position, Vector2(BARRA.size.x * valor / Audiencia.MAXIMO, BARRA.size.y))


## Quanto falta para a partida acabar. O tempo do bloco está no cartão do próximo programa.
func _desenhar_relogio() -> void:
	var texto: String = _tempo_escrito(_falta_do_bloco() + (_turno.total - _turno.bloco) * Ajustes.SEGUNDOS_POR_BLOCO)
	_letras(Vector2(612 - _largura(texto, 2), 7), texto, CONTORNO, 2)
	# A ampulheta.
	for y: float in [4.0, 21.0]:
		draw_rect(Rect2(620, y, 16, 3), Color("#7a4a28"))
	for linha: int in 7:
		draw_rect(Rect2(622 + linha, 7 + linha, 12 - 2 * mini(linha, 5), 1), Color("#8fd3f0"))
		draw_rect(Rect2(622 + linha, 20 - linha, 12 - 2 * mini(linha, 5), 1), Color("#f2b134"))


func _falta_do_bloco() -> float:
	return maxf(_turno.fim - _tempo, 0.0)


func _tempo_escrito(segundos: float) -> String:
	var falta: int = ceili(segundos)
	@warning_ignore("integer_division")
	return "%d:%02d" % [falta / 60, falta % 60]


func _desenhar_ao_vivo(cartao: Rect2) -> void:
	_caixa(cartao, RUIM)
	_caixa(cartao.grow(-2.0), FUNDO)
	_desenhar_programa(cartao, _turno.programa, "AO VIVO", RUIM)
	_desenhar_barrinha(cartao, 1.0 - _falta_do_bloco() / Ajustes.SEGUNDOS_POR_BLOCO, RUIM)


func _desenhar_proximo(cartao: Rect2) -> void:
	_caixa(cartao, CARTAO_EM_ESPERA)
	if _turno.proximo_programa == Turno.NENHUM:
		_letras(cartao.position + Vector2(8, 6), "FIM DA PARTIDA", CONTORNO)
		_letras(cartao.position + Vector2(8, 17), _tempo_escrito(_falta_do_bloco()), FRACO)
		return
	var falta: float = _falta_do_bloco()
	_desenhar_programa(cartao, _turno.proximo_programa, "EM " + _tempo_escrito(falta),
			RUIM if falta <= Ajustes.SEGUNDOS_A_SEGUIR else FRACO)
	if _montagem >= 0.0:
		_desenhar_barrinha(cartao, _montagem, PRONTO)


## Só existe com três programas. Ninguém tem o roteiro dele ainda.
func _desenhar_depois(cartao: Rect2) -> void:
	var id: int = _turno.programa_depois_do_proximo()
	if id != Turno.NENHUM:
		_caixa(cartao, CARTAO_EM_ESPERA)
		_desenhar_programa(cartao, id, "EM " + _tempo_escrito(_falta_do_bloco() + Ajustes.SEGUNDOS_POR_BLOCO), FRACO)


func _desenhar_programa(cartao: Rect2, id: int, recado: String, cor: Color) -> void:
	_desenhar_numero(cartao.position + Vector2(6, 5), 17, _turno.estudio_de(id))
	_letras(cartao.position + Vector2(29, 5), Programas.TODOS[id]["grade"], CONTORNO)
	_letras(cartao.position + Vector2(29, 15), recado, cor)


func _desenhar_numero(lugar: Vector2, lado: int, estudio: int) -> void:
	_caixa(Rect2(lugar, Vector2(lado, lado)), Layout.cor_do_estudio(estudio))
	_letras(lugar + Vector2((lado - 6) / 2.0, (lado - 7) / 2.0).floor(), str(estudio), FUNDO)


func _desenhar_barrinha(cartao: Rect2, quanto: float, cor: Color) -> void:
	var barra: Rect2 = Rect2(cartao.position + Vector2(6, 26), Vector2(cartao.size.x - 12, 5))
	draw_rect(barra, BARRA_VAZIA)
	barra.size.x = roundf(barra.size.x * clampf(quanto, 0.0, 1.0))
	draw_rect(barra, cor)


## Uma linha para o que está no ar e outra para o que vem depois.
func _desenhar_roteiro() -> void:
	var faixa: Rect2 = Rect2(AREA.position.x, AREA.end.y + 3, AREA.size.x, 32)
	_caixa(faixa.grow(1.0), CONTORNO)
	_caixa(faixa, AMARELO)
	_letras(faixa.position + Vector2(5, 13), "ROTEIRO" if _turno.no_mesmo_pc else "DIRETOR", CONTORNO)
	var linha: Vector2 = faixa.position + Vector2(60, 2)
	for id: int in [_turno.programa, _turno.proximo_programa]:
		if id != Turno.NENHUM:
			_desenhar_numero(linha, 13, _turno.estudio_de(id))
			_texto(linha + Vector2(18, 11), _pedido(id), 10, CONTORNO)
		linha.y += 15


func _desenhar_reviravolta() -> void:
	var partes: PackedStringArray = []
	for marca: int in _mudancas:
		partes.append("%d %s" % [DadosDoEstudio.numero_da_marca(marca),
				(DadosDosObjetos.TODOS[_mudancas[marca]]["nome"] as String).to_upper()])
	_faixa_de_aviso("REVIRAVOLTA!  AGORA: %s" % "  ".join(partes), _falta_do_aviso)


## Conta o tempo que resta para trocar.
func _desenhar_outra_roupa() -> void:
	var nome: String = (Figurinos.TODOS[_roupa_nova]["nome"] as String).to_upper()
	_faixa_de_aviso("OUTRA ROUPA!  AGORA: %s  %s" % [nome, _tempo_escrito(_roupa_ate - _tempo)], _roupa_ate - _tempo)


## Pisca devagar, para chamar a atenção sem atrapalhar a leitura.
func _faixa_de_aviso(texto: String, falta: float) -> void:
	_caixa(AVISO.grow(1.0), CONTORNO)
	_caixa(AVISO, RUIM if fmod(falta, 1.0) > 0.35 else RUIM.darkened(0.3))
	_letras(Vector2(_meio(AVISO, texto), AVISO.position.y + 8), texto, FUNDO)


func _pedido(id: int) -> String:
	var partes: PackedStringArray = []
	for marca: int in _turno.roteiro:
		if DadosDoEstudio.estudio_da_marca(marca) == _turno.estudio_de(id):
			partes.append("%d %s" % [DadosDoEstudio.numero_da_marca(marca),
					DadosDosObjetos.TODOS[_turno.roteiro[marca]]["nome"]])
	var roupa: int = _turno.roupa_pedida if id == _turno.programa else _turno.proxima_roupa
	return "%s  (%s)" % ["  ".join(partes), Figurinos.TODOS[roupa]["nome"] if Figurinos.TODOS.has(roupa) else ""]


func _desenhar_quem_dirige() -> void:
	var quem: Dictionary = Cores.da_vaga(_turno.vaga_de(_turno.diretor))
	var faixa: Rect2 = Rect2(AREA.position.x, AREA.end.y + 3, AREA.size.x, 17)
	_caixa(faixa, CONTORNO)
	_texto(faixa.position + Vector2(8, 12), "Diretor: %s" % quem["nome"], 11, quem["cor"])
	_texto(faixa.position + Vector2(118, 12), "Pergunte o que montar!", 11, FUNDO)


func _desenhar_proxima_marca() -> void:
	if _turno.proxima_marca == Turno.NENHUM:
		return
	var tamanho: Vector2 = Ajustes.QUADRO_DA_CAMERA
	var quadro: Rect2 = Rect2(Fases.mapa(_turno.escolha).quadros[_turno.proxima_marca] - tamanho / 2.0, tamanho).grow(-3.0)
	var direita: Vector2 = Vector2(quadro.end.x, quadro.position.y)
	var embaixo: Vector2 = Vector2(quadro.position.x, quadro.end.y)
	for lado: Array in [[quadro.position, direita], [direita, quadro.end], [quadro.end, embaixo], [embaixo, quadro.position]]:
		draw_dashed_line(lado[0], lado[1], AMARELO, 2.0, 8.0)
	var lugar: Vector2 = embaixo + Vector2(-10, 26)
	draw_string_outline(ThemeDB.fallback_font, lugar, "A câmera vem aqui", HORIZONTAL_ALIGNMENT_CENTER, quadro.size.x + 20.0, 11, 4, CONTORNO)
	draw_string(ThemeDB.fallback_font, lugar, "A câmera vem aqui", HORIZONTAL_ALIGNMENT_CENTER, quadro.size.x + 20.0, 11, AMARELO)
