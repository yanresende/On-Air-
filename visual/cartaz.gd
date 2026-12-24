extends "res://visual/desenho.gd"
## O cartaz no meio da tela quando o programa não está no ar: espera, controles e resultado.
## Embaixo, uma vaga por jogador, com quem já está pronto.

const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const MesmoPc: GDScript = preload("res://base/comandos/mesmo_pc.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Progresso: GDScript = preload("res://tv/progresso.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const AREA: Rect2 = Rect2(195, 94, 570, 196)
const VAGA: Rect2 = Rect2(207, 204, 132, 54)
const ENTRE_VAGAS: float = 138.0
const ESPACO_DAS_VAGAS: Rect2 = Rect2(207, 204, 546, 54)
const DICA_SOZINHO: Array[String] = [
	"Você é o diretor: o roteiro diz o que pôr em cada marca e que roupa vestir.",
	"Monte também o próximo programa antes de ele entrar no ar. {opcoes} pausa a partida.",
]
const DICA_SOZINHO_NO_CHEFAO: Array[String] = [
	"Você é o diretor: o balão em cada marca diz o que o cliente pediu.",
	"Sirva antes de a câmera chegar. {opcoes} pausa a partida.",
]
## Dos dois lados das estrelas do resultado.
const NOVIDADE_DA_ESQUERDA: Rect2 = Rect2(203, 116, 176, 46)
const NOVIDADE_DA_DIREITA: Rect2 = Rect2(581, 116, 176, 46)
const FAIXA: Rect2 = Rect2(207, 264, 546, 20)
## Ação, tecla e botão do controle.
const CONTROLES: Array[Array] = [
	["SETAS OU WASD", "DIRECIONAL", "andar"],
	["ESPAÇO", "A", "pegar e soltar; segurar arremessa objeto pequeno"],
	["F", "X", "segure para atuar no palco, trocar a roupa e consertar"],
	["Q", "Y", "sinalizar um objeto ou lugar para a equipe"],
]
## Os mesmos, quando cada pessoa tem o próprio aparelho: metades do teclado, controle e ação.
const CONTROLES_NO_MESMO_PC: Array[Array] = [
	["WASD", "SETAS", "DIRECIONAL", "andar"],
	["ESPAÇO", "ENTER", "A", "pegar e soltar; segurar arremessa"],
	["F", "PONTO", "X", "segure para atuar, trocar a roupa e consertar"],
	["Q", "VÍRGULA", "Y", "sinalizar um objeto ou lugar"],
]
const PASSOS_DO_CONVITE: Array[String] = [
	"Aperte {convidar} e escolha um amigo na lista à direita. Só aparece quem está online.",
	"Seu amigo abre o jogo e aceita o convite no menu.",
	"Quando todos chegarem, cada um aperta {confirmar} e o programa começa.",
]
const PASSOS_POR_ENDERECO: Array[String] = [
	"Seu amigo abre o jogo e escolhe JOGAR POR ENDEREÇO.",
	"Ele digita o endereço deste PC e entra.",
	"Quando todos chegarem, cada um aperta {confirmar} e o programa começa.",
]

## Existe só quando várias pessoas jogam neste PC.
var mesmo_pc: MesmoPc
var progresso: Progresso
var _turno: Turno
var _meu_id: int = 0
var _escolhe_a_fase: bool = false
## O nome de quem saiu por último, ou vazio.
var _quem_saiu: String = ""
var _convida_pela_steam: bool = false
var _texturas: Dictionary[String, Texture2D] = {}


func mostrar(turno: Turno, meu_id: int, sou_anfitriao: bool, quem_saiu: String, convida_pela_steam: bool) -> void:
	_turno = turno
	_escolhe_a_fase = sou_anfitriao
	_meu_id = meu_id
	_quem_saiu = quem_saiu
	_convida_pela_steam = convida_pela_steam
	queue_redraw()


func _draw() -> void:
	if _turno == null:
		return
	if _turno.fase == Turno.Fase.NO_AR:
		if mesmo_pc != null and not mesmo_pc.desligados.is_empty():
			_desenhar_controle_desligado()
		return
	_caixa(AREA.grow(2.0), CONTORNO)
	_caixa(AREA, FUNDO)
	match _turno.fase:
		Turno.Fase.ESPERANDO:
			if mesmo_pc != null:
				_desenhar_titulo("QUEM VAI JOGAR?")
				_desenhar_controles_no_mesmo_pc()
			else:
				_desenhar_titulo("ESPERANDO A EQUIPE")
				_desenhar_espera()
		Turno.Fase.INTERROMPIDA:
			_desenhar_titulo("PARTIDA ENCERRADA")
			_desenhar_espera()
		Turno.Fase.INICIO:
			_desenhar_titulo("COMO JOGAR")
			if mesmo_pc != null:
				_desenhar_controles_no_mesmo_pc()
			else:
				_desenhar_controles()
		Turno.Fase.RESULTADO:
			var titulo: String = "FIM DO PROGRAMA!"
			if Fases.chefao(_turno.escolha):
				titulo = "QUASE LÁ!" if _turno.tenta_de_novo() else "CHEFÃO VENCIDO!"
			_desenhar_titulo(titulo)
			_desenhar_resultado()
	if _turno.sozinho:
		_desenhar_dica_de_quem_joga_sozinho()
	else:
		for vaga: int in Cores.TODOS.size():
			_desenhar_vaga(vaga)
	_desenhar_faixa()


## Uma placa vermelha em cima da borda, como a do estúdio ao vivo.
func _desenhar_titulo(titulo: String) -> void:
	var largura: float = _largura(titulo, 2) + 28.0
	var placa: Rect2 = Rect2(roundf(AREA.get_center().x - largura / 2.0), 83, largura, 24)
	_caixa(placa.grow(2.0), CONTORNO)
	_caixa(placa, RUIM)
	_letras(placa.position + Vector2(14, 5), titulo, FUNDO, 2)


func _desenhar_espera() -> void:
	var y: float = 126.0
	if _quem_saiu != "":
		_texto_no_meio(AREA, y, "%s saiu ou a conexão caiu. A sala continua aberta." % _quem_saiu, RUIM)
		y += 20.0
	if _turno.quantos_jogadores() >= _turno.jogadores_para_comecar():
		_texto_no_meio(AREA, y + 16.0, "Vocês já podem começar outra partida.", CONTORNO)
		return
	var passos: Array[String] = PASSOS_DO_CONVITE if _convida_pela_steam else PASSOS_POR_ENDERECO
	for i: int in passos.size():
		var numero: Rect2 = Rect2(215, y - 6.0, 15, 15)
		_caixa(numero, CONTORNO)
		_letras(numero.position + Vector2(5, 4), str(i + 1), AMARELO)
		_texto(Vector2(238, y + 6.0), _com_nomes(passos[i]), CONTORNO)
		y += 21.0


## No lugar das vagas da equipe.
func _desenhar_dica_de_quem_joga_sozinho() -> void:
	_caixa(ESPACO_DAS_VAGAS, CARTAO_EM_ESPERA)
	var dica: Array[String] = DICA_SOZINHO_NO_CHEFAO if Fases.chefao(_turno.escolha) else DICA_SOZINHO
	for i: int in dica.size():
		_texto_no_meio(ESPACO_DAS_VAGAS, ESPACO_DAS_VAGAS.position.y + 23.0 + i * 18.0, _com_nomes(dica[i]), CONTORNO)


func _desenhar_controles() -> void:
	_letras(Vector2(268, 111), "TECLADO", FRACO)
	_letras(Vector2(346, 111), "CONTROLE", FRACO)
	var y: float = 122.0
	# Sozinho, não há para quem sinalizar.
	for linha: Array in CONTROLES.slice(0, 3) if _turno.sozinho else CONTROLES:
		_desenhar_tecla(320.0 - _largura(linha[0]) - 10.0, y, linha[0])
		_desenhar_tecla(roundf(375.0 - _largura(linha[1]) / 2.0 - 5.0), y, linha[1])
		_texto(Vector2(426, y + 12.0), linha[2], CONTORNO)
		y += 20.0


func _desenhar_controles_no_mesmo_pc() -> void:
	const COLUNAS: Array[float] = [248.0, 318.0, 398.0]
	for i: int in 3:
		var titulo: String = ["TECLADO", "TECLADO", "CONTROLE"][i]
		_letras(Vector2(roundf(COLUNAS[i] - _largura(titulo) / 2.0), 111), titulo, FRACO)
	var y: float = 122.0
	for linha: Array in CONTROLES_NO_MESMO_PC:
		for i: int in 3:
			_desenhar_tecla(roundf(COLUNAS[i] - _largura(linha[i]) / 2.0 - 5.0), y, linha[i])
		_texto(Vector2(452, y + 12.0), linha[3], CONTORNO)
		y += 20.0


func _desenhar_controle_desligado() -> void:
	_caixa(AREA.grow(2.0), CONTORNO)
	_caixa(AREA, FUNDO)
	_desenhar_titulo("CADÊ O CONTROLE?")
	var nomes: PackedStringArray = []
	for id: int in mesmo_pc.desligados:
		nomes.append(Cores.da_vaga(_turno.vaga_de(id))["nome"])
	_texto_no_meio(AREA, 150, "Desligou: %s. A partida está parada." % ", ".join(nomes), CONTORNO)
	_texto_no_meio(AREA, 182, "Ligue de novo para continuar.", CONTORNO)
	_texto_no_meio(AREA, 204, "Ou aperte o botão de pegar em outro controle ou em uma metade livre do teclado.", CONTORNO)


func _desenhar_tecla(x: float, y: float, nome: String) -> void:
	var tecla: Rect2 = Rect2(x, y, _largura(nome) + 10.0, 16)
	_caixa(tecla, CONTORNO)
	_caixa(tecla.grow_individual(-1, -1, -1, -3), AMARELO)
	_letras(tecla.position + Vector2(5, 4), nome, CONTORNO)


func _desenhar_resultado() -> void:
	for i: int in Audiencia.MAXIMO_DE_ESTRELAS:
		var centro: Vector2 = Vector2(415 + i * 65, 137)
		_estrela(centro, 29.0, CONTORNO)
		_estrela(centro, 24.0, AMARELO if i < _turno.estrelas else BARRA_VAZIA)
	var texto: String = "AUDIÊNCIA MÉDIA: %d" % roundi(_turno.media)
	_letras(Vector2(_meio(AREA, texto, 2), 167), texto, CONTORNO, 2)
	if _turno.tenta_de_novo():
		_texto_no_meio(AREA, 197, "O chefão cai com %d estrelas. Mais uma vez?" % Chefao.estrelas_para_vencer(), FRACO)
	elif _turno.estrelas < Audiencia.MAXIMO_DE_ESTRELAS:
		var meta: float = Audiencia.media_para(_turno.estrelas + 1, _turno.sozinho)
		_texto_no_meio(AREA, 197, "Mais uma estrela com média %d." % roundi(meta), FRACO)
	else:
		_texto_no_meio(AREA, 197, "Programa perfeito!", FRACO)
	if progresso.recorde:
		var antes: String = "Primeira vez nesta fase"
		if progresso.antes > 0:
			antes = "Antes: %d estrela%s" % [progresso.antes, "s" if progresso.antes > 1 else ""]
		_desenhar_novidade(NOVIDADE_DA_ESQUERDA, "RECORDE!", antes)
	if not progresso.abriram.is_empty():
		var nomes: PackedStringArray = []
		for fase: int in progresso.abriram:
			nomes.append(str(fase))
		var titulo: String = "NOVA FASE: %s" if nomes.size() == 1 else "NOVAS: %s"
		_desenhar_novidade(NOVIDADE_DA_DIREITA, titulo % " E ".join(nomes),
				"Vá até lá na cidade" if _escolhe_a_fase else "Para quando você criar a sala")


func _desenhar_novidade(area: Rect2, titulo: String, detalhe: String) -> void:
	_caixa(area, CONTORNO)
	_caixa(area.grow(-2.0), AMARELO)
	_letras(Vector2(_meio(area, titulo, 2), area.position.y + 8), titulo, CONTORNO, 2)
	_texto_no_meio(area, area.position.y + 37, detalhe, CONTORNO)


func _desenhar_vaga(vaga: int) -> void:
	var cartao: Rect2 = Rect2(VAGA.position + Vector2(vaga * ENTRE_VAGAS, 0), VAGA.size)
	var id: int = _turno.vagas[vaga] if vaga < _turno.vagas.size() else Turno.NENHUM
	if id == Turno.NENHUM:
		_caixa(cartao, LINHA)
		_caixa(cartao.grow(-2.0), FUNDO)
		var cinza: Color = BARRA_VAZIA.darkened(0.15)
		_letras(Vector2(_meio(cartao, "VAGA LIVRE"), cartao.position.y + (16 if mesmo_pc != null else 23)), "VAGA LIVRE", cinza)
		if mesmo_pc != null:
			_letras(Vector2(_meio(cartao, "PEGAR: ENTRAR"), cartao.position.y + 31), "PEGAR: ENTRAR", cinza.darkened(0.25))
		return
	var pronto: bool = id in _turno.prontos
	var quem: Dictionary = Cores.da_vaga(vaga)
	_caixa(cartao, BOM if pronto else BARRA_VAZIA)
	_caixa(cartao.grow(-2.0), CARTAO_EM_ESPERA)
	draw_texture(_textura(quem["sprite"]), cartao.position + Vector2(4, 2))
	var x: float = cartao.position.x + 42.0
	_letras(Vector2(x, cartao.position.y + 10), (quem["nome"] as String).to_upper(), CONTORNO)
	if mesmo_pc != null:
		if mesmo_pc.aparelhos.has(id):
			_letras(Vector2(x, cartao.position.y + 23), mesmo_pc.aparelhos[id].nome().to_upper(), FRACO)
	elif id == _meu_id:
		_letras(Vector2(x, cartao.position.y + 23), "É VOCÊ", FRACO)
	if _turno.fase != Turno.Fase.ESPERANDO:
		_letras(Vector2(x, cartao.position.y + 37), "PRONTO!" if pronto else "FALTA", BOM.darkened(0.2) if pronto else RUIM)


## O que este jogador faz agora.
func _desenhar_faixa() -> void:
	var texto: String = "ESPERANDO MAIS UM JOGADOR"
	var cor: Color = CARTAO_EM_ESPERA
	if _turno.quantos_jogadores() >= _turno.jogadores_para_comecar():
		if _meu_id in _turno.prontos:
			texto = "VOCÊ ESTÁ PRONTO. FALTA O RESTO DA EQUIPE"
		else:
			texto = {
				Turno.Fase.INICIO: "APERTE {confirmar} PARA COMEÇAR" if _turno.sozinho else "APERTE {confirmar} QUANDO ESTIVER PRONTO",
				Turno.Fase.RESULTADO: "APERTE {confirmar} PARA VOLTAR À CIDADE",
			}.get(_turno.fase, "APERTE {confirmar} PARA COMEÇAR OUTRA PARTIDA")
			if _turno.tenta_de_novo():
				texto = "APERTE {confirmar} PARA TENTAR DE NOVO. {cidade}: CIDADE"
				if not _escolhe_a_fase:
					texto = "APERTE {confirmar} PARA TENTAR DE NOVO"
			texto = texto.format({ "confirmar": Comandos.nome(&"confirmar").to_upper(), "cidade": Comandos.nome(&"cidade").to_upper() })
			cor = AMARELO
	if mesmo_pc != null:
		if _turno.quantos_jogadores() < _turno.jogadores_para_comecar():
			texto = "CADA UM APERTA O PRÓPRIO BOTÃO DE PEGAR PARA ENTRAR"
		else:
			texto = "TODOS PRONTOS? CADA UM APERTA O BOTÃO DE PEGAR"
			if _turno.tenta_de_novo():
				texto = "PARA TENTAR DE NOVO, CADA UM APERTA O BOTÃO DE PEGAR"
			elif _turno.fase == Turno.Fase.RESULTADO:
				texto = "PARA VOLTAR À CIDADE, CADA UM APERTA O BOTÃO DE PEGAR"
		cor = AMARELO
	_caixa(FAIXA, cor)
	_letras(Vector2(_meio(FAIXA, texto), FAIXA.position.y + 7), texto, CONTORNO)


## Troca {acao} pela tecla ou pelo botão que a pessoa está usando.
func _com_nomes(texto: String) -> String:
	var nomes: Dictionary = {}
	for acao: StringName in Comandos.NOMES:
		nomes[String(acao)] = Comandos.nome(acao)
	return texto.format(nomes)


func _textura(sprite: String) -> Texture2D:
	if not _texturas.has(sprite):
		_texturas[sprite] = load(Layout.SPRITES % ("personagens/%s_frente" % sprite))
	return _texturas[sprite]
