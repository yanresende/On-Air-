extends "res://testes/caso_de_teste.gd"

const Sons: GDScript = preload("res://visual/sons.gd")
const Escuta: GDScript = preload("res://visual/escuta.gd")
const Mundo: GDScript = preload("res://base/sim/mundo.gd")
const MARCA: Vector2 = Vector2(100, 100)
const NADA: Array[StringName] = []

var _objetos: Dictionary[int, Mundo.Objeto] = {}
var _escuta: Escuta


func teste_todo_efeito_tem_arquivo() -> void:
	for nome: StringName in Sons.EFEITOS:
		var caminho: String = Sons.PASTA + nome + ".wav"
		verificar(ResourceLoader.exists(caminho), caminho)
		verificar((load(caminho) as AudioStream).get_length() < 2.0, "%s é curto" % nome)
	verificar(AudioServer.get_bus_index(&"Musica") > 0, "a música tem volume próprio")
	verificar(AudioServer.get_bus_effect(0, 0) is AudioEffectHardLimiter, "sons juntos não estouram")


func teste_musica_nova_toma_o_lugar_da_provisoria() -> void:
	verificar_igual(_achar(["musica.wav", "musica_pressa.wav"]), ["musica.wav", "musica_pressa.wav"], "provisória")
	verificar_igual(_achar(["musica.mp3", "musica.wav", "musica_pressa.wav"]), ["musica.mp3", ""], "nova sem versão acelerada")
	verificar_igual(_achar(["musica.ogg", "musica_pressa.mp3", "musica.wav", "musica_pressa.wav"]),
			["musica.ogg", "musica_pressa.mp3"], "nova com as duas")


func teste_objetos_fazem_som_uma_vez() -> void:
	_preparar()
	verificar_igual(_ouvir(), NADA, "parado")
	_objetos[1].dono = 7
	verificar_igual(_ouvir(), [&"pegar"] as Array[StringName], "pegar")
	verificar_igual(_ouvir(), NADA, "carregar é silencioso")
	_objetos[1].dono = 0
	_objetos[1].posicao = MARCA
	verificar_igual(_ouvir(), [&"encaixar"] as Array[StringName], "na marca")
	_objetos[1].dono = 7
	_ouvir()
	_objetos[1].dono = 0
	_objetos[1].posicao = Vector2.ZERO
	verificar_igual(_ouvir(), [&"soltar"] as Array[StringName], "no chão")


func teste_arremesso_quebra_e_conserto() -> void:
	_preparar()
	_objetos[1].dono = 7
	_ouvir()
	_objetos[1].dono = 0
	_objetos[1].voo = Mundo.Voo.new(Vector2.ZERO, MARCA, 100.0)
	verificar_igual(_ouvir(), [&"arremessar"] as Array[StringName], "voando")
	_objetos[1].voo = null
	_objetos[1].quebrado = true
	verificar_igual(_ouvir(), [&"quebrar"] as Array[StringName], "quebrou ao cair")
	_objetos[1].quebrado = false
	verificar_igual(_ouvir(), [&"consertar"] as Array[StringName], "consertado")


func _preparar() -> void:
	_escuta = Escuta.new()
	_objetos = { 1: Mundo.Objeto.new() }
	_ouvir()


func _ouvir() -> Array[StringName]:
	return _escuta.passo(_objetos, [MARCA])


func _achar(nomes: Array) -> Array:
	var achados: Array = []
	for caminho: String in Sons.arquivos_da_musica(func(c: String) -> bool: return c.get_file() in nomes):
		achados.append(caminho.get_file())
	return achados
