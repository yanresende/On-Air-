extends Node
## Cena que abre o jogo: menu para criar ou entrar, e a sala depois de conectar.

const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const Opcoes: GDScript = preload("res://base/rede/opcoes.gd")
const Partida: GDScript = preload("res://base/rede/partida.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Arremesso: GDScript = preload("res://base/comandos/arremesso.gd")
const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const Camera: GDScript = preload("res://tv/camera.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const DadosDosProgramas: GDScript = preload("res://dados/programas.gd")
const DesenhoDaCamera: GDScript = preload("res://visual/camera.gd")
const Estudio: GDScript = preload("res://visual/estudio.gd")
const DesenhoDaAudiencia: GDScript = preload("res://visual/audiencia.gd")
const DesenhoDoCamarim: GDScript = preload("res://visual/camarim.gd")
const DesenhoDaOficina: GDScript = preload("res://visual/oficina.gd")
const Jogadores: GDScript = preload("res://visual/jogadores.gd")
const Objetos: GDScript = preload("res://visual/objetos.gd")
const Painel: GDScript = preload("res://visual/painel.gd")

var _rede: SalaDeRede
var _comandos: Comandos = Comandos.new()
## Existe só enquanto o jogador está em uma sala.
var _partida: Partida
var _arremesso: Arremesso
## Há quanto tempo o outro jogador conserta, para mostrar a barra dele.
var _conserto_do_outro: float = 0.0
var _mundo: Mundo
var _camera: Camera
var _turno: Turno
var _texto_da_rede_ruim: String = ""
var _convite: int = 0

@onready var _sala: Node2D = $Sala
@onready var _estudio: Estudio = $Sala/Estudio
@onready var _jogadores: Jogadores = $Sala/Jogadores
@onready var _objetos: Objetos = $Sala/Objetos
@onready var _desenho_da_camera: DesenhoDaCamera = $Sala/Camera
@onready var _painel: Painel = $Sala/Painel
@onready var _audiencia: DesenhoDaAudiencia = $Sala/Audiencia
@onready var _desenho_do_camarim: DesenhoDoCamarim = $Sala/Camarim
@onready var _oficina: DesenhoDaOficina = $Sala/Oficina
@onready var _menu: Control = $Interface/Menu
@onready var _aceitar: Button = $Interface/Menu/Coluna/Aceitar
@onready var _criar_steam: Button = $Interface/Menu/Coluna/CriarSteam
@onready var _criar: Button = $Interface/Menu/Coluna/Criar
@onready var _endereco: LineEdit = $Interface/Menu/Coluna/Endereco
@onready var _entrar: Button = $Interface/Menu/Coluna/Entrar
@onready var _mensagem: Label = $Interface/Menu/Coluna/Mensagem
@onready var _situacao: Label = $Interface/Situacao
@onready var _aviso: Label = $Interface/Aviso
@onready var _convidar: Button = $Interface/Convidar
@onready var _painel_de_amigos: Control = $Interface/Amigos
@onready var _lista_de_amigos: VBoxContainer = $Interface/Amigos/Rolagem/Lista


func _ready() -> void:
	_rede = SalaDeRede.new(multiplayer)
	_rede.tentando.connect(_mostrar_tentativa)
	_rede.entrou.connect(_comecar_partida)
	_rede.convite_recebido.connect(_mostrar_convite)
	_rede.jogadores_mudaram.connect(_mostrar_jogadores)
	_rede.jogador_saiu.connect(_avisar_saida)
	_rede.mensagem_recebida.connect(_receber)
	_rede.saiu.connect(_mostrar_menu)
	_aceitar.pressed.connect(func() -> void: _rede.entrar_pela_steam(_convite))
	_criar_steam.pressed.connect(_rede.criar_pela_steam)
	_criar.pressed.connect(_rede.criar)
	_entrar.pressed.connect(func() -> void: _rede.entrar(_endereco.text))
	_endereco.text_submitted.connect(_rede.entrar)
	_convidar.pressed.connect(_alternar_amigos)
	_mostrar_menu("")

	var opcoes: Opcoes = Opcoes.ler(OS.get_cmdline_user_args())
	if opcoes.atraso > 0.0 or opcoes.perda > 0.0:
		_rede.simular_rede_ruim(opcoes.atraso, opcoes.perda, randi())
		_texto_da_rede_ruim = "  |  Rede simulada: %d ms, %s%%" % [opcoes.atraso, opcoes.perda]
	if opcoes.anfitriao:
		_rede.criar()
	elif opcoes.entrar:
		_endereco.text = opcoes.endereco
		_rede.entrar(opcoes.endereco)
	else:
		# Sem a Steam aberta o jogo segue por endereço; o botão da Steam explica o motivo.
		_rede.iniciar_steam()


## Sair da sala antes de fechar avisa o outro jogador na hora.
func _exit_tree() -> void:
	_rede.sair()


func _process(delta: float) -> void:
	_rede.atualizar(delta)
	if _partida != null:
		_partida.avancar_tela(delta)
		var fracao: float = Engine.get_physics_interpolation_fraction()
		var tempo: float = _partida.tempo(fracao)
		var posicoes: Dictionary[int, Vector2] = _partida.posicoes_na_tela(fracao)
		var no_quadro: Array[int] = _camera.jogadores_no_quadro(tempo, posicoes, Ajustes.TAMANHO_DO_JOGADOR)
		if _turno.fora_do_ar():
			no_quadro = []
		_estudio.mostrar(_partida.encaixe_ao_alcance())
		var atuando: Array[int] = []
		var folegos: Dictionary[int, float] = {}
		var usos: Dictionary[int, int] = _partida.usos()
		for id: int in posicoes:
			folegos[id] = _turno.folego(id) / Ajustes.FOLEGO_DA_ATUACAO
			if usos.get(id, Mundo.NENHUM) == DadosDoEstudio.USO_PALCO:
				atuando.append(id)
		_jogadores.mostrar(posicoes, _rede.meu_id(), no_quadro, atuando, folegos, delta)
		_objetos.mostrar(_partida.objetos(), posicoes, _partida.objeto_ao_alcance())
		_desenho_da_camera.mostrar(_camera.quadro(tempo), _aviso_do_quadro(no_quadro, atuando), _turno.figurino)
		_desenho_do_camarim.mostrar(_turno, _posso_usar(DadosDoEstudio.CAMARIM))
		_mostrar_oficina(posicoes, usos, delta)
		_painel.mostrar(_turno, tempo, _rede.meu_id())
		_audiencia.mostrar(_turno, _camera.quadro(tempo), delta)


func _physics_process(delta: float) -> void:
	if _partida != null:
		var direcao: Vector2 = _comandos.direcao()
		var na_mao: int = _mundo.objeto_na_mao(_rede.meu_id())
		_arremesso.passo(delta, direcao, _comandos.apertou_pegar_ou_soltar(), _comandos.segurando_pegar(),
				na_mao != Mundo.NENHUM and not _mundo.objetos[na_mao].grande)
		_partida.passo(direcao, _arremesso.pegar_ou_soltar, _comandos.segurando_usar(), _arremesso.arremesso)
		_turno.passo(_partida.tempo(), _mundo, _partida.usos())


func _receber(de: int, mensagem: Array) -> void:
	if _partida != null:
		_partida.receber(de, mensagem)


func _mostrar_tentativa() -> void:
	_mensagem.text = "Conectando..."
	_travar_menu(true)


func _mostrar_convite(nome: String, convite: int) -> void:
	_convite = convite
	_aceitar.text = "Entrar na sala de %s" % nome
	_aceitar.show()


func _alternar_amigos() -> void:
	_painel_de_amigos.visible = not _painel_de_amigos.visible
	for antigo: Node in _lista_de_amigos.get_children():
		antigo.queue_free()
	if not _painel_de_amigos.visible:
		return
	var amigos: Dictionary[int, String] = _rede.amigos()
	if amigos.is_empty():
		var vazio: Label = Label.new()
		vazio.text = "Nenhum amigo online na Steam."
		_lista_de_amigos.add_child(vazio)
	for conta: int in amigos:
		var botao: Button = Button.new()
		botao.text = amigos[conta]
		# Sem foco, para Espaço continuar pegando o item em vez de apertar o botão.
		botao.focus_mode = Control.FOCUS_NONE
		botao.pressed.connect(_convidar_amigo.bind(conta, amigos[conta], botao))
		_lista_de_amigos.add_child(botao)


func _convidar_amigo(conta: int, nome: String, botao: Button) -> void:
	if _rede.convidar(conta):
		botao.text = "%s  (convite enviado)" % nome
	else:
		botao.text = "%s  (a Steam não enviou; tente de novo)" % nome


func _mostrar_menu(mensagem: String) -> void:
	_partida = null
	_mundo = null
	_camera = null
	_turno = null
	_sala.hide()
	_situacao.hide()
	_aviso.hide()
	_convidar.hide()
	_painel_de_amigos.hide()
	_menu.show()
	_mensagem.text = mensagem
	_travar_menu(false)
	_criar_steam.grab_focus()


func _comecar_partida() -> void:
	_mundo = _montar_mundo()
	_mundo.conserto_terminou.connect(_mostrar_conserto)
	_arremesso = Arremesso.new(Ajustes.SEGUNDOS_ATE_MIRAR, Ajustes.SEGUNDOS_DE_MIRA,
			Ajustes.ARREMESSO_MINIMO, Ajustes.ARREMESSO_MAXIMO)
	_partida = Partida.new(_rede.meu_id(), _mundo, _rede.enviar)
	_camera = Camera.new(DadosDoEstudio.MARCAS, Ajustes.QUADRO_DA_CAMERA, DadosDoEstudio.MARCA_INICIAL_DA_CAMERA)
	_turno = Turno.new(_rede.meu_id(), _camera)
	_turno.flagrante.connect(_mostrar_flagrante)
	if _rede.sou_anfitriao():
		_camera.dirigir(randi(), Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
				Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
		_turno.conduzir(randi(), DadosDosProgramas.TODOS, DadosDoEstudio.MARCAS.keys(), Ajustes.BLOCOS_POR_TURNO,
				Ajustes.SEGUNDOS_POR_BLOCO, Ajustes.SEGUNDOS_DE_INTERVALO, Ajustes.TAMANHO_DO_JOGADOR)
		_turno.evento_a_enviar.connect(_partida.enviar_evento)
	else:
		_partida.evento_recebido.connect(_turno.receber)
	_menu.hide()
	_sala.show()
	_situacao.show()
	_aceitar.hide()
	_convidar.visible = _rede.pode_convidar()


func _aviso_do_quadro(no_quadro: Array[int], atuando: Array[int]) -> String:
	var eu: int = _rede.meu_id()
	if eu not in no_quadro:
		return ""
	if _turno.folego(eu) <= 0.0:
		return "ACABOU O FÔLEGO! SAIA!"
	if eu in atuando:
		return "VOCÊ ESTÁ ATUANDO!"
	return "VOCÊ ESTÁ NO QUADRO! SEGURE F" if _posso_usar(DadosDoEstudio.PALCO) else "VOCÊ ESTÁ NO QUADRO!"


func _posso_usar(area: Rect2) -> bool:
	var eu: int = _rede.meu_id()
	return (_mundo.posicoes.has(eu) and area.has_point(_mundo.posicoes[eu])
			and _mundo.objeto_na_mao(eu) == Mundo.NENHUM)


func _mostrar_flagrante(jogador: int) -> void:
	_audiencia.mostrar_flagrante(jogador == _rede.meu_id())


func _mostrar_conserto(jogador: int, certo: bool, passou: bool) -> void:
	if jogador == _rede.meu_id():
		_oficina.mostrar_resultado(certo, passou)


func _mostrar_oficina(posicoes: Dictionary[int, Vector2], usos: Dictionary[int, int], delta: float) -> void:
	var eu: int = _rede.meu_id()
	var progresso: float = _mundo.progresso_do_conserto(eu)
	var outro_conserta: bool = false
	for id: int in usos:
		outro_conserta = outro_conserta or (id != eu and usos[id] == DadosDoEstudio.USO_OFICINA)
	_conserto_do_outro = _conserto_do_outro + delta if outro_conserta else 0.0
	if progresso < 0.0 and outro_conserta:
		progresso = minf(_conserto_do_outro / Ajustes.SEGUNDOS_DO_CONSERTO, Ajustes.ZONA_DO_CONSERTO.y)
	var dica: String = ""
	if posicoes.has(eu) and DadosDoEstudio.OFICINA.has_point(_mundo.posicoes[eu]):
		var na_mao: int = _mundo.objeto_na_mao(eu)
		var quebrado: bool = na_mao != Mundo.NENHUM and _mundo.objetos[na_mao].quebrado
		dica = "Segure F e solte no verde" if quebrado else "Traga um objeto quebrado"
	_oficina.mostrar(progresso, dica, posicoes.get(eu, Vector2.ZERO), _arremesso.mira(), delta)


func _montar_mundo() -> Mundo:
	var area: Rect2 = DadosDoEstudio.CHAO.grow(-Ajustes.TAMANHO_DO_JOGADOR / 2.0)
	var mundo: Mundo = Mundo.new(Ajustes.VELOCIDADE_DO_JOGADOR, Ajustes.ALCANCE, area,
			DadosDoEstudio.PONTOS_DE_ENTRADA)
	mundo.fator_com_objeto_grande = Ajustes.VELOCIDADE_COM_OBJETO_GRANDE
	mundo.encaixes = DadosDoEstudio.MARCAS
	mundo.areas_de_uso = DadosDoEstudio.AREAS_DE_USO
	mundo.areas_de_conserto = [DadosDoEstudio.USO_OFICINA]
	mundo.segundos_do_conserto = Ajustes.SEGUNDOS_DO_CONSERTO
	mundo.zona_do_conserto = Ajustes.ZONA_DO_CONSERTO
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = Ajustes.VELOCIDADE_DO_ARREMESSO
	mundo.raio_de_captura = Ajustes.RAIO_DE_CAPTURA
	mundo.chance_de_quebrar = Ajustes.CHANCE_DE_QUEBRAR
	mundo.sorteio.seed = randi()
	mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
	for id: int in DadosDosObjetos.TODOS:
		mundo.adicionar_objeto(id, DadosDoEstudio.LUGAR_DOS_OBJETOS[id], DadosDosObjetos.TODOS[id]["grande"])
	return mundo


func _mostrar_jogadores(ids: Array[int]) -> void:
	_partida.atualizar_jogadores(ids)
	_turno.atualizar_jogadores(ids)
	var cheia: bool = ids.size() == SalaDeRede.MAXIMO_DE_JOGADORES
	_convidar.visible = _rede.pode_convidar() and not cheia
	if cheia:
		_aviso.hide()
		_painel_de_amigos.hide()
	_situacao.text = "%s  |  Jogadores conectados: %d de %d" % [
		"Você é o anfitrião" if _rede.sou_anfitriao() else "Você é o convidado",
		ids.size(), SalaDeRede.MAXIMO_DE_JOGADORES,
	] + _texto_da_rede_ruim


func _avisar_saida(_id: int) -> void:
	_aviso.text = "O outro jogador saiu ou a conexão dele caiu. A sala continua aberta."
	_aviso.show()


func _travar_menu(travado: bool) -> void:
	_aceitar.disabled = travado
	_criar_steam.disabled = travado
	_criar.disabled = travado
	_entrar.disabled = travado
	_endereco.editable = not travado
