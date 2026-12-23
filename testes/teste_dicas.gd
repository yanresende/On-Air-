extends "res://testes/caso_de_teste.gd"

const Dicas: GDScript = preload("res://tv/dicas.gd")
const Dados: GDScript = preload("res://dados/dicas.gd")
const Desenho: GDScript = preload("res://visual/dicas.gd")
const Comandos: GDScript = preload("res://base/comandos/comandos.gd")
const Dica: Dictionary = Dados.Dica
const PASSO: float = 0.1

var _dicas: Dicas
var _agora: Dicas.Situacao


func teste_a_ordem_de_quem_segue_as_dicas() -> void:
	_comecar()
	_agora.sou_diretor = true
	verificar_igual(_ver(1.0), Dica.DIRETOR, "primeiro, o papel")
	verificar_igual(_ver(7.0), Dica.PEGUE, "depois, pegar")
	_agora.carregando = true
	verificar_igual(_ver(0.1), Dica.LEVE, "pegou: levar")
	_agora.no_palco = true
	verificar_igual(_ver(1.0), Dica.FUJA, "no palco, a câmera vem na frente")
	_agora.carregando = false
	_agora.nas_marcas = 1
	verificar_igual(_ver(7.0), Dica.PROXIMO, "soltou certo: não repete a de levar")
	_agora.falta_do_bloco = 10.0
	verificar_igual(_ver(7.0), Dica.ROUPA, "perto do fim, a roupa")
	_agora.figurino = 2
	verificar_igual(_ver(0.1), Dicas.NENHUMA, "trocou a roupa: nada mais a dizer")
	_agora.em_pecas = 1
	verificar_igual(_ver(0.1), Dica.MONTE, "apareceram peças")
	verificar_igual(_ver(60.0), Dica.MONTE, "fica até conseguir")
	_agora.em_pecas = 0
	verificar_igual(_ver(0.1), Dicas.NENHUMA, "montou")
	_dicas.gastou(true)
	verificar_igual(_ver(0.1), Dica.REFACA, "comeram o bolo")
	_agora.em_pecas = 1
	verificar_igual(_ver(9.0), Dicas.NENHUMA, "nenhuma se repete")


func teste_cada_papel_tem_a_sua() -> void:
	_comecar()
	verificar_igual(_ver(0.1), Dica.EQUIPE, "quem não dirige")
	_agora.sou_diretor = true
	verificar_igual(_ver(0.1), Dica.DIRETOR, "o papel mudou no bloco seguinte")
	_comecar()
	_agora.roteiro_de_todos = true
	verificar_igual(_ver(0.1), Dica.ROTEIRO, "sozinho ou no mesmo PC")
	_agora.sou_diretor = true
	verificar_igual(_ver(7.2), Dica.PEGUE, "sem falar de diretor")


func teste_a_urgente_nao_apaga_a_que_estava() -> void:
	_comecar()
	_ver(2.0)
	_dicas.gastou(false)
	verificar_igual(_ver(0.1), Dica.RECARREGUE, "passa na frente")
	verificar_igual(_ver(8.2), Dica.EQUIPE, "e a outra volta")


## Montar demora, então essa dica não pode esconder as outras.
func teste_a_de_montar_da_a_vez() -> void:
	_comecar()
	_ver(7.2)
	_agora.em_pecas = 1
	_agora.carregando = true
	_agora.leva_peca = true
	verificar_igual(_ver(1.0), Dica.MONTE, "com uma peça na mão, nada de palco")
	_agora.falta_do_bloco = 10.0
	verificar_igual(_ver(1.0), Dica.ROUPA, "dá a vez")
	verificar_igual(_ver(9.2), Dica.MONTE, "e volta")


## Com qualquer aparelho, a frase cabe no cartão e não sobra {acao} sem trocar.
func teste_os_textos_cabem() -> void:
	var desenho: Desenho = Desenho.new()
	var cabe: float = Desenho.AREA.size.x - Desenho.LARGURA_DA_PLACA - 1.5 * Desenho.MARGEM
	var controle: InputEventJoypadButton = InputEventJoypadButton.new()
	controle.button_index = JOY_BUTTON_A
	controle.pressed = true
	for modo: int in 3:
		if modo == 1:
			Comandos.observar(controle)
		for dica: int in Dados.TODAS:
			if modo == 2 and dica in [Dica.DIRETOR, Dica.EQUIPE]:
				continue
			desenho.mostrar(dica, modo == 2, 1.0)
			var texto: String = desenho.texto()
			verificar(not texto.contains("{"), "falta trocar: " + texto)
			for linha: String in texto.split("\n"):
				var largura: float = Desenho.largura_pequena(linha)
				verificar(largura <= cabe, "%d px: %s" % [largura, linha])
				for letra: String in linha.to_upper().replace(" ", ""):
					verificar(Desenho.FONTE_PEQUENA.has_char(letra.unicode_at(0)), "a fonte tem %s" % letra)
			verificar(desenho._largura(Dados.TODAS[dica]["titulo"]) <= cabe, "título de %d" % dica)
	Comandos.voltar_ao_teclado()
	desenho.free()


func _comecar() -> void:
	_dicas = Dicas.new(15.0)
	_agora = Dicas.Situacao.new()
	_agora.figurino = 1
	_agora.falta_do_bloco = 40.0
	_agora.tem_proximo = true


func _ver(segundos: float) -> int:
	var dica: int = Dicas.NENHUMA
	for i: int in ceili(segundos / PASSO):
		dica = _dicas.passo(PASSO, _agora)
	return dica
