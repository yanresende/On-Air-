extends RefCounted
## Base dos testes. Cada arquivo testes/teste_*.gd estende este script,
## e cada método que começa com "teste_" é um teste.

var falhas: Array[String] = []
var verificacoes: int = 0


func verificar(condicao: bool, mensagem: String) -> void:
	verificacoes += 1
	if not condicao:
		falhas.append(mensagem)


func verificar_igual(obtido: Variant, esperado: Variant, mensagem: String) -> void:
	verificar(obtido == esperado, "%s (esperado: %s, obtido: %s)" % [mensagem, esperado, obtido])
