extends Node
## Cena que abre o jogo: menu para criar ou entrar, e a sala depois de conectar.

const SalaDeRede: GDScript = preload("res://base/rede/sala_de_rede.gd")
const Opcoes: GDScript = preload("res://base/rede/opcoes.gd")
const Partida: GDScript = preload("res://base/rede/partida.gd")
const PartidaLocal: GDScript = preload("res://base/rede/partida_local.gd")
const Desenho: GDScript = preload("res://visual/desenho.gd")
const Passagem: GDScript = preload("res://base/sim/passagem.gd")
const Maquinas: GDScript = preload("res://visual/maquinas.gd")
const Passageiros: GDScript = preload("res://visual/passageiros.gd")
const Caranguejo: GDScript = preload("res://tv/caranguejo.gd")
const Quebra: GDScript = preload("res://tv/quebra.gd")
const CARANGUEJO_DA_PRAIA: String = "res://arte/mapas/sprites/praia/caranguejo.png"
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const Arremesso: GDScript = preload("res://base/comandos/arremesso.gd")
const Aparelho: GDScript = preload("res://base/comandos/aparelho.gd")
const MesmoPc: GDScript = preload("res://base/comandos/mesmo_pc.gd")
const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const Audiencia: GDScript = preload("res://tv/audiencia.gd")
const Camera: GDScript = preload("res://tv/camera.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Pedidos: GDScript = preload("res://tv/pedidos.gd")
const Chefao: GDScript = preload("res://dados/chefao.gd")
const Cidade: GDScript = preload("res://tv/cidade.gd")
const Progresso: GDScript = preload("res://tv/progresso.gd")
const Registro: GDScript = preload("res://tv/registro.gd")
const Dicas: GDScript = preload("res://tv/dicas.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const DadosDoEstudio: GDScript = preload("res://dados/estudio.gd")
const DadosDosObjetos: GDScript = preload("res://dados/objetos.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Layout: GDScript = preload("res://dados/layout.gd")
const DadosDaProducao: GDScript = preload("res://dados/producao.gd")
const Producao: GDScript = preload("res://base/sim/producao.gd")
const DesenhoDaProducao: GDScript = preload("res://visual/producao.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Moveis: GDScript = preload("res://dados/moveis.gd")
const DadosDasDicas: GDScript = preload("res://dados/dicas.gd")
const Cores: GDScript = preload("res://dados/jogadores.gd")
const Cartaz: GDScript = preload("res://visual/cartaz.gd")
const Apresentador: GDScript = preload("res://visual/apresentador.gd")
const EstudioDeTv: GDScript = preload("res://visual/estudio_de_tv.gd")
const Mapa: GDScript = preload("res://visual/mapa.gd")
const DesenhoDaAudiencia: GDScript = preload("res://visual/audiencia.gd")
const DesenhoDoCamarim: GDScript = preload("res://visual/camarim.gd")
const DesenhoDaOficina: GDScript = preload("res://visual/oficina.gd")
const Jogadores: GDScript = preload("res://visual/jogadores.gd")
const Objetos: GDScript = preload("res://visual/objetos.gd")
const Painel: GDScript = preload("res://visual/painel.gd")
const DesenhoDasDicas: GDScript = preload("res://visual/dicas.gd")
const Sinais: GDScript = preload("res://visual/sinais.gd")
const DesenhoDaCidade: GDScript = preload("res://visual/cidade.gd")
const Escuta: GDScript = preload("res://visual/escuta.gd")
const Sons: GDScript = preload("res://visual/sons.gd")
const TelaDeOpcoes: GDScript = preload("res://visual/opcoes.gd")
const BotaoDeOpcoes: GDScript = preload("res://visual/botao_de_opcoes.gd")
const DesenhoDaInclinacao: GDScript = preload("res://visual/inclinacao.gd")
const DesenhoDoTransito: GDScript = preload("res://visual/transito.gd")
const DesenhoDosPortais: GDScript = preload("res://visual/portais.gd")
const DesenhoDosLancadores: GDScript = preload("res://visual/lancadores.gd")
const DesenhoDoEscuro: GDScript = preload("res://visual/escuro.gd")
const DesenhoDoFogo: GDScript = preload("res://visual/fogo.gd")
## Do canto do estúdio até um pouco abaixo do palco, para a câmera também ficar na luz.
const ABAIXO_DO_PALCO_NA_LUZ: float = 24.0
const Portais: GDScript = preload("res://base/sim/portais.gd")
const Inclinacao: GDScript = preload("res://base/sim/inclinacao.gd")
## Quem ainda aperta para sair do resultado não entra sem querer na mesma fase.
const ESPERA_NA_CIDADE: float = 0.6
## O jogo só é ampliado por números inteiros. A janela começa com a maior escala que cabe, até esta.
const MAIOR_ESCALA_DA_JANELA: int = 2
## Espaço para a barra de título.
const FOLGA_DA_JANELA: Vector2i = Vector2i(0, 60)
const TAMANHO_DA_LETRA_DOS_AMIGOS: int = 12
## Na cidade, o botão de opções é transparente: quem o desenha é cidade.gd.
const INTERFACE_NA_CIDADE: Dictionary[String, Vector2] = {
	"AbrirOpcoes": Vector2(844, 8),
	"Convidar": Vector2(664, 8),
	"Amigos": Vector2(664, 38),
	"Situacao": Vector2(10, 517),
}
## O que a câmera encontra de errado ao chegar a uma marca.
const ERROS_NA_MARCA: Array[int] = [Audiencia.Situacao.MARCA_VAZIA, Audiencia.Situacao.OBJETO_ERRADO,
		Audiencia.Situacao.OBJETO_QUEBRADO, Audiencia.Situacao.OBJETO_GASTO, Audiencia.Situacao.FIGURINO_ERRADO,
		Audiencia.Situacao.PEDIDO_ABERTO, Audiencia.Situacao.OBJETO_SUJO]

## Os testes automáticos desligam, para não abrir a Steam.
const ACIMA_DA_MESA: Vector2 = Vector2(0, -50)
## A que distância de uma máquina vazia quem traz um ingrediente vê o que ela pede.
const EMBAIXO_DA_MAQUINA: Vector2 = Vector2(0, 32)
const PERTO_DA_MAQUINA: float = 110.0
const ACIMA_DO_TEXTO: Vector2 = Vector2(0, -12)
var com_steam: bool = true
## Os testes automáticos trocam por outro, para não mexer no de quem joga.
var _progresso: Progresso = Progresso.new()
var _registro: Registro = Registro.new()
var _rede: SalaDeRede
var _comandos: Comandos = Comandos.new()
## Existe só enquanto o jogador está em uma sala.
var _partida: Partida
## Um por jogador desta tela.
var _arremessos: Dictionary[int, Arremesso] = {}
## Existe só quando várias pessoas jogam neste PC.
var _mesmo_pc: MesmoPc
## Há quanto tempo cada um dos outros conserta, para mostrar a barra.
var _consertos_dos_outros: Dictionary[int, float] = {}
var _mundo: Mundo
## O da fase escolhida.
var _predio: DadosDoEstudio
var _camera: Camera
var _turno: Turno
## A van. No convidado, só copia o que o anfitrião envia.
var _cidade: Cidade
## Quanto falta para a van poder entrar em uma fase.
var _falta_para_entrar: float = 0.0
## Jogador -> para que lado o direcional dele estava: -1, 0 ou 1.
var _lados: Dictionary[int, int] = {}
## O programa ainda não entrou no ar. Ao entrar, toca o som do começo.
var _espera_o_ar: bool = true
## Existe só durante uma partida na fase das dicas.
var _dicas: Dicas
var _texto_da_rede_ruim: String = ""
## A fase de --fase=: a equipe entra nela direto, e volta a ela depois do resultado, sem a cidade.
var _fase_direta: int = 0
## No chefão, o último estado de cada pedido que esta tela soube: marca -> Pedidos.Estado.
var _quebra_anterior: int = Quebra.Estado.FUNCIONANDO
var _estados_dos_pedidos: Dictionary[int, int] = {}
var _convite: int = 0
var _quem_saiu: String = ""
var _quantos_antes: int = 0
# Como estava no quadro anterior, para saber quando tocar cada som.
var _bloco_anterior: int = 0
var _marca_anterior: int = 0
var _situacao_anterior: int = 0
var _falta_anterior: int = 0
var _figurino_anterior: int = 0
var _fase_anterior: int = 0
var _escuta: Escuta
## Onde os botões e a linha de situação ficam no mapa de 2 estúdios.
var _lugares_da_interface: Dictionary[Control, Vector2] = {}

@onready var _sala: Node2D = $Sala
@onready var _desenho_da_cidade: DesenhoDaCidade = $Cidade
@onready var _mapa: Mapa = $Sala/Mapa
@onready var _jogadores: Jogadores = $Sala/Jogadores
@onready var _objetos: Objetos = $Sala/Objetos
@onready var _producao: DesenhoDaProducao = $Sala/Producao
@onready var _caranguejo: Node2D = $Sala/Caranguejo
@onready var _nevasca: Node2D = $Sala/Nevasca
var _inclinacao: Node2D = DesenhoDaInclinacao.new()
var _transito: Node2D = DesenhoDoTransito.new()
var _portais: Node2D = DesenhoDosPortais.new()
var _lancadores: Node2D = DesenhoDosLancadores.new()
var _escuro: ColorRect = DesenhoDoEscuro.new()
var _fogo: Node2D = DesenhoDoFogo.new()
@onready var _maquinas: Maquinas = $Sala/Maquinas
@onready var _passageiros: Passageiros = $Sala/Passageiros
@onready var _apresentador: Apresentador = $Sala/Apresentador
@onready var _painel: Painel = $Sala/Painel
@onready var _desenho_das_dicas: DesenhoDasDicas = $Sala/Dicas
@onready var _audiencia: DesenhoDaAudiencia = $Sala/Audiencia
@onready var _desenho_do_camarim: DesenhoDoCamarim = $Sala/Camarim
@onready var _oficina: DesenhoDaOficina = $Sala/Oficina
@onready var _cartaz: Cartaz = $Sala/Cartaz
@onready var _sinais: Sinais = $Sala/Sinais
@onready var _sons: Sons = $Sala/Sons
@onready var _menu: Control = $Interface/Menu
@onready var _fundo: Node2D = $Interface/Fundo
@onready var _mapa_do_fundo: Mapa = $Interface/Fundo/Mapa
@onready var _pagina_inicial: Control = $Interface/Menu/Cartao/Coluna/Inicio
@onready var _aceitar: Button = $Interface/Menu/Cartao/Coluna/Inicio/Aceitar
@onready var _criar_steam: Button = $Interface/Menu/Cartao/Coluna/Inicio/CriarSteam
@onready var _sozinho: Button = $Interface/Menu/Cartao/Coluna/Inicio/Sozinho
@onready var _no_mesmo_pc: Button = $Interface/Menu/Cartao/Coluna/Inicio/MesmoPc
@onready var _por_endereco: Button = $Interface/Menu/Cartao/Coluna/Inicio/PorEndereco
@onready var _opcoes_no_menu: Button = $Interface/Menu/Cartao/Coluna/Inicio/Opcoes
@onready var _fechar_o_jogo: Button = $Interface/Menu/Cartao/Coluna/Inicio/Sair
@onready var _pagina_de_endereco: Control = $Interface/Menu/Cartao/Coluna/PorEndereco
@onready var _criar: Button = $Interface/Menu/Cartao/Coluna/PorEndereco/Criar
@onready var _endereco: LineEdit = $Interface/Menu/Cartao/Coluna/PorEndereco/Endereco
@onready var _entrar: Button = $Interface/Menu/Cartao/Coluna/PorEndereco/Entrar
@onready var _voltar: Button = $Interface/Menu/Cartao/Coluna/PorEndereco/Voltar
@onready var _mensagem: Label = $Interface/Menu/Cartao/Coluna/Mensagem
@onready var _opcoes: TelaDeOpcoes = $Interface/Opcoes
@onready var _abrir_opcoes: BotaoDeOpcoes = $Interface/AbrirOpcoes
@onready var _situacao: Label = $Interface/Situacao
@onready var _convidar: Button = $Interface/Convidar
@onready var _painel_de_amigos: Control = $Interface/Amigos
@onready var _lista_de_amigos: VBoxContainer = $Interface/Amigos/Coluna/Rolagem/Lista


func _ready() -> void:
	# As setas do convés ficam no chão: logo acima do mapa, embaixo de quem anda.
	_sala.add_child(_inclinacao)
	_sala.add_child(_transito)
	_sala.move_child(_inclinacao, _mapa.get_index() + 1)
	_sala.move_child(_transito, _inclinacao.get_index() + 1)
	_sala.add_child(_portais)
	_sala.move_child(_portais, _transito.get_index() + 1)
	_sala.add_child(_lancadores)
	_sala.move_child(_lancadores, _portais.get_index() + 1)
	_sala.add_child(_fogo)
	_sala.move_child(_fogo, _lancadores.get_index() + 1)
	# O escuro fica por cima de tudo o que está na sala.
	_sala.add_child(_escuro)
	var opcoes: Opcoes = Opcoes.ler(OS.get_cmdline_user_args())
	# Com duas janelas de teste no mesmo PC, a tela cheia de uma esconderia a outra.
	_ajustar_janela(_opcoes.quer_tela_cheia() and not opcoes.anfitriao and not opcoes.entrar)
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
	_sozinho.pressed.connect(_rede.jogar_sozinho)
	_no_mesmo_pc.pressed.connect(_rede.jogar_no_mesmo_pc)
	_criar.pressed.connect(_rede.criar)
	_entrar.pressed.connect(func() -> void: _rede.entrar(_endereco.text))
	_endereco.text_submitted.connect(_rede.entrar)
	_convidar.pressed.connect(_alternar_amigos)
	_por_endereco.pressed.connect(_mostrar_pagina.bind(true))
	_voltar.pressed.connect(_mostrar_pagina.bind(false))
	_opcoes_no_menu.pressed.connect(_mostrar_opcoes)
	_abrir_opcoes.pressed.connect(_mostrar_opcoes)
	_fechar_o_jogo.pressed.connect(func() -> void: get_tree().quit())
	_opcoes.fechou.connect(_ao_fechar_opcoes)
	_opcoes.quer_sair_da_sala.connect(_sair_da_sala)
	for botao: Node in $Interface.find_children("*", "Button", true, false):
		(botao as Button).pressed.connect(_sons.tocar.bind(&"botao"))
	_desenho_da_cidade.fase_abriu.connect(_sons.tocar.bind(&"comeco"))
	Input.joy_connection_changed.connect(_ao_mudar_controles)
	_nomear_botoes()
	_painel.progresso = _progresso
	_cartaz.progresso = _progresso
	_progresso.tudo_aberto = _opcoes.todas_as_fases()
	_montar_fundo()
	_mostrar_menu("")

	if Fases.todas.has(opcoes.fase):
		_fase_direta = opcoes.fase
	if opcoes.atraso > 0.0 or opcoes.perda > 0.0:
		_rede.simular_rede_ruim(opcoes.atraso, opcoes.perda, randi())
		_texto_da_rede_ruim = "  |  Rede simulada: %d ms, %s%%" % [opcoes.atraso, opcoes.perda]
	if opcoes.sozinho:
		_rede.jogar_sozinho()
	elif opcoes.anfitriao:
		_rede.criar()
	elif opcoes.entrar:
		_endereco.text = opcoes.endereco
		_rede.entrar(opcoes.endereco)
	elif com_steam:
		# Sem a Steam aberta o jogo segue por endereço; o botão da Steam explica o motivo.
		_rede.iniciar_steam()


func _ajustar_janela(tela_cheia: bool) -> void:
	var janela: Window = get_window()
	if janela.mode != Window.MODE_WINDOWED:
		return
	var tela: Rect2i = DisplayServer.screen_get_usable_rect(janela.current_screen)
	var cabem: Vector2i = (tela.size - FOLGA_DA_JANELA) / janela.content_scale_size
	janela.size = janela.content_scale_size * clampi(mini(cabem.x, cabem.y), 1, MAIOR_ESCALA_DA_JANELA)
	janela.move_to_center()
	if tela_cheia:
		janela.mode = Window.MODE_FULLSCREEN


func _input(evento: InputEvent) -> void:
	if Comandos.observar(evento):
		_nomear_botoes()
	if _mesmo_pc != null and not _opcoes.visible:
		var numero: int = Aparelho.que_apertou_pegar(evento)
		if numero != Aparelho.NENHUM:
			_mesmo_pc.apertou_pegar(numero, _turno.fase != Turno.Fase.NO_AR)


## Sem nenhum controle ligado, as dicas voltam a ser do teclado.
func _ao_mudar_controles(controle: int, ligado: bool) -> void:
	if _mesmo_pc != null:
		_mesmo_pc.controle_mudou(controle, ligado, _turno.fase == Turno.Fase.NO_AR)
	if Input.get_connected_joypads().is_empty():
		Comandos.voltar_ao_teclado()
		_nomear_botoes()


func _nomear_botoes() -> void:
	_abrir_opcoes.tecla = Comandos.nome(&"opcoes")
	_convidar.text = "%s: CONVIDAR AMIGO" % Comandos.nome(&"convidar").to_upper()


func _unhandled_key_input(evento: InputEvent) -> void:
	if evento.is_pressed() and not evento.is_echo() and evento.keycode == KEY_F11:
		_opcoes.alternar_tela_cheia()


## Atrás do menu, os dois estúdios como em uma partida.
func _montar_fundo() -> void:
	for id: int in Fases.programas(Fases.PRIMEIRA):
		var estudio: EstudioDeTv = _mapa_do_fundo.estudios[Fases.estudio_de(Fases.PRIMEIRA, id)]
		estudio.programa = id
		estudio.cenario = 1.0
		estudio.estado = EstudioDeTv.Estado.AO_VIVO if estudio.numero == 1 else EstudioDeTv.Estado.MONTANDO


func _mostrar_opcoes() -> void:
	_menu.hide()
	_opcoes.abrir(_partida != null, _rede.sem_rede())


func _ao_fechar_opcoes() -> void:
	_progresso.tudo_aberto = _opcoes.todas_as_fases()
	if _partida != null and _rede.sou_anfitriao() and (_turno.na_cidade or not _progresso.aberta(_turno.escolha)):
		_ir_a_cidade()
	if _mesmo_pc != null:
		# O botão que fechou a tela não vale também na partida.
		_mesmo_pc.esperar_soltar()
	if _partida == null:
		_menu.show()
		_opcoes_no_menu.grab_focus()


func _sair_da_sala() -> void:
	_rede.sair()
	_mostrar_menu("")


func _mostrar_pagina(de_endereco: bool) -> void:
	_pagina_inicial.visible = not de_endereco
	_pagina_de_endereco.visible = de_endereco
	if de_endereco:
		_criar.grab_focus()
	else:
		_criar_steam.grab_focus()


## Sair da sala antes de fechar avisa o outro jogador na hora.
func _exit_tree() -> void:
	_rede.sair()


func _process(delta: float) -> void:
	_rede.atualizar(delta)
	_atender_botoes_de_tela()
	if _partida != null:
		_partida.avancar_tela(delta)
		if _turno.na_cidade:
			_mostrar_cidade(delta)
			return
		var fracao: float = 1.0 if _pausada() else Engine.get_physics_interpolation_fraction()
		var tempo: float = _partida.tempo(fracao)
		var posicoes: Dictionary[int, Vector2] = _partida.posicoes_na_tela(fracao)
		var no_quadro: Array[int] = _camera.jogadores_no_quadro(tempo, posicoes, Ajustes.CORPO_DO_JOGADOR)
		if _turno.bloco == 0 or _turno.fora_do_ar() or _turno.falta_para_o_ar(tempo) > 0.0:
			no_quadro = []
		_mapa.mostrar_passagens(_turno.passagens, tempo)
		var giro: float = _turno.disco().giro(tempo) if _turno.disco() != null else 0.0
		_objetos.na_tela = func(lugar: Vector2) -> Vector2: return _turno.disco().na_tela(lugar, giro) if giro > 0.0 else lugar
		for id: int in posicoes:
			posicoes[id] = _objetos.na_tela.call(posicoes[id])
		_mostrar_estudios(tempo, delta)
		var atuando: Array[int] = []
		var folegos: Dictionary[int, float] = {}
		var usos: Dictionary[int, int] = _partida.usos()
		for id: int in posicoes:
			folegos[id] = _turno.folego(id) / Ajustes.FOLEGO_DA_ATUACAO
			if usos.get(id, Mundo.NENHUM) in DadosDoEstudio.USOS_DO_PALCO.values():
				atuando.append(id)
		var carregando: Array[int] = []
		for objeto: Mundo.Objeto in _partida.objetos().values():
			if objeto.dono != Mundo.NENHUM:
				carregando.append(objeto.dono)
		var vagas: Dictionary[int, int] = {}
		for id: int in posicoes:
			vagas[id] = _turno.vaga_de(id)
		var a_vista: Dictionary[int, Vector2] = posicoes.duplicate()
		var viajando: Array[Array] = []
		for id: int in posicoes:
			if _mundo.viajando(id) and _predio.desafio.has("trem"):
				a_vista.erase(id)
				viajando.append([posicoes[id], vagas[id]])
		_passageiros.mostrar(viajando, _turno.passagens[0].muda_em - tempo if not viajando.is_empty() else 0.0)
		_jogadores.olhares = _mundo.olhares
		_jogadores.mostrar(a_vista, vagas, _rede.meu_id(), no_quadro, atuando, carregando, usos, folegos, delta,
				_mesmo_pc != null)
		var ao_alcance: Array[int] = []
		for id: int in _jogadores_daqui():
			if _mundo.posto_ao_alcance(id) == Mundo.NENHUM:
				ao_alcance.append(_partida.objeto_ao_alcance(id))
		var em_cima: Dictionary[int, int] = {}
		for encaixe: int in _mundo.suportes:
			var objeto: int = _mundo.objeto_no_encaixe(encaixe)
			var movel: int = _mundo.objeto_no_encaixe(_mundo.suportes[encaixe])
			if objeto != Mundo.NENHUM and movel != Mundo.NENHUM:
				em_cima[objeto] = movel
		var quem_carrega: Dictionary[int, Vector2] = a_vista.duplicate()
		_caranguejo.visible = _turno.caranguejo != null
		if _caranguejo.visible:
			var sprite: String = _turno.caranguejo.sprite()
			if sprite == "":
				sprite = CARANGUEJO_DA_PRAIA
			if _caranguejo.desenho.resource_path != sprite:
				_caranguejo.desenho = load(sprite)
			_caranguejo.position = _turno.caranguejo.posicao(tempo).round()
			quem_carrega[Caranguejo.BICHO] = _caranguejo.position
		_objetos.apoios = _predio.apoios
		_objetos.lavagens.clear()
		for id: int in _mundo.objetos:
			if _mundo.progresso_da_lavagem(id) >= 0.0:
				_objetos.lavagens[id] = _mundo.progresso_da_lavagem(id)
		_objetos.onde_soltar = _onde_soltariam()
		_objetos.mostrar(_partida.objetos(), quem_carrega, ao_alcance, em_cima, delta)
		_mostrar_producao(delta)
		_mapa.mostrar_vagas(_partida.objetos())
		_desenho_do_camarim.mostrar(_turno, _tecla_de_usar(_quem_pode_usar(_predio.camarim)))
		_mostrar_oficina(posicoes, usos, delta)
		_mostrar_maquinas(tempo, delta)
		_mostrar_nevasca(tempo, posicoes)
		var conves: Array = _turno.passagens.filter(func(passagem: Passagem) -> bool: return passagem is Inclinacao)
		_inclinacao.mostrar(conves[0] if not conves.is_empty() else null, tempo)
		_transito.mostrar(_turno.transito, tempo, _mundo.tontos())
		var portais: Array = _turno.passagens.filter(func(passagem: Passagem) -> bool: return passagem is Portais)
		_portais.mostrar(portais[0] if not portais.is_empty() else null, tempo)
		_lancadores.mostrar(_mundo.lancadores, _mundo.tontos())
		_mostrar_escuro(posicoes)
		_mostrar_fogo(posicoes, tempo)
		_painel.mostrar(_turno, tempo, _rede.meu_id(), _rede.sou_anfitriao(), _marcas_prontas(),
				_marcas_com_movel(), delta)
		_mostrar_dicas(posicoes, 0.0 if _pausada() else delta)
		_audiencia.mostrar(_turno, _camera.quadro(tempo), _aviso_do_quadro(no_quadro, atuando), delta)
		_cartaz.mostrar(_turno, _rede.meu_id(), _rede.sou_anfitriao(), _quem_saiu, _convidar.visible)
		_sinais.mostrar(_partida.objetos(), posicoes, delta)
		_tocar_sons(tempo)


## Só até este PC terminar a primeira partida com elas.
func _mostrar_dicas(posicoes: Dictionary[int, Vector2], delta: float) -> void:
	if _turno.fase != Turno.Fase.NO_AR:
		if _dicas != null and _turno.fase == Turno.Fase.RESULTADO and _opcoes.quer_dicas():
			_opcoes.ligar_dicas(false)
		_dicas = null
	elif _dicas == null and _turno.escolha == DadosDasDicas.FASE:
		_dicas = Dicas.new(Ajustes.SEGUNDOS_A_SEGUIR)
	var dica: int = Dicas.NENHUMA
	# O convidado sabe que a partida começou um pouco antes de saber qual é o bloco.
	if _dicas != null and _turno.bloco > 0 and _opcoes.quer_dicas() and not _turno.fora_do_ar():
		dica = _dicas.passo(delta, _situacao_das_dicas(posicoes))
	_desenho_das_dicas.mostrar(dica, _mesmo_pc != null, delta,
			_predio.oficina if dica == DadosDasDicas.Dica.MONTE else Rect2())


func _situacao_das_dicas(posicoes: Dictionary[int, Vector2]) -> Dicas.Situacao:
	var agora: Dicas.Situacao = Dicas.Situacao.new()
	agora.sou_diretor = _turno.diretor == _rede.meu_id()
	agora.roteiro_de_todos = _rede.sem_rede()
	agora.figurino = _turno.figurino
	agora.falta_o_corte = _turno.corte != Turno.Corte.FEITO
	agora.falta_do_bloco = _turno.fim - _partida.tempo()
	agora.tem_proximo = _turno.proximo_programa != Turno.NENHUM
	var daqui: Array[int] = _jogadores_daqui()
	for id: int in daqui:
		if _turno.falta_para_o_ar(_partida.tempo()) > 0.0:
			break
		if posicoes.has(id) and _predio.palcos[_turno.estudio_ao_vivo()].has_point(posicoes[id]):
			agora.no_palco = true
	var objetos: Dictionary[int, Mundo.Objeto] = _partida.objetos()
	agora.falta_produzir = true
	agora.em_pecas = 1
	for id: int in objetos:
		if not objetos[id].guardado:
			if _mundo.tipo(id) == DadosDasDicas.O_QUE_SE_PRODUZ:
				agora.falta_produzir = false
			elif _mundo.tipo(id) == DadosDasDicas.O_QUE_SE_MONTA:
				agora.em_pecas = 0
		if objetos[id].dono in daqui:
			agora.carregando = true
			agora.leva_peca = (DadosDaProducao.e_item(id)
					or _mundo.receitas.values().any(func(pecas: Array) -> bool: return id in pecas))
		elif objetos[id].dono == Mundo.NENHUM and _mundo.encaixes.values().has(objetos[id].posicao):
			agora.nas_marcas += 1
	return agora


## Voltar, abrir as opções e convidar, sem precisar do mouse.
func _atender_botoes_de_tela() -> void:
	var opcoes: bool = _comandos.apertou_opcoes()
	var voltar: bool = _comandos.apertou_voltar()
	if _opcoes.visible:
		if opcoes or voltar:
			_opcoes.fechar()
	elif _partida == null:
		if (opcoes or voltar) and _pagina_de_endereco.visible and not _voltar.disabled:
			_mostrar_pagina(false)
	elif _escolhendo_amigo():
		if opcoes or voltar or _comandos.apertou_convidar():
			_painel_de_amigos.hide()
	elif opcoes:
		_mostrar_opcoes()
	elif _comandos.apertou_convidar() and _convidar.visible:
		_escolher_amigo()


## Enquanto isso, os comandos são da lista, e o personagem fica parado.
func _escolhendo_amigo() -> bool:
	var foco: Control = get_viewport().gui_get_focus_owner()
	return _painel_de_amigos.visible and foco != null and _lista_de_amigos.is_ancestor_of(foco)


func _escolher_amigo() -> void:
	# Abre de novo, para mostrar quem ficou online depois.
	_painel_de_amigos.hide()
	_alternar_amigos()
	for amigo: Node in _lista_de_amigos.get_children():
		if amigo is Button and not amigo.is_queued_for_deletion():
			(amigo as Button).grab_focus()
			return


## Só sem rede: com pessoas em outros PCs, as opções não param a partida.
func _pausada() -> bool:
	if _mesmo_pc != null and not _mesmo_pc.desligados.is_empty():
		return true
	return _rede.sem_rede() and _opcoes.visible


## Os que jogam nesta tela.
func _jogadores_daqui() -> Array[int]:
	if _mesmo_pc != null:
		return _mesmo_pc.jogadores()
	return [_rede.meu_id()]


## Como a dica chama o botão de usar deste jogador. Vazio se não há jogador.
func _tecla_de_usar(jogador: int) -> String:
	if jogador == Mundo.NENHUM:
		return ""
	return _mesmo_pc.aparelhos[jogador].nome_de_usar() if _mesmo_pc != null else Comandos.nome(&"usar")


func _physics_process(delta: float) -> void:
	if _partida != null and not _pausada():
		if _turno.na_cidade:
			_passo_na_cidade(delta)
			return
		if _mesmo_pc != null:
			_passo_no_mesmo_pc(delta)
			return
		# Com as opções ou os amigos na tela a partida continua, mas as teclas são dessa tela.
		var jogando: bool = not _opcoes.visible and not _escolhendo_amigo()
		var direcao: Vector2 = _comandos.direcao() if jogando else Vector2.ZERO
		var arremesso: Arremesso = _arremessos[_rede.meu_id()]
		arremesso.passo(delta, direcao, jogando and _comandos.apertou_pegar_ou_soltar(),
				jogando and _comandos.segurando_pegar(), _leva_pequeno(_rede.meu_id()))
		_avisar_recusa(_rede.meu_id(), arremesso.pegar_ou_soltar)
		_partida.passo(direcao, arremesso.pegar_ou_soltar, jogando and _comandos.segurando_usar(), arremesso.arremesso)
		_escolher_roupa(_rede.meu_id(), direcao)
		if jogando and _comandos.apertou_sinalizar() and _mundo.posicoes.has(_rede.meu_id()):
			_turno.sinalizar(_mundo.alvo_do_sinal(_rede.meu_id()))
		if jogando and _comandos.apertou_confirmar():
			_turno.confirmar()
		if jogando and _comandos.apertou_cidade() and _rede.sou_anfitriao():
			_ir_a_cidade()
		_passo_do_turno()


func _passo_do_turno() -> void:
	_turno.passo(_partida.tempo(), _mundo, _partida.usos())
	if _rede.sou_anfitriao():
		_registro.passo(_partida.tempo(), Partida.PASSO, _mundo, _partida.usos())


## Diz por que o objeto não encaixou, a quem acabou de tentar.
func _avisar_recusa(jogador: int, tentou: bool) -> void:
	if not tentou or not _mundo.posicoes.has(jogador):
		return
	if _mundo.posto_ao_alcance(jogador) != Mundo.NENHUM:
		return
	if _mundo.posto_que_recusa(jogador) != Mundo.NENHUM:
		_objetos.avisar("Não serve aqui!", _mundo.posicoes[jogador])
		_sons.tocar(&"conserto_errado")
		return
	var recusa: Mundo.Recusa = _mundo.recusa(jogador)
	if recusa == Mundo.Recusa.NENHUMA:
		return
	if recusa == Mundo.Recusa.ERRADO:
		_dizer_que_nao_encaixa(jogador)
		return
	_objetos.avisar(_predio.desafio["avisos"]["movel"] if recusa == Mundo.Recusa.NA_PASSAGEM else "O móvel vem antes!", _mundo.posicoes[jogador])
	_sons.tocar(&"conserto_errado")


## Os estúdios trocaram de lugar, e as marcas foram com eles.
func _ao_virar_o_palco() -> void:
	_mudar_predio(_turno.escolha, _turno.virado)
	_por_paredes(_mundo)
	_mundo.encaixes = Fases.encaixes(_turno.escolha, _turno.virado)


func _ao_mudar_passagem(passagem: Passagem) -> void:
	var sons: Dictionary = _predio.desafio["sons"]
	var estado: String = { Passagem.Estado.ABERTA: "aberta", Passagem.Estado.AVISANDO: "avisando",
			Passagem.Estado.FECHADA: "fechada" }[passagem.estado]
	# Duas que mudam juntas tocam uma vez só.
	var qual: int = _turno.passagens.find(passagem)
	var repetida: bool = _turno.passagens.slice(0, qual).any(func(outra: Passagem) -> bool:
			return outra.estado == passagem.estado and outra.muda_em == passagem.muda_em)
	if _turno.bloco > 0 and sons.has(estado) and not repetida:
		_sons.tocar(sons[estado])


func _mostrar_fogo(posicoes: Dictionary[int, Vector2], tempo: float) -> void:
	if _mundo.fogo == null:
		_fogo.mostrar(null, {} as Dictionary[int, Vector2], [] as Array[Array], tempo)
		return
	var lugares: Dictionary[int, Vector2] = {}
	for id: int in _mundo.fogo.em_chamas:
		if _mundo.objetos.has(id):
			lugares[id] = _mundo.objetos[id].posicao
	var apagando: Array[Array] = []
	for id: int in _mundo.apagando():
		if posicoes.has(id):
			apagando.append([posicoes[id], _mundo.olhares.get(id, Vector2.DOWN)])
	_fogo.mostrar(_mundo.fogo, lugares, apagando, tempo)


func _mostrar_escuro(posicoes: Dictionary[int, Vector2]) -> void:
	if not _predio.escuro:
		_escuro.mostrar(false, [] as Array[Rect2], [] as Array[Vector3])
		return
	var claros: Array[Rect2] = []
	for numero: int in _predio.estudios:
		var canto: Vector2 = _predio.estudios[numero]
		claros.append(Rect2(canto, _predio.palcos[numero].end + Vector2(0, ABAIXO_DO_PALCO_NA_LUZ) - canto))
	claros.append(_painel.area())
	var luzes: Array[Vector3] = _predio.lampadas.duplicate()
	var lanterna: int = _predio.lanterna
	if _mundo.objetos.has(lanterna) and not _mundo.objetos[lanterna].guardado:
		var dono: int = _mundo.objetos[lanterna].dono
		if posicoes.has(dono):
			luzes.append(Vector3(posicoes[dono].x, posicoes[dono].y - 16.0, _predio.raio_da_lanterna))
		else:
			var lugar: Vector2 = _mundo.objetos[lanterna].posicao
			luzes.append(Vector3(lugar.x, lugar.y, _predio.raio_da_lanterna_no_chao))
	for id: int in posicoes:
		luzes.append(Vector3(posicoes[id].x, posicoes[id].y - 16.0, _predio.raio_de_gente))
	_escuro.mostrar(true, claros, luzes)


## Só no anfitrião: o mundo dele decide o fogo, e o turno conta aos outros.
func _ao_mudar_o_fogo() -> void:
	if _rede.sou_anfitriao() and _mundo.fogo != null:
		_turno.avisar_fogo(PackedInt32Array(_mundo.fogo.acesos.keys()), PackedInt32Array(_mundo.fogo.em_chamas.keys()))


func _ao_receber_o_fogo(focos: PackedInt32Array, objetos: PackedInt32Array) -> void:
	if _mundo.fogo != null:
		_mundo.fogo.receber(focos, objetos, _partida.tempo())


func _ao_lancar(_jogador: int, lancador: int) -> void:
	_sons.tocar(&"arremessar" if _mundo.lancadores[lancador].derruba else &"pegar")


func _ao_derrubar(_jogador: int, _outro: int) -> void:
	_sons.tocar(&"batida")


## Só no anfitrião, que decide quem foi pego.
func _ao_ser_atropelado(jogador: int, ate: float) -> void:
	_turno.avisar_atropelo(jogador, ate)


func _ao_atropelar(jogador: int, ate: float) -> void:
	_mundo.atordoar(jogador, ate)
	_sons.tocar(&"batida")
	_sons.tocar(&"buzina")


func _ao_cair_na_agua(objeto: int, lugar: Vector2) -> void:
	if DadosDosObjetos.TODOS.has(objeto):
		var produzido: bool = _mundo.tipo(objeto) in Fases.produzidos(_turno.escolha)
		_objetos.avisar("%s: façam outro!" % DadosDosObjetos.TODOS[objeto]["nome"] if produzido
				else "%s %s" % [DadosDosObjetos.TODOS[objeto]["nome"], _predio.desafio["avisos"]["caiu"]], lugar)
		_sons.tocar(_predio.desafio["sons"]["caiu"])


func _dizer_que_nao_encaixa(jogador: int = _rede.meu_id()) -> void:
	_objetos.avisar("Não encaixa aqui!", _mundo.posicoes[jogador])
	_sons.tocar(&"conserto_errado")


## Quem segura o botão no camarim está parado, então esquerda e direita escolhem a roupa. Vale cada
## vez que aperta: chegar correndo, com a direção já apertada, não escolhe nada.
func _escolher_roupa(jogador: int, direcao: Vector2) -> void:
	var lado: int = int(signf(direcao.x)) if absf(direcao.x) > 0.5 else 0
	if lado != 0 and _lados.get(jogador, 0) != lado and _partida.usos().get(jogador, Mundo.NENHUM) == DadosDoEstudio.USO_CAMARIM:
		_turno.escolher_roupa(lado, jogador)
	_lados[jogador] = lado


## Fora do ar, o botão de pegar diz que a pessoa está pronta.
func _passo_no_mesmo_pc(delta: float) -> void:
	var no_ar: bool = _turno.fase == Turno.Fase.NO_AR
	var entradas: Dictionary[int, PartidaLocal.Entrada] = {}
	var saem: Array[int] = []
	for id: int in _mesmo_pc.jogadores():
		var aparelho: Aparelho = _mesmo_pc.aparelhos[id]
		aparelho.passo()
		var arremesso: Arremesso = _arremessos[id]
		arremesso.passo(delta, aparelho.direcao(), no_ar and aparelho.apertou(&"pegar"),
				no_ar and aparelho.segurando(&"pegar"), _leva_pequeno(id))
		_avisar_recusa(id, arremesso.pegar_ou_soltar)
		entradas[id] = PartidaLocal.Entrada.new(aparelho.direcao(), arremesso.pegar_ou_soltar,
				aparelho.segurando(&"usar"), arremesso.arremesso)
		_escolher_roupa(id, aparelho.direcao())
		if aparelho.apertou(&"sinalizar"):
			_turno.sinalizar(_mundo.alvo_do_sinal(id), id)
		if not no_ar and (aparelho.apertou(&"pegar") or aparelho.apertou(&"confirmar")):
			_turno.confirmar(id)
		if not no_ar and aparelho.apertou(&"sair"):
			saem.append(id)
	(_partida as PartidaLocal).passo_de_todos(entradas)
	if _comandos.apertou_cidade():
		_ir_a_cidade()
	_passo_do_turno()
	for id: int in saem:
		_mesmo_pc.sair(id)


## Conta a todos as fases abertas e as estrelas. Com o programa no ar, não faz nada.
func _ir_a_cidade() -> void:
	var abertas: Array[int] = _progresso.abertas()
	if _fase_direta != 0 and _fase_direta not in abertas:
		abertas.append(_fase_direta)
	_turno.ir_a_cidade(abertas, _progresso.total(), _progresso.melhores())
	if _fase_direta != 0:
		_turno.entrar_na_fase(_fase_direta)


## O anfitrião dirige; no mesmo PC, todos juntos. Os personagens esperam parados no estúdio.
func _passo_na_cidade(delta: float) -> void:
	var direcao: Vector2 = Vector2.ZERO
	var entrar: bool = false
	var saem: Array[int] = []
	if _mesmo_pc != null:
		var paradas: Dictionary[int, PartidaLocal.Entrada] = {}
		for id: int in _mesmo_pc.jogadores():
			var aparelho: Aparelho = _mesmo_pc.aparelhos[id]
			aparelho.passo()
			direcao += aparelho.direcao()
			entrar = entrar or aparelho.apertou(&"pegar")
			if aparelho.apertou(&"sinalizar"):
				_turno.buzinar(id)
			if aparelho.apertou(&"sair"):
				saem.append(id)
			paradas[id] = PartidaLocal.Entrada.new(Vector2.ZERO, false, false, Vector2.ZERO)
		(_partida as PartidaLocal).passo_de_todos(paradas)
	else:
		_partida.passo(Vector2.ZERO)
		if not _opcoes.visible and not _escolhendo_amigo():
			direcao = _comandos.direcao()
			entrar = _comandos.apertou_pegar_ou_soltar()
			if _comandos.apertou_sinalizar():
				_turno.buzinar()
	if _rede.sou_anfitriao():
		_cidade.passo(delta, direcao)
		_falta_para_entrar = maxf(_falta_para_entrar - delta, 0.0)
		entrar = entrar and _falta_para_entrar == 0.0
		_partida.enviar_veiculo(_cidade.posicao, _cidade.direcao)
		var fase: int = _cidade.fase_por_perto()
		if entrar and fase in _turno.fases_abertas:
			_turno.entrar_na_fase(fase)
		elif entrar and fase != Cidade.NENHUMA:
			_sons.tocar(&"aviso")
	_passo_do_turno()
	for id: int in saem:
		_mesmo_pc.sair(id)


func _mostrar_cidade(delta: float) -> void:
	var van: Vector2 = _cidade.na_tela(1.0 if _pausada() else Engine.get_physics_interpolation_fraction())
	if _partida.recebeu_veiculo():
		_cidade.posicao = _partida.posicao_do_veiculo()
		_cidade.direcao = _partida.direcao_do_veiculo()
		van = _cidade.posicao
	_desenho_da_cidade.mostrar(_turno, _cidade, van, _rede.meu_id(), _rede.sou_anfitriao(), _quem_saiu, delta)
	_sons.tocar_musica(Sons.Musica.CALMA)


## A equipe entrou na cidade ou em uma fase.
func _ao_mudar_cidade() -> void:
	_cidade.abrir(_turno.fases_abertas)
	if _sala.visible == _turno.na_cidade:
		_cidade.parar()
		_falta_para_entrar = ESPERA_NA_CIDADE
		_sinais.limpar()
	_sala.visible = not _turno.na_cidade
	_desenho_da_cidade.visible = _turno.na_cidade
	_arrumar_interface()


func _ao_buzinar(jogador: int) -> void:
	_desenho_da_cidade.buzinar(jogador)
	_sons.tocar(&"buzina")


func _ao_gastar(objeto: int, lugar: Vector2) -> void:
	_objetos.avisar_que_gastou(objeto, lugar)
	if _dicas != null:
		_dicas.gastou(DadosDosObjetos.TODOS[objeto]["gasta"].get("some", false))
	_sons.tocar(&"gastou")


func _leva_pequeno(jogador: int) -> bool:
	var na_mao: int = _mundo.objeto_na_mao(jogador)
	return na_mao != Mundo.NENHUM and not _mundo.objetos[na_mao].grande


func _novo_arremesso() -> Arremesso:
	return Arremesso.new(Ajustes.SEGUNDOS_ATE_MIRAR, Ajustes.SEGUNDOS_DE_MIRA,
			Ajustes.ARREMESSO_MINIMO, Ajustes.ARREMESSO_MAXIMO)


func _receber(de: int, mensagem: Array) -> void:
	if _partida != null:
		_partida.receber(de, mensagem)


func _mostrar_tentativa() -> void:
	_mensagem.text = "Conectando..."
	_mensagem.show()
	_travar_menu(true)


func _mostrar_convite(nome: String, convite: int) -> void:
	_convite = convite
	_aceitar.text = "Entrar na sala de %s" % nome
	_com_letra_comum(_aceitar)
	_aceitar.add_theme_font_size_override("font_size", 16)
	_aceitar.show()
	if _menu.visible and _pagina_inicial.visible:
		_aceitar.grab_focus()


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
		vazio.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_lista_de_amigos.add_child(vazio)
	for conta: int in amigos:
		var botao: Button = Button.new()
		botao.text = amigos[conta]
		_com_letra_comum(botao)
		botao.clip_text = true
		# Clicar não dá foco, para Espaço continuar pegando o item em vez de apertar o botão.
		botao.focus_mode = Control.FOCUS_ALL
		botao.gui_input.connect(_largar_foco_do_clique.bind(botao))
		botao.pressed.connect(_convidar_amigo.bind(conta, amigos[conta], botao))
		_lista_de_amigos.add_child(botao)


## Nomes de pessoas têm letras que a fonte de pixels não tem.
func _com_letra_comum(botao: Button) -> void:
	botao.add_theme_font_override("font", ThemeDB.fallback_font)
	botao.add_theme_font_size_override("font_size", TAMANHO_DA_LETRA_DOS_AMIGOS)


func _largar_foco_do_clique(evento: InputEvent, botao: Button) -> void:
	if evento is InputEventMouseButton:
		botao.release_focus()


func _convidar_amigo(conta: int, nome: String, botao: Button) -> void:
	if _rede.convidar(conta):
		botao.text = "Enviado: %s" % nome
	else:
		botao.text = "Tente de novo: %s" % nome


func _mostrar_menu(mensagem: String) -> void:
	if _partida != null:
		_mostrar_pagina(false)
	_partida = null
	_dicas = null
	_mesmo_pc = null
	_cartaz.mesmo_pc = null
	_desenho_da_cidade.mesmo_pc = null
	_desenho_da_cidade.hide()
	_cidade = null
	_mundo = null
	_camera = null
	_turno = null
	_sala.hide()
	_situacao.hide()
	_convidar.hide()
	_abrir_opcoes.hide()
	_sons.tocar_musica(Sons.Musica.CALMA)
	_painel_de_amigos.hide()
	_opcoes.hide()
	_fundo.show()
	_menu.show()
	_mensagem.text = mensagem
	_mensagem.visible = mensagem != ""
	_travar_menu(false)
	_mostrar_pagina(_pagina_de_endereco.visible)


func _comecar_partida() -> void:
	_progresso.comecar(Progresso.SOZINHO if _rede.sozinho else Progresso.MESMO_PC if _rede.no_mesmo_pc else Progresso.ONLINE)
	_mudar_predio(Fases.PRIMEIRA)
	_mundo = _montar_mundo()
	_mundo.conserto_terminou.connect(_mostrar_conserto)
	_mundo.atropelado.connect(_ao_ser_atropelado)
	_mundo.lancado.connect(_ao_lancar)
	_mundo.derrubou.connect(_ao_derrubar)
	_mundo.fogo_mudou.connect(_ao_mudar_o_fogo)
	_arremessos = { _rede.meu_id(): _novo_arremesso() }
	if _rede.no_mesmo_pc:
		_mesmo_pc = MesmoPc.new(SalaDeRede.MAXIMO_DE_JOGADORES)
		_mesmo_pc.mudou.connect(_ao_mudar_quem_joga_aqui)
		_cartaz.mesmo_pc = _mesmo_pc
		_desenho_da_cidade.mesmo_pc = _mesmo_pc
		_partida = PartidaLocal.new(_mundo)
	else:
		_partida = Partida.new(_rede.meu_id(), _mundo, _rede.enviar)
		_partida.soltar_recusado.connect(_dizer_que_nao_encaixa)
	_camera = Camera.new(_predio.quadros, Ajustes.QUADRO_DA_CAMERA, DadosDoEstudio.MARCA_INICIAL_DA_CAMERA)
	_turno = Turno.new(_rede.meu_id(), _camera)
	_turno.sozinho = _rede.sozinho
	_turno.no_mesmo_pc = _rede.no_mesmo_pc
	_turno.flagrante.connect(_mostrar_flagrante)
	_turno.sinalizado.connect(_mostrar_sinal)
	_turno.reviravolta.connect(_mostrar_reviravolta)
	_turno.pediu_outra_roupa.connect(_mostrar_outra_roupa)
	_turno.escolha_mudou.connect(_trocar_objetos)
	_turno.cidade_mudou.connect(_ao_mudar_cidade)
	_turno.resultado_visto.connect(_ir_a_cidade)
	_turno.buzinou.connect(_ao_buzinar)
	_turno.gastou.connect(_ao_gastar)
	_turno.passagem_mudou.connect(_ao_mudar_passagem)
	_turno.palco_virou.connect(_ao_virar_o_palco)
	_turno.caiu.connect(_ao_cair_na_agua)
	_turno.pedido_mudou.connect(_ao_mudar_pedido)
	_turno.quebra_mudou.connect(_ao_mudar_a_quebra)
	_turno.atropelou.connect(_ao_atropelar)
	_turno.fogo_recebido.connect(_ao_receber_o_fogo)
	_estados_dos_pedidos = {}
	_turno.apresentado.connect(_partida.reenviar_objetos)
	_cidade = Cidade.new(Fases.PRIMEIRA)
	_desenho_da_cidade.comecar()
	_sinais.limpar()
	_quem_saiu = ""
	_escuta = Escuta.new()
	_bloco_anterior = 0
	_figurino_anterior = 0
	_fase_anterior = 0
	if _rede.sou_anfitriao():
		_camera.dirigir(randi(), Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
				Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
		_turno.conduzir(randi(), DadosDoEstudio.MARCAS_DO_PALCO, 0.0, Ajustes.CORPO_DO_JOGADOR)
		_registro.acompanhar(_turno)
		_turno.evento_a_enviar.connect(_partida.enviar_evento)
		_partida.evento_pedido.connect(_turno.receber_pedido)
		_ir_a_cidade()
	else:
		_partida.evento_recebido.connect(_turno.receber)
		_turno.pedido_a_enviar.connect(_partida.pedir_evento)
	_menu.hide()
	_fundo.hide()
	_opcoes.hide()
	# O convidado só mostra a cidade ou a fase quando o anfitrião conta onde a equipe está.
	_sala.visible = _rede.sou_anfitriao() and not _turno.na_cidade
	_situacao.visible = not _turno.na_cidade
	_abrir_opcoes.show()
	_aceitar.hide()
	_convidar.visible = _rede.pode_convidar()
	if _convidar.visible:
		# Quem acabou de criar a sala vai convidar: a lista já aparece aberta.
		_alternar_amigos()


func _mostrar_estudios(tempo: float, delta: float) -> void:
	# Na tela, e não na simulação, porque o que se acabou de soltar já aparece no lugar.
	var objetos: Dictionary[int, Mundo.Objeto] = _partida.objetos()
	var no_lugar: Dictionary[int, int] = {}
	for id: int in objetos:
		if _mundo.esta_solto(id):
			# Aqui entram também os encaixes em cima dos móveis.
			for encaixe: int in _mundo.encaixes:
				if _mundo.encaixes[encaixe] == objetos[id].posicao:
					no_lugar[encaixe] = id
	var prontas: Array[int] = _marcas_prontas()
	for numero: int in _mapa.estudios:
		_mostrar_estudio(numero, no_lugar, prontas, tempo)
		_mapa.estudios[numero].visible = not _predio.palco_unico or numero == maxi(_turno.estudio_ao_vivo(), 1)
	_mapa.atualizar_mesa(_turno.estudio_ao_vivo() if _turno.corte != Turno.Corte.FEITO else 0, tempo)
	var centro: Vector2 = _camera.quadro(tempo).get_center()
	var mais_perto: int = DadosDoEstudio.MARCA_INICIAL_DA_CAMERA
	for marca: int in _predio.quadros:
		if (_predio.quadros[marca].distance_to(centro)
				< _predio.quadros[mais_perto].distance_to(centro)):
			mais_perto = marca
	_apresentador.mostrar(_objetos.na_tela.call(Vector2(centro.x, _predio.marcas[mais_perto].y)), _turno.figurino,
			no_lugar.get(mais_perto, _movel_da_marca(mais_perto)), _turno.falta_para_o_ar(tempo) == 0.0,
			_turno.roupa_pedida, delta)


## As vagas na bancada ou na esteira em que os jogadores desta tela soltariam o que carregam.
func _onde_soltariam() -> Array[Vector2]:
	var lista: Array[Vector2] = []
	for id: int in _jogadores_daqui():
		if (_mundo.posicoes.has(id) and _mundo.encaixe_ao_alcance(id) == Mundo.NENHUM and _mundo.posto_ao_alcance(id) == Mundo.NENHUM
				and _mundo.recusa(id) == Mundo.Recusa.NENHUMA):
			var lugar: Vector2 = _mundo.apoio_ao_alcance(id)
			if lugar != Vector2.INF:
				lista.append(lugar)
	return lista


## O móvel que vai nesta marca antes do objeto, ou Mundo.NENHUM.
func _movel_da_marca(marca: int) -> int:
	return _mundo.aceitos[marca][0] if _mundo.aceitos.has(marca) else Mundo.NENHUM


## Só o diretor recebe o roteiro, então só ele vê o que falta: antes o móvel, depois o objeto. Os outros veem os números das marcas.
func _mostrar_estudio(numero: int, no_lugar: Dictionary[int, int], prontas: Array[int], tempo: float) -> void:
	var estudio: EstudioDeTv = _mapa.estudios[numero]
	estudio.baloes = {}
	var estado: EstudioDeTv.Estado = EstudioDeTv.Estado.LIVRE
	var programa: int = Mundo.NENHUM
	var falta: float = _turno.fim - tempo
	estudio.camera_x = _predio.palcos[numero].size.x / 2.0
	if numero == _turno.estudio_ao_vivo() and _turno.falta_para_o_ar(tempo) > 0.0:
		estado = EstudioDeTv.Estado.A_SEGUIR
		programa = _turno.programa
		# Na tela preta, já passou da hora.
		falta = _turno.falta_para_o_ar(tempo) if _turno.corte != Turno.Corte.TELA_PRETA else 0.0
	elif numero == _turno.estudio_ao_vivo():
		estado = EstudioDeTv.Estado.AO_VIVO
		programa = _turno.programa
		estudio.camera_x = _camera.quadro(tempo).get_center().x - _predio.estudios[numero].x
	elif numero == _turno.proximo_estudio():
		estado = EstudioDeTv.Estado.A_SEGUIR if falta <= Ajustes.SEGUNDOS_A_SEGUIR else EstudioDeTv.Estado.MONTANDO
		programa = _turno.proximo_programa
	estudio.estado = estado
	estudio.programa = programa
	estudio.cenario = 1.0
	estudio.contagem = maxi(ceili(falta), 0)
	estudio.destaque = Mundo.NENHUM
	for id: int in _jogadores_daqui():
		var encaixe: int = _partida.encaixe_ao_alcance(id)
		if _predio.numero_na_placa(DadosDoEstudio.estudio_da_marca(encaixe)) == estudio.numero:
			estudio.destaque = DadosDoEstudio.numero_da_marca(encaixe)
	if Fases.chefao(_turno.escolha):
		_mostrar_pedidos(estudio, numero, no_lugar)
		return
	var faltam: Dictionary[int, int] = {}
	var placas: Dictionary[int, int] = {}
	var ocupadas: Dictionary[int, Array] = {}
	var partes: Array[bool] = []
	for marca: int in DadosDoEstudio.marcas_do_estudio(numero):
		var qual: int = DadosDoEstudio.numero_da_marca(marca)
		var pedido: int = _turno.roteiro.get(marca, Mundo.NENHUM)
		var movel: int = _movel_da_marca(marca)
		var falta_o_movel: bool = movel != Mundo.NENHUM and no_lugar.get(marca, Mundo.NENHUM) != movel
		var encaixe: int = DadosDoEstudio.em_cima_da_marca(marca) if movel != Mundo.NENHUM else marca
		for ocupado: int in [marca, encaixe]:
			if no_lugar.has(ocupado):
				ocupadas.get_or_add(qual, []).append(no_lugar[ocupado])
		if movel != Mundo.NENHUM:
			partes.append(not falta_o_movel)
		partes.append(marca in prontas)
		if marca in prontas:
			if estado != EstudioDeTv.Estado.AO_VIVO:
				placas[qual] = EstudioDeTv.Placa.FEITA
		elif pedido != Mundo.NENHUM and _mundo.tipo(no_lugar.get(encaixe, Mundo.NENHUM)) != pedido:
			faltam[qual] = movel if falta_o_movel else pedido
			placas[qual] = EstudioDeTv.Placa.NUMERO
		elif pedido == Mundo.NENHUM and (estado != EstudioDeTv.Estado.AO_VIVO or not no_lugar.has(encaixe)):
			# Sem o roteiro, a pessoa não sabe se o que está ali é o certo.
			placas[qual] = EstudioDeTv.Placa.NUMERO
	if estado == EstudioDeTv.Estado.LIVRE:
		placas.clear()
	if _turno.roteiro.is_empty():
		# Quem não dirige só sabe quantas, e não quais.
		var prontas_aqui: int = _turno.prontos_agora if programa == _turno.programa else _turno.prontos_no_proximo
		for i: int in partes.size():
			partes[i] = i < prontas_aqui
	if programa == Mundo.NENHUM:
		partes.clear()
	estudio.mostrar_o_que_falta(faltam)
	estudio.mostrar_placas(placas, ocupadas)
	estudio.partes = partes
	var completo: bool = programa != Mundo.NENHUM and Programas.TODOS[programa].has("moveis") and false not in partes
	estudio.enfeite = ""
	estudio.painel = ""
	if completo:
		# Pelo que está no palco: quem não dirige não recebe o tema.
		for marca: int in DadosDoEstudio.marcas_do_estudio(numero):
			var objeto: int = no_lugar.get(DadosDoEstudio.em_cima_da_marca(marca), Mundo.NENHUM)
			if objeto != Mundo.NENHUM:
				estudio.enfeite = Moveis.enfeite(_mundo.tipo(objeto))
				estudio.painel = Moveis.painel(_mundo.tipo(objeto))


## No chefão, cada cliente com pedido aberto mostra um balão. Só o diretor vê o que é; os outros, "?".
func _mostrar_pedidos(estudio: EstudioDeTv, numero: int, no_lugar: Dictionary[int, int]) -> void:
	var baloes: Dictionary[int, Array] = {}
	var ocupadas: Dictionary[int, Array] = {}
	var faltam: Dictionary[int, int] = {}
	for marca: int in DadosDoEstudio.marcas_do_estudio(numero):
		var qual: int = DadosDoEstudio.numero_da_marca(marca)
		for ocupado: int in [marca, DadosDoEstudio.em_cima_da_marca(marca), DadosDoEstudio.ao_lado_na_marca(marca)]:
			if no_lugar.has(ocupado):
				ocupadas.get_or_add(qual, []).append(no_lugar[ocupado])
		# Onde cada móvel vai é igual em toda partida: todos veem o que falta montar.
		var movel: int = _movel_da_marca(marca)
		if movel != Mundo.NENHUM and no_lugar.get(marca, Mundo.NENHUM) != movel:
			faltam[qual] = movel
		var pedido: Array = _turno.pedidos_das_marcas.get(marca, [])
		if not pedido.is_empty() and pedido[0] == Pedidos.Estado.ABERTO:
			baloes[qual] = []
			for item: int in pedido.slice(1):
				if item == Pedidos.NENHUM:
					continue
				var nome: String = DadosDaProducao.nome_do_tipo(item) if item != Turno.ESCONDIDO else "pergunta"
				baloes[qual].append(DadosDaProducao.balao(nome if nome != "" else "pergunta"))
	estudio.mostrar_o_que_falta(faltam)
	estudio.mostrar_placas({}, ocupadas)
	estudio.partes = []
	estudio.enfeite = ""
	estudio.painel = ""
	estudio.baloes = baloes
	var quebra: Quebra = _turno.quebra
	estudio.maquina_do_balcao = 0 if quebra == null else [0, 1, 2][quebra.estado]
	estudio.animacao = Time.get_ticks_msec() / 1000.0


## A máquina do balcão avisa, quebra ou volta a funcionar.
func _ao_mudar_a_quebra(estado: int) -> void:
	match estado:
		Quebra.Estado.AVISANDO:
			_sons.tocar(&"perigo")
		Quebra.Estado.QUEBRADA:
			_sons.tocar(&"quebrar")
		Quebra.Estado.FUNCIONANDO:
			if _quebra_anterior == Quebra.Estado.QUEBRADA:
				_sons.tocar(&"consertar")
				_oficina.mostrar_resultado(true, false)
	_quebra_anterior = estado


## O cliente comeu: o som de algo que se gastou.
func _ao_mudar_pedido(marca: int, estado: int) -> void:
	if _estados_dos_pedidos.get(marca, -1) == Pedidos.Estado.MOSTRADO and estado == Pedidos.Estado.SEM_PEDIDO:
		_sons.tocar(&"gastou")
	elif estado == Pedidos.Estado.ABERTO and _estados_dos_pedidos.get(marca, -1) == Pedidos.Estado.SEM_PEDIDO:
		_sons.tocar(&"aviso", -6.0)
	_estados_dos_pedidos[marca] = estado


## As marcas em que o objeto do roteiro está no lugar e vale. Vazio para quem não tem o roteiro.
func _marcas_prontas() -> Array[int]:
	var prontas: Array[int] = []
	var objetos: Dictionary[int, Mundo.Objeto] = _partida.objetos()
	for marca: int in _turno.roteiro:
		var id: int = _turno.roteiro[marca]
		var presente: int = _mundo.objeto_final(marca)
		if objetos.has(presente) and _mundo.tipo(presente) == id and not objetos[presente].precisa_de_conserto():
			prontas.append(marca)
	return prontas


func _marcas_com_movel() -> Array[int]:
	var marcas: Array[int] = []
	for marca: int in _turno.roteiro:
		if _mundo.tem_o_suporte(marca):
			marcas.append(marca)
	return marcas


func _aviso_do_quadro(no_quadro: Array[int], atuando: Array[int]) -> String:
	var aviso: String = ""
	for id: int in _jogadores_daqui():
		if id not in no_quadro:
			continue
		var sozinho_na_tela: bool = _mesmo_pc == null
		var quem: String = _nome_de(id).to_upper()
		if _turno.folego(id) <= 0.0:
			return "ACABOU O FÔLEGO! SAIA!" if sozinho_na_tela else "%s, SAIA!" % quem
		if id not in atuando:
			# O mais urgente: só cabe um aviso. Com o nome, ele é curto para caber ao lado do palco.
			aviso = "VOCÊ ESTÁ NO QUADRO!" if sozinho_na_tela else "%s NO QUADRO!" % quem
			if _pode_usar(id, _predio.palcos[_turno.estudio_ao_vivo()]):
				var tecla: String = _tecla_de_usar(id).to_upper()
				aviso = (aviso + " SEGURE %s" % tecla) if sozinho_na_tela else "%s, SEGURE %s!" % [quem, tecla]
		elif aviso == "":
			aviso = "VOCÊ ESTÁ ATUANDO!" if sozinho_na_tela else "%s ATUANDO!" % quem
	return aviso


func _pode_usar(jogador: int, area: Rect2) -> bool:
	return (_mundo.posicoes.has(jogador) and area.has_point(_mundo.posicoes[jogador])
			and _mundo.objeto_na_mao(jogador) == Mundo.NENHUM)


## O primeiro desta tela que poderia usar a área agora, ou Mundo.NENHUM.
func _quem_pode_usar(area: Rect2) -> int:
	for id: int in _jogadores_daqui():
		if _pode_usar(id, area):
			return id
	return Mundo.NENHUM


func _mostrar_flagrante(jogador: int) -> void:
	_audiencia.mostrar_flagrante("Você ficou" if _mesmo_pc == null and jogador == _rede.meu_id() else "%s ficou" % _nome_de(jogador))
	_sons.tocar(&"erro")


func _mostrar_reviravolta(mudancas: Dictionary[int, int]) -> void:
	_painel.avisar_reviravolta(mudancas)
	_sons.tocar(&"reviravolta")


func _mostrar_outra_roupa(nova: int, ate: float) -> void:
	_painel.avisar_outra_roupa(nova, ate)
	_sons.tocar(&"outra_roupa")


func _nome_de(jogador: int) -> String:
	return Cores.da_vaga(_turno.vaga_de(jogador))["nome"]


func _mostrar_sinal(jogador: int, tipo: int, id: int, lugar: Vector2) -> void:
	_sinais.adicionar(jogador, _turno.vaga_de(jogador), tipo, id, lugar)
	_sons.tocar(&"sinal")


func _tocar_sons(tempo: float) -> void:
	for som: StringName in _escuta.passo(_partida.objetos(), _mundo.encaixes.values()):
		_sons.tocar(som)
	var marca: int = _camera.marca_parada(tempo)
	var preparo: float = _turno.falta_para_o_ar(tempo)
	var falta: int = ceili(preparo if preparo > 0.0 else _turno.fim - tempo) if _turno.bloco > 0 else 0
	if preparo == 0.0 and _turno.bloco > 0 and _espera_o_ar:
		_sons.tocar(&"comeco")
	elif _turno.bloco != _bloco_anterior:
		if preparo == 0.0 or _turno.corte != Turno.Corte.FEITO:
			_sons.tocar(&"fim_de_bloco")
	elif _turno.corte == Turno.Corte.TELA_PRETA:
		if falta != _falta_anterior and falta % 2 == 0:
			_sons.tocar(&"tela_preta")
	elif _turno.bloco > 0:
		if _marca_anterior != Mundo.NENHUM and marca == Mundo.NENHUM:
			_sons.tocar(&"camera")
		if falta != _falta_anterior and falta > 0 and falta <= Ajustes.SEGUNDOS_DA_CONTAGEM:
			_sons.tocar(&"contagem")
		if _turno.situacao != _situacao_anterior:
			if _turno.fora_do_ar():
				_sons.tocar(&"fora_do_ar")
			elif _turno.situacao in ERROS_NA_MARCA:
				_sons.tocar(&"aviso")
	if _turno.figurino != _figurino_anterior and _figurino_anterior != 0 and _turno.bloco > 0:
		_sons.tocar(&"trocar_roupa")
	if _turno.fase == Turno.Fase.RESULTADO and _fase_anterior == Turno.Fase.NO_AR:
		_progresso.registrar(_turno.escolha, _turno.estrelas)
		_tocar_estrelas(_turno.estrelas)
	_espera_o_ar = preparo > 0.0 or _turno.bloco == 0
	_bloco_anterior = _turno.bloco
	_marca_anterior = marca
	_situacao_anterior = _turno.situacao
	_falta_anterior = falta
	_figurino_anterior = _turno.figurino
	_fase_anterior = _turno.fase
	_sons.tocar_musica(_musica_de_agora(falta, preparo > 0.0))


func _musica_de_agora(falta: int, preparando: bool) -> Sons.Musica:
	if _turno.bloco == 0:
		return Sons.Musica.CALMA
	if _turno.fora_do_ar() or _turno.corte == Turno.Corte.TELA_PRETA:
		return Sons.Musica.MUDA
	# A preparação toda já é curta: a pressa fica para a contagem.
	var pressa: int = Ajustes.SEGUNDOS_DA_CONTAGEM if preparando else int(Ajustes.SEGUNDOS_A_SEGUIR)
	return Sons.Musica.PRESSA if falta <= pressa else Sons.Musica.NO_AR


## Uma depois da outra, quando o som do fim do bloco termina.
func _tocar_estrelas(quantas: int) -> void:
	for i: int in quantas:
		get_tree().create_timer(1.1 + i * 0.4).timeout.connect(_sons.tocar.bind(&"estrela"))


func _mostrar_conserto(jogador: int, certo: bool, passou: bool) -> void:
	if jogador in _jogadores_daqui():
		_oficina.mostrar_resultado(certo, passou)
		if not certo:
			_sons.tocar(&"conserto_errado")


func _mostrar_oficina(posicoes: Dictionary[int, Vector2], usos: Dictionary[int, int], delta: float) -> void:
	var daqui: Array[int] = _jogadores_daqui()
	var progresso: float = -1.0
	for id: int in daqui:
		progresso = maxf(progresso, _mundo.progresso_do_conserto(id))
	for id: int in usos:
		if (id not in daqui and usos[id] == DadosDoEstudio.USO_OFICINA
				and _mundo.objeto_na_mao(id) != Mundo.NENHUM):
			_consertos_dos_outros[id] = _consertos_dos_outros.get(id, 0.0) + delta
	for id: int in _consertos_dos_outros.keys():
		if usos.get(id, Mundo.NENHUM) != DadosDoEstudio.USO_OFICINA:
			_consertos_dos_outros.erase(id)
	if progresso < 0.0 and not _consertos_dos_outros.is_empty():
		# Só cabe uma barra: a de quem começou antes.
		progresso = minf(_consertos_dos_outros.values().max() / Ajustes.SEGUNDOS_DO_CONSERTO, Ajustes.ZONA_DO_CONSERTO.y)
	var dica: String = ""
	_oficina.lugar_do_conserto = Rect2()
	if _turno.quebra != null:
		# No chefão, a barra e o "Consertado!" ficam embaixo do balcão.
		var balcao: Vector2 = _predio.marcas[DadosDoEstudio.id_da_marca(1, Chefao.MARCA_DO_BALCAO)]
		_oficina.lugar_do_conserto = Rect2(balcao + Vector2(-50, 20), Vector2(100, 1))
	if _turno.quebra != null and _turno.quebra.estado == Quebra.Estado.QUEBRADA:
		var balcao: Vector2 = _predio.marcas[DadosDoEstudio.id_da_marca(1, Chefao.MARCA_DO_BALCAO)]
		var consertando: Array[int] = _turno.consertando(_mundo, usos)
		for id: int in daqui:
			if id in consertando:
				progresso = maxf(progresso, _turno.quebra.progresso(id))
			elif posicoes.has(id) and posicoes[id].distance_to(balcao) <= Chefao.ALCANCE_DO_BALCAO and _mundo.objeto_na_mao(id) == Mundo.NENHUM:
				dica = "Segure %s e solte no verde para consertar" % _tecla_de_usar(id)
	var miras: Dictionary[Vector2, Vector2] = {}
	for id: int in daqui:
		if not posicoes.has(id):
			continue
		if _arremessos[id].mira() != Vector2.ZERO:
			var de: Vector2 = posicoes[id]
			var para: Vector2 = _predio.alvo if _mundo.pode_lancar(id) else posicoes[id] + _arremessos[id].mira()
			miras[de] = para - de
		if _predio.oficina.has_point(_mundo.posicoes[id]):
			var na_mao: int = _mundo.objeto_na_mao(id)
			if na_mao != Mundo.NENHUM and _mundo.objetos[na_mao].precisa_de_conserto():
				dica = "Segure %s e solte no verde" % _tecla_de_usar(id)
			elif dica == "":
				dica = _dica_da_montagem(id)
	_oficina.mostrar(progresso, _mundo.progresso_da_montagem(DadosDoEstudio.USO_OFICINA), dica, miras, delta)


## Cada tela só vê em volta de quem joga nela.
func _mostrar_nevasca(tempo: float, posicoes: Dictionary[int, Vector2]) -> void:
	var centros: Array[Vector2] = []
	for id: int in _jogadores_daqui():
		if posicoes.has(id):
			centros.append(posicoes[id])
	var tem: bool = _predio.desafio.has("raio_de_visao") and not _turno.passagens.is_empty()
	_nevasca.mostrar(_turno.passagens[0] if tem else null, tempo, centros, _predio.desafio.get("raio_de_visao", 0.0))


## O que fazer em cada uma, só para quem está perto.
func _mostrar_maquinas(tempo: float, delta: float) -> void:
	var textos: Dictionary[Vector2, String] = {}
	for id: int in _jogadores_daqui():
		if (not _mundo.posicoes.has(id) or not _predio.catapulta.has_point(_mundo.posicoes[id])
				or _mundo.objeto_na_mao(id) == Mundo.NENHUM):
			continue
		var tecla: String = _mesmo_pc.aparelhos[id].nome_de_pegar() if _mesmo_pc != null else Comandos.nome(&"pegar_ou_soltar")
		textos[Vector2(_predio.catapulta.get_center().x, _predio.catapulta.end.y + 18.0)] = ("%s: lançar" % tecla
				if _mundo.pode_lancar(id) else "Só objetos pequenos")
	if _mundo.producao != null:
		for id: int in _jogadores_daqui():
			var posto: int = _mundo.maquina_a_trabalhar(id)
			# Na oficina, é a dica dela que diz.
			if posto != Mundo.NENHUM and _mundo.objeto_na_mao(id) == Mundo.NENHUM and not _predio.oficina.has_point(_mundo.posicoes[id]):
				var bate: bool = _mundo.producao.maquinas()[posto].modo == Producao.Modo.BATER
				textos[_mundo.producao.postos[posto].lugar + EMBAIXO_DA_MAQUINA] = ("%s várias vezes" if bate else "Segure %s") % _tecla_de_usar(id)
	var seta: Vector2 = Vector2.INF
	if _turno.corte != Turno.Corte.FEITO:
		var mesa: Vector2 = Vector2(_predio.mesa.get_center().x, _predio.mesa.position.y) + ACIMA_DA_MESA
		textos[mesa] = "Corte! %d" % ceili(_turno.falta_para_o_ar(tempo)) if _turno.corte == Turno.Corte.INTERVALO else "Corte já!"
		for id: int in _jogadores_daqui():
			if _mundo.posicoes.has(id) and _predio.mesa.has_point(_mundo.posicoes[id]):
				textos[mesa] = "%s: cortar" % _tecla_de_usar(id)
		seta = mesa + ACIMA_DO_TEXTO
	_maquinas.mostrar(textos, seta, delta)
	_mapa.mostrar_catapulta(_partida.objetos().values().any(func(objeto: Mundo.Objeto) -> bool:
			return objeto.voo != null and objeto.voo.destino == _predio.alvo))


func _mostrar_producao(delta: float) -> void:
	if _mundo.producao == null:
		return
	var ao_alcance: Array[int] = []
	var trazem: Dictionary[int, int] = {}
	for id: int in _jogadores_daqui():
		ao_alcance.append(_mundo.posto_ao_alcance(id))
		var na_mao: int = _mundo.tipo(_mundo.objeto_na_mao(id))
		if na_mao == Mundo.NENHUM or not _mundo.posicoes.has(id):
			continue
		var maquinas: Dictionary[int, Producao.Maquina] = _mundo.producao.maquinas()
		for maquina: int in maquinas:
			if maquinas[maquina].aceita(na_mao) and _mundo.posicoes[id].distance_to(maquinas[maquina].lugar) <= PERTO_DA_MAQUINA:
				trazem[maquina] = na_mao
	_objetos.quentes.clear()
	for id: int in _mundo.objetos:
		if _mundo.falta_para_esfriar(id) < INF:
			_objetos.quentes[id] = _mundo.falta_para_esfriar(id)
	for som: StringName in _producao.mostrar(ao_alcance, trazem, delta):
		_sons.tocar(som)


## O que falta para montar algo na bancada, para quem está nela.
func _dica_da_montagem(jogador: int) -> String:
	var area: int = DadosDoEstudio.USO_OFICINA
	var na_mao: int = _mundo.objeto_na_mao(jogador)
	if na_mao == Mundo.NENHUM and _mundo.maquina_a_trabalhar(jogador) != Mundo.NENHUM:
		return "Segure %s para montar" % _tecla_de_usar(jogador)
	var pronta: int = _mundo.montagem_pronta(area)
	if pronta != Mundo.NENHUM and na_mao == Mundo.NENHUM:
		return "Segure %s: montar %s" % [_tecla_de_usar(jogador), DadosDosObjetos.TODOS[pronta]["nome"]]
	for id: int in _mundo.receitas:
		if na_mao in _mundo.receitas[id]:
			return "Solte aqui: %s" % DadosDosObjetos.TODOS[na_mao]["nome"]
	for id: int in _mundo.receitas:
		if not _mundo.objetos.has(id) or not _mundo.objetos[id].guardado:
			continue
		var faltam: Array[int] = _mundo.pecas_que_faltam(area, id)
		if not faltam.is_empty() and faltam.size() < _mundo.receitas[id].size():
			return "Falta: %s" % DadosDosObjetos.TODOS[faltam[0]]["nome"]
	return "Traga peças ou algo para consertar"


func _onde_se_anda() -> Rect2:
	var meio_corpo: float = Ajustes.CORPO_DO_JOGADOR.size.x / 2.0
	return _predio.chao.grow_individual(-meio_corpo, 0.0, -meio_corpo, 0.0)


func _montar_mundo() -> Mundo:
	var mundo: Mundo = Mundo.new(Ajustes.VELOCIDADE_DO_JOGADOR, Ajustes.ALCANCE, _onde_se_anda(),
			_predio.pontos_de_entrada)
	mundo.fator_com_objeto_grande = Ajustes.VELOCIDADE_COM_OBJETO_GRANDE
	_por_paredes(mundo)
	mundo.areas_de_conserto = [DadosDoEstudio.USO_OFICINA]
	mundo.segundos_do_conserto = Ajustes.SEGUNDOS_DO_CONSERTO
	mundo.zona_do_conserto = Ajustes.ZONA_DO_CONSERTO
	mundo.receitas = DadosDosObjetos.receitas()
	mundo.areas_de_montagem = [DadosDoEstudio.USO_OFICINA]
	mundo.segundos_da_montagem = Ajustes.SEGUNDOS_DA_MONTAGEM
	mundo.arremesso_maximo = Ajustes.ARREMESSO_MAXIMO
	mundo.velocidade_do_arremesso = Ajustes.VELOCIDADE_DO_ARREMESSO
	mundo.raio_de_captura = Ajustes.RAIO_DE_CAPTURA
	mundo.chance_de_quebrar = Ajustes.CHANCE_DE_QUEBRAR
	mundo.sorteio.seed = randi()
	mundo.raio_do_encaixe = Ajustes.RAIO_DO_ENCAIXE
	_por_objetos(mundo, Fases.PRIMEIRA)
	return mundo


func _por_paredes(mundo: Mundo) -> void:
	mundo.limitar(_onde_se_anda())
	mundo.paredes = _predio.paredes
	mundo.areas_de_uso = _predio.areas_de_uso
	mundo.aguas = _predio.aguas
	mundo.vidros = _predio.vidros
	mundo.jangadas = _predio.jangadas
	mundo.gelo = _predio.gelo
	mundo.lamas = _predio.lamas
	mundo.fator_na_lama = _predio.fator_na_lama
	mundo.areas_de_lavar.assign(_predio.tanques.keys())
	mundo.segundos_de_lavar = _predio.segundos_de_lavar
	mundo.lancadores = _predio.novos_lancadores()
	mundo.fogo = _predio.novo_fogo()
	var extintor: Dictionary = _predio.extintor()
	mundo.extintor = extintor["objeto"] if extintor["objeto"] != 0 else Mundo.NENHUM
	mundo.raio_do_extintor = extintor["raio"]
	mundo.segundos_de_apagar = extintor["segundos"]
	mundo.segundos_tonto = _predio.segundos_tonto
	mundo.areas_de_mao_cheia = DadosDoEstudio.USOS_DE_MAO_CHEIA
	mundo.catapulta = _predio.catapulta
	mundo.alvo = _predio.alvo
	mundo.velocidade_da_corrente = _predio.velocidade_da_corrente()


## Desenha o prédio da fase e põe a interface onde ela não cobre um estúdio.
func _mudar_predio(fase: int, virado: bool = false) -> void:
	_predio = Fases.mapa(fase, virado)
	_mapa.montar(_predio)
	_jogadores.predio = _predio
	_oficina.predio = _predio
	_sinais.predio = _predio
	_arrumar_interface()


func _arrumar_interface() -> void:
	var na_cidade: bool = _turno != null and _turno.na_cidade
	var do_mapa: Dictionary = Layout.da_fase(_predio.mapa)
	for controle: Control in [_abrir_opcoes, _convidar, _painel_de_amigos, _situacao]:
		if not _lugares_da_interface.has(controle):
			_lugares_da_interface[controle] = controle.position
		controle.position = _lugares_da_interface[controle]
		if na_cidade:
			controle.position = INTERFACE_NA_CIDADE[controle.name]
		elif do_mapa.get("interface", {}).has(controle.name):
			# Sem um dos números, só o outro muda.
			var lugar: Array = do_mapa["interface"][controle.name]
			for eixo: int in 2:
				if lugar[eixo] != null:
					controle.position[eixo] = lugar[eixo]
	# O branco some em um chão claro.
	_situacao.self_modulate = Desenho.CONTORNO if do_mapa.get("texto_escuro", false) else Color.WHITE
	_abrir_opcoes.self_modulate.a = 0.0 if na_cidade else 1.0
	if na_cidade:
		_situacao.hide()
	elif _turno != null:
		_situacao.show()


func _por_objetos(mundo: Mundo, fase: int) -> void:
	mundo.encaixes = Fases.encaixes(fase)
	mundo.aceitos = Fases.aceitos(fase)
	mundo.suportes = Fases.suportes(fase)
	mundo.exigidos = {}
	mundo.moveis = Fases.moveis(fase)
	mundo.volumes = Fases.volumes(fase)
	mundo.balcoes = _predio.balcoes
	mundo.volta_dos_balcoes = _predio.volta_dos_balcoes
	mundo.apoios = _predio.apoios
	var lugares: Dictionary[int, Vector2] = Fases.lugar_dos_objetos(fase)
	lugares.merge(Fases.extras(fase))
	var sprites: Array[String] = []
	for id: int in Fases.todos_os_objetos(fase):
		mundo.adicionar_objeto(id, lugares.get(id, _predio.deposito.position), DadosDosObjetos.TODOS[id]["grande"])
		mundo.objetos[id].guardado = not lugares.has(id)
		sprites.append(DadosDosObjetos.TODOS[id]["sprite"])
	_mapa.esconder_iguais(sprites)
	mundo.tipos = DadosDaProducao.tipos()
	mundo.inquebraveis.assign(DadosDaProducao.itens().keys())
	mundo.producao = Fases.producao(fase, _rede.sozinho)
	var desenhos: Dictionary[int, Dictionary] = {}
	if mundo.producao != null:
		desenhos = DadosDaProducao.desenhos(_predio.mapa, mundo.producao)
	_producao.montar(mundo.producao, desenhos)
	_objetos.esquecer()


## O anfitrião escolheu outra fase: saem os objetos da anterior e entram os da nova.
func _trocar_objetos() -> void:
	_mundo.tirar_objetos()
	if Fases.mapa(_turno.escolha) != _predio:
		_mudar_predio(_turno.escolha)
		_por_paredes(_mundo)
		_sinais.limpar()
		if _rede.sou_anfitriao():
			# Os outros recebem as posições novas com o próximo estado.
			_mundo.mudar_entradas(_predio.pontos_de_entrada)
	_mundo.passagens = _turno.passagens
	_mundo.transito = _turno.transito
	_mundo.segundos_tonto = _predio.segundos_tonto
	_por_objetos(_mundo, _turno.escolha)
	_partida.reenviar_objetos()
	_escuta = Escuta.new()
	_sons.tocar(&"botao")


func _ao_mudar_quem_joga_aqui() -> void:
	var ids: Array[int] = _mesmo_pc.jogadores()
	for id: int in ids:
		if not _arremessos.has(id):
			_arremessos[id] = _novo_arremesso()
	_partida.atualizar_jogadores(ids)
	_turno.atualizar_jogadores(ids)
	_situacao.text = "No mesmo PC  |  Jogadores: %d de %d" % [ids.size(), SalaDeRede.MAXIMO_DE_JOGADORES]


func _mostrar_jogadores(ids: Array[int]) -> void:
	if _mesmo_pc != null:
		# A sala conta uma só tela. Quem joga nela entra aos poucos.
		_ao_mudar_quem_joga_aqui()
		return
	if ids.size() > _quantos_antes:
		_quem_saiu = ""
	_quantos_antes = ids.size()
	_partida.atualizar_jogadores(ids)
	_turno.atualizar_jogadores(ids)
	var cheia: bool = ids.size() == SalaDeRede.MAXIMO_DE_JOGADORES
	_convidar.visible = _rede.pode_convidar() and not cheia
	if _rede.sozinho:
		_situacao.text = "Jogando sozinho"
		return
	if cheia:
		_painel_de_amigos.hide()
	_situacao.text = "%s  |  Jogadores conectados: %d de %d" % [
		"Você é o anfitrião" if _rede.sou_anfitriao() else "Você é o convidado",
		ids.size(), SalaDeRede.MAXIMO_DE_JOGADORES,
	] + _texto_da_rede_ruim


func _avisar_saida(id: int) -> void:
	_quem_saiu = _nome_de(id)


func _travar_menu(travado: bool) -> void:
	_aceitar.disabled = travado
	_criar_steam.disabled = travado
	_sozinho.disabled = travado
	_no_mesmo_pc.disabled = travado
	_por_endereco.disabled = travado
	_opcoes_no_menu.disabled = travado
	_voltar.disabled = travado
	_criar.disabled = travado
	_entrar.disabled = travado
	_endereco.editable = not travado
