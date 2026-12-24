extends "res://visual/ficha.gd"
## O painel do topo: audiência, tempo e um cartão por programa. Só o diretor recebe o roteiro, então
## só ele vê os ícones do que montar. Embaixo, por pouco tempo, os avisos. No palco, a próxima parada
## da câmera. Fora do ar, mostra a ficha da fase. As medidas são de arte/partida/partida.json.

const Chefao: GDScript = preload("res://dados/chefao.gd")
const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Esteira: GDScript = preload("res://base/sim/esteira.gd")
const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Disco: GDScript = preload("res://base/sim/disco.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const Figurinos: GDScript = preload("res://dados/figurinos.gd")
const EstudioDeTv: GDScript = preload("res://visual/estudio_de_tv.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Progresso: GDScript = preload("res://tv/progresso.gd")
const Pedidos: GDScript = preload("res://tv/pedidos.gd")
const INTERFACE: String = "res://arte/partida/interface/%s.png"
const FEITO: Texture2D = preload("res://arte/partida/interface/feito.png")
const VAGA_DE_OBJETO: Texture2D = preload("res://arte/partida/interface/vaga_objeto.png")
const VAGA_DE_ROUPA: Texture2D = preload("res://arte/partida/interface/vaga_roupa.png")
## Quanto das bordas dos sprites do painel e dos cartões não estica.
const MARGEM_DO_SPRITE: float = 6.0
const AREA_DA_FICHA: Rect2 = Rect2(314, 0, 332, 76)
## Onde fica cada parte dele, em cada lugar que um mapa pode pedir. "area" é com a sombra; no topo, a
## borda de cima fica fora da tela. No canto não cabem a barra nem a ampulheta.
const LUGARES: Dictionary[String, Dictionary] = {
	"topo_centro": { "area": Rect2(303, -1, 354, 71), "olho": Vector2(312, 7), "relogio": Vector2(629, 6), "completo": true,
			"cartoes": [Rect2(309, 27, 170, 36), Rect2(481, 27, 170, 36)] },
	"canto_esquerdo": { "area": Rect2(5, 4, 186, 110), "olho": Vector2(13, 13), "relogio": Vector2(181, 12), "completo": false,
			"cartoes": [Rect2(13, 30, 170, 36), Rect2(13, 68, 170, 36)] },
}
const BARRA: Rect2 = Rect2(427, 15, 106, 5)
## Com três programas ou mais, só o primeiro cartão é grande.
const COMPACTO: Rect2 = Rect2(481, 27, 56, 36)
const PASSO_DOS_COMPACTOS: float = 57.0
## A partir do canto do cartão: as vagas dos três objetos e a da roupa.
const VAGAS_DOS_OBJETOS: Array[Vector2] = [Vector2(87, 4), Vector2(107, 4), Vector2(127, 4)]
const VAGA_DA_ROUPA: Vector2 = Vector2(149, 4)
const ROUPA_NO_COMPACTO: Vector2 = Vector2(30, 4)
const FEITO_NA_VAGA: Vector2 = Vector2(9, 11)
## Do fim do painel até os avisos.
const ATE_O_AVISO: float = 2.0
const ALTURA_DO_AVISO: float = 19.0
const SEGUNDOS_DO_AVISO: float = 2.5
## Quanto tempo a faixa diz que a passagem abriu.
const SEGUNDOS_DA_ABERTURA: float = 4.0
const COR_DA_FECHADA: Color = Color("#c92f3a")
const COR_DO_ALERTA: Color = Color("#c4600f")
const COR_DO_RECADO: Color = Color("#2b6cb8")
const COR_DA_ABERTA: Color = Color("#2f8a45")
## Quanto antes de um programa entrar no ar avisar.
const SEGUNDOS_PARA_ENTRAR: float = 10.0
## Por quanto tempo o ícone que mudou no meio do bloco pisca.
const SEGUNDOS_DO_DESTAQUE: float = 7.0

var progresso: Progresso
var _turno: Turno
## Onde o painel está desenhado agora, para o escuro não o cobrir.
func area() -> Rect2:
	return _onde["area"]


## Um dos LUGARES.
var _onde: Dictionary = LUGARES["topo_centro"]
var _tempo: float = 0.0
var _sou_diretor: bool = false
var _sou_anfitriao: bool = false
## As marcas com o objeto que o roteiro pede, inteiro. Só para quem tem o roteiro.
var _prontas: Array[int] = []
## As marcas em que o móvel já está no lugar.
var _com_movel: Array[int] = []
## Quanto falta para o primeiro programa entrar no ar, ou zero.
var _falta_para_o_ar: float = 0.0
## Alcança o valor aos poucos. A diferença, ao cair, aparece em vermelho na barra.
var _valor_mostrado: float = 0.0
## Os textos na fila. O primeiro está na tela.
var _avisos: Array[String] = []
var _falta_do_aviso: float = 0.0
var _bloco_avisado: int = 0
## O último programa que o painel avisou que ia entrar no ar.
var _entrada_avisada: int = 0
var _corte_avisado: int = Turno.Corte.FEITO
## As marcas que a reviravolta mudou, e por quanto tempo ainda piscar.
var _mudaram: Array[int] = []
var _falta_da_mudanca: float = 0.0
## Até quando a roupa nova pisca: enquanto a anterior ainda vale.
var _roupa_ate: float = 0.0
var _estilos: Dictionary[String, StyleBoxTexture] = {}
var _icones: Dictionary[String, Texture2D] = {}


func _ready() -> void:
	for nome: String in ["painel_topo", "cartao_ao_vivo", "cartao_proximo", "cartao_espera", "aviso"]:
		_estilos[nome] = StyleBoxTexture.new()
		_estilos[nome].texture = load(INTERFACE % nome)
		_estilos[nome].set_texture_margin_all(MARGEM_DO_SPRITE)
	for de_que: Dictionary in DadosDosObjetos.TODOS.values() + Figurinos.TODOS.values():
		# As peças não têm ícone: o roteiro só pede objetos inteiros.
		if de_que.has("icone"):
			_icones[de_que["icone"]] = load(de_que["icone"])


func mostrar(turno: Turno, tempo: float, meu_id: int, sou_anfitriao: bool, prontas: Array[int],
		com_movel: Array[int], delta: float) -> void:
	_turno = turno
	_onde = LUGARES[Layout.da_fase(Fases.mapa(turno.escolha).mapa)["painel"]]
	_tempo = tempo
	_sou_diretor = turno.diretor == meu_id
	_sou_anfitriao = sou_anfitriao
	_prontas = prontas
	_com_movel = com_movel
	_falta_para_o_ar = turno.falta_para_o_ar(tempo)
	_valor_mostrado = lerpf(_valor_mostrado, turno.audiencia, minf(4.0 * delta, 1.0))
	_falta_da_mudanca = maxf(_falta_da_mudanca - delta, 0.0)
	_falta_do_aviso -= delta
	if _falta_do_aviso <= 0.0 and not _avisos.is_empty():
		_avisos.pop_front()
		_falta_do_aviso = SEGUNDOS_DO_AVISO
	_avisar_o_que_mudou()
	queue_redraw()


func avisar_reviravolta(mudancas: Dictionary[int, int]) -> void:
	_mudaram = mudancas.keys()
	_falta_da_mudanca = SEGUNDOS_DO_DESTAQUE
	var partes: PackedStringArray = []
	for marca: int in mudancas:
		partes.append("%d %s" % [DadosDoEstudio.numero_da_marca(marca),
				(DadosDosObjetos.TODOS[mudancas[marca]]["nome"] as String).to_upper()])
	_avisar_ja("REVIRAVOLTA!  AGORA: %s" % "  ".join(partes))


func avisar_outra_roupa(nova: int, ate: float) -> void:
	_roupa_ate = ate
	_avisar_ja("OUTRA ROUPA!  AGORA: %s" % (Figurinos.TODOS[nova]["nome"] as String).to_upper())


## No lugar do que estiver na tela.
func _avisar_ja(texto: String) -> void:
	_avisos = [texto]
	_falta_do_aviso = SEGUNDOS_DO_AVISO


func _avisar(texto: String) -> void:
	if _avisos.is_empty():
		_falta_do_aviso = SEGUNDOS_DO_AVISO
	_avisos.append(texto)


## Quem dirige, a novidade do bloco e o programa que está para entrar.
func _avisar_o_que_mudou() -> void:
	if _turno.bloco != _bloco_avisado:
		_bloco_avisado = _turno.bloco
		_entrada_avisada = Turno.NENHUM
		_avisos.clear()
		_falta_da_mudanca = 0.0
		_roupa_ate = 0.0
		if _turno.bloco == 0:
			return
		if not _roteiro_de_todos():
			_avisar("VOCÊ É O DIRETOR!" if _sou_diretor else "O DIRETOR AGORA É O %s" % _nome_do_diretor())
		var novidade: String = Fases.novidade(_turno.escolha, _turno.bloco)
		if novidade != "":
			_avisar(novidade)
		elif _falta_para_o_ar > 0.0 and Fases.chefao(_turno.escolha):
			# No chefão, só se monta antes do primeiro ato. Depois, nada sai do palco.
			if _turno.bloco == 1:
				_avisar("MONTE OS MÓVEIS NAS MARCAS!")
		elif _falta_para_o_ar > 0.0:
			_avisar("MONTE O ESTÚDIO %d!" % Fases.numero_do_estudio(_turno.escolha, _turno.programa))
		if _turno.corte != Turno.Corte.FEITO:
			# O mais urgente vem primeiro.
			var seguinte: String = Programas.TODOS[_turno.programa]["grade"]
			if Fases.chefao(_turno.escolha):
				seguinte = "ATO %d, %s" % [_turno.bloco, Chefao.ato(_turno.bloco)["nome"].to_upper()]
			_avisos.push_front("CORTE NA MESA! A SEGUIR: %s" % seguinte)
			_falta_do_aviso = SEGUNDOS_DO_AVISO
	if _turno.corte != Turno.Corte.FEITO:
		if _turno.corte == Turno.Corte.TELA_PRETA and _corte_avisado != _turno.corte:
			_avisar_ja("TELA PRETA! CORTE NA MESA DO DIRETOR!")
			_falta_do_aviso = INF
		_corte_avisado = _turno.corte
		return
	if _corte_avisado == Turno.Corte.TELA_PRETA:
		_avisos.clear()
	_corte_avisado = _turno.corte
	var preparando: bool = _falta_para_o_ar > 0.0
	var entra: int = _turno.programa if preparando else _turno.proximo_programa
	var falta: float = _falta_para_o_ar if _falta_para_o_ar > 0.0 else _falta_do_bloco()
	if _turno.bloco > 0 and entra != Turno.NENHUM and entra != _entrada_avisada and falta <= SEGUNDOS_PARA_ENTRAR:
		_entrada_avisada = entra
		# Com outro aviso na tela, este chegaria atrasado.
		if _avisos.is_empty():
			_avisar("%s %s EM %d SEGUNDOS!" % [Programas.TODOS[_turno.programa]["grade"], "ENTRA" if preparando else "ACABA", ceili(falta)])


func _roteiro_de_todos() -> bool:
	return _turno.sozinho or _turno.no_mesmo_pc


func _nome_do_diretor() -> String:
	return (Cores.da_vaga(_turno.vaga_de(_turno.diretor))["nome"] as String).to_upper()


func _draw() -> void:
	if _turno == null:
		return
	if _turno.bloco == 0:
		var ficha: Rect2 = _area_da_ficha(AREA_DA_FICHA, _turno.escolha)
		_caixa(ficha.grow_individual(2, 0, 2, 2), CONTORNO)
		_caixa(ficha, FUNDO)
		_desenhar_ficha(ficha, _turno.escolha, progresso.melhor(_turno.escolha),
				"%s: VOLTAR À CIDADE" % Comandos.nome(&"cidade") if _sou_anfitriao else "O ANFITRIÃO ESCOLHE A FASE")
		return
	if _sou_diretor:
		_desenhar_proxima_marca()
	draw_style_box(_estilos["painel_topo"], _onde["area"])
	_desenhar_audiencia()
	_desenhar_relogio()
	_desenhar_cartoes()
	if not _avisos.is_empty():
		_desenhar_aviso()
	if not _turno.passagens.is_empty():
		_desenhar_passagem(_a_mostrar())


func _desenhar_audiencia() -> void:
	var valor: float = _turno.audiencia
	var olho: Vector2 = _onde["olho"]
	draw_rect(Rect2(olho + Vector2(5, 0), Vector2(10, 10)), CONTORNO)
	draw_rect(Rect2(olho + Vector2(2, 2), Vector2(16, 6)), CONTORNO)
	draw_rect(Rect2(olho + Vector2(0, 4), Vector2(20, 2)), CONTORNO)
	draw_rect(Rect2(olho + Vector2(5, 2), Vector2(10, 6)), Color.WHITE)
	draw_rect(Rect2(olho + Vector2(3, 4), Vector2(14, 2)), Color.WHITE)
	draw_rect(Rect2(olho + Vector2(7, 2), Vector2(6, 6)), Color("#4c86c8"))
	draw_rect(Rect2(olho + Vector2(9, 4), Vector2(2, 2)), CONTORNO)
	_letras(olho + Vector2(24, -1), str(ceili(valor)), RUIM if valor < 25.0 else CONTORNO, 2)
	if not _onde["completo"]:
		return
	var momento: String = "FORA DO AR" if _turno.fora_do_ar() else "NO AR"
	if _turno.corte != Turno.Corte.FEITO:
		momento = "INTERVALO" if _turno.corte == Turno.Corte.INTERVALO else "TELA PRETA"
	elif _falta_para_o_ar > 0.0:
		momento = "PREPARAÇÃO"
	_letras(Vector2(_meio(BARRA, momento), 3), momento, FRACO)
	draw_rect(BARRA.grow(1.0), CONTORNO)
	draw_rect(_pedaco(maxf(valor, _valor_mostrado)), RUIM.lightened(0.4) if _valor_mostrado > valor else BOM.lightened(0.4))
	draw_rect(_pedaco(minf(valor, _valor_mostrado)), RUIM if valor < 25.0 else (MEDIO if valor < 50.0 else BOM))


func _pedaco(valor: float) -> Rect2:
	return Rect2(BARRA.position, Vector2(BARRA.size.x * valor / Audiencia.MAXIMO, BARRA.size.y))


## Quanto falta para a partida acabar.
func _desenhar_relogio() -> void:
	var texto: String = _tempo_escrito(_falta_do_bloco() + _turno.segundos_depois)
	_letras(_onde["relogio"] - Vector2(_largura(texto, 2), 0), texto, CONTORNO, 2)
	if not _onde["completo"]:
		return
	# A ampulheta.
	for y: float in [3.0, 20.0]:
		draw_rect(Rect2(635, y, 16, 3), Color("#7a4a28"))
	for linha: int in 7:
		draw_rect(Rect2(637 + linha, 6 + linha, 12 - 2 * mini(linha, 5), 1), Color("#8fd3f0"))
		draw_rect(Rect2(637 + linha, 19 - linha, 12 - 2 * mini(linha, 5), 1), Color("#f2b134"))


func _falta_do_bloco() -> float:
	if _turno.corte == Turno.Corte.TELA_PRETA:
		# O relógio da partida espera o corte.
		return _turno.segundos_do_bloco
	return maxf(_turno.fim - _tempo, 0.0)


func _tempo_escrito(segundos: float) -> String:
	var falta: int = ceili(segundos)
	@warning_ignore("integer_division")
	return "%d:%02d" % [falta / 60, falta % 60]


## Com dois programas, os dois mostram tudo. Com mais, só cabe um: o que se monta agora.
func _desenhar_cartoes() -> void:
	var cartoes: Array = _onde["cartoes"]
	var agora: int = _turno.programa
	var proximo: int = _turno.proximo_programa
	if Fases.chefao(_turno.escolha):
		# O programa é sempre o mesmo: o segundo cartão diz qual ato vem depois.
		_desenhar_cartao(cartoes[0], agora)
		var depois: String = "FIM DA PARTIDA" if _turno.bloco >= _turno.total else "A SEGUIR: ATO %d" % (_turno.bloco + 1)
		draw_style_box(_estilos["cartao_espera"], cartoes[1])
		_letras(Vector2(_meio(cartoes[1], depois), cartoes[1].position.y + 15), depois, FRACO)
		return
	if Fases.programas(_turno.escolha).size() < 3:
		_desenhar_cartao(cartoes[0], agora)
		if proximo != Turno.NENHUM:
			_desenhar_cartao(cartoes[1], proximo)
		else:
			draw_style_box(_estilos["cartao_espera"], cartoes[1])
			_letras(Vector2(_meio(cartoes[1], "FIM DA PARTIDA"), cartoes[1].position.y + 15), "FIM DA PARTIDA", FRACO)
		return
	var ordem: Array[int] = [agora, proximo, _turno.programa_depois_do_proximo()]
	if _falta_para_o_ar == 0.0 and proximo != Turno.NENHUM:
		ordem = [proximo, agora, _turno.programa_depois_do_proximo()]
	_desenhar_cartao(cartoes[0], ordem[0])
	var compacto: Rect2 = COMPACTO
	for id: int in ordem.slice(1):
		if id != Turno.NENHUM:
			_desenhar_compacto(compacto, id)
			compacto.position.x += PASSO_DOS_COMPACTOS


func _ao_vivo(id: int) -> bool:
	return id == _turno.programa and _falta_para_o_ar == 0.0


## Vermelha para o que está no ar, amarela para o próximo e bege para os outros.
func _moldura(id: int) -> StyleBoxTexture:
	if _ao_vivo(id):
		return _estilos["cartao_ao_vivo"]
	return _estilos["cartao_proximo" if _entra_agora(id) else "cartao_espera"]


func _entra_agora(id: int) -> bool:
	return id == (_turno.programa if _falta_para_o_ar > 0.0 else _turno.proximo_programa)


func _quando(id: int) -> String:
	if _ao_vivo(id):
		return "AO VIVO"
	if id == _turno.programa:
		return "CORTE!" if _turno.corte == Turno.Corte.TELA_PRETA else _tempo_escrito(_falta_para_o_ar)
	if id == _turno.proximo_programa:
		return _tempo_escrito(_falta_do_bloco())
	return _tempo_escrito(_falta_do_bloco() + _turno.segundos_do_proximo)


func _desenhar_cartao(cartao: Rect2, id: int) -> void:
	var canto: Vector2 = cartao.position
	draw_style_box(_moldura(id), cartao)
	_desenhar_numero(canto + Vector2(5, 5), 15, Fases.numero_do_estudio(_turno.escolha, id))
	var titulo: String = Programas.TODOS[id]["grade"]
	if Fases.chefao(_turno.escolha):
		titulo = "ATO %d DE %d" % [_turno.bloco, _turno.total]
	_letras(canto + Vector2(24, 5), titulo, CONTORNO)
	_letras(canto + Vector2(24, 15), _quando(id), RUIM if _ao_vivo(id) or _entra_agora(id) else FRACO)
	var marcas: Array[int] = _marcas_de(id)
	if Fases.chefao(_turno.escolha):
		# Todos sabem quantos pedidos já estão servidos, mas só o diretor sabe o quê, pelos balões.
		_letras(canto + Vector2(116, 11), _contagem(id), CONTORNO, 2)
		_desenhar_blocos(canto, _servidos())
		return
	if marcas.is_empty():
		# Quem não dirige sabe quanto falta, mas não o quê.
		var contagem: String = "%d/%d" % [_prontos_de(id), Programas.partes(id)]
		_letras(canto + Vector2(116, 11), contagem, CONTORNO, 2)
		var cheios: Array[bool] = []
		for i: int in Programas.partes(id):
			cheios.append(i < _prontos_de(id))
		_desenhar_blocos(canto, cheios)
		return
	var moveis: Dictionary = Programas.TODOS[id].get("moveis", {})
	var prontos: Array[bool] = []
	for i: int in marcas.size():
		var pronto: bool = marcas[i] in _prontas
		# O ícone é o da próxima peça: antes o móvel, depois o objeto.
		var peca: int = _turno.roteiro[marcas[i]]
		if not moveis.is_empty():
			prontos.append(marcas[i] in _com_movel)
			if marcas[i] not in _com_movel:
				peca = moveis[DadosDoEstudio.numero_da_marca(marcas[i])]
		prontos.append(pronto)
		var vaga: Vector2 = canto + VAGAS_DOS_OBJETOS[i]
		var mudou: bool = marcas[i] in _mudaram and _falta_da_mudanca > 0.0
		_desenhar_icone(vaga, VAGA_DE_OBJETO, DadosDosObjetos.TODOS[peca]["icone"], pronto, mudou)
		var numero: String = str(DadosDoEstudio.numero_da_marca(marcas[i]))
		_letras(Vector2(_meio(Rect2(vaga, Vector2(18, 18)), numero), canto.y + 25), numero, FRACO)
	_desenhar_blocos(canto, prontos)
	_desenhar_roupa(canto + VAGA_DA_ROUPA, id)


## Um bloco por parte da montagem. Na cozinha, dois por marca, juntos: o móvel e o objeto.
func _desenhar_blocos(canto: Vector2, cheios: Array[bool]) -> void:
	for i: int in cheios.size():
		draw_rect(Rect2(canto + Vector2(5, 27) + EstudioDeTv.lugar_do_bloco(i, cheios.size()),
				Vector2(EstudioDeTv.largura_do_bloco(cheios.size()), 4)), BOM if cheios[i] else BARRA_VAZIA)


func _prontos_de(id: int) -> int:
	return _turno.prontos_agora if id == _turno.programa else _turno.prontos_no_proximo


func _desenhar_compacto(cartao: Rect2, id: int) -> void:
	var canto: Vector2 = cartao.position
	draw_style_box(_moldura(id), cartao)
	_desenhar_numero(canto + Vector2(5, 5), 15, Fases.numero_do_estudio(_turno.escolha, id))
	_letras(Vector2(_meio(cartao, Programas.TODOS[id]["grade"]), canto.y + 24), Programas.TODOS[id]["grade"],
			RUIM if _ao_vivo(id) else CONTORNO)
	if not _ao_vivo(id):
		_letras(canto + Vector2(25, 9), _quando(id), RUIM if _entra_agora(id) else FRACO)
	elif not _marcas_de(id).is_empty():
		# O programa no ar pode pedir outra roupa, e isto é tudo que cabe dele.
		_desenhar_roupa(canto + ROUPA_NO_COMPACTO, id)
	else:
		_letras(canto + Vector2(28, 9), _contagem(id), CONTORNO)


## Quanto está pronto: no chefão, pedidos servidos de quantos há; nas outras fases, as partes do cenário.
func _contagem(id: int) -> String:
	if not Fases.chefao(_turno.escolha):
		return "%d/%d" % [_prontos_de(id), Programas.partes(id)]
	var com_pedido: int = 0
	for marca: int in _turno.pedidos_das_marcas:
		com_pedido += 1 if _turno.pedidos_das_marcas[marca][0] != Pedidos.Estado.SEM_PEDIDO else 0
	return "%d/%d" % [_servidos().count(true), com_pedido]


## Um bloco por marca do chefão, cheio quando o pedido dela está em cena.
func _servidos() -> Array[bool]:
	var cheios: Array[bool] = []
	for marca: int in _turno.pedidos_das_marcas:
		cheios.append(_turno.pedidos_das_marcas[marca][0] in [Pedidos.Estado.SERVIDO, Pedidos.Estado.MOSTRADO])
	return cheios


## As marcas do roteiro no estúdio deste programa, em ordem. Vazio para quem não tem o roteiro.
func _marcas_de(id: int) -> Array[int]:
	var marcas: Array[int] = []
	for marca: int in _turno.roteiro:
		if DadosDoEstudio.estudio_da_marca(marca) == _turno.estudio_de(id):
			marcas.append(marca)
	marcas.sort()
	return marcas


func _desenhar_roupa(vaga: Vector2, id: int) -> void:
	var roupa: int = _turno.roupa_pedida if id == _turno.programa else _turno.proxima_roupa
	if Figurinos.TODOS.has(roupa):
		_desenhar_icone(vaga, VAGA_DE_ROUPA, Figurinos.TODOS[roupa]["icone"], _turno.figurino == roupa,
				id == _turno.programa and _tempo < _roupa_ate)


func _desenhar_icone(vaga: Vector2, fundo: Texture2D, icone: String, feito: bool, mudou: bool) -> void:
	draw_texture(fundo, vaga)
	if mudou and fmod(_tempo, 0.5) < 0.3:
		_caixa(Rect2(vaga, fundo.get_size()), RUIM)
		_caixa(Rect2(vaga, fundo.get_size()).grow(-1.0), FUNDO)
	draw_texture(_icones[icone], vaga + Vector2.ONE)
	if feito:
		draw_texture(FEITO, vaga + FEITO_NA_VAGA)


## Embaixo do painel: no meio dele ou, no canto, a partir da borda.
func _area_do_aviso(largura: float, altura: float) -> Rect2:
	var painel: Rect2 = _onde["area"]
	var x: float = roundf(painel.get_center().x - largura / 2.0) if _onde["completo"] else painel.position.x
	return Rect2(x, painel.end.y + ATE_O_AVISO, largura, altura)


func _desenhar_aviso() -> void:
	var largura: float = _largura(_avisos[0]) + 30.0
	var area: Rect2 = _area_do_aviso(largura, ALTURA_DO_AVISO)
	draw_style_box(_estilos["aviso"], area)
	draw_rect(Rect2(area.position + Vector2(8, 5), Vector2(3, 6)), AMARELO)
	draw_rect(Rect2(area.position + Vector2(8, 12), Vector2(3, 2)), AMARELO)
	_letras(area.position + Vector2(20, 6), _avisos[0], FUNDO)


## Com mais de uma no mapa, primeiro a que vai fechar, depois a que acabou de abrir.
func _a_mostrar() -> int:
	for estado: int in [Passagem.Estado.AVISANDO, Passagem.Estado.ABERTA]:
		for i: int in _turno.passagens.size():
			var passagem: Passagem = _turno.passagens[i]
			if passagem.estado == estado and (estado != Passagem.Estado.ABERTA
					or passagem.muda_em - _tempo >= passagem.segundos[Passagem.Estado.ABERTA] - SEGUNDOS_DA_ABERTURA):
				return i
	for i: int in _turno.passagens.size():
		if _turno.passagens[i].estado == Passagem.Estado.FECHADA:
			return i
	return 0


## O estado da passagem do mapa. Se já há um aviso, fica embaixo dele.
func _desenhar_passagem(qual: int) -> void:
	var passagem: Passagem = _turno.passagens[qual]
	var textos: Dictionary = Fases.mapa(_turno.escolha).desafio["avisos"]
	var falta: float = maxf(passagem.muda_em - _tempo, 0.0)
	var texto: String = _deste(textos["aberta_virada" if textos.has("aberta_virada") and passagem.voltas % 2 == 1 else "aberta"], qual)
	var cor: Color = COR_DA_ABERTA
	if passagem is Disco and passagem.estado == Passagem.Estado.ABERTA:
		if _turno.proximo_programa == Turno.NENHUM or _turno.falta_para_o_ar(_tempo) > 0.0:
			return
		texto = "%s %d:%02d" % [textos["espera"], ceili(_turno.fim - _tempo) / 60, ceili(_turno.fim - _tempo) % 60]
		cor = COR_DO_RECADO
	elif passagem.estado == Passagem.Estado.ABERTA:
		if texto == "" or falta < passagem.segundos[Passagem.Estado.ABERTA] - SEGUNDOS_DA_ABERTURA:
			return
	else:
		var fechada: bool = passagem.estado == Passagem.Estado.FECHADA
		var chave: String = "fechada" if fechada else "avisando"
		# Um texto para cada volta, como o lado para onde o navio inclina.
		if textos.has(chave + "_virada") and passagem.voltas % 2 == 1:
			chave += "_virada"
		texto = _deste(textos[chave], qual)
		if texto == "":
			return
		cor = COR_DA_FECHADA if fechada else COR_DO_ALERTA
		if passagem.muda_em == 0.0:
			# Um portão, que espera alguém na placa.
			cor = COR_DO_RECADO
		else:
			texto = "%s  %d" % [texto, ceili(falta)]
			if passagem is Esteira:
				cor = COR_DO_RECADO
	var largura: float = _largura(texto) + 30.0
	var area: Rect2 = _area_do_aviso(largura, ALTURA_DO_AVISO - 2.0)
	if not _avisos.is_empty():
		area.position.y += ALTURA_DO_AVISO + 1.0
	_caixa(area, CONTORNO)
	_caixa(area.grow(-1.0), cor)
	draw_rect(Rect2(area.position + Vector2(8, 4), Vector2(3, 6)), AMARELO)
	draw_rect(Rect2(area.position + Vector2(8, 11), Vector2(3, 2)), AMARELO)
	_letras(area.position + Vector2(20, 5), texto, FUNDO)


## Um texto para todas, ou uma lista com o de cada passagem.
func _deste(textos: Variant, qual: int) -> String:
	return textos[qual] if textos is Array else textos


func _desenhar_proxima_marca() -> void:
	if _turno.proxima_marca == Turno.NENHUM:
		return
	var tamanho: Vector2 = Ajustes.QUADRO_DA_CAMERA
	var quadro: Rect2 = Rect2(Fases.mapa(_turno.escolha, _turno.virado).quadros[_turno.proxima_marca] - tamanho / 2.0, tamanho).grow(-3.0)
	var direita: Vector2 = Vector2(quadro.end.x, quadro.position.y)
	var embaixo: Vector2 = Vector2(quadro.position.x, quadro.end.y)
	for lado: Array in [[quadro.position, direita], [direita, quadro.end], [quadro.end, embaixo], [embaixo, quadro.position]]:
		draw_dashed_line(lado[0], lado[1], AMARELO, 2.0, 8.0)
	escrever(self, Vector2(quadro.get_center().x, quadro.end.y + 24.0), "A câmera vem aqui", AMARELO, 1, FONTE_PEQUENA)
