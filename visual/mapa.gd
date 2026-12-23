extends "res://visual/desenho.gd"
## O prédio: chão, parede, estúdios e móveis, nos lugares que dados/layout.gd lê.
## Os estúdios e os móveis entram na mesma ordem de profundidade dos jogadores.

const Dados: GDScript = preload("res://dados/estudio.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const EstudioDeTv: GDScript = preload("res://visual/estudio_de_tv.gd")
const CENA_DO_ESTUDIO: PackedScene = preload("res://visual/estudio_de_tv.tscn")
const TELA: Vector2 = Vector2(960, 540)
## Quanto ele leva para sair da estação, e para chegar.
const SEGUNDOS_DO_TREM: float = 1.2
## Quanto o caminhão leva para se afastar, e para voltar.
const SEGUNDOS_DO_CAMINHAO: float = 1.0
## Quanto a ponte leva para subir, e para descer.
const SEGUNDOS_DA_PONTE: float = 0.5
const CATAPULTA: String = "castelo/catapulta_%s"
const PECA_DO_DISCO: String = "giratorio/%s"
## As luzes da borda dele, que piscam antes de girar.
const LUZES_DO_DISCO: int = 24
const DO_CENTRO_ATE_A_LUZ: float = 105.5
## Os desenhos da parede, a partir do centro do disco.
const PAREDE_EM_PE: Vector2 = Vector2(-1, 1)
const ESTRADA: Color = Color("#5b5570")
const LADRILHO: int = 32
const CHAO: Array[Color] = [Color("#5d6a8c"), Color("#586488")]
const REJUNTE: Color = Color("#4f5a7c")
const PAREDE: Color = Color("#3b3160")
const PAREDE_ESCURA: Color = Color("#322952")
const PAREDE_CLARA: Color = Color("#453a6e")
const FIM_DA_PAREDE: float = 85.0
const FAIXA_DA_ZONA: Texture2D = preload("res://arte/partida/interface/faixa_zona.png")
const JANGADA: Texture2D = preload("res://arte/plantas/sprites/jangada.png")
const MARGEM_DA_FAIXA: float = 4.0
const COR_DA_VAGA: Color = Color("#c3cade")
const CANTO_DA_VAGA: Vector2 = Vector2(9, 2)
const LADO_DA_VAGA: Vector2 = Vector2(2, 5)
const MESA: String = "res://arte/partida/mesa_diretor/%s.png"
const MESA_PROVISORIA: String = "res://visual/provisorio/%s.png"
## Na mesa do diretor, a partir do canto dela: a primeira tela, a faixa do estúdio e o botão.
const TELA_DA_MESA: Rect2 = Rect2(9, 4, 25, 16)
const FAIXA_DA_MESA: Rect2 = Rect2(9, 22, 25, 3)
const BOTAO_DA_MESA: Rect2 = Rect2(11, 32, 20, 6)
const ENTRE_TELAS: float = 34.0

## Número -> estúdio.
var estudios: Dictionary[int, EstudioDeTv] = {}
## Os móveis desenhados.
var _moveis: Array[Sprite2D] = []
var _predio: Dados
## Objeto -> a vaga dele no depósito. Continua marcada quando alguém o leva.
var _vagas: Dictionary[int, Rect2] = {}
## O que a mesa mostra agora: [programa, estado] de cada estúdio.
var _telas: Array[Array] = []
var _desenho_da_mesa: Node2D
## O estúdio cujo botão pisca, à espera do corte, ou zero.
var _a_cortar: int = 0
var _texturas_da_mesa: Dictionary[String, Texture2D] = {}
var _borda: StyleBoxTexture = StyleBoxTexture.new()
## As passagens do mapa, que o turno mantém em dia. Vazio na maioria.
var _passagens: Array[Passagem] = []
## O chão com a passagem aberta e com ela fechada. Vazio nos mapas de ladrilho.
var _fundos: Array[Texture2D] = []
## As placas do cenário que mostram o estado da passagem.
var _sinais: Array[Sprite2D] = []
## Quanto o trem está fora do lugar dele. Zero se está parado ou se o mapa não tem trem.
var _trem: float = 0.0
## Quanto o caminhão de baixo está fora do lugar dele. Só no desenho: nas regras, ele fica parado.
var _deslize: float = 0.0
## Quanto da ponte está abaixado, de 0 a 1.
var _ponte: float = 1.0
## Quanto o disco já girou desta vez, em radianos.
var _giro: float = 0.0
## A parede em cima do disco. null se o mapa não tem um.
var _parede: Sprite2D
## null se o mapa não tem uma.
var _catapulta: Sprite2D
## Os desenhos do caminhão e das rampas. Sem guardar, sumiriam depois de desenhados.
var _pecas: Dictionary[String, Texture2D] = {}
## O que está no chão -> o lugar dele com o caminhão parado.
var _lugares: Dictionary[Node2D, Vector2] = {}
var _piscou: bool = false
## Como cada passagem estava no último desenho.
var _estados: Array = []
var _fechada: bool = false


func _ready() -> void:
	_borda.texture = FAIXA_DA_ZONA
	_borda.set_texture_margin_all(MARGEM_DA_FAIXA)
	_borda.axis_stretch_horizontal = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	_borda.axis_stretch_vertical = StyleBoxTexture.AXIS_STRETCH_MODE_TILE
	montar(Fases.mapa(Fases.PRIMEIRA))


## Troca os estúdios e os móveis pelos deste prédio.
func montar(predio: Dados) -> void:
	if predio == _predio:
		return
	_predio = predio
	for antigo: Node in get_children():
		antigo.free()
	estudios.clear()
	_moveis.clear()
	_vagas.clear()
	_telas.clear()
	_passagens = []
	_fundos.clear()
	for arquivo: String in Layout.fundos(_predio.mapa):
		_fundos.append(load(arquivo))
	_sinais.clear()
	_trem = 0.0
	_deslize = 0.0
	_ponte = 1.0
	_catapulta = null
	_giro = 0.0
	_parede = null
	_lugares.clear()
	_pecas.clear()
	for trecho: Dictionary in _predio.desafio.get("trechos", []):
		for momento: String in ["aberta", "fechada"]:
			if trecho.has(momento):
				_pecas[trecho[momento]] = load(trecho[momento])
	if _predio.desafio.has("fechado_por_cima"):
		var arquivo: String = _predio.desafio["fechado_por_cima"]["arquivo"]
		_pecas[arquivo] = load(arquivo)
	if _predio.desafio.has("desliza"):
		var rampa: Dictionary = _predio.desafio["rampa"]
		for sprite: String in [rampa["aberta"], rampa["recolhida"]] + _predio.desafio["caminhao"].map(func(parte: Dictionary) -> String: return parte["sprite"]):
			_pecas[sprite] = load(Layout.SPRITES_DOS_MAPAS % sprite)
	queue_redraw()
	for numero: int in _predio.estudios:
		var estudio: EstudioDeTv = CENA_DO_ESTUDIO.instantiate()
		estudio.numero = numero
		estudio.position = _predio.estudios[numero]
		add_child(estudio)
		estudios[numero] = estudio
		_lugares[estudio] = estudio.position
	for movel: Dictionary in Layout.moveis(_predio.mapa):
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = load(movel["arquivo"])
		_por_no_chao(sprite, movel["base"])
		_moveis.append(sprite)
		if (movel["sprite"] as String).begins_with("bastidor/mesa_diretor"):
			sprite.texture = load(MESA % ("mesa_%d_telas" % estudios.size()))
			_desenho_da_mesa = Node2D.new()
			_desenho_da_mesa.position = sprite.offset
			_desenho_da_mesa.draw.connect(_desenhar_mesa)
			sprite.add_child(_desenho_da_mesa)
	if _predio.catapulta.has_area():
		for estado: String in ["armada", "disparada"]:
			_pecas[CATAPULTA % estado] = load(Layout.SPRITES_DOS_MAPAS % (CATAPULTA % estado))
		_catapulta = Sprite2D.new()
		_catapulta.texture = _pecas[CATAPULTA % "armada"]
		_por_no_chao(_catapulta, Vector2(_predio.desafio["catapulta"][0], _predio.desafio["catapulta"][1]))
	if _predio.desafio.has("disco"):
		for peca: String in ["disco", "parede_vertical", "parede_horizontal"]:
			_pecas[PECA_DO_DISCO % peca] = load(Layout.SPRITES_DOS_MAPAS % (PECA_DO_DISCO % peca))
		_parede = Sprite2D.new()
		_parede.position = Vector2(_predio.desafio["disco"]["x"], _predio.desafio["disco"]["y"])
		add_child(_parede)
		_mostrar_parede(true)
	for sinal: Dictionary in _predio.desafio.get("sinal", []):
		var sprite: Sprite2D = Sprite2D.new()
		sprite.texture = load(Layout.SPRITES_DOS_MAPAS % sinal["aberta"])
		_por_no_chao(sprite, Vector2(sinal["x"], sinal["y"]))
		_sinais.append(sprite)


## Chamar a cada quadro. "disparou" é se algo lançado por ela ainda está no ar.
func mostrar_catapulta(disparou: bool) -> void:
	if _catapulta != null:
		_catapulta.texture = _pecas[CATAPULTA % ("disparada" if disparou else "armada")]


func _por_no_chao(sprite: Sprite2D, base: Vector2) -> void:
	sprite.centered = false
	sprite.offset = Vector2(-sprite.texture.get_width() / 2, -sprite.texture.get_height())
	sprite.position = base
	_lugares[sprite] = base
	add_child(sprite)


## No aviso, o sinal alterna entre os dois desenhos e o contorno do que vai fechar pisca.
func mostrar_passagens(passagens: Array[Passagem], tempo: float) -> void:
	_passagens = passagens
	if passagens.is_empty():
		return
	var giro: float = _giro_do_disco(passagens[0], tempo)
	if _parede != null:
		_mostrar_parede((passagens[0].voltas % 2 == 0) or giro > 0.0)
		_parede.rotation = giro + (PI / 2.0 if giro > 0.0 and passagens[0].voltas % 2 == 1 else 0.0)
	var fechada: bool = passagens[0].estado == Passagem.Estado.FECHADA
	var estados: Array = passagens.map(func(passagem: Passagem) -> int: return passagem.estado)
	var pisca: bool = Passagem.Estado.AVISANDO in estados and fmod(tempo, 0.5) < 0.25
	var trem: float = _posicao_do_trem(passagens[0], tempo)
	var deslize: float = _posicao_do_caminhao(passagens[0], tempo)
	var ponte: float = _parte_da_ponte(passagens[0], tempo)
	if estados == _estados and fechada == _fechada and pisca == _piscou and trem == _trem and deslize == _deslize and ponte == _ponte and giro == _giro:
		return
	_fechada = fechada
	_estados = estados
	_piscou = pisca
	_trem = trem
	_ponte = ponte
	_giro = giro
	if deslize != _deslize:
		_deslize = deslize
		for no: Node2D in _lugares:
			no.position = na_tela(_lugares[no])
	for i: int in _sinais.size():
		_sinais[i].texture = load(Layout.SPRITES_DOS_MAPAS % _predio.desafio["sinal"][i]["fechada" if fechada or pisca else "aberta"])
	queue_redraw()


## Onde desenhar o que está neste lugar. O caminhão de baixo leva junto tudo o que está nele.
func na_tela(lugar: Vector2) -> Vector2:
	return lugar + deslocamento(lugar)


func deslocamento(lugar: Vector2) -> Vector2:
	if _deslize == 0.0:
		return Vector2.ZERO
	var faixa: Dictionary = _predio.desafio["desliza"]
	return Vector2(roundf(_deslize * smoothstep(faixa["de"], faixa["ate"], lugar.y)), 0.0)


## Afasta-se logo que as rampas recolhem e volta a tempo de elas abrirem.
func _posicao_do_caminhao(passagem: Passagem, tempo: float) -> float:
	if passagem.estado != Passagem.Estado.FECHADA or not _predio.desafio.has("desliza"):
		return 0.0
	var falta: float = passagem.muda_em - tempo
	var passou: float = passagem.segundos[Passagem.Estado.FECHADA] - falta
	return roundf(_predio.desafio["desliza"]["x"] * smoothstep(0.0, SEGUNDOS_DO_CAMINHAO, minf(passou, falta)))


func _giro_do_disco(passagem: Passagem, tempo: float) -> float:
	if passagem.estado != Passagem.Estado.FECHADA or not _predio.desafio.has("disco"):
		return 0.0
	return PI / 2.0 * clampf(1.0 - (passagem.muda_em - tempo) / passagem.segundos[Passagem.Estado.FECHADA], 0.001, 1.0)


## Deitada, ela mostra a frente. Girando, é vista só de cima.
func _mostrar_parede(em_pe: bool) -> void:
	_parede.texture = _pecas[PECA_DO_DISCO % ("parede_vertical" if em_pe else "parede_horizontal")]
	_parede.offset = PAREDE_EM_PE if em_pe else Vector2.ZERO


func _parte_da_ponte(passagem: Passagem, tempo: float) -> float:
	if passagem.estado != Passagem.Estado.FECHADA or not _predio.desafio.has("ponte"):
		return 1.0
	var falta: float = passagem.muda_em - tempo
	var passou: float = passagem.segundos[Passagem.Estado.FECHADA] - falta
	return 1.0 - smoothstep(0.0, SEGUNDOS_DA_PONTE, minf(passou, falta))


## Fechada a passagem, ele sai pela direita. Um pouco antes de abrir, chega pela esquerda.
func _posicao_do_trem(passagem: Passagem, tempo: float) -> float:
	if passagem.estado != Passagem.Estado.FECHADA or not _predio.desafio.has("trem"):
		return 0.0
	var falta: float = maxf(passagem.muda_em - tempo, 0.0)
	var passou: float = maxf(passagem.segundos[Passagem.Estado.FECHADA] - falta, 0.0)
	if falta < SEGUNDOS_DO_TREM:
		return -TELA.x * pow(falta / SEGUNDOS_DO_TREM, 2.0)
	return TELA.x * minf(pow(passou / SEGUNDOS_DO_TREM, 2.0), 1.0)


## Cada tela da mesa do diretor mostra o que o estúdio dela mostra. Chamar depois de mudar os estúdios.
## "a_cortar" é o estúdio que espera o corte, ou zero.
func atualizar_mesa(a_cortar: int, tempo: float) -> void:
	var aceso: int = a_cortar if fmod(tempo, 0.5) < 0.3 else 0
	if aceso != _a_cortar:
		_a_cortar = aceso
		_telas.clear()
	var telas: Array[Array] = []
	for numero: int in estudios:
		telas.append([estudios[numero].programa, estudios[numero].estado])
	if telas != _telas:
		_telas = telas
		_desenho_da_mesa.queue_redraw()


func _desenhar_mesa() -> void:
	for i: int in _telas.size():
		var passo: Vector2 = Vector2(ENTRE_TELAS * i, 0)
		var tela: Rect2 = Rect2(TELA_DA_MESA.position + passo, TELA_DA_MESA.size)
		var estado: EstudioDeTv.Estado = _telas[i][1]
		var nome: String = "tela_sem_sinal"
		if estado != EstudioDeTv.Estado.LIVRE and Programas.TODOS.has(_telas[i][0]):
			nome = "tela_%s" % Programas.TODOS[_telas[i][0]]["arte"]
		if not _texturas_da_mesa.has(nome):
			_texturas_da_mesa[nome] = load(MESA % nome if ResourceLoader.exists(MESA % nome) else MESA_PROVISORIA % nome)
		if estado == EstudioDeTv.Estado.AO_VIVO:
			_desenho_da_mesa.draw_rect(tela.grow(1.0), RUIM)
		elif estado == EstudioDeTv.Estado.A_SEGUIR:
			_desenho_da_mesa.draw_rect(tela.grow(1.0), AMARELO)
		_desenho_da_mesa.draw_texture(_texturas_da_mesa[nome], tela.position)
		_desenho_da_mesa.draw_rect(Rect2(FAIXA_DA_MESA.position + passo, FAIXA_DA_MESA.size), Layout.cor_do_estudio(i + 1))
		if estado == EstudioDeTv.Estado.AO_VIVO or i + 1 == _a_cortar:
			var botao: Rect2 = Rect2(BOTAO_DA_MESA.position + passo, BOTAO_DA_MESA.size)
			_desenho_da_mesa.draw_rect(botao, RUIM)
			_desenho_da_mesa.draw_rect(Rect2(botao.position + Vector2(2, 1), Vector2(botao.size.x - 4, 1)), RUIM.lightened(0.5))


## Marca no chão onde o depósito pôs cada objeto.
func mostrar_vagas(objetos: Dictionary[int, Mundo.Objeto]) -> void:
	for id: int in _vagas.keys():
		if not objetos.has(id):
			_vagas.erase(id)
			queue_redraw()
	for id: int in objetos:
		var objeto: Mundo.Objeto = objetos[id]
		if objeto.guardado or objeto.voo != null or objeto.dono != Mundo.NENHUM or not _predio.esta_na_fileira(objeto.posicao):
			continue
		var vaga: Rect2 = Dados.vaga(id, objeto.posicao)
		if _vagas.get(id, Rect2()) == vaga:
			continue
		# A vaga vazia de outro sai de baixo desta.
		for outro: int in _vagas.keys():
			if _vagas[outro].intersects(vaga):
				_vagas.erase(outro)
		_vagas[id] = vaga
		queue_redraw()


## Some com os enfeites iguais a um objeto da fase, para ninguém tentar pegar o errado.
func esconder_iguais(sprites: Array[String]) -> void:
	for movel: Sprite2D in _moveis:
		movel.visible = movel.texture.resource_path not in sprites


func _draw() -> void:
	if _fundos.is_empty():
		_desenhar_ladrilhos()
	else:
		var fechada: bool = not _passagens.is_empty() and _passagens[0].estado == Passagem.Estado.FECHADA
		if _predio.desafio.has("desliza"):
			_desenhar_caminhoes(fechada)
		else:
			draw_texture(_fundos[1 if fechada and _fundos.size() > 1 else 0], Vector2.ZERO)
			if fechada and _predio.desafio.has("fechado_por_cima"):
				var pedaco: Dictionary = _predio.desafio["fechado_por_cima"]
				var de: Rect2 = Rect2(pedaco["de"][0], pedaco["de"][1], pedaco["de"][2], pedaco["de"][3])
				draw_texture_rect_region(_pecas[pedaco["arquivo"]], Rect2(Vector2(pedaco["em"][0], pedaco["em"][1]), de.size), de)
		for i: int in _predio.desafio.get("trechos", []).size():
			var trecho: Dictionary = _predio.desafio["trechos"][i]
			var momento: String = "fechada" if i < _passagens.size() and _passagens[i].estado == Passagem.Estado.FECHADA else "aberta"
			if trecho.has(momento):
				draw_texture(_pecas[trecho[momento]], Vector2(trecho["x"], trecho["y"]))
		for jangada: Rect2 in _predio.jangadas:
			draw_texture(JANGADA, (jangada.get_center() - JANGADA.get_size() / 2.0).round())
		if fechada and _predio.desafio.has("trem") and absf(_trem) < TELA.x:
			var faixa: Array = _predio.desafio["trem"]
			var trem: Rect2 = Rect2(faixa[0], faixa[1], faixa[2], faixa[3])
			draw_texture_rect_region(_fundos[0], Rect2(trem.position + Vector2(roundf(_trem), 0), trem.size), trem)
		if fechada and _predio.desafio.has("ponte") and _ponte > 0.0:
			# Dobra para a margem direita, onde fica presa.
			var ponte: Rect2 = Rect2(_predio.desafio["ponte"][0], _predio.desafio["ponte"][1], _predio.desafio["ponte"][2], _predio.desafio["ponte"][3])
			var largura: float = roundf(ponte.size.x * _ponte)
			draw_texture_rect_region(_fundos[0], Rect2(ponte.end.x - largura, ponte.position.y, largura, ponte.size.y), ponte)
		if _parede != null:
			_desenhar_disco()
		for passagem: Passagem in _passagens:
			if passagem.estado == Passagem.Estado.AVISANDO and _piscou and _parede == null and passagem.cobre.has_area():
				for area: Rect2 in _rampas() if _predio.desafio.has("rampa") else [passagem.cobre] as Array[Rect2]:
					draw_rect(area.grow(-2.0), RUIM, false, 4.0)
	var setas: Dictionary = Layout.da_fase(_predio.mapa).get("setas", {})
	for estudio: String in setas:
		_desenhar_seta(setas[estudio].map(func(ponto: Array) -> Vector2: return Vector2(ponto[0], ponto[1])), Layout.cor_do_estudio(int(estudio)))
	_desenhar_zona(_predio.deposito, "DEPÓSITO")
	_desenhar_zona(_predio.camarim, "CAMARIM")
	_desenhar_zona(_predio.oficina, "OFICINA")
	_desenhar_zona(_predio.mesa, "MESA")
	for uso: int in _predio.alavancas:
		_desenhar_zona(_predio.areas_de_uso[uso], "PONTE")
	if _predio.catapulta.has_area():
		_desenhar_zona(_predio.catapulta, "CATAPULTA")
	for vaga: Rect2 in _vagas.values():
		_desenhar_vaga(vaga)


## Parado, ele já está no fundo.
func _desenhar_disco() -> void:
	if _giro > 0.0:
		var disco: Texture2D = _pecas[PECA_DO_DISCO % "disco"]
		draw_set_transform(_parede.position, _giro)
		draw_texture(disco, -disco.get_size() / 2.0)
		draw_set_transform(Vector2.ZERO)
	if _piscou:
		for i: int in LUZES_DO_DISCO:
			var luz: Vector2 = (_parede.position + Vector2.from_angle(TAU * i / LUZES_DO_DISCO) * DO_CENTRO_ATE_A_LUZ).round()
			draw_rect(Rect2(luz - Vector2(4, 4), Vector2(8, 8)), CONTORNO)
			draw_rect(Rect2(luz - Vector2(3, 3), Vector2(6, 6)), RUIM)


func _desenhar_caminhoes(fechada: bool) -> void:
	draw_texture(_fundos[0], Vector2.ZERO)
	if _deslize != 0.0:
		var topo: float = _predio.desafio["desliza"]["ate"]
		draw_rect(Rect2(0, topo, TELA.x, TELA.y - topo), ESTRADA)
		for parte: Dictionary in _predio.desafio["caminhao"]:
			draw_texture(_pecas[parte["sprite"]], Vector2(parte["x"] + _deslize, parte["y"]))
	var rampa: Dictionary = _predio.desafio["rampa"]
	for area: Rect2 in _rampas():
		var canto: Vector2 = area.position + Vector2(rampa["x"], rampa["y"])
		if fechada:
			# Uma ponta em cada caminhão.
			draw_texture(_pecas[rampa["recolhida"]], canto + Vector2(0, rampa["recolhida_y"][0] + 1))
			draw_texture(_pecas[rampa["recolhida"]], canto + Vector2(_deslize, rampa["recolhida_y"][1] + 1))
		else:
			draw_texture(_pecas[rampa["aberta"]], canto)


func _rampas() -> Array[Rect2]:
	var lista: Array[Rect2] = []
	for area: Array in _predio.desafio["passagens"]:
		lista.append(Rect2(area[0], area[1], area[2], area[3]))
	return lista


func _desenhar_ladrilhos() -> void:
	for y: int in range(0, int(TELA.y), LADRILHO):
		for x: int in range(0, int(TELA.x), LADRILHO):
			@warning_ignore("integer_division")
			draw_rect(Rect2(x, y, LADRILHO, LADRILHO), CHAO[(x / LADRILHO + y / LADRILHO) % 2])
			draw_rect(Rect2(x, y, LADRILHO, 1), REJUNTE)
			draw_rect(Rect2(x, y, 1, LADRILHO), REJUNTE)
	draw_rect(Rect2(0, 0, TELA.x, FIM_DA_PAREDE), PAREDE)
	for x: int in range(0, int(TELA.x), LADRILHO):
		draw_rect(Rect2(x, 0, 1, 74), PAREDE_ESCURA)
		draw_rect(Rect2(x + 1, 0, 1, 74), PAREDE_CLARA)
	draw_rect(Rect2(0, 40, TELA.x, 2), PAREDE_ESCURA)
	draw_rect(Rect2(0, 74, TELA.x, 1), Color("#5a4a86"))
	draw_rect(Rect2(0, 75, TELA.x, 5), Color("#2b2348"))
	draw_rect(Rect2(0, 80, TELA.x, FIM_DA_PAREDE - 80), CONTORNO)


## As listras cercam onde a ação funciona, e a placa diz o que é.
func _desenhar_zona(area: Rect2, nome: String) -> void:
	area.position += deslocamento(area.get_center())
	draw_style_box(_borda, area)
	var placa: Rect2 = Rect2(0, area.end.y - 9.0, _largura(nome) + 16.0, 15)
	placa.position.x = roundf(area.get_center().x - placa.size.x / 2.0)
	_caixa(placa, CONTORNO)
	_caixa(placa.grow(-1.0), AMARELO)
	_letras(Vector2(_meio(placa, nome), placa.position.y + 5), nome, CONTORNO)


## Os quatro cantos de uma vaga do depósito.
func _desenhar_vaga(vaga: Rect2) -> void:
	for x: float in [0.0, 1.0]:
		for y: float in [0.0, 1.0]:
			var canto: Vector2 = vaga.position + vaga.size * Vector2(x, y)
			draw_rect(Rect2(canto - CANTO_DA_VAGA * Vector2(x, y), CANTO_DA_VAGA), COR_DA_VAGA)
			draw_rect(Rect2(canto - LADO_DA_VAGA * Vector2(x, y), LADO_DA_VAGA), COR_DA_VAGA)


func _desenhar_seta(caminho: Array, cor: Color) -> void:
	for i: int in caminho.size() - 1:
		var trecho: Rect2 = Rect2(caminho[i], Vector2.ZERO).expand(caminho[i + 1]).grow(2.0)
		draw_rect(trecho, cor)
	var ponta: Vector2 = caminho[-1]
	var frente: Vector2 = (ponta - caminho[-2]).normalized()
	var lado: Vector2 = frente.orthogonal() * 8.0
	draw_colored_polygon(PackedVector2Array([ponta + frente * 11.0, ponta + lado, ponta - lado]), cor)
