extends RefCounted
## Opções escritas depois de "--" na linha de comando.

var anfitriao: bool = false
var entrar: bool = false
var endereco: String = ""


static func ler(argumentos: PackedStringArray) -> RefCounted:
	var opcoes: RefCounted = new()
	for argumento: String in argumentos:
		if argumento == "--anfitriao":
			opcoes.anfitriao = true
		elif argumento.begins_with("--entrar="):
			opcoes.entrar = true
			opcoes.endereco = argumento.trim_prefix("--entrar=")
	return opcoes
