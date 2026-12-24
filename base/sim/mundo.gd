extends RefCounted
## Regras dos jogadores e dos objetos na sala. Roda sem abrir o jogo.

## Um objeto foi pego, solto, arremessado, quebrado ou consertado.
## Uma passagem acaba de levar quem estava em cima dela para outro lugar, de uma vez.
signal girou(passagem: Passagem, quanto: float)
signal objeto_mudou(id: int)
## O jogador largou o botão ou passou do ponto. "passou" só faz sentido se não deu certo.
signal conserto_terminou(jogador: int, certo: bool, passou: bool)
## Um veículo pegou o jogador: ele foi para a calçada e fica tonto até "ate".
signal atropelado(jogador: int, ate: float)
## O jogador entrou em um portal e saiu em outro lugar, de uma vez.
signal atravessou(jogador: int)
## Um lançador levou o jogador, que não anda até chegar.
signal lancado(jogador: int, lancador: int)
## Quem chegou caiu em cima de quem estava no destino: os dois largaram o que levavam.
signal derrubou(jogador: int, outro: int)
## O que está queimando mudou. Só quem decide os voos avisa; os outros recebem pela rede.
signal fogo_mudou

const Esteira: GDScript = preload("res://base/sim/esteira.gd")
const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Gelo: GDScript = preload("res://base/sim/gelo.gd")
const Inclinacao: GDScript = preload("res://base/sim/inclinacao.gd")
const Transito: GDScript = preload("res://base/sim/transito.gd")
const Portais: GDScript = preload("res://base/sim/portais.gd")
const Lancador: GDScript = preload("res://base/sim/lancador.gd")
const Fogo: GDScript = preload("res://base/sim/fogo.gd")
## O que escorrega para a esta distância da borda do chão que inclina.
const LONGE_DA_BORDA: float = 6.0
const Producao: GDScript = preload("res://base/sim/producao.gd")

## INTERAGIR é com um posto: caixa, máquina ou lixeira.
enum Tipo { PEGAR, SOLTAR, ARREMESSAR, INTERAGIR }
## Por que um objeto não encaixa onde o jogador está: ali só cabe outro, falta o que vai embaixo dele,
## ou é o caminho de uma passagem.
enum Recusa { NENHUMA, ERRADO, FALTA_O_SUPORTE, NA_PASSAGEM }
## O que um jogador pode apontar para os outros.
enum Alvo { LUGAR, OBJETO, ENCAIXE, AREA }
## O que mexer em um posto faria: tirar algo dele ou deixar nele o que está na mão.
enum Troca { NADA, TIRAR, DEIXAR }

## No lugar do id de um jogador ou de um objeto.
const NENHUM: int = 0
## Evita que a soma de muitos passos pequenos atrase um limite em um passo.
const FOLGA: float = 0.0001
const ENTRE_LANCADOS: float = 26.0
const ENTRE_NA_ESTEIRA: float = 30.0
const ANTES_DO_VIDRO: float = 8.0
## O uso de uma máquina em que alguém trabalha é este número mais o id do posto.
const USO_DO_POSTO: int = 100
## Segurando o botão com o extintor na mão, perto do fogo.
const USO_DO_EXTINTOR: int = 99
const PASSOU: float = -1.0
## Quantas vezes mais longe o anfitrião aceita um sinal: o jogador já andou desde então.
const TOLERANCIA_DO_SINAL: float = 2.0


## O caminho de um objeto arremessado.
class Voo:
	var origem: Vector2
	var destino: Vector2
	var duracao: float
	var decorrido: float = 0.0
	## Quem arremessou não agarra o próprio objeto.
	var quem: int = NENHUM
	## Da catapulta: só quem está no fim do caminho agarra, e nada quebra.
	var certeiro: bool = false

	func _init(de: Vector2, para: Vector2, velocidade: float) -> void:
		origem = de
		destino = para
		duracao = maxf(de.distance_to(para) / velocidade, 0.05)

	## Quanto do caminho já foi, de 0 a 1.
	func parte() -> float:
		return clampf(decorrido / duracao, 0.0, 1.0)

	func posicao() -> Vector2:
		return origem.lerp(destino, parte())

	func mesmo_caminho(outro: Voo) -> bool:
		return origem.is_equal_approx(outro.origem) and destino.is_equal_approx(outro.destino)


class Objeto:
	## Onde está no chão. Com dono, é onde foi pego.
	var posicao: Vector2
	var dono: int = NENHUM
	## Deixa mais lento quem carrega.
	var grande: bool = false
	var quebrado: bool = false
	## Já foi usado e precisa de recarga. Volta a valer do mesmo jeito que um quebrado.
	var gasto: bool = false
	## Fora do jogo: um objeto ainda não montado, ou as peças de um que já foi.
	var guardado: bool = false
	## Enlameado: no palco, vale como quebrado. Lava-se segurando o botão de usar em um tanque.
	var sujo: bool = false
	## null se não está no ar.
	var voo: Voo = null

	func precisa_de_conserto() -> bool:
		return quebrado or gasto


class Pedido:
	var tipo: Tipo
	var objeto: int
	## Para interagir, é o id do posto. "vetor" é só para arremessar: para onde, a partir do jogador.
	var vetor: Vector2

	func _init(novo_tipo: Tipo, novo_objeto: int, novo_vetor: Vector2 = Vector2.ZERO) -> void:
		tipo = novo_tipo
		objeto = novo_objeto
		vetor = novo_vetor


var posicoes: Dictionary[int, Vector2] = {}
var objetos: Dictionary[int, Objeto] = {}
## Lugares do chão que puxam para si um objeto solto por perto. Cada um cabe um objeto.
var encaixes: Dictionary[int, Vector2] = {}
## Encaixe -> os únicos objetos que cabem nele. Os que não estão aqui aceitam qualquer um.
var aceitos: Dictionary[int, Array] = {}
## Encaixe em cima de outro -> o de baixo, que precisa estar ocupado antes.
var suportes: Dictionary[int, int] = {}
## Encaixe -> o único dos aceitos que ele recebe agora. Só o mundo de quem decide sabe: nos outros,
## o que não serve parece encaixar até a resposta chegar.
var exigidos: Dictionary[int, int] = {}
var raio_do_encaixe: float = 0.0
## Onde ninguém pisa e nenhum objeto cai.
var paredes: Array[Rect2] = []
## Os móveis e as máquinas: barram quem anda, e o que cai neles para na frente.
var moveis: Array[Rect2] = []
## Os que também recebem coisas: soltar encostado em um deixa o objeto no meio dele.
var balcoes: Array[Rect2] = []
## O que barra quem anda em volta de cada um. É um pouco maior que o balcão.
var volta_dos_balcoes: Array[Rect2] = []
## As vagas em cima das bancadas, onde fica o que é pequeno. Cada uma cabe um.
var apoios: Array[Vector2] = []
## Objeto -> o chão que ele ocupa, a partir da base. Solto, barra quem anda. Os que não estão aqui não barram.
var volumes: Dictionary[int, Rect2] = {}
## Para onde cada jogador foi, ou tentou ir, por último.
var olhares: Dictionary[int, Vector2] = {}
## Onde ninguém pisa, mas dá para arremessar por cima. O que cai ali some.
var aguas: Array[Rect2] = []
## Por cima destes nada voa, e através deles ninguém pega nada.
var vidros: Array[Rect2] = []
## Por cima da água, onde só cabe uma pessoa de cada vez.
var jangadas: Array[Rect2] = []
## Os caminhos que abrem e fecham. Fechado, um deles é igual à água.
var passagens: Array[Passagem] = []
## null se nenhum chão escorrega.
var gelo: Gelo = null
## Onde se anda devagar, e o que cai fica sujo.
var lamas: Array[Rect2] = []
## Quanto da velocidade sobra na lama.
var fator_na_lama: float = 1.0
## Áreas de uso em que se lava o que está sujo na mão, segurando o botão.
var areas_de_lavar: Array[int] = []
var segundos_de_lavar: float = 1.0
## A velocidade de cada jogador, em pixels por segundo. Só faz diferença no gelo.
var embalos: Dictionary[int, Vector2] = {}
## Quem está em uma passagem que fechou sai dela a esta velocidade.
var velocidade_da_corrente: float = 100.0
## Onde segurar o botão de usar faz alguma coisa. O que cada área faz é regra do jogo.
var areas_de_uso: Dictionary[int, Rect2] = {}
## Quem está com o botão de usar apertado, em qualquer lugar.
var segurando: Dictionary[int, bool] = {}
## Áreas de uso que pedem um objeto quebrado na mão, em vez de mãos livres.
var areas_de_conserto: Array[int] = []
## As que servem também a quem carrega algo.
var areas_de_mao_cheia: Array[int] = []
## Um objeto pequeno largado aqui voa até "alvo". Sem tamanho, não há catapulta.
var catapulta: Rect2 = Rect2()
var alvo: Vector2 = Vector2.ZERO
## Quanto tempo o marcador leva para cruzar a barra, e entre que partes dela conserta.
var segundos_do_conserto: float = 1.0
var zona_do_conserto: Vector2 = Vector2.ZERO
## Objeto -> as peças que o formam. Ou o objeto está em jogo, ou as peças dele estão.
var receitas: Dictionary[int, Array] = {}
## As caixas, as máquinas e a lixeira, ou null.
var producao: Producao = null
## Objeto -> o tipo dele, se há vários iguais. Os outros são o próprio tipo.
var tipos: Dictionary[int, int] = {}
## Os que não quebram ao cair.
var inquebraveis: Array[int] = []
## Áreas de conserto que também montam: as peças no chão dela, e alguém de mãos livres usando.
var areas_de_montagem: Array[int] = []
## Com uma pessoa. Com mais, o tempo se divide.
var segundos_da_montagem: float = 1.0
var arremesso_maximo: float = 0.0
var velocidade_do_arremesso: float = 1.0
var raio_de_captura: float = 0.0
var chance_de_quebrar: float = 0.0
var sorteio: RandomNumberGenerator = RandomNumberGenerator.new()
## Só o anfitrião decide quem agarra um objeto no ar, o que acontece quando ele cai e quando uma
## montagem fica pronta.
var decide_voos: bool = true
## Quanto da velocidade sobra ao carregar um objeto grande.
var fator_com_objeto_grande: float = 1.0

## Quantas vezes as esteiras já tinham invertido no passo anterior.
var _voltas_da_esteira: int = 0
## O que escorregou desde que o chão inclinou, para todas as telas acertarem quando ele volta.
var _escorregaram: Array[int] = []
var _voltas_da_inclinacao: int = 0
## Os veículos que passam, ou null. Só quem decide os voos decide quem foi pego.
var transito: Transito = null
var segundos_tonto: float = 1.0
## Jogador -> até quando fica tonto.
var _tonto_ate: Dictionary[int, float] = {}
var _agora: float = 0.0
var lancadores: Array[Lancador] = []
## O fogo, ou null. O objeto que apaga, quão longe alcança e quanto tempo segurar.
var fogo: Fogo = null
var extintor: int = NENHUM
var raio_do_extintor: float = 64.0
var segundos_de_apagar: float = 1.0
## Jogador -> há quanto tempo segura o extintor.
var _apagando: Dictionary[int, float] = {}
## Jogador -> [lançador, de onde saiu, quando saiu].
var _lancados: Dictionary[int, Array] = {}
## Há quanto tempo cada jogador conserta. PASSOU depois de passar do ponto.
var _consertos: Dictionary[int, float] = {}
## Quem estava com o botão de usar apertado no passo anterior: só cada aperto é uma batida.
var _apertavam: Dictionary[int, bool] = {}
## Objeto quente que está à vista -> há quantos segundos.
var _quentes: Dictionary[int, float] = {}
## Objeto -> os segundos de trabalho já feitos. Quem para no meio não perde o que fez.
var _montagens: Dictionary[int, float] = {}
## Objeto sujo -> quantos segundos já foi lavado. Quem para no meio não perde o que lavou.
var _lavagens: Dictionary[int, float] = {}
## O que caiu na água e ninguém recolheu: [objeto, onde].
var _caidos: Array[Array] = []
var _velocidade: float
var _alcance: float
var _area: Rect2
var _entradas: Array[Vector2]


## "area" é onde a posição de um jogador pode estar.
func _init(velocidade: float, alcance: float, area: Rect2, entradas: Array[Vector2]) -> void:
	_velocidade = velocidade
	_alcance = alcance
	_area = area
	_entradas = entradas


## Coloca o jogador no ponto de entrada mais longe dos outros.
func adicionar(id: int) -> void:
	var melhor: Vector2 = _entradas[0]
	var maior_distancia: float = -1.0
	for entrada: Vector2 in _entradas:
		var distancia: float = INF
		for posicao: Vector2 in posicoes.values():
			distancia = minf(distancia, entrada.distance_to(posicao))
		if distancia > maior_distancia:
			maior_distancia = distancia
			melhor = entrada
	posicoes[id] = melhor


## O que o jogador segurava cai onde ele estava, para nenhum objeto sumir.
func remover(id: int) -> void:
	_largar(objeto_na_mao(id), posicoes.get(id, Vector2.ZERO))
	posicoes.erase(id)
	embalos.erase(id)
	olhares.erase(id)
	segurando.erase(id)
	_apertavam.erase(id)
	_consertos.erase(id)


func adicionar_objeto(id: int, posicao: Vector2, grande: bool = false) -> void:
	objetos[id] = Objeto.new()
	objetos[id].posicao = posicao
	objetos[id].grande = grande


## Muda de lugar os objetos que ninguém segura e que não estão no ar.
func levar_objetos(lugares: Dictionary[int, Vector2]) -> void:
	for id: int in lugares:
		if esta_solto(id):
			objetos[id].posicao = lugares[id]
			objeto_mudou.emit(id)


## Tira de cena um objeto que ninguém segura.
func guardar(id: int) -> void:
	if esta_solto(id):
		objetos[id].guardado = true
		objeto_mudou.emit(id)


## O contrário. Ele volta inteiro.
func trazer_de_volta(id: int) -> void:
	if objetos.has(id) and objetos[id].guardado:
		objetos[id].guardado = false
		objetos[id].quebrado = false
		objetos[id].gasto = false
		objetos[id].sujo = false
		objeto_mudou.emit(id)


func esta_solto(id: int) -> bool:
	return (objetos.has(id) and not objetos[id].guardado and objetos[id].dono == NENHUM
			and objetos[id].voo == null)


## Para trocar todos por outros. Quem segurava algo fica de mãos vazias.
func tirar_objetos() -> void:
	objetos.clear()
	producao = null
	_caidos.clear()
	_consertos.clear()
	_montagens.clear()
	_quentes.clear()


## Para trocar de sala: todos voltam aos pontos de entrada, que podem ser outros.
func mudar_entradas(entradas: Array[Vector2]) -> void:
	_entradas = entradas
	var ids: Array[int] = posicoes.keys()
	posicoes.clear()
	embalos.clear()
	for id: int in ids:
		adicionar(id)


## acoes[id] é a lista do que o jogador pediu para este passo, em ordem: botão de usar
## apertado ou não (bool), direções (Vector2) e pedidos (Pedido). Costuma ter uma direção; tem mais quando mensagens atrasadas chegam
## juntas, e cada uma vale um passo de movimento.
## Entre jogadores, vale a ordem em que aparecem em "acoes".
func passo(delta: float, acoes: Dictionary[int, Array]) -> void:
	for id: int in acoes:
		for acao: Variant in acoes[id]:
			if acao is bool:
				segurando[id] = acao
				if acao and not _apertavam.get(id, false):
					_bater(uso_de(id))
				_apertavam[id] = acao
				_avancar_conserto(id, delta)
				_avancar_lavagem(id, delta)
				_avancar_extintor(id, delta)
			elif acao is Vector2:
				mover(id, acao, delta)
			elif acao is Pedido:
				atender(id, acao)
	for id: int in objetos:
		if objetos[id].voo != null:
			_avancar_voo(id, delta)
	if producao != null:
		producao.passo(delta)
		_esfriar(delta)
	if decide_voos and not (aguas.is_empty() and passagens.is_empty()):
		_perder_na_agua()


## Some o que está solto na água e o que leva quem ficou em uma passagem fechada. Quem viaja no trem não perde nada.
func _perder_na_agua() -> void:
	for id: int in objetos:
		var objeto: Objeto = objetos[id]
		if objeto.guardado or objeto.voo != null or (objeto.dono != NENHUM and (not posicoes.has(objeto.dono) or viajando(objeto.dono))):
			continue
		var lugar: Vector2 = objeto.posicao if objeto.dono == NENHUM else posicoes[objeto.dono]
		if _na_agua(lugar):
			objeto.posicao = lugar
			objeto.dono = NENHUM
			objeto.guardado = true
			_caidos.append([id, lugar])
			objeto_mudou.emit(id)


## O que caiu desde a última vez: [objeto, onde]. Quem chama decide quando ele volta.
func recolher_caidos() -> Array[Array]:
	var lista: Array[Array] = _caidos
	_caidos = []
	return lista


func _na_agua(lugar: Vector2) -> bool:
	var fechada: Passagem = _fechada_em(lugar)
	return ((fechada != null and fechada.derruba())
			or (aguas.any(func(agua: Rect2) -> bool: return agua.has_point(lugar))
			and not jangadas.any(func(jangada: Rect2) -> bool: return jangada.has_point(lugar))
			and not passagens.any(func(passagem: Passagem) -> bool: return passagem.segura(lugar))))


## Se alguém ou um objeto pesado está em cima desta área.
func ha_peso_em(area: Rect2) -> bool:
	return (posicoes.values().any(func(lugar: Vector2) -> bool: return area.has_point(lugar))
			or objetos.keys().any(func(id: int) -> bool:
				return objetos[id].grande and esta_solto(id) and area.has_point(objetos[id].posicao)))


## A passagem fechada neste lugar, ou null.
func _fechada_em(lugar: Vector2) -> Passagem:
	for passagem: Passagem in passagens:
		if passagem.fecha(lugar):
			return passagem
	return null


## Leva quem e o que está em uma passagem que gira. Chamar a cada passo, depois de passo().
func acompanhar_passagens(tempo: float) -> void:
	_agora = tempo
	if not lancadores.is_empty():
		_lancar(tempo)
	if transito != null and decide_voos:
		_atropelar(tempo)
	for passagem: Passagem in passagens:
		var quanto: float = passagem.avancar(tempo)
		if passagem is Inclinacao:
			_inclinar(passagem, quanto)
			continue
		if passagem is Portais:
			_atravessar(passagem)
			continue
		if quanto == 0.0:
			continue
		if passagem is Esteira:
			_andar_na_esteira(passagem, quanto)
			continue
		for id: int in posicoes:
			posicoes[id] = passagem.girado(posicoes[id], quanto)
		girou.emit(passagem, quanto)
		for id: int in objetos:
			if esta_solto(id):
				objetos[id].posicao = passagem.girado(objetos[id].posicao, quanto)


## Quem pisa em um lançador vai até o destino dele, sem andar. Todas as telas fazem o mesmo; o que
## quem foi derrubado largou, só quem decide os voos decide.
func _lancar(tempo: float) -> void:
	var chegaram: Array[int] = []
	for id: int in posicoes:
		if _lancados.has(id):
			var lancador: Lancador = lancadores[_lancados[id][0]]
			posicoes[id] = lancador.no_caminho(_lancados[id][1], _lancados[id][2], tempo)
			if lancador.chegou(_lancados[id][2], tempo):
				chegaram.append(id)
			continue
		if tonto(id):
			continue
		for i: int in lancadores.size():
			if lancadores[i].zona.has_point(posicoes[id]):
				_lancados[id] = [i, posicoes[id], tempo]
				embalos.erase(id)
				lancado.emit(id, i)
				break
	for id: int in chegaram:
		var lancador: Lancador = lancadores[_lancados[id][0]]
		_lancados.erase(id)
		if not lancador.derruba:
			continue
		for outro: int in posicoes:
			if outro != id and not _lancados.has(outro) and posicoes[outro].distance_to(lancador.destino) <= lancador.raio_do_pouso:
				for caido: int in [id, outro]:
					_tonto_ate[caido] = tempo + segundos_tonto
					if decide_voos:
						_largar(objeto_na_mao(caido), posicoes[caido])
				derrubou.emit(id, outro)
				break


## Se o jogador está a caminho, levado por um lançador.
func lancado_agora(jogador: int) -> bool:
	return _lancados.has(jogador)


## Quem pisa em um portal ligado sai do outro lado. O que fica largado nele atravessa também, mas
## isso só quem decide os voos decide.
func _atravessar(portais: Portais) -> void:
	if not portais.ligados():
		return
	for id: int in posicoes:
		var portal: int = portais.portal_em(posicoes[id])
		if portal == -1:
			continue
		var saida: Vector2 = portais.saida(portal, posicoes[id])
		if saida != posicoes[id]:
			posicoes[id] = saida
			embalos.erase(id)
			atravessou.emit(id)
	if not decide_voos:
		return
	for id: int in objetos:
		if not esta_solto(id):
			continue
		var portal: int = portais.portal_em(objetos[id].posicao)
		if portal == -1:
			continue
		var saida: Vector2 = portais.saida(portal, objetos[id].posicao)
		if saida != objetos[id].posicao:
			objetos[id].posicao = _onde_fica(saida, id)
			objeto_mudou.emit(id)


## Quem um veículo pega larga o que carrega ali mesmo e vai para a calçada mais perto, tonto.
func _atropelar(tempo: float) -> void:
	for id: int in posicoes:
		if tonto(id) or not transito.pega(posicoes[id], tempo):
			continue
		_largar(objeto_na_mao(id), posicoes[id])
		atordoar(id, tempo + segundos_tonto)
		atropelado.emit(id, tempo + segundos_tonto)


## Põe o jogador na calçada, parado até "ate". Quem só recebe o aviso também chama, para não
## continuar andando até a correção chegar.
func atordoar(jogador: int, ate: float) -> void:
	if not posicoes.has(jogador):
		return
	_tonto_ate[jogador] = ate
	if transito != null and transito.na_rua(posicoes[jogador]):
		posicoes[jogador] = transito.calcada(posicoes[jogador])


func tonto(jogador: int) -> bool:
	return _tonto_ate.get(jogador, -INF) > _agora


## Onde estão os pés de quem está tonto agora.
func tontos() -> Array[Vector2]:
	var lista: Array[Vector2] = []
	for id: int in posicoes:
		if tonto(id):
			lista.append(posicoes[id])
	return lista


## Os objetos fazem fila: nenhum passa por cima do que está na frente.
func _andar_na_esteira(esteira: Esteira, quanto: float) -> void:
	var nela: Array = objetos.keys().filter(func(id: int) -> bool:
			return esta_solto(id) and esteira.faixa_em(objetos[id].posicao) != -1)
	for id: int in nela:
		var faixa: int = esteira.faixa_em(objetos[id].posicao)
		var sentido: float = esteira.sentido(faixa)
		var livre: bool = nela.all(func(outro: int) -> bool:
				var na_frente: float = (objetos[outro].posicao.x - objetos[id].posicao.x) * sentido
				return (outro == id or esteira.faixa_em(objetos[outro].posicao) != faixa or na_frente < 0.0
						or na_frente >= ENTRE_NA_ESTEIRA or (na_frente == 0.0 and outro > id)))
		if livre:
			objetos[id].posicao = esteira.girado(objetos[id].posicao, quanto)
	if _voltas_da_esteira != esteira.voltas:
		_voltas_da_esteira = esteira.voltas
		# Na volta, todas as telas acertam onde cada um ficou.
		if decide_voos:
			for id: int in nela:
				objeto_mudou.emit(id)


## Inclinado, quem anda é empurrado para o lado baixo, e o que está solto escorrega até bater em algo.
## Encaixado, em uma vaga ou em cima de um balcão, não escorrega.
func _inclinar(inclinacao: Inclinacao, segundos: float) -> void:
	if _voltas_da_inclinacao != inclinacao.voltas:
		_voltas_da_inclinacao = inclinacao.voltas
		if decide_voos:
			for id: int in _escorregaram:
				if objetos.has(id):
					objeto_mudou.emit(id)
		_escorregaram.clear()
	if segundos == 0.0:
		return
	var lado: float = inclinacao.lado()
	for id: int in posicoes:
		if viajando(id) or not inclinacao.chao.has_point(posicoes[id]):
			continue
		var destino: Vector2 = (posicoes[id] + Vector2(lado * inclinacao.empurrao_de_gente * segundos, 0.0)).clamp(_area.position, _area.end)
		if _livre(destino, id):
			posicoes[id] = destino
	var paradas: Array = encaixes.values() + apoios
	for id: int in objetos:
		var de: Vector2 = objetos[id].posicao
		if (not esta_solto(id) or de in paradas or not inclinacao.escorrega(de)
				or balcoes.any(func(balcao: Rect2) -> bool: return balcao.has_point(de))):
			continue
		var ate: Vector2 = de + Vector2(lado * inclinacao.velocidade_dos_objetos * segundos, 0.0)
		var borda: float = -LONGE_DA_BORDA if inclinacao.cai_pela_borda else LONGE_DA_BORDA
		ate.x = clampf(ate.x, inclinacao.chao.position.x + borda, inclinacao.chao.end.x - borda)
		if ate == de or _parede_em(ate) != -1 or _bate_em_algo(ate, de):
			continue
		objetos[id].posicao = ate
		if id not in _escorregaram:
			_escorregaram.append(id)


## Onde está agora o que estava neste lugar em "quando", se uma passagem o levou.
func levado_desde(lugar: Vector2, quando: float, e_gente: bool = false) -> Vector2:
	for passagem: Passagem in passagens:
		if passagem.leva_gente or not e_gente:
			lugar = passagem.levado_desde(lugar, quando)
	return lugar


## Se o jogador foi embora dentro de uma passagem. Até ela abrir, ele não faz nada.
func viajando(jogador: int) -> bool:
	var fechada: Passagem = _fechada_em(posicoes[jogador]) if posicoes.has(jogador) else null
	return fechada != null and fechada.leva_junto


## Muda onde a posição de um jogador pode estar, para uma sala de outro tamanho.
func limitar(area: Rect2) -> void:
	_area = area


## Um objeto solto vai para quem não é jogador.
func levar(id: int, quem: int) -> void:
	if esta_solto(id):
		objetos[id].dono = quem
		objeto_mudou.emit(id)


## O contrário de levar(). Fica exatamente neste lugar.
func largar(id: int, lugar: Vector2) -> void:
	objetos[id].dono = NENHUM
	objetos[id].posicao = lugar
	objeto_mudou.emit(id)


func atender(jogador: int, pedido: Pedido) -> void:
	match pedido.tipo:
		Tipo.PEGAR:
			pegar(jogador, pedido.objeto)
		Tipo.SOLTAR:
			soltar(jogador, pedido.objeto)
		Tipo.ARREMESSAR:
			arremessar(jogador, pedido.objeto, pedido.vetor)
		Tipo.INTERAGIR:
			interagir(jogador, pedido.objeto)


## Uma batida na máquina deste uso, se ela trabalha assim.
func _bater(uso: int) -> void:
	var maquina: Producao.Maquina = maquina_do_uso(uso)
	if maquina != null and maquina.modo == Producao.Modo.BATER:
		maquina.trabalhar(1.0, decide_voos)
		objeto_mudou.emit(NENHUM)


## A máquina em que alguém trabalha com este uso, ou null.
func maquina_do_uso(uso: int) -> Producao.Maquina:
	return producao.postos.get(uso - USO_DO_POSTO) as Producao.Maquina if producao != null else null


## O que está quente esfria na mão, no chão e, se a produção não disser o contrário, encaixado em
## uma marca. Frio, vira o que a produção diz.
func _esfriar(delta: float) -> void:
	for id: int in objetos.keys():
		if not producao.esfriam.has(tipo(id)):
			continue
		if objetos[id].guardado:
			_quentes.erase(id)
			continue
		if not producao.esfria_no_encaixe and esta_solto(id) and objetos[id].posicao in encaixes.values():
			continue
		_quentes[id] = _quentes.get(id, 0.0) + delta
		if not decide_voos or objetos[id].voo != null or falta_para_esfriar(id) > 0.0:
			continue
		_trocar_por(id, producao.esfriam[tipo(id)])


## Põe no lugar do objeto, e na mesma mão, um exemplar livre de outro tipo. Falso se não houver um.
func _trocar_por(id: int, novo_tipo: int) -> bool:
	var novo: int = _exemplar_livre(novo_tipo, objetos[id].posicao)
	if novo == NENHUM:
		return false
	objetos[novo].guardado = false
	objetos[novo].quebrado = false
	objetos[novo].gasto = false
	objetos[novo].voo = null
	objetos[novo].posicao = objetos[id].posicao
	objetos[novo].dono = objetos[id].dono
	objetos[id].dono = NENHUM
	objetos[id].voo = null
	objetos[id].guardado = true
	_quentes.erase(id)
	objeto_mudou.emit(id)
	objeto_mudou.emit(novo)
	return true


## Quantos segundos este objeto ainda fica quente, ou INF se ele não está quente.
func falta_para_esfriar(id: int) -> float:
	return producao.segundos_quente[tipo(id)] - _quentes[id] if _quentes.has(id) else INF


## O tipo de um objeto: o mesmo para todos os iguais a ele.
func tipo(id: int) -> int:
	return tipos.get(id, id)


## O que o jogador faria com este posto agora.
func troca_com(jogador: int, id_posto: int) -> Troca:
	if (producao == null or not producao.postos.has(id_posto) or not posicoes.has(jogador) or uso_de(jogador) != NENHUM
			or _fechada_em(posicoes[jogador]) != null or posicoes[jogador].distance_to(producao.postos[id_posto].lugar) > _alcance):
		return Troca.NADA
	var posto: Producao.Posto = producao.postos[id_posto]
	var na_mao: int = objeto_na_mao(jogador)
	if na_mao == NENHUM:
		var sai: int = _o_que_sai(posto)
		return Troca.TIRAR if sai != NENHUM and _exemplar_livre(sai, posicoes[jogador]) != NENHUM else Troca.NADA
	var aceita: bool = false
	if posto is Producao.Caixa:
		aceita = tipo(na_mao) == posto.item
	elif posto is Producao.Maquina:
		aceita = posto.aceita(tipo(na_mao)) and not objetos[na_mao].quebrado
	elif posto is Producao.Lixeira:
		aceita = tipo(na_mao) in posto.aceita
	return Troca.DEIXAR if aceita else Troca.NADA


static func _o_que_sai(posto: Producao.Posto) -> int:
	if posto is Producao.Caixa:
		return posto.item
	return posto.na_saida() if posto is Producao.Maquina else NENHUM


## O posto que o botão de pegar ou soltar usaria agora, ou NENHUM: o mais perto dos que servem. De mãos
## livres, só se nenhum objeto está mais perto que ele. Um encaixe ao alcance passa na frente.
func posto_ao_alcance(jogador: int) -> int:
	var melhor: int = _posto_mais_perto(jogador, true)
	if melhor == NENHUM:
		return NENHUM
	if objeto_na_mao(jogador) != NENHUM:
		return melhor if encaixe_ao_alcance(jogador) == NENHUM else NENHUM
	var objeto: int = objeto_ao_alcance(jogador)
	return NENHUM if objeto != NENHUM and _distancia(jogador, objeto) < posicoes[jogador].distance_to(producao.postos[melhor].lugar) else melhor


## O posto que recusaria o que o jogador carrega, ou NENHUM. Perto dele, nada é solto.
func posto_que_recusa(jogador: int) -> int:
	if (not posicoes.has(jogador) or objeto_na_mao(jogador) == NENHUM or uso_de(jogador) != NENHUM
			or posto_ao_alcance(jogador) != NENHUM or encaixe_ao_alcance(jogador) != NENHUM):
		return NENHUM
	return _posto_mais_perto(jogador, false)


func _posto_mais_perto(jogador: int, que_serve: bool) -> int:
	var melhor: int = NENHUM
	if producao == null or not posicoes.has(jogador):
		return melhor
	var menor: float = _alcance
	for id: int in producao.postos:
		var distancia: float = posicoes[jogador].distance_to(producao.postos[id].lugar)
		var maquina: Producao.Maquina = producao.postos[id] as Producao.Maquina
		if que_serve and distancia <= _alcance and maquina != null and maquina.estado() == Producao.Estado.ESPERANDO \
				and objeto_na_mao(jogador) != NENHUM and troca_com(jogador, id) == Troca.DEIXAR:
			# Entre duas máquinas iguais, a que já espera por isto.
			return id
		if distancia <= menor and (not que_serve or troca_com(jogador, id) != Troca.NADA):
			menor = distancia
			melhor = id
	return melhor


## Tira algo do posto ou deixa nele o que está na mão. Se não dá, nada muda.
func interagir(jogador: int, id_posto: int) -> void:
	var troca: Troca = troca_com(jogador, id_posto)
	if troca == Troca.NADA:
		return
	var posto: Producao.Posto = producao.postos[id_posto]
	var id: int = objeto_na_mao(jogador)
	if troca == Troca.DEIXAR:
		objetos[id].dono = NENHUM
		objetos[id].guardado = true
		if posto is Producao.Maquina:
			posto.por(tipo(id))
	else:
		id = _exemplar_livre(_o_que_sai(posto), posicoes[jogador])
		objetos[id].guardado = false
		objetos[id].quebrado = false
		objetos[id].gasto = false
		objetos[id].posicao = posicoes[jogador]
		objetos[id].dono = jogador
		if posto is Producao.Maquina:
			posto.tirar()
	objeto_mudou.emit(id)


## Um exemplar guardado deste tipo ou, se não há, o esquecido no chão mais longe daqui. Os que estão
## em um encaixe não contam.
func _exemplar_livre(qual: int, daqui: Vector2) -> int:
	var melhor: int = NENHUM
	for id: int in objetos:
		if tipo(id) != qual:
			continue
		if objetos[id].guardado:
			return id
		if (esta_solto(id) and objetos[id].posicao not in encaixes.values()
				and (melhor == NENHUM or daqui.distance_to(objetos[id].posicao) > daqui.distance_to(objetos[melhor].posicao))):
			melhor = id
	return melhor


## O que o jogador leva, se é este objeto ou um igual: o convidado pode ter previsto outro exemplar.
func _na_mao_como(jogador: int, id_objeto: int) -> int:
	var na_mao: int = objeto_na_mao(jogador)
	return na_mao if na_mao != NENHUM and id_objeto != NENHUM and tipo(na_mao) == tipo(id_objeto) else NENHUM


## Chamar a cada passo, depois de passo(). "usos" diz que área cada jogador está usando.
func avancar_montagens(delta: float, usos: Dictionary[int, int]) -> void:
	for uso: int in usos.values():
		var maquina: Producao.Maquina = maquina_do_uso(uso)
		if maquina != null and maquina.modo == Producao.Modo.SEGURAR and maquina.trabalhar(delta, decide_voos):
			objeto_mudou.emit(NENHUM)
	var prontas: Array[int] = []
	for area: int in areas_de_montagem:
		var id: int = montagem_pronta(area)
		if id == NENHUM:
			continue
		prontas.append(id)
		for jogador: int in usos:
			if usos[jogador] == area and objeto_na_mao(jogador) == NENHUM:
				_montagens[id] = _montagens.get(id, 0.0) + delta
		if _montagens.get(id, 0.0) >= segundos_da_montagem - FOLGA and decide_voos:
			_montar(id)
	for id: int in _montagens.keys():
		if id not in prontas:
			_montagens.erase(id)


## O objeto que já tem todas as peças inteiras no chão da área, ou NENHUM.
func montagem_pronta(area: int) -> int:
	for id: int in receitas:
		if objetos.has(id) and objetos[id].guardado and pecas_que_faltam(area, id).is_empty():
			return id
	return NENHUM


func pecas_que_faltam(area: int, id: int) -> Array[int]:
	var faltam: Array[int] = []
	for peca: int in receitas[id]:
		if not esta_solto(peca) or objetos[peca].precisa_de_conserto() or not areas_de_uso[area].has_point(objetos[peca].posicao):
			faltam.append(peca)
	return faltam


## De 0 a 1, ou negativo se não há o que montar ou ninguém começou.
func progresso_da_montagem(area: int) -> float:
	var id: int = montagem_pronta(area)
	return minf(_montagens[id] / segundos_da_montagem, 1.0) if _montagens.has(id) else -1.0


## Só um objeto solto se gasta.
func gastar(id: int) -> void:
	if esta_solto(id):
		objetos[id].gasto = true
		objeto_mudou.emit(id)


## O objeto volta a ser peças, inteiras e no mesmo lugar. Falso se ele não está solto ou não tem peças.
func desmontar(id: int) -> bool:
	if not esta_solto(id) or not receitas.has(id):
		return false
	for peca: int in receitas[id]:
		if not objetos.has(peca):
			return false
	objetos[id].guardado = true
	for peca: int in receitas[id]:
		objetos[peca].guardado = false
		objetos[peca].quebrado = false
		objetos[peca].gasto = false
		objetos[peca].posicao = objetos[id].posicao
	objeto_mudou.emit(id)
	return true


## O contrário de desmontar. Só vale com todas as peças soltas.
func recompor(id: int) -> void:
	if (objetos.has(id) and objetos[id].guardado and receitas.has(id)
			and receitas[id].all(func(peca: int) -> bool: return esta_solto(peca))):
		_montar(id)


func _montar(id: int) -> void:
	var meio: Vector2 = Vector2.ZERO
	for peca: int in receitas[id]:
		objetos[peca].guardado = true
		meio += objetos[peca].posicao / receitas[id].size()
	objetos[id].guardado = false
	objetos[id].quebrado = false
	objetos[id].gasto = false
	objetos[id].sujo = false
	objetos[id].posicao = meio
	_montagens.erase(id)
	objeto_mudou.emit(id)


## A área ou a máquina que o jogador está usando, ou NENHUM. Precisa estar com as mãos livres ou, nas
## áreas de conserto, com um objeto quebrado ou diante de uma montagem pronta. Enquanto usa, ele não anda nem mexe em objetos.
func uso_de(jogador: int) -> int:
	if not segurando.get(jogador, false) or not posicoes.has(jogador):
		return NENHUM
	var na_mao: int = objeto_na_mao(jogador)
	if fogo != null and na_mao != NENHUM and na_mao == extintor and fogo.perto(posicoes[jogador], raio_do_extintor, soltos_que_queimam()):
		return USO_DO_EXTINTOR
	for id: int in areas_de_uso:
		if not areas_de_uso[id].has_point(posicoes[jogador]):
			continue
		var pronto: bool = na_mao == NENHUM or id in areas_de_mao_cheia
		if id in areas_de_lavar:
			pronto = na_mao != NENHUM and objetos[na_mao].sujo
		elif id in areas_de_conserto:
			if na_mao != NENHUM:
				pronto = objetos[na_mao].precisa_de_conserto()
			else:
				pronto = id in areas_de_montagem and montagem_pronta(id) != NENHUM
		if pronto:
			return id
	return USO_DO_POSTO + maquina_a_trabalhar(jogador) if na_mao == NENHUM and maquina_a_trabalhar(jogador) != NENHUM else NENHUM


## A máquina ao alcance que espera alguém trabalhar nela, ou NENHUM.
func maquina_a_trabalhar(jogador: int) -> int:
	var melhor: int = NENHUM
	if producao == null or not posicoes.has(jogador):
		return melhor
	var menor: float = _alcance
	for id: int in producao.postos:
		var maquina: Producao.Maquina = producao.postos[id] as Producao.Maquina
		if maquina != null and maquina.espera_alguem() and posicoes[jogador].distance_to(maquina.lugar) <= menor:
			menor = posicoes[jogador].distance_to(maquina.lugar)
			melhor = id
	return melhor


## Não faz nada se o jogador está usando algo, longe, com a mão ocupada, ou se o objeto tem dono.
func pegar(jogador: int, id_objeto: int) -> void:
	if (not posicoes.has(jogador) or objeto_na_mao(jogador) != NENHUM or uso_de(jogador) != NENHUM
			or _fechada_em(posicoes[jogador]) != null or not _alcanca(jogador, id_objeto)
			or (fogo != null and fogo.em_chamas.has(id_objeto))):
		return
	objetos[id_objeto].dono = jogador
	objeto_mudou.emit(id_objeto)


## Cai aos pés do jogador ou, se houver um encaixe livre por perto, no centro dele. Perto de um encaixe
## que só aceita outros, continua na mão.
func soltar(jogador: int, id_objeto: int) -> void:
	id_objeto = _na_mao_como(jogador, id_objeto)
	if (id_objeto == NENHUM or viajando(jogador)
			or recusa(jogador) in [Recusa.ERRADO, Recusa.NA_PASSAGEM]):
		return
	_largar(id_objeto, lugar_de_soltar(jogador))


## Onde o que o jogador carrega ficaria se ele soltasse agora: em um encaixe, na bancada ou no balcão em
## que ele encosta, na frente dele se for algo que barra, ou aos pés dele.
func lugar_de_soltar(jogador: int) -> Vector2:
	var id_objeto: int = objeto_na_mao(jogador)
	var pes: Vector2 = posicoes[jogador]
	if encaixe_perto(pes, id_objeto) != NENHUM:
		return _onde_fica(pes, id_objeto)
	var no_movel: Vector2 = apoio_ao_alcance(jogador)
	if no_movel != Vector2.INF:
		return no_movel
	return _na_frente(jogador, id_objeto) if volumes.has(id_objeto) else pes


## O lugar na bancada ou no balcão para onde o jogador olha, ou INF.
func apoio_ao_alcance(jogador: int) -> Vector2:
	var id_objeto: int = objeto_na_mao(jogador)
	var pes: Vector2 = posicoes[jogador]
	var melhor: Vector2 = Vector2.INF
	if id_objeto == NENHUM:
		return melhor
	var lugares: Array[Vector2] = []
	for balcao: Rect2 in balcoes:
		var ponta: float = minf(Esteira.PONTA, balcao.size.x / 2.0)
		lugares.append(Vector2(clampf(pes.x, balcao.position.x + ponta, balcao.end.x - ponta), balcao.get_center().y))
	if not objetos[id_objeto].grande:
		for apoio: Vector2 in apoios:
			if not objetos.keys().any(func(id: int) -> bool: return esta_solto(id) and objetos[id].posicao == apoio):
				lugares.append(apoio)
	for lugar: Vector2 in lugares:
		if (pes.distance_to(lugar) <= _alcance and pes.distance_to(lugar) < pes.distance_to(melhor)
				and (lugar - pes).dot(olhares.get(jogador, Vector2.DOWN)) > 0.0 and _ate_o_vidro(pes, lugar) == lugar):
			melhor = lugar
	return melhor


## À frente do jogador, sem prender os pés dele, ou nos pés se ali não cabe.
func _na_frente(jogador: int, id_objeto: int) -> Vector2:
	var pes: Vector2 = posicoes[jogador]
	var olhar: Vector2 = olhares.get(jogador, Vector2.DOWN)
	var volume: Rect2 = volumes[id_objeto]
	var lugar: Vector2 = pes
	if absf(olhar.x) > absf(olhar.y):
		# Os muito largos ficam mais perto, para dar para pegar de volta.
		lugar.x += signf(olhar.x) * minf(volume.end.x + 1.0, _alcance - 2.0)
	elif olhar.y < 0.0:
		lugar.y -= volume.end.y + 1.0
	else:
		lugar.y += 1.0 - volume.position.y
	var cabe: bool = (_area.has_point(lugar) and _livre(lugar, jogador) and encaixe_perto(lugar, id_objeto) == NENHUM
			and not passagens.any(func(passagem: Passagem) -> bool: return passagem.na_zona(lugar))
			and not _solidos().any(func(solido: Rect2) -> bool: return solido.has_point(lugar))
			and _ate_o_vidro(pes, lugar) == lugar)
	return lugar if cabe else pes


func _largar(id_objeto: int, lugar: Vector2) -> void:
	if id_objeto == NENHUM:
		return
	objetos[id_objeto].posicao = _onde_fica(lugar, id_objeto)
	objetos[id_objeto].dono = NENHUM
	if _na_lama(objetos[id_objeto].posicao):
		objetos[id_objeto].sujo = true
	objeto_mudou.emit(id_objeto)


## Por que o que o jogador carrega não encaixaria aqui. Sem um encaixe exigente por perto, NENHUMA.
func recusa(jogador: int) -> Recusa:
	var na_mao: int = objeto_na_mao(jogador)
	if (na_mao != NENHUM and objetos[na_mao].grande
			and (passagens.any(func(passagem: Passagem) -> bool: return passagem.na_zona(posicoes[jogador]))
			or jangadas.any(func(jangada: Rect2) -> bool: return jangada.has_point(posicoes[jogador])))):
		return Recusa.NA_PASSAGEM
	var encaixe: int = encaixe_ao_alcance(jogador)
	if encaixe != NENHUM and not _serve(na_mao, encaixe):
		return Recusa.ERRADO
	if na_mao == NENHUM or encaixe != NENHUM:
		return Recusa.NENHUMA
	for id: int in aceitos:
		if suportes.has(id) or posicoes[jogador].distance_to(encaixes[id]) > raio_do_encaixe:
			continue
		if tipo(na_mao) in aceitos[id]:
			return Recusa.NENHUMA
		for em_cima: int in suportes:
			if suportes[em_cima] == id and tipo(na_mao) in aceitos.get(em_cima, []):
				return Recusa.FALTA_O_SUPORTE
		return Recusa.ERRADO
	return Recusa.NENHUMA


## Se o jogador está na catapulta com algo que ela lança.
func pode_lancar(jogador: int) -> bool:
	var na_mao: int = objeto_na_mao(jogador)
	return na_mao != NENHUM and not objetos[na_mao].grande and catapulta.has_point(posicoes[jogador])


## Só objetos pequenos. "vetor" é para onde, a partir do jogador. Na catapulta, não importa: é sempre o alvo.
func arremessar(jogador: int, id_objeto: int, vetor: Vector2) -> void:
	id_objeto = _na_mao_como(jogador, id_objeto)
	if (id_objeto == NENHUM or objetos[id_objeto].grande
			or uso_de(jogador) != NENHUM or viajando(jogador) or not vetor.is_finite()):
		return
	var de: Vector2 = posicoes[jogador]
	var para: Vector2 = _na_frente_da_parede(_ate_o_vidro(de,
			(de + vetor.limit_length(arremesso_maximo)).clamp(_area.position, _area.end)))
	var certeiro: bool = pode_lancar(jogador)
	if certeiro:
		de = catapulta.get_center()
		para = alvo
	var objeto: Objeto = objetos[id_objeto]
	objeto.dono = NENHUM
	objeto.posicao = de
	objeto.voo = Voo.new(de, para, velocidade_do_arremesso)
	objeto.voo.quem = jogador
	objeto.voo.certeiro = certeiro
	objeto_mudou.emit(id_objeto)


## O encaixe livre mais próximo em que o jogador soltaria o que carrega agora, ou NENHUM.
func encaixe_ao_alcance(jogador: int) -> int:
	return encaixe_perto(posicoes[jogador], objeto_na_mao(jogador))


## O encaixe livre mais próximo em que este objeto cabe, ou NENHUM. Um que o recebe agora vem antes
## de um mais perto que o recusaria.
func encaixe_perto(lugar: Vector2, id_objeto: int) -> int:
	var melhor: int = NENHUM
	var menor: float = raio_do_encaixe
	var serve: bool = false
	for id: int in encaixes:
		var distancia: float = lugar.distance_to(encaixes[id])
		if distancia > raio_do_encaixe or not _cabe(id_objeto, id):
			continue
		var este_serve: bool = _serve(id_objeto, id)
		if (este_serve and not serve) or (este_serve == serve and distancia <= menor):
			menor = distancia
			melhor = id
			serve = este_serve
	return melhor


func _serve(id_objeto: int, encaixe: int) -> bool:
	return exigidos.get(encaixe, tipo(id_objeto)) == tipo(id_objeto)


func _cabe(id_objeto: int, encaixe: int) -> bool:
	return (objeto_no_encaixe(encaixe) == NENHUM
			and (not aceitos.has(encaixe) or tipo(id_objeto) in aceitos[encaixe])
			and (not suportes.has(encaixe) or objeto_no_encaixe(suportes[encaixe]) != NENHUM))


## O que completa este encaixe: o objeto em cima do que está nele ou, se nada vai em cima, ele mesmo.
func objeto_final(encaixe: int) -> int:
	var tem_vaga_em_cima: bool = false
	for em_cima: int in suportes:
		if suportes[em_cima] == encaixe:
			tem_vaga_em_cima = true
			if objeto_no_encaixe(em_cima) != NENHUM:
				return objeto_no_encaixe(em_cima)
	return NENHUM if tem_vaga_em_cima else objeto_no_encaixe(encaixe)


## Se este encaixe recebe algo em cima e já tem o que vai embaixo.
func tem_o_suporte(encaixe: int) -> bool:
	return encaixe in suportes.values() and objeto_no_encaixe(encaixe) != NENHUM


## Se há outro objeto em cima deste. Assim, ninguém o tira dali.
func tem_algo_em_cima(id_objeto: int) -> bool:
	for em_cima: int in suportes:
		if objetos[id_objeto].posicao == encaixes[suportes[em_cima]] and objeto_no_encaixe(em_cima) != NENHUM:
			return true
	return false


func objeto_no_encaixe(encaixe: int) -> int:
	for id: int in objetos:
		if esta_solto(id) and objetos[id].posicao == encaixes[encaixe]:
			return id
	return NENHUM


func objeto_na_mao(jogador: int) -> int:
	for id: int in objetos:
		if objetos[id].dono == jogador:
			return id
	return NENHUM


## O objeto livre mais próximo que o jogador consegue pegar agora, ou NENHUM.
func objeto_ao_alcance(jogador: int) -> int:
	if (not posicoes.has(jogador) or objeto_na_mao(jogador) != NENHUM or uso_de(jogador) != NENHUM
			or viajando(jogador)):
		return NENHUM
	var melhor: int = NENHUM
	for id: int in objetos:
		if _alcanca(jogador, id) and (melhor == NENHUM
				or _distancia(jogador, id) < _distancia(jogador, melhor)):
			melhor = id
	return melhor


## O que o jogador apontaria agora, como [Alvo, id]: o objeto perto dele, o encaixe, o
## objeto que carrega, a área em que está ou, se nada disso, o próprio lugar.
func alvo_do_sinal(jogador: int) -> Array[int]:
	var objeto: int = objeto_ao_alcance(jogador)
	if objeto != NENHUM:
		return [Alvo.OBJETO, objeto]
	for id: int in encaixes:
		if not suportes.has(id) and posicoes[jogador].distance_to(encaixes[id]) <= raio_do_encaixe:
			return [Alvo.ENCAIXE, id]
	if objeto_na_mao(jogador) != NENHUM:
		return [Alvo.OBJETO, objeto_na_mao(jogador)]
	for id: int in areas_de_uso:
		if areas_de_uso[id].has_point(posicoes[jogador]):
			return [Alvo.AREA, id]
	return [Alvo.LUGAR, NENHUM]


## Se o jogador está perto o bastante para apontar este alvo.
func pode_sinalizar(jogador: int, tipo: int, id: int) -> bool:
	match tipo:
		Alvo.LUGAR:
			return id == NENHUM
		Alvo.OBJETO:
			return objetos.has(id) and not objetos[id].guardado and (objetos[id].dono == jogador
					or _distancia(jogador, id) <= _alcance * TOLERANCIA_DO_SINAL)
		Alvo.ENCAIXE:
			return (encaixes.has(id)
					and posicoes[jogador].distance_to(encaixes[id]) <= raio_do_encaixe * TOLERANCIA_DO_SINAL)
		Alvo.AREA:
			return areas_de_uso.has(id) and areas_de_uso[id].grow(_alcance).has_point(posicoes[jogador])
	return false


func mover(id: int, direcao: Vector2, delta: float) -> void:
	mover_a(velocidade_de(id), id, direcao, delta)


## A velocidade do jogador agora, conforme o que ele carrega.
func velocidade_de(id: int) -> float:
	if uso_de(id) != NENHUM or viajando(id) or tonto(id) or _lancados.has(id):
		return 0.0
	var na_mao: int = objeto_na_mao(id)
	if na_mao != NENHUM and objetos[na_mao].grande:
		return _velocidade * fator_com_objeto_grande
	return _velocidade


func mover_a(velocidade: float, id: int, direcao: Vector2, delta: float) -> void:
	if not posicoes.has(id) or not direcao.is_finite():
		return
	if direcao != Vector2.ZERO:
		olhares[id] = direcao.normalized()
	var fechada: Passagem = _fechada_em(posicoes[id])
	if fechada != null:
		if fechada.leva_junto:
			return
		posicoes[id] = posicoes[id].move_toward(fechada.margem(posicoes[id]), velocidade_da_corrente * delta)
		return
	if _na_lama(posicoes[id]):
		velocidade *= fator_na_lama
	var embalo: Vector2 = direcao.limit_length(1.0) * velocidade
	if gelo != null and gelo.tem(posicoes[id]):
		embalo = gelo.embalar(embalos.get(id, Vector2.ZERO), embalo, delta)
	var destino: Vector2 = posicoes[id] + embalo * delta
	destino = destino.clamp(_area.position, _area.end)
	# Um eixo de cada vez, para deslizar ao longo da parede.
	if _livre(Vector2(destino.x, posicoes[id].y), id):
		posicoes[id].x = destino.x
	else:
		embalo.x = 0.0
	if _livre(Vector2(posicoes[id].x, destino.y), id):
		posicoes[id].y = destino.y
	else:
		embalo.y = 0.0
	embalos[id] = embalo


func _livre(lugar: Vector2, quem: int = NENHUM) -> bool:
	return (_parede_em(lugar) == -1 and not _na_agua(lugar) and _fechada_em(lugar) == null and not _jangada_cheia(lugar, quem)
			and not _bate_em_algo(lugar, posicoes.get(quem, Vector2.INF))
			and not passagens.any(func(passagem: Passagem) -> bool: return passagem.barra(lugar)))


## Tudo que ocupa o chão: os móveis, os balcões e os objetos que barram, menos os que alguém leva.
func _solidos() -> Array[Rect2]:
	var lista: Array[Rect2] = moveis + volta_dos_balcoes
	for id: int in volumes:
		if esta_solto(id):
			lista.append(Rect2(objetos[id].posicao + volumes[id].position, volumes[id].size))
	return lista


## Quem já está dentro de algo, porque ele apareceu ali, pode andar até sair.
func _bate_em_algo(lugar: Vector2, de: Vector2) -> bool:
	for solido: Rect2 in _solidos():
		if solido.has_point(lugar) and not solido.has_point(de):
			return true
	return false


## Se outra pessoa já está nesta jangada. Quem está nela pode sempre andar e sair.
func _jangada_cheia(lugar: Vector2, quem: int) -> bool:
	for jangada: Rect2 in jangadas:
		if jangada.has_point(lugar) and not (posicoes.has(quem) and jangada.has_point(posicoes[quem])):
			for outro: int in posicoes:
				if outro != quem and jangada.has_point(posicoes[outro]):
					return true
	return false


## De 0 a 1 na barra, ou negativo se o jogador não está consertando.
func progresso_do_conserto(jogador: int) -> float:
	if not _consertos.has(jogador):
		return -1.0
	if _consertos[jogador] == PASSOU:
		return zona_do_conserto.y
	return _consertos[jogador] / segundos_do_conserto


## O tempo é contado nos passos do próprio jogador, não no relógio do anfitrião. Assim o
## ponto em que ele largou o botão é o mesmo nos dois lados, com qualquer atraso.
func _avancar_conserto(jogador: int, delta: float) -> void:
	if objeto_na_mao(jogador) != NENHUM and uso_de(jogador) in areas_de_conserto:
		if _consertos.get(jogador, 0.0) == PASSOU:
			return
		_consertos[jogador] = _consertos.get(jogador, 0.0) + delta
		if _consertos[jogador] > zona_do_conserto.y * segundos_do_conserto + FOLGA:
			_consertos[jogador] = PASSOU
			conserto_terminou.emit(jogador, false, true)
	elif _consertos.has(jogador):
		var tempo: float = _consertos[jogador]
		_consertos.erase(jogador)
		var na_mao: int = objeto_na_mao(jogador)
		if tempo == PASSOU or na_mao == NENHUM:
			return
		var certo: bool = tempo >= zona_do_conserto.x * segundos_do_conserto - FOLGA
		if certo:
			objetos[na_mao].quebrado = false
			objetos[na_mao].gasto = false
			objeto_mudou.emit(na_mao)
		conserto_terminou.emit(jogador, certo, false)


## Suja um objeto, como no fim de um bloco em que a lama voa.
func sujar(id: int) -> void:
	if objetos.has(id) and not objetos[id].sujo:
		objetos[id].sujo = true
		_lavagens.erase(id)
		objeto_mudou.emit(id)


func _na_lama(lugar: Vector2) -> bool:
	return lamas.any(func(lama: Rect2) -> bool: return lama.has_point(lugar))


## Lavar é só segurar: o tempo conta nos passos do próprio jogador, como o conserto.
func _avancar_lavagem(jogador: int, delta: float) -> void:
	var na_mao: int = objeto_na_mao(jogador)
	if na_mao == NENHUM or not objetos[na_mao].sujo or uso_de(jogador) not in areas_de_lavar:
		return
	_lavagens[na_mao] = _lavagens.get(na_mao, 0.0) + delta
	if _lavagens[na_mao] >= segundos_de_lavar - FOLGA:
		_lavagens.erase(na_mao)
		objetos[na_mao].sujo = false
		objeto_mudou.emit(na_mao)


## Só quem decide: avança o fogo. O que queimou demais fica quebrado.
func queimar(tempo: float) -> void:
	if fogo == null or not decide_voos:
		return
	var resultado: Dictionary = fogo.passo(tempo, soltos_que_queimam())
	for id: int in resultado["queimados"]:
		objetos[id].quebrado = true
		objeto_mudou.emit(id)
	if resultado["mudou"]:
		fogo_mudou.emit()


## Objeto -> lugar, do que pode pegar fogo: solto, inteiro e que não seja o extintor.
func soltos_que_queimam() -> Dictionary[int, Vector2]:
	var lista: Dictionary[int, Vector2] = {}
	for id: int in objetos:
		if id != extintor and esta_solto(id) and not objetos[id].quebrado:
			lista[id] = objetos[id].posicao
	return lista


## Apagar é segurar com o extintor perto do fogo. Só quem decide apaga de fato.
func _avancar_extintor(jogador: int, delta: float) -> void:
	if uso_de(jogador) != USO_DO_EXTINTOR:
		_apagando.erase(jogador)
		return
	_apagando[jogador] = _apagando.get(jogador, 0.0) + delta
	if _apagando[jogador] < segundos_de_apagar - FOLGA:
		return
	_apagando.erase(jogador)
	if decide_voos and fogo.apagar_perto(posicoes[jogador], raio_do_extintor, soltos_que_queimam()):
		fogo_mudou.emit()


## Quem está segurando o extintor agora.
func apagando() -> Array[int]:
	var lista: Array[int] = []
	for id: int in posicoes:
		if uso_de(id) == USO_DO_EXTINTOR:
			lista.append(id)
	return lista


## De 0 a 1, ou negativo se ninguém começou a lavar este objeto.
func progresso_da_lavagem(id_objeto: int) -> float:
	return _lavagens[id_objeto] / segundos_de_lavar if _lavagens.has(id_objeto) else -1.0


func _avancar_voo(id: int, delta: float) -> void:
	var objeto: Objeto = objetos[id]
	objeto.voo.decorrido += delta
	objeto.posicao = objeto.voo.posicao()
	if not decide_voos:
		return
	var chegando: bool = not objeto.voo.certeiro or objeto.posicao.distance_to(objeto.voo.destino) <= raio_de_captura
	for jogador: int in posicoes:
		if (chegando and jogador != objeto.voo.quem and objeto_na_mao(jogador) == NENHUM and uso_de(jogador) == NENHUM
				and not viajando(jogador) and posicoes[jogador].distance_to(objeto.posicao) <= raio_de_captura):
			objeto.voo = null
			objeto.dono = jogador
			objeto_mudou.emit(id)
			return
	if objeto.voo.parte() >= 1.0:
		var encaixe: int = encaixe_perto(objeto.voo.destino, id)
		var acertou: bool = encaixe != NENHUM and _serve(id, encaixe)
		objeto.posicao = _onde_fica(objeto.voo.destino, id)
		if objeto.voo.certeiro:
			acertou = true
			# O que já está no alvo empurra este para o lado.
			while objetos.keys().any(func(outro: int) -> bool:
					return outro != id and esta_solto(outro) and objetos[outro].posicao.distance_to(objeto.posicao) < ENTRE_LANCADOS):
				objeto.posicao.x += ENTRE_LANCADOS
		objeto.voo = null
		# O que a produção diz que quebra ao cair, como uma caneca, quebra sempre que ninguém agarra.
		if producao != null and producao.quebram.has(tipo(id)) and _trocar_por(id, producao.quebram[tipo(id)]):
			return
		# Acertar um encaixe livre é o prêmio da boa mira: ali nada quebra.
		if not acertou and tipo(id) not in inquebraveis and sorteio.randf() < chance_de_quebrar:
			objeto.quebrado = true
		if _na_lama(objeto.posicao):
			objeto.sujo = true
		objeto_mudou.emit(id)


## O índice da parede que cobre o lugar, ou -1.
func _parede_em(lugar: Vector2) -> int:
	for i: int in paredes.size():
		if paredes[i].has_point(lugar):
			return i
	return -1


## Até onde algo vai em linha reta antes de bater em um vidro.
func _ate_o_vidro(de: Vector2, para: Vector2) -> Vector2:
	for vidro: Rect2 in _vidros_fechados():
		var bate_em: float = vidro.position.x if de.x < vidro.get_center().x else vidro.end.x
		if (de.x - bate_em) * (para.x - bate_em) >= 0.0:
			continue
		var onde: Vector2 = de.lerp(para, (bate_em - de.x) / (para.x - de.x))
		if onde.y >= vidro.position.y and onde.y <= vidro.end.y:
			return Vector2(bate_em - signf(para.x - de.x) * ANTES_DO_VIDRO, onde.y)
	return para


## Uma porta de vidro fechada também barra.
func _vidros_fechados() -> Array[Rect2]:
	var lista: Array[Rect2] = vidros.duplicate()
	if not vidros.is_empty():
		for passagem: Passagem in passagens:
			if passagem.estado == Passagem.Estado.FECHADA and passagem.cobre.has_area():
				lista.append(passagem.cobre)
	return lista


## Um objeto jogado em uma parede cai na frente dela, onde dá para ver.
func _na_frente_da_parede(lugar: Vector2) -> Vector2:
	for passagem: Passagem in passagens:
		lugar = passagem.fora_da_barreira(lugar)
	for movel: Rect2 in moveis:
		if movel.has_point(lugar):
			lugar.y = movel.end.y
	var parede: int = _parede_em(lugar)
	if parede == -1:
		return lugar
	# Se ela é mais alta que larga, a frente é o lado mais perto.
	if paredes[parede].size.y > paredes[parede].size.x:
		var antes: bool = lugar.x < paredes[parede].get_center().x and paredes[parede].position.x > _area.position.x
		return Vector2(paredes[parede].position.x - 1.0 if antes else paredes[parede].end.x, lugar.y)
	return Vector2(lugar.x, paredes[parede].end.y)


## Um objeto deixado neste lugar fica ali ou no encaixe livre mais próximo.
func _onde_fica(lugar: Vector2, id_objeto: int) -> Vector2:
	var encaixe: int = encaixe_perto(lugar, id_objeto)
	if encaixe != NENHUM and _serve(id_objeto, encaixe):
		return encaixes[encaixe]
	# Bem no centro de um encaixe que não o recebe, contaria como encaixado.
	while lugar in encaixes.values():
		lugar += Vector2.DOWN
	return lugar


func _alcanca(jogador: int, id_objeto: int) -> bool:
	return esta_solto(id_objeto) and _distancia(jogador, id_objeto) <= _alcance and not tem_algo_em_cima(id_objeto) \
			and _ate_o_vidro(posicoes[jogador], objetos[id_objeto].posicao) == objetos[id_objeto].posicao


func _distancia(jogador: int, id_objeto: int) -> float:
	return posicoes[jogador].distance_to(objetos[id_objeto].posicao)
