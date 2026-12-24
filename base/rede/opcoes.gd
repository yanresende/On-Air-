extends RefCounted
## Opções escritas depois de "--" na linha de comando.

var anfitriao: bool = false
var entrar: bool = false
var endereco: String = ""
## Rede ruim simulada: ida e volta em ms, e % de mensagens não confiáveis descartadas.
var atraso: float = 0.0
var perda: float = 0.0
## Abre esta fase direto, sem passar pela cidade. Zero se não foi escrita.
var fase: int = 0
## Começa jogando sozinho, sem o menu.
var sozinho: bool = false


static func ler(argumentos: PackedStringArray) -> RefCounted:
	var opcoes: RefCounted = new()
	for argumento: String in argumentos:
		if argumento == "--anfitriao":
			opcoes.anfitriao = true
		elif argumento.begins_with("--entrar="):
			opcoes.entrar = true
			opcoes.endereco = argumento.trim_prefix("--entrar=")
		elif argumento.begins_with("--atraso="):
			opcoes.atraso = maxf(argumento.trim_prefix("--atraso=").to_float(), 0.0)
		elif argumento.begins_with("--perda="):
			opcoes.perda = clampf(argumento.trim_prefix("--perda=").to_float(), 0.0, 100.0)
		elif argumento.begins_with("--fase="):
			opcoes.fase = maxi(argumento.trim_prefix("--fase=").to_int(), 0)
		elif argumento == "--sozinho":
			opcoes.sozinho = true
	return opcoes
