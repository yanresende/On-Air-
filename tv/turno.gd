extends RefCounted
## O andamento do programa: blocos, quem é o diretor e quem fica sabendo do quê.
## No anfitrião, conduz o turno e decide quem recebe cada evento. Em todos, guarda só o que
## este jogador pode saber: as variáveis públicas são preenchidas apenas pelos eventos
## recebidos, até no anfitrião. O que está nelas pode ir para a tela.

## Um evento para "para", que é o id de um jogador ou TODOS.
signal evento_a_enviar(para: int, evento: Array)
## Um jogador derrubou a audiência ao ficar no quadro. Para mostrar na tela.
signal flagrante(jogador: int)
## Um jogador apontou algo. "tipo" é um Mundo.Alvo.
signal sinalizado(jogador: int, tipo: int, id: int, lugar: Vector2)
## Só em quem não conduz: um pedido para o anfitrião.
signal pedido_a_enviar(pedido: Array)
## A fase escolhida mudou, e com ela os objetos do mundo.
signal escolha_mudou
## A equipe foi à cidade, voltou dela ou soube de fases abertas.
signal cidade_mudou
## Só no anfitrião: todos já viram o resultado. Quem ouve leva a equipe à cidade.
signal resultado_visto
## Um jogador buzinou na cidade.
signal buzinou(jogador: int)
## Só em quem conduz: alguém chegou e recebeu tudo de novo, até a escolha da fase.
signal apresentado
## Só no diretor: o roteiro mudou no meio do bloco. "mudancas" é marca -> objeto, só do que mudou.
signal reviravolta(mudancas: Dictionary[int, int])
## Só no diretor: o programa pede outro figurino. O antigo ainda vale até "ate", em segundos da partida.
signal pediu_outra_roupa(novo: int, ate: float)
## Um objeto se gastou depois de aparecer. "lugar" é a marca dele.
signal gastou(objeto: int, lugar: Vector2)

## Uma passagem do mapa mudou de estado.
signal passagem_mudou(passagem: Passagem)
## Os dois estúdios trocaram de lugar.
signal palco_virou
## Um objeto caiu na água.
signal caiu(objeto: int, lugar: Vector2)
## No chefão, o pedido de uma marca mudou. "estado" é um Pedidos.Estado.
signal pedido_mudou(marca: int, estado: int)
## No chefão, a máquina do balcão mudou. "estado" é um Quebra.Estado.
signal quebra_mudou(estado: int)
## Um veículo pegou o jogador, que fica tonto até "ate".
signal atropelou(jogador: int, ate: float)
## Só nos convidados: o que está queimando agora.
signal fogo_recebido(focos: PackedInt32Array, objetos: PackedInt32Array)

## ROTEIRO, REVIRAVOLTA, ROUPAS, OUTRA_ROUPA e PROXIMA_MARCA vão só ao diretor. Os outros, a todos.
enum Evento { TRAJETO, BLOCO, ROTEIRO, PROXIMA_MARCA, AUDIENCIA, FLAGRANTE, FOLEGO, FIGURINO, FASE, RESULTADO,
		SINAL, VAGAS, ESCOLHA, REVIRAVOLTA, ROUPAS, OUTRA_ROUPA, CIDADE, BUZINA, GASTOU,
		ROUPA_ESCOLHIDA, PRONTOS, PASSAGEM, CAIU, CARANGUEJO, CORTE, PEDIDO, QUEBRA, TRANSITO, ATROPELADO, FOGO }
## INTERROMPIDA: alguém saiu com o programa no ar. Quem ficou pode começar outro.
enum Fase { ESPERANDO, INICIO, NO_AR, RESULTADO, INTERROMPIDA }
## Entre dois programas: no INTERVALO, falta alguém cortar na mesa do diretor; na TELA_PRETA, passou da hora.
enum Corte { FEITO, INTERVALO, TELA_PRETA }
## O que um jogador pede. PRONTO vale para começar, na fase que ele viu, e para sair do resultado.
enum Pedido { PRONTO, SINAL, BUZINA, ROUPA }

const Camarim: GDScript = preload("res://tv/camarim.gd")
const Camera: GDScript = preload("res://tv/camera.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Disco: GDScript = preload("res://base/sim/disco.gd")
const Caranguejo: GDScript = preload("res://tv/caranguejo.gd")
const Transito: GDScript = preload("res://base/sim/transito.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const Roteiro: GDScript = preload("res://tv/roteiro.gd")
const Pedidos: GDScript = preload("res://tv/pedidos.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const Quebra: GDScript = preload("res://tv/quebra.gd")
const Producao: GDScript = preload("res://base/sim/producao.gd")
const DadosDaProducao: GDScript = preload("res://dados/producao.gd")
const TODOS: int = 0
const NENHUM: int = 0
const JOGADORES_PARA_COMECAR: int = 2
## Quando todos confirmam em uma destas, o programa começa.
const FASES_DE_CONFIRMAR: Array[int] = [Fase.INICIO, Fase.RESULTADO, Fase.INTERROMPIDA]
const MAIOR_PASSO: float = 0.1
const INSTANTE: float = 0.001
## Com a roupa errada, o objeto certo também foi ao ar.
const VALEM_COMO_MOSTRADO: Array[int] = [Audiencia.Situacao.OBJETO_CERTO, Audiencia.Situacao.FIGURINO_ERRADO]
const SEGUNDOS_ENTRE_AUDIENCIAS: float = 0.2
## No pedido do chefão, para quem não é o diretor: há um pedido, mas não se sabe qual.
const ESCONDIDO: int = -1
## Em Mundo.exigidos: o encaixe não recebe nada, porque o cliente não pediu.
const NADA_SERVE: int = -1

## Um jogador só, sem rede. Basta ele confirmar, e as metas de estrelas são outras.
var sozinho: bool = false
## Todos na mesma tela. O roteiro aparece para todos, e ninguém é o diretor: quem "dirige" é a tela.
var no_mesmo_pc: bool = false
var fase: int = Fase.ESPERANDO
## O id em fases.gd da fase que o anfitrião escolheu. Não confundir com "fase", o momento da partida.
var escolha: int = Fases.PRIMEIRA
## A equipe está na van, escolhendo a fase. Nunca com o programa no ar.
var na_cidade: bool = false
## As do anfitrião: fases abertas, total de estrelas e fase -> melhores estrelas no modo.
var fases_abertas: Array[int] = []
var total_de_estrelas: int = 0
var melhores: Dictionary[int, int] = {}
## Quem ocupa cada vaga da sala, ou NENHUM. A vaga define a cor, e não muda se outro sair.
var vagas: PackedInt32Array = []
## Quem já confirmou que quer começar.
var prontos: PackedInt32Array = []
## Do último programa que terminou.
var media: float = 0.0
var estrelas: int = 0
## De 1 a "total". Zero se o programa não está no ar.
var bloco: int = 0
var total: int = 0
var diretor: int = NENHUM
var corte: int = Corte.FEITO
## Quando o bloco acaba. Ele só começa depois da preparação ou do intervalo: veja falta_para_o_ar().
var fim: float = 0.0
## Quanto dura este bloco.
var segundos_do_bloco: float = 0.0
## Quanto a partida ainda dura depois dele, com os intervalos.
var segundos_depois: float = 0.0
## Quanto dura o próximo bloco com o intervalo antes dele, ou zero se este é o último.
var segundos_do_proximo: float = 0.0
var audiencia: float = 0.0
var situacao: int = Audiencia.Situacao.CAMERA_EM_MOVIMENTO
## O que o apresentador veste.
var figurino: int = NENHUM
## O programa do bloco e o do seguinte. Todos sabem, porque os cenários mostram.
var programa: int = NENHUM
var proximo_programa: int = NENHUM
var _folegos: Dictionary[int, float] = {}
## Quantos objetos já estão certos no cenário deste bloco e no do próximo. Todos sabem quantos, mas não quais.
var prontos_agora: int = 0
var prontos_no_proximo: int = 0
## Só no diretor. Vazio ou zero para os outros. O roteiro é marca -> objeto, do bloco atual e do
## seguinte, que ficam em estúdios diferentes.
var roteiro: Dictionary[int, int] = {}
var proxima_marca: int = NENHUM
## O figurino que este bloco pede agora e o que o seguinte vai pedir.
var roupa_pedida: int = NENHUM
var proxima_roupa: int = NENHUM

## As do mapa da fase. O mundo desta tela usa estas mesmas.
var passagens: Array[Passagem] = []
## O estúdio que começou no fundo está na frente.
var virado: bool = false
## null se o mapa não tem um.
var caranguejo: Caranguejo
## Os veículos da rua, ou null se o mapa não tem uma.
var transito: Transito
## O fogo recomeça no primeiro passo da partida, quando o anfitrião tem o mundo à mão.
var _fogo_recomeca: bool = false
## Só no chefão: marca -> [Pedidos.Estado, item, segundo item do crítico]. Os itens são ESCONDIDO para quem
## não é o diretor.
var pedidos_das_marcas: Dictionary[int, Array] = {}
## No chefão, a máquina do balcão, ou null. O anfitrião decide; os outros só mostram.
var quebra: Quebra = null

var _meu_id: int
var _camera: Camera
var _camarim: Camarim
var _tempo_anterior: float = 0.0
# Só em quem conduz.
var _sorteio: RandomNumberGenerator
var _programas: Dictionary[int, Dictionary]
var _marcas: Array[int]
var _quantos_blocos: int
## Zero usa a duração da fase. Os testes escolhem outra.
var _segundos_por_bloco: float
## Com quantos a partida começou. Dita o ritmo até ela acabar.
var _equipe: int = 1
## Em ordem de vaga.
var _jogadores: Array[int] = []
## Quem está conectado. O próximo passo acerta as vagas.
var _na_sala: Array[int] = []
var _jogadores_mudaram: bool = false
var _vaga_do_diretor: int = -1
var _blocos: Array[Roteiro.Bloco] = []
## Marca -> objeto no estúdio que está ao vivo.
var _certos: Dictionary[int, int] = {}
## A reviravolta do bloco já aconteceu.
var _virou: bool = false
## Marca -> objeto que estava certo antes da reviravolta e ainda vale, até a câmera sair dela.
var _perdoados: Dictionary[int, int] = {}
var _marca_no_ar: int = NENHUM
## O objeto que a câmera está mostrando e valeu, ou NENHUM.
var _mostrado: int = NENHUM
var _roupa_certa: int = NENHUM
## Depois da troca, o figurino anterior ainda vale até esta hora.
var _roupa_antiga: int = NENHUM
var _roupa_antiga_ate: float = 0.0
var _marca_avisada: int = NENHUM
var _corpo_do_jogador: Rect2
var _regra_da_audiencia: Audiencia
var _audiencia_enviada_em: float = 0.0
var _folego_enviado_em: float = 0.0
## Os pedidos que chegaram desde o último passo: um de cada tipo por jogador.
var _pedidos: Dictionary[Vector2i, Array] = {}
var _proximo_sinal: Dictionary[int, float] = {}
## O que caiu na água -> quando volta ao depósito.
var _na_agua: Dictionary[int, float] = {}
## Quem já estava com o botão apertado na mesa do diretor: segurar não corta de novo.
var _na_mesa: Array[int] = []
## Só no anfitrião, e só no chefão: os clientes de cada marca.
var _pedidos_do_chefao: Pedidos = null
## Jogador -> marca -> o que ele já sabe do pedido, para só enviar o que mudou.
var _pedidos_enviados: Dictionary[int, Dictionary] = {}
## Para a média do turno: a audiência somada no tempo, e quanto tempo passou.
var _audiencia_somada: float = 0.0
var _segundos_somados: float = 0.0


func _init(meu_id: int, camera: Camera) -> void:
	_meu_id = meu_id
	_camera = camera
	var figurinos: Array[int] = Fases.figurinos(escolha)
	_camarim = Camarim.new(figurinos, figurinos[0], Ajustes.SEGUNDOS_PARA_TROCAR_FIGURINO)


## Só no anfitrião. A câmera já deve estar sendo dirigida.
func conduzir(semente: int, marcas: Array[int], segundos_por_bloco: float,
		 corpo_do_jogador: Rect2) -> void:
	_sorteio = RandomNumberGenerator.new()
	_sorteio.seed = semente
	_programas = Fases.programas(escolha)
	_marcas = marcas
	_quantos_blocos = Fases.blocos(escolha)
	_segundos_por_bloco = segundos_por_bloco
	_corpo_do_jogador = corpo_do_jogador
	_camera.trajeto_decidido.connect(_enviar_trajeto)
	var figurinos: Array[int] = Fases.figurinos(escolha)
	_camarim.figurino = figurinos[_sorteio.randi_range(0, figurinos.size() - 1)]
	_camarim.trocou.connect(_enviar_figurino)


## Este jogador quer começar, ou jogar de novo. Só vale quando todos confirmam.
## "jogador" só é outro quando várias pessoas jogam no mesmo PC.
func confirmar(jogador: int = _meu_id) -> void:
	_pedir([Pedido.PRONTO, escolha], jogador)


## Só no anfitrião, e fora do ar. Quem já tinha confirmado precisa confirmar de novo.
func escolher_fase(id: int) -> void:
	if _sorteio == null or fase == Fase.NO_AR or id == escolha or not Fases.todas.has(id):
		return
	_programas = Fases.programas(id)
	_quantos_blocos = Fases.blocos(id)
	_enviar(TODOS, [Evento.ESCOLHA, id])
	_camarim.mudar_figurinos(Fases.figurinos(id))
	_enviar(TODOS, [Evento.FASE, fase, PackedInt32Array()])


## Só no anfitrião, e fora do ar. Chamar de novo na cidade conta a todos o que abriu.
func ir_a_cidade(abertas: Array[int], total_de_todas: int, estrelas_do_modo: Dictionary[int, int]) -> void:
	if _sorteio == null or fase == Fase.NO_AR:
		return
	fases_abertas = abertas
	total_de_estrelas = total_de_todas
	melhores = estrelas_do_modo
	if not na_cidade:
		# O resultado anterior e as confirmações ficam para trás.
		_mudar_fase(Fase.INICIO if _jogadores.size() >= jogadores_para_comecar() else Fase.ESPERANDO)
	_enviar(TODOS, _evento_da_cidade(true))


## Só no anfitrião. A van entrou em uma fase aberta.
func entrar_na_fase(id: int) -> void:
	if _sorteio == null or not na_cidade or id not in fases_abertas:
		return
	escolher_fase(id)
	_enviar(TODOS, _evento_da_cidade(false))


func buzinar(jogador: int = _meu_id) -> void:
	_pedir([Pedido.BUZINA], jogador)


func sinalizar(alvo: Array[int], jogador: int = _meu_id) -> void:
	_pedir([Pedido.SINAL, alvo[0], alvo[1]], jogador)


## Quem está trocando a roupa passa para a do lado: -1 é a esquerda e 1, a direita.
func escolher_roupa(lado: int, jogador: int = _meu_id) -> void:
	if _camarim.ocupante != jogador:
		return
	var nova: int = _camarim.ao_lado(lado)
	_camarim.escolher(nova)
	_pedir([Pedido.ROUPA, nova], jogador)


## Só no anfitrião. "de" vem da conexão. Os pedidos inválidos são ignorados.
func receber_pedido(de: int, pedido: Array) -> void:
	if _formato(pedido, Pedido.PRONTO, [TYPE_INT]) or (_formato(pedido, Pedido.SINAL, [TYPE_INT, TYPE_INT])
			or _formato(pedido, Pedido.BUZINA, []) or _formato(pedido, Pedido.ROUPA, [TYPE_INT])):
		_pedidos[Vector2i(de, pedido[0])] = pedido


## Se alguém sai com o programa no ar, ele acaba. Quem chega no meio já entra jogando.
func atualizar_jogadores(ids: Array[int]) -> void:
	_na_sala = ids.duplicate()
	_na_sala.sort()
	_jogadores_mudaram = true


## A vaga de um jogador, a partir de zero, ou -1.
func vaga_de(jogador: int) -> int:
	return vagas.find(jogador) if jogador != NENHUM else -1


func jogadores_para_comecar() -> int:
	return 1 if sozinho else JOGADORES_PARA_COMECAR


func quantos_jogadores() -> int:
	return vagas.size() - vagas.count(NENHUM)


## "usos" diz que área cada jogador está usando. Quem só recebe os eventos avança apenas o
## progresso do camarim, para mostrar na tela.
func passo(tempo: float, mundo: Mundo, usos: Dictionary[int, int]) -> void:
	mundo.acompanhar_passagens(tempo)
	if mundo.fogo != null and _sorteio != null and bloco > 0 and fase != Fase.RESULTADO:
		if _fogo_recomeca:
			_fogo_recomeca = false
			mundo.fogo.recomecar(_sorteio.randi(), tempo)
			mundo.fogo_mudou.emit()
		mundo.queimar(tempo)
	_acompanhar_o_disco()
	# O relógio do convidado dá um salto ao entrar e se ajusta um pouco depois.
	var delta: float = clampf(tempo - _tempo_anterior, 0.0, MAIOR_PASSO)
	_tempo_anterior = tempo
	_camarim.passo(delta, _quem_usa(usos, Estudio.USO_CAMARIM))
	_parar_o_cafe(mundo)
	if _sorteio == null:
		# Quem não conduz só mostra a barra do conserto.
		if quebra != null:
			quebra.avancar_conserto(delta, consertando(mundo, usos))
		return
	if bloco > 0 and falta_para_o_ar(tempo) == 0.0:
		_camera.passo(tempo)
	if _jogadores_mudaram:
		_jogadores_mudaram = false
		_acertar_vagas()
	elif fase == Fase.NO_AR and tempo >= fim:
		if bloco == _quantos_blocos:
			_mostrar_resultado()
		else:
			var saiu_do_ar: int = estudio_ao_vivo()
			var programa_que_saiu: int = programa
			_comecar_bloco(bloco + 1, tempo + _intervalo())
			if _intervalo() > 0.0:
				_enviar(TODOS, [Evento.CORTE, Corte.INTERVALO, fim])
			var novos: Array[int] = []
			if _programas[programa_que_saiu].has("temas"):
				novos = _trocar_tema(mundo)
			# No palco único, quem tira as peças velhas é a equipe. No chefão, nada sai do palco entre os atos.
			if not _predio().palco_unico and not Fases.chefao(escolha):
				_guardar_objetos(mundo, [_predio().palcos[saiu_do_ar]] as Array[Rect2], novos, _predio().suja_ao_sair_do_ar)
	_cuidar_do_corte(tempo, delta, _quem_usa(usos, Estudio.USO_MESA))
	if bloco > 0:
		_virar_se_for_a_hora(tempo)
		_pedir_outra_roupa_se_for_a_hora(tempo)
	_atender_pedidos(tempo, mundo)
	_cuidar_do_mapa(tempo, mundo)
	if diretor != NENHUM and falta_para_o_ar(tempo) == 0.0 and _camera.proxima_marca() != _marca_avisada:
		_marca_avisada = _camera.proxima_marca()
		_enviar(diretor, [Evento.PROXIMA_MARCA, _marca_avisada])
	if bloco > 0 and fase == Fase.NO_AR and _pedidos_do_chefao != null:
		_cuidar_dos_pedidos(tempo, mundo)
	var no_balcao: Array[int] = consertando(mundo, usos)
	# Dá para consertar também no intervalo comercial.
	if quebra != null and fase == Fase.NO_AR and quebra.passo(tempo, delta, no_balcao):
		_enviar(TODOS, [Evento.QUEBRA, quebra.estado, quebra.desde])
	if bloco > 0 and falta_para_o_ar(tempo) == 0.0:
		# Quem conserta no balcão não está atuando: se a câmera chegar, é pego.
		var atuando: Array[int] = _quem_usa(usos, _predio().uso_do_palco(estudio_ao_vivo())).filter(
				func(id: int) -> bool: return id not in no_balcao)
		_avaliar(tempo, delta, mundo, atuando)
	if bloco > 0 and _pedidos_do_chefao == null:
		_contar_prontos(mundo)


## Um evento enviado pelo anfitrião. Os inválidos são ignorados.
func receber(evento: Array) -> void:
	if _formato(evento, Evento.TRAJETO, [TYPE_INT, TYPE_INT, TYPE_FLOAT, TYPE_FLOAT]):
		_camera.receber(evento.slice(1))
	elif _formato(evento, Evento.BLOCO, [TYPE_INT, TYPE_INT, TYPE_INT, TYPE_FLOAT, TYPE_INT, TYPE_INT, TYPE_FLOAT, TYPE_FLOAT,
			TYPE_FLOAT]):
		bloco = evento[1]
		total = evento[2]
		diretor = evento[3]
		fim = evento[4]
		programa = evento[5]
		proximo_programa = evento[6]
		segundos_do_bloco = evento[7]
		segundos_depois = evento[8]
		segundos_do_proximo = evento[9]
		corte = Corte.FEITO
		prontos_agora = 0
		prontos_no_proximo = 0
		roteiro = {}
		proxima_marca = NENHUM
		roupa_pedida = NENHUM
		proxima_roupa = NENHUM
		if bloco == 0:
			pedidos_das_marcas = {}
	elif _formato(evento, Evento.CORTE, [TYPE_INT, TYPE_FLOAT]):
		if evento[1] in Corte.values():
			corte = evento[1]
			fim = evento[2]
	elif _formato(evento, Evento.ROTEIRO, [TYPE_PACKED_INT32_ARRAY]):
		_ler_roteiro(evento[1])
	elif _formato(evento, Evento.REVIRAVOLTA, [TYPE_PACKED_INT32_ARRAY]):
		var antes: Dictionary[int, int] = roteiro
		_ler_roteiro(evento[1])
		var mudancas: Dictionary[int, int] = {}
		for marca: int in roteiro:
			if roteiro[marca] != antes.get(marca, NENHUM):
				mudancas[marca] = roteiro[marca]
		reviravolta.emit(mudancas)
	elif _formato(evento, Evento.ROUPAS, [TYPE_INT, TYPE_INT]):
		roupa_pedida = evento[1]
		proxima_roupa = evento[2]
	elif _formato(evento, Evento.OUTRA_ROUPA, [TYPE_INT, TYPE_FLOAT]):
		roupa_pedida = evento[1]
		pediu_outra_roupa.emit(evento[1], evento[2])
	elif _formato(evento, Evento.PRONTOS, [TYPE_INT, TYPE_INT]):
		prontos_agora = evento[1]
		prontos_no_proximo = evento[2]
	elif _formato(evento, Evento.PROXIMA_MARCA, [TYPE_INT]):
		proxima_marca = evento[1]
	elif _formato(evento, Evento.AUDIENCIA, [TYPE_FLOAT, TYPE_INT]):
		audiencia = evento[1]
		situacao = evento[2]
	elif _formato(evento, Evento.FLAGRANTE, [TYPE_INT]):
		flagrante.emit(evento[1])
	elif _formato(evento, Evento.FOLEGO, [TYPE_INT, TYPE_FLOAT]):
		_folegos[evento[1]] = evento[2]
	elif _formato(evento, Evento.FIGURINO, [TYPE_INT]):
		figurino = evento[1]
		_camarim.vestir(figurino)
	elif _formato(evento, Evento.ROUPA_ESCOLHIDA, [TYPE_INT]):
		# Quem escolheu já viu na hora, e pode até ter mudado de novo.
		if _camarim.ocupante != _meu_id:
			_camarim.escolher(evento[1])
	elif _formato(evento, Evento.FASE, [TYPE_INT, TYPE_PACKED_INT32_ARRAY]):
		fase = evento[1]
		prontos = evento[2]
	elif _formato(evento, Evento.RESULTADO, [TYPE_FLOAT, TYPE_INT]):
		media = evento[1]
		estrelas = evento[2]
	elif _formato(evento, Evento.SINAL, [TYPE_INT, TYPE_INT, TYPE_INT, TYPE_VECTOR2]):
		sinalizado.emit(evento[1], evento[2], evento[3], evento[4])
	elif _formato(evento, Evento.VAGAS, [TYPE_PACKED_INT32_ARRAY]):
		vagas = evento[1]
	elif _formato(evento, Evento.GASTOU, [TYPE_INT, TYPE_VECTOR2]):
		gastou.emit(evento[1], evento[2])
	elif _formato(evento, Evento.PASSAGEM, [TYPE_INT, TYPE_INT, TYPE_FLOAT, TYPE_INT]):
		if evento[1] >= 0 and evento[1] < passagens.size() and evento[2] in Passagem.Estado.values():
			var mudou: bool = passagens[evento[1]].estado != evento[2]
			passagens[evento[1]].mudar(evento[2], evento[3], evento[4])
			if mudou:
				passagem_mudou.emit(passagens[evento[1]])
	elif _formato(evento, Evento.PEDIDO, [TYPE_INT, TYPE_INT, TYPE_INT, TYPE_INT]):
		if evento[2] in Pedidos.Estado.values():
			pedidos_das_marcas[evento[1]] = [evento[2], evento[3], evento[4]]
			pedido_mudou.emit(evento[1], evento[2])
	elif _formato(evento, Evento.QUEBRA, [TYPE_INT, TYPE_FLOAT]):
		if evento[1] in Quebra.Estado.values():
			if quebra == null:
				quebra = Quebra.new({}, 0.0, 0.0, Ajustes.SEGUNDOS_DO_CONSERTO, Ajustes.ZONA_DO_CONSERTO, 0)
			var mudou: bool = quebra.estado != evento[1]
			quebra.receber(evento[1], evento[2])
			if mudou:
				quebra_mudou.emit(evento[1])
	elif _formato(evento, Evento.CAIU, [TYPE_INT, TYPE_VECTOR2]):
		caiu.emit(evento[1], evento[2])
	elif _formato(evento, Evento.CARANGUEJO, [TYPE_VECTOR2, TYPE_VECTOR2, TYPE_FLOAT, TYPE_INT]):
		if caranguejo != null:
			caranguejo.seguir(evento[1], evento[2], evento[3], evento[4])
	elif _formato(evento, Evento.TRANSITO, [TYPE_INT, TYPE_FLOAT]):
		if transito != null:
			transito.recomecar(evento[1], evento[2])
	elif _formato(evento, Evento.FOGO, [TYPE_PACKED_INT32_ARRAY, TYPE_PACKED_INT32_ARRAY]):
		if _sorteio == null:
			fogo_recebido.emit(evento[1], evento[2])
	elif _formato(evento, Evento.ATROPELADO, [TYPE_INT, TYPE_FLOAT]):
		atropelou.emit(evento[1], evento[2])
	elif _formato(evento, Evento.BUZINA, [TYPE_INT]):
		buzinou.emit(evento[1])
	elif _formato(evento, Evento.CIDADE, [TYPE_BOOL, TYPE_PACKED_INT32_ARRAY, TYPE_INT, TYPE_PACKED_INT32_ARRAY]):
		na_cidade = evento[1]
		fases_abertas.assign(Array(evento[2]).filter(func(id: int) -> bool: return Fases.todas.has(id)))
		total_de_estrelas = evento[3]
		melhores = {}
		for i: int in range(0, evento[4].size() - 1, 2):
			melhores[evento[4][i]] = evento[4][i + 1]
		cidade_mudou.emit()
	elif _formato(evento, Evento.ESCOLHA, [TYPE_INT]):
		if Fases.todas.has(evento[1]) and evento[1] != escolha:
			var antes: Estudio = Fases.mapa(escolha)
			escolha = evento[1]
			if Fases.mapa(escolha) != antes:
				_camera.mudar_marcas(Fases.mapa(escolha).quadros)
			if _sorteio == null:
				_camarim.mudar_figurinos(Fases.figurinos(escolha))
			virado = false
			passagens = _predio().novas_passagens()
			caranguejo = Caranguejo.new(_predio().caranguejo()) if not _predio().caranguejo().is_empty() else null
			transito = _predio().novo_transito()
			quebra = null
			_na_agua.clear()
			escolha_mudou.emit()


## Onde fica um programa nesta fase, ou zero.
func estudio_de(id: int) -> int:
	return Fases.estudio_de(escolha, id)


## O único que está no ar, ou zero.
func estudio_ao_vivo() -> int:
	return estudio_de(programa)


## O que está sendo montado, ou zero.
func proximo_estudio() -> int:
	return estudio_de(proximo_programa)


## O programa que vem depois do próximo, ou NENHUM. Com três, eles se alternam sempre na mesma ordem.
func programa_depois_do_proximo() -> int:
	if bloco > 0 and bloco + 2 <= total:
		for id: int in Fases.programas(escolha):
			if id != programa and id != proximo_programa:
				return id
	return NENHUM


## Quantos segundos o jogador ainda consegue atuar no quadro.
func folego(jogador: int) -> float:
	return _folegos.get(jogador, Ajustes.FOLEGO_DA_ATUACAO)


## De 0 a 1.
func progresso_do_camarim() -> float:
	return _camarim.progresso


## A roupa que está sendo vestida, ou que será se alguém segurar o botão.
func roupa_escolhida() -> int:
	return _camarim.escolha()


## Quantos segundos faltam para o programa do bloco entrar no ar, ou zero. Até lá a câmera está desligada:
## é a preparação, o intervalo ou a tela preta. Só o anfitrião acaba com estes dois, então, até ele
## avisar, sempre falta um pouco.
## No resultado de um chefão que não foi vencido, confirmar joga de novo em vez de voltar à cidade.
func tenta_de_novo() -> bool:
	return fase == Fase.RESULTADO and Fases.chefao(escolha) and estrelas < Chefao.estrelas_para_vencer()


func falta_para_o_ar(tempo: float) -> float:
	if bloco == 0 or (bloco > 1 and corte == Corte.FEITO):
		return 0.0
	return maxf(fim - segundos_do_bloco - tempo, 0.0 if corte == Corte.FEITO else INSTANTE)


func fora_do_ar() -> bool:
	return bloco > 0 and situacao == Audiencia.Situacao.FORA_DO_AR


func _ler_roteiro(pares: PackedInt32Array) -> void:
	if pares.size() % 2 != 0:
		return
	roteiro = {}
	for i: int in range(0, pares.size(), 2):
		roteiro[pares[i]] = pares[i + 1]


func _pedir(pedido: Array, jogador: int) -> void:
	if _sorteio != null:
		receber_pedido(jogador, pedido)
	else:
		pedido_a_enviar.emit(pedido)


func _evento_da_cidade(dentro: bool) -> Array:
	var pares: PackedInt32Array = []
	for id: int in melhores:
		pares.append_array([id, melhores[id]])
	return [Evento.CIDADE, dentro, PackedInt32Array(fases_abertas), total_de_estrelas, pares]


func _acertar_vagas() -> void:
	var novas: PackedInt32Array = vagas.duplicate()
	var alguem_saiu: bool = false
	for vaga: int in novas.size():
		if novas[vaga] != NENHUM and novas[vaga] not in _na_sala:
			novas[vaga] = NENHUM
			alguem_saiu = true
	var chegaram: Array[int] = []
	for id: int in _na_sala:
		if id in novas:
			continue
		chegaram.append(id)
		if novas.has(NENHUM):
			novas[novas.find(NENHUM)] = id
		else:
			novas.append(id)
	if not alguem_saiu and chegaram.is_empty():
		return
	_jogadores.assign(Array(novas).filter(func(id: int) -> bool: return id != NENHUM))
	_enviar(TODOS, [Evento.VAGAS, novas])
	if _jogadores.size() < jogadores_para_comecar():
		_mudar_fase(Fase.INTERROMPIDA if fase in [Fase.NO_AR, Fase.INTERROMPIDA] else Fase.ESPERANDO)
	elif alguem_saiu and fase == Fase.NO_AR:
		_mudar_fase(Fase.INTERROMPIDA)
	elif fase == Fase.ESPERANDO or (fase == Fase.INTERROMPIDA and not chegaram.is_empty()):
		_mudar_fase(Fase.INICIO)
	elif alguem_saiu:
		var ainda_prontos: Array = Array(prontos).filter(func(id: int) -> bool: return id in _jogadores)
		_enviar(TODOS, [Evento.FASE, fase, PackedInt32Array(ainda_prontos)])
	for id: int in chegaram:
		_apresentar(id)


## Só o anfitrião: conta a todos o que está queimando.
func avisar_fogo(focos: PackedInt32Array, objetos: PackedInt32Array) -> void:
	_enviar(TODOS, [Evento.FOGO, focos, objetos])


## Só o anfitrião: conta a todos que um veículo pegou o jogador.
func avisar_atropelo(jogador: int, ate: float) -> void:
	_enviar(TODOS, [Evento.ATROPELADO, jogador, ate])


## Conta a quem chegou tudo o que é público. O roteiro só vai se ele virar diretor.
func _apresentar(id: int) -> void:
	_enviar(id, [Evento.ESCOLHA, escolha])
	for i: int in passagens.size():
		_enviar(id, [Evento.PASSAGEM, i, passagens[i].estado, passagens[i].muda_em, passagens[i].voltas])
	if caranguejo != null:
		_enviar(id, [Evento.CARANGUEJO, caranguejo.de, caranguejo.para, caranguejo.inicio, caranguejo.objeto])
	if transito != null:
		_enviar(id, [Evento.TRANSITO, transito.semente, transito.inicio])
	_enviar(id, [Evento.FIGURINO, _camarim.figurino])
	_enviar(id, [Evento.ROUPA_ESCOLHIDA, _camarim.escolha()])
	if not _camera.trajeto_atual().is_empty():
		_enviar(id, [Evento.TRAJETO] + _camera.trajeto_atual())
	_enviar(id, [Evento.BLOCO, bloco, total, diretor, fim, programa, proximo_programa, segundos_do_bloco, segundos_depois,
			segundos_do_proximo])
	_enviar(id, [Evento.CORTE, corte, fim])
	if quebra != null:
		_enviar(id, [Evento.QUEBRA, quebra.estado, quebra.desde])
	_enviar(id, [Evento.PRONTOS, prontos_agora, prontos_no_proximo])
	_enviar(id, [Evento.AUDIENCIA, audiencia, situacao])
	_enviar(id, [Evento.RESULTADO, media, estrelas])
	for jogador: int in _folegos:
		_enviar(id, [Evento.FOLEGO, jogador, _folegos[jogador]])
	_pedidos_enviados.erase(id)
	_enviar_pedidos()
	_enviar(id, [Evento.FASE, fase, prontos])
	_enviar(id, _evento_da_cidade(na_cidade))
	apresentado.emit()


## O próximo na ordem das vagas. Continua de uma partida para a outra: com três jogadores
## e quatro blocos, não é sempre o mesmo que dirige duas vezes.
func _escolher_diretor() -> int:
	if no_mesmo_pc:
		return _meu_id
	for i: int in range(1, vagas.size() + 1):
		var vaga: int = posmod(_vaga_do_diretor + i, vagas.size())
		if vagas[vaga] != NENHUM:
			_vaga_do_diretor = vaga
			break
	return vagas[_vaga_do_diretor]


func _atender_pedidos(tempo: float, mundo: Mundo) -> void:
	for chave: Vector2i in _pedidos:
		var jogador: int = chave.x
		if jogador not in _jogadores or not mundo.posicoes.has(jogador):
			continue
		if chave.y == Pedido.SINAL:
			_atender_sinal(jogador, _pedidos[chave], tempo, mundo)
		elif chave.y == Pedido.ROUPA:
			# O pedido pode chegar um pouco antes de o anfitrião saber que a pessoa segura o botão.
			if (_camarim.ocupante in [NENHUM, jogador]
					and mundo.pode_sinalizar(jogador, Mundo.Alvo.AREA, Estudio.USO_CAMARIM)
					and _pedidos[chave][1] in Fases.figurinos(escolha)):
				_camarim.escolher(_pedidos[chave][1])
				_enviar(TODOS, [Evento.ROUPA_ESCOLHIDA, _camarim.escolha()])
		elif chave.y == Pedido.BUZINA:
			if na_cidade and tempo >= _proximo_sinal.get(jogador, 0.0):
				_proximo_sinal[jogador] = tempo + Ajustes.SEGUNDOS_ENTRE_SINAIS
				_enviar(TODOS, [Evento.BUZINA, jogador])
		elif _da_para_confirmar() and jogador not in prontos and _pedidos[chave][1] == escolha:
			var agora: PackedInt32Array = prontos.duplicate()
			agora.append(jogador)
			_enviar(TODOS, [Evento.FASE, fase, agora])
	_pedidos.clear()
	if _da_para_confirmar() and prontos.size() == _jogadores.size():
		if fase == Fase.RESULTADO and not tenta_de_novo():
			resultado_visto.emit()
			return
		_comecar_turno(tempo)
		for id: int in _na_agua:
			mundo.trazer_de_volta(id)
		_na_agua.clear()
		if caranguejo != null:
			_enviar(TODOS, [Evento.CARANGUEJO] + caranguejo.recomecar(tempo, mundo))
		if mundo.producao != null:
			mundo.producao.esvaziar()
		for id: int in Fases.objetos(escolha):
			if id not in Fases.em_pecas(escolha, _equipe):
				mundo.recompor(id)
		_guardar_objetos(mundo, [_predio().chao] as Array[Rect2], _trocar_tema(mundo))


## O que se mexe no mapa. Só o anfitrião decide, e conta a todos quando será a próxima mudança.
func _cuidar_do_mapa(tempo: float, mundo: Mundo) -> void:
	for caido: Array in mundo.recolher_caidos():
		_na_agua[caido[0]] = tempo + Estudio.segundos_na_agua()
		_enviar(TODOS, [Evento.CAIU, caido[0], caido[1]])
	for id: int in _na_agua.keys():
		if tempo >= _na_agua[id]:
			_na_agua.erase(id)
			mundo.trazer_de_volta(id)
			_levar_ao_deposito(mundo, [id] as Array[int])
	if bloco > 0:
		_cuidar_do_disco(tempo)
		_cuidar_dos_portoes(tempo, mundo)
	for i: int in passagens.size():
		if passagens[i].esta_na_hora(tempo):
			_mudar_passagem(i, passagens[i].seguinte(), tempo)
	if caranguejo != null and bloco > 0 and (not Fases.chefao(escolha) or Chefao.tem_cachorro(bloco)):
		var trajeto: Array = caranguejo.passo(tempo, mundo, _predio().na_areia, _sorteio)
		if not trajeto.is_empty():
			_enviar(TODOS, [Evento.CARANGUEJO] + trajeto)


## Um portão fica aberto enquanto alguém está na placa dele ou um móvel a segura. Depois, avisa e fecha.
## Ele não fecha em cima de ninguém nem enquanto uma das salas dele está vazia.
func _cuidar_dos_portoes(tempo: float, mundo: Mundo) -> void:
	for i: int in passagens.size():
		if not passagens[i].e_portao():
			continue
		var vazia: bool = passagens[i].salas.any(func(sala: Rect2) -> bool:
				return not mundo.posicoes.values().any(func(lugar: Vector2) -> bool: return sala.has_point(lugar)))
		var segura: bool = vazia or mundo.ha_peso_em(passagens[i].placa) \
				or mundo.posicoes.values().any(func(lugar: Vector2) -> bool: return passagens[i].cobre.has_point(lugar))
		if segura and passagens[i].estado != Passagem.Estado.ABERTA:
			_mudar_passagem(i, Passagem.Estado.ABERTA, tempo)
		elif not segura and passagens[i].estado == Passagem.Estado.ABERTA:
			_mudar_passagem(i, Passagem.Estado.AVISANDO, tempo)


func _mudar_passagem(qual: int, estado: int, tempo: float) -> void:
	# Um portão aberto ou fechado não tem hora para mudar.
	var dura: float = passagens[qual].segundos[estado]
	_enviar(TODOS, [Evento.PASSAGEM, qual, estado, tempo + dura if dura > 0.0 else 0.0,
			passagens[qual].voltas_ao_mudar(estado)])


func _predio() -> Estudio:
	return Fases.mapa(escolha, virado)


## O palco que gira, ou null.
func disco() -> Disco:
	return passagens[0] as Disco if not passagens.is_empty() else null


func _acompanhar_o_disco() -> void:
	if disco() != null and disco().virado() != virado:
		virado = disco().virado()
		_camera.mover_marcas(_predio().quadros)
		palco_virou.emit()


## Ele avisa no fim do bloco e gira na troca, para o próximo programa ficar na frente.
func _cuidar_do_disco(tempo: float) -> void:
	if (disco() == null or disco().estado != Passagem.Estado.ABERTA or falta_para_o_ar(tempo) > 0.0
			or proximo_estudio() in [0, _predio().estudio_da_frente()]):
		return
	if tempo >= fim - disco().segundos[Passagem.Estado.AVISANDO]:
		_enviar(TODOS, [Evento.PASSAGEM, 0, Passagem.Estado.AVISANDO, fim, disco().voltas])


## Prepara os objetos do tema da próxima cozinha, com alguns de outros temas para confundir. Os que
## não servem mais saem de cena, menos o que alguém carrega. Devolve os que entraram.
func _trocar_tema(mundo: Mundo) -> Array[int]:
	var novos: Array[int] = []
	mundo.exigidos = {}
	for pedido: Roteiro.Bloco in _blocos.slice(bloco - 1):
		if not _programas[pedido.programa].has("temas"):
			continue
		for marca: int in pedido.objetos:
			var id_da_marca: int = Estudio.id_da_marca(estudio_de(pedido.programa), marca)
			mundo.exigidos[Estudio.em_cima_da_marca(id_da_marca)] = pedido.objetos[marca]
		var presentes: Array[int] = Fases.presentes(escolha, pedido.objetos.values(), _sorteio)
		for id: int in Fases.dos_temas(escolha):
			_na_agua.erase(id)
			if id not in presentes:
				mundo.guardar(id)
			elif mundo.objetos.has(id) and mundo.objetos[id].guardado:
				mundo.trazer_de_volta(id)
				novos.append(id)
		break
	return novos


## Os objetos soltos nestas áreas voltam ao depósito, em lugares sorteados, junto com os novos.
## "sujar": o que volta ao depósito volta enlameado, como na gincana.
func _guardar_objetos(mundo: Mundo, areas: Array[Rect2], novos: Array[int], sujar: bool = false) -> void:
	var voltam: Array[int] = novos.duplicate()
	for id: int in Fases.todos_os_objetos(escolha):
		if mundo.esta_solto(id) and id not in voltam:
			var lugar: Vector2 = mundo.objetos[id].posicao
			if areas.any(func(area: Rect2) -> bool: return area.grow(1.0).has_point(lugar)):
				voltam.append(id)
	# O que não é de programa, como a lanterna, volta ao lugar dele, e não ao depósito.
	var extras: Dictionary[int, Vector2] = Fases.extras(escolha)
	for id: int in extras:
		if id in voltam:
			voltam.erase(id)
			mundo.levar_objetos({ id: extras[id] } as Dictionary[int, Vector2])
	# Alguns móveis já começam montados.
	var montados: Dictionary[int, int] = Fases.moveis_montados(escolha, _equipe)
	for id: int in montados:
		if id in voltam:
			voltam.erase(id)
			mundo.levar_objetos({ id: _predio().marcas[montados[id]] } as Dictionary[int, Vector2])
	_levar_ao_deposito(mundo, voltam)
	if sujar:
		for id: int in voltam:
			if mundo.esta_solto(id) and id not in novos:
				mundo.sujar(id)


## Alguns voltam em peças, conforme a fase e o tamanho da equipe. O que se produz some: a equipe faz outro.
func _levar_ao_deposito(mundo: Mundo, quais: Array[int]) -> void:
	var voltam: Array[int] = []
	var em_pecas: Array[int] = Fases.em_pecas(escolha, _equipe)
	var da_producao: Array[int] = Fases.da_producao(escolha)
	for id: int in quais:
		if id in da_producao:
			mundo.guardar(id)
		elif id in em_pecas and mundo.desmontar(id):
			voltam.append_array(mundo.receitas[id])
		else:
			voltam.append(id)
	var ficam: Dictionary[int, Vector2] = {}
	for id: int in Fases.todos_os_objetos(escolha):
		if mundo.esta_solto(id) and id not in voltam:
			ficam[id] = mundo.objetos[id].posicao
	mundo.levar_objetos(_predio().lugares_no_deposito(voltam, ficam, _sorteio))


func _da_para_confirmar() -> bool:
	return not na_cidade and fase in FASES_DE_CONFIRMAR and _jogadores.size() >= jogadores_para_comecar()


func _atender_sinal(jogador: int, pedido: Array, tempo: float, mundo: Mundo) -> void:
	if na_cidade or tempo < _proximo_sinal.get(jogador, 0.0) or not mundo.pode_sinalizar(jogador, pedido[1], pedido[2]):
		return
	_proximo_sinal[jogador] = tempo + Ajustes.SEGUNDOS_ENTRE_SINAIS
	var lugar: Vector2 = mundo.posicoes[jogador]
	if pedido[1] == Mundo.Alvo.ENCAIXE:
		lugar = mundo.encaixes[pedido[2]]
	_enviar(TODOS, [Evento.SINAL, jogador, pedido[1], pedido[2], lugar])


## Muda para uma fase em que o programa não está no ar.
func _mudar_fase(nova: Fase) -> void:
	_enviar(TODOS, [Evento.BLOCO, 0, _quantos_blocos, NENHUM, 0.0, NENHUM, NENHUM, 0.0, 0.0, 0.0])
	_enviar(TODOS, [Evento.FASE, nova, PackedInt32Array()])
	# Fora do ar, nada fecha.
	for i: int in passagens.size():
		_enviar(TODOS, [Evento.PASSAGEM, i, Passagem.Estado.ABERTA, 0.0, passagens[i].voltas_ao_mudar(Passagem.Estado.ABERTA)])


func _mostrar_resultado() -> void:
	var media_do_turno: float = _audiencia_somada / maxf(_segundos_somados, MAIOR_PASSO)
	_enviar(TODOS, [Evento.RESULTADO, media_do_turno, Audiencia.estrelas(media_do_turno, sozinho)])
	_mudar_fase(Fase.RESULTADO)


func _comecar_turno(tempo: float) -> void:
	_audiencia_somada = 0.0
	_segundos_somados = 0.0
	_enviar(TODOS, [Evento.FASE, Fase.NO_AR, PackedInt32Array()])
	_equipe = _jogadores.size()
	for i: int in passagens.size():
		if passagens[i].e_portao():
			passagens[i].segundos[Passagem.Estado.AVISANDO] = _predio().segundos_do_portao(_equipe)
		_mudar_passagem(i, passagens[i].comeca, tempo)
	_blocos = Roteiro.criar(_programas, _marcas, _quantos_blocos, _sorteio, Fases.ordem(escolha))
	if disco() != null:
		# O primeiro programa começa na frente.
		var do_primeiro: int = estudio_de(_blocos[0].programa)
		_enviar(TODOS, [Evento.PASSAGEM, 0, Passagem.Estado.ABERTA, 0.0, int(do_primeiro != Fases.mapa(escolha).estudio_da_frente())])
	_regra_da_audiencia = Audiencia.new()
	_regra_da_audiencia.flagrante.connect(_enviar_flagrante)
	_pedidos_do_chefao = null
	_pedidos_enviados = {}
	_camera.espera_o_prazo = Fases.chefao(escolha)
	if Fases.chefao(escolha):
		_pedidos_do_chefao = Pedidos.new(Estudio.marcas_do_estudio(1), Fases.cardapio_do_ato(escolha, 1),
				Chefao.pedidos_abertos(_equipe, 1), Chefao.prazo(_equipe), Chefao.novo_pedido_apos(), _sorteio.randi())
		# Começa funcionando, também para quem estava com ela quebrada na partida anterior.
		_enviar(TODOS, [Evento.QUEBRA, Quebra.Estado.FUNCIONANDO, tempo])
	quebra = null
	if transito != null:
		_enviar(TODOS, [Evento.TRANSITO, _sorteio.randi(), tempo])
	_fogo_recomeca = true
	var no_ar_em: float = tempo + (0.0 if _segundos_por_bloco > 0.0 else Fases.preparo(escolha, _equipe, _blocos[0].programa))
	_comecar_bloco(1, no_ar_em)
	_enviar_audiencia(tempo)


## "tempo" é quando ele entra no ar, que no primeiro bloco fica no futuro.
func _comecar_bloco(numero: int, tempo: float) -> void:
	var novo_diretor: int = _escolher_diretor()
	var segundos: float = _duracao(numero)
	var depois: float = 0.0
	for seguinte: int in range(numero + 1, _quantos_blocos + 1):
		depois += _intervalo() + _duracao(seguinte)
	_enviar(TODOS, [Evento.BLOCO, numero, _quantos_blocos, novo_diretor, tempo + segundos,
			_blocos[numero - 1].programa, _blocos[numero].programa if numero < _blocos.size() else NENHUM, segundos, depois,
			_intervalo() + _duracao(numero + 1) if numero < _quantos_blocos else 0.0])
	_ligar_camera(tempo)
	_virou = false
	_perdoados = {}
	_marca_no_ar = NENHUM
	_mostrado = NENHUM
	_certos = _montagem(numero)
	# No chefão, o diretor recebe os pedidos, e não um roteiro.
	if Fases.chefao(escolha):
		_comecar_ato(numero, tempo, tempo + segundos)
	else:
		_enviar(novo_diretor, [Evento.ROTEIRO, _pares_do_roteiro()])
	_roupa_certa = _blocos[numero - 1].figurino
	_roupa_antiga = NENHUM
	_enviar(novo_diretor, [Evento.ROUPAS, _roupa_certa,
			_blocos[numero].figurino if numero < _blocos.size() else NENHUM])
	_marca_avisada = NENHUM


## Cada ato do chefão pede outras coisas. "inicio" e "fim" são quando ele está no ar.
func _comecar_ato(numero: int, inicio: float, fim_do_ato: float) -> void:
	var critico: int = Fases.marca_do_critico(escolha) if Chefao.tem_critico(numero) else Pedidos.NENHUM
	_pedidos_do_chefao.mudar_ato(Fases.cardapio_do_ato(escolha, numero), Chefao.pedidos_abertos(_equipe, numero),
			critico, DadosDaProducao.tipo(Chefao.COMIDA))
	_camera.preferir(critico, Chefao.paradas_antes_do_critico())
	if not Chefao.tem_quebra(numero):
		return
	if quebra == null:
		quebra = Quebra.new(Chefao.quebra(_equipe), inicio, fim_do_ato, Ajustes.SEGUNDOS_DO_CONSERTO,
				Ajustes.ZONA_DO_CONSERTO, _sorteio.randi())
	else:
		quebra.novo_ato(inicio, fim_do_ato)


func _ligar_camera(tempo: float) -> void:
	var estudio: int = estudio_ao_vivo()
	var ritmo: Dictionary = _programas[programa].get("camera", {})
	_camera.mudar_ritmo(ritmo.get("velocidade", Ajustes.VELOCIDADE_DA_CAMERA),
			ritmo.get("parada_minima", Ajustes.CAMERA_PARADA_MINIMA),
			ritmo.get("parada_maxima", Ajustes.CAMERA_PARADA_MAXIMA))
	_camera.cortar(tempo, Estudio.id_da_marca(estudio, Estudio.MARCA_DO_MEIO), Estudio.marcas_do_estudio(estudio))


## Alguém aperta a mesa, e o programa entra no ar. Sem isso, vem a tela preta e, depois, ele entra sozinho.
func _cuidar_do_corte(tempo: float, delta: float, na_mesa: Array[int]) -> void:
	# Quem já estava com o botão apertado quando o programa anterior acabou precisa apertar de novo.
	# Com o palco girando, a mesa espera.
	var girando: bool = disco() != null and disco().estado == Passagem.Estado.FECHADA
	var apertou: bool = not girando and na_mesa.any(func(jogador: int) -> bool: return jogador not in _na_mesa)
	if not girando:
		_na_mesa = na_mesa
	if bloco == 0 or corte == Corte.FEITO:
		return
	var acabou: bool = tempo >= fim - segundos_do_bloco
	if apertou or (acabou and corte == Corte.TELA_PRETA):
		_enviar(TODOS, [Evento.CORTE, Corte.FEITO, tempo + segundos_do_bloco])
		_ligar_camera(tempo)
		return
	if acabou:
		_enviar(TODOS, [Evento.CORTE, Corte.TELA_PRETA, tempo + Ajustes.SEGUNDOS_DE_TELA_PRETA + segundos_do_bloco])
	var preta: bool = corte == Corte.TELA_PRETA
	_regra_da_audiencia.passo_sem_camera(delta, preta)
	if preta:
		_audiencia_somada += _regra_da_audiencia.valor * delta
		_segundos_somados += delta
	_enviar_folegos(tempo)
	_enviar_audiencia_se_mudou(tempo)


func _intervalo() -> float:
	return 0.0 if _segundos_por_bloco > 0.0 else Fases.intervalo(escolha, _equipe)


func _duracao(numero: int) -> float:
	return _segundos_por_bloco if _segundos_por_bloco > 0.0 else Fases.segundos(escolha, _equipe, numero)


## Em alguns programas, dois objetos trocam de marca no meio do bloco. A marca que está no ar e a
## próxima ainda aceitam o objeto antigo até a câmera sair delas, para dar tempo de corrigir.
func _virar_se_for_a_hora(tempo: float) -> void:
	if _virou or not _programas[programa].has("reviravolta"):
		return
	if tempo < fim - segundos_do_bloco * (1.0 - _programas[programa]["reviravolta"]):
		return
	_virou = true
	for marca: int in [_camera.marca_parada(tempo), _camera.proxima_marca()]:
		if marca != NENHUM:
			_perdoados[marca] = _certos[marca]
	_certos = _montagem(bloco)
	_enviar(diretor, [Evento.REVIRAVOLTA, _pares_do_roteiro()])


## Alguns programas pedem outro figurino no meio do bloco, com um tempo para ir ao camarim.
func _pedir_outra_roupa_se_for_a_hora(tempo: float) -> void:
	var nova: int = _blocos[bloco - 1].figurino_depois
	if nova == NENHUM or nova == _roupa_certa:
		return
	var troca: Dictionary = _programas[programa]["troca_de_roupa"]
	if tempo < fim - Programas.falta_na_troca(programa, segundos_do_bloco):
		return
	_roupa_antiga = _roupa_certa
	_roupa_antiga_ate = tempo + troca["folga"]
	_roupa_certa = nova
	_enviar(diretor, [Evento.OUTRA_ROUPA, nova, _roupa_antiga_ate])


func _roupa_vale(tempo: float) -> bool:
	return (_camarim.figurino == _roupa_certa
			or (_camarim.figurino == _roupa_antiga and tempo < _roupa_antiga_ate))


## O que o diretor precisa saber deste bloco e do seguinte: marca, objeto, marca, objeto...
func _pares_do_roteiro() -> PackedInt32Array:
	var pares: PackedInt32Array = []
	for montagem: Dictionary[int, int] in [_certos, _montagem(bloco + 1)]:
		for marca: int in montagem:
			pares.append_array([marca, montagem[marca]])
	return pares


## O que o bloco pede em cada marca do estúdio dele. Vazio depois do último bloco.
func _montagem(numero: int) -> Dictionary[int, int]:
	var montagem: Dictionary[int, int] = {}
	if numero <= _blocos.size():
		var pedido: Roteiro.Bloco = _blocos[numero - 1]
		var objetos: Dictionary[int, int] = pedido.depois if _virou and numero == bloco else pedido.objetos
		for marca: int in objetos:
			montagem[Estudio.id_da_marca(estudio_de(pedido.programa), marca)] = objetos[marca]
	return montagem


## Só o número vai a todos: o roteiro continua sendo segredo do diretor.
func _contar_prontos(mundo: Mundo) -> void:
	var agora: int = _quantos_prontos(_certos, mundo)
	var depois: int = _quantos_prontos(_montagem(bloco + 1), mundo)
	if agora != prontos_agora or depois != prontos_no_proximo:
		_enviar(TODOS, [Evento.PRONTOS, agora, depois])


func _quantos_prontos(montagem: Dictionary[int, int], mundo: Mundo) -> int:
	var quantos: int = 0
	for marca: int in montagem:
		var id: int = montagem[marca]
		# Na cozinha, o móvel também conta.
		quantos += int(mundo.tem_o_suporte(marca))
		var presente: int = mundo.objeto_final(marca)
		if mundo.tipo(presente) == id and not mundo.objetos[presente].precisa_de_conserto() and not mundo.objetos[presente].sujo:
			quantos += 1
	return quantos


func _avaliar(tempo: float, delta: float, mundo: Mundo, atuando: Array[int]) -> void:
	var na_marca: Audiencia.Situacao = Audiencia.Situacao.CAMERA_EM_MOVIMENTO
	var marca: int = _camera.marca_parada(tempo)
	if marca != _marca_no_ar:
		_perdoados.erase(_marca_no_ar)
		_gastar_o_mostrado(tempo, mundo)
		if _pedidos_do_chefao != null:
			_cliente_come(tempo, mundo)
		_marca_no_ar = marca
	if marca != NENHUM and _pedidos_do_chefao != null:
		na_marca = _situacao_do_pedido(marca, tempo)
	elif marca != NENHUM:
		var objeto: int = mundo.objeto_final(marca)
		if objeto == Mundo.NENHUM:
			na_marca = Audiencia.Situacao.MARCA_VAZIA
			if mundo.objeto_no_encaixe(marca) != Mundo.NENHUM:
				na_marca = Audiencia.Situacao.SO_O_MOVEL
		elif mundo.tipo(objeto) != _certos[marca] and mundo.tipo(objeto) != _perdoados.get(marca, NENHUM):
			na_marca = Audiencia.Situacao.OBJETO_ERRADO
		elif mundo.objetos[objeto].quebrado:
			na_marca = Audiencia.Situacao.OBJETO_QUEBRADO
		elif mundo.objetos[objeto].gasto:
			na_marca = Audiencia.Situacao.OBJETO_GASTO
		elif mundo.objetos[objeto].sujo:
			na_marca = Audiencia.Situacao.OBJETO_SUJO
		elif not _roupa_vale(tempo):
			na_marca = Audiencia.Situacao.FIGURINO_ERRADO
		else:
			na_marca = Audiencia.Situacao.OBJETO_CERTO
		_mostrado = objeto if na_marca in VALEM_COMO_MOSTRADO else NENHUM
	_regra_da_audiencia.passo(delta, na_marca,
			_camera.jogadores_no_quadro(tempo, mundo.posicoes, _corpo_do_jogador), atuando)
	_audiencia_somada += _regra_da_audiencia.valor * delta
	_segundos_somados += delta
	_enviar_folegos(tempo)
	_enviar_audiencia_se_mudou(tempo)


## O que a câmera vê numa marca do chefão. Com o item certo, ele foi mostrado.
func _situacao_do_pedido(marca: int, tempo: float) -> Audiencia.Situacao:
	_pedidos_do_chefao.camera_chegou(marca)
	match _pedidos_do_chefao.estados[marca]:
		Pedidos.Estado.SEM_PEDIDO:
			return Audiencia.Situacao.SEM_PEDIDO
		Pedidos.Estado.ABERTO:
			return Audiencia.Situacao.PEDIDO_ABERTO
	return Audiencia.Situacao.OBJETO_CERTO if _roupa_vale(tempo) else Audiencia.Situacao.FIGURINO_ERRADO


## A câmera saiu de uma marca do chefão: se ela mostrou o pedido, o cliente come.
func _cliente_come(tempo: float, mundo: Mundo) -> void:
	if _marca_no_ar == NENHUM:
		return
	if _pedidos_do_chefao.camera_saiu(_marca_no_ar, tempo) != Pedidos.NENHUM:
		for objeto: int in _servidos(_marca_no_ar, mundo):
			mundo.guardar(objeto)
	_enviar_pedidos()


## O que está em cima do móvel de uma marca do chefão, nas duas vagas, sem o que precisa de conserto.
func _servidos(marca: int, mundo: Mundo) -> Array[int]:
	var lista: Array[int] = []
	for encaixe: int in [Estudio.em_cima_da_marca(marca), Estudio.ao_lado_na_marca(marca)]:
		if not mundo.encaixes.has(encaixe) or not mundo.tem_o_suporte(marca):
			continue
		var objeto: int = mundo.objeto_no_encaixe(encaixe)
		if objeto != Mundo.NENHUM and not mundo.objetos[objeto].precisa_de_conserto():
			lista.append(objeto)
	return lista


## Só no anfitrião, a cada passo do chefão: abre pedidos, confere o que foi servido, segura a câmera até
## o prazo de cada um e diz ao mundo o que cada encaixe aceita.
func _cuidar_dos_pedidos(tempo: float, mundo: Mundo) -> void:
	var proibidas: Array[int] = [_camera.marca_parada(tempo)]
	# Com a câmera desligada, a próxima marca ainda pode mudar.
	if falta_para_o_ar(tempo) == 0.0:
		proibidas.append(_camera.proxima_marca())
	_pedidos_do_chefao.abrir(tempo, proibidas)
	var no_palco: Dictionary[int, Array] = {}
	for marca: int in _pedidos_do_chefao.estados:
		no_palco[marca] = _servidos(marca, mundo).map(func(objeto: int) -> int: return mundo.tipo(objeto))
	_pedidos_do_chefao.conferir(no_palco)
	for marca: int in _pedidos_do_chefao.estados:
		_camera.evitar(marca, _pedidos_do_chefao.liberada_em(marca, tempo))
		var pedido: int = _pedidos_do_chefao.pedidos[marca]
		mundo.exigidos[Estudio.em_cima_da_marca(marca)] = pedido if pedido != Pedidos.NENHUM else NADA_SERVE
		if mundo.encaixes.has(Estudio.ao_lado_na_marca(marca)):
			var segundo: int = _pedidos_do_chefao.segundos[marca]
			mundo.exigidos[Estudio.ao_lado_na_marca(marca)] = segundo if segundo != Pedidos.NENHUM else NADA_SERVE
	_enviar_pedidos()


## Conta a cada jogador o que mudou nos pedidos. O conteúdo vai só ao diretor; na mesma tela, a todos.
func _enviar_pedidos() -> void:
	if _pedidos_do_chefao == null:
		return
	var para: Array[int] = [_meu_id] if no_mesmo_pc else _jogadores
	for id: int in para:
		var sabe: Dictionary = _pedidos_enviados.get_or_add(id, {})
		for marca: int in _pedidos_do_chefao.estados:
			var item: int = _pedidos_do_chefao.pedidos[marca]
			var segundo: int = _pedidos_do_chefao.segundos[marca]
			if id != diretor and not no_mesmo_pc:
				item = ESCONDIDO if item != Pedidos.NENHUM else item
				segundo = ESCONDIDO if segundo != Pedidos.NENHUM else segundo
			var agora: Array = [_pedidos_do_chefao.estados[marca], item, segundo]
			if sabe.get(marca, []) != agora:
				sabe[marca] = agora
				_enviar(id, [Evento.PEDIDO, marca, agora[0], agora[1], agora[2]])


func _enviar_audiencia_se_mudou(tempo: float) -> void:
	if (_regra_da_audiencia.situacao != situacao
			or (_regra_da_audiencia.valor != audiencia
			and tempo - _audiencia_enviada_em >= SEGUNDOS_ENTRE_AUDIENCIAS)):
		_enviar_audiencia(tempo)


## A câmera saiu da marca. Alguns objetos só valem uma vez, e a equipe precisa repor.
func _gastar_o_mostrado(tempo: float, mundo: Mundo) -> void:
	var objeto: int = _mostrado
	_mostrado = NENHUM
	if objeto == NENHUM or mundo.tipo(objeto) not in Fases.que_se_gastam(escolha, _equipe, bloco) or mundo.objeto_final(_marca_no_ar) != objeto:
		return
	var regra: Dictionary = Objetos.TODOS[objeto]["gasta"]
	_camera.evitar(_marca_no_ar, tempo + regra["volta"])
	_enviar(TODOS, [Evento.GASTOU, objeto, mundo.encaixes[_marca_no_ar]])
	if regra.get("some", false):
		_levar_ao_deposito(mundo, [objeto] as Array[int])
	else:
		mundo.gastar(objeto)


func _enviar_audiencia(tempo: float) -> void:
	_audiencia_enviada_em = tempo
	_enviar(TODOS, [Evento.AUDIENCIA, _regra_da_audiencia.valor, _regra_da_audiencia.situacao as int])


## Aos poucos enquanto muda, e na hora quando acaba ou enche.
func _enviar_folegos(tempo: float) -> void:
	var esta_na_hora: bool = tempo - _folego_enviado_em >= SEGUNDOS_ENTRE_AUDIENCIAS
	for id: int in _jogadores:
		var atual: float = _regra_da_audiencia.folego(id)
		if atual != folego(id) and (esta_na_hora or atual <= 0.0 or atual >= Ajustes.FOLEGO_DA_ATUACAO):
			_folego_enviado_em = tempo
			_enviar(TODOS, [Evento.FOLEGO, id, atual])


## No chefão, quem segura o botão de usar no balcão com a máquina quebrada: ali, ele conserta em vez de atuar.
func consertando(mundo: Mundo, usos: Dictionary[int, int]) -> Array[int]:
	var ids: Array[int] = []
	if quebra == null or quebra.estado != Quebra.Estado.QUEBRADA:
		return ids
	var balcao: Vector2 = _predio().marcas[Estudio.id_da_marca(1, Chefao.MARCA_DO_BALCAO)]
	for id: int in _quem_usa(usos, _predio().uso_do_palco(1)):
		if mundo.posicoes.has(id) and mundo.posicoes[id].distance_to(balcao) <= Chefao.ALCANCE_DO_BALCAO:
			ids.append(id)
	return ids


## Com a máquina do balcão quebrada, as máquinas de café param. O que já estava nelas espera.
func _parar_o_cafe(mundo: Mundo) -> void:
	if mundo.producao == null:
		return
	var parar: bool = quebra != null and quebra.estado == Quebra.Estado.QUEBRADA
	var espresso: int = DadosDaProducao.tipo("espresso")
	for maquina: Producao.Maquina in mundo.producao.maquinas().values():
		if maquina.receitas.any(func(receita: Producao.Receita) -> bool: return receita.saida == espresso):
			maquina.parada = parar


static func _quem_usa(usos: Dictionary[int, int], area: int) -> Array[int]:
	var ids: Array[int] = []
	for id: int in usos:
		if usos[id] == area:
			ids.append(id)
	return ids


func _enviar_figurino(novo: int) -> void:
	_enviar(TODOS, [Evento.FIGURINO, novo])


func _enviar_flagrante(jogador: int) -> void:
	_enviar(TODOS, [Evento.FLAGRANTE, jogador])


func _enviar_trajeto(trajeto: Array) -> void:
	_enviar(TODOS, [Evento.TRAJETO] + trajeto)


## O jogador desta tela recebe os próprios eventos sem passar pela rede.
func _enviar(para: int, evento: Array) -> void:
	if para == TODOS or para == _meu_id:
		receber(evento)
	if para != _meu_id:
		evento_a_enviar.emit(para, evento)


static func _formato(evento: Array, tipo: int, campos: Array[int]) -> bool:
	if evento.size() != campos.size() + 1 or typeof(evento[0]) != TYPE_INT or evento[0] != tipo:
		return false
	for i: int in campos.size():
		if typeof(evento[i + 1]) != campos[i]:
			return false
	return true
