extends "res://testes/caso_com_rede.gd"
## Base para testes com o turno inteiro ligado às duas partidas.

const Camera: GDScript = preload("res://tv/camera.gd")
const Turno: GDScript = preload("res://tv/turno.gd")
const Estudio: GDScript = preload("res://dados/estudio.gd")
const Objetos: GDScript = preload("res://dados/objetos.gd")
const Fases: GDScript = preload("res://dados/fases.gd")
const Programas: GDScript = preload("res://dados/programas.gd")
const Ajustes: GDScript = preload("res://dados/ajustes.gd")
const PASSOS_DO_BLOCO: int = 60 * 60

var _predio: Estudio = Estudio.new("mapa_2_estudios")

var _turnos: Dictionary[int, Turno] = {}
## Tudo que o anfitrião pôs na rede como evento: { "para", "evento", "diretor", "tempo" }.
var _enviados: Array[Dictionary] = []


func _nova_camera() -> Camera:
	return Camera.new(_predio.quadros, Ajustes.QUADRO_DA_CAMERA, Estudio.MARCA_INICIAL_DA_CAMERA)


func _ligar_turnos(atraso: int, variacao: int, perda: float) -> void:
	_ligar(atraso, variacao, perda)
	for id: int in _partidas:
		var camera: Camera = _nova_camera()
		if id == 1:
			camera.dirigir(7, Ajustes.VELOCIDADE_DA_CAMERA, Ajustes.CAMERA_PARADA_MINIMA,
					Ajustes.CAMERA_PARADA_MAXIMA, Ajustes.ANTECEDENCIA_DO_TRAJETO)
		_turnos[id] = Turno.new(id, camera)
	_turnos[1].conduzir(8, Estudio.MARCAS_DO_PALCO, 60.0, Ajustes.CORPO_DO_JOGADOR)
	_turnos[1].evento_a_enviar.connect(_partidas[1].enviar_evento)
	_turnos[1].atualizar_jogadores(_ids)
	for id: int in _ids.slice(1):
		_ligar_convidado(id)
	_partidas[1].evento_pedido.connect(_turnos[1].receber_pedido)
	_confirmar_todos()


func _ligar_convidado(id: int) -> void:
	_partidas[id].evento_recebido.connect(_turnos[id].receber)
	_turnos[id].pedido_a_enviar.connect(_partidas[id].pedir_evento)


## Nos testes que não fazem o bolo, ele já existe.
func _trazer_os_produzidos() -> void:
	for mundo: Mundo in _mundos.values():
		for id: int in Fases.produzidos(1):
			if mundo.objetos.has(id):
				mundo.objetos[id].guardado = false
	_partidas[1].reenviar_objetos()


## Se é hora, corta para o próximo programa sem ninguém ir à mesa.
func _cortar() -> void:
	if _turnos[1].corte != Turno.Corte.FEITO:
		_turnos[1]._na_mesa = []
		_turnos[1]._cuidar_do_corte(_partidas[1].tempo(), 0.0, [1] as Array[int])


## Todos confirmam na mesma hora, sem esperar a rede.
## Do resultado de volta à mesma fase, passando pela cidade.
func _voltar_a_fase() -> void:
	_turnos[1].ir_a_cidade([_turnos[1].escolha] as Array[int], 0, {} as Dictionary[int, int])
	_turnos[1].entrar_na_fase(_turnos[1].escolha)
	_andar_com_turno(30)


func _confirmar_todos() -> void:
	if _turnos[1].fase == Turno.Fase.RESULTADO:
		_voltar_a_fase()
	for id: int in _turnos:
		_turnos[1].receber_pedido(id, [Turno.Pedido.PRONTO, 1])


func _andar_com_turno(passos: int) -> void:
	for i: int in passos:
		_andar(1, false)
		for id: int in _turnos:
			_turnos[id].passo(_partidas[id].tempo(), _mundos[id], _partidas[id].usos())


func _postar(para: int, mensagem: Array, confiavel: bool, de: int) -> void:
	if de == 1 and mensagem[0] == Partida.Mensagem.EVENTO:
		verificar(confiavel, "eventos vão por canal confiável")
		_enviados.append({ "para": para, "evento": mensagem[1], "diretor": _turnos[1].diretor,
				"tempo": _partidas[1].tempo() })
	super(para, mensagem, confiavel, de)


## O id de uma marca do estúdio que está ao vivo.
func _marca_ao_vivo(numero: int = Estudio.MARCA_DO_MEIO) -> int:
	return Estudio.id_da_marca(_turnos[1].estudio_ao_vivo(), numero)


## Põe no apresentador o figurino que o roteiro pede, sem passar pelo camarim.
func _vestir_certo() -> void:
	_turnos[1]._camarim.figurino = _turnos[1]._roupa_certa
